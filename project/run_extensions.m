close all; clc;

root = pwd;
D = case_data();
L_b_mic   = D.L_b_mic;
P_L_b_mic = D.P_L_b_mic;

% parameters, same as in G_Main_cvx.m
P.k_0 = 0.0001;
P.k_1 = 0.00012;
P.beta = 0;
P.tau = 1;
P.Cap_battery_org = 16;
P.gamma = 0.9;
P.Cap_battery = P.gamma*P.Cap_battery_org;
P.P_max = 5;
P.num_EV = 200;
P.P_Chg = 0;
P.num_CHG_EV = round(P.P_Chg*P.num_EV);
P.num_slot = 24;
P.omega = 1.2*max(L_b_mic);
P.group_size = 100;

EV_info = load(fullfile(root,'data','EV_info.txt'));
EV_info = EV_info(1:P.num_EV,:);

F = zeros(P.num_EV,P.num_slot);
for i = 1:P.num_EV
    F(i,EV_info(i,1):EV_info(i,2)) = 1;
end

% minimum battery levels
% one random draw for all scenarios so they can be compared
rng(2);
u_min = rand(P.num_EV,1);
min_cases = {
    'M0 (none)',      [0.00 0.00]
    'M1 (low)',       [0.10 0.25]
    'M2 (medium)',    [0.25 0.45]
    'M3 (high)',      [0.40 0.60]
    'M4 (very high)', [0.55 0.75]
};

% time-varying prices
% delta_t is added to the original price k0 + k1*z. Every profile has zero
% mean, so only the shape of the price over the day changes
delta_orig = zeros(P.num_slot,1);

delta_tou = zeros(P.num_slot,1);
delta_tou([23 24 1 2 3 4 5 6]) = -0.05;   % off-peak night
delta_tou(17:21)               = +0.08;   % evening peak

delta_rtp = [ ...
    -0.05;-0.06;-0.07;-0.07;-0.06;-0.04;-0.01; 0.03; 0.06; 0.04; ...
     0.02; 0.00;-0.01;-0.02; 0.00; 0.03; 0.08; 0.11; ...
     0.12; 0.09; 0.06; 0.02;-0.02;-0.04];
delta_rtp = delta_rtp - mean(delta_rtp);   % zero mean

price_cases = {
    'Original price', delta_orig
    'TOU tariff',     delta_tou
    'RTP tariff',     delta_rtp
};

% scenarios: all minimum levels for the original price, only none/medium/
% very high for TOU and RTP, plus three soft-floor runs to compare with strict
scen = {};
for ip = 1:size(price_cases,1)
    for im = 1:size(min_cases,1)
        if ip == 1 || any(im == [1 3 5])
            scen{end+1} = struct('price',ip,'min',im,'floor','strict');
        end
    end
end
scen{end+1} = struct('price',1,'min',3,'floor','soft');
scen{end+1} = struct('price',1,'min',5,'floor','soft');
scen{end+1} = struct('price',3,'min',3,'floor','soft');

% solve
R = struct([]);
fprintf('Running %d scenarios...\n',numel(scen));
for s = 1:numel(scen)
    ip   = scen{s}.price;
    im   = scen{s}.min;
    fl   = scen{s}.floor;
    pname = price_cases{ip,1};
    mname = min_cases{im,1};
    pi_all = P.k_0 + price_cases{ip,2};
    lo = min_cases{im,2}(1); hi = min_cases{im,2}(2);
    E_min = (lo + (hi-lo)*u_min)*P.Cap_battery_org;

    fprintf('\n[%d/%d] %s | %s | %s floor\n',s,numel(scen),pname,mname,fl);
    tic;

    g = solve_global_cvx(EV_info,F,L_b_mic,P,pi_all,fl,E_min);
    l = solve_local_cvx(EV_info,F,L_b_mic,P_L_b_mic,P,pi_all,fl,E_min);
    e = equal_allocation(EV_info,F,L_b_mic,P,pi_all);

    R(s).name = sprintf('%s | %s | %s',pname,mname,fl);
    R(s).price_name = pname;
    R(s).min_name = mname;
    R(s).floor_mode = fl;
    R(s).pi_all = pi_all;
    R(s).delta = price_cases{ip,2};
    R(s).E_min = E_min;
    R(s).mean_E_min = mean(E_min);
    R(s).n_below_min = sum(EV_info(:,3) < E_min);
    R(s).global = g;
    R(s).local  = l;
    R(s).equal  = e;
    R(s).metrics_global = evaluate_schedule(g,L_b_mic,F,P,pi_all,E_min,fl,EV_info);
    R(s).metrics_local  = evaluate_schedule(l,L_b_mic,F,P,pi_all,E_min,fl,EV_info);
    R(s).metrics_equal  = evaluate_schedule(e,L_b_mic,F,P,pi_all,E_min,fl,EV_info);
    R(s).runtime = toc;

    fprintf('  global : J0=%8.3f  Jpi=%8.3f  peak=%7.1f kW\n', ...
        R(s).metrics_global.J0,R(s).metrics_global.Jpi,R(s).metrics_global.peak);
    fprintf('  local  : J0=%8.3f  Jpi=%8.3f  peak=%7.1f kW\n', ...
        R(s).metrics_local.J0,R(s).metrics_local.Jpi,R(s).metrics_local.peak);
    fprintf('  equal  : J0=%8.3f  Jpi=%8.3f  peak=%7.1f kW\n', ...
        R(s).metrics_equal.J0,R(s).metrics_equal.Jpi,R(s).metrics_equal.peak);
    fprintf('  time   : %.1f s\n',R(s).runtime);

    if ~exist(fullfile(root,'reproduce'),'dir'), mkdir(fullfile(root,'reproduce')); end
    save(fullfile(root,'reproduce','extension_results.mat'), ...
        'R','P','L_b_mic','P_L_b_mic','EV_info','F','min_cases','price_cases', ...
        'delta_orig','delta_tou','delta_rtp','u_min','scen');
end
fprintf('\nAll scenarios finished.\n');

% summary table
fid = fopen(fullfile(root,'reproduce','extension_summary.csv'),'w');
fprintf(fid,'scenario,price,min_level,floor,global_J0,global_Jpi,local_J0,local_Jpi,equal_J0,equal_Jpi,global_peak,local_peak,equal_peak,global_discharged,local_discharged,mean_E_min,below_min,viol_global,viol_local,viol_equal\n');
for s = 1:numel(R)
    mg=R(s).metrics_global; ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'%s,%s,%s,%s,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.2f,%.2f,%.2f,%.2f,%.2f,%.3f,%d,%d,%d,%d\n', ...
        R(s).name,R(s).price_name,R(s).min_name,R(s).floor_mode, ...
        mg.J0,mg.Jpi,ml.J0,ml.Jpi,me.J0,me.Jpi, ...
        mg.peak,ml.peak,me.peak,mg.discharged,ml.discharged, ...
        R(s).mean_E_min,R(s).n_below_min, ...
        mg.violations,ml.violations,me.violations);
end
fclose(fid);
fprintf('Summary written to reproduce/extension_summary.csv\n');

%% local functions

function D = case_data()
% real base load
L_b = [ ...
1648181.19;1510114.92;1404600.51;1348140.62;1355294.53;1380434.41; ...
1472398.73;1619859.88;1774726.71;1891739.09;2024589.36;2154006.65; ...
2214969.44;2248348.30;2257444.05;2253898.58;2251095.52;2240891.11; ...
2187658.11;2060455.55;2032531.95;1984614.47;1846244.76;1676395.15];

% forecasted base load
P_L_b2 = [ ...
1599948.91;1468345.518;1370502.199;1310946.046;1308525.559;1330298.288; ...
1417044.254;1592177.276;1774327.310;1935791.394;2081450.673;2194127.508; ...
2266347.528;2310264.895;2317806.969;2328853.886;2350763.395;2356239.943; ...
2340220.599;2215920.234;2192252.838;2168526.739;2014122.374;1803843.804];

% scale to the micro-grid
Scale_factor = 1/1500;
D.L_b_mic   = L_b*Scale_factor;
D.P_L_b_mic = P_L_b2*Scale_factor;
D.L_b       = L_b;
D.P_L_b2    = P_L_b2;
end

function res = solve_global_cvx(EV_info, F, L_b_mic, P, pi_all, floor_mode, E_min)
num_slot = P.num_slot;
num_EV   = P.num_EV;

% minimum energy of every EV in every hour
E0 = EV_info(:,3);
floor_E = zeros(num_EV, num_slot);
switch lower(floor_mode)
    case 'none'
        floor_E = zeros(num_EV, num_slot);
    case 'soft'
        floor_E = repmat(min(E_min, E0), 1, num_slot);
    case 'strict'
        for j = 1:num_EV
            arr = EV_info(j,1);
            for i = 1:num_slot
                if i < arr
                    floor_E(j,i) = min(E_min(j), E0(j));
                else
                    floor_E(j,i) = min(E_min(j), E0(j) + P.P_max*(i-arr));
                end
            end
        end
    otherwise
        error('Unknown floor_mode %s', floor_mode);
end

% total load: z - F x = L_b
num_OptVar = num_slot + num_slot*num_EV;
A1 = [eye(num_slot) zeros(num_slot, num_slot*num_EV)];
A2_a = zeros(num_slot, num_slot*num_EV);
for i = 1:num_slot
    for j = 1:num_EV
        A2_a(i,(j-1)*num_slot+i) = F(j,i);
    end
end
A_a = A1 - [zeros(num_slot,num_slot) A2_a];

% energy needed at departure: E0 + sum F x >= gamma*Cap
B_1 = zeros(num_EV, num_slot*num_EV);
for i = 1:num_EV
    B_1(i,(i-1)*num_slot+1:(i-1)*num_slot+num_slot) = F(i,:);
end
B1 = [zeros(num_EV,num_slot) B_1];
b_b = (P.Cap_battery/P.tau)*ones(num_EV,1) - E0;

% energy never below the minimum
In_1 = zeros(num_EV*num_slot, num_OptVar);
for i = 1:num_slot
    for j = 1:num_EV
        In_1((i-1)*num_EV+j, num_slot+(j-1)*num_slot+1:num_slot+(j-1)*num_slot+i) = F(j,1:i);
    end
end
In_1 = -In_1;
In_b1 = zeros(num_EV*num_slot,1);
for i = 1:num_slot
    In_b1((i-1)*num_EV+1:(i-1)*num_EV+num_EV) = (1/P.tau)*(E0 - floor_E(:,i));
end

% energy never above the capacity
In_2 = -In_1;
In_b2 = zeros(num_EV*num_slot,1);
temp_b2 = P.Cap_battery_org - E0;
for i = 1:num_slot
    In_b2((i-1)*num_EV+1:(i-1)*num_EV+num_EV) = (1/P.tau)*temp_b2;
end

% departure energy in <= form
In_3  = -B1;
In_b3 = -b_b;

% bounds on z and the charging rates
x_lb = zeros(num_OptVar,1);
x_lb(num_slot+1:end) = -P.P_max;
for i = 1:P.num_CHG_EV*num_slot
    x_lb(num_slot+i) = 0;
end
x_ub = P.P_max*ones(num_OptVar,1);
x_ub(1:num_slot) = 2*P.omega;

F1 = reshape(F',1,[]);

% solve
cvx_begin quiet
    variable v_x(num_OptVar)
    minimize( sum(pi_all .* v_x(1:num_slot)) ...
              + (P.k_1/2)*sum(square(v_x(1:num_slot))) ...
              + P.beta*sum(square(F1(:)).*square(v_x(num_slot+1:num_OptVar))) )
    A_a * v_x == L_b_mic;
    In_1 * v_x <= In_b1;
    In_2 * v_x <= In_b2;
    In_3 * v_x <= In_b3;
    v_x >= x_lb;
    v_x <= x_ub;
cvx_end

res.status = cvx_status;
res.cvx_optval = cvx_optval;
res.z = v_x(1:num_slot);
res.x_Matrix = reshape(v_x(num_slot+1:end), num_slot, num_EV)';
res.Energy_variation = zeros(num_EV, num_slot+1);
res.Energy_variation(:,1) = E0;
for j = 1:num_EV
    res.Energy_variation(j,2:end) = E0(j) + cumsum(F(j,:).*res.x_Matrix(j,:));
end
res.floor_E = floor_E;
res.E_min = E_min;
res.floor_mode = floor_mode;
res.pi_all = pi_all;
end

function res = solve_local_cvx(EV_info, F, L_b_mic, P_L_b_mic, P, pi_all, floor_mode, E_min)
num_EV   = P.num_EV;
num_slot = P.num_slot;

% columns: id, arrival energy, current energy, arrival, departure,
% status, CHG/V2G, group, minimum level
EV_Matrix = zeros(num_EV,9);
EV_Matrix(:,1) = 1:num_EV;
EV_Matrix(:,2) = EV_info(:,3);
EV_Matrix(:,3) = EV_info(:,3);
EV_Matrix(:,4) = EV_info(:,1);
EV_Matrix(:,5) = EV_info(:,2);
for i = 1:num_EV
    if i <= P.num_CHG_EV
        EV_Matrix(i,7) = 0;   % charging only
    else
        EV_Matrix(i,7) = 1;   % V2G
    end
end
EV_Matrix(:,9) = E_min;

% random groups, same seed as G_Main_cvx.m
group_size = 100;
group_num  = ceil(num_EV/group_size);
rng(1);
temp_No = shuffle((1:num_EV)');
EV_Matrix_1 = zeros(num_EV,9);
for i = 1:length(temp_No)
    EV_Matrix_1(i,:) = EV_Matrix(temp_No(i),:);
end
EV_Matrix_1(:,8) = group_num;
for i = 1:group_num-1
    EV_Matrix_1((i-1)*group_size+1:i*group_size,8) = i;
end

Rate_Matrix = zeros(num_EV,num_slot);
E_Charged   = zeros(num_EV,3);
E_Charged(:,1) = EV_info(:,3);

for gg = 1:group_num
    EV_Matrix = [];
    temp_ss = 0;
    for i = 1:num_EV
        if EV_Matrix_1(i,8) == gg
            temp_ss = temp_ss + 1;
            EV_Matrix(temp_ss,:) = EV_Matrix_1(i,:);
        end
    end
    EV_Matrix = sortrows(EV_Matrix,7);
    num_EV_g = size(EV_Matrix,1);
    num_CHG_g = sum(EV_Matrix(:,7) == 0);

    EV_Mapping = zeros(num_EV_g,2);
    EV_Mapping(:,1) = 1:num_EV_g;
    EV_Mapping(:,2) = EV_Matrix(:,1);
    EV_Matrix(:,1) = 1:num_EV_g;

    Rate_Matrix_g = zeros(num_EV_g,num_slot);

    for t = 1:num_slot
        Current_EV = [];
        temp_d1 = 0;
        for i = 1:num_EV_g
            if t >= EV_Matrix(i,4) && EV_Matrix(i,6) < 2
                temp_d1 = temp_d1 + 1;
                Current_EV(temp_d1,:) = EV_Matrix(i,:);
            end
        end
        if isempty(Current_EV)
            fprintf('At time slot %g, the Current_EV set is empty.\n',t);
            continue;
        end

        Current_slot = (t:max(Current_EV(:,5)))';
        Par_set = [P.beta, P.tau, P.Cap_battery_org, P.gamma, P.P_max, ...
                   P.omega, num_CHG_g, P.k_0, P.k_1]';
        x = func_group_cvx(t, Par_set, Current_EV, Current_slot, ...
                           P_L_b_mic, pi_all, floor_mode);

        for i = 1:size(Current_EV,1)
            Rate_Matrix_g(Current_EV(i,1), t:t+size(x,2)-1) = x(i,:);
        end
        for i = 1:size(Current_EV,1)
            row = Current_EV(i,1);
            EV_Matrix(row,3) = EV_Matrix(row,3) + Rate_Matrix_g(row,t);
            if abs(EV_Matrix(row,3)-P.Cap_battery) < 0.01
                EV_Matrix(row,6) = 2;
            elseif t >= EV_Matrix(row,4)
                EV_Matrix(row,6) = 1;
            end
        end
    end

    for i = 1:num_EV_g
        E_Charged(EV_Mapping(i,2),2) = sum(Rate_Matrix_g(i,:));
        E_Charged(EV_Mapping(i,2),3) = E_Charged(EV_Mapping(i,2),1) + E_Charged(EV_Mapping(i,2),2);
    end
    for i = 1:num_EV_g
        Rate_Matrix(EV_Mapping(i,2),:) = Rate_Matrix_g(EV_Mapping(i,1),:);
    end
end

res.status = 'Solved';
res.x_Matrix = Rate_Matrix;
res.E_Charged = E_Charged;
res.z = L_b_mic(:) + sum(Rate_Matrix .* F, 1)';
res.Energy_variation = zeros(num_EV,num_slot+1);
res.Energy_variation(:,1) = EV_info(:,3);
for j = 1:num_EV
    res.Energy_variation(j,2:end) = EV_info(j,3) + cumsum(F(j,:).*Rate_Matrix(j,:));
end
res.E_min = E_min;
res.floor_mode = floor_mode;
res.pi_all = pi_all;
end

function res = equal_allocation(EV_info, F, L_b_mic, P, pi_all)
num_EV   = P.num_EV;
num_slot = P.num_slot;
Cap_org  = P.Cap_battery_org;
Cap      = P.Cap_battery;
P_max    = P.P_max;
E0       = EV_info(:,3);
need     = Cap - E0;

H_x = zeros(num_EV,num_slot);
num_dischg_slot = 1;

% charging-only EVs: same rate in every parked hour
for i = 1:P.num_CHG_EV
    num_p = sum(F(i,:));
    C_rate = need(i)/num_p;
    if C_rate > P_max
        fprintf('At EV %g, the constant rate %g exceeded the max rate %g.\n',i,C_rate,P_max);
    end
    H_x(i,F(i,:)==1) = C_rate;
end

% V2G EVs: same rate in every parked hour, but discharge in the most
% expensive one (the price includes delta_t if there is one)
price_eff = pi_all(:) + P.k_1*L_b_mic(:);
for i = P.num_CHG_EV+1:num_EV
    num_p = sum(F(i,:));
    if num_p-2*num_dischg_slot > 0
        C_rate = need(i)/(num_p-2*num_dischg_slot);
    else
        fprintf('The number of discharging slots %g is too high.\n',num_dischg_slot);
        C_rate = need(i)/max(num_p,1);
    end
    if C_rate > P_max
        fprintf('At EV %g, the constant rate %g exceeded the max rate %g.\n',i,C_rate,P_max);
    end
    H_x(i,F(i,:)==1) = C_rate;
    % find the most expensive parked hour
    price_vector = [];
    i_slot = 0;
    for j = 1:num_slot
        if F(i,j) == 1
            i_slot = i_slot + 1;
            price_vector(i_slot,1) = j;
            price_vector(i_slot,2) = price_eff(j);
        end
    end
    [~,ind_1] = max(price_vector(:,2));
    H_x(i,price_vector(ind_1,1)) = -C_rate;
end

% same corrections as in G_Main_cvx.m: if the battery would go below zero,
% swap the discharge with the next hour; if it goes above the capacity,
% charge less in that hour
accum_en = zeros(num_EV,num_slot+1);
accum_en(:,1) = E0;
for i = 1:num_slot
    accum_en(:,i+1) = accum_en(:,i) + H_x(:,i);
end
for i = 1:num_EV
    for j = 2:num_slot+1
        if accum_en(i,j) < 0
            H_x(i,j-1) = -H_x(i,j-1);
            H_x(i,j)   = -H_x(i,j);
        end
    end
end
for i = 1:num_EV
    tem_diff = 0;
    for j = 2:num_slot+1
        if accum_en(i,j) > Cap_org
            tem_diff = accum_en(i,j)-Cap_org;
            H_x(i,j-1) = H_x(i,j-1)-tem_diff;
            for k = j:num_slot
                if H_x(i,k) < 0
                    H_x(i,j) = H_x(i,k)+tem_diff;
                end
            end
        end
    end
end

% same output fields as the solvers
res.status = 'Heuristic';
res.x_Matrix = H_x;
res.z = L_b_mic(:) + sum(H_x.*F,1)';
res.E_Charged = zeros(num_EV,3);
res.E_Charged(:,1) = E0;
res.E_Charged(:,2) = sum(H_x,2);
res.E_Charged(:,3) = res.E_Charged(:,1)+res.E_Charged(:,2);
res.Energy_variation = zeros(num_EV,num_slot+1);
res.Energy_variation(:,1) = E0;
for j = 1:num_EV
    res.Energy_variation(j,2:end) = E0(j)+cumsum(F(j,:).*H_x(j,:));
end
end

function m = evaluate_schedule(sched, L_b, F, P, pi_all, E_min, floor_mode, EV_info)
z = sched.z(:);
x = sched.x_Matrix;
E0 = EV_info(:,3);

J0 = sum(P.k_0*(z-L_b) + (P.k_1/2)*(z.^2-L_b.^2)) ...
     + P.beta*sum(sum((F.*x).^2,2));
Jpi = sum(pi_all(:).*(z-L_b) + (P.k_1/2)*(z.^2-L_b.^2)) ...
      + P.beta*sum(sum((F.*x).^2,2));

E = zeros(P.num_EV,P.num_slot);
for j = 1:P.num_EV
    E(j,:) = E0(j) + cumsum(F(j,:).*x(j,:));
end
floor_E = floor_matrix(EV_info,E_min,P,floor_mode);
margin = E - floor_E;

m.J0 = J0;
m.Jpi = Jpi;
m.peak = max(z);
m.std  = std(z);
m.charged    = sum(max(x,0),'all');
m.discharged = -sum(min(x,0),'all');
m.min_margin = min(margin,[],'all');
m.violations = sum(margin < -1e-4,'all');
m.max_energy = max(E,[],'all');
m.min_energy = min(E,[],'all');
m.z = z;
m.energy = E;
end

function floor_E = floor_matrix(EV_info, E_min, P, floor_mode)
num_EV   = P.num_EV;
num_slot = P.num_slot;
E0 = EV_info(:,3);
floor_E = zeros(num_EV,num_slot);

switch lower(floor_mode)
    case 'none'
        floor_E = zeros(num_EV,num_slot);
    case 'soft'
        floor_E = repmat(min(E_min,E0),1,num_slot);
    case 'strict'
        for j = 1:num_EV
            arr = EV_info(j,1);
            for t = 1:num_slot
                if t < arr
                    floor_E(j,t) = min(E_min(j),E0(j));
                else
                    floor_E(j,t) = min(E_min(j),E0(j)+P.P_max*(t-arr));
                end
            end
        end
    otherwise
        error('Unknown floor_mode %s',floor_mode);
end
end

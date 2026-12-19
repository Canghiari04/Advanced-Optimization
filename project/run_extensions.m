% RUN_EXTENSIONS  Solve the original model and the two extensions.
%
%   Time-varying electricity price:
%       pi_t = k_0 + delta_t        (delta_t = 0 reproduces the paper)
%   Minimum battery level:
%       soft   E_t >= min(E_min, E_arrival)
%       strict E_t >= min(E_min, E_arrival + Pmax*(t-arrival))
%
%   Run from the repository root:
%       addpath('project'); run_extensions
%
%   The results are written to reproduce/extension_results.mat and are used
%   by make_extension_figures.m and by the report.

close all; clc;

root = pwd;
D = case_data();
L_b_mic   = D.L_b_mic;
P_L_b_mic = D.P_L_b_mic;

% ---------------- parameters (defaults of G_Main_cvx.m) -------------------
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

% ---------------- minimum battery levels ----------------------------------
% One fixed random draw, so the scenarios are nested and comparable.
rng(2);
u_min = rand(P.num_EV,1);
min_cases = {
    'M0 (none)',      [0.00 0.00]
    'M1 (low)',       [0.10 0.25]
    'M2 (medium)',    [0.25 0.45]
    'M3 (high)',      [0.40 0.60]
    'M4 (very high)', [0.55 0.75]
};

% ---------------- time-varying prices -------------------------------------
% delta_t is an adder in C$/kWh on top of the original marginal price
% k0 + k1*z.  Every profile has zero mean, so the average price is the same
% as in the original model; only its shape over the day changes.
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

% ---------------- scenario list -------------------------------------------
% Full sweep over the minimum level for the original price; the two dynamic
% tariffs are run at none/medium/very high to keep the full factorial small.
% Two soft-floor reference runs show the difference to the strict floor.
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

% ---------------- solve ---------------------------------------------------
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

% ---------------- summary table ------------------------------------------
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

function res = solve_local_cvx(EV_info, F, L_b_mic, P_L_b_mic, P, pi_all, floor_mode, E_min)
%SOLVE_LOCAL_CVX  Sliding-window locally optimal scheme (paper Sec. V).
%
%   Same grouping, sliding window and update rules as G_Main_cvx.m.  The
%   extension enters through pi_all (time-varying price) and through
%   floor_mode/E_min (minimum battery level, stored in column 9 of EV_Matrix).

num_EV   = P.num_EV;
num_slot = P.num_slot;

% EV_Matrix columns:
% 1 id, 2 arrival energy E0, 3 current energy, 4 arrival slot, 5 departure
% slot, 6 status, 7 CHG/V2G, 8 group, 9 minimum battery level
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

% ---- random grouping (same seed as G_Main_cvx.m) -------------------------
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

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

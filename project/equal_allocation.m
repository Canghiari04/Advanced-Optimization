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

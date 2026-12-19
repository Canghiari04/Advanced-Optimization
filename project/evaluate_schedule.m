function m = evaluate_schedule(sched, L_b, F, P, pi_all, E_min, floor_mode, EV_info)
%EVALUATE_SCHEDULE  Cost, peak, discharged energy and minimum-level check.
%   J0  is the objective with the original price (k0 + k1 z).
%   Jpi is the objective with the time-varying price (pi_t + k1 z).
%   Both are the *additional* cost caused by the EVs, as in the paper.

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

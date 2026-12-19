function floor_E = floor_matrix(EV_info, E_min, P, floor_mode)
%FLOOR_MATRIX  Lower energy bound for every EV and interval.
%   floor_E(j,t) is the minimum energy [kWh] that EV j must have at the end
%   of interval t.  'none' is the original model, 'soft' the arrival-level
%   floor and 'strict' the time-dependent charge-up floor.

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

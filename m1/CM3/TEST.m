syms r v tau rs r_theta ra vr vs;

% Assign numerical values
tau_val = 1;
ra_val = 2;
rs_val = -1;
r_theta_val = 1;
vr_val = -2;
vs_val = 3;

% Define the equations
drdt1 = (r * (ra - r)) / tau;
drdt2 = ((rs - r) * (r_theta - r) * (ra - r)) / tau;
dvdt = ((v - vr) * (v - vs)) / tau;

% Substitute numerical values
drdt1 = subs(drdt1, [tau, ra], [tau_val, ra_val]);
drdt2 = subs(drdt2, [tau, rs, r_theta, ra], [tau_val, rs_val, r_theta_val, ra_val]);
dvdt = subs(dvdt, [tau, vr, vs], [tau_val, vr_val, vs_val]);

% Compute Fixed Points
FP1 = double(solve(drdt1 == 0, r));
FP2 = double(solve(drdt2 == 0, r));
FP3 = double(solve(dvdt == 0, v));

if isempty(FP1)
    FP1 = [];
end
if isempty(FP2)
    FP2 = [];
end
if isempty(FP3)
    FP3 = [];
end

% Stability Check
dfdx1 = diff(drdt1, r);
dfdx2 = diff(drdt2, r);
dfdx3 = diff(dvdt, v);

stability1 = double(subs(dfdx1, r, FP1));
stability2 = double(subs(dfdx2, r, FP2));
stability3 = double(subs(dfdx3, v, FP3));

% Ensure stable/unstable points exist
stable1 = FP1(stability1 < 0);
unstable1 = FP1(stability1 > 0);

stable2 = FP2(stability2 < 0);
unstable2 = FP2(stability2 > 0);

stable3 = FP3(stability3 < 0);
unstable3 = FP3(stability3 > 0);

% Prevent errors if no stable/unstable points exist
if isempty(stable1), stable1 = []; end
if isempty(unstable1), unstable1 = []; end
if isempty(stable2), stable2 = []; end
if isempty(unstable2), unstable2 = []; end
if isempty(stable3), stable3 = []; end
if isempty(unstable3), unstable3 = []; end


disp('Fixed Points for dr/dt1:'), disp(FP1);
disp('Fixed Points for dr/dt2:'), disp(FP2);
disp('Fixed Points for dv/dt:'), disp(FP3);

% Compute Potential functions
V1 = -int(drdt1, r);
V2 = -int(drdt2, r);
V3 = -int(dvdt, v);

% Plot everything in subplots
figure;

%% --- Figure 1: Speed Field ---
figure(1);
subplot(3,1,1); plot(r_range, drdt1_vals, 'b'); hold on;
scatter(stable1, double(subs(drdt1, r, stable1)), 'ro', 'filled'); 
scatter(unstable1, double(subs(drdt1, r, unstable1)), 'ro');
subplot(3,1,1); plot(r_range, V1, 'b'); hold on;
scatter(stable1, double(subs(-int(drdt1, r), stable1)), 'ro', 'filled');
scatter(unstable1, double(subs(-int(drdt1, r), unstable1)), 'ro');
title('Potential for dr/dt1'); xlabel('r'); ylabel('V(r)'); grid on;

subplot(3,1,2); plot(r_range, V2, 'b'); hold on;
scatter(stable2, double(subs(-int(drdt2, r), stable2)), 'ro', 'filled');
scatter(unstable2, double(subs(-int(drdt2, r), unstable2)), 'ro');
title('Potential for dr/dt2'); xlabel('r'); ylabel('V(r)'); grid on;

subplot(3,1,3); plot(v_range, V3, 'b'); hold on;
scatter(stable3, double(subs(-int(dvdt, v), stable3)), 'ro', 'filled');
scatter(unstable3, double(subs(-int(dvdt, v), unstable3)), 'ro');
title('Potential for dv/dt'); xlabel('v'); ylabel('V(v)'); grid on;
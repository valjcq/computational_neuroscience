syms drdt r x0;

% Define the function
drdt = -r;

% Compute fixed points
fixed_points = double(solve(drdt == 0, r)); % fixed_points = 0


% Compute stability: df/dx at fixed points
dfdx = diff(drdt, r); % Compute the derivative according to r
stability = double(subs(dfdx, r, fixed_points)); % Compute the derivative at the fixed point

% Classify fixed points
stable_FPs = fixed_points(stability < 0); % take the fixed points where stability is < 0
unstable_FPs = fixed_points(stability > 0);

% Define the potential function: V(x) = -∫ drdt dr
V = -int(drdt, r); % compute the integral according to r

% Speed field plot
figure(1);
fplot(drdt, [-3, 3], 'b'); hold on; % Compute the value of the derivative from -3 to 3
scatter(stable_FPs, double(subs(drdt, r, stable_FPs)), 'ro', 'filled'); % mark the stable fixed points as filled red
scatter(unstable_FPs, double(subs(drdt, r, unstable_FPs)), 'ro'); % Unstable FP
xlabel('r'); ylabel('dr/dt'); title('Speed Field');
grid on; hold off;

% Trajectory plot
figure(2);
tspan = [0, 5]; % Time span
x0_val = 2; % Initial condition
[t, xt] = ode45(@(t, x) double(subs(drdt, x)), tspan, x0_val); % compute the resolution of the ODE, x(t)=x0*e^-t
plot(t, xt, 'b'); hold on;
scatter(zeros(size(fixed_points)), fixed_points, 'ro'); % Fixed points
xlabel('Time'); ylabel('r(t)'); title('Trajectory from x0');
grid on; hold off;

% Potential energy function plot
figure(3);
fplot(V, [-3, 3], 'r'); hold on; % V is the integral compute before
scatter(stable_FPs, double(subs(V, r, stable_FPs)), 'ro', 'filled'); % Stable FP
scatter(unstable_FPs, double(subs(V, r, unstable_FPs)), 'ro'); % Unstable FP
xlabel('r'); ylabel('V(r)'); title('Potential Energy Function');
grid on; hold off;

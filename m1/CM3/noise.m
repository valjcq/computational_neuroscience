clc; clear; close all;
rng(42); % Set random seed for reproducibility

% Parameters
tau = 1;                % Time constant
ra = 2;                 % Attractor
rs = -1;                % Source point
r_theta = 1;            % Threshold
sigma = 0.2;            % Noise intensity
dt = 0.01;              % Time step
T = 10;                 % Total simulation time
N = T/dt;               % Number of time steps
n_trials = 10;          % Number of stochastic realizations
r0 = 0;                 % Initial condition

% Time vector
t = linspace(0, T, N);

% Stochastic simulation (multiple realizations)
r_all = zeros(n_trials, N);
for trial = 1:n_trials
    r = r0;
    r_traj = zeros(1, N);
    
    for i = 1:N
        dW = sqrt((2 * sigma^2 / tau) * dt) * randn; % Stochastic noise term
        drift = ((rs - r) * (r_theta - r) * (ra - r)) / tau; % Deterministic part
        r = r + dt * drift + dW; % Euler-Maruyama update
        r_traj(i) = r;
    end
    
    r_all(trial, :) = r_traj;
end

% Plot trajectories
figure;
plot(t, r_all', 'LineWidth', 1.2);
hold on;
yline(ra, '--r', 'ra (Attractor)', 'LineWidth', 1.5);
yline(rs, '--g', 'rs (Source)', 'LineWidth', 1.5);
yline(r_theta, '--b', 'rθ (Threshold)', 'LineWidth', 1.5);
xlabel('Time');
ylabel('r');
title('Stochastic Simulation of dr/dt with Noise');
grid on;
legend('Sample trajectories', 'Location', 'best');

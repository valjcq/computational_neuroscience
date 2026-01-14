%% ===============================================================
%  RNN_COMPARE.m
%  Compare network dynamics with/without a perturbation spike
%  ===============================================================
clear; clc; tic;

n_repeats = 10;       % number of repeats for each condition
perturb_time = 500;   % ms

%% --- Parameter selection for single point (AI regime) ---
IFF = 1.2;           % example value
rho_EI = 5;          % example value

%% --- Preallocate storage ---
firing_ref  = cell(n_repeats,1);
firing_pert = cell(n_repeats,1);

%% --- Loop over repeats ---
for rep = 1:n_repeats
    fprintf('Repeat %d/%d\n', rep, n_repeats);
    
    %% --- 1. Initialize network (same IC each repeat) ---
    M0 = struct();
    % Toggle defaults: rolling buffer ON, single precision ON
    use_rolling_buffer = true; bufferSteps = 2; use_single_precision = true;
    M0 = RNN_PARAMETERS(M0, IFF, 500); % set n = 500
    M0.datatype = iif(use_single_precision, 'single', 'double');
    M0.useRollingBuffer = use_rolling_buffer; M0.bufferSteps = bufferSteps;
    M0.rho_EI   = rho_EI;
    M0 = RNN_INITIALIZATION(M0);
    
    M0.g_Nmda = 0;
    M0.g_GabaB = 0;
    
    %% --- 2. Simulation without perturbation ---
    M_ref = M0; % save initial condition 
    M_ref = RNN_SIMULATION(M_ref);
    M_ref = RNN_ANALYSIS(M_ref);
    firing_ref{rep} = M_ref.f_est_mean_time; % store average rate trace over neurons
    
    %% --- 3. Simulation with perturbation ---
    M_pert = M0; % save initial condition 
    % add a spike at perturb_time for all neurons
    M_pert.is_AP(:, perturb_time/M0.dt) = 1;
    M_pert = RNN_SIMULATION(M_pert);
    M_pert = RNN_ANALYSIS(M_pert);
    firing_pert{rep} = M_pert.f_est_mean_time; % store average rate trace over neurons
end

%% --- 4. Compute mean population firing rate across repeats (after perturbation) ---
pert_idx = round(perturb_time / M0.dt);  % indice correspondant à 500 ms
disp(['Perturbation index: ', num2str(pert_idx)]);
disp(['Total time steps: ', num2str(length(M0.T))]);
T = length(firing_ref{1}); % total time steps
mean_ref  = zeros(1, T - pert_idx + 1 - 50/M0.dt); % extra 50 to avoid the bad estimation at the end
mean_pert = zeros(1, T - pert_idx + 1 - 50/M0.dt);

for rep = 1:n_repeats
    mean_ref  = mean_ref  + firing_ref{rep}(pert_idx:end - 50/M0.dt);
    mean_pert = mean_pert + firing_pert{rep}(pert_idx:end - 50/M0.dt);
end
mean_ref  = mean_ref / n_repeats;
mean_pert = mean_pert / n_repeats;

%% --- 5. Cross-correlation between reference and perturbed conditions ---
[r_ref_vs_pert, lags] = xcorr(mean_ref - mean(mean_ref), ...
                                mean_pert - mean(mean_pert), 'coeff');
lags_ms = lags * M0.dt; % convert to ms

[peak_corr, idx_peak] = max(r_ref_vs_pert);
peak_lag = lags_ms(idx_peak);

disp('--- Cross-correlation between Reference and Perturbed ---');
disp(['Peak correlation: ', num2str(peak_corr, '%.3f')]);
disp(['Peak lag: ', num2str(peak_lag, '%.2f'), ' ms']);

% Correlation at zero lag (how similar they are without any shift)
zero_lag_idx = find(lags == 0);
zero_lag_corr = r_ref_vs_pert(zero_lag_idx);
disp(['Correlation at zero lag: ', num2str(zero_lag_corr, '%.3f')]);

%% --- 6. Compute mean absolute difference (distance) and corr ---
mean_diff = abs(mean_pert - mean_ref);
disp(['Mean absolute difference between perturbed and reference: ', num2str(mean(mean_diff))]);

mean_corr = corrcoef(mean_ref, mean_pert);
disp(['Pearson correlation coefficient: ', num2str(mean_corr(1,2))]);

%% --- 7. Plot results ---

% --- Plotting parameters ---
fontsize_labels = 20; % size for xlabel, ylabel, title
fontsize_ticks  = 18; % size for tick labels

% Population firing rate comparison
time_vector = (pert_idx: T - 50/M0.dt) * M0.dt; % time vector in ms (aligned with mean_ref)
disp(['Time vector length: ', num2str(length(time_vector))]);
disp(['Mean ref length: ', num2str(length(mean_ref))]);

figure;
plot(time_vector, mean_ref, 'b', 'LineWidth', 1.5); hold on;
plot(time_vector, mean_pert, 'r', 'LineWidth', 1.5);
xlabel('Time (ms)', 'FontSize', fontsize_labels);
ylabel('Mean Firing Rate (Hz)', 'FontSize', fontsize_labels);
title('Mean Population Firing Rate: Reference vs Perturbed', 'FontSize', fontsize_labels);
legend('Reference', 'Perturbed');
grid on;

% Mean absolute difference
figure;
plot(time_vector, mean_diff, 'k--', 'LineWidth', 1.5);
xlabel('Time (ms)', 'FontSize', fontsize_labels);
ylabel('Mean Absolute Difference (Hz)', 'FontSize', fontsize_labels);
title('Mean Absolute Difference Between Perturbed and Reference', 'FontSize', fontsize_labels);
grid on;

% Cross-correlation between reference and perturbed
figure;
plot(lags_ms, r_ref_vs_pert, 'k', 'LineWidth', 2); hold on;

% Mark the peak
plot(peak_lag, peak_corr, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');

% Mark zero lag
plot(0, zero_lag_corr, 'go', 'MarkerSize', 10, 'MarkerFaceColor', 'g');

% Add reference lines
yline(0, 'k--', 'LineWidth', 0.5);
xline(0, 'b--', 'LineWidth', 0.5);

xlabel('Time Lag (ms)', 'FontSize', fontsize_labels);
ylabel('Cross-correlation', 'FontSize', fontsize_labels);
title('Cross-correlation: Reference vs Perturbed Activity', 'FontSize', fontsize_labels);
legend('Cross-correlation', ...
       ['Peak: ' num2str(peak_corr, '%.3f') ' at ' num2str(peak_lag, '%.2f') ' ms'], ...
       ['Zero lag: ' num2str(zero_lag_corr, '%.3f')], ...
       'Location', 'best');
grid on;
xlim([-100 100]); % zoom to interesting lag range
hold off;

toc;
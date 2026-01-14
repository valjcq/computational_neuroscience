%% BIS_ONE_SHOT
% Single-run test for Hebbian Assembly bistability without modifying core files.
clear; clc;

% Add paths to find core functions and project scripts
scriptDir = fileparts(mfilename('fullpath'));
rnnRoot = fileparts(scriptDir);
addpath(fullfile(rnnRoot, 'core'));
if isfolder(fullfile(rnnRoot, 'projects'))
    addpath(scriptDir);
end

% Parameters (TUNED FOR BISTABILITY)
n = 500;  % network size
IFF = 1.1; rho_EI = 4.0;
nhA = 40; wha = 5.2;  % assembly size and weight scaling

% Measurement window parameters (in ms)
win_fSp_start = 250; win_fSp_end = 450;
win_fP_start = 850; win_fP_end = 1050;
win_fpostOFF_start = 1450; win_fpostOFF_end = 1650;

% Pipeline
M = struct();
use_rolling_buffer = true; bufferSteps = 2; use_single_precision = true;
M = RNN_PARAMETERS(M, IFF, n);
M.rho_EI = rho_EI;  % Override default
M.init_use_last_spike = true;  % Use last-spike initialization
if use_single_precision, M.datatype = 'single'; else, M.datatype = 'double'; end
M.useRollingBuffer = use_rolling_buffer; M.bufferSteps = bufferSteps;
M = RNN_INITIALIZATION(M);
M = SPONT_HA_PARAMETERS(M, nhA, wha);
M = SPONT_HA_APPLY(M);
M = BIS_HA_SIM(M, 2, -2);
M = RNN_ANALYSIS(M);
S_BIS = BIS_HA_ANALYSIS(M);

% Print summary
fprintf('==== Bistability One-Shot Test ====\n');
fprintf('Assembly size: %d | wha: %.2f\n', S_BIS.n_hA, S_BIS.w_hA);
fprintf('\nFrequencies (Hz):\n');
fprintf('  fSp (spontaneous):   %.3f\n', S_BIS.f_spont);
fprintf('  fP (persistent @850ms): %.3f\n', S_BIS.f_persistent);
fprintf('  f_post_OFF (@1450ms): %.3f\n', S_BIS.f_post_OFF);
fprintf('  f_rest (non-HA):     %.3f\n', S_BIS.f_rest);
fprintf('\nRegime Detection:\n');
fprintf('  Spontaneous detected: %s  (fSp < fRest + 2.5)\n', condstr(S_BIS.spontaneous_detected));
fprintf('  Persistent detected:  %s  (fP > fSp + 5)\n', condstr(S_BIS.persistent_detected));
fprintf('  OFF recovery:         %s  (|fpost_OFF - fSp| <= 2.5)\n', condstr(S_BIS.off_recovery));
fprintf('  Saturated:            %s  (fP > 100)\n', condstr(S_BIS.saturated));

% Plot 1: Firing rate time series for HA neurons
figure('Name', 'Bistability One-Shot: Firing Rates');

% Filter for ACTIVE neurons only (mean firing rate > 0.5 Hz over the whole simulation)
active_threshold = 0.5;  % Hz
if ~isempty(M.hA_idx)
    mean_f_per_hA_neuron = mean(M.f_est(M.hA_idx, :), 2);
    active_hA_mask = mean_f_per_hA_neuron > active_threshold;
    active_hA_idx = M.hA_idx(active_hA_mask);
    n_active_hA = sum(active_hA_mask);
    
    if n_active_hA > 0
        f_est_hA = mean(M.f_est(active_hA_idx, :), 1);
    else
        f_est_hA = zeros(1, M.n_t);
    end
else
    mean_f_per_neuron = mean(M.f_est, 2);
    active_mask = mean_f_per_neuron > active_threshold;
    n_active_hA = sum(active_mask);
    if n_active_hA > 0
        f_est_hA = mean(M.f_est(active_mask, :), 1);
    else
        f_est_hA = zeros(1, M.n_t);
    end
end

fprintf('\nActive HA neurons (f > %.1f Hz): %d / %d\n', active_threshold, n_active_hA, numel(M.hA_idx));

subplot(2,1,1);
plot(M.T, f_est_hA, 'LineWidth', 2);
hold on;
% Mark phase regions
ymax = max(f_est_hA) * 1.1;
ymin = 0;
fill([0 500 500 0], [ymin ymin ymax ymax], 'b', 'FaceAlpha', 0.1, 'EdgeColor', 'none'); % Spont
fill([500 600 600 500], [ymin ymin ymax ymax], 'g', 'FaceAlpha', 0.1, 'EdgeColor', 'none'); % ON
fill([1100 1200 1200 1100], [ymin ymin ymax ymax], 'r', 'FaceAlpha', 0.1, 'EdgeColor', 'none'); % OFF
fill([1200 1700 1700 1200], [ymin ymin ymax ymax], 'c', 'FaceAlpha', 0.1, 'EdgeColor', 'none'); % Post-OFF
xline(500, 'k--', 'LineWidth', 1);
xline(600, 'k--', 'LineWidth', 1);
xline(1100, 'k--', 'LineWidth', 1);
xline(1200, 'k--', 'LineWidth', 1);
xline(1700, 'k--', 'LineWidth', 1);

% Highlight measurement windows
rectangle('Position', [win_fSp_start, ymin, win_fSp_end-win_fSp_start, ymax-ymin], 'EdgeColor', [0 0.4 0.8], 'LineWidth', 3, 'LineStyle', '-');
text((win_fSp_start+win_fSp_end)/2, ymax*0.95, 'fSp', 'FontSize', 12, 'FontWeight', 'bold', 'Color', [0 0.4 0.8], 'HorizontalAlignment', 'center');

rectangle('Position', [win_fP_start, ymin, win_fP_end-win_fP_start, ymax-ymin], 'EdgeColor', [1 0.5 0], 'LineWidth', 3, 'LineStyle', '-');
text((win_fP_start+win_fP_end)/2, ymax*0.95, 'fP', 'FontSize', 12, 'FontWeight', 'bold', 'Color', [1 0.5 0], 'HorizontalAlignment', 'center');

rectangle('Position', [win_fpostOFF_start, ymin, win_fpostOFF_end-win_fpostOFF_start, ymax-ymin], 'EdgeColor', [0 0.7 0.7], 'LineWidth', 3, 'LineStyle', '-');
text((win_fpostOFF_start+win_fpostOFF_end)/2, ymax*0.95, 'f_{post\_OFF}', 'FontSize', 10, 'FontWeight', 'bold', 'Color', [0 0.7 0.7], 'HorizontalAlignment', 'center');

xlabel('Time (ms)');
ylabel('Firing Rate (Hz)');
title(sprintf('Active HA Neurons Firing Rate (n=%d, threshold=%.1f Hz)', n_active_hA, active_threshold));
legend(sprintf('Active HA (n=%d)', n_active_hA), 'Spont', 'ON pulse', 'OFF pulse', 'Post-OFF', 'Location', 'best');
grid on;
axis([0 1700 ymin ymax]);

% Plot 2: Bar plot of frequencies
subplot(2,1,2);
phases = {'Spontaneous', 'Persistent (850ms)', 'Post-OFF (1450ms)'};
freqs = [S_BIS.f_spont, S_BIS.f_persistent, S_BIS.f_post_OFF];
colors = [0.2 0.8 1; 1 0.65 0; 0 1 1];
bar(1:3, freqs, 'FaceColor', 'flat', 'CData', colors);
hold on;
plot([0.5 3.5], [S_BIS.f_spont + 5, S_BIS.f_spont + 5], 'r--', 'LineWidth', 2, 'DisplayName', 'Persistent threshold (fSp+5)');
plot([0.5 3.5], [S_BIS.f_rest + 2.5, S_BIS.f_rest + 2.5], 'g--', 'LineWidth', 1.5, 'DisplayName', 'Spontaneous threshold (fRest+2.5)');
ylabel('Frequency (Hz)');
title('Frequency Comparison');
set(gca, 'XTickLabel', phases);
grid on;
legend('show');
ylim([0, max(freqs) * 1.2]);

% Add regime annotation
sgtitle(sprintf('Bistability regime (fSp=%.1f, fRest=%.1f)', S_BIS.f_spont, S_BIS.f_rest), ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', 'blue');

% Log to CSV
scriptDir = fileparts(mfilename('fullpath'));
projectDir = fileparts(scriptDir);
results_dir = fullfile(projectDir, 'results');
if ~exist(results_dir, 'dir'); mkdir(results_dir); end
csv_path = fullfile(results_dir, 'results_HA_bistability_oneshot.csv');
extra = struct('IFF', IFF, 'rho_EI', rho_EI);
BIS_HA_LOGGING(csv_path, S_BIS, extra);
fprintf('\nLogged one-shot bistability metrics to %s\n', csv_path);

function s = condstr(val)
    if val > 0.5
        s = 'YES';
    else
        s = 'NO';
    end
end

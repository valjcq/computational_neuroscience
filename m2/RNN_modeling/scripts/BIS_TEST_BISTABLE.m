%% BIS_TEST_BISTABLE
% Test detected bistable conditions from batch results with time-series visualization.
% Reads bistable parameter combinations from CSV and runs one-shot simulations.
clear; clc;

% Add paths
scriptDir = fileparts(mfilename('fullpath'));
rnnRoot = fileparts(scriptDir);
addpath(fullfile(rnnRoot, 'core'));
addpath(scriptDir);

%% ======================== CONFIGURATION ========================
% CSV file to read bistable conditions from
csv_path = fullfile(rnnRoot, 'results', 'rho_EI_5_IFF_1.10_zoom.csv');

% Bistability detection thresholds (same as in batch analysis)
thresh_persist = 5.0;    % fP > fSp + thresh_persist
thresh_recovery = 2.5;   % |f_post_OFF - fSp| <= thresh_recovery
thresh_saturated = 100;  % fP > thresh_saturated

% Simulation parameters
n = 500;                 % Network size
use_rolling_buffer = true;
use_single_precision = true;

% Maximum number of bistable conditions to test (set to Inf for all)
max_tests = 6;
%% ===============================================================

%% Load and filter bistable conditions
fprintf('Loading results from: %s\n', csv_path);
T = readtable(csv_path);
fprintf('Total rows: %d\n', height(T));
is_spontaneous = T.f_spont > 0;
is_persistent = T.f_persistent > (T.f_spont + thresh_persist);
is_recovered = abs(T.f_post_OFF - T.f_spont) <= thresh_recovery;
is_saturated = T.f_persistent > thresh_saturated;

% Bistable = spontaneous + persistent + recovered + not saturated
is_bistable = is_spontaneous & is_persistent & is_recovered & ~is_saturated;

bistable_idx = find(is_bistable);
n_bistable = length(bistable_idx);
fprintf('Found %d bistable conditions\n', n_bistable);

if n_bistable == 0
    warning('No bistable conditions found. Check thresholds or data.');
    return;
end

% Limit number of tests
n_tests = min(n_bistable, max_tests);
test_idx = bistable_idx(1:n_tests);

fprintf('\nTesting %d bistable conditions:\n', n_tests);
fprintf('%-5s %-8s %-8s %-10s %-10s %-10s %-10s\n', ...
    'Row', 'nhA', 'wha', 'IFF', 'rho_EI', 'fSp', 'fP');
fprintf('%s\n', repmat('-', 1, 70));
for i = 1:n_tests
    row = test_idx(i);
    fprintf('%-5d %-8d %-8.1f %-10.1f %-10.1f %-10.1f %-10.1f\n', ...
        row, T.nhA(row), T.wha(row), T.IFF(row), T.rho_EI(row), ...
        T.f_spont(row), T.f_persistent(row));
end

%% Run simulations and collect results
results = struct();
figure('Name', 'Bistable Conditions: Time Series', 'Position', [50 50 1400 800]);

% Determine subplot layout
n_cols = min(3, n_tests);
n_rows = ceil(n_tests / n_cols);

for i = 1:n_tests
    row = test_idx(i);
    
    nhA = T.nhA(row);
    wha = T.wha(row);
    IFF = T.IFF(row);
    rho_EI = T.rho_EI(row);

    
    fprintf('\n[%d/%d] Running: nhA=%d, wha=%.1f, IFF=%.2f, rho_EI=%.1f\n', i, n_tests, nhA, wha, IFF, rho_EI);
    
    M = struct();
    M = RNN_PARAMETERS(M, IFF, n);
    M.datatype = iif_local(use_single_precision, 'single', 'double');
    M.useRollingBuffer = use_rolling_buffer;
    M.bufferSteps = 50;
    M.rho_EI = rho_EI;
    M.spontOnly = false;
    M.hA_full_connectivity = false;
    
    M = RNN_INITIALIZATION(M);
    M = SPONT_HA_PARAMETERS(M, nhA, wha);
    M = SPONT_HA_APPLY(M);
    M = BIS_HA_SIM(M, 2, -2);
    M = RNN_ANALYSIS(M);
    S = BIS_HA_ANALYSIS(M);
    
    results(i).nhA = nhA;
    results(i).wha = wha;
    results(i).IFF = IFF;
    results(i).rho_EI = rho_EI;
    results(i).S = S;
    results(i).T = M.T;
    results(i).f_hA = mean(M.f_est(M.hA_idx, :), 1);
    results(i).f_rest = mean(M.f_est(setdiff(M.N_E, M.hA_idx), :), 1);
    
    % Plot time series
    subplot(n_rows, n_cols, i);
    hold on;
    
    % Shade protocol phases
    ymax = max(results(i).f_hA) * 1.15;
    ymin = 0;
    fill([0 500 500 0], [ymin ymin ymax ymax], 'b', 'FaceAlpha', 0.1, 'EdgeColor', 'none');
    fill([500 600 600 500], [ymin ymin ymax ymax], 'g', 'FaceAlpha', 0.2, 'EdgeColor', 'none');
    fill([600 1100 1100 600], [ymin ymin ymax ymax], 'y', 'FaceAlpha', 0.1, 'EdgeColor', 'none');
    fill([1100 1200 1200 1100], [ymin ymin ymax ymax], 'r', 'FaceAlpha', 0.2, 'EdgeColor', 'none');
    fill([1200 1700 1700 1200], [ymin ymin ymax ymax], 'c', 'FaceAlpha', 0.1, 'EdgeColor', 'none');
    
    % Plot firing rates
    plot(M.T, results(i).f_hA, 'b', 'LineWidth', 2, 'DisplayName', 'HA neurons');
    plot(M.T, results(i).f_rest, 'Color', [0.5 0.5 0.5], 'LineWidth', 1, 'DisplayName', 'Rest E');
    
    % Mark key frequencies (with warnings for missing values)
    if ~isnan(S.f_spont)
        yline(S.f_spont, 'b--', 'LineWidth', 1.5);
    else
        warning('Condition %d (nhA=%d, wha=%.1f): f_spont is NaN - no active HA neurons in spontaneous window', ...
            i, nhA, wha);
    end
    if ~isnan(S.f_persistent)
        yline(S.f_persistent, 'Color', [1 0.5 0], 'LineStyle', '--', 'LineWidth', 1.5);
    else
        warning('Condition %d (nhA=%d, wha=%.1f): f_persistent is NaN - no active HA neurons in persistent window', ...
            i, nhA, wha);
    end
    if ~isnan(S.f_post_OFF)
        yline(S.f_post_OFF, 'c--', 'LineWidth', 1.5);
    else
        warning('Condition %d (nhA=%d, wha=%.1f): f_post_OFF is NaN - no active HA neurons in post-OFF window', ...
            i, nhA, wha);
    end
    
    xlabel('Time (ms)');
    ylabel('Firing Rate (Hz)');
    title(sprintf('n_{hA}=%d, w_{hA}=%.1f', nhA, wha), 'FontSize', 11);
    
    % Add frequency annotations
    if ~isnan(S.f_spont)
        text(1650, S.f_spont, sprintf('fSp=%.0f', S.f_spont), 'FontSize', 8, 'Color', 'b');
    end
    if ~isnan(S.f_persistent)
        text(1650, S.f_persistent, sprintf('fP=%.0f', S.f_persistent), 'FontSize', 8, 'Color', [1 0.5 0]);
    end
    
    xlim([0 1700]);
    ylim([ymin ymax]);
    grid on;
    
    % Regime status
    if S.spontaneous_detected > 0.5 && S.persistent_detected > 0.5 && S.off_recovery > 0.5 && S.saturated < 0.5
        text(50, ymax*0.9, '✓ BISTABLE', 'FontSize', 10, 'FontWeight', 'bold', 'Color', [0 0.6 0]);
    else
        text(50, ymax*0.9, '✗ Not bistable', 'FontSize', 10, 'Color', [0.8 0 0]);
    end
end

% Add legend to first subplot
subplot(n_rows, n_cols, 1);
legend('Spont', 'ON pulse', 'Wait', 'OFF pulse', 'Post-OFF', 'HA', 'Rest E', 'Location', 'northeast');

sgtitle('Bistable Conditions from Batch Results', 'FontSize', 14, 'FontWeight', 'bold');

% Save figure
figPath = fullfile(rnnRoot, 'latex', 'figs', 'bistable', 'bis_check_graphs.png');
saveas(gcf, figPath);
fprintf('Figure saved to: %s\n', figPath);

%% Summary figure: Compare all conditions
figure('Name', 'Bistable Conditions: Frequency Comparison', 'Position', [100 100 1000 500]);

% Prepare data for bar plot
nhA_labels = arrayfun(@(x) sprintf('n=%d,w=%.1f', x.nhA, x.wha), results, 'UniformOutput', false);
fSp_vals = arrayfun(@(x) x.S.f_spont, results);
fP_vals = arrayfun(@(x) x.S.f_persistent, results);
fPostOFF_vals = arrayfun(@(x) x.S.f_post_OFF, results);

nan_mask_sp = isnan(fSp_vals);
nan_mask_p = isnan(fP_vals);
nan_mask_off = isnan(fPostOFF_vals);
if any(nan_mask_sp)
    warning('f_spont is NaN for %d condition(s): %s', sum(nan_mask_sp), ...
        strjoin(nhA_labels(nan_mask_sp), ', '));
end
if any(nan_mask_p)
    warning('f_persistent is NaN for %d condition(s): %s', sum(nan_mask_p), ...
        strjoin(nhA_labels(nan_mask_p), ', '));
end
if any(nan_mask_off)
    warning('f_post_OFF is NaN for %d condition(s): %s', sum(nan_mask_off), ...
        strjoin(nhA_labels(nan_mask_off), ', '));
end

% Replace NaN with 0 for plotting (will show as missing bars)
fSp_vals_plot = fSp_vals;
fP_vals_plot = fP_vals;
fPostOFF_vals_plot = fPostOFF_vals;
fSp_vals_plot(nan_mask_sp) = 0;
fP_vals_plot(nan_mask_p) = 0;
fPostOFF_vals_plot(nan_mask_off) = 0;

subplot(1,2,1);
bar_data = [fSp_vals_plot; fP_vals_plot; fPostOFF_vals_plot]';
b = bar(bar_data);
b(1).FaceColor = [0.2 0.6 1];
b(2).FaceColor = [1 0.5 0];
b(3).FaceColor = [0 0.8 0.8];
hold on;

% Mark NaN values with red X
ymax_bar = max(bar_data(:)) * 1.1;
for i = 1:n_tests
    if nan_mask_sp(i)
        plot(i-0.22, ymax_bar*0.05, 'rx', 'MarkerSize', 12, 'LineWidth', 2);
    end
    if nan_mask_p(i)
        plot(i, ymax_bar*0.05, 'rx', 'MarkerSize', 12, 'LineWidth', 2);
    end
    if nan_mask_off(i)
        plot(i+0.22, ymax_bar*0.05, 'rx', 'MarkerSize', 12, 'LineWidth', 2);
    end
end

set(gca, 'XTickLabel', nhA_labels, 'XTickLabelRotation', 45);
ylabel('Frequency (Hz)');
legend('f_{spont}', 'f_{persist}', 'f_{post-OFF}', 'Location', 'best');
title('Frequency Comparison (Red X = NaN)');
grid on;

subplot(1,2,2);
% Bistability metrics (handle NaN values)
delta_persist = fP_vals - fSp_vals;
delta_recovery = abs(fPostOFF_vals - fSp_vals);

% Replace NaN with 0 for plotting
delta_persist_plot = delta_persist;
delta_recovery_plot = delta_recovery;
nan_mask_delta = isnan(delta_persist) | isnan(delta_recovery);
delta_persist_plot(isnan(delta_persist_plot)) = 0;
delta_recovery_plot(isnan(delta_recovery_plot)) = 0;

yyaxis left;
bar(1:n_tests, delta_persist_plot, 0.4, 'FaceColor', [1 0.5 0]);
hold on;
yline(thresh_persist, 'r--', 'LineWidth', 2);
ylabel('\Delta f_{persist} = f_P - f_{Sp} (Hz)');
max_delta_persist = max(delta_persist_plot(~isnan(delta_persist)));
if isempty(max_delta_persist) || max_delta_persist == 0
    ylim([0 10]);
else
    ylim([0 max_delta_persist*1.3]);
end

yyaxis right;
bar((1:n_tests)+0.4, delta_recovery_plot, 0.4, 'FaceColor', [0 0.8 0.8]);
yline(thresh_recovery, 'c--', 'LineWidth', 2);
ylabel('|\Delta f_{recovery}| = |f_{post-OFF} - f_{Sp}| (Hz)');
max_delta_recovery = max(delta_recovery_plot(~isnan(delta_recovery)));
if isempty(max_delta_recovery)
    ylim([0 max(thresh_recovery*2, 5)]);
else
    ylim([0 max(max_delta_recovery, thresh_recovery)*2]);
end

% Mark NaN conditions with red X
for i = 1:n_tests
    if nan_mask_delta(i)
        yyaxis left;
        plot(i, 0.5, 'rx', 'MarkerSize', 12, 'LineWidth', 2);
    end
end

set(gca, 'XTick', 1:n_tests, 'XTickLabel', nhA_labels, 'XTickLabelRotation', 45);
legend('\Delta persist', 'Threshold (5 Hz)', '\Delta recovery', 'Threshold (2.5 Hz)', 'Location', 'best');
title('Bistability Metrics (Red X = NaN)');
grid on;

sgtitle('Bistability Analysis Summary', 'FontSize', 14, 'FontWeight', 'bold');

%% Print summary
fprintf('\n');
fprintf('====== BISTABILITY TEST SUMMARY ======\n');
fprintf('%-20s %-8s %-8s %-8s %-10s\n', 'Condition', 'fSp', 'fP', 'fPost', 'Status');
fprintf('%s\n', repmat('-', 1, 60));
for i = 1:n_tests
    S = results(i).S;
    if S.spontaneous_detected > 0.5 && S.persistent_detected > 0.5 && S.off_recovery > 0.5 && S.saturated < 0.5
        status = '✓ BISTABLE';
    else
        status = '✗ Failed';
    end
    fprintf('n=%d, w=%.1f         %-8.1f %-8.1f %-8.1f %s\n', ...
        results(i).nhA, results(i).wha, S.f_spont, S.f_persistent, S.f_post_OFF, status);
end
fprintf('======================================\n');

%% Helper function
function out = iif_local(cond, a, b)
    if cond, out = a; else, out = b; end
end

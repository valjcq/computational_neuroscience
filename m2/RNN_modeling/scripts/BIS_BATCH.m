% ========================================================================
% BIS_BATCH_OPTIMIZED.m
% Optimized version with single precision for memory efficiency
% Replace BIS_BATCH.m with this version for 50% RAM savings
% ========================================================================

clear; clc;
tic;

%% --- Global simulation settings ---
IFF = 1.10;         % feed-forward input (uA/cm^2)
rho_EI = 5.0;      % Reduced EI balance (weaker inhibition for bistability)

%% --- Mode toggle ---
spontOnly = false; % if true, run spontaneous-only (no pulses) using BIS pipeline
n_trials = 1;     % number of trials per condition to average (reduces randomness)

%% --- MEMORY OPTIMIZATION FLAGS ---
use_single_precision = true;   % 50% RAM savings
use_rolling_buffer = true;     % Path B: synaptic state rolling buffer
bufferSteps = 2;               % Rolling window length (timesteps)
fprintf('=== OPTIMIZATION STATUS ===\n');
fprintf('Single precision: %s\n', iif(use_single_precision, 'ENABLED (50%% RAM savings)', 'DISABLED'));
fprintf('Rolling buffer:  %s (K=%d)\n', iif(use_rolling_buffer, 'ENABLED', 'DISABLED'), bufferSteps);
fprintf('Spontaneous-only mode: %s\n', iif(spontOnly, 'ENABLED (no pulses)', 'DISABLED (bistability protocol)'));
fprintf('Trials per condition: %d\n', n_trials);
fprintf('============================\n\n');

%% --- Parameter ranges (CORRECTED for bistability) ---
n_neurons = 500; % total number of neurons
n_neurons_E = round(0.8 * n_neurons);

% MISSING VALUES FOR rho_EI=5.0 to match rho_EI=4.0 dataset
list_nhA = [161]; % assembly sizes to test (missing from rho_EI_5)
fprintf('Assembly sizes to test (nhA): '); disp(list_nhA);

% SCALING FACTORS for intra-assembly weights (1=baseline, 2=2x stronger, etc.)
% Use values > 0.1 to trigger scaling mode in SPONT_HA_APPLY
list_wha = [1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5]; 

n_nhA = numel(list_nhA);
n_wha = numel(list_wha);

n_loops = n_nhA * n_wha;

%% --- Output CSV ---
scriptDir = fileparts(mfilename('fullpath'));
if isfolder(fullfile(fileparts(scriptDir), 'results'))
    projectDir = fileparts(scriptDir);
    results_dir = fullfile(projectDir, 'results');
else
    if exist('results', 'dir')
        results_dir = fullfile(pwd, 'results');
    else
        results_dir = fullfile(fileparts(fileparts(scriptDir)), 'results');
    end
end
if ~exist(results_dir, 'dir'); mkdir(results_dir); end
csv_path = fullfile(results_dir, sprintf('rho_EI_%.0f_IFF_%.2f.csv', rho_EI, IFF));

%% --- Inspect existing CSV to skip completed combos ---
existingRows = table();
if exist(csv_path, 'file')
    existingRows = readtable(csv_path);
end

already_done = @(nhA, wha) combo_exists(existingRows, nhA, wha, IFF, rho_EI);

% count how many runs are needed
todo = 0;
for i = 1:n_nhA
    for j = 1:n_wha
        if ~already_done(list_nhA(i), list_wha(j))
            todo = todo + 1;
        end
    end
end

if spontOnly
    fprintf('Starting HA spontaneous-only batch with %d total combos; %d already in CSV; %d to run...\n', ...
        n_loops, height(existingRows), todo);
    fprintf('Parameters: IFF=%.2f, rho_EI=%.2f\n', IFF, rho_EI);
else
    fprintf('Starting HA bistability batch with %d total combos; %d already in CSV; %d to run...\n', ...
        n_loops, height(existingRows), todo);
    fprintf('Parameters: IFF=%.2f, rho_EI=%.2f (reduced inhibition for bistability)\n', IFF, rho_EI);
end

%% --- Progress trackers ---
loop_count = 0;
last_msg = '';

%% --- Batch loop ---
for i = 1:n_nhA
    nhA = list_nhA(i);
    for j = 1:n_wha
        wha = list_wha(j);

        % Skip if already done
        if already_done(nhA, wha)
            continue;
        end

        % --- Run multiple trials and average results ---
        f_spont_trials = zeros(1, n_trials);
        f_persistent_trials = zeros(1, n_trials);
        f_post_OFF_trials = zeros(1, n_trials);
        f_rest_trials = zeros(1, n_trials);
        spontaneous_detected_trials = zeros(1, n_trials);
        persistent_detected_trials = zeros(1, n_trials);
        off_recovery_trials = zeros(1, n_trials);
        saturated_trials = zeros(1, n_trials);
        
        for trial = 1:n_trials
            
            % --- Simulation steps (OPTIMIZED) ---
            M = struct();
            
            % Parameters
            M.verbose = false; % suppress per-iteration core prints to keep progress on one line
            M = RNN_PARAMETERS(M, IFF, n_neurons);
            % Precision & rolling buffer flags
            M.datatype = iif(use_single_precision, 'single', 'double');
            M.useRollingBuffer = use_rolling_buffer;
            M.bufferSteps = bufferSteps;
            M.rho_EI = rho_EI; % override EI balance
            M.hA_full_connectivity = true;  % Make assembly fully connected
            M.spontOnly = spontOnly; % toggle: spont-only mode
            M.init_use_last_spike = true;  % Use last-spike initialization
            % Initialization
            M = RNN_INITIALIZATION(M);
            
            M = SPONT_HA_PARAMETERS(M, nhA, wha);
            M = SPONT_HA_APPLY(M);
            M = BIS_HA_SIM(M, 2, -2); % pulses skipped internally if spontOnly
            M = RNN_ANALYSIS(M);
            S_BIS = BIS_HA_ANALYSIS(M);
            
            % Store trial results
            f_spont_trials(trial) = S_BIS.f_spont;
            f_persistent_trials(trial) = S_BIS.f_persistent;
            f_post_OFF_trials(trial) = S_BIS.f_post_OFF;
            f_rest_trials(trial) = S_BIS.f_rest;
            spontaneous_detected_trials(trial) = S_BIS.spontaneous_detected;
            persistent_detected_trials(trial) = S_BIS.persistent_detected;
            off_recovery_trials(trial) = S_BIS.off_recovery;
            saturated_trials(trial) = S_BIS.saturated;
        end
        
        % --- Average results across trials ---
        S_BIS_avg = struct();
        S_BIS_avg.n_hA = nhA;
        S_BIS_avg.w_hA = wha;
        S_BIS_avg.f_spont = mean(f_spont_trials, 'omitnan');
        S_BIS_avg.f_persistent = mean(f_persistent_trials, 'omitnan');
        S_BIS_avg.f_post_OFF = mean(f_post_OFF_trials, 'omitnan');
        S_BIS_avg.f_rest = mean(f_rest_trials, 'omitnan');
        S_BIS_avg.spontaneous_detected = mean(spontaneous_detected_trials, 'omitnan');
        S_BIS_avg.persistent_detected = mean(persistent_detected_trials, 'omitnan');
        S_BIS_avg.off_recovery = mean(off_recovery_trials, 'omitnan');
        S_BIS_avg.saturated = mean(saturated_trials, 'omitnan');

        % --- Log averaged results ---
        extra = struct('IFF', IFF, 'rho_EI', rho_EI);
        BIS_HA_LOGGING(csv_path, S_BIS_avg, extra);

        % --- Progress bar ---
        loop_count = loop_count + 1;
        elapsed = toc;
        avg_time = elapsed / loop_count;
        eta = avg_time * (todo - loop_count);
        minutes = floor(eta / 60);
        seconds = eta - minutes * 60;
        
        % Progress bar: only percent and ETA
        msg = sprintf('Progress: %5.1f%%  (%d/%d) | %d trials/cond | ETA: %d min %.1f sec', ...
            100*loop_count/todo, loop_count, todo, n_trials, minutes, seconds);
        fprintf(repmat('\b', 1, length(last_msg)));
        fprintf('%s', msg);
        last_msg = msg;

        % Clear for next iteration
        clear M S_BIS;
    end
end

if spontOnly
    fprintf('\n\nAll HA spontaneous-only simulations completed in %.1f seconds.\n', toc);
else
    fprintf('\n\nAll HA bistability simulations completed in %.1f seconds.\n', toc);
end
fprintf('Results saved to: %s\n', csv_path);

if use_single_precision
    fprintf('\nOptimization Status: ENABLED\n');
    fprintf('Expected RAM reduction: ~50%% vs double precision\n');
end

%% ========================================================================

function exists = combo_exists(tbl, nhA, wha, IFF, rho_EI)
    if isempty(tbl) || height(tbl) == 0
        exists = false;
        return;
    end
    % Column names from BIS_HA_LOGGING.m: nhA, wha, IFF, rho_EI
    exists = any(tbl.nhA == nhA & ...
                 tbl.wha == wha & ...
                 tbl.IFF == IFF & ...
                 tbl.rho_EI == rho_EI);
end

function out = iif(condition, true_val, false_val)
    % Inline if-else helper
    if condition
        out = true_val;
    else
        out = false_val;
    end
end

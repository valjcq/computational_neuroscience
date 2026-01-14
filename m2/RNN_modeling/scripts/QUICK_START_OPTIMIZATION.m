% ========================================================================
% QUICK_START_OPTIMIZATION.m
% Quick test: Compare memory usage between original and optimized scripts
% Run this to measure RAM savings on your system
% ========================================================================

clear; clc;

fprintf('\n=== RNN Memory Optimization Benchmark ===\n\n');

% Test parameters
n_neurons_list = [500, 1000, 2000];
use_single_list = [false, true];

results = table();

for n_neurons = n_neurons_list
    for use_single = use_single_list
        
        fprintf('Testing: N=%d neurons, datatype=%s...', n_neurons, ...
            iif(use_single, 'single', 'double'));
        
        M_before = memory();
        mem_before = (M_before.MaxPossibleArrayBytes - M_before.MemAvailableAllArrays) / 1e9;
        
        M = struct();
        M = RNN_PARAMETERS_OPTIMIZED(M, 1.1, n_neurons, use_single);
        M = RNN_INITIALIZATION_OPTIMIZED(M);
        
        M_after = memory();
        mem_after = (M_after.MaxPossibleArrayBytes - M_after.MemAvailableAllArrays) / 1e9;
        struct_info = whos('M');
        struct_mb = struct_info.bytes / 1e6;
        
        % Store result
        datatype = iif(use_single, 'single', 'double');
        results = [results; {n_neurons, datatype, struct_mb, mem_before, mem_after}];
        
        fprintf(' OK (M = %.1f MB)\n', struct_mb);
        
        % Clean up
        clear M;
    end
end

results.Properties.VariableNames = {'N_neurons', 'Datatype', 'M_Size_MB', 'RAM_Before_GB', 'RAM_After_GB'};

disp(results);
fprintf('\n=== Memory Savings Summary ===\n');
for n_neurons = n_neurons_list
    rows_double = results(results.N_neurons == n_neurons & strcmp(results.Datatype, 'double'), :);
    rows_single = results(results.N_neurons == n_neurons & strcmp(results.Datatype, 'single'), :);
    
    if ~isempty(rows_double) && ~isempty(rows_single)
        saving_pct = 100 * (1 - rows_single.M_Size_MB / rows_double.M_Size_MB);
        fprintf('N=%d: %.0f%% RAM savings using single precision (%.1f MB -> %.1f MB)\n', ...
            n_neurons, saving_pct, rows_double.M_Size_MB, rows_single.M_Size_MB);
    end
end

fprintf('\n=== Recommendations ===\n');
fprintf('If you are hitting overflow with N > 2000:\n');
fprintf('  1. Use RNN_PARAMETERS_OPTIMIZED and RNN_INITIALIZATION_OPTIMIZED\n');
fprintf('  2. Call with use_single=true parameter (default)\n');
fprintf('  3. This gives ~50%% RAM savings\n');
fprintf('\nExample usage:\n');
fprintf('  M = struct();\n');
fprintf('  M = RNN_PARAMETERS_OPTIMIZED(M, 1.1, 3000, true);  %% use_single=true\n');
fprintf('  M = RNN_INITIALIZATION_OPTIMIZED(M);\n');
fprintf('  M = RNN_SIMULATION(M);  %% original unchanged\n');
fprintf('  M = RNN_ANALYSIS(M);    %% original unchanged\n');

function out = iif(condition, true_val, false_val)
    if condition
        out = true_val;
    else
        out = false_val;
    end
end

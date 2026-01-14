% VERIFY_ROLLING_BUFFER.m
% Compare outputs with and without rolling buffer on the same parameters/seed.
% Uses small N to keep memory modest and verifies metric differences.

clear; clc;
IFF = 1.1;
rho_EI = 4.0;
seed = 42;
n_neurons = 100;
nhA = 50; wha = 2.0; selectionStrategy = 'deterministic';

fprintf('Running verification with N=%d, nhA=%d, wha=%.1f, seed=%d\n', n_neurons, nhA, wha, seed);

% --- Baseline: no rolling buffer ---
rng(seed); % ensure identical random initial conditions/connectivity
M0 = struct();
M0 = RNN_PARAMETERS(M0, IFF, n_neurons);
M0.datatype = 'single';        % match precision to avoid differences
M0.useRollingBuffer = false;
M0.rho_EI = rho_EI;
M0 = RNN_INITIALIZATION(M0);
M0 = SPONT_HA_PARAMETERS(M0, nhA, wha, selectionStrategy, seed);
M0 = SPONT_HA_APPLY(M0);
rng(seed); % ensure identical random draws inside BIS_HA_SIM reinit
M0 = BIS_HA_SIM(M0, 2, -2);
M0 = RNN_ANALYSIS(M0);
S0 = BIS_HA_ANALYSIS(M0);

% --- Rolling buffer enabled ---
rng(seed); % reset RNG to same state for fair comparison
M1 = struct();
M1 = RNN_PARAMETERS(M1, IFF, n_neurons);
M1.datatype = 'single';
M1.useRollingBuffer = true;
M1.bufferSteps = 2;
M1.rho_EI = rho_EI;
M1 = RNN_INITIALIZATION(M1);
M1 = SPONT_HA_PARAMETERS(M1, nhA, wha, selectionStrategy, seed);
M1 = SPONT_HA_APPLY(M1);
rng(seed); % ensure identical random draws inside BIS_HA_SIM reinit
M1 = BIS_HA_SIM(M1, 2, -2);
M1 = RNN_ANALYSIS(M1);
S1 = BIS_HA_ANALYSIS(M1);

% --- Compare metrics (bistability protocol) ---
metrics = {
    'f_spont', S0.f_spont, S1.f_spont;
    'f_persistent', S0.f_persistent, S1.f_persistent;
    'f_post_OFF', S0.f_post_OFF, S1.f_post_OFF;
    'f_rest', S0.f_rest, S1.f_rest;
    'spontaneous_detected', S0.spontaneous_detected, S1.spontaneous_detected;
    'persistent_detected', S0.persistent_detected, S1.persistent_detected;
    'off_recovery', S0.off_recovery, S1.off_recovery;
    'saturated', S0.saturated, S1.saturated;
};

fprintf('\n=== Verification: Rolling Buffer vs Baseline ===\n');
for i = 1:size(metrics,1)
    name = metrics{i,1};
    a = metrics{i,2}; b = metrics{i,3};
    diff = abs(a - b);
    denom = max(1e-9, max(abs(a), abs(b))); % robust relative difference
    rel = diff / denom;
    if ismember(name, {'spontaneous_detected','persistent_detected','off_recovery','saturated'})
        fprintf('%-16s  base=%3d       roll=%3d       | equal=%d\n', name, a, b, a==b);
    else
        fprintf('%-16s  base=%8.4f  roll=%8.4f  | abs=%8.6f  rel=%8.6f\n', name, a, b, diff, rel);
    end
end

% --- Memory estimate ---
mem0 = whos('M0'); mem1 = whos('M1');
fprintf('\nStruct sizes: base=%.1f MB, rolling=%.1f MB\n', mem0.bytes/1e6, mem1.bytes/1e6);

fprintf('\nDone.\n');

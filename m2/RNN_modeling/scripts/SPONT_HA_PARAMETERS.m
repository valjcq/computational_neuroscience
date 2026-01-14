function M = SPONT_HA_PARAMETERS(M, n_hA, w_hA)
% SPONT_HA_PARAMETERS
% Configure Hebbian Assembly parameters without modifying core scripts.
% - n_hA: number of neurons in the assembly (subset of excitatory by default)
% - w_hA: intra-assembly synaptic scaling factor (>=1 recommended)
% - selectionStrategy: 'deterministic' (default) or 'random'
% - seed: RNG seed used when selectionStrategy is 'random'

    % Ensure n_hA is integer to avoid indexing warnings
    n_hA = round(n_hA);

    if nargin < 3
        error('SPONT_HA_PARAMETERS requires at least n_hA and w_hA');
    end

    % Bound and store assembly size and scaling
    n_hA = max(0, min(n_hA, M.n_E));
    M.n_hA = n_hA;
    M.w_hA = w_hA;

    % deterministic: take first n_hA excitatory neurons
    if n_hA > 0
        M.hA_idx = M.N_E(1:n_hA);
    else
        M.hA_idx = [];
    end
end

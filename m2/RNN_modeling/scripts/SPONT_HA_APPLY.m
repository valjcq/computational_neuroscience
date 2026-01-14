function M = SPONT_HA_APPLY(M)
% SPONT_HA_APPLY
% Apply Hebbian Assembly (HA) weights to the synaptic matrix M.W
% 
% w_hA is a MULTIPLIER of the network mean weight (M.w_mean):
%   - w_hA = 1 → intra-HA weight = network mean (no change)
%   - w_hA = 2 → intra-HA weight = 2x network mean
%   - w_hA = 5 → intra-HA weight = 5x network mean
%   Typical range: [0, 5] (in units of μw)
%
% w_hA_std controls the standard deviation of intra-HA weights:
%   - w_hA_std = 0 → uniform weights (zero variance, original behavior)
%   - w_hA_std = 0.5 → std = 0.5 * mean weight (moderate variance)
%   - w_hA_std = 1.0 → std = 1.0 * mean weight (high variance)
%   Default: 0 (uniform, for reliable transmission)
%
% Sparsity structure is preserved (no new connections created).

    if ~isfield(M, 'hA_idx') || isempty(M.hA_idx)
        return; % nothing to do
    end
    if ~isfield(M, 'w_hA') || isempty(M.w_hA)
        return; % nothing to do
    end
    
    % Default: zero variance (uniform weights)
    if ~isfield(M, 'w_hA_std') || isempty(M.w_hA_std)
        M.w_hA_std = 0;
    end

    idx = M.hA_idx;

    W_hA = M.W(idx, idx);
    
    W_hA = W_hA - diag(diag(W_hA));
    existing_mask = (W_hA ~= 0);
    
    if ~any(existing_mask(:))
        return; % no existing synapses to scale
    end
    
    % Target mean weight = w_hA * network mean weight
    target_mean = M.w_hA * M.w_mean;

    target_std = M.w_hA_std * M.w_mean;  % std as fraction of mean
    
    n_synapses = sum(existing_mask(:));
    
    if target_std == 0
        % Uniform weights (zero variance)
        weights = target_mean * ones(n_synapses, 1, M.datatype);
    else
        fprintf('Applying HA weights with mean %.4f and std %.4f\n', target_mean, target_std);
        % Gaussian distribution, clipped to ensure positive weights
        weights = target_mean + target_std * randn(n_synapses, 1, M.datatype);
        weights = max(weights, 0);  % no negative weights
    end
    
    % Apply weights to existing synapses
    W_hA_new = zeros(size(W_hA), M.datatype);
    W_hA_new(existing_mask) = weights;
    
    % Write back to main matrix
    M.W(idx, idx) = W_hA_new;

    % Recompute E/I extracted matrices for downstream use
    M.W_E = M.W(M.N_E, M.N);
    M.W_I = M.W(M.N_I, M.N);
end

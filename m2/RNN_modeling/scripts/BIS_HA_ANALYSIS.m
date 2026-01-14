function S_BIS = BIS_HA_ANALYSIS(M)
% BIS_HA_ANALYSIS
% Extract frequencies and regime classification for bistability protocol.
% Measurement windows aligned with FIGURES_PLAN.md and BIS_HA_SIM:
%   - Spontaneous (fSp): 250-420 ms (late baseline)
%   - Persistent (fP): 850-1020 ms (post-ON, around 850 ms check)
%   - Recovery (fpost_OFF): 1450-1620 ms (post-OFF, around 1450 ms check)
%
% Criteria (FIGURES_PLAN.md):
%   - Spontaneous similarity: fSp < fRest + 2.5 Hz
%   - Persistent elevation: fP > fSp + 5 Hz
%   - OFF recovery: |fpost_OFF - fSp| <= 2.5 Hz
%   - Saturation: fP > 100 Hz
%   - Active neuron cutoff: f > 0.5 Hz in window

    if ~isfield(M, 'hA_idx') || isempty(M.hA_idx)
        hA_idx = [];
    else
        hA_idx = M.hA_idx(:)';
    end

    all_idx = M.N;
    if ~isempty(hA_idx)
        rest_idx = setdiff(all_idx, hA_idx);
    else
        rest_idx = all_idx;
    end

    % If spontaneous-only mode, compute only spontaneous/rest metrics
    if isfield(M,'spontOnly') && M.spontOnly
        % Spontaneous: 250-450 ms
        k_spont_start = round(250 / M.dt);
        k_spont_end = round(450 / M.dt);

        % Determine ACTIVE neurons based on OVERALL simulation
        active_threshold = 0.5;  % Hz
        if ~isempty(hA_idx)
            mean_f_per_hA = mean(M.f_est(hA_idx, :), 2);
            active_hA_mask = mean_f_per_hA > active_threshold;
            active_hA_idx = hA_idx(active_hA_mask);
        else
            active_hA_idx = [];
        end
        
        rest_E_idx = intersect(M.N_E, rest_idx);
        if ~isempty(rest_E_idx)
            mean_f_per_rest = mean(M.f_est(rest_E_idx, :), 2);
            active_rest_mask = mean_f_per_rest > active_threshold;
            active_rest_idx = rest_E_idx(active_rest_mask);
        else
            active_rest_idx = [];
        end

        f_spont = compute_freq_window(M, active_hA_idx, k_spont_start, k_spont_end);
        f_rest = compute_freq_window(M, active_rest_idx, k_spont_start, k_spont_end);

        S_BIS = struct();
        S_BIS.n_hA = getfield_safe(M, 'n_hA', numel(hA_idx));
        S_BIS.w_hA = getfield_safe(M, 'w_hA', NaN);
        S_BIS.f_spont = f_spont;
        S_BIS.f_persistent = NaN;
        S_BIS.f_post_OFF = NaN;
        S_BIS.f_rest = f_rest;
        S_BIS.spontaneous_detected = double(f_spont < (f_rest + 2.5) & f_spont >= 0);
        S_BIS.persistent_detected = NaN;
        S_BIS.off_recovery = NaN;
        S_BIS.saturated = NaN;
        return;
    end

    % Measurement windows based on FIGURES_PLAN.md and BIS_HA_SIM specification
    % Spontaneous: 250-420 ms
    k_spont_start = round(250 / M.dt);
    k_spont_end = round(419 / M.dt);
    
    % Persistent: 850-1020 ms
    k_persist_start = round(850 / M.dt);
    k_persist_end = round(1019 / M.dt);
    
    % Recovery: 1450-1620 ms
    k_recovery_start = round(1450 / M.dt);
    k_recovery_end = round(1619 / M.dt);

    % Determine ACTIVE neurons based on OVERALL simulation (not per-window)
    % This matches the graph display in BIS_ONE_SHOT
    active_threshold = 0.5;  % Hz
    if ~isempty(hA_idx)
        mean_f_per_hA = mean(M.f_est(hA_idx, :), 2);  % mean over entire simulation
        active_hA_mask = mean_f_per_hA > active_threshold;
        active_hA_idx = hA_idx(active_hA_mask);
    else
        active_hA_idx = [];
    end
    
    % Same for rest neurons
    rest_E_idx = intersect(M.N_E, rest_idx);
    if ~isempty(rest_E_idx)
        mean_f_per_rest = mean(M.f_est(rest_E_idx, :), 2);
        active_rest_mask = mean_f_per_rest > active_threshold;
        active_rest_idx = rest_E_idx(active_rest_mask);
    else
        active_rest_idx = [];
    end

    f_spont = compute_freq_window(M, active_hA_idx, k_spont_start, k_spont_end);
    f_persistent = compute_freq_window(M, active_hA_idx, k_persist_start, k_persist_end);
    f_post_OFF = compute_freq_window(M, active_hA_idx, k_recovery_start, k_recovery_end);

    % Rest (non-HA excitatory) spontaneous frequency for similarity criterion
    f_rest = compute_freq_window(M, active_rest_idx, k_spont_start, k_spont_end);

    % Bistability detection: fP > fSp + 5Hz (FIGURES_PLAN.md criterion)
    persistent_detected = double(f_persistent > (f_spont + 5.0));

    % Spontaneous similarity: fSp < fRest + 2.5 Hz (FIGURES_PLAN.md criterion)
    spontaneous_detected = double(f_spont < (f_rest + 2.5) & f_spont >= 0);

    % OFF recovery: |fpost_OFF - fSp| <= 2.5 Hz (FIGURES_PLAN.md criterion)
    off_recovery = double(abs(f_post_OFF - f_spont) <= 2.5);

    % Saturation: fP > 100Hz (FIGURES_PLAN.md criterion)
    saturated = double(f_persistent > 100.0);

    % Pack results
    S_BIS = struct();
    S_BIS.n_hA = getfield_safe(M, 'n_hA', numel(hA_idx));
    S_BIS.w_hA = getfield_safe(M, 'w_hA', NaN);
    S_BIS.f_spont = f_spont;
    S_BIS.f_persistent = f_persistent;
    S_BIS.f_post_OFF = f_post_OFF;
    S_BIS.f_rest = f_rest;
    S_BIS.spontaneous_detected = spontaneous_detected;
    S_BIS.persistent_detected = persistent_detected;
    S_BIS.off_recovery = off_recovery;
    S_BIS.saturated = saturated;
end

function f_mean = compute_freq_active(M, neuron_idx, k_start, k_end)
    % Helper: compute firing rate for a set of neurons in a time window
    % with per-window active filtering (legacy, kept for compatibility)
    if isempty(neuron_idx)
        f_mean = NaN;
        return;
    end
    f_est_window = mean(M.f_est(neuron_idx, k_start:k_end), 2);
    active_mask = f_est_window > 0.5; % active if f > 0.5 Hz
    if any(active_mask)
        f_mean = mean(f_est_window(active_mask));
    else
        f_mean = 0;
    end
end

function f_mean = compute_freq_window(M, neuron_idx, k_start, k_end)
    % Helper: compute mean firing rate for pre-filtered neurons in a time window
    % (active filtering already done before calling this function)
    if isempty(neuron_idx)
        f_mean = NaN;
        return;
    end
    f_est_window = mean(M.f_est(neuron_idx, k_start:k_end), 2);
    f_mean = mean(f_est_window);
end

function val = getfield_safe(S, name, default)
    if isfield(S, name)
        val = S.(name);
    else
        val = default;
    end
end

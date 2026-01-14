function M = BIS_HA_SIM(M, I_ON_factor, I_OFF_factor)
% BIS_HA_SIM
% Extended simulation with ON and OFF pulses to HA neurons.
% Protocol (1700ms):
%   0-500ms: Spontaneous (baseline) - all neurons receive I_FF
%   500-600ms: ON pulse - HA neurons receive I_ON_factor * I_FF, non-HA stay at I_FF
%   600-1100ms: Wait (recovery period) - all neurons receive I_FF
%   1100-1200ms: OFF pulse - HA neurons receive I_OFF_factor * I_FF, non-HA stay at I_FF
%   1200-1700ms: Post-OFF recovery - all neurons receive I_FF
%
% IMPORTANT: During ON and OFF pulses, only HA neurons are stimulated.
% Non-HA neurons always receive the baseline feedforward current I_FF.
%
% - I_ON_factor: scaling for ON pulse (default 2, meaning HA gets 2*IFF)
% - I_OFF_factor: scaling for OFF pulse (default -2, meaning HA gets -2*IFF)

    arguments
        M struct
        I_ON_factor (1,1) double = 2
        I_OFF_factor (1,1) double = -2
    end

    if M.t_max < 1700
        M.t_max = 1700; % ensure sufficient time for protocol
        M.T = (0:M.dt:M.t_max-M.dt);
        M.n_t = length(M.T);
        % Reinitialize voltage and spike arrays to match new size (respect datatype)
        M.V = zeros(M.n, M.n_t, M.datatype);
        M.is_AP = zeros(M.n, M.n_t, 'logical');
        M.I_L = zeros(M.n, M.n_t, M.datatype);
        M.I_Ampa = zeros(M.n, M.n_t, M.datatype);
        M.I_Nmda = zeros(M.n, M.n_t, M.datatype);
        M.I_GabaA = zeros(M.n, M.n_t, M.datatype);
        M.I_GabaB = zeros(M.n, M.n_t, M.datatype);
        M.I_Syn = zeros(M.n, M.n_t, M.datatype);
        M.I_Total = zeros(M.n, M.n_t, M.datatype);
        % Synaptic state arrays: full history or rolling buffer
        if isfield(M,'useRollingBuffer') && M.useRollingBuffer
            if ~isfield(M,'bufferSteps') || isempty(M.bufferSteps)
                M.bufferSteps = 50;  % Optimal: ~89% RAM savings + best CPU performance
            end
            M.p_Ampa = zeros(M.n_E, M.n, M.bufferSteps, M.datatype);
            M.p_Nmda = zeros(M.n_E, M.n, M.bufferSteps, M.datatype);
            M.p_GabaA = zeros(M.n_I, M.n, M.bufferSteps, M.datatype);
            M.p_GabaB = zeros(M.n_I, M.n, M.bufferSteps, M.datatype);
        else
            M.p_Ampa = zeros(M.n_E, M.n, M.n_t, M.datatype);
            M.p_Nmda = zeros(M.n_E, M.n, M.n_t, M.datatype);
            M.p_GabaA = zeros(M.n_I, M.n, M.n_t, M.datatype);
            M.p_GabaB = zeros(M.n_I, M.n, M.n_t, M.datatype);
        end
        M.p_Ampa_sum = zeros(M.n, M.n_t, M.datatype);
        M.p_Nmda_sum = zeros(M.n, M.n_t, M.datatype);
        M.p_GabaA_sum = zeros(M.n, M.n_t, M.datatype);
        M.p_GabaB_sum = zeros(M.n, M.n_t, M.datatype);
        % Reinitialize initial conditions for new window
        M.V(:, 1:M.syn_delay_Idx) = M.V_0_min + (M.V_0_max - M.V_0_min) * rand(M.n, M.syn_delay_Idx, M.datatype);
    end

    % Phase timing (in ms)
    t_ON_start = 500;
    t_ON_end = 600;
    t_check_persist = 850; % time to check for persistent activity
    t_OFF_start = 1100;
    t_OFF_end = 1200;
    t_check_recovery = 1450; % time to check recovery after OFF pulse
    t_end = 1700;

    % Convert to indices
    k_ON_start = round(t_ON_start / M.dt);
    k_ON_end = round(t_ON_end / M.dt);
    k_OFF_start = round(t_OFF_start / M.dt);
    k_OFF_end = round(t_OFF_end / M.dt);
    k_check_persist = round(t_check_persist / M.dt);
    k_check_recovery = round(t_check_recovery / M.dt);
    k_end = round(t_end / M.dt);

    M.bistability_k_ON_start = k_ON_start;
    M.bistability_k_ON_end = k_ON_end;
    M.bistability_k_OFF_start = k_OFF_start;
    M.bistability_k_OFF_end = k_OFF_end;
    M.bistability_k_check_persist = k_check_persist;
    M.bistability_k_check_recovery = k_check_recovery;
    M.bistability_k_end = k_end;
    M.I_ON_factor = I_ON_factor;
    M.I_OFF_factor = I_OFF_factor;

    if ~isfield(M, 'hA_idx') || isempty(M.hA_idx)
        hA_idx = [];
    else
        hA_idx = M.hA_idx;
    end

    % Run simulation with current injection
    for kt = M.syn_delay_Idx + 1 : M.n_t

        % Circular buffer indices for rolling buffer
        if isfield(M,'useRollingBuffer') && M.useRollingBuffer
            prev_idx = mod(kt-2, M.bufferSteps) + 1; % (kt-1)
            curr_idx = mod(kt-1, M.bufferSteps) + 1; % (kt)
        else
            prev_idx = kt - 1;
            curr_idx = kt;
        end

        % Presynaptic spikes
        is_exc_AP_pre = M.is_AP(M.N_E, kt - M.syn_delay_Idx);
        is_exc_AP_transmit = is_exc_AP_pre * M.ones_1_n;
        is_inh_AP_pre = M.is_AP(M.N_I, kt - M.syn_delay_Idx);
        is_inh_AP_transmit = is_inh_AP_pre * M.ones_1_n;

        % Currents
        M.I_L(:, kt) = M.g_L * (M.V(:, kt - 1) - M.V_L);

        % Ampa update
        p_Ampa_prev = M.p_Ampa(:, :, prev_idx);
        p_Ampa_next = p_Ampa_prev - M.dt * p_Ampa_prev / M.tau_Ampa + M.dp_Ampa * is_exc_AP_transmit .* (1 - p_Ampa_prev);
        M.p_Ampa(:, :, curr_idx) = p_Ampa_next;
        M.p_Ampa_sum(:, kt) = sum(p_Ampa_next .* M.W_E, 1)';
        M.I_Ampa(:, kt) = M.g_Ampa * M.p_Ampa_sum(:, kt) .* (M.V(:, kt - 1) - M.V_Ampa);

        % Nmda update
        p_Nmda_prev = M.p_Nmda(:, :, prev_idx);
        p_Nmda_next = p_Nmda_prev - M.dt * p_Nmda_prev / M.tau_Nmda + M.dp_Nmda * is_exc_AP_transmit .* (1 - p_Nmda_prev);
        M.p_Nmda(:, :, curr_idx) = p_Nmda_next;
        M.p_Nmda_sum(:, kt) = sum(p_Nmda_next .* M.W_E, 1)';
        M.x_Nmda = 1./(1 + 0.28 * M.Mg * exp(-0.062 * M.V(:, kt - 1)));  % Mg2+ block
        M.I_Nmda(:, kt) = M.g_Nmda * M.p_Nmda_sum(:, kt) .* M.x_Nmda .* (M.V(:, kt - 1) - M.V_Nmda);

        % GabaA update
        p_GabaA_prev = M.p_GabaA(:, :, prev_idx);
        p_GabaA_next = p_GabaA_prev - M.dt * p_GabaA_prev / M.tau_GabaA + M.dp_GabaA * is_inh_AP_transmit .* (1 - p_GabaA_prev);
        M.p_GabaA(:, :, curr_idx) = p_GabaA_next;
        M.p_GabaA_sum(:, kt) = sum(p_GabaA_next .* M.W_I, 1)';
        M.I_GabaA(:, kt) = M.g_GabaA * M.p_GabaA_sum(:, kt) .* (M.V(:, kt - 1) - M.V_GabaA);

        % GabaB update
        p_GabaB_prev = M.p_GabaB(:, :, prev_idx);
        p_GabaB_next = p_GabaB_prev - M.dt * p_GabaB_prev / M.tau_GabaB + M.dp_GabaB * is_inh_AP_transmit .* (1 - p_GabaB_prev);
        M.p_GabaB(:, :, curr_idx) = p_GabaB_next;
        M.p_GabaB_sum(:, kt) = sum(p_GabaB_next .* M.W_I, 1)';
        M.I_GabaB(:, kt) = M.g_GabaB * M.p_GabaB_sum(:, kt) .* (M.V(:, kt - 1) - M.V_GabaB);

        % Synaptic totals
        M.I_Syn(:, kt) = M.I_Ampa(:, kt) + M.I_Nmda(:, kt) + M.I_GabaA(:, kt) + M.I_GabaB(:, kt);

        % Injected current (ON and OFF pulses to HA neurons only)
        % During ON: HA neurons receive I_ON_factor * I_FF, others receive I_FF
        % During OFF: HA neurons receive I_OFF_factor * I_FF, others receive I_FF
        I_inject = zeros(M.n, 1);
        do_pulses = ~(isfield(M,'spontOnly') && M.spontOnly);
        if do_pulses && kt >= k_ON_start && kt < k_ON_end && ~isempty(hA_idx)
            % ON pulse: HA neurons get extra current, non-HA stay at baseline I_FF
            I_inject(hA_idx) = (I_ON_factor - 1) * M.I_FF(hA_idx);
        elseif do_pulses && kt >= k_OFF_start && kt < k_OFF_end && ~isempty(hA_idx)
            % OFF pulse: HA neurons get reduced current
            I_inject(hA_idx) = I_OFF_factor * M.I_FF(hA_idx);
        end

        M.I_Total(:, kt) = M.I_Syn(:, kt) + M.I_L(:, kt) - M.I_FF - I_inject;

        % Voltage update: dV/dt = -I_Total/C
        M.V(:, kt) = M.V(:, kt - 1) + M.dt * (-M.I_Total(:, kt)) / M.C;
        spiking_neurones = find(M.V(:, kt - 1) > M.V_S);
        M.V(spiking_neurones, kt) = M.V_R;
        M.is_AP(spiking_neurones, kt) = 1;

    end

    % Flip spike potentials to visualization peaks
    M.V(M.V == M.V_R) = M.V_P;


% ========================================================================
% RNN_INITIALIZATION.m
% Supports single precision via M.datatype and optional rolling buffers
% for synaptic state (Path B) to reduce memory from O(N_E*N*T) to O(N_E*N*K).
% Cast all arrays to M.datatype (single or double)
% ========================================================================

function M = RNN_INITIALIZATION(M)
    
    % General initializations -------
    M.ones_1_n = ones(1, M.n, M.datatype);
    M.rand_1_n = rand(1, M.n, M.datatype);
    M.zeros_n_n_t = zeros(M.n, M.n_t, M.datatype);
    M.zeros_n_n = zeros(M.n, M.n, M.datatype);
    M.rand_n_n = rand(M.n, M.n, M.datatype);
    M.randn_n_n = randn(M.n, M.n, M.datatype);

    % Draw feedforward input early (used by warm-start voltages)
    M.I_FF_min = M.I_FF_mean - cast(1/4/sqrt(3), M.datatype) * M.I_FF_std;
    M.I_FF_max = M.I_FF_mean + cast(1/4/sqrt(3), M.datatype) * M.I_FF_std;
    if ~isfield(M,'I_FF') || isempty(M.I_FF)
        M.I_FF = cast(M.I_FF_min + (M.I_FF_max - M.I_FF_min) * rand(1, M.n)', M.datatype);
    end

    % Voltage arrays
    M.V = M.zeros_n_n_t;
    M.is_AP = zeros(M.n, M.n_t, 'logical'); % Always use logical for binary spike data
    if M.init_use_last_spike
        rate_vec_Hz = [M.init_rate_E_Hz * ones(M.n_E,1); M.init_rate_I_Hz * ones(M.n_I,1)];
        rate_vec_Hz = max(rate_vec_Hz, cast(0.1, M.datatype));
        jitter = max(1e-6, rand(M.n,1));
        last_spike_ms = cast(-log(jitter) .* (1000 ./ double(rate_vec_Hz)), M.datatype); % exponential ages without toolbox dependency
        tau_m = M.C / M.g_L;
        V_inf = M.V_L + M.I_FF ./ M.g_L; % leak + tonic FF equilibrium
        V_inf = min(V_inf, M.V_S - cast(2, M.datatype));
        V_0 = V_inf + (M.V_R - V_inf) .* exp(-last_spike_ms / tau_m) + M.init_V_bias + M.init_V_jitter_std * randn(M.n, 1, M.datatype);
        V_0 = min(V_0, M.V_S - cast(1, M.datatype));
        V_0 = max(V_0, M.V_L - cast(8, M.datatype));
        M.V(:,1:M.syn_delay_Idx) = V_0 + M.init_V_jitter_std * randn(M.n, M.syn_delay_Idx, M.datatype);
        M.init_last_spike_ms = last_spike_ms; % keep for analysis/plots if needed
        for i = 1:M.n
            if last_spike_ms(i) < M.syn_delay_ms
                k_spk = M.syn_delay_Idx - max(0, floor(double(last_spike_ms(i) / M.dt)));
                k_spk = max(1, min(M.syn_delay_Idx, k_spk));
                M.is_AP(i, k_spk) = true;
            end
        end
    else
        M.V_0_min = M.V_0_mean - cast(1/4/sqrt(3), M.datatype) * M.V_0_std;
        M.V_0_max = M.V_0_mean + cast(1/4/sqrt(3), M.datatype) * M.V_0_std;
        M.V(:,1:M.syn_delay_Idx) = M.V_0_min + (M.V_0_max-M.V_0_min) * rand(M.n, M.syn_delay_Idx, M.datatype);
    end
    
    M.I_L = M.zeros_n_n_t;

    % Rolling buffer configuration (Path B)
    if ~isfield(M, 'useRollingBuffer'); M.useRollingBuffer = false; end
    if M.useRollingBuffer
        if ~isfield(M, 'bufferSteps') || isempty(M.bufferSteps)
            M.bufferSteps = 2; % default rolling buffer length
        end
        M.pBufIdx = 1; % current circular index (1..bufferSteps)
    end

    % Ampa currents
    M.I_Ampa = M.zeros_n_n_t;
    if M.useRollingBuffer
        M.p_Ampa = zeros(M.n_E, M.n, M.bufferSteps, M.datatype);  % rolling buffer
    else
        M.p_Ampa = zeros(M.n_E, M.n, M.n_t, M.datatype);  % full history
    end
    M.p_Ampa_sum = M.zeros_n_n_t;

    % Nmda currents
    M.I_Nmda = M.zeros_n_n_t;
    if M.useRollingBuffer
        M.p_Nmda = zeros(M.n_E, M.n, M.bufferSteps, M.datatype);
    else
        M.p_Nmda = zeros(M.n_E, M.n, M.n_t, M.datatype);
    end
    M.p_Nmda_sum = M.zeros_n_n_t;

    % GabaA currents
    M.I_GabaA = M.zeros_n_n_t;
    if M.useRollingBuffer
        M.p_GabaA = zeros(M.n_I, M.n, M.bufferSteps, M.datatype);
    else
        M.p_GabaA = zeros(M.n_I, M.n, M.n_t, M.datatype);
    end
    M.p_GabaA_sum = M.zeros_n_n_t;

    % GabaB currents
    M.I_GabaB = M.zeros_n_n_t;
    if M.useRollingBuffer
        M.p_GabaB = zeros(M.n_I, M.n, M.bufferSteps, M.datatype);
    else
        M.p_GabaB = zeros(M.n_I, M.n, M.n_t, M.datatype);
    end
    M.p_GabaB_sum = M.zeros_n_n_t;

    % Seed synaptic state to avoid synchronous onset bursts
    if M.init_use_last_spike
        if M.useRollingBuffer
            buf_count = M.bufferSteps;
        else
            buf_count = max(M.syn_delay_Idx, 1);
        end
        last_exc = M.init_last_spike_ms(M.N_E);
        last_inh = M.init_last_spike_ms(M.N_I);
        pA_base = M.init_syn_scale * M.dp_Ampa * exp(-last_exc / M.tau_Ampa);
        pN_base = M.init_syn_scale * M.dp_Nmda * exp(-last_exc / M.tau_Nmda);
        pGA_base = M.init_syn_scale * M.dp_GabaA * exp(-last_inh / M.tau_GabaA);
        pGB_base = M.init_syn_scale * M.dp_GabaB * exp(-last_inh / M.tau_GabaB);
        for b = 1:buf_count
            M.p_Ampa(:,:,b) = repmat(pA_base, 1, M.n);
            M.p_Nmda(:,:,b) = repmat(pN_base, 1, M.n);
            M.p_GabaA(:,:,b) = repmat(pGA_base, 1, M.n);
            M.p_GabaB(:,:,b) = repmat(pGB_base, 1, M.n);
        end
    end

    M.I_Syn = M.zeros_n_n_t;
    M.I_Total = M.zeros_n_n_t;

    % Synaptic matrix initialization
    if M.is_w_distr_constant
        M.W = M.w_mean * ones(M.n, M.n, M.datatype);
    end
    if M.is_w_distr_uniform
        M.w_min = M.w_mean - cast(1/4/sqrt(3), M.datatype) * M.w_std;
        M.w_max = M.w_mean + cast(1/4/sqrt(3), M.datatype) * M.w_std;
        M.W = M.w_min + (M.w_max - M.w_min) * rand(M.n, M.n, M.datatype);
    end
    if M.is_w_distr_normal
        M.W = cast(M.w_mean + M.w_std * randn(M.n, M.n), M.datatype);
        M.W(M.W<0) = 0; % no negative weight
    end
    M.W = M.W - diag(diag(M.W)); % no autapse
    A = rand(M.n, M.n, M.datatype) < M.p_C; % adjacency matrix (dense, temporary)
    M.W = A .* M.W; % Apply sparseness
    M.W(M.N_I, M.N_I) = M.w_II_Scaling * M.W(M.N_I, M.N_I);
    M.W(M.N_I, M.N_E) = M.w_IE_Scaling * M.W(M.N_I, M.N_E);

    % Pre-compute weight submatrices for faster inner loop access
    M.W_E = M.W(M.N_E, M.N);
    M.W_I = M.W(M.N_I, M.N);

    % E/I balance (matching colleague's combined contribution approach) -------
    % Contribution of each channel = tau * dp * driving_force
    M.contrib_Ampa = M.tau_Ampa * M.dp_Ampa * (M.V_M - M.V_Ampa);
    M.contrib_Nmda = M.tau_Nmda * M.dp_Nmda * (M.V_M - M.V_Nmda) * M.x_Nmda_M;
    M.contrib_GabaA = M.tau_GabaA * M.dp_GabaA * (M.V_M - M.V_GabaA);
    M.contrib_GabaB = M.tau_GabaB * M.dp_GabaB * (M.V_M - M.V_GabaB);
    
    % Slow vs fast excitatory balance
    M.eta_Nmda = M.rho_slow * (M.contrib_Ampa / M.contrib_Nmda);
    M.eta_GabaB = M.rho_slow * (M.contrib_Ampa / M.contrib_Nmda);
    
    % E/I balance using combined contributions (like colleague)
    contrib_exc_total = abs(M.contrib_Ampa + M.contrib_Nmda);
    contrib_inh_total = abs(M.contrib_GabaA + M.contrib_GabaB);
    M.eta_EI = M.rho_EI * (M.p_E * contrib_exc_total) / (M.p_I * contrib_inh_total);
    
    M.g_Ampa = M.g_Rec;  % maximal conductance (mS.cm-2)
    M.g_Nmda = M.g_Rec * M.eta_Nmda;  % scaled NMDA conductance
    M.g_GabaA = M.g_Rec * M.eta_EI;  % scaled GabaA conductance
    M.g_GabaB = M.g_Rec * M.eta_GabaB * M.eta_EI;  % scaled GabaB conductance

    % Memory info
    mem_info = whos('M');
    % Safe reporting of rolling buffer status and K
    roll_flag = 0;
    if isfield(M,'useRollingBuffer')
        roll_flag = M.useRollingBuffer;
    end
    kbuf = 0;
    if roll_flag && isfield(M,'bufferSteps') && ~isempty(M.bufferSteps)
        kbuf = M.bufferSteps;
    end
    if ~isfield(M,'verbose') || M.verbose
        fprintf('RNN_INITIALIZATION complete: M struct size = %.1f MB (datatype=%s, rolling=%d, K=%d)\n', ...
            mem_info.bytes / 1e6, M.datatype, roll_flag, kbuf);
    end

end

function out = iif(condition, true_val, false_val)
    if condition
        out = true_val;
    else
        out = false_val;
    end
end

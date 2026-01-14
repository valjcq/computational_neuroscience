% ========================================================================
% RNN_PARAMETERS_OPTIMIZED.m
% Optimized version with single-precision option for RAM savings
% ========================================================================

function M = RNN_PARAMETERS(M, I_FF_m, n)
    %
    % Usage: M = RNN_PARAMETERS_OPTIMIZED(M, I_FF_m, n, use_single)
    %        If use_single=true (default), uses 32-bit floats (50% RAM savings)
    %        If use_single=false, uses 64-bit doubles (original behavior)
    %

    % Verbosity (printing) control: default ON unless caller disables
    if ~isfield(M, 'verbose') || isempty(M.verbose)
        M.verbose = true;
    end

    % Default datatype: single for RAM savings (can be overridden by caller)
    if ~isfield(M, 'datatype') || isempty(M.datatype)
        M.datatype = 'single';
    end
    M.datatype_logical = 'logical';  % Spikes always logical (1 byte)

    % Time -------
    M.t_max = 1700; % max simulation time (ms)
    M.dt = cast(0.5, M.datatype); % time step (ms)
    M.T = cast((0:M.dt:M.t_max-M.dt), M.datatype); % time array (ms)
    M.n_t = length(M.T); % # of time steps

    % Network structure -------
    M.n = n; % # of neurons
    M.p_E = cast(0.8, M.datatype); % fraction of excitatory neurons
    M.p_I = cast(1 - M.p_E, M.datatype);  % fraction of inhibitory neurons
    M.n_E = round(M.p_E * M.n); % # of excitatory neurons
    M.n_I = M.n - M.n_E; % # of inhibitory neurons
    M.N = 1:M.n; % vector of all neuron's indices
    M.N_E = 1:M.n_E; % vector of excitatory neuron's indices
    M.N_I = M.n_E+1:M.n; % vector of inhibitory neuron's indices
    M.Is_E = [ones(M.n_E,1,'logical'); zeros(M.n_I,1,'logical')]; % who is excitatory (use logical!)
    M.Is_I = [zeros(M.n_E,1,'logical'); ones(M.n_I,1,'logical')]; % who is inhibitory (use logical!)

    % Synaptic transmission -------
    M.syn_delay_ms = cast(1.5, M.datatype); % ms
    M.syn_delay_Idx = round(M.syn_delay_ms/M.dt); % au
    M.p_C = cast(0.1, M.datatype); % Sparsity

    M.is_w_distr_constant = 0;
    M.is_w_distr_uniform = 1;
    M.is_w_distr_normal = 0;
    M.w_mean = cast(0.01, M.datatype);
    M.w_std_mean_factor = cast(5, M.datatype);
    M.w_std = M.w_mean*M.w_std_mean_factor; % au

    M.g_Rec = cast(1000/M.n, M.datatype); % mScm-2 (base recurrent conductance, scaled by 1/n)

    M.w_II_Scaling = cast(1, M.datatype);
    M.w_IE_Scaling = cast(1, M.datatype);

    M.rho_EI = cast(5, M.datatype); % the bigger rho_EI, the stronger the excitation (weaker inhibition)
    % This value is supposed to be ajusted before the initialization
    % In the Batch script, we set it outstide of this function
    M.rho_slow = cast(1, M.datatype); % slow-fast balance scaling factor

    % Excitability -------
    M.C = cast(1, M.datatype); % membrane capacitance (µS.cm-2)
    M.g_L = cast(0.05, M.datatype); % leak conductance (mS.cm-2)
    M.V_L = cast(-70, M.datatype); % leak reversal potential (mV)
    M.V_S = cast(-50, M.datatype); % spike threshold (mV)
    M.V_R = cast(-65, M.datatype); % repolarization potential (mV)
    M.V_M = cast(-55, M.datatype); % estimated mean potential (mV)
    M.V_P = cast(20, M.datatype); % spike maximum potential (mV)
    M.V_0_mean = M.V_L;  % initial potential mean (mV)
    M.V_0_std = cast(10, M.datatype);  % 10mV variance to desynchronize initial states

    % Initialization desynchronization (last-spike sampling)
    if ~isfield(M,'init_use_last_spike'); M.init_use_last_spike = true; end
    if ~isfield(M,'init_rate_E_Hz'); M.init_rate_E_Hz = cast(5, M.datatype); end
    if ~isfield(M,'init_rate_I_Hz'); M.init_rate_I_Hz = cast(9, M.datatype); end
    if ~isfield(M,'init_V_jitter_std'); M.init_V_jitter_std = cast(0.5, M.datatype); end
    if ~isfield(M,'init_V_bias'); M.init_V_bias = cast(2, M.datatype); end % mV depolarizing bias (can be set negative)
    if ~isfield(M,'init_syn_scale'); M.init_syn_scale = cast(0.35, M.datatype); end % scale seeded conductances

    % External input -------
    M.I_FF_mean = cast(I_FF_m, M.datatype); % µAcm-2
    M.I_FF_std = cast(0.1, M.datatype); % µAcm-2 - variance to desynchronize neurons

    % Ampa channel receptors -------
    M.tau_Ampa = cast(3, M.datatype); % time constant (ms)
    M.dp_Ampa = cast(0.1, M.datatype); % increment (au)
    M.V_Ampa = cast(0, M.datatype); % reversal potential (mV)

    % Nmda channel receptors -------
    M.tau_Nmda = cast(75, M.datatype); % time constant (ms)
    M.dp_Nmda = cast(0.1, M.datatype); % increment (au)
    M.V_Nmda = cast(0, M.datatype); % reversal potential (mV)
    M.Mg = cast(1.5, M.datatype); % mM
    M.x_Nmda_M = 1/(1 + M.Mg * 0.28 * exp(-0.062*M.V_M));

    % GabaA channel receptors -------
    M.tau_GabaA = cast(10, M.datatype); % time constant (ms)
    M.dp_GabaA = cast(0.1, M.datatype); % increment (au)
    M.V_GabaA = cast(-60, M.datatype); % reversal potential (mV)

    % GabaB channel receptors -------
    M.tau_GabaB = cast(150, M.datatype); % time constant (ms)
    M.dp_GabaB = cast(0.1, M.datatype); % increment (au)
    M.V_GabaB = cast(-90, M.datatype); % reversal potential (mV)

    if ~isfield(M,'useRollingBuffer')
        M.useRollingBuffer = true;
    end
    if ~isfield(M,'bufferSteps') || isempty(M.bufferSteps)
        M.bufferSteps = 2;  % Default small buffer for RAM savings
    end

    if M.verbose
        fprintf('RNN_PARAMETERS initialized: %d neurons, %d timesteps, datatype=%s\n', ...
            M.n, M.n_t, M.datatype);
    end
    
end

clear

tic

% Parameters -------
dt = 0.025; % ms
dt_BEFORE = 0; % ms
dt_PHASIC = 0; % ms
dt_TONIC = 3000; % ms
dt_AFTER = 0; % ms
I_BEFORE = 0; % µA.cm-2
I_PHASIC = 0; % µA.cm-2
I_AFTER = I_BEFORE; % µA.cm-2

C = 1; % µFcm-2
g_L = 0.05; % mS.cm-2
V_L = -70; % mV
g_Na = 24; % mS.cm-2
V_Na = 50; % mV
g_K = 3; % mS.cm-2
V_K = -90; % mV
V_CaL = 150; % mV
V_AHP = -90; % mV
a_AHP = 0.05; % ms-1.µM-1
b_AHP = 0.2; % ms-1
Ca_0 = 1e-1; % µM
tau_Ca = 100; % ms
F = 96500; % mol / (s.A)
r0 = 4e-4; % cm (1 µm = 10-4 cm)
r1 = 0.25e-4; % cm (1 µm = 10-4 cm)
Surf_Vol_Ratio =  ( r1 * ( 1 - r1/r0 + 1/3*r1^2/r0^2 ) )^(-1); % cm-1
Geometric_Factor = Surf_Vol_Ratio/(2*F);

neuron_type = 'RS';
neuron_type = 'RS+ICaL';
%neuron_type = 'RS+ICaL+IAHP';
if strcmp(neuron_type,'RS')
    g_CaL = 0; % mS.cm-2
    g_AHP = 0; % mS.cm-2
end
if strcmp(neuron_type,'RS+ICaL')
    g_CaL = 0.01; % mS.cm-2
    g_AHP = 0; % mS.cm-2
end
if strcmp(neuron_type,'RS+ICaL+IAHP')
    g_CaL = 0.01; % mS.cm-2
    g_AHP = 0.025; % mS.cm-2
end

experiment = 'in vitro';
experiment = 'in vivo';
if strcmp(experiment,'in vitro'); sigma_Noise = 0; end
if strcmp(experiment,'in vivo'); sigma_Noise = 2.5; end
Tau_m = C/g_L; Diff_Coeff = 2*sigma_Noise.^2./Tau_m;

I_Vitro_All = [0:0.025:2]; n_I_Vitro_All = length(I_Vitro_All);
f = zeros(1,n_I_Vitro_All);
CV = zeros(1,n_I_Vitro_All);

% Graphics ---------
figure(1); clf; set(gcf,'color','white');
figure(2); clf; set(gcf,'color','white');
I_Input_COLOR = [0.25 0 0.75];
V_COLOR = [0.1 0 0.9];
Ca_COLOR = [1 0 0];
I_Na_COLOR = [1 0 0];
I_CaL_COLOR = [0 .75 .75];
I_L_COLOR = [0 0.25 0];
I_K_COLOR = [0 .7 0];
I_AHP_COLOR = [0 .9 0];
I_Total_COLOR = [0 0 0];
LineWidthThin = 1; LineWidth = 3;
FontSize = 16;
nL = 5; nC = 1; I_max = 2;
f_max = 100; % Hz
CV_max = 2;
Ca_max = 20; % µM

for k_I_Vitro_All = 1:n_I_Vitro_All

    % Time, Stimulation ----------

    I_TONIC = I_Vitro_All(k_I_Vitro_All);
    [T,t_max,n_t,I_Vitro] = Stimulation_Protocol(dt,dt_BEFORE,dt_PHASIC,dt_TONIC,dt_AFTER,I_BEFORE,I_PHASIC,I_TONIC,I_AFTER);

    % Declarations ----------

    n_t_zeros = zeros(1,n_t);
    V = n_t_zeros;
    I_L = n_t_zeros;
    I_Na = n_t_zeros; m_Na = n_t_zeros; h_Na = n_t_zeros;
    I_K = n_t_zeros; n_K = n_t_zeros;
    I_CaL = n_t_zeros; m_CaL = n_t_zeros;
    I_CAN = n_t_zeros; x_CAN = n_t_zeros;
    I_AHP = n_t_zeros; x_AHP = n_t_zeros;
    I_CaT = n_t_zeros; m_CaT = n_t_zeros; h_CaT = n_t_zeros;
    I_H = n_t_zeros; m_H = n_t_zeros; h_H = n_t_zeros;
    I_Vivo = n_t_zeros;
    Ca = n_t_zeros;

    % Initial conditions ----------

    V(1) = V_L;
    m_Na(1) = 1/(1 + exp(-(V(1) + 30)/9.5));
    h_Na(1) = 1/(1 + exp((V(1)+ 53)/7));
    n_K(1) = 1/(1 + exp(-(V(1) + 30)/10));
    m_CaL(1) = 1 / (1 + exp(-(V(1)+12)/7));
    I_CaL(1) = g_CaL * m_CaL(1)^2 * ( V(1) - V_CaL );
    Ca(1) = Ca_0 - tau_Ca * Geometric_Factor * (I_CaL(1));
    x_AHP(1) = 1 / ( a_AHP * Ca_0 + b_AHP );;
    V(2) = V(1);
    m_Na(2) = m_Na(1);
    h_Na(2) = h_Na(1);
    n_K(2) = n_K(1);
    m_CaL(2) = m_CaL(1);
    I_CaL(2) = I_CaL(1);
    Ca(2) = Ca(1);
    x_AHP(2) = x_AHP(1);
    k_Spike = 0; t_S = []; 

    % Simulation ----------

    for k_t = 3:n_t

        % IL ----------

        I_L(k_t) = g_L * ( V(k_t-1) - V_L );

        % INa ----------

        m_Na(k_t) = 1 / (1 + exp(-(V(k_t-1) + 30)/9.5));
        h_Na_inf = 1 / (1 + exp((V(k_t-1)+ 53)/7));
        tau_h = 0.37 + 2.78 * (1/(1 + exp((V(k_t-1) + 40.5)/6)));
        h_Na(k_t) = h_Na(k_t-1) + dt * (h_Na_inf - h_Na(k_t-1)) / tau_h;
        I_Na(k_t) = g_Na * m_Na(k_t-1)^3 * h_Na(k_t-1) * ( V(k_t-1) - V_Na );

        % IK ----------

        n_K_inf = 1/(1 + exp(-(V(k_t-1) + 30)/10));
        tau_n = 0.37 + 1.85 * (1/(1 + exp((V(k_t-1) + 27)/15)));
        n_K(k_t) = n_K(k_t-1) + dt * ( n_K_inf- n_K(k_t-1) ) / tau_n;
        I_K(k_t) = g_K * n_K(k_t-1)^4 * ( V(k_t-1) - V_K );

        % ICaL ----------

        m_CaL_inf = 1 / (1 + exp(-(V(k_t-1)+12)/7));
        tau_Ca_L = 10^(0.6 - 0.02 * V(k_t-1) );
        m_CaL(k_t) = m_CaL(k_t-1) + dt * ( m_CaL_inf - m_CaL(k_t-1) ) / tau_Ca_L;
        I_CaL(k_t) = g_CaL * m_CaL(k_t-1)^2 * ( V(k_t-1) - V_CaL );

        % [Ca] ----------

        Ca(k_t) = Ca(k_t-1) + dt * ( - Geometric_Factor * (I_CaL(k_t-1)) - ( Ca(k_t-1) - Ca_0 ) / tau_Ca );

        % IAHP ----------

        x_AHP_inf = a_AHP * Ca(k_t-1) / ( a_AHP * Ca(k_t-1) + b_AHP );
        tau_x_AHP = 1 / ( a_AHP * Ca(k_t-1) + b_AHP );
        x_AHP(k_t) = x_AHP(k_t-1) + dt * ( x_AHP_inf - x_AHP(k_t-1) ) / tau_x_AHP;
        I_AHP(k_t) = g_AHP * x_AHP(k_t-1)^2 * ( V(k_t-1) - V_AHP );

        % I Vivo ----------

        I_Vivo(k_t) = I_Vivo(k_t-1) + dt * ( -I_Vivo(k_t-1)/Tau_m + sqrt(Diff_Coeff)*randn);

        % V ----------

        V(k_t) = V(k_t-1) + dt * ( - I_L(k_t-1) - I_Na(k_t-1) - I_K(k_t-1) - I_CaL(k_t-1) - I_AHP(k_t-1) - I_CAN(k_t-1) - I_CaT(k_t-1) - I_H(k_t-1) + I_Vitro(k_t-1) + I_Vivo(k_t-1))/C;

        % Observables ----------

        t = k_t*dt;
        if t > 1000 && V(k_t-1) > V(k_t-2) && V(k_t-1) > V(k_t) && V(k_t-1) > 0
            k_Spike = k_Spike +1;
            t_S(k_Spike) = t;
        end

    end

    if length(find(t_S)) > 2
        ISI = t_S(2:end)-t_S(1:end-1);
        Ca_mean(k_I_Vitro_All) = mean(Ca(round(1000):end));
        f(k_I_Vitro_All) = 1e3/mean(ISI);
        CV(k_I_Vitro_All) = std(ISI)/mean(ISI);
    end

    I_Total = I_L + I_Na + I_K + I_CaL + I_AHP + I_Vitro + I_Vivo;

    % Graphics ----------

    figure(1); clf; hold on
    nSubplot = 1;
    ax_I_Inj = subplot(nL,nC,nSubplot); hold on; box on; set(gca,'FontSize',FontSize)
    plot(T,I_Vitro,'Color',I_Input_COLOR,'DisplayName','I Inj','LineWidth',LineWidth)
    plot(T,I_Vitro+I_Vivo,'Color',I_Input_COLOR,'DisplayName','I Inj','LineWidth',LineWidthThin)
    xlabel('time (ms)'); ylabel('input current (µAcm^{-2}')
    axis([0 t_max -I_max I_max])

    nSubplot = nSubplot + 1; ax_V = subplot(nL,nC,nSubplot); hold on; box on; set(gca,'FontSize',FontSize)
    plot(T,V,'Color',V_COLOR,'LineWidth',LineWidth)
    xlabel('time (ms)'); ylabel('potential (mV)')
    axis([0 t_max -90 20])

    nSubplot = nSubplot + 1; ax_Ca = subplot(nL,nC,nSubplot); hold on; box on; set(gca,'FontSize',FontSize)
    plot(T,Ca,'Color',Ca_COLOR,'LineWidth',LineWidth)
    xlabel('time (ms)'); ylabel('Ca (µM)')
    axis([0 t_max 0 Ca_max])

    nSubplot = nSubplot + 1; ax_I_Ion = subplot(nL,nC,nSubplot); hold on; box on; set(gca,'FontSize',FontSize)
    plot(T,I_L,'Color',I_L_COLOR,'DisplayName','I L','LineWidth',LineWidthThin)
    if g_Na > 0 plot(T,I_Na,'Color',I_Na_COLOR,'DisplayName','I Na','LineWidth',LineWidthThin); end
    if g_K > 0 plot(T,I_K,'Color',I_K_COLOR,'DisplayName','I K','LineWidth',LineWidthThin); end
    if g_CaL > 0 plot(T,I_CaL,'Color',I_CaL_COLOR,'DisplayName','I CaL','LineWidth',LineWidth); end
    if g_AHP > 0 plot(T,I_AHP,'Color',I_AHP_COLOR,'DisplayName','I AHP','LineWidth',LineWidth); end
    xlabel('time (ms)'); ylabel('current (µAcm^{-2})')
    axis([0 t_max -I_max I_max])
    legend('show')

    nSubplot = nSubplot + 1; ax_I_Gates = subplot(nL,nC,nSubplot); hold on; box on; set(gca,'FontSize',FontSize)
    if g_Na > 0
        plot(T,m_Na,'Color',I_Na_COLOR,'DisplayName','m Na (a.u.)','LineWidth',LineWidthThin);
        plot(T,h_Na,'Color',I_Na_COLOR,'DisplayName','h Na (a.u.)','LineWidth',LineWidthThin);
    end
    if g_K > 0 plot(T,n_K,'Color',I_K_COLOR,'DisplayName','n K (a.u.)','LineWidth',LineWidthThin); end
    if g_CaL > 0 plot(T,m_CaL,'Color',I_CaL_COLOR,'DisplayName','m CaL (a.u.)','LineWidth',LineWidth); end
    if g_AHP > 0 plot(T,x_AHP,'Color',I_AHP_COLOR,'DisplayName','m AHP (a.u.)','LineWidth',LineWidth); end
    xlabel('time (ms)'); ylabel('probability')
    axis([0 t_max 0 1])
    if ~(g_Na*g_K==0 && g_CaL==0 && g_AHP==0); legend('show'); end
    linkaxes([ax_V,ax_Ca,ax_I_Ion,ax_I_Gates],'x')

end

figure(2); clf;
subplot(1,2,1); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title([neuron_type ' – frequency (Hz) – ' experiment])
plot(I_Vitro_All,f,'c','LineWidth',LineWidth,'DisplayName',' stochastic stimulation')
xlabel('I_{Injected} (µAcm^{-2})'); ylabel('spiking rate (Hz)')
axis([0 max(I_Vitro_All) 0 f_max])
disp('--------------------------------------------------------------')

subplot(1,2,2); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title([neuron_type ' — CV (au) – ' experiment])
plot(I_Vitro_All,1+0*I_Vitro_All,'k:','LineWidth',LineWidth)
plot(I_Vitro_All,CV,'c','LineWidth',LineWidth)
xlabel('I_{Injected} (µAcm^{-2})'); ylabel('CV (au)')
axis([0 max(I_Vitro_All) 0 CV_max])
disp('--------------------------------------------------------------')

[f, Idx] = sort(f);
Ca_mean = Ca_mean(Idx);

figure(3); clf; hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title([neuron_type ' calcium – frequency'])
plot(f,Ca_mean,'c','LineWidth',LineWidth,'DisplayName',' stochastic stimulation')
xlabel('spiking rate (Hz)'); ylabel('calcium (µM)');
axis([0 f_max 0 Ca_max])
disp('--------------------------------------------------------------')

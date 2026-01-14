clear

% Parameters -----

C_m = 1; % microFcm-2
g_L = 0.05; % mS.cm-2
V_L = -70; % mV
V_R = -70; % mV
V_S = -50; % mV
V_P = 20; % mV
sigma_Noise = 2.5; % mV
I = 0; V = 0;
pars = [C_m g_L V_L V_S V_P V_R I sigma_Noise];

% Theoretical observables -----
I_Thr = @(pars) g_L*(V_S-V_L);
tau_m = @(pars) C_m/g_L;
dVdt = @(V,pars) (g_L*(V_L-V)+I)/C_m;
Diff_Coeff = @(pars) 2*sigma_Noise.^2./tau_m(pars);
I = [I_Thr(pars):1e-3:3*I_Thr(pars)]; I_Th = I;
f_Th = @(pars) 1e3*tau_m(pars).^(-1).*(log( 1 + g_L.*(V_S-V_R)./(I-I_Thr(pars)))).^(-1);

% Graphics -----
FontSize = 20;
LineWidth = 2.5;
f_max = 100; % Hz
CV_max = 2;

% Numerical simulation under noise -----
t_max = 10000; dt = 0.01; % ms
T = 0:dt:t_max; n_T = length(T); V = zeros(1,n_T); I_Noise = zeros(1,n_T); n_AP = 0;
I_Sim = [0:1e-1:3*I_Thr(pars)];
n_I = length(I_Sim); f_Sim = zeros(1,n_I); CV_Sim = zeros(1,n_I); n_AP = zeros(1,n_I);

figure(1); 
for k_I = 1:n_I
    n_AP(k_I) = 0; V(1) = V_R;
    for k_t = 2:n_T
        I_Noise(k_t) = I_Noise(k_t-1) + dt * ( -I_Noise(k_t-1)/tau_m(pars) + sqrt(Diff_Coeff(pars))*randn);
        V(k_t) = V(k_t-1) + dt * ( (g_L*(V_L-V(k_t-1))+I_Sim(k_I))/C_m + I_Noise(k_t-1));
        if V(k_t-1) > V_S; V(k_t) = V_P; end
        if V(k_t-1) == V_P; V(k_t) = V_R; end
    end
    clf; set(gcf,'Color','white'); hold on;
    plot(T,V_S+0*T,'r:','LineWidth',LineWidth);
    plot(T,V,'b','LineWidth',LineWidth); axis([0 t_max -80 -30]);
    set(gca,'FontSize',FontSize); xlabel('time (ms)'); ylabel('membrane potential (mV)')
    drawnow;
    t_S = dt*find(V==V_P);
    ISI = t_S(2:end)-t_S(1:end-1);
    if length(find(ISI)) > 1
        f_Sim(k_I) = 1e3/mean(ISI);
        CV_Sim(k_I) = std(ISI)/mean(ISI);
    end
end
%%

figure(2); clf;
subplot(1,2,1); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('spiking rate (Hz)')
plot([I_Thr(pars) I_Thr(pars)],[0 f_max],'k:','LineWidth',LineWidth)
h_Th = plot(I_Th,f_Th(pars),'b','LineWidth',LineWidth,'DisplayName',' deterministic stimulation')
h_Noise = plot(I_Sim,f_Sim,'c','LineWidth',LineWidth,'DisplayName',' stochastic stimulation')
xlabel('I_{Injected} (µAcm^{-2})'); ylabel('spiking rate (Hz)')
axis([0 max(I) 0 f_max])
legend('show',[h_Th h_Noise])
disp('--------------------------------------------------------------')

subplot(1,2,2); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('coefficient of variation CV (au)')
plot([I_Thr(pars) I_Thr(pars)],[0 CV_max],'k:','LineWidth',LineWidth)
plot(I_Sim,1+0*I_Sim,'k:','LineWidth',LineWidth)
plot(I_Sim,CV_Sim,'c','LineWidth',LineWidth)
xlabel('I_{Injected} (µAcm^{-2})'); ylabel('CV (au)')
axis([0 max(I) 0 CV_max])
disp('--------------------------------------------------------------')




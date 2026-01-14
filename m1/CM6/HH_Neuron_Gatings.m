clear

V_All = -100:0; % mV
Ca_All = 0:0.01:2.5; % µM

V_R = -70; % mV
V_S = -50; % mV
Ca_0 = 0.1; % µM
V_Tau_Peak = -105; k_Tau = 10; % mV
tau_min = 1000; tau_diff = 5000; % ms
a_AHP = 0.05; % ms-1.µM-1
b_AHP = 0.2; % ms-1
a_CAN = 0.0056; % ms-1.µM-1
b_CAN = 0.0125; % ms-1

% [Ca2+]intra --------

Ca_0 = 1e-1; % µM
tau_Ca = 100; % ms
F = 96500; % mol / (s.A)
r0 = 4e-4; % cm (1 µm = 10-4 cm)
r1 = 0.25e-4; % cm (1 µm = 10-4 cm)
Surf_Vol_Ratio =  ( r1 * ( 1 - r1/r0 + 1/3*r1^2/r0^2 ) )^(-1); % cm-1
Geometric_Factor = Surf_Vol_Ratio/(2*F);

% ICaL ----------

m_CaL_inf = 1 ./ (1 + exp(-(V_All+12)./7));
tau_Ca_L = 10.^(0.6 - 0.02 .* V_All);

% ICaT ----------

m_CaT_inf = 1 ./ ( 1 + exp( - ( V_All + 57 ) ./ 6.2 ) );
h_CaT_inf = 1 ./ ( 1 + exp( ( V_All + 81 ) ./ 4 ) );
tau_mT = 0.612 + 1./(exp((V_All + 132)./(-16.7))+exp((V_All + 16.8)./(18.2)));
if V_All < -80 tau_hT = exp( ( V_All + 467 ) ./ 66.6 ); else tau_hT = exp( -( V_All + 22 ) ./ 10.5 ) + 28; end

% IH ----------

mH_inf = 1 ./ ( 1 + exp( ( V_All - V_Tau_Peak ) ./ k_Tau ) );
tau_mH = tau_min + tau_diff ./ ( exp( ( V_All - V_Tau_Peak ) ./ k_Tau ) + exp( - ( V_All - V_Tau_Peak ) ./ k_Tau ) );

% ICAN ----------

x_CAN_inf = a_CAN .* Ca_All ./ ( a_CAN .* Ca_All + b_CAN );
tau_x_CAN = 1 ./ ( a_CAN .* Ca_All + b_CAN );

% IAHP ----------

x_AHP_inf = a_AHP .* Ca_All ./ ( a_AHP .* Ca_All + b_AHP );
tau_x_AHP = 1 ./ ( a_AHP .* Ca_All + b_AHP );

I_Input_COLOR = [0.25 0 0.75];
V_COLOR = [0.1 0 0.9];
Ca_COLOR = [1 0 0];
I_Na_COLOR = [1 0 0];
I_CaL_COLOR = [0 .75 .75];
I_CaT_COLOR = [0 .5 .5];
I_CAN_COLOR = [1 0 1];
I_H_COLOR = [.5 0 .5];
I_L_COLOR = [0 0.25 0];
I_K_COLOR = [0 .7 0];
I_AHP_COLOR = [0 .9 0];
I_Total_COLOR = [0 0 0];
LineWidth = 2.5;
FontSize = 16;

figure(1); clf;
nL = 2; nC = 2;
nSubplot = 0;

subplot(nL,nC,1); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('voltage-dependent steady-state')
plot([V_R V_R],[0 1],'k:','LineWidth',LineWidth);
plot([V_S V_S],[0 1],'k:','LineWidth',LineWidth);
plot(V_All,m_CaL_inf,':','LineWidth',LineWidth,'Color',I_CaL_COLOR,'DisplayName','m CaL');
h_m_CaL = plot(V_All,m_CaL_inf.^2,'LineWidth',LineWidth,'Color',I_CaL_COLOR,'DisplayName','m CaL');
plot(V_All,m_CaT_inf,':','LineWidth',LineWidth,'Color',I_CaT_COLOR,'DisplayName','m CaT');
h_m_CaT = plot(V_All,m_CaT_inf.^2,'LineWidth',LineWidth,'Color',I_CaT_COLOR,'DisplayName','m CaT');
h_h_CaT = plot(V_All,h_CaT_inf,'LineWidth',LineWidth,'Color',I_CaT_COLOR,'DisplayName','h CaT');
h_m_H = plot(V_All,mH_inf,'LineWidth',LineWidth,'Color',I_H_COLOR,'DisplayName','m H');
xlabel('membrane potential (mV))'); ylabel('probability')
axis([min(V_All) max(V_All) 0 1])
legend('show',[h_m_CaL h_m_CaT h_h_CaT h_m_H])

subplot(nL,nC,2); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('voltage-dependent time constant')
plot([V_R V_R],[0 5],'k:','LineWidth',LineWidth);
plot([V_S V_S],[0 5],'k:','LineWidth',LineWidth);
h_m_CaL = plot(V_All,log10(tau_Ca_L),'LineWidth',LineWidth,'Color',I_CaL_COLOR,'DisplayName','tau mCaL');
h_m_CaT = plot(V_All,log10(tau_mT),'LineWidth',LineWidth,'Color',I_CaT_COLOR,'DisplayName','tau mCaT');
h_h_CaT = plot(V_All,log10(tau_hT),'LineWidth',LineWidth,'Color',I_CaT_COLOR,'DisplayName','tau hCaT');
h_m_H = plot(V_All,log10(tau_mH),'LineWidth',LineWidth,'Color',I_H_COLOR,'DisplayName','tau H');
xlabel('membrane potential (mV))'); ylabel('log_{10}(\tau)')
axis([min(V_All) max(V_All) 0 5])
legend('show',[h_m_CaL h_m_CaT h_h_CaT h_m_H])

subplot(nL,nC,3); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('calcium-dependent steady-state')
plot([Ca_0 Ca_0],[0 5],'k:','LineWidth',LineWidth);
h_x_CAN = plot(Ca_All,x_CAN_inf,'LineWidth',LineWidth,'Color',I_CAN_COLOR,'DisplayName','x CAN');
h_x_AHP = plot(Ca_All,x_AHP_inf,'LineWidth',LineWidth,'Color',I_AHP_COLOR,'DisplayName','x AHP');
xlabel(['calcium concentration (µM))']); ylabel('probability')
axis([min(Ca_All) max(Ca_All) 0 1])
legend('show',[h_x_CAN h_x_AHP])

subplot(nL,nC,4); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('calcium-dependent time constant')
plot([Ca_0 Ca_0],[0 5],'k:','LineWidth',LineWidth);
h_x_CAN = plot(Ca_All,log10(tau_x_CAN),'LineWidth',LineWidth,'Color',I_CAN_COLOR,'DisplayName','x CAN');
h_x_AHP = plot(Ca_All,log10(tau_x_AHP),'LineWidth',LineWidth,'Color',I_AHP_COLOR,'DisplayName','x AHP');
xlabel('calcium concentration (µM))'); ylabel('log_{10}(\tau)')
axis([min(Ca_All) max(Ca_All) 0 5])
legend('show',[h_x_CAN h_x_AHP])

disp('--------------------------------------------------------------')



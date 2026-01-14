clear 
disp('--------------------------------------------------------------')
warning('off')

% Variables and parameters -----
tau = 0.1; % ms
p = [tau];
syms r_ tau_ 
p_ = [tau_];
r0 = 10; % Hz initial condition 
rmin = -5; % Hz
rmax = 15; % Hz

% Functions -----
drdt = @(r,p) -r/p(1);
drdt_ = drdt(r_,p_);
disp(['Function: drdt = ' char(simplify(drdt_))]); 
Ep = @(rmax) -integral(@(r)drdt(r,p),0,rmax);

% Initialization -----
t0 = 0; tmax = 1; dt = 1e-4; % s
T = (t0:dt:tmax)'; nT = length(T);
r = zeros (1,nT); r(1) = r0;
r_All = linspace(rmin,rmax,100);
drdt_All = drdt(r_All,p);
for i = 1:length(r_All); Ep_All(i) = Ep(r_All(i)); end

% Symbolic analysis -----
% find FP_ the symbolic expressions of fixed points in terms of r_
% find J_ the general expression of the Jacobian matrix according to r_
% display J_ ; e.g., : Jacobian: J = (xxxx)
% find nFP the number of fixed points
% initialize a Stability vector of nFP booleans representing the stability
% of FPs
% for all FPs:
% 1) compute the Jacobian symbolic expression at that FP_
% 2) compute the eigen value symbolic expression at that FP_
% 3) display the FP_ symbolic expression
% 4) display the eigen value symbolic expression

% Numerical analysis -----
% Simulate r(t) from 0 to t_max using the forward Euler scheme 
% Compute numerical FP values for p = [tau] (given lines 6/7)
% Compute numerical L values for p = [tau] (given lines 6/7)
% Compute stability at all FPs these values % Unstable : stability = 1 / Stable : stability = 2

% Graphics -----
FontSize = 20; LineWidth = 3;
Stability_Line{1} = '--'; Stability_Line{2} = '';  
Stability_FaceColor{1} = [1 1 1]; Stability_FaceColor{2} = [1 0 0];  
FP_Size = 15;

figure(1); clf; hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('trajectories')
for kFP = 1:nFP; plot([t0 tmax],[FP(kFP) FP(kFP)],['r' Stability_Line{Stability(kFP)}],'LineWidth',LineWidth); end
plot(T,r,'b','LineWidth',LineWidth)
axis([t0 tmax 0 rmax])
xlabel('time (s)'); ylabel('rate (Hz)')

figure(2); clf; hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('speed field')
plot(r_All,0*r_All,'k--','LineWidth',LineWidth)
plot(r_All,drdt_All,'b','LineWidth',LineWidth)
for kFP = 1:nFP; plot(FP(kFP),0,['ro'],'MarkerSize',FP_Size,'MarkerFaceColor',Stability_FaceColor{Stability(kFP)}); end
drdt_max = 1.25*max(abs([min(drdt_All) max(drdt_All)]));
axis([min(r_All) max(r_All) -drdt_max drdt_max])
xlabel('rate (Hz)'); ylabel('dr/dt (s^{-2})')

figure(3); clf; hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title('potential energy')
plot(r_All,Ep_All,'b','LineWidth',LineWidth)
for kFP = 1:nFP; plot(FP(kFP),Ep(FP(kFP)),['ro'],'MarkerSize',FP_Size,'MarkerFaceColor',Stability_FaceColor{Stability(kFP)}); end
yticks([]); xlim([min(r_All) max(r_All)]); xlabel('rate (Hz)'); ylabel('Ep (a.u.)')

disp('--------------------------------------------------------------')
warning('on')
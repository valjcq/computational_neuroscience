clear
tic
disp('--------------------------------------------------------------')
warning('off')

% Variables and parameters -----
parameter_set = 'Monostable';
parameter_set = 'Bistable';
parameter_set = 'Double Bistable';
parameter_set = 'Tristable';
parameter_set = 'Sustained Oscillations';

if strcmp(parameter_set,'Monostable')
    w_ee = 1; w_ie = 4; w_ei = 13; w_ii = 11;
    a_e = 1.2; theta_e = 2.8; a_i = 1; theta_i = 4;
    tau_e = 10; tau_i = 10;
    ff_e = 0; ff_i = 0;
end
if strcmp(parameter_set,'Bistable')
    w_ee = 12; w_ie = 4; w_ei = 13; w_ii = 11;
    a_e = 1.2; theta_e = 2.8; a_i = 1; theta_i = 4;
    tau_e = 10; tau_i = 10;
    ff_e = 0; ff_i = 0;
end
if strcmp(parameter_set,'Double Bistable')
    w_ee = 13; w_ie = 4; w_ei = 20; w_ii = 2;
    a_e = 1.2; theta_e = 2.7; a_i = 5; theta_i = 3.7;
    tau_e = 10; tau_i = 10;
    ff_e = 0; ff_i = 0;
    % ff_e = 0.6; ff_i = 0;
end
if strcmp(parameter_set,'Tristable')
    w_ee = 13; w_ie = 4; w_ei = 22; w_ii = 2;
    a_e = 1.5; theta_e = 2.5; a_i = 6; theta_i = 4.3;
    tau_e = 10; tau_i = 10;
    ff_e = 0; ff_i = 0;
end
if strcmp(parameter_set,'Sustained Oscillations')
    w_ee = 16; w_ie = 12; w_ei = 15; w_ii = 3;
    a_e = 1.3; theta_e = 4; a_i = 2; theta_i = 3.7;
    tau_e = 10; tau_i = 10;
    ff_e = 0; ff_i = 0;
    ff_e = 1.5; ff_i = 0;
end

%    1    2    3    4    5   6       7   8       9     10    11   12
p = [w_ee w_ie w_ei w_ii a_e theta_e a_i theta_i tau_e tau_i ff_e ff_i];
syms re_ ri_ w_ee_ w_ie_ w_ei_ w_ii_ a_e_ theta_e_ a_i_ theta_i_ tau_e_ tau_i_ ff_e_ ff_i_
vars_ = [re_ ri_]; p_ = [w_ee_ w_ie_ w_ei_ w_ii_ a_e_ theta_e_ a_i_ theta_i_ tau_e_ tau_i_ ff_e_ ff_i_];
rmin = -0.25; rmax = 0.75; 
%rmin = -0.05; rmax = 0.15;

% Speed function -----
model = 'Wilson Cowan 1972';
S = @(x,theta,a) 1./(1+exp(-a*(x-theta))) - 1./(1+exp(a*theta));
if strcmp(model,('Wilson Cowan 1972'))
    dredt = @(re,ri,p) ( -re + (1-re).*S( p(1)*re-p(2)*ri+p(11),p(6),p(5)) ) / p(9);
    dridt = @(re,ri,p) ( -ri + (1-ri).*S( p(3)*re-p(4)*ri+p(12),p(8),p(7)) ) / p(10);
end
drdt = @(re,ri,p)[dredt(re,ri,p); dridt(re,ri,p)];

% Initialization -----
t0 = 0; tmax = 250; dt = 0.1; % s
T = (t0:dt:tmax)'; nT = length(T);

n_IC_1D = 7; r_Vals =linspace(rmin,rmax,n_IC_1D);
re_IC = repmat(r_Vals,1,n_IC_1D);
ri_IC = []; for k = 1:n_IC_1D; ri_IC = [ri_IC repmat(r_Vals(k),1,n_IC_1D)]; end

n_IC = length(re_IC);
re = zeros(n_IC,nT); ri = zeros(n_IC,nT);
n_All_Quiv = 20; r_All_Quiv = linspace(rmin,rmax,n_All_Quiv);
n_All_Grad = 100; r_All_Grad = linspace(rmin,rmax,n_All_Grad);

% Numerical analysis -----
for k_IC = 1:n_IC
    re(k_IC,1) = re_IC(k_IC); ri(k_IC,1) = ri_IC(k_IC);
    for kt = 1:nT-1
        re(k_IC,kt+1) = re(k_IC,kt)+dt*dredt(re(k_IC,kt),ri(k_IC,kt),p);
        ri(k_IC,kt+1) = ri(k_IC,kt)+dt*dridt(re(k_IC,kt),ri(k_IC,kt),p);
    end
end

% Graphics -----
FontSize = 20; FP_Size = 50; IC_Size = 20; Dynamics_LineWidth = 3; Nullcline_LineWidth = 4; FP_LineWidth = 5; LC_LineWidth = 5;
S_FaceColor{1} = [1 1 1]; S_FaceColor{2} = [0 0 0]; S_FaceColor{3} = [1 0 0];  
FP_FaceColor = ['w' 'w' 'r' 'w' 'w' 'r'];
FP_Symbol =    [' ' 'x' ' ' ' ' '.' ' '];
n_Color_Map = 256; Color_Map = turbo(n_Color_Map); field_pow = 0;
last_period = round(0.5*nT):nT;
stab_criterion = 0.01;

figure(1); clf; hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize); colormap(Color_Map);
title('phase portrait')

[re_Grad,ri_Grad] = meshgrid(r_All_Grad,r_All_Grad);
dredt_Grad = dredt(re_Grad,ri_Grad,p);
dridt_Grad = dridt(re_Grad,ri_Grad,p);
dpdt_theta = angle(dredt_Grad+i*dridt_Grad);
dpdt_theta_n = ceil((n_Color_Map-1)*(dpdt_theta+pi)/2/pi)+1;
for ke = 1:n_All_Grad
    for ki = 1:n_All_Grad
        Field_Color(ke,ki,1) = Color_Map(dpdt_theta_n(ke,ki),1);
        Field_Color(ke,ki,2) = Color_Map(dpdt_theta_n(ke,ki),2);
        Field_Color(ke,ki,3) = Color_Map(dpdt_theta_n(ke,ki),3);
    end
end
imagesc(r_All_Grad,r_All_Grad,Field_Color)

[re_Quiv,ri_Quiv] = meshgrid(r_All_Quiv,r_All_Quiv);
dredt_Quiv = dredt(re_Quiv,ri_Quiv,p);
dridt_Quiv = dridt(re_Quiv,ri_Quiv,p);
quiver(re_Quiv,ri_Quiv,dredt_Quiv,dridt_Quiv,1,'b','filled')

fpe = fimplicit(dredt(re_,ri_,p)==0,[rmin, rmax, rmin, rmax],'c','LineWidth',Nullcline_LineWidth);
fpi = fimplicit(dridt(re_,ri_,p)==0,[rmin, rmax, rmin, rmax],'g','LineWidth',Nullcline_LineWidth);
n_Stab_FP = 0; n_Stab_LC = 0;
for k_IC = 1:n_IC
    plot(re(k_IC,1),ri(k_IC,1),'b.','MarkerSize',IC_Size)
    plot(re(k_IC,:),ri(k_IC,:),'b','LineWidth',Dynamics_LineWidth)

    if std(re(k_IC,last_period))/mean(re(k_IC,last_period)) < stab_criterion
        
      %  if abs((re(k_IC,nT)-re(k_IC,nT-1))/(re(k_IC,nT)+re(k_IC,nT-1))) < stab_criterion && abs((ri(k_IC,nT)-ri(k_IC,nT-1))/(ri(k_IC,nT)+ri(k_IC,nT-1))) < stab_criterion
        n_Stab_FP = n_Stab_FP + 1;
        Stab_FP.re(n_Stab_FP) = re(k_IC,nT);
        Stab_FP.ri(n_Stab_FP) = ri(k_IC,nT);
    else
        n_Stab_LC = n_Stab_LC + 1;
        Stab_LC.re(n_Stab_LC,:) = re(k_IC,last_period);
        Stab_LC.ri(n_Stab_LC,:) = ri(k_IC,last_period);
    end
end
for k_Stab_FP = 1:n_Stab_FP
    plot(Stab_FP.re(k_Stab_FP),Stab_FP.ri(k_Stab_FP),'r.','MarkerSize',FP_Size)
end
for k_Stab_FP = 1:n_Stab_LC
    plot(Stab_LC.re(n_Stab_LC,:),Stab_LC.ri(n_Stab_LC,:),'r','LineWidth',LC_LineWidth)
end
axis([rmin rmax rmin rmax]); axis square
xlabel('re (au)'); ylabel('ri (au)')

figure(2); clf; 
nL = ceil(sqrt(n_IC)); nC = nL;
for k_IC = 1:n_IC
    subplot(nL,nC,k_IC); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize);
    title(['re / IC #' num2str(k_IC)])
    for k_Stab_FP = 1:n_Stab_FP
        plot([0 tmax],[Stab_FP.re(k_Stab_FP) Stab_FP.re(k_Stab_FP)],'r','LineWidth',FP_LineWidth)
    end
    plot(T,re(k_IC,:),'b','LineWidth',Dynamics_LineWidth)
    axis([0 tmax rmin rmax]);
    xlabel('time (ms)'); ylabel('re (au)')
end

figure(3); clf; 
nL = ceil(sqrt(n_IC)); nC = nL;
for k_IC = 1:n_IC
    subplot(nL,nC,k_IC); hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize);
    title(['ri / IC #' num2str(k_IC)])
    for k_Stab_FP = 1:n_Stab_FP
        plot([0 tmax],[Stab_FP.ri(k_Stab_FP) Stab_FP.ri(k_Stab_FP)],'r','LineWidth',FP_LineWidth)
    end
    plot(T,ri(k_IC,:),'b','LineWidth',Dynamics_LineWidth)
    axis([0 tmax rmin rmax]);
    xlabel('time (ms)'); ylabel('re (au)')
end






















disp('--------------------------------------------------------------')
warning('on')  
toc

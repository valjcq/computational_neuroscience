clear
disp('--------------------------------------------------------------')
warning('off')

% Time -----
t0 = 0; tmax = 10; dt = 1e-3; % s

% Variables -----
syms x1_ x2_
vars_ = [x1_ x2_];

% Models -----
Model_Number = 13;
if Model_Number == 1
    Model_Name = 'Synergy model';
    par = []; par_ = [];
    x10 = 0.6; x20 = 1.6;
    xmin = -0.1; xmax = 2;
    dx1dt = @(x1,x2,par) -x1+x1.*x2;
    dx2dt = @(x1,x2,par) -x2+x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 2
    Model_Name = 'Synergy II model';
    par = []; par_ = [];
    x10 = 1.5; x20 = 1;
    xmin = -0.1; xmax = 3.5;
    dx1dt = @(x1,x2,par) x1.*(x1-3)+2*x1.*x2;
    dx2dt = @(x1,x2,par) x2.*(x2-2)+x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end

if Model_Number == 3
    Model_Name = 'Synergy III model';
    par = []; par_ = [];
    x10 = 3; x20 = 1;
    xmin = -1; xmax = 5;
    dx1dt = @(x1,x2,par) x1.*(x1-3)+x1.*x2;
    dx2dt = @(x1,x2,par) x2.*(x2-4)+2*x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 4
    Model_Name = 'Synergy IV model';
    par = []; par_ = [];
    x10 = 4; x20 = 2;
    xmin = -1; xmax = 8;
    dx1dt = @(x1,x2,par) x1.*(x1/2-3)+x1.*x2;
    dx2dt = @(x1,x2,par) x2.*(x2-6)+2*x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 5
    Model_Name = 'Competition model';
    par = []; par_ = [];
    x10 = 0.1; x20 = 0.11;
    xmin = -0.1; xmax = 2;
    dx1dt = @(x1,x2,par) x1-x1.*x2;
    dx2dt = @(x1,x2,par) x2-x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 6
    Model_Name = 'Competition II model';
    par = []; par_ = [];
    x10 = 0.1; x20 = 0.11;
    xmin = -0.1; xmax = 3.5;
    dx1dt = @(x1,x2,par) x1.*(3-x1)-2*x1.*x2;
    dx2dt = @(x1,x2,par) x2.*(2-x2)-x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 7
    Model_Name = 'Competition III model';
    par = []; par_ = [];
    x10 = 0.1; x20 = 0.11;
    xmin = -1; xmax = 5;
    dx1dt = @(x1,x2,par) x1.*(3-x1)-x1.*x2;
    dx2dt = @(x1,x2,par) x2.*(4-x2)-2*x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 8
    Model_Name = 'Competition IV model';
    par = []; par_ = [];
    x10 = 0.1; x20 = 0.11;
    xmin = -1; xmax = 8;
    dx1dt = @(x1,x2,par) x1.*(3-x1/2)-x1.*x2;
    dx2dt = @(x1,x2,par) x2.*(6-x2)-2*x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 9
    Model_Name = 'Oscillation I model';
    par = []; par_ = [];
    x10 = 0.6; x20 = 0.6;
    xmin = -0.1; xmax = 2;
    dx1dt = @(x1,x2,par) x1-x1.*x2;
    dx2dt = @(x1,x2,par) -x2+x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 10
    Model_Name = 'Oscillation II model';
    par = []; par_ = [];
    x10 = 0.75; x20 = 0.75;
    xmin = -0.1; xmax = 1;
    dx1dt = @(x1,x2,par) x1-2*x1.*x2;
    dx2dt = @(x1,x2,par) -1/2*x2+x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 11
    Model_Name = 'Oscillation III model';
    par = []; par_ = [];
    x10 = 1; x20 = 0.2;
    xmin = -0.1; xmax = 2.5;
    dx1dt = @(x1,x2,par) x1-2*x1.*x2;
    dx2dt = @(x1,x2,par) -x2+x1.*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 12
    Model_Name = 'Excitation/Inhibition model';
    par = []; par_ = [];
    x10 = 0.5; x20 = 0.5;
    xmin = -0.1; xmax = 7;
    dx1dt = @(x1,x2,par) x1-2*x2+1;
    dx2dt = @(x1,x2,par) x1-x2-1;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 13
    Model_Name = 'Compartimental A emptying I';
    k1 = 0; r12 = 1; r2 = 1; par = [k1 r12 r2]; syms k1_ r12_ r2_ ; par_ = [k1_ r12_ r2_];
    x10 = 1; x20 = 0;
    xmin = -0.1; xmax = 2;
    dx1dt = @(x1,x2,par) par(1)-par(2)*x1;
    dx2dt = @(x1,x2,par) par(2)*x1-par(3)*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 14
    Model_Name = 'Compartimental A emptying II';
    k1 = 0; r12 = 1; r2 = 1; par = [k1 r12 r2]; syms k1_ r12_ r2_ ; par_ = [k1_ r12_ r2_];
    x10 = 1; x20 = 1;
    xmin = -0.1; xmax = 2;
    dx1dt = @(x1,x2,par) par(1)-par(2)*x1;
    dx2dt = @(x1,x2,par) par(2)*x1-par(3)*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 15
    Model_Name = 'Compartimental B emptying I';
    k1 = 0; r12 = 1; r21 = 1; r2 = 1; par = [k1 r12 r21 r2]; syms k1_ r12_ r21_ r2_ ; par_ = [k1_ r12_ r21_ r2_];
    x10 = 1; x20 = 0;
    xmin = -0.1; xmax = 1.5;
    dx1dt = @(x1,x2,par) par(1)-par(2)*x1+par(3)*x2;
    dx2dt = @(x1,x2,par) par(2)*x1-par(3)*x2-par(4)*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 16
    Model_Name = 'Compartimental B emptying II';
    k1 = 0; r12 = 1; r21 = 1; r2 = 1; par = [k1 r12 r21 r2]; syms k1_ r12_ r21_ r2_ ; par_ = [k1_ r12_ r21_ r2_];
    x10 = 0; x20 = 1;
    xmin = -0.1; xmax = 1.5;
    dx1dt = @(x1,x2,par) par(1)-par(2)*x1+par(3)*x2;
    dx2dt = @(x1,x2,par) par(2)*x1-par(3)*x2-par(4)*x2;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end
if Model_Number == 17
    Model_Name = 'Compartimental C';
    r1 = 0; r12 = 1; par = [r1 r12]; syms r1_ r12_; par_ = [r1_ r12_];
    x10 = 1; x20 = 0;
    xmin = -0.1; xmax = 2;
    dx1dt = @(x1,x2,par) -par(1)*x1-par(2)*x1;
    dx2dt = @(x1,x2,par) par(2)*x1;
    Var_1_Name = 'x1'; Var_2_Name = 'x2'; Unit_Name = 'au'; Time_Unit = 'au';
end

disp(['*** ' Model_Name ' ***'])

% Functions -----
dxdt = @(x1,x2,par)[dx1dt(x1,x2,par); dx2dt(x1,x2,par)];
dxdt_ = dxdt(x1_,x2_,par_);
disp(['Function: dx1dt = ' char(simplify(dxdt_(1)))]);
disp(['Function: dx2dt = ' char(simplify(dxdt_(2)))]);

% Initialization -----
T = (t0:dt:tmax)'; nT = length(T);
x1 = zeros(1,nT); x2 = zeros(1,nT);
x1(1) = x10; x2(1) = x20;

% Symbolic analysis -----
FP_ = solve(dxdt_,vars_);
Jacobian_ = jacobian(dxdt_,vars_);
disp(['Jacobian: J = (' char(simplify(Jacobian_)) ')']);
nFP = size(FP_.x1_,1);
Stability = zeros(1,nFP);
for kFP = 1:nFP
    J_FP_ = subs(Jacobian_,vars_,[FP_.x1_(kFP) FP_.x2_(kFP)]);
    [eigvect, eigenval] = eig(J_FP_);
    EigVal_{kFP} = [eigenval(1,1),eigenval(2,2)];
    EigVect_{kFP} = eigvect;
    disp(['--- Fixed Point(' num2str(kFP) '): [' char(simplify(FP_.x1_(kFP))) ',' char(simplify(FP_.x2_(kFP))) ']']);
    disp(['Eigen Values(' num2str(kFP) '): ' char(simplify(EigVal_{kFP}))]);
    disp(['Eigen Vectors(' num2str(kFP) '): ' char(simplify(EigVect_{kFP}))]);
end

% Numerical analysis -----
for kt = 1:nT-1; x1(kt+1) = x1(kt)+dt*dx1dt(x1(kt),x2(kt),par); x2(kt+1) = x2(kt)+dt*dx2dt(x1(kt),x2(kt),par); end
FP.x1 = double(subs(FP_.x1_,par_,par)); FP.x2 = double(subs(FP_.x2_,par_,par));
for kFP = 1:nFP
    EigVal{kFP} = double(subs(EigVal_{kFP},par_,par));
    if isreal(EigVal{kFP})
        if EigVal{kFP}(1)>0 && EigVal{kFP}(2)>0; Nature{kFP} = 'unstable node'; Stability(kFP) = 1; end
        if sign(EigVal{kFP}(1)*EigVal{kFP}(2))<=0; Nature{kFP} = 'saddle node'; Stability(kFP) = 2; end
        if EigVal{kFP}(1)<=0 && EigVal{kFP}(2)<=0; Nature{kFP} = 'stable node'; Stability(kFP) = 3; end
    else
        if real(EigVal{kFP}(1))>0; Nature{kFP} = 'unstable focus'; Stability(kFP) = 4; end
        if real(EigVal{kFP}(1))==0; Nature{kFP} = 'center'; Stability(kFP) = 5; end
        if real(EigVal{kFP}(1))<0; Nature{kFP} = 'stable focus'; Stability(kFP) = 6; end
    end
    EigVect{kFP} = double(subs(EigVect_{kFP},par_,par));
end

% Graphics -----
FontSize = 20; FP_FontSize = 18; LineWidth = 3; FP_Size = 20; IC_Size = 10;
S_FaceColor{1} = [1 1 1]; S_FaceColor{2} = [0 0 0]; S_FaceColor{3} = [1 0 0];
FP_FaceColor = ['w' 'w' 'r' 'w' 'w' 'r']; FP_Symbol =    [' ' 'x' ' ' ' ' '.' ' '];
Stability_Line{1} = '--'; Stability_Line{2} = '--'; Stability_Line{3} = ''; Stability_Line{4} = '--'; Stability_Line{5} = '--'; Stability_Line{6} = '';
n_Color_Map = 256; Color_Map = turbo(n_Color_Map); field_pow = 0;
n_All_Quiv = 20; x_All_Quiv = linspace(xmin,xmax,n_All_Quiv);
n_All_Grad = 100; x_All_Grad = linspace(xmin,xmax,n_All_Grad);
x_All = linspace(xmin,xmax,25);
EigVectScaling = 0.25; QuiverScale = 1; QuiverLineWidth = 3; MaxHeadSize = 3;
Eig_Vect_Color = 'r'; dx_text = (xmax-xmin)/20;

figure(1); clf; set(gcf,'Color','white');
for k = 1:2
    eval(['x = x' num2str(k) ';'])
    eval(['Var_Name = Var_' num2str(k) '_Name;'])
    subplot(1,2,k); hold on; box on; set(gca,'FontSize',FontSize)
    title([Var_Name ' (' Unit_Name ')'])
    for kFP = 1:nFP
        eval(['FPx = FP.x' num2str(k) '( '  num2str(kFP) ');'])
        plot([0 tmax],[FPx FPx],['r' Stability_Line{Stability(kFP)}],'LineWidth',LineWidth)
        text(0.99*tmax,FPx+dx_text,Nature{kFP},'Color','red','FontSize',FP_FontSize,'HorizontalAlignment','right');
    end
    plot(T,x,'b','LineWidth',LineWidth)
    plot(0,x(1),'bo','MarkerSize',IC_Size,'MarkerFaceColor','b')
    axis([0 tmax xmin xmax]);
    xlabel(['time (' Time_Unit ')']); ylabel([Var_Name ' (' Unit_Name ')'])
end

figure(2); clf; hold on; box on; set(gcf,'Color','white'); set(gca,'FontSize',FontSize)
title(['phase portrait : ' Model_Name])
[x1_Grad,x2_Grad] = meshgrid(x_All_Grad,x_All_Grad);
dx1dt_Grad = dx1dt(x1_Grad,x2_Grad,par);
dx2dt_Grad = dx2dt(x1_Grad,x2_Grad,par);
dpdt_theta = angle(dx1dt_Grad+i*dx2dt_Grad);
dpdt_theta_n = ceil((n_Color_Map-1)*(dpdt_theta+pi)/2/pi)+1;
for k1 = 1:n_All_Grad
    for k2 = 1:n_All_Grad
        Field_Color(k1,k2,1) = Color_Map(dpdt_theta_n(k1,k2),1);
        Field_Color(k1,k2,2) = Color_Map(dpdt_theta_n(k1,k2),2);
        Field_Color(k1,k2,3) = Color_Map(dpdt_theta_n(k1,k2),3);
    end
end
imagesc(x_All_Grad,x_All_Grad,Field_Color)
[x1_Quiv,x2_Quiv] = meshgrid(x_All_Quiv,x_All_Quiv);
dx1dt_Quiv = dx1dt(x1_Quiv,x2_Quiv,par);
dx2dt_Quiv = dx2dt(x1_Quiv,x2_Quiv,par);
quiver(x1_Quiv,x2_Quiv,dx1dt_Quiv,dx2dt_Quiv,QuiverScale,'b','filled','LineWidth',QuiverLineWidth)
plot([xmin xmax],[0 0],'k','LineWidth',LineWidth)
plot([0 0],[xmin xmax],'k','LineWidth',LineWidth)
fimplicit(dx1dt(x1_,x2_,par)==0,[xmin, xmax, xmin, xmax],'c','LineWidth',LineWidth);
fimplicit(dx2dt(x1_,x2_,par)==0,[xmin, xmax, xmin, xmax],'g','LineWidth',LineWidth);
for kFP = 1:nFP
    FP_x1 = FP.x1(kFP); FP_x2 = FP.x2(kFP);
    if isreal(EigVal{kFP})
        for k_Eig = 1:2
            dx1 = EigVect{kFP}(1,k_Eig)/(xmax-xmin)*EigVectScaling;
            dx2 = EigVect{kFP}(2,k_Eig)/(xmax-xmin)*EigVectScaling;
            if EigVal{kFP}(k_Eig)<0
                quiver(FP_x1-dx1,FP_x2-dx2,dx1,dx2,QuiverScale,Eig_Vect_Color,'LineWidth',QuiverLineWidth,'MaxHeadSize',MaxHeadSize)
                quiver(FP_x1+dx1,FP_x2+dx2,-dx1,-dx2,QuiverScale,Eig_Vect_Color,'LineWidth',QuiverLineWidth,'MaxHeadSize',MaxHeadSize)
            else
                quiver(FP_x1,FP_x2,dx1,dx2,QuiverScale,Eig_Vect_Color,'LineWidth',QuiverLineWidth,'MaxHeadSize',MaxHeadSize)
                quiver(FP_x1,FP_x2,-dx1,-dx2,QuiverScale,Eig_Vect_Color,'LineWidth',QuiverLineWidth,'MaxHeadSize',MaxHeadSize)
            end
        end
    end
    plot(FP_x1,FP_x2,['ro'],'MarkerSize',FP_Size,'LineWidth',LineWidth,'MarkerFaceColor',FP_FaceColor(Stability(kFP)));
    plot(FP_x1,FP_x2,['r' FP_Symbol(Stability(kFP))],'LineWidth',LineWidth,'MarkerSize',FP_Size);
end
plot(x1(1),x2(1),'bo','MarkerSize',IC_Size,'MarkerFaceColor','b')
plot(x1,x2,'b','LineWidth',LineWidth)
axis([xmin xmax xmin xmax]); axis square
xlabel([Var_1_Name ' (' Unit_Name ')']); ylabel([Var_2_Name ' (' Unit_Name ')'])

disp('--------------------------------------------------------------')
warning('on')

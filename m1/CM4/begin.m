clear
syms dxdt y_ x_ a_
y_ = x_^2+2*a_*x_+a_^2
pretty(y_)
simplify(y_)
pretty(simplify(y_))
dxdt_ = x_^2-a_
disp(['dx/dt(x) = ' char(dxdt_)])
dxdt_a_ = subs(dxdt_,[x_],[a_])
% dxdt_a_ = subs(dxdt_,[x1_ x2_],[a1_ a2_])
% vars_ = [x1_ x2_]
% pars_ = [a1_ a2_]
% dxdt_a_ = subs(dxdt_,vars_,pars_)
dxdt = double(subs(dxdt_,[x_ a_],[2 1]))
FP_ = solve(dxdt_,x_)
a = 1; FP = double(subs(FP_,a_,a))
J_ = jacobian(dxdt_,x_)
[EigenVector_, EigenValue_] = eig(J_);
Eigen_Value(1) = double(subs(EigenValue_,x_,FP(1)))
Eigen_Value(2) = double(subs(EigenValue_,x_,FP(2)))
Eigen_Value
d = @(x,y) sqrt(x.^2+y.^2);
n = 10; u = rand(1,n); v = rand(1,n);
d(u,v)
d(x_,y_)
dxdt = @(x,a) x.^2-a
Ep = @(rmax) -integral(@(x)dxdt(x,a),0,rmax);
Ep(5)
real(Eigen_Value(1))
imag(Eigen_Value(2))
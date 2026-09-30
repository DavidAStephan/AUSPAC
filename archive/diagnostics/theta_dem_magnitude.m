% theta_dem_magnitude.m -- how big is the theta_dem EC term in simulation? (2026-08-03)
% Question (briefing follow-up): quantify the flow contribution -theta_dem*yhat_nm_dem(-1)
% inside dln_Q_nm_dem (and the nmk mirror) under the production stochastic simulation,
% POST weight-closure rescale. Companion evidence for the ECB output-gap-identity briefing.
% Gate-class run (recompiles the shared archive/au_pac/) -- NEVER run concurrently with gates.
% Solve/sim machinery mirrors gates/check_identities.m (decision-rule T,R; fixed seed).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
P = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'theta_dem_magnitude');
dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));
rng(12345); H = 6000; burn = 1000;
Y = zeros(n,H); for t=2:H, Y(:,t) = T*Y(:,t-1) + R*(stdv.*randn(ne,1)); end
Y = Y(:,burn+1:end);
gv = @(v) Y(row(v),:);

td  = P('theta_dem'); tdn = P('theta_dem_nmk');
x   = gv('yhat_nm_dem');   xn  = gv('yhat_nmk_dem');
d   = gv('dln_Q_nm_dem');  dn  = gv('dln_Q_nmk_dem');
ec  = -td  * x(1:end-1);   % EC flow contribution at t (reads the lag); fraction-class, x100 to %
ecn = -tdn * xn(1:end-1);
d2  = d(2:end); dn2 = dn(2:end);
fprintf('\n===== theta_dem magnitude (H=%d kept sim quarters, REGIME=0, post-rescale) =====\n', H-burn);
fprintf('theta_dem=%.3g (au_pac.mod)  theta_dem_nmk=%.3g   EC-channel half-life ln(2)/theta = %.1f q\n', td, tdn, log(2)/td);
fprintf('MARKET:  std(yhat_nm_dem) = %.4f%%   std(dln_Q_nm_dem) = %.4f%%/q\n', std(x)*100, std(d)*100);
fprintf('         std(EC term -theta*lag) = %.4f%%/q  = %.1f%% of std(dln_Q_nm_dem)\n', std(ec)*100, 100*std(ec)/std(d2));
fprintf('         max|EC term| over sim = %.4f%%/q   variance share = %.2f%%\n', max(abs(ec))*100, 100*(std(ec)/std(d2))^2);
fprintf('NONMKT:  std(yhat_nmk_dem) = %.4f%%   std(dln_Q_nmk_dem) = %.4f%%/q\n', std(xn)*100, std(dn)*100);
fprintf('         std(EC term) = %.4f%%/q = %.1f%% of std(dln_Q_nmk_dem)   max|.| = %.4f%%/q\n', std(ecn)*100, 100*std(ecn)/std(dn2), max(abs(ecn))*100);
% monetary IRF: the EC term's path under a 1-unit (100bp-class) eps_i impulse
j = find(strcmp(M_.exo_names,'eps_i'),1); Hi = 60;
Yi = zeros(n,Hi); Yi(:,1) = R(:,j)*1.0;
for t=2:Hi, Yi(:,t) = T*Yi(:,t-1); end
xi = Yi(row('yhat_nm_dem'),:); di = Yi(row('dln_Q_nm_dem'),:);
eci = -td*[0 xi(1:end-1)];
[pk,ipk] = max(abs(di)); [pke,ipke] = max(abs(eci));
fprintf('MONETARY (1-unit eps_i, 100bp-class): peak|dln_Q_nm_dem| = %.4f%%/q @Q%d ; peak|EC term| = %.4f%%/q @Q%d  (= %.1f%% of the demand-growth peak)\n', ...
        pk*100, ipk, pke*100, ipke, 100*pke/pk);
fprintf('===============================================================================\n');

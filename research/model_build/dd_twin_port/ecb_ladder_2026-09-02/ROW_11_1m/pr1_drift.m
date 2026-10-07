% pr1_drift -- ROW 11.26 M1: production REGIME=1 employment target n_hat's legs under the permanent ToT shock (pcom_bar @Q399 = 10).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
cd(fileparts(mfilename('fullpath')));
global M_ options_ oo_ %#ok<GVMIS,TLEV>
dynare au_pac.mod -DREGIME=1 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; ns = M_.nstatic; np = M_.npred; nb = M_.nboth; sidx = iv(ns+(1:(np+nb)));
endo = cellstr(M_.endo_names); gi = @(n) find(strcmp(endo,n),1); pn = cellstr(M_.param_names); pp = @(n) M_.params(strcmp(pn,n));
j = find(strcmp(cellstr(M_.exo_names),'eps_tot_perm')); T = 400; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
Y = Y * (log(1.10)/Y(gi('pcom_bar'),399)) ;   % the auspac's W3 size: log(1.10) on the log level
g = @(n) Y(gi(n),:); lag = @(x) [0 x(1:end-1)];
nh = g('n_hat'); demleg = pp('a_n_y')*lag(g('yhat_nm_dem'))/pp('w_qn_nm'); rwleg = pp('a_n_rw')*lag(g('ln_rw_level'))/100;
q = [20 40 80 120 160 186 190 200];
L = {'100 n_hat', 100*nh; '100 dn_hat (growth)', 100*[0 diff(nh)]; '100 DEM leg (in)', 100*demleg; '100 RW leg (in)', 100*rwleg; '100 yhat_nm_dem', 100*g('yhat_nm_dem'); 'ln_rw_level (pct)', g('ln_rw_level'); ...
     '100 ln_Q_nm_dem', 100*g('ln_Q_nm_dem'); '100 ln_QN_nm', 100*g('ln_QN_nm'); '100 ln_K_nm', 100*g('ln_K_nm'); '100 u_gap', 100*g('u_gap'); 'i_gap', g('i_gap'); 'wage lvl % cum pi_w', cumsum(g('pi_w')); '100 ln_n_level_nm', 100*g('ln_n_level_nm'); '100 pac_exp_n_nm', 100*g('pac_expectation_pac_n_nm'); '100 ln_Q', 100*g('ln_Q')};
fprintf('PR1DRIFT production R1 permanent ToT (pcom_bar log 0.0953)  Q %s ; a_n_y %.4f a_n_rw %.4f rho_n_aux %.4f\n', mat2str(q), pp('a_n_y'), pp('a_n_rw'), pp('rho_n_aux'));
for r = 1:size(L,1), x = L{r,2}; fprintf(['PR1DRIFT   %-22s' repmat(' %+10.6f',1,numel(q)) '\n'], L{r,1}, x(q)); end

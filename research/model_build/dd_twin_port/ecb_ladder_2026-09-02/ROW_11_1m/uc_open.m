% uc_open -- ROW 11.25 M4: the SAME transitory user-cost impulse in production (R0, eps_var_rKB, peak rKB_hat = +1pp) and the auspac (R0, res_AU_RKB_GAP, peak AU_RKB_GAP = +1pp).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
here = fileparts(mfilename('fullpath')); cd(here);
q = [2 4 8 12 20 40 80 120 200];
global M_ options_ oo_ %#ok<GVMIS,TLEV>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; ns = M_.nstatic; np = M_.npred; nb = M_.nboth; sidx = iv(ns+(1:(np+nb)));
endo = cellstr(M_.endo_names); gi = @(n) find(strcmp(endo,n),1); pn = cellstr(M_.param_names); pp = @(n) M_.params(strcmp(pn,n));
j = find(strcmp(cellstr(M_.exo_names),'eps_var_rKB')); assert(~isempty(j)); T = 400; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
[~,k] = max(abs(Y(gi('rKB_hat'),1:40))); Y = Y*(0.01/Y(gi('rKB_hat'),k));
g = @(n) Y(gi(n),:);
L = {'100 rKB_hat (pp)', 100*g('rKB_hat'); '100 ln_ib_level_nm', 100*g('ln_ib_level_nm'); '100 ln_K_nm', 100*g('ln_K_nm'); '100 ln_QN_nm', 100*g('ln_QN_nm'); '100 yhat_nm_dem', 100*g('yhat_nm_dem'); ...
     '100 n_hat', 100*g('n_hat'); '100 u_gap', 100*g('u_gap'); 'i_gap', g('i_gap'); '100 ln_Q', 100*g('ln_Q')};
fprintf('UCO PRODUCTION R0 eps_var_rKB (peak rKB 1pp)  Q %s  params rho_rKB_aux %.4f sigma_nm %.4f theta_kq %.4f lambda_kacc %.4f b0_ib %.4f\n', mat2str(q), pp('rho_rKB_aux'), pp('sigma_nm'), pp('theta_kq'), pp('lambda_kacc'), pp('b0_ib'));
for r = 1:size(L,1), x = L{r,2}; fprintf(['UCO   %-22s' repmat(' %+9.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end
% ---- auspac R0
root = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(n) M_.params(strcmp(M_.param_names, n));
[initB, innov0B, exonB, lastB] = auspac_baseline(200); sim0 = simul_backward_model(initB, 200, innov0B);
innov1 = innov0B; rs = (lastB+1):(lastB+200);
nm = 'res_AU_RKB_GAP'; x0 = innov1{nm}.data; x0(1) = x0(1) + 1; innov1{nm} = dseries(x0, innov1{nm}.dates(1), nm);
s1 = simul_backward_model(initB, 200, innov1);
d = @(n) s1{n}(rs).data' - sim0{n}(rs).data'; dl = @(n) 100*(log(s1{n}(rs).data') - log(sim0{n}(rs).data'));
sc = 1/max(abs(d('AU_RKB_GAP')));
L = {'RKB_GAP (pp)', d('AU_RKB_GAP'); '100 dlog IB_NM', dl('AU_IB_NM'); '100 dlog KB_NM', dl('AU_KB_NM'); '100 QN_NM_L', 100*d('AU_QN_NM_L'); '100 YHAT_NM_DEM', 100*d('AU_YHAT_NM_DEM'); ...
     '100 N_HAT', 100*d('AU_N_HAT'); 'U_GAP', d('AU_U_GAP'); 'I_GAP', d('AU_I_GAP'); '100 dlog YER', dl('AU_YER')};
fprintf('UCO AUSPAC R0 res_AU_RKB_GAP (scaled to peak 1pp, x%.4f)  Q %s  params au_rkb_ar_L1 %.4f sigma_nm_w %.5f au_theta_kq %.4f au_uc_k_ss %.4f au_binv_kacc %.4f au_ecm_pac_binv %.4f\n', sc, mat2str(q), P('au_rkb_ar_L1'), P('sigma_nm_w'), P('au_theta_kq'), P('au_uc_k_ss'), P('au_binv_kacc'), P('au_ecm_pac_binv'));
for r = 1:size(L,1), x = sc*L{r,2}; fprintf(['UCO   %-22s' repmat(' %+9.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end

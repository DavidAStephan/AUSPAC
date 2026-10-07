% p1120_ugap -- ROW 11.20 M1: WHY does production's policy rate park +0.14 pp ann after a permanent +10% commodity price level while the
% auspac's parks -0.05? Production's rule reads 100*u_gap(-1) and pi_au_gap(-1); at Q200 pi = 0 and u_gap = -0.058 pp. Decompose u_gap =
% -ln_n_level + phi_lfp*lfp_gap and the employment target n_hat's drivers (au_pac.mod:2199) beside the auspac's AU_U_GAP/AU_N legs.
% Production: REGIME=0 decision rule, make_shock_csvs.m normalisation (pcom_bar @Q399 = 10). Auspac: R0 backward, class-table arm, IMP 0.1.
% MEASUREMENT ONLY; dynare/ recompiled at REGIME=0 at the end (restores the build). Run from repo root.
REPO = '/Users/davidstephan/Documents/AUSPAC'; IMP = 0.1;
fid = fopen(fullfile(REPO,'research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_20','p1120_ugap_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
qs = [2 4 8 12 20 40 80 120 160 200];
cd(fullfile(REPO,'dynare')); global M_ options_ oo_ %#ok<GVMIS>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; ns = M_.nstatic; np = M_.npred; nb = M_.nboth; sidx = iv(ns+(1:(np+nb)));
endo = cellstr(M_.endo_names); gi = @(n) find(strcmp(endo,n),1); pn = cellstr(M_.param_names); pp = @(n) M_.params(strcmp(pn,n));
j = find(strcmp(cellstr(M_.exo_names),'eps_tot_perm')); assert(~isempty(j), 'eps_tot_perm not found');
T = 400; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
Y = Y * (10/Y(gi('pcom_bar'),399));
g = @(n) Y(gi(n),:);
rep('PRODUCTION eps_tot_perm (REGIME=0; pcom_bar@Q399 = 10):\n%-34s', 'quarter'); rep('%9d', qs); rep('\n');
pr = {'4*i_gap (pp ann)', 4*g('i_gap'); 'pi_au_gap', g('pi_au_gap'); '100*u_gap', 100*g('u_gap'); '-100*ln_n_level', -100*g('ln_n_level'); ...
  '100*phi_lfp*lfp_gap', 100*pp('phi_lfp')*g('lfp_gap'); ...
  ' 100*w_nm*ln_n_level_nm', 100*(pp('share_n_nm')-pp('share_n_nmk')-pp('share_n_ag'))*g('ln_n_level_nm'); ' 100*w_nmk*ln_N_nmk', 100*pp('share_n_nmk')*g('ln_N_nmk'); ...
  ' 100*w_m*ln_N_m', 100*pp('share_n_m')*g('ln_N_m'); ' 100*w_ag*ln_N_ag', 100*pp('share_n_ag')*g('ln_N_ag'); ...
  '100*n_hat', 100*g('n_hat'); '  a_n_y*yhat_nm_dem/w_qn_nm', 100*pp('a_n_y')*g('yhat_nm_dem')/pp('w_qn_nm'); '  a_n_i*i_gap', 100*pp('a_n_i')*g('i_gap'); ...
  '  a_n_pi*pi_au_gap', 100*pp('a_n_pi')*g('pi_au_gap'); '  a_n_u*u_gap', 100*pp('a_n_u')*g('u_gap'); '  a_n_rw*ln_rw_level/100', 100*pp('a_n_rw')*g('ln_rw_level')/100; ...
  '100*yhat_nm_dem', 100*g('yhat_nm_dem'); '100*ln_Q', 100*g('ln_Q'); '100*ln_QN', 100*g('ln_QN')};
for r = 1:size(pr,1), rep('%-34s', pr{r,1}); rep('%+9.4f', pr{r,2}(qs)); rep('\n'); end
rep('params: lambda_i %.4f alpha_i_live %.4f beta_u %.4f phi_lfp %.3f rho_n_aux %.4f a_n_y %.4f a_n_u %.4f w_qn_nm %.4f\n', pp('lambda_i'), pp('alpha_i_live'), pp('beta_u'), pp('phi_lfp'), pp('rho_n_aux'), pp('a_n_y'), pp('a_n_u'), pp('w_qn_nm'));
% ---------------- auspac R0
root = fullfile(REPO,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(nm) M_.params(strcmp(M_.param_names, nm));
[initB, innov0B, exonB, lastB] = auspac_baseline(200); sim0 = simul_backward_model(initB, 200, innov0B);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_tot_perm'),1));
[s1, ~] = shock_run_arm(sh, IMP, innov0B, exonB, initB, 200, lastB);
rs = (lastB+1):(lastB+200); d = @(nm) s1{nm}(rs).data - sim0{nm}(rs).data; dl = @(nm) log(s1{nm}(rs).data) - log(sim0{nm}(rs).data);
rep('\nAUSPAC R0 eps_tot_perm (IMP %.2f):\n%-34s', IMP, 'quarter'); rep('%9d', qs); rep('\n');
tw = {'4*AU_I_GAP (pp ann)', 4*d('AU_I_GAP'); 'AU_PI_GAP', d('AU_PI_GAP'); 'AU_U_GAP', d('AU_U_GAP'); '-100*AU_N_LEVEL', -100*d('AU_N_LEVEL'); ...
  '100*phi_lfp*AU_LFP_GAP', 100*P('au_phi_lfp')*d('AU_LFP_GAP'); ' 100*dlog AU_N', 100*dl('AU_N'); ' 100*AU_NSTAR_L', 100*d('AU_NSTAR_L'); ...
  ' 100*AU_NSUP_L', 100*d('AU_NSUP_L'); ' AU_UBAR_EFF', d('AU_UBAR_EFF'); '100*AU_N_TARGET', 100*d('AU_N_TARGET'); ' 100*AU_N_O', 100*d('AU_N_O'); ...
  ' 100*w*AU_N_HAT', 100*P('au_n_hat_w')*d('AU_N_HAT'); '100*AU_YHAT_NM', 100*d('AU_YHAT_NM'); '100*AU_YHAT_NM_DEM', 100*d('AU_YHAT_NM_DEM'); ...
  '100*dlog AU_YER', 100*dl('AU_YER')};
for r = 1:size(tw,1), rep('%-34s', tw{r,1}); rep('%+9.4f', tw{r,2}(qs)); rep('\n'); end
rep('params: au_taylor_rho %.4f au_taylor_pi_r %.4f au_taylor_u_r %.4f au_phi_lfp %.3f au_n_hat_w %.4f au_n_hat_y %.4f au_ecm_pac_n %.4f\n', ...
    P('au_taylor_rho'), P('au_taylor_pi_r'), P('au_taylor_u_r'), P('au_phi_lfp'), P('au_n_hat_w'), P('au_n_hat_y'), P('au_ecm_pac_n'));
fclose(fid); cd(fullfile(REPO,'dynare')); dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fprintf('P1120 DONE\n');

% p1120_ugap -- ROW 11.20 M1: WHY does production's policy rate park +0.14 pp ann after a permanent +10% commodity price level while the
% auspac's parks -0.05? Production's rule reads 100*u_gap(-1) and pi_au_gap(-1); at Q200 pi = 0 and u_gap = -0.058 pp. Decompose u_gap =
% -ln_n_level + phi_lfp*lfp_gap and the employment target n_hat's drivers (au_pac.mod:2199) beside the auspac's AU_U_GAP/AU_N legs.
% Production: REGIME=0 decision rule, make_shock_csvs.m normalisation (pcom_bar @Q399 = 10). Auspac: R0 backward, class-table arm, IMP 0.1.
% MEASUREMENT ONLY; dynare/ recompiled at REGIME=0 at the end (restores the build). Run from repo root.
REPO = '/Users/davidstephan/Documents/AUSPAC'; IMP = 0.1;
fid = fopen(fullfile(REPO,'research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_20','p1120_pot_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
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
nanrow = nan(1,T); gs = @(n) ifelse_row(gi(n), Y); gl = @(n) 100*gs(n);
pr = {'100*ln_Q', gl('ln_Q'); '100*ln_QN', gl('ln_QN'); '100*ln_QN_nm', gl('ln_QN_nm'); '100*ln_Q_nm_dem', gl('ln_Q_nm_dem'); '100*yhat_nm_dem', gl('yhat_nm_dem'); ...
  '100*ln_K_nm', gl('ln_K_nm'); '100*ln_N_eff', gl('ln_N_eff'); '100*ln_lambdaN', gl('ln_lambdaN'); '100*ln_wdr_cap', gl('ln_wdr_cap'); '100*ln_wdr_dd', gl('ln_wdr_dd'); ...
  '100*qn_m_abs', gl('qn_m_abs'); '100*cum dln_ib_nm', 100*cumsum(gs('dln_ib_nm')); '100*ln_IB', gl('ln_IB'); '100*kappa_mqc*qn_m_abs', 100*pp('kappa_mqc')*gs('qn_m_abs'); '100*w_qn_nm*ln_QN_nm', 100*pp('w_qn_nm')*gs('ln_QN_nm'); '4*i_gap', 4*g('i_gap'); '100*pQ_real/rw', gl('ln_rw_level')};
for r = 1:size(pr,1), rep('%-34s', pr{r,1}); rep('%+9.4f', pr{r,2}(qs)); rep('\n'); end
%rep('params: lambda_i %.4f alpha_i_live %.4f beta_u %.4f phi_lfp %.3f rho_n_aux %.4f a_n_y %.4f a_n_u %.4f w_qn_nm %.4f\n', pp('lambda_i'), pp('alpha_i_live'), pp('beta_u'), pp('phi_lfp'), pp('rho_n_aux'), pp('a_n_y'), pp('a_n_u'), pp('w_qn_nm'));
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
tw = {'100*dlog AU_YER', 100*dl('AU_YER'); '100*AU_QN_NM_L', 100*d('AU_QN_NM_L'); '100*AU_Q_NM_DEM_L', 100*d('AU_Q_NM_DEM_L'); '100*AU_YHAT_NM_DEM', 100*d('AU_YHAT_NM_DEM'); ...
  '100*dlog AU_KB_NM', 100*dl('AU_KB_NM'); '100*AU_ELS_L', 100*d('AU_ELS_L'); '100*AU_WDR_CAP', 100*d('AU_WDR_CAP'); '100*AU_QNM_ABS', 100*d('AU_QNM_ABS'); ...
  '100*dlog AU_IB_NM', 100*dl('AU_IB_NM'); '100*dlog AU_IB', 100*dl('AU_IB'); '4*AU_I_GAP', 4*d('AU_I_GAP'); '4*AU_I10Y_GAP', 4*d('AU_I10Y_GAP')};
for r = 1:size(tw,1), rep('%-34s', tw{r,1}); rep('%+9.4f', tw{r,2}(qs)); rep('\n'); end
%rep('params: au_taylor_rho %.4f au_taylor_pi_r %.4f au_taylor_u_r %.4f au_phi_lfp %.3f au_n_hat_w %.4f au_n_hat_y %.4f au_ecm_pac_n %.4f\n', ...
%    P('au_taylor_rho'), P('au_taylor_pi_r'), P('au_taylor_u_r'), P('au_phi_lfp'), P('au_n_hat_w'), P('au_n_hat_y'), P('au_ecm_pac_n'));
fclose(fid); cd(fullfile(REPO,'dynare')); dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fprintf('P1120POT DONE\n');

function r = ifelse_row(i, Y)
if isempty(i), r = nan(1, size(Y,2)); else, r = Y(i,:); end
end

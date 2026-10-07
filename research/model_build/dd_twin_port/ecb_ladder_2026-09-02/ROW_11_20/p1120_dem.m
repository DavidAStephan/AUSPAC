% p1120_dem -- ROW 11.20 M3: leg-by-leg LEVEL contribution to the non-mining DEMAND accumulation under eps_tot_perm, production
% (dln_Q_nm_dem, au_pac.mod:3150) beside the auspac (AU_Q_NM_DEM_L, consumption_joint.mod). Cumulated deviations x100; constants cancel.
% Production REGIME=0, pcom_bar@Q399 = 10; auspac R0 class arm IMP 0.1. MEASUREMENT ONLY; dynare/ restored at REGIME=0.
REPO = '/Users/davidstephan/Documents/AUSPAC'; IMP = 0.1;
fid = fopen(fullfile(REPO,'research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_20','p1120_dem_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
qs = [4 8 12 20 40 80 120 200];
cd(fullfile(REPO,'dynare')); global M_ options_ oo_ %#ok<GVMIS>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; ns = M_.nstatic; np = M_.npred; nb = M_.nboth; sidx = iv(ns+(1:(np+nb)));
endo = cellstr(M_.endo_names); gi = @(n) find(strcmp(endo,n),1); pn = cellstr(M_.param_names); pp = @(n) M_.params(strcmp(pn,n));
j = find(strcmp(cellstr(M_.exo_names),'eps_tot_perm')); T = 400; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
Y = Y * (10/Y(gi('pcom_bar'),399));
g = @(n) rowor(gi(n), Y); c = @(x) 100*cumsum(x);
L = {'C: w_c*m_cnr*dln_c', c(pp('w_c')*pp('m_cnr')*g('dln_c')); 'C rent: w_c*s_crent*(m_crent-m_cnr)*dln_k_dw_use', c(pp('w_c')*pp('s_crent')*(pp('m_crent')-pp('m_cnr'))*g('dln_k_dw_use')); ...
  'IB ex-mining: w_ib*m_ib*(dln_ib - w_ib_m*dln_ib_m)', c(pp('w_ib')*pp('m_ib')*(g('dln_ib')-pp('w_ib_m')*g('dln_ib_m'))); ...
  'IB mining capex spill: w_ib*phi*w_ib_m*dln_ib_m', c(pp('w_ib')*pp('phi_mcapex_dom')*pp('w_ib_m')*g('dln_ib_m')); 'IH: w_ih*m_ih*dln_ih', c(pp('w_ih')*pp('m_ih')*g('dln_ih')); ...
  'G: w_gc*m_g*dln_g', c(pp('w_gc')*pp('m_g')*g('dln_g')); 'IG: w_gi*m_gi*dln_ig', c(pp('w_gi')*pp('m_gi')*g('dln_ig')); ...
  'X oth: w_x*m_xoth*dln_x', c(pp('w_x')*pp('m_xoth')*g('dln_x')); 'X res: w_x*w_x_res*(m_xres-m_xoth)*dln_x_res_use', c(pp('w_x')*pp('w_x_res')*(pp('m_xres')-pp('m_xoth'))*g('dln_x_res_use')); ...
  'X ag', c(pp('w_x')*pp('w_x_ag_val')*(pp('m_xag')-pp('m_xoth'))*g('dln_x_ag_use')); ...
  'M sub: -phi_msub*w_m*(w_m_ne*(dln_m_ne-b*iad)+w_m_e*(dln_m_e-b*iad_e))', c(-pp('phi_msub')*pp('w_m')*(pp('w_m_ne')*(g('dln_m_ne')-pp('beta_m_ne')*g('iad'))+pp('w_m_e')*(g('dln_m_e')-pp('beta_m_e')*g('iad_e'))))};
rep('PRODUCTION eps_tot_perm: cumulated leg contributions to ln_Q_nm_dem (x100)\n%-66s', 'quarter'); rep('%9d', qs); rep('\n');
tot = zeros(1,T); for r = 1:size(L,1), rep('%-66s', L{r,1}); rep('%+9.4f', L{r,2}(qs)); rep('\n'); tot = tot + L{r,2}; end
rep('%-66s', 'SUM of legs'); rep('%+9.4f', tot(qs)); rep('\n%-66s', '100*ln_Q_nm_dem (solve)'); rep('%+9.4f', 100*g('ln_Q_nm_dem')); rep('\n');
x = 100*g('ln_Q_nm_dem'); rep('%-66s', '100*ln_Q_nm_dem @qs'); rep('%+9.4f', x(qs)); rep('\n');
% ---------------- auspac R0
root = fullfile(REPO,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(nm) M_.params(strcmp(M_.param_names, nm));
[initB, innov0B, exonB, lastB] = auspac_baseline(200); sim0 = simul_backward_model(initB, 200, innov0B);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_tot_perm'),1));
[s1, ~] = shock_run_arm(sh, IMP, innov0B, exonB, initB, 200, lastB);
rs = (lastB+1):(lastB+200); rs0 = lastB:(lastB+200);
d = @(nm) s1{nm}(rs).data' - sim0{nm}(rs).data'; dd = @(nm) diff(log(s1{nm}(rs0).data))' - diff(log(sim0{nm}(rs0).data))';
tc = @(x) 100*cumsum(x);
TL = {'C: w_c*m_cnr*AU_DLN_C', tc(P('au_w_c')*P('au_m_cnr')*d('AU_DLN_C')); 'C rent: ...*AU_K_DW_USE', tc(P('au_w_c')*P('au_s_crent')*(P('au_m_crent')-P('au_m_cnr'))*d('AU_K_DW_USE')); ...
  'IB ex-mining', tc(P('au_w_ib')*P('au_m_ib')*(dd('AU_IB')-P('au_w_ib_m')*dd('AU_IB_M'))); 'IB mining capex spill', tc(P('au_w_ib')*P('au_phi_mcapex_dom')*P('au_w_ib_m')*dd('AU_IB_M')); ...
  'IH', tc(P('au_w_ih')*P('au_m_ih')*dd('AU_IH')); 'G', tc(P('au_w_gc')*P('au_m_g')*dd('AU_G')); 'IG', tc(P('au_w_gi')*P('au_m_gi')*dd('AU_IG')); ...
  'X oth', tc(P('au_w_x')*P('au_m_xoth')*dd('AU_X')); 'X res', tc(P('au_w_x')*P('au_w_x_res')*(P('au_m_xres')-P('au_m_xoth'))*d('AU_X_RES_USE')); ...
  'X ag', tc(P('au_w_x')*P('au_w_x_ag_val')*(P('au_m_xag')-P('au_m_xoth'))*d('AU_X_AG_USE')); ...
  'M sub', tc(-P('au_w_m')*P('au_phi_msub')*(dd('AU_M')-(d('AU_IAD')*P('au_w_m_ne')+d('AU_IAD_E')*P('au_w_m_e'))))};
rep('\nAUSPAC R0 eps_tot_perm: cumulated leg contributions to AU_Q_NM_DEM_L (x100)\n%-66s', 'quarter'); rep('%9d', qs); rep('\n');
tot = zeros(1,200); for r = 1:size(TL,1), rep('%-66s', TL{r,1}); rep('%+9.4f', TL{r,2}(qs)); rep('\n'); tot = tot + TL{r,2}; end
rep('%-66s', 'SUM of legs'); rep('%+9.4f', tot(qs)); rep('\n');
x = 100*d('AU_Q_NM_DEM_L'); rep('%-66s', '100*AU_Q_NM_DEM_L (solve)'); rep('%+9.4f', x(qs)); rep('\n');
rep('auspac eq: '); rep('%s\n', 'see consumption_joint.mod AU_Q_NM_DEM_L');
fclose(fid); cd(fullfile(REPO,'dynare')); dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fprintf('P1120DEM DONE\n');
function r = rowor(i, Y)
if isempty(i), r = zeros(1, size(Y,2)); warning('missing'); else, r = Y(i,:); end
end

% p1123_prod -- ROW 11.23 M2: production's R0 eps_i consumption response decomposed into the addends of its own compiled host
% (au_pac.mod:2134, diff(ln_c_level)) and target (c_hat, :2140), so each leg compares with the auspac's (p1123_cons_report.txt).
% REGIME=0 decision rule; normalisation = make_shock_csvs.m's 'i_au_q1' (i_au at Q1 = 0.25 %/q). MEASUREMENT ONLY. Restores REGIME=0.
REPO = '/Users/davidstephan/Documents/AUSPAC';
fid = fopen(fullfile(REPO,'research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_23','p1123_prod_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
cd(fullfile(REPO,'dynare')); global M_ options_ oo_ %#ok<GVMIS>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; sidx = iv(M_.nstatic+(1:(M_.npred+M_.nboth)));
en = cellstr(M_.endo_names); gi = @(n) find(strcmp(en,n),1); pn = cellstr(M_.param_names); P = @(n) M_.params(strcmp(pn,n));
j = find(strcmp(cellstr(M_.exo_names),'eps_i')); T = 60; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
Y = Y * (0.25 / Y(gi('i_au'),1));
v = @(n) Y(gi(n),:)'; L1 = @(x) [0; x(1:end-1)]; D1 = @(x) x - L1(x);
H.EC   = P('b0_c') * (L1(v('c_hat')) - L1(v('ln_c_level')));
H.AR   = P('b1_c') * L1(D1(v('ln_c_level')));
H.PE   = v('pac_expectation_pac_c');
H.RATE = P('b2_c') * L1(v('i_gap'))/100;
H.YGAP = P('b3_c') * v('yhat_au');
H.HTM  = P('b_HtM')*(v('wt_H_real_gap')-v('yhat_au')) + P('b_HtM_tr')*(v('tr_H_real_gap')-v('yhat_au')) + P('b_HtM_pr')*(v('prop_H_real_gap')-v('yhat_au'));
H.WLTH = P('alpha_c_w') * v('wealth_gap') + P('alpha_c_r') * v('pv_r_lh_gap');
H.GN   = P('kappa_c_gn') * L1(v('dln_y_star'));
H.DSR  = P('alpha_DSR') * D1(v('DSR_gap'))/100;
H.DEP  = P('alpha_dep') * D1(v('dep_inc_gap'))/100;
H.WB   = P('alpha_c_wb') * (L1(v('pi_w') - v('pi_c'))/100 + L1(D1(v('ln_n_level'))) + (P('w_sav_T')/P('w_sav_L'))*L1(D1(v('tr_H_real_gap'))));
dx = D1(v('ln_c_level')); nm = fieldnames(H); S = zeros(T,1); for k = 1:numel(nm), S = S + H.(nm{k}); end
rep('p1123_prod -- production REGIME=0 eps_i, i_au Q1 = 0.25 ; host closure max|sum - dln_c_level| = %.3e\n', max(abs(S - dx)));
qs = [2 4 6 8 10 12 15 20 30];
rep('\nHOST addends, cumulated level %%:\n%-10s', 'quarter'); rep('%9d', qs); rep('\n');
for k = 1:numel(nm), c = 100*cumsum(H.(nm{k})); rep('%-10s', nm{k}); rep('%+9.4f', c(qs)); rep('\n'); end
c = 100*v('ln_c_level'); rep('%-10s', 'ln_c_lvl'); rep('%+9.4f', c(qs)); rep('\n');
c = 100*v('ln_C'); rep('%-10s', 'ln_C'); rep('%+9.4f', c(qs)); rep('\n');
G.POT  = ((L1(v('ln_QN_cyc')) - L1(v('ln_QN_g')) - P('phi_fo')*P('w_qn_m')*L1(v('ln_QN_m_cyc')))/P('norm_c_inc'))*P('a_c_y');
G.I    = P('a_c_i') * L1(v('i_gap'))/100;   G.PI = P('a_c_pi') * L1(v('pi_au_gap'))/100;   G.U = P('a_c_u') * L1(v('u_gap'));
G.YH   = P('a_c_yh') * L1(v('yh_ratio_hat'));  G.PV = P('a_c_yh')*P('a_c_pv') * (L1(v('pv_yh')) - L1(v('yh_ratio_hat')));
G.PAYG = P('a_c_PAYG') * L1(v('tau_PAYG_gap'));
G.WT   = P('beta_cl') * (L1(v('wt_H_real_gap')) - L1(v('yh_inc_agg')));
G.TR   = P('beta_ct') * (L1(v('tr_H_real_gap')) - L1(v('tr_H_fisc')) - L1(v('yh_inc_agg')));
G.PROP = P('beta_cp') * (L1(v('prop_H_real_gap')) - L1(v('yh_inc_agg')));
G.WLTH = P('a_c_w') * (L1(v('wealth_gap')) - L1(v('yh_inc_agg')));
gn = fieldnames(G); GS = zeros(T,1); for k = 1:numel(gn), GS = GS + G.(gn{k}); end
rep('\nTARGET c_hat addends (level %%), closure max|sum - c_hat| = %.3e (rho_c_aux = %g):\n%-10s', max(abs(GS - v('c_hat'))), P('rho_c_aux'), 'quarter'); rep('%9d', qs); rep('\n');
for k = 1:numel(gn), rep('%-10s', gn{k}); c = 100*G.(gn{k}); rep('%+9.4f', c(qs)); rep('\n'); end
c = 100*v('c_hat'); rep('%-10s', 'c_hat'); rep('%+9.4f', c(qs)); rep('\n');
fclose(fid); cd(fullfile(REPO,'dynare')); dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fprintf('done\n');

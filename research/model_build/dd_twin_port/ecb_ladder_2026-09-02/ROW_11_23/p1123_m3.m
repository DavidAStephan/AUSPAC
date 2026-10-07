% p1123_m3 -- ROW 11.23 M3: the consumption target's income-composition components on eps_i, auspac R0 vs production REGIME=0, side by side
% (level deviations in %). Auspac arm = class_table_probe's eps_i at impulse 0.25; production normalised i_au Q1 = 0.25. MEASUREMENT ONLY.
REPO = '/Users/davidstephan/Documents/AUSPAC'; root = fullfile(REPO,'auspac');
fid = fopen(fullfile(REPO,'research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_23','p1123_m3_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'model'));
global M_ options_ oo_ %#ok<GVMIS>
qs = [1 2 4 6 8 10 12 15 20];
cd(fullfile(root,'model'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
T = 60; [init, innov0, exon, last] = auspac_baseline(T); sim0 = simul_backward_model(init, T, innov0);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i') & [ARMS.primary],1));
[s1, ~] = shock_run_arm(sh, 0.25, innov0, exon, init, T, last); r = (last+1):(last+T);
d = @(nm) 100*(s1{nm}(r).data - sim0{nm}(r).data);
TW = {'AU_WT_H_REAL_GAP','AU_TR_H_REAL_GAP','AU_TR_H_FISC','AU_PROP_H_REAL_GAP','AU_YH_INC_AGG','AU_WEALTH_GAP','AU_Y_GAP','AU_TAU_PAYG_GAP'};
rep('AUSPAC R0 eps_i (x100, level):\n%-22s', 'quarter'); rep('%9d', qs); rep('\n');
for k = 1:numel(TW), x = d(TW{k}); rep('%-22s', TW{k}); rep('%+9.4f', x(qs)); rep('\n'); end
Pt = @(n) M_.params(strcmp(M_.param_names, n));
rep('auspac params: rho_wth %.4f alpha_wth_y %.4f alpha_wth_u %.4f alpha_wth_payg %.4f | w_sav_l %.4f w_sav_t %.4f w_sav_p %.4f | rho_prop %.4f alpha_prop_y %.4f alpha_prop_i %.4f\n', ...
    Pt('au_rho_wth'), Pt('au_alpha_wth_y'), Pt('au_alpha_wth_u'), Pt('au_alpha_wth_payg'), Pt('au_w_sav_l'), Pt('au_w_sav_t'), Pt('au_w_sav_p'), Pt('au_rho_prop_h'), Pt('au_alpha_prop_y'), Pt('au_alpha_prop_i'));
cd(fullfile(REPO,'dynare'));
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; sidx = iv(M_.nstatic+(1:(M_.npred+M_.nboth)));
en = cellstr(M_.endo_names); gi = @(n) find(strcmp(en,n),1); pn = cellstr(M_.param_names); P = @(n) M_.params(strcmp(pn,n));
j = find(strcmp(cellstr(M_.exo_names),'eps_i')); Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
Y = Y * (0.25 / Y(gi('i_au'),1));
PR = {'wt_H_real_gap','tr_H_real_gap','tr_H_fisc','prop_H_real_gap','yh_inc_agg','wealth_gap','yhat_au','tau_PAYG_gap'};
rep('\nPRODUCTION REGIME=0 eps_i (x100, level):\n%-22s', 'quarter'); rep('%9d', qs); rep('\n');
for k = 1:numel(PR), x = 100*Y(gi(PR{k}),:); rep('%-22s', PR{k}); rep('%+9.4f', x(qs)); rep('\n'); end
rep('prod params: rho_wtH %.4f alpha_wtH_y %.4f alpha_wtH_u %.4f alpha_wtH_tau %.4f | w_sav_L %.4f w_sav_T %.4f w_sav_P %.4f | rho_prop %.4f alpha_prop_y %.4f alpha_prop_i %.4f\n', ...
    P('rho_wtH'), P('alpha_wtH_y'), P('alpha_wtH_u'), P('alpha_wtH_tau'), P('w_sav_L'), P('w_sav_T'), P('w_sav_P'), P('rho_prop'), P('alpha_prop_y'), P('alpha_prop_i'));
fclose(fid); dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fprintf('done\n');

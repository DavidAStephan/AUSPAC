% p111_ugap -- ROW 11.1 M1: WHY is the auspac's eps_g unemployment gap 1/3 of production's (-0.13 vs -0.385)? Decompose both models'
% u_gap = -n_level + phi_lfp*lfp_gap (au_pac.mod:2684; auspac AU_U_GAP = 100*(-AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP)) on eps_g, and the
% auspac's employment-host legs. Production: REGIME=0 decision rule, make_shock_csvs.m's own normalisation (g_gdp_pk = 1.00). Auspac: R0
% backward, class table's eps_g impulse IMP. MEASUREMENT ONLY. Run from repo root with nothing else compiling dynare/.
assert(exist('IMP','var') == 1);
REPO = '/Users/davidstephan/Documents/AUSPAC';
fid = fopen(fullfile(REPO,'research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_1','p111_ugap_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
qs = [1 2 3 4 5 6 8 10 12 16 20];
% ---------------- production
cd(fullfile(REPO,'dynare')); global M_ options_ oo_ %#ok<GVMIS>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
dr = oo_.dr; iv = dr.order_var; ns = M_.nstatic; np = M_.npred; nb = M_.nboth; sidx = iv(ns+(1:(np+nb)));
endo = cellstr(M_.endo_names); gi = @(n) find(strcmp(endo,n),1); pn = cellstr(M_.param_names); pp = @(n) M_.params(strcmp(pn,n));
j = find(strcmp(cellstr(M_.exo_names),'eps_g')); T = 400; Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1;
Y(iv,1) = dr.ghu*u; for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
[~,q] = max(abs(Y(gi('ln_G'),1:40))); Y = Y * (1.00/(100*Y(gi('ln_G'),q)*pp('w_gc')));
rep('PRODUCTION eps_g (REGIME=0), pp or %%:\n%-26s', 'quarter'); rep('%9d', qs); rep('\n');
pr = {'100*u_gap', 100*Y(gi('u_gap'),:); '-100*ln_n_level', -100*Y(gi('ln_n_level'),:); '100*phi_lfp*lfp_gap', 100*pp('phi_lfp')*Y(gi('lfp_gap'),:); ...
      '100*n_hat', 100*Y(gi('n_hat'),:); '100*yhat_nm_dem', 100*Y(gi('yhat_nm_dem'),:); 'i_gap', Y(gi('i_gap'),:); '100*ln_Q', 100*Y(gi('ln_Q'),:)};
for r = 1:size(pr,1), rep('%-26s', pr{r,1}); rep('%+9.4f', pr{r,2}(qs)); rep('\n'); end
rep('params: phi_lfp %.4f alpha_lfp_u %.4f rho_lfp %.4f b0_n %.4f b5_n %.4f a_n_y %.4f w_qn_nm %.4f\n', pp('phi_lfp'), pp('alpha_lfp_u'), pp('rho_lfp'), pp('b0_n'), pp('b5_n'), pp('a_n_y'), pp('w_qn_nm'));
% ---------------- auspac R0
root = fullfile(REPO,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(nm) M_.params(strcmp(M_.param_names, nm));
[initB, innov0B, exonB, lastB] = auspac_baseline(200); sim0 = simul_backward_model(initB, 200, innov0B);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_g'),1));
[s1, ~] = shock_run_arm(sh, IMP, innov0B, exonB, initB, 200, lastB);
rs = (lastB+1):(lastB+200); d = @(nm) s1{nm}(rs).data - sim0{nm}(rs).data; dl = @(nm) log(s1{nm}(rs).data) - log(sim0{nm}(rs).data);
rep('\nAUSPAC R0 eps_g:\n%-26s', 'quarter'); rep('%9d', qs); rep('\n');
tw = {'AU_U_GAP', d('AU_U_GAP'); '-100*AU_N_LEVEL', -100*d('AU_N_LEVEL'); '100*phi_lfp*AU_LFP_GAP', 100*P('au_phi_lfp')*d('AU_LFP_GAP'); ...
      '100*AU_N_HAT', 100*d('AU_N_HAT'); '100*AU_YHAT_NM_DEM', 100*d('AU_YHAT_NM_DEM'); 'AU_I_GAP', d('AU_I_GAP'); '100*dl AU_YER', 100*dl('AU_YER'); ...
      '100*dl AU_N', 100*dl('AU_N'); '100*AU_N_TARGET', 100*d('AU_N_TARGET')};
for r = 1:size(tw,1), rep('%-26s', tw{r,1}); rep('%+9.4f', tw{r,2}(qs)); rep('\n'); end
rep('params: au_phi_lfp %.4f au_alpha_lfp_u %.4f au_rho_lfp %.4f au_ecm_pac_n %.4f au_n_ygap_sr %.4f au_n_dy %.4f au_n_hat_y %.4f\n', ...
    P('au_phi_lfp'), P('au_alpha_lfp_u'), P('au_rho_lfp'), P('au_ecm_pac_n'), P('au_n_ygap_sr'), P('au_n_dy'), P('au_n_hat_y'));
fclose(fid); cd(fullfile(REPO,'dynare')); dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fprintf('done\n');

% p1118_baseline -- ROW 11.18 M1: does the auspac's add-factored no-shock baseline DRIFT the demand-side gap AU_YHAT_NM_DEM, and from which carried
% residual? auspac_baseline's defaults (READ from desc). Prints the gap identity's legs (AU_Q_NM_DEM_L, au_w_qn_nm*AU_QN_NM_L, au_kappa_mqc*AU_QNM_ABS,
% the constant and eps_q) at Q1/Q10/Q50/Q100/Q200, the unemployment gap and its legs, and the carried residuals ranked by their Q1 size among the
% equations that feed the demand aggregate. Also a counterfactual: the same projection with res_carry='none' (no residual carried).
% MEASUREMENT ONLY; run from repo root.
REPO = '/Users/davidstephan/Documents/AUSPAC'; root = fullfile(REPO,'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(fullfile(REPO,'research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_18','p1118_baseline_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(nm) M_.params(strcmp(M_.param_names, nm));
T = 200; qs = [1 10 50 100 150 200];
for mode = {'hosts', 'none'}
    [init, innov0, exon, last, desc] = auspac_baseline(T, struct('res_carry', mode{1}));
    s = simul_backward_model(init, T, innov0); rs = (last+1):(last+T);
    g = @(nm) s{nm}(rs).data;
    rep('\n===== res_carry = %s (window %d, decay %.3g, trend %d)\n', desc.res_carry, desc.res_window, desc.res_decay, desc.trend);
    rep('%-34s', 'quarter'); rep('%12d', qs); rep('\n');
    rows = {'AU_YHAT_NM_DEM', g('AU_YHAT_NM_DEM'); 'AU_Q_NM_DEM_L', g('AU_Q_NM_DEM_L'); 'w_qn_nm*AU_QN_NM_L', P('au_w_qn_nm')*g('AU_QN_NM_L'); ...
            'kappa_mqc*AU_QNM_ABS', P('au_kappa_mqc')*g('AU_QNM_ABS'); 'AU_YHAT_NM', g('AU_YHAT_NM'); 'AU_U_GAP', g('AU_U_GAP'); ...
            '-100*AU_N_LEVEL', -100*g('AU_N_LEVEL'); '100*phi_lfp*AU_LFP_GAP', 100*P('au_phi_lfp')*g('AU_LFP_GAP'); 'AU_PI_C', g('AU_PI_C')};
    for r = 1:size(rows,1), rep('%-34s', rows{r,1}); rep('%+12.4f', rows{r,2}(qs)); rep('\n'); end
    dd = diff(g('AU_YHAT_NM_DEM')); rep('mean d(AU_YHAT_NM_DEM) per q over Q50-200: %+.3e ; over Q1-50: %+.3e\n', mean(dd(50:end)), mean(dd(1:49)));
    X = innov0.data; nz = find(any(abs(X) > 0, 1));
    sz = max(abs(X(:, nz)), [], 1); [~, o] = sort(sz, 'descend');
    rep('carried residuals non-zero: %d ; largest 15 by max|.|:\n', numel(nz));
    for k = o(1:min(15, end)), rep('   %-28s max|.| %.4e  Q1 %+.4e  Q200 %+.4e\n', exon{nz(k)}, sz(k), X(1, nz(k)), X(end, nz(k))); end
end
fclose(fid); fprintf('done\n');

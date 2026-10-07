% nl_baseline_snap -- save (or compare) the R0 no-shock projection's headline levels (T = 200), CWD auspac/model. NL_SNAP=save|compare,
% NL_TAG names the file. Used around a row to measure its effect on the NO-SHOCK forecast exactly (not ex post).
assert(isfile(fullfile(pwd, 'consumption_joint.mod'))); root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; dirv = fullfile(fileparts(root), 'research', 'model_build/programmes/nonlinear_scope_2026-09-26');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, ~, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
V = {'AU_YER', 'AU_Q_M', 'AU_Q_NM', 'AU_IB_M', 'AU_HH_COR', 'AU_N', 'AU_U_GAP', 'AU_PI_AU', 'AU_I_AU', 'AU_Y_GAP', 'AU_Q_NMK', 'AU_N_NMK', 'AU_YHAT_NM_DEM', 'AU_G', 'AU_KH', 'AU_X_RES', ...
     'AU_NFA_GDP', 'AU_TB_GAP', 'AU_S_GAP', 'AU_W_G_GAP', 'AU_YEN', 'AU_NFA_BAR'};   % ROW NL2-A3: six names added so a comparison snapshot can see the row's own object and its neighbours; ROW NL6-C1b: three more (nl6_c1b_controls.m's no-shock |Delta NFA| bound reads AU_NFA_GDP; AU_TB_GAP and AU_S_GAP are the row's own object and the FEER leg it feeds); NL5 re-land (PREREG_NL5_RELAND P8): AU_W_G_GAP and AU_YEN, the Baumol dilution; ROW NL6-C1c: one more, AU_NFA_BAR (nl6_c1c_controls.m's own ΔNFA_BAR≡0 control -- its law is untouched by C1c, so a nonzero delta would be a MEASURED miss, not assumed)
S = struct(); for k = 1:numel(V), S.(V{k}) = s0.(V{k})(rs).data; end
f = fullfile(dirv, ['nl_snap_' getenv('NL_TAG') '.mat']);
if strcmp(getenv('NL_SNAP'), 'save'), save(f, 'S'); fprintf('snap saved %s\n', f); return, end
R = load(fullfile(dirv, ['nl_snap_' getenv('NL_REF') '.mat'])); R = R.S; Q = [1 4 8 20 40 100 200];
fid = fopen(fullfile(dirv, ['nl_snap_' getenv('NL_TAG') '_vs_' getenv('NL_REF') '.txt']), 'w');
fprintf(fid, 'no-shock projection: %s vs %s (R0, T=200)   Q1/Q4/Q8/Q20/Q40/Q100/Q200\n', getenv('NL_TAG'), getenv('NL_REF'));
for k = 1:numel(V)
    a = S.(V{k}); b = R.(V{k});
    if all(a > 0) && all(b > 0), d = 100*(log(a) - log(b)); u = '% level'; else, d = a - b; u = 'abs'; end
    fprintf(fid, '  %-10s %-8s %s\n', V{k}, u, sprintf(' %+9.4f', d(Q)));
end
fclose(fid); fprintf('compare written\n');

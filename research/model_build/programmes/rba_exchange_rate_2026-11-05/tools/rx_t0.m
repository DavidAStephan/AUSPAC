function rx_t0(root, out)
% rx_t0 -- programme RX, row RX1 Tier 0 (register §1.-1131, PREREG_RX1.md), R0 only. Runs the joint model of the tree at `root` (the live record or the
% RX1 clone) from its own auspac_baseline and writes every arm's LEVEL paths to the long CSV `out` (arm,var,h,value); rx_read.py scores the bars
% (t1)-(t5) from two such files. Arms: the no-shock base; the model's own exchange-rate shock (1q, and held 8q); monetary +100 bp; a permanent +10 %
% commodity price. Token 'RX T0 DUMP: DONE'. CWD contract: cd to <root>/auspac/model before compiling.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(root, 'auspac', 'model')); addpath(fullfile(root, 'auspac')); addpath(fullfile(root, 'auspac', 'parity')); addpath(fullfile(root, 'auspac', 'probes'));
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
X0 = innov0.data; ix = @(nm) find(strcmp(exon, nm), 1); rs = (last+1):(last+T);
rho = M_.params(strcmp(M_.param_names, 'au_s_rho'));
arms = {'base', {}; 'eps_s_1q', {'res_AU_S_GAP', 1, -10}; 'eps_s_8q', {'res_AU_S_GAP', 1, -10; 'res_AU_S_GAP', 2:8, -10*(1-rho)}; ...
        'mon_100bp', {'res_AU_I_GAP', 1, 0.25}; 'pcom_perm10', {'res_AU_PCOM_BAR', 1, 0.10}};
V = {'AU_YER','AU_HH_COR','AU_M','AU_X','AU_X_NR','AU_PQ','AU_PI_AU','AU_S_GAP','AU_S_BAR','AU_RER_PQ_GAP','AU_E_L','AU_NFA_GDP','AU_U','AU_I_GAP','AU_PCOM_L','AU_PQ_NM_CYC'};
f = fopen(out, 'w'); fprintf(f, 'arm,var,h,value\n');
pm = M_.param_names; fprintf(f, '#,au_s_mom,0,%.12g\n', M_.params(strcmp(pm, 'au_s_mom')) * any(strcmp(pm, 'au_s_mom')));
fprintf(f, '#,has_lambda_ppp,0,%d\n', any(strcmp(pm, 'au_lambda_ppp')));
for a = 1:size(arms, 1)
    X1 = X0; sp = arms{a, 2};
    for s = 1:size(sp, 1), j = ix(sp{s, 1}); assert(~isempty(j), 'rx_t0: %s is not exogenous', sp{s, 1}); X1(sp{s, 2}, j) = X1(sp{s, 2}, j) + sp{s, 3}; end
    sim = simul_backward_model(init, T, dseries(X1, last+1, exon));
    for v = 1:numel(V)
        x = sim{V{v}}(rs).data;
        for h = 1:T, fprintf(f, '%s,%s,%d,%.12g\n', arms{a, 1}, V{v}, h, x(h)); end
    end
end
fclose(f); fprintf('RX T0 DUMP: DONE (%s)\n', out);
end

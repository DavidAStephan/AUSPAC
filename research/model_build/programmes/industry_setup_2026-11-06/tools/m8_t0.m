function m8_t0(tree, out)
% m8_t0 -- programme IS batch B, review finding M8 (Tier 0, R0, measure only): does a mining output surge stock twice? A +1 % one-quarter
% mining gap (res_AU_QM_GAP) books unsold output into AU_BUF_M, which is in AU_IV_L and so in GDP and AU_Y_GAP; AU_IV_STOCK then stocks again on
% au_psi_iv*AU_Y_GAP(-1). Arm 'cf' re-runs the shock with au_psi_iv = 0 (the stock law blind to the gap) so the IV_STOCK leg's share is measured.
% Dumped: the inventory parts in $bn and the activity paths. CWD is set to <tree>/auspac/model.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); cd(fullfile(tree, 'auspac', 'model'));
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 40; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
V = {'AU_YER','AU_Y_GAP','AU_Q_M','AU_QM_GAP','AU_BUF_M','AU_IV_STOCK','AU_IV_L','AU_YSTAR_L','AU_X_RES','AU_HH_COR','AU_M','AU_U_GAP'};
fid = fopen(out, 'w'); fprintf(fid, 'arm,q,%s\n', strjoin(V, ','));
ip = find(strcmp(cellstr(M_.param_names), 'au_psi_iv')); psi0 = M_.params(ip);
for cf = [0 1]
    M_.params(ip) = psi0*(1 - cf);
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    for a = 0:1
        X = innov0B.data; j = find(strcmp(exonB, 'res_AU_QM_GAP'), 1); assert(~isempty(j), 'm8_t0: res_AU_QM_GAP is not exogenous');
        X(1,j) = X(1,j) + 0.01*a;
        s = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
        D = nan(T, numel(V)); for i = 1:numel(V), D(:,i) = s{V{i}}(rs).data; end
        nm = {'base','qm'}; if cf, nm = {'cf_base','cf_qm'}; end
        for t = 1:T, fprintf(fid, '%s,%d,%s\n', nm{a+1}, t, strjoin(arrayfun(@(v) sprintf('%.15g', v), D(t,:), 'UniformOutput', false), ',')); end
    end
end
M_.params(ip) = psi0; fclose(fid); fprintf('M8 T0 DUMP: DONE %s (au_psi_iv %.6g)\n', out, psi0);
end

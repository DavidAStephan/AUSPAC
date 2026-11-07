function m6_t0(tree, out)
% m6_t0 -- row M6 Tier 0 (the batch B dumper plus the price objects AU_PQ, AU_PQ_NM, AU_P_QNM_L, AU_PI_AU) (PREREG_IS.md): R0 paths on a tree (record or clone), no-shock + four arms, dumped to CSV.
% A name the tree's model lacks is written NaN . CWD is set to <tree>/auspac/model.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); cd(fullfile(tree, 'auspac', 'model'));
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
V = {'AU_YER','AU_HH_COR','AU_G','AU_X','AU_X_NR','AU_Q_NMK','AU_Q_NM','AU_YHAT_NM','AU_Y_GAP','AU_YHAT_NM_DEM','AU_YHAT_NMK_GAP','AU_S_GAP','AU_NFA_GDP','AU_SHE_X','AU_YEN','AU_VN_M','AU_GVAN','AU_U_GAP','AU_TLS','AU_C_RENT_K','AU_TLS_N','AU_XR_TLS','AU_IAD_L','AU_M','AU_X_RES','AU_X_AG','AU_PQ','AU_PQ_NM','AU_P_QNM_L','AU_PI_AU'};
A = {'base', {}, 0; 'eps_g', {'res_AU_G'}, 0.043799636; 'eps_c', {'res_AU_HH_COR'}, 0.018894645; 'eps_s', {'res_AU_S_GAP','res_bs_s_gap'}, -9.9057861; 'eps_i', {'res_AU_I_GAP','res_bs_i_gap'}, 0.25};
fid = fopen(out, 'w'); fprintf(fid, 'arm,q,%s\n', strjoin(V, ','));
for a = 1:size(A,1)
    X = innov0B.data;
    for e = A{a,2}, j = find(strcmp(exonB, e{1}), 1); assert(~isempty(j), 'm6_t0: %s is not exogenous', e{1}); X(1,j) = X(1,j) + A{a,3}; end
    s = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
    D = nan(T, numel(V));
    for i = 1:numel(V), if any(strcmp(M_.endo_names, V{i})), D(:,i) = s{V{i}}(rs).data; end, end
    for t = 1:T, fprintf(fid, '%s,%d,%s\n', A{a,1}, t, strjoin(arrayfun(@(v) sprintf('%.15g', v), D(t,:), 'UniformOutput', false), ',')); end
end
fclose(fid); fprintf('M6 T0 DUMP: DONE %s\n', out);
end

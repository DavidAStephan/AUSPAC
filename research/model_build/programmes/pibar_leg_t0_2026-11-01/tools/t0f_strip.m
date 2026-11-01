function s1 = t0f_strip(initB, T, X1, lastB, exonB, sim0, innov0B, armid)
% t0f_strip -- solves one R0 arm with the listed legs' belief gap stripped through their residuals, a fixed point on the arm's own AU_PIBAR. ENV: T0F_LEGS (comma list, empty = none), T0F_TAG, T0F_DUMP.
L = t0f_legs(); want = strsplit(getenv('T0F_LEGS'), ','); if isempty(want{1}), want = {}; end
rs = (lastB+1):(lastB+T); jT = find(strcmp(exonB, 'AU_PITAR_DEV'), 1); assert(~isempty(jT), 't0f_strip: AU_PITAR_DEV is not exogenous');
X0 = innov0B.data; gap = @(s, X) s{'AU_PIBAR'}(rs).data - X(1:T, jT); g0 = gap(sim0, X0);
idx = []; w = [];
for k = 1:numel(want)
    i = find(strcmp(L(:,1), want{k}), 1); assert(~isempty(i), 't0f_strip: no leg %s', want{k});
    j = find(strcmp(exonB, L{i,2}), 1); assert(~isempty(j), 't0f_strip: %s is not exogenous', L{i,2}); idx(end+1) = j; w(end+1) = L{i,3}; %#ok<AGROW>
end
X = X1; d = zeros(T,1); chg = 0;
for it = 1:12
    s1 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB));
    if isempty(idx), break, end
    new = gap(s1, X1) - g0; chg = max(abs(new - d)); d = new; X = X1;
    for k = 1:numel(idx), X(1:T, idx(k)) = X(1:T, idx(k)) - w(k)*d; end
    if chg < 1e-7 && it > 1, s1 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB)); break, end
end
fprintf('T0F FP | %s | %s | passes %d | last change %.3e\n', getenv('T0F_TAG'), armid, it, chg);
V = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_IH','AU_M','AU_X','AU_G','AU_U_GAP','AU_I_GAP','AU_PI_AU','AU_PQ','AU_RPM_NE_GAP','AU_RPM_E_GAP','AU_P_STAR_L','AU_P_QNM_L','AU_P_M_NE_L','AU_P_IB_L','AU_P_X_L','AU_P_QG_L','AU_P_C_L','AU_E_L','AU_PIBAR','AU_RW_L'};
f = getenv('T0F_DUMP'); new = ~isfile(f); fid = fopen(f, 'a'); c = onCleanup(@() fclose(fid));
if new, fprintf(fid, 'tag,arm,q,%s\n', strjoin(V, ',')); wr(fid, 'all', 'base', sim0, V, rs, T); end
wr(fid, getenv('T0F_TAG'), armid, s1, V, rs, T);
end
function wr(fid, tag, arm, s, V, rs, T)
D = zeros(T, numel(V)); for i = 1:numel(V), D(:,i) = s{V{i}}(rs).data; end
for t = 1:T, fprintf(fid, '%s,%s,%d,%s\n', tag, arm, t, strjoin(arrayfun(@(v) sprintf('%.12g', v), D(t,:), 'UniformOutput', false), ',')); end
end

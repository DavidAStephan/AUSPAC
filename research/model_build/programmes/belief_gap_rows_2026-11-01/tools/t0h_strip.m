function s1 = t0h_strip(initB, T, X1, lastB, exonB, sim0, innov0B, armid)
% t0h_strip -- solves one R0 arm with the belief gap stripped from the wage gap (A) and or the rule (B), a fixed point on the arm's own AU_PIBAR. ENV: T0H_ROWS (A, B, AB or empty), T0H_TAG, T0H_DUMP
global M_
rows = getenv('T0H_ROWS'); rs = (lastB+1):(lastB+T); piR = M_.params(strcmp(M_.param_names, 'au_taylor_pi_r'));
jA = find(strcmp(exonB, 'res_AU_W'), 1); wA = M_.params(strcmp(M_.param_names, 'au_w_anchor')); jT = find(strcmp(exonB, 'AU_PITAR_DEV'), 1); jW = find(strcmp(exonB, 'res_AU_PIW_GAP'), 1); jI = find(strcmp(exonB, 'res_AU_I_GAP'), 1); assert(~isempty(jT) && ~isempty(jW) && ~isempty(jI));
gap = @(s, X) s{'AU_PIBAR'}(rs).data - X(1:T, jT); g0 = gap(sim0, innov0B.data);
X = X1; d = zeros(T,1); chg = 0;
for it = 1:14
    s1 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB));
    if isempty(rows), break, end
    new = gap(s1, X1) - g0; chg = max(abs(new - d)); d = new; X = X1;
    if any(rows == 'A'), X(1:T, jW) = X(1:T, jW) + d; end
    if any(rows == 'B'), X(1:T, jI) = X(1:T, jI) + piR*[0; d(1:T-1)]; end
    if any(rows == 'D'), X(1:T, jA) = X(1:T, jA) - wA*d/100; end
    if chg < 1e-7 && it > 1, s1 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB)); break, end
end
fprintf('T0H FP | %s | %s | passes %d | last change %.3e\n', getenv('T0H_TAG'), armid, it, chg);
V = {'AU_YER','AU_Y_GAP','AU_U_GAP','AU_I_GAP','AU_PI_AU','AU_PQ','AU_PQ_NM','AU_W','AU_RW_L','AU_PIBAR','AU_HH_COR','AU_IB_NM','AU_M','AU_S_GAP'};
f = getenv('T0H_DUMP'); new = ~isfile(f); fid = fopen(f, 'a'); c = onCleanup(@() fclose(fid));
if new, fprintf(fid, 'tag,arm,q,%s\n', strjoin(V, ',')); wr(fid, 'all', 'base', sim0, V, rs, T); end
wr(fid, getenv('T0H_TAG'), armid, s1, V, rs, T);
end
function wr(fid, tag, arm, s, V, rs, T)
D = zeros(T, numel(V)); for i = 1:numel(V), D(:,i) = s{V{i}}(rs).data; end
for t = 1:T, fprintf(fid, '%s,%s,%d,%s\n', tag, arm, t, strjoin(arrayfun(@(v) sprintf('%.12g', v), D(t,:), 'UniformOutput', false), ',')); end
end

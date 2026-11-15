% irf_vars -- audit 2 (2026-11-15, programme CO): R0 response of ANY model variables to a residual impulse, shock minus the no-shock
% path, at a quarter grid. A read: nothing in the model or the record is touched. CWD = auspac/model.
% ENV: IV_EXO  "name:size,name:size" (added in quarter 1 only; IV_HOLD=1 holds it every quarter)
%      IV_VARS "V1,V2,log:V3" (log: prints 100*log ratio, otherwise the plain difference)
%      IV_SET  "param=value,..." (optional overrides of compiled parameters, both paths)      IV_OUT  output file      IV_T (default 120)
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'irf_vars: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 120; if ~isempty(getenv('IV_T')), T = str2double(getenv('IV_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
st = getenv('IV_SET');
if ~isempty(st)
    for kv = strsplit(st, ','), p = strsplit(kv{1}, '='); j = find(strcmp(M_.param_names, strtrim(p{1})), 1);
        assert(~isempty(j), 'irf_vars: %s is not a parameter', p{1}); M_.params(j) = str2double(p{2}); end
end
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); s0 = auspac_simul_bw(initB, T, innov0B);
X = innov0B.data;
for kv = strsplit(getenv('IV_EXO'), ','), p = strsplit(kv{1}, ':'); j = find(strcmp(exonB, strtrim(p{1})), 1);
    assert(~isempty(j), 'irf_vars: %s is not exogenous', p{1});
    if strcmp(getenv('IV_HOLD'),'1'), X(:,j) = X(:,j) + str2double(p{2}); else, X(1,j) = X(1,j) + str2double(p{2}); end
end
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
Q = [1 2 4 8 12 20 40 80 120]; if ~isempty(getenv('IV_Q')), Q = str2num(getenv('IV_Q')); end; Q = Q(Q <= T);   %#ok<ST2NM> IV_Q "40 80 120 160 200" overrides the quarter grid
fid = fopen(getenv('IV_OUT'), 'w');
fprintf(fid, '# irf_vars | %s | joint %s | exo %s | set %s | hold %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), getenv('IV_TAG'), getenv('IV_EXO'), st, getenv('IV_HOLD'));
qh = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
fprintf(fid, '%-26s%s\n', 'variable', sprintf('%10s', qh{:}));
for v = strsplit(getenv('IV_VARS'), ',')
    n = strtrim(v{1}); lg = startsWith(n, 'log:'); if lg, n = n(5:end); end
    a = s1{n}(rs).data; b = s0{n}(rs).data; if lg, d = 100*log(a./b); else, d = a - b; end
    if lg, lab = ['100*dlog ' n]; else, lab = n; end
    fprintf(fid, '%-26s%s\n', lab, sprintf('%+10.4f', d(Q)));
end
fclose(fid); fprintf('IRF_VARS: DONE\n');

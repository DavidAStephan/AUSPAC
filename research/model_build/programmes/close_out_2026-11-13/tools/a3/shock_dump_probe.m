% shock_dump_probe -- R0 response PATHS of any named variables to the class table's one-quarter residual shocks (2026-11-22, the review after batch
% TR2): the class table prints totals only (exports, not their three kinds). A read; CWD = auspac/model.
% ENV: SD_IMP (a class table report with ARM lines), SD_CERTS (comma list, kind=res arms only), SD_VARS (comma list of endogenous names),
%      SD_Q (comma list of quarters), SD_OUT. A variable positive on the no-shock path prints 100*log(shocked/base); any other the difference.
%      SD_SET (optional, 'name=value,name=value'): parameter overrides applied after the compile, to BOTH paths (the launch calibration is not re-run).
%      SD_DIF (optional, comma list): variables printed as differences whatever their sign (log levels, gaps that happen to be positive).
%      SD_ALGS (optional, comma list, default 2,9,0): the backward solvers auspac_simul_bw tries, in order (a read of whether a path depends on the solver).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'shock_dump_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED,GVMIS>
txt = fileread(getenv('SD_IMP')); tok = regexp(txt, '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
certs = strsplit(getenv('SD_CERTS'), ','); vars = strsplit(getenv('SD_VARS'), ','); Q = str2double(strsplit(getenv('SD_Q'), ',')); T = max(Q);
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
sset = getenv('SD_SET'); if ~isempty(sset), for kv = strsplit(sset, ','), nv = strsplit(kv{1}, '='); jp = find(strcmp(M_.param_names, strtrim(nv{1}))); assert(numel(jp) == 1, 'shock_dump_probe: no parameter %s', nv{1}); M_.params(jp) = str2double(nv{2}); end, end
sdif = strsplit(getenv('SD_DIF'), ','); algs = [2 9 0]; if ~isempty(getenv('SD_ALGS')), algs = str2double(strsplit(getenv('SD_ALGS'), ',')); end
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
if ~isempty(getenv('SD_ALGO0')), options_.solve_algo = str2double(getenv('SD_ALGO0')); end   % SD_ALGO0 (optional): the FIRST solver (auspac_simul_bw runs options_.solve_algo first; SD_ALGS is only its fallback order)
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T); s0 = auspac_simul_bw(init, T, innov0, algs);
fid = fopen(getenv('SD_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
fprintf(fid, 'SHOCK DUMP | R0 | launch %s | T %d | SD_SET %s | stamp %s\n', char(last), T, sset, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'pct = 100*log(shocked/base) for a variable positive on the base path; dif = shocked - base otherwise\n');
for c = 1:numel(certs)
    k = find(cellfun(@(t) strcmp(t{1}, certs{c}) && strcmp(t{3}, 'res'), tok), 1); assert(~isempty(k), 'shock_dump_probe: no kind=res ARM line for %s', certs{c});
    ex = strtrim(strsplit(tok{k}{4}, ',')); imp = str2double(tok{k}{5}); ix = find(ismember(exon, ex)); assert(numel(ix) == numel(ex));
    X1 = innov0.data; X1(1, ix) = X1(1, ix) + imp; s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), algs);
    fprintf(fid, '\n== %s (impulse %+.6g on %s)\n%-22s %4s', certs{c}, imp, strjoin(ex, ', '), 'variable', ''); for qq = Q, fprintf(fid, ' %9s', sprintf('Q%d', qq)); end, fprintf(fid, '\n');
    for v = 1:numel(vars)
        a = s1{vars{v}}(rs).data; b = s0{vars{v}}(rs).data;
        if all(b > 0) && all(a > 0) && ~any(strcmp(sdif, vars{v})), d = 100*log(a./b); u = 'pct'; else, d = a - b; u = 'dif'; end
        fprintf(fid, '%-22s %4s', vars{v}, u); fprintf(fid, ' %+9.4f', d(Q)); fprintf(fid, '\n');
        if strcmp(getenv('SD_BASE'), '1'), fprintf(fid, '%-22s %4s', vars{v}, 'base'); fprintf(fid, ' %+.8g', b(Q)); fprintf(fid, '\n'); fprintf(fid, '%-22s %4s', vars{v}, 'shk'); fprintf(fid, ' %+.8g', a(Q)); fprintf(fid, '\n'); end   % SD_BASE=1: the two LEVEL paths as well
    end
end
fprintf(fid, 'SHOCK DUMP: DONE\n'); disp('SHOCK DUMP: DONE');

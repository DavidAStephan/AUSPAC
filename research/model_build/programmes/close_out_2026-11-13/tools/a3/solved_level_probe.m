% solved_level_probe -- THE SOLVED LONG-RUN LEVEL, A PROTOTYPE (2026-11-24; the principal's "prototype it"). R0 only; CWD = auspac/model of the DEV
% WORKSPACE, on a joint patched by rv_slv_patch.py (the generic equilibrium shift AU_SLV_L, long-run size set by res_AU_SLVT_L at Q1).
% For each shock it finds, by the secant rule, the long-run shift x of the equilibrium real exchange rate at which the unemployment gap's deviation
% from the no-shock path, averaged over the last SL_WIN quarters, is zero. A read: nothing is written under auspac/.
% ENV: SL_IMP (a class table report with ARM lines), SL_OUT, SL_T (default 400), SL_WIN (default 40), SL_Q (quarters printed), SL_VARS, SL_DIF,
%      SL_SHOCKS: a ';' list. Each item is  <cert>            a kind=res ARM of the class table (its impulse at Q1), or
%                                           perm:<exo>=<v>    v added to that exogenous column in EVERY quarter (a permanent shift), or
%                                           step:<exo>=<v>    v added at Q1 only.
%      SL_SETS (optional): a '|' list of parameter variants 'label:name=v,name=v'; each is applied after the compile (from the compiled values),
%      the no-shock path is re-run under it, and every shock is solved again. Default: one variant 'as built' with no override.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'solved_level_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED,GVMIS>
txt = fileread(getenv('SL_IMP')); tok = regexp(txt, '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
T = 400; if ~isempty(getenv('SL_T')), T = str2double(getenv('SL_T')); end
W = 40; if ~isempty(getenv('SL_WIN')), W = str2double(getenv('SL_WIN')); end
Q = [4 8 20 40 80 200 T]; if ~isempty(getenv('SL_Q')), Q = str2double(strsplit(getenv('SL_Q'), ',')); end
vars = strsplit(getenv('SL_VARS'), ','); sdif = strsplit(getenv('SL_DIF'), ','); shocks = strsplit(getenv('SL_SHOCKS'), ';'); algs = [2 9 0];
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
assert(any(strcmp(M_.endo_names, 'AU_SLV_L')), 'solved_level_probe: the joint does not carry AU_SLV_L (apply rv_slv_patch.py)');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
p00 = M_.params; sets = {'as built:'}; if ~isempty(getenv('SL_SETS')), sets = strsplit(getenv('SL_SETS'), '|'); end
fid = fopen(getenv('SL_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
for iset = 1:numel(sets)
M_.params = p00; lv = strsplit(sets{iset}, ':'); slab = strtrim(lv{1}); sset = strtrim(strjoin(lv(2:end), ':'));
if ~isempty(sset), for kv = strsplit(sset, ','), nv = strsplit(kv{1}, '='); jp = find(strcmp(M_.param_names, strtrim(nv{1}))); assert(numel(jp) == 1, 'solved_level_probe: no parameter %s', nv{1}); M_.params(jp) = str2double(nv{2}); end, end
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T); s0 = auspac_simul_bw(init, T, innov0, algs);
jx = find(strcmp(exon, 'res_AU_SLVT_L')); assert(numel(jx) == 1, 'solved_level_probe: res_AU_SLVT_L is not an exogenous column');
u0 = s0.AU_U_GAP(rs).data; win = (T-W+1):T;
fprintf(fid, '\n######## VARIANT %s (%s)\n', slab, sset);
fprintf(fid, 'SOLVED LEVEL | R0 | launch %s | T %d | window last %d quarters | speed au_slv_rho %.4g | stamp %s\n', char(last), T, W, M_.params(strcmp(M_.param_names, 'au_slv_rho')), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'x = the long-run shift of the equilibrium real exchange rate, %% (positive = appreciation); g = the unemployment gap''s deviation, pp, mean of the window\n');
fprintf(fid, 'pct = 100*log(shocked/base) for a variable positive on the base path; dif = shocked - base otherwise\n');
for c = 1:numel(shocks)
    X1 = innov0.data; sp = strtrim(shocks{c});
    if startsWith(sp, 'perm:') || startsWith(sp, 'step:')
        nv = strsplit(sp(6:end), '='); ix = find(strcmp(exon, nv{1})); assert(numel(ix) == 1, 'solved_level_probe: no exogenous column %s', nv{1}); v = str2double(nv{2});
        if startsWith(sp, 'perm:'), X1(:, ix) = X1(:, ix) + v; else, X1(1, ix) = X1(1, ix) + v; end
    else
        k = find(cellfun(@(t) strcmp(t{1}, sp) && strcmp(t{3}, 'res'), tok), 1); assert(~isempty(k), 'solved_level_probe: no kind=res ARM line for %s', sp);
        ex = strtrim(strsplit(tok{k}{4}, ',')); imp = str2double(tok{k}{5}); ix = find(ismember(exon, ex)); assert(numel(ix) == numel(ex)); X1(1, ix) = X1(1, ix) + imp;
    end
    run1 = @(x) auspac_simul_bw(init, T, dseries(X1 + x*((1:T)' == 1)*((1:numel(exon)) == jx), last+1, exon), algs);
    gof = @(s) gap_dev(s, rs, win, u0);
    sa = run1(0); xs = 0; gs = gof(sa); xb = -0.43*gs; if abs(xb) < 1e-5, xb = 1e-3; end   % the first step: about 0.43 of appreciation (fraction) per pp, row AB's measured slope
    sb = sa; it = 0;
    while abs(gs(end)) > 1e-4 && it < 8
        it = it + 1; sb = run1(xb); xs(end+1) = xb; gs(end+1) = gof(sb); %#ok<SAGROW>
        if abs(gs(end)) <= 1e-4, break, end
        xb = xs(end) - gs(end)*(xs(end) - xs(end-1))/(gs(end) - gs(end-1));
    end
    fprintf(fid, '\n== [%s] %s\n   secant: ', slab, sp); for j = 1:numel(xs), fprintf(fid, 'x %+.4f %% -> g %+.5f | ', 100*xs(j), gs(j)); end
    fprintf(fid, '\n   SOLVED: x = %+.4f %% in %d pass(es); the gap without it %+.5f pp, with it %+.5f pp\n', 100*xs(end), it, gs(1), gs(end));
    fprintf(fid, '%-18s %-8s %4s', 'variable', 'path', ''); for qq = Q, fprintf(fid, ' %9s', sprintf('Q%d', qq)); end, fprintf(fid, '\n');
    pp = {sa, sb}; pn = {'unsolved', 'solved'};
    for v = 1:numel(vars)
        b = s0{vars{v}}(rs).data;
        for j = 1:2
            a = pp{j}{vars{v}}(rs).data;
            if all(b > 0) && all(a > 0) && ~any(strcmp(sdif, vars{v})), d = 100*log(a./b); u = 'pct'; else, d = a - b; u = 'dif'; end
            fprintf(fid, '%-18s %-8s %4s', vars{v}, pn{j}, u); fprintf(fid, ' %+9.4f', d(Q)); fprintf(fid, '\n');
        end
    end
end
end
fprintf(fid, 'SOLVED LEVEL: DONE\n'); disp('SOLVED LEVEL: DONE');

function g = gap_dev(s, rs, win, u0)
% the unemployment gap's deviation from the no-shock path, mean of the window
u = s.AU_U_GAP(rs).data; g = mean(u(win) - u0(win));
end

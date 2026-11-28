% xn_solve (2026-11-27, register 1.-1212; sw_solve.m with "&"-joined shocks and the base level at T printed) -- from sw_solve -- PROGRAMME SW (2026-11-24; research/model_build/programmes/exchange_rate_closure_2026-11-24/DESIGN.md), from close_out's
% solved_level_probe.m with a TARGET SWITCH. R0 only; CWD = auspac/model of the DEV WORKSPACE.
%   SL_TARGET=ugap (default)  the long-run shift x of the equilibrium real exchange rate at which the unemployment gap's deviation from the no-shock
%                             path, mean of the last SL_WIN quarters, is zero (INTERNAL balance; needs rv_slv_patch.py's AU_SLV_L)
%   SL_TARGET=nfa             the same for net foreign assets (% of quarterly GDP) (EXTERNAL balance; needs AU_SLV_L)
%   SL_TARGET=none            no solve: the panel, the unsolved paths only (the joint need not carry AU_SLV_L)
% Every block ends with a SCORE line: the unemployment gap and NFA (quarterly and annual units) over the window, and the real rate at T.
% A read: nothing is written under auspac/.
% ENV: SL_IMP (a class table report with ARM lines), SL_OUT, SL_T (default 400), SL_WIN (default 40), SL_Q (quarters printed), SL_VARS, SL_DIF,
%      SL_SHOCKS: a ';' list. Each item is  <cert>            a kind=res ARM of the class table (its impulse at Q1), or
%                                           perm:<exo>=<v>    v added to that exogenous column in EVERY quarter (a permanent shift), or
%                                           step:<exo>=<v>    v added at Q1 only;  mult:<exo>=<v>  the column times exp(v) in every quarter (a level scaled).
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
k0 = 0.43; if ~isempty(getenv('SL_K0')), k0 = str2double(getenv('SL_K0')); end   % the secant's first step per pp of gap (0.43 for the exchange rate; about 0.02 for a rule shift)
TGT = getenv('SL_TARGET'); if isempty(TGT), TGT = 'ugap'; end; assert(any(strcmp(TGT, {'ugap','nfa','none'})), 'sw_solve: SL_TARGET must be ugap, nfa or none');
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
if ~strcmp(TGT, 'none'), assert(any(strcmp(M_.endo_names, 'AU_SLV_L')), 'sw_solve: the joint does not carry AU_SLV_L (apply rv_slv_patch.py)'); end
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
p00 = M_.params; sets = {'as built:'}; if ~isempty(getenv('SL_SETS')), sets = strsplit(getenv('SL_SETS'), '|'); end
fid = fopen(getenv('SL_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
for iset = 1:numel(sets)
M_.params = p00; lv = strsplit(sets{iset}, ':'); slab = strtrim(lv{1}); sset = strtrim(strjoin(lv(2:end), ':'));
if ~isempty(sset), for kv = strsplit(sset, ','), nv = strsplit(kv{1}, '='); jp = find(strcmp(M_.param_names, strtrim(nv{1}))); assert(numel(jp) == 1, 'solved_level_probe: no parameter %s', nv{1}); M_.params(jp) = str2double(nv{2}); end, end
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T); s0 = auspac_simul_bw(init, T, innov0, algs);
jx = find(strcmp(exon, 'res_AU_SLVT_L')); assert(strcmp(TGT, 'none') || numel(jx) == 1, 'sw_solve: res_AU_SLVT_L is not an exogenous column');
u0 = s0.AU_U_GAP(rs).data; f0 = s0.AU_NFA_GDP(rs).data; r0 = s0.AU_S_GAP(rs).data + s0.AU_S_BAR(rs).data; win = (T-W+1):T;
fprintf(fid, '\n######## VARIANT %s (%s)\n', slab, sset);
rho_s = NaN; if any(strcmp(M_.param_names, 'au_slv_rho')), rho_s = M_.params(strcmp(M_.param_names, 'au_slv_rho')); end
fprintf(fid, 'SW SOLVE | target %s | R0 | launch %s | T %d | window last %d quarters | speed au_slv_rho %.4g | stamp %s\n', TGT, char(last), T, W, rho_s, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'x = the long-run shift of the equilibrium real exchange rate, %% (positive = appreciation); g = the target''s deviation from the no-shock path, mean of the window (u gap pp | NFA %% of quarterly GDP)\n');
fprintf(fid, 'pct = 100*log(shocked/base) for a variable positive on the base path; dif = shocked - base otherwise\n');
for c = 1:numel(shocks)
    X1 = innov0.data; sp = strtrim(shocks{c});
    if startsWith(sp, 'perm:') || startsWith(sp, 'step:') || startsWith(sp, 'mult:')
        for sub = strsplit(sp, '&')   % xn_solve (2026-11-27): 'perm:A=v&perm:B=w' applies both, the LR probe's joint 'level' arms (eps_eff_wdr)
            s1 = strtrim(sub{1}); nv = strsplit(s1(6:end), '='); ix = find(strcmp(exon, nv{1})); assert(numel(ix) == 1, 'xn_solve: no exogenous column %s', nv{1}); v = str2double(nv{2});
            if startsWith(s1, 'perm:'), X1(:, ix) = X1(:, ix) + v; elseif startsWith(s1, 'mult:'), X1(:, ix) = X1(:, ix)*exp(v); else, X1(1, ix) = X1(1, ix) + v; end   % mult: (A3, 2026-11-27) an exogenous LEVEL scaled by exp(v) in every quarter
        end
    else
        k = find(cellfun(@(t) strcmp(t{1}, sp) && strcmp(t{3}, 'res'), tok), 1); assert(~isempty(k), 'solved_level_probe: no kind=res ARM line for %s', sp);
        ex = strtrim(strsplit(tok{k}{4}, ',')); imp = str2double(tok{k}{5}); ix = find(ismember(exon, ex)); assert(numel(ix) == numel(ex)); X1(1, ix) = X1(1, ix) + imp;
    end
    if strcmp(TGT, 'none')
        sa = auspac_simul_bw(init, T, dseries(X1, last+1, exon), algs); sb = sa; xs = 0; gs = gap_dev(sa, rs, win, u0); it = 0;
        fprintf(fid, '\n== [%s] %s (panel, no solve)\n', slab, sp);
    else
        if strcmp(TGT, 'ugap'), gof = @(s) gap_dev(s, rs, win, u0); tol = 1e-4; x1 = @(g) -k0*g;    % about 0.43 of appreciation (fraction) per pp, row AB's measured slope
        else,                   gof = @(s) nfa_dev(s, rs, win, f0); tol = 1e-3; x1 = @(g) 0.002*g; end   % NFA: a guessed first step (appreciation lowers NFA); the secant takes over
        run1 = @(x) auspac_simul_bw(init, T, dseries(X1 + x*((1:T)' == 1)*((1:numel(exon)) == jx), last+1, exon), algs);
        sa = run1(0); xs = 0; gs = gof(sa); xb = x1(gs); if abs(xb) < 1e-5, xb = 1e-3; end
        sb = sa; it = 0;
        while abs(gs(end)) > tol && it < 8
            it = it + 1; sb = run1(xb); xs(end+1) = xb; gs(end+1) = gof(sb); %#ok<SAGROW>
            if abs(gs(end)) <= tol, break, end
            xb = xs(end) - gs(end)*(xs(end) - xs(end-1))/(gs(end) - gs(end-1));
        end
        fprintf(fid, '\n== [%s] %s\n   secant: ', slab, sp); for j = 1:numel(xs), fprintf(fid, 'x %+.4f %% -> g %+.5f | ', 100*xs(j), gs(j)); end
        fprintf(fid, '\n   %s: x = %+.4f %% in %d pass(es); the target without it %+.5f, with it %+.5f\n', ternary(abs(gs(end)) <= tol, 'SOLVED', 'UNSOLVED'), 100*xs(end), it, gs(1), gs(end));
    end
    pp = {sa, sb}; pn = {'unsolved', 'solved'};
    for j = 1:2
        if j == 2 && strcmp(TGT, 'none'), break, end
        s = pp{j}; ug = gap_dev(s, rs, win, u0); fg = nfa_dev(s, rs, win, f0); rr = s.AU_S_GAP(rs).data + s.AU_S_BAR(rs).data - r0;
        fprintf(fid, '   SCORE %-8s | u gap %+.5f pp | NFA %+.4f %% of quarterly GDP (%+.4f annual), Q%d-Q%d move %+.4f | real rate at T %+.4f %% (+ = depreciation)\n', ...
                pn{j}, ug, fg, fg/4, win(end-20), T, (s.AU_NFA_GDP(rs(T)).data - f0(T)) - (s.AU_NFA_GDP(rs(win(end-20))).data - f0(win(end-20))), rr(T));
    end
    fprintf(fid, '%-18s %-8s %4s', 'variable', 'path', ''); for qq = Q, fprintf(fid, ' %9s', sprintf('Q%d', qq)); end, fprintf(fid, ' %13s\n', 'base@T');
    for v = 1:numel(vars)
        b = s0{vars{v}}(rs).data;
        for j = 1:(2 - strcmp(TGT, 'none'))
            a = pp{j}{vars{v}}(rs).data;
            if all(b > 0) && all(a > 0) && ~any(strcmp(sdif, vars{v})), d = 100*log(a./b); u = 'pct'; else, d = a - b; u = 'dif'; end
            fprintf(fid, '%-18s %-8s %4s', vars{v}, pn{j}, u); fprintf(fid, ' %+9.4f', d(Q)); fprintf(fid, ' %13.6g\n', b(T));
        end
    end
    cumv = {}; if ~isempty(getenv('SL_CUM')), cumv = strsplit(getenv('SL_CUM'), ','); end   % 2026-11-26 (stage S6): the CUMULATED difference to each printed quarter
    for v = 1:numel(cumv)
        d = cumsum(sa{cumv{v}}(rs).data - s0{cumv{v}}(rs).data);
        fprintf(fid, '%-18s %-8s %4s', ['SUM ' cumv{v}], pn{1}, 'cum'); fprintf(fid, ' %+9.4f', d(Q)); fprintf(fid, '\n');
    end
end
end
fprintf(fid, 'XN SOLVE: DONE\n'); disp('XN SOLVE: DONE');

function g = gap_dev(s, rs, win, u0)
% the unemployment gap's deviation from the no-shock path, mean of the window
u = s.AU_U_GAP(rs).data; g = mean(u(win) - u0(win));
end

function g = nfa_dev(s, rs, win, f0)
% net foreign assets' deviation from the no-shock path (% of quarterly GDP), mean of the window
f = s.AU_NFA_GDP(rs).data; g = mean(f(win) - f0(win));
end

function o = ternary(c, a, b)
if c, o = a; else, o = b; end
end

% xt_probe2.m (2026-11-29) -- the TRYM / AUS-M forward solve, SHOCK BY SHOCK, a READ in the DEV WORKSPACE as xt_fwd_walls.sh left it (plus the a.xtstep
% override xt_probe2.sh adds to the workspace solver hook). For each PERMANENT shock: (1) the terminal real exchange rate is SOLVED on the forward model
% itself, a secant on the equilibrium step x until the unemployment gap's deviation is zero over the last 40 quarters of a T1-quarter solve (internal
% balance); (2) the path is solved at T1 and T2 with that x, and the largest difference between the two over Q1..T1-60 is printed (the horizon check).
% A TEMPORARY shock takes x = 0 (the rate returns to its no-shock path). Deviations from the no-shock path only.
% ENV: XT_WS, XT_OUT, XT_SHOCKS = 'label|kind:exo[,exo]=v[|x0];...' with kind perm1 (v at Q1 on a random-walk residual), perm (v every quarter), step (v at Q1, temporary).
ws = getenv('XT_WS'); assert(contains(ws, 'AUSPAC_devws'), 'xt_probe2: dev workspace only'); root = fullfile(ws, 'auspac');
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model')); cd(fullfile(root, 'model'));
T = 200; S = pf_exhibit_setup(T); global M_ %#ok<GVMIS,TLEV>
assert(any(strcmp(M_.exo_names, 'X_AU_QTSW')), 'xt_probe2: the forward model is not the XT model');
T1 = 320; T2 = 380;
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb); assert(dC.relres < 1e-10, 'xt_probe2: the control at T = 200');
C = ooC.endo_simul; Tc = T; Cc = struct();
for Tn = (T+60):60:T2
    b = S.fullb; b.guess = pf_grow_continue(C, S.mlP, Tc, Tn, S.a.mldP); [oc, d] = pf_solve_auspac(Tn, S.a, b); assert(d.relres < 1e-10, 'xt_probe2: control at %d', Tn); C = oc.endo_simul; Tc = Tn;
    if Tn == T1, C1 = C; end
end
C2 = C;
fid = fopen(getenv('XT_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
fprintf(fid, 'XT PROBE 2 | forward UIP with a solved terminal real exchange rate, MCE, dev workspace | T1 %d, T2 %d | stamp %s\n', T1, T2, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'x = the step of the equilibrium real exchange rate at Q1, %% (negative = appreciation). Rows are deviations from the no-shock path.\n');
ix = @(nm) find(strcmp(M_.endo_names, nm), 1); iu = ix('AU_U_GAP'); ig = ix('AU_S_GAP'); ib = ix('AU_S_BAR');
vars = {'AU_S_GAP', 'AU_E_L', 'AU_I_GAP', 'AU_U_GAP', 'AU_PI_AU', 'AU_Y_GAP', 'AU_NFA_GDP'}; Q = [1 2 4 8 12 20 40 80 160 240 320 380];
shocks = strsplit(getenv('XT_SHOCKS'), ';');
for s = 1:numel(shocks)
    try
    f = strsplit(shocks{s}, '|'); lab = f{1}; kv = regexp(f{2}, '^(\w+):([\w,]+)=(\S+)$', 'tokens', 'once'); assert(~isempty(kv), 'xt_probe2: bad shock %s', shocks{s});
    kind = kv{1}; ex = strsplit(kv{2}, ','); v = str2double(kv{3}); x = 0; if numel(f) > 2, x = str2double(f{3}); end
    aP = S.a; hit = 0;
    for e = ex, j = find(strcmp(S.xnames, e{1})); if isempty(j), continue; end; hit = hit + 1; if strcmp(kind, 'perm'), aP.Xall(:, j) = aP.Xall(:, j) + v; else, aP.Xall(1, j) = aP.Xall(1, j) + v; end, end
    assert(hit > 0, 'xt_probe2: no exogenous column for %s', kv{2});
    fprintf(fid, '\n######## %s (%s, %d column(s))\n', lab, f{2}, hit);
    if ~strcmp(kind, 'step')
        xs = []; gs = []; G = C1;
        for it = 1:8
            aP.xtstep = x; b = S.fullb; b.guess = G; [op, d] = pf_solve_auspac(T1, aP, b); assert(d.relres < 1e-10, 'xt_probe2: secant solve %d of %s (relres %.2e)', it, lab, d.relres); G = op.endo_simul;
            g = mean(op.endo_simul(iu, S.mlP + (T1-39:T1)) - C1(iu, S.mlP + (T1-39:T1))); xs(it) = x; gs(it) = g; %#ok<SAGROW>
            fprintf(fid, 'SECANT %d | x %+.5f %% | u gap, last 40 quarters %+.3e pp\n', it, x, g); fprintf('xt_probe2 %s secant %d: x %+.5f g %+.3e\n', lab, it, x, g);
            if abs(g) < 2e-6, break; end
            if it == 1, x = x + 0.1; else, x = xs(it) - g*(xs(it) - xs(it-1))/(gs(it) - gs(it-1)); end
        end
        x = xs(end); fprintf(fid, 'SOLVED x %+.5f %%\n', x);
    end
    aP.xtstep = x; b = S.fullb; b.guess = C1; [o1, d1] = pf_solve_auspac(T1, aP, b); b.guess = C2; [o2, d2] = pf_solve_auspac(T2, aP, b);
    fprintf(fid, 'solves: T1 relres %.2e, T2 relres %.2e\n', d1.relres, d2.relres);
    D1 = o1.endo_simul(:, S.mlP + (1:T1)) - C1(:, S.mlP + (1:T1)); D2 = o2.endo_simul(:, S.mlP + (1:T2)) - C2(:, S.mlP + (1:T2));
    q = Q(Q <= T2); fprintf(fid, '%-22s', 'quarter (T2 solve)'); fprintf(fid, ' %9d', q); fprintf(fid, '\n');
    fprintf(fid, '%-22s', 'real exchange rate'); fprintf(fid, ' %+9.4f', D2(ig, q) + D2(ib, q)); fprintf(fid, '\n');
    for vv = vars, i = ix(vv{1}); if isempty(i), continue; end; fprintf(fid, '%-22s', vv{1}); fprintf(fid, ' %+9.4f', D2(i, q)); fprintf(fid, '\n'); end
    hz = 1:(T1-60); fprintf(fid, 'HORIZON CHECK, max |T2 - T1| over Q1..Q%d (and as a share of the T2 path''s peak):', T1-60);
    for vv = [{'AU_S_GAP'}, vars(3:5)], i = ix(vv{1}); fprintf(fid, ' %s %.2e (%.1e)', vv{1}, max(abs(D2(i, hz) - D1(i, hz))), max(abs(D2(i, hz) - D1(i, hz)))/max(abs(D2(i, :)))); end
    fprintf(fid, '\nSCORE %s | x %+.5f %% | u gap, last 40 quarters: T1 %+.2e, T2 %+.2e pp | real rate at T2 %+.4f %% | NFA at T2 %+.3f %% of quarterly GDP, last-20-quarter move %+.4f\n', lab, x, ...
        mean(D1(iu, T1-39:T1)), mean(D2(iu, T2-39:T2)), D2(ig, T2) + D2(ib, T2), D2(ix('AU_NFA_GDP'), T2), D2(ix('AU_NFA_GDP'), T2) - D2(ix('AU_NFA_GDP'), T2-20));
    catch ME
        fprintf(fid, 'NOT MEASURED %s: %s\n', shocks{s}, ME.message); fprintf('xt_probe2 NOT MEASURED %s: %s\n', shocks{s}, ME.message);
    end
end
fprintf(fid, 'XT PROBE 2: DONE\n'); fprintf('XT PROBE 2: DONE\n');

% xt_probe.m (2026-11-28) -- the TRYM / AUS-M terminal, a READ in the DEV WORKSPACE (patched by xt_fwd_walls.sh; not re-patched here): the +10 %
% permanent commodity-trend shock of wall W3, permanent minus control, at several horizons, so what moves with the horizon can be seen.
% ENV: XT_WS (workspace root), XT_OUT, XT_K (the equilibrium step per log unit), XT_TS (horizons, default 200,320,380).
ws = getenv('XT_WS'); assert(contains(ws, 'AUSPAC_devws'), 'xt_probe: dev workspace only'); root = fullfile(ws, 'auspac');
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model')); cd(fullfile(root, 'model'));
T = 200; S = pf_exhibit_setup(T); global M_ %#ok<GVMIS,TLEV>
assert(any(strcmp(M_.exo_names, 'X_AU_QTSW')), 'xt_probe: the forward model is not the XT model');
Ts = [200 320 380]; if ~isempty(getenv('XT_TS')), Ts = str2double(strsplit(getenv('XT_TS'), ',')); end
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb); assert(dC.relres < 1e-10, 'xt_probe: the control at T = 200');
aP = S.a; ipc = find(strcmp(S.xnames, 'res_AU_PCOM_BAR')); aP.Xall(1, ipc) = aP.Xall(1, ipc) + log(1.1);
C = ooC.endo_simul; Tc = T; sol = cell(0, 3);
% XT_SOLVE=<T>: the TRYM / AUS-M step. A secant on the equilibrium step (XT_K) until the unemployment gap's deviation, mean of the last 40 quarters of a
% T-quarter solve, is zero (INTERNAL balance at the terminal, on the FORWARD model itself). The solved XT_K is then used for every horizon below.
slog = '';
if ~isempty(getenv('XT_SOLVE'))
    Tsv = str2double(getenv('XT_SOLVE')); Cs = C; Tcs = T;
    for Tn = (T+60):60:Tsv, b = S.fullb; b.guess = pf_grow_continue(Cs, S.mlP, Tcs, Tn, S.a.mldP); [oc, d] = pf_solve_auspac(Tn, S.a, b); assert(d.relres < 1e-10, 'xt_probe: solve control at %d', Tn); Cs = oc.endo_simul; Tcs = Tn; end
    iu = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1); w = S.mlP + (Tsv-39:Tsv); G = Cs;
    k = str2double(getenv('XT_K')); ks = k; gs = [];
    for it = 1:8
        setenv('XT_K', sprintf('%.10g', k)); b = S.fullb; b.guess = G; [op, d] = pf_solve_auspac(Tsv, aP, b); assert(d.relres < 1e-10, 'xt_probe: secant solve %d', it); G = op.endo_simul;
        g = mean(op.endo_simul(iu, w) - Cs(iu, w)); gs(it) = g; ks(it) = k; %#ok<SAGROW>
        slog = [slog sprintf('SECANT %d | XT_K %+.6f (step %+.5f %%) | u gap, last 40 quarters %+.3e pp\n', it, k, k*log(1.1), g)]; fprintf('%s', sprintf('xt_probe secant %d: K %+.6f g %+.3e\n', it, k, g)); %#ok<AGROW>
        if abs(g) < 2e-6, break; end
        if it == 1, k = k + 1.0; else, k = ks(it) - g*(ks(it) - ks(it-1))/(gs(it) - gs(it-1)); end
    end
    slog = [slog sprintf('SOLVED XT_K %.8f\n', ks(end))]; setenv('XT_K', sprintf('%.10g', ks(end)));
end
for Tn = T:60:max(Ts)
    if Tn > T, b = S.fullb; b.guess = pf_grow_continue(C, S.mlP, Tc, Tn, S.a.mldP); [oc, d] = pf_solve_auspac(Tn, S.a, b); assert(d.relres < 1e-10, 'xt_probe: control at %d', Tn); C = oc.endo_simul; Tc = Tn; end
    if any(Tn == Ts), b = S.fullb; b.guess = C; [op, d] = pf_solve_auspac(Tn, aP, b); fprintf('xt_probe: permanent at T %d relres %.2e\n', Tn, d.relres); sol(end+1, :) = {Tn, C, op.endo_simul}; end %#ok<SAGROW>
end
fid = fopen(getenv('XT_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
fprintf(fid, 'XT PROBE | +10 %% permanent commodity trend, permanent minus control | XT_K %s | stamp %s\n', getenv('XT_K'), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
fprintf(fid, '%s', slog);
vars = {'AU_S_BAR', 'AU_S_GAP', 'AU_E_L', 'AU_DE_L', 'AU_SPR', 'AU_I_GAP', 'AU_U_GAP', 'AU_Y_GAP', 'AU_PI_AU', 'AU_PQ_NM_CYC', 'AU_NFA_GDP', 'AU_PCOM_L', 'AU_HH_COR', 'AU_IB_M', 'AU_PQ_NM'};
Q = [1 2 4 8 20 40 80 120 160 200 260 300 320 360 380];
for k = 1:size(sol, 1)
    Tn = sol{k, 1}; q = Q(Q <= Tn); fprintf(fid, '\n== T = %d\n%-14s', Tn, 'quarter'); fprintf(fid, ' %10d', q); fprintf(fid, '\n');
    for v = vars
        i = find(strcmp(M_.endo_names, v{1}), 1); if isempty(i), continue; end
        dv = sol{k, 3}(i, S.mlP + q) - sol{k, 2}(i, S.mlP + q); fprintf(fid, '%-14s', v{1}); fprintf(fid, ' %+10.5f', dv); fprintf(fid, '\n');
    end
    iu = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1); w = S.mlP + (Tn-39:Tn); ig = find(strcmp(M_.endo_names, 'AU_S_GAP'), 1); ib = find(strcmp(M_.endo_names, 'AU_S_BAR'), 1);
    fprintf(fid, 'SCORE T %d | u gap, mean of the last 40 quarters %+.5f pp | real rate at T %+.4f %%\n', Tn, mean(sol{k, 3}(iu, w) - sol{k, 2}(iu, w)), ...
        sol{k, 3}(ig, S.mlP+Tn) + sol{k, 3}(ib, S.mlP+Tn) - sol{k, 2}(ig, S.mlP+Tn) - sol{k, 2}(ib, S.mlP+Tn));
end
% LINEAR DRIFTERS: variables whose deviation changes by the SAME amount per quarter at Q150, Q200 and Q250 of the longest solve (a constant drift, the
% thing W3E-R reads as rho = 1), and the slow movers beside them. Ranked by the drift over the variable's own peak deviation.
Tn = sol{end, 1}; if Tn >= 260
    dv = sol{end, 3}(:, S.mlP + (1:Tn)) - sol{end, 2}(:, S.mlP + (1:Tn)); dd = diff(dv, 1, 2); pk = max(abs(dv), [], 2);
    r1 = mean(dd(:, 146:155), 2); r2 = mean(dd(:, 196:205), 2); r3 = mean(dd(:, 246:255), 2); rel = abs(r2)./max(pk, 1e-300);
    cand = find(pk > 1e-9 & abs(r2) > 1e-12 & abs(r2./r1 - 1) < 0.05 & abs(r3./r2 - 1) < 0.05); [~, o] = sort(rel(cand), 'descend'); cand = cand(o);
    fprintf(fid, '\nLINEAR DRIFTERS at T = %d (change per quarter equal to 5 %% at Q146-155, Q196-205, Q246-255): %d variable(s)\n%-22s %12s %12s %12s %12s\n', Tn, numel(cand), 'variable', 'd/q Q150', 'd/q Q200', 'd/q Q250', 'peak |dev|');
    for i = cand(1:min(40, numel(cand)))', fprintf(fid, '%-22s %+12.4e %+12.4e %+12.4e %12.4e\n', M_.endo_names{i}, r1(i), r2(i), r3(i), pk(i)); end
    slow = find(pk > 1e-9 & abs(r2) > 1e-12 & abs(r2./r1) > 0.7 & abs(r2./r1) < 1.3 & ~ismember((1:size(dv,1))', cand)); [~, o] = sort(rel(slow), 'descend'); slow = slow(o);
    fprintf(fid, '\nSLOW MOVERS (Q200 change within 30 %% of Q150''s, not in the list above): %d variable(s)\n', numel(slow));
    for i = slow(1:min(40, numel(slow)))', fprintf(fid, '%-22s %+12.4e %+12.4e %+12.4e %12.4e\n', M_.endo_names{i}, r1(i), r2(i), r3(i), pk(i)); end
end
fprintf(fid, 'XT PROBE: DONE\n'); fprintf('XT PROBE: DONE\n');

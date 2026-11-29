% xt_probe3.m (2026-11-29) -- a READ in the DEV WORKSPACE: the PATH of each PAC host's target-growth deviation (W3E-R's dg) under the forward solve,
% commodity +10 % with the solved step, at T1 = 320 and T2 = 380, and which variables' growth deviations are still RISING across W3E-R's late windows.
% ENV: XT_WS, XT_OUT, XT_X (the solved step, %).
ws = getenv('XT_WS'); assert(contains(ws, 'AUSPAC_devws'), 'xt_probe3: dev workspace only'); root = fullfile(ws, 'auspac');
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model')); cd(fullfile(root, 'model'));
T = 200; S = pf_exhibit_setup(T); global M_ %#ok<GVMIS,TLEV>
assert(any(strcmp(M_.exo_names, 'X_AU_QTSW')), 'xt_probe3: the forward model is not the XT model');
T1 = 320; T2 = 380; x = str2double(getenv('XT_X')); assert(isfinite(x), 'xt_probe3: XT_X');
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb); assert(dC.relres < 1e-10, 'xt_probe3: the control at T = 200');
C = ooC.endo_simul; Tc = T;
for Tn = (T+60):60:T2
    b = S.fullb; b.guess = pf_grow_continue(C, S.mlP, Tc, Tn, S.a.mldP); [oc, d] = pf_solve_auspac(Tn, S.a, b); assert(d.relres < 1e-10, 'xt_probe3: control at %d', Tn); C = oc.endo_simul; Tc = Tn;
    if Tn == T1, C1 = C; end
end
C2 = C;
aP = S.a; j = find(strcmp(S.xnames, 'res_AU_PCOM_BAR')); assert(numel(j) == 1, 'xt_probe3: the shock column'); aP.Xall(1, j) = aP.Xall(1, j) + log(1.1); aP.xtstep = x;
b = S.fullb; b.guess = C1; [o1, d1] = pf_solve_auspac(T1, aP, b); b.guess = C2; [o2, d2] = pf_solve_auspac(T2, aP, b);
D1 = o1.endo_simul(:, S.mlP + (1:T1)) - C1(:, S.mlP + (1:T1)); D2 = o2.endo_simul(:, S.mlP + (1:T2)) - C2(:, S.mlP + (1:T2));
G1 = [D1(:, 1), diff(D1, 1, 2)]; G2 = [D2(:, 1), diff(D2, 1, 2)];
fid = fopen(getenv('XT_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
fprintf(fid, 'XT PROBE 3 | commodity +10 %%, step %+.5f %% | relres T1 %.2e, T2 %.2e | stamp %s\n', x, d1.relres, d2.relres, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
Q = [60 80 96 105 120 135 146 155 165 175 185 196 200 205 215 230 250 270 290 310 320];
fprintf(fid, '\n(1) dg of each host''s TARGET (growth deviation per quarter), T1 solve then T2 solve\n%-26s', 'quarter'); fprintf(fid, ' %10d', Q); fprintf(fid, '\n');
for k = 1:S.binfo.n_hosts
    it = find(strcmp(M_.endo_names, S.binfo.target{k}), 1);
    fprintf(fid, '%-26s', [S.binfo.hosts{k} ' T1']); fprintf(fid, ' %+10.2e', G1(it, Q)); fprintf(fid, '\n');
    fprintf(fid, '%-26s', [S.binfo.target{k} ' T2']); fprintf(fid, ' %+10.2e', G2(it, Q)); fprintf(fid, '\n');
end
fprintf(fid, '\n(2) LEVEL deviations, T2 solve\n%-26s', 'quarter'); fprintf(fid, ' %10d', Q); fprintf(fid, '\n');
for vv = {'AU_S_GAP', 'AU_S_BAR', 'AU_E_L', 'AU_U_GAP', 'AU_Y_GAP', 'AU_I_GAP', 'AU_PI_AU', 'AU_NFA_GDP', 'AU_HH_COR', 'AU_IB_M'}
    i = find(strcmp(M_.endo_names, vv{1}), 1); if isempty(i), continue; end
    fprintf(fid, '%-26s', vv{1}); fprintf(fid, ' %+10.2e', D2(i, Q)); fprintf(fid, '\n');
end
% (3) which growth deviations are RISING across the late windows: max |g| over Q196-205 against max |g| over Q146-155, T2 solve, scaled by the variable's peak |g|
m1 = max(abs(G2(:, 146:155)), [], 2); m2 = max(abs(G2(:, 196:205)), [], 2); pk = max(abs(G2(:, 20:end)), [], 2);
r = find(m2 > m1 & pk > 1e-9 & m2 > 1e-3*pk); [~, o] = sort(m2(r)./pk(r), 'descend'); r = r(o);
fprintf(fid, '\n(3) growth deviations LARGER in Q196-205 than in Q146-155 (T2 solve): %d of %d variables; the 40 largest as a share of their own peak after Q20\n', numel(r), M_.endo_nbr);
fprintf(fid, '%-26s %11s %11s %11s %11s | g at Q175 Q185 Q196 Q200 Q205 Q215\n', 'variable', 'max146-155', 'max196-205', 'peak', 'share');
for i = r(1:min(40, numel(r)))'
    fprintf(fid, '%-26s %+11.3e %+11.3e %+11.3e %11.3e |', M_.endo_names{i}, m1(i), m2(i), pk(i), m2(i)/pk(i)); fprintf(fid, ' %+9.2e', G2(i, [175 185 196 200 205 215])); fprintf(fid, '\n');
end
% (4) anything exogenous that changes between Q150 and Q260 in the unshocked data (a dated event the late windows could be reading)
X = S.a.Xall; dX = max(abs(diff(X(150:min(260, size(X, 1)), :), 1, 1)), [], 1); e = find(dX > 0);
fprintf(fid, '\n(4) exogenous columns of the forward solve that CHANGE between Q150 and Q260: %d\n', numel(e));
for i = e(1:min(30, numel(e))), [mx, w] = max(abs(diff(X(150:min(260, size(X, 1)), i)))); fprintf(fid, '  %-28s largest step %.3e at Q%d\n', S.xnames{i}, mx, 150 + w); end
fprintf(fid, 'XT PROBE 3: DONE\n'); fprintf('XT PROBE 3: DONE\n');

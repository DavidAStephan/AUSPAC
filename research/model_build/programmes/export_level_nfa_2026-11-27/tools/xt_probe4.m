% xt_probe4.m (2026-11-29) -- OPTION 3, a READ in the DEV WORKSPACE (the XT4 workspace): external balance and the forward solve, commodity +10 %.
% (A) the step solved at Q320, the path at Q500: does net foreign assets settle, does the unemployment gap stay at zero, W3E-R's statistic on later windows;
% (B) the step re-solved at Q500; (C) TWO conditions at Q320 (unemployment gap zero AND net foreign assets flat over the last 40 quarters) with TWO
% instruments, the step and a permanent premium (res_AU_S_GAP every quarter). ENV: XT_WS, XT_OUT.
ws = getenv('XT_WS'); assert(contains(ws, 'AUSPAC_devws'), 'xt_probe4: dev workspace only'); root = fullfile(ws, 'auspac');
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model')); cd(fullfile(root, 'model'));
T = 200; S = pf_exhibit_setup(T); global M_ %#ok<GVMIS,TLEV>
assert(any(strcmp(M_.exo_names, 'X_AU_QTSW')), 'xt_probe4: the forward model is not the XT model');
T1 = 320; T2 = 400;   % the forward solve's exogenous data end at Q400
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb); assert(dC.relres < 1e-10, 'xt_probe4: the control at T = 200');
C = ooC.endo_simul; Tc = T;
for Tn = [260 320 380 400]
    b = S.fullb; b.guess = pf_grow_continue(C, S.mlP, Tc, Tn, S.a.mldP); [oc, d] = pf_solve_auspac(Tn, S.a, b); assert(d.relres < 1e-10, 'xt_probe4: control at %d (relres %.2e)', Tn, d.relres); C = oc.endo_simul; Tc = Tn;
    if Tn == T1, C1 = C; end
    fprintf('xt_probe4 control %d done\n', Tn);
end
C2 = C;
ix = @(nm) find(strcmp(M_.endo_names, nm), 1); iu = ix('AU_U_GAP'); ig = ix('AU_S_GAP'); ib = ix('AU_S_BAR'); in = ix('AU_NFA_GDP');
aP = S.a; j = find(strcmp(S.xnames, 'res_AU_PCOM_BAR')); assert(isscalar(j), 'xt_probe4: the shock column'); aP.Xall(1, j) = aP.Xall(1, j) + log(1.1);
jp = find(strcmp(S.xnames, 'res_AU_S_GAP')); assert(isscalar(jp), 'xt_probe4: the premium column');
fid = fopen(getenv('XT_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
fprintf(fid, 'XT PROBE 4 | option 3: external balance and the forward solve, commodity +10 %%, MCE, dev workspace | stamp %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
% ---- (A) the step solved at T1
x = -3.87295; xs = []; gs = []; G = C1;
for it = 1:6
    aP.xtstep = x; b = S.fullb; b.guess = G; [op, d] = pf_solve_auspac(T1, aP, b); assert(d.relres < 1e-10, 'xt_probe4: A secant %d', it); G = op.endo_simul;
    g = mean(op.endo_simul(iu, S.mlP + (T1-39:T1)) - C1(iu, S.mlP + (T1-39:T1))); xs(it) = x; gs(it) = g; %#ok<SAGROW>
    fprintf(fid, 'A SECANT T %d, %d | x %+.6f %% | u gap, last 40 quarters %+.3e pp\n', T1, it, x, g); fprintf('xt_probe4 A %d: %+.6f %+.3e\n', it, x, g);
    if abs(g) < 2e-6, break; end
    if it == 1, x = x + 0.05; else, x = xs(it) - g*(xs(it) - xs(it-1))/(gs(it) - gs(it-1)); end
end
xA = xs(end); GA = G; aP.xtstep = xA;
b = S.fullb; b.guess = C2; [o2, d2] = pf_solve_auspac(T2, aP, b); assert(d2.relres < 1e-10, 'xt_probe4: A at T2');
D2 = o2.endo_simul(:, S.mlP + (1:T2)) - C2(:, S.mlP + (1:T2)); G2 = [D2(:, 1), diff(D2, 1, 2)];
fprintf(fid, '\n(A) step %+.6f %% (solved at Q%d), path solved to Q%d (relres %.2e)\n', xA, T1, T2, d2.relres);
Q = [100 150 200 250 280 300 320 340 360 380 400];
fprintf(fid, '%-34s', 'quarter'); fprintf(fid, ' %10d', Q); fprintf(fid, '\n');
fprintf(fid, '%-34s', 'u gap (pp)'); fprintf(fid, ' %+10.2e', D2(iu, Q)); fprintf(fid, '\n');
fprintf(fid, '%-34s', 'real exchange rate gap (%)'); fprintf(fid, ' %+10.2e', D2(ig, Q)); fprintf(fid, '\n');
fprintf(fid, '%-34s', 'NFA, % of quarterly GDP'); fprintf(fid, ' %+10.3f', D2(in, Q)); fprintf(fid, '\n');
fprintf(fid, '%-34s', 'NFA, change a quarter'); fprintf(fid, ' %+10.4f', G2(in, Q)); fprintf(fid, '\n');
fprintf(fid, 'u gap, 40-quarter means: Q241-280 %+.2e | Q281-320 %+.2e | Q321-360 %+.2e | Q361-400 %+.2e pp\n', mean(D2(iu, 241:280)), mean(D2(iu, 281:320)), mean(D2(iu, 321:360)), mean(D2(iu, 361:400)));
r1 = (G2(in, 380)/G2(in, 280))^(1/100); fprintf(fid, 'NFA change: decay rate a quarter between Q280 and Q380 %.5f (half-life %.0f quarters); implied further fall after Q400 %+.2f\n', r1, log(0.5)/log(r1), G2(in, 400)*r1/(1 - r1));
fprintf(fid, 'W3E-R''s statistic (a READ, not the wall: same formula, the Q400 solve) on the wall''s windows and on later ones; rho1 rho2 per host\n');
W0 = [96 196 246 290];
fprintf(fid, '%-14s', 'host'); for a0 = W0, fprintf(fid, '   M=Q%d,L1=Q%d,L2=Q%d  ', a0, a0+50, a0+100); end, fprintf(fid, '\n');
for k = 1:S.binfo.n_hosts
    it = find(strcmp(M_.endo_names, S.binfo.target{k}), 1); g = G2(it, :); fprintf(fid, '%-14s', S.binfo.hosts{k});
    for a0 = W0
        E = [max(abs(g(a0:a0+109))), max(abs(g(a0+50:a0+109))), max(abs(g(a0+100:a0+109)))];
        fprintf(fid, '   %.5f %.5f (E %.1e)', (E(2)/E(1))^(1/50), (E(3)/E(2))^(1/50), E(3));
    end
    fprintf(fid, '\n');
end
% ---- (B) the step re-solved at T2
try
    x = xA; xs = []; gs = []; G = o2.endo_simul;
    for it = 1:6
        aP.xtstep = x; b = S.fullb; b.guess = G; [op, d] = pf_solve_auspac(T2, aP, b); assert(d.relres < 1e-10, 'xt_probe4: B secant %d', it); G = op.endo_simul;
        g = mean(op.endo_simul(iu, S.mlP + (T2-39:T2)) - C2(iu, S.mlP + (T2-39:T2))); xs(it) = x; gs(it) = g; %#ok<SAGROW>
        fprintf(fid, 'B SECANT T %d, %d | x %+.6f %% | u gap, last 40 quarters %+.3e pp\n', T2, it, x, g); fprintf('xt_probe4 B %d: %+.6f %+.3e\n', it, x, g);
        if abs(g) < 2e-6, break; end
        if it == 1, x = x + 0.05; else, x = xs(it) - g*(xs(it) - xs(it-1))/(gs(it) - gs(it-1)); end
    end
    fprintf(fid, '(B) step solved at Q%d %+.6f %% against %+.6f %% at Q%d: difference %+.2e %%\n', T2, xs(end), xA, T1, xs(end) - xA);
catch ME
    fprintf(fid, '(B) NOT MEASURED: %s\n', ME.message);
end
% ---- (C) two conditions, two instruments, at T1
try
    f = @(z) xt4_eval(z, aP, S, C1, T1, iu, in, jp, GA);
    z = [xA; 0]; [F, ~] = f(z); fprintf(fid, '\n(C) two conditions at Q%d. F1 = u gap over the last 40 quarters (pp); F2 = the change of NFA over the last 40 quarters (%% of quarterly GDP)\n', T1);
    fprintf(fid, 'C start      | step %+.5f %% premium residual %+.6f | F1 %+.3e F2 %+.4f\n', z, F);
    hx = 0.05; hp = 1e-4; F1 = f(z + [hx; 0]); F2 = f(z + [0; hp]); J = [(F1 - F)/hx, (F2 - F)/hp];
    fprintf(fid, 'C Jacobian   | dF1/dstep %+.4e dF1/dprem %+.4e | dF2/dstep %+.4e dF2/dprem %+.4e | condition number %.2e\n', J(1,1), J(1,2), J(2,1), J(2,2), cond(J));
    for it = 1:4
        dz = -J\F; z = z + dz; [F, D] = f(z);
        fprintf(fid, 'C NEWTON %d   | step %+.5f %% premium residual %+.6f | F1 %+.3e F2 %+.4f\n', it, z, F); fprintf('xt_probe4 C %d: %+.5f %+.6f | %+.3e %+.4f\n', it, z, F);
        if abs(F(1)) < 2e-6 && abs(F(2)) < 2e-3, break; end
    end
    ip = ix('AU_S_PREM'); ii = ix('AU_I_GAP'); ipi = ix('AU_PI_AU'); Qc = [1 4 8 20 40 80 160 240 300 320];
    fprintf(fid, '%-34s', 'quarter'); fprintf(fid, ' %10d', Qc); fprintf(fid, '\n');
    for vv = {'AU_S_PREM', 'AU_S_GAP', 'AU_E_L', 'AU_I_GAP', 'AU_U_GAP', 'AU_PI_AU', 'AU_NFA_GDP'}
        fprintf(fid, '%-34s', vv{1}); fprintf(fid, ' %+10.3e', D(ix(vv{1}), Qc)); fprintf(fid, '\n');
    end
catch ME
    fprintf(fid, '(C) NOT MEASURED: %s\n', ME.message);
end
fprintf(fid, 'XT PROBE 4: DONE\n'); fprintf('XT PROBE 4: DONE\n');

function [F, D] = xt4_eval(z, aP, S, C1, T1, iu, in, jp, G0)
aP.xtstep = z(1); aP.Xall(:, jp) = aP.Xall(:, jp) + z(2);
b = S.fullb; b.guess = G0; [op, d] = pf_solve_auspac(T1, aP, b); assert(d.relres < 1e-10, 'xt_probe4: C solve (relres %.2e) at step %+.5f premium %+.6f', d.relres, z(1), z(2));
D = op.endo_simul(:, S.mlP + (1:T1)) - C1(:, S.mlP + (1:T1));
F = [mean(D(iu, T1-39:T1)); D(in, T1) - D(in, T1-40)];
end

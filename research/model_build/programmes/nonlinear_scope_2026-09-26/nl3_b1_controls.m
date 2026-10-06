% nl3_b1_controls -- ROW NL3-B1 controls C-LIVE (eps_g R0 u-gap at Q1 against the NL0 exact ex-post -0.5495 +- 0.005) and the eps_g policy-rate
% and u-gap paths for the record (C-TAYLOR is scored at the phase battery by the class-table diff). R0, T = 200, CWD dd_twin/model. Same
% shock mechanics as nl0_wedge_probe.m (class normalisation, shock_base_of = 1).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl3_b1_controls: CWD must be dd_twin/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl3_b1_controls.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
fprintf(fid, 'nl3_b1_controls | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = twin_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
ARMS = shock_defs('class'); sh = ARMS(strcmp({ARMS.cert}, 'eps_g') & strcmp({ARMS.arm}, ''));
p1 = 1.0;
while true
    try, s1 = shock_run_arm(sh(1), p1, innov0B, exonB, initB, T, lastB); if all(isfinite(s1.AU_YER(rs).data)), break, end, catch, end
    p1 = p1/10; assert(p1 > 1e-8);
end
sc = p1/shock_base_of(sh(1).base_kind, s1, s0, rs, lastB);
for pass = 1:4
    s1 = shock_run_arm(sh(1), sc, innov0B, exonB, initB, T, lastB); bb = shock_base_of(sh(1).base_kind, s1, s0, rs, lastB);
    if abs(bb - 1) < 0.01, break, end, sc = sc/bb;
end
Q = [1 2 4 8 12 20 40 100 200]; d = @(v) s1.(v)(rs).data - s0.(v)(rs).data;
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
fprintf(fid, 'eps_g impulse %.6g\n%-34s%s\n', sc, '', sprintf(' %9s', qlab{:}));
du = d('AU_U_GAP'); di = d('AU_I_AU'); dy = 100*(log(s1.AU_YER(rs).data) - log(s0.AU_YER(rs).data));
fprintf(fid, '  %-32s%s\n', 'AU_U_GAP (pp, live exact law)', sprintf(' %+9.4f', du(Q)));
fprintf(fid, '  %-32s%s\n', 'AU_I_AU (policy rate)', sprintf(' %+9.4f', di(Q)));
fprintf(fid, '  %-32s%s\n', 'GDP %', sprintf(' %+9.4f', dy(Q)));
dih = 100*(log(s1.AU_IH(rs).data) - log(s0.AU_IH(rs).data)); [mx, imx] = max(dih(1:40)); [mn, imn] = min(dih(1:40));
fprintf(fid, '  %-32s%s\n', 'AU_IH dwelling inv %', sprintf(' %+9.4f', dih(Q)));
fprintf(fid, '  dwelling inv lobes Q1-40: max %+.4f @Q%d, min %+.4f @Q%d (the class-table cell reports the larger |.|)\n', mx, imx, mn, imn);
ok = abs(du(1) - (-0.5495)) <= 0.005;
fprintf(fid, 'C-LIVE: eps_g R0 u-gap Q1 %+.4f vs NL0 exact ex-post -0.5495 +- 0.005 : %s\n', du(1), string(ok));
fprintf('nl3_b1_controls -> %s\n', out);

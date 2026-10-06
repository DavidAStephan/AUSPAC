% nl5_d2_controls -- ROW NL5-D2v controls (SPEC_NL5-D.md, the R104 section at the end). R0, eps_g class
% arm, T = 200, CWD dd_twin/model. Same shock mechanics as nl3_b1_controls.m (class normalisation,
% shock_base_of = 1). Prints AU_W_G_GAP's min over Q1-20 (%GDP, deviation from the R0 no-shock
% baseline), cum_B_G(Q200) (%GDPq, x100, deviation-summed), the C6 verdict restated per R104
% (cum_B_G(Q200) < 0 -- the trough bar from P1's partial-equilibrium hand iteration is WITHDRAWN),
% plus AU_TR_H_REAL_GAP and GDP for the record.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl5_d2_controls: CWD must be dd_twin/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl5_d2_controls.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
fprintf(fid, 'nl5_d2_controls | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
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

dW = 100*d('AU_W_G_GAP'); dB = 100*d('AU_B_G'); dTRH = 100*d('AU_TR_H_REAL_GAP');
dy = 100*(log(s1.AU_YER(rs).data) - log(s0.AU_YER(rs).data));
fprintf(fid, '  %-32s%s\n', 'AU_W_G_GAP (%%GDP dev)', sprintf(' %+9.4f', dW(Q)));
fprintf(fid, '  %-32s%s\n', 'AU_B_G (%%GDP dev)', sprintf(' %+9.4f', dB(Q)));
fprintf(fid, '  %-32s%s\n', 'AU_TR_H_REAL_GAP (%% dev)', sprintf(' %+9.4f', dTRH(Q)));
fprintf(fid, '  %-32s%s\n', 'GDP %%', sprintf(' %+9.4f', dy(Q)));

% ---- W_G_GAP min over Q1-20 (%GDP) and cum_B_G(Q200) (%GDPq, x100)
minQ20 = min(dW(1:20));
cumB200 = sum(dB(1:T));
fprintf(fid, '\nW_G_GAP min(Q1-20) = %+.4f %%GDP\n', minQ20);
fprintf(fid, 'cum_B_G(Q200) = %+.4f %%GDPq\n', cumB200);

% ---- CONTROL C6, RESTATED per R104 (the principal, SPEC_NL5-D.md tail): the trough bar (<= -1.0
% %GDP by Q20) is WITHDRAWN -- P1's partial-equilibrium hand iteration measured -0.45 to -0.52 for
% EVERY variant including nominal D2, so it was never calibrated on a control. C6 is now its
% CALIBRATED HALF only: cum_B_G(Q200) < 0 on eps_g R0.
okC6 = cumB200 < 0;
fprintf(fid, 'C6 (RESTATED per R104: cum_B_G(Q200) < 0; the trough bar is WITHDRAWN): %s\n', string(okC6));
fprintf('nl5_d2_controls -> %s\n', out);

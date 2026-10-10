% surprise_probe -- ROW DB8.1/8.2 (register §1.-766): the SEQUENCE-OF-SURPRISES conditioning (condition_path_surprise.m) against the
% ANNOUNCED conditioning (condition_path_fwd.m) in the MCE regime, on the class table's own baseline (fwd_setup). Two legs of the test:
%   C-EQ-S  K = 1: a one-quarter +100 bp surprise and the announced one-quarter path are the SAME problem by construction -- their GDP and
%           u-gap paths must agree to 1e-9 (relative on GDP, absolute on the gap) over 160 quarters; a miss is a construction error in the
%           state hand-over (Binit / auxiliaries / innovations / reference shift), not economics.
%   C-SEQ   K = 4: +100 bp held four quarters, announced vs surprise: the SAME rate levels, different expectations; the difference in GDP,
%           the u-gap and the cash rate at Q1/Q4/Q8/Q12 and its maximum are the forward-guidance effect, printed (no bar).
% Every solve must sit inside the 1e-10 correctness wall. Token: 'SURPRISE PROBE: PASS|FAIL' (PASS = C-EQ-S and every wall).
% CWD auspac/model (fwd_setup's contract). Judge by the report token, never the exit code.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(fullfile(root,'parity')); addpath(fullfile(root,'model')); addpath(fullfile(root,'scenario')); addpath(fullfile(root,'probes'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
T = 200; W = 160; fid = fopen(fullfile(root,'probes','surprise_probe_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system(['git hash-object ' fullfile(root,'model','consumption_joint.mod')]); sha = strtrim(sha);
rep('SURPRISE PROBE -- ROW DB8 | model %s | regime MCE | T %d | run stamp %s\n', sha(1:12), T, datestr(now,'yyyy-mm-dd HH:MM:SS'));
t0 = tic; [F, last, bdesc] = fwd_setup('MCE', T); rep('fwd_setup MCE: launch %s, no-shock reference inside the wall (%.0f s)\n', char(last), toc(t0));
iY = find(strcmp(F.enames, 'AU_YER')); iU = find(strcmp(F.enames, 'AU_U_GAP')); iI = find(strcmp(F.enames, 'AU_I_GAP')); Wc = F.mlP + (1:W);
dev = @(oo, i) oo.endo_simul(i, Wc) - F.oo0.endo_simul(i, Wc);
gdev = @(oo) 100*(log(oo.endo_simul(iY, Wc)) - log(F.oo0.endo_simul(iY, Wc)));
ok = true;
% ---- C-EQ-S: K = 1
leg1 = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', 0.25, 'window', [1 1]);
t1 = tic; [ooA1, ~, infA1] = condition_path_fwd(F, leg1, struct('beliefs', 'partnered')); tA1 = toc(t1);
t1 = tic; [ooS1, infS1] = condition_path_surprise(F, leg1, struct('beliefs', 'partnered')); tS1 = toc(t1);
dY1 = max(abs(ooS1.endo_simul(iY, Wc) - ooA1.endo_simul(iY, Wc)) ./ ooA1.endo_simul(iY, Wc)); dU1 = max(abs(ooS1.endo_simul(iU, Wc) - ooA1.endo_simul(iU, Wc)));
ceqs = dY1 <= 1e-9 && dU1 <= 1e-9 && infA1.worst_relres < 1e-10 && infS1.worst_relres < 1e-10; ok = ok && ceqs;
rep('C-EQ-S (K = 1, +100 bp one quarter): max rel |dGDP| %.2e, max |du-gap| %.2e (wall 1e-9); announced %d solves (%.0f s), surprise %d solves (%.0f s); worst relres %.2e / %.2e : %s\n', ...
    dY1, dU1, infA1.solves, tA1, infS1.solves, tS1, infA1.worst_relres, infS1.worst_relres, string(ceqs));
% ---- C-SEQ: K = 4
leg4 = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', 0.25*ones(4,1), 'window', [1 4]);
t1 = tic; [ooA4, ~, infA4] = condition_path_fwd(F, leg4, struct('beliefs', 'partnered')); tA4 = toc(t1);
t1 = tic; [ooS4, infS4] = condition_path_surprise(F, leg4, struct('beliefs', 'partnered')); tS4 = toc(t1);
wall4 = infA4.worst_relres < 1e-10 && infS4.worst_relres < 1e-10; ok = ok && wall4;
q = [1 4 8 12]; gA = gdev(ooA4); gS = gdev(ooS4); uA = dev(ooA4, iU); uS = dev(ooS4, iU); rA = dev(ooA4, iI); rS = dev(ooS4, iI);
rep('C-SEQ (K = 4, +100 bp held four quarters; SAME rate levels, different expectations): announced %d solves (%.0f s), surprise %d solves (%.0f s); walls %s\n', infA4.solves, tA4, infS4.solves, tS4, string(wall4));
rep('   rate gap dev, announced  Q1/4/8/12: %s | surprise: %s  (max |diff| %.2e -- the levels must agree inside the window)\n', mat2str(rA(q), 4), mat2str(rS(q), 4), max(abs(rA(1:4) - rS(1:4))));
rep('   GDP %% dev,  announced  Q1/4/8/12: %s | surprise: %s  | max |diff| over 160 q %.4f pp (the forward-guidance effect)\n', mat2str(gA(q), 4), mat2str(gS(q), 4), max(abs(gA - gS)));
rep('   u-gap dev,  announced  Q1/4/8/12: %s | surprise: %s  | max |diff| %.4f\n', mat2str(uA(q), 4), mat2str(uS(q), 4), max(abs(uA - uS)));
rep('   per-quarter hits (surprise): %s | troughs: GDP announced %.4f @Q%d, surprise %.4f @Q%d\n', mat2str([infS4.steps.hit], 2), min(gA), find(gA == min(gA), 1), min(gS), find(gS == min(gS), 1));
% ---- ROW PC1 (register §1.-783): partial credibility. C-CRED1: c = 1 reproduces the announced K = 4 run; C-CRED0: c = 0 given explicitly
% (with Uann) reproduces the surprise sequence -- both walls 1e-8 (relative GDP, absolute u-gap) over 160 quarters; c = 0.5 printed.
[~, aA4] = condition_path_fwd(F, leg4, struct('beliefs', 'partnered')); U4 = aA4.Xall - F.a.Xall;
[ooC1, infC1] = condition_path_surprise(F, leg4, struct('beliefs', 'partnered', 'credibility', 1, 'Uann', U4));
[ooC0, infC0] = condition_path_surprise(F, leg4, struct('beliefs', 'partnered', 'credibility', 0, 'Uann', U4));
[ooCh, infCh] = condition_path_surprise(F, leg4, struct('beliefs', 'partnered', 'credibility', 0.5, 'Uann', U4));
% C-CRED1's window and bar are CALIBRATED ON A CONTROL (register §1.-783, evidence/pc1/step3): each problem k solves T quarters from
% quarter k, so its terminal date sits k-1 quarters later than the announced run's; the announced run re-solved at T+3 reproduces the
% c = 1 residual quarter by quarter (u-gap 5.6e-8 @Q40, 2.6e-5 @Q160). The wall is therefore Q1-Q40 at 1e-6 (control 17x below; the
% hand-over defect PC1b fixed sat at 2.6e-5..4e-2); the 160-quarter value is printed beside it, the terminal-shift term.
W40 = F.mlP + (1:40);
e1 = max(abs(ooC1.endo_simul(iY, W40) - ooA4.endo_simul(iY, W40)) ./ ooA4.endo_simul(iY, W40)) + max(abs(ooC1.endo_simul(iU, W40) - ooA4.endo_simul(iU, W40)));
e160 = max(abs(ooC1.endo_simul(iY, Wc) - ooA4.endo_simul(iY, Wc)) ./ ooA4.endo_simul(iY, Wc)) + max(abs(ooC1.endo_simul(iU, Wc) - ooA4.endo_simul(iU, Wc)));
e0 = max(abs(ooC0.endo_simul(iY, Wc) - ooS4.endo_simul(iY, Wc)) ./ ooS4.endo_simul(iY, Wc)) + max(abs(ooC0.endo_simul(iU, Wc) - ooS4.endo_simul(iU, Wc)));
ccred = e1 <= 1e-6 && e0 <= 1e-8 && max([infC1.worst_relres, infC0.worst_relres, infCh.worst_relres]) < 1e-10; ok = ok && ccred;
gH = gdev(ooCh); fr = (gA - gH) ./ (gA - gS); fr(abs(gA - gS) < 1e-6) = NaN;
rep('C-CRED (K = 4, row PC1): c = 1 vs announced %.2e over Q1-40 (wall 1e-6; %.2e over 160 q, the terminal-shift term), c = 0 vs surprise %.2e (wall 1e-8) : %s | c = 0.5 GDP %% dev Q1/4/8/12 %s; share of the forward-guidance effect removed (announced->c) median %.2f over the quarters where it exceeds 1e-6\n', ...
    e1, e160, e0, string(ccred), mat2str(gH(q), 4), median(fr, 'omitnan'));
rep('\nSURPRISE PROBE: %s\n', ternary_(ok, 'PASS', 'FAIL')); fclose(fid); fprintf('SURPRISE PROBE: %s\n', ternary_(ok, 'PASS', 'FAIL'));
function v = ternary_(c, a, b), if c, v = a; else, v = b; end, end

% epsc_ramp_seed_probe -- ROW 17 (ledger 5.6i), research/model_build/dd_twin_port/lean/ROW_5.6i.md, tag L49A,
% PROBE-ONLY: no `.mod` edit, no coefficient, no battery owed.
%
% WHAT THIS IS. §1.-355 (5.6e) filed the ramp's cold-grown rung-100 start as the
% remaining unmeasured candidate for eps_c's HY-ramp-only refusal -- and that filing was
% itself one confound short: `pf_solve_ramp.m`'s rung 100 differs from 5.6e's converging
% C100 in TWO ways, not one -- SEED (grow-continued from rung 50 vs a truncated converged
% T=200 path) and SOLVER (`pf_solve_pereq` run-to-fixed-point vs `pf_solve_auspac` stopped
% by dynatol). This probe crosses them, ALL HY, ALL T=100, at the SAME impulse:
%
%   cell   seed                          solver              role
%   R1     grow-continued from rung 50   pf_solve_pereq       in-run CONTROL: the ramp's
%                                                              own rung 100, reproduced
%                                                              outside the ramp -- must
%                                                              REFUSE with B's rung mode
%   R2     truncated converged T=200     pf_solve_pereq       isolates the SEED
%   R3     grow-continued from rung 50   pf_solve_auspac        isolates the SOLVER
%   R4     truncated converged T=200     pf_solve_auspac        in-run CONTROL: 5.6e's
%                                                              C100 -- must CONVERGE at
%                                                              relres ~ 8.140e-16
%
% REUSE, DO NOT REINVENT. `epsc_path_regime_probe.m` (5.6e, L50P) is the direct template
% and the source of the cells being extended: its HY setup (`auspac_baseline(2*Tmax)`,
% `pf_map_auspac`, compiling the EXISTING `consumption_joint_hyb.mod` -- NEVER regenerated
% -- the `options_.dynatol` re-assert after every `dynare()` compile), its `safe_solve`
% try/catch so a refusing cell is a RESULT that never aborts the others, its
% `report_direct_cell`/`report_ramp_cell`-style printing (adapted here for the pereq
% verdict, which is DIFFERENT -- see below), and the eps_c impulse computed ONCE from
% `shock_defs('class')` (P66 step-down via `shock_run_arm`/`shock_base_of`,
% `shock_index.csv` target) and asserted identical across every cell (P2-style, folded
% into the entry log here since this row's own P2 is the impulse-invariance sweep).
% `eps_c` is `res`-kind: `a.shape = [1; zeros(T-1,1)]`, sized per cell's own Tn.
%
% THE SEEDS, TAKEN FROM `pf_solve_ramp.m:53-80` VERBATIM.
%   Grow-continued (R1, R3): the ramp's OWN rung-50 solve is reproduced exactly as the
%   ramp produces it -- `pf_solve_pereq(50, a_arm, o)` with `o.pereq = 0` and NO guess
%   field at all (`pf_solve_ramp.m`'s `prev = []` at r=1 means `o.guess` is never set).
%   The rung-100 seed is then `pf_grow_continue(prev, a.mlP, 50, 100, a.mldP)` --
%   `pf_pereq_probe.m:116`'s own precedent for this exact call shape.
%   Truncated T=200 (R2, R4): 5.6e's OWN two-stage no-shock construction, reproduced
%   verbatim -- `pf_solve_ramp(200, a0, optHy)` (the no-shock T=200 reference, cell B's
%   first line in 5.6e) truncated automatically into a no-shock `pf_solve_auspac(100, ...)`
%   solve (cell C100's own seed chain in 5.6e), whose OWN result seeds the shocked T=100
%   solve below. Computed ONCE (it is impulse-independent -- no shock is injected on
%   either leg) and reused unchanged across every impulse level in the P5 sweep.
%
% ⛔ `pf_solve_ramp` DISCARDS `opt.guess` UNCONDITIONALLY (`pf_solve_ramp.m:52`, before the
% rung loop even starts) -- so a caller that ran these cells THROUGH the ramp would have
% its seed silently dropped and every cell would cold-start regardless of label. That is
% exactly why every cell below calls `pf_solve_pereq`/`pf_solve_auspac` DIRECTLY, never
% `pf_solve_ramp`, and why `guess_check` (below) asserts, numerically, that the seed
% actually reached the solver call rather than trusting the construction by eye.
%
% THE PEREQ VERDICT (R1, R2) IS NOT `d.ok`. Per `pf_solve_ramp.m`'s own comment at the
% per-equation branch: "`d.ok` is Dynare's own status on the LAST burst and is NOT the
% verdict here -- it is routinely false at a fixed point". The verdict is
% `d.pereq_mode in {CONVERGED, STALLED}` (= the ramp's own `okrung` test at
% `pf_solve_ramp.m:69`); `d.ok`/`d.dynare_ok` is printed alongside it, never in place of
% it (spec's "print both").
%
% P1 (⭐ CONTROLS, BOTH DIRECTIONS): R1's expected failure mode and R4's expected
% `iter`/`relres` are PARSED from the COMMITTED `hyb_class_shocks_report.txt` and
% `epsc_path_regime_report.txt` via `git show HEAD:` -- never a typed number -- and the
% whole reading is gated on both controls reproducing their entries.
%
% P4 (the four-cell verdict) reports all three -- SEED / SOLVER / INTERACTION / NEITHER
% -- branches explicitly (never collapsed onto one conjunct), per the prereg's own P2/P3/
% P4 rows.
%
% P5 (⭐ M10's lesson, §1.-358): the whole four-cell construction is repeated at 0.5x and
% 2x the arm's own impulse, and the branch verdict is reported impulse-invariant or not.
%
% P6 (⛔ KILL/SCOPE): no `.mod`, coefficient, pin or wall; `consumption_joint.mod` and
% `consumption_joint_hyb.mod` hashed at entry and exit (expect byte-identical); `archive/`
% clean; no tolerance/maxit/wall is changed anywhere in this file to make a cell converge
% -- every dynatol/maxit value used is the standard 1e-9/1e-12/200 re-assert idiom every
% precedent in this file family uses after a `dynare()` compile.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ and probes/ on the
% path. MATLAB may segfault at teardown after a PF/HY run (§1.-66) -- judge by the report
% token, printed before teardown.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'epsc_ramp_seed_probe: CWD must be auspac/model');
root = fileparts(pwd);                                     % auspac/
repo = fileparts(root);                                    % repo root
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
csvdir  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
report  = fullfile(root, 'probes', 'epsc_ramp_seed_report.txt');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC eps_c RAMP-SEED-vs-SOLVER PROBE -- ROW 17 (ledger 5.6i), tag L49A, PROBE-ONLY.\n');
frep('rule: research/lean/ROW_5.6i.md. No .mod edit, no battery owed, no wall/pin/ratchet.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

global M_ options_
allpass = true;
Tmax = 200; T100 = 100;

% ================================================================ P6: ENTRY SNAPSHOT
shaOf = @(rel) strtrim(evalcSys(sprintf('git -C %s hash-object %s', repo, rel)));
srcShaEntry = shaOf('auspac/model/consumption_joint.mod');
hybShaEntry = shaOf('auspac/model/consumption_joint_hyb.mod');
[~, dynstat0] = system(sprintf('cd %s && git --no-pager status --porcelain -- archive', repo));
frep('--- P6 ENTRY SNAPSHOT ---\n');
frep('  consumption_joint.mod      = %s (expect 737d70bf9331...) : %d\n', srcShaEntry, startsWith(srcShaEntry, '737d70bf9331'));
frep('  consumption_joint_hyb.mod  = %s\n', hybShaEntry);
frep('  archive/ clean : %d\n\n', isempty(strtrim(dynstat0)));

% =========================================== THE BACKWARD MODEL + EPS_C IMPULSE (ONCE)
% Verbatim block from epsc_path_regime_probe.m (5.6e): the impulse is regime-independent.
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert (dynare() resets every compile)
enamesB = M_.endo_names; xnamesB = M_.exo_names; mlB = M_.maximum_lag;

[initB, innov0B, exonB, lastB, bdescB] = auspac_baseline(Tmax);
sim0B = simul_backward_model(initB, Tmax, innov0B);
rsB   = (lastB+1):(lastB+Tmax);
frep('BACKWARD NORMALISATION BASELINE: T = %d from %s ; res_carry ''%s'' / window %d / decay %.3g\n\n', ...
     Tmax, char(lastB+1), bdescB.res_carry, bdescB.res_window, bdescB.res_decay);

IX   = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
ARMS = shock_defs('class');
assert(sum(strcmp({ARMS.cert}, 'eps_c')) == 1, 'epsc_ramp_seed_probe: eps_c not found exactly once in shock_defs(''class'')');
sh = ARMS(strcmp({ARMS.cert}, 'eps_c'));
assert(strcmp(sh.kind, 'res'), 'epsc_ramp_seed_probe: eps_c expected res-kind, got %s', sh.kind);

ixr = IX(strcmp(IX.shock, sh.cert), :);
assert(height(ixr) == 1, 'epsc_ramp_seed_probe: shock_index.csv row missing/ambiguous for eps_c');
target = ixr.target_size;
p1 = 1.0; s1b = [];
while true
    try
        [s1try, ~] = shock_run_arm(sh, p1, innov0B, exonB, initB, Tmax, lastB);
        if all(isfinite(s1try.AU_YER(rsB).data)), s1b = s1try; break; end
    catch
    end
    p1 = p1 / 100;
    if p1 < 1e-8, break; end
end
assert(~isempty(s1b), 'epsc_ramp_seed_probe: pass-1 probe never returned finite for eps_c (down to 1e-8)');
b1v = shock_base_of(sh.base_kind, s1b, sim0B, rsB, lastB) / p1;
assert(abs(b1v) >= 1e-12, 'epsc_ramp_seed_probe: eps_c normalisation base below the 1e-12 floor -- unexpected, STOP');
scale = target / b1v; npass = 1; b2 = b1v; normerr = Inf;
while true
    [s1b2, ~] = shock_run_arm(sh, scale, innov0B, exonB, initB, Tmax, lastB);
    b2 = shock_base_of(sh.base_kind, s1b2, sim0B, rsB, lastB); npass = npass + 1;
    normerr = abs(b2 - target) / abs(target);
    if normerr < 0.01 || npass >= 4, break, end
    scale = scale * target / b2;
end
IMP_epsc = scale;
frep('EPS_C IMPULSE (computed ONCE, on the BACKWARD baseline -- regime-independent): %.10g\n', IMP_epsc);
frep('  (two-pass P66 step-down + K3 refine: b1=%.6g target=%.4g %d pass(es), final err %.3f%%; exo={%s})\n\n', ...
     b1v, target, npass, 100*normerr, strjoin(sh.exo, ','));

shapeC = @(Tn) [1; zeros(Tn-1,1)];   % eps_c is res-kind: a single-quarter innovation

% ======================================================================= HY SETUP
frep('================================================================================\n');
frep('HY (hyb) SETUP -- compiles the EXISTING consumption_joint_hyb.mod, NEVER regenerated\n');
frep('================================================================================\n');
[init, innov0, exon, last, bdesc] = auspac_baseline(2*Tmax);
frep('MAP-BASELINE, READ from auspac_baseline(2*Tmax=%d): res_carry ''%s'' / window %d / decay %.3g,\n', ...
     2*Tmax, bdesc.res_carry, bdesc.res_window, bdesc.res_decay);
frep('   trend %s, eff_regime %s, rest_g %s\n\n', string(bdesc.trend), bdesc.eff_regime, bdesc.rest_g);
ishk_i = find(strcmp(exon, 'res_AU_I_GAP'));
assert(~isempty(ishk_i), 'epsc_ramp_seed_probe: res_AU_I_GAP not an exogenous of the backward model');
pintxt = fileread(fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tkS = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tkS), 'epsc_ramp_seed_probe: eps_i shock size did not parse from the pin file');
eps_i_shock = str2double(tkS{1});

Binit = zeros(numel(enamesB), mlB);
for i = 1:numel(enamesB), Binit(i,:) = init{enamesB{i}}(last-mlB+1:last).data; end
Xall  = zeros(2*Tmax, numel(xnamesB));
for j = 1:numel(xnamesB), Xall(:,j) = innov0{xnamesB{j}}.data; end

dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert (dynare() resets every compile)
a0 = pf_map_auspac(enamesB, xnamesB, init, last, Binit, Xall, ishk_i, eps_i_shock);
ishk_c_hy = find(ismember(xnamesB, sh.exo));
assert(numel(ishk_c_hy) == numel(sh.exo), 'epsc_ramp_seed_probe: eps_c exo not found among the backward exogenous');
assert(all(a0.x2p(ishk_c_hy) > 0), 'epsc_ramp_seed_probe: eps_c exogenous not mapped into the HY model');
frep('HY SETUP: a0.mlP=%d, a0.mldP=%d, a0.ipe empty (no PE_MCE_ states in hybrid) : %d\n\n', a0.mlP, a0.mldP, isempty(a0.ipe));

optHy = struct('tolmode', 'relative', 'auxinit', true);

% ============================================== THE IMPULSE-INDEPENDENT NO-SHOCK CHAIN
% 5.6e's OWN construction (cell B then cell C100's seed leg), reproduced verbatim: a
% no-shock ramp reference at T=200, truncated automatically into a no-shock direct solve
% at T=100. Neither leg injects eps_c, so this chain is IMPULSE-INDEPENDENT -- computed
% ONCE and reused unchanged at every impulse level in the P5 sweep below.
frep('--- IMPULSE-INDEPENDENT NO-SHOCK CHAIN (feeds R2/R4''s "truncated converged T=200" seed) ---\n');
[oo0_ref, d0_ref] = safe_solve(@() pf_solve_ramp(Tmax, a0, optHy));
frep('  no-shock ramp reference, T=200 (5.6e cell B''s own no-shock leg): ok=%s, rung modes: %s\n', ...
     string(isfield(d0_ref,'ok') && d0_ref.ok), strjoin(cellstr(string(getf(d0_ref,'rungmodes',""))), ' -> '));
bNS100 = optHy;
if isfield(d0_ref,'ok') && d0_ref.ok, bNS100.guess = oo0_ref.endo_simul; end
[ooNS100, dNS100] = safe_solve(@() pf_solve_auspac(T100, a0, bNS100));
frep('  no-shock direct solve, T=100, seeded by the truncated T=200 reference (5.6e cell C100''s seed leg):\n');
frep('    converged %s, iter %g, relres %.3e\n\n', string(dNS100.ok), dNS100.iter, dNS100.relres);
assert(~isempty(ooNS100) && dNS100.ok, 'epsc_ramp_seed_probe: the impulse-independent no-shock seed chain itself failed -- STOP, nothing downstream can be attributed');
SEED_NS100 = ooNS100.endo_simul;   % "the truncated converged T=200 seed", already truncated to T=100

% ================================================================================ P1
% Parse R1's expected failure mode (hyb_class_shocks_report.txt, §1.-349's source) and
% R4's expected iter/relres (epsc_path_regime_report.txt, 5.6e's C100) from the COMMITTED
% reports via `git show HEAD:` -- never a typed number.
[~, headHY] = system(sprintf('cd %s && git --no-pager show HEAD:auspac/probes/hyb_class_shocks_report.txt', repo));
tokB = regexp(headHY, 'ARM eps_c \(kind=res[^\n]*RAMP REFUSED at rung T=(\d+)\n\s*\(rung modes: ([^)]+)\)', 'tokens', 'once');
assert(~isempty(tokB), 'epsc_ramp_seed_probe: could not parse eps_c from the committed hyb_class_shocks_report.txt (P1)');
histB_rung  = str2double(tokB{1});
histB_modes = strsplit(strtrim(tokB{2}), ' -> ');
assert(histB_rung == 100 && numel(histB_modes) == 2, 'epsc_ramp_seed_probe: unexpected hyb_class_shocks_report.txt rung-mode shape for eps_c');
frep('P1 SOURCE (git show HEAD:hyb_class_shocks_report.txt) -- ramp REFUSED at rung T=%d, rung modes: %s -> %s\n', ...
     histB_rung, histB_modes{1}, histB_modes{2});

[~, headC100] = system(sprintf('cd %s && git --no-pager show HEAD:auspac/probes/epsc_path_regime_report.txt', repo));
tokC100 = regexp(headC100, 'CELL\s+C100\s+HY\(hyb\)\s+direct pf_solve_auspac\(100\)\s*:\s*converged (true|false), iter (\d+), relres ([0-9.eE+-]+)', 'tokens', 'once');
assert(~isempty(tokC100), 'epsc_ramp_seed_probe: could not parse cell C100 from the committed epsc_path_regime_report.txt (P1)');
histC100_conv = strcmp(tokC100{1}, 'true'); histC100_iter = str2double(tokC100{2}); histC100_relres = str2double(tokC100{3});
assert(histC100_conv, 'epsc_ramp_seed_probe: 5.6e''s C100 is not recorded CONVERGED -- P1''s R4 gate has no target');
frep('P1 SOURCE (git show HEAD:epsc_path_regime_report.txt) -- cell C100: converged=%d iter=%g relres=%.3e\n\n', ...
     histC100_conv, histC100_iter, histC100_relres);

% =========================================================== THE FOUR-CELL CONSTRUCTION
% run_four_cells (local fn, below): builds the shocked arm at the given impulse, then R1
% (pereq + grow-continued), R3 (AUSPAC + grow-continued), R2 (pereq + truncated-T200), R4
% (AUSPAC + truncated-T200). Called once at the arm's own impulse (full detail + P1 gates)
% and twice more at 0.5x/2x for P5.
CELLS1 = run_four_cells(frep, a0, ishk_c_hy, IMP_epsc, T100, shapeC, SEED_NS100, true);

% ---- P1 gates (both directions) -----------------------------------------------------
p1R1_pass = strcmp(CELLS1.R1.rung50_mode, histB_modes{1}) && strcmp(CELLS1.R1.mode, histB_modes{2});
frep('P1 ⭐ CONTROL -- R1 reproduces the ramp''s own two rungs OUTSIDE the ramp:\n');
frep('   rung 50: this run=%s (expect %s) | rung 100 (R1): this run=%s (expect %s)\n', ...
     CELLS1.R1.rung50_mode, histB_modes{1}, CELLS1.R1.mode, histB_modes{2});
frep('   Gate (both rungs reproduce §1.-349''s ramp) : %d\n', p1R1_pass);
if ~p1R1_pass, allpass = false; end

p1R4_pass = CELLS1.R4.conv && CELLS1.R4.relres < 1e-10 && CELLS1.R4.iter == histC100_iter;
frep('P1 ⭐ CONTROL -- R4 reproduces 5.6e''s C100: this run converged=%d iter=%g relres=%.3e\n', ...
     CELLS1.R4.conv, CELLS1.R4.iter, CELLS1.R4.relres);
frep('   (committed: converged=%d iter=%g relres=%.3e)\n', histC100_conv, histC100_iter, histC100_relres);
frep('   Gate (converged AND relres < 1e-10 AND iter == committed iter) : %d\n', p1R4_pass);
if ~p1R4_pass, allpass = false; end
frep('P1 overall %s -- if either in-run control disagrees with the entry it reproduces, the cells\n', pf(p1R1_pass && p1R4_pass));
frep('  are not the same object and no attribution may be read from the rest of this report.\n\n');

% ================================================================================ P4
frep('P4 ⚠ MEASURED, not predicted -- the four-cell verdict, ALL THREE BRANCHES EXPLICIT\n');
frep('   (never collapsed onto one conjunct):\n');
frep('   R1 (pereq + grow-cont, in-run CONTROL) : mode=%-14s ok(pereq)=%d, dynare_ok=%d\n', CELLS1.R1.mode, CELLS1.R1.ok, CELLS1.R1.dynare_ok);
frep('   R2 (pereq + trunc-T200, SEED  isolation): mode=%-14s ok(pereq)=%d, dynare_ok=%d\n', CELLS1.R2.mode, CELLS1.R2.ok, CELLS1.R2.dynare_ok);
frep('   R3 (auspac  + grow-cont, SOLVER isolation): converged=%d iter=%g relres=%.3e\n', CELLS1.R3.conv, CELLS1.R3.iter, CELLS1.R3.relres);
frep('   R4 (auspac  + trunc-T200, in-run CONTROL) : converged=%d iter=%g relres=%.3e\n', CELLS1.R4.conv, CELLS1.R4.iter, CELLS1.R4.relres);
branch1 = classify_branch(CELLS1.R2.ok, CELLS1.R3.conv);
frep('   BRANCH (R2 %s, R3 %s) => %s\n', ifel(CELLS1.R2.ok,'converges','refuses'), ifel(CELLS1.R3.conv,'converges','refuses'), branch1);
switch branch1
    case 'SEED'
        frep('     SEED: R2 converges, R3 refuses -- the grow-continued rung-50 start is the operative\n');
        frep('     factor; the per-equation solver is exonerated.\n\n');
    case 'SOLVER'
        frep('     SOLVER: R3 converges, R2 refuses -- pf_solve_pereq''s fixed-point path is the\n');
        frep('     operative factor.\n\n');
    case 'INTERACTION'
        frep('     ⛔ INTERACTION: BOTH R2 and R3 refuse -- neither factor alone is sufficient. Not\n');
        frep('     collapsed onto one conjunct.\n\n');
    otherwise
        frep('     ⛔ NEITHER: BOTH R2 and R3 converge -- the ramp''s refusal is carried by neither the\n');
        frep('     seed nor the solver alone; the remaining suspect is the rung-50 solve itself, named\n');
        frep('     here and NOT further chased (out of scope for this row).\n\n');
end
frep('  ⛔ P6-in-P4 SCOPE NOTE: no tolerance, maxit or wall was changed anywhere in this file to make\n');
frep('  a cell converge -- every dynatol/maxit value used is the standard 1e-9/1e-12/200 re-assert\n');
frep('  idiom every precedent in this file family uses after a dynare() compile.\n\n');

% ================================================================================ P5
frep('================================================================================\n');
frep('P5 ⭐ IMPULSE-INVARIANCE (M10''s lesson, §1.-358): the SAME four-cell construction at\n');
frep('0.5x and 2x the arm''s own impulse, using the SAME impulse-independent no-shock chain.\n');
frep('================================================================================\n');
CELLS05 = run_four_cells(frep, a0, ishk_c_hy, 0.5*IMP_epsc, T100, shapeC, SEED_NS100, false);
branch05 = classify_branch(CELLS05.R2.ok, CELLS05.R3.conv);
CELLS2 = run_four_cells(frep, a0, ishk_c_hy, 2.0*IMP_epsc, T100, shapeC, SEED_NS100, false);
branch2  = classify_branch(CELLS2.R2.ok, CELLS2.R3.conv);
frep('  0.5x impulse (%.10g): R2 %s, R3 %s => %s\n', 0.5*IMP_epsc, ifel(CELLS05.R2.ok,'CONV','REFUSE'), ifel(CELLS05.R3.conv,'CONV','REFUSE'), branch05);
frep('  1.0x impulse (%.10g): R2 %s, R3 %s => %s\n', IMP_epsc,     ifel(CELLS1.R2.ok, 'CONV','REFUSE'), ifel(CELLS1.R3.conv, 'CONV','REFUSE'), branch1);
frep('  2.0x impulse (%.10g): R2 %s, R3 %s => %s\n', 2.0*IMP_epsc, ifel(CELLS2.R2.ok, 'CONV','REFUSE'), ifel(CELLS2.R3.conv, 'CONV','REFUSE'), branch2);
p5_invariant = strcmp(branch05, branch1) && strcmp(branch1, branch2);
frep('  ⇒ VERDICT IMPULSE-INVARIANT : %d\n', p5_invariant);
if ~p5_invariant
    frep('  ⛔ the branch verdict FLIPS with the impulse -- P4''s reading at 1x attributes NOTHING on\n');
    frep('  its own and must be reported as impulse-dependent, not as a model property.\n\n');
else
    frep('\n');
end

% ================================================================================= P6
srcShaExit = shaOf('auspac/model/consumption_joint.mod');
hybShaExit = shaOf('auspac/model/consumption_joint_hyb.mod');
[~, dynstat1] = system(sprintf('cd %s && git --no-pager status --porcelain -- archive', repo));
p6_srcok = strcmp(srcShaEntry, srcShaExit) && startsWith(srcShaExit, '737d70bf9331');
p6_hybok = strcmp(hybShaEntry, hybShaExit);
p6_pass  = p6_srcok && p6_hybok && isempty(strtrim(dynstat1));
frep('--- P6 EXIT SNAPSHOT (no .mod, no coefficient, no pin, no wall, no leg scored) ---\n');
frep('  consumption_joint.mod      entry=%s exit=%s (==, 737d70bf9331 prefix) : %d\n', srcShaEntry(1:12), srcShaExit(1:12), p6_srcok);
frep('  consumption_joint_hyb.mod  entry=%s exit=%s (==) : %d\n', hybShaEntry(1:12), hybShaExit(1:12), p6_hybok);
frep('  archive/ clean : %d\n', isempty(strtrim(dynstat1)));
frep('  P6 : %d\n\n', p6_pass);
if ~p6_pass, allpass = false; end

frep('================================================================================\n');
frep('eps_c RAMP-SEED-vs-SOLVER PROBE (ROW 17, ledger 5.6i, L49A): %s -- P1=%s P4(measured)=%s P5=%s P6=%s\n', ...
     pf(allpass), pf(p1R1_pass && p1R4_pass), branch1, pf(p5_invariant), pf(p6_pass));
fclose(fid);
fprintf('epsc_ramp_seed_probe: report written to %s\n', report);

if ~allpass
    error('epsc_ramp_seed_probe: one or more controls FAILED -- see auspac/probes/epsc_ramp_seed_report.txt');
end

% ======================================================================== LOCAL FNS
function out = evalcSys(cmd)
[~, out] = system(cmd);
end

function s = pf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end

function s = ifel(b, a, c)
if b, s = a; else, s = c; end
end

function v = getf(s, f, default)
if isstruct(s) && isfield(s, f), v = s.(f); else, v = default; end
end

function am = mk_arm(base, ishk, shock, shape)
% mk_arm -- clone a solve map and override the injected exogenous, its size and shape.
% Identical to epsc_path_regime_probe.m's own mk_arm (pf_map_auspac.m stores ishk/shock
% for nothing else -- 5.6e's own C0 finding).
am = base;
am.ishk  = ishk;
am.shock = shock;
am.shape = shape;
end

function [oo, d] = safe_solve(fn)
% safe_solve -- "a refusing cell is a RESULT: catch it, print it, continue" (5.6e's own).
try
    [oo, d] = fn();
catch ME
    oo = [];
    d  = struct('ok', false, 'relres', NaN, 'iter', NaN, 'aborted', true, ...
                 'err', getReport(ME, 'basic', 'hyperlinks', 'off'));
end
end

function ok = guess_check(frep, label, G, a_arm)
% guess_check -- "assert that each cell's guess really reached the solver": non-empty,
% correctly shaped, and its first SOLVED column (mlP+1) is materially different from the
% flat launch-level default pf_solve_auspac uses when opt.guess is ABSENT -- a seed that
% silently dropped (e.g. because a caller routed it through pf_solve_ramp, which discards
% opt.guess unconditionally) would look exactly like that flat default, not like a finding.
if isempty(G)
    frep('    %-4s GUESS CHECK: EMPTY -- did not reach the solver : 0\n', label);
    ok = false; return
end
% ⛔ THE FIRST FORM OF THIS CONTROL WAS BROKEN TWICE OVER, AND THE ROW'S VERIFIER READ CAUGHT IT
% (2026-09-07). It compared size(G,1) against size(a_arm.Binit,1) -- but `Binit` is the MAPPED
% BACKWARD subset (pf_map_auspac.m:38 drops the deleted endogenous, 342 rows) while a guess is a
% FULL endo_simul array (411 rows here). The test was therefore UNSATISFIABLE: it printed
% "MALFORMED ... : 0" on every cell, returned EARLY, and so the only numerical evidence that the
% labelled seeds actually reached the solver -- the non-flatness test below -- NEVER RAN. And its
% return value was discarded at both call sites, so a FAIL could not move the token. A control
% whose failure cannot change the verdict is not a control; it now ASSERTS.
global M_ %#ok<GVMIS>
ny_ok  = size(G,1) == M_.endo_nbr;
col_ok = size(G,2) >= a_arm.mlP + 1;
assert(ny_ok && col_ok, ...
    'guess_check[%s]: seed is %dx%d, expected %d rows (M_.endo_nbr) and >=%d cols -- the array handed to the solver is NOT a full endo_simul', ...
    label, size(G,1), size(G,2), M_.endo_nbr, a_arm.mlP+1);
% A guess that never reached the solver, or a padded default, is COLUMN-CONSTANT. A real path is
% not. This is the test the size branch used to skip.
spread = max(max(abs(G - repmat(G(:,1), 1, size(G,2)))));
ok = spread > 1e-9;
frep('    %-4s GUESS CHECK: size=%dx%d (== M_.endo_nbr %d), column spread max|G-G(:,1)| = %.3e\n', ...
     label, size(G,1), size(G,2), M_.endo_nbr, spread);
frep('           (>1e-9 => a real path, not a column-constant default) : %d\n', ok);
assert(ok, 'guess_check[%s]: the seed is column-constant (spread %.3e) -- it did not reach the solver as a path', label, spread);
end

function lbl = classify_branch(okR2, okR3)
% classify_branch -- P2/P3/P4 of the prereg, as an explicit four-way switch.
if okR2 && ~okR3
    lbl = 'SEED';
elseif ~okR2 && okR3
    lbl = 'SOLVER';
elseif ~okR2 && ~okR3
    lbl = 'INTERACTION';
else
    lbl = 'NEITHER';
end
end

function C = run_four_cells(frep, a0, ishk_c_hy, imp, T100, shapeC, SEED_NS100, verbose)
% run_four_cells -- build the shocked HY arm at impulse `imp`, T=100 throughout, and
% return R1 (pereq + grow-continued), R2 (pereq + truncated-T200), R3 (AUSPAC + grow-
% continued), R4 (AUSPAC + truncated-T200). `SEED_NS100` is the impulse-INDEPENDENT
% no-shock seed chain, computed once by the caller and reused unchanged here.
a_arm = mk_arm(a0, ishk_c_hy, imp, shapeC(T100));
if verbose, frep('--- FOUR-CELL CONSTRUCTION @ impulse = %.10g ---\n', imp); end

% ---- rung 50: the ramp's OWN rung, reproduced exactly -- pereq=0, NO guess field -----
opt50 = struct('tolmode', 'relative', 'auxinit', true, 'shock', true, 'pereq', 0);
[oo50, d50] = safe_solve(@() pf_solve_pereq(50, a_arm, opt50));
rung50_ok = isfield(d50,'pereq_mode') && any(strcmp(d50.pereq_mode, {'CONVERGED','STALLED'}));
if verbose
    frep('  rung 50 (shocked, pf_solve_pereq, pereq=0, NO guess): mode=%s, dynare_ok=%d, relres=%.3e\n', ...
         getf(d50,'pereq_mode','ABORTED'), getf(d50,'dynare_ok',false), getf(d50,'relres',NaN));
end

if ~rung50_ok
    % The ramp itself could not have proceeded past rung 50 either -- R1/R3 have no
    % grow-continued seed to build. Reported, not fabricated.
    if verbose, frep('  ⛔ rung 50 itself REFUSED -- R1/R3''s grow-continued seed is UNAVAILABLE at this impulse.\n\n'); end
    R1 = struct('mode','UNAVAILABLE','rung50_mode',getf(d50,'pereq_mode','ABORTED'),'ok',false,'dynare_ok',false,'aborted',true);
    R3 = struct('conv',false,'ok',false,'iter',NaN,'relres',NaN,'aborted',true);
else
    G_grow = pf_grow_continue(oo50.endo_simul, a0.mlP, 50, 100, a0.mldP);
    if verbose, guess_check(frep, 'R1/R3', G_grow, a_arm); end

    % ---- R1: pereq + grow-continued (in-run CONTROL, the ramp's own rung 100) --------
    optR1 = opt50; optR1.guess = G_grow;
    [ooR1, dR1] = safe_solve(@() pf_solve_pereq(100, a_arm, optR1));
    R1 = struct('mode', getf(dR1,'pereq_mode','ABORTED'), 'rung50_mode', getf(d50,'pereq_mode','ABORTED'), ...
                 'ok', isfield(dR1,'pereq_mode') && any(strcmp(dR1.pereq_mode,{'CONVERGED','STALLED'})), ...
                 'dynare_ok', getf(dR1,'dynare_ok',false), 'relres', getf(dR1,'relres',NaN), 'aborted', getf(dR1,'aborted',false));
    if verbose
        frep('  R1 (pereq + grow-cont, T=100): mode=%s, dynare_ok=%d, relres=%.3e\n', R1.mode, R1.dynare_ok, R1.relres);
    end

    % ---- R3: AUSPAC + grow-continued (isolates the SOLVER) -----------------------------
    optR3 = struct('tolmode','relative','auxinit',true,'shock',true,'guess',G_grow);
    [ooR3, dR3] = safe_solve(@() pf_solve_auspac(100, a_arm, optR3));
    conv3 = isfield(dR3,'ok') && dR3.ok && isfinite(getf(dR3,'relres',NaN)) && dR3.relres < 1e-10;
    R3 = struct('conv', conv3, 'ok', getf(dR3,'ok',false), 'iter', getf(dR3,'iter',NaN), ...
                 'relres', getf(dR3,'relres',NaN), 'aborted', getf(dR3,'aborted',false));
    if verbose
        frep('  R3 (auspac  + grow-cont, T=100): converged=%d, iter=%g, relres=%.3e\n', R3.conv, R3.iter, R3.relres);
    end
end

if verbose, guess_check(frep, 'R2/R4', SEED_NS100, a_arm); end
% ⭐ THE CONTRAST'S OWN PREMISE: if the two seeds were the same array, R1/R3 vs R2/R4 would not be
% a SEED contrast at all and the whole four-cell reading would be vacuous. Asserted, not assumed.
if verbose && exist('G_grow', 'var') && ~isempty(G_grow)
    ncol = min(size(G_grow,2), size(SEED_NS100,2));
    seedgap = max(max(abs(G_grow(:,1:ncol) - SEED_NS100(:,1:ncol))));
    frep('    SEEDS DIFFER: max|G_grow - SEED_NS100| over %d shared cols = %.3e (>1e-9 required, or\n', ncol, seedgap);
    frep('           R1/R3 vs R2/R4 is not a seed contrast) : %d\n', seedgap > 1e-9);
    assert(seedgap > 1e-9, 'epsc_ramp_seed_probe: the two seeds are identical -- there is no seed contrast to read');
end

% ---- R2: pereq + truncated-T200 (isolates the SEED) ----------------------------------
optR2 = struct('tolmode','relative','auxinit',true,'shock',true,'pereq',0,'guess',SEED_NS100);
[ooR2, dR2] = safe_solve(@() pf_solve_pereq(100, a_arm, optR2));
R2 = struct('mode', getf(dR2,'pereq_mode','ABORTED'), ...
            'ok', isfield(dR2,'pereq_mode') && any(strcmp(dR2.pereq_mode,{'CONVERGED','STALLED'})), ...
            'dynare_ok', getf(dR2,'dynare_ok',false), 'relres', getf(dR2,'relres',NaN), 'aborted', getf(dR2,'aborted',false));
if verbose
    frep('  R2 (pereq + trunc-T200, T=100): mode=%s, dynare_ok=%d, relres=%.3e\n', R2.mode, R2.dynare_ok, R2.relres);
end

% ---- R4: AUSPAC + truncated-T200 (in-run CONTROL, 5.6e's C100) -------------------------
optR4 = struct('tolmode','relative','auxinit',true,'shock',true,'guess',SEED_NS100);
[ooR4, dR4] = safe_solve(@() pf_solve_auspac(100, a_arm, optR4));
conv4 = isfield(dR4,'ok') && dR4.ok && isfinite(getf(dR4,'relres',NaN)) && dR4.relres < 1e-10;
R4 = struct('conv', conv4, 'ok', getf(dR4,'ok',false), 'iter', getf(dR4,'iter',NaN), ...
            'relres', getf(dR4,'relres',NaN), 'aborted', getf(dR4,'aborted',false));
if verbose
    frep('  R4 (auspac  + trunc-T200, T=100): converged=%d, iter=%g, relres=%.3e\n\n', R4.conv, R4.iter, R4.relres);
end

C = struct('R1', R1, 'R2', R2, 'R3', R3, 'R4', R4);
end

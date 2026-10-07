% epsc_path_regime_probe -- ROW 13 (ledger 5.6e), research/model_build/dd_twin_port/lean/ROW_5.6e.md, tag L50P,
% PROBE-ONLY: no `.mod` edit, no battery owed, no wall/pin/ratchet added.
%
% WHAT THIS IS. §1.-349 recorded `eps_c` REFUSING on the HY multi-shock sweep
% (`pf_solve_ramp`, STALLED -> DIVERGED at rung T=100) where the PF sweep (§1.-347)
% solved it. That contrast attributes nothing: the two runs differ in THREE things at
% once -- REGIME (hyb vs mce compile), SOLVER PATH (`pf_solve_ramp` vs one direct
% `pf_solve_auspac(200)` warm-started from a converged seed), and HORIZON (the refusal is
% at T=100, a rung the PF probe never solved AS a horizon). This probe is the 2x2 PLUS
% the horizon arm, ONE shock (eps_c), ONE impulse, MEASURED in ONE run:
%
%   cell   regime      path                              status
%   A      PF (mce)    direct pf_solve_auspac(200)+guess    in-run CONTROL (repro §1.-347)
%   B      HY (hyb)    pf_solve_ramp(200)                 in-run CONTROL (repro §1.-349)
%   C      HY (hyb)    direct pf_solve_auspac(200)+guess    isolates REGIME (vs A)
%   D      PF (mce)    pf_solve_ramp(200)                 isolates PATH   (vs A)
%   A100   PF (mce)    direct pf_solve_auspac(100)          isolates HORIZON
%   C100   HY (hyb)    direct pf_solve_auspac(100)          isolates HORIZON
%
% REUSE, NOT REINVENTION. HY setup + `pf_solve_ramp` cells copy
% `auspac/probes/hyb_class_shocks_probe.m` (baseline via `auspac_baseline(2*Tmax)`,
% `pf_map_auspac`, compiling the EXISTING `consumption_joint_hyb.mod` -- NEVER
% regenerated -- the `options_.dynatol` re-assert after every `dynare()` call,
% `opt = struct('tolmode','relative','auxinit',true)`, `b1.shock=true`,
% `b1.guess=oo0.endo_simul`, the `d.rampfail`/`d.rungmodes` handling). PF cells copy
% `auspac/probes/pf_class_shocks_probe.m` (`pf_exhibit_setup(T)` -> `S0.a`, then
% `pf_solve_auspac(T, a_arm, b1)`, PESTAR derived ONCE and held fixed at every horizon --
% A100 reuses S0's own PESTAR/map rather than re-deriving one at 2*100).
%
% THE IMPULSE (P2): `eps_c` is a `res`-kind arm (shock_defs('class')), so
% `a.shape = [1; zeros(T-1,1)]`. It is computed ONCE, on the BACKWARD baseline (which is
% regime-independent), via the HY/PF probes' own two-pass normalisation
% (`shock_run_arm`/`shock_base_of`, P66 step-down + K3 refine), and the identical scalar
% is reused, unmodified, in all six cells -- asserted to 0 below, never read out of an
% existing report.
%
% BOTH COMPILES HAPPEN IN ONE PROCESS (h4_terminal_rule_probe.m's own precedent): the
% HY block runs first (compile `consumption_joint_hyb.mod`, cells B/C/C100), then the PF
% block (`pf_exhibit_setup` compiles `consumption_joint_mce.mod` internally, cells
% A/D/A100) -- M_/options_ must point at the regime a cell's own solve calls need, so the
% two blocks are NEVER interleaved. Both generated `.mod` files are hashed at entry and
% exit (P3); neither is expected to move (the HY file is never regenerated at all; the
% MCE file's regeneration inside `pf_exhibit_setup` is a deterministic no-op rewrite).
%
% A REFUSING CELL IS A RESULT: every solve call is wrapped in `safe_solve`, which never
% lets an exception (or a ramp's `d.rampfail`) abort the remaining cells. This probe
% never needs a D-table leg (no `oo.endo_simul(..., mlP+(1:T))` indexing at all), so the
% short-horizon-array hazard that forces that discipline elsewhere does not arise here --
% only scalar `d.ok`/`d.iter`/`d.relres`/`d.rampfail`/`d.rungmodes` are read.
%
% P4 (KILL/SCOPE): this row measures and attributes ONLY. No tolerance, `maxit` or wall
% is changed to make a cell converge -- every `dynatol`/`maxit` value here is the
% standard 1e-9/1e-12/200 re-assert idiom every precedent in this file family uses after
% a `dynare()` compile, never a per-cell adjustment.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ and probes/ on the
% path. MATLAB may segfault at teardown after a PF/HY run (§1.-66) -- judge by the report
% token, printed before teardown.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'epsc_path_regime_probe: CWD must be auspac/model');
root = fileparts(pwd);                                     % auspac/
repo = fileparts(root);                                    % repo root
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
csvdir  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
report  = fullfile(root, 'probes', 'epsc_path_regime_report.txt');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC eps_c PATH-vs-REGIME-vs-HORIZON PROBE -- ROW 13 (ledger 5.6e), tag L50P, PROBE-ONLY.\n');
frep('rule: research/lean/ROW_5.6e.md. No .mod edit, no battery owed, no wall/pin/ratchet.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

global M_ options_
allpass = true;
T = 200; Tmax = T; T100 = 100;

% ================================================================ P3: ENTRY SNAPSHOT
shaOf = @(rel) strtrim(evalcSys(sprintf('git -C %s hash-object %s', repo, rel)));
srcShaEntry = shaOf('auspac/model/consumption_joint.mod');
mceShaEntry = shaOf('auspac/model/consumption_joint_mce.mod');
hybShaEntry = shaOf('auspac/model/consumption_joint_hyb.mod');
[~, dynstat0] = system(sprintf('cd %s && git --no-pager status --porcelain -- archive', repo));
[~, legdiff0] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/parity/equivalence_legs.csv auspac/parity/biphasic_legs.csv'], repo));
[~, pinstat0] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/ported/CURRENT_IRF_PINS.txt auspac/aux/fx_phase_pin.txt auspac/aux/fx_q1_pos_pin.txt ' ...
    'auspac/aux/equivalence_pin.txt'], repo));
frep('--- P3 ENTRY SNAPSHOT ---\n');
frep('  consumption_joint.mod      = %s (expect 737d70bf9331...) : %d\n', srcShaEntry, startsWith(srcShaEntry, '737d70bf9331'));
frep('  consumption_joint_mce.mod  = %s\n', mceShaEntry);
frep('  consumption_joint_hyb.mod  = %s\n', hybShaEntry);
frep('  archive/ clean : %d ; legs csv clean : %d ; pin files clean : %d\n\n', ...
     isempty(strtrim(dynstat0)), isempty(strtrim(legdiff0)), isempty(strtrim(pinstat0)));

% =========================================== THE BACKWARD MODEL + EPS_C IMPULSE (ONCE)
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
assert(sum(strcmp({ARMS.cert}, 'eps_c')) == 1, 'epsc_path_regime_probe: eps_c not found exactly once in shock_defs(''class'')');
sh = ARMS(strcmp({ARMS.cert}, 'eps_c'));
assert(strcmp(sh.kind, 'res'), 'epsc_path_regime_probe: eps_c expected res-kind, got %s', sh.kind);

ixr = IX(strcmp(IX.shock, sh.cert), :);
assert(height(ixr) == 1, 'epsc_path_regime_probe: shock_index.csv row missing/ambiguous for eps_c');
target = ixr.target_size;
% P66 (equivalence_battery.m:96-123), REUSED VERBATIM: step the pass-1 probe down from
% 1.0 while the host is nonlinear at a unit innovation.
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
assert(~isempty(s1b), 'epsc_path_regime_probe: pass-1 probe never returned finite for eps_c (down to 1e-8)');
b1v = shock_base_of(sh.base_kind, s1b, sim0B, rsB, lastB) / p1;
assert(abs(b1v) >= 1e-12, 'epsc_path_regime_probe: eps_c normalisation base below the 1e-12 floor -- unexpected, STOP');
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
frep('  (two-pass P66 step-down + K3 refine: b1=%.6g target=%.4g %d pass(es), final err %.3f%%; exo={%s})\n', ...
     b1v, target, npass, 100*normerr, strjoin(sh.exo, ','));
frep('  the SAME scalar is reused, unmodified, in all six cells below (P2, asserted to 0).\n\n');

shapeC = @(Tn) [1; zeros(Tn-1,1)];   % eps_c is res-kind: a single-quarter innovation

% ======================================================================= PHASE 1: HY
frep('================================================================================\n');
frep('PHASE 1: HY (hyb) -- compiles the EXISTING consumption_joint_hyb.mod, NEVER regenerated\n');
frep('================================================================================\n');
[init, innov0, exon, last, bdesc] = auspac_baseline(2*Tmax);
frep('MAP-BASELINE, READ from auspac_baseline(2*Tmax=%d): res_carry ''%s'' / window %d / decay %.3g,\n', ...
     2*Tmax, bdesc.res_carry, bdesc.res_window, bdesc.res_decay);
frep('   trend %s, eff_regime %s, rest_g %s\n\n', string(bdesc.trend), bdesc.eff_regime, bdesc.rest_g);
ishk_i = find(strcmp(exon, 'res_AU_I_GAP'));
assert(~isempty(ishk_i), 'epsc_path_regime_probe: res_AU_I_GAP not an exogenous of the backward model');
pintxt = fileread(fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tkS = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tkS), 'epsc_path_regime_probe: eps_i shock size did not parse from the pin file');
eps_i_shock = str2double(tkS{1});

Binit = zeros(numel(enamesB), mlB);
for i = 1:numel(enamesB), Binit(i,:) = init{enamesB{i}}(last-mlB+1:last).data; end
Xall  = zeros(2*Tmax, numel(xnamesB));
for j = 1:numel(xnamesB), Xall(:,j) = innov0{xnamesB{j}}.data; end

dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert (dynare() resets every compile)
a0 = pf_map_auspac(enamesB, xnamesB, init, last, Binit, Xall, ishk_i, eps_i_shock);
ishk_c_hy = find(ismember(xnamesB, sh.exo));
assert(numel(ishk_c_hy) == numel(sh.exo), 'epsc_path_regime_probe: eps_c exo not found among the backward exogenous');
assert(all(a0.x2p(ishk_c_hy) > 0), 'epsc_path_regime_probe: eps_c exogenous not mapped into the HY model');
frep('HY SETUP: a0.mlP=%d, a0.ipe empty (no PE_MCE_ states in hybrid) : %d\n\n', a0.mlP, isempty(a0.ipe));

optHy = struct('tolmode', 'relative', 'auxinit', true);

% ---- CELL B: HY, pf_solve_ramp(200) -- in-run CONTROL, must reproduce §1.-349 -------
[oo0_B, d0_B] = safe_solve(@() pf_solve_ramp(T, a0, optHy));
a_B = mk_arm(a0, ishk_c_hy, IMP_epsc, shapeC(T));
b1_B = optHy; b1_B.shock = true; if isfield(d0_B,'ok') && d0_B.ok, b1_B.guess = oo0_B.endo_simul; end
[oo1_B, d1_B] = safe_solve(@() pf_solve_ramp(T, a_B, b1_B));
RES.B = report_ramp_cell(frep, 'B', 'HY(hyb)', 'pf_solve_ramp(200)', d1_B);

% ---- CELL C: HY, direct pf_solve_auspac(200)+guess -- isolates REGIME (vs A) ---------
b0_C = struct('tolmode', 'relative', 'auxinit', true);
if isfield(d0_B,'ok') && d0_B.ok, b0_C.guess = oo0_B.endo_simul; end
[oo0_C, d0_C] = safe_solve(@() pf_solve_auspac(T, a0, b0_C));
a_C = mk_arm(a0, ishk_c_hy, IMP_epsc, shapeC(T));
b1_C = struct('tolmode', 'relative', 'auxinit', true, 'shock', true);
if isfield(d0_C,'ok') && d0_C.ok, b1_C.guess = oo0_C.endo_simul; end
[oo1_C, d1_C] = safe_solve(@() pf_solve_auspac(T, a_C, b1_C));
RES.C = report_direct_cell(frep, 'C', 'HY(hyb)', 'direct pf_solve_auspac(200)+guess', d1_C);

% ---- CELL C100: HY, direct pf_solve_auspac(100) -- isolates HORIZON ------------------
% Seed is CELL B's own no-shock ramp reference (T=200), truncated automatically by
% pf_solve_auspac's guess assignment -- the same "longer converged path as a truncated
% guess" idiom pf_class_shocks_probe.m already uses for S0.ooT0.
b0_C100 = struct('tolmode', 'relative', 'auxinit', true);
if isfield(d0_B,'ok') && d0_B.ok, b0_C100.guess = oo0_B.endo_simul; end
[oo0_C100, d0_C100] = safe_solve(@() pf_solve_auspac(T100, a0, b0_C100));
a_C100 = mk_arm(a0, ishk_c_hy, IMP_epsc, shapeC(T100));
b1_C100 = struct('tolmode', 'relative', 'auxinit', true, 'shock', true);
if isfield(d0_C100,'ok') && d0_C100.ok, b1_C100.guess = oo0_C100.endo_simul; end
[oo1_C100, d1_C100] = safe_solve(@() pf_solve_auspac(T100, a_C100, b1_C100));
RES.C100 = report_direct_cell(frep, 'C100', 'HY(hyb)', 'direct pf_solve_auspac(100)', d1_C100);

% ======================================================================= PHASE 2: PF
frep('================================================================================\n');
frep('PHASE 2: PF (mce) -- pf_exhibit_setup compiles consumption_joint_mce.mod internally\n');
frep('================================================================================\n');
S0 = pf_exhibit_setup(Tmax);
ishk_c_pf = find(ismember(S0.xnames, sh.exo));
assert(numel(ishk_c_pf) == numel(sh.exo), 'epsc_path_regime_probe: eps_c exo not found among S0.xnames');
assert(all(S0.a.x2p(ishk_c_pf) > 0), 'epsc_path_regime_probe: eps_c exogenous not mapped into the PF/MCE model');
frep('PF SETUP: %d PAC hosts, PESTAR derived ONCE at 2T=%d, held FIXED at every horizon below\n\n', ...
     S0.binfo.n_hosts, 2*Tmax);

% ---- CELL A: PF, direct pf_solve_auspac(200)+guess -- in-run CONTROL, must reproduce §1.-347
b0_A = S0.fullb; b0_A.guess = S0.ooT0.endo_simul;
[oo0_A, d0_A] = safe_solve(@() pf_solve_auspac(T, S0.a, b0_A));
a_A = mk_arm(S0.a, ishk_c_pf, IMP_epsc, shapeC(T));
b1_A = S0.fullb; b1_A.shock = true; if isfield(d0_A,'ok') && d0_A.ok, b1_A.guess = oo0_A.endo_simul; end
[oo1_A, d1_A] = safe_solve(@() pf_solve_auspac(T, a_A, b1_A));
RES.A = report_direct_cell(frep, 'A', 'PF(mce)', 'direct pf_solve_auspac(200)+guess', d1_A);

% ---- CELL D: PF, pf_solve_ramp(200) -- isolates PATH (vs A) ------------------------
% opt.termPE = S0.PESTAR so D solves against the SAME terminal condition as A: the path
% is the only thing that differs between A and D.
optPf = struct('tolmode', 'relative', 'auxinit', true, 'termPE', S0.PESTAR);
[oo0_D, d0_D] = safe_solve(@() pf_solve_ramp(T, S0.a, optPf));
a_D = mk_arm(S0.a, ishk_c_pf, IMP_epsc, shapeC(T));
b1_D = optPf; b1_D.shock = true; if isfield(d0_D,'ok') && d0_D.ok, b1_D.guess = oo0_D.endo_simul; end
[oo1_D, d1_D] = safe_solve(@() pf_solve_ramp(T, a_D, b1_D));
RES.D = report_ramp_cell(frep, 'D', 'PF(mce)', 'pf_solve_ramp(200)', d1_D);

% ---- CELL A100: PF, direct pf_solve_auspac(100) -- isolates HORIZON -----------------
% Seed is S0.ooT0 (T=200), truncated automatically; PESTAR is S0's own, held fixed
% across horizons (pf_exhibit_setup's own doctrine: "a property of the MODEL, derived
% at the longest reachable horizon and HELD FIXED at every horizon").
b0_A100 = S0.fullb; b0_A100.guess = S0.ooT0.endo_simul;
[oo0_A100, d0_A100] = safe_solve(@() pf_solve_auspac(T100, S0.a, b0_A100));
a_A100 = mk_arm(S0.a, ishk_c_pf, IMP_epsc, shapeC(T100));
b1_A100 = S0.fullb; b1_A100.shock = true; if isfield(d0_A100,'ok') && d0_A100.ok, b1_A100.guess = oo0_A100.endo_simul; end
[oo1_A100, d1_A100] = safe_solve(@() pf_solve_auspac(T100, a_A100, b1_A100));
RES.A100 = report_direct_cell(frep, 'A100', 'PF(mce)', 'direct pf_solve_auspac(100)', d1_A100);

% ================================================================ P2: IMPULSE IDENTITY
SHOCKS = [a_A.shock, a_B.shock, a_C.shock, a_D.shock, a_A100.shock, a_C100.shock];
p2_maxdiff = max(abs(SHOCKS - IMP_epsc));
p2_pass = (p2_maxdiff == 0);
frep('P2 %s -- the impulse is the SAME scalar (%.10g) fed to all six cells'' a_arm.shock,\n', pf(p2_pass), IMP_epsc);
frep('   asserted, not merely reused by construction: max|cell.shock - IMP_epsc| = %.3e\n\n', p2_maxdiff);
if ~p2_pass, allpass = false; end

% ================================================================ P1: THE TWO CONTROLS
[~, headPF] = system(sprintf('cd %s && git --no-pager show HEAD:auspac/probes/pf_class_shocks_report.txt', repo));
tokA = regexp(headPF, 'ARM eps_c \(kind=res[^\n]*\):\s*converged (true|false), iter (\d+), relres ([0-9.eE+-]+) :', 'tokens', 'once');
assert(~isempty(tokA), 'epsc_path_regime_probe: could not parse eps_c from the committed pf_class_shocks_report.txt (P1)');
histA_conv = strcmp(tokA{1}, 'true'); histA_iter = str2double(tokA{2}); histA_relres = str2double(tokA{3});
p1A_pass = ~RES.A.aborted && RES.A.ok == true && isfinite(RES.A.relres) && RES.A.relres < 1e-10;
frep('P1 ⭐ CONTROL -- cell A reproduces §1.-347''s PF eps_c (committed pf_class_shocks_report.txt,\n');
frep('   git HEAD): converged=%d iter=%g relres=%.3e. This run: converged=%d iter=%g relres=%.3e.\n', ...
     histA_conv, histA_iter, histA_relres, RES.A.ok, RES.A.iter, RES.A.relres);
frep('   Gate (must hold to attribute anything): converged AND relres < 1e-10 : %d\n', p1A_pass);
if ~p1A_pass, allpass = false; end

[~, headHY] = system(sprintf('cd %s && git --no-pager show HEAD:auspac/probes/hyb_class_shocks_report.txt', repo));
tokB = regexp(headHY, 'ARM eps_c \(kind=res[^\n]*RAMP REFUSED at rung T=(\d+)\n\s*\(rung modes: ([^)]+)\)', 'tokens', 'once');
assert(~isempty(tokB), 'epsc_path_regime_probe: could not parse eps_c from the committed hyb_class_shocks_report.txt (P1)');
histB_rung  = str2double(tokB{1});
histB_modes = strtrim(tokB{2});
p1B_rung  = strcmp(RES.B.rampfail_str, sprintf('%d', histB_rung));
p1B_modes = strcmp(RES.B.rungmodes, histB_modes);
p1B_pass  = p1B_rung && p1B_modes;
frep('P1 ⭐ CONTROL -- cell B reproduces §1.-349''s refusal (committed hyb_class_shocks_report.txt,\n');
frep('   git HEAD): RAMP REFUSED at rung T=%d, rung modes ''%s''. This run: rampfail=%s, modes=''%s''.\n', ...
     histB_rung, histB_modes, RES.B.rampfail_str, RES.B.rungmodes);
frep('   Gate (same rung AND same rung modes) : %d\n', p1B_pass);
if ~p1B_pass, allpass = false; end
frep('P1 overall %s -- if either in-run control disagrees with the entry it reproduces, the cells\n', pf(p1A_pass && p1B_pass));
frep('  are not the same object and no attribution may be read from the rest of this report.\n\n');

% ============================================================== PREDICTIONS H1/H2/H3
frep('--- PREDICTIONS: H1 (PATH) / H2 (REGIME) / H3 (HORIZON), none preferred ---\n');
frep('  2x2 @ T=200:  A PF/direct=%-8s  D PF/ramp=%-8s  |  C HY/direct=%-8s  B HY/ramp=%-8s\n', ...
     vs(RES.A.conv), vs(RES.D.conv), vs(RES.C.conv), vs(RES.B.conv));
frep('  horizon @ T=100:  A100 PF/direct=%-8s  C100 HY/direct=%-8s\n\n', vs(RES.A100.conv), vs(RES.C100.conv));

if RES.C.conv && ~RES.D.conv
    frep('  => H1 PATH: C converges and D refuses -- the ramp''s rung-100 grow-continued start is\n');
    frep('     outside the basin, and eps_c is fine under HY. §1.-349''s "regime-specific" reading is\n');
    frep('     DEAD; the HY D-table gap is a harness defect, not a model property.\n\n');
elseif RES.C.conv && RES.D.conv
    frep('  => neither H1 nor H2 as stated: BOTH C and D converge, so the path is EXONERATED and\n');
    frep('     only the horizon arm (H3) can speak.\n\n');
elseif ~RES.C.conv && RES.D.conv
    frep('  => H2 REGIME: C refuses and D converges -- the hybrid model itself cannot take this\n');
    frep('     shock at this impulse. The D-table''s eps_c/HY ABSENT is a real model finding and stays.\n\n');
else
    frep('  => neither H1 nor H2: BOTH C and D refuse -- regime and path remain confounded; the\n');
    frep('     horizon arm (H3) decides.\n\n');
end
if (~RES.A100.conv) || (~RES.C100.conv)
    frep('  => H3 HORIZON: %s%srefuse(s) at T=100 where the corresponding T=200 direct solve\n', ...
         ifel(~RES.A100.conv, 'A100 ', ''), ifel(~RES.C100.conv, 'C100 ', ''));
    frep('     converges -- a T=100 refusal in BOTH regimes rules out regime as the cause; in ONE\n');
    frep('     regime only it is regime-AT-THAT-HORIZON, not regime per se.\n\n');
else
    frep('  => H3 HORIZON not triggered: both A100 and C100 converge at T=100.\n\n');
end

% ==================================================== P4 (⚠ MEASURED, not predicted)
frep('P4 ⚠ MEASURED, not predicted -- a refusal here is the FINDING, never cured (clause 4):\n');
CELLS = {'A','B','C','D','A100','C100'};
for c = 1:numel(CELLS)
    r = RES.(CELLS{c});
    if r.aborted
        frep('    %-5s ABORTED (exception)\n', r.label);
    elseif isfield(r,'rampfail_str') && ~strcmp(r.rampfail_str,'')
        frep('    %-5s REFUSED (ramp died at rung T=%s, modes: %s)\n', r.label, r.rampfail_str, r.rungmodes);
    else
        frep('    %-5s %s (iter %g, relres %.3e)\n', r.label, ifel(r.conv,'CONVERGED','REFUSED'), r.iter, r.relres);
    end
end
frep('  ⛔ P4 SCOPE: no tolerance, maxit or wall was changed anywhere in this file to make a cell\n');
frep('  converge -- every dynatol/maxit value used is the standard 1e-9/1e-12/200 re-assert idiom\n');
frep('  every precedent in this file family uses after a dynare() compile.\n\n');

% ================================================================= P3: EXIT SNAPSHOT
srcShaExit = shaOf('auspac/model/consumption_joint.mod');
mceShaExit = shaOf('auspac/model/consumption_joint_mce.mod');
hybShaExit = shaOf('auspac/model/consumption_joint_hyb.mod');
[~, dynstat1] = system(sprintf('cd %s && git --no-pager status --porcelain -- archive', repo));
[~, legdiff1] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/parity/equivalence_legs.csv auspac/parity/biphasic_legs.csv'], repo));
[~, pinstat1] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/ported/CURRENT_IRF_PINS.txt auspac/aux/fx_phase_pin.txt auspac/aux/fx_q1_pos_pin.txt ' ...
    'auspac/aux/equivalence_pin.txt'], repo));
p3_srcok = strcmp(srcShaEntry, srcShaExit) && startsWith(srcShaExit, '737d70bf9331');
p3_mceok = strcmp(mceShaEntry, mceShaExit);
p3_hybok = strcmp(hybShaEntry, hybShaExit);
p3_pass  = p3_srcok && p3_mceok && p3_hybok && isempty(strtrim(dynstat1)) && ...
           isempty(strtrim(legdiff1)) && isempty(strtrim(pinstat1));
frep('--- P3 EXIT SNAPSHOT (both generated .mod files byte-identical at entry and exit; no new surface) ---\n');
frep('  consumption_joint.mod      entry=%s exit=%s (== , 737d70bf9331 prefix) : %d\n', ...
     srcShaEntry(1:12), srcShaExit(1:12), p3_srcok);
frep('  consumption_joint_mce.mod  entry=%s exit=%s (==) : %d\n', mceShaEntry(1:12), mceShaExit(1:12), p3_mceok);
frep('  consumption_joint_hyb.mod  entry=%s exit=%s (==) : %d\n', hybShaEntry(1:12), hybShaExit(1:12), p3_hybok);
frep('  archive/ clean : %d ; legs csv clean (nothing scored) : %d ; pin files clean (no pin row written) : %d\n', ...
     isempty(strtrim(dynstat1)), isempty(strtrim(legdiff1)), isempty(strtrim(pinstat1)));
frep('  P3 : %d\n\n', p3_pass);
if ~p3_pass, allpass = false; end

frep('================================================================================\n');
frep('eps_c PATH-vs-REGIME-vs-HORIZON PROBE (ROW 13, ledger 5.6e, L50P): %s -- P1=%s P2=%s P3=%s\n', ...
     pf(allpass), pf(p1A_pass && p1B_pass), pf(p2_pass), pf(p3_pass));
fclose(fid);
fprintf('epsc_path_regime_probe: report written to %s\n', report);

if ~allpass
    error('epsc_path_regime_probe: one or more controls FAILED -- see auspac/probes/epsc_path_regime_report.txt');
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

function s = vs(b)
if b, s = 'CONV'; else, s = 'REFUSED'; end
end

function am = mk_arm(base, ishk, shock, shape)
% mk_arm -- clone a solve map and override the injected exogenous, its size and shape.
% pf_map_auspac.m stores ishk/shock for nothing else (pf_class_shocks_probe.m's own C0
% finding), so this clone-and-override is identical to a fresh map with the same T.
am = base;
am.ishk  = ishk;
am.shock = shock;
am.shape = shape;
end

function r = report_direct_cell(frep, label, regime, pathname, d)
% report_direct_cell -- print + record a direct pf_solve_auspac cell. A refusal is never
% an exception here (pf_solve_auspac always returns d.ok/d.iter/d.relres); `safe_solve`
% only catches a genuine thrown error.
if isfield(d, 'aborted') && d.aborted
    frep('CELL %-5s %-8s %-32s: ABORTED (exception) -- %s\n', label, regime, pathname, d.err);
    r = struct('label', label, 'ok', false, 'iter', NaN, 'relres', NaN, 'conv', false, ...
                'aborted', true, 'rampfail_str', '', 'rungmodes', '');
    return
end
conv = d.ok && isfinite(d.relres) && d.relres < 1e-10;
frep('CELL %-5s %-8s %-32s: converged %s, iter %g, relres %.3e : %s\n', ...
     label, regime, pathname, string(d.ok), d.iter, d.relres, string(conv));
r = struct('label', label, 'ok', d.ok, 'iter', d.iter, 'relres', d.relres, 'conv', conv, ...
            'aborted', false, 'rampfail_str', '', 'rungmodes', '');
end

function r = report_ramp_cell(frep, label, regime, pathname, d)
% report_ramp_cell -- print + record a pf_solve_ramp cell. A ramp refusal returns
% d.rampfail (the rung it died at) and d.rungmodes, never oo at the requested horizon --
% no D-table leg is computed here so that shorter array is never indexed.
if isfield(d, 'aborted') && d.aborted
    frep('CELL %-5s %-8s %-32s: ABORTED (exception) -- %s\n', label, regime, pathname, d.err);
    r = struct('label', label, 'ok', false, 'iter', NaN, 'relres', NaN, 'conv', false, ...
                'aborted', true, 'rampfail_str', '', 'rungmodes', '');
    return
end
if isfield(d, 'rampfail')
    modes = strjoin(cellstr(d.rungmodes), ' -> ');
    frep('CELL %-5s %-8s %-32s: RAMP REFUSED at rung T=%d (rung modes: %s)\n', ...
         label, regime, pathname, d.rampfail, modes);
    r = struct('label', label, 'ok', false, 'iter', NaN, 'relres', NaN, 'conv', false, ...
                'aborted', false, 'rampfail_str', sprintf('%d', d.rampfail), 'rungmodes', modes);
    return
end
modes = ''; if isfield(d, 'rungmodes'), modes = strjoin(cellstr(d.rungmodes), ' -> '); end
conv = d.ok && isfinite(d.relres) && d.relres < 1e-10;
frep('CELL %-5s %-8s %-32s: converged %s, iter %g, relres %.3e (rung modes: %s) : %s\n', ...
     label, regime, pathname, string(d.ok), d.iter, d.relres, modes, string(conv));
r = struct('label', label, 'ok', d.ok, 'iter', d.iter, 'relres', d.relres, 'conv', conv, ...
            'aborted', false, 'rampfail_str', '', 'rungmodes', modes);
end

function [oo, d] = safe_solve(fn)
% safe_solve -- "a refusing cell is a RESULT: catch it, print it, continue". Wraps every
% pf_solve_auspac/pf_solve_ramp call so a genuine thrown exception on one cell can never
% abort the remaining cells (a graceful refusal -- d.ok=false or d.rampfail -- is NOT an
% exception and passes through fn() untouched).
try
    [oo, d] = fn();
catch ME
    oo = [];
    d  = struct('ok', false, 'relres', NaN, 'iter', NaN, 'aborted', true, ...
                 'err', getReport(ME, 'basic', 'hyperlinks', 'off'));
end
end

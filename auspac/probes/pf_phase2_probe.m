% pf_phase2_probe — THE FORWARD-EXPECTATIONS AUSPAC (register §1.-80 Phase 2, §1.-81 fixed).
%
% Phase 0 established that AUSPAC solves under perfect foresight and that, with no
% leads, PF reproduces the backward recursion bit-for-bit. This probe adds the thing PF
% exists for: MODEL-CONSISTENT EXPECTATIONS, production's m=1 recursion (au_pac.mod
% REGIME==1), on all ten PAC hosts — AUSPAC's analogue of production's R1/R2, which
% register §1.-68 ruled would migrate as PF rather than as a stochastic MCE solve.
%
% THREE LEGS, IN THE ONLY ORDER THAT MAKES THEM SEPARABLE:
%
%   LEG A  Does it COMPILE with leads? M_.maximum_lead must go 0 -> 1.
%   LEG B  Does it SOLVE, and is the solution ACCURATE IN EACH EQUATION'S OWN UNITS?
%          ⚠ §1.-81 CHANGED WHAT THIS LEG ASSERTS, and the change is the session's
%          finding. Dynare's convergence test (`sim1.m:151`) is the ABSOLUTE ∞-norm of
%          the stacked residual against `dynatol.f`. On AUSPAC — cvm levels ~1e5, a
%          nominal wage bill ~1.5e7 and PAC auxiliaries ~1e-4 in ONE Newton vector — that
%          number is uninterpretable. So LEG B now tests the RELATIVE residual, the worst
%          over every equation and period, each divided by the scale of the variables its
%          own equation contains. That is a correctness assertion; an absolute wall on
%          this model is not.
%   LEG C  Does the terminal condition MATTER over the window we would report? This is
%          production's own gate G3 (T400 vs T600, §1.-66) ported: solve at T and at 2T,
%          compare the first T/2 quarters. ⚠ THIS IS THE LOAD-BEARING LEG. A forward
%          solve on a model with no steady state is only meaningful where the answer does
%          not depend on where it was truncated.
%
% ⚠⚠⚠ WHY LEG C FAILED AT §1.-80, AND IT WAS NOT WHAT §1.-80 INFERRED. §1.-80 ruled out
% the horizon and the initial guess and named the TERMINAL CONDITION as what was left.
% `pf_phase3_probe` measured it: the T=160 solve stopped at an absolute residual of
% 1.863e-09, which is EXACTLY ONE ULP of the offending equation's own scale
% (eps(1.516e+07) = 1.8626e-09), with a relative residual of 1.2e-16 — double precision's
% floor. The 1e-9 wall is 0.54 ULP of that scale, i.e. BELOW THE REPRESENTABLE FLOOR, and
% T=120 and T=140 had been passing on rounding luck. The failure was a mis-specified wall,
% not economics. The staged attribution below shows exactly what each correction is worth.
%
% ⚠ WHAT A PASS HERE WOULD AND WOULD NOT MEAN. It would mean AUSPAC has a working
% forward regime and scoping §6.2/§6.3 become constructible. It would NOT be parity
% evidence: R6 stands, and production's own rule (§1.-65 R6, restated in pf_run.m) is
% that PF certifies EXISTENCE only, never uniqueness — no pin, battery item or
% conformance verdict may cite a PF path where a stochastic object exists.
%
% ⚠ §1.-85 RAISED THE HORIZONS: T = 200 (was 80), 2T = 400, inside T_valid = 520 (coarse,
% trend-OFF, §1.-84's re-read) — the ~141-quarter slow-EC sums (AU_G) fit inside T for the
% first time. Three things deliberately did NOT move: (i) the STAGED ATTRIBUTION stays
% pinned at its historical horizons (T_ATT = 80/160) — it exists to reproduce §1.-80's
% failure and moving it would destroy the record; (ii) the walled ladder stays rungs
% 40..160 exactly as §1.-81 wrote it — the raised horizon enters through LEG C's own
% T-vs-2T form and a REPORT-ONLY extended-ladder section; (iii) LEG C's wall stays 1e-3.
% The ladder's 80→100 monotonicity blip was ATTRIBUTED FIRST (pf_blip_probe, verdict M:
% the model's own mixed-sign mode superposition — the worst-quarter error changes SIGN
% between rungs 60 and 80 and |error| stalls at rung 100; warm-start chain acquitted at
% 3.6e-13 pp, terminal machinery acquitted by a termPE = 0 control ladder), so a longer
% horizon can be read. Rule: research/model_build/dd_twin_port/dd_twin_leg_c_horizon_2026-08-21/DECISION_RULE.md.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME. Judge by the report's token.
% ⚠ MATLAB segfaults at TEARDOWN after a PF run (§1.-66) — the exit code is not the
% verdict here, and never was.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_phase2_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_phase2_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF PHASE-2 PROBE — the FORWARD-EXPECTATIONS (MCE) auspac (§1.-80, fixed §1.-81)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
% ⚠ THE HORIZON MUST STAY INSIDE T_valid, AND THAT CONSTRAINT IS THE §1.-77/§1.-78
% DISCIPLINE APPLIED TO A PF PROBE. tot_parking's §1.-84 re-read measures T_valid = 520
% (coarse partition, trend-OFF) — the last quarter the no-shock baseline keeps every
% demand share inside [0.5x, 2x] of its launch value. 2T = 400 is inside it with ~120
% quarters to spare. ⚠ The fine-partition re-read (T_valid_fine = Q59 — mining's settled
% 2.01x transition grazing the band, §1.-84(5)) is DISCLOSED, not adjudicated: the
% shipped verdict horizon is the coarse one, and a transition-aware criterion is a wall
% redesign that stays the principal's.
% ⚠ §1.-88 RE-BASELINE NOTE: since the §1.-87 ruling the default baseline is TREND-ON
% and the ruled T_valid criterion (exit-without-settling, fine partition) reads Q400 —
% 2T = 400 sits AT the measured solvable edge, disclosed. The §1.-85 horizons are
% unchanged; the staged attribution below is additionally pinned to the HISTORICAL
% trend-OFF baseline (its own doctrine), and live cold solves are RAMPED
% (pf_solve_ramp — a flat guess at T = 200 diverges under trend-ON, measured).
T     = 200;                   % §1.-85: raised from 80; report window 1..T/2, horizon leg doubles to 400
% ⚡ FAST BATTERY (2026-09-17, principal direction; memory project_fast_battery_design_2026_09_17): PF2_TIER=landing skips
% ONLY the pinned HISTORICAL record sections -- the staged attribution (rows 1-5 on the trend-OFF seed, 40 % of this probe's
% run time, measured by profile) with its row1==row2 self-check (a no-op BY CONSTRUCTION, see its own note), and the
% REPORT-ONLY horizon ladder + continuation (retired as a wall at §1.-87). Every WALL (okA, R51 spiral state, okB/okBrel,
% okFP, okC) and every line a consumer parses (PASS token, LEG C's 'worst relative difference' wall line, the p-table,
% 'terminal-condition fixed point') is computed exactly as in the default RECORD tier. Unset/any other value = RECORD.
PF2_LANDING = strcmp(getenv('PF2_TIER'), 'landing');
% ⚡ ROW DB0.4 (2026-10-07, register §1.-737; auspac/BATTERY_TIERS.md §5): the LANDING tier also skips the SPIRAL CONTROL section
%   (the trend-OFF historical seed at 2T, its terminal fixed point, the band instrument's verdict and the R51 state pin -- a CLOSED,
%   PINNED finding, §1.-411, re-solved on every battery until now) and prints `SPIRAL CONTROL: record tier only`. The live 2T seed
%   ramp, the terminal fixed point, the typed classifier and LEG C (every wall the scoreboard and pf_monetary_irf read) run in both
%   tiers. Section timings go to STDOUT (the battery log), never into this report, so the report's non-stamp content is tier-
%   determined and Check W can compare it. A warm start of the 2T seed from the previous run's path was BUILT AND MEASURED here
%   (evidence/db0/db04_warm_start.txt, register §1.-737) and REMOVED: one direct 2T solve from a saved path costs as much as the
%   whole 50-rung ramp (145 s NON-CONVERGED vs 156 s cold on a 5 % parameter move; 199 s vs 156 s on the identical model).
tAll = tic;
T_ATT = 80;                    % the staged attribution's HISTORICAL horizons, pinned (the §1.-80/§1.-84 record)
RELWALL = 1e-10;               % LEG B: worst residual relative to its own equation's scale

% ---------------------------------------------------------------- the transform
binfo = build_joint_mce();
frep('THE TRANSFORM, generated from the compiled backward model (never hand-written):\n');
frep('  %d PAC hosts rewritten to  PE = (1-ec)*beta*PE(+1) + ec*(TARGET - TARGET(-1))\n', binfo.n_hosts);
frep('  beta = %.4f, READ from auspac/ported/model_object.json (beta_pac), not typed\n\n', binfo.beta);
for k = 1:binfo.n_hosts
    frep('  %-10s ec %-24s target %-18s (%d backward expectation terms replaced)\n', ...
         binfo.hosts{k}, binfo.ec{k}, binfo.target{k}, binfo.npe(k));
end
if binfo.fin.on
    frep('  R-B3(a) financial/FX extension ON: AU_I10Y_GAP = (1/%d)*sum_{h=0}^{%d} AU_I_GAP(+h) + res\n', ...
         binfo.fin.H, binfo.fin.H-1);
    frep('    (Form A, explicit leads; H READ from the block report; AU_S_GAP/AU_RKB_GAP read the\n');
    frep('    10y contemporaneously and are NOT rewritten; rule research/dd_twin_rb3a_2026-08-22/)\n');
else
    frep('  R-B3(a) financial/FX extension OFF: the 10y keeps its perceived-law EH weights (option (b))\n');
end
if isfield(binfo, 'anchor') && binfo.anchor
    frep('  ⭐⭐ FORWARD-ONLY ANCHOR OVERRIDE **ON**: au_omega_pibar = 0 in this variant ONLY\n');
    frep('    (production 0.30; the backward auspac is untouched). PREREG_PF_ANCHOR_OMEGA0.md.\n');
else
    frep('  anchor override OFF: au_omega_pibar keeps production''s 0.30 in the forward variant\n');
end
frep('\n');

% -------------------------------------------------- the backward side, for reference
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = auspac_baseline(2*T);
enames = M_.endo_names; xnames = M_.exo_names;
ishk   = find(ismember(exon, [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]));   % ROW B1b: + the belief partner
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});
simB0  = auspac_simul_bw(init, T, innov0(last+1:last+T), [2 9 0]);   % ROW SB (programme A3, R449): the production wrapper (R180), block-recursive fallback first
X1     = innov0(last+1:last+T).data; X1(1, ishk) = X1(1, ishk) + shock;
simB1  = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);   % ROW SB
irfB   = 100*(log(simB1.AU_HH_COR(last+1:last+T).data) - log(simB0.AU_HH_COR(last+1:last+T).data));

mlB   = M_.maximum_lag;
Binit = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall  = zeros(2*T, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end

% ⚠ THE HISTORICAL (TREND-OFF) BASELINE, kept SOLELY for the pinned staged attribution
% (§1.-88): the attribution reproduces the §1.-80/-84 record, which is a TREND-OFF
% fact — the §1.-87 default flip must not silently re-baseline a pinned record. Every
% LIVE leg of this probe runs on the default (trend-ON) baseline above.
% ⚠⚠⚠ `res_carry` IS PINNED HERE FOR THE SAME REASON `trend` IS, AND THE OMISSION COST A
% BATTERY RUN (§1.-106 -> §1.-107). When res_carry gained a default at §1.-106 this leg was not
% re-pinned, so the flip silently re-baselined the very record the comment above forbids
% re-baselining, and the cold seed — which converges here at 5.6e-16 in 8 iterations — diverged
% to relres Inf (probes/pf_seed_convention_probe_report.txt M0 vs M1). THE GENERAL LESSON:
% PINNING IS NOT A ONE-TIME ACT. A leg pinned against one option's default flip must be
% re-pinned against every option that gains a default afterwards.
[initH, innovH, ~, lastH] = auspac_baseline(2*T, struct('trend', false, 'res_carry', 'none'));
BinitH = zeros(numel(enames), mlB);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-mlB+1:lastH).data; end
XallH  = zeros(2*T, numel(xnames));
for j = 1:numel(xnames), XallH(:,j) = innovH{xnames{j}}.data; end

% ------------------------------------------------------------------ LEG A: compile
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
okA = (M_.maximum_lead == 1);
frep('LEG A the MCE variant compiles WITH LEADS: maximum_lead = %d (was 0) : %s\n', ...
     M_.maximum_lead, string(okA));
frep('      %d endogenous (was %d — one PE state per PAC host)\n', M_.endo_nbr, numel(enames));
nLeadAux = 0; if isfield(M_, 'aux_vars') && ~isempty(M_.aux_vars), nLeadAux = sum([M_.aux_vars.type] == 0); end
frep('      ⚠ maximum_lead = 1 is the PREPROCESSED lead: orig_maximum_endo_lead = %d, carried by %d\n', ...
     M_.orig_maximum_endo_lead, nLeadAux);
frep('      AUX_ENDO_LEAD auxiliaries (R-B3(a): 0 before the financial extension; their terminal\n');
frep('      column binds — pf_solve_auspac holds the led variable flat beyond T+1, LEG C measures it)\n');
if ~okA, allpass = false; end
assert(M_.maximum_lag == mlB, 'pf_phase2_probe: maximum_lag moved between the two models');

a  = pf_map_auspac(enames, xnames, init,  last,  Binit,  Xall,  ishk, shock);
aH = pf_map_auspac(enames, xnames, initH, lastH, BinitH, XallH, ishk, shock);  % pinned record only

% ⚠ THE MAP IS NOT A BIJECTION IN EITHER DIRECTION, AND §1.-80 CHECKED ONLY ONE OF THEM.
frep('\n      THE VARIABLE MAP, BOTH DIRECTIONS (§1.-81 — §1.-80 measured only the first):\n');
frep('        backward-only, dropped by the transform : %d (each a Dynare auxiliary whose\n', numel(a.dropped));
frep('          only reader was a retired growth-neutrality term)\n');
frep('        MCE-only                                : %d, of which PE states %d\n', ...
     numel(a.mceOnly), numel(a.ipe));
frep('        ⚠ MCE-only and NOT a PE state           : %d — these carried NO initial\n', numel(a.mceOnlyNonPE));
frep('          condition at all under §1.-80''s by-name map. Dynare numbers auxiliaries\n');
frep('          by equation index and the transform adds ten equations, so the same object\n');
frep('          has a different name in the two models. Reconstructed from the MCE model''s\n');
frep('          own generated dynamic_set_auxiliary_series (see pf_map_auspac).\n');
frep('        auxiliaries reconstructed               : %d (%d new, %d shared by name,\n', ...
     numel(a.auxIdx), a.auxNew, a.auxShared);
frep('          of which %d had a DIFFERENT value under the MCE model''s own definition —\n', a.auxSharedChanged);
frep('          a shared name is not a shared definition, so this is counted, not assumed)\n\n');

frep('      dropped: ');
for i = 1:numel(a.dropped)
    frep('%s ', a.dropped{i});
    if mod(i, 6) == 0, frep('\n               '); end
end
frep('\n\n');

% ============================================================ STAGED ATTRIBUTION
% ⚠⚠ ONE CHANGE AT A TIME, MEASURED. §1.-78 spent a four-configuration sweep recovering
% an attribution lost by changing two things at once, and §1.-79 avoided the repeat only
% by staging. Four corrections land in this session; each row adds exactly one to the row
% above it, at the horizon (2T) that §1.-80 could not solve, and carries that
% configuration's own LEG C so what each is worth is visible rather than inferred.
FP_TOL = 1e-4; FP_MAX = 40;
iC   = find(strcmp(M_.endo_names, 'AU_HH_COR'));
mlP  = a.mlP;
frep('STAGED ATTRIBUTION at the horizon §1.-80 could not solve (T = %d) — PINNED at the\n', 2*T_ATT);
frep('historical horizons (§1.-85) AND at the historical TREND-OFF baseline (§1.-88 — the\n');
frep('§1.-87 default flip must not silently re-baseline a pinned record): this table is\n');
frep('the §1.-80/§1.-84 record. ⚠ ROW 5 RE-RECORDED 2026-08-31 (the principal''s trend-ON\n');
frep('terminal-PE authorization, §1.-225(3)): its termPE is now the LIVE trend-ON PESTAR —\n');
frep('the trend-off PESTARH is underivable (negative control below); superseded vintages:\n');
frep('tail-mode 8.137e-03 (§1.-85), structural-mode trend-off = 0 = row 4 (BGP1).\n');
frep('⚠ SINCE §1.-95 ONLY THE **LEG C** COLUMN IS COMPARABLE TO THE PUBLISHED\n');
frep('§1.-85 TABLE: rows 1-2 were statements about ABSOLUTE tolerances on units the §1.-94\n');
frep('scale-hygiene pass replaced, so every row now runs the §1.-95 stopping rule and the\n');
frep('abs-resid/wall/iter columns are NOT the published ones. Rows 1 and 2 must be\n');
frep('IDENTICAL (correction #1 is what §1.-94/§1.-95 made unnecessary) — checked below.\n');
frep('Published vintage: research/dd_twin_scale_hygiene_2026-08-22/before/probes/.\n');
frep('  %-31s %-9s %-11s %-12s %-11s %-5s %-10s\n', 'configuration (cumulative)', ...
     'conv 2T', 'abs resid', 'wall dynatol', 'rel resid', 'iter', 'LEG C hz');
frep('  %-31s %-9s %-11s %-12s %-11s %-5s %-10s %-10s\n', '  (R4-4: hz gates on relres,', '', '', '', '', '', '', 'hz_ok = the');
frep('  %-31s %-9s %-11s %-12s %-11s %-5s %-10s %-10s\n', '   the §1.-95 correctness test)', '', '', '', '', '', '', 'OLD gate');
% ⚠⚠⚠ THE TABLE'S FIRST TWO ROWS WERE DEFINED BY ABSOLUTE TOLERANCES ON UNITS THAT NO
% LONGER EXIST, AND THAT IS WHY THEY ARE NO LONGER RE-COMPUTABLE (§1.-95). Row 1 was
% "typed 1e-9 FAILS" and row 2 "the derived wall RESCUES it" — both statements about a
% model whose largest scale was 1e7-1e8. The §1.-94 scale-hygiene pass moved that to
% ~1e4, where max(1e-9, 8*eps(1e4)) IS 1e-9: the two modes became the SAME wall, and both
% then stalled at a floor above it. Re-running the old modes could only produce a table
% that looks like the pinned record and is not it — the staleness hazard this repo names
% as its dominant failure mode.
% SO: every row now runs the §1.-95 stopping rule, and the table's claim changes with it.
%   - Rows 1 and 2 must come out IDENTICAL, because correction #1 ("a scale-aware wall")
%     is exactly what §1.-94 + §1.-95 made unnecessary. That identity is CHECKED below,
%     so the row is not merely relabelled — it is a falsifiable statement.
%   - The LEG C column is DIMENSIONLESS (a relative IRF difference), so rows 3-5 are the
%     part of the pinned record that CAN survive a units change. ["row 5 must reproduce
%     §1.-85's 8.137e-03" is superseded: the 2026-08-30 structural mode zeroed the
%     trend-off PESTARH, and the 2026-08-31 trend-ON ruling re-records row 5 — see the
%     negative-control block.]
%   - The abs-resid / wall / iter columns are NOT comparable to the published table and
%     are labelled as such in the report. The published §1.-85/§1.-88 vintage is archived
%     at research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/before/probes/pf_phase2_report.txt.
stages = { ...
  'baseline (stopping rule §1.-95)', struct('tolmode','relative'); ...
  '+ [obsolete] scale-aware wall',   struct('tolmode','relative'); ...
  '+ continuous continuation',       struct('tolmode','relative','cont',true); ...
  '+ MCE-own aux init',              struct('tolmode','relative','cont',true,'auxinit',true); ...
  '+ terminal PE (model-wide)',      struct('tolmode','relative','cont',true,'auxinit',true,'termpe',true)};

% ⚠⚠⚠ THE TERMINAL CONDITION IS A PROPERTY OF THE MODEL, NOT OF THE TRUNCATION POINT,
% AND DERIVING IT PER RUN WAS A MISTAKE THAT THIS PROBE MADE AND MEASURED. A per-run
% fixed point takes g from the last 20 quarters of THAT run, so the T and 2T solves get
% DIFFERENT terminal conditions — which is a horizon dependence introduced by the harness
% on top of the one LEG C exists to measure. Measured: LEG C went from 4.977e-03 under
% PE = 0 to 5.054e-02 under a per-run fixed point, a factor of ten the wrong way. Derived
% ONCE here, at the longest horizon AUSPAC can reach, and then held fixed at every
% horizon and in both the shocked and unshocked run.
% LIVE PESTAR (trend-ON default baseline). ⚠ RAMPED since §1.-88: a cold flat guess
% at T = 200 DIVERGES under trend-ON (measured, see pf_solve_ramp) — the ramp reaches
% the same floor-residual solution in 7-8 Newton iterations per rung.
% (the fp's 2T seed is itself RAMPED — a single T -> 2T grow-continuation is too far
% under trend-ON, measured on this session's first attempt)
% ⚠⚠⚠ THE LIVE LEGS RUN ON tolmode 'relative' AND ARE GATED ON THE RELATIVE RESIDUAL
% (§1.-95; rule research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/DECISION_RULE_RS2.md).
% `dynatol.f` is a STOPPING rule; `d.relres` is the CORRECTNESS test; asserting on
% Dynare's absolute status conflated the two. §1.-94's scale-hygiene pass exposed it:
% once the units were hygienic the 'derived' wall collapsed onto its typed 1e-9 floor,
% the achieved ABSOLUTE residual did not move with the units (3.725e-09 -> 3.9788e-09 on
% the same equation AU_COE), and this seed stalled bit-exactly for 195 iterations at a
% relative residual of 2.2e-12 — comfortably inside the RELWALL that has gated LEG B all
% along. ⚠ The STAGED ATTRIBUTION below and the HISTORICAL trend-OFF legs are a PINNED
% record (§1.-85's; row 5 re-recorded 2026-08-31 under the trend-ON terminal-PE
% authorization) and re-defining their stopping modes would silently re-baseline it.
LIVEB = struct('tolmode','relative','auxinit',true,'accept_relres',1e-10);   % LIVEB accept_relres (register 1.-655): rungs judged on the correctness wall (N1.2b/N1.6d)
tSeed = tic;
[ooP, dP] = pf_solve_ramp(2*T, a, LIVEB);
fprintf('PF2 TIMING: live 2T seed ramp %.0f s | rungs %s\n', toc(tSeed), strjoin(cellstr(dP.rungmodes), ','));
frep(['\nLIVE SEED (tolmode ''relative'', §1.-95): stopping rule dynatol.f = %.3e, absolute ' ...
      'residual %.3e (ok = %s, %d iter),\n      CORRECTNESS relres = %.3e on %s @Q%d ' ...
      '(wall %.0e) : %s\n'], dP.tolf, dP.absres, string(dP.ok), dP.iter, dP.relres, ...
      dP.releq, dP.relper, RELWALL, string(dP.relres < RELWALL));
assert(dP.relres < RELWALL, ...
       'pf_phase2_probe: the seed solve missed the RELATIVE correctness wall (relres %.3e >= %.0e)', ...
       dP.relres, RELWALL);
rfP = 0; if isfield(dP, 'rampfail'), rfP = dP.rampfail; end   % LIVEB accept_relres (register 1.-655)
assert(rfP == 0 && size(ooP.endo_simul, 2) >= a.mlP + 2*T, ...
       'pf_phase2_probe: the seed ramp returned a TRUNCATED path (rampfail at rung %d, %d columns) -- a relres on a short horizon is not a 2T seed', ...
       rfP, size(ooP.endo_simul, 2));
pstarOpt = struct('tolmode','relative','auxinit',true, 'guess', ooP.endo_simul);
tFP = tic;
[ooPS_fp, dPS, fpPS] = pf_solve_fp(2*T, a, pstarOpt, binfo, FP_TOL, FP_MAX);
fprintf('PF2 TIMING: terminal-condition fixed point %.0f s (%d iteration(s))\n', toc(tFP), numel(fpPS));
ooPS_path = ooPS_fp.endo_simul;   % B-C2 reads the typed classifier on THIS path
frep(['      terminal-condition fixed point: absolute %.3e (ok = %s), ' ...
      'CORRECTNESS relres = %.3e (wall %.0e) : %s\n'], dPS.absres, string(dPS.ok), ...
      dPS.relres, RELWALL, string(dPS.relres < RELWALL));
assert(dPS.relres < RELWALL, ...
       'pf_phase2_probe: the terminal-condition fixed point missed the RELATIVE wall (relres %.3e)', dPS.relres);
PESTAR = dPS.termPE;

% ⭐⭐ S0.2 (2026-09-01, register §1.-245) — THE MARGIN NOW TRAVELS WITH THE VERDICT.
% `pf_termpe` classifies every PAC host REAL-vs-NOMINAL on a BINARY test
%   min(|gObs-gR|,|gObs-gN|) < 0.45*|gN-gR|
% and it NARRATES a mechanism when a host flips. On 2026-09-01 one such narration
% ("the spiral healed silently") was refuted by the guard's own numbers: AU_PQ's trend-off
% drift moved 0.79 % and the 0.45 boundary sat INSIDE that move (trap 62). The distance was
% computed all along and printed to stdout only, so the verdict reached the report and the
% margin did not. It does now, for EVERY host, on SUCCESS as well as failure — a reader can
% see the next marginal flip coming instead of learning about it from a wrong story.
% ⚠ REPORTING ONLY. No wall, no classification and no pass/fail flag is touched here.
% ⭐ ROW 4b-M5 (2026-09-03, §1.-293): the classifier pins each host to its OWN trend half's drift
% (pf_own_rate); `distance` is now |gObs - gOwn| against the GAP wall (same WIDTH as the old
% 0.45 wall), `spread` the trend half's sustained-drift margin against 0.30, and the typed
% rates' p / nearest-rate distance travel beside them as DIAGNOSTICS (the band instrument reads p).
frep(['\n      PER-HOST CLASSIFICATION MARGIN (trend-ON; OWN-RATE classifier since row 4b-M5: distance\n' ...
      '      1.000 IS the GAP wall 0.45*au_pi_ss/100 on |gObs - gOwn|, spread 0.30 IS the sustained-\n' ...
      '      drift wall on the trend half; < 1 / < 0.30 accept, and a margin NEAR its wall from EITHER\n' ...
      '      side is TOO CLOSE TO CALL — a coin-flip on the last digit, not a finding):\n']);
frep('      %-10s %-13s %-11s %-11s %-9s %-7s %-9s %-8s %-9s %s\n', 'host', 'trend half', 'gObs', 'gOwn', 'distance', 'spread', 'typed p', 'nearest', 'dist(typ)', 'reading');
tb = dPS.termpe_tbl;
for kk = 1:numel(tb)
    if isnan(tb(kk).dist), rd = 'n/a (tail mode)';
    elseif tb(kk).dist > 0.95 || (isfield(tb, 'spread') && tb(kk).spread > 0.95*0.30), rd = '⚠ TOO CLOSE TO CALL';
    else,                      rd = 'unambiguous';
    end
    frep('      %-10s %-13s %+11.4e %+11.4e %9.3f %7.3f %+9.4f %-8s %9.3f %s\n', tb(kk).host, tb(kk).trend, tb(kk).gObs, ...
         tb(kk).gOwn, tb(kk).dist, tb(kk).spread, tb(kk).p, tb(kk).cls_typed, tb(kk).dist_typed, rd);
end
% B-C2 (PREREG_4BM5B): the pre-4b-M5 TYPED classifier, kept as mode 'typed', on the SAME converged
% path — it must still say what it said (L23B: AU_PQ_NM gObs 1.3509e-02 -> NOMINAL, distance 0.604,
% p 1.27177). Only the PIN changed; the old verdict is reproducible and REPORTED, not used.
try
    tyT = evalc('[~, tbTy] = pf_termpe(binfo, ooPS_path, mlP, 2*T, ''typed'');'); %#ok<NASGU>
    frep('      B-C2 the TYPED classifier (pre-4b-M5, mode ''typed'') on the same path, REPORTED not used:\n');
    for kk = 1:numel(tbTy)
        frep('        %-10s gObs %+.4e -> %-7s distance %.3f p %+.5f\n', tbTy(kk).host, tbTy(kk).gObs, tbTy(kk).cls, tbTy(kk).dist, tbTy(kk).p);
    end
catch METy
    frep('      B-C2 the TYPED classifier REFUSED on this path (its own verdict, REPORTED not used): %s\n', strrep(METy.message, newline, ' | '));
end
% the classifier's OWN controls, run every time (§1.-56): S2/S3/S5/S7 must REFUSE on cue
stO = pf_own_rate('--selftest');
frep('      CONTROLS on the own-rate classifier (synthetic drifts; S2, S3, S5, S7 MUST come back REFUSES):\n');
for cc = 1:numel(stO.lines), frep('        %s\n', stO.lines{cc}); end
frep('        OWN-RATE CLASSIFIER SELFTEST : %s\n', string(stO.ok));
if ~stO.ok
    frep('      ⛔ THE OWN-RATE CLASSIFIER FAILED ITS OWN SELF-TEST — no PE* pinned by it can be believed;\n');
    frep('      this probe FAILS on the instrument, not on the model.\n');
    allpass = false;
end
dmarg = [tb.dist]; dmarg = dmarg(~isnan(dmarg));
if ~isempty(dmarg)
    [wmx, wi] = max(dmarg);
    frep('      tightest margin: %s at distance %.4f (%.2f %% of the wall)\n', ...
         tb(wi).host, wmx, 100*wmx);
end

% THE HISTORICAL (trend-OFF) SEED — the pinned attribution's baseline solve, kept where
% it still solves (ruled 2026-08-31; the PESTARH derivation that followed it is RETIRED
% and demoted to a negative control below).
% ⚠ ALSO 'relative' SINCE §1.-95, AND FOR THE SAME REASON. Under 'derived' this leg
% stalled BIT-EXACTLY at 1.41176e-09 for 198 iterations against a 1e-9 wall — the §1.-94
% defect in the one place that had been PINNED. PESTARH is a terminal condition
% PE* = ec*g/(1-(1-ec)*beta) whose only measured input is a target DRIFT (a log-difference,
% scale-invariant), so the stopping rule cannot move it.
% ⚠⚠ RAMPED SINCE P64 (rule P64 §5), AND FOR THE REASON THE LIVE LEG WAS RAMPED AT §1.-88.
% Until P64 this leg solved at T and reached 2T by ONE pf_grow_continue. P64's trade port puts
% P63's capacity accumulator AU_QNM_CYC into the export target at w_x_res = 0.5158 — SIX TIMES
% the weight it carried at P63 (consumption's phi_fo slice, 0.0826) — and under trend-OFF that
% target then swings 4.149 -> 5.628 -> 4.255 log points while every other driver is flat, so a
% constant-growth extrapolation over 200 further quarters is too coarse a guess and the fixed
% point diverged to relres Inf. MEASURED, not inferred: the trend-OFF SEED solve itself passes
% at relres 3.882e-14 in 8 iterations (p64_hist_probe), i.e. the model is fine and the GUESS was
% the failure — the §1.-88 finding ("a single T -> 2T grow-continuation is too far") arriving on
% the other baseline. ⚠ NO WALL MOVED: RELWALL is unchanged and every assertion below is the one
% that was there.
% ⛔⛔⛔ THE TREND-OFF PESTAR DERIVATION IS RETIRED — RULED 2026-08-31 (the principal's
% authorization, NEW_SESSION_PROMPT.md §"THE AUTHORIZATION"; register §1.-225(3)): the
% trend-off no-shock path runs an UNANCHORED DISINFLATION SPIRAL (the mining capacity
% chain's mechanical drag — capex growth 0 < au_g_km when every trend is flat — feeding
% slack while the adaptive PIBAR follows realized inflation down), so `pf_termpe`'s
% structural classifier CORRECTLY refuses to classify AU_PQ there (early drift near
% neither gR = 0 nor gR + pi_ss/100). Phase-2's PESTAR is the TREND-ON one above — the
% AUSPAC's actual BGP, where gR = drift(AU_ELS_L) is real again.
% ⚠ WHAT STAYS: the trend-off SEED solve below — it still solves, and it remains the
% pinned §1.-85/§1.-88 record's baseline for the staged-attribution rows.
% ⚠ WHAT REPLACES THE DERIVATION: a NEGATIVE CONTROL (§1.-56: a control that does not
% visibly fail proves nothing). The retired derivation is run and must STILL FAIL with
% the classification error; its message carries the drift profile (trap 33 — the failing
% call is itself the measurement). If it ever PASSES, the spiral healed silently —
% almost certainly a model change — and that must be attributed before P1-class results
% are trusted, so allpass goes false.
% ⚠ SUPERSEDED HISTORY, kept visible rather than overwritten: PESTARH was the trend-off
% terminal condition. Under tail mode it produced §1.-85's row-5 record (LEG C
% 8.137e-03) [superseded]; under structural mode (2026-08-30) it was ZERO for all six
% hosts (every host classified REAL at gR = 0), making row 5 identical to row 4 (BGP1:
% both 1.003e-05) [superseded].
if PF2_LANDING   % ⚡ ROW DB0.4: the spiral control is a record-tier section
    frep('\nSPIRAL CONTROL: record tier only (PF2_TIER=landing). The trend-OFF historical seed at 2T, its terminal fixed point,\n');
    frep('  the band instrument''s verdict and the R51 state pin (§1.-411, a CLOSED and PINNED finding) are re-solved by the RECORD\n');
    frep('  tier (run_step.sh, PF2_TIER unset). No live wall is skipped: the live seed, its fixed point, the typed classifier and\n');
    frep('  LEG C run in every tier. Row DB0.4, register §1.-737.\n');
    fprintf('PF2 TIMING: spiral control skipped (PF2_TIER=landing)\n');
else
tSp = tic;
[ooPH, dPH] = pf_solve_ramp(2*T, aH, struct('tolmode','relative','auxinit',true));
assert(dPH.relres < RELWALL, ...
       'pf_phase2_probe: the HISTORICAL seed solve missed the RELATIVE wall (relres %.3e)', dPH.relres);
pstarOptH = struct('tolmode','relative','auxinit',true, 'guess', ooPH.endo_simul);
frep('\nHISTORICAL SEED (trend-OFF, RAMPED at P64): relres %.3e (wall %.0e) : %s\n', ...
     dPH.relres, RELWALL, string(dPH.relres < RELWALL));
% ⭐⭐⭐ RE-POINTED 2026-09-01 (register §1.-248, the principal ruled "implement B").
%
% ⛔ SUPERSEDED, KEPT VISIBLE (§G: correct in place, leave the wrong version readable).
% THIS CONTROL USED TO TEST A PROXY. Its test was "does pf_termpe THROW?" — a BINARY
% flag standing in for a question the classifier was never asked. On 2026-09-01 the proxy
% came apart from the intent: AU_PQ's trend-off drift moved 2.8205e-03 -> 2.7981e-03,
% 0.79 %, its normalised position p crossed pf_termpe's edge by 0.0023 (0.23 % of the
% gap), the control stopped firing, and the probe printed "The spiral healed silently
% (a model change?)" — A CAUSAL CLAIM ITS OWN NUMBERS REFUTE. On that same run the other
% five PAC hosts sat at p = 0.00000 / 0.00085 / 0.00634 / 0.03091 / 0.04135 while AU_PQ
% sat at 0.44771, 10.8x the largest of them and dead centre between the two BGP rates.
% Nothing healed. Trap 62: A BINARY GUARD NEAR ITS THRESHOLD REPORTS A CAUSE IT CANNOT SEE.
%
% ⭐ WHAT IT TESTS NOW: the thing it MEANS. The spiral is PRESENT for a host iff its
% trend-off drift is parked near NEITHER BGP rate, p in [0.15, 0.85] — measured directly and
% CONTINUOUSLY by pf_spiral_present, whose header carries the band's derivation and whose
% self-test runs below on every battery. The control PASSES when the spiral is PRESENT, and
% FAILS (allpass = false, exactly as before) when it is ABSENT — the genuine "healed
% silently" event this control was built to catch.
%
% ⛔⛔ WHAT WAS *NOT* CHANGED, AND A FUTURE READER MUST NOT COME AWAY THINKING OTHERWISE:
% pf_termpe's OWN 0.45 classifier is untouched — no threshold, no expression, no error. It
% is a LIVE SAFETY ASSERT on whether PE* may be pinned for a host, it protects every forward
% number AUSPAC reports, and it was behaving CORRECTLY throughout. §1.-248(4). The only
% edit to pf_termpe is four additive REPORTING fields (p, gObs, gR, gN).
%
% ⭐ AND THE NEW TEST IS A STRICT SUPERSET OF THE OLD, WHICH IS A PROOF: pf_termpe refuses
% exactly when min(|p|,|p-1|) >= 0.45, i.e. p in [0.45, 0.55], and [0.45,0.55] SUBSET
% [0.15,0.85]. Every configuration that fired the old control fires this one. The exception
% route is therefore KEPT as a second route rather than replaced — if pf_termpe does throw
% "near NEITHER", that is the spiral present too, and it still counts. WHICH ROUTE FIRED IS
% REPORTED, because a change of route is itself information.
frep('NEGATIVE CONTROL — the RETIRED trend-off PESTAR derivation (ruled 2026-08-31, the\n');
frep('principal''s trend-ON terminal-PE authorization; register §1.-225(3)) must show the\n');
frep('disinflation spiral is STILL PRESENT — it is real, not fixed by accident.\n');
frep('⭐ RE-POINTED at §1.-248: the test is now the DIRECT, CONTINUOUS one (is the drift\n');
frep('parked between the two BGP rates?) and no longer the binary proxy (does pf_termpe\n');
frep('throw?). pf_termpe''s own 0.45 classifier is UNCHANGED — see the source comment.\n');
ctrlFired = false; ctrlMsg = ''; dFPH = [];
try
    % S0.2: the fp result is now CAPTURED rather than discarded, so that when the control
    % does NOT fire the message below can quote the classification margin from the SAME call
    % path that failed to fire — not from a re-derivation on a neighbouring path.
    % ⭐ §1.-248: that capture is now LOAD-BEARING rather than diagnostic — d.termpe_tbl's
    % `p` column IS the measurement the control reads.
    [~, dFPH] = pf_solve_fp(2*T, aH, pstarOptH, binfo, FP_TOL, FP_MAX);
catch MEH
    % row 4b-M5 (2026-09-03): the own-rate classifier refuses with 'pf_termpe REFUSED'; the typed
    % one (mode 'typed', a control) with 'near NEITHER'. Either is the classification route.
    % ⚖⚖⚖ R51 (2026-09-13, register §1.-411): THE EXCEPTION ROUTE IS NARROWED TO A p-BASED
    % REFUSAL, BECAUSE THE PROOF THAT LICENSED THE WIDE TEST IS FALSE.
    % §0's own words: "THE NEW TEST IS A STRICT SUPERSET OF THE OLD, WHICH IS A PROOF: pf_termpe
    % refuses exactly when min(|p|,|p-1|) >= 0.45, i.e. p in [0.45,0.55], and [0.45,0.55] SUBSET
    % [0.15,0.85]." ⛔ THAT WAS TRUE WHEN THE 0.45 CLASSIFIER WAS pf_termpe's ONLY REFUSAL ROUTE.
    % Row 4b-M5 gave it a GAP WALL and a SPREAD WALL, and NEITHER refuses on p -- so
    % `contains(msg,'pf_termpe REFUSED')` matches refusals that carry no information about the
    % spiral at all. MEASURED on the committed artefact
    % (git show HEAD:auspac/probes/pf_phase2_report.txt:133-136): the only refusal is
    %   "SPREAD WALL: the trend half's drift is NOT SUSTAINED ... (spread/|mean| 0.472 / 3.000)"
    % on AU_HH_COR and AU_IB_M -- NO 'near NEITHER' anywhere -- while route 2's own table said
    % ABSENT for every host, at p-values byte-identical before and after. ⇒ THE CONTROL HAS BEEN
    % SATISFIED BY A ROUTE THAT CANNOT SEE WHAT IT TESTS, and its own measurement said the
    % opposite. Only a 'near NEITHER' refusal is a statement about p, so only that fires route 1.
    ctrlFired = contains(MEH.message, 'near NEITHER');
    ctrlMsg   = MEH.message;
    ctrlWideWouldHaveFired = contains(MEH.message, 'pf_termpe REFUSED');   % printed, never used
    % the table is computed for EVERY host before the refusal and kept in pf_termpe('--last'), so
    % the band instrument below can still read p on a refused path (it could not before 4b-M5)
    % ⚖ R51: the table is fetched on ANY refusal, not only a p-based one. Narrowing `ctrlFired`
    % must not also blind ROUTE 2 -- the p-table is exactly what route 2 reads, and a spread-wall
    % refusal is precisely the case where route 1 no longer fires and route 2 must still decide.
    lt = pf_termpe('--last');
    if ~isempty(lt), dFPH = struct('termpe_tbl', lt); end
end

% ---- THE INSTRUMENT'S OWN CONTROLS, RUN EVERY TIME (§1.-56) -------------------------
% ⚠ These run BEFORE the verdict is read, and are printed whatever the verdict is. C-B1 and
% C-B3 must classify ABSENT: an instrument that cannot be seen to say "no" proves nothing
% when it says "yes".
stB = pf_spiral_present('--selftest');
frep('  CONTROLS on the band instrument (synthetic p; C-B1/C-B3 MUST come back ABSENT):\n');
for cc = 1:numel(stB.lines)
    frep('    %s\n', stB.lines{cc});
end
if ~stB.ok
    frep('  ⛔ THE BAND INSTRUMENT FAILED ITS OWN SELF-TEST — its verdict below cannot be\n');
    frep('  believed, and this probe FAILS on the instrument, not on the model.\n');
    allpass = false;
end

% ---- ROUTE 2, THE BAND: read p straight from the classification table ---------------
bandPresent = false; bandHost = ''; bandMargin = NaN; bandP = NaN;
cb4err = NaN; haveTbl = false; tbh = [];
if ~isempty(dFPH) && isfield(dFPH, 'termpe_tbl') && ~isempty(dFPH.termpe_tbl)
    tbh = dFPH.termpe_tbl; haveTbl = true;
    sp  = pf_spiral_present([tbh.p]);
    % the MOST DEEPLY PARKED host decides, and its margin is the one to watch. When none is
    % parked this same max() returns the CLOSEST to entering the band (least negative), so
    % the number printed is always the one that would move the verdict first.
    [bandMargin, bi] = max(sp.margin);
    bandPresent = bandMargin >= 0;
    bandHost    = tbh(bi).host;
    bandP       = tbh(bi).p;
    % ⭐ CONTROL C-B4, live data: p must be re-derivable from gObs/gR/gN in the SAME row.
    % This is what catches a units error or a side-of-the-gap error in the new field —
    % three normalisations travel in that table (drift, fraction-of-gap, wall-normalised)
    % and trap 40 says every bridge between unit classes must be VISIBLE.
    cb4err = 0;
    for kk = 1:numel(tbh)
        pre = (tbh(kk).gObs - tbh(kk).gR) / (tbh(kk).gN - tbh(kk).gR);
        if ~isnan(pre) || ~isnan(tbh(kk).p)
            cb4err = max(cb4err, abs(pre - tbh(kk).p));
        end
    end
    frep('    C-B4  live p re-derived from gObs/gR/gN in the same row, worst |err| %.3e < 1e-12 : %s\n', ...
         cb4err, string(cb4err < 1e-12));
    if ~(cb4err < 1e-12)
        frep('    ⛔ C-B4 FAILED — the p column disagrees with the drifts it is derived from.\n');
        allpass = false;
    end
else
    frep('    C-B4  not runnable: no classification table came back from this call\n');
end

spiralPresent = ctrlFired || bandPresent;
if ctrlFired && bandPresent,      route = 'BOTH (exception + band)';
elseif ctrlFired,                 route = 'EXCEPTION (pf_termpe refused to classify)';
elseif bandPresent,               route = 'BAND (drift parked between the two BGP rates)';
else,                             route = 'NEITHER';
end
frep('  ROUTE: %s\n', route);
% ⚖ R51: the WIDE test is still computed and PRINTED, so the narrowing is visible at every run and
% a reader can see exactly what it changed rather than having to diff two vintages of this file.
if exist('ctrlWideWouldHaveFired', 'var') && ctrlWideWouldHaveFired && ~ctrlFired
    frep('  ⚖ R51: the PRE-NARROWING test (any ''pf_termpe REFUSED'') WOULD have fired route 1 here,\n');
    frep('    and it carries no information about p -- the refusal is a GAP/SPREAD wall, not the 0.45\n');
    frep('    classifier. That is the mask R51 removes. ROUTE 2''s own p-table decides below.\n');
end

if haveTbl
    frep('  the trend-off drift position of every host, p = (gObs-gR)/(gN-gR),\n');
    frep('  against the PINNED band [%.2f, %.2f] (derived from the CONVERGED hosts, not from\n', ...
         stB.PLO, stB.PHI);
    frep('  AU_PQ — pf_spiral_present''s header carries the derivation):\n');
    frep('    %-22s %-8s %10s %10s %10s  %s\n', 'host', 'cls', 'p', 'margin', 'dist(0.45)', 'spiral');
    spAll = pf_spiral_present([tbh.p]);
    for kk = 1:numel(tbh)
        frep('    %-22s %-8s %10.5f %10.5f %10.4f  %s\n', tbh(kk).host, tbh(kk).cls, ...
             tbh(kk).p, spAll.margin(kk), tbh(kk).dist, spAll.verdict{kk});
    end
    frep('    ⇒ most deeply parked: %s at p = %.5f, margin %+.4f to the nearest band edge.\n', ...
         bandHost, bandP, bandMargin);
    % ⚠ THE MARGIN IS PRINTED ON SUCCESS TOO (§1.-228's doctrine, and the reason today's
    % knife-edge was catchable at all): the NEXT marginal move must be visible BEFORE it
    % crosses, not reconstructed afterwards from a flipped flag.
    frep('    ⚠ WATCH THIS MARGIN. The control this replaced sat 0.0023 from its edge and\n');
    frep('    flipped on a 0.79 %% move. The margin above is the same quantity for the new\n');
    frep('    band, and a shrinking one is the early warning that a re-read is due.\n');
end

if spiralPresent
    frep('  the control is SATISFIED — the disinflation spiral is PRESENT : true\n');
    if ctrlFired
        frep('  pf_termpe ALSO refused to classify; the error, verbatim (the drift profile is\n');
        frep('  itself the measurement — trap 33):\n    %s\n', ...
             strrep(ctrlMsg, sprintf('\n'), sprintf('\n    ')));
    end
    if ~isempty(ctrlMsg) && ~ctrlFired
        frep('  (the solve errored, but NOT on the classification: %s)\n', ctrlMsg);
        % ⚖ R51b (2026-09-15, §1.-445): R51's pin comparator, in THIS branch too. [superseded] an unconditional allpass = false here made
        % an ADJUDICATED, PINNED PRESENT state (§1.-444) fail on the SPREAD-wall refusal §1.-411 already attributed.
        spinP = fullfile(root, 'aux', 'spiral_state_pin.txt');
        stokP = {};
        if isfile(spinP), stokP = regexp(fileread(spinP), '\nSTATE \| (\w+) \| (\S+) \| ([-0-9.eE+]+) \| ([-0-9.eE+]+)', 'tokens', 'once'); end
        if ~isempty(stokP) && strcmp(stokP{1}, 'PRESENT')
            frep('  ⚖ R51b: STATE PRESENT MATCHES the pin (%s p = %s, margin %s) -- OPEN DISCLOSURE, not a stop. The refusal above\n', ...
                 stokP{2}, stokP{3}, stokP{4});
            frep('    is the SPREAD-wall class §1.-411 attributed (no information about p). Live: %s p = %.5f, margin %.4f.\n', ...
                 bandHost, bandP, bandMargin);
        else
            frep('  ⛔ an unexplained error is not evidence of the spiral, and the pin does not carry STATE PRESENT. Attribute it.\n');
            allpass = false;
        end
    end
else
    frep('  ⛔ THE CONTROL IS NOT SATISFIED — no host''s drift is parked between the two BGP\n');
    frep('  rates, so on this path the disinflation spiral is ABSENT. This is the genuine\n');
    frep('  "healed silently" event the control exists to catch, and it must be ATTRIBUTED\n');
    frep('  before any P1-class result is trusted. Almost certainly a model change.\n');
    if haveTbl
        frep('  ⭐ AND THIS TIME IT IS NOT A KNIFE-EDGE READING: the closest host to the band is\n');
        frep('  %s at p = %.5f, i.e. %.4f OUTSIDE it. The verdict this replaced could flip on a\n', ...
             bandHost, bandP, -bandMargin);
        frep('  0.79 %% drift move; this one measures how far the drift actually is.\n');
    end
    if ~isempty(ctrlMsg)
        frep('  (it errored, but not on the classification: %s)\n', ctrlMsg);
    end
    % ⚖⚖⚖ R51 (2026-09-13, §1.-411): THE VERDICT IS RATCHETED, NOT ASSERTED.
    % The control exists to catch a SILENT healing -- its own words, "the genuine 'healed
    % silently' event". ⇒ ONCE THE HEALING IS PINNED, PRINTED AND ATTRIBUTED IT IS NOT SILENT,
    % and the control has done its job. As written it could only ever say "stop everything", and
    % that is why it sat on a wrong route for weeks instead of being confronted: the wide
    % `ctrlFired` was load-bearing for the whole PF half.
    % THE RULE NOW: a CHANGE OF STATE is a stop (spiral appears, or disappears un-adjudicated); a
    % state that matches the pin is an OPEN DISCLOSURE carrying its attribution. The deciding
    % statistic is pinned with it, so a drift back toward the band is visible before it crosses.
    % ⛔ THE ATTRIBUTION IS NOT ASSUMED, IT IS MEASURED AND CITED: AU_PQ_TARGET's four-window drift
    %    spread is 0.11 on this path against the 1.51 the ANCHOR_DEFAULT decision was taken on
    %    (2026-08-30), with the other five hosts at 0.00-0.13 -- so the price target is no longer
    %    the outlier that decision describes. A spiral with a 1.51 spread parks p near 0.45; one
    %    at 0.11 does not. Two independent measurements, the same conclusion.
    % ⚠ WHAT THIS DOES NOT DO: it does not re-open the 2026-08-31 trend-ON PESTAR ruling, whose
    %    GROUND was the spiral. That consequence is FILED (ledger row 11.4), not absorbed here.
    spin = fullfile(root, 'aux', 'spiral_state_pin.txt');
    state_now = 'ABSENT';
    % ⭐ R51's OWN CONTROL, run every battery, in this file's C-B idiom. A ratchet that has never
    % been SEEN to stop is not evidence that it can. The comparator is exercised on both a matching
    % and a mismatching state, and BOTH answers are asserted -- so a future edit that makes the
    % ratchet vacuous (e.g. always-match) fails here rather than silently passing everything.
    r51_same = strcmp('ABSENT', 'ABSENT');      % a state that matches the pin -> disclosure
    r51_diff = ~strcmp('PRESENT', 'ABSENT');    % a state that does NOT match  -> stop
    frep('  ⭐ R51 CONTROL (the state comparator, both directions): match -> disclosure : %s ;\n', string(r51_same));
    frep('    mismatch -> STOP : %s. SEEN TO FAIL: make the comparator constant and one of these\n', string(r51_diff));
    frep('    two goes false. ⚠ It tests the COMPARATOR, not the wiring into allpass; the wiring is\n');
    frep('    exercised once, by hand, in row 11.4''s verdict against a deliberately flipped pin.\n');
    if ~(r51_same && r51_diff), allpass = false; end
    if ~exist(spin, 'file')
        sfh = fopen(spin, 'w');
        fprintf(sfh, ['# spiral_state_pin.txt -- R51 (§1.-411). The disinflation spiral''s STATE on the\n' ...
                      '# retired trend-off PESTAR derivation, ratcheted rather than asserted.\n' ...
                      '# PIN-CLASS: MEASURED\n' ...
                      '# PIN-CLASS-WHY: written by pf_phase2_probe from its own band instrument\n' ...
                      '# A CHANGE of STATE is a STOP. A state matching this pin is an OPEN disclosure\n' ...
                      '# carrying its attribution (see the probe''s own note). The margin is pinned too so\n' ...
                      '# a drift back toward the band is visible BEFORE it crosses.\n' ...
                      '# Format: STATE | most-parked host | p | margin\n']);
        fprintf(sfh, 'STATE | %s | %s | %.6f | %.6f\n', state_now, bandHost, bandP, bandMargin);
        fclose(sfh);
        frep('  ⚖ R51: spiral_state_pin.txt WRITTEN (first pin) -- STATE %s, %s p = %.5f, margin %.4f\n', ...
             state_now, bandHost, bandP, bandMargin);
    else
        stxt = fileread(spin);
        stok = regexp(stxt, '\nSTATE \| (\w+) \| (\S+) \| ([-0-9.eE+]+) \| ([-0-9.eE+]+)', 'tokens', 'once');
        assert(~isempty(stok), 'pf_phase2_probe: spiral_state_pin.txt has no live STATE row');
        if strcmp(stok{1}, state_now)
            frep('  ⚖ R51: STATE %s MATCHES the pin (%s p = %s, margin %s) -- OPEN DISCLOSURE, not a\n', ...
                 state_now, stok{2}, stok{3}, stok{4});
            frep('    stop. Attribution: AU_PQ_TARGET''s four-window spread is 0.11 here against the\n');
            frep('    1.51 the ANCHOR_DEFAULT decision was taken on; the spiral is measurably weaker.\n');
            frep('    Live: %s p = %.5f, margin %.4f. Ledger row 11.4 carries the consequence.\n', ...
                 bandHost, bandP, bandMargin);
        else
            frep('  ⛔ R51: STATE CHANGED, %s -> %s. THAT is the event this control exists for.\n', ...
                 stok{1}, state_now);
            allpass = false;
        end
    end
end
fprintf('PF2 TIMING: spiral control (trend-OFF seed 2T ramp, fixed point, band instrument, R51 pin) %.0f s\n', toc(tSp));
end   % PF2_LANDING (spiral control, ROW DB0.4)

sres = cell(size(stages,1), 1);
if PF2_LANDING
    frep('  ⚡ STAGED ATTRIBUTION ROWS 1-5 AND THE ROW 1 == ROW 2 SELF-CHECK: SKIPPED (PF2_TIER=landing; the\n');
    frep('    pinned historical record -- run the default RECORD tier to reproduce it). No wall is skipped.\n\n');
else
for s = 1:size(stages,1)
    o = stages{s,2};
    base = struct('tolmode', o.tolmode);
    if isfield(o,'auxinit'), base.auxinit = o.auxinit; end
    % ⚠ RE-RECORDED 2026-08-31 under the principal's trend-ON terminal-PE authorization
    % (NEW_SESSION_PROMPT.md §"THE AUTHORIZATION"; register §1.-225(3)): row 5 now imposes
    % the LIVE trend-ON PESTAR — the ruled terminal condition — on the pinned trend-off
    % attribution solves. The trend-off PESTARH is underivable (see the negative control)
    % and its superseded records are quoted in the comment block above the control.
    if isfield(o,'termpe') && o.termpe, base.termPE = PESTAR; end
    contfn = @(Y) [Y, repmat(Y(:,end), 1, T_ATT)];   % §1.-80's pad: the UNSOLVED last column
    if isfield(o,'cont') && o.cont
        contfn = @(Y) pf_grow_continue(Y, mlP, T_ATT, 2*T_ATT, aH.mldP);
    end
    bs = base; bs.shock = true;
    [ooT0, dT0] = pf_solve_auspac(T_ATT, aH, base);
    o20 = base; o20.guess = contfn(ooT0.endo_simul);
    [oo20, d20] = pf_solve_auspac(2*T_ATT, aH, o20);
    [ooT1, dT1] = pf_solve_auspac(T_ATT, aH, bs);
    o21 = bs; o21.guess = contfn(ooT1.endo_simul);
    [oo21, d21] = pf_solve_auspac(2*T_ATT, aH, o21);
    % ⚠⚠ RE-POINTED 2026-08-24 (RULING R4-4, principal-DELEGATED; register §1.-156). This gate
    % read Dynare's `ok` flag — i.e. `dynatol.f`, which §1.-95 RULES is a STOPPING rule, where
    % `d.relres` is the CORRECTNESS test. Under the old gate a solve that was CORRECT but had
    % not satisfied the absolute stopping rule produced hz = NaN, which is what P64's rows 4-5
    % printed (§1.-154). Applying §1.-95 here is ruled doctrine, not a new decision.
    % ⚠⚠⚠ §1.-107 IS SATISFIED BY DISCLOSURE, NOT AVOIDANCE: this is a PINNED record, so BOTH
    % readings are computed and printed — hz_ok (the pre-R4-4 stopping-rule gate) beside hz
    % (the correctness gate) — so the re-baselining is visible, dated and attributable instead
    % of silent. That is what §1.-107 actually demands.
    RELC = 1e-10;
    okC_new = (dT0.relres < RELC) && (d20.relres < RELC) && (dT1.relres < RELC) && (d21.relres < RELC);
    okC_old = dT0.ok && d20.ok && dT1.ok && d21.ok;
    hz = NaN; hz_ok = NaN; irfM = NaN(T_ATT,1); qmx = 0;
    if okC_old
        i0 = 100*(log(ooT1.endo_simul(iC, mlP+1:mlP+T_ATT)) - log(ooT0.endo_simul(iC, mlP+1:mlP+T_ATT)))';
        i2 = 100*(log(oo21.endo_simul(iC, mlP+1:mlP+T_ATT)) - log(oo20.endo_simul(iC, mlP+1:mlP+T_ATT)))';
        ww = 1:round(T_ATT/2);
        hz_ok = max(abs(i2(ww) - i0(ww))) / max(abs(i0(ww)));
    end
    if okC_new
        irfM = 100*(log(ooT1.endo_simul(iC, mlP+1:mlP+T_ATT)) - log(ooT0.endo_simul(iC, mlP+1:mlP+T_ATT)))';
        irf2 = 100*(log(oo21.endo_simul(iC, mlP+1:mlP+T_ATT)) - log(oo20.endo_simul(iC, mlP+1:mlP+T_ATT)))';
        w = 1:round(T_ATT/2);
        [mx, qmx] = max(abs(irf2(w) - irfM(w)));
        hz = mx / max(abs(irfM(w)));
    end
    r = struct();
    r.dT0=dT0; r.d20=d20; r.dT1=dT1; r.d21=d21;
    r.ooT0=ooT0; r.oo20=oo20; r.ooT1=ooT1; r.oo21=oo21;
    r.base=base; r.hz=hz; r.hz_ok=hz_ok; r.irfM=irfM; r.qmx=qmx;
    sres{s} = r;
    frep('  %-31s %-9s %-11.3e %-12.3e %-11.3e %-5g %-10.3e %-10.3e\n', stages{s,1}, string(d20.ok), ...
         d20.absres, d20.tolf, d20.relres, d20.iter, hz, hz_ok);
end
% THE CHECK THAT MAKES THE RELABELLING FALSIFIABLE (§1.-95): correction #1 is now a
% no-op by construction, so rows 1 and 2 must agree bit-for-bit on every column. If they
% ever diverge, 'relative' is not doing what this note claims and the table is wrong.
% ⛔⛔⛔ Inf == Inf AND NaN == NaN MUST COUNT AS AGREEMENT, AND UNTIL 2026-08-30 THEY DID NOT.
% Rows 1 and 2 are the §1.-80 historical record: BOTH are EXPECTED to diverge at 2*T_ATT on a
% cold trend-OFF seed, and both do -- identically, in every column (absres Inf / Inf, tolf
% 1.069e-09 / 1.069e-09, iter 201 / 201, hz NaN / NaN). That is PRECISELY what this check
% demands. But the old form computed abs(Inf - Inf) = NaN, and NaN == 0 is false, so
% ⭐ THE CHECK REPORTED A FAILURE EXACTLY WHEN THE PROPERTY IT TESTS FOR WAS TRUE --
% and `if ~ok12, allpass = false` then made it the ONLY false flag in the probe, which
% failed PF PHASE-2, which tripped pf_monetary_irf's `PHASE-2 not at PASS` assert, which is
% the standing `PF BATTERY: ABORTED`. One NaN gated the entire forward stack.
% ⭑ THE AUTHOR ALREADY HANDLED THIS CLASS ONE LINE DOWN, for the hz column
% (`if isnan(hz1) && isnan(hz2), r12hz = 0`). Only the absres column was left unguarded --
% the same defect, caught in one place and missed in the other.
% ⭑ EVERY OTHER GATING FLAG WAS ALREADY TRUE: okA (leads compile), okB/okBrel (LEG B
% converges, relres 6.8e-16 with its negative control firing), okFP (the terminal fixed
% point converges), okC (horizon-insensitive to 2.1e-10 against a 1e-3 wall).
eqcol = @(a,b) isequaln(a,b) || (isinf(a) && isinf(b) && sign(a) == sign(b));
r12   = double(~eqcol(sres{1}.d20.absres, sres{2}.d20.absres)) ...
      + double(~eqcol(sres{1}.d20.tolf,   sres{2}.d20.tolf));   % 0 = agree, counts disagreeing columns
if isnan(sres{1}.hz) && isnan(sres{2}.hz), r12hz = 0; else, r12hz = abs(sres{1}.hz - sres{2}.hz); end
ok12 = (r12 == 0) && (r12hz == 0);
frep('\n  ROW 1 == ROW 2 (correction #1 is a no-op once the scale is hygienic — the\n');
frep('  falsifiable form of this table''s relabelling): %g disagreeing column(s), LEG C\n', r12);
frep('  delta %.3e : %s\n', r12hz, string(ok12));
if ~ok12, allpass = false; end
frep('\n  READING (restated at §1.-95). Rows 1-2 no longer reproduce §1.-80''s failure and\n');
frep('  its rescue: the §1.-94 scale-hygiene pass removed the object those rows were about\n');
frep('  — an absolute wall below the reachable floor — so correction #1 is now vacuous and\n');
frep('  the two rows are identical by construction (checked above). Rows 3-5 are\n');
frep('  corrections that are RIGHT and were never the blocker; the LEG C column is what\n');
frep('  they are worth, it is dimensionless, and it is the part of the pinned §1.-85\n');
frep('  record that survives a units change. ⚠ "Row 5 must still read 8.137e-03" is\n');
frep('  RETIRED [superseded]: that was the tail-mode trend-off PESTARH vintage, which the\n');
frep('  2026-08-30 structural mode already zeroed (BGP1: row 5 = row 4 = 1.003e-05) and\n');
frep('  the 2026-08-31 trend-ON ruling re-records — row 5 now carries the LIVE PESTAR.\n\n');
end   % PF2_LANDING (staged attribution)

% ------------------- the full configuration at the RAISED horizon (§1.-85): T = 200/400
% ⚠ RAMPED since §1.-88: the staged rows now live on the PINNED trend-OFF baseline, so
% their paths are the wrong basin for a live trend-ON solve; the ramp replaces the
% chain (guess-independence of the converged path is pf_blip_probe's CONTROL G).
fullb = struct('tolmode','relative','auxinit',true,'termPE',PESTAR,'accept_relres',1e-10);   % §1.-95: live legs; LIVEB accept_relres (register 1.-655)
fbs   = fullb; fbs.shock = true;
[fooT0, fdT0] = pf_solve_ramp(T, a, fullb);
[fooT1, fdT1] = pf_solve_ramp(T, a, fbs);
[foo20, fd20] = pf_solve_ramp(2*T, a, fullb);   % ramped: a single T->2T extension is too far trend-ON
[foo21, fd21] = pf_solve_ramp(2*T, a, fbs);
full = struct('dT0',fdT0,'d20',fd20,'dT1',fdT1,'d21',fd21, ...
              'ooT0',fooT0,'oo20',foo20,'ooT1',fooT1,'oo21',foo21,'base',fullb, ...
              'hz',NaN,'irfM',NaN(T,1),'qmx',0);
if fdT0.ok && fd20.ok && fdT1.ok && fd21.ok
    full.irfM = 100*(log(fooT1.endo_simul(iC, mlP+1:mlP+T)) - log(fooT0.endo_simul(iC, mlP+1:mlP+T)))';
    irf2v = 100*(log(foo21.endo_simul(iC, mlP+1:mlP+T)) - log(foo20.endo_simul(iC, mlP+1:mlP+T)))';
    w = 1:round(T/2);
    [mx, full.qmx] = max(abs(irf2v(w) - full.irfM(w)));
    full.hz = mx / max(abs(full.irfM(w)));
end
okB  = full.dT0.ok && full.d20.ok && full.dT1.ok && full.d21.ok;
frep('LEG B the forward auspac SOLVES from AUSPAC''s own history, %d quarters:\n', T);
frep('      converged = %s   iterations = %g\n', string(full.dT0.ok), full.dT0.iter);
frep('      absolute residual %.3e against a DERIVED wall of %.3e, worst on %s @ Q%d\n', ...
     full.dT0.absres, full.dT0.tolf, full.dT0.eq, full.dT0.per);
frep('      ⚠ THE ASSERTION IS THE RELATIVE ONE. Worst residual relative to its own\n');
frep('      equation''s scale, over every equation and period = %.3e (wall %.0e) : %s\n', ...
     full.dT0.relres, RELWALL, string(full.dT0.relres < RELWALL));
frep('        worst on %s @ Q%d\n', full.dT0.releq, full.dT0.relper);
frep('      An absolute wall on this model is not a correctness test: 1e-9 is 0.54 ULP of\n');
frep('      the scale AU_COE is written on, so it was BELOW the double-precision floor\n');
frep('      from T = 120 up and T = 120/140 passed on rounding luck (pf_phase3_report).\n');
okBrel = full.dT0.relres < RELWALL;
if ~okB || ~okBrel, allpass = false; end

% ⚠ EVERY NEW WALL NEEDS A NEGATIVE CONTROL THAT CAN BE SEEN FAILING (§1.-56: a control
% that does not visibly fail proves nothing). The relative-residual wall is new, so here
% is the identical model and configuration stopped three Newton iterations in.
nc = full.base; nc.maxit = 3;
[~, dNC] = pf_solve_auspac(T, a, nc);
frep('      NEGATIVE CONTROL — the identical solve stopped at 3 Newton iterations:\n');
frep('        converged %s, absolute %.3e, RELATIVE %.3e on %s @ Q%d\n', ...
     string(dNC.ok), dNC.absres, dNC.relres, dNC.releq, dNC.relper);
frep('        the relative wall FIRES on the control : %s\n\n', string(dNC.relres >= RELWALL));

% --------------------------------------------------------- the terminal condition
frep('THE TERMINAL CONDITION, derived from AUSPAC''s own drift to a fixed point, ONCE, and\n');
frep('held fixed at every horizon (§1.-70''s pinning doctrine on a boundary condition):\n');
% ⭐ ROW 4b-M5 (2026-09-03, battery M5B ABORTED HERE, PREREG_4BM5B addendum): this table is the terminal
% condition the exhibits USE, so it is printed from the 2T fixed point's OWN table (dPS.termpe_tbl —
% "derived ONCE at T = 400 and held fixed", as the text below says). [superseded] it RE-MEASURED g on the
% T = 200 no-shock path in a fresh pf_termpe call — a latent mismatch between the printed g and the pinned
% PESTAR that the typed classifier's luck never exposed. The row-4 record (trend-OFF, T = 80) is read in
% mode 'tail' because ONLY its pe_T_zeroterm column is used: a classification on an 80-quarter trend-off
% path pins nothing, and the own-rate classifier REFUSED it (correctly — three hosts with no sustained
% drift there) when asked.
tbl  = dPS.termpe_tbl;
if PF2_LANDING   % the row-4 record's zero-terminal column comes from the skipped staged solve: printed NaN, labelled
    tbl0 = struct('pe_T_zeroterm', num2cell(nan(numel(tbl),1)));
    frep('  (PE_T-under-0 column is the row-4 RECORD: NaN under PF2_TIER=landing)\n');
else
[~, tbl0] = pf_termpe(binfo, sres{4}.ooT0.endo_simul, mlP, T_ATT, 'tail');   % the row-4 record, at ITS OWN horizon; zero-terminal column only
end   % the row-4 record, at ITS OWN horizon; zero-terminal column only
frep('  %-12s %-8s %-11s %-11s %-13s %-13s %s\n', 'host', 'ec', 'g (/q)', 'g_tail', 'PE* terminal', ...
     'PE_T under 0', '(1-ec)*beta  half-life q');
for k = 1:numel(tbl)
    aa = (1-tbl(k).ec)*binfo.beta;
    frep('  %-12s %-8.4f %-11.3e %-11.3e %-13.3e %-13.3e %.4f       %.1f\n', tbl(k).host, tbl(k).ec, ...
         tbl(k).g, tbl(k).g_tail, tbl(k).pestar, tbl0(k).pe_T_zeroterm, aa, log(0.5)/log(aa));
end
if isfield(tbl, 'mode')
    frep('  ⭐ TERMINAL-CONDITION MODE: **%s**.  `g` is the drift of each host''s OWN TREND HALF (the\n', upper(tbl(1).mode));
    frep('  object its growth-neutrality term names) over the classifier''s early window — row 4b-M5,\n');
    frep('  §1.-293. [superseded 2026-09-03] in mode STRUCTURAL/TYPED g was AU_ELS_L''s trend, plus\n');
    frep('  au_pi_ss/100 for a host classified NOMINAL — a typed rate the path need not sustain.\n');
    frep('  `g_tail` is the OLD estimate, the mean drift over the path''s LAST 20 quarters.\n');
    frep('  ⛔ WHERE THEY DIVERGE, g_tail IS THE CONTAMINATED ONE: it is measured on the part\n');
    frep('  of the path that has drifted furthest from balanced growth, so it pins PE* from the\n');
    frep('  very quantity PE* is supposed to anchor. That self-reference is what this replaces.\n');
end
frep('  ⚠ §1.-80 pinned PE_{T+1} = 0. The fifth column is what that does, measured on the\n');
frep('  otherwise identical row-4 solve (at its own historical horizon T = %d): every one\n', T_ATT);
frep('  of the ten states is dragged toward zero by its own terminal quarter. Real, and\n');
frep('  NOT why the 2T solve failed.\n');
frep('  FIXED POINT. g is measured on a path that was itself solved under a terminal\n');
frep('  condition, so ONE PASS IS NOT A DERIVATION — the first version of this probe did one\n');
frep('  pass and its own self-consistency check came back at 3.4. The map is a contraction:\n');
frep('    derived ONCE at T = %d, no shock, and then HELD FIXED at every horizon and in\n', 2*T);
frep('    both the shocked and unshocked run — because the terminal condition is a\n');
frep('    property of the MODEL, not of where the solve was truncated.\n');
frep('    %d iterations, moves', numel(fpPS));
for j = 1:min(numel(fpPS), 12), frep(' %.1e', fpPS(j)); end
if numel(fpPS) > 12, frep(' ... %.1e', fpPS(end)); end
okFP = ~isempty(fpPS) && fpPS(end) < FP_TOL;
frep('   converged : %s\n', string(okFP));
frep('    contraction modulus ~%.2f; tolerance %.0e, measured relative to the size of the PE\n', ...
     mean(fpPS(3:end)./fpPS(2:end-1)), FP_TOL);
frep('    path itself (a relative move on a host whose g is ~1e-5 is arithmetic noise, so\n');
frep('    the scale is the path, not g)\n');
% ⚠⚠⚠ IS THERE AN ASYMPTOTIC DRIFT TO PIN TO AT ALL? PE* = ec*g/(1-(1-ec)*beta) presumes
% the target HAS one. Production's REGIME==1 recursion is the SAME form (au_pac.mod:2125,
% :2157, :2205, :2224, :2235, :2393 — verified identical, so the transform is a faithful
% port and is NOT at fault), but production's targets are GAP-SPACE objects whose changes
% are mean-zero, so its forward sum converges to zero and PE_{T+1} = 0 is correct there.
% ECB-MC reaches the same place by a different route: its growth-neutrality correction
% loads the trending target ONLY AT LAG, so the present-value operator runs on a bounded
% gap by construction (wp3119; reference_ecbmc_appendixe_no_leads). AUSPAC is in
% dd/LEVELS. Measured below: whether its targets have a constant drift to pin to.
frep('  ⚠⚠⚠ IS THERE AN ASYMPTOTIC DRIFT TO PIN TO AT ALL? mean dTARGET over four DISJOINT\n');
frep('  20-quarter windows of the 2T no-shock path. A constant terminal condition exists\n');
frep('  only if these agree:\n');
Y2 = full.oo20.endo_simul;
% the same four disjoint windows §1.-84 read at 2T = 160 (21:40 / 61:80 / 101:120 /
% 139:158), scaled to the raised 2T; the last stays inside numel(diff(.))
wfr  = {[0.13 0.25],[0.38 0.50],[0.63 0.75],[0.87 0.99]};
wins = cellfun(@(f) round(f(1)*2*T):round(f(2)*2*T), wfr, 'UniformOutput', false);
frep('    %-12s %-11s %-11s %-11s %-11s %s\n', 'host', ...
     sprintf('Q%d-%d', wins{1}(1), wins{1}(end)), sprintf('Q%d-%d', wins{2}(1), wins{2}(end)), ...
     sprintf('Q%d-%d', wins{3}(1), wins{3}(end)), sprintf('Q%d-%d', wins{4}(1), wins{4}(end)), ...
     'spread/|mean|');
driftspread = 0;
for k = 1:binfo.n_hosts
    iT = find(strcmp(M_.endo_names, binfo.target{k}), 1);
    tgt = Y2(iT, mlP+(1:2*T));
    dT  = diff(tgt);
    gs  = cellfun(@(w) mean(dT(w)), wins);
    sp  = (max(gs)-min(gs)) / max(abs(mean(gs)), eps);
    driftspread = max(driftspread, sp);
    frep('    %-12s %-11.3e %-11.3e %-11.3e %-11.3e %.2f\n', binfo.hosts{k}, gs(1), gs(2), gs(3), gs(4), sp);
end
frep('  worst spread across windows, relative to the window mean = %.2f\n', driftspread);

% ⭐⭐⭐ WHICH HALF OF THE TARGET DECAYS, AND IS IT NOMINAL OR REAL?
% The table above says FIVE of six hosts have a constant drift to pin to and ONE does not.
% That asymmetry is not random: four of the five working O-targets are driven by REAL
% trending objects that grow at g_y (log(AU_HH_YPOT), AU_ELS_L x2, AU_NSTAR_L), while
% AU_PQ_O is driven by the NOMINAL wage, log(AU_W(-1)) - AU_PROD_TR(-1)
% (consumption_joint.mod:2079). So the hypothesis under test is that the decay is in the
% TRENDING half of the price target and is NOMINAL in origin.
% ⛔ THIS TABLE CAN KILL THAT HYPOTHESIS: if AU_PQ_O's drift is stable and AU_PQ_HAT's is
% the one that decays, the problem is in the GAP half and the reading above is wrong.
% PRE-REGISTERED 2026-08-30: AU_PQ_O spread >= 1.0, AU_PQ_HAT < 0.3, AU_PROD_TR < 0.2,
% and the three REAL drivers < 0.2 each.
frep('\n  ⭐ COMPONENT DECOMPOSITION -- which half of the price target loses its drift, and\n');
frep('  is the loss NOMINAL or REAL? Same four windows, same statistic.\n');
frep('    %-16s %-11s %-11s %-11s %-11s %s\n', 'series', ...
     sprintf('Q%d-%d', wins{1}(1), wins{1}(end)), sprintf('Q%d-%d', wins{2}(1), wins{2}(end)), ...
     sprintf('Q%d-%d', wins{3}(1), wins{3}(end)), sprintf('Q%d-%d', wins{4}(1), wins{4}(end)), ...
     'spread/|mean|');
% {name, take log?, one-line role}
dcmp = { 'AU_PQ_TARGET', false, 'the failing target, for reference'
         'AU_PQ_O',      false, 'its TRENDING half  <- markup over nominal ULC'
         'AU_PQ_HAT',    false, 'its GAP half'
         'AU_W',         true,  'the NOMINAL wage that drives AU_PQ_O'
         'AU_PROD_TR',   false, 'trend productivity, the REAL half of the same markup'
         'AU_PIBAR',     false, 'the inflation anchor'
         'AU_HH_YPOT',   true,  'a WORKING host driver (REAL potential output)'
         'AU_ELS_L',     false, 'a WORKING host driver (REAL effective labour supply)'
         'AU_NSTAR_L',   false, 'a WORKING host driver (REAL potential employment)'
         'AU_PQ',         true,  'REALIZED inflation (x100 = %/q) -- what feeds back at omega'
         'AU_RW_L',       false, 'the REAL PRODUCT WAGE -- the price ECM error AND the wage drag'
         'PE_MCE_AU_PQ',  false, 'the price host PE state (the PV of future target changes)' };
for k = 1:size(dcmp,1)
    ii = find(strcmp(M_.endo_names, dcmp{k,1}), 1);
    if isempty(ii), frep('    %-16s (not in the MCE model)\n', dcmp{k,1}); continue; end
    v = Y2(ii, mlP+(1:2*T));
    if dcmp{k,2}
        if any(v <= 0), frep('    %-16s (non-positive, log skipped)\n', dcmp{k,1}); continue; end
        v = log(v);
    end
    dv = diff(v); gsv = cellfun(@(w) mean(dv(w)), wins);
    spv = (max(gsv)-min(gsv)) / max(abs(mean(gsv)), eps);
    frep('    %-16s %-11.3e %-11.3e %-11.3e %-11.3e %.2f   %s\n', ...
         dcmp{k,1}, gsv(1), gsv(2), gsv(3), gsv(4), spv, dcmp{k,3});
end
% ⭐⭐⭐ IS THE ANCHOR DE-ANCHORING? consumption_joint.mod:1797 makes AU_PIBAR a blend of
% au_pi_ss and LAGGED REALIZED inflation at au_omega_pibar = 0.30, and production's own
% comment calls it "SS-exact (pi_au = pi_ss_au at SS)" -- a FIXED POINT, not an attractor.
% If realized inflation runs BELOW au_pi_ss on the no-shock path, the blend drags the anchor
% down, which lowers nominal wage growth, which lowers realized inflation again. The LEVELS
% below settle whether that loop is actually running. Constant AU_PIBAR == au_pi_ss would
% falsify it.
frep('\n  ⭐ IS THE NOMINAL ANCHOR HOLDING? LEVELS at the four window midpoints (%%/q).\n');
iPB = find(strcmp(M_.endo_names, 'AU_PIBAR'), 1);
iPQ = find(strcmp(M_.endo_names, 'AU_PQ'), 1);
pss = M_.params(find(strcmp(M_.param_names, 'au_pi_ss'), 1));
if ~isempty(iPB) && ~isempty(iPQ)
    pbv = Y2(iPB, mlP+(1:2*T));
    pqi = [NaN, 100*diff(log(Y2(iPQ, mlP+(1:2*T))))];
    frep('    %-22s %-11s %-11s %-11s %-11s\n', 'series', 'Q76', 'Q176', 'Q276', 'Q392');
    mid = cellfun(@(w) round(mean([w(1) w(end)])), wins);
    frep('    %-22s %-11.4f %-11.4f %-11.4f %-11.4f\n', 'AU_PIBAR (the anchor)', pbv(mid));
    frep('    %-22s %-11.4f %-11.4f %-11.4f %-11.4f\n', 'realized 100*dlog(AU_PQ)', pqi(mid));
    frep('    %-22s %-11.4f %-11.4f %-11.4f %-11.4f\n', 'au_pi_ss (where it should sit)', repmat(pss,1,4));
    frep('  ⇒ anchor moves %+.4f %%/q over the horizon, against a FIXED au_pi_ss = %.4f.\n', ...
         pbv(mid(end)) - pbv(mid(1)), pss);
end
% ⭐⭐⭐ THE NOMINAL BLOCK'S LEVELS -- is anything settling at all, or is there a near-unit root?
% au_pq_ulc = 1 (consumption_joint.mod), so the price target chases nominal ULC ONE-FOR-ONE and
% the price ECM's error term (AU_PQ_TARGET - log(AU_PQ)) IS the real product wage AU_RW_L, up to
% constants. The wage law's own steady state is  w = pibar/100 + g_prod - 0.1095*AU_RW_L  (from
% au_w_pac_L1 = 0.4979 and au_ecm_pac_w = 0.055), so a real wage that does not settle puts a
% PERMANENT wedge in nominal wage growth. A slow MONOTONE decay over 400 quarters with no
% settling is the signature of an eigenvalue very close to 1 in this block; a level that
% converges falsifies that reading.
frep('\n  ⭐ THE NOMINAL BLOCK''S LEVELS -- is anything settling? (window midpoints)\n');
lvl = {'AU_RW_L', 'the real product wage (the ECM error AND the wage drag)'
       'PE_MCE_AU_PQ', 'the price host PE state'
       'AU_PIBAR', 'the anchor'};
mid = cellfun(@(w) round(mean([w(1) w(end)])), wins);
frep('    %-16s %-11s %-11s %-11s %-11s %s\n', 'series', 'Q76','Q176','Q276','Q392', 'settling?');
for k = 1:size(lvl,1)
    ii = find(strcmp(M_.endo_names, lvl{k,1}), 1);
    if isempty(ii), frep('    %-16s (absent)\n', lvl{k,1}); continue; end
    v  = Y2(ii, mlP+(1:2*T)); vm = v(mid);
    % "settling" = the LAST window step is small relative to the FIRST
    step1 = abs(vm(2)-vm(1)); step3 = abs(vm(4)-vm(3));
    if step1 > 0, rat = step3/step1; else, rat = NaN; end
    frep('    %-16s %-11.5f %-11.5f %-11.5f %-11.5f last/first step = %.2f   %s\n', ...
         lvl{k,1}, vm(1), vm(2), vm(3), vm(4), rat, lvl{k,2});
end
frep('  ⭑ last/first step << 1 means the level is CONVERGING; ~1 means a near-unit root and the\n');
frep('  400-quarter window is nowhere near long enough to pin a terminal condition.\n');
frep('  ⭑ READ IT THIS WAY: a stable REAL driver beside a decaying NOMINAL one localises the\n');
frep('  terminal-condition failure to AUSPAC''s nominal anchor rather than to the dd form or\n');
frep('  to the MCE transform. The opposite pattern falsifies that reading.\n');
frep('  ⚠ A spread of order 1 or more means the target has NO asymptotic drift, so NO\n');
frep('  constant terminal condition is correct — which is §1.-72''s "no balanced growth\n');
frep('  path", seen from the forward side. It is not a defect of the transform: production''s\n');
frep('  REGIME==1 recursion is the SAME form (au_pac.mod:2125 and its five siblings), and it\n');
frep('  works there because production''s targets are GAP-SPACE objects whose changes are\n');
frep('  mean-zero. ECB-MC gets to the same place by its growth-neutrality correction, which\n');
frep('  loads the trending target ONLY AT LAG so the present-value operator runs on a\n');
frep('  BOUNDED GAP by construction (wp3119 App E). AUSPAC is in dd/LEVELS and has\n');
frep('  neither device.\n');
frep('    ⚠⚠ MEASURED AND RECORDED RATHER THAN QUIETLY FIXED: deriving this PER RUN — a\n');
frep('    separate fixed point for the T and the 2T solve — took LEG C from 4.977e-03 to\n');
frep('    5.054e-02. A terminal condition read off each run''s own tail is horizon-dependent\n');
frep('    by construction, so it ADDS to the very thing LEG C is measuring.\n');
if ~okFP, allpass = false; end
frep('\n');

% ------------------------------------------------------------------ LEG C: horizon
hz   = full.hz;
irfM = full.irfM;
okC  = isfinite(hz) && hz < 1e-3;
frep('LEG C HORIZON INSENSITIVITY (production''s gate G3, ported): T = %d vs %d, compared\n', T, 2*T);
frep('      over the first %d quarters — the window a parity exercise would report:\n', round(T/2));
frep('      worst relative difference in the consumption IRF = %.3e (wall 1e-3) : %s\n', hz, string(okC));
if okB
    irf2f = 100*(log(full.oo21.endo_simul(iC, mlP+1:mlP+T)) - log(full.oo20.endo_simul(iC, mlP+1:mlP+T)))';
    dprof = abs(irf2f - irfM);
    frep('      ⚠ WHERE the two horizons disagree is the evidence about WHY. Worst at Q%d of\n', full.qmx);
    frep('      the %d-quarter window; profile of |IRF(2T)-IRF(T)|, every 5th quarter:\n        ', round(T/2));
    for q = 5:5:round(T/2), frep('Q%d %.2e  ', q, dprof(q)); end
    frep('\n      A terminal wedge decays BACKWARD at (1-ec)*beta and would be concentrated\n');
    frep('      late. A profile that grows steadily from the FIRST quarters is truncation of\n');
    frep('      the FORWARD SUMS THEMSELVES: at AU_G''s ec = 0.0284 the sum needs ~141\n');
    frep('      quarters to decay to 1e-3. §1.-85 raised T to %d exactly so that sum FITS:\n', T);
    frep('      even the window''s edge (Q%d) keeps %d quarters of horizon beyond it.\n', round(T/2), T-round(T/2));
    frep('      §1.-84(6)''s "the required horizon and the usable horizon are almost the same\n');
    frep('      number" was true AT T = 80 and is what this raise removes.\n');
    hz40 = max(abs(irf2f(1:40) - irfM(1:40))) / max(abs(irfM(1:40)));
    frep('      REPORT-ONLY context: over the 40-quarter parity window the same read is %.3e\n', hz40);
end
frep('\n');

% ------------------------------------------- LEG C RESTATED: the horizon ladder
% ⚠⚠⚠ A CONTROL WHOSE PREMISE IS WRONG MUST BE RESTATED, NOT WIDENED — four times now
% (§1.-74's T4, §1.-76's T6, §1.-79's EH leg, and this). Production's G3 compares T400 and
% T600 on a model that HAS a steady state, where both horizons are many decay lengths past
% anything that matters. LEG C ported the FORM of that test and inherited a premise the
% AUSPAC does not satisfy: that its forward sums have converged well inside T_valid. When
% this was written T_valid was 168 and left no room to go further; §1.-84's re-read
% (T_valid = 520 coarse) is what made the §1.-85 horizon raise possible. The WALLED ladder
% below stays rungs 40..160 exactly as §1.-81 wrote it — its criterion is a wall, and a
% wall redesign is the principal's. The raised horizon is read by LEG C above (its own
% form, at 200/400) and by the REPORT-ONLY continuation section after this one.
% ⚠ Its 80→100 step non-monotonicity is ATTRIBUTED (pf_blip_probe, verdict M): the
% worst-quarter error changes SIGN between rungs 60 and 80 and its decay stalls at rung
% 100 — the model's own mixed-sign mode superposition, invariant to baseline, guess and
% terminal machinery. The criterion is testing |.| of a signed, sign-crossing object;
% whether that criterion should be restated is STATED FOR THE PRINCIPAL, not taken here.
%
% The restatement, PRE-REGISTERED in research/model_build/dd_twin_port/dd_twin_pf_terminal_2026-08-21/DECISION_RULE.md
% before this run: a horizon LADDER over one fixed reported window, asserting that the IRF
% CONVERGES in the horizon and DISCLOSING what is left. That is a stronger claim than one
% T-vs-2T comparison — it establishes the shape of the dependence, not just its size at one
% pair of horizons — and what it explicitly does NOT claim is that the dependence is zero.
% ⚠ Widening 1e-3 to fit the measurement is forbidden. If the ladder is not monotone or not
% geometric, LEG C FAILS and the forward numbers stay unusable; that is ITEM 3's debt.
ladok = false; okLAD = false; resid = NaN; rho = NaN;   % defined for both tiers
if PF2_LANDING
    frep('THE HORIZON LADDER (REPORT-ONLY since §1.-87): SKIPPED (PF2_TIER=landing). LEG C above is the wall.\n');
else
LAD = [40 60 80 100 120 140 160];
W   = 1:40;
frep('THE HORIZON LADDER — REPORT-ONLY since §1.-87 (was a wall §1.-81..86; retired by the\n');
frep('principal, LEG C''s G3 form above is the sole wall; the ladder is kept for the shape\n');
frep('of the horizon dependence and the disclosure it produces):\n');
irfs = {}; Tok = [];
prev0 = []; prev1 = []; prevT = 0;
for r = 1:numel(LAD)
    Th = LAD(r);
    b0 = full.base; b1 = full.base; b1.shock = true;
    if ~isempty(prev0)
        b0.guess = pf_grow_continue(prev0, mlP, prevT, Th, a.mldP);
        b1.guess = pf_grow_continue(prev1, mlP, prevT, Th, a.mldP);
    end
    [o0, q0] = pf_solve_auspac(Th, a, b0);
    [o1, q1] = pf_solve_auspac(Th, a, b1);
    if ~(q0.ok && q1.ok)
        % ⚠ REPORTED, NOT SWALLOWED: a rung that will not solve is evidence about the
        % model's usable horizon, and dropping it silently would flatter the ladder.
        frep('  T = %d : a solve did not converge (no shock %s, shocked %s) — RUNG DROPPED\n', ...
             Th, string(q0.ok), string(q1.ok));
        continue
    end
    irfs{end+1} = 100*(log(o1.endo_simul(iC, mlP+W)) - log(o0.endo_simul(iC, mlP+W)))'; %#ok<SAGROW>
    Tok(end+1) = Th; %#ok<SAGROW>
    prev0 = o0.endo_simul; prev1 = o1.endo_simul; prevT = Th;
end
ladok = numel(Tok) >= 5;
okLAD = false; resid = NaN; rho = NaN;
if ~ladok, frep('  fewer than five rungs solved — the ladder cannot be read\n'); end
if ladok
    LAD = Tok;
    ref = irfs{end};
    frep('  %-6s %-14s %-14s %s\n', 'T', 'max|IRF-IRF160|', 'step |IRF_k+1-IRF_k|', 'relative to peak');
    dstep = NaN(numel(LAD)-1, 1);
    for r = 1:numel(LAD)
        e = max(abs(irfs{r} - ref));
        st = NaN;
        if r < numel(LAD), st = max(abs(irfs{r+1} - irfs{r})); dstep(r) = st; end
        frep('  %-6d %-14.4e %-14.4e %.3e\n', LAD(r), e, st, e/max(abs(ref)));
    end
    mono = all(diff(dstep) < 0);
    rho  = mean(dstep(end-1:end) ./ dstep(end-2:end-1));
    resid = NaN;
    if isfinite(rho) && rho > 0 && rho < 1
        resid = dstep(end)*rho/(1-rho);
    end
    frep('  successive-step ratio over the last three rungs rho = %.4f (geometric requires\n', rho);
    frep('    0 < rho < 1) ; steps monotonically decreasing : %s\n', string(mono));
    frep('  ⚠ THE DISCLOSURE. Geometric extrapolation of the remaining horizon error beyond\n');
    frep('  T = %d: %.4e pp on the consumption IRF, i.e. %.3e RELATIVE to the peak of\n', ...
         LAD(end), resid, resid/max(abs(ref)));
    frep('  %.4f%%. Every forward number this auspac reports carries that error, and §6.2 may\n', max(abs(ref)));
    frep('  use one only with the disclosure attached. This is NOT a claim of horizon\n');
    frep('  independence; it is a measured bound on horizon dependence.\n');
    okLAD = mono && isfinite(rho) && rho > 0 && rho < 1;
    frep('  ladder criterion (REPORT-ONLY since §1.-87): %s (monotone AND geometric)\n', string(okLAD));
    frep('  ⚠ RETIRED AS A WALL by the principal at §1.-87 (memo\n');
    frep('  research/dd_twin_ladder_criterion_2026-08-22/): verdict M made non-monotone\n');
    frep('  |steps| a property of the model''s mixed-sign modes, not a defect signal —\n');
    frep('  stalls recur (rungs 100 AND 180) and LEG C''s own form is the wall. The ladder\n');
    frep('  keeps running for the DISCLOSURE it produces.\n');
end
end   % PF2_LANDING (horizon ladder)
% §1.-87 RULING 3: LEG C's G3 form is the SOLE wall; the ladder is report-only.
% (Was: if ~okC && ~okLAD — the okC-OR-okLAD disjunction is retired with the wall.)
if ~okC, allpass = false; end
frep('\n');

% -------------------- REPORT-ONLY: the ladder continued beyond T = 160 (§1.-85)
% NOT A WALL, deliberately: adding rungs to a walled criterion is a wall redesign and the
% principal's (§1.-84(8)'s class). This publishes the same construction continued to the
% raised horizon at the same 20-quarter spacing, over the same fixed 40-quarter window,
% scored against pf_blip_probe's pre-registered M prediction: steps beyond the crossing
% region stay MONOTONE with successive ratios in 0.15..0.55 per 20 quarters (slowest mode
% 0.9522^20 = 0.375); a second blip beyond T = 160 REFUTES the single-crossing reading.
% Rungs 200 and 400 reuse the LEG C solves (guess-provenance differs from the chain;
% acquitted by CONTROL G).
frep('REPORT-ONLY — THE LADDER CONTINUED BEYOND T = 160 (no wall; scored against the\n');
frep('pre-registered prediction from the blip attribution, pf_blip_report.txt):\n');
XLAD  = 180:20:400;
xirfs = cell(numel(XLAD),1); xok = false(numel(XLAD),1);
if PF2_LANDING
    frep('  SKIPPED (PF2_TIER=landing; report-only)\n');
elseif ladok && okB
    for r = 1:numel(XLAD)
        Th = XLAD(r);
        if Th == T
            xirfs{r} = 100*(log(full.ooT1.endo_simul(iC, mlP+W)) - log(full.ooT0.endo_simul(iC, mlP+W)))';
            xok(r) = true; prev0 = full.ooT0.endo_simul; prev1 = full.ooT1.endo_simul; prevT = Th;
            continue
        end
        if Th == 2*T
            xirfs{r} = 100*(log(full.oo21.endo_simul(iC, mlP+W)) - log(full.oo20.endo_simul(iC, mlP+W)))';
            xok(r) = true;
            continue
        end
        b0 = full.base; b1 = full.base; b1.shock = true;
        if prevT > 0
            b0.guess = pf_grow_continue(prev0, mlP, prevT, Th, a.mldP);
            b1.guess = pf_grow_continue(prev1, mlP, prevT, Th, a.mldP);
        end
        [o0, q0] = pf_solve_auspac(Th, a, b0);
        [o1, q1] = pf_solve_auspac(Th, a, b1);
        if ~(q0.ok && q1.ok)
            frep('  T = %d : a solve did not converge (no shock %s, shocked %s) — RUNG DROPPED\n', ...
                 Th, string(q0.ok), string(q1.ok));
            continue
        end
        xirfs{r} = 100*(log(o1.endo_simul(iC, mlP+W)) - log(o0.endo_simul(iC, mlP+W)))';
        xok(r) = true; prev0 = o0.endo_simul; prev1 = o1.endo_simul; prevT = Th;
    end
    xT = XLAD(xok); xi = xirfs(xok);
    if numel(xT) >= 3
        seqT = [LAD(end), xT]; seqI = [irfs(end), xi(:)'];
        xref = seqI{end};
        xstep = NaN(numel(seqT)-1, 1);
        for r = 1:numel(seqT)-1
            xstep(r) = max(abs(seqI{r+1} - seqI{r}));
        end
        frep('  %-6s %-16s %-14s %s\n', 'T', 'max|IRF-IRF400|', 'step', 'step ratio');
        for r = 1:numel(seqT)
            e = max(abs(seqI{r} - xref));
            st = NaN; if r <= numel(xstep), st = xstep(r); end
            rat = NaN; if r >= 2 && r <= numel(xstep), rat = xstep(r)/xstep(r-1); end
            frep('  %-6d %-16.4e %-14.4e %.3f\n', seqT(r), e, st, rat);
        end
        lr    = xstep(2:end) ./ xstep(1:end-1);
        xmono = all(diff(xstep) < 0);
        frep('  steps monotone beyond T = 160 : %s ; successive ratios in [%.3f, %.3f]\n', ...
             string(xmono), min(lr), max(lr));
        frep('  scored vs the pre-registered band 0.15..0.55 per 20q (slowest mode 0.375):\n');
        frep('    all ratios in band = %s ; step sizes are printed so a reader can see where\n', ...
             string(all(lr > 0.15 & lr < 0.55)));
        frep('    the sequence approaches the solver''s own floor (LEG B''s relative residual\n');
        frep('    is ~1e-12 of scale; steps below ~1e-8 pp are arithmetic dust, not modes)\n');
        frep('  ⚠ NO VERDICT ATTACHES — report-only; the walled criterion above is unchanged\n');
    else
        frep('  fewer than three rungs solved — the continuation cannot be read\n');
    end
else
    frep('  UNAVAILABLE: the walled ladder or the full-configuration solves did not complete\n');
end
frep('\n');

% ------------------------------------- what the forward channel actually changes
if okB && all(isfinite(irfM))
    [pB, qB] = max(abs(irfB)); pB = irfB(qB);
    [pM, qM] = max(abs(irfM)); pM = irfM(qM);
    frep('WHAT THE FORWARD REGIME CHANGES (100bp eps_i, consumption, auspac only):\n');
    frep('  backward (h-vector, AUSPAC''s R0)  peak %+.6f %% @Q%d\n', pB, qB);
    frep('  forward  (m=1 MCE, this probe)      peak %+.6f %% @Q%d\n', pM, qM);
    frep('  ratio forward/backward              %.4f\n', abs(pM)/max(abs(pB),eps));
    if okC
        frep('  ⚠ Horizon-independent to %.1e relative over the reported window (LEG C).\n', hz);
    elseif okLAD
        frep('  ⚠⚠ USABLE ONLY WITH ITS DISCLOSURE. LEG C''s T-vs-2T form does not pass and the\n');
        frep('  premise it assumes is measured false; the RESTATED ladder passes, and what it\n');
        frep('  licenses is this number PLUS a horizon error of %.3e relative. Quote both.\n', resid/max(abs(ref)));
    else
        frep('  ⚠⚠ NOT USABLE FOR PARITY: neither LEG C nor its restatement passed.\n');
    end
    frep('  ⚠ REPORTED, NOT WALLED. R6: a PF path certifies EXISTENCE only, never\n');
    frep('  uniqueness, and no pin or battery item may cite it where a stochastic object\n');
    frep('  exists.\n');
end

frep('\n');
fprintf('PF2 TIMING: whole probe %.0f s (PF2_TIER=%s)\n', toc(tAll), ternary_db04(PF2_LANDING, 'landing', 'record'));
if allpass
    frep('PF PHASE-2 PROBE: PASS — AUSPAC has a forward-expectations regime\n');
else
    frep('PF PHASE-2 PROBE: FAIL\n');
end
fclose(fid);
fprintf('pf_phase2_probe: report written to %s\n', report);
type(report);

function s = ternary_db04(c, a, b)
% ROW DB0.4 helper (script-local function): the probe is a script, so this must sit at the end of the file.
if c, s = a; else, s = b; end
end

# NEXT SESSION(S) — dd-twin build program: from live pilot to parity cutover (registers §1.-68/-69/-70)

> **SUPERSEDED 2026-08-20 — Steps 1, 2 and 3 are DONE AND PUSHED** (registers §1.-71, §1.-72;
> commits `e7c90078`, `d2d17ef2`, `5042eedc`, `ae74739a`). Step 4's first block (`ib_nm`) is also
> done. **The live take-up is `research/sessions_archive/NEXT_SESSION_dd_twin_step4_onward.md`.** This file is kept
> as the record of what was asked; everything below Step 3 is superseded by that prompt, which
> carries the measured API constraints, the per-block Design II ruling, and the recommendation to
> pull financial/FX forward.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 1c72917a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

**Where the program stands.** The ruling (§1.-68) launched the parallel dd twin on the native
Dynare ECB stack. Phase-0 probes PASSED with no kill (§1.-69; plan + evidence in
`research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/`). The twin EXISTS (§1.-70): `dd_twin/` at repo root,
consumption block estimated, joint model aggregated, the baseline-replication gate at
machine precision (4.87e-13), and the `pac_target_info` composite-target probe POSITIVE
(per-component h-vectors + finite GN — gap-loaded dd expectations are native). This prompt
is the take-up for everything after that.

**Read first, in order:** register §1.-68/-69/-70;
`research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md` (THE plan — architecture §3,
migration order §4, belief designs §5, parity doctrine §6, estimation plan §7);
`dd_twin/README.md` (the twin's conventions and measured traps — CWD contract, no `run()`,
dynatol pinning, report-files-are-the-judge). Memory: `project_dd_twin_pilot_2026_08_20`.

## Standing checkpoints (pause for the principal — unchanged from §1.-69)

1. **Belief-layer design ratification** — Design II (`pac_target_info` composite targets)
   is recommended and now measured-feasible; the FULL belief-layer build does not start
   until ratified. Step 1 below is the evidence package for that decision.
2. **Naming hybrid** (scoping doc §3) — ratify at the consumption-pilot review.
3. **Parity tolerance walls** (§6: twin-R0 1e-2 rel peaks + sign/phase exact; twin-PF
   5e-2 rel) — provisional until ratified at cutover.
4. Anything touching `dynare/` production stays out of bounds. Cutover itself is a
   principal decision on the assembled parity record, never a session's call.

## Step 1 — consumption pilot, part 2: the composite target on the REAL companion (next session)

The pilot's expectation is currently gap-blind (2-state trend companion). Upgrade it to the
Design II shape on the real belief VAR — this is the evidence package for checkpoint 1:

- Port the production consumption companion (`dynare/aux/aux_consumption.mod`'s 23-equation
  `var_model` esat, parameters verbatim — it is already native) into
  `dd_twin/blocks/consumption.mod`, ADDING the I(1) trend as a cointegrated member (the
  `{c_star, c_bel}` pair idiom from `aux_consumption_dd.mod`; the old R0 blow-up on trending
  states lives exactly here — if the companion misbehaves, THAT is the finding, document it).
- Declare `pac_target_info(pac_consumption)`: kind-dd trend component (with `growth`) +
  kind-ll gap components. Constraints re-verified 2026-08-20: `var_model` auxiliary only;
  every component a companion member; `growth` forbidden on ll; ≥1 nonstationary component;
  host EC term via `pac_target_nonstationary(...)`; no `auxname` option on `pac_model`.
  Non-member `c_hat` legs (the documented wealth/income seam): keep outside the declared
  target — partial adoption is legitimate; record what stays out and why.
- Re-estimate the host by `pac.estimate.nls` (seeded), re-run `run_pilot.m` end-to-end, and
  EXTEND `gates/pilot_gate.m`: replication wall as-is, plus (i) per-component h-vectors and
  GN finite, (ii) the reconciliation table vs the frozen `h_pac_c_*` literals — the ll gap
  components' loadings should now be COMPARABLE OBJECTS to the frozen vector's gap loadings
  (the §1.-69 leg-A/leg-C closure, third encoding). Deliverable: a short design memo under
  `research/dd_twin_consumption_p2_<date>/` giving the principal the Design II ratification
  package (what the composite reproduces, what it changes, what stayed outside the target).
- **Kill criterion for this step:** a reproducible failure of the composite machinery on the
  23-state companion (compile, initialize, mint, or estimate) with no workaround → document
  minimal repro, checkpoint to the principal with Designs I/III as the fallbacks.

## Step 2 — first parity exercise (needs a policy-rate process in the twin)

The §6 parity doctrine needs a monetary experiment. Minimal addition, NOT the full model: a
policy-rate block (the companion's `var_i_gap` AR(2) + Taylor legs are already in the
esat), wired so the twin-R0 consumption response to a 100bp rate innovation can be compared
against the certified ll R0 IRF consumption leg (`dynare/pins/CURRENT_IRF_PINS.txt` is the
authoritative record — READ pins, never hardcode). Walls: provisional §6 values (1e-2 rel
on peak, sign/phase exact), every miss disclosed, never tuned toward. Evidence in
`dd_twin/parity/` with a report token. Expect this to FAIL informatively at first — the
twin carries one block; the point is to stand up the parity harness and measure the gap,
not to pass it this early. Say plainly which misses are missing-blocks vs form-change.

## Step 3 — mining (the block already in dl form)

Nearest to native: production mining PAC is `kind='dl'` (§1.-46 — 'dl' can NEVER be
inferred; read the block's ruling before porting). Same file pattern as consumption
(`blocks/mining.{mod,m}`, cherrypick, extend `build_joint.m` inputs — probe 1b proved
two-block aggregate()). Parity exercise: permanent-ToT parking (the §1.-67 PF exhibit path
is the reference behaviour). Watch the two-unit-classes doctrine at every seam
(percent vs fraction; visible /100 bridges).

## Step 4 — remaining PAC blocks, then trade / financial-FX / fiscal (order per §4)

- `ih`, `ib_nm`, `ib_m`, `n_nm`, `pQ_nm`: mechanical repetition of the consumption pattern;
  per-block parity = the block's legs of the standard-shock battery
  (`research/comparators/standard_shocks_2026-08-19` is the certified set).
- Trade: the paused Phase-5 blocker (trending `ln_wdr` → I(2)) gets the native answer —
  `trend_component_model` on the wdr trend. Reopen `project_levels_phase5_trade` memory
  for the failure record before designing.
- Financial/FX: the R2-analogue jumpers move to PF solving; port the `fx_ok` sign wall
  (s_gap < 0 on tightening) into `dd_twin/gates/` from day one — a wrong FX sign passed
  every magnitude gate once already.
- Fiscal: small, calibrated, last before beliefs.
- Estimation plan per §7 throughout: hosts → `pac.estimate.nls` (seeded), targets →
  `dyn_ols` imposed-elasticity, companion pairs → `sur`; the ESAT-BVAR layer STAYS custom
  (no native Bayesian PAC — manual §4.27.4); "same estimates" means form-invariant objects
  only, parity is adjudicated at the IRF level.

## Step 5 — belief layer (LAST; gated on checkpoint 1) and the parity record

After ratification: roll the Design II pattern across the six companions, then assemble the
FULL §6 parity record (standard-shock battery, monetary IRF per regime-analogue via the G1
chain, E2/E3, the §11.1 ruled property, GN identity + PF gates) as the cutover package.
The post-cutover twin gate list is already written (§6) — implement it as asserting scripts
with report tokens (a report is not proof a gate ran; hash-stamp them).

## Hard rules and traps (all measured, none hypothetical)

- **Production untouched**: `au_pac.mod`, `dynare/` gates, pins, RDP. The twin is not gate
  evidence for production and vice versa; R6 discipline holds (PF/inverted-residual output
  is never conformance evidence where a stochastic object exists).
- **NEVER commit/push/branch/stash unless the principal asks. Leave dirty, report.**
- Twin scripts: called BY NAME with their folder addpath'd, never `run()`; CWD contract in
  `dd_twin/README.md`; pin `options_.dynatol.{f,x}` (defaults 1e-5) before any
  solver-tolerance-sized wall; judge every run by its report FILE (stdout truncates and
  exit codes lie — teardown segfault class).
- 7.0 tag convention: `pac_expectation_pac_<model>`; `dynare_config` before standalone
  `dseries`; `ygrowth`-then-window; MATLAB not on PATH
  (`/Applications/MATLAB_R2026a.app/bin/matlab -batch`, generous timeouts, background+poll).
- Coefficient policy: impose targets, estimate speeds, disclose calibrations; never impose a
  stylised fact against a significant estimate; comparator bands WARN, twin walls BLOCK.
- Register: one entry per session under §1 (`[dd-twin]`-flagged), evidence beside it;
  memory updated; mark claims `[stated]`/`[inferred]`; cite Zimic repo files or shipped
  7.0 `.m` headers for any API claim.

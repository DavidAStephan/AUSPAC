# NEXT SESSION — dd-twin: the +6 % baseline boom (§1.-103) — decompose the LEVEL, wall it, then pay D1+D2 as one debt

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY — §1.-97..§1.-103 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_level_boom.md"* — the
§1.-89..103 delegation continued. The principal's 2026-08-22 ruling on §1.-103 §5 was
*"implement your recommendations then keep implementing"*, recorded in
`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_C.md` under RULING. So the recommended order is
ruled: **(1) decompose the level → (2) the level WALL (option A) → (3) the joint D1+D2 pay
(option B), staged and gated, each its own pre-registered pass.** Option C (disclose) is the
recorded fallback if (3) kills.

**Read first, in order:** register **§1.-103**, §1.-102, §1.-101; `dd_twin/README.md` top to
bottom (trap ledger; the newest entries are this chain's); `research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/`
(`FINDINGS_C.md`, the §1.-92/-93 history of the D1 pay session, `DECISION_RULE_C.md`);
`dd_twin/probes/policy_drift_probe.m` + `ygap_level_probe.m` and their reports; the stage-5
`DEBTS_MEMO.md` D1/D2 sections; `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md` (the standing
driver — stages 1–4 DONE, stage 6 blocked by §1.-103). Memory:
`project_dd_twin_baseline_boom_2026_08_22` and neighbours.

---

## Where things stand — all `[stated]`

* The twin's no-shock projection, from a closed gap at launch (2025Q4 `Y_GAP` −0.9 %, `U_GAP`
  +0.03 pp), runs to **+14 % / −9.9 pp by Q21-40** and parks at **`Y_GAP` +6 %, `U_GAP` −4.6 pp,
  `I_GAP` +3.3 %/q, inflation 1.4 %/q** — trend-ON and trend-OFF alike
  (`probes/policy_drift_report.txt`). **No wall reads the projection level.**
* The drift that killed R-B3(a) (§1.-101) is the Taylor rule's SLACK leg (share 0.83): D1.
* D1 and D2 are one debt: demand outruns a structural potential and neither a 15 %/yr rate gap
  (rate channels 13.6 % of the investment peak, §1.-97) nor a flat Phillips slack leg
  (`au_w_slack` −0.0022) pulls it back.
* Battery tokens unchanged: `PILOT GATE: ALL PASS` · `tot_parking`/`cutover_package`
  `ALL WALLS PASS` · `PF PHASE-2: PASS` (LEG C 1.177e-04) · `CHECK T: PASS` · `CHECK V: PASS`.
  ⚠ Every one of them passes ON the boom, which is the point.

## STEP 1 — the LEVEL decomposition (`probes/ygap_level_probe.m`; run first in this session, it may already have run — check the report's stamp)

The §1.-84 identity-anchored device applied to the LEVEL instead of the drift: over Q1..200 of
the trend-ON no-shock path, cumulate each demand component's period-by-period share-weighted
log growth (the adding-up control reconstructs cumulative log GDP to a stated wall), subtract
its share-weighted potential growth, and report **which block carries the +6 % at Q200** and
whether the boom is demand moving UP off launch or potential moving DOWN. Trend-OFF beside it.
Rule pre-registered in `research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/DECISION_RULE_D.md`. Predictions
there; the probe names the object, it does not fix anything.

## STEP 2 — option A: the projection output-gap LEVEL wall (a new wall, with its control)

* Where: `parity/tot_parking.m` (it already owns the no-shock baseline and `T_valid`) — a
  **WALL T7**: the window mean of `AU_Y_GAP` over Q41..min(200, T_valid) on the no-shock path
  must satisfy |mean| < **1 %** (fraction 0.01). State the number BEFORE running and do not
  tune it to the measurement: at today's +6 % it FAILS, and that is what it is for. A wall that
  fails on the shipped baseline makes the boom un-ignorable; `tot_parking`'s token becomes
  `WALLS MISS — MEASURED, ATTRIBUTED` until step 3 pays, exactly as parity 1 already reads.
* Negative/positive control pair: the re-injected §1.-82 drift already fires T_valid; for T7
  the control is a `u_star_gap`-style flat override of potential by +6 % (closes the gap by
  construction) → T7 must PASS on the override and FAIL without it.
* ⚠ The wall reads the trend-ON default; print trend-OFF beside it. Update `cutover_package`
  only if it re-reads `tot_parking`'s token.

> **STATUS 2026-08-22 (§1.-104): STEPS 1 AND 2 ARE DONE.** Carriers measured — consumption +5.1 lp,
> mining +3.3, exports +2.8; the remainder innocent (P-D3 ✓), so **B1 below is REFUTED and struck**.
> T7 is live and fails by design. ⛔ Step 3 is a design ruling — options in
> `research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_D.md` §3 (B-b the wage slack leg recommended first).

> **STATUS 2026-08-22 (§1.-105): STEP 3 IS MEASURED. THE MENU BELOW IS REFUTED AND KEPT AS A RECORD.**
> Five pre-registered passes (`DECISION_RULE_{E,F,G,H,I}.md`, memo `FINDINGS_E.md`). **B-b is
> refuted ON SIGN** — the wage slack leg AMPLIFIES the boom (`au_w_slack` ×{0,0.5,1,2} → mean
> `Y_GAP` {+0.0485,+0.0544,+0.0633,+0.1451}, non-solving from ×3), and that recommendation was
> mine. **B-c needs ×25** of three ported/imposed numbers; **B-a closes 81 % and still fails**; the
> §1.-104 feedback loop is **not** the gain. The object is **option B-f — the projection's residual
> convention**: `twin_baseline` zeroes every residual from Q1, which teleports every target to its
> fitted value (mining's sits at **2.04× actual**), and the projection is the model sprinting there.
> Carrying the PAC **host** residuals gives mean `Y_GAP` **−0.00749 — WALL T7 PASSES**. ⛔ Which
> convention ships is a **design ruling**, reserved by rule H clause 1 before the answer was known.
> **Driver for it: `research/sessions_archive/NEXT_SESSION_dd_twin_residual_convention.md`.**

## STEP 3 — option B: pay D1+D2 as ONE debt, staged, pre-registered, killable

Design from the step-1 object, not from this prompt. The two candidate mechanisms, in the
order to try them (one per pass; the first that closes the level under the full battery
ships; a kill at either is a legitimate exit to option C):

* **B1 — the level anchor.** The O-targets keyed to `AU_ELS_L` (dwelling, business inv,
  employment, mining) inherit potential's GROWTH but their constants are estimated on history,
  so they LAND wherever the constants put them. Production's targets are GAP-SPACE objects
  (§1.-81's reading), so its demand is level-anchored by construction. The pay: an
  error-correction of the demand remainder / the target constants toward potential — the
  smallest version is keying `AU_REST_DEM` (the exogenous remainder, §1.-84 `rest_growth`) to
  potential's LEVEL rather than growing it from launch at g*. Kill clause: `T_valid` falls, or
  any parity sign flips, or LEG C leaves 1e-3.
* **B2 — the rate channels.** Production-strength rate loadings into the investment targets
  (the §1.-97 D2 object: `ib_hat`'s two drivers are both present; what is weak is the term
  structure's pass-through). Only if B1 leaves the gap above the T7 wall.

**Pre-registered success criterion, fixed now:** T7 passes on the shipped baseline AND
`run_rb3a_probe` re-run reads LEG C < 1e-3 (the §1.-101 kill was this substrate; if paying D1
does not lift it, the attribution was wrong and that is a finding).

## Standing traps

Judge by report tokens; never `run()` twin scripts; pin `dynatol` on every solve; MATLAB at
`/Applications/MATLAB_R2026a.app/bin/matlab`, background + poll; `pval` vs `pval_block`;
**run `check_twin_claims.py` AND `check_provenance.py` after any block or prose change**; a
whole-file revert is not scoped to the change that motivated it — archive first; **convert
every settled drift into the level it implies before calling a baseline usable** (§1.-103).

## Hard rules — unchanged

Production untouched until cutover; R6; never commit/push/branch/stash; one change at a time;
rules pre-registered before runs and not edited after; every new wall needs a visibly-failing
control; comparator bands WARN, gate walls BLOCK; never impose against a significant estimate.

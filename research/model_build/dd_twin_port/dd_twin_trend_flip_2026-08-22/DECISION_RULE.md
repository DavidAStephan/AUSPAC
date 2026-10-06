# DECISION RULE — the §1.-87 ruling execution session (trend flip + T_valid criterion + ladder retirement)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8bda5eb5 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Pre-registered BEFORE any run and not edited after.** Executes the three ⛔ Checkpoint-A
rulings (§1.-87) in ONE deliberate pass, per ruling 1's own terms: full twin battery
re-run, `T_valid` + PESTAR re-derived, every wall re-read, before/after published.
Production untouched; R6 holds; the twin's dirty tree is left for the human.

## The three changes (each one ruled, none new)

1. **`twin_baseline` `opts.trend` default FALSE → TRUE** (ruling 1, memo
   `research/model_build/dd_twin_port/dd_twin_trend_default_2026-08-22/`). Sub-defaults unchanged (already
   ruled): `eff_regime='terminal'` (§1.-83), `wdr_window='bgp'`, `rest_growth='bgp'`
   (§1.-84).
2. **`tot_parking`'s verdict `T_valid` moves to the FINE partition under
   EXIT-WITHOUT-SETTLING** (ruling 2, memo `research/model_build/dd_twin_port/dd_twin_tvalid_wall_2026-08-22/`):
   a share outside [0.5×, 2×] of launch invalidates the horizon only if NOT settling;
   settling test = mean |dlog share| over the last 20 solvable quarters < 1e-3
   (0.1 %/q, stated in the memo). Legacy launch-band values (coarse and fine) stay
   published as the before/after. **NEW NEGATIVE CONTROL (must fire)**: the archived
   §1.-82 pathology re-injected — `res_AU_PCOM` forced at +0.010012/q (the removed
   `au_pcom_drift`, P0 record in `research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/`) —
   must make the criterion FIRE (mining exits the band NOT settling). T2/T3
   availability re-read under the new criterion (the ruling's own requirement).
3. **`pf_phase2_probe`'s walled ladder RETIRED TO REPORT-ONLY** (ruling 3, memo
   `research/model_build/dd_twin_port/dd_twin_ladder_criterion_2026-08-22/`): the verdict becomes LEG C's G3
   form alone (okC; the okC-OR-okLAD disjunction removed); the ladder still runs and
   still produces the extrapolated horizon disclosure.

## The battery (all runs after the edits; reports archived to `before/` first)

Order: `tot_parking` (derives the new T_valid first) → `pilot_gate` → `monetary_irf` →
`govt_shock` → `cutover_package` → `pf_phase0_probe` → `pf_phase2_probe` (PESTAR
re-derived on the trend-ON baseline) → `pf_monetary_irf` → `pf_e2_e3` →
`pf_gates_twin`. `pf_blip_probe` is NOT re-run (a pinned historical attribution).

## What must HOLD (a failure here is a REGRESSION — stop, report to the principal, do not tune)

* `PILOT GATE: ALL PASS` (history-side; the flip touches only projections).
* Parity 1: sign on all eight legs + `fx_ok`. Parity 3: `WALLS PASS` (crowding-out
  attribution unchanged). Parity 2: T1/T4/T6 under their unchanged walls; T2/T3
  EVALUATED (the ruled criterion is expected to keep fine T_valid ≥ T_ec = 346 —
  if it does not, that is a measured finding for the principal, not a tuning target).
* PF phase 0: PF ≡ backward bit-exact. PF phase 2: LEG B relative residual < 1e-10;
  **LEG C < 1e-3 (the sole wall, unwidened)**; PESTAR fp converged.
* §6.3 walls E2a/E2b/E3a/E3b/E3c; §6.5 W1, W3a–c.
* EVERY negative control fires, including the NEW tot_parking drift control.

## What is EXPECTED to move (re-baselining, disclosed in the before/after table, never a stop)

`T_valid` (all variants); PESTAR (≈0 → ec·g/(1−(1−ec)β) at the common trend
g ≈ 0.525 %/q — nonzero is the CORRECT trend-ON value); LEG C's number; IRF peak
magnitudes (3rd-decimal class expected, per the §1.-82 P6 precedent); TR shares;
W2/W3e reversion ratios; the §6.2 magnitude misses PERSIST (the belief layer is still
absent — stage 3's case, not this session's).

## Family cross-checks (COMPARATORS — warnings per the 2026-08-18 ruling, never walls; the principal's standing instruction to cross-check against the target family)

* The trended default baseline is the FAMILY convention: ECB-BASE/MC run dd-form
  trending targets; production imposes `g_world = g_y` (`au_pac.mod:1198`) and
  declared `g_y`/`g_pop`/`g_ib` drifts — the flip aligns the twin's projection with
  both. ECB-(RE)BASE's bounding device (trends OUTSIDE the PV sums) has its twin
  analogue measured: PE* is the CONSTANT drift term, derived once (pf_termpe).
* E2 TR-share ≈ production 0.57 (R0) / 0.53 (R1) and FR-BDF "close to one half"
  (twin before: 0.62/0.62). E3 no-puzzle ratios vs production 1.060/1.021 (twin
  before: 1.037/1.050). §6.2 fan vs certified R1 components. fx_ok is the family
  sign wall and stays a WALL.

## Verdict

Token per report as usual. The session verdict: `EXECUTION: COMPLETE` iff all three
changes land, every must-hold holds, all controls fire, and the before/after table is
published in FINDINGS.md; `EXECUTION: STOPPED — <reason>` otherwise, with the standing
state left dirty and disclosed.

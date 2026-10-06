# DECISION RULE — dd-twin ITEM 1: the commodity-price drift (Option A)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Written BEFORE the post-change run and not edited after. Prompt:
`research/sessions_archive/NEXT_SESSION_dd_twin_commodity_drift.md` ITEM 1. A test whose interpretation is
chosen after the result is not a test.

## The change, and it is ONE change

**Option A only.** `AU_PCOM_L` becomes a **driftless** random walk — production's own
`pcom_bar` form (`au_pac.mod:2374`, driftless RW, permanent ToT movements carried as shocks
to the trend). `au_pcom_drift` is removed from the mining block's model and from its
estimation; `res_AU_PCOM` carries the history through the inversion. **Nothing else
changes.** Option B (the two-object `pcom_bar`/`pcom_gap` split at production's
`lambda_pcom`) is NOT built in this pass; the condition that would open it is written below,
before the measurement.

The imposition-over-an-estimate argument (the standing rule is *never impose a stylised fact
against a significant estimate*, and `au_pcom_drift` = 0.010012 is a significant `dyn_ols`
estimate) is written INTO the block, not only here: the claim is not that the in-sample
drift is zero — it is not — but that a relative price cannot grow without bound on a
balanced growth path, which is a THEORY TARGET, and the coefficient policy is impose theory
targets / estimate speeds. Production imposes exactly this restriction on exactly this
object. The historical rise is carried where production carries it: as permanent shocks to a
driftless trend, which the residual inversion already recovers.

## Baseline (BEFORE) numbers, from the reports on disk

| object | value | source (stamp) |
|---|---|---|
| `au_pcom_drift` (estimated) | +0.010012 /q | `blocks/mining/model/ols/AU_PCOM_L-initialize.inc` |
| `AU_IB_M` target drift on projection | 0.9961 %/q, spread 0.00 across 4 windows | §1.-81 FINDINGS (pf_terminal) |
| ratio target-drift / pcom-drift | 0.9949001 = `theta_ibm` to 7 s.f. | §1.-81 |
| `AU_IB_M` diff vs GDP, late, trend-OFF | **+0.65651 %/q** | bgp_probe_report 2026-08-21 08:09 |
| `AU_IB_M` diff vs GDP, late, trend-ON | **+0.69404 %/q** (only block that worsens) | same |
| mining share of GDP | 0.0287 → 1.1117 @Q400; leaves [0.5×,2×] at **Q32** (ceiling) | same |
| `T_valid`, finer partition | **Q31** trend-OFF and trend-ON alike | same |
| coarse first-leaver | AU_IB_M at Q32 → T_valid = 31 | same |
| GDP growth late | 0.33959 %/q OFF / 1.00831 %/q ON | same |
| tot_parking | T1 pass 1.665e-16; T3 0.994676 vs 0.994900; T6 **FAIL** 1.474e-02 (NAIRU debt, not to be widened); T_ec=346, T_valid=168 (coarse) | tot_parking_report — ⚠ stamp 2026-08-20 21:18, STALE per the prompt; re-run before reading (P0) |
| pilot_gate | ALL PASS, eleven walls | 2026-08-21 08:13 |
| cutover | 46/56 signs, 0 absent | cutover_package_report 2026-08-20 21:18 (same staleness caveat) |

**P0 (precondition): the parity battery is re-run BEFORE the change** on the unchanged
model, because its reports are a session old and a gate report is not proof the gate ran
(§1.-2). The baseline for every parity comparison below is that re-run, not the stale files.
If the re-run disagrees with the stale files, stop and attribute before touching anything.

## Pre-registered predictions

Mechanics, written before the run: the mining target is
`const + theta_ibm*AU_PCOM_L + 1.0*AU_ELS_L`, and `AU_ELS_L = log(1−AU_UBAR/100) + AU_EFF_L
+ AU_LSUP_L` (`consumption_joint.mod:651`) is endogenous over exogenous trend drivers. With
the pcom drift gone: trend-OFF the target has NO moving driver (everything frozen, residuals
zero) so it goes FLAT; trend-ON it inherits `AU_EFF_L` + `AU_LSUP_L` ≈ 0.316 + 0.380 ≈
0.70 %/q through ELS.

* **P1 — estimation invariance, and it is itself a control.** No observed series changes, so
  every estimated parameter and every frozen `h_pac_mining_*` literal must come back
  **bit-identical**; only `au_pcom_drift` disappears. Guards: gate WALL 5 (frozen-literal
  bijection), Tier-3-Leg-A-analogue in the block report. If anything moves, STOP and
  attribute before reading any other number.
* **P2 — the decisive statistic.** The `AU_IB_M` target drift on the trend-OFF projection
  collapses 0.9961 → **|drift| ≤ 0.05 %/q** (measured the same way §1.-81 measured it:
  mean ΔTARGET over the projection windows).
* **P3 — the differential.** Trend-OFF: mining's +0.657 flips SIGN (flat target under a GDP
  still growing +0.34 from other blocks' constants) and |·| falls to ≈0.3. Trend-ON: +0.694
  flips sign, |·| falls (target grows ~0.70 via ELS vs GDP ~1.0). In BOTH configurations the
  positive-signed explosive differential is GONE; what remains is the step (ii) residual
  (targets not yet inheriting a common trend), and is NOT read as a failure of this change.
* **P4 — `T_valid`.** The finer-partition T_valid moves off Q31 for the first time (mining
  stops breaching the 2× CEILING at Q32; if it now drifts toward the 0.5× floor, that is the
  step (ii) residual and the quarter is reported). The coarse first-leaver stops being
  AU_IB_M-at-Q32.
* **P5 — tot_parking.** T1 (permanence of the shock) and T3 (long-run elasticity =
  `theta_ibm`) still pass — the shock is `res_AU_PCOM`, whose permanence does not depend on
  the drift. T6 still FAILS (the non-structural NAIRU debt) and is **not widened**. The
  in-script derived T_valid lengthens (the baseline no longer degenerates through mining).
* **P6 — everything monetary is untouched.** monetary_irf legs and the cutover sign count
  (46/56 at the P0 re-run) unchanged: estimates are bit-identical (P1) and the commodity
  price enters no monetary channel; the only baseline difference is the PCOM projection
  path, and the mining target is linear in it.
* **P7 — probe controls.** bgp_probe's negative control (`AU_REST_DEM` growth exactly
  0.000e+00) and adding-up control (≤5e-4) both hold; a control failure voids the read.

## The rule

* **CONFIRMED — Option A ships** if P1, P2 hold, mining's ceiling breach at Q32 is gone
  (P4), and all controls pass. The remaining differentials belong to step (ii) and are
  handed to it, not chased here.
* **Option B is opened** ONLY if a mining wall of tot_parking that passed at P0 (T1, T3,
  T5b) FAILS after the change — i.e. the observed-price dynamics are visibly wrong without
  the trend/gap split — and the failing wall is named as the evidence. A smaller number on a
  passing wall is not that.
* **REFUTED — revert and record** if P2 fails (the trend-OFF target drift stays
  ≥ 0.5 %/q): the pcom drift was not the carrier of mining's target drift and §1.-81's
  attribution is wrong. Do not proceed to Option B on a refuted attribution.
* **VOID — stop and attribute** if P1 fails (anything re-estimates differently) or any
  control fails. Nothing else is read.

## Stated limits

* The BGP is NOT expected to close: step (ii) (targets inheriting a common trend) and the
  I/K closure remain undone. The claim under test is only that the commodity drift is what
  makes MINING the binding block.
* T6's failure is attributed (NAIRU) and out of scope; its number may move (the baseline
  changes) and a MOVE is not a fix — its pass/fail status is what is read.
* `pf_phase2_probe` / LEG C is NOT re-run in this pass (ITEM 3 item 4 — only after ITEMs
  1 and 2 land).

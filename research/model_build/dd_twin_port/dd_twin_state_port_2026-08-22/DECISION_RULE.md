# DECISION RULE — stage-3 state port, session 1: the consumption pilot (grown companion + I(1)-idiom verdict)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Pre-registered BEFORE any run and not edited after.** Executes the first build step the
checkpoint-B rulings unlock (`research/model_build/dd_twin_port/dd_twin_checkpoint_b_2026-08-22/DECISION_MEMO.md`,
R-B1/R-B2 ratified 2026-08-22): the consumption belief-layer STATE port, piloted with
Phase-0-style kill criteria per R-B2. Production untouched; R6 holds; the tree is left
dirty for the human. One block, one session — rollout to other blocks is gated on this
pilot's verdict.

## The change (one coherent state-port increment for ONE block)

`esat_consumption` grows from 2 members to 6; the composite target from 2 components to 4:

| companion member | role | perceived law | provenance |
|---|---|---|---|
| `AU_HH_OCOR_L` | trend, `kind dd` component (growth member) | AR in growth (existing) | estimated (existing) |
| `AU_I_GAP` | `kind ll` component @ `a_c_i` | AR(1) (existing) | estimated (existing) |
| `AU_PI_GAP` | **NEW** `kind ll` component @ `a_c_pi` | AR(1), new | speed estimated |
| `AU_YH_RATIO` | **NEW** `kind ll` component @ `a_c_yh` — the §1.-72 54.6% state | production's belief income law, ported | imposed-with-citation, READ from `model_object.json` |
| `AU_Y_GAP` | **NEW** member (yh driver only; `a_c_y = 0` per production) [superseded] | AR(1), new | speed estimated |
| `AU_U_GAP` | **NEW** member (yh driver only; `a_c_u = 0` per production) | AR(1), new | speed estimated |

> ⚠ **CORRECTION, added 2026-08-22 at commit time — the claim above is marked
> `[superseded]` and the reasoning it supported is RESTATED, not the decision.**
> Check G blocked the commit on it: `a_c_y = 0` [superseded] is the **aux companion's** value
> (deliberately so, adjudicated §1.-55 — a gap-space belief VAR must not wire a
> mean-reverting demand gap in place of a permanent income level), while the
> **compiled live model has `a_c_y = 1`** (`au_pac.mod:3994`), multiplying a
> different object: de-drifted POTENTIAL output
> `(ln_QN_cyc − ln_QN_g − phi_fo*w_qn_m*ln_QN_m_cyc)/norm_c_inc`. Writing "per
> production" attributed the aux spec's value to the live model — **the §1.-90
> object-mismatch class recurring inside this very rule**, caught by the guard
> rather than by me. The decision (no direct `AU_Y_GAP` target loading) stands, on
> the corrected reason: the twin's aggregate gap is NOT the live base. **NEW SCOPE
> ITEM for the next port attempt**: production's own companion *structurally
> cannot* carry that base (no potential-output state), but the twin CAN since
> §1.-76 gave it `AU_YSTAR_L` — so the income base is a candidate the twin can hold
> and production's belief VAR cannot. Carried into
> `research/sessions_archive/NEXT_SESSION_dd_twin_scale_hygiene.md`.

* **Target weights imposed with citation, companion-space** (the /100 bridge folded into
  the coefficient exactly as the existing `a_c_i`, documented at the equation):
  `a_c_pi` = live `a_c_pi`/100 (READ; live +1.1455847255369929, `au_pac.mod` A2 STAGE 2
  pair of `a_c_i`); `a_c_yh` = live 1.0 (fraction→fraction, no bridge).
* **The ported yh law**: `AU_YH_RATIO = rho_yh_aux*AU_YH_RATIO(-1)
  + a_yh_y*w_qn_c_sum*AU_Y_GAP(-1) + a_yh_u*(AU_U_GAP(-1)/100) + res_AU_YH_RATIO`, with
  `rho_yh_aux`/`a_yh_y`/`a_yh_u` READ from `model_object.json` (0.7837/0.12/−0.07 at
  writing) and `w_qn_c_sum` = w_qn_m+w_qn_nm+w_qn_nmk+w_qn_dw READ (≈0.9787 at writing).
  **Two recorded simplifications, disclosed not hidden**: (i) production's four
  industry-gap drivers collapse to the aggregate `AU_Y_GAP` at their summed weight (the
  twin is aggregate; a per-industry port is impossible by construction); (ii) the state is
  a DETERMINISTIC belief filter in the twin (`res_AU_YH_RATIO` ≡ 0; production's
  `eps_var_yh` has no twin observable). Initial condition 0 at panel start; with
  ρ = 0.7837 the burn-in to `rangePAC` (~12 quarters) decays it below 6e-2 of any initial
  displacement — disclosed in the block report.
* **Units, per the two-class doctrine**: `AU_PI_GAP` %/q percent class (same class as
  `AU_I_GAP` — `a_c_pi` companion-space, bridge inside the coefficient, VISIBLE in the
  comment); `AU_Y_GAP` fraction (matches `a_yh_y`'s production operand class — no
  bridge); `AU_U_GAP` pp → **visible /100** against fraction-class `a_yh_u`.
* **Named debt (the third-outcome rule)**: `a_c_PAYG` (−0.2387 companion-space) has no
  constructible `tau_PAYG_gap` on the bridge — recorded as a migration debt, NOT wired at
  an invented weight and NOT silently dropped from the record.
* **Grow-vs-justify record (R-B2)**: the remaining production companion states (industry
  gaps, `ibar`, `pi_m`, `piQ`, …) are NOT added this session — the pilot carries exactly
  the states production's TARGET loads (plus the yh drivers); the justification is the
  per-block record this rule constitutes. Further growth is a rollout-session decision.
* **The joint-model splice, production's own**: the perceived AR laws for
  `PI_GAP`/`Y_GAP`/`U_GAP` exist ONLY in the estimation unit (parameterize h; never
  cherrypicked — realized laws come from the policy/supply/prices blocks). The
  `AU_YH_RATIO` equation IS cherrypicked (production's insulated one-way design: the
  belief state reads realized gaps, feeds the target; it has no competing realized law).
* Estimation ranges become DERIVED (jointly-finite dates) — the supply-derived gap
  series end 2025Q4 while the panel ends 2026Q1 (the README range-mask trap).
* `pilot_gate` WALL 6's consumption row extends to the two new kind-ll components
  (component3/component4) — the wall grows WITH the surface it guards, same wall value,
  same inline negative control.

## The I(1)-idiom verdict this pilot must state (R-B2's design question)

The grown state set is measured for trend content as part of K2: if every NEW member is
stationary (the expectation), the recorded verdict is **"the I(1) question for
consumption resolves to the EXISTING §1.-71 kind-dd growth member; no new trending state
is required; the `{c_star, c_bel}` pair idiom remains the recorded answer for blocks
whose companions genuinely need a trending member (trade's wdr is the standing
candidate)"** — a measured narrowing, not a dodge. If any new member turns out to carry
trend (its perceived-AR residual drifts), THAT is the R0-class hazard live, and K6 is
the wall that catches it.

## Kill ladder (Phase-0 style; each K names its failure signature)

* **K1 compile** — the 4-component target / 6-member companion passes the preprocessor.
  Signatures: the components-only refusal; the §1.-73/-78 subtraction-shape abort.
* **K2 mint** — h finite over all 6 members; the dd component's h loads the GROWTH
  state; GN scalar consistent with the {ec, ar, β} formula (companion-independence).
* **K3 host NLS non-degenerate** — the §1.-71 recorded signature is the kill (AR ≈ 1,
  R² < 0); require ec ∈ (0,1), R² > 0.
* **K4 WALL 6** — all three kind-ll components materially loaded (contribution units,
  wall 1e-3 unchanged); the inline zero-weight control still comes out FALSE.
* **K5 joint model** — compiles; `PILOT GATE: ALL PASS` (baseline replication with the
  filtered `AU_YH_RATIO` inverting at res ≈ 0).
* **K6 stability** — no R0-class blow-up: `tot_parking` under the RULED §1.-88 criterion
  (T_valid does not collapse; T2/T3 stay evaluated); parity-2 walls hold unwidened.
* **K7 PF/MCE** — `build_joint_mce`/`build_joint_pf` regenerate on the grown host
  (the transform strips `pe_*` terms generically — this is its first >2-component
  test); `PF PHASE-0: PASS`; `PF PHASE-2: PASS` (LEG C < 1e-3, the sole wall,
  unwidened; PESTAR re-derived ONCE at 2T = 400 on the changed model, per doctrine;
  `pf_solve_ramp` at every formerly-cold solve).

**KILL** = any K failing for a cause attributable to the grown companion (a harness
defect is fixed and recorded instead, per the standing restate-don't-widen discipline).
On kill: revert to the 2-member companion, record Design III as consumption's fallback
per R-B2, stop, report.

## Predictions (falsifiable, recorded not re-scored if wrong)

* **P-A**: parity-1 (backward R0) consumption magnitude share of certified RISES from
  §1.-88's 71.55% (the expectation gains the dominant income state). Direction only —
  whether it lands inside the provisional 1e-2 R0 wall is genuinely open, and an
  overshoot past certified is a valid, disclosable outcome.
* **P-B**: §6.2 twin-PF consumption share of certified R1 rises from §1.-88's ~37.5%
  (−0.1974% vs −0.5267%); the fwd/bwd ratio moves toward ll's 0.7239. Direction only.
* **P-C**: all eight §6.2 sign legs + `fx_ok` continue to hold; §6.3 E2a/E2b/E3 walls
  continue to pass.
* **P-D** (comparators, warnings only): E2 TR share stays in the family neighbourhood
  (production 0.57/0.53, FR-BDF "about half"; twin 0.62/0.62 before).

## What must HOLD (a failure is a regression — stop, report, never tune)

`PILOT GATE: ALL PASS`; parity 1 signs + `fx_ok`; parity 2 `ALL WALLS PASS` (ruled
criterion, drift control fires); parity 3 `WALLS PASS`; `CUTOVER: ALL WALLS PASS`;
PF0 bit-exact; PF2 LEG C < 1e-3; §6.3 walls; §6.5 W1/W3a–c; every negative control
fires. No wall is widened; no coefficient is tuned toward parity; the provisional
5e-2/1e-2 walls stay provisional (stage-6 ratification).

## What is EXPECTED to move (disclosed in the before/after, never a stop)

Consumption's estimated host speeds (ec/AR — the target object changed); the minted
h-vector (6 members now); parity-1 and §6.2 consumption magnitudes (P-A/P-B); PESTAR
(re-derived on the changed model); LEG C's number (must stay < 1e-3); the horizon
disclosure; W2/W3e reversion ratios. Downstream block ESTIMATES must NOT move (their
data is untouched) — a moved non-consumption estimate is a harness finding to chase.

## The battery (order; before/ archived first)

`run_pilot` (bridge → mints → all blocks → `build_joint` → `pilot_gate` → parity
1/2/3 + cutover + host probe) → `build_joint_pf` + `build_joint_mce` →
`pf_phase0_probe` → `pf_phase2_probe` → `pf_monetary_irf` → `pf_e2_e3` →
`pf_gates_twin`. `pf_blip_probe` NOT re-run (pinned §1.-85 attribution). Judged by
report tokens only; MATLAB exit codes are never the verdict.

## Verdict

`STATE PORT (consumption pilot): PASS — <K-ladder green, predictions scored>` or
`KILLED AT K<n> — <signature>` or `STOPPED — <regression>`, recorded in FINDINGS.md
with the before/after table.

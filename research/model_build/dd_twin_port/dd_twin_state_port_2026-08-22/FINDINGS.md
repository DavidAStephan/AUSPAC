# FINDINGS — stage-3 state port, session 1: the consumption pilot — **KILLED AT K6, REVERTED**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89/§1.-90 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-90. Executes the first build step under the checkpoint-B rulings
(R-B1/R-B2, `research/model_build/dd_twin_port/dd_twin_checkpoint_b_2026-08-22/DECISION_MEMO.md`); rule
pre-registered in `DECISION_RULE.md` (this folder) before any run. Production
untouched; R6 holds; downstream contamination excluded by measurement (every
non-consumption block estimate reproduced bit-identically — only run stamps moved).

**Session verdict: `STATE PORT (consumption pilot): KILLED AT K6 — the permanent-ToT
shocked path loses backward solvability (Newton death @Q312 < T_ec = 346) under the
PV-anchored port; reverted to the §1.-88 state per the pre-registered kill clause.`**
The kill is recorded with its full evidence because what died is NOT the design and
NOT the machinery — K1–K5 all passed — but the interaction of the new pro-cyclical
income channel with the twin's **named, unpaid NAIRU debt** (§1.-76) on permanent
commodity paths. The sequencing question this raises is the principal's (§5 below).

## §1 — Two attempts, both measured

| | attempt 1: raw loading | attempt 2: PV-anchored | §1.-88 baseline |
|---|---|---|---|
| target yh loading | `a_c_yh` = **1.0** (raw state) | `a_c_pv_yh` = **0.0862** (+ Y_GAP 0.0285, U_GAP −4.58e-4) | no yh channel |
| K1 compile / K2 mint / K3 NLS | PASS / PASS / PASS (ec 0.1146) | PASS / PASS / PASS (ec 0.1293, AR −0.0985) | — |
| K4 WALL 6 (3 ll components) | PASS (ratios 6.18 / 0.235 / 2.19) | PASS (`PILOT GATE: ALL PASS`) | 1 ll component |
| K5 pilot gate | ALL PASS | **ALL PASS** | ALL PASS |
| parity 1 consumption (% of certified −0.7276%) | **289.8% @Q60** — runaway | **84.79% @Q31** (−0.6170%) | 71.55% @Q25 |
| parity 1 signs + fx_ok | (superseded) | **all 8 signs + fx_ok PASS** | all pass |
| K6 tot_parking | T_valid **Q79** (shares fire); T6 9.493e-3 FAIL; cutover C1 **broken** (10y falls −0.167 @Q60) | no-shock probe unchanged (520→400, same as §1.-88); **SHOCKED path Newton death @Q312** — script crashed, T2/T3 unevaluable | ALL WALLS PASS, T_valid Q400 |
| K7 PF half | not reached | not reached | PASS |

Evidence: `attempt1_raw_yh/`, `attempt2_pv_anchor/` (reports + the Newton-death log
excerpt), `before/` (the §1.-88 reference battery).

## §2 — Attempt 1: the §1.-49 object-mismatch class, again, caught by the battery

The decision rule read `a_c_yh = 1.0` off `dynare/aux/aux_consumption.mod` (the
companion-space spec) and loaded the RAW filtered state with it. **The live model does
not do that**: `au_pac.mod:2140` carries `yh*a_c_yh + a_c_yh*a_c_pv*(pv_yh − yh)` with
`a_c_pv` = 1 — i.e. `a_c_yh*pv_yh`, the **forward PV anchor** (:2755), whose backward
belief-companion literal (:2753) loads `yh_ratio_hat` at **0.1534**. The raw form wired
a ~12× overweighted persistent state into a realized-gap feedback loop
(C↓ → Y_GAP↓ → yh↓ → target↓ → C↓), and the battery caught every face of it:
consumption 289.8% of certified with the peak pushed to Q60, `T_valid` collapsing
Q400 → Q79 under the ruled criterion, T6 failing at 9.493e-3, and the §11.1 ruled
property breaking (the 10y FALLS on a tightening, −0.167 %/q @Q60 — the Taylor rule
cutting into the endogenous long slump dominates the EH sum). Recorded, not re-scored;
the aux file's companion-space encoding is the belief-VAR's internal object, not the
live target's loading — **the compiled model is authoritative and the prose (or the
aux spec) never is: this rule now has one more measured instance.**

## §3 — Attempt 2: the PV-anchor restatement — everything passes except the shocked-path horizon

The restatement is production's own device in twin space, per the companion-space
pinning doctrine: `w' = (1−β)·e_yh'(I−βF)⁻¹` derived from the TWIN's estimated
companion over `[AU_YH_RATIO, AU_Y_GAP, AU_U_GAP]` (the I_GAP/PI_GAP/trend rows of the
pv vector are exactly zero — the yh law never reaches them), giving
`a_c_pv_yh` = 0.0862 against production's own-companion 0.1534 (comparator — different
companions, same construction). What it bought, measured:

* **K1–K5 all PASS**: the 6-member companion mints finite h over every member, the dd
  component loads the growth state, the host NLS is non-degenerate, WALL 6 reads all
  three kind-ll components materially loaded, and `PILOT GATE: ALL PASS` — the
  composite-target machinery handles a 6-member/6-component block end to end. **The
  Design II machinery is NOT what failed.**
* **Parity 1 consumption moved 71.55% → 84.79% of certified** (−0.5206 → −0.6170% vs
  −0.7276%), with all eight signs and `fx_ok` holding — prediction P-A confirmed in
  direction without overshoot. The relative peak miss halved (0.2845 → 0.1521). ⚠ The
  response is more persistent (peak Q25 → Q31; the report's reverts-by-Q60 line reads
  2.34e-01 vs peak 6.17e-01, previously 1.30e-01 vs 5.21e-01) — the income channel
  adds persistence exactly as production's does.
* **K6 failed on the SHOCKED path**: the +10% permanent commodity simulation dies at
  Q312 (backward Newton, surfacing through Dynare 7.0's documented
  `dynamic_backward_model_for_simulation` crash path), against `T_ec` = 346 quarters
  the mining EC needs. The no-shock probe ladder is UNCHANGED from §1.-88 (520 fails
  @457 → falls back to 400). T2/T3 therefore cannot be evaluated → K6's letter fails
  → the pre-registered kill clause fires.

**Attribution** (measured chain, `[stated]` pieces + one `[inferred]` link): the
commodity boom opens a persistent positive Y_GAP whose slack counterpart is the KNOWN
diverging NAIRU symptom (§1.-82: T6's slack gap −0.132pp @Q346 and widening — the
non-structural NAIRU cannot re-anchor trend employment after a permanent shock). The
new channel integrates exactly that gap (`yh` = 0.54×Y_GAP long-run at the ported
law) and feeds it back into demand at +0.086 — pro-cyclical amplification riding an
already-divergent path. At failure the dumped state shows the nominal side heating
(`AU_I_GAP` 3.27 %/q, `AU_I10Y_GAP` 1.68). That the amplification is the marginal
difference is `[stated]` (identical model minus the channel solves the same path
through Q346 at §1.-88); that the NAIRU divergence is the substrate is `[inferred]`
from the §1.-82 T6 diagnosis — a targeted probe (the same shocked path with
`u_star_gap` re-anchored) would make it `[stated]` and belongs to stage 5.

## §4 — What else the pilot settled

* **The I(1)-idiom question (R-B2) is answered by measurement, narrowly**: every state
  the consumption port needs is STATIONARY (gaps and a mean-reverting log-ratio), so
  the question resolves to the existing §1.-71 kind-dd growth member. The
  `{c_star, c_bel}` pair idiom remains the recorded answer for blocks whose companions
  genuinely need a trending member — trade's wdr is the standing candidate. No new
  trending state entered any companion this session.
* **`a_c_PAYG` named debt recorded**: no constructible `tau_PAYG_gap` on the bridge;
  not wired at an invented weight.
* **Harness findings** (each recorded, none silently fixed):
  1. `pilot_gate.m`/`twin_baseline.m` carry HARDCODED `pe_*` evaluate lists — a grown
     component set dies at `calibrateresiduals` until they are extended (hit at
     attempt 1, fixed for the attempts, reverted with the kill — the rollout sessions
     will hit it again and should factor the list).
  2. **`tot_parking` probes solvability on the NO-SHOCK path only** (`[520 400 300
     240]` ladder) and then assumes the SHOCKED path solves the derived horizon — a
     shocked-path Newton death crashes the script through Dynare's broken
     failure-reporting path instead of going UNAVAILABLE. A wall-machinery gap,
     recorded for the principal; fixing it is a wall change and was not done
     mid-session.
  3. `dd_twin/probes/run_pf_battery.m` (new, kept): the PF half of the battery in the
     ladder order as one runner.
* Attempt-2 downstream invariance held exactly as the rule required: every other
  block's estimates bit-identical.

## §5 — The revert, and the state left behind

Per the kill clause: all tracked `dd_twin/` sources and artefacts reverted to the
§1.-88 state (`git checkout`), and the FULL pipeline re-run on the reverted sources so
the runtime artefacts (`dbase_updated`, build dirs, compiled joint) are regenerated
consistently and the green tokens are re-verified LIVE, not trusted from archive (a
gate report is not proof the gate ran). Restore-run verification: see the token table
appended below. PF probe/exhibit reports were never invalidated (the PF/MCE joint
variants were not regenerated before the kill) and stand at their §1.-88 vintage.

## §6 — Options for the principal (presented, not ruled — the §1.-87 pattern)

The kill leaves stage 3's consumption port BLOCKED, with the blocker measured and
priced. Options:

* **A (recommended): sequence the stage-5 NAIRU-debt adjudication BEFORE the
  consumption state port.** The kill substrate is the §1.-76 debt's live symptom; this
  session strengthens its "pay" case exactly as the roadmap anticipated a red exhibit
  would. A structural (or better-anchored) NAIRU plausibly removes the divergence the
  new channel amplifies — and the 84.79% parity result shows what the port buys once
  the substrate holds. The targeted probe from §3 (re-anchored `u_star_gap` on the
  same shocked path) is the cheap first measurement of stage 5's memo.
* **B: re-rule K6's letter for stage-3 pilots** — accept T2/T3 UNAVAILABLE during the
  port (the §1.-77 machinery exists for exactly this state), trading permanent-shock
  wall coverage for the measured monetary-parity gain. Requires the `tot_parking`
  shocked-path-solvability harness extension (§4.2) either way, so the walls degrade
  gracefully instead of crashing.
* **C: damp or re-lag the yh channel below production's construction** — NOT
  recommended: it would be tuning a ported spec away from the compiled model to make a
  wall pass.
* **D: Design III fallback for consumption** (the ruled standing fallback) — gives up
  the state port's measured gain; nothing in this session indicts Design II itself,
  so this is the option of last resort.

Either way the harness extension (§4.2) and the `pe_*`-list factoring (§4.1) are
worth doing before the next attempt.

## Restore-run verification (appended after the re-run)

The full pipeline re-run on the reverted sources reproduces the §1.-88 battery
**content-identically (only run stamps differ)** — verified by diff against the
`before/` archive, not by trusting tokens:

| report | restore run | vs §1.-88 `before/` |
|---|---|---|
| pilot_gate | `PILOT GATE: ALL PASS` | identical ex stamps |
| monetary_irf | `WALLS MISS — EXPECTED, ATTRIBUTED` (cons 71.55%) | identical ex stamps |
| tot_parking | `ALL WALLS PASS` (T_valid Q400, control fires) | identical ex stamps |
| govt_shock | `WALLS PASS — crowding-out attributed` | identical ex stamps |
| cutover_package | `ALL WALLS PASS` | identical ex stamps |

PF probe/exhibit reports stand at their §1.-88 vintage (never invalidated — the
PF/MCE joint variants were not regenerated before the kill fired). The tree is left
dirty for the human: `research/` evidence + this folder, the §1.-89/§1.-90 register
and roadmap edits, `dd_twin/probes/run_pf_battery.m` (new), and restore-run stamp
drift in the tracked twin reports.

# NEXT SESSION — dd-twin ROADMAP TO CUTOVER (multi-session driver; §1.-85 baseline)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**What this file is.** The standing driver for finishing the dd/PF migration. It covers
everything left between "the twin has a certified forward regime" (§1.-85) and "production
is cut over". It is designed to be re-used: **each session, work the FIRST stage in the
ledger not marked DONE**, then update the ledger line with the register entry that closed
it. One stage — usually one sub-item — per session; the staging discipline (§1.-78's
lesson) applies at roadmap scale too.

**How to invoke:** "read and implement research/NEXT_SESSION_dd_twin_roadmap.md" — the
§1.-83..85 delegation continued. Delegated-implement freely inside a stage; the ⛔ PRINCIPAL
CHECKPOINT items are different: there the session's deliverable is a decision memo and a
STOP — present the evidence and the options, take no ruling silently.

**Read first, in order:** register §1.-85 (and the [dd-twin] chain §1.-68..84 as needed);
`dd_twin/README.md` (top-to-bottom once per fresh context — it is the trap ledger);
`research/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md` (the ratified plan this roadmap
executes); the FINDINGS of whichever stage was last worked. Memory:
`project_dd_twin_leg_c_horizon_2026_08_21` and neighbours.

---

## Hard rules — unchanged, restated once so no stage can shed them

Production untouched and authoritative until cutover (§1.-68); R6 holds everywhere — a PF
path certifies EXISTENCE only, never parity or uniqueness; no pin, battery item or
conformance verdict may cite one where a stochastic object exists. NEVER
commit/push/branch/stash — the human commits. One change at a time, measured; decision
rule pre-registered in `research/<topic>_<date>/` BEFORE each run and not edited after.
Every new wall needs a visible-failing negative control. Comparator bands WARN, gate walls
BLOCK (2026-08-18 ruling). Claims `[stated]`/`[inferred]`/`[assumed-absent]`. Register
entry per session, memory updated, this file's ledger updated.

## THE LEDGER (update in place; newest state wins)

| stage | status | closed by |
|---|---|---|
| 1. PF parity exhibits (§6.2 / §6.3 / PF-§6.5) | **DONE** | §1.-86 (2026-08-21) — §6.2 MEASURED (misses attributed to the absent belief layer, feeds stage 3); §6.3 ALL WALLS PASS; §6.5 machinery PASS, reversion walls outlasted by T_ec (stage-6 wall-design note). ⚠ New stage-3 scope item: the MCE transform covers PAC hosts only — the 10y/FX do not anticipate (E3 measured). |
| 2. ⛔ Checkpoint A: three stacked rulings | **DONE + EXECUTED** | Ruled at §1.-87; **executed at §1.-88** (2026-08-22): trend-ON default live (3rd-decimal re-baseline only), ruled T_valid criterion live (Q400, control fires, T2/T3 preserved), ladder report-only (LEG C sole wall, 1.151e-04). Full battery green-or-attributed; before/after in `research/dd_twin_trend_flip_2026-08-22/`. New standing machinery: `pf_solve_ramp` (cold flat guesses DIVERGE trend-ON — measured). |
| 3. Belief-layer state port (⛔ Checkpoint B gates the build) | **RULED at §1.-89**; kill LIFTED at §1.-95. **Session 1 (consumption) DONE** — backward parity 71.55 → **84.79 %**, twin-PF **37.4 → 46.1 %** (P-B confirmed). **Session 2 (`ih`, dwelling) DONE at §1.-96** — full K-ladder green first attempt (WALL 12 at exact machine zero, WALL 6 ratio 1.882, K6 `T_shk` 346, K7 `PF PHASE-2: PASS`), zero downstream contamination; the one live constructible leg (`a_ih_hd` on `hd_gap`) ported, `a_ih_ph`/`a_ih_pnew` disclosed absent for want of a house-price index and an IH deflator. ⚠ **P-A REFUTED**: the monetary dwelling leg moved only 31.24 → 31.47 %, because scarcity is a slow negative feedback that OFFSETS a tightening — the port's value is a channel that did not exist (`hd_channel_probe`: +0.123 pp on a population shock against **exactly 0** with the loading zeroed). **REMAINING: `ib_nm`, `pQ_nm`, `n_nm`, trade, then the ruled R-B3(a) financial/FX probe.** ⚠ Per block, read the LIVE target's loadings from `au_pac.mod` — `ih`'s rate/inflation/slack legs are all ZERO, so a composite built by analogy with consumption would declare the wrong states. | sessions 1–2: §1.-95, §1.-96 |
| 4. Estimation in the twin's own space (scoping §7) | OPEN | — |
| 5. Debts: pay-vs-disclose adjudication (⛔) then the payable ones | **RULED at §1.-91**; **D5 PAID at §1.-94** (the generalised scale-hygiene pass: `S_max` 2.73e+08 → 2.73e+05, 0 of 162 above the typed 1e-9, `T_valid` 400 → 520). **D1-NAIRU** stays unpaid ECONOMICS, re-sized under the live port (Y_GAP +5.8 %, U_GAP −4.54 pp at Q346 from +10 % pcom — a comparator, not a wall). **D2/D4** ride the ruled R-B3(a) probe at stage 3's financial/FX step. **D3** disclosed, and it bounds the §1.-94 fix to ~Q460. **D6** at the next production touch. **NEW at §1.-95**: the PF stopping rule normalises by `max|endo|` while the correctness test normalises per equation (ratio ~87 here), so `TOL_REL` = 1e-12 leaves ~12 % margin on the tightest §6.3 solve; a per-equation stopping rule is the principled answer and `options_.dynatol.f` cannot express one. Named, not fixed. | §1.-94 (D5), §1.-95 (the new one named) |
| 6. Cutover mechanics (scoping §6 tail + §8) | OPEN | — |

Stages 1 and 2 are independent — if a session cannot run MATLAB long enough for stage 1's
exhibits, stage 2's memos are a legitimate alternative. Stage 3 must not start before its
checkpoint; 4 depends on 3 for belief companions but its host/target legs can start after
1; 5's adjudication memo can be drafted any time; 6 is strictly last.

---

## STAGE 1 — the PF parity exhibits (delegable now)

**Detailed brief: `research/NEXT_SESSION_dd_twin_pf_parity.md` — use it as written**
(read-first list, traps, battery tokens including the flipped `PF PHASE-2 PROBE: PASS`).
Summary of scope: (a) §6.2 twin-PF vs ll-R1/R2 monetary 100bp IRF per regime-analogue via
the §1.-66 G1 chain; (b) §6.3 E2 double shock + E3 forward guidance, regime-ranking flips
and no-FG-puzzle shape; (c) PF half of §6.5 — zero-path exact, jumper reversion,
permanent-shock I(1) parking (LEG C already is the horizon wall; do not duplicate it).

* Run **report-first** against the provisional 5e-2 wall — the wall is ratified at
  cutover (stage 6), so a miss is DISCLOSED, adjudicated per-block, never tuned away.
* The open question stage 1 answers: forward/backward consumption ratio is 0.374 —
  whether twin-PF lands within 5e-2 of ll's forward regimes is genuinely undecided.
* Every forward number carries the §1.-85 horizon disclosure (~1.2e-04 relative) and R6.
* **Exit criterion**: all three exhibit sets measured with pre-registered rules, register
  entries written, misses (if any) disclosed with per-block adjudication — NOT necessarily
  all green. A red exhibit is a stage-1 finding that feeds stage 2/5, not a blocker to
  marking stage 1 DONE.

## STAGE 2 — ⛔ PRINCIPAL CHECKPOINT A: the three stacked rulings

Deliverable: **one decision memo per ruling** (`research/<topic>_<date>/DECISION_MEMO.md`),
each with the evidence already on file, the options, the cost of each option, and a
recommendation — then STOP and ask. No ruling is taken by a delegate. The three:

1. **`opts.trend` default flip** (§1.-84(8)): the recorded blocker (nominal spiral) is
   GONE; the cost is that the flip re-baselines EVERY gate and parity wall at once. If
   ruled ON: execute as its own session — full twin battery re-run, every wall re-read,
   one deliberate pass, before/after published (the §1.-82(17) prohibition pattern).
2. **The fine-partition `T_valid` wall redesign** (§1.-84(5)): fine Q59 vs coarse Q520;
   the [0.5×,2×] band grazes mining's settled 2.01× transition. Candidates: band on the
   PARKED share, or exit-without-settling. Whatever is ruled, T2/T3 availability at the
   fine horizon must be re-read under the new criterion, and the new wall needs its
   visible-failing negative control.
3. **The ladder-criterion restatement** (§1.-85(4), new): monotone-|steps| tests |·| of a
   signed, repeatedly-stalling object (stalls measured at rungs 100 and 180). Candidates:
   a signed-error criterion, or an error-vs-reference envelope. Note in the memo: LEG C's
   own G3 form does not have the defect and now passes — the ladder is belt-and-braces,
   so "retire it to report-only" is a legitimate option to present.

## STAGE 3 — the belief-layer STATE port (the known hard part, scoping §4 block 6 + §5)

**⛔ CHECKPOINT B first, no build before it**: the design ratification the scoping doc
requires. The memo largely exists — assemble scoping §5 + `dd_twin/blocks/`
`step5_belief_layer_report.txt` (Design II composite targets reproduce production's
forward transmission at bit level on production's OWN companions; mining is the control)
— present II (recommended) vs I (mutes the forward monetary channel — measured, NOT
recommended) vs III (hand-rolled carryover fallback), and STOP.

What step 5 did NOT close, which is this stage's actual work once ratified:

* **The STATE question.** The twin's blocks run 2–4-state reduced companions fitted on
  bridge data; production's insulated 23-state gap-space belief VARs (`esat_consumption`
  class) have no twin counterpart. `yh_ratio_hat` alone is 54.6% of consumption's
  expectation and has no twin state (§1.-72, unchanged). The port must either grow the
  states in the twin or justify the reduced companion per block, measured.
* **The I(1)-state idiom**: how a trending state enters a `var_model` companion — the old
  R0 blow-up (belief companion on trending states) lives exactly here; the
  `{c_star, c_bel}` cointegrated-pair idiom from the dd mint is the candidate answer.
  Pilot it on consumption with Phase-0-style kill criteria before any rollout.
* **Partial adoption is legitimate** (the `c_hat` wealth/income seam legs may stay outside
  the declared target) — but it must be a per-block recorded decision, not drift.
* Roll block-by-block in the scoping §4 order, each with its parity exercise; the
  insulation property survives by construction under Design II (a `var_model` auxiliary
  is a declared block, not the realized live laws) — assert it anyway, per block.
* **Exit criterion**: every live PAC host's expectation runs on a declared in-model
  companion (or a recorded per-block exception), parity exercises re-run, and the
  full-monetary-IRF-per-regime exhibit (scoping §4 row 6) green or disclosed.

## STAGE 4 — estimation in the twin's own space (scoping §7, verbatim doctrine)

Per-estimator migration of the 16 estimators' jobs, recorded in the twin's trail:

* Six PAC hosts → `pac.estimate.nls` — **fix the RNG seed in every script** (annealing is
  stochastic; twin estimates must be reproducible).
* PAC target equations → `dyn_ols`, elasticities IMPOSED, constants estimated (the
  coefficient policy expressed natively: impose targets, estimate speeds, disclose
  calibrations). Trend/ECM companion pairs → `sur`.
* Belief companions (ESAT-BVAR Bayesian refits) STAY CUSTOM — two-step unchanged, minus
  the frozen-literal transplant.
* Values currently imposed as ports get their twin-space estimate or a recorded
  imposition: the unit import elasticity (§1.-78), the Taylor-rule constants read from
  production (§1.-79), and any others surfaced by an imposed-vs-estimated sweep.
* **"Same estimates" means**: numerical identity ONLY for form-invariant objects; host
  speeds change OBJECT (0.1313 vs 0.2006, same order, different thing — disclosed).
  Parity is adjudicated at the IRF/property level, never by forcing coefficient equality.
  Never impose against a significant estimate — the twin's own estimates included.
* **Exit criterion**: every live twin coefficient carries a provenance tag
  (estimated-in-twin / imposed-with-citation / ported-pending), none left silently ported.

## STAGE 5 — the debts: adjudicate, then pay the payable

First a **⛔ pay-vs-disclose memo** covering, at minimum: the non-structural NAIRU
(§1.-76 — gap-identified, circular; T6's ToT slack divergence its live symptom), the weak
rate channels (§1.-79), the nominal-level unit root, the EH joint-expectation debt,
`AU_COE` scale hygiene (§1.-81), and the production-side `au_pac.mod:2489` vs `:2147`
comment contradiction. For each: what it costs at cutover if merely disclosed, what paying
it involves, recommendation. STOP for the ruling. Each debt ruled "pay" then becomes its
own session with its own pre-registered rule. A red stage-1 exhibit traced to a debt
strengthens the "pay" case and belongs in this memo.

## STAGE 6 — cutover (strictly last; scoping §6 tail + §8)

* Freeze the parity record as evidence (never re-run post-cutover).
* ⛔ Principal ratifies the tolerance walls (5e-2/1e-2 provisional) against the measured
  stage-1/3 record — walls ratified against measurement, not fitted to it.
* Swap to the post-cutover gate list as written in scoping §6: backward-R0 stability
  (max|eig| + reversion), PF gates, `fx_ok` in all regime-analogues, SANE + nominal
  walls, GN identity, unit-class bridge visibility; **retire** Tier-3 Leg A and the
  frozen-literal drift class (the splice they guard stops existing); **accept and
  document** the R1/R2 BK certificate loss (§1.-68) anchored to the last certified ll
  vintage.
* Re-point the consumer-side python checks (appendix bijections, zero-loaded ratchet,
  target-convention ratchet, Check N's collapsed question) at the twin's model object.
* The RDP migration/cutover rewrite — scheduled here, not before (scoping §8).
* **Exit criterion**: production's role handed over in one recorded register entry, with
  the ll model archived as the certified reference vintage.

---

## Standing traps (the cross-stage set; README has the full ledger)

* Judge every PF/native run by its report TOKEN — MATLAB segfaults at teardown (§1.-66);
  the exit code is never the verdict. A gate report is not proof the gate ran; re-run
  anything whose provenance you cannot date.
* PIN `dynatol` on every solve (`dynare()` returns a fresh `options_`); it is ABSOLUTE
  and the twin spans 1e5..1e-4 in one vector — the RELATIVE residual is the correctness
  test. PESTAR: derived ONCE at the longest reachable horizon (currently 2T = 400), held
  fixed everywhere; per-run derivation measured 10× the wrong way.
* Probes compile the joint model themselves; `tot_parking` does NOT — compile
  `consumption_joint` first when standalone. Never `run()` twin scripts — call BY NAME
  with CWD = `dd_twin/model/`.
* The /1000 bridge ($bn stocks, $m flows) — write it VISIBLY, every time.
* Read shares at LAUNCH, never terminal — and the trap applies to PREDICTIONS
  (§1.-84's REST case) and to walls evaluated on late windows (§1.-83's T6 case).
* Battery tokens before reading any baseline: `PILOT GATE: ALL PASS`, `PARITY 2 ... ALL
  WALLS PASS`, `CUTOVER ... ALL WALLS PASS`, the probe `MEASURED` tokens,
  `PF BLIP PROBE: MEASURED — M`, `PF PHASE-2 PROBE: PASS` (a FAIL here is a regression —
  stop the session on it).
* A restated control is restated, NOT widened — and say which instance number it is.
* MATLAB is not on PATH: `/Applications/MATLAB_R2026a.app/bin/matlab -batch`, generous
  timeouts, background + poll the log.

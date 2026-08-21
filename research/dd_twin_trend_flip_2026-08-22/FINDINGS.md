# FINDINGS — the §1.-87 ruling execution: trend flip + T_valid criterion + ladder retirement

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8bda5eb5 (WORKING TREE DIRTY — §1.-88 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-88. Executes the three ⛔ Checkpoint-A rulings (§1.-87) in one deliberate
pass per `DECISION_RULE.md` (pre-registered before any run; "before" reports archived in
`before/`). Production untouched; R6 holds. **Session verdict: `EXECUTION: COMPLETE` —
all three changes landed, every must-hold held, every negative control fired, and the
re-baseline is a third-decimal event exactly as the rule's §1.-82-P6 prior predicted.**

## The three changes

1. **`twin_baseline` `opts.trend` default → TRUE** (ruling 1). `false` remains the
   sensitivity mode. Every gate/parity/PF path now reads the trended projection.
2. **`tot_parking` verdict `T_valid` → fine partition, EXIT-WITHOUT-SETTLING**
   (ruling 2), settling floor 1e-3 on the late-window mean |dlog share|; legacy
   launch-band values published beside it; NEW negative control = the §1.-82
   `au_pcom_drift` (+0.010012/q) re-injected on `res_AU_PCOM`.
3. **`pf_phase2_probe` walled ladder → REPORT-ONLY** (ruling 3); LEG C's G3 form is
   the sole wall; the okC-OR-okLAD disjunction removed; the disclosure pipeline kept.

## Before/after (before = trend-OFF §1.-86 vintage, archived; after = trend-ON live)

| object | before | after | reading |
|---|---|---|---|
| tot_parking token | ALL WALLS PASS | **ALL WALLS PASS** | T1–T6 all hold trend-ON |
| verdict T_valid | coarse Q520 (launch band) | **Q400, ruled criterion (no share fires; legacy fine Q59 / coarse Q400 published)** | baseline solves to Q400 trend-ON; every band exit settles (late drifts ~6e-06 vs floor 1e-3) |
| T2/T3 availability | evaluated (Q520 ≥ 346) | **evaluated (Q400 ≥ 346)** | the §1.-82 win preserved under the redesigned wall |
| NEW drift control | — | **FIRES: T_valid Q30, mining among firing shares** | the §1.-82 pathology is caught by the ruled criterion |
| PILOT GATE | ALL PASS | **ALL PASS** | history-side, as expected |
| parity 1 (R0 monetary) | MISS-expected; cons 72.30% | MISS-expected; cons **71.55%** | signs all hold; magnitudes move 3rd decimal |
| parity 3 / cutover pkg | PASS / ALL PASS | **PASS / ALL PASS** | |
| PF phase 0 | PASS | **PASS** | PF ≡ backward holds trend-ON |
| PF phase 2 token | PASS | **PASS** | |
| LEG C (sole wall, 1e-3) | 1.183e-04 | **1.151e-04** | horizon insensitivity unchanged by the flip |
| PESTAR | ≈ 0 (stationary baseline) | **nonzero, structured**: g ≈ 5.25e-03/q on every real host (= the derived common trend), ~1.3e-02 on the nominal hosts; PE\* = ec·g/(1−(1−ec)β); fp 16 iters | the §1.-84 theory landing by measurement — the trend sits in a CONSTANT terminal condition, the twin's analogue of ECB-(RE)BASE's trends-outside-the-PV-sums device |
| drift-spread diagnostic | order-1 spreads (no asymptotic drift, trend-OFF §1.-81 era) → ≈0 trend-OFF | **0.16** | a constant terminal condition is correct BY MEASUREMENT trend-ON |
| horizon disclosure | 1.201e-04 rel (ladder extrapolation) | **1.021e-04 rel** | travels with every forward number |
| §6.2 token | WALLS MISS — MEASURED | **WALLS MISS — MEASURED** | all 8 signs + fx_ok hold; misses 0.63–0.97 (consumption −0.1970 → −0.1974%); fwd/bwd ratio 0.3744 → **0.3793**; the belief-layer attribution unchanged — still stage 3's case |
| §6.3 token | ALL WALLS PASS | **ALL WALLS PASS** | TR shares 0.62/0.62 unchanged (prod 0.57/0.53, FR-BDF ~half); E3 no-puzzle 1.037/1.049; anticipation pair 0.000e+00 vs 9.805e-02% |
| §6.5 token | WALLS MISS (mach. pass) | **WALLS MISS (mach. pass)** | W1 restated PASS 2.845e-14; W3a–c exact; W3d 0.9948 vs 0.9949; W2 import host 1.635e-02 → **1.363e-02** (still 1.4× the 1e-2 wall); W3e misses 4 hosts → **2** (HH_COR 0.218, W 0.138) — trend-ON IMPROVES permanent-shock reversion; attribution unchanged (T_ec = 346 outlasts Q190) |

## The staged attribution stayed pinned — baseline AND horizons

The §1.-87 flip must not silently re-baseline a pinned record, so the phase-2 staged
attribution now runs on an explicit trend-OFF baseline with its own trend-OFF PESTAR
(the §1.-85 configuration reproduced): **row 5 reads LEG C 8.137e-03 — §1.-85's
published number exactly.** ⚠ Disclosed, not re-scored: **row 1 ("§1.-80 settings,
typed 1e-9") CONVERGED this run** (abs residual 3.492e-10 landed under the typed wall)
— the §1.-81-documented ULP coin flip, live: at T = 160 the typed 1e-9 sits at 0.54 ULP
of AU_COE's scale and which side the rounding lands is luck. The row's historical
meaning ("reproduces §1.-80's failure") is a statement about the WALL's invalidity,
which this flip demonstrates from the other side.

## Harness findings (each measured, recorded in-script)

* ⚠⚠⚠ **A cold flat launch-level guess DIVERGES under the trend-ON default at T = 200**
  (relres Inf at maxit 500 — outside Newton's basin; the trended solution is ~2.7× the
  launch level by Q200 and sim1 has no line search), while the same guess at T = 50
  converges in 7 iterations and every 50-quarter grow-continued rung after it in 7–8.
  **New `model/pf_solve_ramp.m`** is the standing answer; used at every formerly-cold
  PF solve. ⚠ A single 200-quarter grow-continuation (T→2T) is ALSO too far — the
  fp's 2T seed and the 2T full solves are ramped as well (≤100-quarter extensions are
  fine, measured: 200→300→400 chains cleanly).
* The `pf_gates_twin` W1 "cold vs warm" pair was RESTATED, not widened (cold is not
  demonstrable on this geometry): two independent guess PROVENANCES (50q ramp vs chain
  via T = 100), agreeing at 2.845e-14. Exhibit maxit-3 negative controls now fire via
  divergence (Inf) rather than early-stop — same visible failure, noted.
* `run_gate_only.m` never added the dd_twin root to the path, so `pilot_gate` died at
  its first `pval` call when invoked through it — a latent harness path bug surfaced
  by this session's invocation route (run_parity.m always had `addpath(root)`); fixed.
* The battery runner must invoke parity/gate scripts through `run_parity.m` /
  `run_gate_only.m` (they compile the joint model first) — the standing "tot_parking
  does NOT compile" trap, hit once and honoured thereafter.

## What did NOT change (the important negative result)

The twin's IRF exercises are near-invariant to the baseline flip (3rd-decimal moves
everywhere), so the trend-ON default costs nothing on the parity record while making
the default projection economically coherent (the family convention: ECB-BASE/MC
trending targets, production's imposed g_y drifts). The §6.2 belief-layer misses are
unmoved — stage 3's priced case is intact.

## Standing state after this session

Battery tokens: PILOT GATE ALL PASS · PARITY 1 MISS-expected · PARITY 2 **ALL WALLS
PASS** (ruled criterion, control fires) · PARITY 3 PASS · CUTOVER ALL PASS · PF
PHASE-0 PASS · **PF PHASE-2 PASS (LEG C sole wall)** · §6.2 MISS-expected · §6.3 ALL
PASS · §6.5 machinery pass, reversion misses attributed. `pf_blip_probe` NOT re-run
(pinned §1.-85 record). Next per the roadmap: **stage 3 — ⛔ Checkpoint B** (the
belief-layer design ratification memo), now including the §1.-86 scope question
(whether the port carries the non-PAC expectation channels — the 10y/FX
non-anticipation finding).

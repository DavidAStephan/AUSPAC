<!-- model-sha1: 430466c6a0cb1aaeb41e5cd30b6ecaa88aac9d49 | written: 2026-11-05 -->
# A fast development loop for AUSPAC (Tier D)

**The principal, 2026-11-05:** "design a super fast/lean way to test model changes. the current process, especially on this mac, take hours to run, which is not conducive to rapid model design/development".

## 1. Where the time goes (measured 2026-11-05, this Mac: 8 GB RAM, 6 cores, swap 2–4.7 GB in use)
**The kernels a design question needs are cheap** (`scratchpad timing.m / timing_pf.m`; one warm session):

| step | cost |
|---|---|
| `matlab -batch` start | 6 s |
| Dynare compile of the joint (unchanged) | 1 s |
| R0 baseline `auspac_baseline(200)` | 12 s |
| one R0 arm, T = 200 / T = 40 | 3.0 s / 0.7 s |
| MCE no-shock solve, T = 200 (from the cached PF setup) | 76 s |
| one MCE arm from that no-shock path | **8 s** (2 Newton iterations) |
| one MCE arm, T = 80 | 4 s |

**The scaffolding around them is not:**

| step (row RX1 today) | wall time |
|---|---|
| fresh clone | 1 min |
| full pilot (12 blocks re-estimated) | 6–8 min |
| recalibration (`run_unconditional`) | 10 min |
| PF gates alone (screen S6) | 15 min |
| row screen total | 28 min |
| landing battery RXL2: pilot 7.5, PF leg 56, class table 26, LR 29 | **2 h 05** |

The PF leg ran 22 min on DB0L2 and 56 min today. The difference is **paging** (8 GB, 2T = 400 stacked solves).

**Diagnosis.** Each battery leg is a separate MATLAB session that recompiles, rebuilds its baselines and re-solves its no-shock paths at 2T = 400. Every design iteration also pays for re-estimation and recalibration it does not need. A design question, "does this edit move the IRFs the way I want, without breaking long-run neutrality?", needs the R0 class panel, the LR arms and sometimes MCE: about 2–3 minutes of kernels.

## 2. The design: separate DESIGN questions from LANDING evidence
- **The landing path is unchanged.** Screen, landing battery and walls: every wall and every token stays, run once per batch (R284).
- **A new Tier D sits below it** and is fast because it skips the scaffolding, never the instrument. It:
  1. **Uses a persistent workspace, not a clone.** `$AUSPAC_DEV_WS` (default `~/AUSPAC_devws`, outside the repo, so no guard or grep sees a second model) is re-synced from the live tree by incremental rsync: 1–2 s.
  2. **Edits the generated joint directly, without the pilot.** A parameter goes in by `DEV_SET="name=value,..."`; an equation by `DEV_PATCH=<script.py>`, applied to the workspace joint with asserted anchors (the `apply_*.py` and IRD `make_fxid_variant.py` idiom). A coefficient the edit should change is set explicitly; re-estimation waits for the screen.
  3. **Skips the recalibration.** A stale launch calibration moves LEVELS; the panel is a difference of two simulations (the baseline only warns).
  4. **Runs the existing instruments in R0.** The class table (`CT_REGIMES=R0`, the two-pass normalised class shocks) feeds `class_table_diff.py` against the LIVE record's report. The R0 LR mini (four arms) follows.
  5. **States its limits in its token:** "NOT SCOREABLE: no pilot, no recalibration, R0 only, no PF walls, no examples". It never writes a `.done`.

**Built and measured today (Phase 1): `zsh auspac/run_dev.sh <label>`, 150 s per iteration.**
- **Control** (no edit): 0 sign / 0 band / 0 move over 208 cells; LR 96 PASS, 0 FAIL.
- **A real question** (a `DEV_SET` test edit moving the consumption-deflator persistence from the live 0.6609 to the history's estimate, 0.29; a test value, not the model's): 39 moves. The exchange-rate CPI response gets LARGER (−0.48 → −0.80 %/q), which settles in one iteration that persistence alone cannot fix the pass-through (FINDINGS Addendum C).

## 3. The next phases (designed, not built)
**Phase 2: the forward regimes in Tier D (target ≈ 3 min for R0 + MCE).**
- `DEV_MCE=1`: in ONE session, build the MCE joint from the edited workspace joint (`build_joint_mce.m`), compile, then `pf_exhibit_setup(T/2)` with `PF_SETUP_CACHE=1`.
- Solve the no-shock path ONCE at T = 200 (76 s), then the 5 critical arms (monetary, exchange rate, permanent terms of trade, spending, cost push) from it (8 s each), with the same record-vs-variant subtraction.
- No 2T = 400 ramp, no terminal re-derivation: those are the walls' job, at the screen.
- HY optional, the same way.

**Phase 2b: one warm session for a sequence of edits.** `auspac/dev/dev_server.m` keeps MATLAB, the compiled model and the PF setup alive and reads requests from a directory. That saves start + compile + setup per request (about 30–95 s). A parameter-only request re-solves the no-shock path once and the arms; it never recompiles. Target: about 40 s for an R0 panel, about 2 min with MCE.

**Phase 3: the landing path itself (the battery owed per batch).**
- **(a) One PF setup per battery.** `pf_phase2`, the class table, the LR probe and the gates each rebuild the 2T no-shock paths. A battery-scoped `PF_SETUP_CACHE` keyed by the battery key would let the legs share them. BATTERY_TIERS §5 item 2 found the shared-solves equality impossible for the LR report, so it is re-measured per leg.
- **(b) The machine.** Paging doubles every PF leg on 8 GB. A 32 GB machine, or a cloud runner for T2/T3 (BATTERY_TIERS §1, row DB7.4), takes the landing battery from about 2 h back to the 40-minute floor with no code change. This is the single largest lever on the landing path.
- **(c) Run the battery overnight or on the second machine.** Tier D keeps the day for design.

## 4. The workflow this enables
1. **Tier D** (`run_dev.sh`, 2–3 min): iterate the design: parameter, equation, sign and LR, R0 (MCE at Phase 2).
2. **Tier T0** (R0 probes such as `pt_cp_decomp.py`, `fx_t0.m`): read the mechanism once Tier D says the effect is the one wanted.
3. **Tier S** (`run_screen.sh` in a clone, 30 min): the pilot re-estimates, the recalibration and the PF walls run. Once per candidate row.
4. **Tier T2** (landing battery): once per batch of up to three rows, overnight.

## 5. Limits (stated, not hidden)
- **Tier D cannot see re-estimation.** An edit that changes a block's history or its estimated coefficients (RX1's E1/E2) must set the expected coefficient by hand, or go to the screen.
- **It does not run the PF walls, LEG C, W3e or D3 in MCE/HY.** RX1's D3 kill was MCE-only, so Phase 2's MCE arms matter.
- **Its panel compares against the live record's class-table report.** That report must be on the live model (Check DN's S3 idiom); after a landing it is. A mismatch shows as a non-null control, so run the null control after every landing.

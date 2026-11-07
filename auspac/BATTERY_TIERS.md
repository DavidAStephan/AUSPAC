<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 17fd2eb | written: 2026-10-07 (principal direction: "make sure the test battery is lean") -->
# BATTERY TIERS — what a change owes, measured, and nothing more

**The rule.** Every test costs time on an 8 GB laptop that pages. A change owes the cheapest tier that can falsify it, and the
expensive tiers run once per PHASE, overnight, never per row. Nothing below removes a wall: every tier keeps every correctness
assertion of the legs it runs; a tier is lean by running FEWER LEGS or FEWER ARMS, by not re-solving what the identity key proves
unchanged, and by never re-running a 2-hour exhibit set as a side effect of a guard. (Register rulings R71/R97 on the mini and the
battery per phase stand; this note implements them with measurements.)

## 1. Where the time goes (measured on battery IR6, 2026-10-06, byte-identical model, run stamps in `auspac/IR6_*.log`)

| leg | minutes | what it measures | reads |
|---|---|---|---|
| pilot (`run_pilot.m`: bridge, mint, 12 blocks, joint, pilot gate) | 2 | estimation, identities, WALL 1 history replication, parity exhibits | — |
| `pf_phase0_probe` | 0.5 | PF harness bit-exact at lead 0 | — |
| `pf_phase2_probe` (landing tier) | **18** | the 2T = 400 seed ramp, the terminal fixed point (2 iterations now), LEG C (T vs 2T), the trend-OFF historical seed and the spiral controls S1–S3 | D1 PF, D5 |
| `pf_monetary_irf` | 5.5 | the MCE monetary exhibit, anticipation | D4 |
| `pf_e2_e3`, `pf_gates_auspac` | 3 | PF walls | D5 |
| `hyb_monetary_irf` | 4.6 | HY exhibit, runs A/B/C/D (T = 200/300/400 flat, lead-term variant) | D4, HY |
| export + BGP coherence | 0.5 | model object; three growth-rate walls | guards |
| `class_table_probe` | **10.5** | 12 shocks × 3 regimes at T = 200 | D2, D3 |
| `lr_probe` | **9** | 16 arms × 3 regimes at T = 200 | D0 |
| guard sweep | 0.7 | every guard in `run_guard_sweep.sh` (42 on 2026-10-27) | — |
| **fast battery total** | **≈ 53** | | |
| mini (`run_mini.sh`, 4 arms × 3 regimes) | 4–12 | LR1/LR2/LR3/LR4 one arm each | diagnostic |
| **the 13 example scenarios** [superseded 2026-10-07 by the two tiers below, row DB0.5] (Check SCN S3 forced all on the live model after every landing) | **≈ 128** | two R0 examples with 60 × 2 band draws ≈ 30 min each; `OC_EXAMPLE_HY` 44 min; the rest 2–5 min each | SCN |
| **the LANDING example set** (every `EXAMPLE_*`, bands none; eight on 2026-10-27; Check SCN S3 live class) | **14** (measured 2026-10-07 while paging: R0 27–54 s, MCE 160–357 s, HY 183 s) | the scenario tool tied to the live model (C-EQ/C-CT) | SCN |
| **the PHASE example set** (three `PHASE_EXAMPLE_*_bands`, seven `PHASE_OC_*`; Check SCN S3/S6 record class, regenerated at T3) | **140** (bands 55, optimal control 85; `PHASE_OC_EXAMPLE_HY` alone 46) | the band fan and the optimal-control walls on the record | SCN |
| **full comparator re-run** (84 arms × 3 regimes, 38 batches) | **120–180** | the overlays | hand act |
| recursive forecast evaluation T2 (58 origins × ~5 min) | ≈ 300 | REPORT.md | DB4 |

So a "row" that triggers battery + examples + comparator costs about five hours, of which the battery proper is under one. The
examples and the comparator are the waste, and the phase-2 leg is the battery's long pole.

**Memory.** This machine has 8 GB; at writing swap in use was 1.6 GB with 62 MB free and 195 M swap-outs since boot. PF solves at
2T = 400 page. Before any tier above T1: quit everything else, note `sysctl vm.swapusage` in the log (the mini already prints it), and
if swap-used grows by more than 1 GB during a battery, the time was paging, not solving (memory FB.6). The second machine (workflow
DB7.4) is the real fix.

## 2. The identity key (`auspac/aux/battery_key.py`)

A battery's inputs are not the joint `.mod` alone. The key hashes 191 files: the joint and its `.inc`, the block estimation code, the
bridge and `get_series`, the raw CSV inputs, the baseline and its calibration file, the solvers and builders, the ported reference
inputs, the battery's own instruments and the class bands (no `.mat`: MATLAB stamps a time into every `.mat` header).
- `run_step_fast.sh` computes it first and **refuses to run when a recorded battery has the same key**, printing the tag to cite.
  `BATTERY_FORCE=1` overrides (say why in the register). `BATTERY_CHECK_ONLY=1` answers "is a battery owed?" in a second.
- Every battery records `BATTERY KEY …` in its `.done` and a manifest `auspac/ledger/<TAG>.keyfiles`; `battery_key.py --diff <TAG>`
  names the files that changed since that battery, which is the first line of every prereg's "what this row touches".
- A row whose key is unchanged owes NOTHING from tiers T1–T3 (R97). IR4 and IR6 would both have been refused.

## 3. The tiers

| tier | command | cost | when | what it can and cannot say |
|---|---|---|---|---|
| **D dev loop** (2026-11-05, `research/model_build/programmes/dev_loop_2026-11-05/DESIGN.md`) | `DEV_SET="p=v,..."` / `DEV_PATCH=x.py` `zsh auspac/run_dev.sh <label>` | ≈ 2.5 min (measured: null control 0/208 moves, LR 96 PASS) | every DESIGN iteration: an edit to the generated joint, no clone | R0 class panel vs the live record + the R0 LR mini, in a persistent workspace outside the repo; NO pilot (set changed coefficients by hand), NO recalibration, NO PF walls. Never a `.done`. **`DEV_MCE=1` (Phase 2):** every class shock in R0 (T 200) and MCE (T 100) against the record's cached dev panel, ≈ 3.5–4.5 min; null 0/403; matches the battery's MCE column (median 0 %, p90 3.6 %, 0 sign disagreements) and flags RX1's D3 cell. No HY. `DEV_SWEEP` for parameter sweeps. |
| **T0 diagnosis** | `R0D_* zsh auspac/run_r0_diag.sh`; scratch probes on `M_.params` | 20–60 s | every iteration while building | R0 only; any arm, every variable dumped. Says nothing about MCE/HY or long-run walls. |
| **T1a iteration mini** | `MINI_REGIMES=R0 zsh auspac/run_mini.sh <label>` | ≈ 1 min | each build iteration of a live row | the four LR arms in R0 at T = 200; the probe prints NOT SCOREABLE by design |
| **T1 mini** | `zsh auspac/run_mini.sh <label>` (+ `MINI_ARMS=` for the row's own arm) | 4–12 min | before any claim about a row; before read (a) | LR1–LR4 one arm each, three regimes. Its "healed" list is arms it did not run. Not D0, not D1–D5. |
| **T2 landing battery** | `zsh auspac/run_step_fast.sh <TAG>` | ≈ 53 min (less after §5) | once per PHASE, or once per live row the principal asks to land alone; overnight | every wall, the scoreboard, a `.done` token, the key |
| **T2-x landing exhibits** | the landing example set (§4) + the comparator sentinel (§4) | ≈ 15 + 25 min | with T2 | the scenario tool is tied to the IRFs (C-EQ/C-CT) on the live model; no comparator family moved that was not pre-registered |
| **T3 phase close** | T2 + the PHASE examples (the optimal-control ones CITED where `auspac/scenario/oc_cite.py` allows, R417) + the comparator TRIMMED (`run_t3_comparator.sh <TAG>`: the sentinel, then only the MOVED families in full, the rest CITED in `comparator_provenance.txt`, R417) + `run_step.sh` (record tier) if a record is being sealed | 5–6 h at most; the trims cut it when the phase's rows are local (a phase that moves every family, e.g. one carrying RX1, re-runs everything) | once per phase, covering every row landed since the last close (R417: ONE close for RX1, FS3 and programme IS) | the published artefacts are regenerated on the record, or cited with the test that allows it |

**What never changes:** D0–D5 clauses, every wall, the scoreboard, the sweep, the report-token rule, "judge by mtime". A tier below T2
never writes a `.done`.

## 4. The two exhibit sets, tiered (new)

- **Comparator.** A row re-runs IN FULL only the families its prereg names (`COMPARM_ONLY=` on `run_rerun_ir10.sh`'s batches) and runs
  the **sentinel** (`zsh research/comparators/comparator_overlays_2026-09-29/run_rerun_sentinel.sh <TAG>`: one arm per family × three
  regimes, ≈ 25 min, never merged) for everything else; `python3 …/sentinel_compare.py <TAG>` prints the cells that moved against the
  record. The full 84-arm re-run is a T3 act only.
- **Scenario examples.** Until DB0.5 (2026-10-07) Check SCN S3 forced all 13 on the live model, so a landing cost 2 h of examples. The split (DONE at
  row DB0.5, register §1.-737): the `EXAMPLE_*` specs run with `bands: none` as the **landing set**
  (six until row DB8, seven since 2026-10-09 with `EXAMPLE_policy_rate_MCE_surprise`, register §1.-766; ≈ 20 min: R0 22 s each, MCE/HY 3 min
  each, the surprise sequence about 5) and S3 requires them on the live model; the band-bearing versions become
  `PHASE_EXAMPLE_*_bands.json` and the seven `OC_EXAMPLE_*` become `PHASE_OC_*.json`, which S3 requires on the RECORD battery's model
  (regenerated at T3; the anchor is the `mod_sha1` of the newest `.done` whose `BATTERY TIER` is close or record, so run the T3 battery
  with `BATTERY_TIER=close`; a landing-tier token never moves it). **When the live identity key equals a landing battery's (R97: no battery owed), the close is sealed BY CITATION:**
  `python3 auspac/aux/seal_phase_close.py <TAG> <CITED_TAG> <register entry>` asserts the identity, refuses otherwise, and writes a close token that
  cites the landing battery and measures nothing (ruling R239, register §1.-853; first use SPJC1 citing SPJL1). The band fan and the optimal-control walls are unchanged; they are just not re-drawn for a tool row.

## 5. Inside the battery: the three legs worth trimming (workflow rows DB0.4, DB0.6; each needs an equality run, the FB.1 precedent)

**Status after DB0.4/DB0.6 (2026-10-07, battery DB0L2, register §1.-737):** item 1 DONE (landing tier prints `SPIRAL CONTROL: record
tier only`; `pf_phase2_probe` 665–672 s against the 18 min record leg, equality PASS; the warm start was MEASURED and REMOVED: a direct 2T solve from a
saved path costs as much as the 50-rung ramp, 145 s NON-CONVERGED vs 156 s cold on a 5 % parameter move; `…/evidence/db0/db04_warm_start.txt`); item 2
CLOSED NEGATIVE (the class table derives its MCE terminal condition at 2T = 400 and its HY baseline at 2T, the LR probe at 2T = 200 and T,
so the LR report cannot be byte-identical; `evidence/db0/db06_shared_solves.md`); item 3 DONE (`HYB_TIER=landing` runs A and D, equality
PASS). Measured landing battery DB0L2: pilot → PF leg 19:18–19:40 (22 min against 32 on IR6 for the same legs), class table 6 min, LR 9 min,
whole battery 19:17–19:59 = **42 min** on a paging machine (IR6: 53); DB0L3, the key-matching re-run on the final tree, 45 min
with every report non-stamp identical.

1. **`pf_phase2_probe` (18 min).** In the landing tier the trend-OFF historical seed and the spiral controls S1–S3 re-solve a CLOSED
   finding (the spiral is a disclosed, pinned property) on every battery. Proposed: landing tier keeps the live 2T seed ramp, the
   terminal fixed point and LEG C (the three walls the scoreboard and `pf_monetary_irf` read) and prints `SPIRAL CONTROL: record tier
   only` for S1–S3; `run_step.sh` keeps them. Expected saving 5–8 min. Second, warm-start the 2T seed ramp from the previous battery's
   path when the key manifest shows only parameter files changed (same convergence wall, fewer rungs): measured, not assumed.
2. **`class_table_probe` → `lr_probe` (10.5 + 9 min).** Eight of the LR probe's sixteen arms are class-table arms at the same T = 200
   in the same three regimes; the LR probe already parses the class table's normalised impulses and then re-solves. Proposed: the class
   table saves each arm's solved paths (per regime, keyed by the battery key) and the LR probe reads them for the shared arms, solving
   only its eight supply/permanent arms. Expected saving 4–5 min. Equality: the LR report must be byte-identical to a solve-everything
   run on the same key.
3. **`hyb_monetary_irf` (4.6 min).** Runs B/C (T = 300/400 flat) are the horizon-ladder exhibit; run A carries the wall. Landing tier:
   A and D; record tier: all four. Expected saving ≈ 2 min.

Together these take the landing battery from ≈ 53 to ≈ 38 min with no wall removed. Below that the floor is the solver work the walls
need (≈ 30 min of PF/HY solves at T = 200/400), and the only lever left is the machine.

## 6. The rules, in one place

1. Key first: `BATTERY_CHECK_ONLY=1 zsh auspac/run_step_fast.sh X` before planning any battery.
2. T0/T1a while building; T1 before any claim; T2 once per phase (or when the principal asks to land a row alone); T3 at phase close.
3. Exhibits are tiered: landing set + sentinel with T2; everything at T3.
4. One MATLAB at a time, nothing else open, swap noted in the log; batteries overnight under `caffeinate`.
5. A tier never removes a wall; a lean tier says what it did NOT run, in its own token (the mini's precedent).

## 7. Tier S — the ROW SCREEN, and batched landings (ROW LS1, R284, register §1.-921; 2026-10-19)

**R417 (2026-11-07, register §1.-1145).** (1) A ONE-ROW batch skips the screen: its clone Tier 0 goes straight to the landing battery, which re-runs every
screen leg on the same joint (M9(a)'s screen M9C1 cost 29 min and told nothing ISDL1 did not). A batch of two or more rows keeps a screen per row (a
batch kill is bisected with them). (3) A landing chain passes its pilot to the battery (`PILOT_REUSE_LOG`, `PILOT_REUSE_BLOB`; `run_step_fast.sh`).
(5) S6 reads W3e as D5 does (`auspac/aux/screen_w3e_read.py`): the record's pinned miss is OPEN-KNOWN, a new failing host or an unhealthy W3E-R
machinery still stops, and the failing hosts' rho1 is printed against the record's. The W3e READING itself stays the principal's (R404/R407).
`zsh auspac/run_screen.sh <label>` in a row's clone after its apply (and its own C1/P1): S1 pilot + gate, S3 recalibration + Check RC, S4 the R0 critical-
response panel (`CT_REGIMES=R0` class table → `auspac/aux/class_table_diff.py`: sign / band / > 10 % moves against the record's R0 column), S5 the R0 LR mini
(9 arms), S6 export + `pf_gates_auspac` ALONE (`probes/run_pf_gates_only.m`; W1–W3, W3E-R with the per-host witness, the controls) + Check MF. **Measured on
the record (controls C-LS1..5, PREREG_LS1.md): 27 min without the pilot** (recalibration 5–12, R0 panel 4, LR 1, gates alone 9–10), ≈ 30 with it; the R0 panel
is null on the record (208 cells), the gates-only witness reproduces the battery's to every printed digit, and the record's class table is untouched.
**Not run by S** (its token says so): the MCE/HY class table, the MCE monetary and HY exhibits, pf_phase0/phase2 (LEG C; the gate's phase-2 precondition reads
the record's report from disk), LR in MCE/HY, the examples. **Batch rule (R284):** screened rows land PROVISIONAL; ONE landing battery + examples + hand acts
per batch of ≤ 3 rows (or per session); a batch kill is bisected with the rows' screens; a single-row landing, when the principal asks, runs its battery in
the clone and syncs the tree.

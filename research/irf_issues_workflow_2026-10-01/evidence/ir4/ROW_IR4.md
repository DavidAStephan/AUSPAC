<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR4.2, IR4.3, IR4.5; tool rows; the model is unchanged) -->
# ROW IR4 — the tool rows R180–R183 (IR4.2 fallback, IR4.3 conditioning loop, IR4.5 Newton helper + WALL 1)

IR4.1 and IR4.4 are closed RULED and not built (R178). No equation, parameter or data series changes in IR4.

## 1. What was built `[stated]`
| row | file | change |
|---|---|---|
| IR4.2 (R180) | **`dd_twin/parity/twin_simul_bw.m`** (new) | the production backward simulation. It runs the default solver first and returns its result untouched where it converges. On a throw or any non-finite endogenous value it retries with 9 → 0 → 2, prints `TWIN_SIMUL_BW: solve_algo k (fallback after …)`, restores `solve_algo`, and throws `twin:simul_bw` if every solver fails. |
| IR4.2 | 9 production files, 15 call sites | `simul_backward_model(` → `twin_simul_bw(`:<br>`scenario/condition_path.m`, `scenario_run.m`, `scenario_bands.m`, `optcontrol_run.m`;<br>`parity/shock_run_arm.m`, `monetary_irf.m`;<br>`gates/pilot_gate.m` (WALL 1, WALL 3);<br>`probes/class_table_probe.m`, `unconditional_close.m`.<br>The research probes are unchanged. |
| IR4.3 (R181) | `dd_twin/scenario/condition_path.m` | measured impact derivative per inverted leg (one probe solve); step e/d where \|d − 1\| ≥ 0.5, unit step otherwise; finite-miss assert; `info.step_divisor` |
| IR4.3 | `dd_twin/scenario/README.md` | log-form hosts are conditioned in their own level units |
| IR4.5 (R182) | **`dd_twin/aux/newton_diag/dynamic_backward_model_for_simulation.m`** (new) | the fail-loud Newton helper; `twin_simul_bw` puts it on the path |
| IR4.5 (R183) | `dd_twin/gates/pilot_gate.m` | WALL 1's replication solve at `dynatol.f` 1e-11 / x 1e-14, restored to 1e-9 / 1e-12 for every later wall; NaN-aware gap (`'includenan'`, a non-finite gap counts as Inf); the "three orders below" comment corrected to the measured amplification; the report line names the tolerance; `parity/` added to the gate's path |

**Location note `[stated]`.** R180's text named `dd_twin/aux/twin_simul_bw.m`. The wrapper sits in **`dd_twin/parity/`** instead,
because every production caller already has `parity/` (`twin_baseline`'s folder) on its path and most do not have `aux/`. Only the
location changed; the helper is in `aux/newton_diag/` as ruled.

## 2. Proofs `[stated]` (`prove.txt`, main tree, the record model)
- **(a) The failing T0 launches now converge.** At 2010Q3, 2011Q1, 2020Q4 and 2023Q1 the wrapper falls back to 9 and prints why, for
  example "solve_algo 4: TWIN NEWTON FAILURE: … errorcode=4 in period 57 | largest residuals …: AU_KB −35.2, AU_KB_NM −22.9, AU_P_QM_L
  −15.9, …". The paths are bit-identical to a direct `solve_algo` 9 solve (bar ≤ 1e-6; measured 0).
- **(b) Converging launches are bit-identical.** At 2015Q4, 2020Q3 and 2026Q2 (the record) the wrapper's output equals the plain call
  (`isequaln`), and nothing is printed.
- **(c) The loop.** Against a byte copy of the pre-change loop, the policy-rate, commodity and world-demand example legs and the
  near-unit FX leg are bit-identical in path and innovations. G +1 %, consumption +1 %, CPI level +0.5 % and G + rate jointly now hit
  to 1.1e-13; the pre-change loop fails on all four.
- **(d) The helper.** A plain `simul_backward_model` at 2011Q1, with the helper on the path, throws `[twin:newton]` "errorcode=4 in
  period 57" with the worst equations.
- **Guard sweep:** 27/27 PASS after the edits, Check SCN included (`guard_sweep_ir4.txt`).

## 3. R183 on the post-COVID T2 builds `[stated]` (`wall1_T2/`)
The eight post-COVID builds that failed WALL 1 were rebuilt with the evaluation's own `run_origin.sh`. Each clone was copied from the
edited tree; the main tree was witness-checked untouched every time.

| T2 build | WALL 1 `AU_S_GAP` before (1e-9 solve) | after (1e-11 solve, R183) | pilot gate | then |
|---|---|---|---|---|
| 2020Q2 | 1.536e-6 FAIL | 5.240e-8 | **ALL PASS** | re-fit stops: `AU_REST_DEM` ≤ 0 at launch (F3; R178 disclose) |
| 2020Q3 | 1.513e-6 FAIL | 4.569e-8 | **ALL PASS** | re-fit: the no-shock T = 200 path diverges, every solver |
| 2020Q4 | 1.536e-6 FAIL | 5.038e-8 | **ALL PASS** | the same |
| 2021Q1 | 1.529e-6 FAIL | 5.103e-8 | **ALL PASS** | the same |
| 2021Q2 | 1.489e-6 FAIL | 5.265e-8 | **ALL PASS** | the same |
| 2021Q3 | 1.349e-6 FAIL | 5.349e-8 | **ALL PASS** | the same |
| 2021Q4 | 1.192e-6 FAIL | 5.559e-8 | **ALL PASS** | re-fit stops: F3 |
| 2022Q1 | 1.025e-6 FAIL | 5.608e-8 | **ALL PASS** | re-fit: diverges, every solver |

R183's bar is met. WALL 1 passes on every post-COVID build with ≥ 17× margin; on the record the battery re-measures it (§5).

**New finding, made visible by the R182 helper and not in IR4's scope `[stated]`.** In six of the builds the re-fit's first no-shock
simulation (`unconditional_close`, T = 200) fails under ALL FOUR solvers:
- 4: errorcode 5 at h12;
- 9: errorcode 2 at h6;
- 0: −10 at h7;
- 2: at h10.

At Newton's starting guess, the residuals are in the thousands on the price-level equations (`AU_PQ_NM_CYC` 3.9e3, `AU_P_QNM_L`,
`AU_P_X_L`, `AU_P_FOOD_L`, `AU_P_EN_L`; `wall1_T2/2020Q3/uc.log`). So these builds' own estimated dynamics carry the price levels away
within 6–12 quarters of launch. This is a property of the T2 builds estimated on a short post-COVID sample, not solver fragility, and it
replaces FINDINGS F2's reading "`solve_algo` 9 … fails post-COVID". It is reported to the principal at the phase end; nothing was
built on it.

## 4. IR4.3's 2010Q1 conditional control `[stated]` (`cond_control.txt`)
A fresh T2 2010Q1 build (`cond_T2_2010Q1/`, WALLS PASS, clone kept) ran the new `condition_path` ALONE, all 8 legs jointly, with no
`log_legs`:
- every leg hits: the six additive legs exactly, and the log-form `AU_G` / `AU_IG` legs to 9.9e-14 / 9.2e-14, with measured step
  divisors 86.6 and 20;
- S2 holds for all legs, and S3 holds;
- against the evaluation's recorded two-stage run (`runs/cond/T2/2010Q1/paths.csv`), the worst scale-relative difference over 40
  forecast quarters × 21 columns is **2.3e-13**.

The control passes.

## 5. The phase battery and the specs `[stated]`
- **`run_step_fast.sh IR4`** (`dd_twin/ledger/IR4.done`):
  - joint byte-identical (3ccc44b8f675);
  - `class_table_report.txt` changes in its run stamp only;
  - the long-run report (37 FAIL standing, unchanged), the PF and the parity reports change in stamps and timings only;
  - the pilot gate changes only in WALL 1: on the record the worst gap falls from 5.1e-8 to 7.0e-10, and `AU_S_GAP` from 2.7e-9 to
    9.6e-11;
  - scoreboard "NO KILL. OPEN: D0 OPEN; D4 HY outside the R0/MCE bracket", token-for-token ARCH1's.
- **The 13 specs re-run through `run_scenario.sh`.** Every published CSV is byte-identical. The `report.txt` diffs are the stamp, the
  `optcontrol_run.m` blob, the OC elapsed time, and `solves` +2 on the two conditioned R0 specs (8→10, 16→18).
- **Hand acts:**
  - the RDP regime table regenerated (stamp line only);
  - the sealed parity record re-frozen under §1.-727. The 56 drifted lines are exactly the WALL 1 replication rows that R183 changed.
- **Guard sweep after the hand acts:** 27/27 PASS (`guard_sweep_ir4_final.txt`).

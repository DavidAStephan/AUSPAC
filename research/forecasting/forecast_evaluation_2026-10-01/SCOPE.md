<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 75a008a6 | written: 2026-10-01 -->
# Scope: test the dd model as a forecaster

**Question.** How well does the dd model's forecasting mode (R0, add-factored; `dd_twin/FORECASTING_MODE.md`) forecast Australian
GDP, inflation, unemployment and the cash rate, against simple benchmarks, out of sample? And, as a second deliverable, what does the
model say drove 2019–2026?

**Why now.** Every out-of-sample result in the repo is for the archived ll model (`research/model_build/programmes/fix_workflow_2026-07-23/D26-oos-validation.md`,
`archive/forecast/D26_oos_harness.m`). The dd model, the model of record since 2026-09-26, has none `[stated: repo search 2026-10-01]`.

## 1. What exists and what it implies

| fact | source | implication |
|---|---|---|
| The forecast is: invert every residual on history, carry add-factors (`res_carry 'rebase'`), extrapolate trend drivers, simulate R0 | `FORECASTING_MODE.md`; `parity/twin_baseline.m` | the thing to test is exactly this pipeline, launched at past quarters |
| The launch quarter is the last fully observed quarter of `dd_twin/data/dbase_updated.mat` | `twin_baseline.m:133-135` | a historical launch needs a data cut-off, nothing else in the baseline |
| `dbase_updated.mat` is WRITTEN by the pilot: the bridge (`dd_twin/data/build_dbase.m`) reads raw CSVs, then every block adds its derived series | `run_pilot.m` steps 1–7 | an honest backtest re-runs the pilot per origin on truncated raw data |
| The bridge builds its trends with TRAILING (one-sided) filters | `build_dbase.m:412` ff. | truncation is mostly exact; any two-sided object (a smoother, an HP filter) leaks the future and must be found |
| A pilot (all blocks re-estimated, joint compiled, gates) takes about 2 minutes | `dd_twin/ARCH1_pilot.log`, 07:03:23 → 07:05:17 | recursive re-estimation per origin is affordable (a few hours for ~50 origins) |
| The `rebase` scalars YUP/NADD/MUP are fitted so the no-shock path ends with closed gaps, AT THE CURRENT LAUNCH | `parity/rebase_calibration.txt`; `probes/unconditional_close.m` | they must be re-fitted per origin, or the test borrows the 2026 launch's calibration |
| Only one hard-coded sample date in the pipeline: LB1's eight COVID quarters, which the estimator ASSERTS exist | `blocks/employment_xcovid_nls.m:13,42` | origins before 2021Q4 crash unless LB1 handles absent quarters (drop the dummies that fall outside the sample) |
| Only the latest data vintage is in the repo | `data/manual_data_quarterly.csv` (1993Q1–2026Q2) | this is PSEUDO out-of-sample on final-revised data, not real-time; say so on every table |
| The ll exercise: 0 of 6 valid cells beat no-change or AR(1); its first headline counted invalid cells (model-state u-gap scored against actual unemployment); annual origins gave N = 8 | D26 + three adversarial reviews | score OBSERVED variables only, use quarterly origins, fix the headline statistic before running |

## 2. Design

**Origins.** Quarterly, 2010Q1 to 2024Q2 (58 origins; 2024Q2 is the last with an 8-quarter outcome). Headline sample EXCLUDES origins
whose 1–8 quarter window touches 2020Q1–2021Q4 (43 origins: 2010Q1–2017Q4 and 2021Q4–2024Q2; one common sample at every horizon);
the full sample is reported beside it.

**Horizons.** h = 1, 2, 4, 8 quarters.

**Variables scored (observed data only, never a model gap):** GDP growth (year-ended and quarterly annualised), headline CPI inflation
(year-ended), the unemployment rate (level), the cash rate (level), and the wage price index growth if the model carries the observed
series. The unemployment GAP and output GAP are reported as model states, never scored (the D26 lesson).

**Benchmarks**, re-estimated at each origin on the same truncated data: no-change (random walk), AR(p) with p by BIC, and a small BVAR
on the four headline variables. Optional: the RBA's published forecasts (decision D3).

**Statistics.** RMSE and mean error by variable × horizon; ratio to each benchmark; Diebold-Mariano with the Harvey-Leybourne-Newbold
small-sample correction and HAC variance. The headline statement and its statistic are fixed in a pre-registration before any result
exists: proposed "the share of the 16 headline cells (4 variables × 4 horizons, ex-COVID) where the model's RMSE is below the AR
benchmark's, with the DM p-values".

**Three tiers, all on final-vintage data:**

| tier | what is re-done at each origin | what it measures | cost per origin |
|---|---|---|---|
| T0 fixed | data cut-off + launch only; parameters, trends and rebase scalars from today | the pipeline's mechanics; an upper bound on skill (look-ahead in everything) | ~20 s |
| T1 relaunch | T0 + rebase scalars re-fitted at the origin | the launch calibration's contribution | ~2–3 min |
| **T2 recursive** | T1 + the whole pilot on raw data truncated at the origin (every block re-estimated) | **the headline: pseudo out-of-sample** | ~5 min |

T0 − T2 is the value of parameter and trend look-ahead; reporting it is itself evidence on how stable the estimates are.

**Exogenous variables (decision D2).** Ex-ante: world demand, foreign rates, commodity prices and fiscal paths as the model's own
forecast mode projects them. Conditional: those paths set to their outturns with the scenario tool's legs (`condition_path.m`), so the
error left is the domestic model's. Report both; the ex-ante one is the headline.

**The unemployment launch hump.** At every origin, record the employment host's launch distance and the forecast's u-gap hump, and test
whether the hump predicted the outturn. This answers directly whether the current forecast's +1.19 pp hump (register §1.-710) is a
forecast or an artefact.

**Deliverable 2: historical shock decomposition (decision D4).** From the inverted residuals already computed by `twin_baseline`,
decompose 2019Q1–2026Q2 CPI inflation, GDP growth and unemployment into contributions of residual groups (demand, supply, foreign,
commodity, policy, fiscal, beliefs) by counterfactual R0 simulation. The model is nonlinear, so contributions do not add exactly;
report the interaction remainder and use a symmetric ordering (Shapley over the groups).

## 3. Engineering

| step | what | notes |
|---|---|---|
| E1 cut-off | one option, `TWIN_DATA_END=<YYYYQn>`, honoured by `build_dbase.m` (truncate every raw read) and by `get_series` | one place; a guard asserts no series in `dbase_updated.mat` extends past the cut-off |
| E2 look-ahead audit | list every derived object in the bridge and blocks; classify one-sided / two-sided / full-sample constant; fix or disclose each | the audit table is a deliverable; a two-sided object found here is a real-time-bias finding in its own right |
| E3 LB1 at early origins | dummies for COVID quarters outside the sample are dropped, not asserted | must leave the record (2026Q2) estimate bit-identical |
| E4 isolation | each origin runs in a scratch clone (the CS1 pattern: symlinked data, separate `dd_twin/`), so the main tree is never written | serial (8 GB machine); `caffeinate` |
| E5 harness | `forecast_eval_origin.m` (one origin → forecast paths CSV + walls) and a Python scorer (benchmarks, statistics, report) | the scorer is MATLAB-free and re-runnable on saved paths |
| E6 shock decomposition | `hist_decomp.m` on the record launch | R0 only |

**Walls (a run that fails one is not scored):** per origin, the pilot gate ALL PASS; the inversion reproduces the truncated data
exactly to the origin; the cut-off guard; finite forecasts. **Controls:** (C1) the origin 2026Q2 under T2 reproduces the production
forecast of record exactly, which ties the harness to the published forecast; (C2) at the last origin T0 = T1 = T2; (C3) the
benchmarks reproduce a hand-computed AR on one origin.

## 4. Risks

- **Small N.** 43 headline origins, overlapping windows at h = 8: DM tests will have little power. Lead with RMSE ratios and say so.
- **Early origins may not estimate.** A block whose estimation fails or hits a gate at, say, 2010Q1 is recorded as a failed origin and
  disclosed, never patched per origin; if many fail, the origin range starts later.
- **The answer may be poor.** The ll model beat no benchmark. That is a result to report, not to tune away (the coefficient policy
  forbids fitting to the score). What it would justify is a ruling, which is yours.
- **Final-vintage data flatter the model** (revised GDP especially). Real-time vintages (ABS archive) are a later extension, out of scope.

## 5. Cost and phases

| phase | content | effort |
|---|---|---|
| P0 | pre-registration (variables, origins, headline statistic, walls), decisions D1–D4 | short |
| P1 | E1–E4, then T0 on all origins (fast end-to-end proof) | about a session |
| P2 | T1 and T2 runs (T2 ≈ 58 × 5 min ≈ 5 h, overnight), scorer, report | a session plus an overnight run |
| P3 | conditional (D2) run, launch-hump analysis, shock decomposition (D4) | about a session |
| P4 | adversarial verification of the report (the D26 lesson), register entry | short |

## 6. Decisions (taken by the principal, 2026-10-01; register §1.-715)

- **R156 (D1)** the headline is **T2 recursive** (every block re-estimated on data to the origin, launch calibration re-fitted); T0 and
  T1 run beside it as diagnostics.
- **R157 (D2)** **ex-ante headline**, with the run conditional on the exogenous outturns reported beside it.
- **R158 (D3)** **statistical benchmarks first** (no-change, AR, small BVAR); the RBA's published forecast history is a later addition.
- **R159 (D4)** the **historical shock decomposition is phase P3** of this programme.

Next: P0, the pre-registration (variables, origins, headline statistic, walls), before any harness code runs.

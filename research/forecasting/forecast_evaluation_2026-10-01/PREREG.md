<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 75a008a6 | written: 2026-10-01 (P0, before any harness code) -->
# PREREG — pseudo-out-of-sample evaluation of the dd model's forecasting mode

Pre-registration for the programme scoped in `SCOPE.md` (register §1.-715; rulings R156–R159). Written **before any harness code
exists and before any forecast has been scored**. After results exist, a rule below changes only by an `AskUserQuestion` answer from
the principal, recorded as a dated amendment at the foot of this file. Facts the design rests on are marked `[stated]` (read in code
or measured in this session, with the source) or `[inferred]`.

Data vintage frozen for scoring: `data/manual_data_quarterly.csv` sha256 `daeb677b9dd6b2bc…`, `data/labour_macro_series.csv`
sha256 `138f398a2799a721…` (both to 2026Q2) `[stated]`. This is **pseudo** out-of-sample on final-revised data; every table says so.

## 1. The object under test

The R0 forecasting mode exactly as production runs it (`auspac/FORECASTING_MODE.md`): `twin_baseline(H, struct('res_carry','rebase',
'trend',true))` with `TWIN_RES_CARRY` empty (the resolved defaults: `res_window` 12, `res_decay` 1), then
`simul_backward_model(init, H, innov0)` with CWD = `auspac/model/`, H = 40. The launch is the last quarter in which every model
variable is observed (`twin_baseline.m:133-135` `[stated]`), so the **origin t is the launch quarter** and the forecast for t+h is
the simulation's h-th quarter. This is the same call the scenario tool makes for its `baseline.csv` (`scenario_run.m`) `[stated]`.

## 2. Tiers (R156: T2 is the headline)

| tier | at each origin t | look-ahead left in it |
|---|---|---|
| **T0 fixed** | the record `auspac/data/dbase_updated.mat`, launched at t by `TWIN_LAUNCH=t` (inversion, rebase windows and every launch value stop at t; the `AU_EFF_L`/`AU_LSUP_L` trend drifts stay on the whole dbase, which R69's assert ties to the compiled `au_g_y`); the record `consumption_joint.mod` and `rebase_calibration.txt` | parameters, every filtered trend and drift, the rebase scalars |
| **T1 relaunch** | T0, then the rebase scalars re-fitted at t by `auspac/probes/unconditional_close.m` (`UC_T=200`, the record's T; `UC_ITERS=30`) | parameters, filtered trends |
| **T2 recursive (headline)** | a scratch clone; `TWIN_DATA_END=t`; the full pilot `auspac/run_pilot.m` (bridge, every block re-estimated, joint built, gates); then the T1 re-fit on that model; then the forecast | only what E2 lists as full-sample constants (§12) |

`UC_ITERS=30` only raises the cap: `unconditional_close` breaks at its own criterion, so a run that converged under the record's cap
of 14 returns the same scalars `[stated: unconditional_close.m loop]`.

## 3. Origins and samples

- **All origins:** 2010Q1 … 2024Q2 quarterly, **58**. 2024Q2 is the last with an observed t+8 (2026Q2).
- **Headline sample (ex-COVID): 43 origins** — 2010Q1 … 2017Q4 (32) and 2021Q4 … 2024Q2 (11): every origin whose outcome window
  t+1 … t+8 touches 2020Q1–2021Q4 is excluded. One common origin set at every horizon (every headline origin has all 8 outcomes).
- **Full sample (58)** is reported beside it, never as the headline.
- Horizons **h = 1, 2, 4, 8**. Forecasts to h = 12 are stored for §9.

## 4. Scored variables — OBSERVED series only

What the model carries `[stated: build_dbase.m, dbase_updated.mat, read 2026-10-01]`:

| headline variable | observed series (scored outcome) | model counterpart | identical on history? |
|---|---|---|---|
| GDP growth, year-ended, % | `au_gdp_cvm` (manual panel) | `AU_YER` = `au_gdp_cvm`/1000 (`build_dbase.m:129`) | yes |
| CPI inflation, year-ended, % | `au_cpi` (manual panel) | `AU_PQ` = `au_cpi` (`:186`) | yes (max diff 0) |
| unemployment rate, %, level | `unemployment_rate_sa` (`labour_macro_series.csv`, quarterly mean of monthly SA) | `AU_U` | **no** — see below |
| cash rate, % p.a., level | `au_cash_rate` (manual panel, quarterly mean) | `4*AU_I_AU` | **no** — see below |

- **`AU_U` is RECONSTITUTED, not observed** (`build_dbase.m:576`: `AU_U = AU_UBAR + AU_U_GAP`, the gap built from employment and the
  participation gap; the observed rate is kept as `AU_U_OBS`). Measured 2010Q1–2026Q2: `AU_U − AU_U_OBS` mean +0.06 pp, RMS
  **0.35 pp**, range −0.50 … +0.87 pp (2026Q2: 4.22 vs 4.45) `[stated]`.
- **`AU_I_AU` is not the observed cash rate**: `AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_EFF` (`consumption_joint.mod:2420`) with
  `AU_I_GAP` built against a recursive anchor (`build_dbase.m:326-336`) and `AU_IBAR` later replaced by a constant
  (`blocks/financial.m:313`). The wedge `4*AU_I_AU − au_cash_rate` is deterministic: −0.36 pp (2010Q1) → −0.14 pp (2026Q1), at most
  0.04 pp of drift over any 8 quarters `[stated]`.

**Scoring rule (all four, uniform): launch-anchored.** The forecast of observed variable X at t+h is
`X_obs(t) + [M(t+h) − M(t)]`, where M is the model counterpart in the transformation's own units (log level for GDP and CPI, the
rate for unemployment, `4*AU_I_AU` for the cash rate). For GDP and CPI, `M(t) = X_obs(t)`, so the rule is **identical** to the raw
model forecast. For unemployment and the cash rate it removes the launch construction wedge, the way a forecaster publishing from the
model would carry it as an add-factor. **The raw model level (no anchoring) for unemployment and the cash rate is reported beside it
as a pre-registered secondary**, so the wedge's cost is visible.

Transformations: year-ended growth `100*(Y(t+h)/Y(t+h−4) − 1)`, using observed Y where t+h−4 ≤ t. Quarterly annualised GDP growth
`100*((Y(t+h)/Y(t+h−1))^4 − 1)`.

**Secondary (reported, never in the headline):** GDP growth quarterly annualised; average compensation per employee, year-ended
growth (`AU_W = AU_COE/AU_N` = `au_coe/au_employment`, `build_dbase.m:185,238,247`; identical on history). **The wage price index is
NOT carried by the model** `[stated: no WPI series in build_dbase.m or dbase_updated.mat]`, so it is not scored.
**Never scored:** `AU_U_GAP`, `AU_Y_GAP` or any other gap or model state (the D26 lesson). They are reported as states only.

## 5. Benchmarks (R158), re-estimated at every origin on data ≤ t

All on the same observed series, estimation sample 1993Q2 … t (expanding), in quarterly form: GDP `100*Δlog Y`, CPI `100*Δlog P`,
unemployment rate (level), cash rate (level). Multi-step forecasts are iterated; year-ended and annualised rates are built from the
forecast quarterly log changes plus the observed history, with the same transformations as §4.

- **RW (no change):** u and cash = last observed level. GDP and CPI: every future quarterly log change = the mean of the last four
  observed quarterly log changes; year-ended rates are then built as in §4 (with the observed quarters where t+h−4 ≤ t), as for every
  forecaster.
- **AR(p), p by BIC:** OLS with a constant; p ∈ {1, 2, 3, 4} chosen by BIC = N·ln(SSR/N) + k·ln N (k = p + 1, the constant
  counted; the choice is invariant to that) on a common effective sample (the first 4 observations held back for every p); the
  selected p is then **re-estimated on its own full sample 1993Q2+p … t** and that fit is used for forecasting.
- **BVAR:** the four quarterly series, 4 lags, constant; Minnesota prior with **fixed** hyperparameters: prior mean 0 on all
  coefficients except own first lag = 1 for u and cash (random walk) and 0 for GDP and CPI (white noise); prior s.d. of the
  coefficient on lag l of variable j in equation i = λ1/l^λ3 · (σ_i/σ_j if i ≠ j, × λ2), λ1 = 0.2, λ2 = 0.5, λ3 = 1; constant s.d.
  100·σ_i; σ_i = residual s.d. of a univariate AR(4) with a constant on the estimation sample; error covariance diagonal (σ_i²), fixed. Posterior
  mean equation by equation (Theil mixed estimation); point forecasts iterated from the posterior mean. No hyperparameter is tuned.
- No forecaster is truncated at the effective lower bound.

## 6. Statistics

Per variable × horizon × tier × sample: forecast error e = outcome − forecast; RMSE; mean error; RMSE ratio model/benchmark for each
benchmark. **Diebold-Mariano** on squared-error loss, d = e_model² − e_bench²: DM = mean(d)/sqrt(LRV/N), LRV by Newey-West (Bartlett)
with h−1 lags (plain variance at h = 1); Harvey-Leybourne-Newbold correction factor sqrt((N + 1 − 2h + h(h−1)/N)/N); p from Student-t
with N − 1 d.f., **two-sided**. p-values are unadjusted for multiplicity and are reported as such. With 43 overlapping origins the
tests have little power: RMSE ratios lead, p-values follow.

## 7. The headline statement (fixed wording)

> On the 43-origin ex-COVID sample (pseudo out-of-sample, final-vintage data), the dd model's T2 recursive ex-ante forecast has a
> lower RMSE than the AR(BIC) benchmark in **k of 16** headline cells (GDP year-ended growth, CPI year-ended inflation, the
> unemployment rate and the cash rate, at h = 1, 2, 4, 8); in **m** of those k cells the difference is significant at 5 %
> (Diebold-Mariano, HLN, HAC, two-sided), and in **n** of the 16 cells the AR benchmark is significantly better.

Followed by the 16 ratios and p-values, and the same counts against RW and BVAR (secondary). Claim rules:
- "the model forecasts variable V better than AR" only if V's ratio is < 1 at **all four** horizons **and** at least one DM p < 0.10;
  "significantly better" only with p < 0.05 in that cell.
- No sentence may pool the full sample with the headline sample, or quote a T0/T1 number as the model's skill (T0 and T1 are
  diagnostics of look-ahead, §2).
- The model's failure to beat a benchmark is reported in the same sentence form as a success. Nothing is tuned toward the score
  (coefficient policy).

## 8. Walls per origin, and failed origins

An origin is **FAILED** in a tier — not scored for any forecaster in that tier — if any of these hold:
1. **(T2) pilot:** the log shows `PILOT: ABORTED` before `PILOT GATE: ALL PASS` is written, or the gate report is not
   `PILOT GATE: ALL PASS`, or the gate report's mtime is not later than the run's start (proof of a fresh run). An abort in pilot
   steps 9–10 (forward-regime parity exercises, preprocessor probe), after the gate passed, is recorded and disclosed but does not
   fail the R0 origin: nothing those steps write is read by `twin_baseline` or the forecast. This premise is verified in P1 (E2 §6)
  and recorded as a dated line under Amendments **before any T2 run**; if it fails, any abort fails the origin.
2. **(T1, T2) re-fit:** `unconditional_close` does not meet its own break criterion (|Y_GAP(T)| < 0.005 %, |U_GAP(T)| < 0.005 pp,
   |YHAT_NM_DEM(T)| < 0.005 %) within 30 passes on PASS 1.
3. **cut-off guard:** (T2) any series in the database the forecast launches from has a finite value dated after t; (all tiers) the
   launch ≠ t.
4. **inversion:** re-simulating the inverted history to t does not reproduce the data of the four scored model counterparts to
   1e-6 (log for levels, absolute for rates) over t−7 … t.
5. **finite:** any scored forecast is non-finite, or `simul_backward_model` fails.

Each failed origin is listed with its wall and log line. Scores are computed on the origins that pass in that tier, **the same set for
every forecaster**, and N is printed in every table. **If fewer than 39 of the 43 headline origins (90 %) pass T2, the headline is
printed as `INCOMPLETE (N = …)`.** The origin range is never moved after results exist without the principal's answer.
**No per-origin patch, ever.** A defect proven to be in the harness (not the model, data or blocks) may be fixed; then the **whole
tier is re-run** and the fix disclosed.

## 9. Controls

- **C1 (ties the harness to the forecast of record):** origin 2026Q2 under T2 (`TWIN_DATA_END=2026Q2`, full pilot, re-fit) reproduces
  `auspac/scenario/out/EXAMPLE_policy_rate/baseline.csv` (launch 2026Q2, H 40, record model 3ccc44b8f675, WALLS PASS) in every
  column and quarter to |diff| ≤ 1e-9·max(1, |x|); the rebuilt `consumption_joint.mod` is byte-identical to the record; the re-fitted
  YUP/NADD/MUP equal `rebase_calibration.txt` to its printed precision.
- **C2:** at origin 2026Q2, T0 = T1 = T2 under the same tolerance.
- **C3:** at origin 2017Q4, the scorer's AR(BIC) forecasts for all four variables equal an independent MATLAB re-computation
  (backslash OLS, same p) to 1e-10.
- **C4 (look-ahead invariance, added to SCOPE's three):** at origin 2017Q4, T2 run twice: on the real data, and on a perturbed copy of
  `data/` in which every numeric observation dated after 2017Q4 in every file the pilot reads is multiplied by 1.37. The two
  `dbase_updated.mat` (all quarters ≤ 2017Q4), the two `consumption_joint.mod` and the two forecasts must be **bit-identical**. Any
  difference is a look-ahead leak: it is traced, and fixed (then every T2 origin is run on the fixed code) or disclosed in the E2 table.
  Files whose dates cannot be parsed for the perturbation are listed as not covered.

A control that fails stops the phase until it is understood; it is never re-scored as a pass.

## 10. The conditional run (R157; P3)

Beside the ex-ante headline, T2 is re-run with the foreign and fiscal drivers set to their outturns over t+1 … t+8 by the scenario
tool's loop (`auspac/scenario/condition_path.m`, R0, beliefs `partnered`): world demand `AU_WDR_L` (driver), commodity prices
`AU_PCOM_L` (`res_AU_PCOM`), US output gap `AU_YHAT_US` (`res_AU_YHAT_US`), US policy rate `AU_I_US` (`res_AU_I_US`), US inflation gap
`AU_PI_US_GAP` (`res_AU_PI_US_GAP`), fuel price `AU_P_FUEL_USD_L` (`res_AU_P_FUEL_USD_L`), government consumption `AU_G` (`res_AU_G`)
and public investment `AU_IG` (`res_AU_IG`). Each leg is change-anchored: path = the origin build's value at t + [record-build value
(t+h) − record-build value (t)]. A leg whose variable is not a model variable, or whose instrument does not exist, is dropped and
listed before the run; the leg list is not changed after conditional results exist. Scored exactly as §6–§7, reported as
"conditional on exogenous outturns", never as the headline.

## 11. The unemployment launch-hump test (P3)

Per origin (T2): the employment host's launch distance `D_n = AU_N_TARGET(t) − log AU_N_MKT(t)` (the ECM term of
`consumption_joint.mod:2531`), the model's forecast change `Δû(h) = AU_U(t+h) − AU_U(t)` for h = 4, 8 and its peak over h ≤ 12, and the
outturn `Δu(h) = u_obs(t+h) − u_obs(t)`.
- **Test 1 (Mincer-Zarnowitz):** Δu(h) = a + b·Δû(h) + e, h = 4, 8, headline origins, Newey-West (h−1 lags) s.e.
  **Verdict: the hump is PREDICTIVE if b > 0 with one-sided p < 0.05; otherwise NOT PREDICTIVE.** Also reported: whether the 95 % CI
  of b contains 1 (calibrated scale), and a.
- **Test 2:** Δu(8) = a + c·D_n + e, same s.e.; c's sign and p reported.
- **Descriptive:** mean outturn Δu(8) over origins whose forecast Δû(8) ≥ +0.5 pp, against the mean forecast there; and where today's
  launch sits in the historical distribution of Δû(8): on the record baseline (`EXAMPLE_policy_rate/baseline.csv`) Δû(8) =
  AU_U 5.377 − 4.222 = **+1.154 pp** (the +1.19 pp quoted in §1.-710 is the u GAP's peak level, a different object).

## 12. Look-ahead disclosures known before any run

- Final-vintage data (pseudo out-of-sample).
- **Ported parameters** (read from `auspac/ported/model_object.json`, the frozen ll reference estimated on its full sample) and the
  **frozen belief-companion coefficients** read from `archive/aux/aux_*.mod` / `archive/au_pac.mod` are **full-sample constants in
  every tier, T2 included** `[stated: run_pilot.m:115, blocks/design2_mint.m:26, blocks/*.m "PORTED" reads]`. Re-estimating them would
  need an UNFREEZE (Check FZ) and is out of scope. E2 counts them and every other full-sample constant (typed literals such as the 2025
  capital shares `build_dbase.m:598,615`); T2 is therefore "every dd block re-estimated", not "every number re-estimated".
- The headline is T2 even so, because it is the tier with the least look-ahead (R156).

## 13. Shock decomposition (R159; P3)

R0, record launch, 2019Q1 … 2026Q2, from the residuals `twin_baseline` inverts. Residuals are grouped (demand, supply, foreign,
commodity, policy, fiscal, beliefs) by the equation each belongs to; **the full residual → group table is written to
`P3_GROUPS.txt` before any decomposition is run** and not changed after. Exogenous non-residual drivers are held at their data paths in
every run (they are the deterministic part). Contributions: one-at-a-time (each group's residuals switched off alone) and Shapley
values over the 7 groups (2^7 = 128 runs); the interaction remainder = total − Σ one-at-a-time is reported; Shapley sums exactly by
construction, which the report checks. Decomposed: CPI year-ended inflation, GDP year-ended growth, the unemployment rate (model
counterparts; the decomposition is of the model's account of the data, not a forecast score).

## 14. What is fixed

Everything above. Free (engineering, not a scoring rule): file layout, harness code, run order, parallelism. Amendments go below,
dated, with the principal's answer quoted.

## Pre-result revisions (before any forecast existed; no AskUserQuestion needed)

- **2026-10-01, verifier read (a) STOP** (two benchmark degrees of freedom): §5 now fixes the sample the selected AR(p) is estimated
  on and the BIC form, and defines RW for GDP/CPI by its quarterly log changes only; minor: σ_i's AR(4) carries a constant; §8.1's
  steps-9–10 premise must be recorded below before T2 runs; §11 quotes the Δû(8) object (+1.154 pp), not the gap's +1.19 pp.
- **2026-10-01, T0/T1 mechanism (found while building E5):** truncating `dbase_updated.mat` for T0 cannot run — `twin_baseline`
  asserts (R69) that the compiled `au_g_y` equals the trend drift it derives from the dbase it reads, and a truncated history changes
  that drift. T0/T1 therefore launch at t inside the record dbase via a new, inert-by-default `TWIN_LAUNCH` (`twin_baseline.m`, after
  `last` is found). This is T0's definition ("trends from today"), now stated precisely in §2; it changes nothing in T2.
- **2026-10-01, §8.1 premise recorded before any T2 scoring run:** E2 §6 (`E2_LOOKAHEAD_AUDIT.md`, and the layer/steps-9–10 sub-audit)
  found that pilot steps 9–10 write only `parity/*_report.txt`, `probes/pac_host_probe_report.txt`, Dynare build folders, and FX pin
  files written only when absent; `twin_baseline`, `unconditional_close` and the harness read none of them `[stated: grep of every
  filename]`. §8.1 therefore stands as written: an abort in steps 9–10 after the gate passed does not fail an R0 origin.
- **2026-10-01, early-origin build walls (E2 §5):** with the code at HEAD the first origin T2 could run was 2022Q4 (none of the 32
  pre-COVID headline origins), because sample-COUNT asserts written for the full panel ("> 100 finite quarters", "≥ 120 dbase
  quarters"), two reference-year searches floored at 2015, and four build controls whose bars are magnitudes MEASURED on the record
  sample (`consumption.m` C-D arm L; `supply.m` L2-C3 band, C-E3 arm L, C-E4c arm L) abort shorter samples. Changed before any
  result, inert without `TWIN_DATA_END` (control C1 proves the record bit-identical): count walls take `twin_min_obs(n)` (n minus the
  quarters the cut removed, so each keeps its record-vintage margin); the reference-year floors become `min(2015, last year − 1)`; the
  four measured-bar controls become `twin_bar` (an assert without a cut-off; under one, a miss prints `E1 ADVISORY`, counted and
  disclosed per origin). Estimation-quality walls (`exports.m` |t| > 2, `employment.m` scale control, every identity and replication
  wall, the pilot gate) are unchanged: if they fail, the origin fails.
- **2026-10-01, more full-sample constants for §12:** `au_theta_h = 0.3230` is a typed full-sample estimate (1993Q2–2025Q4) in every
  tier; T0/T1 also carry the record's compiled LAUNCH normalisations (`au_tg_rp0`, `au_sh_dist0`, `au_ldsh_*`, `au_q_gap_launch`, …, all
  at 2026Q2), so T1 is T0 plus a re-fit on a launch-mismatched model, not a clean relaunch. E2 §4 measures that T2 re-computes about
  109 of 785 joint parameters (14 %); the rest are ported (≈48 %), typed, structural or frozen.
- **2026-10-01, pilot gate WALL 1 at early origins:** `gates/pilot_gate.m` replicates the inverted history over a hard-coded
  2013Q1–2015Q4. When the data end before 2015Q4 it now replicates the last 12 observed quarters instead (same wall, same tolerance,
  a printed line says so); unchanged for any vintage ending after 2015Q4, i.e. for every record run.

- **2026-10-01, conditional-run mechanics (§10), found on the first test, before any conditional result was scored:** the scenario loop
  `condition_path.m` adds a LEVEL error to the conditioned residual, which is exact only when the residual enters the variable's own
  equation additively in its units. `AU_G` and `AU_IG` carry theirs in `diff(log(.))` (`consumption_joint.mod:2804,2813`), so the loop
  overshot by ~90× and Dynare's backward Newton failed. The harness therefore imposes the six additive legs with `condition_path.m`
  (unchanged, the one copy) and then the two log legs with a log-unit step on the same residuals (`forecast_eval_origin.m`
  `log_legs`); the foreign legs read neither, so the joint path is exact. Every leg's hit and the moved-residual set are re-measured on
  the final simulation (2010Q1 test: all eight hit ≤ 4.4e-16; only the legs' own residuals moved). Leg list and anchoring unchanged.
  Also noted, not a defect: `AU_P_FUEL_USD_L` is a percent-scale cumulative series (`blocks/mining.m:261`), not a log level.

## Amendments

- **A1, 2026-10-01 (AskUserQuestion, while the T2 batch was running, before any score was computed).** Context put to the principal:
  T2 origins fail on the filed backward-solver fragility (register §1.-665, R130): at 2010Q3 and 2011Q1 the pilot gate passes, then
  Dynare's default backward solver (`solve_algo` 4, trust region) reports errorcode 4 ("spurious convergence") in the first projected
  quarter of the 200-quarter re-fit simulation, with no equation non-finite; on the 2011Q1 build `solve_algo` 0, 2, 3, 9 and 14 all
  solve the same path to identical printed values. The principal's answer: **"Fallback as sensitivity (Recommended)"** — keep the
  pre-registered T2 headline exactly as is (failures disclosed, INCOMPLETE if so), and also run **T2-F**: origins that pass T2 keep
  their T2 forecast; an origin that fails T2 because the backward solver stalls (the masked-Newton signature "Newton failed" in the log
  of its pilot gate, re-fit or forecast; a pilot that aborts BEFORE the gate, in a block, is not eligible) is re-run on the same build
  with `solve_algo` 9 for every backward simulation of its gate (gate alone, `gates/run_gate_only.m`), re-fit and forecast
  (`TWIN_SOLVE_ALGO=9`, inert when unset), and must then pass every T2 wall. [Wording corrected the same day, before any T2-F run: a
  first draft limited T2-F to origins whose gate had passed, which the principal's answer did not; 2011Q3 showed the gate's own history
  replication stalling on the same solver.] T2-F is scored with
  the same statistics and reported beside the headline, never relabelled as it. Control **C5**: at 2026Q2 the T2 chain with
  `solve_algo` 9 reproduces the record forecast to 1e-9 (the algorithm changes nothing where both converge).
  **C5 RESULT: FAIL at that 1e-9 tolerance** (`runs/controls/C5_2026Q2.txt`): max relative difference 6.25e-07 (u-gap, 2027Q2); the
  re-fitted scalars differ in the 8th–9th significant digit; with the record calibration held, the solver alone differs by 4.36e-07
  (`C5b_2026Q2.txt`). The two algorithms reach the same solution within solver tolerance, not bit-identically — about six orders
  below the forecast errors scored. Reported as a failed control; T2-F stays a sensitivity, as ruled.
- **A2, 2026-10-01 (AskUserQuestion, after the first full T2 batch, BEFORE any score was computed).** The as-built T2 batch passed 31 of
  59 runs; 28 failed in three classes `[stated]`: (A) 10 on the R130 solver stall (T2-F, A1); (C) 4 (2019Q2–2020Q2) where `AU_REST_DEM`
  is ≤ 0 at the launch IN THE RECORD DATA ITSELF, so `twin_baseline`'s geometric extrapolation cannot launch (a model limitation in every
  tier, disclosed); (B) 14 (2019Q3, 2021Q2–2024Q2: every post-COVID headline origin) where `fiscal.m:225`'s sanity wall fires on a mining
  nominal value-added share of 0.43–0.96 of GDP (record 0.10), because the nominal layer re-bases prices at the ABS chain-volume reference
  year, which in this final vintage is 2025-26 and invisible to a truncated build; the fallback search picked 2015-16, and the model's
  mining/export price levels (a disclosed drift) carry the shares away from it. The principal's answer: **"Real-time ref year, headline
  (Recommended)"** — under `TWIN_DATA_END` only, `build_sector_layer.m` and `fiscal.m` re-base at the LATEST complete July–June year
  ≤ origin, as the ABS vintage of that date would; inert on the record (C1 re-run); ALL of T2 and T2-F re-run on it, and that run is the
  headline T2. The as-built T2 (runs/exante_asbuilt) is reported beside it.

**A3 (2026-10-24, PROVISIONAL RULING R330 under the principal's delegation "implement any recommendation as you go"; register §1.-996; before any run of
this set):** the evaluation is RE-RUN, design and scoring UNCHANGED (origins, horizons, observed variables, benchmarks, headline statistic, failed-origin
rule, controls, A1 fallback as sensitivity, A2 real-time reference year), on the record **dd9b5b935bc1** (SPH2AR5L1 / close SPMC2: every expenditure
deflator, the tax rates, the unemployment rate, the cash rate, the balance sheets, the external block and the capital stocks now data on history).
Run set `runs/exante_r330/` (the 10-01 sets untouched); order T0 then T2; scratch clones under this session's scratchpad. Reported beside the 10-01
result as a comparison, never pooled with it. No claim beyond PREREG §9's rules.

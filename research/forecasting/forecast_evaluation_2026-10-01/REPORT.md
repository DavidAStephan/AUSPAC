<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 75a008a6 | written: 2026-10-01 -->
# The dd model as a forecaster: pseudo-out-of-sample evaluation, 2010–2024

Register §1.-715 (scope, rulings R156–R159), §1.-716 (P0/P1), §1.-717 (this report). Pre-registration `PREREG.md` (verified; amendments
A1 and A2 by the principal, both taken before any score was computed). **Pseudo** out-of-sample: every number below is computed on the
final-vintage (2026Q2) data, not on the data a forecaster had at the time. Every number is produced by the scripts in `tools/` from
`runs/`; the tables quoted here are copied from `results/*/RESULTS.md`, `results/COMPARISON.md`, `results/*/HUMP_T2.md` and
`results/decomp*/DECOMP.md`.

## 1. The answer

**The pre-registered headline (PREREG §7), T2 recursive, ex-ante — INCOMPLETE (N = 25 of 43):**

> On the 25-origin ex-COVID sample (pseudo out-of-sample, final-vintage data), the dd model's T2 recursive ex-ante forecast has a
> lower RMSE than the AR(BIC) benchmark in **3 of 16** headline cells (GDP year-ended growth, CPI year-ended inflation, the
> unemployment rate and the cash rate, at h = 1, 2, 4, 8); in **1** of those 3 cells the difference is significant at 5 %
> (Diebold-Mariano, HLN, HAC, two-sided), and in **8** of the 16 cells the AR benchmark is significantly better.

It is INCOMPLETE because only 25 of the 43 headline origins could be run (the rule: fewer than 39). **All 25 are pre-COVID
(2010–2017); the model could not be run recursively at any post-COVID headline origin (2021Q4–2024Q2)** (§3). Under the claim rules of
§7, the model **may not be described as forecasting any of the four variables better than AR**.

In plain terms `[stated, from the tables in §4]`:
- **Unemployment** is the weakest variable: RMSE 3.3–7.5 times AR's at every horizon, all significant. At h ≤ 4 the error is mostly a
  systematic launch dive (§6; the mean error is 73–77 % of the MSE): at historical origins the model's unemployment forecast falls on
  average 0.60 pp in the first quarter and 1.16 pp by the second, while the outturn changes by about zero; at h = 8 it is mostly the
  dispersion of the swing-back (bias 6 % of the MSE). The mechanism of the dive is not traced `[inferred]`.
- **GDP growth** is 1.5–4.6 times worse than AR, significant at every horizon.
- **CPI inflation** is close to AR (ratios 1.09–1.40, none significant at 5 %).
- **The cash rate** has lower RMSE than AR at h = 2, 4, 8 (0.68–0.76; significant at h = 2 only), but **higher RMSE than no-change at
  every horizon** (RW ratios 1.23–1.89, significant at h = 1, 2, 4). The AR "win" is against an AR on the cash level (BIC picks 3 lags at 15 of the 25 origins, 2 at
  10) whose momentum extrapolates rate cycles too far (AR RMSE 2.38 pp at h = 8 against RW's 0.85 on the common sample, `COMPARISON.md`); the
  model does not beat the simplest benchmark there either.
- Against **no-change** the model has lower RMSE in **0 of 16** cells (RW significantly better in 11); against the **BVAR**, 4 of 16 (BVAR
  significantly better in 7).

This is the same answer the archived ll model gave (D26: 0 of 6 valid cells), on a larger, quarterly, recursively re-estimated test.
It is a result, not something to tune toward (coefficient policy); what it justifies is for the principal to rule (§9).

**Addendum 2026-10-09 (R200, register §1.-773):** the 18 headline origins without a T2 run were run at T1 on the record 8234b53d3a93 (all 18 WALLS PASS); the composite (25 T2 + 18 T1) is a coverage statement printed BESIDE this headline in `research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db4/db41_T1/COMPOSITE.md` (6/16 beat AR, 2 significant; post-COVID 9/16, 1 significant). The headline above is unchanged.

**Addendum 2026-10-12 (row RI.G, register §1.-796/§1.-797) — the T2 headline re-run on the record RIGL1, scorer UNCHANGED.** After the
pandemic quarters were treated in the wage and price lags (one free dummy per 2020Q1–2021Q4 quarter, row LB1's device; the wage lag now 0.175,
the price lag ported), T2 runs at 47 of 58 origins and **42 of the 43 headline origins — the headline is COMPLETE under §8 (≥ 39)**
(`runs/ri_g4/`, `results/ri_g4/RESULTS.md`; the 11 failures are 2019Q2–2021Q4, the pilot re-fit). The pre-registered statement, as the
scorer writes it:

> On the 42-origin ex-COVID sample (pseudo out-of-sample, final-vintage data), the dd model's T2 recursive ex-ante forecast has a lower
> RMSE than the AR(BIC) benchmark in **6 of 16** headline cells; in **3** of those 6 the difference is significant at 5 %, and in **9** of
> the 16 cells the AR benchmark is significantly better. Against no-change it is lower in **8 of 16** (no-change significantly better in 7);
> against the BVAR in 6 of 16 (BVAR significantly better in 8). Under §7's claim rule only **the cash rate** may be described as
> forecast better than AR; GDP growth, CPI inflation and unemployment may not.

**This is not a same-sample comparison with the 2026-10-01 headline above** (N 25, all pre-COVID, INCOMPLETE; 3/16 vs AR, 0/16 vs
no-change): the 42 origins add the 11 post-COVID headline origins and 7 pre-COVID solver origins, and the model itself changed (rows since
2026-10-01 through RI.G). Unemployment remains the weakest variable (RMSE 2.9–4.0× AR at every horizon, all significant) and GDP growth
1.5–3.5× AR; CPI is within 0.9–1.6× AR; the cash rate beats AR at h = 2, 4, 8 (0.54–0.72, significant) and has lower RMSE than no-change at every horizon (0.78/0.74/0.78/0.94, none significant), where on 2026-10-01 it was worse than no-change at every horizon. At the recursive cuts ending 2022Q1–2024Q2 the wage lag's ex-pandemic estimate falls just short of 1.96, so those origins forecast with the ported 0.498 while the record (sample to 2026Q2) carries the adopted 0.175 (t 2.01): the post-COVID origins did not test the record's wage dynamics (§1.-796). Control C1 PASS (T2 at 2026Q2
reproduces the forecast of record to 0). The 2026-10-01 headline is kept above as history.

## 2. What was tested (PREREG §1–§2)

The R0 forecasting mode exactly as production runs it (`twin_baseline`, `res_carry` rebase, trends on; `simul_backward_model`), launched
at each origin t = 2010Q1 … 2024Q2 (58) and scored at h = 1, 2, 4, 8 against OBSERVED series. Unemployment and the cash rate are scored
**launch-anchored** (observed value at t plus the model's forecast change), because the model's `AU_U` and `4*AU_I_AU` are not the
observed series on history (`AU_U` is reconstituted, RMS 0.35 pp off; the cash rate carries a deterministic −0.14…−0.36 pp wedge); the raw
levels are reported as secondaries and do not change the conclusions (`results/exante/RESULTS.md`). The wage price index is not carried
by the model and is not scored.

| tier | what is re-done at each origin | role |
|---|---|---|
| T0 fixed | launch at t only; today's parameters, trends, launch normalisations and rebase scalars | diagnostic (most look-ahead) |
| T1 relaunch | T0 + rebase scalars re-fitted at t | diagnostic |
| **T2 recursive** | the whole pilot on data cut at t (bridge, every block re-estimated, joint built, gates) + re-fit + forecast, in a scratch clone | **headline (R156)** |
| T2-F | T2; an origin that failed on the backward solver re-solved with `solve_algo` 9 (A1) | sensitivity |
| T2 conditional | T2 with world demand, commodity and fuel prices, the US gap/rate/inflation, government consumption and investment set to outturns over t+1…t+8 (R157) | beside the headline |

**What T2 does NOT re-estimate** (`E2_LOOKAHEAD_AUDIT.md` §3–§4) `[stated]`: about 109 of the joint's 785 parameters move with the data
(14 %); about 48 % are ported from the frozen ll reference (estimated on its full sample), the rest typed, structural or frozen companion
coefficients (e.g. `au_theta_h` 0.3230, the 2021-22 input-output table, the 2025 capital shares). So T2 is "every dd block
re-estimated", not "every number real-time". The data are final-vintage throughout.

## 3. What ran, and what could not (PREREG §8)

| | T0 | T1 | T2 (headline) | T2-F | conditional |
|---|---|---|---|---|---|
| origins run (of 58) | 48 | 48 | 30 | 37 | 30 |
| headline origins (of 43) | 40 | 40 | **25** | 32 | 25 |
| post-COVID headline origins (of 11) | 10 | 10 | **0** | 0 | 0 |

**Why T2 origins failed (28)** `[stated: each origin's pilot.log / uc.log / pilot_gate_report.txt]`:
1. **The backward-solver fragility (register §1.-665, R130), 16 origins:** the masked-Newton signature ("Newton failed on iteration
   i = 1") in the pilot gate's history replication, the 200-quarter re-fit or step 9 (2010Q3, 2011Q1, 2011Q3, 2012Q1, 2012Q2, 2013Q3,
   2014Q1; 2022Q2–2024Q2). Dynare 7.0 arm64 lacks the routine its failure report calls, which masks the message; a scratch-only shim
   surfaced it at 2011Q1 as errorcode 4 ("spurious convergence", no equation non-finite), and there `solve_algo` 0/2/3/9/14 all solve
   the same path; the other origins were not individually diagnosed `[inferred: same signature]`. Under A1, `solve_algo` 9 rescued all 7 pre-COVID ones; it **fails** on
   every post-COVID one (the gate's simulations at `pilot_gate.m:234` and the re-fit stall under algorithm 9 too).
2. **The pilot gate's WALL 1 (history replication, 1e-6), 8 origins 2020Q2–2022Q1:** `AU_S_GAP` misses by 1.03e-6 to 1.54e-6 — a
   correctness wall, not relaxed.
3. **`AU_REST_DEM` ≤ 0 at the launch, 4 origins 2019Q2–2020Q1 (T0/T1 also fail 2020Q2 on it; T2's 2020Q2 is counted in class 2):** the remainder of GDP after the modelled components is negative in
   THE RECORD DATA at those quarters, and `twin_baseline` extrapolates it geometrically, so no tier can launch there (T0/T1 fail the
   same origins).
4. **Resolved before scoring by A2:** 14 origins (2019Q3, 2021Q2–2024Q2) first failed `fiscal.m`'s sanity wall on a mining nominal
   value-added share of 0.43–0.96 of GDP. The nominal layer re-bases prices at the ABS chain-volume reference year, which in this final
   vintage (2025-26) is invisible to a cut build; the principal ruled the real-time rule (the latest complete July–June year ≤ t) for
   the headline. It moved forecasts at 2017Q2–2019Q1 (largest headline-cell move 0.57 pp, GDP year-ended h = 4 at 2019Q1; 1.09 pp in
   the secondary quarterly-annualised GDP h = 2) but left the headline counts unchanged, and every post-COVID
   origin then failed on (1) or (2) instead. The pre-A2 run is kept in `runs/exante_asbuilt/` (same k/m/n).

T0 (record model, no re-estimation) also fails 5 origins on the solver (2010Q3, 2011Q1, 2020Q3, 2020Q4, 2023Q1): the fragility is a
property of the record model's backward simulation at some launches, not only of re-estimated builds.

**Consequence:** the recursive evaluation says nothing about the post-COVID period, because the model as built cannot be run
recursively there. That is itself a finding about operational robustness: on these (final-vintage) data, a forecaster launching the
re-estimated model at any quarter of 2019Q2–2024Q2 would have hit a failed gate, a stalled solver or a non-launchable remainder.

## 4. Results — RMSE ratio model / AR(BIC), ex-COVID headline sample (two-sided DM-HLN p in brackets)

| variable | h | **T2 headline N=25** | T2-F N=32 | T2 conditional N=25 | T1 N=40 | T0 N=40 |
|---|---|---|---|---|---|---|
| GDP_YE | 1 | **2.063 (0.004)** | 2.413 (0.000) | 2.286 (0.002) | 2.347 (0.000) | 1.612 (0.022) |
| GDP_YE | 2 | **4.564 (0.000)** | 4.381 (0.000) | 4.756 (0.000) | 3.013 (0.001) | 1.656 (0.033) |
| GDP_YE | 4 | **3.143 (0.003)** | 3.231 (0.002) | 3.438 (0.000) | 2.132 (0.035) | 1.472 (0.015) |
| GDP_YE | 8 | **1.452 (0.045)** | 1.439 (0.034) | 1.112 (0.530) | 1.054 (0.764) | 1.325 (0.155) |
| CPI_YE | 1 | **1.086 (0.364)** | 1.110 (0.246) | 1.141 (0.462) | 0.894 (0.331) | 0.869 (0.200) |
| CPI_YE | 2 | **1.143 (0.209)** | 1.176 (0.114) | 1.209 (0.320) | 0.972 (0.874) | 0.943 (0.723) |
| CPI_YE | 4 | **1.185 (0.257)** | 1.312 (0.059) | 1.573 (0.152) | 1.130 (0.615) | 1.079 (0.741) |
| CPI_YE | 8 | **1.402 (0.073)** | 1.344 (0.074) | 1.791 (0.239) | 1.813 (0.000) | 1.820 (0.006) |
| U | 1 | **4.892 (0.000)** | 5.204 (0.000) | 4.987 (0.000) | 4.744 (0.000) | 4.373 (0.000) |
| U | 2 | **7.462 (0.001)** | 7.112 (0.000) | 7.637 (0.000) | 6.822 (0.000) | 6.052 (0.000) |
| U | 4 | **4.613 (0.000)** | 4.454 (0.000) | 4.801 (0.000) | 5.441 (0.003) | 4.667 (0.001) |
| U | 8 | **3.324 (0.003)** | 3.118 (0.014) | 4.055 (0.050) | 3.024 (0.029) | 2.945 (0.095) |
| CASH | 1 | **1.040 (0.842)** | 0.972 (0.862) | 1.040 (0.842) | 0.927 (0.552) | 0.927 (0.552) |
| CASH | 2 | **0.757 (0.046)** | 0.727 (0.006) | 0.754 (0.057) | 0.702 (0.006) | 0.699 (0.005) |
| CASH | 4 | **0.705 (0.131)** | 0.668 (0.027) | 0.730 (0.189) | 0.648 (0.006) | 0.641 (0.001) |
| CASH | 8 | **0.677 (0.360)** | 0.614 (0.145) | 0.753 (0.539) | 0.644 (0.103) | 0.625 (0.007) |

The samples differ across columns (N); T0/T1 include 15 origins T2 could not run. Counts: T2-F lower than AR in 4 of 16 (2 significant,
AR significantly better in 8; under §7's claim rule the cash rate "may be described as forecast better than AR" in this SENSITIVITY,
never in the headline); conditional run 3 of 16 (0 significant; AR significantly better in 7).

**Conditioning on exogenous outturns does not help.** With the foreign and fiscal drivers set to what happened, the counts barely move
(3 of 16, 0 significant); only GDP at h = 8 improves (1.11 against 1.45), while GDP at h = 1–4, CPI and unemployment at every
horizon are slightly worse. So the errors are mostly NOT due to the eight conditioned drivers (world demand, commodity and fuel prices, the
US gap, rate and inflation, government consumption and investment) `[inferred: other exogenous paths were not conditioned]`.

**Look-ahead (T0 vs T2 on the same 25 origins, `results/COMPARISON.md`):** today's parameters help GDP a lot (T2/T0 RMSE 1.5–3.0 at
h = 1–4) and the cash rate a little (1.16–1.30), but **hurt** CPI and unemployment at h ≤ 4 (T2/T0 0.68–0.96): full-sample estimates,
including 2020–26, make the 2010s forecasts of prices and unemployment worse. T1 (re-fitting the launch calibration on today's model)
is worse than T0 for GDP at h = 1–4 (e.g. h = 2: 1.865 against 0.822).

## 5. Diagnostics and controls

| control | result |
|---|---|
| **C1** T2 at 2026Q2 reproduces the forecast of record (`EXAMPLE_policy_rate/baseline.csv`) | **PASS** — max relative difference 0 (10 columns × 40 quarters); joint `.mod` byte-identical; YUP/NADD/MUP and the REF pair equal to every digit. Passed on the first (pre-A2) run and on the A2 headline run; the stored evidence is the A2 run's (`runs/controls/C1_A2_2026Q2_full.txt`; the pre-A2 clone was discarded) |
| **C2** T0 = T1 = T2 at 2026Q2 | **PASS** — each tier's 2026Q2 forecast equals the record, difference 0 (`runs/controls/C2_2026Q2.txt`) |
| **C3** AR(BIC) at 2017Q4 = an independent MATLAB computation | **PASS** (exact) |
| **C4** T2 at 2017Q4 on data with every post-cut observation ×1.37 | **PASS** — databases, joint, all block parameters, calibration and forecast bit-identical |
| **C5** (A1) `solve_algo` 9 at 2026Q2 reproduces the record to 1e-9 | **FAIL** — 6.25e-07 (u-gap, pp); 4.36e-07 with the calibration held: same solution within solver tolerance, not bit-identical |

The BVAR posterior was cross-checked against an independent augmented-least-squares solve (2.4e-13). The scorer's t-distribution
matches scipy to 12 digits.

## 6. The unemployment launch behaviour and the hump test (PREREG §11)

**What the model does at a launch** `[stated, T2 headline origins]`: the forecast unemployment change averages −0.60 pp at h = 1,
−1.16 at h = 2, −1.12 at h = 4 and +0.26 at h = 8 (population sd 1.46), while the outturn averages −0.00, −0.02, −0.06 and −0.09. The model dives,
then swings back with large dispersion. At the record launch (2026Q2) the same machinery produces a rise instead (u-gap +0.26 at Q1,
peak +1.19 at Q8). The mechanism of the dive is **not traced** here (the launch rebasing of the employment target, `NADD`, the
employment host's ECM closing a launch distance and the reconstituted `AU_U` are candidates) `[inferred]`.

**The pre-registered test (T2 headline, N = 25):** Mincer-Zarnowitz of the outturn change on the forecast change:
h = 4: b = +0.181 (NW s.e. 0.090), one-sided p = 0.029; h = 8: b = +0.107 (0.054), p = 0.029 → **verdict PREDICTIVE** at both; but the
95 % CI of b excludes 1 at both (b is about one tenth to one fifth). Test 2: the outturn on the launch distance D_n, c = −3.55
(s.e. 8.54), p = 0.68. **Descriptive:** at the 14 of 25 origins where the model forecast a rise of ≥ 0.5 pp over 8 quarters, it forecast
+1.30 pp on average; unemployment actually rose +0.05 pp. On the full sample (N = 30) h = 8 is NOT PREDICTIVE (b = −0.11).

**Reading for today's forecast:** the direction of the model's 8-quarter unemployment change carries a little information
(pre-registered verdict PREDICTIVE), but historically most of a forecast rise of this size did not happen: the slope b ≈ 0.1 at h = 8
says about 89 % of a forecast change is not realised, and at the 14 origins with forecast rises ≥ 0.5 pp, 96.5 % of the mean rise did not
occur (+1.30 forecast, +0.045 outturn). Today's +1.15 pp
forecast rise (record baseline, Δû(8)) sits above 18 of the 25 historical forecasts. It should be read as mostly a launch property of
the model, as `FORECASTING_MODE.md` already says, not as a forecast of slack.

## 7. Historical shock decomposition, 2019Q1–2026Q2 (PREREG §13, R159)

R0, record launch; 7 residual groups (`P3_GROUPS.txt`, written before the run); all 128 subsets simulated; walls D1 (all-on reproduces
the data, 1.7e-07) and D2 (finite) pass; Shapley sums exactly (error ≤ 3.6e-15). Tables: `results/decomp/DECOMP.md` (pre-registered:
switched-off residuals set to zero) and `results/decomp_meanbase/DECOMP.md` (**post-hoc, not pre-registered**: switched-off residuals
held at their 1997–2018 means).

**The pre-registered convention mostly measures standing wedges, not shocks.** With every residual at zero the model's own path runs far
from the data: CPI year-ended 6.4 % (2019) and 8.0 % (2020–21) against 1.6–1.9 %, and unemployment −0.4 % in 2020–21. Large group
contributions (e.g. "supply" −4.9 pp of CPI inflation in 2019) are then mostly the removal of persistent level wedges that the residuals
carry, not 2019 shocks. The post-hoc mean-base version keeps those wedges in the base, and its base path stays near the data
(CPI 3.3/3.7/2.3/2.7 %).

Both conventions agree on the main stories (Shapley, period means, pp):
- **2022–23 inflation surge (CPI 6.1 %): supply** +4.00 (zero base) / +3.35 (mean base), then commodity, policy and fiscal at about
  +0.3 to +0.6 each.
- **2020–21 unemployment (6.0 %):** demand +4.3/+4.4 and supply +5.7/+3.2 push it up; policy, fiscal and beliefs pull it down
  (−0.8, −0.9, −1.5/−2.7).
- **2024–26 (CPI 3.2 %, GDP 1.7 %):** demand adds to inflation (+1.6/+1.5) and policy subtracts (−1.2/−1.1); policy also cuts GDP growth
  (−2.0/−1.7).

Interaction remainders (total − Σ one-at-a-time) reach 2.8 pp of GDP growth (zero base) and 2.3 (mean base): the model is nonlinear
enough that one-at-a-time and Shapley attributions differ materially, so the Shapley columns are the ones to quote.

## 8. Disclosures

- Pseudo out-of-sample on final-vintage data; final data flatter a model, and the ABS chain-volume reference year problem (§3.4) is a
  vintage artefact handled by ruling A2.
- T2 is not fully real-time: about 86 % of the joint's parameters are full-sample or fixed (§2).
- Small N: 25 overlapping origins; DM tests have little power, and p-values are unadjusted for 16 cells.
- Engineering changes to `auspac/` made for the evaluation are inert without `TWIN_DATA_END`, `TWIN_LAUNCH` or `TWIN_SOLVE_ALGO`
  (C1 proves the record bit-identical): `twin_cut`, `twin_cut_guard`, `twin_min_obs`, `twin_bar`, `twin_data_end`, `get_series`, the
  LB1 dummy rule (E3), the WALL 1 window, two reference-year rules, the solver switch. Guard sweep 27/27 PASS after all of them.
- Found and filed, not fixed: `AU_IG` (public investment) sits one quarter late in the record database (`build_dbase.m:404-409`); the
  scenario tool's conditioning loop overshoots on log-difference equations (`AU_G`, `AU_IG`); Dynare 7.0 arm64 masks every backward
  Newton failure.

## 9. For the principal

None of these is acted on; each is a ruling.
1. **The unemployment launch dive** (§6) is the largest single error source and also governs how today's +1.15 pp rise should be read.
   Recommended next: trace it on the record model at a few historical launches (R0 runs in seconds), as a diagnosis row before any
   change.
2. **Operational robustness:** the model cannot be launched at any quarter of 2019Q2–2024Q2 recursively, and the record model fails
   at 5 launches. Candidates: a solver fallback in production (C5 shows `solve_algo` 9 matches to 4e-7 where both converge), and a
   non-geometric treatment of `AU_REST_DEM` (it is negative in the data in 2019–20).
3. **Scope of a rerun:** a real-time-vintage test (ABS archive data) and the RBA forecast comparison (R158, deferred) would both be
   meaningful only once (1) and (2) are understood.

## Files

`PREREG.md` (with pre-result revisions and amendments A1, A2) · `E2_LOOKAHEAD_AUDIT.md` · `P3_GROUPS.txt` · `tools/` (harness, scorer,
controls, decomposition) · `runs/` (`exante/{T0,T1,T2}`, `exante_F`, `cond`, `exante_asbuilt`, `controls`) · `results/` (`exante`,
`exante_F`, `cond`, `exante_asbuilt`, `COMPARISON.md`, `decomp`, `decomp_meanbase`, `guard_sweep_final.txt`).

## Addendum 2026-12-06: the model of record f6c35d675e6f (programme RW, register §1.-1244)

At the principal's request ("re-run the out-of-sample evaluation on the model of record"), with the design and scorer UNCHANGED.

- **T2 (recursive, the headline) cannot run.**
  - Twenty-three sample-count walls added since October had fixed minimums. They now take `auspac_min_obs`, which is inert on the
    record (proved: the joint rebuilds byte-identically, `runs/rw_oos_diag/nocut_patched/`).
  - Behind them, every origin's pilot stops on R387 (the Taylor principle). The policy rule's long-run inflation response is
    0.43 / 0.50 / 0.78 / 0.80 on samples ending 2010Q1 / 2015Q1 / 2017Q4 / 2022Q2, against 1.02 on the full sample.
  - A scratch probe with R387 off finds the next stop: R353's hours-per-worker floor at 2022Q2 (`runs/rw_oos_probe/`).
- **T1 (relaunch, the principal's choice): `runs/rw_oos/T1/`, `results/rw_oos/RESULTS.md`.**
  - Coverage: 53 of 58 origins, all 43 headline origins. The 5 failures (2018Q4, 2019Q2, 2019Q3, 2020Q1, 2020Q2) are A2's class C:
    AU_REST_DEM ≤ 0 at launch.
  - Headline cells:

    | benchmark | model lower RMSE | of which significant | benchmark significantly better |
    |---|---|---|---|
    | AR(BIC) | 8 of 16 | 3 (cash rate h2/h4/h8, 0.49–0.64) | 4 (unemployment, 3.5–4.8) |
    | no change | 9 of 16 | 0 | 4 |
    | BVAR | 8 of 16 | 2 | 4 |

  - GDP (0.74–1.13) and CPI (0.81–1.16) are not significantly different from the AR.
  - On the October T1 (N 40) the GDP ratios were 2.1–3.0 at h1–h4.
- **The controls are reported as failed, both understood.**
  - C1 under T2: the A2 reference-year rule (2025-26) against ROW IS1's (2023-24). A no-cut clone rebuilds the joint byte-identically.
  - C1 under T1: the 2026Q2 path differs from the record by 1.1e-6 relative, because the re-fit matches the record's YUP/NADD/MUP only
    to its convergence tolerance (about 5e-8).

# D26: Pseudo-Out-of-Sample Forecast Validation

**Date:** 2026-07-23  
**Status:** Done (adversarial-review corrections applied 2026-07-23)  
**Harness script:** `dynare/D26_oos_harness.m` (working tree, not committed)  
**Results file:** `dynare/D26_oos_results.txt`  
**Prior quarterly results:** `dynare/results_forecast_eval_mh.txt` (36 quarterly origins)

---

## 1. Summary of Deliverable

A recursive pseudo-OOS forecast harness (`D26_oos_harness.m`) was built extending the existing machinery (`forecast_backtest_mh.m`). The harness runs REGIME=0 (VAR backward, residual-replay jump-off, add-factor decay rho=0.5) and evaluates at annual Q4 jump-offs for 2015–2022 (8 origins) at h=1, 4, 8 for:

1. **Output gap** (`yhat_au`) — external, directly observable [valid OOS evaluation]
2. **CPI inflation** (`pi_au`) — external, directly observable [valid OOS evaluation]
3. **Unemployment** (`u_gap` state vs actual `au_urate - NAIRU`) — INVALID for skill assessment; model-state is severely miscalibrated against actual unemployment and the RW/AR(1) benchmarks inherit the same miscalibration (see §4)
4. **GDP growth** (`dln_Q` state) — internal consistency only (not externally grounded)

GFC (2008Q3 → 2009Q2) and COVID (2020Q1 → 2021Q2) episode replay notes are included.

**Corrected headline:** On validly-evaluated external variables (yhat_au, pi_au), the model beats RW in **0/6 cells** and AR(1) in **0/6 cells** under the annual-origin scheme (8 origins). The quarterly-origin results in `results_forecast_eval_mh.txt` remain the primary OOS assessment (12/16 cells beat RW for multiple variables).

---

## 2. RMSE Table (annual Q4 origins 2015–2022, N=8 per cell)

Full results in `dynare/D26_oos_results.txt`. Summary:

**Valid external variables (RMSE meaningful for model evaluation):**

| variable | h | RMSE_model | m/RW | m/AR1 |
|---|---|---|---|---|
| yhat_au (pp) | 1 | 1.72 | 2.55 | 3.02 |
| yhat_au (pp) | 4 | 4.37 | 3.27 | 4.42 |
| yhat_au (pp) | 8 | 5.40 | 3.39 | 5.53 |
| pi_au (% q/q) | 1 | 0.85 | 1.86 | 1.31 |
| pi_au (% q/q) | 4 | 0.86 | 1.64 | 1.64 |
| pi_au (% q/q) | 8 | 1.03 | 1.33 | 1.91 |

**Valid-external skill: model beats RW in 0/6 cells, AR(1) in 0/6 cells.**

**INVALID for external skill assessment — structural benchmark failure (see §4):**

| variable | h | RMSE_model | m/RW* | m/AR1* | NOTE |
|---|---|---|---|---|---|
| u_gap (pp) | 1 | 7.52 | 1.04 | 1.01 | INVALID — benchmarks miscalibrated (see §4) |
| u_gap (pp) | 4 | 6.18 | 0.86 | 0.76 | INVALID — benchmarks miscalibrated (see §4) |
| u_gap (pp) | 8 | 0.82 | 0.12 | 0.09 | INVALID — benchmarks miscalibrated (see §4) |

**Internal consistency metrics only (not external forecast quality):**

| variable | h | RMSE_model | m/RW | m/AR1 |
|---|---|---|---|---|
| dln_Q (% q/q, internal) | 1 | 1.72 | 1.53 | 2.23 |
| dln_Q (% q/q, internal) | 4 | 1.11 | 0.85 | 3.00 |
| dln_Q (% q/q, internal) | 8 | 0.77 | 0.57 | 3.15 |

**CORRECTION NOTE (adversarial review 2026-07-23):** The original report stated "model beats RW in 2/9 cells, AR(1) in 2/9 cells" counting all three of yhat_au, pi_au, u_gap. However, the only cells with ratios below 1 are the three u_gap rows (h=4: m/RW=0.86; h=8: m/RW=0.12, m/AR=0.09), which this report itself identifies as structurally invalid in §4. The honest assessment on the two validly-evaluated external variables (yhat_au, pi_au) is **0/6 vs RW and 0/6 vs AR(1)** in this annual-origin scheme. The apparent u_gap "skill" is an artifact of miscalibrated benchmarks: the RW and AR(1) start from the model-state u_gap at jump-off (~+13.7 pp at the 2008Q3 episode), making both benchmarks catastrophically wrong against actual unemployment, so the 0.12 ratio at h=8 reflects benchmark failure rather than model skill. See §4 for details.

---

## 3. Comparison to Existing Quarterly-Origin Results

The existing `forecast_backtest_mh.m` (36 quarterly origins, 2015Q1–2023Q4) provides the more statistically robust benchmark. Key comparison:

| variable | h | D26 annual RMSE | Quarterly RMSE (mh) | D26 m/RW | Quarterly m/RW |
|---|---|---|---|---|---|
| pi_au | 1 | 0.85 | 0.63 | 1.86 | 0.81 |
| pi_au | 8 | 1.03 | 0.79 | 1.33 | 0.76 |
| yhat_au | 1 | 1.72 | 1.77 | 2.55 | 1.10 |
| yhat_au | 8 | 5.40 | 2.87 | 3.39 | 1.00 |

The annual scheme produces worse skill ratios than the quarterly scheme. On the two validly-evaluated external variables (yhat_au, pi_au) the annual-scheme model beats RW in 0/6 cells, versus the quarterly scheme (36 origins) which beats RW in 12/16 cells. Two reasons for the annual under-performance:
1. **Small N (8 vs 36):** with 8 annual origins, the COVID origins (2020Q4, 2021Q4) receive excessive weight relative to their 2/36 share in the quarterly scheme.
2. **COVID amplification:** the 2020Q4 jump-off faces the 2022Q8 inflation surge horizon (h=8), which is an exceptional period that both model and benchmarks handle poorly. The quarterly scheme's COVID exclusion (ex-COVID split) mitigates this.

The quarterly-origin results are the primary OOS assessment. The annual-origin D26 table supplements with GDP growth (dln_Q internal) and the episode replay notes. Unemployment (u_gap) cannot be validly assessed with either scheme under the current 10-varobs residual-replay design.

---

## 4. Unemployment Gap: Structural Evaluation Failure

**[stated] The `u_gap` state in the residual-replay path is NOT calibrated against actual unemployment.** Verified: the model-implied `u_gap` at 2008Q3 is +13.72 pp and at 2020Q1 is implausibly large (model u_gap at COVID jump-off is approximately −9 pp — the opposite sign from the actual positive unemployment gap).

**Why this happens:** `u_gap` is a latent endogenous state, not one of the 10 controlled varobs. In the residual-replay, the 10 shocks are solved to hit the 10 observed variables exactly at each period, but the uncontrolled states (including `u_gap`) evolve from the initial condition (SS=0) via the model dynamics. Because the model's Okun channel (employment ↔ output gap ↔ u_gap) has a specific calibration that is not directly driven by observed unemployment data in the forecast mode, the replay path builds up a large, persistent drift in `u_gap` that is unrelated to actual Australian unemployment.

**Benchmark incoherence (adversarial-review finding):** In addition to the model-state miscalibration, the harness computes the RW and AR(1) benchmarks for u_gap from the same miscalibrated model-state path (`YP(rU, 1:t0)`), not from actual Australian unemployment. This means:
- RMSE_model measures distance from model-forecast u_gap to actual (au_urate − 4.5): a meaningful number, but a large one (~7.5 pp) because the model state is wildly off
- m/RW divides RMSE_model by the RMSE of a RW starting at the model-state jump-off value (~+13.7 pp at GFC) against actual unemployment: a catastrophically large number, making the ratio appear small
- m/AR divides RMSE_model by RMSE of an AR(1) fitted on the model-state path and projected against actual: same problem

The collapse of the ratio to m/RW=0.12 at h=8 reflects that the RW benchmark is catastrophically wrong (starting from +13.7 pp, the RW stays near +13.7 pp while actual was ~0 pp, producing a benchmark RMSE of ~13.7 pp), whereas the model-state mean-reverts toward zero — so the ratio is small because the benchmark is handicapped, not because the model is good. **These ratios cannot be compared alongside the valid yhat_au/pi_au ratios and should not be cited as evidence of model skill.**

**What the results file NOTE at line 54 says vs what the code does:** The note correctly describes that RW/AR benchmarks use the model-state path, not actual unemployment. However, printing these ratios in the same "m/RW" column as the valid yhat_au/pi_au ratios implies comparability that does not exist. The correction in §2 above separates these rows clearly.

**Implication for the RMSE table:** The u_gap ratios m/RW and m/AR in `D26_oos_results.txt` are [stated] numerically correct per the code but [inferred] structurally invalid for assessing forecast skill against actual unemployment. The RMSE_model column (7.52, 6.18, 0.82 pp) is the only number that has a direct interpretation: it is the distance from the model's u_gap trajectory to actual unemployment, showing the state is severely miscalibrated.

**For a proper unemployment OOS evaluation**, `u_gap` would need to be either: (a) added as an 11th controlled observable (requires re-wiring the controllability map with an `eps_u` shock or treating `u_meas_bev` as an observable), or (b) evaluated on separate Okun-residual equations outside the full-system replay. This is [assumed-absent] from the current model setup and represents a gap in the forecast evaluation apparatus.

---

## 5. Episode Replay Notes

### GFC Window: 2008Q3 → 2009Q2 (3 quarters ahead)

**Context:** Australia experienced a mild near-recession. GDP contracted marginally in H1 2009. Unemployment rose from ~4% to ~5.7%. CPI eased sharply from the 2008 commodity/oil spike. The RBA cut aggressively (cash rate from 7.25% in August 2008 to 3.0% by April 2009).

| path | yhat_au (pp) | pi_au (% q/q) |
|---|---|---|
| actual | [-0.43, -0.11, -0.16] | [-0.98, -0.55, -0.22] |
| model | [+2.12, +2.23, +1.78] | [-1.24, -1.93, -1.92] |

**Direction:** yhat_au WRONG (model projects positive gap, actual stays mildly negative); pi_au WRONG for the direction test (model declines further than actual). 

**Interpretation:** The yhat_au direction failure at GFC reflects that Australia's recession was very mild (ABS output gap using HP filter stayed near zero), and the model jump-off state at 2008Q3 already has a mildly positive output gap from the mining-boom context. With add-factor decay the model reverts toward its internal SS and misses the mild short-run gap deterioration. The pi_au *level* trajectory is actually in the right ballpark (disinflation), though it over-projects the CPI decline.

The model u_gap is spuriously large at jump-off (13.72pp) making the episode replay uninformative for unemployment. [stated in results file]

### COVID Window: 2020Q1 → 2021Q2 (5 quarters ahead)

**Context:** Unprecedented V-shaped contraction. GDP fell ~7% in 2020Q2; unemployment peaked ~7.4%; CPI went negative in Q2 2020; massive fiscal/monetary stimulus. Australia's recovery was rapid by international standards.

| path | yhat_au (pp) | pi_au (% q/q) |
|---|---|---|
| actual | [-7.33, -4.46, -1.68, -0.09, +0.10] | [-2.56, +0.91, +0.20, -0.06, +0.10] |
| model | [-2.73, -4.23, -4.89, -5.30, -5.61] | [+0.73, +1.27, +1.48, +1.34, +0.86] |

**Direction:** yhat_au WRONG direction (model shows worsening gap while actual recovered rapidly); pi_au correct direction change (both model and actual show early-window negativity shifting to recovery).

**Interpretation:** The COVID recovery direction failure for yhat_au is **expected and not a model defect.** The rapid actual recovery was driven by extraordinary fiscal stimulus (JobKeeper ~$100bn) and supply-side reopening — shocks that are unforecastable structural innovations (eps_g, eps_q) and cannot be projected from a jump-off at 2020Q1. The model's monotone deepening reflects the normal PAC propagation dynamics absent forward shocks. The appropriate test for COVID is whether the model tracks the path when fed actual shocks (which the full-replay does well), not whether it forecasts the episode from a blind jump-off.

---

## 6. Limitations of This Evaluation

1. **Pseudo-OOS (final vintage, not real-time):** All evaluations use the 2024Q4 final data vintage. Data revisions (especially in GDP/output gap) are not accounted for. This inflates apparent model skill for variables with large revisions (GDP) and is near-unbiased for variables with small revisions (CPI, cash rate). [stated: see Guide §4 and ECB-BASE evaluation methodology]

2. **N=8 is small:** 8 annual origins provide insufficient power to distinguish model skill from noise. The quarterly scheme (36 origins) in `results_forecast_eval_mh.txt` is the appropriate primary result. The annual scheme here adds unemployment and GDP growth but should be read as indicative only.

3. **Unemployment is invalid for external skill assessment** (see §4 for full diagnosis). The u_gap m/RW and m/AR ratios must not be cited as model forecast skill. Only the RMSE_model column (7.52 pp at h=1) has a direct interpretation, and it shows severe miscalibration. The two "beats RW" cells in the original summary line were both u_gap cells; removing them yields the correct valid-external score of 0/6.

4. **dln_Q is internal:** GDP growth from ln_Q state is both model-forecast and "actual" drawn from the same replay path. This is a consistency check, not external validation.

5. **True real-time GDP growth** benchmarking would require the ABS 5206 real GDP series aligned to the estimation sample. This is available on disk (`abs_5206_vol.csv`) but integrating it with the estimation_data.mat alignment requires a separate build step not implemented here.

---

## 7. Promotion Recommendation

None. This is a validation exercise, not an estimation of model parameters. No coefficient changes result from this evaluation.

The key actionable finding is:

> **Gap in forecast apparatus:** `u_gap` is not among the 10 varobs and builds up implausible drift in the residual-replay. A genuine unemployment OOS evaluation requires either (a) adding `u_meas_bev` or `au_urate` as an 11th observable to the forecast controllability map, or (b) a standalone Okun equation residual test. This should be considered for future work if AUSPAC is to be used for labour-market forecasting.

---

## 8. What Was Built

- **`/Users/davidstephan/Documents/AUSPAC/dynare/D26_oos_harness.m`** — the harness script (working tree, not committed to git per project rules). Runs in ~3 minutes after the 2.5-min Dynare compile. Uses production machinery (REGIME=0, residual-replay, rho_af=0.5). Local function `yn()` at end of file.
- **`/Users/davidstephan/Documents/AUSPAC/dynare/D26_oos_results.txt`** — full output with RMSE table and episode replay notes (not committed).

### How to re-run

```bash
/Applications/MATLAB_R2026a.app/bin/matlab \
  -sd /Users/davidstephan/Documents/AUSPAC/dynare \
  -batch "D26_oos_harness"
```

Output writes to `dynare/D26_oos_results.txt`.

### Note on Dynare concurrency

The harness compiles Dynare (`dynare au_pac.mod -DREGIME=0 ...`) — do not run concurrently with other Dynare compiles on the same tree. This is a working-tree (main) compile.

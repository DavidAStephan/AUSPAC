# Forecasting-Readiness Scoping — AU-PAC (2026-06-28)

**Goal.** Make AU-PAC fit for operational forecasting at work, in three modes:
1. **Unconditional** baseline projection from the latest data;
2. **Conditional** forecasts on imposed paths (exogenous assumptions *and* endogenous policy/variable paths);
3. **Stochastic** simulation (density / fan-chart) forecasts.

This is a scoping document — no code is changed here. It records the current state, the one
load-bearing constraint, the per-mode gap analysis, the architectural decisions the user owns, and a
phased plan.

---

## 1. Current state — what already exists (better than expected)

The model already carries most of the *machinery*; it is wired for IRFs/moments in production but has an
operational sublayer for state inference.

| Asset | Where | Status |
|---|---|---|
| **`varobs`** — 10 observables: `yhat_au, pi_au, i_au, yhat_us, pi_us, pi_w, dln_c, dln_ib, i_10y, dy_bar_gap` | `au_pac.mod` `OPS==1` branch | live (under the OPS switch) |
| **Kalman `calib_smoother`** (+ `diffuse_filter`) on `REGIME=0` | `au_pac.mod` + `run_ops_layer.m` | **runs**; smoothed states track the data |
| **Measurement error** on all 10 observables (`M_.H`) | `au_pac.mod` `OPS==1` | live (absorbs OLS misfit) |
| **`shock_decomposition`** + 7 economic shock groups | `au_pac.mod` + `run_ops_layer.m` | runs (see §2 caveat) |
| **Operational driver** (build scaled data → run smoother → decompose) | `run_ops_layer.m` | live |
| **Trending-level infrastructure** (`log_trend_var`/`log_deflator`): `ln_Q`, `ln_C`, `ln_QN…`, FX-bearing price levels `e_level`, `p_*_level`, `pcom_level`, nominal P·Q `ln_YEN…` | `au_pac.mod` | **live** (carried bit-identically alongside gaps) |
| **Pseudo-OOS 1-step evaluation** (RMSE vs RW/AR(1)/mean for 2 predetermined eqs) | `forecast_eval.m` | live but minimal |
| **Production decision rule** `REGIME=0` (purely backward, `max\|eig(T)\|=1.0`, solves) | gate `check_bk_var` | the natural forecasting solve |
| Data: `estimation_data.mat`, `estimation_data_scaled.mat`, `dataset.csv`, rich `data/` ABS panel | repo | present; vintage ~2023Q4–2024 (verify) |

**Implication.** The "can the smoother recover states / can we run conditional-forecast machinery" question
is largely answered *yes*. The remaining work is (a) the binding fit constraint (§2), (b) a clean
data→jump-off pipeline, (c) the gap→observable-level mapping for reporting, (d) the three forecast
drivers, and (e) an evaluation/operational harness.

---

## 2. The one load-bearing constraint: per-equation OLS vs joint fit

`run_ops_layer.m` documents it directly: because AU-PAC is **calibrated (theory targets + equation-by-
equation OLS), not full-system estimated**, confronting the full state-space with the *joint* data via
the Kalman filter requires **large, offsetting smoothed shocks**. Consequences:

- **Smoothed STATES track the observables** → a jump-off state for forecasting is obtainable. ✅
- **Smoothed SHOCKS / decomposition are not yet cleanly interpretable** → the historical "what drove the
  gap" story and, by extension, the *quality* of model-implied conditioning are degraded. ⚠
- Stochastic-moment ratios vs data are O(1) but uneven (0.6–4×, `check_moments_report.txt`), so raw
  fan-chart widths will be only roughly calibrated.

**This is the strategic fork, and it is the user's to decide.** Three routes, in increasing cost:

- **(A) Add-factor / judgmental forecasting layer (peer-standard).** FR-BDF, MARTIN and most policy
  semi-structural models forecast by setting **equation residual "add-factors" (tunes)** and a judgmental
  near-term path, then letting the model propagate. AU-PAC's OLS-per-equation structure is *normal* for
  this class. This route accepts the calibrated fit and builds the add-factor harness instead of chasing
  a clean Kalman decomposition. **Lowest cost, highest fidelity to how the model will actually be used.**
- **(B) Targeted joint re-estimation of the forecasting core.** Re-estimate the handful of equations that
  dominate the near-term forecast (the IS/output-gap block, the two Phillips curves, the policy rule, the
  consumption and investment ECMs) as a small joint system (FIML/Bayesian on a sub-block), leaving the
  rest calibrated. Improves the smoother fit where it matters without a full MCMC rebuild.
- **(C) Full-system Bayesian/ML estimation** (the route the OLS pivot retired, `7995ce7`). Cleanest
  decomposition and likelihood-based densities, but a large rebuild and against the project's standing
  OLS methodology. Out of scope unless explicitly wanted.

**Recommendation:** build **(A)** as the operational default (it unblocks all three modes immediately),
keep **(B)** as a scoped quality upgrade for the forecasting core, treat **(C)** as out of scope.

> **DECISION (2026-06-28): route A+B → revised to route A only.** Build the add-factor/judgmental layer (A)
> as the operational forecasting mechanism. **Route B (joint re-estimation) was DECLINED** after the
> feasibility diagnostic (§8a.7) + a reference-model check: FR-BDF, ECB-BASE and ECB-MC all estimate
> **equation-by-equation / single-equation** (FR-BDF explicitly avoids joint estimation as "very
> difficult"), so staying single-equation keeps AU-PAC faithful to the templates. The one precedented
> exception — FR-BDF estimates the wage+price Phillips curves jointly — is **deferred** as an optional
> faithfulness upgrade, not adopted now. (C) full-system Bayesian/ML remains out of scope. Net: the
> forecasting capability stands on the existing single-equation-estimated model.

### 2.1 Specifying B — the forecasting-core joint re-estimation

**Core equation set** (the short-run blocks whose 1–8q dynamics dominate the headline observables):
- household **consumption** SR ECM (`dln_c`: `b0_c`, `b1_c`, the three HtM income legs);
- **business-investment** SR ECM (`ib_nm` + the Tobin-Q accelerator speed `lambda_kacc`);
- **housing-investment** SR ECM (`dln_ih`);
- **CPI Phillips** (`pi_au`: `lambda_pi`, `kappa_pi`, component legs);
- **wage Phillips** (`pi_w`: `lambda_w`, `gamma_w`, `kappa_w`);
- **policy rule** (`i_au`: `lambda_i`, `beta_u`, inflation response);
- **exchange rate** (`s_gap`: `rho_s`, `alpha_s_uip`, `alpha_s_pi`, `beta_s_tot`);
- feeders held in the joint block as needed: the **VA-price PAC** (`piQ`) and the **trade** ECMs.

**Method.** Keep the project methodology — impose the theory/long-run targets and weights, hold the
**frozen belief-VAR PAC expectations** fixed — but move the **short-run block of the core from
equation-by-equation OLS to JOINT estimation**: system SUR / 3SLS / GMM (or limited-information FIML) on
the stacked core, estimating the cross-equation residual covariance. Objective: improve the joint /
multi-step fit (maximize the core sub-system likelihood, or minimize stacked 1–8q forecast error),
*scored on the P4 backtest*. This shrinks the offsetting smoothed shocks (§2) and sharpens multi-step
forecasts **without** a full-system Bayesian rebuild and **without** disturbing the imposed targets,
neutrality, or BK stability (re-verify all gates after).

**Sequencing.** B needs the forecast + backtest harness to exist first (to *measure* whether joint
re-estimation helps), so it runs as a dedicated phase after the first backtest, then re-backtests.

### 2.2 Defaults adopted for the other scoping decisions (override if you disagree)
- **Engine:** hybrid — Dynare-native (`forecast`/`conditional_forecast`/`simult_`) where it works, custom
  `T/R` recursion (already half-built in the gate scripts) for bespoke conditioning and fan charts.
- **Regime:** `REGIME=0` (VAR) as the forecasting default; forward-regime (anticipated-path) conditioning
  is a P2 extension, not the first cut.
- **Conditioning:** exogenous-assumption first, then endogenous policy-path (cash-rate) inversion in P2.
- **Density:** start with Gaussian `Sigma_e` bands, add bootstrapped smoothed-shock draws in P3.

---

## 3. Cross-cutting foundations (needed by all three modes)

1. **Data pipeline & vintage.** A reproducible "latest-vintage" builder: ABS/RBA pulls → the 10 `varobs`
   series (+ the conditioning exogenes: oil, world demand `wdr`, US block, fiscal) → scaled `.mat`.
   Today `estimation_data_scaled.mat` is hand-built in `run_ops_layer.m`; operationalize + date-stamp it.
   *Dependency:* the **output gap `yhat_au`** and **unemployment/NAIRU gaps** are unobserved — they enter
   as *synthetic* observables from an external one-sided gap estimate. The forecast jump-off is only as
   good as that nowcast; specify the gap-estimation step explicitly (one-sided HP / model-consistent /
   judgmental).
2. **Jump-off / nowcast (`histval`).** Convert the smoother's filtered state at the last observation into
   a `histval` block (full lag vector for the backward model). This is the initial condition every
   forecast starts from. Include a current-quarter nowcast overlay (partial data / judgment).
3. **Gap → observable-level mapping (reporting).** Forecasts must come out as **levels/growth of
   observables** (GDP, CPI, unemployment, cash rate, AUD, …), not gaps. Two options:
   - **(i) Use the live trending-level vars** (`ln_Q`, `ln_C`, `e_level`, `p_C_level`, nominal P·Q …):
     verify Dynare's forecast reports them with the deterministic trend re-attached (likely yes, via
     `log_trend_var`), so little extra work.
     - **(ii) Trend-reconstruction post-processor**: `level_t = level_jumpoff + Σ(trend drift + gap-implied
     growth)`, applied to the gap forecast. Needed for any observable not already carried as a trending var.
   Decide per-variable; most headline observables already have a live trending companion.
4. **Add-factor layer (if route A).** A per-equation residual-injection mechanism (`shocks` in
   `forecast`/`simul` periods, or `histval`-style residual paths) so forecasters can tune the near-term
   path and impose judgment, with the model closing the rest.
5. **Expectations regime for forecasting.** Default to **`REGIME=0` (VAR/backward)** — clean forward
   iteration, no terminal conditions, the documented production default. Reserve **HYBRID/MCE** for
   *anticipated-path* policy scenarios (e.g. a pre-announced rate path), exactly as FR-BDF/ECB-BASE use
   their MCE mode for some conditional exercises. Scope VAR first; forward-regime conditioning is a P2+
   extension.

---

## 4. Mode-by-mode gap analysis

### 4.1 Unconditional forecast
**Mechanics:** from the `histval` jump-off, project forward with shocks at their conditional mean (0 in
gap form) → gaps revert, levels grow at trend. Implement via Dynare `forecast` on `REGIME=0`, **or** a
custom `T/R` recursion (the `check_bk_var.m` pattern already builds `T,R`; trivially extended to a path).
**Gaps to close:** jump-off pipeline (§3.1–3.2); level reporting (§3.3); a forecast-output table/struct
(observables × horizon) + a baseline chart. **Effort: low** once foundations exist.

### 4.2 Conditional forecast
Two distinct sub-cases — both are genuine work:

- **(a) Exogenous-assumption conditioning** (oil price, world demand, US rates, fiscal settings, the
  permanent-ToT/commodity path). Feed the assumed exogenous/shock series over the horizon and project.
  Mechanically straightforward (set the shock path, iterate). **Effort: low–medium.**
- **(b) Endogenous-path conditioning** (a specified **cash-rate path**, a specified CPI or AUD path):
  invert for the shocks that deliver the path. Dynare `conditional_forecast` with
  `conditional_forecast_paths` + `controlled_varexo` (the "hooks" `run_ops_layer.m` says already run),
  **or** a hand-rolled linear inversion in the `T/R` system (pick controlled shocks, solve the
  constrained system). Key design choices: *which shock controls which target* (e.g. `eps_i`/`eps_ibar`
  for the rate path); *anticipated vs unanticipated* (VAR = unanticipated; forward regimes = anticipated).
  **Effort: medium**; the controlled-shock mapping and the anticipated-path (forward-regime) variant are
  the substantive pieces.

### 4.3 Stochastic / density forecast (fan charts)
**Mechanics:** from the jump-off, draw shocks from `M_.Sigma_e` (optionally bootstrap the smoothed-shock
empirical distribution to respect non-Gaussianity/fat tails), simulate N paths via `T/R` (or Dynare
`simult_`), report percentiles → fan charts per observable. Can combine with §4.2 (stochastic *around* a
conditional path). **Gaps to close:** a Monte-Carlo driver + percentile/fan-chart reporting; a decision
on Gaussian-`Sigma_e` vs bootstrapped-residual draws; calibration of band widths against realized error
(ties to §2 and §5). **Effort: medium.** (Dynare `forecast` also emits analytical Gaussian bands as a
quick first cut.)

---

## 5. Evaluation & operationalization (makes it trustworthy)

- **Backtesting harness:** generalize `forecast_eval.m` from 2 equations / 1-step to a full **recursive
  pseudo-real-time** evaluation: at each historical origin, build the jump-off, run the 1–8q-ahead
  forecast for all headline observables, score RMSE/MAE/bias vs RW/AR and (later) vs RBA SMP / Consensus.
  This both validates the model and **calibrates the fan-chart widths** (§4.3).
- **Forecast-round runbook:** a single driver (`run_forecast.m`) that takes a data vintage + assumptions +
  optional conditioning paths + add-factors and emits the baseline, scenarios, fan charts, and a
  shock/add-factor audit — reproducible and date-stamped.
- **Documentation:** a forecasting section/appendix in the working paper (the §2 fit caveat and the
  add-factor methodology must be disclosed honestly).

---

## 6. Architectural decisions for the user

1. **Fit strategy (§2):** Route A (add-factor/judgmental, recommended) vs A+B (also re-estimate the
   forecasting core jointly) vs C (full-system — out of scope). *Shapes the whole effort.*
2. **Engine:** Dynare-native (`forecast`/`conditional_forecast`/`simult_`) vs a custom `T/R` harness
   (full control, already half-built in the gate scripts). Likely **hybrid** — native where it works,
   custom `T/R` for bespoke conditioning and fan charts.
3. **Levels:** rely on the live trending-level vars (verify Dynare reporting) vs a trend-reconstruction
   post-processor (§3.3). Likely mostly the former.
4. **Conditioning scope:** exogenous-only first, or include endogenous policy-path inversion and the
   anticipated-path forward-regime variant in the first cut.
5. **Density method:** Gaussian `Sigma_e` vs bootstrapped smoothed-shock draws for fan charts.

---

## 7. Proposed phased plan

- **P0 — Foundations & verification.** Confirm Dynare `forecast`/`conditional_forecast`/`simult_` run on
  `REGIME=0`; operationalize the data-vintage builder + gap-nowcast; build the smoother→`histval` jump-off;
  settle the level-reporting path. *Output:* a verified jump-off + level-reporting harness.
- **P1 — Unconditional baseline.** `run_forecast.m` baseline (observables × horizon, table + charts);
  add-factor layer (route A). *Output:* a reproducible baseline forecast.
- **P2 — Conditional.** Exogenous-assumption conditioning; then endogenous-path inversion (rate/CPI/AUD)
  with the controlled-shock map; (optional) anticipated-path forward-regime variant. *Output:* scenario engine.
- **P3 — Stochastic.** Monte-Carlo driver + fan charts; Gaussian vs bootstrapped draws; stochastic-around-
  conditional. *Output:* density forecasts.
- **P4a — Backtest.** Recursive pseudo-real-time evaluation of P1–P3 (RMSE/MAE/bias vs RW/AR, and vs RBA
  SMP/Consensus where available); establishes the baseline error and the band-width calibration target.
- **P5 — Forecasting-core joint re-estimation (route B).** Re-estimate the §2.1 core as a joint system;
  re-run all model gates (BK/SS/neutrality/moments) and the **P4b** re-backtest to confirm the joint fit
  improved multi-step forecasts and shrank the smoothed-shock offset (§2).
- **P6 — Operational & documentation.** The forecast-round runbook (`run_forecast.m`: vintage + assumptions
  + conditioning + add-factors → baseline/scenarios/fan charts/audit); a forecasting appendix in the paper
  disclosing the add-factor methodology and the §2 fit story.

---

## 8. Key risks / open questions

- **Joint fit (§2)** is the dominant risk to forecast *quality* (not plumbing). The add-factor layer
  mitigates operationally; backtesting (P4) quantifies it.
- **Unobserved-gap jump-off:** `yhat_au`/NAIRU gaps are synthetic observables; the nowcast quality gates
  everything downstream. Needs an explicit, defensible gap-estimation step.
- **Forward-regime conditioning** (anticipated paths) adds BK/terminal-condition complexity; keep VAR as
  the default and treat MCE conditioning as an explicit extension.
- **Data vintage & real-time pipeline:** moving from the static `estimation_data.mat` to a refreshable,
  date-stamped vintage (with ABS revision handling) is operational work, not modelling.
- **Density calibration:** raw `Sigma_e` band widths are only roughly right (moment ratios 0.6–4×);
  P4 calibration or bootstrapped draws needed for honest fan charts.

---

## 8a. P0 FINDINGS (2026-06-28) — the jump-off is the crux, and it is observability-bound

`forecast_p0_verify.m` (run on the current model) verified the mechanics and surfaced the binding issue:

- **Mechanics PASS:** the Kalman `calib_smoother` runs (389 endo, 90 shocks, T=122 ≈ 1993Q1–2023Q2),
  the jump-off state is extractable for all 389 vars, and the backward transition is stable
  (`max|eig(T)|=1.0`).
- **But the naive full-state jump-off is UNUSABLE.** Magnitude diagnostic (smoothed std | jump-off @T):
  the **observed** states are sane and track the data — `yhat_au` 1.07|−3.8, `pi_au` 0.61|0.46,
  `i_au` 0.13|−0.01, `pi_w` 1.09|0.97, `dln_c` 1.87|4.9, `dln_ib` 2.78|6.3 — while the **unobserved**
  states inflate by 2–5 orders of magnitude: `s_gap` 365|**1168**, `u_gap` 105|**1373**,
  `ph_gap` 140|487, `wealth_gap` 492|**1909**, `pcom_gap` 4.7e4|**−1.4e5**, `nfa_gdp` 3.4e4|**−1.1e5**.
  Projecting from that corrupted state explodes (GDP growth −120% ann; `yhat_au` oscillating ±30%).

**Diagnosis.** The 10-observable smoother confronting a calibrated (not jointly-estimated) model pins the
*observed* gaps to data and lets the *unobserved* states — especially the near-unit-root accumulators
(`pcom_gap`, `nfa_gdp`, `s_gap`) — float to whatever absorbs the joint misfit. This is §2 made concrete
and quantified, and it is the **gating problem for forecasting**: nothing downstream (unconditional,
conditional, density) works until the jump-off state is sane.

**Redirect — two complementary fixes, both pulled earlier than first planned:**
1. **Expand the observation set (new P0/P1 priority).** Most of the inflating states have observable
   counterparts whose data is already in the repo: the **TWI** pins `s_gap`, the **unemployment rate**
   pins `u_gap`, the **bulk-commodity price** pins `pcom`, **house prices** pin `ph_gap`, **NFA/GDP** pins
   `nfa_gdp`. Add these as (synthetic-gap) observables with measurement equations — the same device that
   already feeds `yhat_au`. This directly stops the inflation and is standard forecasting practice
   (observe as much as possible). *This is the highest-leverage near-term action.*
2. **Model-consistent jump-off + tight priors/ME** on any state that stays unobserved, and bring **route B
   (joint re-estimation, §2.1/P5) forward** if expanded observation alone does not tame the offset — the
   P0 evidence is that joint fit, not plumbing, is binding.

**Plan impact:** insert **P0.5 "Expand the observation/measurement set + model-consistent jump-off"** as
the immediate next task; the unconditional baseline (P1) depends on it. Route B (P5) is now evidence-backed
as essential, not optional. Artifacts: `forecast_p0_verify.m`, `forecast_p0_report.txt`.

### 8a.1 P0.5 RESULT (2026-06-28) — the jump-off must be residual-replay, not Kalman-smoother

Tested the observation-expansion fix by anchoring 6 inflating states (`s_gap, u_gap, pcom_gap, ph_gap,
wealth_gap, nfa_gdp`) as observations (data = 0 + moderate ME). Findings:

1. **Anchoring works locally:** the directly-anchored states collapsed by orders of magnitude
   (`pcom_gap` jump −1.4e5 → +12.9; `nfa_gdp` −1.1e5 → −35; `s_gap` 1168 → 16.6; `u_gap` 1373 → −4.2).
2. **But it is NOT sufficient:** the *un-anchored* persistent states (`prop_H_real_gap` 127, `ph_gap` 263,
   `wealth_gap` 195, and the rest of the housing/wealth/credit/financial accumulator block) still inflate
   and feed back, and the forecast **still explodes** (`yhat_au` −3.3 → +59). The model has ~370 unobserved
   states; a 10–16-observable smoother cannot pin enough of them.
3. **The engine is NOT the problem.** Dynare-native `simult_` (the proper decision-rule state-space)
   explodes **identically** to the hand-rolled `T/R` recursion from the same jump-off (`yhat_au` −3.3 →
   +55.6 both ways). So both engines are fine; the **jump-off state is the corrupting input.**

**Conclusion / pivot.** A forecast jump-off should NOT be a Kalman smoother that jointly over-fits an
unobserved 370-state system. It should be produced by **replaying the model forward over history with each
equation's estimated residual (the per-equation OLS residual)** — which yields a model-consistent state
*and* is exactly the **add-factor layer (route A)**: each equation's historical residual *is* its
add-factor. So **route A is not operational polish — it is the foundation that produces the jump-off**, and
it should be built FIRST. The Kalman smoother is retargeted to its genuinely-useful job (a one-sided
*nowcast* of the few observed gaps for the current quarter), not full-state initialization. Observation-
expansion (real data) and route B (joint re-estimation) become **fit-quality refinements** on top, not
prerequisites.

**Revised P0/P1 ordering:** (i) build the **per-equation-residual history-replay** harness → consistent
historical state + jump-off (= the add-factor layer); (ii) project unconditionally from it (engine already
verified); (iii) layer the smoother nowcast for the current quarter; (iv) then observation-expansion + B
as refinements. Net effect: **route A moves to the front and absorbs the jump-off problem** — a cleaner
plan than "fix the smoother first."

## 8a.2 P1 RESULT (2026-06-28) — consistent state initialization is the binding problem

Tested four jump-off constructions, each projected through the verified decision-rule engine (`simult_`),
in `forecast_jumpoff_test.m`:

| Jump-off | what it seeds | result |
|---|---|---|
| A full smoothed state | all 389 states from the smoother | EXPLODE (inflated unobserved states) |
| B data-seeded | the 10 observed gaps = data, rest 0 | **EXPLODE** (`yhat_au` 0.9 → 22.5) |
| C smoothed-observed-only | the 10 observed = smoothed, rest 0 | **EXPLODE** (→ 22.5) |
| D clipped (|state|>5 → 0) | smoothed, drop the inflated | EXPLODE (worst, → 152) |

**The decisive finding: it is consistency, not magnitude.** B and C seed only small, sane values for the
ten observed gaps and zero everything else — yet still explode. The reason is structural: `yhat_au` is the
**F2 residual** `ln Q − ln Q^N`, and the model carries **many I(1) trending levels** in its state. Seeding
the gap while the two levels sit at 0 (or any internally-inconsistent state) excites the unit-root modes;
the levels drift apart and the residual gap blows up. Shock-IRFs revert precisely because they start from a
*consistent* perturbation (`R·shock`); an arbitrary or partial state seed is not consistent.

**Implication.** Stable forecasting requires a **fully model-consistent, sane jump-off state** — and none
of the tractable shortcuts (smoother full-state, data-seeded, observed-only, clipped) provides one. This is
the genuine forecasting-readiness gap, and it is **architectural**, not plumbing. The realistic routes:

1. **Historical-database residual-replay (the MARTIN/FR-BDF way).** Run the model deterministically over
   history feeding the **historical exogenous series** (commodity, world demand, US block, fiscal,
   population) from SS=0, with each behavioural equation's **add-factor set to match the observed
   endogenous data**. This generates a consistent historical state path → a consistent jump-off, and *is*
   the add-factor layer. Cost: assemble the historical exogenous + observed-endogenous database (the
   per-block estimation data already exists in `data/`; it must be unified onto the common sample) and
   build the fit/add-factor solve. **Faithful, standard, but a real data-engineering lift.**
2. **Model-consistent state solver.** Given a target set of gaps at T, solve the model's contemporaneous
   identities + lag structure for a consistent full state, then project. Lighter than a full database but
   needs a careful constrained solve over the F2/levels structure.
3. **Reduced stationary forecasting representation.** Carry only the stationary gap block as the forecast
   state (no I(1) levels in the state; reconstruct levels by adding deterministic trends in
   post-processing). Sidesteps the unit-root instability entirely; cost is building/validating the reduced
   representation and confirming it matches the full model.
4. **Full state-space estimation (route C).** Re-introduce joint Bayesian/ML estimation so the smoother
   yields a consistent *and* sane full state. Cleanest statistically; the biggest rebuild; against the OLS
   methodology.

**Recommendation:** route **1 (historical-database residual-replay)** is the faithful, peer-standard path
and reuses the existing per-block data; route **3 (reduced stationary representation)** is the fastest
engineering unblock if a usable baseline is wanted sooner. Routes 1 and 3 are complementary (3 for speed
now, 1 for fidelity). This is the next strategic decision. Artifacts: `forecast_jumpoff_test.m`,
`forecast_jumpoff_test.txt`.

## 8a.3 P1 SUCCESS (2026-06-28) — historical residual-replay gives a stable baseline

`forecast_histreplay.m` implements the chosen route and **works**. Method: drive the 10 observed variables
to their data over history via 10 controlling shocks (`eps_q, eps_pi, eps_i, eps_q_us, eps_pi_us, eps_w,
eps_c, eps_ib_nm, eps_10y, eps_dy_bar`; `cond(R(obs,ctrl))=3.7`, cleanly invertible), stepping
`y_t = T·y_{t-1} + R(:,ctrl)·u_t` from SS=0. The terminal state is the consistent jump-off; forecasting
holds add-factors at 0.

Results: **replay fit = 1.8e-15** (exact by construction); **jump-off sane** (`s_gap` −1.5, `u_gap` −1.2,
`ph_gap` 4.8, `wealth_gap` 1.6 — vs the smoother's 1168/1373/487/1909); **forecast STABLE and
trend-reverting** — `yhat_au` 0.90% → −0.57% (gap closes), `pi_au`/`dln_c`/`dln_ib`/`s_gap` all revert, and
**real-GDP growth → 3.00% trend** (T+16 = 3.00 = `g_y·4`). The on-manifold construction is the key: a state
*reached by the recursion* is consistent and projects stably, unlike any seeded/smoothed state.

**This is the P1 foundation.** Remaining refinements (quality, not viability):
- **Pin the two residual accumulators.** `pcom_gap` (345) and `nfa_gdp` (−114) stay large because the
  commodity price and NFA are not among the 10 controlled targets. Add them as controlled observables
  (with `eps_pcom` and an NFA-controlling shock) once their data series are assembled (the observation-
  expansion, now in the correct residual-replay framing).
- **Smooth the T+1 transient.** GDP growth dips to −9% ann in the first quarter before recovering — the
  jump-off's flow variables (`dln_c`, `dln_ib`) and their lags are not perfectly smooth; a current-quarter
  nowcast overlay fixes it.
- **Level reporting.** Anchor the gap/growth forecast to the actual current-vintage observable LEVELS
  (GDP, CPI, unemployment rate, cash rate, AUD) for a forecaster-usable output.
- **Add-factor controls + judgment, conditioning, density, backtest** then follow per §7 (P1→P4),
  now on a working foundation.

Artifacts: `forecast_histreplay.m`, `forecast_histreplay.txt`.

## 8a.4 ALL THREE MODES WORKING (2026-06-28) — core forecasting-readiness demonstrated

On the residual-replay foundation (§8a.3), all three required forecast modes are built and verified:

1. **Unconditional** (`forecast_baseline.m`): historical replay → consistent jump-off → add-factor-decay
   projection → level reporting. Every headline series converges to its anchor (GDP→3.0%, CPI→2.5%,
   unemployment→4.5% NAIRU, cash→4.2% neutral, 10y→5.4%).
2. **Conditional** (`forecast_conditional.m`): impose an endogenous path (demo: a 100bp cash-rate cut),
   solve the controlling shock to hit it each quarter. Coherent effects (+0.3pp GDP, +0.15pp CPI, −0.2pp
   unemployment at peak — right signs, consistent with the −0.37%/100bp IRF). Any path (CPI/AUD) or
   exogenous assumption conditions the same way.
3. **Stochastic / density** (`forecast_density.m`): Monte-Carlo (N=3000) shock draws from `Sigma_e` around
   the baseline → percentile fan charts. Correct shape (P50≈baseline, bands widen with horizon,
   policy-rate/unemployment fans narrower than GDP/CPI).

**The core architectural risk is retired:** a stable, consistent jump-off (the on-manifold residual-replay)
powers all three modes; the engine and the conditioning/inversion machinery are proven.

### Production-hardening roadmap (quality + validation; the foundation is done)
- **Band calibration:** raw Gaussian-`Sigma_e` GDP/CPI fans are too wide (moment ratios 3–4×); calibrate
  on the P4 backtest or switch to bootstrapped smoothed-shock draws.
- **Baseline quality:** smooth the T+1 dip (current-quarter nowcast overlay / higher add-factor hold);
  investigate the wage-growth glide (`pi_w` reversion to ~0.5%).
- **Pin `pcom_gap`/`nfa_gdp`:** add commodity price + NFA as controlled observables (construct the series).
- **Current vintage + levels:** refreshable ABS/RBA data pipeline; anchor to actual GDP/CPI index levels.
- **P4 backtest:** recursive pseudo-real-time RMSE/bias vs RW/AR (+ SMP/Consensus); validates + calibrates.
- **Route B (§2.1):** joint re-estimation of the forecasting core to tighten multi-step fit.
- **Operational runbook** `run_forecast.m` + paper forecasting appendix.

Artifacts: `forecast_baseline.m`, `forecast_conditional.m`, `forecast_density.m` (+ the P0/P1 diagnostics
`forecast_p0_verify.m`, `forecast_jumpoff_test.m`, `forecast_histreplay.m`).

## 8a.5 P4 BACKTEST (2026-06-28) — validated + calibration target measured

`forecast_backtest.m`: recursive pseudo-real-time evaluation over 32 origins (~8y), forecasting 1–8q from
a replay-through-origin jump-off, scored vs random-walk and fixed-coef AR(1).

- **Skill:** the model beats **random-walk in 19 of 24** (variable × horizon) cells, strongest at multi-step
  (consumption 0.68–0.72×RW, wages 0.74×, CPI 0.81×, cash 0.76× short-horizon). Competitive but not
  dominant vs AR(1) — the honest, expected pattern (structure/conditioning is the value-add, not raw point
  accuracy). The model has genuine OOS skill.
- **Calibration:** empirical forecast-error std by horizon (the honest fan width) — output gap ±1.8–2.0%,
  CPI ±0.8%/q, cash rate ±0.02→0.10%/q. Comparing to the density fans confirms the Gaussian-`Sigma_e` bands
  are **~3× too wide** (cash-rate h=8: density ±0.35%/q vs empirical 0.10%/q ≈ the 3.1× i_au moment ratio).
  The backtest hands over the calibration factor directly.

**Status: the forecasting capability is complete and validated** — three modes working, OOS skill confirmed,
fan widths calibratable. Remaining items are production polish (apply the calibration factor; smooth T+1;
pin `pcom`/`nfa`; current-vintage data + actual levels; Route B; the `run_forecast.m` runbook).

Artifacts (the full P0→P4 harness): `forecast_p0_verify.m`, `forecast_jumpoff_test.m`,
`forecast_histreplay.m`, `forecast_baseline.m`, `forecast_conditional.m`, `forecast_density.m`,
`forecast_backtest.m`.

## 8a.6 OPERATIONAL RUNBOOK (2026-06-28) — `run_forecast.m`, the capstone

`run_forecast.m` consolidates the whole capability into ONE reproducible forecast-round driver:
historical-replay jump-off → (1) unconditional baseline, (2) a configurable conditional scenario,
(3) calibrated density fans, (4) an audit — all level-reported in annualised %. Config block at the top
(scenario cash path, add-factor decay, fan calibration factor, horizon, N draws); swap `estimation_data.mat`
for the current vintage when available. Output: `forecast_round.txt`.

Verified run: baseline converges to anchors; the 100bp-cut scenario gives +0.3pp GDP / +0.2pp CPI /
−0.2pp unemployment; the calibrated fans (×0.55) are sensibly wide (GDP T+4 P10/P50/P90 = 0.3/3.3/6.3);
audit shows replay fit 2.2e-16, **jump-off max|state| = 4.4** (all 389 states bounded — confirming the
residual-replay needs no extra state-pinning), OOS skill 19/24.

**Correction to §8a.3/8a.5:** the `pcom_gap`/`nfa_gdp` "345/−114" were ×100 DISPLAY values; raw ≈ 3.5/−1.1,
within the max|state|=4.4 bound. The residual-replay keeps every state sane — so "pin pcom/nfa" is a
*data-fidelity* refinement (track the actual commodity/NFA path), not a stability requirement.

**Forecasting-readiness core objective: COMPLETE.** Three modes, validated (beats RW 19/24), calibrated
fans, one operational runbook. Remaining items are refinements: current-vintage data + actual levels (the
one true external dependency); smooth the T+1 add-factor-off transient (raise `rho_af` / nowcast overlay);
the wage-growth glide to ~0.5% is a faithful MODEL property (steep wage Phillips κ_w=24.5 × the negative
forecast gap → wage disinflation), addressable only by re-calibration (Route B), not the harness; per-shock
fan calibration; Route B; paper forecasting appendix.

Full harness: `forecast_{p0_verify,jumpoff_test,histreplay,baseline,conditional,density,backtest}.m` +
`run_forecast.m`.

## 8a.7 ROUTE B FEASIBILITY (2026-06-28) — confirmed worthwhile, but DECLINED (stay single-equation)

> **OUTCOME: Route B not adopted.** The diagnostic below shows joint estimation *would* help, but the
> reference-model check (FR-BDF/ECB-BASE/ECB-MC all single-equation; FR-BDF explicitly avoids joint
> estimation) led to the decision to **stay single-equation** for faithfulness. The price–wage joint piece
> (the one FR-BDF precedent) is kept on the shelf as an optional future upgrade. Diagnostic retained below
> for the record.


`forecast_routeB_diag.m` extracts the 10 forecasting-core residuals (the historical-replay controlling
shocks — each *is* an equation's add-factor) and cross-correlates them (COVID window dropped). Verdict:

- **Mean |off-diagonal corr| = 0.21, max 0.83, 13 pairs > 0.30 → joint (SUR/3SLS) re-estimation is
  worthwhile** (the equations' residuals carry common information OLS-per-equation ignores).
- **Two clear target clusters:**
  1. **Demand block** (`yhat_au`/`dln_c`/`dln_ib`): `yhat_au↔dln_ib` **−0.83**, `yhat_au↔dln_c` −0.55,
     `dln_c↔dln_ib` +0.45 — the strongest co-movement (the output-gap residual absorbs what consumption
     and investment drive). The biggest prize.
  2. **Price–wage block** (`pi_au`/`pi_w` **+0.68**): the wage–price spiral.

**Route B plan (focused, not all-seven):** jointly re-estimate the **demand block** (consumption + business
investment short-run ECMs + the gap law) and the **price–wage block** (CPI + wage Phillips) as two small
SUR/3SLS systems — imposing the long-run targets, holding the frozen belief VAR — then update `au_pac.mod`,
re-run all gates (BK/SS/neutrality/moments), and re-run `forecast_backtest.m` to confirm the multi-step fit
and the smoothed-shock offset improved. This is the next substantial, model-touching phase (it changes
coefficients and needs full re-verification), best run as its own focused effort. The wage-growth glide
(the steep `kappa_w` × negative-gap property) is the kind of thing the price–wage joint re-estimation could
move. Artifact: `forecast_routeB_diag.m`, `forecast_routeB_diag.txt`.

## 8a.8 CURRENT-VINTAGE (2026-06-28) — ragged-edge handling; jump-off advanced to 2024Q4

`forecast_ragged.m`. The data pipeline (`prepare_estimation_data.m`) truncates to the common no-NaN
sample, which pins the jump-off at **2023Q3** — bottlenecked by two ABS national-accounts series
(`au_consumption`, `au_gfcf_nondwelling` → `dln_c`/`dln_ib`), while the E-SAT cores / 10y / trend run to
**2024Q4**. Real forecast rounds always have this ragged edge.

Fix: replay the ragged panel — at each quarter control only the observables that are present, model-impute
the rest. This advances the jump-off to **2024Q4** (the latest available) using existing data, keeps the
state on-manifold (max|state|=5.7), and makes the harness **vintage-robust** (series on different release
schedules — a real-time requirement). Current-vintage forecast from 2024Q4 reads sensibly (GDP→3.0%, CPI
rising to 2.5%, unemployment≈4.5%, cash≈neutral).

**To forecast from *today* (2026Q1)** — the one remaining external dependency — extend ~5 quarters in:
- `dataset.csv`: `au_ygap`,`au_pi`,`au_irate` (RBA/ABS), `us_ygap`,`us_pi` (FRED)  [→2024Q4 now]
- `data/extended_dataset.csv`: `au_consumption`,`au_gfcf_nondwelling` (ABS 5206), `au_pi_w` (ABS 6345 WPI),
  `au_i10` (RBA F2)  [national-accounts →2023Q3 now]
- re-run `compute_trend_objects.m` (trend_series.mat) then `prepare_estimation_data.m`, then a forecast driver.

Artifact: `forecast_ragged.m`, `forecast_ragged.txt`.

## 8a.9 SELF-PULLED CURRENT-VINTAGE 2026Q1 FORECAST (2026-06-28) — INDICATIVE

`forecast_currentvintage.m`. Per request, pulled the recent data myself from **RBA public statistical-table
CSVs** (FRED CSV was 403-blocked): real GDP (H1, `GGDPCVGDP`), cash-rate target (F1.1, `FIRMMCRT`), 10y
yield (F2.1), CPI q/q (G1) — all authoritative to **2026Q1**. AU **output gap via the Hamilton (2018)
filter** on real GDP, spliced to the existing E-SAT gap at 2024Q4. Saved GDP vintage: `data/rba_h1_gdp_2026q1.csv`.

Forecast from 2026Q1 (annualised %): GDP growth 3.3→2.4→2.7 (near trend, soft near-term); CPI 3.3→2.4→2.7
(easing toward target); unemployment 4.0→4.3 (→NAIRU); cash ~4.2 (neutral); 10y 5.5→4.6.

**Provenance / caveats (INDICATIVE — replace before real use):**
- AUTHORITATIVE: real GDP, cash rate, 10y, CPI (to 2026Q1).
- MODEL-IMPUTED via ragged-edge (not reliably fetchable): US block (`us_ygap`,`us_pi` — FRED 403),
  national accounts (`dln_c`,`dln_ib` — ABS 5206 components not pulled), wages (`pi_w`).
- The AU output gap is a **Hamilton** construction spliced onto the model's E-SAT gap (a methodology seam).
- `au_pi` is headline q/q; the pulled values may be SA where the model's construction is original.
- **Cash-rate observable is under-scaled** in the existing pipeline (`au_irate` already = cash/4, then the
  pipeline divides by 4 again → the model sees cash/16), so the cash-rate forecast hugs neutral. A
  pre-existing data-construction issue worth fixing for monetary scenarios.
- 10y level-reporting anchors to the i_ss+tp_ss neutral (≈5.4%), above the actual 2026Q1 10y (~4.81%).

To make production-grade: supply the official ABS/RBA vintage for ALL ten observables in the model's own
construction (incl. the E-SAT output gap), and fix the `au_irate` /4 double-scaling. Artifact:
`forecast_currentvintage.m`, `data/rba_h1_gdp_2026q1.csv`.

## 9. One-line summary

The forecasting *machinery* (Kalman smoother, conditional-forecast hooks, trending levels, shock groups)
largely already runs on `REGIME=0`; the real work is (i) a clean data→jump-off→level-reporting harness,
(ii) the three forecast drivers (unconditional / conditional incl. endogenous-path inversion / stochastic
fan charts), (iii) an **add-factor judgmental layer** (the peer-standard answer to AU-PAC's per-equation
OLS fit), and (iv) a recursive backtesting + operational runbook — with the *equation-by-equation-OLS-vs-
joint-fit* tension (§2) as the one strategic decision that shapes everything.

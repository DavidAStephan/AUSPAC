# Q1 — kappa_w: KEEP vs REPIN, quantified

**Item:** Stage-1 adjudication of the parked "realised REGIME=0 effective wage-Phillips slope ~37.50
vs nominal target 34.32" flag (`research/open project issues.md` L41–43;
`dynare/aux/kappa_w_lambda_cache.txt` header, ESTIMATOR GAP block).
**Date:** 2026-07-25 · **Author:** kappa_w quantifier (math/structure)
**Repo state:** main @ `e6cfa91`, tree clean at start. **No tracked file was edited.**
`dynare/au_pac.mod` was never written to; `kappa_w` is still `351.7` on disk.
**Scratch (untracked, must NOT be committed):** `dynare/q1_kappa_w_repin.m`,
`dynare/q1_kappa_w_fwd.m`, `dynare/q1_kappa_w_band.m`, `dynare/q1_kappa_w_olscheck.m`,
`dynare/q1_kappa_w_fp2.m` (+ their `q1_*_log*.txt` diaries, `*.txt`-ignored).

**This document makes no recommendation.** It quantifies a two-option menu, states which doctrine
each option encodes, and specifies exactly what the guard must become under each so that no
`34.32` is left dangling.

Evidence tags: `[stated]` = measured this session or directly in a repo file; `[inferred]` = a
reasonable read; `[assumed-absent]` = nothing in the repo addresses it.

---

## 1. Task 1 — the ~37.50 measurement reproduced, and how robust it is

### 1.1 How it was originally measured

`dynare/aux/diag_pv_u_scale_regime.m` (created 2026-07-25 per `A2_kappa_w_regime2_design.md` §1.4).
Not a simulation: it compiles `au_pac.mod -DREGIME=0`, then for each shock `j` pulls Dynare's
one-standard-deviation MA sequence via `irf(M_, options_, oo_.dr, e1, H, 0, 1, 1)` at order 1 and
forms the **exact stationary-covariance OLS slope**

```
lambda_model = sum_j sum_h pv_u_gap_j(h)*u_gap_j(h) / sum_j sum_h u_gap_j(h)^2
```

over the **MATCH6** shock set `{eps_q, eps_q_m, eps_q_dw, eps_q_us, eps_i, eps_pi}` at `H=800`.
MATCH6 is the six live shocks whose standard deviations match, digit for digit, the six own-state
sds hard-coded in `diag_pv_u_scale.m` L37–38 — i.e. the live analogue of the companion-internal
estimator that pinned `kappa_w` [stated: `A2` §1.3 table, verified against `au_pac.mod`'s `shocks`
block]. The reported "realised slope" is `kappa_w * lambda_model = 351.7 * 0.106617 = 37.4973`.

### 1.2 Independent reproduction this session [stated]

I re-measured through a **different code path** — the analytic backward Jacobian used by
`repin_irf.m` L44–48 (`g1 = au_pac.dynamic_g1(...)`, `T = -(J0\Jm1)`, `R = -(J0\Jexo)`), iterating
the MA sequence by hand rather than calling Dynare's `irf()`. REGIME=0 is purely backward, so this
is exact, not an approximation. Script: `dynare/q1_kappa_w_repin.m`.

| Quantity | `diag_pv_u_scale_regime.m` (A2/B3) | this session, analytic T-matrix |
|---|---|---|
| `lambda_model` (MATCH6, H=800) | 0.106617 | **0.106617** |
| `kappa_w * lambda_model` | 37.4973 | **37.4973** |
| `max|eig(T)|` | 1.000000 | **1.00000000** |
| `max|static resid @ dr.ys|` | — | 4.441e-16 |

The same run reproduced **every** REGIME=0 headline pin in `dynare/CURRENT_IRF_PINS.txt` to the
printed precision (`yhat_au -0.3694@Q8` vs pin `-0.369@Q8`; `ln_Q -0.4074@Q9` vs `-0.407@Q9`;
`s_gap -0.6741@Q6` vs `-0.674@Q6`; `pi_au -0.0640@Q4`; `pi_w -0.1275@Q5`; `u_gap +0.1127pp@Q7`;
`u_meas_rep +0.0962pp@Q7`; `i_10y +0.0191@Q2`; `d2y_gap -0.1820@Q9`). The measurement harness is
therefore validated against the committed pins, not just against itself.

The forward regimes were re-solved with `resol()` after the same parameter override
(`dynare/q1_kappa_w_fwd.m`) and also reproduce A2/B3 and the pins exactly:

| Regime | `lambda_model` | `kappa_w*lambda` | `max|eig|` | `n_explosive` / `nsfwrd` | pins reproduced |
|---|---|---|---|---|---|
| 0 VAR | 0.106617 | 37.4973 | 1.00000000 | — | yes |
| 2 HYBRID | 0.121606 | 42.7689 | 1.08759918 | 3 / 3 | `ln_Q -0.5579@Q17`, `yhat_au -0.4149@Q8`, `u_gap +0.1249@Q7`, `s_gap -0.6093@Q3` — all exact |
| 1 full-MCE | 0.078787 | 27.7092 | 2.21678505 | 11 / 11 | `ln_Q -0.4934@Q10`, `yhat_au -0.4104@Q7`, `u_gap +0.0578@Q6`, `s_gap -0.5940@Q3` — all exact |

**Verdict on Task 1: the 37.4973 figure is [stated], reproducible, deterministic, and independently
re-derived.** It is no longer an inference.

### 1.3 But it is NOT robust to the one choice that defines it — the shock set

This is the material new finding, and it changes the shape of the decision.

`lambda_model` is a **variance-weighted average of per-shock slopes**, and those slopes are wildly
heterogeneous — one of them is even negative [stated, `dynare/q1_kappa_w_band.m`]:

| shock | `Cov_j` | `Var_j` | `lambda_j` | share of `Var(u_gap)` |
|---|---|---|---|---|
| `eps_q` | 9.1829e-07 | 8.9485e-06 | 0.102619 | 76.2% |
| `eps_q_m` | 1.2276e-09 | 2.2780e-07 | 0.005389 | 1.9% |
| `eps_q_dw` | 2.3088e-12 | 2.3515e-09 | 0.000982 | 0.0% |
| `eps_q_us` | −1.5574e-08 | 4.8544e-07 | **−0.032082** | 4.1% |
| `eps_i` | 2.9362e-07 | 1.6909e-06 | **0.173646** | 14.4% |
| `eps_pi` | 5.3840e-08 | 3.8234e-07 | 0.140817 | 3.3% |
| **pooled** | 1.2514e-06 | 1.1737e-05 | **0.106617** | → 37.4973 |

Leave-one-out over MATCH6, at `kappa_w = 351.7` [stated]:

| dropped | `lambda` | `kappa_w*lambda` |
|---|---|---|
| `eps_q` | 0.119446 | 42.0091 |
| `eps_q_m` | 0.108621 | 38.2019 |
| `eps_q_dw` | 0.106638 | 37.5047 |
| `eps_q_us` | 0.112601 | 39.6018 |
| `eps_i` | 0.095336 | **33.5296** |
| `eps_pi` | 0.105466 | 37.0923 |

**34.32 lies inside the leave-one-out range [33.53, 42.01].** Dropping `eps_i` alone already takes
the realised slope *below* the target.

Widening beyond MATCH6 is worse. `eps_w` — the wage-Phillips curve's **own** shock, and the one
shock that most plausibly identifies a wage-slack slope in real data — is *not* in MATCH6 (MATCH6
was constructed to mirror the belief companion's six own-state sds, not to span the estimator's
sample). Adding it flips the sign of the discrepancy [stated, `dynare/q1_kappa_w_fp2.m`]:

| shock set | `lambda @ 351.7` | `kappa_w*lambda @ 351.7` | fixed-point `kappa_w*` | vs 351.7 |
|---|---|---|---|---|
| MATCH6 | 0.106617 | 37.4973 | **315.7717** | **−10.22%** |
| MATCH6 + `eps_w` | 0.086272 | **30.3420** | **408.8908** | **+16.26%** |
| MATCH6 + `eps_w` + `eps_ustar` | 0.086173 | 30.3069 | 409.4724 | +16.43% |
| `eps_q` only | 0.102619 | 36.0912 | 331.5921 | −5.72% |
| `eps_i` only | 0.173646 | 61.0714 | 188.6680 | −46.36% |

**So: "the realised REGIME=0 slope is 37.50, +9.3% above target" is exactly true for MATCH6 and
only for MATCH6.** The realised slope is not a structural constant of the model; it is a projection
statistic conditioned on an assumed shock mix, and the model's shock mix is not the historical shock
mix that generated the OLS sample. The implied repin ranges over `[188.7, 408.9]` and **straddles
351.7 in both directions**.

`lambda_companion`, by contrast, is a function of `Phi` and `beta_w` alone — deterministic, shock-mix
free, and exactly reproducible (`1.201e-16` Lyapunov residual). That asymmetry is the core of the
doctrinal argument in §5.

### 1.4 Arithmetic housekeeping on "+8.8%"

Two different ratios are floating around; both are right, for different objects [stated]:

- `lambda_model(R0)/lambda_companion = 0.106617/0.09800361 = 1.08789` → **+8.79%** (this is the
  cache header's "+8.8%").
- `kappa_w*lambda_model / 34.32 = 37.4973/34.32 = 1.09258` → **+9.26%** (the realised-vs-target gap).

The 0.47pp difference is the frozen legacy MC offset already recorded in the cache
(`kappa_w_calib_offset = +0.431%`): `1.08789 × 1.00431 = 1.09258`. Any repin arithmetic must use
**+9.26%**, not +8.8%.

---

## 2. Task 2 — the two options, quantified

### Option KEEP — `kappa_w = 351.7` unchanged

Nothing moves. `kappa_w * lambda_companion = 34.467870` (+0.431% vs 34.32, frozen legacy MC noise);
the realised MATCH6 REGIME=0 slope stays `37.4973` (+9.26% vs 34.32), REGIME=2 `42.7689`, REGIME=1
`27.7092`. All committed pins, all four gate legs, all 99 documentation occurrences of `351.7`
across 47 files stay valid.

**Doctrine encoded:** *the belief companion is the pinning space.* `kappa_w` is defined as the
FR-BDF slope-on-PV normalisation `0.3432×100 / lambda_companion`, where `lambda_companion` is the
PV/contemporaneous ratio implied by **the agents' own forecasting model** — which under REGIME 0 and
2 is literally what generates `pv_u_gap` (`pv_u_gap` is the belief-VAR literal there;
`au_pac.mod` L39–58 sets `PVMODE_ugap=0` for both). Under this doctrine, the realised slope being
37.50 is not an error but a *consequence*: the live `u_gap` is a different, endogenous object from
the belief `u_gap`, and no normalisation constant can make a structural coefficient hit a target in
both spaces at once. The `34.32` in the guard means "the belief-space calibration basis".

**What KEEP costs:** the realised REGIME=0 slack response is 9.3% stronger than the estimated
anchor under the MATCH6 mix (and 11.6% *weaker* under the MATCH6+`eps_w` mix). Nothing else.

### Option REPIN — `kappa_w` set so the realised live-`u` MATCH6 slope equals 34.32

**The naive formula is wrong.** `351.7 × 34.32/37.4973 = 321.8990` assumes `lambda_model` is
invariant to `kappa_w`. It is not: `kappa_w` multiplies `pv_u_gap` in the `pi_w` equation
(`au_pac.mod` L2692), `pi_w` feeds the whole nominal block, and the solved live `u_gap` process
therefore depends on `kappa_w`. Measured elasticity `dln(lambda_model)/dln(kappa_w) ≈ −0.19`
[stated: 351.7→315.77 is −10.22% in `kappa_w`, +1.94% in `lambda_model`].

At `kappa_w = 321.8990` the realised slope is `34.8759` — **+1.62% overshoot**, which would itself
fail a 1% D2 band.

**The correct object is the fixed point** `kappa_w* = 34.32 / lambda_model(kappa_w*)`. Solved by
successive substitution, converged to 1e-8 relative in 10 iterations [stated,
`dynare/q1_kappa_w_repin.m`]:

```
 it  1: kw=351.700000  lambda=0.10661728  kw*lambda=37.4973  -> 321.899038
 it  2: kw=321.899038  lambda=0.10834415  kw*lambda=34.8759  -> 316.768365
 it  3: kw=316.768365  lambda=0.10863081  kw*lambda=34.4108  -> 315.932474
 it  4: kw=315.932474  lambda=0.10867720  kw*lambda=34.3347  -> 315.797611
 ...
 it 10: kw=315.771719  lambda=0.10868611  kw*lambda=34.3200  -> 315.771717
```

> **`kappa_w* = 315.771717`** (round to `315.7717`; the rounding costs `<0.0001` in `kappa_w*lambda`).
> At the fixed point: `lambda_model = 0.10868611`, `kappa_w* × lambda_model = 34.320000` exactly.
> Change vs production: **−10.22%**.

**Doctrine encoded:** *the live model's realised reduced-form slope is the pinning space.* The claim
is that because `0.3432` was estimated by regressing realised `pi_w` on realised `u_hat`, the model
object that should equal it is the model's realised `pi_w`-slack loading on realised `u_gap`, not a
belief-internal normalisation constant. This is the "match the model to the estimator's own space"
doctrine.

**Two things REPIN does not deliver, both measured:**

1. **It is not the estimator's space either.** `kappa_w*lambda_model` is a *bivariate* projection of
   `pv_u_gap` on `u_gap`. The estimator (`data/pac_blocks/estimate_wage_phillips.m`) runs a
   *multivariate* OLS of `pi_w` on `[const, pi_w(-1), pi_c, pibar_au, u_hat, dln_prod]`. I computed
   that exact population regression on model-generated moments
   [stated, `dynare/q1_kappa_w_olscheck.m`]:

   | shock set | `kappa_w` | bivariate `kw*lambda` | **estimator-space `u` coefficient** |
   |---|---|---|---|
   | MATCH6 | 351.7 | 37.4973 | **+0.0075** (near zero, wrong sign) |
   | MATCH6 | 315.7717 | 34.3200 | **+0.0044** |
   | MATCH6 + `eps_w` | 351.7 | 30.3420 | **−0.4558** |
   | MATCH6 + `eps_w` | 315.7717 | 27.6650 | **−0.4270** |

   Against the anchor `−0.3432` (and the current committed sample estimate `−0.3220`, se `0.1543`,
   `results_wage_phillips.txt` 10-Jul-2026). So in the estimator's own space the repin moves the
   model *toward* the anchor under the `eps_w`-inclusive mix (`−0.456 → −0.427`, still 24% too
   steep) and is essentially uninformative under MATCH6. Neither `kappa_w*lambda_companion = 34.32`
   nor `kappa_w*lambda_model = 34.32` makes the model reproduce the estimate the estimator would
   recover. Both are normalisation conventions, not identification.
   *Caveat:* MATCH6(+`eps_w`) is not the historical shock mix, and the model's `pi_w` equation
   carries legs (`lambda_rw*rw_gap(-1)`, `lambda_rw_lvl*ln_rw_level(-1)`, `kappa_spill`, `eps_w`)
   that the estimator omits — so this exercise **bounds** the claim rather than refuting the repin
   arithmetic.

2. **It only fixes REGIME=0.** `kappa_w` is one literal across three regimes but the realised slope
   is regime-specific. Post-repin: R0 `34.3200` (on target by construction), R2 `38.5795`
   (+12.4% off), R1 `25.3401` (−26.2% off) [stated]. A repin that targets the realised slope
   necessarily leaves the other two regimes off-target; the belief-space normalisation is the only
   one that is regime-invariant.

---

## 3. Task 3 — REPIN counterfactual solve

Method: compile once per regime, override `M_.params(kappa_w)`, re-derive the solution.
REGIME=0 uses the analytic Jacobian T-matrix (the `repin_irf.m`/d25_v3 pattern — REGIME=0 is purely
backward so `T = -(J0\Jm1)` *is* the decision rule, no re-solve needed). REGIME=1/2 re-solve with
`resol(0, M_, options_, dr0, ys, ...)`. **Steady state verified invariant to `kappa_w`:**
`max|static resid @ dr.ys| = 4.441e-16` at every `kappa_w` in every regime — identical to baseline
[stated]. This is expected (gap model, `pv_u_gap` SS = 0) but it is measured, not assumed.

### 3.1 Stability

| Regime | `max|eig|` @ 351.7 | @ 315.7717 | verdict |
|---|---|---|---|
| 0 VAR | 1.00000000 | **1.00000000** | unchanged; unit-root accumulators only |
| 2 HYBRID | 1.08759918 | **1.08759918** | **inside the band `1.087599 ≤ · ≤ 1.088043`** — and it does not move at all to 8 dp |
| 1 full-MCE | 2.21678505 | 2.21678722 | `n_explosive = 11 = nsfwrd` → BK PASS (`+2.2e-6`) |

The HYBRID band is `max(1/beta_uip, 1/kappa_10, 1/beta_c, 1/beta_w) × (1+1e-3) = 1/0.92 × 1.001 =
1.088043` (`check_bk.m` L88–92). `kappa_w` does not enter any discount factor, so the binding root
is untouched — the repin cannot move it by construction, and the measurement confirms it to 8 dp.
**Answer to the HYBRID question: yes, the repin stays inside the band, with zero margin consumed.**

`n_explosive == nsfwrd` holds in R1 and R2 at both values. The `check_bk`/`check_bk_var` gates would
pass; the IRF-magnitude bounds are untouched (all pins move `<11%`). *Not run: the actual gate
scripts* (`check_bk.m`, `check_bk_var.m`, `gate_all_regimes.sh`) — they require editing
`au_pac.mod`, which this session must not do. The eigen/BK predicates they test are computed above
[inferred: gate outcome follows from the predicates, but the gates themselves were not executed].

### 3.2 Predicted pin deltas — REGIME=0 100bp `eps_i` (exact solves, not extrapolations)

Bands are the **leave-one-out shock-set band** on `kappa_w*` from §1.3, `[269.7085, 361.7701]`,
evaluated exactly at both endpoints. They quantify "how much of this delta survives a defensible
change in the shock set" — they are *not* parameter-uncertainty bands.

| Pin (`CURRENT_IRF_PINS.txt`) | current | measured @351.7 | **repin @315.7717** | delta | LOO band `[269.71, 361.77]` |
|---|---|---|---|---|---|
| `yhat_au` peak | −0.369% @Q8 | −0.3694 @Q8 | **−0.3690 @Q8** | +0.0004 (+0.12%) | [−0.3684, −0.3696] |
| `ln_Q` peak | −0.407% @Q9 | −0.4074 @Q9 | **−0.4079 @Q9** | −0.0004 (−0.11%) | [−0.4084, −0.4073] |
| `s_gap` peak | −0.674% @Q6 | −0.6741 @Q6 | **−0.6340 @Q6** | +0.0402 (**+5.96%**) | [−0.5825, −0.6854] |
| `pi_au` peak | −0.0640 %/q @Q4 | −0.0640 @Q4 | **−0.0591 @Q4** | +0.0049 (**+7.66%**) | [−0.0528, −0.0654] |
| `pi_w` peak | −0.1275 %/q @Q5 | −0.1275 @Q5 | **−0.1146 @Q5** | +0.0130 (**+10.16%**) | [−0.0979, −0.1311] |
| `u_gap` peak | +0.1127 pp @Q7 | +0.1127 @Q7 | **+0.1126 @Q7** | −0.0001 (−0.05%) | [+0.1126, +0.1127] |
| `piQ` peak | −0.0875 %/q @Q4 | −0.0875 @Q4 | **−0.0808 @Q4** | +0.0067 (+7.67%) | — |
| `pi_c` peak | −0.0815 %/q @Q4 | −0.0815 @Q4 | **−0.0753 @Q4** | +0.0062 (+7.64%) | — |
| `d2y_gap` peak | −0.182% @Q9 | −0.1820 @Q9 | **−0.1809 @Q9** | +0.0012 (+0.63%) | — |
| `u_meas_rep` peak | +0.0962 pp @Q7 | +0.0962 @Q7 | **+0.0961 @Q7** | −0.0000 (−0.03%) | — |
| `i_10y` peak | +0.019 @Q2 | +0.0191 @Q2 | **+0.0191 @Q2** | 0.0000 (0.00%) | — |

**Shape of the result: the repin is a NOMINAL-BLOCK repin.** Every peak quarter is unchanged. The
real block (`yhat_au`, `ln_Q`, `u_gap`, `u_meas_rep`) moves by ≤0.12% — invisible at the pins'
printed precision. The price/wage block moves 7.6–10.2% and the exchange rate 6.0%. That is the
expected signature of a wage-slack-slope change, and it is a useful sanity check on the whole
exercise.

Pins whose **printed** value would change: `ln_Q` (−0.407→−0.408), `s_gap` (−0.674→−0.634),
`pi_au` (−0.0640→−0.0591), `pi_w` (−0.1275→−0.1146), `piQ` (−0.0875→−0.0808),
`pi_c` (−0.0815→−0.0753), `d2y_gap` (−0.182→−0.181), `u_meas_rep` (+0.0962→+0.0961).
`yhat_au`, `u_gap`, `i_10y` would print unchanged.

### 3.3 Forward regimes, 100bp `eps_i`

| Pin | R2 @351.7 | **R2 @315.7717** | R1 @351.7 | **R1 @315.7717** |
|---|---|---|---|---|
| `ln_Q` trough | −0.5579 @Q17 | **−0.5553 @Q17** | −0.4934 @Q10 | **−0.4932 @Q10** |
| `yhat_au` trough | −0.4149 @Q8 | **−0.4164 @Q8** | −0.4104 @Q7 | **−0.4102 @Q7** |
| `u_gap` peak | +0.1249 @Q7 | **+0.1251 @Q7** | +0.0578 @Q6 | **+0.0580 @Q6** |
| `u_meas_rep` peak | +0.1061 @Q7 | **+0.1063 @Q7** | +0.0494 @Q5 | **+0.0496 @Q5** |
| `s_gap` peak | −0.6093 @Q3 | **−0.5985 @Q3** | −0.5940 @Q3 | **−0.5885 @Q3** |
| `pi_w` peak | −0.1282 @Q5 | −0.1152 @Q5 | −0.0534 @Q4 | −0.0489 @Q4 |

**Regime-ordering pin survives** [stated]:
`yhat_au` troughs VAR −0.3690 < MCE −0.4102 < HYBRID −0.4164;
`ln_Q` troughs VAR −0.4079 < MCE −0.4932 < HYBRID −0.5553. Ordering VAR < MCE < HYBRID preserved.

### 3.4 Not measured

- The RBA CPI comparator line (`year-ended CPI −0.143pp @Q4`, `rolling trough −0.215pp @Q6`, band
  −0.10..−0.25). Scaling by the measured `pi_c` change (−7.64%) gives ≈`−0.132` / `−0.199`, both
  still inside the band [inferred — proportional scaling, one `repin_irf.m` run from being stated].
- The `eps_pcom` / `eps_g` / `eps_pQ_nm` / `eps_tp` / supply-side sections of
  `CURRENT_IRF_PINS.txt`. All contain `pi_*` legs and would move; a repin needs a full
  `repin_irf.m` regeneration, not a patch.
- `dynare/irf_uncertainty_bands.m` fan charts (C18) — they hard-code `kappa_w_prod = 351.7` (L166)
  and warn if `M_.params` disagrees by more than 1.0 (L198). A repin trips that warning and
  invalidates the committed `irf_uncertainty_bands_report.txt`.

---

## 4. Task 4 — guard coherence

### 4.1 What breaks, exactly

Leg D (`dynare/aux/check_tier3_sync.sh` L216–286) has two sub-tests:

- **D1** — drift tripwire: `|lambda_fresh − lambda_cache| / lambda_cache < 1e-6`, both being the
  **belief companion** lambda. Independent of `kappa_w`. **Survives a repin untouched.**
- **D2** — calibration audit: `eff = kappa_w_literal × lambda_fresh`, `|eff − 34.32|/34.32 < 0.01`.
  **Breaks by construction under a repin:** `315.771717 × 0.09800361 = 30.946768`, rel gap
  **−9.83%**, far outside the 1% band → `log_fail` → `FAIL_LINES` non-empty → `check_tier3_sync.sh`
  exits 1 → `gate_all_regimes.sh` and `.githooks/pre-commit` fail. Every commit blocks.

There is a second, sharper hazard that is easy to miss:

> **D1's FAIL remedy text becomes actively wrong.** L268–270 tells the human
> `"(a) RE-PIN: set kappa_w = 34.32/$lam_fresh in au_pac.mod"`. That is the *belief-space* formula.
> After a repin to the realised space, the next legitimate D1 failure would instruct a human to
> silently revert the doctrine. This string MUST change under REPIN.

Third: `34.32` and `351.7` are hard-coded in **four** places besides `au_pac.mod`
[stated, grep at `e6cfa91`]:

| File | Line | Constant |
|---|---|---|
| `dynare/aux/check_tier3_sync.sh` | 219, 256, 268, 278, 280, 317 | `351.7` (comment), `34.32` (awk + messages + notes) |
| `dynare/aux/diag_pv_u_scale.m` | 53, 81, 91 (`kw_lit=351.7; kw_tgt=34.32`), 101–117, 139 | both — **and `write_cache()` writes `kappa_w_literal = 351.7` into the cache from its own hard-code**, despite the cache header claiming that field is "AUTHORITATIVE, not set by this file" |
| `dynare/aux/diag_pv_u_scale_regime.m` | 39 (`KW = 351.7`), 40 (`TGT = 34.32`) | both — even though this script *compiles `au_pac.mod`* and could read `M_.params` |
| `dynare/irf_uncertainty_bands.m` | 166, 168, 198, 319–322 | `351.7`, `0.3432` |

The `diag_pv_u_scale.m` hard-code is a latent defect **under either doctrine**: a repin would make
`--cache` write a false `kappa_w_literal` while D1 stayed green (D1 never reads that field). It
should be changed to parse `au_pac.mod` regardless of what is decided.

### 4.2 Under KEEP — the guard is already correct; only the *text* must change

No numeric or logic change to Leg D. `34.32` keeps a precise meaning: **the belief-space calibration
basis**. But three text changes are required, or the register item re-opens on the next reader:

1. **`dynare/aux/diag_pv_u_scale.m` `write_cache()` L137–141** — the "ESTIMATOR GAP (open,
   informational) … FLAGGED FOR HUMAN ADJUDICATION ONLY" paragraph must be replaced with an
   ADJUDICATED-KEEP paragraph. **Edit the `fprintf` block, not only `kappa_w_lambda_cache.txt`** —
   the `.txt` is generated, so a `.txt`-only edit is reverted by the next `--cache` run. The
   replacement should carry: the reproduced `37.4973`; the leave-one-out range `[33.53, 42.01]` and
   the `eps_w`-inclusive `30.34` which contains/straddles 34.32; and the statement that the belief
   companion is the pinning space **by doctrine**, so the realised slope is a consequence, not a
   target.
2. **`dynare/aux/diag_pv_u_scale_regime.m` L68** currently prints
   `kappa_w*lambda=37.4973 (target 34.32)` — under KEEP that parenthetical reads as a failing test
   when it is not one. Relabel to `[belief-space calib basis — the model lambda is NOT expected to
   hit this]`, and add the shock-set caveat to the header.
3. **`research/open project issues.md` L41–43** — move the item from open to CLOSED-accepted with
   the numbers and the doctrine statement, so it is not re-chased.

Optionally (strictly an improvement, no doctrine content): de-hard-code `kappa_w` in
`diag_pv_u_scale.m` and `diag_pv_u_scale_regime.m` as described in §4.1.

### 4.3 Under REPIN — three coherent guard designs. Exactly one must be chosen.

All three keep D1 as-is (companion drift tripwire, still meaningful — a companion move still changes
`lambda_model`) but all three **must** rewrite D1's remedy-(a) string to the fixed-point formula:

```
(a) RE-PIN: re-solve the fixed point  kappa_w = 34.32 / lambda_model(kappa_w)  via
    diag_pv_u_scale_regime.m (REGIME=0, MATCH6, H=800) -- NOT 34.32/lambda_companion --
    then re-run diag_pv_u_scale('--cache'), commit literal + cache, then repin_run.sh.
```

---

**R-A — realised-space guard (doctrinally cleanest, most expensive).**

- Cache gains: `kappa_w_realised_tgt = 34.32` (the OLS anchor, now in LIVE space),
  `lambda_realised_r0 = 0.10868611`, `lambda_realised_shockset = MATCH6`,
  `lambda_realised_horizon = 800`. `lambda_companion = 0.09800361` is **retained but demoted** to a
  drift-tripwire input with **no target attached**; add `kappa_w_companion_now = 30.946768` with an
  explicit "informational, not guarded" comment.
- D2 is retargeted onto a **fresh REGIME=0 model measurement**:
  `eff = kappa_w_literal × lambda_model_fresh`, band 1% vs `34.32`.
- Cost: Leg D goes from ~5 s to a full `au_pac.mod` compile + solve + 6-shock × H=800 MA loop.
  Measured this session: 9–13 s preprocessing, ~1.5–2 min wall including MATLAB start-up. Tier-3
  goes from ~22 s to ~2 min — a 5× budget blow-out on a gate that runs in `.githooks/pre-commit`.
- `34.32` appears once, in the realised-space test. **No dangling constant.**
- Note the self-reference: D2 then verifies the fixed-point equation `kw·lambda_model(kw) = 34.32`,
  one equation in one unknown. That is still a genuine test (any model change that moves the live
  `u_gap` process breaks it), not a tautology.

**R-B — re-derived belief-space constant (cheap, keeps Leg D's shape and runtime).**

- The invariant becomes `kappa_w_literal × lambda_companion == kappa_w_companion_tgt`, where
  ```
  kappa_w_companion_tgt = 34.32 × lambda_companion / lambda_realised_r0
                        = 34.32 × 0.09800361 / 0.10868611
                        = 30.946768
  ```
  (verified: `315.771717 × 0.09800361 = 30.946768` — exact agreement).
- Leg D code change is **one line**: the awk's literal `34.32` is replaced by a value `sed`-parsed
  from the cache (`kappa_w_companion_tgt`), same as `lambda_companion` already is.
- To leave **no** dangling `34.32`, add a zero-cost **D3** arithmetic sub-test asserting the cache is
  internally consistent:
  `|kappa_w_companion_tgt − kappa_w_realised_tgt × lambda_companion / lambda_realised_r0| < 1e-6`.
  With D3 in place, every number in the cache is load-bearing and `34.32` is guarded, not decorative.
- **Blind spot (must be documented, not hidden):** `lambda_realised_r0` is cached, not re-measured.
  Any change that moves the live `u_gap` process without moving the belief companion —
  `lambda_w`, `phi_lfp`, the Taylor coefficients, `beta_w`, `pv_u_gap`'s own equation — silently
  invalidates the derived constant while D1/D2/D3 all stay green. Mitigation: mark
  `lambda_realised_r0` a RE-MEASURE-ON-DEMAND field with an explicit trigger list in the cache
  header and a matching register entry, exactly as `A2` §4 note 3 already prescribes for the regime
  measurement.

**R-C — retire D2, keep D1 + an explicit opt-in.**

- Delete D2 and every `34.32` from Leg D. Leg D becomes a pure companion-drift tripwire.
- Add `AUSPAC_LEGD_REGIME` (default **0**) running the REGIME=0 realised measurement and the
  fixed-point residual check.
- Honest and cheap, but it contradicts `A2` §4's own principle — *"a guard defaulting to off is not
  a guard"* — and it removes the only automated check that the OLS anchor still means anything.

---

**Also required under any REPIN, regardless of variant:**

| File | Action |
|---|---|
| `dynare/au_pac.mod` L1164–1173 | literal → `315.7717`; comment block rewritten (derivation is now the **fixed point**, not `34.32/lambda_companion`) |
| `dynare/aux/diag_pv_u_scale.m` L81, L91 | `kw_lit` must be **parsed from `au_pac.mod`**, not hard-coded — otherwise `--cache` writes a false `kappa_w_literal` |
| `dynare/aux/diag_pv_u_scale_regime.m` L39 | `KW = 351.7` → `M_.params(strcmp(M_.param_names,'kappa_w'))` (the script already compiles the model) |
| `dynare/aux/check_tier3_sync.sh` L219, 268–270, 317–318 | comment `kappa_w=351.7`; remedy-(a) formula; the notes line asserting "current gap +0.43% is frozen legacy MC noise" — all void |
| `dynare/irf_uncertainty_bands.m` L166/L198 + report | baseline `351.7` and the ±1.0 assertion; C18 fan charts regenerate |
| `dynare/repin_irf.m` → `CURRENT_IRF_PINS.txt` | **full** regeneration (all sections, all regimes) |
| `documentation/` | `351.7` appears **99 times across 47 files**, incl. 14 `paper_sections/` and 11 `rdp/` files (`tab_est_wage.tex`, `D_parameters.tex`, `S03_expectations.tex`, `S07_labour.tex`, `S11_properties.tex`, …). Comparable resweep scale to the 2026-07-24 `lambda_w → 0.4979` fix |
| gates | `check_bk_var` (R0), `check_bk` (R2), `check_bk -DREGIME=1`, full `check_tier3_sync.sh` — all three regimes, per the "run ALL THREE gates" standing rule |

---

## 5. Task 5 — the precedents, weighed honestly

**Precedent A — "never impose a stylized fact against a significant estimate" (2026-06-14).**
That lesson was learned on a case where the *sign and order of magnitude* of the wage-slack channel
were at stake: the fraction/percent muting had made a `t = −2.96` estimate operate ~100× weaker than
it was measured, i.e. imposing flatness against data. **The present case is not that case.** It is a
9.26% level discrepancy in a normalisation convention, in a direction (stronger, not weaker) that
does not mute anything. Invoking the 2026-06-14 lesson here would be a category error — but the
lesson's *spirit* (do not let a convention silently override what the data said) is exactly what
motivates the REPIN option, and that is legitimate.

**Precedent B — "IMPOSE theory targets, ESTIMATE speeds/SR, calibrate only if unidentified."**
This cuts both ways and is the decisive frame:

- `0.3432` is an **estimate**, so under the policy it should be *estimated, not imposed* — and the
  live coefficient should honour it. That argues for REPIN.
- But `kappa_w` is **not** the estimate; it is `estimate ÷ normalisation constant`. The policy's own
  third clause — *calibrate only if unidentified* — applies to the **normalisation space**, and the
  normalisation space is where the problem is. Which space to normalise in is **not identified by
  the data at all**: §1.3 shows the realised-space target ranges over `[188.7, 408.9]` purely as a
  function of an assumed shock mix, with 351.7 inside that range. Under the policy, an unidentified
  object should be *calibrated by convention* — and the belief-space convention has the property
  the realised-space one lacks: it is deterministic, shock-mix free, regime-invariant, and exactly
  reproducible.

**Precedent C (not in the task, but load-bearing) — how big is 9.26% against the estimate's own
uncertainty?** The repo carries several vintages of the underlying slack slope [stated]:

| source | slope | se | t | provenance |
|---|---|---|---|---|
| paper Table 4.4.1 / `au_pac.mod` anchor | 0.3432 | — | — | **not reproduced by any checked-in results file** |
| `results_wage_phillips.txt` (10-Jul-2026, N=126) | 0.3220 | 0.1543 | −2.09 | current unconstrained OLS on `u_hat` |
| `06-wages-phillips.md` (older vintage) | 0.3387 | — | −2.96 | N=121, R²=0.77 |
| `irf_uncertainty_bands.m` L165–167 (C18) | 0.1793 | 0.2003 | ~0.90 | `rel_se = 1.1171` — the source of the C18 fan |
| `results_wage_phillips_constrained.txt` (24-Jul-2026, N=126) | 0.0657 (constr.) / 0.1574 (unconstr.) | — | — | post-`dln_prod`-fix AENA |

Taking the closest live estimator (`0.3220`, se `0.1543`): the 9.26% discrepancy is
`0.0318 %/q per pp` ≈ **0.21 standard errors**. Under the C18 `rel_se = 1.1171` it is ≈0.08 se.
The proposed −10.22% move in `kappa_w` is well inside one standard error of the very estimate it is
being aligned to.

A separate, honest flag: `documentation/_provenance/model_spec/06-wages-phillips.md` L195 already
records that **`0.3432` itself is not reproduced by any checked-in results file** and asks
"reconcile which estimator/sample the new paper cites". That reconciliation is **still open**
[stated — confirmed by grep at `e6cfa91`: `0.3432` occurs only in `research/` and `documentation/`,
never in `data/pac_blocks/results_*`]. Repinning `kappa_w` to hit `34.32` to 6 significant figures
targets a constant whose own provenance is unreconciled, while the current committed estimators
give `0.0657`–`0.3220`. **That is a live issue for either option and should be logged as its own
register item.**

---

## 6. The menu

| | **KEEP `kappa_w = 351.7`** | **REPIN `kappa_w = 315.7717`** |
|---|---|---|
| Doctrine encoded | belief companion is the pinning space (FR-BDF slope-on-PV, normalised by the agents' own forecasting model) | live-model realised slope is the pinning space (match the estimator's regressand space) |
| Realised R0 MATCH6 slope | 37.4973 (+9.26% vs 34.32) | 34.3200 (on target by construction) |
| Realised R2 / R1 | 42.7689 / 27.7092 | 38.5795 / 25.3401 (both still off-target — unavoidable) |
| Belief-space invariant | 34.467870 (+0.431%, frozen legacy MC) | 30.946768 (−9.83% — **D2 fails**) |
| Robust to shock set? | yes — `lambda_companion` is shock-mix free | **no** — target ranges `[188.7, 408.9]`, straddling 351.7 |
| Does it reproduce the OLS estimate in the estimator's own space? | no (−0.4558 vs −0.3432, MATCH6+`eps_w`) | no (−0.4270 vs −0.3432) — closer, still 24% steep |
| Stability | unchanged | R0 `1.00000000`, R2 `1.08759918` (inside band, zero margin used), R1 BK PASS `11=11` |
| Real-block pins | unchanged | ≤0.12% — invisible at printed precision |
| Nominal/FX pins | unchanged | `pi_w` +10.2%, `pi_au`/`piQ`/`pi_c` +7.6%, `s_gap` +6.0% |
| Regime ordering | preserved | preserved (VAR < MCE < HYBRID, both `yhat_au` and `ln_Q`) |
| Move size vs estimate uncertainty | — | −10.22% ≈ 0.21 se (`se=0.1543`), ≈0.08 se under C18 `rel_se=1.117` |
| Guard work | text-only: 3 edits (cache **generator**, regime script label, register) | doctrine choice R-A / R-B / R-C + 7 files + full IRF re-pin + 99 doc occurrences in 47 files |
| Tier-3 runtime | 22 s (unchanged) | 22 s (R-B/R-C) or ~2 min (R-A) |

**Both options require a guard change.** KEEP requires text changes only, but they must be made in
`diag_pv_u_scale.m`'s `write_cache()` fprintf block (the `.txt` is generated), and the currently
misleading `(target 34.32)` label in `diag_pv_u_scale_regime.m` must be corrected either way.
REPIN requires choosing R-A, R-B, or R-C — none of which can be skipped without leaving a `34.32`
in the gate that no longer means anything, or leaving a D1 remedy string that instructs a future
human to undo the repin.

## 7. Reproduction

```
matlab -sd dynare -batch "q1_kappa_w_repin"                      # R0 baseline + fixed point + pins + sweep
matlab -sd dynare -batch "q1_kappa_w_band"                       # per-shock + leave-one-out band
matlab -sd dynare -batch "q1_kappa_w_fp2"                        # fixed points under alternative shock sets
matlab -sd dynare -batch "q1_kappa_w_olscheck"                   # estimator-space multivariate OLS
DYN_FLAGS="-DREGIME=2" matlab -sd dynare -batch "q1_kappa_w_fwd" # HYBRID max|eig| + pins
DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "q1_kappa_w_fwd" # full-MCE BK + pins
```

All five scripts are untracked scratch, restore `M_.params` in memory, and never write
`dynare/au_pac.mod`. Verified after every run: `kappa_w = 351.7` on disk, tree clean.

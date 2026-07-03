# PAC estimation robustness: iterative OLS vs `pac.estimate.nls`

**Date:** 2026-07-03 · **Dynare:** 7.0-arm64 · **MATLAB:** R2026a
**Scope:** the three core PAC blocks (consumption, employment, housing investment), re-estimated on the
**same data chain** with Dynare's native PAC machinery, per the Dynare manual (§4.27.4) recommendation
that PAC equations be estimated by NLS ("much preferable") rather than iterative OLS ("mainly for
comparison purposes").

**Files:** `prep_data.m` (replicates the hand estimators' data construction + iterative loops, dumps
`prep_*.mat`) → `nls_{consumption,employment,housing}.mod` + `run_*.m` (Dynare harness) →
`results_*_nls.mat` / `results_*_nls_log.txt`. SSR cross-checks: `diag_ssr2.m` (emp), `diag_ssr_c.m`,
`diag_ssr_h.m`. Nothing outside this directory was modified.

---

## Design: how the hand spec was cast into `pac.estimate`

Host equation per block (identical to the hand regression):
`diff(z) = b0*(x(-1)-z(-1)) + Σ b_i*diff(z(-i)) + [coef-1 PV terms] + extra regressors + COVID dummies + pac_expectation + e`
with `z` = 100·log(level), `x` = the hand ECM target level (so `x−z` reproduces the hand ECM term
exactly), discount `beta_pac = 0.98` (production value from `au_pac.mod`), estimation range = the hand
estimator's exact (contiguous) OLS sample, and NLS guesses = the hand iterative-OLS values.

**Unavoidable deviations** (constraints of the pac machinery, affecting *both* Dynare estimators
equally, so the algorithm comparison stays clean):

1. **Block-VAR PV terms enter as calibrated coef-1 exogenous data, frozen at the hand-converged χ.**
   The hand estimators put a structural coef-1 PV of a *gap state* (PV²(y_H−ȳ) for consumption,
   PV(n̂\*) for employment, PV(IH gap)−PV(IH trend) for housing) computed from the block auxiliary
   VAR (`build_block_var.m`) at χ solved from the current lag coefficients. Dynare's
   `pac_expectation` is over the *ECM target* only; a PV of a different state can only be included
   via a composite `pac_target_info` target, which `pac.estimate.nls` supports but
   `pac.estimate.iterative_ols` does **not** (it reads `M_.pac.<m>.h_param_indices`, which does not
   exist for composite targets), and a PV² object is not expressible at all. So these terms were
   precomputed at the hand-converged χ (0.0100 / 0.3968 / 0.0578) and entered as calibrated
   (coef = 1) exogenous regressors. Consequence: under NLS, χ for these terms does not update with
   b1 — only the target-expectation weights are internally consistent.
2. **Trend/growth-neutrality terms are handled by Dynare's derived growth-neutrality correction**
   (`pac_model(..., growth=diff(x(-1)))`; contemporaneous `diff(x)` for housing, matching the hand
   timing), with a small auxiliary VAR = an AR(1) on the target's growth (OLS-fitted; employment's
   ρ̂ = 1.008 clamped to 0.99). This replaces the hand ω-machinery (employment: ω·Δn̄ + (1−Σβ−ω)·Δn̄;
   housing: (1−β1−ω)·Δī\_H; consumption: none — ω_c = 0, free β_PAC·ỹ(−1) leg retained as in the hand
   spec). The Dynare correction coefficient is derived from (b0, b_i, β, ρ), not estimated, so
   intercept/growth-leg coefficients reparameterize (visible in consumption's intercept).

## Harness validation (Dynare `iterative_ols` vs hand values)

Dynare's own iterative OLS on this cast reproduces the hand-rolled estimates:

| block | b0 hand | b0 Dynare-iOLS | b1 hand | b1 Dynare-iOLS |
|---|---|---|---|---|
| consumption | 0.2006 | **0.2005** | −0.1197 (raw) | **−0.1207** |
| employment | 0.5034 | **0.5043** | 0.2391 | **0.2448** |
| housing | 0.2974 | **0.3098** | 0.0609 | **0.0636** |

Residual deviations (≤0.012 on b0, housing) are the trend-term handling (deviation 2 above), not the
algorithm. Notably, Dynare's un-damped, un-clamped iterative OLS converged cleanly in 4–8 iterations
on all three blocks (the hand consumption loop needs damping + a [0.01, 0.5] clamp on b1, which binds
at the floor); its converged consumption b1 (−0.121) confirms the hand raw value. (The `ssr` printed
by `iterative_ols` uses stale expectation weights mid-loop and is not the equation SSR; see below.)

---

## Consumption (wp1044 Eq 35) — N=108, 1998Q1–2024Q4

| parameter | iter-OLS (hand) | iter-OLS (Dynare) | NLS (csminwel) | NLS s.e. | comment |
|---|---|---|---|---|---|
| **b0_c (ECM speed)** | **0.2006** | 0.2005 | **0.2033** | 0.0548 | Δ = +0.003 vs hand — immaterial |
| **b1_c (Δc lag)** | **−0.1197** (raw) | −0.1207 | **−0.1186** | 0.0868 | stays negative & insignificant under NLS |
| a1_c (PV r_LH gap) | −110.06 | −109.78 | −110.05 | 26.93 | unchanged |
| bpac_c (ỹ(−1)) | 1.0124 | 0.9129 | 0.9109 | 0.3671 | absorbs part of Dynare growth correction |
| b2_c (HtM) | 0.0037 | 0.0057 | 0.0060 | 0.1477 | dead either way |
| b3_c (impact rate) | −0.0033 | −0.0092 | −0.0091 | 0.0183 | dead either way |
| d_20Q1 / Q2 / Q3 / Q4 | −0.97 / −13.11 / 1.71 / 2.58 | −0.95 / −13.03 / 1.74 / 2.48 | −0.94 / −13.03 / 1.73 / 2.44 | 0.23 / 0.41 / 1.56 / 0.51 | stable |
| intercept | 0.1558 | −0.6338 | −0.6321 | 0.2877 | reparameterized by the derived growth term |
| R² | 0.8138 | — | 0.8137 | | |

NLS equation SSR 67.97 vs 67.98 at the Dynare-iOLS point (hand point evaluated in the *Dynare*
equation gives 147.8 — entirely the intercept/growth reparameterization, not a fit statement about
the hand spec on its own objective). fminsearch and lsqnonlin agree with csminwel to 3–4 decimals.

## Employment (wp1044 Eq 30, depth 3) — N=124, 1994Q1–2024Q4

| parameter | iter-OLS (hand) | iter-OLS (Dynare) | NLS (csminwel) | NLS s.e. | comment |
|---|---|---|---|---|---|
| **b0_n (ECM speed)** | **0.5034** | 0.5043 | **0.4996** | 0.0501 | Δ = −0.004 — immaterial |
| **b1_n (Δn lag1)** | **0.2391** | 0.2448 | **0.2280** | 0.0642 | Δ = −0.011, within ⅕ s.e. |
| b2_n (Δn lag2) | 0.0025 | 0.0048 | −0.0028 | 0.0425 | zero either way |
| b3_n (Δn lag3) | 0.0234 | 0.0256 | 0.0170 | 0.0565 | zero either way |
| b4_n (Δq̂) | −0.0236 | −0.0234 | −0.0234 | 0.0167 | unchanged |
| d_20Q2 / d_20Q3 | −4.44 / 1.87 | −4.44 / 1.90 | −4.45 / 1.82 | 0.07 / 0.37 | stable |
| intercept | 0.0052 | 0.0125 | 0.0146 | 0.0250 | zero |
| R² | 0.8649 | — | 0.8661 | | |

True-equation SSR: NLS 8.164 < Dynare-iOLS 8.172 < hand point 8.176 — NLS finds the optimum, and the
iterative estimates were already within 0.1% of it.

## Housing investment (wp1044 Eq 37 partial) — N=70, 2004Q4–2022Q1

| parameter | iter-OLS (hand) | iter-OLS (Dynare) | NLS (csminwel) | NLS s.e. | comment |
|---|---|---|---|---|---|
| **b0_ih (ECM speed)** | **0.2974** | 0.3098 | **0.3036** | 0.0698 | Δ = +0.006 vs hand — immaterial |
| **b1_ih (ΔI_H lag)** | **0.0609** | 0.0636 | **−0.0066** | 0.1214 | largest algorithm effect; Δ = −0.07 but < 1 s.e., zero under both |
| b2_ih (Δy − ỹ) | 0.6066 | 0.5922 | 0.6089 | 0.4808 | unchanged |
| b3_ih (price spread) | 16.90 | 17.06 | 18.11 | 5.40 | unchanged within s.e. |
| d_20Q1 / Q2 / Q3 / d_21Q2 | −1.76 / −4.34 / −3.31 / −0.14 | −1.84 / −4.51 / −3.39 / −0.10 | −1.98 / −4.44 / −3.79 / 0.29 | 0.71 / 3.39 / 1.51 / 0.80 | stable |
| intercept | −0.0282 | −0.0358 | −0.0566 | 0.3276 | zero |
| R² | 0.3634 | — | 0.3449 | | |

True-equation SSR: NLS 386.37 < Dynare-iOLS 388.33 < hand point 388.42.

---

## Convergence diagnostics

- **NLS**: all three optimizers — csminwel, fminsearch, and lsqnonlin (Optimization Toolbox present) —
  converged from the iterative-OLS guesses and agree to 3–4 decimals on every block: the optimum is
  well identified, no multimodality near the solution.
- **Bounds**: lsqnonlin imposes 0 < b0 < 1 on the error-correction parameter; the constraint never
  binds (b0 = 0.204 / 0.500 / 0.304, all interior). NLS keeps b0 in (0,1) on all blocks *without*
  needing the hand estimator's clamps.
- **b1_c < 0**: NLS leaves consumption's raw lag coefficient negative (−0.119, t = −1.4). The negative
  sign is a data feature, not an artifact of the iterative-OLS algorithm. (Production clamps it for
  χ-solvability; that decision is a spec choice, unchallenged by NLS.)
- **Dynare iterative OLS**: converged in 4–8 iterations on every block with no damping — the hand
  loop's oscillation risk does not materialize in Dynare's parameterization on this data.

## Verdict

**NLS does not materially change the estimates.** Against the |Δb0| > 0.02 materiality threshold:
consumption +0.003, employment −0.004, housing +0.006 (all vs the hand values; vs the Dynare
iterative-OLS baseline the gaps are similar). The error-correction speeds — the parameters that drive
the model's adjustment dynamics — are algorithm-invariant to three decimals of economic precision, and
every extra-regressor coefficient moves well within one standard error. The single visible algorithm
effect is housing's b1 (0.06 → −0.01), a statistically-zero coefficient under both algorithms
(s.e. 0.12). The Dynare-manual preference for NLS is well-founded in principle (internally consistent
expectation weights; SSR is indeed lowest at the NLS point on all three blocks) but on this data the
iterative-OLS values used in `au_pac.mod` sit essentially at the NLS optimum: **no parameter changes
to production are warranted by this exercise.**

Caveats: (i) the block-VAR PV terms were held at the hand-converged χ rather than updated inside NLS
(composite `pac_target_info` targets are unsupported by `pac.estimate.iterative_ols`, and PV² is not
expressible), so the χ-feedback channel of the algorithm difference is untested for those terms —
it is second-order here because the PV regressors are small (consumption/housing χ ≤ 0.06) or their
coefficient is calibrated; (ii) the hand ω-trend terms were mapped to Dynare's derived
growth-neutrality correction, which reparameterizes intercepts (consumption) and accounts for the
0.01–0.012 hand-vs-Dynare-iOLS wedge on housing/employment b0.

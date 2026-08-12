# B12 Housing-Sample-Extension — Adversarial Review

**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-23
**Verdict:** PASS

## What I verified (independently, by running MATLAB R2026a headless)

Ran `scratchpad/estimate_housing_inv_extended.m` via
`/Applications/MATLAB_R2026a.app/bin/matlab -batch`. **Every headline number reproduced exactly:**

| Quantity | Report | My re-run | Match |
|---|---|---|---|
| Baseline b0_ih (t) | 0.2974 (3.88) | 0.2974 (3.88) | ✓ |
| Baseline beta_3 (t) | 16.90 (2.83) | 16.9043 (2.83) | ✓ |
| Baseline chi / R² / N | 0.0578 / 0.3634 / 70 | 0.0578 / 0.3634 / 70 | ✓ |
| Extended b0_ih (t) | 0.5397 (10.27) | 0.5397 (10.27) | ✓ |
| Extended b1_ih (t) | 0.2910 (3.30) | 0.2910 (3.30) | ✓ |
| Extended beta_3 (t) | 11.19 (1.87) | 11.1938 (1.87) | ✓ |
| Extended chi / R² / N | 0.2723 / 0.5344 / 122 | 0.2723 / 0.5344 / 122 | ✓ |
| GN derived_coef | 0.8891 → 0.6590 (both +) | 0.8891 → 0.6590 (both +) | ✓ |
| kappa_pac_ih | 0.1726 → 0.2373 | 0.1726 → 0.2373 (mod line-4243 formula) | ✓ |
| COVID dummies | all insig, max|t|=1.20 | max|t|=1.20 (d_20Q3 ext) | ✓ |
| Post-2015 b0 | 0.4624 (t=3.01) | 0.4624 (3.01) | ✓ |

- Baseline committed `results_housing_inv.txt` = report OLD column, bit-for-bit.
- `L2.p_SH` = 74 obs, **2003Q3→2021Q4** (confirms RPPI-discontinuation claim). `L2.p_IH` = 140 obs to 2024Q4.
- RPPI CSV (`abs_6416_rppi.csv`) ends 2021Q4 (last row `1/12/2021`) — confirms the data-availability story.

The "2014Q4 / N=70 truncation" premise in the brief is **genuinely wrong**, and the report's correction
(binding constraint = RPPI ends 2021Q4; baseline runs ~2004Q4→2021Q3) is fully evidenced. Good catch.

## Doctrine compliance — CLEAN

- **No tracked files touched by B12.** `git diff` shows only fiscal literals (alpha_tauG_y / alpha_bG_y /
  rho_wealth_smooth, item A6) and PV-guard tooling (A5) — the `b0_ih`/`b1_ih` strings in the diff are only
  hunk-header **context** lines, not changes. B12's housing block in au_pac.mod is untouched.
- No commit/stage/push. Report lives untracked in `research/`.
- No promotion: §9 correctly withholds, lists only b0_ih/b1_ih/kappa_pac_ih as the would-change set, and
  names the cascade (regen_hpac → check_tier3_sync.sh → repin_irf → build_pv_var).
- Closed items untouched (theta_cost, lambda_hyst, etc. not in scope).
- Pre-2015 singular-matrix failure is disclosed honestly (§6), and reproduced in my run — not papered over.

## Issues (non-blocking)

1. **[medium] Estimator ≠ live model spec — the report under-flags this.** `estimate_pac_housing_inv.m` is a
   wp1044-*partial* rebuild whose `beta_3` is a **price-spread** coefficient (16.90). The LIVE model
   (au_pac.mod line 2054) uses a structurally different housing-investment equation: `b3_ih=0.2179` on the
   **output gap** (not price spread), plus `b_ph_ih=0.0778` (Tobin-Q), `c_eg=0.5481`, `b2_ih=0` — none of
   which appear in the estimator. Only b0_ih/b1_ih (and derived chi/kappa) actually map estimator→model.
   §7 correctly carves out c_eg, but §3/§4's "beta_3 price spread" and "FR-BDF double ECM" framing invites a
   reader to think beta_3=16.90 is a promotable model parameter — it maps to nothing in the live equation.
   The promotion table (§9) is correct; the surrounding prose over-associates the estimator with the model.
   This does not invalidate the b0_ih/b1_ih result, which is what the item asked for.

2. **[low] No B12 output log was saved.** The b12_*.m scripts and the extended estimator are in scratchpad,
   but no captured results .txt existed — I had to re-run to confirm. Numbers held perfectly, so this is a
   provenance nit, not a correctness problem.

3. **[low] Chain-link SA/type seam is honestly flagged but worth restating.** The spliced p_SH chains hedonic
   RPPI to ABS 6432 mean-price growth post-2021Q4. The spread `(pSH−pIH)` uses the same p_IH in both samples,
   so the overlap is type-consistent; the report flags the post-2021Q4 measurement noise (which is exactly why
   beta_3's t drops to 1.87). Since beta_3 is a non-promoted RHS regressor, no units/SA trap bites the
   promoted parameters.

## Bottom line

Numbers reproduce exactly, the data-availability diagnosis is correct and evidenced, doctrine is clean, and
failures (pre-2015 singularity, beta_3 weakening) are reported honestly rather than hidden. The one substantive
critique — that the standalone estimator is not the live model's housing equation — is a framing/over-claim
issue in the prose, not an error in the delivered b0_ih/b1_ih result or the (correctly withheld) promotion.
PASS.

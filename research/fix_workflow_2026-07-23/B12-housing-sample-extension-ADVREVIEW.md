# B12 Housing-Sample-Extension — Adversarial Review (2nd pass)

**Reviewer role:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-24
**Verdict:** PASS

## Method

I did not trust the prior `REVIEW.md`. I independently re-ran the extended estimator
(`scratchpad/estimate_housing_inv_extended.m`) headless in MATLAB R2026a, re-derived the
splice continuity, re-checked the sample masks, recomputed `kappa_pac_ih`, and inspected the
actual `git diff` on every named file.

## What reproduces (my own MATLAB run, not the prior reviewer's)

| Quantity | Report | My re-run | Match |
|---|---|---|---|
| Baseline b0_ih (t) | 0.2974 (3.88) | 0.2974 (3.88) | ✓ |
| Baseline beta_3 (t) | 16.9043 (2.83) | 16.9043 (2.83) | ✓ |
| Baseline chi / R² / N | 0.0578 / 0.3634 / 70 | 0.0578 / 0.3634 / 70 | ✓ |
| Extended b0_ih (t) | 0.5397 (10.27) | 0.5397 (10.27) | ✓ |
| Extended b1_ih (t) | 0.2910 (3.30) | 0.2910 (3.30) | ✓ |
| Extended beta_3 (t) | 11.1938 (1.87) | 11.1938 (1.87) | ✓ |
| Extended chi / R² / N | 0.2723 / 0.5344 / 122 | 0.2723 / 0.5344 / 122 | ✓ |
| GN derived_coef | 0.8891 → 0.6590 (both +) | 0.8891 → 0.6590 (both +) | ✓ |
| kappa_pac_ih | 0.1726 → 0.2373 | 0.1726 → 0.2373 (formula, line 4185) | ✓ |
| Post-2015 b0 (t) | 0.4624 (3.01) | 0.4624 (3.01) | ✓ |
| Pre-2015 | singular | singular (reproduced) | ✓ |

Baseline committed `results_housing_inv.txt` = report OLD column bit-for-bit.
`kappa_pac_ih` recomputed from `b0*(1-rho)/(1-(1-b0)*beta*rho)`, rho=0.699, beta=0.98:
0.2974→0.1726, 0.5397→0.2373 — exact.

## Econometric validity — CLEAN

- **No SA/level splice trap.** The extended p_SH comes from tracked `house_price_spliced_ext.csv`
  (ABS 6416 RPPI to 2021Q4, chain-linked to ABS 6432 mean-price growth). On the 74-obs overlap
  the ext/`L2.p_SH` ratio is **exactly 1.0000** (bit-identical pre-splice), and quarter-on-quarter
  growth at the 2021Q4→2022Q1 join is smooth (4.62 → 1.49 → −1.02%, the genuine rate-hike bust,
  no artificial level jump). The spread `(pSH−pIH)` uses the same p_IH in both samples, so the
  splice is type-consistent. The beta_3 weakening (t 2.83→1.87) is honest sample content, not a units seam.
- **Date parsing / alignment** use the project's `load_abs_csv_col` and year×4+quarter keys; I_H reads
  `abs_5206_vol.csv` col 91 (SA volumes) identically in baseline and extended runs.
- **Growth-neutrality** `1−beta_1−omega` is positive in both samples (0.8891, 0.6590). Note this is
  *imposed by construction* (the estimator subtracts `derived_coef*Delta_log_IH_bar` from the LHS),
  so "PASS" means "positive/interior," not an independent test — the report frames it correctly.

## Doctrine compliance — CLEAN

- **B12 touched zero tracked files.** `git diff` shows only unrelated items: fiscal-literal naming
  (A6: `alpha_tauG_y`/`alpha_bG_y`/`rho_wealth_smooth`), dead-object pruning (D27: the six `pv_*_aux`
  accumulators incl. `pv_ih_aux`), PV-guard tooling (A5), provenance headers (A7), and B10/B11 estimator
  edits. Every housing token in the `au_pac.mod` diff is **hunk-header context**, not a change — the live
  `diff(ln_ih_level)=b0_ih*...` equation and the `b0_ih/b1_ih/b3_ih/c_eg/b_ph_ih/kappa_pac_ih` assignments
  are untouched.
- **No promotion.** §9 withholds; correctly lists only b0_ih/b1_ih/kappa_pac_ih as the would-change set
  and names the cascade (regen_hpac → check_tier3_sync.sh → repin_irf → build_pv_var).
- **No commit/stage/push.** Report is untracked in `research/`.
- **Closed items untouched** (theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, +1 PV, m=1 MCE, belief-VAR).

## Issues found (all non-blocking)

1. **[low] Baseline end-date is internally inconsistent.** §1 states the baseline runs "2004Q4–2021Q3,"
   but the estimator's own print (and my re-run) show `price_spread_old` last valid at **2022Q1** — the
   baseline regression's last row is 2022Q1, not 2021Q3. N=70 is correct; the "2021Q3" label is ~2 quarters
   early. Cosmetic; does not affect any coefficient.

2. **[medium, already flagged by prior reviewer] Prose over-associates the estimator with the live model.**
   `estimate_pac_housing_inv.m` is a wp1044 *partial*. Its `beta_3` is a **price-spread** coefficient
   (16.90) that appears in **no** live equation; its `beta_2` loads output *growth* gap. The live equation
   (au_pac.mod line 2031) is structurally different: `b3_ih=0.2179` on the output-*level* gap `yhat_au`,
   plus `b_ph_ih=0.0778` (Tobin-Q), `c_eg=0.5481`, `b2_ih`. Only **b0_ih, b1_ih** (and derived chi/kappa)
   map estimator→model. The §4/§6 "FR-BDF double ECM" and "beta_3 price spread" framing invites a reader
   to treat beta_3 as promotable. **Mitigant:** the report does disclose this (§4 item 4 explicitly:
   "the live equation uses b3_ih=0.2179 on output gap, not price spread"), and the §9 promotion table
   correctly excludes beta_3. So this is a framing blemish, not an error in the delivered result or the
   (correctly withheld) promotion.

3. **[low] Attribution of `house_price_spliced_ext.csv`.** The KEY NUMBERS blurb ("Extending p_SH via ABS
   6432 chain-link (house_price_spliced_ext.csv)") reads as if B12 built the splice; the file is a
   **pre-existing tracked artifact** (committed 4a54d2f, dated Jul 10). The report body (§3) describes it
   as an existing file, so no dishonesty — but the summary phrasing slightly over-attributes.

## Honesty check

Failures are disclosed, not hidden: the pre-2015 singularity (§8) reproduced exactly in my run; the
beta_3 weakening is attributed to chain-link noise rather than papered over; c_eg is correctly carved out
(grep confirms `c_eg` is absent from `estimate_pac_housing_inv.m` and lives in `estimate_housing_capgains.m`
at 0.5481/t=2.5/N=113). The brief's "2014Q4 (N=70)" premise is genuinely wrong and the report's data-availability
correction (RPPI ends 2021Q4) is fully evidenced.

## Bottom line

Numbers reproduce exactly under an independent re-run; the chain-link is scale-continuous (no SA/units trap);
doctrine is clean (no tracked-file edits, no promotion, closed items untouched); and the known limitations
(pre-2015 singularity, beta_3 marginality, estimator≠live-spec) are disclosed. The only substantive critique
is a prose over-association of the partial estimator with the live housing equation — a framing issue the
report itself already caveats. **PASS.**

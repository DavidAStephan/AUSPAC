# B9 household-income-block — adversarial review (final)

**Reviewer:** adversarial econometrics + repo-doctrine pass
**Date:** 2026-07-24
**Verdict: PASS** (with minor issues, none blocking)

## What was checked (and how)

- Read report, estimator (417L), results.txt (86L), REVIEW file existence.
- `git diff dynare/au_pac.mod` — confirmed NO B9 parameters touched.
- Verified SA-vs-Trend on every ABS series via openpyxl header read.
- Verified `u_gap` units class in au_pac.mod to test the "12x" claim.
- Verified helper interfaces (`ols_full`, `align_quarters`) match caller.
- Cross-checked delta-table arithmetic vs results.txt.
- MATLAB unavailable → could not re-run the estimator.

## Doctrine compliance — CLEAN

- **No au_pac.mod promotion.** The working-tree au_pac.mod diff is entirely from OTHER
  workflow items (A6-fiscal-literal-naming: `alpha_tauG_y`/`alpha_bG_y`/`rho_wealth_smooth`;
  D27 pv_*_aux pruning). `grep` for every B9 parameter (rho_wtH, alpha_wtH_*, rho_tr,
  alpha_tr_u, alpha_tr_tau, eps_prop, eps_fw, b_HtM*) in the diff returns nothing. Calibrated
  values at au_pac.mod:4137-4140 (wt_H), :1240-1243 (tr_H), :4285-4286 (shock stds) are
  UNCHANGED. HARD RULE 3 respected.
- **No commits/stages.** All B9 artifacts are untracked working-tree files.
- **Closed items untouched.** b_HtM=0.32 correctly excluded (report + estimator :36-38).
  No touch of theta_cost/lambda_hyst/etc.
- **New estimator, no edit to protected files.** Follows repo house style (reads get_series
  via a `gs_yq` wrapper; direct-xlsx only for the one non-manifest series with a runtime
  assert; HP1600 gaps; ols_full NW SEs).

## Econometric validity — SOUND

**Units (the load-bearing check).** au_pac.mod:1112 states `u_gap` is FRACTION-class
(0.01 = 1pp; this is the beta_u=64.4 seam). The estimator converts l2 `u_hat` (pp) to
fraction via `/100` (:161) so the regressed `u_gap_frac` matches the model's `u_gap`. Both
`tr_gap` and `u_gap_frac` are fraction class → `alpha_tr_u` is fraction-on-fraction, directly
comparable to the calibrated 0.30. **The 12x (0.30→3.61) is a genuine finding, NOT a x100
units seam.** Economic sanity: 1pp u_gap → 3.6% transfer-income gap is plausible (benefits
∝ unemployed count; a 1pp rate rise ≈ +20% count on a ~30-40% benefit share of transfers).
Verified independently; the report's reasoning holds.

**SA-vs-Trend traps — NONE.** openpyxl header read confirms all nine inputs are Seasonally
Adjusted: A2302915V/A2302914T/A2302924W/A2302916W/A2302939L (household_income.xlsx),
A2302931V (col 66, "Series Type = Seasonally Adjusted"), A2303940R (ipd, SA), and
vol.csv col 124 = GDP volume SA (A2304402X).

**col-66 claim — VERIFIED.** `raw{10,66}` really is `A2302931V`; the runtime assert (:75)
will pass, and it is genuinely SA. The [inferred] flag on the col index is honest and the
assert is a proper guard. Series is not in model_data_manifest.csv (confirmed) — correct
justification for the direct-xlsx read.

**Day-first dates — moot on the taken path.** readcell returns MATLAB datetime for the ABS
date cells (verified col1 cells ARE datetime), so the `isdatetime` branch (:82) is taken;
the day-first string-regex fallback (:88-92) is dead for this file. The manifest series go
through the tested get_series path. No parsing risk.

**Sample alignment — consistent.** `year*4+quarter` key convention is identical in `gs_yq`,
the l2 loop, and `k2s` back-out (checked 2000Q1→8001 round-trips). Restricted n=140 =
1990Q2..2025Q1 arithmetic checks. `align_quarters` inner-joins the 8 pairs; TX joined
separately by key. No misalignment.

**Delta-table arithmetic — matches results.txt exactly.** rho_wtH +0.2656, alpha_wtH_y
-0.6532, alpha_tr_u +3.3095, rho_tr -0.2929 all reconcile. Report numbers == results.txt.

## Minor issues (non-blocking)

1. **[minor] Missing semicolon, estimator line 353.** `L{end+1} = '...sign correct,'` lacks a
   trailing `;`. In MATLAB this only echoes the cell to stdout during the run — cosmetic, does
   not affect output or the written file. Worth a one-char fix if the file is revisited.

2. **[minor] "Re-run confirmed results unchanged" is asserted, not evidenced here.** MATLAB is
   unavailable to me, so I cannot reproduce. However the claim is self-supporting: the sign
   note is a text-only `L{end+1}` string (line 353), provably incapable of altering any
   computed coefficient, and the results.txt mtime (09:07) post-dates the .m mtime (01:50),
   consistent with a re-run. Accept.

3. **[minor] Generated-regressor attenuation on l2 `u_hat` not flagged.** `u_gap_frac` is a
   model/HP-derived gap used as a regressor; NW t-stats on `alpha_tr_u`/`alpha_wtH_u` are
   mildly optimistic. This matches every other pac_blocks estimator (repo convention uses HP
   gaps as regressors), and the report DOES disclose the tau_PAYG proxy's collinearity, so it
   is a small omission rather than a defect. Does not change the promote/hold recommendations.

## Honesty check — the report does NOT over-claim

- eps_prop 0.032 correctly framed as an UPPER BOUND (Spec P omits the model's richer forcing);
  not recommended as a point estimate.
- eps_fw honestly reported as NOT estimable (no ABS 5232 stock loaded); pointed at the right
  estimator. This is the "honestly blocked" case, not a papered-over one.
- alpha_wtH_u sign critique is appropriately hedged: the estimate (-0.394) is insignificant at
  NW, so it is flagged (calibrated +0.30 is economically suspect for a labour-income equation)
  but NOT recommended for promotion. The model comment at :3466 gives no rationale for the +
  sign, so the critique is fair.
- Belief-VAR "documented seam / no regen" cascade claim verified against au_pac.mod:3472,3476
  ("Not in the belief VAR").
- Line counts (417/86) verified exact.

## Bottom line

Estimator runs against the right SA series, units are correct (the headline 12x is real), no
protected file was promoted, no commit was made, closed items untouched. The three residual
issues are cosmetic/convention-level. This item is done to standard.

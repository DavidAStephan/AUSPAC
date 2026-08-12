# Adversarial Review — A4-cpi-energy-seasonal

**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-23
**Verdict:** PASS

## What was checked

- Read report, `.m` estimator, results `.txt`, and baseline `estimate_cpi_components.m`.
- Independently re-derived ALL key numbers in Python from `data/model_data_quarterly.csv`
  (the file `get_series` reads), replicating the exact pipeline (inner-join on year*4+quarter,
  `dl=100*diff(log)`, energy composite 0.50/0.35/0.15, demeaned regressors, quarterly dummies,
  classical OLS with centred R²/DW/sd-ddof-k).
- Inspected `git diff dynare/au_pac.mod`, `git diff --cached`, `git ls-files`.
- Verified ABS 6401 series type and date format directly from source CSV.

## Reproduction — every number matches exactly [stated, evidenced]

Independent Python re-run (N aligned=143, N=142 after diff):

| | reported | my re-derivation |
|---|---|---|
| BASE food d_piQ / d_pcom | 0.2831(t3.25) / 0.0346(t2.51) | 0.2831(3.25) / 0.0346(2.51) ✓ |
| BASE energy d_pm / d_pcom | 0.0660(t0.51) / 0.0989(t1.85) | 0.0660(0.51) / 0.0989(1.85) ✓ |
| SEAS food d_piQ / d_pcom | 0.2695(t3.02) / 0.0320(t2.28) | 0.2695(3.02) / 0.0320(2.28) ✓ |
| SEAS energy d_pm / d_pcom | 0.0654(t0.49) / 0.1010(t1.85) | 0.0654(0.49) / 0.1010(1.85) ✓ |
| SEAS food dummies | c0.839 D1 0.025 D2 -0.287 D3 -0.225 | identical ✓ |
| SEAS energy dummies | c0.099 D1 0.678 D2 0.934 D3 1.696(t2.10) | identical ✓ |
| deltas | -0.0136 / -0.0025 / -0.0006 / +0.0021 | identical ✓ |
| R²/std food, energy | .081/.984→.099/.989; .048/3.401→.079/3.394 | identical ✓ |

The "adversarial re-run confirmed exact reproduction" claim is GENUINE, not asserted.

## Econometric validity — no traps

- **SA-vs-Trend trap: absent.** ABS 6401 CSV confirms TSEST=10 (Original) for x40081/x40055/
  x115524/x20001. ABS genuinely publishes no SA variant for CPI sub-indices, so seasonal dummies
  are the correct remedy and there is no Trend-column mis-pick. Report's motivation is sound.
- **Day-first date trap: absent.** `model_data_quarterly.csv` uses ISO `%Y-%m-%d`; my parse
  matched the estimator's quarter keys exactly. (Note: `load_abs_csv_col` day-first parsing is a
  BUILDER concern; this estimator reads consolidated CSV via `get_series`, so it does not apply.)
- **Sample alignment:** inner-join identical to baseline; same 142 obs. Correct.
- **Generated-regressor concern:** `pi_dom` is a constructed regressor `(pi_pq - W*pi_epi)/(1-W)`,
  but this is IDENTICAL to the baseline construction — the item adds only dummies, so it introduces
  no NEW generated-regressor issue. Not in scope to re-litigate.
- **Units doctrine:** all series in %/q (100*dlog); dummies are 0/1; no cross-class coupling; no
  100x seam. Deltas are same-units and directly comparable. Clean.
- **R² parametrisation:** the constant+dummies (vs no-constant) choice is a legitimate way to get a
  correctly-centred R² given `ols_full` computes tss against `mean(y)`; not a bug. The report and
  the (corrected) docstring describe this accurately.

## Doctrine compliance — clean

- No commits, nothing staged (`git diff --cached` empty).
- New `.m` is untracked (working tree only). No baseline estimator overwritten (separate file).
- au_pac.mod IS modified in the working tree, but the diff touches ZERO CPI food/energy lines
  (grep count = 0 for delta_food/delta_energy/pi_au_food/pi_au_energy). Those modifications are
  pre-existing from OTHER workflow items (pv_piQ_aux / alpha_pcom retirement). This item made no
  au_pac.mod edit. mod still carries 0.2831/0.0346/0.0660/0.0989 — NO promotion.
- Closed items (theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, etc.) not touched.

## Honesty — report does not over-claim

The report's headline is a NEGATIVE result (seasonal-attenuation hypothesis NOT supported), which
is the honest reading: energy d_pm delta is -0.0006, residual-std change +0.2%, and only Q3 is
significant (t=2.10). Food std actually *worsens* -0.5% and the report says so plainly. The
docstring-correction disclosure is accurate (no stale "partial-out" language remains; layout note
matches code cols 5,6).

## Minor / non-blocking observations

1. The report frames the four seasonal dummies as jointly weak, but does not report a joint
   F-test on {D1,D2,D3}. For energy the Q3 t=2.10 alone suggests a joint test might reach ~5%
   significance. This would not change the DO-NOT-PROMOTE recommendation (the pass-through deltas
   remain <7% and insignificant regardless), so it is informational, not a defect.
2. Newey-West HAC SEs are available in `ols_full` and unused here; classical SEs are fine for a
   delta-comparison exercise (DW≈1.7–2.1, near no-autocorrelation). Non-blocking.

## Verdict

PASS. Numbers fully reproduced, motivation econometrically sound (genuine Original-only ABS data),
doctrine fully respected (no commit, no mod edit, no promotion, closed items untouched), and the
report is honest about a null result. No actionable defect found.

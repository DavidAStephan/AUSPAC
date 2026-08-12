# A4-cpi-energy-seasonal — Adversarial Review (independent, 2nd pass)

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** PASS

## What I did
- Read the report, the seasonal estimator, the committed baseline estimator/results, and the ols_full/align_quarters helpers.
- Independently re-derived every headline number in Python directly from `data/model_data_quarterly.csv` (NOT a rerun of the implementer's .m), replicating the exact ols_full math (lstsq, classical SE, centred R2, DW, ddof=k std).
- Verified ABS 6401 series-type metadata directly from `data/abs_6401_cpi_components.csv`.
- Swept git state for commits, au_pac.mod edits, and baseline tampering.

## Independent re-derivation — every number reproduces EXACTLY
Baseline: food d_piQ=0.2831(t=+3.25), d_pcom=0.0346(t=+2.51), R2=0.081, DW=1.71, N=142, std=0.984;
energy d_pm=0.0660(t=+0.51), d_pcom=0.0989(t=+1.85), R2=0.048, DW=2.12, std=3.401. [MATCH — also matches committed results_cpi_components.matport.txt]
Seasonal: food d_piQ=0.2695(t=+3.02), d_pcom=0.0320(t=+2.28); const=+0.839(t5.01) D1=+0.025 D2=-0.287 D3=-0.225;
energy d_pm=0.0654(t=+0.49), d_pcom=0.1010(t=+1.85); const=+0.099 D1=+0.678 D2=+0.934 D3=+1.696(t=+2.10). [MATCH]
Deltas: -0.0136 / -0.0025 / -0.0006 / +0.0021. [MATCH]
Seasonal means pi_en: Q1=+0.84 Q2=+0.94 Q3=+1.80 Q4=+0.13. [MATCH]

## (a) Econometric validity — PASS
- **SA-vs-Trend trap:** correctly navigated. All four sub-components (x20001 food, x40081 fuel, x40055 elec, x115524 gas) carry TSEST=10 (Original) in abs_6401_cpi_components.csv; ABS publishes no SA variant. Deterministic dummies are the appropriate treatment, not a shortcut. X-13 correctly declined (no binary; would be off-model).
- **Quarter-key logic:** key=year*4+quarter, quarter in 1..4 → mod(key,4): Q1→1,Q2→2,Q3→3,Q4→0. Q4 is the omitted reference. Correct; no off-by-one.
- **Constant/R2:** ols_full uses centred R2; including an explicit constant makes the seasonal R2 correctly centred (avoids the negative-R2 artefact the report describes). Baseline y is demeaned so centred=uncentred — consistent.
- **Constant ≈ Q4 mean:** const 0.839 (food) / 0.099 (energy) vs raw Q4 means 0.802 / 0.130. Not exact (demeaned continuous regressors shift it slightly) — the report's "≈ Q4 mean" hedge is fair.
- **Generated regressors / units:** unchanged from the already-vetted baseline (pi_dom, pi_icp, pi_pm in %/q). No new units seam. Consistent treatment across the three energy sub-components via the fixed-weight composite pi_en.

## (b) Doctrine compliance — PASS
- No commits (HEAD unchanged at 9a295db). Baseline estimate_cpi_components.m and its committed results file untouched (git status clean for both). Seasonal script is a new untracked file, not a replacement.
- au_pac.mod IS modified in the working tree, but the diff touches NO CPI/food/energy pass-through parameter (grep for cpi/energy/food/d_pm/d_pcom/d_piQ/delta_* → zero hits; only unrelated pm_e ECM lines pre-exist). Those edits belong to other workflow items, not A4. No coefficient promotion occurred.
- Closed items untouched.

## (c) Verification claims — EVIDENCED
Bit-identity to the committed baseline is not merely asserted: I confirmed results_cpi_components.matport.txt carries 0.2831/0.0346/0.0660/0.0989 and std 0.984/3.401, and my from-scratch Python re-derivation lands on them. No Dynare/BK gate is relevant to this item (pure pre-estimation, no au_pac.mod change) — none was claimed.

## (d) Honesty — HIGH, one immaterial nit
- Report is candid that the hypothesis FAILS: energy std falls only 0.2%, food std actually rises 0.5% (reported as "-0.5% improvement", honest), dummies mostly insignificant. Correct DO-NOT-PROMOTE call.
- **Minor:** promotion section says deltas are "sub-threshold (<7% of parameter values)" but |delta_food_pcom|/param = 7.2% (0.0025/0.0346), marginally above the stated 7%. Immaterial: food_pcom's seasonal dummies are all insignificant (|t|<1.22), so the delta is noise, and the DO-NOT-PROMOTE conclusion is unaffected. Not a fail-worthy issue.

## Bottom line
The estimation is correct, fully reproducible from raw data, doctrine-clean, honestly reported, and the promotion recommendation is sound. PASS.

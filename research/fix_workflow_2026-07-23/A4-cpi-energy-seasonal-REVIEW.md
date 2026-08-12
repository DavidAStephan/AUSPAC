# A4-cpi-energy-seasonal — Adversarial Review

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-23
**Verdict: PASS**

## What was checked

1. Read report, script (`estimate_cpi_components_seasonal.m`), results file.
2. Diffed the working tree; inspected `au_pac.mod` diff.
3. Read the production baseline estimator (`estimate_cpi_components.m`), `ols_full.m`, `align_quarters.m`.
4. **Independently re-ran the estimator in MATLAB R2026a** and compared every key number.

## Verification (numbers reproduce EXACTLY [stated])

Re-ran `estimate_cpi_components_seasonal` fresh. Fresh MATLAB output matches the reported/committed
numbers to the printed precision on every figure:
- Baseline: d_pm=0.0660(t=0.51), d_pcom=0.0989(t=1.85), food d_piQ=0.2831(t=3.25), d_pcom=0.0346(t=2.51), N=142, std 0.984/3.401.
- Seasonal: d_pm=0.0654, d_pcom=0.1010, food d_piQ=0.2695, d_pcom=0.0320; std 0.989/3.394.
- Deltas: -0.0006 / +0.0021 / -0.0136 / -0.0025. D3 t=2.10. All confirmed.

The baseline block (`Rf_base`,`Re_base`) is byte-identical in construction to the production
`estimate_cpi_components.m` (same reads, same `align_quarters`, same `dl=100*diff(log)`, same `dm`,
same 0.50/0.35/0.15 composite, same regressors) and its output matches the committed
`results_cpi_components.matport.txt` (food 0.2831/0.0346, energy 0.0660/0.0989) — so the
"reproduces existing results exactly" claim is genuinely evidenced, not asserted.

## Econometric validity — clean

- **Seasonal dummy construction is correct.** Key = year*4+quarter (quarter 1..4), so
  mod(key,4) = mod(quarter,4): Q1→1, Q2→2, Q3→3, Q4→0. D1/D2/D3=Q1/Q2/Q3, Q4=reference. Verified.
- **Constant included** with the three dummies (not the collinearity/negative-R² trap the report
  warns about). Report's methodological note (constant absorbs Q4 mean; dummies are deviations) is
  accurate and matches the code.
- **SA-vs-Trend / day-first traps:** N/A here — series come via `get_series` from the consolidated
  CSVs, not raw ABS xlsx reads, so no Series-Type-row or DAY-first parsing exposure in this script.
- **No generated-regressor issue introduced:** the regressors are unchanged from baseline; only
  deterministic dummies were added to the RHS.
- **Sample:** 143 quarters, N=142 after differencing — honest and correct.

## Doctrine compliance — clean

- **No au_pac.mod edit attributable to A4.** au_pac.mod IS modified in the working tree, but every
  changed hunk is tagged `A6-fiscal-literal-naming` (alpha_tauG_y, alpha_bG_y, rho_wealth_smooth) —
  a sibling item sharing this working tree. Grep for A4/`estimate_cpi_components_seasonal`/
  `cpi-energy-seasonal` returns nothing in au_pac.mod, the Tier-3 gate, or E_data.tex. A4 touched
  only its two new files under `data/pac_blocks/` plus its report. **Do not attribute the fiscal
  diff to this item.**
- **No promotion:** live values (delta_food_piQ=0.2831, delta_food_pcom=0.0346, delta_energy_pm=0.0660,
  delta_energy_pcom=0.0989) are untouched; the report's "au_pac.mod (current)" column matches them.
  Recommendation is DO NOT PROMOTE, correctly justified by sub-threshold deltas.
- **No commit/stage/stash/push**; files are untracked (`??`) in the working tree per Hard Rule 1.
- **Closed items untouched** (theta_cost, lambda_hyst, etc. not referenced).

## Honesty check — no material over-claim

- The food equation residual std slightly *worsens* (0.984→0.989). The report is honest about this:
  it prints the raw numbers at multiple points and the results file labels it "-0.5%". Framing it as
  "essentially unchanged" is defensible (0.5% on a noisy component). Not a defect.
- The X-13 decision (no binary in repo; ABS publishes no SA sub-index) is a sound, correctly-scoped
  choice — the brief explicitly permitted dummies.
- Interpretation (weak d_pm is a genuine fuel-volatility data feature, not seasonal attenuation) is
  supported: energy residual std falls only 0.2%, dummies are near-insignificant (only Q3 t=2.10).

## Minor / non-blocking observations

1. Two stale header comments in the .m file (lines 35–50) describe an earlier "partial-out /
   no-constant" design that the final code does NOT use (the code correctly adds an explicit
   constant). The docstring contradicts the implementation. Cosmetic only — the *executed* spec and
   the report body are correct — but the header should be reconciled to the constant+dummies form to
   avoid future confusion.
2. The item leaves the production `estimate_cpi_components.m` untouched (new file, not a replacement),
   which is the right call given DO-NOT-PROMOTE.

## Bottom line

Numbers independently reproduce exactly; econometrics is sound; no promotion; no unauthorized model
edit (the au_pac.mod diff is a different item's); closed items untouched; the one residual-std
worsening is honestly reported. The only issue is a stale docstring, which is cosmetic and
non-blocking. **PASS.**

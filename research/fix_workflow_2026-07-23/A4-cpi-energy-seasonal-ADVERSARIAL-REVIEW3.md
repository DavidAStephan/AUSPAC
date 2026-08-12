# A4-cpi-energy-seasonal — Adversarial Review 3 (econometrics + repo-doctrine)

**Reviewer role:** adversarial. **Date:** 2026-07-24. **Verdict: PASS.**

## What I did
- Read report `A4-cpi-energy-seasonal.md`, the new script `estimate_cpi_components_seasonal.m`,
  its results file, the baseline `estimate_cpi_components.m`, and the committed baseline results.
- **Independently re-ran the estimator** via `/Applications/MATLAB_R2026a.app/bin/matlab -batch`.
  My rerun output is **bit-identical** to the committed `results_cpi_components_seasonal.txt`
  (verified with `diff`). Verification is evidenced, not asserted.
- Checked the `au_pac.mod` working-tree diff for any CPI/energy/food parameter edits.

## Findings

### Econometric validity — PASS
- The seasonal script is a faithful superset of the trusted baseline: identical data loading
  (`gs_yq`/`align_quarters`), identical `dl=100*diff(log)` (all series in pp/quarter, no
  cross-class units seam), identical composite weights 0.50/0.35/0.15, identical W_PQ_M=0.1166,
  identical demeaning of continuous regressors. The in-script `Rf_base`/`Re_base` reproduce the
  committed baseline **exactly** (food 0.2831/0.0346 t=3.25/2.51; energy 0.0660/0.0989 t=0.51/1.85;
  std 0.984/3.401; N=142). [stated, re-verified]
- SA-vs-Trend / date parsing: series go through `get_series` (central date handling); no raw
  reads, no DAY-first trap introduced. LHS (energy/food) correctly identified as Original;
  regressors (national-accounts IPDs, RBA ICP) are SA. This is precisely the flagged asymmetry.
- The near-zero pass-through movement is **internally consistent, not a bug**: deterministic
  dummies remove only the seasonal *mean*, which is near-orthogonal to already-SA continuous
  regressors, so by Frisch-Waugh the pass-through coefficients should barely move — and they don't
  (energy Δ −0.0006/+0.0021; food Δ −0.0136/−0.0025). The brief's attenuation hypothesis is
  **honestly falsified**, which is the correct scientific outcome, not a papered-over one. [inferred]
- N=142 (143 Original quarters − 1 to differencing) matches the baseline's alignment exactly.

### Doctrine compliance — PASS
- No commits/stage/stash (working tree only; confirmed via `git status`).
- `dynare/au_pac.mod` IS modified in the working tree, but the diff is unrelated pre-existing work
  (`pv_piQ_aux`, `alpha_pcom`, `beta_s_perm`); **no** delta_energy_*/delta_food_* line changed.
  Current values (0.2831/0.0346/0.0660/0.0989) equal both HEAD and working tree — A4 did not touch
  them. No unauthorized mod edit, no coefficient promotion. [stated, verified via grep + git show]
- New file added; baseline estimator untouched. Closed items (theta_cost, lambda_hyst, etc.) not
  involved. X-13 correctly declined (no binary in repo; ABS publishes no SA sub-index).

### Verification claims — PASS (genuinely evidenced)
- "Reproduces all headline numbers exactly": confirmed by my own bit-identical MATLAB rerun.
- Prior docstring-staleness finding (from `-REVIEW.md`) is resolved: current header lines 35-50
  match the implemented `[ones(n,1),D1,D2,D3,x1,x2]` layout. The "two independent adversarial
  reviews" claim is if anything understated — three prior A4 review files exist.

### Honesty — minor over-reach (NOT fail-level)
1. SUMMARY says the treatment is "consistent with the three-component treatment prescribed."
   Dummies are applied to the *composite* `pi_en` before regression, not per sub-component. This is
   defensible (the three sub-components enter the model only through the composite) and the report
   body (lines 47-48) describes it accurately. The SUMMARY phrasing slightly over-reads the brief.
2. The report prose (line 122) surfaces the energy residual-std *improvement* (0.2%) but not that
   the **food** residual std slightly *worsened* (0.984→0.989, −0.5%, from lost df on insignificant
   dummies). This is stated openly in the results file ("improvement -0.5%"), so it is not concealed
   — just not echoed in the interpretation prose. Cosmetic.

Neither point changes any number, coefficient, or promotion recommendation. Both are cosmetic.

## Verdict
**PASS.** Econometrics sound, doctrine clean, verification independently reproduced bit-identically,
promotion correctly declined. The two honesty nits are cosmetic and do not warrant a fail.

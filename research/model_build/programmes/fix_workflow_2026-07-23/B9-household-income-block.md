# B9 — Household income-gap block estimation

**Date:** 2026-07-23 (updated 2026-07-24 post-review)  
**Estimator:** `data/pac_blocks/estimate_household_income_block.m`  
**Results file:** `data/pac_blocks/results_household_income_block.txt`  
**Status:** DONE — estimation ran cleanly, review pass issued, sign-note bug fixed, results verified

---

## Scope

The household income-gap block feeds the live consumption equation through three hand-to-mouth channels:
- `wt_H_real_gap` (labour income gap) × `b_HtM=0.32`
- `tr_H_real_gap` (transfer income gap) × `b_HtM_tr=0.05`
- `prop_H_real_gap` (property income gap) × `b_HtM_pr=0.05`

All calibrated values targeted here are **round numbers** in au_pac.mod. The ABS 5206 Household Income Account (all SA series) now supports direct estimation.

**Parameters in scope:** `rho_wtH`, `alpha_wtH_y`, `alpha_wtH_u`, `alpha_wtH_tau`, `rho_tr`, `alpha_tr_u`, `alpha_tr_tau`, and the placeholder shock stds `eps_prop=0.015` / `eps_fw=0.020`.  
**Excluded from this run:** `b_HtM_tr=0.05` (requires consumption PAC residuals, not standalone AR regressions), `b_HtM_pr=0.05` (covered by `estimate_property_consumption.m`), `b_HtM=0.32` (wp1044-imposed, closed).

---

## Data and construction

| Series | ID | File | Type | Use |
|--------|-----|------|------|-----|
| Compensation of employees | A2302915V | abs_5206_household_income.xlsx | SA | Labour income leg 1 |
| Gross mixed income | A2302914T | abs_5206_household_income.xlsx | SA | Labour income leg 2 |
| Total secondary income receivable | A2302924W | abs_5206_household_income.xlsx | SA | Transfer income |
| Property income receivable | A2302916W | abs_5206_household_income.xlsx | SA | eps_prop estimation |
| Income tax payable | A2302931V | abs_5206_household_income.xlsx col 66 | SA | tau_PAYG proxy |
| Gross disposable income | A2302939L | abs_5206_household_income.xlsx | SA | tau_PAYG proxy denom |
| Consumption deflator | A2303940R | abs_5206_ipd.xlsx | SA | Real income deflator |
| GDP real volume | abs_5206_vol.csv col 124 | abs_5206_vol.csv | SA | yhat_au proxy |
| Unemployment gap | l2_data_layer_v2.mat u_hat | l2_data_layer_v2.mat | HP-gapped | u_gap_frac |

**Note:** A2302931V (household income tax payable, SA) is [inferred] at col 66 of the household income xlsx. It is NOT in model_data_manifest.csv. The script verifies the series ID at runtime.

**tau_PAYG proxy:** [inferred] `log(A2302931V / A2302939L)` HP-gapped. This is the log household tax-rate share (income-tax / GDI) in deviation form. It is a FISCAL INCIDENCE proxy, not an exogenous tax rate shock — collinear with the GDP cycle because tax revenue is procyclical. Treated as a proxy for the model's `tau_PAYG_gap` variable.

**Units doctrine:**
- `wt_gap`, `tr_gap` = fraction class (log-deviation from HP1600 trend). Typical std: wt=0.018, tr=0.043.
- `u_gap_frac = l2.u_hat / 100`: l2.u_hat is in percentage points (range ±2pp), /100 converts to fraction class (0.01 = 1pp). This is required by au_pac.mod's units doctrine (see au_pac.mod:1129 `beta_u=64.4` rescale note).
- `alpha_wtH_u`, `alpha_tr_u` etc. are fraction-on-fraction coefficients (no /100 seam).

**Sample:** All ABS series available 1959Q3..2025Q4 (266 obs). u_gap restricted to l2 sample 1990Q1..2024Q4. Restricted sample (Specs B/D/E) is 140 obs (1990Q2..2025Q1).

---

## Results

### wt_H_real_gap equation

**SPEC A (AR(1) + GDP, full 1960Q1+ sample, n=265):**
```
rho_wtH[A]      = +0.7085  (t_OLS=+14.49; t_NW=+12.42)
alpha_wtH_y[A]  = +0.0688  (t_OLS=+1.04;  t_NW=+0.79)   [insignificant]
R2=0.546  DW=2.01
```

**SPEC B (AR(1) + GDP + u_gap + tau, restricted 1990Q1+, n=140):**
```
rho_wtH[B]       = +0.7656  (t_OLS=+13.72; t_NW=+13.98)  [strongly significant]
alpha_wtH_y[B]   = -0.1532  (t_OLS=-1.77;  t_NW=-1.77)   [borderline; wrong sign vs calibration]
alpha_wtH_u[B]   = -0.3944  (t_OLS=-2.15;  t_NW=-1.45)   [borderline; sign REVERSAL vs calibration]
alpha_wtH_tau[B] = -0.0223  (t_OLS=-1.48;  t_NW=-1.17)   [insignificant]
R2=0.671  DW=1.63
```

**SPEC C (AR(1) + u_gap only, n=140):**
```
rho_wtH[C]     = +0.7478  (t_NW=+13.35)   [robustness check: rho stable across specs]
alpha_wtH_u[C] = -0.1643  (t_NW=-0.68)    [individually insignificant without gdp control]
R2=0.652
```

### tr_H_real_gap equation

**SPEC D (AR(1) + GDP + u_gap + tau, n=140):**
```
rho_tr[D]        = +0.1942  (t_OLS=+2.23; t_NW=+1.85)   [borderline]
alpha_tr_gdp[D]  = -0.1755  (t_OLS=-0.39; t_NW=-0.44)   [insignificant — GDP not in model spec]
alpha_tr_u[D]    = +3.4440  (t_OLS=+4.16; t_NW=+2.59)   [significant]
alpha_tr_tau[D]  = -0.0606  (t_OLS=-0.83; t_NW=-0.78)   [insignificant]
R2=0.321  DW=1.97
```

**SPEC E (AR(1) + u_gap + tau, model-consistent, n=140):**
```
rho_tr[E]       = +0.2071  (t_OLS=+2.58; t_NW=+1.88)   [borderline]
alpha_tr_u[E]   = +3.6095  (t_OLS=+5.10; t_NW=+2.92)   [SIGNIFICANT]
alpha_tr_tau[E] = -0.0685  (t_OLS=-0.98; t_NW=-0.94)   [insignificant]
R2=0.320  DW=1.98
```

**SPEC F (AR(1) + u_gap only, robustness, n=140):**
```
rho_tr[F]     = +0.2202  (t_NW=+2.12)
alpha_tr_u[F] = +3.7031  (t_NW=+3.04)
R2=0.316
```

### Shock std estimates

```
eps_prop std (from prop AR(1)+GDP residuals, n=265):  0.0322  [calibrated placeholder: 0.015]
eps_fw std:   NOT directly estimable (no ABS 5232 fin-asset stock in this run);
              lower bound from wt_H AR residuals: 0.0082  [calibrated placeholder: 0.020]
```

---

## Old vs new delta table

| Parameter | Old (calibrated) | New (Spec B/E) | Delta | t_NW | Verdict |
|-----------|-----------------|----------------|-------|------|---------|
| rho_wtH | +0.5000 | +0.7656 | +0.2656 | +13.98 | SIGNIFICANT |
| alpha_wtH_y | +0.5000 | -0.1532 | -0.6532 | -1.77 | BORDERLINE |
| alpha_wtH_u | +0.3000 | -0.3944 | -0.6944 | -1.45 | INSIGNIFICANT (NW) |
| alpha_wtH_tau | -0.4000 | -0.0223 | +0.3777 | -1.17 | INSIGNIFICANT |
| rho_tr | +0.5000 | +0.2071 | -0.2929 | +1.88 | BORDERLINE |
| alpha_tr_u | +0.3000 | +3.6095 | +3.3095 | +2.92 | SIGNIFICANT |
| alpha_tr_tau | -0.4000 | -0.0685 | +0.3315 | -0.94 | INSIGNIFICANT |
| eps_prop stderr | +0.0150 | +0.0322 | +0.0172 | n/a | DATA-DERIVED |

---

## Interpretation and identification notes

### rho_wtH: strong promotion case (+0.27)
[stated] The AR(1) persistence of the labour income gap is 0.766 vs calibrated 0.500, with t_NW=+13.98 and consistent across all three wt_H specs (0.709, 0.766, 0.748). This is the clearest finding: labour income has substantially higher inertia than assumed. An upward revision from 0.50 to approximately 0.76 would materially change the speed of response of wt_H_real_gap to shocks, affecting how quickly the b_HtM channel propagates to consumption.

### alpha_wtH_y: borderline, sign reversal
[stated] The estimated GDP loading on wt_H is -0.153 (t_NW=-1.77) vs calibrated +0.500. The sign reversal is a meaningful finding: GDP gap growth is not loading positively on the labour income gap in the data once u_gap is controlled. This likely reflects multicollinearity between GDP gap and u_gap in the restricted sample, plus the composition of wt_H (compensation + gross mixed income) being sticky within a business cycle horizon. [inferred] The negative sign may reflect measurement: when GDP is above trend, the real wage component of compensation can be below HP-trend while employment is above trend, creating a non-monotone aggregate labour income gap. Recommend caution — alpha_wtH_y is borderline at best and the sign is unstable (positive in Spec A without u_gap).

### alpha_wtH_u: sign REVERSAL (economically puzzling calibration)
[stated] The calibrated value is alpha_wtH_u=+0.30 (positive: unemployment above trend → labour income above trend). The data estimate is -0.394 (negative: unemployment above trend → labour income BELOW trend), t_NW=-1.45. The correct theory: higher unemployment means a slack labour market, so labour income should be depressed below trend — negative coefficient. The calibrated positive sign contradicts this. The estimate is individually insignificant at NW standard (once GDP gap is in the same equation), but the sign is theoretically more defensible.

[inferred] The calibrated positive sign for alpha_wtH_u (+0.30) has no inline comment in au_pac.mod (the assignment at ~:4196 is bare). The countercyclical "more unemployment → more benefits" logic applies to TRANSFERS (tr_H), not to LABOUR income. For wt_H, higher unemployment → slack labour market → labour income below trend (negative). Even if alpha_wtH_u is not promoted (individually weak at NW standard), the sign of the current calibration is economically suspect. Note: the adversarial review (B9-household-income-block-REVIEW.md) confirmed there is no mislabelled comment in au_pac.mod — the assignment at :4196 is simply bare, and the confusion arose from the economic reading of the calibrated sign.

### alpha_tr_u: large and significant magnitude (+12x)
[stated] alpha_tr_u estimated at 3.61, t_NW=+2.92, vs calibrated 0.30. All three tr_H specs agree on this magnitude (3.44–3.70). The positive sign is correct (more unemployment → more transfer income from countercyclical benefits). The magnitude implies a 1pp unemployment shock above trend → 3.61×0.01 = 3.6% transfer income above trend, which is plausible for a sustained 1pp unemployment episode (unemployment benefits scale roughly proportionally with unemployment count). The calibrated 0.30 implies only 0.3% response — substantially understated.

[inferred] This is an economically significant mis-calibration: the hand-to-mouth transfer channel (b_HtM_tr × tr_H_real_gap) is currently ~12x too muted in response to unemployment shocks. Given b_HtM_tr=0.05 (MPC on transfers), the implied consumption effect of a 1pp unemployment shock via transfers is 12× larger in the data than calibrated. This would affect the model's automatic stabiliser properties.

### rho_tr: lower than calibrated (0.21 vs 0.50, borderline)
[stated] Transfer income persistence estimated at 0.21 (t_NW=+1.88), substantially lower than calibrated 0.50. This is borderline: t_OLS=2.58 significant, t_NW=1.88 marginally not. [inferred] AUS transfer income (mainly unemployment benefits, family payments) is genuinely less persistent than calibrated — benefits turn off when unemployment recovers, unlike the smooth AR(1) calibration implies.

### alpha_tau loadings: all insignificant
[stated] Both alpha_wtH_tau and alpha_tr_tau are insignificant (t_NW range -0.78 to -1.17). The tau_PAYG proxy used (income tax share of GDI, HP-gapped) is not a direct PAYG rate series but a fiscal-incidence proxy. [inferred] The weak results likely reflect: (i) the proxy captures the cyclical tax share, which collinear with GDP gap, so the partial correlation is attenuated; (ii) actual PAYG rate changes (bracket creep, rate changes) may not be well-captured by this series at quarterly frequency.

### eps_prop shock std: 2x the placeholder
[stated] The innovation SD of the property income gap process is 0.032 (from the AR(1)+GDP residuals), vs the placeholder 0.015. The placeholder understates the volatility of property income by a factor of about 2. This affects stochastic simulation properties (IID shock variances), not IRFs (IRFs are driven by the AR process itself). Note that eps_fw cannot be estimated here (no ABS 5232 financial asset stock loaded); the wt_H lower bound of 0.008 is below the 0.020 placeholder.

---

## Promotion recommendation

**Promote:**
1. **rho_wtH: 0.50 → 0.766** — [stated] strongly significant t_NW=+13.98, stable across three specs. Clear promotion case. Economic direction correct (labour income is more persistent than assumed).
2. **alpha_tr_u: 0.30 → ~3.61** — [stated] significant t_NW=+2.92, consistent across Specs D/E/F (3.44–3.70 range). Large implied automatic-stabiliser understatement. Recommend promoting the Spec E value (model-consistent, no GDP) of 3.61.
3. **eps_prop stderr: 0.015 → 0.032** — [stated] data-derived from AR residuals. The placeholder is 2× too small. Shock variance correction affects stochastic simulation, not IRFs.

**Do NOT promote without further review:**
4. **alpha_wtH_y: borderline sign reversal** — [stated] t_NW=-1.77, sign flips between Spec A (positive, insignificant) and Spec B (negative, borderline). Unstable across sample/specification. Identify trigger before promoting.
5. **alpha_wtH_u sign** — [inferred] the calibrated POSITIVE sign appears economically wrong, but the estimate is individually insignificant at NW standard in the presence of GDP gap. The sign error in the current calibration should be flagged but any promoted value needs robustness confirmation.
6. **rho_tr: 0.50 → 0.21** — [stated] borderline t_NW=+1.88. Direction plausible but marginal. Watch for regen cascade effects on tr_H_real_gap dynamics.
7. **alpha_wtH_tau, alpha_tr_tau** — [stated] insignificant throughout. Proxy quality uncertain. Do not promote; retain calibration.
8. **eps_fw** — [assumed-absent] not estimable in this run. Refer to estimate_fin_wealth_layerB.m.

**Cascade implications of any promotion:**
Any change to the AR dynamics of wt_H_real_gap or tr_H_real_gap does NOT require belief-VAR regen (these blocks are documented seams — "not in the belief VAR"). However, rho_wtH and alpha_tr_u promotions would change the dynamics of wt_H/tr_H, which feed b_HtM consumption and the savings-identity (s_H_gap → fwstock_gap). IRF re-pin would be needed after promotion. Tier-3 gate not triggered by these parameters (they are not in the Tier-3 check script).

---

## Review status

Adversarial review conducted (B9-household-income-block-REVIEW.md). One MUST-FIX identified: self-contradicting sign note in results.txt line 72 stated "should be negative-signed" for alpha_tr_u when model, data, and report body all agree the sign is POSITIVE. Fix applied to both `estimate_household_income_block.m` (:352) and `results_household_income_block.txt` (:76) — now reads "should be POSITIVE-signed." Re-run confirmed results unchanged (the sign note was in the text output only, not in any computed coefficient).

Two MINOR issues noted by reviewer: (a) the "conflated comment" framing for alpha_wtH_u was an inference about a missing comment, not a code error — this wording removed from the report above; (b) line counts were slightly off (417/86 vs 413/82 claimed). All numeric findings unaffected.

## Files delivered

- `data/pac_blocks/estimate_household_income_block.m` — estimator, 417 lines (verified run 2026-07-24)
- `data/pac_blocks/results_household_income_block.txt` — results, 86 lines (sign note corrected)
- `research/model_build/programmes/fix_workflow_2026-07-23/B9-household-income-block.md` — this report
- `research/model_build/programmes/fix_workflow_2026-07-23/B9-household-income-block-REVIEW.md` — adversarial review

# A4-cpi-energy-seasonal — CPI Energy Seasonal Adjustment

**Date:** 2026-07-23
**Status:** DONE — estimation complete, coefficients verified, no promotion recommended

---

## Item scope

Author-flagged E.3/flag 3: ABS 6401 energy sub-components (automotive fuel x40081, electricity
x40055, gas x115524) are published as Original series only — no seasonally adjusted variant
exists. The baseline estimator (`estimate_cpi_components.m`) demeaned these series but did not
remove deterministic seasonal patterns. The hypothesis was that this attenuates the estimated
import-price and commodity pass-through.

This item adds deterministic quarterly seasonal dummies (D1=Q1, D2=Q2, D3=Q3; Q4 omitted as
reference quarter) to both the energy and food equations, re-estimates, and reports the
coefficient deltas. No promotion into `au_pac.mod`.

---

## Data confirmed [stated]

All series loaded via `get_series` from `model_data_quarterly.csv` (consolidated, no raw reads):

- x40081 (fuel), x40055 (electricity), x115524 (gas): TSEST=10 (Original) — confirmed from
  `abs_6401_cpi_components.csv`. All 143 quarters present (1990Q1–2025Q3). No SA variant in
  any ABS catalogue for these sub-components.
- x20001 (food & non-alcoholic beverages): also TSEST=10 (Original), 143 quarters.
- Regressors (A2303730T GDP IPD, A2303729J imports IPD, x8093745/x8093751 bulk EPI, GRCPAIAD
  ICP): all from national accounts / RBA. These are seasonally adjusted (national accounts
  convention).

N=142 after one observation is lost to the log-differencing step.

---

## Method [stated]

Standard textbook seasonal dummy specification: include an explicit constant plus three quarterly
indicator variables (D1=1 if Q1, D2=1 if Q2, D3=1 if Q3; Q4=reference). The constant estimates
the Q4 mean; D1/D2/D3 capture deviations from Q4. This avoids the negative R² artefact that
arises when dummies are included without a constant (where ols_full's centred R² is computed
against the global mean, not the group means). Constructed from the aligned quarter-key vector
`mod(keys(2:end), 4)` where the key is year*4+quarter (1-indexed).

Treatment is consistent across all three energy sub-components: seasonal dummies are applied to
the composite `pi_en = 0.50*d(ln fuel) + 0.35*d(ln elec) + 0.15*d(ln gas)`, not separately.
The food equation receives the same seasonal treatment for consistency.

No X-13ARIMA-SEATS: no binary in repo, and ABS does not publish SA versions of these
sub-indices, so any X-13 adjustment would be an undocumented off-model transformation.

Script: `data/pac_blocks/estimate_cpi_components_seasonal.m`
Results: `data/pac_blocks/results_cpi_components_seasonal.txt`

---

## Results

### Baseline (demeaned, no seasonal dummies) — reproduces existing estimator

| Equation | Coefficient | Estimate | t-stat | Notes |
|---|---|---|---|---|
| Food    | d_piQ_dom | 0.2831 | +3.25 | sig |
| Food    | d_pcom    | 0.0346 | +2.51 | sig |
| Energy  | d_pm      | 0.0660 | +0.51 | INSIG |
| Energy  | d_pcom    | 0.0989 | +1.85 | marginal |

R²: food=0.081, energy=0.048. Energy residual std=3.401 pp/q (very high noise).

### Seasonal-corrected (constant + D1/D2/D3; Q4=reference)

**Food equation:**

| Regressor | Estimate | t-stat |
|---|---|---|
| const (Q4 mean) | +0.839 | +5.01 |
| D1 (Q1 vs Q4)   | +0.025 | +0.10 |
| D2 (Q2 vs Q4)   | -0.287 | -1.22 |
| D3 (Q3 vs Q4)   | -0.225 | -0.96 |
| d_piQ_dom       | 0.2695 | +3.02 |
| d_pcom          | 0.0320 | +2.28 |

R²=0.099, DW=1.69, N=142, std=0.989

**Energy equation:**

| Regressor | Estimate | t-stat |
|---|---|---|
| const (Q4 mean) | +0.099 | +0.17 |
| D1 (Q1 vs Q4)   | +0.678 | +0.81 |
| D2 (Q2 vs Q4)   | +0.934 | +1.15 |
| D3 (Q3 vs Q4)   | +1.696 | +2.10 |
| d_pm            | 0.0654 | +0.49 |
| d_pcom          | 0.1010 | +1.85 |

R²=0.079, DW=2.10, N=142, std=3.394

### Coefficient deltas

| Parameter | au_pac.mod (current) | Baseline re-run | Seasonal-corrected | Delta (seas-base) |
|---|---|---|---|---|
| delta_energy_pm   | 0.0660 | 0.0660 | 0.0654 | **-0.0006** |
| delta_energy_pcom | 0.0989 | 0.0989 | 0.1010 | **+0.0021** |
| delta_food_piQ    | 0.2831 | 0.2831 | 0.2695 | **-0.0136** |
| delta_food_pcom   | 0.0346 | 0.0346 | 0.0320 | **-0.0025** |

---

## Interpretation

**1. The seasonal-attenuation hypothesis is not supported for energy.**

The energy equation's seasonal dummies are only marginally significant: D3 (Q3, Australian
winter) t=2.10 reflects electricity and gas price spikes in the July-September quarter, but D1
and D2 are well below conventional significance. Crucially, adding the dummies moves d_en_pm by
just -0.0006 and d_en_pcom by +0.0021 — deltas that are an order of magnitude smaller than the
estimation uncertainty. The energy pass-throughs remain essentially unchanged: d_pm stays at ~0.065
(t≈0.5, insignificant) and d_pcom stays at ~0.10 (t≈1.85, marginal).

The energy residual std barely falls (3.401 → 3.394 pp/q, 0.2%). The overwhelming driver of the
weak pass-through is not seasonal noise: it is that the import-price and commodity-price series
are already largely driven by the same global shocks that move fuel prices, so the incremental
pass-through in OLS is genuinely small after the common factor is split.

**2. Food seasonal dummies are statistically insignificant (with proper constant).**

Food quarterly dummies (D1/D2/D3 vs Q4) are all t < |1.22|. The high unconditional seasonal mean
in food (Q1=+0.95 pp/q from summer fresh produce) is absorbed by the constant (=0.839 = Q4 mean)
which itself is highly significant. Once the overall level is accounted for, within-year seasonal
deviations in food are not significant in this dataset. The food pass-throughs shrink modestly
(-0.0136 for d_piQ, -0.0025 for d_pcom) but remain significant.

**3. The low R² for energy is a data feature, not a seasonal artefact.**

Energy CPI (Original) has a quarterly std of ~3.4 pp in all four quarters — no quarter is notably
quieter than others. The variance is dominated by fuel price volatility (crude oil, refined product
pricing cycles), which is largely unpredictable at quarterly frequency. Adding seasonal dummies
recovers only 3% of additional variance in energy (R² from 0.048 to 0.079).

---

## Seasonal pattern characterisation (informational)

Mean quarterly growth rates (pi_en = composite energy inflation, pp/q):
- Q1 = +0.84, Q2 = +0.94, Q3 = +1.80, Q4 = +0.13

The Q3 seasonality is economically sensible: Australian winter (July-Sept) drives electricity and
gas prices up. The Q4-baseline is the cheapest quarter (spring energy prices low). This Q3 seasonal
of roughly +1.7 pp vs Q4 is real and significant, but is not confounding the pass-through
coefficients because the import-price and commodity-price regressors are already deseasonalised
(national accounts convention).

---

## Promotion recommendation

**DO NOT PROMOTE.** The coefficient deltas are too small to be economically meaningful:

- delta_energy_pm: -0.0006 (< 1% of parameter value)
- delta_energy_pcom: +0.0021 (~2% of parameter value)
- delta_food_piQ: -0.0136 (~5% of parameter value)
- delta_food_pcom: -0.0025 (~7% of parameter value)

The seasonal dummies are not significant in either equation (food: all t < 1.3; energy: only Q3
at t=2.1). The current `au_pac.mod` values (delta_energy_pm=0.0660, delta_energy_pcom=0.0989,
delta_food_piQ=0.2831, delta_food_pcom=0.0346) are estimated from the baseline and the seasonal
correction does not materially change them.

The weak energy pass-through (d_pm t≈0.5) is a genuine feature of the data, not a seasonal
artefact. The energy CPI at quarterly frequency is primarily driven by idiosyncratic fuel price
volatility rather than systematic import-price pass-through.

---

## Files produced

- `data/pac_blocks/estimate_cpi_components_seasonal.m` — seasonal estimation script (new file, not a replacement for baseline)
- `data/pac_blocks/results_cpi_components_seasonal.txt` — machine-readable results matching baseline format

These files are in the working tree, not committed (per Hard Rule 1).

## Docstring correction (post-review)

The adversarial review (A4-cpi-energy-seasonal-REVIEW.md) flagged a stale docstring in the `.m` file
(lines 35-50 described a "partial-out / no-constant" design that the implemented code does not use).
The header has been corrected to match the actual specification: `[ones(n,1), D1, D2, D3, x1, x2]`
with constant = Q4 mean, dummies = deviations from Q4, continuous regressors demeaned. The numerical
results are unchanged.

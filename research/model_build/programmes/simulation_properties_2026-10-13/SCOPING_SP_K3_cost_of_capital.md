<!-- model-sha1: 101ee68e5c8c217441ede43f1e0279fd2fc3e3c5 | written: 2026-10-16 -->
# SCOPING SP.K3 — business investment's cost of capital against FR-BDF and ECB-BASE (no model change; scoping only)

Plan §1.-852 item K3. Written 2026-10-16. Nothing built or run.

## The three forms

| | AUSPAC (record) | FR-BDF 2026 (WP 1044 eq. 45, 47–50) | ECB-BASE (WP 2315 §3.1.2, §3.3, App. B.5) |
|---|---|---|---|
| financing rate | the government 10-year yield GAP (`AU_I10Y_GAP`, belief-PV + term premium), loading 0.70, AR 0.23 | WACC = 0.51 cost of equity + 0.35 bank lending rate + 0.14 BBB bond rate, each = 5-year sovereign + a spread | a composite REAL rate: NFC lending rate, corporate bond yield, cost of equity, weighted by NFC liabilities |
| spreads | none | COE spread AR(1) 0.93; bank and BBB spreads on corporate leverage (debt/equity) with AR(1) residuals — a financial accelerator | each rate = risk-free + its own spread equation |
| real deflator | expected inflation via the Fisher term on the inflation anchor | PV of expected value-added inflation | expected inflation |
| relative price / capital gain / tax | relative investment price, smoothed capital gain (0.975), CIT gap | relative price P_I/P_Q; no tax | relative price and capital gains in the user cost; δ averaged |
| elasticity of investment to the user cost | ~0.54 in the target (CES σ / uc_ss) | σ = 0.495 | 1 (Cobb-Douglas) |

## Why AUSPAC carries no spreads, and what that ruling did NOT decide
R-B3 (§1.-89; its option (a) KILLED at K6, §1.-101) is about the FORWARD financial/FX extension and the 10-year rate's LEVEL: production's
`i_LB_firms` and `i_BBB` read the i_10y LEVEL, which AUSPAC cannot carry (its i_10y IS the expectations-hypothesis gap,
`blocks/financial.m:913`). A spread entering the user cost IN GAP FORM — RKB_GAP = 0.70·I10Y_GAP + Σ w_j·SPREAD_GAP_j + … with each spread an
AR(1) in its gap — does not need the 10-year level. Whether that is inside R-B3's closure is a question for the principal (the
"delegation licenses nothing closed" rule): this note does not treat it as open.

## Australian data in the repo
- Business lending rate: RBA F5 `FILRLBWAV` (large business, weighted average variable) and small-business series, monthly to 2026-04
  (`data/abs_rba/rba_f5_data.csv`); the older quarterly `data/au_business_lending_rate_q.csv` stops at 2019Q3 (stale).
- Corporate bond yields/spreads: RBA F3 NFC A- and BBB-rated yields (`data/abs_rba/rba_f3_data.csv`); the built quarterly spreads
  `data/au_corporate_spreads_q.csv` (A, BBB over 10-year, 2005Q1–2024Q4) need extending to 2026Q2.
- Cost of equity: NOT in the repo. ECB-BASE and FR-BDF build it from a dividend-discount model on equity prices and dividends; an Australian
  version needs ASX 200 dividends/earnings and prices (RBA F7 or market data) — a data acquisition step.
- Liability weights: ABS 5232 (financial accounts) NFC liabilities by instrument — not yet in the repo.

## What a Tier 0 could measure (if the principal licenses it)
1. Do the lending-rate and BBB spread GAPS help the non-mining host? Add them to the user cost on history (gap form, weights from 5232 or
   FR-BDF's), re-fit the host PAC-consistently (the K0 grid, EC 0.07 / L1 0.33 held) and the user-cost law; t-statistics against zero and BIC.
2. The ECB-BASE unit elasticity vs AUSPAC's ~0.54: a DOLS of ln(I/Y) on the log user cost with each financing-rate definition.
Both need no model change. A build would add one spread state (AR(1)) per instrument to the financial block and a weighted sum to
`AU_RKB_GAP`, and owes the PF leg in its clone (the user cost reads the forward 10-year yield in MCE/HY).

## Recommendation
Ask the principal whether a gap-form spread channel is inside R-B3 before any Tier 0. If licensed, start with the lending-rate spread alone
(data complete to 2026Q2; bank lending is the largest debt instrument for Australian non-financial firms [inferred, not measured here — 5232 would confirm]), then BBB; leave the cost of equity until the data
exist.

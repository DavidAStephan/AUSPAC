<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 8839941e | flags:  | written: 2026-10-31 -->
# PREREG BC2U — the asset-pricing anchor P = R/uc, DATA TIER 0 (no model change)

Written 2026-10-31 BEFORE the run. The principal (R393): "test the spec again. the long-run asset price relationship should be
house price = rent/usercost". So the long run is log P − log R + log uc = const, and house prices error-correct to it.

## Series (auspac/data/dbase_updated.mat, the dwelling/financial blocks' histories)
- ph = log real house price, NOT de-trended: the script re-reads data/house_price_q.csv exactly as dwelling.m:221-247 does (date join,
  log, less log AU_PQ) and stops before dwelling.m's de-trend.
- r = log real rent (ABS CPI rents cumulated, less log CPI).
- uc (annual, fraction) = 4·(AU_I_LH − πe)/100 + 4·au_delta_h − g, with AU_I_LH the RBA F5 standard variable housing rate /4
  (financial.m:834), au_delta_h 0.00718/q (compiled), and:
  - U1 (main): πe = AU_PIBAR (perceived trend inflation), g = the sample's real-rent drift (Gordon: prices grow with rents);
  - U2: πe = AU_PIBAR, g = 0;
  - U3: πe = year-ended CPI inflation / 4, g = real-rent drift.
  A quarter with uc ≤ 0.002 is reported and dropped (log undefined).

## Tests (1995Q1–2026Q2; Newey–West(4) t)
- LR1 levels: ph = c + a·r + b·log uc. Theory a = +1, b = −1 (t against each). Engle–Granger ADF(4) on the residual (5 % ≈ −3.74).
- LR2 imposed: z = ph − r + log uc; ADF(4) with constant (5 % ≈ −2.89).
- ECM, y = AU_DLN_PH: E0 = the live law's regressors unrestricted (const, DLN_PH(−1), Y_GAP(−1), rr(−1), PH_GAP(−1), PH_EQ(−1), HD_GAP(−1));
  E1 = const, DLN_PH(−1), Y_GAP(−1), rr(−1), z(−1) (scarcity left to work through rents, as the principal's design has it);
  E1h = E1 + HD_GAP(−1); E2 = const, DLN_PH(−1), Y_GAP(−1), rr(−1), ph(−1), r(−1), log uc(−1) (implied a, b; Wald of a=1, b=−1).

## Gate
**IDENTIFIED** iff on U1 the E1 loading on z(−1) is negative with t_NW ≤ −1.96 on the full sample AND ex-2020-21. Reported beside it,
not gating: E1 vs E0 BIC; LR2's ADF; E2's implied a, b. U2/U3 are robustness: a result on U1 alone is disclosed as such.
## Decision (to the principal)
Identified → build row BC2.U: AU_PH_EQ re-specified as log R − log uc (levels, with the rent and user-cost levels the model needs), λ
estimated; prereg, screen, landing battery. Not identified → disclose; the principal may still impose it as a theory target (coefficient
policy: impose theory targets, estimate speeds), with λ estimated on the imposed anchor.
Stated limits: CPI rents are a smoothed stock-of-leases index; the 1995–2021 fall in rates is one long swing; πe and g are choices.

<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 2b7a73a2 | flags:  | written: 2026-10-31 -->
# PREREG BC2R — rents → house prices, DATA TIER 0 (no model change)

Written 2026-10-31 BEFORE the run. The principal asked (2026-10-31): "Shouldn't it run the other way? Demand/supply of rents
determines house prices?" Live model (consumption_joint.mod): rent inflation = AU_PIBAR + AU_PI_Q_DW (the dwelling-construction
deflator) + res (line 2742); house prices AU_DLN_PH (line 2529) error-correct toward AU_PH_EQ = −4·AU_UC_TREND − 2·stamp (line 2526),
with AU_HD_GAP entering directly (0.8547). Neither reads the other. This Tier 0 asks the data which direction exists.
Frame: the dwelling block's histories in auspac/data/dbase_updated.mat (AU_PH_GAP = log real house price, linearly de-trended,
dwelling.m:205-261). Real rent = cumulated ABS CPI rent inflation less log CPI, de-trended over the same window.

## Part A — house prices (y = AU_DLN_PH, fraction/q)
- H0 (the live law's regressors, unrestricted): const, DLN_PH(−1), Y_GAP(−1), rr(−1) = (I_GAP − PI_GAP)(−1)/100, PH_GAP(−1), PH_EQ(−1), HD_GAP(−1).
- H1 = H0 + RENT_GAP(−1) (real rent, de-trended). Asset pricing predicts a POSITIVE loading (higher rents → house prices catch up).
- H2 = H0 with PH_GAP(−1) replaced by the price-to-rent gap PR(−1) = PH_GAP − RENT_GAP (EC on the price-to-rent ratio; NEGATIVE predicted).
- **Rents → house prices IDENTIFIED** iff H1's RENT_GAP has t ≥ +1.96 (Newey–West, 4 lags) on the full sample AND keeps its sign ex-2020-21,
  or H2 beats H0 on BIC with a negative PR loading of |t| ≥ 1.96.
- Side question (no gate): does HD_GAP(−1) keep its t once rents are in (H1/H2)?

## Part B — scarcity → rents (y = rent inflation − AU_PIBAR, %/q)
- B0 = BC2's M1 (const, y(−1), PI_Q_DW). B1 = B0 + RENT_GAP(−1) + PPD_DEV(−1) (an EC between the real rent level and persons per
  dwelling, both de-trended levels). B2 = B0 + 4-quarter average of Δppd(−1..−4).
- **Scarcity → rents IDENTIFIED** iff a PPD term has t ≥ +1.96 (NW) full sample and keeps its sign ex-2020-21.

## Decision (recommendation to the principal, nothing built)
A yes, B yes → re-spec as asked: scarcity sets rents, rents + user cost set house prices. A yes, B no → rents into the house-price anchor,
scarcity stays on house prices (disclose). A no → keep the live direction; disclose the asset-pricing link as untested-by-data.
Every case: BC2.R (the rent law's construction loading, 0.072 vs 1) stands on its own.
Stated limits: levels of persistent series over ~125 quarters — NW s.e. reported, but spurious-regression risk remains; de-trending is a
declared normalisation; CPI rents are a smoothed stock-of-leases measure.

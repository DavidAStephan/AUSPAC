<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: b0888656 | flags:  | written: 2026-10-31 -->
# PREREG BC2V — speeding up the P = R/uc error correction, DATA TIER 0 (no model change)

Written 2026-10-31 BEFORE the run. The principal: "look at ways to speed up the ECM term? covid dummies, linear trends, etc." Base: BC2U's
U1 anchor z = log real house price − log real rent + log uc (§1.-1094: λ −0.0119, t −2.34; with HD_GAP −0.020, t −3.26; z not stationary).
Every variant is run twice: E1 (const, DLN_PH(−1), Y_GAP(−1), rr(−1), EC terms) and E1h (E1 + HD_GAP(−1)); 1995Q1–2026Q2, NW(4) t.

## Variants (fixed before the run)
- V0 base.
- V1 COVID: impulse dummies for each quarter 2020Q1–2021Q4 (8).
- V2 linear trend in the anchor: t(−1) beside z(−1) (the anchor drifts at a free rate; implied drift = −coef_t/λ, reported %/yr).
- V3 V1 + V2.
- V4 broken trend, break FIXED at 2004Q1 (the end of the early-2000s boom): trend in the anchor until 2004Q1, flat after.
- V5 broken trend, break SEARCHED over 1998Q1–2016Q4 by BIC (E1h); reported as searched.
- V6 free user-cost loading, rent imposed at 1: (ph − r)(−1) and log uc(−1) separately; implied b = coef_uc/λ (theory b = 1 on +log uc).
- V7 V6 + V2.
- V8 stamp duty: AU_TAU_STAMP_GAP(−1) added to V0 (the live anchor carries it).
- V9 extrapolative capital gains: g = trailing 40-quarter average real house-price growth (annual), floored so uc ≥ 0.5 %; floors counted.
Per variant: λ (the z or (ph − r) loading), t_NW full and ex-2020-21 (dummies dropped there), half-life ln 0.5/ln(1+λ), BIC, and an ADF
(4 lags) on the implied long-run gap (z less its estimated drift; 5 % ≈ −2.89 with constant, −3.45 with trend).

## Selection rule (fixed before the run)
Recommend the most parsimonious variant with (i) λ < 0, t_NW ≤ −1.96 full AND ex-2020-21; (ii) a long-run gap whose ADF rejects a unit
root at 5 %, or failing that the fastest λ meeting (i); (iii) an implied drift or b of interpretable sign and size (a trend must be
named: deregulation/disinflation, land scarcity). V5 can be recommended only if V4 (the fixed break) points the same way. Disclose that this
is a ten-variant search: a winner's t is optimistic.

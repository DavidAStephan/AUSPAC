# Dwelling-investment equations in the reference models (agent read, 2026-11-16)

<!-- model-sha1: ea271379eb58ec41be277eca8c71fa58c95e7066 | repo-head: 609bb05 | flags:  | written: 2026-11-16 -->

A read-only subagent's report, kept as received (lightly trimmed). Page numbers are PDF pages (printed page in brackets where
different); files are in `references/`. Tags are the agent's: [stated] = printed in the paper, [inferred] = read off a chart or
derived. Not re-verified line by line by the main session.

**Headline:** every reference model puts a real-rate or user-cost LEVEL term and a house-price or q term in the dwelling-investment
target. None has a target of trend plus cyclical state only.

## FR-BDF 2019 (`wp736.pdf`)
- **Target**, eq (66), p69 (66) [stated]: log I*_H = log g0 + PV(y_H) + g1(p_IH - p_C)(-1) + g2(p_SH - p_C)(-2) + g3 log(i_LH - PV(pi_Q) + d_H)(-2).
  Scale: permanent household disposable income, unit coefficient. p_IH the new-housing deflator, p_SH the existing-housing-stock
  price, p_C the consumption deflator. i_LH the household bank lending rate, deflated by expected value-added inflation; d_H 1.8 % a
  year. Table 4.6.14 (estimate, s.e.): g1 = -2.2 (0.11), g2 = +0.55 (0.036), g3 = -0.071 (0.023), an elasticity to the log user cost.
- **Short run**, eq (67), Table 4.6.15, p70 (67) [stated]: EC speed 0.056 (0.019); lag 0.62 (0.069); change in the output gap 0.34
  (0.20); existing-house-price growth less its trend 0.32 (0.09); omega 0.36. The policy function for the expected target gap loads
  the rate gap at -0.15 (Table 4.6.16, p71).
- **Lending rate**, eq (68), p71 [stated]: EC to the 10-year yield, speed -0.047.
- **House price**, eq (69), Table 4.6.18, p71-72 [stated]: AR(2) in the price's growth (0.48, 0.43), no interest-rate term.
- **IRF**, Fig 5.2.1, p109 (106): one-period +100 bp annualised short rate, persistence 0.92 [stated]. By eye about -0.64 % near Q12 [inferred].

## FR-BDF 2026 (`FR-BDF-update.pdf`)
- **Target**, eq (36), p48 (45), Table 3.5.6, p50 [stated]: same form, contemporaneous, the user cost in LEVEL, centred:
  g3[i_LH - PV(pi_Q) + d_H - (ibar - pibar_Q)]. g1 = -1.43 (0.23), g2 = +0.38 (0.07), g3 = -11.6 (2.90), a semi-elasticity. Rate units
  are not stated; if rates are quarterly fractions that is about -2.9 % per 1 pp annual [inferred].
- **Short run**, eq (37), Table 3.5.7, p50-51 [stated]: EC 0.12 (0.04); lag 0.18 (0.08); 0.50 (0.11) on output growth less HP-trend
  growth; 0.05 (0.03) on the four-quarter change in (p_SH - p_IH), lagged; COVID dummies. The expected-target policy function loads
  the rate gap at -0.1945 (Table 3.5.8).
- **House price**, eqs (39)-(40), Table 3.5.10, p52-53 [stated]: now an ECM. Target = constant + log(permanent income / housing
  stock) + a1(i_LH + d - PV(pi_Q)), a1 = -16.95 (11.46). EC speed 0.21; change in the user cost -2.05 (1.34); lagged change in
  mortgage debt 0.017 (0.007).
- **IRF**, Fig 4.1.1, p97 (94), and Fig 5.1.1, p107 (104): same shock, persistence 0.89 [stated]. By eye: VAR-based about -0.80 at
  Q9-10, MCE about -0.6 at Q7, Hybrid about -1.15 at Q10 [inferred].

## ECB-BASE (`ecb-base.pdf`)
- **Target**, eqs (15)-(18), p20-21 (19-20), Table D.4, p97 [stated]: ih* = b0 + y + b1*uc_H + b2*rp_H + trend. Scale: output, unit
  coefficient. rp_H = house-price index over the residential-investment deflator. uc_H = 0.034 + d_H + r_NFC - E(-1)[change in
  rp_H]. b1 = -0.16 (0.06), an elasticity ("an increase of the user cost by 1% decreases residential investment by 0.16%");
  b2 = +1.06 (0.10); trend -0.01.
- **Short run**, p21, Table D.4 [stated]: EC 0.096 (0.046); lags 0.049 and 0.227; de-trended GDP growth 1.05 (0.23).
- **House price**, eqs (63)-(66), p44-45, Table D.24, p107 [stated]: target on income over housing stock (0.98) and the ownership
  user cost (-0.60, s.e. 0.071), uc_HP = constant + d + mortgage rate - expected inflation + tax - 0.4 x expected relative price
  growth. EC 0.034; lag 0.674.
- **IRF**: Fig D.3, p111, shows total real investment only. A residential IRF is not found.

## ECB-MC (`ecb-mc.pdf`)
- **Target**, eqs (13)-(14), p38 (37), same form as ECB-BASE; code listing p78 [stated]: log(HH_OIHR) = const + trend + b*log(YER)
  + b*log(HH_U_IHR2) + b*log(S_RPPD_IHD), HH_U_IHR2 = 400*(0.034 + LRN/400 - EHIC/400 - ES_RPPD_IHD/100). Coefficient values are not
  printed.
- **Short run**, Table 3, p61 (60) [stated]: EC speed DE 0.057, FR 0.035, IT 0.211, ES 0.084, NL 0.006.
- **IRF**: Fig 9, p64, total investment only.

## EMMA (`emma/emma.pdf`, `emma/7.investblock.prg`, `emma/9.hhblock.prg`)
- **Equation** (4)-(4c), p28-29 (24-25) [stated]: a Tobin's-q investment-rate equation with no separate target:
  ID = b1(AR - CC) + b2*ID(-1) - b3*D4(cash - 10y)(-1); AR = housing rents net of land rent over (construction price x K);
  CC = real 10-year bond rate + depreciation + risk premium. b1 = 0.07 and b2 = 0.9 imposed; b3 = 0.000095625.
- **House price**: ECM on CPI rents and the real variable mortgage rate; it does not enter the active investment equation.

## AUS-M (`ausm/AUS-M Doc - Equation Listing EV.txt`)
- **Equation** C4C, lines 1534-1559 [stated]: I/K(-1) on three own lags; five lags of (q - 1), q = after-tax rents x (1 - vacancy)
  over the dwelling-investment deflator, over a mix of 10-year and 90-day rates less expected inflation + depreciation; a
  four-quarter change in affordability (wages x employment rate over house price x mortgage rate); real established-house-price
  growth less a real-rate term; demographics and GST dummies. Coefficient values and IRFs: not found.

## RBA
- **`dsge-aus.pdf`** (Gibbs, Hambur and Nodari, RDP 2018-04, the basis of DINGO): housing stock in utility, an investment adjustment
  cost; no house-price variable. Fig 10, p35 (29): "housing investment ... declines by around 2.5 per cent" for +100 bp (p34)
  [stated]; trough at Q5-6 by eye [inferred].
- **`rba-dsge.pdf`** (Rees, Smith and Hall, RDP 2015-07): no dwelling investment; exports RISE on impact (Fig 2, p33) [stated].
- **`RBA_mon_transmission.pdf`** (Bulletin, April 2025): no semi-elasticity of dwelling investment stated; contributions to GDP only.
- The chart the principal sent (panels Consumption, Dwelling Investment, GDP Level, Imports, Investment, Total Exports) is not in the
  folder. It cannot be Rees-Smith-Hall as published (no dwelling panel, exports rising); it is consistent with DINGO [inferred].

## Summary

| model | target rate / user-cost term | house-price / q term | EC speed | IRF trough per +100 bp |
|---|---|---|---|---|
| FR-BDF 2019 | log(real household lending rate + depreciation): -0.071 | new -2.2, existing +0.55 | 0.056 | about -0.64, Q12 (eye) |
| FR-BDF 2026 | level, centred: -11.6 | -1.43, +0.38; house price rate-driven | 0.12 | about -0.80 VAR / -0.6 MCE / -1.15 Hybrid (eye) |
| ECB-BASE | log user cost: -0.16 | house price / investment deflator: +1.06 | 0.096 | not found |
| ECB-MC | same form; values not printed | same | 0.006-0.211 | not found |
| EMMA | q: 0.07 x (return - real 10y cost) | rents / construction cost | lag 0.9 | not found |
| AUS-M | q on a real 10y/90d mix; affordability | q, real house-price growth | not printed | not found |
| DSGE Reno / DINGO | Euler; adjustment cost | none | n/a | about -2.5, Q5-6 |

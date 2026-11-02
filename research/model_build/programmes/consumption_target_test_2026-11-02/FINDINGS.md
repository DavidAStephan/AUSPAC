<!-- model-sha1: 43d1771b820a893a75dda24622978c90bdb5a6d0 | repo-head: 8f5b11b | flags:  | written: 2026-11-03 -->
# Consumption target on real income: test row CT (clones only, nothing landed)

The principal, 2026-11-02: "test the consumption target. it should, like ecb/frb have real incomes/real wealth in the target". All runs are clones on the row FW clone (register §1.-1117), so the base column here is FW, not the record, for the R0 arms. The class-table record column is the live record.

## The target today, and what the two reference models do
- AUSPAC: `AU_HH_TARGET = AU_PV_YH + AU_HH_OCOR_L + rate, inflation and tax legs + au_c_w*AU_WEALTH_GAP(-1)`. OCOR is potential output plus the two trading-gain terms. `AU_PV_YH` reads `AU_YH_RATIO`, whose law is a proxy on gaps. Actual after-tax income `AU_YH_DIS_REP` has sd 6.9 % against the proxy's 0.47 %, correlation 0.11. That is a history proxy under R272 and stays in the record.
- FR-BDF: `c* = a0 + PV(yH - ybar) + ybar + a1(r gap)`, actual real disposable income, beta about 0.95, no wealth.
- ECB-BASE: permanent labour, transfer and property income plus real financial and housing wealth, with a rule-of-thumb share of about 0.36 on the change in labour and transfer income.

## Variants
| | build | PV of income |
|---|---|---|
| A | `AU_YH_RATIO` = actual income in gap form, gap loadings kept, trading gain on | legs re-derived at rho 0.9636 |
| B | A, trading-gain coefficient off (parameter switch) | as A |
| C | B, real wealth leg (consumer price relative to VA price, homogeneous) | as A |
| D | actual income, income only in the PV (FR-BDF form), trading gain on | yh leg 0.5696, others 0 |
| E | D with the trading-gain coefficient off at the build, re-based: real income carries the terms of trade, no separate trading-gain terms | as D |

Actual-income AR 0.9636 (t 39, ex 2020-21); the output-gap loading has t 0.08, the unemployment loading t -1.78, so neither is significant and D, E drop them. D's no-shock path matches FW within -0.82 % consumption at Q20 and returns; screened cells are calibrated on their own model (Check RC PASS, D and E).

## R0, peak within 40 q, % or pp (`tools/ct_read.py`, `evidence/ct_read_E.txt`)
| arm, leg | FW base | A | D | E | papers |
|---|---|---|---|---|---|
| Fuel 8q, consumption | -0.045 | -0.086 | -0.086 | -0.056 | -0.23 / -0.20 |
| Fuel 8q, GDP | +0.014 | -0.016 | -0.017 | -0.008 | -0.20 / -0.18 |
| Fuel 8q, unemployment | +0.005 | +0.010 | +0.010 | +0.007 | +0.105 / +0.077 |
| Fuel sustained, consumption | -0.064 | -0.129 | -0.126 | -0.080 | |
| 100bp, consumption | -0.263 | -0.434 | -0.303 | -0.302 | -0.15 / -0.17, ECB -0.28 |
| 100bp, consumption Q40 | -0.179 | -0.291 | -0.253 | -0.254 | |
| 100bp, GDP | -0.267 | -0.309 | -0.251 | -0.252 | -0.14 / -0.21, ECB -0.53 |
| Fiscal, consumption | +0.296 | +0.390 | +0.346 | +0.345 | +0.34 / -0.15 |
| World demand, consumption | +0.031 | +0.076 | +0.074 | +0.074 | +0.09 / +0.13 |
| FX, unpinned, consumption | -0.571 | -0.885 | -0.846 | -0.838 | |
| Cost push, consumption | -0.081 | -0.088 | -0.089 | -0.092 | -0.25 |
| Productivity, consumption Q40 | +0.759 | +0.703 | +0.702 | +0.705 | +0.72 |

Real wealth (C against B) moves the fuel arm by -0.02 and was tested only on the A loadings. Income is the larger leg.

## Three regimes, class table
| cell | | record | D | E |
|---|---|---|---|---|
| eps_i consumption, band -0.30..-0.12 | R0 / MCE / HY | -0.264 / -0.301 / -0.270 | -0.303 / -0.395 / -0.323 | -0.302 / -0.392 / -0.322 |
| eps_tot_perm consumption, band 0.24 up, D2' edge 0.72 | R0 / MCE / HY | +0.490 / +0.616 / +0.487 | +0.865 / +1.666 / +0.828 | +0.136 / +0.729 / +0.122 |
| eps_tot_perm GDP | R0 / MCE / HY | +0.578 / +0.566 / +0.551 | +0.720 / +0.819 / +0.676 | +0.488 / +0.588 / +0.462 |
| eps_tot_perm dwellings | R0 / MCE / HY | -0.042 / -0.090 / -0.041 | -0.037 / +0.112 / -0.037 | -0.061 / -0.091 / -0.059 |
| INSIDE of 40 | R0 / MCE / HY | pins 21 / 20 / 20 | 20 / 22 / 20 | 19 / 21 / 19 |
| D2' | | | NOT MET, 3 cells | NOT MET, 1 cell (MCE consumption, 3.04x) |
| D3 | | | KILL, MCE dwellings +0.112 | PASS |
| W3e, AU_HH_COR rho1 / rho2, bar 0.99288 | | 0.98939 / 0.98861 | 0.99870 / 0.99332, FAIL; AU_IH FAIL | 0.99876 / 0.99313, FAIL; the plant 9.17e-03 does not fire, report VOID |

R383's kill arm is reproduced by D and cured by E, so the permanent terms-of-trade kill is the trading gain counted twice [stated by the D/E contrast]. In E, R0 and HY consumption fall below the band's lower edge and R0 unemployment on eps_tot_perm changes sign (-0.029 to +0.042, by hand-run diff).

W3e fails with the trading gain on or off, so it belongs to income in the target. Its host envelope is E(M, L1, L2) = 6.2, 5.8, 4.1e-06 in E against 8.6, 5.0, 2.8e-06 in the record: a tail about 1.4 times the record's at Q200 and a smaller value at Q100. rho2 misses the bar by 0.00025. The reading that the Q100 value is depressed by an offsetting leg is [inferred]; no strip was run. The R0 monetary tail is carried by `AU_TR_H_REAL_GAP` (Q40 -0.48 against -0.33) and `AU_PROP_H_REAL_GAP` (-0.21 against -0.16), and those are the candidates for W3e too [inferred].

## Reading
1. The real-income target works on the mechanism and gets a small part of the distance. Fuel consumption: -0.045 to -0.056 in the only form that clears D3, -0.086 with the double count, against about -0.20. GDP and unemployment stay at a tenth of FR-BDF's or less. The rest of that gap is not in the target's form [inferred]: the 8-quarter shock reaches the host at 0.12 a quarter, while ECB-BASE's rule-of-thumb channel is immediate, and AUSPAC's own is the lagged wage-bill leg. Not tested.
2. It costs: monetary consumption reaches the band's far edge in R0 and passes it in MCE (-0.39) and HY (-0.32), and the slow tail lengthens.
3. No form tested passes the walls. D fails D3 and W3e; E fails W3e.

## What was not measured
- The PF reports other than `pf_gates` (phase 0, phase 2, monetary exhibits, e2/e3, BGP) in the D and E scoreboards are the FW clone's, unre-run. D0 is NOT MEASURED; the R0 LR mini reads 188 PASS 0 FAIL for D and E.
- `evidence/cloneE/` keeps the void first run: its S3 stopped on `sdn_share_path`, so its `D5: PASS` read the FW clone's PF report stamped 20:32. It is not a result.
- E's share path bar was loosened to 1e-10 in the clone (noise floor about 7e-11 against 1e-11). A landing would need that resolved, not copied.
- The chain's S4 panel printed 0 sign, 0 band, 0 move for E; the same diff run by hand on the same files prints 9, 2, 44. The hand run agrees with the class table. The chain's line is unexplained, and no number here reads it.
- Variant C's wealth leg was not run on D or E, and rule-of-thumb channels were not touched.

## Outcome (2026-11-03)
Variant E landed by ruling R404 with W3e open, battery CTL1, record c755990683c6 (register §1.-1119, §1.-1120). The D0 row above is now measured: PASS. The share path bar 1e-10 was copied into the live tree; see §1.-1120.

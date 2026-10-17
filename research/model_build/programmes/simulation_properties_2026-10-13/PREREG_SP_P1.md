<!-- model-sha1: f81e1a31c3aa34e62c641a381ecfdb2c52ff2236 | repo-head: 9d6e35b | flags:  | written: 2026-10-17 -->
# PREREG SP.P1 — is there an Australian unit-labour-cost price frontier? (principal: "Start on P0 and P1", 2026-10-17)

Written 2026-10-17 before the run. Scoping: `SCOPING_SP_P_price_equation.md` §3 P1. Tool `tools/sp_p1_ulc.py` (MATLAB-free; reads
`auspac/data/dbase_updated.mat` and `data/au_domestic_deflators_q.csv`), output `evidence/sp_p/sp_p1_ulc.txt`, token `SP_P1 ULC: DONE`.
No model change.

**Data finding before the run.** The model's core price AU_PQ_NM is, on history, the DOMESTIC FINAL DEMAND implicit price deflator
(`auspac/data/build_dbase.m:225`, `dfd_ipd`), not a GVA deflator: the ABS quarterly accounts publish industry GVA in chain volumes only (current-price
industry GVA is annual, 5204), so no quarterly non-mining GVA deflator exists in the repo. FR-BDF's target is a VALUE-ADDED price frontier.

**Measures.** Prices (log): P1 AU_PQ_NM (= DFD IPD), P2 GDP IPD, P3 GNE IPD. Unit labour cost (log): U1 FR-BDF's / DB3.2's concept, compensation per
efficiency unit = ln AU_W − AU_PROD_LAB (trend productivity); U2 actual economy-wide ULC = ln AU_COE − ln AU_YER; U3 actual non-mining ULC =
ln(AU_COE − AU_COE_M) − ln AU_Q_NM. Sample 1993Q1–2026Q2 (each pair's common quarters). For each (P, U):
(a) the markup m = P − U: mean drift (pp/q, OLS on a trend), ADF with a constant (lags by AIC); mean-shift tests at 2000Q3 (GST), over 2004Q1–2012Q4
(the mining boom) and at 2020Q1; (b) Engle–Granger: OLS of P on U and a constant, ADF on the residual against MacKinnon's 5 % critical value for two
variables (−3.34); (c) DOLS (±2 leads and lags of ΔU, Newey–West s.e.): the elasticity, t vs 1; (d) (b)–(c) again with a linear trend (FR-BDF's
frontier carries a slow capital term).

**Reading rule (fixed now).** "A stable AU ULC price frontier exists" iff for P1 (the model's price) with U1 (the FR-BDF concept) the markup is
stationary (ADF rejects at 5 %) OR the pair cointegrates (EG rejects at 5 %) with a DOLS elasticity not rejected against 1 (|t| < 1.96), and no mean
shift is significant at 5 %. Otherwise the frontier P2 would build on is not found on AU data, and that is reported to the principal as P1's answer
(with the other pairs beside it). The result goes to the principal with P0; nothing is built.

## Addendum A (2026-10-17, after the run) — the frontier is NOT found
`evidence/sp_p/sp_p1_ulc.txt` (numpy raised spurious BLAS divide/overflow warnings on macOS Accelerate; every statistic is finite). **The rule's pair
(P1 the model's price, U1 FR-BDF's concept):** the markup drifts −0.10 pp/q (t −11.7), ADF −0.75 (a unit root not rejected), EG −2.70 (not
cointegrated), DOLS elasticity 0.80 (t vs 1 −9.6), and a −8.1 pp step at 2020Q1 (NW t −7.2) → **no stable AU ULC price frontier for the model's
price.** Beside it: the GDP IPD with U1 gives a DOLS elasticity 0.99 (t vs 1 −0.49) but no cointegration (−2.63) and significant level shifts at the
GST (+7.4 pp) and over the mining boom (+5.5 pp); with actual economy ULC (U2) EG −3.34 sits exactly at the critical value; of nine pairs one
cointegrates (GNE IPD with non-mining ULC, elasticity 0.84, t vs 1 −10). [inferred] The model's price is the DFD deflator, which carries import
prices; its 0.1 pp/q fall against domestic ULC is the relative decline of import prices — a VA price frontier needs a VA deflator, which the
quarterly accounts do not publish by industry.

## Addendum B (2026-10-17, BEFORE the re-run) — the test on a value-added price
The principal had the quarterly industry deflators built (SP.P1d, `data/au_industry_deflators_q.csv`). The rule above is re-applied with
P4 = the MARKET-sector GVA deflator (non-mining, non-farm, market; the model's sector concept) against U1 (ln W − PROD_LAB) and a matched
U4 = ln AU_COE_MKT − ln(market chain-volume GVA); P5 = total GVA deflator beside it. Same tests, same critical values; quarters 1993Q3–2026Q2.

## Addendum C (2026-10-17, after the re-run) — a value-added price comes closer, but the rule is still not met
**P4 (market GVA deflator) vs U4 (matched actual market ULC):** markup drift −0.022 pp/q (t −5.2; the DFD's was −0.10), ADF −2.89 at the 5 % critical
value (borderline), EG −2.96 (not cointegrated), DOLS elasticity 0.968 (t vs 1 −2.34), mean shifts over the mining boom +1.38 pp (t 2.71) and at
2020Q1 −2.62 pp (t −2.88) significant → **not a stable frontier under the rule, but close: the price that matters is a VALUE-ADDED price, and on it the
markup over actual ULC is nearly constant.** P4 vs U1 (FR-BDF's trend-productivity ULC): drift −0.08 pp/q, ADF −0.48, elasticity 0.85 — not found.
P5 (total GVA) vs U1: elasticity 0.99 but no cointegration and GST / mining-boom shifts (+6.8 / +5.6 pp). [inferred] The DFD deflator's 0.1 pp/q fall
against ULC was mostly the import-price content; the market GVA deflator removes most of it. What separates U4 from U1 is actual vs TREND
productivity: the market markup is stable over ACTUAL unit labour cost, not over FR-BDF's trend-efficiency concept.

<!-- model-sha1: f81e1a31c3aa34e62c641a381ecfdb2c52ff2236 (the committed record, HEAD 2c2dcd11) | written: 2026-10-18 | live tree mid-landing (SP.P3 + SP.P6) at writing -->
# AUSPAC vs FR-BDF 2026 vs ECB-BASE — functional forms, block by block

Principal's request (2026-10-18): "research all the remaining parts of the model and build a comparison to the functional form of AUSPAC vs FR-BDF vs
ECB-Base". Read-only; nothing built or run.

**Sources.**
- **AUSPAC:** the committed record `HEAD:auspac/model/consumption_joint.mod`, cited `L<n>`; provenance from the committed `auspac/blocks/*_block_report.txt`.
- **FR-BDF 2026:** `references/FR-BDF-update.pdf` (Banque de France WP 1044).
- **ECB-BASE:** `references/ecb-base.pdf` (ECB WP 2315).
- Page numbers are the printed ones.

**Method.** Four read-only agents read the equations and the PDFs (labour and supply; trade and external; monetary and finance; fiscal and remaining).
Their AUSPAC line references were spot-checked against the record by the session: L2242, L2389, L2509, L2533, L2602, L2731, L2743, L2752, L2785, L3013.
The four blocks compared during the SP programme (consumption, business investment, dwellings, the core price) are summarised from their register
entries.

**Pending at writing.** Row SP.P3 + SP.P6 (R274), in the live chain. It changes the core-price history to the market GVA deflator and the
exchange-rate history to the real TWI, with `au_s_pi` 1 → 0. The tables describe the record; the pending changes are noted where they apply.

**Tags.** Claims are marked [inferred] where the agents or the session inferred them, and "not stated" where a paper prints nothing.

---

## 0. One-page summary

| Block | AUSPAC (record) | FR-BDF 2026 | ECB-BASE | Closest to | Main gap |
|---|---|---|---|---|---|
| Consumption | PAC; permanent-income target + rate/inflation/tax gaps + wealth level + ToT gains; EC 0.12 calibrated | PAC on PV disposable income; interest-rate gap (eq. 33); no wealth | PAC on permanent income and wealth; rule-of-thumb share | ECB-BASE (wealth level, SP.G) | rule-of-thumb channel not identified on AU data (SP.H) |
| Business investment | PAC; composite target trend + belief (SP.K4b); final-demand accelerator 0.78; EC 0.07 calibrated | PAC; WACC user cost; final-demand accelerator | PAC; output + unit-elastic user cost; composite liability-weighted rate | FR-BDF (accelerator) + ECB-BASE (PAC consistency) | long-rate channel now weak (−0.04 % GDP per 100 bp term premium; §1.-889) |
| Dwelling investment | PAC; composite target trend + belief (SP.L2); EC 0.05 / L1 0.20 estimated | PAC; income PV, relative prices, user cost | PAC; output, user cost (−0.16), house price (+1.06) | ECB-BASE (PAC consistency) | the housing user cost is now read by nothing |
| Core VA price | PAC to the price level on the inflation-target path; ported speeds | PAC to a ULC price frontier; trend-inflation term | hybrid NKPC around an attractor | neither | data reject the ported speeds; R196 (anchor is the design) |
| Employment | PAC on market hours; target = labour-supply trend + FOC gap belief; EC 0.50 ported | PAC on heads; FOC level target; EC 0.07 | PAC on employees; FOC (Cobb-Douglas); EC 0.038 | FR-BDF 2019 (FR-BDF 2026 dropped the demographic anchor) | EC 7–13× the references; own fit 0.09 |
| Wages | backward Phillips + real-wage ECM; π̄ anchor; no price indexation; direct lagged u-gap | hybrid NK; PV(û); indexation 0.25 | NK; E(π^w + π^C) 0.81; indexation 0.14; wage-gap ECM | ECB-BASE (level ECM) | no CPI indexation, no forward term |
| Unemployment / NAIRU | identity + participation loop; NAIRU = trailing mean of u | Kalman NAIRU from a Phillips curve | identity; WAPRO state NAIRU | ECB-BASE (identity) | NAIRU not Phillips-consistent |
| Potential output | normalised CES σ 0.5366, α 0.35, whole economy, K incl. dwellings | CES σ 0.50, market branches only, estimated efficiency trend | Cobb-Douglas α 0.372 | FR-BDF (form) | dwelling capital in productive K |
| Exports | ECM; WDR + supply + competitiveness target; no short-run world-demand leg; EC 0.375 | ECM; EC 0.14; Δwd 0.97 | ECM; EC 0.072; Δwdex 0.89 | ECB-BASE (competitiveness) | missing Δ world-demand leg; EC 3–5× |
| Imports | ECM on an import-adjusted demand index (FR-BDF construction); unit elasticity | same IAD; unit short run | free short-run demand 1.69 | FR-BDF | fine |
| Trade prices | VA / commodity blend targets; impact pass-through 0.55; EC ~half the references' | competitor + cost blends; EC 0.07 | competitor + cost blends; EC 0.05–0.09 | neither | no competitor price in the export-price target |
| Exchange rate | gap law: lag 0.775, UIP PV 0.0185, ToT 3, inflation differential 1 (→ 0 pending), NFA; commodity / FEER trend | real UIP in levels, PVs of real rates, ρ 0.95–0.96 | Baxter on 10y real rates | FR-BDF (spirit) | nominal PV on a real gap |
| Policy rule | gap rule ρ 0.95, π 0.038 (LR 0.80), u-gap −0.027; IBAR AR 0.985 | E-SAT rule λ 0.90, α 1.04, β 0.13 | ρ 0.8, π 1.9, Δy 0.5 | FR-BDF (form) | LR π response below one (ruled use limit R206) |
| Inflation anchor | ECB-BASE eq. (71) form, λ 0.93 ω 0.3 (feedback 0.021/q) | exogenous AR π̄ (0.947) | (71): ρ 0.25 ω 0.4 (0.10/q) | ECB-BASE (form) | slower adaptation |
| Term structure | EH PV (κ 0.97) + AR term premium, no output-gap leg | PV with partial adjustment 0.91, t\|t info | EH average + TP (−0.11 on expected gap) | ECB-BASE (form) | TP output-gap leg dead |
| User costs / rates | business: 0.70·10y + derived legs; mortgage = cash rate + constant spread; spreads unwired (R-B3) | WACC from three spread-bearing rates; mortgage ECM on 10y | liability-weighted composite; mortgage = mix of short/long + cyclical spread | neither | single-rate cost of capital |
| House prices / wealth | ECM to a cost/stamp equilibrium with no income-to-stock term; wealth a smoothed index | PAC-like on PV(income)/K_H and user cost; mortgage stock-flow | PAC on income/stock and user cost; stock-flow wealth | neither | no fundamentals in the house-price target |
| Government | real ECM to potential-tracking target (EC 0.05) | not printed (2019 paper) | two-stage ECM to nominal share of potential | ECB-BASE (structure) | |
| Taxes / debt rule | tax-rate gaps AR + output gap; FR-BDF (88) debt rule + level and cyclical terms, always on | (88), off in forecasts | τ·base identities; no debt rule | FR-BDF (rule) | rule always on; no base × rate identity |
| Mining investment | PAC on a commodity-rent target | no analogue | no analogue | — | AUSPAC-specific |
| Inventories | behavioural stock ratio + mining buffer | not stated | residual | — | AUSPAC richer |
| Demand deflators | VA / import weighted targets + ECM; EC 0.03–0.07 | same form; EC 0.07–0.28 | same form, dynamic homogeneity | FR-BDF (weights) | slower speeds |
| Nominal layer | sector VA at law prices; YEN scaled; SD residual | not stated | income side, GOS residual | ECB-BASE | law-price histories (audit §1.-888) |

---

## 1. Blocks compared during the SP programme (summary; details in the register)

**Consumption** (SP.D–SP.J; §1.-813 … §1.-853)
- **Specification:** a PAC host on a permanent-income target with rate, inflation and income-tax gaps. Wealth enters as a level, in the ECB-BASE form (SP.G). The terms-of-trade gains are in the target's history (SP.J).
- **Speed:** EC 0.12, calibrated inside its Australian interval (SP.D4).
- **Rule-of-thumb channel:** ECB-BASE's channel is not identified on Australian data (SP.H). FR-BDF's short-run lending-rate leg is unsupported (SP.I).
- **Closest to:** ECB-BASE, in its target structure.

**Business investment** (SP.K; §1.-852 … §1.-875)
- **Accelerator:** FR-BDF 2026's final-demand accelerator, 0.78 (SP.K4). The capital-gap pull is off.
- **Speed:** EC 0.07, calibrated (SP.K6b).
- **Target:** the composite trend + belief that the PAC expectation forecasts, the ECB-BASE PAC structure (SP.K4b).
- **Cost of capital:** Australian corporate spreads do not help (SP.K3).
- **Consequence measured at the phase close (§1.-889):** the long-rate channel weakened from −0.30 to −0.04 % GDP per 100 bp term premium. That is below both references, and disclosed.

**Dwelling investment** (SP.L; §1.-876 … §1.-884)
- **Speeds:** EC 0.05 and L1 0.20, estimated PAC-consistently; FR-BDF uses 0.11 / 0.19 and ECB-BASE 0.096.
- **Accelerator:** 0.218, calibrated. Its OLS estimate is mostly simultaneity.
- **Target:** the composite trend + belief (ECB-BASE PAC structure).
- **Housing legs:** the four legs are out. As a result, the housing user cost `AU_UC_H_GAP` has no reader.

**Core value-added price** (SP.P; §1.-885 … §1.-904)
- **The three designs:**
  - AUSPAC: PAC to the price level on the inflation-target path.
  - FR-BDF 2026: PAC to a ULC price frontier, with an explicit trend-inflation term.
  - ECB-BASE: hybrid NKPC around an attractor.
- **History:** AUSPAC's price history was the DFD deflator. SP.P3 (pending) makes it the market GVA deflator built from ABS 5204 / 5206.
- **Data verdicts:** on that price the data identify EC 0.08 and reject the ported 0.2577. The estimated speed is not landed: it failed D0/D3 (R270/R271). No stable ULC frontier exists on the data.

---

## 2. Labour market and supply

### 2.1 Employment / hours

| | AUSPAC | FR-BDF 2026 | ECB-BASE |
|---|---|---|---|
| Host | market total hours `AU_L_MKT` (L2533) | salaried heads (eq. 30, p.39) | employees (eq. 42, p.31) |
| Form | PAC: 0.5034 EC, lags 0.798 / −0.0048 / 0.0201, trend and gap expectations, GN term, −0.0396·YHAT_NM_DEM, 0.2314·ΔY_GAP | PAC, 4 lags; β0 0.07; β1–β3 0.44 / 0.12 / 0.12; β4 0.13 Δq̂; ω 0.34 (Tab 3.4.9) | PAC: a0 0.038, a1 0.874 (Tab D.12) |
| Target | `L_O + L_HAT`. L_O is the lagged labour-supply trend of market hours. L_HAT is AR 0.743 + 0.257·Y_GAP − 0.1379·RW_L + population growth (long run: output gap 1, real wage −σ) | FOC level `n* = b0 + q − ē − h − σ(w̃ − p_Q − ē − h)`, σ 0.4951 (eq. 29) | FOC: `n* = mc + log(1−α) + y − w` (wage elasticity 1) |
| Provenance | EC ported. AUSPAC's own fit gives 0.091 (s.e. 0.073), which rejects 0.5034 at t −5.69; R195 holds | estimated 1997–2021 | estimated |

- **The target anchor is the design FR-BDF 2026 abandoned.** FR-BDF 2026 dropped demographic anchoring because it "rendered employers virtually neutral to the current economic conjuncture" (p.39); AUSPAC still anchors on the labour-supply trend.
- **The EC speed is 7–13× the references';** AUSPAC's own estimate lies within the references' range.
- **The AR(0.743) smoothing sits inside AUSPAC's target.** FR-BDF uses such smoothing only in its expectation auxiliary (31).

### 2.2 Wages

| | AUSPAC (L2731) | FR-BDF 2026 (eq. 24, p.33) | ECB-BASE (eq. 45, p.34) |
|---|---|---|---|
| Form | backward wage Phillips + real-wage ECM | hybrid-indexation NK, no level ECM | NK reduced form + wage-gap ECM |
| Anchor | 0.825·π̄ + 0.825·Δprod (dynamic homogeneity) | `[Δē + π̄]`, coefficient 1 | (1−β)(1−δ)(π̄ + Δȳ) |
| Persistence | λ 0.175 (estimated, t 2.01) | 0.17 | 0.391 |
| Price indexation | **none** (gamma_w = 0) | 0.25 on (π_C,−1 − π̄) | 0.141 on π^C |
| Slack | direct lagged u-gap, effective 0.058 (R74 form) | −0.31·PV(û) (E-SAT) | 0.092·û |
| Level ECM | −0.055 on the labour-share gap (closed item) | none | wage gap vs FOC: 0.50 (Tab D.14) or 0.103 (Tab D.16) — the paper is inconsistent |
| Forward term | none in any regime | PV(û) | 0.811·E(π^w + π^C)₊₁ |

### 2.3 Unemployment, participation, NAIRU

| | AUSPAC | FR-BDF 2026 | ECB-BASE |
|---|---|---|---|
| Unemployment | identity L3022 (heads vs trend, participation) | Okun auxiliaries only (eqs. 19, 25) | identity (eq. 43) |
| Participation | AR 0.85 − 0.15·u-gap (L3106) | HP trend | ECM 0.5, −β_u·Δu |
| NAIRU | 40-quarter trailing mean of u + AR gap (exogenous) | Kalman, Phillips-based | exogenous in BASE; WAPRO state |

### 2.4 Potential output

| | AUSPAC (L3013) | FR-BDF 2026 (eq. 1, p.14) | ECB-BASE (eqs. 40–41, p.30) |
|---|---|---|---|
| Form | normalised CES, σ 0.5366, α 0.35, whole economy | CES, σ 0.50, α 0.21, market branches only | Cobb-Douglas, α 0.372 |
| Efficiency trend | exogenous | estimated with breaks (eq. 7) | exogenous |
| Capital | K = business + **dwelling** capital | excludes real estate | aggregate |

---

## 3. Trade and external sector

### 3.1 Exports

| | AUSPAC | FR-BDF 2026 (104–105, pp.80–81) | ECB-BASE (28–29, pp.25–26) |
|---|---|---|---|
| Non-resource target | `const + WDR + (ELS − QM_TREND) + 0.811·RER_PQ_GAP` (L2746) | `wd + β1(pX − pCX) + β2ω`, β1 −1.10 | `wdex + α1(xxd − cxdex)`, α1 −0.54 |
| Short run | `g_x + 0.375·gap + 0.098·lag + US gap + 0.1·S_GAP + farm` (L2743), ported | 0.97·Δwd + 0.03·Δq̄ − 0.14·gap | −0.072·gap + 0.89·Δwdex + 0.20·Δeenx |
| Resource exports | supply-determined target (mining output net of domestic use, L2758); speeds estimated | — | — |

- **Exports:** there is no short-run Δ world-demand leg, and the EC (0.375, ported; native 0.048) is 2.7–5× the references'. The level of `S_GAP` enters a growth equation; ECB-BASE uses its change.

### 3.2 Imports

| | AUSPAC (L2785) | FR-BDF 2026 (106–111, pp.82–85) | ECB-BASE (26–27, pp.24–25) |
|---|---|---|---|
| Demand | import-adjusted demand index (FR-BDF construction), unit long and short run | the same IAD, short run constrained to 1 | weighted absorption, long run 1, short run 1.69 free |
| Relative price | −0.818 non-energy, plus a cyclical 0.858·YHAT_NM_DEM | 1.05 (s.e. 1.16) | −1.17 |
| EC | 0.048 (ported; native 0.022 rejects it) | 0.12 | 0.084 |

### 3.3 Trade prices

| | AUSPAC (all ported) | FR-BDF 2026 | ECB-BASE |
|---|---|---|---|
| Export deflator | target 0.32·p_QNM + 0.68·commodity (A$); EC 0.035 | (112–113): VA, import cost, competitor 0.31; EC 0.07 | (30): competitor + 0.73·(costs − competitor); EC 0.085 |
| Non-energy import deflator | target p_QNM + 0.56·(competitor A$); impact 0.55; EC 0.026 | 0.60·p_Q + 0.40·p_CM; impact 0.25; EC 0.07 | impact 0.17; EC 0.053 |
| Energy import deflator | round values (0.8 / 0.1 / 0.05) | estimated EC 0.39 | via import prices |

### 3.4 Exchange rate

| | AUSPAC (L2389, L2419) | FR-BDF 2026 (eq. 94, p.77) | ECB-BASE (eq. 38, p.29) |
|---|---|---|---|
| Law | `0.775·S(−1) − 0.0185·100·PV_UIP − 3·ToT gap + 1·(π gap − π US gap) − NFA`. The pending row sets the inflation term to 0 and moves the history to the real TWI | real exchange rate in levels = PV of the real-rate differential; ρ 0.95–0.96 | Baxter: real rate on 10y real rate differential −0.042 |
| Trend | commodity trend + FEER | constant | AR constant |
| Expectations | belief PV (R0); MCE PV (MCE) | E-SAT PVs | static; gap UIP mixes rational and trend |

- **Exchange rate:** after the pending row the gap is real, but the UIP present value is still NOMINAL. FR-BDF subtracts the PV of expected inflation.

### 3.5 Commodities, current account, NFA

- **AUSPAC models more here than either reference:**
  - endogenous commodity prices (L2275–2281);
  - a mining-dividend income outflow;
  - revaluation;
  - an NFA → exchange-rate anchor (calibrated 1.1e-4, R208).
- **FR-BDF:** sectoral net financial wealth, but no rest-of-world NFA equation.
- **ECB-BASE:** NFA (67–70) feeds household interest income, not the exchange rate.

---

## 4. Monetary policy, expectations, finance

| | AUSPAC | FR-BDF 2026 | ECB-BASE |
|---|---|---|---|
| Rule | `I_GAP = 0.9525·lag + 0.0380·π gap − 0.0273·u gap` (L2242). Long run: π 0.80, u −0.57 | E-SAT (10): λ 0.90, α 1.04, β 0.13 on the output gap | (48): Φi 0.8, ΦΠ 1.9, Φy 0.5 on Δŷ |
| Anchor | (L2248) ECB-BASE (71) form; λ 0.93, ω 0.3 (feedback 0.021/q) | exogenous AR (0.947) | (71): ρ 0.25, ω 0.4 (feedback 0.10/q) |
| Regimes | R0 belief VAR / MCE / HY (markets forward) — one-for-one FR-BDF's VBE / MCE / hybrid | same | VAR expectations; MCE "under construction" |
| 10y rate | EH PV (κ 0.97) + AR term premium (0.88, US 0.3, output gap 0) (L2386, L2430) | PV with partial adjustment 0.91; t\|t information (eq. 56) | EH average + TP: ρ 0.59, −0.11 on expected gap, 0.20 US |
| Business user cost | 0.70·10y + 0.23·lag − Fisher on π̄ + relative price + capital gains + CIT (L2395) | WACC (0.51 equity / 0.35 bank / 0.14 BBB) over 5y + spreads on leverage; PV(π) | liability-weighted composite real rate |
| Mortgage rate | cash rate + constant spread, AR 0.79 (L2425) | ECM on the 10y rate | mix of short/long rates + cyclical spread (−0.30 on expected gap) |
| House prices | ECM 0.184 to a user-cost/stamp equilibrium, no income-to-stock term; reads the CASH rate; housing-demand term 0.85 (L2509) | PV(income)/K_H + user cost (−16.95); EC 0.21 | 0.98·(yh − kh) − 0.60·user cost; EC 0.034 |
| Wealth / debt | smoothed index (house prices, debt, financial wealth); debt AR on turnover; DSR | no wealth in consumption; full mortgage/DSR stock-flow | explicit stock-flow housing and financial wealth |

**Caveat on the anchor.** AUSPAC's per-quarter feedback from realised inflation (0.021) is five times weaker than ECB-BASE's (0.10). In steady state
both put about 30 % weight on realised inflation (AUSPAC 0.30, ECB-BASE 0.32). The difference is speed, not weight (session, §1.-885).

---

## 5. Fiscal and remaining pieces

| | AUSPAC | FR-BDF 2026 | ECB-BASE |
|---|---|---|---|
| G | real ECM 0.05 to a potential-tracking target (L2806); own fit rejects 0.05 (t −3.82) | not printed (refers to the 2019 paper); shocks AR 0.9 | two-stage: nominal share of potential, intermediate trend g^T (22–24) |
| IG | ECM 0.05 + lag 0.85 to cumulated potential (L2815) | not stated | ECM (form as G) |
| Tax rates | gaps AR + 0.05·output gap (PAYG, GST, CIT); property/stamp AR | "effective rates × bases", no equations | (19)–(21): REV = τ·base; τ gap AR(2) + output gap; τ trend to a target |
| Debt rule | (L2854) FR-BDF (88) + debt-level term 0.25 + −0.05·Y_GAP, through transfers, always on | (88): ρ 0.1, via social transfers, OFF in forecasts | none (debt level not determined) |
| Mining investment | PAC on a commodity-rent target (L2260); own fit rejects the ported EC (t −29.5) | no analogue | no analogue |
| Inventories | behavioural stock ratio + mining buffer (L3079–3091) | not stated | residual |
| Consumption deflator | ECM to (1−0.216)·VA + 0.216·imports, GST 0.05 (L2719) | (51–52): EC 0.072, VA 0.385 / 0.224 | (46–47) + dynamic homogeneity |
| Investment deflators | ECM 0.07 to VA/import blends (L2584, L2590) | EC 0.131 / 0.276 | (46–47) |
| Government deflator | wage-cost form 0.54·π_W,NMK + 0.46·π̄ (L2641) | not stated | nominal / real (wages + purchases) |
| GST | cyclical gap, 5 % pass-through; not tied to TLS | ex-VAT deflators, full level pass-through | implicit rate on a base |
| Nominal layer | sector VA at law prices; YEN ratio-scaled; SD residual | not stated | (B.71) direct sum; GOS residual |

---

## 6. Alignment candidates across the model (ranked; each needs a prereg, a Tier 0 and, where flagged, a ruling)

| # | Candidate | Block | Evidence | Touches |
|---|---|---|---|---|
| 1 | Wage CPI-indexation leg (FR-BDF 0.25 / ECB-BASE 0.14; AUSPAC none) | wages | both references; AUSPAC gamma_w = 0 | — |
| 2 | Employment target on the FOC level with a re-estimated EC (own fit 0.09 vs ported 0.50; FR-BDF 2026 abandoned demographic anchoring) | employment | own anchor test t −5.69 | **R195** (employment held) — the ruling question must carry its test |
| 3 | Exports: a short-run Δ world-demand leg and a re-estimated EC | exports | both references ~0.9–0.97 on Δwd; EC 3–5× | — |
| 4 | House-price target fundamentals (income / housing stock) and the mortgage rate in place of the cash rate | housing | both references | — |
| 5 | Wire or retire the housing user cost (`AU_UC_H_GAP` read by nothing since SP.L2) | housing | grep | SP.L2 |
| 6 | Real-rate UIP present value (subtract PV of expected inflation), after the pending real-TWI row | exchange rate | FR-BDF (94) | R273 |
| 7 | Export-price target with a competitor price; re-estimate trade-price speeds (EC about half the references'; impact pass-through 0.55 vs 0.17–0.25) | trade prices | both references | — |
| 8 | Term-premium output-gap leg (β1_tp = 0 vs ECB-BASE −0.11) | term structure | ECB-BASE | Check J founding case |
| 9 | Long-rate channel to business investment (−0.04 % GDP per 100 bp TP, below both references) | business investment | phase close §1.-889 | SP.K4b (R257/R258) |
| 10 | Tax revenue as base × rate (ECB-BASE 19–21); tie GST to TLS; consumer prices ex-tax (FR-BDF) | fiscal / prices | references | — |
| 11 | Debt rule: explicit forecast-mode switch (FR-BDF turns (88) off) | fiscal | FR-BDF p.74 | — |
| 12 | Phillips-consistent NAIRU (AU_UBAR is a trailing mean) | supply | both references | an earlier attempt gave a constant (supply report) |
| 13 | Dwelling capital in the CES capital stock | supply | FR-BDF excludes real estate | — |
| 14 | Taylor-principle response (LR 0.80) | policy | references 1.04 / 1.9 | **R206 / R197** (rule a ruled use limit) |
| 15 | Forward term in the wage curve for MCE / HY | wages | references | **R74** (§1.-496) removed the PV deliberately |

**Kept deliberately as Australian features (disclose, do not align):**
- the resource-export split and the mining-investment host on commodity rents;
- the commodity-driven trend exchange rate (FEER) and the NFA → exchange-rate anchor;
- the mining-dividend income outflow;
- inventories as a behavioural stock.

**Reference-paper caveats:**
- **ECB-BASE's wage-gap ECM** is printed as both 0.50 (Tab D.14) and 0.103 (Tab D.16).
- **FR-BDF 2026's consumption-deflator weight:** β0 = 0.78010 is printed against the import price. It reads as the VA weight [inferred].
- **FR-BDF's 2019 paper:** WP 1044 prints no government, tax or inventory equations; they are in the 2019 paper (`references/wp736.pdf`), which this comparison did not read.

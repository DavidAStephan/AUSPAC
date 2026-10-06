<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | written: 2026-08-08 -->
<!-- Reference extraction (not AUSPAC findings): ECB-BASE WP2315 / ECB-MC WP3119 / ECB-(RE)BASE WP2965 labour & wage blocks, including the ECB-MC operational code appendix (pp.73-79) whose specifications differ from the published equations. Supports labour_wages.md. Page cites = printed WP page (+1 for PDF viewer). -->

# ECB-BASE / ECB-MC / ECB-(RE)BASE — Labour Market and Wage Block (extraction)

The single most valuable find is the **ECB-MC model-code appendix (pp. 73–79)**, which prints the literal operational equations for the LABOUR and WAGE blocks. Several differ materially from the stylised equations in the ECB-BASE text — flagged below.

## 0. Architecture
- ECB-BASE §3.2.2 (pp. 30–32) labour, §3.2.3 (pp. 32–36) prices/wages; App. B.4 WAPRO (pp. 79–85); Tables D.12 (employees), D.14 (wage inflation), D.16 (WAPRO) pp. 100–101. ECB-MC mirrors at §A.2.1–A.2.3 + code appendix.
- **No private/public labour split** (ECB-BASE fn. 24, p. 30 — "helps reduce the complexity to compute the steady state"). Public compensation per head tied to aggregate: Δ(cen^G)=Δ(cen), eq. B.55.

## 1. Wage equation
- **Wage Phillips curve, not WS/bargaining** (p. 34); estimated inside WAPRO (Bayesian Kalman, two-country NK system). Parent: Galí (2011)/GSW (2012) + Cogley–Sbordone trend indexation.
- Eq. (45)/(B.62): nominal wage inflation = normalised combination of {(1−β^w_π)(1−δ^w_π)(π̄+Δȳ) trend anchor; β^w_π·E(forward nominal wage infl); lagged term; −β^{π^w}_û·û} + ξ_w·ŵ + e. **Inconsistency flag**: main-text eq. (45) puts δ^w_π on the lag; App. B.62 and ECB-MC eq. (47) use a separate γ^w_π — Table D.14 estimates both as distinct parameters, so B.62 is the correct form (typo in (45), never resolved in the paper).
- Posteriors (Table D.14/D.16, EA 1995Q1–2016Q4): β^w_π=0.8112, γ^w_π=0.3913, δ^w_π=0.1409, **β^{π^w}_û=0.0921** (s.d. 0.0453 — flat), ξ_w=0.1030. **Inconsistency flag**: D.14 reports ξ_w=0.5000 while D.16 reports 0.1030 for the same parameter; unreconciled.
- Productivity: trend anchor (π̄+Δȳ) with Δȳ = trend output growth; plus the wage gap ŵ vs the FOC target. Operational wage target (ECB-MC code p. 78): `log(C_CER_TAR) = a·TTREND + const + log(T_YER) − log(T_LNN) + log(YED) − log(HH_COD)` — trend labour productivity × (GDP deflator / consumption deflator).
- Slack: **level** of û (lagged one quarter in code), no PV term. û driven by a flexible Okun law in WAPRO (B.65).
- Real-wage EC: the ξ_w·ŵ term ("deviation of the labour share of income from its trend", ECB-MC p. 47); the ECB-BASE wage gap is fed to WAPRO as an observable — "a key series to ensure convergence" (p. 85).
- Operational coded form (ECB-MC Germany, code p. 78): written in the **level of the real-wage gap**; slack enters as û_{t−1} with semi-elasticity ≈ −0.09; EA WAPRO posteriors carried into the country model. Identities: `log(WAN)=log(C_WAN)+log(LEN)`; `C_WAR = C_CER − C_GO_BU_SCN/HH_COD` (net of employers' SSC); `log(C_CEN)=log(C_CER)+log(HH_COD)`.

## 2. Employment
- PAC around a marginal-product target (eq. 42, p. 31): `Δn = a0(n*−n)_{−1} + a1Δn_{−1} + E_{t−1}ΣdjΔn*_{t+j}`; published target `n* = mc + log(1−α) + y − w`. Estimated: **a0=0.038** (EC speed; half-life ≈ 4.5y), a1=0.874, α=0.372 calibrated; target "Calibration", not estimated (Table D.12).
- **Operational divergence (undocumented)**: ECB-MC code pp. 73–74 — target is `log(OLNN) = (−0.015)·G_C_CER + log(T_LNN)`: **trend employment minus a tiny real-wage-gap semi-elasticity**, with cyclical output only as a SR growth accelerator `(Δy − trend growth)` and two lags of Δn. Not the FOC form. Trend employment: `T_LNN = (T_R_LFP/100)·WAP·(1−T_R_LUN/100)`.
- Self-employed: separate ECM to a constant fraction of the employees target (β_EC never reported). Code models total LNN by PAC, LSN by ECM, LEN residual.

## 3. Hours per worker
- Both papers claim an hours equation; **neither prints it**. Fn. 23 p. 29: production written with employment assuming "hours worked per person are exogenous". P. 30: "hours worked per worker are then chosen to meet aggregate demand".
- Operational form (ECB-MC code p. 74 only): `Δlog(C_LNH) = de_ecm_lnh·(log(T_C_LNH)−log(C_LNH))_{−1} + de_c_lnh_a1·(ΔG_YER − ΔG_LNN) + Δlog(T_C_LNH)` — hours absorb the part of the cyclical output gap not yet met by headcount; trend hours = exogenous AR(1) to a constant. **No estimated coefficients published anywhere.**

## 4. Participation
- Published (p. 32): `Δlfp − Δlfp^T = −0.5(lfp−lfp^T)_{−1} − β_u·Δu` — EC hard-calibrated at 0.5; discouraged-worker in the **change** of u (purely transitory). **β_u never reported; no estimation table exists.**
- **Operational divergence**: ECB-MC code p. 74 uses the lagged unemployment-gap **level** `(u−ū)_{−1}` and a free EC coefficient — a stronger, more persistent discouraged-worker channel than published. Trend participation = exogenous AR(1). WAP fully exogenous. SS LFPR = 49.3% (of total population; RE-BASE Table 3).

## 5. Unemployment & NAIRU
- u = identity: `U = 100·(1 − Employment/Labour force)` (eq. 43). No matching function, vacancies, Beveridge, or flows.
- NAIRU: **exogenous in ECB-BASE/MC** ("in the ECB-BASE these concepts are treated as exogenous", p. 85); latent RW-plus-drift state inside WAPRO only (B.66–B.67); collapses to an exogenous AR(1) in ECB-MC code. WAPRO's ū is not used in projections (fn. 64). SS NAIRU = 8.7%.
- **No hysteresis** anywhere: trends are exogenous AR(1)s with no feedback from actuals.

## 6. Labour income → disposable income → consumption
- Full identity chain: `Y = CEN + GOSMIN + TIN` (B.74); `CEN = C_CEN × LEN` (code) — wage/head × employees, hard identity.
- Disposable income split (B.79–B.80): DINL (labour, net of PITL+SCL), DINT (transfers net), DINP (property net); ECB-MC code ties household taxes/benefits to fiscal aggregates by growth-rate links, allocation shares exogenous.
- Consumption: c* = η_T·eyh^T + η_P·eyh^P + η_D·hw^D + η_L·eyh^L with **Ση=1**; η_L=0.545 (Table D.1). RoT households: Δc = Δ(yh^L + yh^T) — labour+transfer income only; θ ≈ slightly above 1/3. SS income shares (RE-BASE Table 3): labour 0.72, property 0.20, transfers 0.08.

## 7. Differences across the three papers
- ECB-MC ≡ ECB-BASE on labour equations; ECB-MC country mode takes the short rate and FX as exogenous; richer bottom-up HICP; **no labour/wage estimation tables at country level**; unique value = the literal code.
- RE-BASE: wage PC **not reformulated**; expectations reclassified (employment MCE only under Full MCE; wages MCE under Hybrid+Full). Only the goods-price PC reformulated (energy import deflator added). **App. C, p. 58**: post-WP the model "now directly models nominal wages instead of real wages" — the published real-wage specification is superseded, v2 undocumented in these PDFs. BGP: γ_n=0.2%, γ_a=0.3%, vertical LR Phillips.

## 8. Not covered / caveats
No hours equation in text; no estimated hours/participation/self-employed coefficients; no search-matching; no WS-PS, minimum wage, or tax wedge in wage setting; no skill/age/sector labour heterogeneity; no migration; no hysteresis; slack level-only and linear; two internal inconsistencies (ξ_w, δ vs γ); operational employment target fundamentally differs from the published FOC form; published real-wage spec obsolete per RE-BASE App. C.

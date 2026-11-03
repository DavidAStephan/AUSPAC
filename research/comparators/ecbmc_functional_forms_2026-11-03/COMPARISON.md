<!-- model-sha1: 0cc9c7a598a03db28daf54d425e2f1181e96dbff | repo-head: 4a89ee9e | flags:  | written: 2026-11-03 -->
# ECB-MC's functional forms against AUSPAC's, equation by equation

The principal, 2026-11-03: "do a deeper comparison of ECB-MC functional forms for equations and our current equations". ECB-MC is read from its code, WP 3119 Appendix E (the German block, `ecb-mc.txt` lines 2845–3817), not from the paper's prose; where the two disagree the code is quoted. AUSPAC is read from `auspac/model/consumption_joint.mod` on record 0cc9c7a598a0 (NWL1). Read-only; nothing run. Spot checks of every top-ranked claim are listed at the end.

## Consumption, wealth, house prices (§1.-1121..-1124)
| | ECB-MC | AUSPAC |
|---|---|---|
| Consumption target | `log OCOR = log TWR + c + Σβ_k(log y_k − log TWR) + γ_T·t` (3052): homogeneous, η_D = 1 − Σβ (DE 0.080), permanent incomes = potential × trend ratios (EWMA 0.05) × exp(VAR PV of gaps) | PV of actual income gap (AR 0.9636) + potential + rate/inflation/tax legs + 0.100·wealth/income gap (row NW, ratio form, R405) |
| Wealth | `TWR = (FWN + HWN)/COD`, levels, no smoother; housing revalued by house prices + investment; financial revalued on yield CHANGES + net lending (3811–3816) | ABS net worth over income, share identity (row NW); financial leg on the short-rate LEVEL, decumulation 0.05 (row FWV trial of the change form running) |
| Rule of thumb | θ·Δ(yhL + yhT), DE 0.10 | none (R236: not in AU data) |
| House price target | `c + β(log real income − log housing stock) + β_u log user cost` incl. expected appreciation (3271–3273) | smoothed real rate + stamp duty; income/stock not identified (§1.-1124) |

## Real side
| | ECB-MC | AUSPAC | matters? |
|---|---|---|---|
| Business investment target | `K*/Y × ACTUAL output × (potential growth + δ)`, K*/Y = MIBR/(user cost/400), Jorgenson user cost, elasticity −1 (2886–2888); EC 0.283 | `const + effective labour supply + IB_NM_HAT`, HAT = AR(0.694) on the non-mining gap and the user-cost gap at σ 0.537 (2397, 2409); capital-gap pull 0; accelerator on final demand ex investment 0.776 | yes: a permanent demand level raises ECB's investment level for good, AUSPAC's only transitorily [inferred]; constrained by R248/R258 (W3e), §1.-613 (λ_kacc wrong-signed) |
| Mining investment | none | target on the A$ commodity-price level, EC 0.127 | AUSPAC-only |
| Dwelling target | `c + γ·t + β·log Y + β·log user cost + β·log(house price / IH deflator)` (3617); EC 0.057; the paper's accelerator is not in the code | `const + ELS + IH_HAT` (rate and inflation gaps through the belief term); house prices only as short-run growth 0.548; EC 0.05 | yes: house-price LEVEL shocks have only transitory dwelling effects [inferred]; R266 removed the legs, BC2.U not landed (R396) |
| Employment | PAC on heads to TREND employment − 0.015·real-wage gap (3338); the paper's n* = y − w is not what the code does | hours, target = trend hours + output gap + real-wage leg (−σ long run), EC 0.503, momentum 0.4 | yes: the underdamped unemployment wobble (§1.-1012) [stated in register]; ruled R375 |
| Exports | ECM, target WDR + rel. price (−1.03) + trend; short run in CHANGES (3656, 3678) | ECM, target WDR + ELS + 0.81·RER gap; foreign output gap and FX gap as LEVELS in the growth equation (2775) | yes: integrated level effects of a persistent FX gap [inferred]; no closing ruling found |
| Imports | target WER + rel. price (−0.30) + trend; short run 1.496·Δdemand | target IAD + rel. price (−0.79) + 0.86·demand gap; short run 1 | elasticities ruled (§1.-32 closed, §5.48) |
| Potential | Cobb-Douglas on total capital; potential growth smoothed (EWMA 0.05) and ENDOGENOUS, feeding the growth benchmarks of investment, labour, trade (3063, 3515) | CES σ 0.537 on business + housing capital; growth benchmarks exogenous constants | yes, for permanent shocks [inferred]; no ruling found |
| Inventories | stock ECM to an adaptive ratio, reads output growth | stock reads the output-gap LEVEL (0.198) | the multiplier's inventory transient (§1.-1012) |

## Nominal and financial side
| | ECB-MC | AUSPAC | matters? |
|---|---|---|---|
| Domestic price | inflation-form NKPC: (0.387·lag + 0.630·VAR-expected + 0.227·attractor + 0.121·(real-wage gap + 0.43·output gap))/1.244, dynamic homogeneity, NO level EC (3770–3781) | PAC on the non-mining VA price LEVEL, EC 0.258 to the target path (2592/2595); every state loading of its PV is 0 (constant only) and the forward term is ×0.01; demand-gap slope 0.154 %/q per 1 % | yes: price-level targeting, overshoot/undershoot round trips (§1.-720) [stated]; ruled R85/R166 — disclose. The direct gap slope is about 15× ECB's direct term (ECB also acts through the wage gap); §1.-740 ran ±2×, no closing ruling found |
| Inflation attractor | EHIC = 0.75·lag + 0.25·(0.4·realised + 0.6·target), 0.10 a quarter on realised | PIBAR 0.021 a quarter on realised CPI; wages, prices, the rule read the target path (R401) | expectations nearly fixed; ruled R401 |
| Wages | real-wage LEVEL gap to productivity × GDP deflator + trend, VAR forward term 0.411, unemployment −0.092 on the level gap (3735–3742) | growth form, no forward term, labour-share EC 0.055, unemployment on the growth rate (2763) | real wages far more persistent [inferred]; `lambda_rw_lvl` 0.055 CLOSED |
| CPI components | core, energy, food ECMs to (1−s)·yed + s·import prices + trend; HICP → consumption deflator | same structure (paper eq. 38), slower ECMs 0.03–0.07, no trend; deflator → CPI | minor [inferred] |
| Import prices | ECM to β·competitors + (1−β)·yed + trend | long-run FX pass-through 0.56, cumulated short-run 0.71, ECM 0.0255 | a slow overshoot [inferred]; no ruling found |
| Export prices | target reads competitors' export prices and yed | p_QNM + 0.68·oil; no non-oil commodity leg | expenditure and production prices can diverge on commodity shocks (§1.-725's discrepancy) [inferred]; no ruling found |
| Policy rule | none (exogenous) | inertial Taylor rule, lagged, R384 | AUSPAC-only |
| Long rate | expectations + term premium (AR + expected 10y output gap + US) + country premium | belief PV + term premium (AR, no domestic cycle: `au_beta1_tp` 0, Check J) | ruled; belief VAR CLOSED |
| Lending rates | (1−w)·short + w·10y + cyclical spread, immediate | partial adjustment to the short rate (mortgage half-life ≈ 3 q) | slower pass-through [inferred] |
| Property income | dividends a PAC on gross operating surplus + trend; interest income on rates and the lending–deposit spread | static share of distributable value added; interest flows through deposit income and the debt-service ratio | no PAC, no rate term [stated] |

## Common to every block
ECB-MC puts a deterministic linear trend `DE_TTREND` in nearly every target (consumption, residential, prices, trade, wages, property income). AUSPAC detrends the histories instead (HP or linear, R293). In simulation both are deviations from a baseline, so this changes estimates and launch paths, not IRFs.

## Ranked, open items (no closing ruling found)
1. **The business-investment target scales on effective labour, not actual output**, with the user cost at σ 0.537 rather than −1. A permanent demand gain does not deepen capital. The constraint is W3e (R258): the raw output gap broke it at SP.K6.
2. **The export short run uses LEVEL gaps** (foreign output gap, FX gap) where ECB-MC uses changes.
3. **Growth benchmarks are exogenous**, where ECB-MC's smoothed potential growth is endogenous.
4. **The direct demand-gap slope in the price host is about 15× ECB-MC's direct term.**
5. **Trade prices:** the import-price overshoot, and no commodity leg in the export deflator.
6. **Property income is a static share**, with no adjustment dynamics or rate term.

Ruled or closed, disclose only: the price-level anchor (R85, R166); the wage EC 0.055 (closed); the attractor (R401); the term premium's cycle (Check J); the import elasticities (§1.-32, §5.48); no rule-of-thumb channel (R236); the hours target (R375); the dwelling legs (R266, R396).

## Spot checks (by hand, against the code)
- ECB-MC `DE_BU_OITR = DE_BU_Y_ITR*DE_YER*(DE_H_Q_YER/100+DE_BU_D_ITR/100)`, `DE_BU_Y_ITR = DE_BU_Y_MIBR/(DE_BU_U_ITR/400)` (2886–2887); AUSPAC `AU_IB_NM_O = res + au_binv_tar_const + au_binv_scale*AU_ELS_L(-1)` (2397) — confirmed.
- ECB-MC `log(DE_OLNN) = (-0.015)*DE_G_C_CER + log(DE_T_LNN)` (3338) — confirmed.
- ECB-MC's NKPC (3770–3781) as quoted — confirmed; AUSPAC's price host (2592) — confirmed; `h_pac_pq_component1_var_*` all 0, constant 0.00428 (model_facts) — confirmed; `au_pq_ygap_sr` 0.1544 on `AU_YHAT_NM_DEM`, a log gap (3255) — confirmed.
- AUSPAC wage law (2763) — confirmed.

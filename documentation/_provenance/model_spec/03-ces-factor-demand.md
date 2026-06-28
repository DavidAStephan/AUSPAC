# Non-mining CES technology and factor demand

> Provenance spec for the ground-up paper rewrite. Every value cites `dynare/au_pac.mod` or a `data/pac_blocks/results_*.txt`. Read against the LIVE file (commit context: ~80 commits past the 2026-06-19 paper alignment). This block was heavily touched by the recent rebuilds: TFP->GDP exactly-1:1 (k*->0, a405647), Harrod-neutral `lambdaN` rename + `dln_prod` unification (2026-06-25), NAIRU/participation/hours into effective labour supply (2026-06-24), Tobin-Q capital accelerator `lambda_kacc` (2026-06-25).

## Purpose and role in the model

This block is the **supply-side core of the non-mining-market sector** (≈58% of GVA, `w_qn_nm=0.5830`, au_pac.mod:1315). It does three jobs:

1. **CES production technology** (`ln_QN_nm`, au_pac.mod:2221): a genuinely nonlinear, intensive-form CES aggregator of non-mining capital `ln_K_nm` and effective (labour-augmenting) labour `ln_N_eff + ln_lambdaN`, with substitution elasticity `sigma_nm=0.545` and capital share `alpha_nm=0.35`. Defines non-mining potential VA. The first-order log-linearisation reproduces the share-weighted growth form `dln_y_star_nm` (au_pac.mod:2136) that the linear gap machinery reads — the CES curvature is a pure 2nd-order term confined to the level.

2. **User cost of capital** (`uc_k`, au_pac.mod:2558): a Jorgenson real WACC-based user cost. Its stationary gap `uc_k_gap` drives the **live business-investment FOC** via `rKB_hat` (the rate channel), while the CES capital/labour split pins the structural investment target.

3. **Factor first-order conditions / investment target**: desired capital = effective labour supply − `sigma_nm` × user cost (`ib_hat`, au_pac.mod:1825), anchored to the **EXOGENOUS** effective-labour trend `ln_Leff_cyc` (au_pac.mod:2230) rather than to capital-inclusive potential. This is the FR-BDF investment rebuild (a405647) that drives k*->0 so a +1% TFP shock raises GDP exactly 1:1 (no capital-deepening over-accumulation loop).

The CES dual-cost pass-throughs `gamma_ulc_nm`/`gamma_uck_nm` feed the non-mining VA-price equation (documented in the price block, but defined here).

## Variables (name | meaning | units class)

| Variable | Meaning | Units class |
|---|---|---|
| `ln_QN_nm` | Non-mining-market potential VA, CES level | log-level (trends g_y) |
| `ln_QN_nm_cyc` | De-drifted `ln_QN_nm` (SS=0) | log-deviation |
| `ln_K_nm` | Non-mining-market capital input LEVEL | log-level (trends g_y) |
| `ln_N_eff` | CES labour INPUT level = pop × partrate × hours × (1−u*) | log-level (trends g_y) |
| `ln_Leff_cyc` | De-drifted EXOGENOUS effective-labour anchor = ∫(pop + lambdaN + (1−u*) + partic + hours) | log-deviation (SS=0) |
| `ln_wdr_dd` | De-drifted world demand (export-capacity CES leg) | log-deviation (SS=0) |
| `ln_lambdaN` | Labour-augmenting (Harrod-neutral) technology level | log-deviation |
| `ln_lambdaN_LR` | Permanent (random-walk) lambdaN target | log-deviation |
| `dln_lambdaN` | lambdaN growth = `ln_lambdaN − ln_lambdaN(-1)` | growth (fraction) |
| `dln_prod` | Labour-productivity growth = `dln_lambdaN` | growth (fraction) |
| `dln_y_star_nm` | Non-mining potential VA growth (linear CES, gap leg) | growth (fraction) |
| `uc_k` | Jorgenson REAL user cost of capital | percent-x1 (%/q) |
| `uc_k_gap` | `uc_k − uc_k_ss`, stationary real-WACC user-cost gap | percent-x1 (%/q) |
| `dln_uc_k` | Change in `uc_k`, feeds VA-price UCK leg | percent-x1 (%/q) |
| `wacc` | Weighted average cost of capital (COE/loan/BBB blend) | percent-x1 (%/q) |
| `ib_hat` | Structural business-investment TARGET (CES user-cost FOC) | log-deviation |
| `rKB_hat` | Live business user cost driving `ib_hat` (real WACC gap channel) | fraction-class |
| `ln_pot_trend` | Shared BGP-trend level intercept (= g_y·t) | log-level |

Convention: `_gap`/`uc_k` are percent-x1 (%/quarter); `rKB_hat` and the CES log levels are fraction/log. The `(uc_k_gap(-1)/100)` term in `rKB_hat` (au_pac.mod:1831) converts percent-class to fraction-class — a load-bearing units seam.

## Equations (live transcription -> LaTeX -> plain-English)

### 1. Non-mining CES production function — `ln_QN_nm` (au_pac.mod:2221)

Live:
```
ln_QN_nm = (ln_N_eff + ln_lambdaN) + (sigma_nm/(sigma_nm - 1)) * log( alpha_nm * exp(((sigma_nm - 1)/sigma_nm) * (ln_K_nm - (ln_N_eff + ln_lambdaN))) + (1 - alpha_nm) ) + kappa_xq * ln_wdr_dd;
```

$$\ln QN^{nm}_t = (\ln N^{\text{eff}}_t + \ln\lambda^N_t) + \frac{\sigma_{nm}}{\sigma_{nm}-1}\log\!\Big[\alpha_{nm}\,e^{\frac{\sigma_{nm}-1}{\sigma_{nm}}\big(\ln K^{nm}_t - (\ln N^{\text{eff}}_t + \ln\lambda^N_t)\big)} + (1-\alpha_{nm})\Big] + \kappa_{xq}\,\ln WDR^{dd}_t$$

Intensive/normalised CES (`k* = ln_K_nm − ln_N_eff − ln_lambdaN = 0` at SS, so local capital share = `alpha_nm` and the level pins to 0). `lambdaN` is **labour-augmenting** (added inside effective labour), not Hicks-additive — so a labour-augmenting productivity gain raises output 1:1 in the LR (vs the 1/(1−α)=1.54 overshoot a Hicks term + capital deepening would give). The world-demand leg `kappa_xq·ln_wdr_dd` is an additive export-capacity term, not a CES input.

### 2. Linear gap counterpart — `dln_y_star_nm` (au_pac.mod:2136)

Live:
```
dln_y_star_nm = g_qnm + alpha_nm * dln_k_nm + (1 - alpha_nm) * (dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) + kappa_xq * (dln_wdr - g_world);
```

$$\Delta\ln y^{*,nm}_t = g_{qnm} + \alpha_{nm}\,\Delta\ln k^{nm}_t + (1-\alpha_{nm})\big(\Delta\ln\overline{pop}_t + \Delta\ln\lambda^N_t + \Delta\text{emprate}_t + \Delta\text{lfp}^*_t + \Delta h^*_t\big) + \kappa_{xq}(\Delta\ln wdr_t - g_{world})$$

First-order (share-weighted) growth form the cyclical-gap machinery reads. To first order `ln_QN_nm − ln_QN_nm(-1) == dln_y_star_nm`; they differ only by the CES 2nd-order curvature wedge. The four labour-supply margins (population, NAIRU via `dln_emprate=(1−u*)`, participation `dln_lfp_star`, hours `dln_h_star`) all enter at the labour share `(1−alpha_nm)`. NAIRU-in-labour-supply (2026-06-24) **replaced** the old additive `−kappa_unm·Δ(u_star_gap)/100` shifter — `kappa_unm` is now RETIRED.

### 3. Effective labour input level — `ln_N_eff` (au_pac.mod:2209)

Live:
```
ln_N_eff = ln_N_eff(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + g_y;
```

$$\ln N^{\text{eff}}_t = \ln N^{\text{eff}}_{t-1} + \Delta\ln\overline{pop}_t + \Delta\text{emprate}_t + \Delta\text{lfp}^*_t + \Delta h^*_t + g_y$$

CES labour input = working-age population × participation rate × hours-per-worker × (1−NAIRU). Trends at `g_y`; integrates the four exogenous labour-supply margins. (`lambdaN` is added on top in the CES as `ln_N_eff + ln_lambdaN`, so it is NOT in `ln_N_eff` itself.)

### 4. Effective-labour investment anchor — `ln_Leff_cyc` (au_pac.mod:2230)

Live:
```
ln_Leff_cyc = ln_Leff_cyc(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN;
```

$$\ln L^{\text{eff,cyc}}_t = \ln L^{\text{eff,cyc}}_{t-1} + \Delta\ln\overline{pop}_t + \Delta\text{emprate}_t + \Delta\text{lfp}^*_t + \Delta h^*_t + \Delta\ln\lambda^N_t$$

De-drifted EXOGENOUS effective-labour-SUPPLY deviation (population + lambdaN + the three margins; SS=0). The investment target `ib_hat` keys off THIS, not off capital-inclusive potential `ln_QN_nm_cyc` — so capital cannot chase its own output contribution. This is the k*->0 needle the FR-BDF investment rebuild (a405647) threads.

### 5. Business-investment structural target (CES FOC) — `ib_hat` (au_pac.mod:1825)

Live:
```
ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_Leff_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib;
```

$$\hat{ib}_t = \rho^{ib}_{aux}\,\hat{ib}_{t-1} + (1-\rho^{ib}_{aux})\big(\ln L^{\text{eff,cyc}}_{t-1} - \sigma_{nm}\,\hat{rKB}_{t-1}\big) + \varepsilon^{var,ib}_t$$

FR-BDF intensive FOC: desired (log) capital = effective labour − σ × (real user cost). The CES delivers `k* = −σ·user_cost` deviations; anchoring the income leg to exogenous `ln_Leff_cyc` (not potential) makes TFP->GDP exactly 1:1. `eps_var_ib` is the belief-companion duplicate shock (std 0).

### 6. Live business user cost — `rKB_hat` (au_pac.mod:1831)

Live:
```
rKB_hat = rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100) + eps_var_rKB;
```

$$\hat{rKB}_t = \rho^{rKB}_{aux}\,\hat{rKB}_{t-1} + a^{rKB}_{uc}\,\frac{uc\_k\_gap_{t-1}}{100} + \varepsilon^{var,rKB}_t$$

The rate channel: the real-WACC user-cost gap (in %/q, /100 to fraction) drives the investment FOC. `a_rKB_uc=60` is the (calibrated) loading. Belief `var_rKB` stays policy-rate-only (documented seam, no regen).

### 7. PAC investment law — `diff(ln_ib_level_nm)` (au_pac.mod:1905)

Live:
```
diff(ln_ib_level_nm) = b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1))+b1_ib*diff(ln_ib_level_nm(-1))+b2_ib*diff(ln_ib_level_nm(-2))+pac_expectation_pac_ib_nm+yhat_nm*b3_ib+lambda_kacc*((ln_N_eff(-1)+ln_lambdaN(-1))-ln_K_nm(-1))+eps_ib_nm;
```

$$\Delta\ln IB^{nm}_t = b^0_{ib}(\hat{ib}_{t-1}-\ln IB^{nm}_{t-1}) + b^1_{ib}\Delta\ln IB^{nm}_{t-1} + b^2_{ib}\Delta\ln IB^{nm}_{t-2} + \mathcal{P}^{ib}_t + b^3_{ib}\,\hat y^{nm}_t + \lambda_{kacc}\big((\ln N^{\text{eff}}_{t-1}+\ln\lambda^N_{t-1})-\ln K^{nm}_{t-1}\big) + \varepsilon^{ib}_t$$

ECM toward the CES target `ib_hat`, plus PAC forward term, the output-gap accelerator, and the **PEER-A Tobin-Q capital-stock accelerator** `lambda_kacc·(desired − actual capital)`. The accelerator keys off EXOGENOUS desired capital `(ln_N_eff+ln_lambdaN)` so it stays SS-neutral and does NOT re-introduce the capital->output->target self-reinforcement (keeps lambdaN->GDP 1:1).

PAC forward term (au_pac.mod:1893, 1900):
```
pac_expectation_pac_ib_nm = (1 - b0_ib)*beta_pac*pac_expectation_pac_ib_nm(+1) + b0_ib*(ib_hat - ib_hat(-1));   // (full-MCE form)
pac_expectation_pac_ib_nm = kappa_pac_ib*(ln_Leff_cyc(-1) - sigma_nm*rKB_hat(-1) - ib_hat(-1));   // (VAR-regime growth-neutral form)
```
The growth-neutral gain `kappa_pac_ib = b0_ib(1−rho_ib_aux)/(1−(1−b0_ib)·beta_pac·rho_ib_aux) ≈ 0.0763` (au_pac.mod:3781).

### 8. User cost of capital — `uc_k` (au_pac.mod:2558)

Live:
```
uc_k = (wacc - pibar_au) + 100 * delta_k - (pi_ib - piQ_dom) + alpha_CIT * tau_CIT_gap;
```

$$uc\_k_t = (wacc_t - \overline{\pi}^{au}_t) + 100\,\delta_k - (\pi^{ib}_t - \pi^{Q,dom}_t) + \alpha_{CIT}\,\tau^{CIT,gap}_t$$

Jorgenson real user cost (%/q): real WACC (Fisher: deduct anchor inflation) + depreciation (fraction->% via ×100) − relative-price of investment goods (deflated by the **ex-mining domestic** VA price `piQ_dom`, not aggregate `piQ`, so a ToT windfall doesn't spike it) + a corporate-tax leg.

### 9. WACC — `wacc` (au_pac.mod:2618) and SS (au_pac.mod:1480)

Live:
```
wacc = w_COE * i_COE + w_LB_firms * i_LB_firms + w_BBB * i_BBB;
uc_k_gap = uc_k - uc_k_ss;
uc_k_ss = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE_ss) + w_LB_firms*(i_ss+(1-omega_lb)*tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB_ss) + 100*delta_k - pi_ss_au;
```
WACC is a fixed-weight blend of equity, A-rated-loan and BBB-bond costs (each = cash/long-rate blend + spread). `uc_k_ss` is the blended SS user cost; `uc_k_gap` is the stationary deviation feeding `rKB_hat`.

### 10. Harrod-neutral technology and productivity — `ln_lambdaN`, `dln_prod` (au_pac.mod:2413-2429)

Live:
```
ln_lambdaN_LR = ln_lambdaN_LR(-1) + eps_lambdaN_LR + eps_gprod;
ln_lambdaN = rho_lambdaN * ln_lambdaN(-1) + (1 - rho_lambdaN) * ln_lambdaN_LR;
dln_lambdaN = ln_lambdaN - ln_lambdaN(-1);
dln_prod = dln_lambdaN;
dln_ulc = pi_w - dln_prod;
```

$$\ln\lambda^{N,LR}_t = \ln\lambda^{N,LR}_{t-1} + \varepsilon^{\lambda N,LR}_t + \varepsilon^{gprod}_t,\quad \ln\lambda^N_t = \rho_{\lambda N}\ln\lambda^N_{t-1} + (1-\rho_{\lambda N})\ln\lambda^{N,LR}_t,\quad \Delta\ln prod_t = \Delta\ln\lambda^N_t$$

`lambdaN` is the **labour-augmenting (Harrod-neutral) technology** (renamed from the old Hicks-residual "TFP"). Labour productivity grows 1:1 with it (`dln_prod = dln_lambdaN`) — the 2026-06-25 CONSISTENCY FIX replaced the old `dln_lambdaN/(1−alpha_k)` Cobb-Douglas-Hicks conversion, which over-stated the wage/ULC/deflator response by ~1.82×.

### 11. CES dual-cost pass-throughs (au_pac.mod:1072-1073)
```
gamma_ulc_nm = 0.3543;   // = (1-alpha_nm)*sigma_nm
gamma_uck_nm = 0.1908;   // = alpha_nm*sigma_nm
```
Feed the non-mining VA-price (GDP deflator) equation (au_pac.mod:1886): cost-push from unit labour cost and user cost, pinned by the CES calibration (NOT free params).

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `sigma_nm` | **0.545** | non-mining CES substitution elasticity | **ESTIMATED** t=12.88, R²=0.61, DFD-deflated FOC | au_pac.mod:1074; results_ces_nm_deflator_retest.txt |
| `alpha_nm` | **0.35** | non-mining CES capital share | CALIBRATED prior (≠ `alpha_k=0.45`, disclosed) | au_pac.mod:1353 |
| `gamma_ulc_nm` | 0.3543 | ULC pass-through into VA price | DERIVED `=(1−alpha_nm)·sigma_nm` | au_pac.mod:1072 |
| `gamma_uck_nm` | 0.1908 | UCK pass-through into VA price | DERIVED `=alpha_nm·sigma_nm` | au_pac.mod:1073 |
| `kappa_xq` | 0.1125 | export-capacity CES leg loading | CALIBRATED | au_pac.mod:1231 |
| `g_lambdaN` | **0.40** | Harrod-neutral tech growth = labour-productivity growth | CALIBRATED (BGP; was Hicks-residual 0.22) | au_pac.mod:1118 |
| `g_prod` | 0.40 | labour productivity growth `= g_lambdaN` | DERIVED | au_pac.mod:1120 |
| `g_pop` | 0.35 | population growth (BGP) | CALIBRATED | au_pac.mod:1119 |
| `g_y` | 0.75 | aggregate real BGP `= g_prod + g_pop` | DERIVED | au_pac.mod:1121 |
| `rho_lambdaN` | 0.95 | lambdaN AR(1) persistence to LR target | CALIBRATED | au_pac.mod:1130 |
| `delta_k` | 0.0134 | non-mining capital depreciation (quarterly) | CALIBRATED (PIM) | au_pac.mod:1166 |
| `alpha_k` | 0.45 | gross BGP capital share — now ONLY in `gamma_*` comments; NOT in g_prod/dln_prod (post-Harrod unification) | CALIBRATED | au_pac.mod:1113 |
| `alpha_CIT` | 0.02 | corporate-tax leg in `uc_k` | CALIBRATED | au_pac.mod:3716 |
| `a_rKB_uc` | 60.0 | user-cost-gap loading on `rKB_hat` | CALIBRATED | au_pac.mod:966 |
| `rho_ib_aux` | 0.694 | investment-target AR persistence | CALIBRATED (belief-aux) | au_pac.mod:3664 |
| `rho_rKB_aux` | 0.162 | user-cost-aux AR persistence | CALIBRATED (belief-aux) | au_pac.mod:3670 |
| `b0_ib` | 0.096 | investment ECM speed | CALIBRATED (wp1044 Option-1; AU rejects, see below) | au_pac.mod:3780 |
| `b1_ib` | 0.33 | inv growth persistence (lag 1) | CALIBRATED (wp1044) | au_pac.mod:3783 |
| `b2_ib` | 0.11 | inv growth persistence (lag 2) | CALIBRATED (wp1044) | au_pac.mod:3784 |
| `b3_ib` | 0.69 | output-gap accelerator (coef on Δ(df)/yhat_nm leg) | CALIBRATED (AU est. insig, t=−0.57) | au_pac.mod:3785; results_business_inv_nm.txt |
| `kappa_pac_ib` | ≈0.0763 | growth-neutral PAC gain | DERIVED from b0_ib/rho_ib_aux/beta_pac | au_pac.mod:3781 |
| `lambda_kacc` | 0.05 | Tobin-Q capital-stock accelerator speed | CALIBRATED-unidentified (AU data weak; ~5yr half-life) | au_pac.mod:1176 |
| `beta_pac` | 0.98 | PAC discount factor | CALIBRATED | au_pac.mod:1511 |
| `w_COE / w_LB_firms / w_BBB` | 0.5 / 0.3 / 0.2 | WACC blend weights | CALIBRATED | au_pac.mod:1193-1195 |
| `omega_coe / omega_lb / omega_bbb` | 0.15 / 0.5188 / 0.10 | cash-rate share in each cost anchor | omega_lb ESTIMATED; others CALIBRATED | au_pac.mod:1477-1479 |
| `kappa_unm` | RETIRED 2026-06-24 | (was additive NAIRU->potential shifter) | REMOVED — NAIRU now in `ln_N_eff` | au_pac.mod:1141-1142 |

NOTE on `b0_ib`/`b3_ib`: the AU non-mining PAC OLS (results_business_inv_nm.txt: beta_0=1.6398 t=4.68, beta_1=0.8604, beta_2=0.5795, beta_3=−0.8256 t=−0.57, chi=0.5921, R²=0.185, N=121, sigma=0.5366) gave a valid chi root but the level coefficients are not reversion-feasible for the model, so the .mod uses the wp1044 Option-1 **calibration** (VERDICT in the results file: "non-mining REJECTS too -> wp1044 Option-1 calibration is the correct fallback"). The .mod `b0_ib=0.096`, `b3_ib=0.69` are therefore CALIBRATED, NOT the OLS estimates.

## Shocks (name | what it perturbs | std)

| Shock | Perturbs | Std | Source |
|---|---|---|---|
| `eps_lambdaN_LR` | permanent labour-augmenting tech level (random walk into `ln_lambdaN_LR`) | 0.001 (fraction) | au_pac.mod:3789-block |
| `eps_gprod` | GLOBAL productivity composite (market lambdaN + world demand simultaneously; 1-std = 1% global) | 0.01 | au_pac.mod:3789-block |
| `eps_ib_nm` | non-mining business-investment L2 residual | 0.027211 | au_pac.mod:3789-block |
| `eps_var_ib` | belief-companion duplicate of `ib_hat` | **no stderr (=0)** — left out of shocks block (belief seam) | au_pac.mod:1581 (declared) |
| `eps_var_rKB` | belief-companion duplicate of `rKB_hat` | **no stderr (=0)** | au_pac.mod:1585 (declared) |

(Labour-supply margin shocks `eps_pop_bar` 0.0005, `eps_ustar` 0.1pp, `eps_lfpstar` 0.0008, `eps_hstar` 0.002 enter via `ln_N_eff`/`ln_Leff_cyc` but are documented in the labour-supply block.)

## Reference-model counterpart

- **FR-BDF (wp736) / wp1044 update**: AUSPAC's CES technology, the intensive FOC `k* = N − σ·uc`, and the PAC investment law are the direct FR-BDF/wp1044 transplant. AU difference: AUSPAC keys `ib_hat` off **exogenous** `ln_Leff_cyc` rather than capital-inclusive potential — the k*->0 rebuild (a405647) that pins TFP->GDP exactly 1:1. FR-BDF documents its own ~40yr BGP convergence as the flow-target consequence (ref: wp736; confirmed in MEMORY capital_accelerator notes — page TBD).
- **PEER-A**: source of the **Tobin-Q capital-stock accelerator** `lambda_kacc·(desired−actual K)` = PEER-A's `a4·(q−1)` channel that FR-BDF/ECB-BASE structurally LACK. PEER-A production-of-rent capital elasticity = 1.0 (used in the dwellings block, not here). (ref: PEER-A docs in references/; specific page TBD.)
- **PEER-B**: source of the **labour-augmenting (Harrod-neutral) lambdaN + actual capital** architecture — "gva_trend uses actual capital × trend utilisation + labour-aug lambdaN; supply of housing land grows with population, efficiency lambda with labour efficiency" (cited in au_pac.mod:2133 as "PEER-B file 8"; PDF page TBD). This is why a labour-augmenting gain gives 1:1 (not the 1/(1−α) Hicks overshoot).
- **ECB-MC (wp3119) / ECB-BASE**: backward-VAR PAC with no forward leads in the production block; AUSPAC's VAR regime mirrors this, with full-MCE and hybrid as gated options. uc_k follows the ECB user-cost-of-capital convention (Fisher real WACC + δ − relative inv-price). (ref TBD on exact ECB-BASE uc_k spec.)

## Staleness vs old paper (4.2.2, 4.2.5)

1. **TFP/`lambdaN` is mislabelled and the productivity conversion is WRONG.** Old §4.2.2 (line 491) writes the CES with `+ ln TFP_t` as a Hicks-additive term and `ln N^eff` *without* lambdaN inside it. The LIVE CES is `(ln_N_eff + ln_lambdaN) + ...` — lambdaN is **labour-augmenting (inside effective labour)**, renamed from "TFP" (Harrod-neutral rename). The old paper's first-order linearisation "+Δln TFP" growth form is also stale: live `dln_y_star_nm` carries `(1−alpha_nm)·dln_lambdaN` (labour share), NOT a Hicks `+dln_lambdaN`. And `dln_prod = dln_lambdaN` now (was `dln_lambdaN/(1−alpha_k)` — the 2026-06-25 unification removed the 1.82× over-statement). The old paper has none of this.

2. **`kappa_unm·u_star_gap/100` NAIRU shifter is GONE.** Old §4.2.2 (line 491) ends the CES with `− kappa_unm·u^{*,gap}/100`. That additive NAIRU shifter was RETIRED 2026-06-24 — the NAIRU now enters via `dln_emprate=(1−u*)` inside `ln_N_eff`/`ln_Leff_cyc`, so the CES labour share carries it. The old equation is now wrong.

3. **The investment FOC anchor and the Tobin-Q accelerator are missing/stale.** Old §4.2.2 frames the gap law and CES but does not document (a) `ib_hat` anchored to the **exogenous** `ln_Leff_cyc` (the k*->0 rebuild a405647 — the whole reason TFP->GDP is now exactly 1:1), nor (b) the `lambda_kacc=0.05` PEER-A Tobin-Q capital-stock accelerator added to the PAC investment law (2026-06-25). Both are central to the current supply block. Also: `ln_N_eff` now integrates four labour-supply margins (pop, NAIRU, participation, hours), not just population — old paper unaware.

(Minor: old §4.2.5 line 614 already lists `sigma_nm=0.545` and `gamma_*` correctly; old line 613 `alpha_nm=0.35` correct. `alpha_k=0.45` is now used ONLY in the `gamma_*` derivation comments, not in g_prod/dln_prod — the old "TFP growth via 1/(1−α)" framing is dead.)

## Reusable framing (old-paper prose worth keeping)

- §4.2.2 line 489-493: the "genuinely nonlinear CES in intensive (capital-deepening) form, normalised at k*=1 so the local capital share is exactly α and the level pins to 0; first-order it log-linearises to the share-weighted growth form, so order-1 IRFs are unchanged while the curvature is a pure 2nd-order level term" framing is accurate and worth keeping verbatim (just fix the lambdaN/TFP placement and drop `kappa_unm`).
- §4.2.2 line 499-510: the **audit-#10 sigma story** (GDP-IPD gives a deflator-contaminated 0.118; the export-price swing biases the slope; the domestic-deflator re-estimate gives 0.545, gate-passing, statistically = the aggregate 0.5366) is correct, well-sourced, and reusable. The `gamma_ulc_nm`/`gamma_uck_nm` derivation (line 510) is correct.
- §4.2.2 line 493-497: the **audit-#4** flow-vs-stock mining-capital de-mean (`Δln K^nm = (Δln K − w^IB_m Δln K^m)/(1−w^IB_m)`, w^IB_m=0.21 NOT w^K_m=0.247) is accurate and worth keeping for the `dln_k_nm` definition.
- §4.2.5 parameter table rows for `sigma_nm`, `alpha_nm`, `gamma_ulc_nm`, `gamma_uck_nm` (lines 613-616) are current and reusable as-is.

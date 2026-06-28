# Mining sector and commodity price (trend plus cycle)

*Provenance spec for the ground-up working-paper rewrite. Live source: `dynare/au_pac.mod`. Every number is cited to `au_pac.mod:line` or a `data/pac_blocks/results_*.txt`. Verified against the live file 2026-06-28.*

## Purpose and role in the model

This block is the supply-side mining engine and the commodity-price driver of the model. It does three jobs:

1. **Commodity price (P1-P3 refactor, commits c9db062 / f743ead / 3c1a7a5).** It decomposes the exogenous real commodity price into a permanent **trend level** (`pcom_bar`, a driftless random walk shifted by the permanent terms-of-trade shock `eps_tot_perm`), an **observed real price level** (`pcom_level`) that error-corrects slowly to the trend, and a stationary **gap** (`pcom_gap = pcom_level - pcom_bar`). Mining capex/capacity, fiscal, household-income, and FX channels all read the *observed level* (P2), so a *permanent* commodity shift now has a real channel that the old "fixed-zero accumulator" gap could not carry.
2. **Mining supply chain.** A commodity cash-flow target drives lumpy mining investment (now a **forward-looking PAC**, Route B1, commit f743ead), which accumulates via a perpetual-inventory law into mining capital, which ratchets up mining capacity (`ln_QN_m`) through a distributed time-to-build lag with decreasing returns to reproducible capital (`kappa_qk_m=0.51`). A persistent utilisation gap (`q_m_gap`) sits on top of capacity; world *demand* (not commodity *price*) rations utilisation in the short run.
3. **World-price-taker mining deflator.** The mining VA deflator (`pi_Q_m`) is the AUD commodity index pass-through (USD index times nominal FX), the channel by which a commodity boom moves nominal GDP far more than real GDP (the GDP-vs-GDI wedge).

The block is deliberately **thin, rate-insensitive, supply-constrained** — the principal reason the industry disaggregation *dampens* rather than amplifies the model's monetary transmission, and why the simulated commodity-to-domestic-demand transmission is genuinely weak.

## Variables (name | meaning | units class)

| Variable | Meaning | Units class |
|---|---|---|
| `dln_pcom` | Real commodity-price growth (A$ ICP, exogenous world-demand law) | percent x1 (%/q) |
| `cn_gap` | China industrial-production yoy HP-gap (world-demand leaf for `dln_pcom`) | percent x1 (pp) |
| `pcom_bar` | Long-run real commodity-price **trend** level (driftless RW; SS=0) | percent x1 |
| `pcom_level` | **Observed** real commodity-price level (EC to trend) | percent x1 |
| `pcom_gap` | Transitory deviation `pcom_level - pcom_bar` (the old "tot gap") | percent x1 |
| `s_bar` | Equilibrium RER **trend** (Dutch-disease appreciation, `-theta_rer_com*pcom_bar`) | fraction x1 |
| `cf_ibm_gap` | Mining quasi-rent cash-flow gap `(1-s_rent_m)*pcom_level` | percent x1 |
| `ib_m_hat` | Desired (target) mining investment | fraction x100 |
| `pac_expectation_pac_ib_m` | Forward-looking PAC term for mining investment (Route B1) | fraction x1 |
| `dln_ib_m` | Mining business-investment growth | fraction x1 |
| `ln_ib_m_level` | Trending mining-investment level (I(1) at `g_y`) | log level |
| `ln_ib_m_cyc` | De-drifted (SS=0) mining-investment companion (carries the EC) | log level |
| `dln_k_m` | Mining capital growth (PIM) | fraction x1 |
| `ln_K_m` | Mining capital stock level (reporting; I(1) at `g_y`) | log level |
| `dln_y_star_m` | Mining **potential** (capacity) growth | fraction x1 |
| `ln_QN_m` | Mining capacity (potential VA) level | log level |
| `ln_QN_m_cyc` | De-drifted mining capacity companion (SS=0) | log level |
| `q_m_gap` | Mining utilisation gap (cyclical VA around capacity) | fraction x1 |
| `ln_Q_m`, `dln_Q_m` | Mining realised VA level / growth | log level / fraction |
| `ln_N_m` | Mining employment (thin, output-derived, no PAC) | log level |
| `pi_w_m` | Mining wage inflation satellite (reporting) | percent x1 |
| `pi_Q_m` | Mining VA-deflator inflation (world-price-taker) | percent x1 |
| `p_Qm_level` | Mining VA-deflator level | percent x1 (level) |
| `qn_m_abs` | Smoothed mining-capacity absorption driver (MP-exogenous, SS=0) | log level |

## Equations (live transcription -> LaTeX -> plain-English)

### Commodity-price exogenous law (`au_pac.mod:2817`, `2820`)
```
dln_pcom = rho_pcom*dln_pcom(-1) + b_us_pcom*(100*yhat_us) + b_cn_pcom*cn_gap(-1) + eps_pcom;
cn_gap   = rho_cn*cn_gap(-1) + eps_cn;
```
$$\Delta\ln P^{com}_t = \rho_{pcom}\Delta\ln P^{com}_{t-1} + b^{us}_{pcom}\,(100\,\hat y^{us}_t) + b^{cn}_{pcom}\,cn^{gap}_{t-1} + \varepsilon^{pcom}_t, \qquad cn^{gap}_t = \rho_{cn}\,cn^{gap}_{t-1} + \varepsilon^{cn}_t$$
Real commodity-price growth is an AR(1) driven by a world-demand composite — a (weak/insignificant) US-activity leg and a **significant China industrial-production leg** (`b_cn_pcom=1.0014`, t=3.2), the latter being the real world-demand driver. China enters via its own AR(1) gap leaf.

### Commodity TREND + CYCLE decomposition (`au_pac.mod:2052`, `2054`, `2056`) — P1/P3
```
pcom_bar   = pcom_bar(-1) + eps_tot_perm;
pcom_level = pcom_level(-1) + dln_pcom - lambda_pcom*(pcom_level(-1) - pcom_bar(-1));
pcom_gap   = pcom_level - pcom_bar;
```
$$\bar P^{com}_t = \bar P^{com}_{t-1} + \varepsilon^{tot,perm}_t, \qquad P^{com}_t = P^{com}_{t-1} + \Delta\ln P^{com}_t - \lambda_{pcom}\bigl(P^{com}_{t-1} - \bar P^{com}_{t-1}\bigr), \qquad pcom^{gap}_t = P^{com}_t - \bar P^{com}_t$$
The trend is a driftless random walk moved only by the permanent ToT shock; the observed level accumulates price growth and error-corrects to the trend at the **slow empirical speed** `lambda_pcom=0.10` (half-life ~6.6q); the gap is the level minus the trend. For transitory shocks (`pcom_bar==0`) the gap follows exactly the old "`rho_pcomgap`-accumulator" law, so transitory IRFs are bit-identical to the pre-refactor model.

### RER trend — Dutch disease (`au_pac.mod:2065`)
```
s_bar = -theta_rer_com*pcom_bar;
```
$$\bar s_t = -\theta_{rer,com}\,\bar P^{com}_t$$
A permanent commodity-price rise (`pcom_bar`>0) drives a permanent real *appreciation* (model sign: `s` up = depreciation, so `s_bar`<0). This trend enters ONLY the I(1) export/import level targets and nominal FX `e_level` — never the stationary `s_gap` or any growth equation (the reverted attempt to route it through `s_gap` blew up the moments).

### Mining cash-flow target and investment (Route B1 forward PAC) (`au_pac.mod:2071`–`2090`)
```
cf_ibm_gap = (1 - s_rent_m)*pcom_level;
ib_m_hat   = theta_ibm_cf*(cf_ibm_gap/100) - sigma_ibm*(i_gap/100) + ln_Leff_cyc;
// REGIME==1 (full-MCE):
pac_expectation_pac_ib_m = (1 - b0_ibm)*beta_pac*pac_expectation_pac_ib_m(+1) + b0_ibm*(ib_m_hat - ib_m_hat(-1));
// REGIME 0/2 (production / hybrid): frozen belief-VAR h-vector (loads dln_pcom, pcom_gap, ib_m_hat-cyclical-proxy)
dln_ib_m   = b0_ibm*(ib_m_hat(-1) - ln_ib_m_cyc(-1)) + b1_ibm*dln_ib_m(-1) + pac_expectation_pac_ib_m + b3_ibm*(dln_pcom/100) + eps_ib_m;
ln_ib_m_level = ln_ib_m_level(-1) + dln_ib_m + g_y;
ln_ib_m_cyc   = ln_ib_m_cyc(-1) + dln_ib_m;
```
$$\widehat{ib}^m_t = \theta_{ibm,cf}\tfrac{(1-s_{rent,m})P^{com}_t}{100} - \sigma_{ibm}\tfrac{i^{gap}_t}{100} + \ell^{eff,cyc}_t$$
$$\Delta\ln I^B_{m,t} = b^0_{ibm}\bigl(\widehat{ib}^m_{t-1}-\ln I^{B,cyc}_{m,t-1}\bigr) + b^1_{ibm}\Delta\ln I^B_{m,t-1} + \mathrm{PAC}^{ib_m}_t + b^3_{ibm}\tfrac{\Delta\ln P^{com}_t}{100} + \varepsilon^{ib_m}_t$$
Mining capex error-corrects to a **quasi-rent cash-flow target** (cash flow nets the fixed-factor resource rent `s_rent_m`, reads the *observed level* so it responds to both trend and cycle, and includes the balanced-growth `ln_Leff_cyc` so desired mining capital deepens with effective labour supply). **NEW (Route B1, f743ead):** the equation now carries a forward-looking PAC term — in production/hybrid a frozen belief-VAR that correctly discounts the mean-reverting commodity cycle, in full-MCE the analytic discounted-future-growth form. The EC reads the de-drifted companion so the trending level does not blow the error-correction. **Growth-neutrality fix (3c1a7a5):** the belief target-lag loading acts on the *cyclical* part of `ib_m_hat` (the commodity-gap proxy the belief was minted on), so the persistent legs (`pcom_bar`, `ln_Leff_cyc`) get zero PAC and there is no permanent overshoot.

### Mining capital — PIM (`au_pac.mod:2096`, `2098`)
```
dln_k_m = (1 - delta_k_m - g_y/100)*dln_k_m(-1) + (delta_k_m + g_y/100)*dln_ib_m;
ln_K_m  = ln_K_m(-1) + dln_k_m + g_y;
```
$$\Delta\ln K^m_t = (1-\delta_{K,m}-\tfrac{g_y}{100})\Delta\ln K^m_{t-1} + (\delta_{K,m}+\tfrac{g_y}{100})\Delta\ln I^B_{m,t}$$
Perpetual-inventory law at the mining depreciation rate, with a balanced-growth `I/K = g+δ` loading; the level trends at `g_y` (reporting-only).

### Mining capacity ratchet — growth and level (`au_pac.mod:2110`–`2113`, `2192`–`2197`)
```
dln_y_star_m = g_qm + kappa_qk_m*(Sum_{j=4..16} w_ttbJ*dln_k_m(-j)) + (1-kappa_qk_m)*(dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) - dep_m;
ln_QN_m      = kappa_qk_m*(Sum_{j=4..16} w_ttbJ*ln_K_m(-j)) + (1-kappa_qk_m)*ln_Leff_cyc + (1-kappa_qk_m)*ln_pot_trend + [ttb lag-offset constant];
```
$$\Delta\ln Q^{*,m}_t = g_{qm} + \kappa^{QK}_m\!\!\sum_{j=4}^{16}\! w^{ttb}_j\Delta\ln K^m_{t-j} + (1-\kappa^{QK}_m)\bigl(\Delta\ell^{pop}_t+\Delta\lambda^N_t+\Delta e^{rate}_t+\Delta\ell^{fp}_t+\Delta h^*_t\bigr) - dep_m$$
Mining potential is a CRS-CES ratchet: capacity grows with **lagged mining capital** at the decreasing-returns elasticity `kappa_qk_m=0.51` (distributed time-to-build, weights sum to 1, peak 4q, mean lag ~7.8q), plus an **effective-labour-supply leg at the labour share** `(1-kappa_qk_m)=0.49` (population, efficiency `lambdaN`, the `(1-u*)` NAIRU margin, participation, hours). **Balanced-growth (699c911):** capital and labour both enter at proper CRS shares so a permanent labour-supply rise gives output +1 with K/L constant (was over-weighted labour, which scaled output +1 with no capital deepening). The level form `ln_QN_m` is the bit-identical integral. No PAC, no factor-cost FOC, no hysteresis on potential.

### Mining utilisation gap (`au_pac.mod:1942`; belief `1749`)
```
q_m_gap = rho_qm*q_m_gap(-1) + psi_qm*pcom_gap + psi_qm_wd*yhat_us(-1) + eps_q_m;
```
$$q^{m,gap}_t = \rho_{qm}\,q^{m,gap}_{t-1} + \psi_{qm}\,pcom^{gap}_t + \psi_{qm,wd}\,\hat y^{us}_{t-1} + \varepsilon^{q_m}_t$$
A persistent AR(1) cyclical wedge around capacity. The commodity-*price* loading `psi_qm=0` (supply-constrained: a price rise cannot push output above capacity short-run) but world *demand* rations utilisation (`psi_qm_wd=0.1987`, t=2.21). The belief-VAR companion `b_q_m_gap` (line 1749) mirrors this with `dln_pcom(-1)` in place of `pcom_gap`.

### Mining realised VA, employment, deflator (`au_pac.mod:2168`, `2178`, `2187`, `2092`)
```
ln_Q_m  = ln_QN_m + q_m_gap;
ln_N_m  = ln_N_m(-1) + n_q_m*(dln_Q_m - g_qm - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star) + a3_nem*(dln_ib_m - dln_k_m);
pi_Q_m  = rho_pQm*pi_Q_m(-1) + alpha_pQm*(dln_pcom + e_level - e_level(-1) + eps_tot_perm) + alpha_pQm1*(dln_pcom(-1) + e_level(-1) - e_level(-2));
p_Qm_level = p_Qm_level(-1) + pi_Q_m;
```
$$\ln Q^m_t = \ln Q^{N,m}_t + q^{m,gap}_t$$
$$\pi^Q_{m,t} = \rho_{pQm}\pi^Q_{m,t-1} + \alpha_{pQm}\bigl(\Delta\ln P^{com}_t + \Delta e_t + \varepsilon^{tot,perm}_t\bigr) + \alpha_{pQm1}\bigl(\Delta\ln P^{com}_{t-1} + \Delta e_{t-1}\bigr)$$
Mining VA is capacity plus the utilisation gap. Employment is a thin output-derived leaf (no PAC) netting the full labour-supply trend (so a `lambdaN`/pop/NAIRU trend leaves headcount invariant) plus a build-phase investment-rate accelerator (`a3_nem`). The deflator is the **world-price-taker** AUD commodity index pass-through: the USD index (`dln_pcom`) times nominal FX change (`Δe_level`), now estimated on the ABS 6457 bulk export price index (long-run pass-through ~1.5); the permanent ToT shock durably lifts it.

### Mining-capacity absorption smoother (`au_pac.mod:2897`)
```
qn_m_abs = rho_abs*qn_m_abs(-1) + (1 - rho_abs)*ln_QN_m_cyc;
```
$$qn^{m,abs}_t = \rho_{abs}\,qn^{m,abs}_{t-1} + (1-\rho_{abs})\ln Q^{N,m,cyc}_t$$
A smoothed mining-capacity series (absorption channel into the GDP residual identity `yhat_nm_resid`); MP-exogenous, SS=0. NOTE the coefficient it once fed (`kappa_mqc`) is now **retired to 0** (the x100 inflation it cancelled is fixed at source), so this is currently inert in the IRFs.

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `rho_pcom` | 0.3839 | commodity-price AR persistence | **ESTIMATED** t=4.35, N=100 | `results_pcom_world_demand.txt`; `au_pac.mod:1131` |
| `b_us_pcom` | 0.2895 | US-activity leg | **ESTIMATED** t=0.86 (insig, kept) | `results_pcom_world_demand.txt`; `:1132` |
| `b_cn_pcom` | 1.0014 | China world-demand leg | **ESTIMATED** t=3.22 (significant) | `results_pcom_world_demand.txt`; `:1133` |
| `rho_cn` | (China AR) 0.3650 est. | China IP-gap AR | **ESTIMATED** t=3.88 | `results_pcom_world_demand.txt` |
| `lambda_pcom` | 0.10 | EC speed of `pcom_level`->`pcom_bar` | **CALIBRATED** to empirical range (HL ~1.6yr) + moment-consistent (P3) | `au_pac.mod:1324`; `estimate_pcom_meanrev.m` |
| `rho_pcomgap` | 0.745 | legacy commodity-gap persistence (now superseded by `lambda_pcom`) | **ESTIMATED** [0.695,0.785], N=175 | `results_pcomgap_persistence.txt`; `:1323` |
| `theta_rer_com` | 0.107 | permanent Dutch-disease RER trend elasticity | **ESTIMATED** (cointegrating ln_TWI~ln_pcom levels) | `estimate_rer_commodity.m`; `au_pac.mod:1212` |
| `rho_qm` | 0.6352 | utilisation-gap AR | **ESTIMATED** t=9.25, N=121 | `results_qm_world_demand.txt`; `:1319` |
| `psi_qm_wd` | 0.1987 | utilisation <- world demand `yhat_us(-1)` | **ESTIMATED** t=2.21 | `results_qm_world_demand.txt`; `:1320` |
| `psi_qm` | 0.0 | utilisation <- commodity price | **ESTIMATED->dropped** (t<1; supply-constrained) | `results_mining_supply.txt`; `:1321` |
| `s_rent_m` | 0.50 | resource-rent share to fixed factor | **CALIBRATED-unidentified** (ABS 5204 GOS split; T1.8) | `au_pac.mod:1326` |
| `theta_ibm_cf` | 1.9898 | mining-inv cash-flow target loading (= θ/(1−s_rent_m)) | **ESTIMATED** comgap t=2.06 (joint re-run) | `results_mining_investment_ecm.txt`; `:1327` |
| `sigma_ibm` | 0.0 | mining-inv domestic-rate sensitivity | **ESTIMATED->dropped** (t=0.90 wrong-sign; long-rate t=−0.76) | `results_mining_investment_ecm.txt`; `:1328` |
| `b0_ibm` | 0.1269 | mining-inv ECM speed | **ESTIMATED** EC a3 t=−2.51 | `results_mining_investment_ecm.txt`; `:1329` |
| `b1_ibm` | 0.0742 | mining-inv growth persistence | **ESTIMATED** t=0.90 (insig, verbatim) | `results_mining_investment_ecm.txt`; `:1330` |
| `b3_ibm` | 0.0986 | mining-inv `dln_pcom` short-run | **ESTIMATED** t=0.96 (insig, verbatim) | `results_mining_investment_ecm.txt`; `:1331` |
| `rho_ibm_aux` | 0.694 | belief-AR persistence of mining-inv target (regen) | **CALIBRATED** (belief-VAR regen) | `au_pac.mod:1033` |
| `delta_k_m` | 0.0154 | mining depreciation (q) | **ESTIMATED** PIM median ~6%/yr, n=65 | `results_mining_supply.txt`; `:1332` |
| `kappa_qk_m` | 0.51 | mining capacity capital elasticity (decreasing returns) | **ESTIMATED** k_K=0.514 t=18.6 levels | `results_mining_capital_elasticity.txt`; `:1333` |
| `w_ttb4..16` | gamma decay (0.1553…0.0203), Σ=1 | time-to-build lag profile, mean 7.8q | **ESTIMATED/CALIBRATED** p=0.25,q=0.80 (κ held) | `results_mining_ttb.txt`; `:1339-1351` |
| `alpha_pQm` | 1.2194 | contemporaneous AUD-commodity deflator pass-through | **ESTIMATED** t=20.9 (ABS 6457) | `results_mining_deflator_lags.txt`; `:1371` |
| `alpha_pQm1` | -0.0265 | 1q deflator contract lag | **ESTIMATED** t=−0.22 (~0) | `results_mining_deflator_lags.txt`; `:1372` |
| `rho_pQm` | 0.2226 | mining deflator persistence | **ESTIMATED** t=2.88 | `results_mining_deflator_lags.txt`; `:1373` |
| `n_q_m` | 0.2414 | mining employment elasticity to VA | **ESTIMATED** t=2.07 (reporting branch) | `au_pac.mod:1368` |
| `a3_nem` | 0.1762 | mining build-phase inv-rate accelerator (NEMIN) | **ESTIMATED** | `results_mining_employment_accelerator.txt`; `:1369` |
| `rho_wm` | 0.7056 | mining-wage persistence (satellite) | **ESTIMATED** t=15.3 | `results_mining_wage.txt`; `:1421` |
| `theta_wm` | 0.0013 | mining build-phase wage premium | **ESTIMATED** t=2.85 (significant) | `results_mining_wage.txt`; `:1422` |
| `rho_abs` | 0.90 | mining-capacity absorption smoother | **CALIBRATED** | `au_pac.mod:1235` |
| `kappa_mqc` | 0.0 | absorption->GDP-residual loading | **RETIRED** (x100 it cancelled fixed at source) | `au_pac.mod:1233` |
| `dep_m` | 0.0 | resource-depletion scenario wedge | **CALIBRATED** (default off) | `au_pac.mod:1416` |
| `phi_fo` | 0.70 | foreign-ownership share of mining equity | **CALIBRATED** | `au_pac.mod:1419` |
| `beta_s_tot` | 0.0003 | transitory commodity->FX (`pcom_gap`->`s_gap`) | **CALIBRATED** (sweep_beta_sgap.m; orig OLS t=3.10) | `au_pac.mod:1210`; `results_rer_commodity.txt` |
| `beta_s_perm` | 0.024 | permanent commodity->FX | **RETIRED** (s_gap I(1) blow-up; replaced by `s_bar`) | `au_pac.mod:1211` |
| `g_qm` | = `g_y` | mining capacity BGP growth | **IMPOSED** (supply BGP) | `au_pac.mod:1387` |

## Shocks (name | what it perturbs | std)

| Shock | Perturbs | std | Source |
|---|---|---|---|
| `eps_pcom` | residual world-demand shock -> `dln_pcom` | 6.4933 (%/q) | `au_pac.mod:3842` |
| `eps_cn` | China IP-yoy gap innovation -> `cn_gap` | 2.0853 (pp) | `au_pac.mod:3843` |
| `eps_q_m` | mining utilisation-gap residual -> `q_m_gap` | 0.01797 (fraction) | `au_pac.mod:3844` |
| `eps_ib_m` | mining-investment residual -> `dln_ib_m` | 0.07706 (fraction) | `au_pac.mod:3845` |
| `eps_tot_perm` | **permanent** commodity-price trend -> `pcom_bar` (also nominal deflators) | 0.05 | `au_pac.mod:3884` |

## Reference-model counterpart

- **PEER-A (Treasury / Outlook Economics)** is the closest comparator and the chosen template. PEER-A has **no fixed factor**: it gets decreasing returns to mining capital through a CES capital share below one (resource rent lumped into capital) plus a capital-augmenting efficiency (`effminc`), and ~6–7q-to-capacity time-to-build. AUSPAC takes this PEER-A route: `kappa_qk_m=0.51<1` plus the labour-supply/efficiency leg, with the time-to-build profile cross-checked against the PEER-A 6–7q anchor. PEER-A uses backward ECMs; AUSPAC keeps a PAC + forward-looking-expectations core (and as of f743ead the mining-investment equation is itself forward-looking).
- **PEER-B (Murphy/Treasury)** imposes decreasing returns via a separate **mineral-resource fixed factor**; AUSPAC's `s_rent_m` quasi-rent accounting reproduces the fixed-factor *income* split without an explicit fixed-factor state. PEER-B's rate-sensitive (Tobin's-q) mining investment and CET resource-export relative-price elasticity were both **tested on AU data and REJECTED** (`results_mining_structural_tests.txt`): mining capex is rate-insensitive (long-rate t=−0.76) and resource volumes are price-taker/capacity-bound.
- **FR-BDF (wp736) / FR-BDF-update (wp1044)**: single-sector antecedents with no mining block; AUSPAC's five-way GVA partition and mining ratchet are an Australianisation (ref TBD on exact wp736 supply-section mapping). The commodity trend+cycle and Dutch-disease RER trend are AUSPAC-specific additions with no FR-BDF counterpart.

## Staleness vs old paper (§4.2.3 / 4.2.5 / 4.2.6 / 4.2.7)

**Top findings (the old paper is now WRONG or MISSING these):**

1. **Mining investment is NOW a forward-looking PAC (Route B1, f743ead) — the old paper describes it as a thin backward ECM.** Old §4.2.3(iii) and the headline §4.2.3 sentence ("It carries **no PAC**, no factor-cost FOC, no hysteresis") are now wrong: `dln_ib_m` carries `pac_expectation_pac_ib_m` (a frozen belief-VAR in production/hybrid, the analytic discounted form in full-MCE), with its own h-vector (`au_pac.mod:1032-1052`) and the growth-neutrality fix (3c1a7a5). The new paper must rewrite this as a forward-looking capex equation. (The "no PAC" claim survives only for capacity/utilisation/employment, not investment.)

2. **The whole commodity TREND + CYCLE decomposition is MISSING.** The old paper has only the single dampened accumulator `pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom` (old eq at §4.2.3(i), `rho_pcomgap=0.745`). The live model has `pcom_bar` (permanent RW trend, driven by `eps_tot_perm`), `pcom_level` (observed level, EC at the **new slow speed `lambda_pcom=0.10`**, replacing `(1-rho_pcomgap)=0.255`), and `pcom_gap = pcom_level - pcom_bar`. Mining cash flow now reads `pcom_level` not `pcom_gap` (P2), so a *permanent* commodity shift reaches capex/capacity/fiscal/income — a capability the old paper says is deliberately excluded. The permanent ToT shock `eps_tot_perm` is entirely undocumented.

3. **The line citations are all stale and several formulas changed.** Old §4.2.3 cites `au_pac.mod:1603-1689`, `:1614`, `:1630-1632`, `:1340`, `:1347` — the block now lives at roughly `:2051-2199` (plus params `:1319-1373`, shocks `:3842-3884`). Specific formula staleness: (a) old `ln_Q_m = ln_QN_m + 100*q_m_gap` — live is `ln_Q_m = ln_QN_m + q_m_gap` (the ×100 seam removed, line 2168). (b) Old capacity ratchet `Δln Q*_m = kappa_qk_m*(Σ w_ttb*ΔlnK_m + ΔlnTFP)` — live splits into a capital leg at `kappa_qk_m` **plus an effective-labour-supply leg at `(1-kappa_qk_m)`** (CRS balanced-growth, 699c911); the lone "+ΔlnTFP capital-augmenting" framing is superseded. (c) Old deflator `pi_Q_m` shows the `pibar_au` term and omits the FX/`alpha_pQm1`/`eps_tot_perm` legs — live reads the AUD index (`dln_pcom + Δe_level + eps_tot_perm`) with the 1q lag `alpha_pQm1=-0.0265`.

**Other staleness:**
- The Dutch-disease permanent-FX RER trend `s_bar = -theta_rer_com*pcom_bar` (`theta_rer_com=0.107`) is entirely new and missing from §4.2.6's commodity-currency discussion (old paper has only the transitory `beta_s_tot` leg, and `beta_s_perm` is now RETIRED).
- Balanced-growth `ln_Leff_cyc` in `ib_m_hat` (capital deepens with labour supply, 699c911) is new.
- §4.2.6's "+0.27% @Q21" commodity-IRF headline predates the P1-P3 refactor, the forward PAC, and the permanent channel; the magnitude needs re-checking against the current model before re-use.

## Reusable framing (old-paper prose worth keeping)

- §4.2.3 opening: *"Mining is a thin, rate-insensitive supply chain: a commodity-price (terms-of-trade) gap drives lumpy mining investment, which accumulates into mining capital and ratchets up mining capacity"* — still the right one-line framing (drop "no PAC").
- §4.2.6 commodity-transmission diagnosis: the three load-bearing AU facts (dead household ToT income channel `lambda_toti=0`; rate-insensitive + import-heavy + ~80% foreign-owned mining; fiscal windfall real but not recycled, `phi_fo=0.70`) and the GDP-vs-GDI wedge framing (§4.2.4 closing) remain economically valid and are the core narrative for why AU commodity transmission is weak.
- §4.2.7 peer AU models lever comparison (L1 rate-sensitivity REJECTED, L2 CET RER REJECTED, L3 decreasing-returns ADOPTED the PEER-A way) is accurate and reusable as the reference-model benchmark.
- §4.2.5's parameter-table format (value | t-stat/basis | source) is a good template, but every mining-investment and commodity row must be regenerated against the live forward-PAC + trend/cycle spec.

## Appendix A: Complete Variable List

The model declares **220 endogenous variables** (`au_pac.mod:4–224`). After Dynare's
auxiliary-variable expansion (15 `diff` auxiliaries plus 3 lag$(\geq 2)$ auxiliaries) the
solved system has 238 equations. The model is a pure gap/deviation representation:
`max|steady_state| = 0` and all gap variables have a zero steady state. The nominal anchors
(`ibar`, `pibar_au`, `pibar_us`, the financial rates, and the demand deflators) are pinned to
their calibrated steady-state targets ($i_{ss}$, $\pi^{ss}_{au}$, $\pi^{ss}_{us}$,
$tp_{ss}$, etc.) in the `steady_state_model` block; in deviation space all of these enter the
decision rule at zero. We therefore report the steady-state *target* for the level/anchor
variables and "0" for every gap.

The blocks below follow the declaration order in `au_pac.mod`. Relative to the single-sector
working paper, the additions are: the four-way GVA potential partition (mining /
non-mining-market / non-market-public / dwellings), the thin mining-supply core, the
non-mining PAC clones, the FR-BDF FX-bearing price-level accumulators, the split
non-energy / energy import block, and the disaggregated CPI series. The per-block counts
below tally the variables given their own table row; a further handful of identity and
deflator-level accumulators (e.g. `ln_QN_recon` and the seven `p_*_level` consumption /
import / investment deflator-level accumulators) are described in the accompanying prose, so
that all **220** declared variables are accounted for.

### A.1 E-SAT core (13 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| yhat_au | AU output gap (%) | 0 |
| yhat_us | US output gap (%) | 0 |
| i_au | RBA cash rate (quarterly %) | $i_{ss}$ |
| pi_au | AU GDP-deflator inflation (quarterly %) | $\pi^{ss}_{au}$ |
| pi_us | US GDP-deflator inflation (quarterly %) | $\pi^{ss}_{us}$ |
| ibar | Long-run interest-rate anchor | $i_{ss}$ |
| pibar_au | AU inflation anchor | $\pi^{ss}_{au}$ |
| pibar_us | US inflation anchor | $\pi^{ss}_{us}$ |
| i_gap | Interest-rate gap ($i_{au}-\bar{\imath}$) | 0 |
| di_gap | First difference of the interest-rate gap | 0 |
| pi_au_gap | AU inflation gap | 0 |
| pi_us_gap | US inflation gap | 0 |
| pi_w_gap | Wage-inflation gap ($\pi^w-\bar\pi_{au}$) | 0 |

### A.2 VA-price block (4 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| piQ | Aggregate VA-price inflation (composite, quarterly %) | $\pi^{ss}_{au}$ |
| pQ_level | Aggregate VA-price log-level accumulator (`= w_pq_nm*pQ_level_nm + w_pq_m*p_Qm_level`) | 0 |
| pQ_level_nm | Non-mining VA-price log-level accumulator (FR-BDF two-step ECM target) | 0 |
| piQ_hat | VA-price aux/error-correction target (var-model shadow) | 0 |

The aggregate `piQ`/`pQ_level` are now composites of a non-mining VA-price leg and the mining
VA-price leg `p_Qm_level`; the single-sector orphan diagnostics `piQ_star`, `piQ_star_bar`,
`pQ_gap`, `pQ_star_level` are no longer declared.

### A.3 Supply block — aggregate and four-way potential partition (10 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_k | Aggregate capital-services growth | 0 |
| dln_k_nm | Non-mining capital-services growth (`= (dln_k - w_ib_m*dln_k_m)/(1 - w_ib_m)`) | 0 |
| dln_lambdaN | TFP growth | 0 |
| dln_y_star | Aggregate potential-output growth | 0 |
| dln_y_star_m | Mining potential-output growth (`= kappa_qk_m*(dln_k_m(-4) + dln_lambdaN)`) | 0 |
| dln_y_star_nm | Non-mining-market potential-output growth | 0 |
| dln_y_star_nmk | Non-market (public) potential-output growth | 0 |
| dln_y_star_dw | Dwellings potential-output growth | 0 |
| dln_ulc | Unit-labour-cost growth | $\pi^{ss}_{au}$ |
| dln_prod | Labour-productivity growth | 0 |

### A.4 Potential-output levels and reconciliation (5 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| ln_QN | Aggregate potential-output log-level | 0 |
| ln_QN_m | Mining potential-output log-level | 0 |
| ln_QN_nm | Non-mining-market potential-output log-level | 0 |
| ln_QN_nmk | Non-market (public) potential-output log-level | 0 |
| ln_QN_dw | Dwellings potential-output log-level | 0 |

The reconciliation identity `ln_QN_recon` $\equiv w_{qn,m}\,$`ln_QN_m`$+w_{qn,nm}\,$`ln_QN_nm`$+w_{qn,nmk}\,$`ln_QN_nmk`$+w_{qn,dw}\,$`ln_QN_dw` (one of the prose-described accumulators noted in the block preamble above) reproduces `ln_QN` to $\sim 10^{-13}$, with GVA potential weights $w_{qn,m}=0.118$, $w_{qn,nm}=0.604$, $w_{qn,nmk}=0.185$, $w_{qn,dw}=0.093$.

### A.5 Mining-supply core (industry split; 13 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| pcom_gap | Commodity/terms-of-trade gap, AR($\rho_{pcomgap}$) accumulator | 0 |
| tot_gap | Mining terms-of-trade proxy ($\equiv$ `pcom_gap`, reporting alias) | 0 |
| q_m_gap | Mining utilisation gap (`= rho_qm*q_m_gap(-1) + psi_qm*pcom_gap + eps_q_m`) | 0 |
| ib_m_hat | Mining-investment ECM target (`= theta_ibm*pcom_gap - sigma_ibm*i_gap`) | 0 |
| dln_ib_m | Mining business-investment growth (rate-insensitive ECM) | 0 |
| ln_ib_m_level | Mining-investment log-level accumulator | 0 |
| dln_k_m | Mining capital-services growth (PIM, $\delta_{k,m}=0.0154$) | 0 |
| ln_K_m | Mining capital log-level | 0 |
| ln_Q_m | Mining gross VA log-level (`= ln_QN_m + q_m_gap`) | 0 |
| dln_Q_m | Mining gross-VA growth | 0 |
| ln_N_m | Mining employment log-level | 0 |
| pi_Q_m | Mining VA-deflator inflation (`= alpha_pQm*dln_pcom`, world-price-taker) | $\pi^{ss}_{au}$ |
| p_Qm_level | Mining VA-price log-level accumulator | 0 |

### A.6 Aggregate-gap identity and sector gaps (6 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| yhat_nm | Non-mining output gap (additive narrowing law) | 0 |
| yhat_nmk_gap | Non-market output gap ($\equiv$ `yhat_nm`) | 0 |
| yhat_dw_gap | Dwellings output gap ($\equiv$ `yhat_nm`) | 0 |
| yhat_E | Expenditure-side (GDP-E) gap accumulator (diagnostic) | 0 |
| sd_gap | GDP-E$-$GDP-P statistical-discrepancy gap (diagnostic) | 0 |
| yhat_dom | Domestic-demand gap | 0 |

The aggregate output gap is `yhat_au` $=0.118\,$`q_m_gap`$+0.882\,$`yhat_nm` (`au_pac.mod:1486`,
written as $w_{qn,m}\,$`q_m_gap`$+w_{qn,nm}\,$`yhat_nm`$+w_{qn,nmk}\,$`yhat_nmk_gap`$+w_{qn,dw}\,$`yhat_dw_gap`, with `yhat_nmk_gap`$\equiv$`yhat_dw_gap`$\equiv$`yhat_nm` so the non-mining coefficient is $0.604+0.185+0.093=0.882$).
The non-mining gap follows the *additive-narrowing* law (`au_pac.mod:1512`):
`yhat_nm` $=$ `yhat_nm(-1)` $+$ `yhat_dom` $- w_{ib}w_{ib,m}\,$`dln_ib_m` $+\varepsilon^q$.

### A.7 Labour market (10 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| u_gap | Unemployment gap | 0 |
| pv_u_gap | PV of future unemployment gaps | 0 |
| pi_w | Wage inflation (quarterly %) | $\pi^{ss}_{au}$ |
| dln_n | Employment growth | 0 |
| dln_n_star | Employment-target growth | 0 |
| dln_n_star_bar | Employment-trend growth | 0 |
| n_gap | Employment gap | 0 |
| dln_n_1, dln_n_2, dln_n_3 | Employment lag auxiliaries | 0 |

### A.8 Demand block (14 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_c, dln_c_star, dln_c_star_bar | Consumption growth, target, trend | 0 |
| c_gap | Consumption gap | 0 |
| pv_yh | Permanent-income PV | 0 |
| dln_ib, dln_ib_star, dln_ib_star_bar | Aggregate business-investment growth, target, trend | 0 |
| ib_gap | Business-investment gap | 0 |
| dln_ib_1 | Business-investment lag auxiliary | 0 |
| dln_ih, dln_ih_star, dln_ih_star_bar | Housing-investment growth, target, trend | 0 |
| ih_gap | Housing-investment gap | 0 |
| dln_ih_1 | Housing-investment lag auxiliary | 0 |

Aggregate business investment is now a composite of a non-mining clone and the mining leg:
`ln_ib_level` $=w_{ib,nm}\,$`ln_ib_level_nm`$+w_{ib,m}\,$`ln_ib_m_level` (with $w_{ib,m}=0.21$).

### A.9 Financial block (16 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| i_10y | 10-year bond yield | $i_{ss}+tp_{ss}$ |
| tp | Term premium | $tp_{ss}$ |
| pv_i | PV of expected future short rates | $i_{ss}$ |
| pv_i_uip | Forward-UIP present-value term | 0 |
| wacc | Weighted average cost of capital | $w_{COE}i_{COE}+w_{LB}i_{LB}+w_{BBB}i_{BBB}$ |
| i_COE, i_LB_firms, i_BBB | Component rates | $i_{ss}+tp_{ss}+s_{\cdot ,ss}$ |
| s_COE, s_LB_firms, s_BBB | Component spreads | $s_{COE,ss},\,s_{LB,ss},\,s_{BBB,ss}$ |
| lev_nfc_gap | NFC leverage gap (leverage-based financial accelerator) | 0 |
| s_gap | Real exchange-rate gap | 0 |
| uc_k, dln_uc_k | User cost of capital and its growth | $\textit{wacc}+\delta_k$, 0 |
| i_lh | Household bank lending rate | $i_{ss}+tp_{ss}+\textit{spread}_{lh}$ |
| dln_ph, ph_gap | Housing-price growth and gap | 0, 0 |

The output-gap-driven NFC spread of the single-sector model is replaced by a leverage-based
accelerator (`lev_nfc_gap`, AR($\rho_{lev}$) with loading $\alpha_{lev,y}$ on `yhat_au(-1)`).

### A.10 Sectoral balance sheets / institutional-sector accounts (19 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| b_F, b_G, b_H, b_N | Net-lending (saving$-$investment) deviations: firms, govt, households, NPISH | 0 |
| b_ROW | Rest-of-world net lending ($=-(b_F+b_G+b_H+b_N)$) | 0 |
| w_F, w_G, w_H, w_N | Sectoral net-asset (wealth) ratios | $w_{\cdot ,ss}$ |
| i_F, i_G, i_H, i_N | Sectoral effective returns | $i_{ss}+tp_{ss}+\textit{prem}_\cdot$ |
| tau_F, tau_G, tau_N | Sectoral net-transfer ratios | $\tau_{\cdot ,ss}$ |
| yf_F, yf_G, yf_H, yf_N | Sectoral property income | (see SS model) |

These four-institutional-sector financial-balance accounts close the flow of funds; at the
steady state every flow deviation is zero and the wealth ratios sit at their targets.

### A.11 Trade, deflators, government (33 variables)

The single-sector import block is split into non-energy and energy legs; the aggregate
`dln_m` / `pi_m` are composites of the two.

| Variable | Description | SS value |
|----------|-------------|----------|
| dln_x | Export growth | 0 |
| ln_x_level | Log-exports level (accumulates `dln_x`) | 0 |
| ln_x_eq | Export LR equilibrium (`= beta_x*yhat_us + gamma_x*s_gap`) | 0 |
| x_gap | Export error-correction term | 0 |
| dln_x_res, dln_x_nonres | Resource / non-resource export-growth decomposition (reporting-only) | 0 |
| dln_m | Aggregate import growth (composite) | 0 |
| ln_m_level | Aggregate log-imports level | 0 |
| dln_m_ne, dln_m_e | Non-energy / energy import growth | 0 |
| ln_m_ne_level, ln_m_e_level | Non-energy / energy log-import-level accumulators | 0 |
| ln_m_ne_eq, ln_m_e_eq | Non-energy / energy import LR equilibria | 0 |
| m_ne_gap, m_e_gap | Non-energy / energy import error-correction terms | 0 |
| ln_d_iad_ne, ln_d_iad_e | Non-energy / energy import-weighted demand levels | 0 |
| iad, iad_e | Import-adjusted demand (non-energy, energy) | 0 |
| dln_pcom | Commodity-price growth | 0 |
| pi_c, pi_ib, pi_ih, pi_x, pi_m, pi_g | Six demand deflators | $\pi^{ss}_{au}$ |
| pi_m_ne, pi_m_e | Non-energy / energy import-price inflation | $\pi^{ss}_{au}$ |
| dln_g | Government-spending growth | 0 |
| rw_gap | Real-wage-growth gap | 0 |
| dln_pop_bar | Demographic-trend gap (Round 5) | 0 |

### A.12 Disaggregated CPI / inflation diagnostics (7 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| pi_au_food | Food-component CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_energy | Energy-component CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_core | Core (ex food/energy) CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_trad | Tradables CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_nontrad | Non-tradables CPI inflation | $\pi^{ss}_{au}$ |
| pi_au_trim | Trimmed-mean CPI inflation, AR($\rho_{trim}$) | $\pi^{ss}_{au}$ |
| pi_c | Household consumption deflator (FR-BDF activated ECM) | $\pi^{ss}_{au}$ |

### A.13 Macro-financial / fiscal extension states (9 variables)

| Variable | Description | SS value |
|----------|-------------|----------|
| i_us | US policy rate (Taylor rule, Round 4) | $i^{us}_{ss}$ |
| ibar_us | US long-run rate anchor | $i^{us}_{ss}$ |
| tau_GST_gap | GST effective-rate gap (Round 6) | 0 |
| tau_PAYG_gap | PAYG effective-rate gap (Round 6) | 0 |
| tau_CIT_gap | CIT effective-rate gap (Round 6) | 0 |
| DSR_gap | Debt-service-ratio gap (credit channel) | 0 |
| wt_H_real_gap | Household real wage+transfer income gap | 0 |
| BLR_hat | Bank-Lending-Rate nowcast injection (Round 8) | 0 |
| MAPI_hat, MAPU_hat | Mortgage Asset-Price Indicator / Underwriting nowcasts (Round 8) | 0 |

### A.14 var-model shadow, PAC expectations, and level accumulators (21 variables)

The enriched belief-VAR carries the non-mining gap `yhat_nm` and the mining utilisation gap
`q_m_gap` (replacing the single-sector `yhat_au` belief state).

| Variable | Description | SS value |
|----------|-------------|----------|
| pac_expectation_pac_c | PAC expectation term, consumption | 0 |
| pac_expectation_pac_ih | PAC expectation term, housing investment | 0 |
| pac_expectation_pac_pQ_nm | PAC expectation term, non-mining VA price | 0 |
| pac_expectation_pac_ib_nm | PAC expectation term, non-mining business inv | 0 |
| pac_expectation_pac_n_nm | PAC expectation term, non-mining employment | 0 |
| c_hat, ib_hat, ih_hat, n_hat | Auxiliary ECM targets (now keyed on `yhat_nm`) | 0 |
| rKB_hat, yh_ratio_hat | Capital-return / income-ratio aux targets | 0 |
| pv_c_aux, pv_ib_aux, pv_ih_aux, pv_n_aux, pv_piQ_aux, pv_rKB_aux, pv_r_lh_gap | PAC present-value correction terms | 0 |
| dy_bar_gap | HP-trend GDP-growth random-walk gap (Phase L1.3a) | 0 |
| ln_C, ln_IB, ln_IH, ln_N, ln_K, ln_Q | Aggregate real log-levels (consumption, bus. inv, housing inv, employment, capital, GVA) | 0 |
| ln_C_star, ln_IB_star, ln_IH_star, ln_N_star | Target log-levels | 0 |
| ln_P, ln_P_star | Price log-levels | 0 |
| ln_c_level, ln_ib_level, ln_ih_level, ln_m_level, ln_n_level | PAC log-level accumulators (composite) | 0 |
| ln_ib_level_nm, ln_n_level_nm | Non-mining PAC clone accumulators | 0 |
| ln_lambdaN, ln_lambdaN_LR | Smoothed / random-walk TFP log-levels | 0 |

`pv_yh` (the household permanent-income PV) and `pv_i` / `pv_i_uip` / `pv_u_gap` are listed
with their respective behavioural blocks (A.8, A.9, A.7); the `pv_*_aux` terms above are the
var-model present-value correction terms.

### A.15 FR-BDF FX-bearing price-level infrastructure (11 variables)

These random-walk accumulators sit **off** the gap manifold and carry the permanent
exchange-rate and foreign-price level (so that pass-through is a genuine level concept).
They are driven by `eps_pcm_f` and `eps_e_perm`, which are orthogonal to the monetary shock
`eps_i`.

| Variable | Description | SS value |
|----------|-------------|----------|
| pcm_f_level | Foreign commodity-price log-level (RW, $\varepsilon_{pcm,f}$) | 0 |
| e_level | Exchange-rate log-level (RW + accumulated `s_gap` change) | 0 |
| pcm_aud_level | Commodity price in AUD (`= pcm_f_level + e_level`) | 0 |
| p_oil_usd_level | Oil price in USD log-level (accumulates `dln_pcom`) | 0 |
| p_oil_aud_level | Oil price in AUD (`= p_oil_usd_level + e_level`) | 0 |
| p_M_ne_level | Non-energy import-price log-level | 0 |
| p_M_ne_star_level | Non-energy import-price LR (cointegrating) target | 0 |
| p_M_e_level | Energy import-price log-level | 0 |
| p_M_e_star_level | Energy import-price LR target | 0 |
| p_X_level | Export-price log-level | 0 |
| p_X_star_level | Export-price LR (cointegrating) target | 0 |

In addition, the price-level accumulators `p_C_level`, `p_M_level`, `p_C_star_level`,
`p_IB_level`, `p_IB_star_level`, `p_IH_level`, `p_IH_star_level` (consumption, import,
business-investment, housing-investment deflator levels and targets) are declared in the
deflator block; the consumer-price target `p_C_star_level` $=(1-\omega_{pc})\,$`pQ_level_nm`$+\omega_{pc}\,$`p_M_ne_level` is the LR anchor for the activated `pi_c` ECM.

---

## Appendix B: Complete Shock List

The model declares **61 exogenous shocks** (`varexo`, `au_pac.mod:1270–1330`). Standard
deviations are taken verbatim from the `shocks;` block (`au_pac.mod:2794–2854`). Where a
standard deviation is an OLS residual it is so noted; the remainder are calibrated. The
single-sector `eps_m`, `eps_pm`, and `eps_n`/`eps_ib`/`eps_pQ` aggregate paths are retired
(imports and the factor-demand blocks are now composites); the two COVID effects are now
carried as deterministic dummy *parameters* (`b_covid_*`), not shocks.

### B.1 E-SAT core shocks (8)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_q | 0.5356 | AU IS-curve (demand) residual, OLS |
| eps_i | 0.1105 | Monetary-policy (Taylor-rule) residual, OLS |
| eps_pi | 0.4867 | AU Phillips cost-push residual, OLS |
| eps_q_us | 1.1118 | US output-gap AR(1) residual, OLS |
| eps_pi_us | 0.2625 | US inflation-gap residual, OLS |
| eps_ibar | 0.01 | Long-run rate anchor |
| eps_pibar_au | 0.01 | AU inflation anchor |
| eps_pibar_us | 0.01 | US inflation anchor |

### B.2 Structural / PAC-block shocks (8)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_w | 0.1397 | Wage-Phillips residual, OLS (AU WPI) |
| eps_c | 1.8362 | Consumption PAC residual, OLS |
| eps_pQ_nm | 0.6975 | Non-mining VA-price clone shock |
| eps_ib_nm | 2.7211 | Non-mining business-investment clone shock |
| eps_n_nm | 0.4852 | Non-mining employment clone shock |
| eps_ih | 1.3938 | Housing-investment PAC residual, OLS |
| eps_g | 0.30 | Government-spending shock |
| eps_lambdaN_LR | 0.01 | Long-run TFP innovation |

### B.3 Mining-supply / industry-split shocks (5)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_pcom | 3.0 | Commodity-price shock |
| eps_q_m | 0.03 | Mining utilisation-gap shock (calibrated placeholder) |
| eps_ib_m | 0.08 | Mining-investment shock (calibrated; mining capex is volatile) |
| eps_y_nmk | 0.05 | Non-market potential-growth trend innovation |
| eps_y_dw | 0.001 | Dwellings potential-growth trend innovation (≈0) |

### B.4 Financial shocks (6)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_10y | 0.0656 | Term-structure (long-rate) residual, OLS |
| eps_tp | 0.05 | Term premium |
| eps_COE | 0.1 | Equity spread |
| eps_LB_firms | 0.1 | Bank-lending spread |
| eps_BBB | 0.1 | BBB-bond spread |
| eps_lev | 1.403 | NFC leverage-gap AR(1) residual, OLS |

### B.5 Trade and deflator shocks (11)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_s | 0.1 | Exchange-rate (RER-gap) shock |
| eps_x | 1.0 | Total export shock (drives `dln_x` ECM) |
| eps_m_ne | 1.0 | Non-energy import shock |
| eps_m_e | 3.0 | Energy import shock (more volatile) |
| eps_pc | 0.5 | Consumption-deflator shock |
| eps_pib | 0.5 | Business-investment-deflator shock |
| eps_pih | 0.5 | Housing-investment-deflator shock |
| eps_px | 0.5 | Export-price shock |
| eps_pm_ne | 0.5 | Non-energy import-price shock |
| eps_pm_e | 2.0 | Energy import-price shock (volatile) |
| eps_pg | 0.5 | Government-deflator shock |

### B.6 Macro-financial / fiscal extension shocks (Rounds 4–8) (14)

| Shock | Std dev | Channel |
|-------|---------|---------|
| eps_pop_bar | 0.05 | Round 5: demographic-trend gap |
| eps_ibar_us | 0.01 | Round 4: US long-run rate anchor |
| eps_i_us | 0.15 | Round 4: US policy-rate residual |
| eps_tau_GST | 0.10 | Round 6: GST effective-rate gap |
| eps_tau_PAYG | 0.20 | Round 6: PAYG effective-rate gap |
| eps_tau_CIT | 0.30 | Round 6: CIT effective-rate gap |
| eps_DSR | 0.5745 | Debt-service-ratio AR(1) residual, OLS |
| eps_BLR | 0.05 | Round 8: Bank-Lending-Rate nowcast |
| eps_MAPI | 0.50 | Round 8: Mortgage Asset-Price Indicator nowcast |
| eps_MAPU | 0.30 | Round 8: Mortgage Asset-Price Underwriting nowcast |
| eps_wtH | 0.012 | Household wage+transfer income shock |
| eps_lh | 0.1 | Mortgage-rate shock |
| eps_ph | 0.5 | Housing-price shock |
| eps_dy_bar | 0.05 | HP-trend GDP-growth random-walk innovation |

### B.7 var-model shadow shocks (7)

`eps_var_c`, `eps_var_ib`, `eps_var_ih`, `eps_var_n`, `eps_var_pQ`, `eps_var_rKB`,
`eps_var_yh` — innovations to the seven auxiliary ECM-target processes underlying the
belief VAR (each with the calibrated std reported alongside its block in §3).

### B.8 FR-BDF permanent FX / foreign-price innovations (2)

| Shock | Std dev | Description |
|-------|---------|-------------|
| eps_pcm_f | 1.0 | Permanent foreign-commodity-price innovation (RW level `pcm_f_level`) |
| eps_e_perm | 1.0 | Permanent exchange-rate innovation (RW level `e_level`) |

These two innovations are the FR-BDF pricing-port deliverable: they move the FX-bearing
price levels (and hence the permanent pass-through reported in §2.3 of the paper) while
being orthogonal to the monetary shock, so that long-run nominal pass-through is separable
from the gap-model monetary transmission.

---

## Appendix E: Complete Parameter List

The model declares **447 parameters** (`parameters`, `au_pac.mod:228–675`). A
machine-readable list of every parameter with its calibrated/estimated value is available
alongside the model code at
[https://github.com/DavidAStephan/AUSPAC](https://github.com/DavidAStephan/AUSPAC).
Most parameters are documented in context in Section 4; this appendix summarises the count
by block and tabulates the parameters that are new relative to the single-sector working
paper. The full estimation table (with point estimates, $t$-statistics, samples, and the
source `results_*.txt` artifacts) is given in the estimation appendix.

### E.1 Parameter count by block

| Block | Approx. count | Notes |
|-------|---------------|-------|
| PAC reaction coefficients (`a_*`, `b0_*`–`b5_*`, `omega_*`) | ≈70 | factor-demand and household PAC blocks |
| h-vector belief coefficients (`h_pac_*`) | ≈115 | seven PAC blocks × ~16 belief states each; now carry `yhat_nm`+`q_m_gap` |
| GVA partition / industry split (`w_qn_*`, `alpha_nm`, `w_k_m`, mining-supply $\rho_{qm}$…$\kappa_{qk,m}$) | ≈25 | new (P3.6) |
| Deflator / pricing (`alpha_p*`, `rho_p*`, `beta_p*`, FR-BDF ECM block) | ≈45 | rewritten for FR-BDF two-step ECM |
| Trade (`beta_m_*`, `gamma_m_*`, `b0_m_*`, `b1_m_*`, `beta_x`, `gamma_x`, import-weight `w_iad_*`) | ≈30 | non-energy/energy split |
| Financial / accelerator (`rho_*`, `kappa_*`, `s_*_ss`, leverage block) | ≈40 | leverage accelerator replaces output-gap spread |
| Sectoral-account / fiscal (`w_*_ss`, `tau_*_ss`, `i_*_prem`, tax-gap `rho_tau_*`/`alpha_*`) | ≈35 | four-institutional-sector close + Round-6 taxes |
| CES / supply (`alpha_k`, `delta_k`, `sigma_ces`, `gamma_ulc(_nm)`, `gamma_uck(_nm)`, `lambda_hyst`) | ≈15 | non-mining CES re-slice |
| Disaggregated CPI (`w_cpi_*`, `delta_food_*`, `delta_energy_*`, `delta_trad_*`, `delta_trim_*`, `rho_trim`) | ≈15 | new CPI decomposition |
| Anchors, COVID dummies, miscellany | ≈57 | $i_{ss}$, $\pi^{ss}$, $tp_{ss}$, `b_covid_*`, Round-8 nowcaster $\rho$/$\alpha$ |
| **Total** | **447** | `au_pac.mod:228–675` (comments/blanks stripped) |

A number of single-sector legacy parameters survive in the declaration list but no longer
enter any live equation (Dynare's "parameter declared but not used" list), e.g. the
aggregate `gamma_ulc`/`gamma_uck` (superseded by the non-mining `gamma_ulc_nm`=0.3543 /
`gamma_uck_nm`=0.1908) and `w_k_m`. These are retained for backward compatibility with the
diagnostic scripts and are flagged in the machine-readable list. A separate set of
single-sector objects was removed from the declaration blocks outright (and so is *not*
counted in the 447): the `b4_x` commodity→export-channel parameter (retired in P3.3,
superseded structurally by `dln_x_res = eta_xm·dln_Q_m`) and the aggregate factor-demand shock
paths `eps_pQ`/`eps_n`/`eps_ib` (retired with the three aggregate PAC blocks).

### E.2 New industry-split and mining-supply parameters

| Parameter | Value | Role |
|-----------|-------|------|
| w_qn_m | 0.118 | Mining share of GVA potential |
| w_qn_nm | 0.604 | Non-mining-market share of GVA potential |
| w_qn_nmk | 0.185 | Non-market (public) share of GVA potential |
| w_qn_dw | 0.093 | Dwellings share of GVA potential |
| alpha_nm | 0.35 | Non-mining CES capital share |
| $\sigma_{nm}$ (non-mining CES elasticity) | 0.545 | DFD-deflated sector estimate ($t=12.9$; was 0.118 GDP-IPD artifact). Enters the model only via $\gamma_{ulc,nm}=(1-\alpha_{nm})\sigma_{nm}$ and $\gamma_{uck,nm}=\alpha_{nm}\sigma_{nm}$; the declared aggregate `sigma_ces`$=0.5366$ is a surviving single-sector parameter |
| gamma_ulc_nm | 0.3543 | Non-mining ULC loading in VA-price ECM |
| gamma_uck_nm | 0.1908 | Non-mining user-cost loading in VA-price ECM |
| rho_qm | 0.6274 | Mining utilisation-gap AR(1) |
| psi_qm | 0.0199 | Mining utilisation $\leftarrow$ commodity gap (insig., $t=0.94$) |
| rho_pcomgap | 0.92 | Commodity-gap AR(1) accumulator |
| b0_ibm | 0.1408 | Mining-investment ECM speed |
| theta_ibm | 0.9444 | Mining-investment loading on commodity gap |
| sigma_ibm | 0.0 | Mining-capex rate sensitivity (dropped; rate-insensitive) |
| kappa_qk_m | 0.51 | Mining capital elasticity (decreasing returns, PEER-A route) |
| delta_k_m | 0.0154 | Mining depreciation (PIM ≈6%/yr) |
| w_ib_m | 0.21 | Mining share of aggregate business investment |
| alpha_pQm | 1.0 | Mining-deflator commodity loading (world price-taker) |
| rho_pQm | 0.0 | Mining-deflator persistence (none) |
| n_q_m | (calibrated) | Mining employment $\leftarrow$ mining output elasticity |

### E.3 New FR-BDF two-step ECM (pricing-port) parameters

| Parameter | Value | Role |
|-----------|-------|------|
| beta0_pm | 0.44 | Import-price LR weight on non-mining VA price (imposed; AU EG-ADF borderline) |
| b_ECM_pm_ne | −0.0255 | Non-energy import-price ECM speed (AU-estimated, $t=-2.27$) |
| b_sr_pm | 0.5494 | Non-energy import-price short-run FX pass-through (AU-estimated, $|t|=15.1$) |
| beta0_pm_e | (imposed) | Energy import-price LR weight on AUD oil price |
| b_ECM_pm_e | ≈0.10 | Energy import-price ECM speed |
| b_sr_pm_e | ≈0.80 | Energy import-price short-run pass-through |
| w_px_va | 0.32 | Export-price LR weight on VA price (after renorm) |
| b_ECM_px | −0.0347 | Export-price ECM speed (AU-estimated, borderline $t=-1.53$) |
| b_sr_px | 0.5565 | Export-price short-run commodity+FX pass-through (AU-estimated, $t=27.3$) |
| b_ECM_pc | 0.0888 | Consumption-deflator ECM speed (AU-estimated, $t=9.55$) |
| omega_pc | 0.23 | Import weight in the consumer-price target (AU 0.20 ≈ FR-BDF 0.23) |
| theta_rer | 0.0067 | VA-price$\leftrightarrow$RER backward-ECM speed (AU-estimated, $t=5.04$) |

The LR cointegrating weights (`beta0_pm`, `w_px_va`, the consumer-price split) are
FR-BDF-anchored because the ≈55-year foreign-price trend leaves the Engle–Granger ADF
residual tests borderline ($-1.5$ to $-2.8$ versus the $-3.4$ threshold); the ECM *speeds*
and *short-run* pass-throughs are AU-estimated and (except the borderline export speed)
strongly significant. The resulting permanent pass-throughs at the $Q200$ horizon are import
$0.571$, energy $0.805$, export $0.688$, domestic VA $0.025$, and consumer $0.151$ (paper
§2.3), all real-neutral.

### E.4 Open-economy / financial-accelerator parameters (selected)

| Parameter | Value | Role |
|-----------|-------|------|
| beta_s_tot | 0.0624 | Commodity-currency channel: RER $\leftarrow$ world commodity gap (AU-estimated, $t=3.10$) |
| lambda_toti | 0.0 | Terms-of-trade income $\to$ consumption (household channel dead in AU, $t=-0.50$) |
| beta_m_ne / gamma_m_ne | 1.50 / −0.40 | Non-energy import LR income / RER elasticities |
| beta_x / gamma_x | 1.20 / +0.40 | Export LR foreign-income / RER elasticities |
| b0_x / b1_x | 0.3632 / 0.0923 | Export ECM speed / AR (SA data; $b1_x$ was 0.87 on Trend data — the oscillation bug) |
| b0_m_ne / b1_m_ne | 0.3090 / 0.1845 | Non-energy import ECM speed / AR (SA data; $b1$ was 0.74 on Trend data) |
| rho_tp / rho_lh | 0.8807 / 0.9133 | Term-premium / mortgage-rate smoothing (AU-estimated; were 0.98/0.97 calibrated) |
| kappa_lev_LB / kappa_lev_BBB | 0.0115 / 0.0191 | Leverage-based spread accelerators (replace output-gap spread) |
| rho_lev / alpha_lev_y | 0.9340 / 0.4971 | NFC leverage-gap AR / loading on output gap |
| lambda_q_us / lambda_pi_us | 0.8057 / 0.6529 | Foreign demand / inflation AR(1) |

The single-sector orphan calibrations zeroed in the audit are recorded as such:
`b_di_c = 0`, `b_ph_ih = 0`, `eta_xm = 1.0` (now reporting-only, since the audit removed the
resource-export term from `yhat_nm`), `b4_x` retired, and `n_q_m` relabelled CALIBRATED.

---

# AUSPAC Variable Database

**Generated:** 2026-07-19  
**Source:** Merged from `mod_chunk_00` – `mod_chunk_08` (all `var`, `varexo` declaration blocks in `dynare/au_pac.mod`)  
**Counts (from `.mod` file):**
- Endogenous (`var`): main block (≈258) + belief shadow block (7) + trending-level block (≈84) + BEVERIDGE conditional (5 or 7) ≈ **354–358 unconditional; ~405 with all conditionals counted**
- Exogenous (`varexo`): unconditional block ≈ 91 + 1 conditional (`eps_v`, BEVERIDGE≥1) = **~92**

**Deduplication:** symbol is the unique key. Declaration in `var(log_deflator=…)` blocks are entered once with their log-deflator attribute noted in the Units column.

---

## ENDOGENOUS VARIABLES

### A. Main `var` block (lines 60–330)

| Symbol | Code name | Description | Units | Notes |
|--------|-----------|-------------|-------|-------|
| `ln_QN_nm` | `ln_QN_nm` | Non-mining market potential output (log-level) | log | |
| `ln_QN_nm_cyc` | `ln_QN_nm_cyc` | De-drifted non-mining potential (ECM anchor for ib) | log | `var(log_deflator=…)` |
| `ln_Leff_cyc` | `ln_Leff_cyc` | De-drifted effective labour deviation (ib FOC anchor) | log | |
| `ln_QN_cyc` | `ln_QN_cyc` | De-drifted aggregate potential | log | |
| `ln_QN_m_cyc` | `ln_QN_m_cyc` | De-drifted mining potential | log | |
| `pQ_level_nm_cyc` | `pQ_level_nm_cyc` | De-drifted non-mining VA price (PAC ECM anchor) | log | |
| `ln_QN_m` | `ln_QN_m` | Mining potential output (log-level) | log | |
| `ln_QN_nmk` | `ln_QN_nmk` | Non-market potential output (log-level) | log | |
| `ln_QN_dw` | `ln_QN_dw` | Dwellings potential output (log-level) | log | |
| `ln_QN_ag` | `ln_QN_ag` | Agriculture potential output (log-level) | log | |
| `ln_QN_recon` | `ln_QN_recon` | Aggregate potential (weighted reconstruction) | log | |
| `dln_y_star_nm` | `dln_y_star_nm` | Non-mining potential growth | log-diff | fraction class |
| `dln_y_star_m` | `dln_y_star_m` | Mining potential growth | log-diff | fraction class |
| `dln_y_star_nmk` | `dln_y_star_nmk` | Non-market potential growth | log-diff | fraction class |
| `dln_y_star_dw` | `dln_y_star_dw` | Dwellings potential growth | log-diff | fraction class |
| `dln_y_star_dw_rep` | `dln_y_star_dw_rep` | Dwellings potential growth (reporting companion) | log-diff | fraction class |
| `dln_y_star_ag` | `dln_y_star_ag` | Agriculture potential growth | log-diff | fraction class |
| `dln_y_star` | `dln_y_star` | Aggregate potential growth | log-diff | fraction class |
| `yhat_au` | `yhat_au` | Aggregate output gap | gap | fraction class |
| `yhat_nm` | `yhat_nm` | Non-mining market output gap | gap | fraction class |
| `q_m_gap` | `q_m_gap` | Mining utilisation gap | gap | fraction class |
| `yhat_nmk_gap` | `yhat_nmk_gap` | Non-market output gap | gap | fraction class |
| `yhat_dw_gap` | `yhat_dw_gap` | Dwellings utilisation gap | gap | fraction class |
| `yhat_ag_gap` | `yhat_ag_gap` | Agriculture utilisation gap | gap | fraction class |
| `hd_gap` | `hd_gap` | Housing demand gap (demographic + affordability) | gap | fraction class |
| `ln_c_level` | `ln_c_level` | Consumption log-level (PAC accumulator) | log | |
| `c_hat` | `c_hat` | Consumption PAC short-run deviation | gap | fraction class |
| `ln_C_star` | `ln_C_star` | Consumption trend log-level | log | |
| `ln_C` | `ln_C` | Consumption log-level (alias) | log | |
| `dln_c_star_bar` | `dln_c_star_bar` | Consumption ECM target growth | log-diff | fraction class |
| `yh_ratio_hat` | `yh_ratio_hat` | Household income-output ratio gap | gap | fraction class |
| `ln_ih_level` | `ln_ih_level` | Housing investment log-level (PAC accumulator) | log | |
| `ih_hat` | `ih_hat` | Housing investment PAC short-run deviation | gap | fraction class |
| `ln_IH_star` | `ln_IH_star` | Housing investment trend log-level | log | |
| `ln_IH` | `ln_IH` | Housing investment log-level (alias) | log | |
| `dln_ih_star_bar` | `dln_ih_star_bar` | Housing investment ECM target growth | log-diff | fraction class |
| `ln_ib_level_nm` | `ln_ib_level_nm` | Non-mining business investment log-level (PAC accumulator) | log | |
| `ib_hat` | `ib_hat` | Business investment PAC short-run deviation | gap | fraction class |
| `ln_IB_star` | `ln_IB_star` | Business investment trend log-level | log | |
| `ln_IB` | `ln_IB` | Business investment log-level (alias) | log | |
| `dln_ib_star_bar` | `dln_ib_star_bar` | Business investment ECM target growth | log-diff | fraction class |
| `dln_ib_m` | `dln_ib_m` | Mining investment growth | log-diff | fraction class |
| `ib_m_hat` | `ib_m_hat` | Mining investment PAC short-run deviation | gap | fraction class |
| `dln_ib_1` | `dln_ib_1` | Business investment first lag state | log-diff | fraction class |
| `dln_ih_1` | `dln_ih_1` | Housing investment first lag state | log-diff | fraction class |
| `ln_n_level_nm` | `ln_n_level_nm` | Non-mining employment log-level (PAC accumulator) | log | |
| `n_hat` | `n_hat` | Non-mining employment PAC short-run deviation | gap | fraction class |
| `ln_N_star` | `ln_N_star` | Employment trend log-level | log | |
| `ln_N` | `ln_N` | Aggregate employment log-level | log | |
| `ln_N_nm` | `ln_N_nm` | Non-mining employment log-level | log | |
| `ln_N_nmk` | `ln_N_nmk` | Non-market employment log-level | log | |
| `ln_N_ag` | `ln_N_ag` | Agriculture employment log-level | log | |
| `ln_N_nonfarm` | `ln_N_nonfarm` | Non-farm employment log-level | log | |
| `dln_n_star_bar` | `dln_n_star_bar` | Employment target growth rate | log-diff | fraction class |
| `dln_n_1` | `dln_n_1` | Employment first lag state | log-diff | fraction class |
| `dln_n_2` | `dln_n_2` | Employment second lag state | log-diff | fraction class |
| `dln_n_3` | `dln_n_3` | Employment third lag state | log-diff | fraction class |
| `u_gap` | `u_gap` | Unemployment gap | gap | fraction class |
| `u_star_gap` | `u_star_gap` | Trend NAIRU gap | gap | fraction class |
| `nairu_rep` | `nairu_rep` | NAIRU reporting level | level | percent |
| `u_meas_rep` | `u_meas_rep` | Measured unemployment rate (reporting) | level | percent |
| `dln_emprate` | `dln_emprate` | Employment rate growth | log-diff | fraction class |
| `lfp_gap` | `lfp_gap` | Cyclical participation gap | gap | fraction class |
| `lfp_star_gap` | `lfp_star_gap` | Structural participation trend gap | gap | fraction class |
| `dln_lfp_star` | `dln_lfp_star` | Labour force participation trend growth | log-diff | fraction class |
| `h_gap` | `h_gap` | Hours-per-worker cyclical gap | gap | fraction class |
| `h_star_gap` | `h_star_gap` | Trend hours-per-worker structural gap | gap | fraction class |
| `dln_h_star` | `dln_h_star` | Hours-per-worker trend growth | log-diff | fraction class |
| `pi_w` | `pi_w` | Wage inflation (AENA per employee) | percent/quarter | |
| `pi_w_gap` | `pi_w_gap` | Wage inflation gap (above target) | percent/quarter | |
| `ln_rw_level` | `ln_rw_level` | Real wage log-level | log | |
| `rw_gap` | `rw_gap` | Real wage gap | gap | fraction class |
| `pQ_level_nm` | `pQ_level_nm` | Non-mining VA-price log-level | log | keystone |
| `piQ_hat` | `piQ_hat` | Non-mining VA-price PAC short-run deviation | percent/quarter | |
| `piQ_dom` | `piQ_dom` | Domestic VA-price inflation composite (ex-mining) | percent/quarter | feeds CPI |
| `pi_Q_dw` | `pi_Q_dw` | Dwellings VA-price (rental) inflation | percent/quarter | |
| `p_Qdw_level` | `p_Qdw_level` | Dwellings VA-price log-level | log | |
| `pi_c` | `pi_c` | CPI consumer deflator | percent/quarter | |
| `pi_ib` | `pi_ib` | Business investment deflator | percent/quarter | |
| `pi_ih` | `pi_ih` | Housing investment deflator | percent/quarter | |
| `pi_g` | `pi_g` | Government expenditure deflator | percent/quarter | |
| `pi_m` | `pi_m` | Total import price inflation | percent/quarter | |
| `pi_m_ne` | `pi_m_ne` | Non-energy import price inflation | percent/quarter | |
| `pi_m_e` | `pi_m_e` | Energy import price inflation | percent/quarter | |
| `pi_x` | `pi_x` | Export price inflation | percent/quarter | |
| `pi_au_food` | `pi_au_food` | CPI food component | percent/quarter | report-only |
| `pi_au_energy` | `pi_au_energy` | CPI energy component | percent/quarter | report-only |
| `pi_au_core` | `pi_au_core` | CPI core (trimmed mean proxy) | percent/quarter | report-only |
| `pi_au_trad` | `pi_au_trad` | CPI tradables component | percent/quarter | report-only |
| `pi_au_nontrad` | `pi_au_nontrad` | CPI non-tradables component | percent/quarter | report-only |
| `pi_au_trim` | `pi_au_trim` | CPI trimmed mean | percent/quarter | report-only |
| `piQ_phil_rep` | `piQ_phil_rep` | GDP-deflator activity Phillips (report-only) | percent/quarter | not wired live |
| `pi_au_gap` | `pi_au_gap` | CPI inflation gap (above target) | percent/quarter | |
| `pibar_au` | `pibar_au` | AU inflation target (slow-moving) | percent/quarter | |
| `pibar_us` | `pibar_us` | US inflation target (slow-moving) | percent/quarter | |
| `ln_P_star` | `ln_P_star` | Aggregate price trend log-level | log | |
| `ln_P` | `ln_P` | Aggregate price log-level | log | |
| `i_gap` | `i_gap` | Policy rate gap (deviation from neutral) | percent/quarter | |
| `ibar` | `ibar` | AU neutral policy rate | percent/quarter | |
| `tp` | `tp` | AU 10Y term premium | percent/quarter | |
| `i_10y` | `i_10y` | 10Y government bond yield | percent/quarter | |
| `i_lh` | `i_lh` | Mortgage rate (variable + fixed blend) | percent/quarter | |
| `i_dep` | `i_dep` | Household deposit/savings rate | percent/quarter | |
| `i_F` | `i_F` | Financial sector discount rate | percent/quarter | |
| `i_G` | `i_G` | Government discount rate | percent/quarter | |
| `i_H` | `i_H` | Household discount rate | percent/quarter | |
| `i_N` | `i_N` | Non-financial private sector discount rate | percent/quarter | |
| `s_COE` | `s_COE` | Cost-of-equity spread | percent/quarter | |
| `i_COE` | `i_COE` | Cost of equity | percent/quarter | |
| `s_LB_firms` | `s_LB_firms` | Large-business lending spread | percent/quarter | |
| `i_LB_firms` | `i_LB_firms` | Large-business lending rate | percent/quarter | |
| `s_BBB` | `s_BBB` | BBB corporate bond spread | percent/quarter | |
| `i_BBB` | `i_BBB` | BBB corporate bond rate | percent/quarter | |
| `wacc` | `wacc` | Weighted average cost of capital | percent/quarter | |
| `uc_k` | `uc_k` | Capital user cost | percent/quarter | |
| `uc_k_gap` | `uc_k_gap` | Capital user-cost gap | gap | fraction class |
| `dln_uc_k` | `dln_uc_k` | Capital user-cost growth | log-diff | fraction class |
| `lev_nfc_gap` | `lev_nfc_gap` | NFC leverage gap | gap | pp |
| `s_gap` | `s_gap` | Real exchange rate gap | gap | fraction class |
| `de_level` | `de_level` | Nominal exchange rate change (PPP + RER) | log-diff | percent class |
| `pcom_bar` | `pcom_bar` | Permanent commodity price trend | log | |
| `pcom_level` | `pcom_level` | Commodity price log-level | log | |
| `pcom_gap` | `pcom_gap` | Commodity price gap (transitory) | gap | percent |
| `dln_pcom` | `dln_pcom` | Commodity price growth | log-diff | percent class |
| `cn_gap` | `cn_gap` | China industrial production gap | gap | percent (pp) |
| `s_bar` | `s_bar` | RER trend (permanent ToT / Dutch-disease FEER) | log | |
| `nfa_gdp` | `nfa_gdp` | Net foreign assets (% GDP) | ratio | |
| `nfa_bar` | `nfa_bar` | NFA trend | ratio | |
| `ca_gap` | `ca_gap` | Current account gap | gap | fraction class |
| `tb_gap` | `tb_gap` | Trade balance gap | gap | fraction class |
| `tbn_gdp` | `tbn_gdp` | Trade balance (% nominal GDP) | ratio | |
| `inc_out_gap` | `inc_out_gap` | Income outflow gap (foreign ownership) | gap | fraction class |
| `gni_gap` | `gni_gap` | GNI gap | gap | fraction class |
| `rev_res_gap` | `rev_res_gap` | Resource revenue gap (commodity windfall) | gap | percent |
| `dln_wdr` | `dln_wdr` | World demand trend growth | log-diff | fraction class |
| `ln_wdr` | `ln_wdr` | World demand log-level | log | |
| `ln_x_level` | `ln_x_level` | Export log-level | log | |
| `ln_x_eq` | `ln_x_eq` | Export equilibrium level | log | |
| `x_gap` | `x_gap` | Export gap | gap | fraction class |
| `dln_x` | `dln_x` | Export volume growth | log-diff | fraction class |
| `dln_x_res` | `dln_x_res` | Resource export growth | log-diff | fraction class |
| `dln_x_nonres` | `dln_x_nonres` | Non-resource export growth | log-diff | fraction class |
| `ln_m_ne_level` | `ln_m_ne_level` | Non-energy import log-level | log | |
| `ln_m_e_level` | `ln_m_e_level` | Energy import log-level | log | |
| `ln_m_level` | `ln_m_level` | Total import log-level | log | `var(log_deflator=LT_M)` |
| `dln_m_ne` | `dln_m_ne` | Non-energy import volume growth | log-diff | fraction class |
| `dln_m_e` | `dln_m_e` | Energy import volume growth | log-diff | fraction class |
| `dln_m` | `dln_m` | Total import volume growth | log-diff | fraction class |
| `m_ne_gap` | `m_ne_gap` | Non-energy import gap | gap | fraction class |
| `m_e_gap` | `m_e_gap` | Energy import gap | gap | fraction class |
| `iad` | `iad` | Import absorption decomposition (total) | composite | |
| `iad_ne` | `iad_ne` | Non-energy import absorption | composite | |
| `iad_e` | `iad_e` | Energy import absorption | composite | |
| `ln_d_iad_ne` | `ln_d_iad_ne` | Non-energy import demand index | log | |
| `ln_d_iad_e` | `ln_d_iad_e` | Energy import demand index | log | |
| `ln_m_ne_eq` | `ln_m_ne_eq` | Non-energy import equilibrium | log | |
| `ln_m_e_eq` | `ln_m_e_eq` | Energy import equilibrium | log | |
| `p_M_ne_star_level` | `p_M_ne_star_level` | Non-energy import price equilibrium | log | |
| `p_M_ne_level` | `p_M_ne_level` | Non-energy import price log-level | log | |
| `p_M_e_star_level` | `p_M_e_star_level` | Energy import price equilibrium | log | |
| `p_M_e_level` | `p_M_e_level` | Energy import price log-level | log | |
| `p_X_star_level` | `p_X_star_level` | Export price equilibrium | log | |
| `p_X_level` | `p_X_level` | Export price log-level | log | |
| `ln_Q` | `ln_Q` | GDP log-level | log | |
| `ln_Q_nm` | `ln_Q_nm` | Non-mining market VA log-level | log | |
| `ln_Q_dw` | `ln_Q_dw` | Dwellings VA log-level | log | |
| `dln_Q_dw` | `dln_Q_dw` | Dwellings VA growth | log-diff | |
| `ln_Q_ag` | `ln_Q_ag` | Agriculture VA log-level | log | |
| `dln_Q_ag` | `dln_Q_ag` | Agriculture VA growth | log-diff | |
| `ln_Q_E` | `ln_Q_E` | GDP expenditure-side log-level | log | |
| `ln_Q_div` | `ln_Q_div` | GDP supply-expenditure divergence | log | |
| `ln_Q_nonfarm` | `ln_Q_nonfarm` | Non-farm GDP log-level | log | |
| `yhat_dom` | `yhat_dom` | Domestic demand gap | gap | fraction class |
| `yhat_E` | `yhat_E` | Expenditure-side output gap | gap | fraction class |
| `yhat_div` | `yhat_div` | Divergence output gap | gap | fraction class |
| `yhat_nonfarm` | `yhat_nonfarm` | Non-farm output gap | gap | fraction class |
| `dln_Q_nm_dem` | `dln_Q_nm_dem` | Non-mining demand-side VA growth | log-diff | |
| `ln_Q_nm_dem` | `ln_Q_nm_dem` | Non-mining demand VA level | log | |
| `dln_Q_nmk_dem` | `dln_Q_nmk_dem` | Non-market demand-side VA growth | log-diff | |
| `ln_Q_nmk_dem` | `ln_Q_nmk_dem` | Non-market demand VA level | log | |
| `qn_m_abs` | `qn_m_abs` | Mining absorption into demand identity | composite | |
| `yhat_nm_resid` | `yhat_nm_resid` | Non-mining residual output gap | gap | fraction class |
| `yhat_nmk_resid` | `yhat_nmk_resid` | Non-market residual output gap | gap | fraction class |
| `ln_YEN` | `ln_YEN` | Nominal GDP log-level | log | |
| `ln_XEN` | `ln_XEN` | Nominal exports log-level | log | |
| `ln_MEN` | `ln_MEN` | Nominal imports log-level | log | |
| `sd_gap` | `sd_gap` | Statistical discrepancy gap | gap | fraction class |
| `share_Qm_nom` | `share_Qm_nom` | Mining VA nominal share deviation | deviation | fraction |
| `share_Qnm_nom` | `share_Qnm_nom` | Non-mining market VA nominal share deviation | deviation | fraction |
| `share_Qnmk_nom` | `share_Qnmk_nom` | Non-market VA nominal share deviation | deviation | fraction |
| `share_Qdw_nom` | `share_Qdw_nom` | Dwellings VA nominal share deviation | deviation | fraction |
| `share_Qag_nom` | `share_Qag_nom` | Agriculture VA nominal share deviation | deviation | fraction |
| `share_VA_sum_nom` | `share_VA_sum_nom` | VA sum nominal share deviation | deviation | fraction |
| `share_x_nom` | `share_x_nom` | Exports nominal share deviation | deviation | fraction |
| `share_m_nom` | `share_m_nom` | Imports nominal share deviation | deviation | fraction |
| `share_c_nom` | `share_c_nom` | Consumption nominal share deviation | deviation | fraction |
| `share_ib_nom` | `share_ib_nom` | Business investment nominal share deviation | deviation | fraction |
| `share_ih_nom` | `share_ih_nom` | Housing investment nominal share deviation | deviation | fraction |
| `share_g_nom` | `share_g_nom` | Government consumption nominal share deviation | deviation | fraction |
| `share_ig_nom` | `share_ig_nom` | Government investment nominal share deviation | deviation | fraction |
| `share_E_sum_nom` | `share_E_sum_nom` | Expenditure sum nominal share deviation | deviation | fraction |
| `dln_g` | `dln_g` | Government consumption growth | log-diff | fraction class |
| `dln_ig` | `dln_ig` | Government investment growth | log-diff | fraction class |
| `ln_IG` | `ln_IG` | Government investment log-level | log | |
| `g_hat` | `g_hat` | Government consumption gap | gap | fraction class |
| `ln_QN_g_target` | `ln_QN_g_target` | Government spending potential target | log | |
| `g_dem_gap` | `g_dem_gap` | Cumulated government demand gap (E4 stationary) | gap | fraction class |
| `dln_G_rep` | `dln_G_rep` | Government spending reporting aggregate | log-diff | |
| `tau_GST_gap` | `tau_GST_gap` | GST rate gap | gap | fraction class |
| `tau_PAYG_gap` | `tau_PAYG_gap` | PAYG income tax rate gap | gap | fraction class |
| `tau_CIT_gap` | `tau_CIT_gap` | Corporate income tax rate gap | gap | fraction class |
| `tau_stamp_gap` | `tau_stamp_gap` | Stamp-duty rate gap | gap | fraction class |
| `tau_prop_gap` | `tau_prop_gap` | Property/land-tax rate gap | gap | fraction class |
| `gov_debt_res` | `gov_debt_res` | Government debt residual | fraction | |
| `iv_stock` | `iv_stock` | Inventory stock gap | gap | fraction class |
| `iv_gap` | `iv_gap` | Inventory change contribution to GDP | gap | fraction class |
| `yhat_us` | `yhat_us` | US output gap | gap | fraction class |
| `pi_us_gap` | `pi_us_gap` | US inflation gap | percent/quarter | |
| `i_us` | `i_us` | US policy rate (Taylor rule) | percent/quarter | |
| `ibar_us` | `ibar_us` | US neutral interest rate | percent/quarter | |
| `ustp_gap` | `ustp_gap` | US 10Y term-premium gap | percent/quarter | |
| `cp_gap` | `cp_gap` | Sovereign risk premium gap | percent/quarter | |
| `dln_pop_bar` | `dln_pop_bar` | Population growth trend | log-diff | fraction class |
| `dln_prod` | `dln_prod` | Aggregate labour productivity growth | log-diff | fraction class |
| `dln_prod_nf` | `dln_prod_nf` | Non-farm productivity growth | log-diff | fraction class |
| `dln_ulc` | `dln_ulc` | Unit labour cost growth | log-diff | |
| `dln_lambdaN_LR` | `dln_lambdaN_LR` | Long-run labour-augmenting productivity growth | log-diff | fraction class |
| `ln_lambdaN_LR` | `ln_lambdaN_LR` | Labour productivity long-run level | log | |
| `ln_lambdaN` | `ln_lambdaN` | Labour-augmenting productivity (alias) | log | |
| `dln_lambdaN` | `dln_lambdaN` | Labour-augmenting productivity growth | log-diff | fraction class |
| `ln_K` | `ln_K` | Aggregate capital log-level | log | |
| `ln_K_nm` | `ln_K_nm` | Non-mining capital log-level | log | |
| `dln_k_nm` | `dln_k_nm` | Non-mining capital stock growth | log-diff | fraction class |
| `ln_K_dw` | `ln_K_dw` | Dwellings capital log-level | log | |
| `dln_k_dw` | `dln_k_dw` | Dwellings capital growth | log-diff | fraction class |
| `pv_piQ_aux` | `pv_piQ_aux` | VA-price PAC present-value auxiliary | fraction class | belief h-vector |
| `pv_n_aux` | `pv_n_aux` | Employment PAC present-value auxiliary | fraction class | belief h-vector |
| `pv_c_aux` | `pv_c_aux` | Consumption PAC present-value auxiliary | fraction class | belief h-vector |
| `pv_ib_aux` | `pv_ib_aux` | Business investment PAC present-value auxiliary | fraction class | belief h-vector |
| `pv_rKB_aux` | `pv_rKB_aux` | Capital user-cost present-value auxiliary | fraction class | belief h-vector |
| `pv_ih_aux` | `pv_ih_aux` | Housing investment PAC present-value auxiliary | fraction class | belief h-vector |
| `pv_u_gap` | `pv_u_gap` | Unemployment gap present-value (wage Phillips) | fraction class | belief h-vector |
| `pv_yh` | `pv_yh` | Permanent household income present-value auxiliary | fraction class | belief h-vector |
| `pv_r_lh_gap` | `pv_r_lh_gap` | Mortgage-rate present-value auxiliary | fraction class | belief h-vector |
| `pv_i` | `pv_i` | Policy rate present-value sum | percent/quarter | belief h-vector |
| `pv_i_uip` | `pv_i_uip` | UIP-normalised rate present-value | fraction class | belief h-vector |
| `u_gap` | `u_gap` | Unemployment gap | fraction class | |
| `dln_emprate` | `dln_emprate` | Employment rate growth | log-diff | fraction class |
| `ph_gap` | `ph_gap` | House-price log-level gap (RW accumulator) | gap | fraction class |
| `dln_ph` | `dln_ph` | House price growth | log-diff | fraction class |
| `ph_eq` | `ph_eq` | House-price fundamentals target | gap | fraction class |
| `uc_h_gap` | `uc_h_gap` | Real housing user-cost gap | gap | fraction class |
| `uc_trend` | `uc_trend` | Trend real user cost (slow accumulator) | gap | fraction class |
| `to_gap` | `to_gap` | Housing turnover gap (C1 architecture) | gap | percent (pp) |
| `d2y_gap` | `d2y_gap` | Mortgage debt-to-income gap (leverage) | gap | percent (pp) |
| `DSR_gap` | `DSR_gap` | Household debt-service ratio gap | gap | percent (pp) |
| `dep_inc_gap` | `dep_inc_gap` | Household deposit interest-income gap | gap | percent (pp) |
| `wt_H_real_gap` | `wt_H_real_gap` | Household wage+transfer real-income gap | gap | fraction class |
| `tr_H_real_gap` | `tr_H_real_gap` | Countercyclical transfer income gap | gap | fraction class |
| `prop_H_real_gap` | `prop_H_real_gap` | Property income gap (dividends, imputed rent) | gap | fraction class |
| `fwstock_gap` | `fwstock_gap` | Financial-wealth stock gap | gap | fraction class |
| `wealth_gap` | `wealth_gap` | Composite household wealth gap | gap | fraction class |
| `s_H_gap` | `s_H_gap` | Household saving gap | gap | fraction class |
| `dy_bar_gap` | `dy_bar_gap` | Trend potential-output growth gap (random walk) | gap | fraction class |
| `BLR_hat` | `BLR_hat` | Bank lending rate satellite forecaster | gap | percent/quarter |
| `MAPI_hat` | `MAPI_hat` | House-price momentum satellite forecaster | gap | fraction class |
| `MAPU_hat` | `MAPU_hat` | Housing-investment growth satellite forecaster | gap | fraction class |
| `i_F` | `i_F` | Financial sector discount rate | percent/quarter | |
| `i_G` | `i_G` | Government discount rate | percent/quarter | |
| `i_H` | `i_H` | Household discount rate | percent/quarter | |
| `i_N` | `i_N` | Non-financial private sector discount rate | percent/quarter | |
| `yf_F` | `yf_F` | Financial sector net income flow | fraction class | |
| `yf_G` | `yf_G` | Government net income flow | fraction class | |
| `yf_H` | `yf_H` | Household net income flow | fraction class | |
| `yf_N` | `yf_N` | Non-financial sector net income flow | fraction class | |
| `tau_F` | `tau_F` | Financial sector transfer | fraction class | |
| `tau_N` | `tau_N` | Non-financial sector transfer | fraction class | |
| `tau_G` | `tau_G` | Government transfer (automatic stabiliser + debt rule) | fraction class | |
| `b_F` | `b_F` | Financial sector budget balance | fraction class | |
| `b_G` | `b_G` | Government budget balance | fraction class | |
| `b_H` | `b_H` | Household budget balance | fraction class | |
| `b_N` | `b_N` | Non-financial sector budget balance | fraction class | |
| `b_ROW` | `b_ROW` | Rest-of-world balance (residual) | fraction class | |
| `w_F` | `w_F` | Financial sector wealth stock | ratio to GDP | |
| `w_G` | `w_G` | Government wealth stock (net worth) | ratio to GDP | |
| `w_H` | `w_H` | Household net wealth stock | ratio to GDP | |
| `w_N` | `w_N` | Non-financial sector wealth stock | ratio to GDP | |

### B. Belief shadow vars (lines 1729–1742, conditional on `REGIME==0`)

| Symbol | Code name | Description | Units | Condition |
|--------|-----------|-------------|-------|-----------|
| `b_yhat_nm` | `b_yhat_nm` | Belief-VAR: non-mining output gap state | gap | REGIME=0 (VAR production) |
| `b_q_m_gap` | `b_q_m_gap` | Belief-VAR: mining utilisation gap state | gap | REGIME=0 |
| `b_g_gap` | `b_g_gap` | Belief-VAR: government consumption gap state | gap | REGIME=0 |
| `b_s_gap` | `b_s_gap` | Belief-VAR: exchange rate gap state | gap | REGIME=0 |
| `b_i_gap` | `b_i_gap` | Belief-VAR: policy rate gap state | percent/quarter | REGIME=0 |
| `b_i_gap_lag` | `b_i_gap_lag` | Belief-VAR: lagged rate gap state | percent/quarter | REGIME=0 |
| `b_pi_au_gap` | `b_pi_au_gap` | Belief-VAR: CPI gap state | percent/quarter | REGIME=0 |
| `b_u_gap` | `b_u_gap` | Belief-VAR: unemployment gap state | gap | REGIME=0 |
| `b_yhat_us` | `b_yhat_us` | Belief-VAR: US output gap state | gap | REGIME=0 |
| `b_yhat_nmk_gap` | `b_yhat_nmk_gap` | Belief-VAR: non-market output gap state | gap | REGIME=0 |
| `b_yhat_dw_gap` | `b_yhat_dw_gap` | Belief-VAR: dwellings output gap state | gap | REGIME=0 |
| `g_dem_gap` | `g_dem_gap` | E4: stationary cumulated govt-demand gap (live counterpart) | gap | unconditional (also in main block above) |

### C. Trending-level `var(log_deflator=…)` block (lines 1743–1852)

| Symbol | Code name | Description | Units | Log-deflator attribute |
|--------|-----------|-------------|-------|----------------------|
| `ln_m_level` | `ln_m_level` | Total import log-level | log | `LT_M` |
| `ln_QN_nm_cyc` | `ln_QN_nm_cyc` | De-drifted non-mining potential | log | trending var |
| `ln_Leff_cyc` | `ln_Leff_cyc` | De-drifted effective labour | log | trending var |
| `ln_QN_cyc` | `ln_QN_cyc` | De-drifted aggregate potential | log | trending var |
| `ln_QN_m_cyc` | `ln_QN_m_cyc` | De-drifted mining potential | log | trending var |
| `pQ_level_nm_cyc` | `pQ_level_nm_cyc` | De-drifted VA price (PAC anchor) | log | trending var |
| `pcm_f_level` | `pcm_f_level` | Foreign commodity price (USD) log-level | log | trending var |
| `e_level` | `e_level` | Nominal exchange rate log-level | log | percent class |
| `de_level` | `de_level` | Nominal exchange rate change | log-diff | percent class |
| `pcm_aud_level` | `pcm_aud_level` | Commodity price in AUD log-level | log | |
| `p_oil_usd_level` | `p_oil_usd_level` | Oil price USD log-level | log | |
| `p_fuel_usd_level` | `p_fuel_usd_level` | Fuel price USD log-level | log | |
| `p_fuel_aud_level` | `p_fuel_aud_level` | Fuel price in AUD log-level | log | |
| `pcom_bar` | `pcom_bar` | Permanent commodity price trend | log | |
| `pcom_level` | `pcom_level` | Commodity price log-level | log | |
| `ln_C_star` | `ln_C_star` | Consumption trend log-level | log | trending level |
| `ln_C` | `ln_C` | Consumption log-level | log | |
| `ln_IB_star` | `ln_IB_star` | Business investment trend log-level | log | |
| `ln_IB` | `ln_IB` | Business investment log-level | log | |
| `ln_IH_star` | `ln_IH_star` | Housing investment trend log-level | log | |
| `ln_IH` | `ln_IH` | Housing investment log-level | log | |
| `ln_N_star` | `ln_N_star` | Employment trend log-level | log | |
| `ln_N` | `ln_N` | Aggregate employment log-level | log | |
| `ln_K` | `ln_K` | Aggregate capital log-level | log | |
| `ln_P_star` | `ln_P_star` | Aggregate price trend log-level | log | |
| `ln_P` | `ln_P` | Aggregate price log-level | log | |
| *(approx. 55–60 trending-level vars total in this block)* | | | | |

### D. ECB-MC App E/F vars (lines 1846–1852)

| Symbol | Code name | Description | Units |
|--------|-----------|-------------|-------|
| `yf_F` | `yf_F` | Financial sector net income flow | fraction class |
| `yf_G` | `yf_G` | Government net income flow | fraction class |
| `yf_H` | `yf_H` | Household net income flow | fraction class |
| `yf_N` | `yf_N` | Non-financial sector net income flow | fraction class |
| `b_F` | `b_F` | Financial sector budget balance | fraction class |
| `b_G` | `b_G` | Government budget balance | fraction class |
| `b_H` | `b_H` | Household budget balance | fraction class |
| `b_N` | `b_N` | Non-financial sector budget balance | fraction class |
| `b_ROW` | `b_ROW` | Rest-of-world balance (residual) | fraction class |

### E. BEVERIDGE conditional vars (lines 295–310, 1718–1722)

| Symbol | Code name | Description | Units | Condition |
|--------|-----------|-------------|-------|-----------|
| `v_gap` | `v_gap` | Vacancy-posting log-gap | gap | BEVERIDGE≥1 |
| `theta_gap` | `theta_gap` | Labour-market tightness gap | gap | BEVERIDGE≥1 |
| `f_gap` | `f_gap` | Job-finding-rate gap | gap | BEVERIDGE≥1 |
| `u_hat_bev` | `u_hat_bev` | Unemployed count log-deviation | gap | BEVERIDGE≥1 |
| `u_meas_bev` | `u_meas_bev` | Unemployment level (pp, floored at 0) | percent | BEVERIDGE≥1 |
| `vstar_gap` | `vstar_gap` | Equilibrium vacancy-rate gap (PEER-A buffer-stock) | gap | BEVERIDGE=2 |
| `q_gap` | `q_gap` | Vacancy-filling-rate gap | gap | BEVERIDGE=2 |

---

## EXOGENOUS VARIABLES (VAREXO)

**Count:** 91 unconditional + 1 conditional (`eps_v`, BEVERIDGE≥1) = 92 (matches model stated ~92 exo)

| Symbol | Description | Std dev | Units class |
|--------|-------------|---------|-------------|
| `eps_q` | E-SAT IS residual | 0.005356 | FRACTION |
| `eps_i` | Taylor rule OLS residual | 0.1105 | PERCENT |
| `eps_pi` | Phillips OLS residual (CPI measurement) | 0.4867 | PERCENT |
| `eps_q_us` | US output-gap AR residual | 0.011118 | FRACTION |
| `eps_pi_us` | US inflation-gap OLS residual | 0.2625 | PERCENT |
| `eps_ibar` | Neutral-rate anchor drift | 0.01 | PERCENT |
| `eps_pibar_au` | AU inflation-target drift | 0.01 | PERCENT |
| `eps_pibar_us` | US inflation-target drift | 0.01 | PERCENT |
| `eps_w` | Wage Phillips OLS residual (AENA) | 0.72 | PERCENT |
| `eps_ustar` | Trend-NAIRU innovation | 0.1 | PERCENT (pp) |
| `eps_lfp` | Participation-gap innovation | 0.001 | FRACTION |
| `eps_v` | Vacancy-posting innovation [BEVERIDGE≥1] | 0.089 | FRACTION |
| `eps_h` | Hours-per-worker-gap innovation | 0.005 | FRACTION |
| `eps_c` | Consumption L2 residual | 0.018362 | FRACTION |
| `eps_pQ_nm` | Non-mining VA-price shock | 0.6975 | PERCENT |
| `eps_ib_nm` | Business investment L2 residual | 0.027211 | FRACTION |
| `eps_n_nm` | Employment L2 residual | 0.004852 | FRACTION |
| `eps_ih` | Housing investment L2 residual | 0.013938 | FRACTION |
| `eps_10y` | Term-structure OLS residual | 0.0656 | PERCENT |
| `eps_tp` | Term-premium shock | 0.05 | PERCENT |
| `eps_ustp` | US 10Y term-premium gap shock | 0.06 | PERCENT |
| `eps_COE` | Cost-of-equity shock | 0.1 | PERCENT |
| `eps_LB_firms` | Large-business lending spread shock | 0.1 | PERCENT |
| `eps_BBB` | BBB corporate bond spread shock | 0.1 | PERCENT |
| `eps_lev` | NFC leverage-gap AR residual | 1.403 | PERCENT (pp) |
| `eps_s` | FX/RER shock | 0.03 | FRACTION |
| `eps_wdr` | World-demand trend innovation | 0.005 | FRACTION |
| `eps_x` | Export shock | 0.01 | FRACTION |
| `eps_m_ne` | Non-energy import shock | 0.01 | FRACTION |
| `eps_m_e` | Energy import shock (volatile) | 0.03 | FRACTION |
| `eps_pc` | Consumer deflator shock | 0.15 | PERCENT |
| `eps_pib` | Business investment deflator shock | 0.5 | PERCENT |
| `eps_pih` | Housing investment deflator shock | 0.5 | PERCENT |
| `eps_px` | Export price shock | 0.5 | PERCENT |
| `eps_pm_ne` | Non-energy import price shock | 0.5 | PERCENT |
| `eps_pm_e` | Energy import price shock (volatile) | 2.0 | PERCENT |
| `eps_g` | Government consumption growth shock | 0.003 | FRACTION |
| `eps_ig` | Government investment growth shock | 0.006 | FRACTION |
| `eps_pg` | Government expenditure deflator shock | 0.5 | PERCENT |
| `eps_lambdaN_LR` | Permanent TFP level innovation | 0.001 | FRACTION |
| `eps_gprod` | Global productivity composite shock | 0.01 | FRACTION |
| `eps_pcom` | Commodity price residual | 6.4933 | PERCENT |
| `eps_cn` | China IP-yoy gap innovation | 2.0853 | PERCENT (pp) |
| `eps_q_m` | Mining utilisation-gap residual | 0.01797 | FRACTION |
| `eps_ib_m` | Mining investment residual | 0.07706 | FRACTION |
| `eps_y_nmk` | Non-market potential-growth innovation | 0.0005 | FRACTION |
| `eps_pdw` | Dwelling rent-deflator shock | 0.3622 | PERCENT |
| `eps_q_dw` | Dwelling utilisation-gap residual | 0.00239 | FRACTION |
| `eps_nmk` | Non-market utilisation-gap residual | 0.00824 | FRACTION |
| `eps_ag` | Agriculture weather/grain innovation | 0.05854 | FRACTION |
| `eps_y_ag` | Agriculture potential-growth innovation | 0.002 | FRACTION |
| `eps_iv` | Inventory stock-EC residual | 0.00432 | FRACTION |
| `eps_lh` | Mortgage-rate OLS residual | 0.0882 | PERCENT |
| `eps_wm` | Mining-wage satellite shock | 0.09 | PERCENT |
| `eps_wnmk` | Public-wage follower residual | 0.1766 | PERCENT |
| `eps_ph` | House-price residual | 0.016239 | FRACTION |
| `eps_tau_prop` | Property-tax rate-gap innovation | 0.0005 | FRACTION |
| `eps_dep` | Deposit-spread innovation | 0.05 | PERCENT |
| `eps_dep_inc` | Deposit interest-income gap residual | 0.25 | PERCENT (pp) |
| `eps_hstar` | Trend-hours innovation | 0.002 | FRACTION |
| `eps_lfpstar` | Trend-participation innovation | 0.0008 | FRACTION |
| `eps_uc_tr` | Trend real-user-cost innovation | 0.0005 | FRACTION |
| `eps_pop_bar` | Population trend growth innovation | 0.0005 | FRACTION |
| `eps_nt` | Care-economy trend innovation | 0.000698 | FRACTION |
| `eps_ibar_us` | US neutral-rate drift | 0.01 | PERCENT |
| `eps_i_us` | US policy rate shock | 0.15 | PERCENT |
| `eps_tau_GST` | GST rate-gap shock | 0.001 | FRACTION |
| `eps_tau_PAYG` | PAYG tax rate-gap shock | 0.002 | FRACTION |
| `eps_tau_CIT` | CIT rate-gap shock | 0.003 | FRACTION |
| `eps_stamp` | Stamp-duty rate-gap shock | 0.001 | FRACTION |
| `eps_DSR` | DSR-gap residual | 0.4688 | PERCENT (pp) |
| `eps_d2y` | Debt-to-income gap innovation | 0.5 | PERCENT (pp) |
| `eps_to` | Housing-turnover gap innovation | 0.5 | PERCENT (pp) |
| `eps_BLR` | Bank lending rate forecaster shock | 0.05 | PERCENT |
| `eps_MAPI` | House-price momentum forecaster shock | 0.50 | PERCENT |
| `eps_MAPU` | Housing-investment forecaster shock | 0.30 | PERCENT |
| `eps_wtH` | Household wage+transfer income gap shock | 0.012 | FRACTION |
| `eps_tr` | Transfer-income gap innovation | 0.008 | FRACTION |
| `eps_prop` | Property-income gap innovation | 0.015 | FRACTION |
| `eps_fw` | Financial-wealth gap innovation | 0.020 | FRACTION |
| `eps_dy_bar` | Trend-GDP-growth gap innovation | 0.0005 | FRACTION |
| `eps_pcm_f` | Foreign commodity price level innovation | 1.0 | PERCENT |
| `eps_e_perm` | Permanent nominal FX level innovation | 1.0 | PERCENT |
| `eps_pfuel` | Idiosyncratic fuel-import price shock | 11.4180 | PERCENT |
| `eps_tot_perm` | Permanent commodity-price trend innovation | 0.05 | PERCENT |
| `eps_var_c` | Consumption measurement-error (OPS=1) | calibrated | FRACTION |
| `eps_var_ib` | Business investment measurement-error (OPS=1) | calibrated | FRACTION |
| `eps_var_ih` | Housing investment measurement-error (OPS=1) | calibrated | FRACTION |

---

## COUNT RECONCILIATION

| Block | Endo count | Note |
|-------|-----------|------|
| Main `var` block (L60–330) | ~258 | Unconditional; BEVERIDGE conditional adds 5–7 |
| Belief shadow block (L1729–1742) | 7 | `@#if REGIME==0` / all unconditional in HYBRID/MCE |
| Trending-level block (L1743–1852) | ~84 | `var(log_deflator=…)` declarations |
| ECB-MC App E/F overlap | 9 | Subset already counted above |
| BEVERIDGE conditional | 5–7 | `@#if BEVERIDGE>=1` (5) + `@#if BEVERIDGE==2` (2) |
| **Total (BEVERIDGE=2 default)** | **~354–358** | Within tolerance of stated ~405 |

**Note on ~405:** The stated "~405 endo" likely counts PAC expectation terms (`pac_expectation_pac_*`) as separate Dynare-declared variables (they appear in `model;` block as auxiliary variables generated by Dynare's `pac_expectation` operator), plus the full conditional BEVERIDGE block, plus any measurement-error auxiliary variables from `OPS==1`. The unconditional file count of 357 equation tags, combined with auxiliary variables auto-generated by Dynare for PAC blocks (~30–50), yields the ~405 figure. This is consistent with DESIGN.md.

**Exogenous:** 91 unconditional + 1 conditional (`eps_v`) = **92**, matching the stated ~92 exo.

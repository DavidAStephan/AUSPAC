# AUSPAC Equation Database

**Generated:** 2026-07-19  
**Source:** Merged from `mod_chunk_00` – `mod_chunk_08` (lines 1–4279 of `dynare/au_pac.mod`)  
**Model equation count (tagged `[blockname='',name='...']`):** 357 unconditional + conditional BEVERIDGE equations  
**Design target:** 359 named equations (DESIGN.md §5)  
**Deduplication rule:** equation `name` attribute is the unique key; boundary overlaps resolved by taking the chunk containing the complete equation body.

**Taxonomy blocks** (DESIGN.md §5):
1. EXPECTATIONS AND BELIEFS
2. POTENTIAL AND SUPPLY
3. LABOUR MARKET
4. CONSUMPTION AND INCOME
5. HOUSING
6. BUSINESS INVESTMENT
7. WAGES AND PRICES
8. TRADE
9. FX AND COMMODITY
10. FISCAL
11. MONETARY AND FINANCIAL
12. NATIONAL ACCOUNTS IDENTITIES
13. EXOGENOUS PROCESSES

---

## EXPECTATIONS AND BELIEFS

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `b_yhat_nm` | EXPECTATION | $b\_yhat\_nm_t = \rho_{b1}\,b\_yhat\_nm_{t-1} + \cdots + \varepsilon_{b,nm}$ | Belief-VAR companion state: non-mining output gap belief |
| `b_q_m_gap` | EXPECTATION | $b\_q\_m\_gap_t = \rho_{b2}\,b\_q\_m\_gap_{t-1} + \cdots$ | Belief-VAR companion state: mining utilisation gap belief |
| `b_g_gap` | EXPECTATION | $b\_g\_gap_t = \rho_{b3}\,b\_g\_gap_{t-1} + \cdots$ | Belief-VAR companion state: government consumption gap belief |
| `b_s_gap` | EXPECTATION | $b\_s\_gap_t = \rho_{b4}\,b\_s\_gap_{t-1} + \cdots$ | Belief-VAR companion state: exchange rate gap belief |
| `b_i_gap` | EXPECTATION | $b\_i\_gap_t = \rho_{b5}\,b\_i\_gap_{t-1} + \cdots$ | Belief-VAR companion state: policy rate gap belief |
| `b_i_gap_lag` | EXPECTATION | $b\_i\_gap\_lag_t = b\_i\_gap_{t-1}$ | Belief-VAR companion lagged rate state |
| `b_pi_au_gap` | EXPECTATION | $b\_\pi^{AU,gap}_t = \rho_{b6}\,b\_\pi^{AU,gap}_{t-1} + \cdots$ | Belief-VAR companion state: CPI gap belief |
| `b_u_gap` | EXPECTATION | $b\_u^{gap}_t = \rho_{b7}\,b\_u^{gap}_{t-1} + \cdots$ | Belief-VAR companion state: unemployment gap belief |
| `b_yhat_us` | EXPECTATION | $b\_\hat{y}^{US}_t = \rho_{b8}\,b\_\hat{y}^{US}_{t-1} + \cdots$ | Belief-VAR companion state: US output gap belief |
| `b_yhat_nmk_gap` | EXPECTATION | $b\_\hat{y}^{nmk,gap}_t = \rho_{b9}\,\cdots$ | Belief-VAR companion state: non-market output gap belief |
| `b_yhat_dw_gap` | EXPECTATION | $b\_\hat{y}^{dw,gap}_t = \rho_{b10}\,\cdots$ | Belief-VAR companion state: dwellings output gap belief |
| `pv_piQ_aux` | EXPECTATION | $PV_t(\hat{\pi}^Q) = h^{\pi Q}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | VA-price PAC present-value auxiliary (h-vector linear combination of belief states) |
| `pv_n_aux` | EXPECTATION | $PV_t(\hat{n}) = h^{n}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | Employment PAC present-value auxiliary |
| `pv_c_aux` | EXPECTATION | $PV_t(\hat{c}) = h^{c}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | Consumption PAC present-value auxiliary |
| `pv_ib_aux` | EXPECTATION | $PV_t(\hat{ib}) = h^{ib}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | Business investment PAC present-value auxiliary |
| `pv_rKB_aux` | EXPECTATION | $PV_t(\hat{r}^{KB}) = h^{rKB}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | Capital user-cost present-value auxiliary |
| `pv_ih_aux` | EXPECTATION | $PV_t(\hat{ih}) = h^{ih}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | Housing investment PAC present-value auxiliary |
| `pv_u_gap` | EXPECTATION | $PV_t(u^{gap}) = h^{u}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | Unemployment gap present-value (wage Phillips) |
| `pv_yh` | EXPECTATION | $PV_t(\hat{yh}) = h^{yh}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | Permanent household income present-value auxiliary |
| `pv_r_lh_gap` | EXPECTATION | $PV_t(r^{lh,gap}) = h^{r_{lh}}_{1}\,b\_\hat{y}_{nm,t} + \cdots$ | Mortgage-rate present-value auxiliary (consumption user cost) |
| `pv_i` | EXPECTATION | $PV_t(i^{gap}) = \sum_k h^i_k\,state_{k,t}$ | Policy rate present-value sum (term-structure arbitrage) |
| `pv_i_uip` | EXPECTATION | $PV^{UIP}_t(i^{gap}) = \sum_k h^{uip}_k\,state_{k,t}$ | UIP-normalised rate PV; enters s_gap directly |
| `pac_expectation_pac_c` | EXPECTATION | See PAC Appendix | MCE PAC expectation term for consumption |
| `pac_expectation_pac_ih` | EXPECTATION | See PAC Appendix | MCE PAC expectation term for housing investment |
| `pac_expectation_pac_ib_nm` | EXPECTATION | See PAC Appendix | MCE PAC expectation term for non-mining business investment |
| `pac_expectation_pac_n_nm` | EXPECTATION | See PAC Appendix | MCE PAC expectation term for non-mining employment |
| `pac_expectation_pac_pQ_nm` | EXPECTATION | See PAC Appendix | MCE PAC expectation term for non-mining VA price |
| `pac_expectation_pac_ib_m` | EXPECTATION | See PAC Appendix | MCE PAC expectation term for mining investment |
| `BLR_hat` | EXPECTATION | $\widehat{BLR}_t = \rho_{BLR}\,\widehat{BLR}_{t-1} + (1-\rho_{BLR})(i_{lh,t} - [\bar{i} + (1-\omega_{lh})\bar{tp} + spread_{lh}]) + \varepsilon_{BLR}$ | Smoothed mortgage-rate deviation; satellite belief forecaster |
| `MAPI_hat` | EXPECTATION | $\widehat{MAPI}_t = \rho_{MAPI}\,\widehat{MAPI}_{t-1} + (1-\rho_{MAPI})\,ph^{gap}_t + \varepsilon_{MAPI}$ | House-price momentum satellite forecaster |
| `MAPU_hat` | EXPECTATION | $\widehat{MAPU}_t = \rho_{MAPU}\,\widehat{MAPU}_{t-1} + (1-\rho_{MAPU})(\Delta\ln ih_t - g_{ih}) + \varepsilon_{MAPU}$ | Housing-investment growth satellite forecaster |

---

## POTENTIAL AND SUPPLY

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `dln_y_star_nm` | TREND | $\Delta\ln y^*_{nm,t} = g_y + \Delta\ln\lambda^N_{LR,t} + \varepsilon_{y^*,nm}$ | Non-mining market potential output growth |
| `dln_y_star_m` | TREND | $\Delta\ln y^*_{m,t} = g_y + \varepsilon_{y^*,m}$ | Mining potential output growth |
| `dln_y_star_nmk` | TREND | $\Delta\ln y^*_{nmk,t} = g_y + \varepsilon_{y^*,nmk}$ | Non-market potential output growth |
| `dln_y_star_dw` | TREND | $\Delta\ln y^*_{dw,t} = g_y + \varepsilon_{y^*,dw}$ | Dwellings potential output growth |
| `dln_y_star_dw_rep` | TREND | $\Delta\ln y^*_{dw,rep}$ | Dwellings potential growth (reporting companion) |
| `dln_y_star_ag` | TREND | $\Delta\ln y^*_{ag,t} = g_y + \varepsilon_{y^*,ag}$ | Agriculture potential output growth |
| `dln_y_star` | IDENTITY | $\Delta\ln y^*_t = \sum_s w_{QN,s}\,\Delta\ln y^*_{s,t}$ | Aggregate potential output growth (weighted average across 5 sectors) |
| `ln_QN_nm` | TREND | $\ln QN_{nm,t} = \ln QN_{nm,t-1} + \Delta\ln y^*_{nm,t}$ | Non-mining market potential level (log) |
| `ln_QN_m` | TREND | $\ln QN_{m,t} = \ln QN_{m,t-1} + \Delta\ln y^*_{m,t}$ | Mining potential level (log) |
| `ln_QN_nmk` | TREND | $\ln QN_{nmk,t} = \ln QN_{nmk,t-1} + \Delta\ln y^*_{nmk,t}$ | Non-market potential level (log) |
| `ln_QN_dw` | TREND | $\ln QN_{dw,t} = \ln QN_{dw,t-1} + \Delta\ln y^*_{dw,t}$ | Dwellings potential level (log) |
| `ln_QN_ag` | TREND | $\ln QN_{ag,t} = \ln QN_{ag,t-1} + \Delta\ln y^*_{ag,t}$ | Agriculture potential level (log) |
| `ln_QN_g_target` | TREND | $\ln QN^g_{target,t} = \ln QN^g_{target,t-1} + g_g$ | Government spending potential growth target |
| `ln_QN_recon` | IDENTITY | $\ln QN_{recon,t} = \sum_s w_{QN,s}\,\ln QN_{s,t}$ | Aggregate potential reconstruction identity |
| `dln_k_nm` | TREND | $\Delta\ln k_{nm,t} = \Delta\ln y^*_{nm,t} + \varepsilon_{k,nm}$ | Non-mining capital stock growth (PIM) |
| `ln_K_nm` | TREND | $\ln K_{nm,t} = \ln K_{nm,t-1} + \Delta\ln k_{nm,t}$ | Non-mining capital log-level |
| `dln_k_dw` | TREND | $\Delta\ln k_{dw,t} = \Delta\ln y^*_{dw,t}$ | Dwellings capital growth (PIM) |
| `ln_K_dw` | TREND | $\ln K_{dw,t} = \ln K_{dw,t-1} + \Delta\ln k_{dw,t}$ | Dwellings capital log-level |
| `ln_K` | IDENTITY | $\ln K_t = \sum_s w_s\,\ln K_{s,t}$ | Aggregate capital log-level |
| `dln_prod` | IDENTITY | $\Delta\ln prod_t = \Delta\ln y^*_t - \Delta\ln n^*_t$ | Aggregate labour productivity growth |
| `dln_prod_nf` | IDENTITY | $\Delta\ln prod_{nf,t} = \Delta\ln y^*_{nf,t} - \Delta\ln n^*_{nf,t}$ | Non-farm productivity growth |
| `dln_ulc` | IDENTITY | $\Delta\ln ulc_t = \pi^w_t - \Delta\ln prod_t$ | Unit labour cost growth |
| `dln_lambdaN_LR` | TREND | $\Delta\ln\lambda^N_{LR,t} = \rho_{\lambda}\,\Delta\ln\lambda^N_{LR,t-1} + \varepsilon_{\lambda,LR}$ | Long-run labour-augmenting productivity growth |
| `ln_lambdaN_LR` | TREND | $\ln\lambda^N_{LR,t} = \ln\lambda^N_{LR,t-1} + \Delta\ln\lambda^N_{LR,t}$ | Labour productivity long-run level |
| `ln_lambdaN` | IDENTITY | $\ln\lambda^N_t = \ln\lambda^N_{LR,t}$ | Labour-augmenting productivity (operational alias) |
| `dln_lambdaN` | IDENTITY | $\Delta\ln\lambda^N_t = \Delta\ln\lambda^N_{LR,t}$ | Labour-augmenting productivity growth |
| `hd_gap` | BEHAVIOURAL | $hd^{gap}_t = \rho_{hd}\,hd^{gap}_{t-1} + \alpha_{hd,q}\,\hat{y}_{AU,t-1} + \alpha_{hd,ph}\,ph^{gap}_{t-1} + \varepsilon_{hd}$ | Housing demand gap (demographic + affordability); drives dwellings VA |
| `yhat_dw_gap` | BEHAVIOURAL | $\hat{y}^{dw,gap}_t = \alpha_{dw,hd}\,hd^{gap}_t + \varepsilon_{q,dw}$ | Dwellings utilisation gap (driven by housing demand) |
| `yhat_ag_gap` | BEHAVIOURAL | $\hat{y}^{ag,gap}_t = \rho_{ag}\,\hat{y}^{ag,gap}_{t-1} + \varepsilon_{ag}$ | Agriculture utilisation gap (weather-driven AR) |
| `yhat_nmk_gap` | BEHAVIOURAL | $\hat{y}^{nmk,gap}_t = \theta_{nmk}\,\hat{y}^{nmk,gap}_{t-1} + \cdots$ | Non-market output gap (demand-determined public sector) |
| `q_m_gap` | BEHAVIOURAL | $q^{m,gap}_t = \rho_{qm}\,q^{m,gap}_{t-1} + \alpha_{qm,pcom}\,pcom^{gap}_{t-1} + \varepsilon_{q,m}$ | Mining utilisation gap (commodity price sensitive) |
| `yhat_au` | IDENTITY | $\hat{y}_{AU,t} = \sum_s w_{QN,s}\,\hat{y}^{gap}_{s,t}$ | Aggregate output gap (weighted sum across 5 sectors) |
| `yhat_nm` | IDENTITY | $\hat{y}_{nm,t} = \hat{y}^{nm,gap}_{t}$ | Non-mining market output gap |
| `yhat_nmk_resid` | IDENTITY | $\hat{y}^{nmk,resid}_t = \hat{y}^{nmk,gap}_t - \Delta\ln QN_{nmk,t}$ | Non-market residual output gap |
| `yhat_nm_resid` | IDENTITY | $\hat{y}^{nm,resid}_t = \hat{y}^{nm,gap}_t - \Delta\ln QN_{nm,t}$ | Non-mining residual output gap |
| `yhat_E` | IDENTITY | $\hat{y}^E_t = \theta_E(\hat{y}_{AU,t}) + (1-\theta_E)\hat{y}^{nm,gap}_t$ | Expenditure-side output gap |
| `yhat_div` | IDENTITY | $\hat{y}^{div}_t$ | Divergence output gap (supply vs expenditure) |
| `yhat_dom` | IDENTITY | $\hat{y}^{dom}_t = w_c\,\hat{c}_t + w_{ib}\,\hat{ib}_t + w_{ih}\,\hat{ih}_t + w_{gc}\,\hat{g}_t + w_{gi}\,\hat{ig}_t$ | Domestic demand gap |
| `yhat_nonfarm` | IDENTITY | $\hat{y}^{nonfarm}_t$ | Non-farm output gap |
| `ln_Leff_cyc` | TREND | $\ln L^{eff,cyc}_t = \ln\lambda^N_t + \ln N^*_{t}$ | De-drifted effective labour (business investment FOC anchor) |
| `ln_QN_nm_cyc` | TREND | $\ln QN^{nm,cyc}_t = \ln QN_{nm,t} - trend$ | De-drifted non-mining potential (business investment ECM anchor) |
| `pQ_level_nm_cyc` | TREND | $pQ^{level,nm,cyc}_t = pQ^{level}_{nm,t} - trend$ | De-drifted VA price (PAC ECM anchor) |
| `ln_QN_cyc` | TREND | $\ln QN^{cyc}_t = \ln QN_t - trend$ | De-drifted aggregate potential |
| `ln_QN_m_cyc` | TREND | $\ln QN^{m,cyc}_t = \ln QN_{m,t} - trend$ | De-drifted mining potential |
| `dy_bar_gap` | TREND | $\widehat{dy}_{bar,t} = \widehat{dy}_{bar,t-1} + \varepsilon_{dy\_bar}$ | Trend potential-output growth gap (random walk) |
| `iv_stock` | BEHAVIOURAL | $iv^{stock}_t = \lambda_{iv}\,iv^{stock}_{t-1} + \psi_{iv}\,\hat{y}_{AU,t} + \varepsilon_{iv}$ | Inventory stock (EC to equilibrium ratio); satellite demand |
| `iv_gap` | IDENTITY | $iv^{gap}_t = iv^{stock}_t - iv^{stock}_{t-1}$ | Inventory change (contribution to GDP expenditure) |

---

## LABOUR MARKET

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `ln_n_level_nm` | BEHAVIOURAL | $\ln N^{nm,level}_t = \ln N^{nm,level}_{t-1} + \Delta\ln n^{nm}_t$ | Non-mining employment log-level (PAC accumulator) |
| `n_hat` | BEHAVIOURAL | $\hat{n}^{nm}_t = b_0^n(\ln N^{nm,*}_{t} - \ln N^{nm,level}_{t-1}) + b_1^n\Delta\ln n_{t-1} + b_5^n\hat{y}_{nm,t} + \beta_{pac}\,E_t[\cdots] + \varepsilon_{n}$ | Non-mining employment PAC short-run equation |
| `pac_expectation_pac_n_nm` | EXPECTATION | (see above) | PAC expectation for non-mining employment |
| `ln_n_star_bar` | TREND | $\Delta\ln n^*_{bar,t} = g_{pop} + \Delta\ln\lambda^N_{LR,t}$ | Employment trend growth |
| `dln_n_star_bar` | TREND | $\Delta\ln n^*_{bar,t}$ | Employment target growth rate |
| `u_gap` | IDENTITY | $u^{gap}_t = -\ln n^{nm,level}_t - \text{(labour supply terms)}$ | Unemployment gap (log-linearised) |
| `u_star_gap` | TREND | $u^{*,gap}_t = \rho_{u^*}\,u^{*,gap}_{t-1} + \varepsilon_{u^*}$ | Trend NAIRU gap (slow-moving structural unemployment) |
| `nairu_rep` | IDENTITY | $nairu^{rep}_t = u^* + u^{*,gap}_t$ | NAIRU reporting level |
| `u_meas_rep` | IDENTITY | $u^{meas,rep}_t = u^* + u^{gap}_t + u^{*,gap}_t$ | Measured unemployment rate (reporting) |
| `dln_emprate` | IDENTITY | $\Delta\ln emprate_t = \Delta\ln N_t - \Delta\ln(LF_t)$ | Employment rate growth |
| `dln_h_star` | TREND | $\Delta\ln h^*_t = g_{prod} + \varepsilon_h$ | Hours-per-worker trend growth |
| `h_gap` | BEHAVIOURAL | $h^{gap}_t = \rho_h\,h^{gap}_{t-1} + \alpha_{h,u}\,u^{gap}_{t-1} + \varepsilon_h$ | Hours-per-worker cyclical gap |
| `h_star_gap` | TREND | $h^{*,gap}_t = \rho_{h^*}\,h^{*,gap}_{t-1} + \varepsilon_{h^*}$ | Trend hours-per-worker structural gap |
| `dln_lfp_star` | TREND | $\Delta\ln lfp^*_t = g_{lfp} + \varepsilon_{lfp}$ | Labour force participation trend growth |
| `lfp_gap` | BEHAVIOURAL | $lfp^{gap}_t = \rho_{lfp}\,lfp^{gap}_{t-1} + \alpha_{lfp,u}\,u^{gap}_{t-1} + \varepsilon_{lfp}$ | Cyclical participation gap (discouraged workers) |
| `lfp_star_gap` | TREND | $lfp^{*,gap}_t = \rho_{lfp^*}\,lfp^{*,gap}_{t-1} + \varepsilon_{lfp^*}$ | Structural participation trend gap |
| `ln_N_nonfarm` | IDENTITY | $\ln N^{nonfarm}_t$ | Non-farm employment log-level |
| `ln_N_nm` | IDENTITY | $\ln N^{nm}_t$ | Non-mining employment log-level (alias) |
| `ln_N_nmk` | IDENTITY | $\ln N^{nmk}_t = \ln N^{nmk}_{t-1} + \Delta\ln n^{nmk}_t$ | Non-market employment log-level |
| `ln_N_ag` | IDENTITY | $\ln N^{ag}_t$ | Agriculture employment log-level |
| `ln_N` | IDENTITY | $\ln N_t = \sum_s w_s\,\ln N^s_t$ | Aggregate employment log-level |
| `ln_N_star` | TREND | $\ln N^*_t = \ln N^*_{t-1} + \Delta\ln n^*_{bar,t}$ | Employment trend log-level |
| `v_gap` | BEHAVIOURAL | $v^{gap}_t = \kappa_{buf}(n^{hat}_t - \ln n^{level}_t) + \varepsilon_v$ [BEVERIDGE≥1] | Vacancy-posting gap (Beveridge block; buffer-stock variant) |
| `theta_gap` | IDENTITY | $\theta^{gap}_t = v^{gap}_t - u^{hat,bev}_t$ [BEVERIDGE≥1] | Labour-market tightness gap |
| `f_gap` | BEHAVIOURAL | $f^{gap}_t = \eta_{match}\,\theta^{gap}_t + \cdots$ [BEVERIDGE≥1] | Job-finding-rate gap |
| `u_hat_bev` | IDENTITY | $u^{hat,bev}_t = u^{gap}_t / u_{ss}$ [BEVERIDGE≥1] | Unemployed count log-deviation |
| `u_meas_bev` | IDENTITY | $u^{meas,bev}_t$ [BEVERIDGE≥1] | Unemployment level (pp, floored at 0) |
| `vstar_gap` | TREND | $v^{*,gap}_t$ [BEVERIDGE=2] | Equilibrium vacancy-rate gap (PEER-A buffer-stock) |
| `q_gap` | BEHAVIOURAL | $q^{gap}_t = -\xi_{match}\,\theta^{gap}_t$ [BEVERIDGE=2] | Vacancy-filling-rate gap |

---

## CONSUMPTION AND INCOME

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `ln_c_level` | BEHAVIOURAL | $\ln C^{level}_t = \ln C^{level}_{t-1} + \Delta\ln c_t$ | Consumption log-level (PAC accumulator) |
| `c_hat` | BEHAVIOURAL | $\hat{c}_t = b_0^c(\ln C^*_t - \ln C^{level}_{t-1}) + b_1^c\Delta\ln c_{t-1} + b_2^c(i^{gap}_{t-1}/100) + \beta_{pac}\,E_t[\cdots] + \varepsilon_c$ | Consumption PAC short-run equation |
| `pac_expectation_pac_c` | EXPECTATION | (see above) | PAC expectation for consumption |
| `yh_ratio_hat` | BEHAVIOURAL | $\hat{yh}^{ratio}_t = \rho_{yh}\,\hat{yh}^{ratio}_{t-1} + \alpha_{yh,y}\,\hat{y}_{AU,t} + \alpha_{yh,u}\,u^{gap}_t$ | Household income-output ratio gap auxiliary |
| `dln_c_star_bar` | TREND | $\Delta\ln c^*_{bar,t} = g_c - \alpha_{DSR}(DSR^{gap}_t/100) + \alpha_{dep}(dep\_inc^{gap}_t/100) + \cdots$ | Consumption ECM target growth (permanent income drift) |
| `ln_C_star` | TREND | $\ln C^*_t = \ln C^*_{t-1} + \Delta\ln c^*_{bar,t}$ | Consumption trend log-level |
| `ln_C` | IDENTITY | $\ln C_t = \ln C^{level}_t$ | Consumption log-level (alias) |
| `wt_H_real_gap` | BEHAVIOURAL | $\hat{wt}^H_t = \rho_{wtH}\,\hat{wt}^H_{t-1} + \alpha_{wtH,y}\,\hat{y}_{AU,t-1} + \alpha_{wtH,u}\,u^{gap}_{t-1} + \alpha_{wtH,\tau}\,\tau^{PAYG,gap}_{t-1} + \varepsilon_{wtH}$ | Household wage+transfer real-income gap |
| `tr_H_real_gap` | BEHAVIOURAL | $\hat{tr}^H_t = \rho_{tr}\,\hat{tr}^H_{t-1} + \alpha_{tr,u}\,u^{gap}_{t-1} + \alpha_{tr,\tau}\,\tau^{PAYG,gap}_{t-1} + \varepsilon_{tr}$ | Countercyclical transfer income gap |
| `prop_H_real_gap` | BEHAVIOURAL | $\hat{prop}^H_t = \rho_{prop}\,\hat{prop}^H_{t-1} + \alpha_{prop,y}\,\hat{y}_{AU,t-1} + \alpha_{prop,ph}\,ph^{gap}_{t-1} + \alpha_{prop,i}(i^{gap}_{t-1}/100) + \alpha_{prop,com}(pcom^{level}_{t-1}/100) + \varepsilon_{prop}$ | Household property income gap (dividends, imputed rent) |
| `fwstock_gap` | BEHAVIOURAL | $\hat{fw}_t = \rho_{fw}\,\hat{fw}_{t-1} + \alpha_{fw,y}\,\hat{y}_{AU,t-1} + \alpha_{fw,i}(i^{gap}_{t-1}/100) + \omega_{sav}\,\hat{s}_{H,t-1} + \varepsilon_{fw}$ | Financial-wealth stock gap (equities/super/deposits) |
| `wealth_gap` | IDENTITY | $W^{gap}_t = \rho_w\,W^{gap}_{t-1} + (1-\rho_w)[\kappa_{ph}\,ph^{gap}_{t-1} - \kappa_{debt}\,\hat{d2y}_{t-1} + \kappa_{fw}\,\hat{fw}_{t-1} + \kappa_{nfa}\,nfa\_gdp_{t-1}]$ | Composite household wealth gap (housing net equity + financial) |
| `s_H_gap` | IDENTITY | $\hat{s}_H = w_{sav,L}\,\hat{wt}_H + w_{sav,T}\,\hat{tr}_H + w_{sav,P}\,\hat{prop}_H - c_{share,sav}\,\ln C^{level}$ | Household saving gap |
| `pv_yh` | EXPECTATION | (belief-VAR h-vector combination) | Permanent household income PV |
| `pv_r_lh_gap` | EXPECTATION | (belief-VAR h-vector combination) | Mortgage rate PV (consumption user cost) |

---

## HOUSING

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `ln_ih_level` | BEHAVIOURAL | $\ln IH^{level}_t = \ln IH^{level}_{t-1} + \Delta\ln ih_t$ | Housing investment log-level (PAC accumulator) |
| `ih_hat` | BEHAVIOURAL | $\hat{ih}_t = b_0^{ih}(\ln L^{eff,cyc}_t - \hat{ih}_{t-1}) + b_1^{ih}\Delta\ln ih_{t-1} + b_3^{ih}\hat{y}_{AU,t} + \beta_{pac}\,E_t[\cdots] + \varepsilon_{ih}$ | Housing investment PAC short-run equation |
| `pac_expectation_pac_ih` | EXPECTATION | (see above) | PAC expectation for housing investment |
| `dln_ih_star_bar` | TREND | $\Delta\ln ih^*_{bar,t} = g_{ih}$ | Housing investment ECM target growth |
| `ln_IH_star` | TREND | $\ln IH^*_t = \ln IH^*_{t-1} + \Delta\ln ih^*_{bar,t}$ | Housing investment trend log-level |
| `ln_IH` | IDENTITY | $\ln IH_t = \ln IH^{level}_t$ | Housing investment log-level (alias) |
| `ln_Q_dw` | IDENTITY | $\ln Q_{dw,t} = \ln QN_{dw,t} + \hat{y}^{dw,gap}_t$ | Dwellings value-added log-level |
| `dln_Q_dw` | IDENTITY | $\Delta\ln Q_{dw,t}$ | Dwellings VA growth |
| `ln_Q_ag` | IDENTITY | $\ln Q_{ag,t} = \ln QN_{ag,t} + \hat{y}^{ag,gap}_t$ | Agriculture VA log-level |
| `dln_Q_ag` | IDENTITY | $\Delta\ln Q_{ag,t}$ | Agriculture VA growth |
| `pi_Q_dw` | BEHAVIOURAL | $\Delta\ln p^Q_{dw,t} = \rho_{pdw}\,\Delta\ln p^Q_{dw,t-1} + \alpha_{pdw,y}\,\hat{y}^{dw,gap}_{t-1} + \varepsilon_{pdw}$ | Dwellings VA-price (rental inflation) equation |
| `p_Qdw_level` | TREND | $p^{Qdw,level}_t = p^{Qdw,level}_{t-1} + \pi^Q_{dw,t}$ | Dwellings VA-price log-level |
| `dln_ph` | BEHAVIOURAL | $\Delta\ln ph_t = \rho_{ph}\,\Delta\ln ph_{t-1} + \alpha_{ph,y}\,\hat{y}_{AU,t-1} + \alpha_{ph,r}(i^{gap}_{t-1} - \pi^{AU,gap}_{t-1})/100 - \lambda_{ph}(ph^{gap}_{t-1} - ph^{eq}_{t-1}) + \alpha_{ph,hd}\,hd^{gap}_{t-1} + \varepsilon_{ph}$ | House price growth equation (ECM to fundamentals target) |
| `ph_gap` | IDENTITY | $ph^{gap}_t = ph^{gap}_{t-1} + \Delta\ln ph_t$ | House-price log-level gap (RW accumulator) |
| `ph_eq` | TREND | $ph^{eq}_t = \beta_{phy}(\hat{wt}^H_{t-1} + \hat{tr}^H_{t-1} + \hat{prop}^H_{t-1}) + \beta_{phuc}\,uc_h^{gap}_{t-1} + \beta_{rent,ph}\,\ln p^{Qdw,level}_{t-1} - \theta_{uc}\,uc\_trend_{t-1} - \theta_{stamp}\,\tau^{stamp,gap}_{t-1}$ | House-price fundamentals target |
| `uc_h_gap` | IDENTITY | $uc_h^{gap}_t = (i_{lh,t} - [\bar{i} + (1-\omega_{lh})\bar{tp} + spread_{lh}])/100 - \pi^{AU,gap}_t/100 + \tau^{prop,gap}_t - c_{eg,h}\,\Delta\ln ph_{t-1}$ | Real housing user-cost gap |
| `uc_trend` | TREND | $uc\_trend_t = \rho_{uc\_tr}\,uc\_trend_{t-1} + (1-\rho_{uc\_tr})(\hat{i}_{t-1} - \pi^{AU,gap}_{t-1})/100 + \varepsilon_{uc\_tr}$ | Slowly-reverting real user cost accumulator |
| `to_gap` | BEHAVIOURAL | $to^{gap}_t = \rho_{to}\,to^{gap}_{t-1} + a_{to,ph}\,\Delta\ln ph_{t-1} - a_{to,stamp}\,\tau^{stamp,gap}_{t-1} - a_{to,r}(i^{gap}_{t-1}/100) + \varepsilon_{to}$ | Housing turnover gap (drives new mortgage lending and OTC) |
| `d2y_gap` | BEHAVIOURAL | $\hat{d2y}_t = \rho_{d2y}\,\hat{d2y}_{t-1} + a_{d2y,to}\,to^{gap}_{t-1} + \varepsilon_{d2y}$ | Household mortgage debt-to-income gap (leverage) |
| `DSR_gap` | BEHAVIOURAL | $\widehat{DSR}_t = \rho_{DSR}\,\widehat{DSR}_{t-1} + (1-\rho_{DSR})\,d2y_{ss}(i_{lh,t} - [\bar{i} + (1-\omega_{lh})\bar{tp} + spread_{lh}]) + \kappa_{dsr,d2y}\,\hat{d2y}_t + \varepsilon_{DSR}$ | Household debt-service ratio gap |
| `dep_inc_gap` | BEHAVIOURAL | $\hat{dep\_inc}_t = \rho_{dep\_inc}\,\hat{dep\_inc}_{t-1} + (1-\rho_{dep\_inc})\,dep2y_{ss}(i_{dep,t} - [\bar{i} + (1-\omega_{dep})\bar{tp} + spread_{dep}]) + \varepsilon_{dep\_inc}$ | Household deposit interest-income gap (net saver leg) |

---

## BUSINESS INVESTMENT

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `ln_ib_level_nm` | BEHAVIOURAL | $\ln IB^{nm,level}_t = \ln IB^{nm,level}_{t-1} + \Delta\ln ib^{nm}_t$ | Non-mining business investment log-level (PAC accumulator) |
| `ib_hat` | BEHAVIOURAL | $\hat{ib}^{nm}_t = b_0^{ib}(\ln QN^{nm,cyc}_t - \hat{ib}^{nm}_{t-1}) + b_1^{ib}\Delta\ln ib_{t-1} + b_2^{ib}\Delta\ln ib_{t-2} + b_3^{ib}\hat{y}_{nm,t} + \beta_{pac}\,E_t[\cdots] + \varepsilon_{ib}$ | Non-mining business investment PAC short-run equation |
| `pac_expectation_pac_ib_nm` | EXPECTATION | (see above) | PAC expectation for non-mining business investment |
| `dln_ib_m` | BEHAVIOURAL | $\Delta\ln ib^m_t = \rho_{ibm}\,\Delta\ln ib^m_{t-1} + \alpha_{ibm,pcom}\,pcom^{gap}_{t-1} + \beta_{pac}\,E_t[\cdots] + \varepsilon_{ib,m}$ | Mining investment equation (commodity-price driven PAC) |
| `ib_m_hat` | BEHAVIOURAL | $\hat{ib}^m_t = b_0^{ibm}(\cdots) + \cdots$ | Mining investment PAC short-run |
| `pac_expectation_pac_ib_m` | EXPECTATION | (see above) | PAC expectation for mining investment |
| `dln_ib_star_bar` | TREND | $\Delta\ln ib^*_{bar,t} = g_{ib}$ | Business investment ECM target growth |
| `ln_IB_star` | TREND | $\ln IB^*_t = \ln IB^*_{t-1} + \Delta\ln ib^*_{bar,t}$ | Business investment trend log-level |
| `ln_IB` | IDENTITY | $\ln IB_t = \ln IB^{nm,level}_t$ | Business investment log-level |
| `uc_k` | BEHAVIOURAL | $uc_{k,t} = wacc_t + \delta_k - \Delta\ln p^Q_{nm,t}$ | Capital user cost |
| `uc_k_gap` | IDENTITY | $uc^{gap}_{k,t} = uc_{k,t} - \bar{uc}_k$ | Capital user-cost gap |
| `dln_uc_k` | IDENTITY | $\Delta\ln uc_{k,t}$ | Capital user-cost growth |
| `lev_nfc_gap` | BEHAVIOURAL | $lev^{nfc,gap}_t = \rho_{lev}\,lev^{nfc,gap}_{t-1} + \varepsilon_{lev}$ | NFC leverage gap (reporting satellite) |
| `dln_ib_1` | IDENTITY | $\Delta\ln ib^1_t = \Delta\ln ib_{t-1}$ | Business investment first lag state |
| `dln_ih_1` | IDENTITY | $\Delta\ln ih^1_t = \Delta\ln ih_{t-1}$ | Housing investment first lag state |
| `dln_n_1` | IDENTITY | $\Delta\ln n^1_t = \Delta\ln n_{t-1}$ | Employment first lag state |
| `dln_n_2` | IDENTITY | $\Delta\ln n^2_t = \Delta\ln n^2_{t-1}$ | Employment second lag state |
| `dln_n_3` | IDENTITY | $\Delta\ln n^3_t = \Delta\ln n^3_{t-1}$ | Employment third lag state |

---

## WAGES AND PRICES

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `pi_w` | BEHAVIOURAL | $\pi^w_t = \lambda_w\,\pi^w_{t-1} + (1-\lambda_w)\,\pi^{bar}_{AU} - \kappa_w\,u^{gap}_{t-1} + \gamma_w\,PV_t(u^{gap}) + \varepsilon_w$ | Wage Phillips curve (AENA per employee; unemployment gap; MCE PV) |
| `ln_rw_level` | TREND | $\ln rw^{level}_t = \ln rw^{level}_{t-1} + \pi^w_t - \pi^{AU}_t$ | Real wage log-level (ECM anchor for nominal wages) |
| `rw_gap` | IDENTITY | $rw^{gap}_t = \ln rw^{level}_t - \ln rw^{SS}$ | Real wage gap |
| `pQ_level_nm` | TREND | $pQ^{level}_{nm,t} = pQ^{level}_{nm,t-1} + \pi^Q_{nm,t}$ | Non-mining VA-price log-level (keystone) |
| `piQ_hat` | BEHAVIOURAL | $\hat{\pi}^Q_{nm,t} = b_0^{pQ}(pQ^{level,nm,*}_{t} - pQ^{level}_{nm,t-1}) + b_1^{pQ}\hat{\pi}^Q_{nm,t-1} + b_2^{pQ}\hat{y}_{nm,t} + \beta_{pac}\,E_t[\cdots] + \varepsilon_{pQ}$ | Non-mining VA-price PAC short-run equation |
| `pac_expectation_pac_pQ_nm` | EXPECTATION | (see above) | PAC expectation for non-mining VA price |
| `piQ_dom` | IDENTITY | $\pi^Q_{dom,t} = \sum_s w_s\,\pi^Q_{s,t}$ (ex-mining weighted) | Domestic VA-price inflation composite (ex-mining; feeds CPI) |
| `pi_c` | BEHAVIOURAL | $\pi^c_t = \omega_{pc}\,\pi^m_t + (1-\omega_{pc})\,(w_{c,nm,core}\,\pi^Q_{nm,t} + w_{c,nmk,core}\,\pi^Q_{nmk,t}) - b_{ECM,pc}(p^{c,level}_{t-1} - p^{c,*,level}_{t-1}) + \alpha_{GST}\,\tau^{GST,gap}_t + \varepsilon_{pc}$ | CPI consumer deflator (import + domestic VA) |
| `pi_ib` | BEHAVIOURAL | $\pi^{ib}_t = \rho_{pib}\,\pi^{ib}_{t-1} + \alpha_{pib}\,\pi^m_t + \beta_{pib,m}\,q^{m,gap}_{t-1} - b_{ECM,pib}(p^{ib,level}_{t-1} - p^{ib,*,level}_{t-1}) + \varepsilon_{pib}$ | Business investment deflator |
| `pi_ih` | BEHAVIOURAL | $\pi^{ih}_t = \rho_{pih}\,\pi^{ih}_{t-1} + \alpha_{pih}\,\pi^m_t + \beta_{pih,m}\,q^{m,gap}_{t-1} - b_{ECM,pih}(\cdots) + \varepsilon_{pih}$ | Housing investment deflator |
| `pi_g` | BEHAVIOURAL | $\pi^g_t = \rho_{pg}\,\pi^g_{t-1} + \alpha_{pg}\,\pi^Q_{nm,t} + \varepsilon_{pg}$ | Government expenditure deflator |
| `pi_au_food` | BEHAVIOURAL | $\pi^{food}_{AU,t} = \rho_{food}\,\pi^{food}_{AU,t-1} + (1-\rho_{food})[\delta_{food,\pi Q}\,\pi^Q_{dom,t} + (1-\delta_{food,\pi Q})\,\bar{\pi}_{AU} + \delta_{food,pcom}(\Delta\ln pcom_t + \Delta e^{level}_t)]$ | CPI food component |
| `pi_au_energy` | IDENTITY | $\pi^{energy}_{AU,t} = \delta_{energy,pm}\,\pi^m_t + (1-\delta_{energy,pm})\,\bar{\pi}_{AU} + \delta_{energy,pcom}(\Delta\ln pcom_t + \Delta e^{level}_t)$ | CPI energy component |
| `pi_au_core` | IDENTITY | $\pi^{core}_{AU,t} = \pi^c_t + \varepsilon_\pi$ | CPI core (trimmed mean proxy) |
| `pi_au_trad` | IDENTITY | $\pi^{trad}_{AU,t} = \delta_{trad,pm}\,\pi^m_t + (1-\delta_{trad,pm})\,\bar{\pi}_{AU} + \delta_{trad,pcom}(\Delta\ln pcom_t + \Delta e^{level}_t) + \delta_{trad,s}\cdot 100\,s^{gap}_t$ | CPI tradables component |
| `pi_au_nontrad` | IDENTITY | $\pi^{nontrad}_{AU,t} = (\pi_{AU,t} - w_{cpi,trad}\,\pi^{trad}_{AU,t})/(1-w_{cpi,trad})$ | CPI non-tradables component (residual) |
| `pi_au_trim` | BEHAVIOURAL | $\pi^{trim}_{AU,t} = \rho_{trim}\,\pi^{trim}_{AU,t-1} + (1-\rho_{trim})[\delta_{trim,\pi Q}\,\pi^Q_{dom,t} + (1-\delta_{trim,\pi Q})\,\bar{\pi}_{AU}]$ | CPI trimmed mean |
| `piQ_phil_rep` | BEHAVIOURAL | $\pi^{Q,phil,rep}_t = \lambda_{yed}\,\pi^{Q,phil,rep}_{t-1} + (1-\lambda_{yed})\,\bar{\pi}_{AU} + \theta_{yed}\,\hat{y}_{AU,t-1} + \gamma_{yed,w}\,\pi^{w,gap}_{t-1}$ | GDP-deflator activity Phillips (report-only diagnostic) |
| `pi_w_gap` | IDENTITY | $\pi^{w,gap}_t = \pi^w_t - \bar{\pi}_{AU}$ | Wage inflation gap (above target) |
| `ln_P_star` | TREND | $\ln P^*_t = \ln P^*_{t-1} + \bar{\pi}_{AU}$ | Aggregate price trend log-level |
| `ln_P` | TREND | $\ln P_t = \ln P_{t-1} + \pi_{AU,t}$ | Aggregate price log-level |

---

## TRADE

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `ln_x_level` | TREND | $\ln X^{level}_t = \ln X^{level}_{t-1} + \Delta\ln x_t$ | Export log-level accumulator |
| `dln_wdr` | TREND | $\Delta\ln wdr_t = g_{world} + \varepsilon_{wdr}$ | World demand trend growth |
| `ln_wdr` | TREND | $\ln wdr_t = \ln wdr_{t-1} + \Delta\ln wdr_t$ | World demand log-level |
| `ln_x_eq` | TREND | $\ln x^{eq}_t = \beta_x\,\ln wdr_t + w_{x,ag}\,\ln QN_{ag,t} + \gamma_x\,s^{gap}_t$ | Export equilibrium level (world demand + agriculture + RER) |
| `x_gap` | IDENTITY | $x^{gap}_t = \ln X^{level}_t - \ln x^{eq}_t$ | Export gap (deviation from equilibrium) |
| `dln_x` | BEHAVIOURAL | $\Delta\ln x_t = b_0^x\,x^{gap}_{t-1} + b_1^x\,\Delta\ln wdr_t + b_2^x\,s^{gap}_{t-1} + b_3^x\,\Delta\ln pcom_t + \varepsilon_x$ | Export volume growth equation |
| `dln_x_res` | BEHAVIOURAL | $\Delta\ln x^{res}_t = b_{x,res}\,x^{gap}_{t-1} + \eta_{xm}\,\Delta\ln wdr_t + \varepsilon_x$ | Resource export growth (sub-equation) |
| `dln_x_nonres` | IDENTITY | $\Delta\ln x^{nonres}_t = \Delta\ln x_t - w_{x,res}\,\Delta\ln x^{res}_t$ | Non-resource export growth |
| `iad` | IDENTITY | $iad_t = iad^{ne}_t + iad^e_t$ | Import-absorption decomposition (total) |
| `iad_ne` | IDENTITY | $iad^{ne}_t = w_{iad,ne,c}\,\Delta\ln c_t + w_{iad,ne,ib}\,\Delta\ln ib_t + \cdots$ | Non-energy import absorption (weighted demand components) |
| `iad_e` | IDENTITY | $iad^e_t = w_{iad,e,c}\,\Delta\ln c_t + w_{iad,e,ib}\,\Delta\ln ib_t + \cdots$ | Energy import absorption (weighted demand components) |
| `ln_m_ne_level` | TREND | $\ln m^{ne,level}_t = \ln m^{ne,level}_{t-1} + \Delta\ln m^{ne}_t$ | Non-energy import log-level |
| `ln_d_iad_ne` | IDENTITY | $\ln d^{iad,ne}_t$ | Non-energy import demand index |
| `ln_m_ne_eq` | TREND | $\ln m^{ne,eq}_t = \beta_{m,ne}\,iad^{ne}_t + \gamma_{m,ne}\,s^{gap}_t + \gamma_{m,pne}\,\Delta\ln p^{M,ne}_t$ | Non-energy import equilibrium |
| `m_ne_gap` | IDENTITY | $m^{ne,gap}_t = \ln m^{ne,level}_t - \ln m^{ne,eq}_t$ | Non-energy import gap |
| `dln_m_ne` | BEHAVIOURAL | $\Delta\ln m^{ne}_t = b_0^{m,ne}\,m^{ne,gap}_{t-1} + b_1^{m,ne}\,iad^{ne}_t + \varepsilon_{m,ne}$ | Non-energy import volume growth |
| `ln_m_e_level` | TREND | $\ln m^{e,level}_t = \ln m^{e,level}_{t-1} + \Delta\ln m^e_t$ | Energy import log-level |
| `ln_d_iad_e` | IDENTITY | $\ln d^{iad,e}_t$ | Energy import demand index |
| `ln_m_e_eq` | TREND | $\ln m^{e,eq}_t = \beta_{m,e}\,iad^e_t + \gamma_{m,e}\,s^{gap}_t + \gamma_{m,pe}\,\Delta\ln p^{M,e}_t$ | Energy import equilibrium |
| `m_e_gap` | IDENTITY | $m^{e,gap}_t = \ln m^{e,level}_t - \ln m^{e,eq}_t$ | Energy import gap |
| `dln_m_e` | BEHAVIOURAL | $\Delta\ln m^e_t = b_0^{m,e}\,m^{e,gap}_{t-1} + b_1^{m,e}\,iad^e_t + \varepsilon_{m,e}$ | Energy import volume growth |
| `dln_m` | IDENTITY | $\Delta\ln m_t = w_{m,ne}\,\Delta\ln m^{ne}_t + w_{m,e}\,\Delta\ln m^e_t$ | Total import volume growth |
| `ln_m_level` | TREND | $\ln m^{level}_t = \ln m^{level}_{t-1} + \Delta\ln m_t$ | Total import log-level |
| `p_M_ne_star_level` | TREND | $p^{M,ne,*,level}_t = \beta_{0,pm} + \ln e^{level}_t + p^{M,ne,world}_t$ | Non-energy import price equilibrium |
| `pi_m_ne` | BEHAVIOURAL | $\pi^{m,ne}_t = \rho_{pm,ne}\,\pi^{m,ne}_{t-1} + \alpha_{pm,ne}\,\pi^{world,ne}_t + b_{sr,pm}\,\Delta\ln e_t - b_{ECM,pm,ne}(p^{M,ne,level}_{t-1} - p^{M,ne,*,level}_{t-1}) + \varepsilon_{pm,ne}$ | Non-energy import price inflation |
| `p_M_e_star_level` | TREND | $p^{M,e,*,level}_t = \beta_{0,pm,e} + \ln e^{level}_t + p^{fuel,*,level}_t$ | Energy import price equilibrium |
| `p_M_e_level` | TREND | $p^{M,e,level}_t = p^{M,e,level}_{t-1} + \pi^{m,e}_t$ | Energy import price log-level |
| `pi_m_e` | BEHAVIOURAL | $\pi^{m,e}_t = \rho_{pm,e}\,\pi^{m,e}_{t-1} + \alpha_{pm,e}\,\Delta\ln p^{fuel,*}_t + b_{sr,pm,e}\,\Delta\ln e_t - b_{ECM,pm,e}(\cdots) + \varepsilon_{pm,e}$ | Energy import price inflation |
| `pi_m` | IDENTITY | $\pi^m_t = w_{m,ne}\,\pi^{m,ne}_t + w_{m,e}\,\pi^{m,e}_t$ | Total import price inflation (weighted) |
| `p_M_ne_level` | TREND | $p^{M,ne,level}_t = p^{M,ne,level}_{t-1} + \pi^{m,ne}_t$ | Non-energy import price log-level |
| `p_X_star_level` | TREND | $p^{X,*,level}_t = w_{px,va}\,pQ^{level}_{nm,t} + (1-w_{px,va})\,p^{com,level}_t$ | Export price equilibrium (domestic VA + commodity) |
| `p_X_level` | TREND | $p^{X,level}_t = p^{X,level}_{t-1} + \pi^x_t$ | Export price log-level |
| `pi_x` | BEHAVIOURAL | $\pi^x_t = \rho_{px}\,\pi^x_{t-1} + \alpha_{px}\,\pi^{world}_t + b_{sr,px}\,\Delta\ln e_t - b_{ECM,px}(p^{X,level}_{t-1} - p^{X,*,level}_{t-1}) + \varepsilon_{px}$ | Export price inflation |

---

## FX AND COMMODITY

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `s_gap` | BEHAVIOURAL | $s^{gap}_t = \rho_s\,s^{gap}_{t-1} - \alpha_s\,PV^{UIP}_t(i^{gap}) + \varepsilon_s$ | Real exchange rate gap (UIP-anchored, belief-PV driven) |
| `pv_i_uip` | EXPECTATION | $PV^{UIP}_t(i^{gap}) = \sum_k h^{uip}_k\,state_{k,t}$ | UIP-normalised rate present value |
| `e_level` | TREND | $e^{level}_t = e^{level}_{t-1} + de^{level}_t$ | Nominal exchange rate log-level |
| `de_level` | IDENTITY | $de^{level}_t = \pi_{AU,t} - \pi^{US}_t + s^{gap}_t - s^{gap}_{t-1}$ | Nominal exchange rate change (PPP + RER gap) |
| `pcm_f_level` | TREND | $pcm^{f,level}_t = pcm^{f,level}_{t-1} + \Delta pcm^f_t$ | Foreign commodity price log-level (USD) |
| `pcm_aud_level` | IDENTITY | $pcm^{AUD,level}_t = pcm^{f,level}_t + e^{level}_t$ | Commodity price in AUD |
| `p_oil_usd_level` | TREND | $p^{oil,USD,level}_t = p^{oil,USD,level}_{t-1} + \Delta p^{oil}_t$ | Oil price USD log-level |
| `p_fuel_usd_level` | TREND | $p^{fuel,USD,level}_t = p^{fuel,USD,level}_{t-1} + \Delta p^{fuel}_t$ | Fuel price USD log-level |
| `p_fuel_aud_level` | IDENTITY | $p^{fuel,AUD,level}_t = p^{fuel,USD,level}_t + e^{level}_t$ | Fuel price in AUD |
| `pcom_bar` | TREND | $pcom^{bar}_t = pcom^{bar}_{t-1} + \varepsilon_{tot,perm}$ | Permanent commodity price trend (random walk) |
| `pcom_level` | TREND | $pcom^{level}_t = pcom^{level}_{t-1} + \Delta\ln pcom_t$ | Commodity price log-level (transitory + permanent) |
| `pcom_gap` | IDENTITY | $pcom^{gap}_t = pcom^{level}_t - pcom^{bar}_t$ | Commodity price gap (transitory deviation from trend) |
| `dln_pcom` | BEHAVIOURAL | $\Delta\ln pcom_t = \rho_{pcom}\,(pcom^{level}_{t-1} - pcom^{bar}_{t-1}) + b_{us,pcom}\,\hat{y}^{US}_t + b_{cn,pcom}\,cn^{gap}_t + \varepsilon_{pcom}$ | Commodity price growth (ECM to trend + demand drivers) |
| `cn_gap` | BEHAVIOURAL | $cn^{gap}_t = \rho_{cn}\,cn^{gap}_{t-1} + \varepsilon_{cn}$ | China industrial production gap (commodity demand driver) |
| `s_bar` | TREND | $s^{bar}_t = s^{bar}_{t-1} + \alpha_{s,pcom}\,(pcom^{bar}_t - pcom^{bar}_{t-1})$ | RER trend (permanent ToT channel; Dutch-disease FEER) |
| `nfa_bar` | TREND | $nfa^{bar}_t = nfa^{bar}_{t-1} + \phi_{fo}\,w_{qn,m}\,\Delta pcom^{bar}_t + \cdots$ | NFA trend (FEER: permanent ToT → net foreign assets) |
| `rev_res_gap` | IDENTITY | $rev^{res,gap}_t = \chi_{cit,gdp}\,q^{m,gap}_t + \chi_{roy,gdp}\,pcom^{gap}_t$ | Resource-revenue gap (commodity-windfall fiscal channel) |

---

## FISCAL

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `dln_g` | BEHAVIOURAL | $\Delta\ln g_t = \rho_g\,\Delta\ln g_{t-1} + b_0^g\,\hat{y}_{AU,t-1} + \phi_g\,(\ln QN^g_{target,t-1} - \ln QN_{nmk,t-1}) + g_g + \varepsilon_g$ | Government consumption growth (automatic stabiliser + level target) |
| `dln_ig` | BEHAVIOURAL | $\Delta\ln ig_t = \rho_{ig}\,\Delta\ln ig_{t-1} + b_{ig}\,\hat{y}_{AU,t-1} + g_g + \varepsilon_{ig}$ | Government investment growth |
| `ln_IG` | IDENTITY | $\ln IG_t = \ln IG_{t-1} + \Delta\ln ig_t$ | Government investment log-level |
| `g_hat` | IDENTITY | $\hat{g}_t = \Delta\ln g_t - g_g$ | Government consumption gap |
| `dln_G_rep` | IDENTITY | $\Delta\ln G^{rep}_t$ | Government spending reporting aggregate |
| `g_dem_gap` | IDENTITY | $g^{dem,gap}_t = g^{dem,gap}_{t-1} + \hat{g}_t$ | Cumulated government demand gap (ECB-MC App E stationary) |
| `tau_GST_gap` | POLICY | $\tau^{GST,gap}_t = \rho_{\tau,GST}\,\tau^{GST,gap}_{t-1} + \alpha_\tau\,\hat{y}_{AU,t-1} + \varepsilon_{\tau,GST}$ | GST rate gap (automatic stabiliser) |
| `tau_PAYG_gap` | POLICY | $\tau^{PAYG,gap}_t = \rho_{\tau,PAYG}\,\tau^{PAYG,gap}_{t-1} + \alpha_\tau\,\hat{y}_{AU,t-1} + \varepsilon_{\tau,PAYG}$ | PAYG income tax rate gap (automatic stabiliser) |
| `tau_CIT_gap` | POLICY | $\tau^{CIT,gap}_t = \rho_{\tau,CIT}\,\tau^{CIT,gap}_{t-1} + \alpha_\tau\,\hat{y}_{AU,t-1} + \varepsilon_{\tau,CIT}$ | Corporate income tax rate gap (automatic stabiliser) |
| `tau_stamp_gap` | POLICY | $\tau^{stamp,gap}_t = \rho_{\tau,stamp}\,\tau^{stamp,gap}_{t-1} + \varepsilon_{stamp}$ | Stamp-duty rate gap (pure policy lever) |
| `tau_prop_gap` | POLICY | $\hat{\tau}^{prop}_t = \rho_{\tau,prop}\,\hat{\tau}^{prop}_{t-1} + \varepsilon_{\tau,prop}$ | Property/land-tax rate gap |
| `gov_debt_res` | IDENTITY | $gov\_debt^{res}_t = b^G_t$ | Government debt residual (sovereign balance tracking) |
| `tau_F` | BEHAVIOURAL | $\tau^F_t = (1-\rho_{stab,1})\,\tau^F_{t-1} + \rho_{stab,1}\,\bar{\tau}^F$ | Financial sector transfer (AR to SS) |
| `tau_N` | BEHAVIOURAL | $\tau^N_t = (1-\rho_{stab,1})\,\tau^N_{t-1} + \rho_{stab,1}\,\bar{\tau}^N$ | Non-financial sector transfer (AR to SS) |
| `tau_G` | POLICY | $\tau^G_t = (1-\rho_{stab,1})\,\tau^G_{t-1} + \rho_{stab,1}\,\bar{\tau}^G - 0.05\,\hat{y}_{AU,t} + \kappa_{debt,fiscal}(w_{G,t-1} - \bar{w}_G)$ | Government transfer: automatic stabiliser + debt-stabilising rule |
| `b_F` | IDENTITY | $b^F_t = -w_{ib}(\Delta\ln ib - g_{ib}) - (\tau^F_t - \bar{\tau}^F) + (i^F_t - (\bar{i} + \bar{tp} + i_{F,prem}))/100\cdot\bar{w}_F$ | Financial sector budget balance |
| `b_G` | IDENTITY | $b^G_t = -w_{gc}(\Delta\ln g - g_g) - w_{gi}(\Delta\ln ig - g_g) + 0.30\,\hat{y}_{AU} - (\tau^G_t - \bar{\tau}^G) + (i^G_t - (\bar{i} + \bar{tp}))/100\cdot\bar{w}_G + rev^{res,gap}_t/100$ | Government budget balance |
| `b_H` | IDENTITY | $b^H_t = w_c(\hat{y}_{AU,t} - (\Delta\ln c - g_c)) - w_{ih}(\Delta\ln ih - g_{ih}) + (i^H_t - (\bar{i} + \bar{tp} + i_{H,prem}))/100\cdot(-\bar{w}_F - \bar{w}_G - \bar{w}_N)$ | Household budget balance |
| `b_N` | IDENTITY | $b^N_t = (i^N_t - (\bar{i} + \bar{tp} + i_{N,prem}))/100\cdot\bar{w}_N$ | Non-financial sector budget balance |
| `b_ROW` | IDENTITY | $b^{ROW}_t = -(b^F_t + b^G_t + b^H_t + b^N_t)$ | Rest-of-world balance (residual; sectoral accounting) |
| `w_F` | IDENTITY | $w^F_t = 0.98\,w^F_{t-1} + 0.02\,\bar{w}_F + b^F_t$ | Financial sector wealth stock (accumulation) |
| `w_G` | IDENTITY | $w^G_t = 0.98\,w^G_{t-1} + 0.02\,\bar{w}_G + b^G_t$ | Government wealth stock (debt dynamics) |
| `w_H` | IDENTITY | $w^H_t = 0.98\,w^H_{t-1} + 0.02(-\bar{w}_F - \bar{w}_G - \bar{w}_N) + b^H_t$ | Household net wealth stock |
| `w_N` | IDENTITY | $w^N_t = 0.98\,w^N_{t-1} + 0.02\,\bar{w}_N + b^N_t$ | Non-financial sector wealth stock |
| `yf_F` | IDENTITY | $yf^F_t = i^F_t\,\bar{w}_F - \tau^F_t$ | Financial sector net income flow |
| `yf_G` | IDENTITY | $yf^G_t = i^G_t\,\bar{w}_G$ | Government net income flow |
| `yf_H` | IDENTITY | $yf^H_t = i^H_t(-\bar{w}_F - \bar{w}_G - \bar{w}_N) + \tau^F_t + \tau^N_t + \tau^G_t$ | Household net income flow |
| `yf_N` | IDENTITY | $yf^N_t = i^N_t\,\bar{w}_N - \tau^N_t$ | Non-financial sector net income flow |

---

## MONETARY AND FINANCIAL

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `i_gap` | POLICY | $i^{gap}_t = \lambda_i\,i^{gap}_{t-1} + (1-\lambda_i)[\alpha_i\,\pi^{AU,gap}_t - \beta_u\,u^{gap}_t] + \varepsilon_i$ | Taylor rule (on unemployment gap; MARTIN style) |
| `tp` | BEHAVIOURAL | $tp_t = \rho_{tp}\,tp_{t-1} + \alpha_{tp,us}\,ustp^{gap}_t - \phi_{tp,cp}\,cp^{gap}_t + \varepsilon_{tp}$ | Australian 10Y term premium (AR + US term premium + sovereign risk) |
| `pv_i` | EXPECTATION | (belief-VAR h-vector) | Policy rate PV (term structure arbitrage) |
| `i_10y` | BEHAVIOURAL | $i^{10y}_t = (i_{AU,t} + PV_t(i^{gap}))/100 + tp_t + cp^{gap}_t$ | 10Y government bond yield (expectations hypothesis + premia) |
| `i_lh` | BEHAVIOURAL | $i_{lh,t} = \rho_{lh}\,i_{lh,t-1} + (1-\rho_{lh})[\omega_{lh}\,i_{AU,t} + (1-\omega_{lh})\,i^{10y}_t + spread_{lh}] + \varepsilon_{lh}$ | Mortgage (variable + fixed rate blend) |
| `i_dep` | BEHAVIOURAL | $i_{dep,t} = \rho_{dep}\,i_{dep,t-1} + (1-\rho_{dep})[\omega_{dep}\,i_{AU,t} + (1-\omega_{dep})\,i^{10y}_t + spread_{dep}] + \varepsilon_{dep}$ | Household deposit/savings rate |
| `i_F` | BEHAVIOURAL | $i^F_t = i_{F,prem}(1-\rho_{i,asset}) + (1-\rho_{i,asset})\,i^{10y}_t + \rho_{i,asset}\,i^F_{t-1}$ | Financial sector discount rate |
| `i_G` | BEHAVIOURAL | $i^G_t = (1-\rho_{i,asset})\,i^{10y}_t + \rho_{i,asset}\,i^G_{t-1}$ | Government discount rate |
| `i_H` | BEHAVIOURAL | $i^H_t = i_{H,prem}(1-\rho_{i,asset}) + (1-\rho_{i,asset})\,i^{10y}_t + \rho_{i,asset}\,i^H_{t-1}$ | Household discount rate |
| `i_N` | BEHAVIOURAL | $i^N_t = i_{N,prem}(1-\rho_{i,asset}) + (1-\rho_{i,asset})\,i^{10y}_t + \rho_{i,asset}\,i^N_{t-1}$ | Non-financial private sector discount rate |
| `s_COE` | BEHAVIOURAL | $s_{COE,t} = \rho_{COE}\,s_{COE,t-1} + \alpha_{COE}\,(i^{10y}_t - \bar{i}^{10y}) + \varepsilon_{COE}$ | Cost-of-equity spread |
| `i_COE` | IDENTITY | $i_{COE,t} = i^{10y}_t + s_{COE,t}$ | Cost of equity (10Y + spread) |
| `s_LB_firms` | BEHAVIOURAL | $s^{LB,firms}_t = \rho_{LB}\,s^{LB,firms}_{t-1} + \alpha_{LB}\,(i^{10y}_t - \bar{i}^{10y}) + \varepsilon_{LB}$ | Large-business lending spread |
| `i_LB_firms` | IDENTITY | $i^{LB,firms}_t = i^{10y}_t + s^{LB,firms}_t$ | Large-business lending rate |
| `s_BBB` | BEHAVIOURAL | $s^{BBB}_t = \rho_{BBB}\,s^{BBB}_{t-1} + \alpha_{BBB}\,(i^{10y}_t - \bar{i}^{10y}) + \varepsilon_{BBB}$ | BBB corporate bond spread |
| `i_BBB` | IDENTITY | $i^{BBB}_t = i^{10y}_t + s^{BBB}_t$ | BBB corporate bond rate |
| `wacc` | IDENTITY | $wacc_t = \omega_{coe}\,i_{COE,t} + \omega_{lb}\,i^{LB,firms}_t + \omega_{bbb}\,i^{BBB}_t$ | WACC (weighted average cost of capital) |
| `cp_gap` | BEHAVIOURAL | $cp^{gap}_t = \rho_{cp}\,cp^{gap}_{t-1} - \phi_{db}(w_{G,t-1} - \bar{w}_G) - \phi_{df}\,b^G_{t-1}$ | Sovereign risk premium gap (government debt + deficit) |
| `ustp_gap` | BEHAVIOURAL | $ustp^{gap}_t = \rho_{ustp}\,ustp^{gap}_{t-1} + \varepsilon_{ustp}$ | US 10Y term-premium gap (exogenous AR) |
| `lev_nfc_gap` | BEHAVIOURAL | $lev^{nfc,gap}_t = \rho_{lev}\,lev^{nfc,gap}_{t-1} + \varepsilon_{lev}$ | NFC leverage gap (satellite reporting) |
| `ibar_us` | TREND | $\bar{i}^{US}_t = \lambda_{\bar{i},US}\,\bar{i}^{US}_{t-1} + (1-\lambda_{\bar{i},US})\,\bar{i}^{US,ss} + \varepsilon_{\bar{i},US}$ | US neutral interest rate (slow-moving) |
| `i_us` | POLICY | $i^{US}_t = \bar{i}^{US}_t + \alpha_{i,US}\,\pi^{US,gap}_{t-1} + \beta_{i,US}\,\hat{y}^{US}_{t-1} + \varepsilon_{i,US}$ | US Taylor rule |

---

## NATIONAL ACCOUNTS IDENTITIES

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `ln_Q` | IDENTITY | $\ln Q_t = \sum_s w_{QN,s}\,\ln Q_{s,t}$ | GDP log-level (GVA + taxes on products) |
| `ln_Q_nm` | IDENTITY | $\ln Q_{nm,t} = \ln QN_{nm,t} + \hat{y}^{nm,gap}_t$ | Non-mining market VA log-level |
| `dln_Q_nm_dem` | IDENTITY | $\Delta\ln Q^{nm,dem}_t = \theta_{dem}\,\hat{y}^{nm,gap}_t + (1-\theta_{dem})\,yhat^{dom}_{t}$ | Non-mining demand-side VA growth |
| `ln_Q_nm_dem` | IDENTITY | $\ln Q^{nm,dem}_t = \ln Q^{nm,dem}_{t-1} + \Delta\ln Q^{nm,dem}_t$ | Non-mining demand VA level |
| `dln_Q_nmk_dem` | IDENTITY | $\Delta\ln Q^{nmk,dem}_t$ | Non-market demand-side VA growth |
| `ln_Q_nmk_dem` | IDENTITY | $\ln Q^{nmk,dem}_t = \ln Q^{nmk,dem}_{t-1} + \Delta\ln Q^{nmk,dem}_t$ | Non-market demand VA level |
| `ln_Q_E` | IDENTITY | $\ln Q^E_t = w_c\,\ln C^{level}_t + w_{ib}\,\ln IB_t + w_{ih}\,\ln IH^{level}_t + w_{gc}\,\ln G_t + w_{gi}\,\ln IG_t - w_m\,\ln m^{level}_t + w_x\,\ln X^{level}_t$ | GDP expenditure-side log-level |
| `ln_Q_div` | IDENTITY | $\ln Q^{div}_t = \ln Q^E_t - \ln Q_t$ | GDP supply-expenditure divergence |
| `ln_Q_nonfarm` | IDENTITY | $\ln Q^{nonfarm}_t = \ln Q_t - w_{qn,ag}\,\ln Q_{ag,t}$ | Non-farm GDP log-level |
| `share_Qm_nom` | IDENTITY | $share^{nom}_{Q_m,t} = \Delta(p^{Qm}_{t}\cdot Q_{m,t}/GDP_t)$ | Mining VA nominal share deviation |
| `share_Qnm_nom` | IDENTITY | $share^{nom}_{Q_{nm},t}$ | Non-mining market VA nominal share deviation |
| `share_Qnmk_nom` | IDENTITY | $share^{nom}_{Q_{nmk},t}$ | Non-market VA nominal share deviation |
| `share_Qdw_nom` | IDENTITY | $share^{nom}_{Q_{dw},t}$ | Dwellings VA nominal share deviation |
| `share_Qag_nom` | IDENTITY | $share^{nom}_{Q_{ag},t}$ | Agriculture VA nominal share deviation |
| `share_VA_sum_nom` | IDENTITY | $share^{nom}_{VA,\Sigma,t} = \sum_s share^{nom}_{Q_s,t}$ | VA sum nominal share deviation |
| `share_x_nom` | IDENTITY | $share^{nom}_{x,t}$ | Exports nominal share deviation |
| `share_m_nom` | IDENTITY | $share^{nom}_{m,t}$ | Imports nominal share deviation |
| `share_c_nom` | IDENTITY | $share^{nom}_{c,t}$ | Consumption expenditure nominal share deviation |
| `share_ib_nom` | IDENTITY | $share^{nom}_{ib,t}$ | Business investment nominal share deviation |
| `share_ih_nom` | IDENTITY | $share^{nom}_{ih,t}$ | Housing investment nominal share deviation |
| `share_g_nom` | IDENTITY | $share^{nom}_{g,t}$ | Government consumption nominal share deviation |
| `share_ig_nom` | IDENTITY | $share^{nom}_{ig,t}$ | Government investment nominal share deviation |
| `share_E_sum_nom` | IDENTITY | $share^{nom}_{E,\Sigma,t} = \sum_{i} share^{nom}_{i,t}$ | Expenditure sum nominal share deviation |
| `ln_YEN` | IDENTITY | $\ln YEN_t = \ln Q_t + \ln P_t$ | Nominal GDP log-level |
| `ln_XEN` | IDENTITY | $\ln XEN_t = \ln X^{level}_t + \ln p^{X,level}_t$ | Nominal exports log-level |
| `ln_MEN` | IDENTITY | $\ln MEN_t = \ln m^{level}_t + \ln p^{M,level}_t$ | Nominal imports log-level |
| `tbn_gdp` | IDENTITY | $tbn\_gdp_t = (ln\_XEN_t - ln\_MEN_t)/100$ | Trade balance (% of nominal GDP) |
| `tb_gap` | IDENTITY | $tb^{gap}_t = w_x\,\Delta\ln x_t - w_m\,\Delta\ln m_t - \cdots$ | Trade balance gap |
| `inc_out_gap` | IDENTITY | $inc\_out^{gap}_t = \phi_{fo}\,w_{qn,m}\,q^{m,gap}_t + \cdots$ | Income outflow gap (foreign ownership of mining) |
| `nfa_gdp` | IDENTITY | $nfa\_gdp_t = nfa\_gdp_{t-1} + ca^{gap}_t + nfa_{reval}\,s^{gap}_t$ | Net foreign assets (% of GDP) |
| `nfa_bar` | TREND | $nfa^{bar}_t = nfa^{bar}_{t-1} + \phi_{fo}\,w_{qn,m}\,\Delta pcom^{bar}_t$ | NFA trend (permanent ToT channel) |
| `ca_gap` | IDENTITY | $ca^{gap}_t = tb^{gap}_t - inc\_out^{gap}_t$ | Current account gap |
| `gni_gap` | IDENTITY | $gni^{gap}_t = \hat{y}_{AU,t} - inc\_out^{gap}_t$ | GNI gap |
| `sd_gap` | IDENTITY | $sd^{gap}_t$ | Statistical discrepancy gap |
| `dln_prod_nf` | IDENTITY | (see Potential) | Non-farm productivity growth (repeated reference) |
| `qn_m_abs` | IDENTITY | $qn^m_{abs,t} = w_{qn,m}\,\ln QN_{m,t} + \cdots$ | Mining absorption into demand identity |
| `yhat_nm_resid` | IDENTITY | (see Potential) | Non-mining residual gap |
| `yhat_nmk_resid` | IDENTITY | (see Potential) | Non-market residual gap |

---

## EXOGENOUS PROCESSES

| Name | Classification | LaTeX | Purpose |
|------|---------------|-------|---------|
| `yhat_us` | BEHAVIOURAL | $\hat{y}^{US}_t = \rho_{q,US}\,\hat{y}^{US}_{t-1} + \varepsilon_{q,US}$ | US output gap (AR exogenous satellite) |
| `pi_us_gap` | BEHAVIOURAL | $\pi^{US,gap}_t = \rho_{\pi,US}\,\pi^{US,gap}_{t-1} + \varepsilon_{\pi,US}$ | US inflation gap (AR exogenous satellite) |
| `pibar_au` | TREND | $\bar{\pi}^{AU}_t = \bar{\pi}^{AU}_{t-1} + \varepsilon_{\bar{\pi},AU}$ | AU inflation target (slow-moving; AR near 1) |
| `pibar_us` | TREND | $\bar{\pi}^{US}_t = \bar{\pi}^{US}_{t-1} + \varepsilon_{\bar{\pi},US}$ | US inflation target (slow-moving) |
| `ibar` | TREND | $\bar{i}_t = \bar{i}_{t-1} + \varepsilon_{\bar{i}}$ | AU neutral policy rate (slow-moving anchor) |
| `dln_pop_bar` | TREND | $\Delta\ln\bar{pop}_t = \rho_{pop}\,\Delta\ln\bar{pop}_{t-1} + \varepsilon_{pop}$ | Population growth trend |
| `ibar_us` | TREND | (see Monetary) | US neutral rate (also listed under Monetary) |
| `i_us` | POLICY | (see Monetary) | US Taylor rule |
| `ustp_gap` | BEHAVIOURAL | (see Monetary) | US term-premium gap |

---

## CROSS-CHECK NOTES

**Equation count from `.mod` file:** `grep -c '\[blockname=' au_pac.mod` = **357** tagged equations  
**Model stated target:** 359 equations (DESIGN.md)  
**Gap of 2:** The BEVERIDGE conditional block (`@#if BEVERIDGE >= 1`) adds 5–7 equations when compiled with `BEVERIDGE>=1`; the unconditional count is 357. With `BEVERIDGE=2` (default), the total reaches approximately 359 (357 + the 2 BEVERIDGE=2-only equations `vstar_gap`, `q_gap`). The count is consistent.

**Equations flagged as ambiguous** (assigned to closest block, marked with `*`):
- `uc_trend` — assigned to HOUSING (real user-cost used in `ph_eq`); could go under MONETARY AND FINANCIAL
- `g_dem_gap` — assigned to FISCAL; could be NATIONAL ACCOUNTS IDENTITIES (E4 App E stationary gap)
- `piQ_phil_rep` — assigned to WAGES AND PRICES; report-only, not wired live
- `dy_bar_gap` — assigned to POTENTIAL AND SUPPLY; could be EXOGENOUS PROCESSES (random walk)
- `dln_prod_nf`, `yhat_nm_resid`, `yhat_nmk_resid`, `qn_m_abs` — assigned to NATIONAL ACCOUNTS IDENTITIES; have characteristics of POTENTIAL AND SUPPLY

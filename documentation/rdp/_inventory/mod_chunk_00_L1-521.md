# au_pac.mod — Chunk 00: Lines 1–521

**Scope:** Lines 1–521 of `dynare/au_pac.mod`.
This chunk covers the preprocessor header, the `var` block (L60–326), and the opening portion of the `parameters` block (L327–521, which continues past line 521).
The Dynare `model;` block begins at line 1854; consequently **this chunk contains no equations**.

---

## Equations

No equations fall within lines 1–521. The `model;` block begins at line 1854.

---

## Variables

Declared in the `var` block, lines 60–326. Total: **234 endogenous variables** (230 unconditional + 7 BEVERIDGE-gated, of which 5 require `BEVERIDGE >= 1` and 2 require `BEVERIDGE == 2`; all are always-declared in the preprocessor sense when the default `BEVERIDGE = 2` is in force, giving 237 slots, but 3 overlap with the `BEVERIDGE >= 1` set so the net declared count is 237).

> Convention: `ln_X` denotes a log-level; `dln_X` denotes a log-difference (quarter-on-quarter growth rate); `X_gap` denotes a log-deviation from trend/steady-state; `X_hat` denotes a deviation from SS (may be level or log depending on context); `X_bar` denotes a trend or long-run value.

### Always-declared variables (unconditional on BEVERIDGE)

| Symbol | Description / comment |
|---|---|
| `b_F` | Finance-sector belief weight |
| `b_G` | Government belief weight |
| `b_H` | Household belief weight |
| `b_N` | Non-mining belief weight |
| `b_ROW` | Rest-of-world belief weight |
| `c_hat` | Consumption gap (log-deviation from trend) |
| `dln_c` | Log-difference of real private consumption |
| `dln_c_star_bar` | Log-difference of consumption trend |
| `dln_g` | Log-difference of real government consumption |
| `dln_ig` | Log-difference of real public investment |
| `dln_ib` | Log-difference of real business investment |
| `dln_ib_1` | One-period lag of `dln_ib` (PAC state) |
| `dln_ib_star_bar` | Log-difference of business investment trend |
| `dln_ih` | Log-difference of real residential investment |
| `dln_ih_1` | One-period lag of `dln_ih` (PAC state) |
| `dln_ih_star_bar` | Log-difference of residential investment trend |
| `dln_k` | Log-difference of aggregate capital stock |
| `dln_m` | Log-difference of real imports |
| `dln_n` | Log-difference of employment |
| `dln_n_1` | One-period lag of `dln_n` (PAC state) |
| `dln_n_2` | Two-period lag of `dln_n` (PAC state) |
| `dln_n_3` | Three-period lag of `dln_n` (PAC state) |
| `dln_n_star_bar` | Log-difference of employment trend |
| `dln_pcom` | Log-difference of commodity price index |
| `cn_gap` | Non-market consumption gap |
| `dln_ph` | Log-difference of house price index |
| `dln_prod` | Log-difference of labour productivity |
| `dln_lambdaN` | Log-difference of labour-augmenting technology |
| `dln_uc_k` | Log-difference of user cost of capital |
| `dln_ulc` | Log-difference of unit labour cost |
| `dln_x` | Log-difference of real exports |
| `dln_y_star` | Log-difference of aggregate output trend |
| `dln_y_star_m` | Log-difference of mining output trend |
| `dln_y_star_nm` | Log-difference of non-mining output trend |
| `dln_y_star_nmk` | Log-difference of non-market output trend |
| `dln_y_star_dw` | Log-difference of dwellings output trend |
| `dy_bar_gap` | Change in the output gap (first difference of `yhat_au`) |
| `i_10y` | 10-year government bond yield |
| `i_BBB` | BBB corporate bond rate |
| `i_COE` | Cost of equity |
| `i_F` | Finance-sector interest rate |
| `i_G` | Government borrowing rate |
| `i_H` | Household mortgage rate |
| `i_LB_firms` | Large-business lending rate |
| `i_N` | Non-mining lending rate |
| `i_au` | RBA cash rate (policy rate) |
| `i_gap` | Cash rate gap (deviation from neutral) |
| `i_lh` | Long-run household lending rate |
| `iad` | Investment in advertising/intangibles (total) |
| `iad_e` | Energy-sector component of `iad` |
| `dln_m_ne` | Log-difference of non-energy imports |
| `dln_m_e` | Log-difference of energy imports |
| `ln_m_ne_level` | Log-level of non-energy imports |
| `ln_m_e_level` | Log-level of energy imports |
| `ln_d_iad_ne` | Log-level of non-energy IAD |
| `ln_d_iad_e` | Log-level of energy IAD |
| `ln_m_ne_eq` | Equilibrium log-level of non-energy imports |
| `ln_m_e_eq` | Equilibrium log-level of energy imports |
| `m_ne_gap` | Non-energy import gap |
| `m_e_gap` | Energy import gap |
| `pi_m_ne` | Inflation rate of non-energy import prices |
| `pi_m_e` | Inflation rate of energy import prices |
| `ib_hat` | Business investment gap (deviation from trend) |
| `ibar` | Neutral/natural interest rate |
| `ih_hat` | Residential investment gap |
| `ln_P` | Log price level (domestic) |
| `ln_P_star` | Log price level (foreign/US) |
| `ln_QN_g` | Log of nominal GDP (in levels) |
| `yhat_nm` | Non-mining output gap |
| `q_m_gap` | Mining output gap |
| `yhat_nmk_gap` | Non-market sector output gap |
| `yhat_dw_gap` | Dwellings sector output gap |
| `yhat_E` | Expenditure-side output gap |
| `sd_gap` | Services-deflator gap |
| `yhat_div` | Divisia-weighted bottom-up GDP primitive |
| `dln_Q_nm_dem` | Log-difference of non-mining demand-side output |
| `yhat_nm_resid` | Non-mining ECF residual identity gap |
| `dln_Q_nmk_dem` | Log-difference of non-market demand-side output |
| `yhat_nmk_resid` | Non-market ECF residual identity gap |
| `qn_m_abs` | Absolute level of mining output (report use) |
| `iv_gap` | Inventory gap |
| `tb_gap` | Trade balance gap |
| `nfa_gdp` | Net foreign assets as share of GDP |
| `nfa_bar` | Equilibrium NFA-to-GDP ratio (FEER anchor) |
| `ca_gap` | Current account gap |
| `share_Qm_nom` | Nominal share of mining VA in GDP |
| `share_Qnm_nom` | Nominal share of non-mining market VA in GDP |
| `share_Qnmk_nom` | Nominal share of non-market VA in GDP |
| `share_Qdw_nom` | Nominal share of dwellings VA in GDP |
| `share_Qag_nom` | Nominal share of agriculture VA in GDP |
| `share_VA_sum_nom` | Sum of all VA nominal shares (identity check) |
| `share_x_nom` | Nominal share of exports in GDP |
| `share_m_nom` | Nominal share of imports in GDP |
| `share_c_nom` | Nominal share of consumption in GDP |
| `share_ib_nom` | Nominal share of business investment in GDP |
| `share_ih_nom` | Nominal share of residential investment in GDP |
| `share_g_nom` | Nominal share of government spending in GDP |
| `share_ig_nom` | Nominal share of public investment in GDP |
| `share_E_sum_nom` | Sum of all expenditure nominal shares (identity check) |
| `pcom_gap` | Commodity price gap (deviation from trend) |
| `pcom_bar` | Commodity price trend (I(1) random walk) |
| `pcom_level` | Commodity price level |
| `ib_m_hat` | Mining business investment gap |
| `cf_ibm_gap` | Mining investment cash-flow gap |
| `dln_ib_m` | Log-difference of real mining business investment |
| `dln_k_m` | Log-difference of mining capital stock |
| `dln_k_nm` | Log-difference of non-mining capital stock |
| `dln_Q_m` | Log-difference of mining real value added |
| `ln_N_m` | Log-level of mining employment |
| `pi_Q_m` | Mining VA price inflation |
| `dln_Q_nmk` | Log-difference of non-market real value added |
| `ln_N_nmk` | Log-level of non-market employment |
| `dln_y_star_ag` | Log-difference of agriculture output trend |
| `yhat_ag_gap` | Agriculture output gap |
| `dln_Q_ag` | Log-difference of agriculture real value added |
| `ln_N_ag` | Log-level of agriculture employment |
| `yhat_nonfarm` | Non-farm output gap (report-only) |
| `dln_prod_nf` | Log-difference of non-farm labour productivity (report-only) |
| `dln_k_g` | Log-difference of public capital stock |
| `dln_k_dw` | Log-difference of dwellings capital stock |
| `hd_gap` | Housing demand gap |
| `dln_y_star_dw_rep` | Log-difference of dwellings trend (report version) |
| `pi_Q_dw` | Dwellings VA price inflation (rental price) |
| `ln_c_level` | Log-level of real private consumption |
| `ln_ib_level` | Log-level of real business investment |
| `ln_ih_level` | Log-level of real residential investment |
| `ln_n_level` | Log-level of employment |
| `ln_lambdaN` | Log-level of labour-augmenting technology |
| `ln_lambdaN_LR` | Long-run equilibrium of `ln_lambdaN` |
| `dln_wdr` | Log-difference of the world demand for resources |
| `dln_x_res` | Log-difference of resource exports |
| `dln_x_nonres` | Log-difference of non-resource exports |
| `n_hat` | Employment gap (log-deviation from trend) |
| `ln_ib_level_nm` | Log-level of non-mining business investment |
| `ln_n_level_nm` | Log-level of non-mining employment |
| `pac_expectation_pac_c` | PAC belief state for consumption |
| `pac_expectation_pac_ih` | PAC belief state for residential investment |
| `pac_expectation_pac_pQ_nm` | PAC belief state for non-mining VA price |
| `pac_expectation_pac_ib_nm` | PAC belief state for non-mining business investment |
| `pac_expectation_pac_ib_m` | PAC belief state for mining business investment |
| `pac_expectation_pac_n_nm` | PAC belief state for non-mining employment |
| `ph_gap` | House price gap |
| `piQ` | GDP deflator inflation (aggregate) |
| `piQ_dom` | Domestic (ex-mining) GDP deflator inflation |
| `piQ_hat` | GDP deflator gap |
| `pi_au` | Australian CPI inflation |
| `pi_au_gap` | CPI inflation gap (deviation from target) |
| `pi_au_food` | CPI food component inflation |
| `pi_au_energy` | CPI energy component inflation |
| `pi_au_core` | CPI core (trimmed mean basis) inflation |
| `pi_au_trad` | CPI tradables component inflation |
| `pi_au_nontrad` | CPI non-tradables component inflation |
| `pi_au_trim` | CPI trimmed-mean inflation |
| `dln_pop_bar` | Log-difference of trend population |
| `nmk_trend` | Non-market sector trend |
| `i_us` | US federal funds rate |
| `ibar_us` | US neutral rate |
| `ustp_gap` | US term premium gap |
| `tau_GST_gap` | GST rate gap |
| `tau_PAYG_gap` | PAYG income tax rate gap |
| `tau_CIT_gap` | Corporate income tax rate gap |
| `tau_stamp_gap` | Stamp duty rate gap |
| `DSR_gap` | Debt-service ratio gap |
| `d2y_gap` | Debt-to-income ratio gap |
| `to_gap` | Turnover (housing) gap |
| `wt_H_real_gap` | Real household wealth gap |
| `tr_H_real_gap` | Real household transfer income gap |
| `prop_H_real_gap` | Real household property income gap |
| `fwstock_gap` | Foreign wealth stock gap |
| `wealth_gap` | Total household wealth gap |
| `s_H_gap` | Household saving rate gap |
| `BLR_hat` | Bank lending rate gap |
| `MAPI_hat` | Mortgage affordability price index gap |
| `MAPU_hat` | Mortgage affordability utilisation gap |
| `pi_c` | Consumption deflator inflation |
| `pi_g` | Government spending deflator inflation |
| `pi_w_m` | Mining wage inflation |
| `pi_w_nmk` | Non-market wage inflation |
| `rev_res_gap` | Resource-revenue gap |
| `gov_debt_res` | Government debt residual (fiscal rule) |
| `inc_out_gap` | Income-output gap |
| `gni_gap` | Gross national income gap |
| `pi_ib` | Business investment deflator inflation |
| `pi_ih` | Residential investment deflator inflation |
| `pi_m` | Import price inflation |
| `pi_us` | US CPI inflation |
| `pi_us_gap` | US inflation gap |
| `pi_w` | Aggregate wage inflation |
| `pi_w_gap` | Wage inflation gap |
| `pi_x` | Export price inflation |
| `pibar_au` | Inflation target (belief) — Australian |
| `pibar_us` | Inflation target (belief) — US |
| `pv_c_aux` | PV auxiliary state for consumption belief |
| `pv_i` | Present value of interest rate (bond pricing) |
| `pv_i_uip` | Present value of UIP interest differential |
| `pv_ib_aux` | PV auxiliary state for business investment belief |
| `pv_ih_aux` | PV auxiliary state for residential investment belief |
| `pv_n_aux` | PV auxiliary state for employment belief |
| `pv_piQ_aux` | PV auxiliary state for GDP deflator belief |
| `pv_rKB_aux` | PV auxiliary state for rental rate of capital belief |
| `pv_r_lh_gap` | PV of real long-horizon interest rate gap |
| `pv_u_gap` | PV of unemployment gap (PAC forward-looking term) |
| `pv_yh` | PV of income (forward-looking consumption term) |
| `rKB_hat` | Rental rate of capital gap |
| `rw_gap` | Real wage gap |
| `ln_rw_level` | Log-level of real wage (anchor, I(1)) |
| `lev_nfc_gap` | Non-financial corporate leverage gap |
| `s_BBB` | BBB credit spread |
| `s_COE` | Cost-of-equity spread |
| `s_LB_firms` | Large-business lending spread |
| `s_gap` | Nominal exchange rate gap |
| `s_bar` | Equilibrium exchange rate (FEER) |
| `tau_F` | Finance-sector tax rate |
| `tau_G` | Government tax rate |
| `tau_N` | Non-mining tax rate |
| `tp` | Term premium |
| `u_gap` | Unemployment gap (u − u*) |
| `u_star_gap` | NAIRU gap |
| `dln_emprate` | Log-difference of employment rate |
| `lfp_star_gap` | Equilibrium labour force participation gap |
| `dln_h_star` | Log-difference of trend hours worked per person |
| `dln_lfp_star` | Log-difference of equilibrium LFP rate |
| `nairu_rep` | NAIRU (report, in levels) |
| `lfp_gap` | Labour force participation gap |
| `h_gap` | Average hours worked gap |
| `u_meas_rep` | Measured unemployment rate (report) |
| `uc_k` | User cost of capital |
| `uc_k_gap` | User cost of capital gap |
| `w_F` | Finance-sector wage |
| `w_G` | Government-sector wage |
| `w_H` | Household-sector wage |
| `w_N` | Non-mining-sector wage |
| `wacc` | Weighted average cost of capital |
| `x_gap` | Export gap |
| `yf_F` | Finance-sector output gap |
| `yf_G` | Government-sector output gap |
| `yf_H` | Household-sector output gap |
| `yf_N` | Non-mining-sector output gap |
| `yh_ratio_hat` | Household income ratio gap |
| `yhat_au` | Australian aggregate output gap |
| `yhat_dom` | Domestic demand gap |
| `yhat_us` | US output gap |
| `de_level` | Log-level deviation of exchange rate |
| `dln_G_rep` | Log-difference of government spending (report) |
| `g_dem_gap` | E4: stationary cumulated government-demand gap (live counterpart of the `g_gap` companion state) |

### BEVERIDGE-gated variables (`@#if BEVERIDGE >= 1`)

| Symbol | Description (verbatim comment) |
|---|---|
| `v_gap` | log-deviation of VACANCIES (firms' unmet labour demand); SS=0 |
| `theta_gap` | labour-market tightness gap = ln(V/U) = v_gap − u_hat_bev; SS=0 |
| `f_gap` | job-finding-rate gap from the matching function; SS=0 |
| `u_hat_bev` | log-deviation of the UNEMPLOYED COUNT (= u_gap / u_ss); SS=0 |
| `u_meas_bev` | report-only CONVEX unemployment LEVEL (pp), floored at 0; SS=u_star_ss |

### BEVERIDGE-gated variables (`@#if BEVERIDGE == 2`)

| Symbol | Description (verbatim comment) |
|---|---|
| `vstar_gap` | PEER-A: EQUILIBRIUM vacancy-rate gap (v* consistent with u=u*); SS=0 |
| `q_gap` | PEER-A: vacancy-FILLING-rate gap = −xi_match*theta_gap (falls with tightness); SS=0 |

**Total declared variables in L60–326:** 237 (230 unconditional + 5 BEVERIDGE≥1 + 2 BEVERIDGE=2; all active under production default `BEVERIDGE=2`).

---

## Parameters

Declared in the `parameters` block beginning at line 327; the declaration continues past line 521. The entries below cover **only the symbols declared through line 521**.

> Parameters are listed with their symbol, group/purpose, and any value assigned in the parameter-assignment section (which begins at line 903 — outside this chunk). Two parameters have their values assigned **within** this chunk's assignment section (L903+): `a_pQ_GST = 0.05`, `gamma_ulc = 0.2848`, `gamma_uck = 0.2330`, `a_c_PAYG = -0.1` — these appear in the assignment section that overlaps with the chunk boundary and are noted where relevant.

### Short-run dynamics / error-correction coefficients (a_* family)

| Symbol | Purpose |
|---|---|
| `a_c_i` | Interest rate semi-elasticity in consumption ECM |
| `a_c_PAYG` | PAYG tax effect on consumption (assigned −0.1 in L907) |
| `a_c_pi` | Inflation effect on consumption ECM |
| `a_c_u` | Unemployment effect on consumption ECM |
| `a_c_y` | Output effect on consumption ECM |
| `a_c_yh` | Household income effect on consumption ECM |
| `a_c_w` | Wealth effect on consumption ECM |
| `beta_cl` | Consumption: liquid-asset beta (HtM saving decomposition) |
| `beta_ct` | Consumption: total wealth beta |
| `beta_cp` | Consumption: permanent income beta |
| `a_ib_CIT` | Corporate tax effect on business investment ECM |
| `a_ib_pi` | Inflation effect on business investment ECM |
| `a_ib_u` | Unemployment effect on business investment ECM |
| `a_ib_y` | Output effect on business investment ECM |
| `a_ih_i` | Interest rate effect on residential investment ECM |
| `a_ih_pi` | Inflation effect on residential investment ECM |
| `a_ih_u` | Unemployment effect on residential investment ECM |
| `a_ih_y` | Output effect on residential investment ECM |
| `a_n_i` | Interest rate effect on employment ECM |
| `a_n_pi` | Inflation effect on employment ECM |
| `a_n_pop` | Population effect on employment ECM |
| `a_n_u` | Unemployment effect on employment ECM |
| `a_n_y` | Output effect on employment ECM |
| `a_pQ_GST` | GST passthrough into VA price (assigned 0.05 in L903) |
| `a_pQ_i` | Interest rate effect on VA price ECM |
| `a_pQ_pi` | Inflation effect on VA price ECM |
| `a_pQ_u` | Unemployment effect on VA price ECM |
| `a_pQ_w` | Wage effect on VA price ECM |
| `a_pQ_y` | Output effect on VA price ECM |
| `a_rKB_CIT` | Corporate tax effect on rental rate of capital |
| `a_rKB_i` | Interest rate effect on rental rate of capital |
| `a_rKB_uc` | User-cost effect on rental rate of capital |
| `uc_k_ss` | Steady-state user cost of capital |
| `a_yh_u` | Unemployment effect on household income ratio |
| `a_yh_y` | Output effect on household income ratio |

### Monetary policy / financial

| Symbol | Purpose |
|---|---|
| `alpha_c_r` | Real interest rate weight in consumption |
| `alpha_i` | Taylor rule: output-gap coefficient |
| `alpha_i_live` | Taylor rule: output-gap coefficient for live rule (raised to 1.04 if STRONG_TAYLOR=1) |
| `alpha_k` | Capital share in CES production function |

### Trend growth rates (balanced-growth path)

| Symbol | Purpose |
|---|---|
| `g_lambdaN` | Trend growth rate of labour-augmenting technology (%/quarter) |
| `g_pop` | Trend population growth rate (%/quarter) |
| `g_prod` | Trend labour productivity growth rate (%/quarter) |
| `g_y` | Trend output growth rate (%/quarter) |
| `g_c` | Trend consumption growth rate (%/quarter) |
| `g_ib` | Trend business investment growth rate (%/quarter) |
| `g_ih` | Trend residential investment growth rate (%/quarter) |
| `g_x` | Trend exports growth rate (%/quarter) |
| `g_m` | Trend imports growth rate (%/quarter) |
| `g_g` | Trend government spending growth rate (%/quarter) |
| `g_world` | Trend world demand growth rate (%/quarter) |
| `g_qm` | Trend mining output growth rate (%/quarter) |
| `g_qnm` | Trend non-mining output growth rate (%/quarter) |

### Industry weights and composition

| Symbol | Purpose |
|---|---|
| `w_qn_m` | Mining VA weight in aggregate output |
| `w_qn_nm` | Non-mining market VA weight in aggregate output |
| `w_qn_nmk` | Non-market VA weight in aggregate output |
| `w_qn_dw` | Dwellings VA weight in aggregate output |
| `rho_ynm` | Non-mining output AR coefficient (persistence) |
| `alpha_nm` | Non-mining CES factor share |
| `w_k_m` | Mining capital weight |
| `eta_xm` | Export elasticity w.r.t. mining output |
| `w_x_res` | Resource-export weight in total exports |
| `w_x_ag` | Agricultural-export weight in total exports |
| `b_xres` | Resource-export ECM speed |
| `omega_m_imp` | Import-price passthrough elasticity |
| `phi_mcapex_dom` | Mining capex domestic-content share |
| `w_ib_m` | Mining investment weight in total investment |
| `w_pq_nm` | Non-mining VA price weight |
| `w_pq_m` | Mining VA price weight |
| `w_ib_nm` | Non-mining investment weight in total investment |
| `share_n_nm` | Non-mining employment share |
| `share_n_m` | Mining employment share |
| `share_n_nmk` | Non-market employment share |
| `share_n_ag` | Agriculture employment share |

### Mining dynamics

| Symbol | Purpose |
|---|---|
| `rho_qm` | Mining output AR coefficient |
| `psi_qm` | Mining output response to commodity prices |
| `psi_qm_wd` | Mining output response to world demand |
| `rho_qm_belief` | Mining output belief AR coefficient |
| `psi_qm_wd_belief` | Mining output belief response to world demand |
| `lambda_q_us_belief` | US output weight in mining belief projection |
| `rho_pcomgap` | Commodity price gap AR coefficient |
| `lambda_pcom` | Commodity price ECM speed |
| `s_rent_m` | Mining sector rent share |
| `theta_ibm_cf` | Mining investment cash-flow sensitivity |
| `sigma_ibm` | Mining investment volatility scaling |
| `b0_ibm` | Mining investment ECM speed (b0 coefficient) |
| `b1_ibm` | Mining investment PAC lead weight (b1) |
| `b3_ibm` | Mining investment error-correction lag weight (b3) |
| `delta_k_m` | Mining capital depreciation rate |
| `kappa_qk_m` | Mining output elasticity w.r.t. capital |
| `delta_k_g` | Public capital depreciation rate |
| `kappa_qk_g` | Public services output elasticity w.r.t. public capital |

### PAC belief projection h_pac weights: term-to-bond (ttb)

| Symbol | Purpose |
|---|---|
| `w_ttb4` | PAC belief weight on 4-quarter-ahead bond rate |
| `w_ttb5` | PAC belief weight on 5-quarter-ahead bond rate |
| `w_ttb6` | PAC belief weight on 6-quarter-ahead bond rate |
| `w_ttb7` | PAC belief weight on 7-quarter-ahead bond rate |
| `w_ttb8` | PAC belief weight on 8-quarter-ahead bond rate |
| `w_ttb9` | PAC belief weight on 9-quarter-ahead bond rate |
| `w_ttb10` | PAC belief weight on 10-quarter-ahead bond rate |
| `w_ttb11` | PAC belief weight on 11-quarter-ahead bond rate |
| `w_ttb12` | PAC belief weight on 12-quarter-ahead bond rate |
| `w_ttb13` | PAC belief weight on 13-quarter-ahead bond rate |
| `w_ttb14` | PAC belief weight on 14-quarter-ahead bond rate |
| `w_ttb15` | PAC belief weight on 15-quarter-ahead bond rate |
| `w_ttb16` | PAC belief weight on 16-quarter-ahead bond rate |

### Industry leaf: employment-output elasticities

| Symbol | Purpose |
|---|---|
| `n_q_m` | Mining employment-output elasticity |
| `a3_nem` | Mining employment accelerator coefficient (estimated: a3_nem=0.1762) |
| `n_q_nmk` | Non-market employment-output elasticity (estimated: n_q_nmk=0.2538) |

### Non-mining VA price

| Symbol | Purpose |
|---|---|
| `alpha_pQm` | Non-mining VA price: contemporaneous inflation weight |
| `alpha_pQm1` | Non-mining VA price: one-lag inflation weight |
| `kappa_spill` | Commodity price spillover into non-mining VA price |
| `w_pq_dw` | Dwellings VA price weight |
| `rho_pQm` | Non-mining VA price AR coefficient |

### Housing / dwellings

| Symbol | Purpose |
|---|---|
| `delta_h` | Dwellings depreciation rate |
| `kappa_qh` | Dwellings production-of-rent elasticity (≈0.95, validates PEER-A) |
| `rho_pdw` | Dwellings price AR coefficient |
| `phi_w_pdw` | Dwellings price: wage passthrough |
| `w_cpi_rent` | CPI rent weight |
| `rho_hd` | Housing demand AR coefficient |
| `alpha_ph_hd` | House price elasticity w.r.t. housing demand |
| `c_eg` | Expenditure-gap coefficient in housing |
| `rho_dw` | Dwellings output AR coefficient |
| `psi_dw` | Dwellings output: demand elasticity |
| `beta_dw_c` | Dwellings: consumption-income beta |

### Agriculture

| Symbol | Purpose |
|---|---|
| `w_qn_ag` | Agriculture VA weight in aggregate output |
| `rho_ag` | Agriculture output AR coefficient |
| `n_q_ag` | Agriculture employment-output elasticity |

### Non-market (public services O+P+Q)

| Symbol | Purpose |
|---|---|
| `rho_nmk` | Non-market output AR coefficient |
| `beta_nmk_xed` | Non-market: international-education demand beta |
| `beta_nmk_c` | Non-market: consumption-demand beta |

### Inventories

| Symbol | Purpose |
|---|---|
| `rho_iv` | Inventory gap AR coefficient |
| `psi_iv` | Inventory sensitivity to output gap |
| `lambda_iv` | Inventory ECM speed |

### Non-market government / public capital channel

| Symbol | Purpose |
|---|---|
| `w_nm_g` | Non-market: government-demand weight (estimated: 0.5817) |
| `theta_g_nmk` | Non-market: public-capital throughput coefficient |

### PAC lag polynomial orders

| Symbol | Purpose |
|---|---|
| `n_c` | Polynomial order: consumption PAC |
| `n_ib` | Polynomial order: business investment PAC |
| `n_ih` | Polynomial order: residential investment PAC |
| `n_x` | Polynomial order: exports PAC |

### Demand-determination weights

| Symbol | Purpose |
|---|---|
| `theta_dem_nmk` | Non-market demand-determination weight |
| `dep_m` | Mining depreciation allowance |
| `chi_cit_gdp` | Corporate-income-tax revenue share of GDP |
| `chi_roy_gdp` | Royalty revenue share of GDP |
| `phi_fo` | Foreign-ownership share (nets out to GNI from GDP) |
| `w_pq_nmk` | Non-market VA price weight |

### Price passthrough / CPI components

| Symbol | Purpose |
|---|---|
| `alpha_pc_lag` | CPI: lagged inflation weight |
| `alpha_pcom` | CPI: commodity price passthrough |
| `alpha_pg` | Government spending deflator: output-gap sensitivity |
| `alpha_ph_r` | House price: real interest rate sensitivity |
| `alpha_ph_y` | House price: output gap sensitivity |
| `alpha_pib` | Business investment deflator: passthrough |
| `alpha_pih` | Residential investment deflator: passthrough |
| `alpha_px` | Export price: passthrough from foreign prices |
| `alpha_s_uip` | Exchange rate: UIP weight (estimated: 0.15 after VAR-fix) |
| `alpha_s_pi` | Exchange rate: inflation differential weight |
| `beta_s_tot` | Exchange rate: terms-of-trade beta |
| `beta_s_perm` | Exchange rate: permanent terms-of-trade beta |
| `theta_rer_com` | RER: commodity price weight |

### PAC structural coefficients (b0, b1, b2, b3, b4, b5 family)

These are the core PAC polynomial adjustment cost coefficients — the primary estimated objects of the model. For each behavioural block `j ∈ {c, ib, ih, n, pQ, x}`:

| Symbol pattern | Meaning |
|---|---|
| `b0_j` | ECM speed (error-correction coefficient) |
| `b1_j` | Contemporaneous PAC forward weight (present-value term) |
| `b2_j` | First-lag PAC weight |
| `b3_j` | Second-lag PAC weight (or ECM term for some blocks) |
| `b4_j` | Third-lag PAC weight (where applicable) |
| `b5_n` | Fifth-lag weight (employment block only) |

Specific entries declared through L521:

| Symbol | Notes |
|---|---|
| `b0_c` | Consumption ECM speed |
| `b0_ib` | Business investment ECM speed (estimated b0_ib=0.096, vintage 11/11) |
| `kappa_pac_ib` | Business investment PAC adjustment-cost scaling |
| `kappa_pac_ih` | Residential investment PAC adjustment-cost scaling |
| `b0_ih` | Residential investment ECM speed |
| `b0_n` | Employment ECM speed |
| `b0_pQ` | VA price ECM speed |
| `b0_x` | Exports ECM speed |
| `b1_c` | Consumption PAC lead weight |
| `b1_ib` | Business investment PAC lead weight |
| `b1_ih` | Residential investment PAC lead weight |
| `b1_n` | Employment PAC lead weight |
| `b1_pQ` | VA price PAC lead weight |
| `b1_x` | Exports PAC lead weight |
| `b2_c` | Consumption second PAC weight |
| `b2_ib` | Business investment second PAC weight |
| `b2_ih` | Residential investment second PAC weight |
| `b2_n` | Employment second PAC weight |
| `b2_pQ` | VA price second PAC weight |
| `b2_x` | Exports second PAC weight |
| `gamma_ulc` | ULC passthrough into VA price: (1−α_k)·σ_CES = 0.2848 [denton-K re-pin 2026-07-10; was 0.2951] |
| `gamma_uck` | User-cost passthrough into VA price: α_k·σ_CES = 0.2330 [denton-K re-pin 2026-07-10; was 0.2415] |
| `b3_c` | Consumption third PAC weight |
| `b3_ib` | Business investment third PAC weight |
| `b3_ih` | Residential investment third PAC weight |
| `b3_n` | Employment third PAC weight |
| `b3_x` | Exports third PAC weight |
| `b4_ib` | Business investment fourth PAC weight |
| `b4_ih` | Residential investment fourth PAC weight |
| `b4_n` | Employment fourth PAC weight |
| `b5_n` | Employment fifth PAC weight |

### COVID dummy coefficients

| Symbol | Purpose |
|---|---|
| `b_covid_bounce_c` | Consumption COVID-bounce (2020Q3) dummy coefficient |
| `b_covid_bounce_ib` | Business investment COVID-bounce dummy coefficient |
| `b_covid_bounce_ih` | Residential investment COVID-bounce dummy coefficient |
| `b_covid_bounce_n` | Employment COVID-bounce dummy coefficient |
| `b_covid_bounce_pQ` | VA price COVID-bounce dummy coefficient |
| `b_covid_crash_c` | Consumption COVID-crash (2020Q2) dummy coefficient |
| `b_covid_crash_ib` | Business investment COVID-crash dummy coefficient |
| `b_covid_crash_ih` | Residential investment COVID-crash dummy coefficient |
| `b_covid_crash_n` | Employment COVID-crash dummy coefficient |
| `b_covid_crash_pQ` | VA price COVID-crash dummy coefficient |

### Price-level ECM speeds and passthrough

| Symbol | Purpose |
|---|---|
| `b_ECM_pc` | CPI ECM error-correction speed |
| `b_ECM_pib` | Business investment deflator ECM speed |
| `b_ECM_pih` | Residential investment deflator ECM speed |
| `omega_pib` | Business investment deflator import-price weight |
| `omega_pih` | Residential investment deflator import-price weight |

**Total parameters declared through line 521:** approximately **203** (190 single-symbol lines + 4 from `g_lambdaN g_pop g_prod g_y` line + 9 from `g_c g_ib g_ih g_x g_m g_g g_world g_qm g_qnm` line).

---

## Summary

| Item | Count |
|---|---|
| Equations in L1–521 | 0 |
| Endogenous variables (`var` block, L60–326) | 237 (230 unconditional + 7 BEVERIDGE-gated) |
| Parameters declared through L521 | 203 |
| Block-name tags in L1–521 | none (model block starts at L1854) |

**Blocknames encountered:** none. The `model;` block begins at line 1854; the range L1–521 is entirely declaration and preprocessor content.

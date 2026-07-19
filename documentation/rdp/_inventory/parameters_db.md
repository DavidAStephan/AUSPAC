# AUSPAC Parameter Database

**Generated:** 2026-07-19  
**Source:** Merged from `mod_chunk_01` – `mod_chunk_08` (all `parameters`, assignment, and writeback blocks in `dynare/au_pac.mod`)  
**Status codes:** `Estimated` = OLS/regression with sample noted in comment; `Calibrated` = externally sourced or theoretically motivated with no direct AU estimation; `Imposed` = theoretical restriction imposed (not tested); `Computed` = derived from other estimated parameters.

---

## BGP / TREND PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `g_y` | 0.75 | Calibrated | Balanced growth path output growth (%/quarter; annualised ~3%) |
| `g_c` | 0.75 | Calibrated | Consumption BGP growth (%/quarter) |
| `g_ib` | 0.75 | Calibrated | Business investment BGP growth (%/quarter) |
| `g_ih` | 0.75 | Calibrated | Housing investment BGP growth (%/quarter) |
| `g_g` | 0.75 | Calibrated | Government consumption BGP growth (%/quarter) |
| `g_gi` | 0.75 | Calibrated | Government investment BGP growth (%/quarter) |
| `g_pop` | 0.35 | Calibrated | Population growth (%/quarter) |
| `g_prod` | 0.40 | Calibrated | Labour-augmenting productivity growth (%/quarter) |
| `g_lambdaN` | 0.40 | Calibrated | Labour productivity growth (= g_prod) |
| `g_world` | 0.75 | Calibrated | World demand growth (%/quarter) |
| `g_x` | 0.75 | Calibrated | Export BGP growth (%/quarter) |
| `g_m` | 0.75 | Calibrated | Import BGP growth (%/quarter) |
| `pi_ss_au` | 0.625 | Calibrated | AU inflation steady state (%/quarter; annualised 2.5%) |
| `pi_ss_us` | 0.5 | Calibrated | US inflation steady state (%/quarter; annualised 2%) |
| `i_ss` | 1.0625 | Calibrated | AU neutral policy rate (%/quarter; annualised ~4.25%) |
| `i_ss_us` | 0.625 | Calibrated | US neutral policy rate (%/quarter) |
| `tp_ss` | 0.3 | Calibrated | Term premium steady state (%/quarter) |
| `rho_pop` | 0.95 | Calibrated | Population trend growth persistence |
| `rho_nt` | 0.95 | Calibrated | Care-economy trend persistence |
| `lambda_ibar_us` | 0.985 | Calibrated | US neutral-rate AR coefficient |
| `rho_ustar` | 0.97 | Calibrated | Trend NAIRU persistence (production model diagnostic; sets 1 in diag) |

---

## PAC STRUCTURAL PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `beta_pac` | 0.98 | Calibrated | PAC discount factor (quarterly; ≈ annual 0.92) |

### Consumption PAC

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `b0_c` | 0.2006 | Estimated | ECM speed on c* − c (re-transcribed 2026-07-03 current chain; was 0.1816 on retired vintage) |
| `b1_c` | 0.0100 | Estimated (clamped) | Δc lag (hit clamp; raw −0.1197; clamped → treated as calibrated at 0.01) |
| `b2_c` | −0.71 | Estimated | SR rate semi-elasticity ×100 display (÷100 in equation; live regressor i_gap LEVEL) |
| `b3_c` | 0.0265 | Calibrated | HtM level-diff (AU not identified) |
| `rho_c_aux` | 0.581 | Estimated | Consumption auxiliary target AR persistence |
| `a_c_y` | 0.419 | Estimated | Permanent-income elasticity (= 1 − rho_c_aux) |
| `a_c_i` | −0.48 | Estimated | SR real-rate anchor ×100 display (= −a_c_pi) |
| `a_c_pi` | 0.48 | Estimated | Pair of a_c_i (real rate = (i_gap − pi_au_gap)/100) |
| `a_c_u` | 0.0 | Calibrated | Unemployment loading (zero — AU not identified) |
| `a_c_yh` | 0.419 | Estimated | Disposable-income leg elasticity (= 1 − rho_c_aux) |
| `a_c_w` | 0.05 | Calibrated | Wealth anchor (housing MPC; LR loading ~0.12) |
| `beta_cl` | 0.03 | Calibrated | Labour permanent-income leg MPC (additive) |
| `beta_ct` | 0.02 | Calibrated | Transfer leg MPC (additive; countercyclical) |
| `beta_cp` | 0.0 | Calibrated | Property leg MPC (DROPPED: wrong-signed/insig AU) |
| `b_HtM` | 0.32 | Calibrated | Rule-of-thumb (hand-to-mouth) share of consumption |
| `b_HtM_pr` | 0.05 | Calibrated | Property-income MPC (small; direct channel weak) |
| `kappa_c_gn` | 0.07188 | Computed | Consumption growth-neutrality correction (re-spliced 2026-07-11 from regen_kappa_c_gn at b0_c=0.2006, rho_c_aux=0.581, b1_c=0.01, beta_pac=0.98) |

### Housing Investment PAC

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `b0_ih` | 0.2974 | Estimated | ECM speed on I*_H/I_H (re-transcribed 2026-07-03; was 0.3165 pre-drift) |
| `b1_ih` | 0.0609 | Estimated | ΔlnI_H lag (insig; re-transcribed 2026-07-03; was 0.0684) |
| `b3_ih` | 0.2179 | Estimated | Contemp Δŷ (insig, right-signed) |
| `rho_ih_aux` | 0.699 | Estimated | Housing investment auxiliary target AR persistence |
| `a_ih_y` | 0.3010 | Estimated | Unit income elasticity (= 1 − rho_ih_aux) |
| `a_ih_i` | −0.3132 | Estimated | SR real-rate loading ×100 display (÷100 in ih_hat; = −a_ih_pi) |
| `a_ih_pi` | 0.3132 | Estimated | Pair of a_ih_i |
| `a_ih_u` | 0.0 | Calibrated | Unemployment loading (zero) |
| `kappa_pac_ih` | 0.179 | Computed | FR-BDF growth-neutral PAC gain: b0_ih*(1-rho_ih_aux)/(1-(1-b0_ih)*beta_pac*rho_ih_aux) |

### Business Investment PAC (non-mining)

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `b0_ib` | 0.096 | Estimated | ECM speed for ib PAC (AU data structurally rejects strict +1 PV restriction; free PV(dq)~−5 not +1; R²<0) |
| `b1_ib` | 0.33 | Estimated | Depth-1 PAC lag coefficient |
| `b2_ib` | 0.11 | Estimated | Depth-2 PAC lag coefficient |
| `b3_ib` | 0.69 | Estimated | Repurposed: originally coef on Δ(df) gap; live = coef on yhat_nm in ib_nm clone (T7 provenance fix 2026-07-04) |
| `rho_ib_aux` | 0.694 | Estimated | Business investment auxiliary target AR persistence |
| `a_ib_y` | 0.050 | Estimated | Output gap loading |
| `a_ib_pi` | 0.023 | Estimated | Inflation gap loading |
| `a_ib_u` | 0.004 | Estimated | Unemployment gap loading |
| `rho_rKB_aux` | 0.162 | Estimated | User-cost gap auxiliary AR persistence |
| `a_rKB_i` | 0.242 | Estimated | Rate loading on user-cost auxiliary |
| `kappa_pac_ib` | 0.0763 | Computed | FR-BDF growth-neutral PAC gain: b0_ib*(1-rho_ib_aux)/(1-(1-b0_ib)*beta_pac*rho_ib_aux) |

### Non-mining VA-Price PAC

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `b0_pQ` | 0.2577 | Estimated | ECM speed on p*_Q − p_Q (re-transcribed 2026-07-03; was 0.2580) |
| `b1_pQ` | 0.3037 | Estimated | π_Q lag (re-transcribed 2026-07-03; was 0.3039) |
| `b2_pQ` | −0.0760 | Estimated | SR activity leg (wrong-signed, insig; estimated on AGGREGATE gap; applied to yhat_nm in clone) |
| `rho_pQ_aux` | 0.334 | Estimated | VA-price auxiliary target AR persistence |
| `a_pQ_y` | 0.043 | Estimated | Output gap loading |
| `a_pQ_i` | −0.021 | Estimated | Rate gap loading |
| `a_pQ_pi` | 0.007 | Estimated | Inflation gap loading |
| `a_pQ_u` | −0.021 | Estimated | Unemployment gap loading |

### Non-mining Employment PAC

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `b0_n` | 0.5034 | Estimated | ECM speed on n*_S − n_S (re-transcribed 2026-07-03; was 0.4798) |
| `b1_n` | 0.2391 | Estimated | Δn lag 1 (re-transcribed 2026-07-03; was 0.2506) |
| `b5_n` | −0.0231 | Estimated | Contemp Δq̂ (insig; estimated on AGGREGATE; applied to yhat_nm) |
| `rho_n_aux` | 0.743 | Estimated | Employment auxiliary target AR persistence |
| `a_n_y` | 0.257 | Estimated | Unit output elasticity (= 1 − rho_n_aux) |
| `a_n_i` | 0.0 | Calibrated | Rate gap loading (zero) |
| `a_n_pi` | 0.0 | Calibrated | Inflation gap loading (zero) |
| `a_n_u` | 0.0 | Calibrated | Unemployment loading (tautological with u_gap = −ln_n) |
| `rho_yh_aux` | 0.93 | Estimated | Household income ratio auxiliary AR persistence |
| `a_yh_y` | 0.12 | Estimated | Output gap loading |
| `a_yh_u` | −0.07 | Estimated | Unemployment loading |

---

## MONETARY AND FINANCIAL PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `lambda_i` | 0.7566 | Estimated | Taylor rule inertia (OLS on RBA cash rate vs unemployment gap) |
| `alpha_i` | 0.5 | Calibrated | Taylor rule inflation response |
| `beta_u` | 64.4 | Estimated | Taylor rule unemployment coefficient (model units; =0.644 in %/fraction conversion) |
| `rho_tp` | 0.85 | Estimated | Term-premium AR persistence |
| `alpha_tp_us` | 0.5 | Calibrated | US term-premium loading on AU term-premium |
| `phi_tp_cp` | 0.5 | Calibrated | Sovereign risk loading on term premium |
| `rho_lh` | 0.7657 | Estimated | Mortgage-rate AR repricing |
| `omega_lh` | 0.8829 | Estimated | Cash-rate share of mortgage anchor (AU variable-rate mortgages) |
| `spread_lh` | 0.6851 | Estimated | Mean mortgage-rate margin over blended anchor (%/quarter) |
| `rho_dep` | 0.80 | Calibrated | Deposit-rate repricing smoothing |
| `omega_dep` | 0.70 | Calibrated | Cash-rate share of deposit-rate anchor |
| `spread_dep` | −0.15 | Calibrated | Mean deposit-rate margin below blended anchor (%/quarter) |
| `rho_i_asset` | 0.85 | Calibrated | Sector discount-rate AR persistence |
| `i_F_prem` | 0.25 | Calibrated | Financial sector premium over 10Y (%/quarter) |
| `i_H_prem` | 0.10 | Calibrated | Household premium over 10Y (%/quarter) |
| `i_N_prem` | 0.20 | Calibrated | Non-financial sector premium over 10Y (%/quarter) |
| `rho_ustp` | 0.85 | Calibrated | US term-premium gap AR persistence |
| `rho_cp` | 0.85 | Calibrated | Sovereign-premium smoothing |
| `phi_db` | 0.30 | Imposed | ECB DE_CP_10Y: debt-level premium (AU ≈ negligible given AAA; 2.0 × 0.15 de-amplified) |
| `phi_df` | 0.15 | Imposed | Deficit premium (1 bp per pp-of-GDP deficit LR; = 1.0 × (1 − ρ_cp)) |
| `w_G_ss` | −1.6 | Calibrated | Government net-worth ratio at steady state |
| `alpha_i_us` | 0.5 | Calibrated | US Taylor rule output coefficient |
| `beta_i_us` | 0.5 | Calibrated | US Taylor rule inflation coefficient |
| `rho_lev` | 0.97 | Estimated | NFC leverage-gap AR persistence |
| `rho_COE` | 0.90 | Calibrated | Cost-of-equity AR |
| `rho_LB` | 0.90 | Calibrated | Large-business lending spread AR |
| `rho_BBB` | 0.90 | Calibrated | BBB spread AR |
| `rho_stab_1` | 0.02 | Calibrated | Sector transfer AR speed to SS |
| `kappa_debt_fiscal` | 0.05 | Calibrated | Debt-stabilising transfer rule coefficient |

---

## WAGES AND PRICES PARAMETERS

### Wage Phillips (AENA per employee)

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `lambda_w` | 0.356 | Estimated | Wage inflation inertia (AENA per employee; switched from synthetic ULC 2026-05-17) |
| `kappa_w` | 17.0 | Estimated | Unemployment slope (model units; was 34.32 on synthetic-ULC; AENA re-est 2026-05-17) |
| `lambda_wm` | 0.70 | Calibrated | Mining-wage satellite AR persistence |
| `lambda_wnmk` | 0.80 | Calibrated | Public-wage follower AR persistence |
| `lambda_rw_lvl` | 0.85 | Calibrated | Real-wage level ECM anchor AR |

### VA-price decomposition

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `a_pQ_w` | 0.4367 | Estimated | Wage → π̂_Q auxiliary |
| `b_ECM_pc` | 0.0888 | Estimated | ECM speed CPI on import prices |
| `omega_pc` | Estimated | Estimated | Import-price weight in CPI deflator |
| `w_c_nm_core` | Calibrated | Calibrated | Non-mining market VA weight in core CPI |
| `w_c_nmk_core` | Calibrated | Calibrated | Non-market VA weight in core CPI |
| `alpha_GST` | 0.05 | Calibrated | GST passthrough into consumer deflator |
| `alpha_PAYG` | 0.10 | Calibrated | PAYG passthrough |
| `alpha_CIT` | 0.02 | Calibrated | CIT passthrough |
| `rho_pib` | Estimated | Estimated | Business investment deflator AR persistence |
| `alpha_pib` | Estimated | Estimated | Import-price loading on ib deflator |
| `b_ECM_pib` | Estimated | Estimated | ECM speed ib deflator |
| `rho_pih` | Estimated | Estimated | Housing investment deflator AR persistence |
| `alpha_pih` | Estimated | Estimated | Import-price loading on ih deflator |
| `b_ECM_pih` | Estimated | Estimated | ECM speed ih deflator |
| `rho_pg` | Estimated | Estimated | Government deflator AR persistence |
| `alpha_pg` | Estimated | Estimated | VA-price loading on government deflator |
| `rho_food` | 0.75 | Calibrated | CPI food component AR persistence |
| `delta_food_piQ` | 0.2831 | Estimated | Food ← domestic VA price (t = 3.25) |
| `delta_food_pcom` | 0.0346 | Estimated | Food ← world-commodity passthrough (t = 2.51) |
| `delta_energy_pm` | 0.0660 | Estimated | Energy ← imported fuel (t = 0.51 insig, right-signed) |
| `delta_energy_pcom` | 0.0989 | Estimated | Energy ← commodity passthrough (t = 1.85) |
| `delta_trad_pm` | 0.85 | Calibrated | Tradables ← imports (dominant) |
| `delta_trad_pcom` | 0.15 | Calibrated | Tradables ← commodity passthrough |
| `delta_trad_s` | 0.10 | Calibrated | Tradables ← RER depreciation (reporting-only) |
| `rho_trim` | 0.85 | Calibrated | Trimmed-mean AR persistence |
| `delta_trim_piQ` | 0.70 | Calibrated | Trimmed mean ← underlying VA-price trend |
| `w_cpi_food` | 0.17 | Calibrated | CPI food weight (ABS 6401) |
| `w_cpi_energy` | 0.07 | Calibrated | CPI energy weight |
| `w_cpi_trad` | 0.35 | Calibrated | CPI tradables share |
| `lambda_yed` | 0.50 | Calibrated | Report-only GDP-deflator Phillips inertia |
| `theta_yed` | 0.4286 | Calibrated (ECB DE_A_YED) | Activity slope (AU empirically flat; report-only) |
| `gamma_yed_w` | 0.30 | Calibrated | Wage gap pass-through into GDP-deflator Phillips |

---

## PRODUCTION / SUPPLY PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `sigma_ces` | 0.5178 | Estimated | Aggregate CES elasticity of substitution (Denton-K re-pin 2026-07-10) |
| `sigma_nm` | 0.5366 | Estimated | Non-mining market sector CES elasticity (Denton-K re-pin) |
| `w_qn_m` | Calibrated | Calibrated | Mining sector weight in aggregate GDP (ABS 5204) |
| `w_qn_nm` | Calibrated | Calibrated | Non-mining market weight |
| `w_qn_nmk` | Calibrated | Calibrated | Non-market weight |
| `w_qn_dw` | Calibrated | Calibrated | Dwellings weight |
| `w_qn_ag` | Calibrated | Calibrated | Agriculture weight |
| `kappa_buf` | Calibrated | Calibrated | Beveridge buffer-stock vacancy-posting coefficient |
| `xi_match` | Calibrated | Calibrated | Beveridge vacancy-filling elasticity |
| `eta_match` | Calibrated | Calibrated | Beveridge matching elasticity |

---

## CAPITAL AND INVESTMENT PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `delta_k` | 0.025 | Calibrated | Capital depreciation rate (quarterly) |
| `lambda_kacc` | 0.05 | Calibrated | Capital accelerator speed (7→5yr convergence) |
| `xriotc` | 0.32 | Calibrated | OTC/dwelling-investment ratio (ABS 5206 A2304099V/A2304098T) |

---

## LABOUR MARKET PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `kappa_w_okun` | 351.7 | Estimated | Okun coefficient (employment to output gap; scaled to fraction class) |
| `n_q_nmk` | 0.2538 | Estimated | Non-market employment accelerator (BK-verified) |
| `a3_nem` | 0.1762 | Estimated | Mining employment accelerator (a3_nem; non-market employment) |
| `rho_DSR` | 0.2897 | Estimated | DSR-gap persistence (estimate_leverage_d2y.m) |
| `d2y_ss` | 5.9098 | Calibrated | LR DSR slope on i_lh (pp per %/q = 4× annual debt/income) |
| `kappa_dsr_d2y` | 0.05 | Calibrated | DSR response to leverage gap (≈ SS debt-service rate) |
| `alpha_DSR` | −0.1006 | Estimated | Δ(DSR_gap) → dln_c (percent-on-pp; insig, right-signed; ÷100 in equation) |
| `rho_d2y` | 0.68 | Estimated | Leverage-gap persistence (Hamilton filter; t = 10.1; RBA E2 housing debt/income) |
| `a_d2y_to` | 0.10 | Calibrated | Leverage ← turnover (sole price→leverage route; calibrated; unestimable without turnover data) |
| `rho_to` | 0.75 | Calibrated | Housing-turnover gap persistence |
| `a_to_ph` | 0.50 | Calibrated | Turnover ← house-price momentum |
| `a_to_stamp` | 1.50 | Calibrated | Turnover ← stamp duty (AU lock-in; conservative) |
| `a_to_r` | 0.50 | Calibrated | Turnover ← policy rate (affordability) |
| `rho_dep_inc` | 0.2897 | Calibrated | Deposit-income gap persistence (= rho_DSR mirror) |
| `dep2y_ss` | 3.1939 | Calibrated | LR deposit-income slope (4× deposit/income) |
| `alpha_dep` | 0.05 | Calibrated | Δ(dep_inc_gap) → dln_c (%/pp; ÷100 in equation) |
| `omega_dep` | 0.70 | Calibrated | Cash-rate share of deposit-rate anchor |
| `spread_dep` | −0.15 | Calibrated | Mean deposit-rate margin below blended anchor |
| `rho_hstar` | 0.90 | Calibrated | Trend hours-per-worker gap persistence |
| `rho_lfpstar` | 0.97 | Calibrated | Trend participation-rate gap persistence |

---

## HOUSING MARKET PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `rho_ph` | Estimated | Estimated | House-price growth AR inertia |
| `alpha_ph_y` | Estimated | Estimated | House-price ← output gap |
| `alpha_ph_r` | Estimated | Estimated | House-price ← real rate |
| `lambda_ph` | Estimated | Estimated | House-price ECM speed to fundamentals target (1 − lambda_ph = 0.81 effective AR root) |
| `alpha_ph_hd` | Estimated | Estimated | House-price ← housing demand gap |
| `beta_phy` | 0.0 | Calibrated | Cyclical income loading in ph_eq (RETIRED; AU not identified) |
| `beta_phuc` | 0.0 | Calibrated | Cyclical user-cost loading in ph_eq (RETIRED) |
| `beta_rent_ph` | 0.0 | Calibrated | Rent capitalisation in ph_eq (OFF; I(1) rent → near-unit-root BK infeasible) |
| `theta_uc` | 4.0 | Calibrated | User-cost-in-levels loading (falling trend real rate → ph_eq up) |
| `theta_stamp` | 2.0 | Calibrated | Stamp-duty capitalisation in ph_eq (OTC-B: higher duty → lower target) |
| `rho_uc_tr` | 0.95 | Calibrated | Trend real-user-cost persistence (BK-safe) |
| `c_eg_h` | Calibrated | Calibrated | Capital-gains effect on housing user-cost (expected appreciation) |

---

## WEALTH AND INCOME PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `rho_w` | 0.90 | Calibrated | Composite wealth-gap smoothing |
| `kappa_ph` | 1.00 | Calibrated | Housing wealth weight in composite wealth |
| `kappa_debt` | 0.30 | Calibrated | NET-EQUITY: mortgage debt subtracted from gross housing wealth (debt ≈30% of housing value) |
| `kappa_fw` | 0.50 | Calibrated | Financial-wealth weight in composite wealth (conservative) |
| `kappa_nfa` | 0.00 | Calibrated | External/NFA wealth weight (OFF: permanent-shifting, LR-unsafe) |
| `rho_fw` | 0.802 | Estimated | Financial-wealth gap persistence |
| `alpha_fw_y` | 0.10 | Calibrated | Financial wealth ← output gap (equities procyclical) |
| `alpha_fw_i` | −0.675 | Calibrated | Financial wealth ← rates (equity/bond valuation channel) |
| `omega_sav` | 0.10 | Calibrated | Saving-inflow weight into fwstock_gap (revaluation dominates) |
| `w_sav_L` | 0.896 | Calibrated | Labour-income share of GDI (SA re-pin 2026-07-10; was 0.899) |
| `w_sav_T` | 0.154 | Calibrated | Transfer-income share of GDI (SA re-pin 2026-07-10; was 0.152) |
| `w_sav_P` | 0.132 | Calibrated | Property-income share of GDI (SA re-pin 2026-07-10; was 0.129) |
| `c_share_sav` | 0.826 | Calibrated | Consumption share of GDI (SA re-pin 2026-07-10: estimate_sfc_saving_lite repaired) |
| `rho_prop` | 0.644 | Estimated | Property-income gap persistence |
| `alpha_prop_y` | 0.377 | Estimated | Procyclical property-income loading |
| `alpha_prop_ph` | 0.256 | Estimated | Housing/rent-valuation loading on ph_gap |
| `alpha_prop_i` | 0.50 | Estimated (conservative) | Interest-income loading on rate gap |
| `alpha_prop_com` | 0.01 | Estimated | Commodity windfall → household dividends (AU foreign-ownership mutes ~70%) |
| `rho_wtH` | 0.50 | Calibrated | Wage+transfer income AR persistence |
| `alpha_wtH_y` | 0.50 | Calibrated | Output gap loading on wt_H |
| `alpha_wtH_u` | 0.30 | Calibrated | Unemployment loading on wt_H |
| `alpha_wtH_tau` | −0.40 | Calibrated | Tax drag on wage income |
| `rho_tr` | 0.50 | Calibrated | Transfer income AR persistence |
| `alpha_tr_u` | 0.30 | Calibrated | Countercyclical transfer loading |
| `alpha_tr_tau` | −0.40 | Calibrated | PAYG-tax effect on net transfer income |

---

## TRADE AND EXTERNAL PARAMETERS

### Exports

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `beta_x` | Estimated | Estimated | Export demand elasticity wrt world demand |
| `gamma_x` | Estimated | Estimated | Export demand elasticity wrt RER gap |
| `w_x_ag` | Calibrated | Calibrated | Agriculture export share weight |
| `b0_x` | Estimated | Estimated | Export ECM speed |
| `b1_x` | 0.092 | Estimated | World-demand short-run loading (was oscillatory; fixed data bug Trend vs SA) |
| `b2_x` | Estimated | Estimated | RER short-run loading |
| `b3_x` | Estimated | Estimated | Commodity-price loading (risk-premium fix 31fa92b) |
| `eta_xm` | Estimated | Estimated | Resource export elasticity wrt world demand |
| `b_xres` | Estimated | Estimated | Resource export ECM speed |
| `w_x_res` | Calibrated | Calibrated | Resource export share weight |

### Imports

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `beta_m_ne` | Estimated | Estimated | Non-energy import equilibrium demand elasticity |
| `gamma_m_ne` | Estimated | Estimated | Non-energy import RER elasticity |
| `gamma_m_pne` | Estimated | Estimated | Non-energy import price elasticity |
| `b0_m_ne` | Estimated | Estimated | Non-energy import ECM speed |
| `b1_m_ne` | Estimated | Estimated | Non-energy import demand short-run loading |
| `beta_m_e` | Estimated | Estimated | Energy import equilibrium demand elasticity |
| `gamma_m_e` | Estimated | Estimated | Energy import RER elasticity |
| `gamma_m_pe` | Estimated | Estimated | Energy import price elasticity |
| `b0_m_e` | Estimated | Estimated | Energy import ECM speed |
| `b1_m_e` | Estimated | Estimated | Energy import demand short-run loading |
| `w_m_ne` | Calibrated | Calibrated | Non-energy import share weight |
| `w_m_e` | 0.05 | Calibrated | Energy import share weight |
| `w_iad_ne_c` | Calibrated | Calibrated | Non-energy absorption: consumption weight |
| `w_iad_ne_ib` | Calibrated | Calibrated | Non-energy absorption: business investment weight |
| `w_iad_ne_ih` | Calibrated | Calibrated | Non-energy absorption: housing investment weight |
| `w_iad_ne_g` | Calibrated | Calibrated | Non-energy absorption: government weight |
| `w_iad_ne_x` | Calibrated | Calibrated | Non-energy absorption: export weight |

### Import/Export deflators

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `beta0_pm` | Estimated | Estimated | Non-energy import price constant |
| `rho_pm_ne` | Estimated | Estimated | Non-energy import price AR |
| `alpha_pm_ne` | Estimated | Estimated | World-price loading |
| `b_sr_pm` | Estimated | Estimated | SR FX loading on import prices |
| `b_ECM_pm_ne` | Estimated | Estimated | ECM speed non-energy import price |
| `beta0_pm_e` | Estimated | Estimated | Energy import price constant |
| `rho_pm_e` | Estimated | Estimated | Energy import price AR |
| `alpha_pm_e` | Estimated | Estimated | Fuel-price loading |
| `b_sr_pm_e` | Estimated | Estimated | SR FX loading on energy import prices |
| `b_ECM_pm_e` | Estimated | Estimated | ECM speed energy import price |
| `w_px_va` | Calibrated | Calibrated | VA-price weight in export price equilibrium |
| `rho_px` | Estimated | Estimated | Export price AR |
| `alpha_px` | Estimated | Estimated | World-price loading |
| `b_sr_px` | Estimated | Estimated | SR FX loading on export prices |
| `b_ECM_px` | Estimated | Estimated | ECM speed export price |

---

## FX AND COMMODITY PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `rho_s` | Estimated | Estimated | RER gap AR persistence |
| `alpha_s_uip` | 0.15 | Estimated | UIP loading on s_gap (restored 2026-06-22: cures non-monetary blow-up) |
| `rho_pcom` | Estimated | Estimated | Commodity price ECM persistence (transitory reversion) |
| `lambda_pcom` | Estimated | Estimated | Commodity price long-run reversion (slow; carries the high commodity persistence) |
| `b_us_pcom` | Estimated | Estimated | US demand loading on commodity price |
| `b_cn_pcom` | Estimated | Estimated | China IP loading on commodity price |
| `rho_cn` | 0.745 | Estimated | China IP gap AR persistence (rho_pcomgap = 0.745) |
| `phi_fo` | Calibrated | Calibrated | Foreign-ownership share (income outflow from mining sector) |
| `nfa_gdp_ss` | Calibrated | Calibrated | NFA steady-state ratio to GDP |
| `nfa_reval` | Calibrated | Calibrated | NFA revaluation coefficient on RER gap |
| `theta_nfa` | Calibrated | Calibrated | NFA ECM cointegration speed |
| `alpha_s_pcom` | Calibrated | Calibrated | Permanent ToT → FEER RER channel coefficient |
| `chi_cit_gdp` | Calibrated | Calibrated | CIT windfall ← commodity mining gap coefficient |
| `chi_roy_gdp` | Calibrated | Calibrated | Royalty windfall ← commodity price gap coefficient |

---

## FISCAL PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `rho_g` | Estimated | Estimated | Government consumption growth AR |
| `b0_g` | Estimated | Estimated | Automatic stabiliser loading |
| `phi_g` | Estimated | Estimated | Level target loading (toward QN_g_target) |
| `rho_ig` | Estimated | Estimated | Government investment growth AR |
| `b_ig` | Estimated | Estimated | Automatic stabiliser loading (ib) |
| `alpha_tau` | 0.05 | Calibrated | Revenue-side automatic stabiliser (tax-rate gaps load lagged yhat_au) |
| `rho_tau_GST` | 0.90 | Calibrated | GST gap persistence |
| `rho_tau_PAYG` | 0.92 | Calibrated | PAYG gap persistence |
| `rho_tau_CIT` | 0.94 | Calibrated | CIT gap persistence |
| `rho_tau_stamp` | 0.95 | Calibrated | Stamp-duty gap persistence (no automatic stabiliser) |
| `rho_tau_prop` | 0.90 | Calibrated | Property-tax gap persistence |
| `w_gc` | Calibrated | Calibrated | Government consumption share of GDP |
| `w_gi` | Calibrated | Calibrated | Government investment share of GDP |
| `rho_stab_1` | 0.02 | Calibrated | Transfer AR reversion speed to SS |
| `tau_F_ss` | Calibrated | Calibrated | Financial sector steady-state transfer |
| `tau_N_ss` | Calibrated | Calibrated | Non-financial sector steady-state transfer |
| `tau_G_ss` | Calibrated | Calibrated | Government steady-state transfer |
| `w_F_ss` | Calibrated | Calibrated | Financial sector steady-state wealth ratio |
| `w_G_ss` | −1.6 | Calibrated | Government net-worth ratio at SS |
| `w_N_ss` | Calibrated | Calibrated | Non-financial sector steady-state wealth ratio |

---

## BELIEF VAR / H-VECTOR PARAMETERS

These are the frozen h-vector parameters storing the linear combinations of companion belief-VAR states that proxy PAC present values. Values are read from PAC estimation output (OLS + MC simulation). There are approximately 100–150 such h-vector parameters (one per PAC block × number of state variables in the belief VAR).

| Parameter group | Status | Description |
|----------------|--------|-------------|
| `h_pac_c_*` | Estimated | h-vector coefficients for consumption PAC PV (b_yhat_nm, b_g_gap, …) |
| `h_pac_ih_*` | Estimated | h-vector coefficients for housing investment PAC PV |
| `h_pac_ib_nm_*` | Estimated | h-vector coefficients for non-mining business investment PAC PV |
| `h_pac_n_nm_*` | Estimated | h-vector coefficients for employment PAC PV |
| `h_pac_pQ_nm_*` | Estimated | h-vector coefficients for VA-price PAC PV |
| `h_pac_ib_m_*` | Estimated | h-vector coefficients for mining investment PAC PV |
| `h_pv_u_*` | Estimated | h-vector for unemployment PV (wage Phillips) |
| `h_pv_yh_*` | Estimated | h-vector for permanent household income PV |
| `h_pv_r_lh_*` | Estimated | h-vector for mortgage-rate PV |
| `h_pv_i_uip_*` | Estimated | h-vector for UIP rate PV (normalised) |
| `h_pv_i_*` | Estimated | h-vector for term-structure rate PV |

---

## SECTOR EXPENDITURE WEIGHTS (CALIBRATED)

| Parameter | Status | Description |
|-----------|--------|-------------|
| `w_c` | Calibrated | Consumption share of GDP |
| `w_ib` | Calibrated | Business investment share of GDP |
| `w_ih` | Calibrated | Housing investment share of GDP |
| `w_x` | Calibrated | Export share of GDP |
| `w_m` | Calibrated | Import share of GDP |
| `w_ib_m` | Calibrated | Mining investment share |
| `m_c`, `m_ib`, `m_ih`, `m_g`, `m_x` | Calibrated | I-O import content by demand component |
| `n_c`, `n_ib`, `n_ih`, `n_x` | Calibrated | I-O employment content by demand component |
| `w_nm_g` | 0.5817 | Estimated | Non-market employment government weight (was 0.886; NDIS re-est 2026-05-17) |
| `phi_g` | Calibrated | Government demand weight in non-market output |
| `theta_E` | Calibrated | Expenditure-GDP blending weight |
| `theta_dem` | 0.05 | Calibrated | Demand-cointegration speed in dln_Q_nm_dem (2026-06-14 fix) |
| `theta_dem_nmk` | Calibrated | Non-market demand-cointegration speed |

---

## SATELLITE FORECASTER PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `rho_BLR` | 0.90 | Calibrated | Bank lending rate forecaster smoothing |
| `rho_MAPI` | 0.85 | Calibrated | House-price momentum forecaster smoothing |
| `rho_MAPU` | 0.80 | Calibrated | Housing-investment forecaster smoothing |
| `rho_hstar` | 0.90 | Calibrated | Trend hours-per-worker gap persistence |
| `rho_lfpstar` | 0.97 | Calibrated | Trend participation-rate gap persistence (slow structural) |
| `rho_uc_tr` | 0.95 | Calibrated | Trend real-user-cost persistence |
| `rho_fw` | 0.802 | Estimated | Financial-wealth gap persistence |
| `kappa_d2y_ph` | 0.09 | Estimated | Leverage ← house prices (Hamilton t = 2.0; fragile) |

---

## MISCELLANEOUS / I-O PARAMETERS

| Parameter | Value | Status | Description |
|-----------|-------|--------|-------------|
| `lambda_iv` | Estimated | Estimated | Inventory stock ECM speed |
| `psi_iv` | Estimated | Estimated | Inventory accelerator (yhat_au loading) |
| `omega_sav` | 0.10 | Calibrated | Saving-inflow weight into financial wealth |
| `alpha_c_w` | 0.0 | Calibrated | RETIRED: wealth from SR equation (now in LR c_hat via a_c_w; keeping for traceability) |
| `b_PAC_c` | 0.8263 | Calibrated | RETIRED from ln_c_level (replaced by kappa_c_gn; kept declared) |
| `gamma_oil` | 0.0 | Calibrated | Oil price loading (AU OLS insig + wrong-signed; ZEROED) |
| `alpha_pc_lag` | 0 | Calibrated | CPI lag loading (DROPPED: collinear with import prices) |
| `beta_pc_m` | −0.0042 | Estimated | Import → CPI passthrough |
| `rho_pQ_aux` | 0.334 | Estimated | VA-price auxiliary target AR persistence |
| `rho_n_aux` | 0.743 | Estimated | Employment auxiliary target AR persistence |
| `pibar_au` | `pi_ss_au` | Calibrated | AU inflation anchor (set in SS block) |

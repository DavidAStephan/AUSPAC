<!-- model-sha1: ee2f442d6f41020cc89b4a150c8b027bbb0d44f2 | repo-head: 0f8cc97 | flags:  | written: 2026-11-19 -->

# Household block inventory (consumption, income, saving, wealth) — model side

Read-only inventory for the design review. Facts only; no recommendations.

**Sources and how to read this file**

- Model of record: `auspac/model/consumption_joint.mod` (generated). `model_facts.py --check` printed `FRESH mod_sha1=ee2f442d6f41020cc89b4a150c8b027bbb0d44f2 generated=2026-11-19T14:43:19 head=0f8cc97` at the start and at the end of this read. The file on disk was last written 2026-11-19 14:38:07 (plain `shasum`: `d36193d32d6c86d04f7ad0cf3b144d59f5dc7fe5`). A battery was running during the read, so this is the working-tree joint of that moment; it may not be a landed record. [stated]
- Parameter values: `python3 auspac/aux/model_facts.py <name>` (the compiled object). Reference-model values: `model_facts.py --prod <name>`. [stated]
- "Set at" was traced in `auspac/blocks/*.m`, `auspac/model/apply_*.m`, `auspac/model/build_joint.m`, `auspac/parity/auspac_baseline.m`, `auspac/data/*.m`, plus one helper outside that list, `auspac/auspac_income_rho_lookup.m`. Four of the joint-level switches are written by `apply_tg_income.m`, `apply_import_income_gap.m`, `apply_income_ratio_gap.m` and `apply_dwelling_expected_inflation.m` (called from `build_joint.m:29-34`), not by `apply_review_rows.m`. [stated]
- Evidence marks: **[stated]** = read directly from code, the compiled object or a report file. **[inferred]** = my reading or arithmetic. Quoted comments are quoted as text; a comment's number is a pointer, not a measurement I re-ran.
- `auspac/aux/zero_loaded_pin.txt`: **not found** (the file exists only as `archive/aux/zero_loaded_pin.txt`, the frozen reference's; none of the names below appear in it or in `archive/aux/zero_loaded_verdicts.txt`). The dd model's zero-parameter ratchet is section X-S4 of `auspac/aux/auspac_structure_pin.txt`; its rows are quoted where they exist. [stated]
- Disclosure column: "name NN" = the parameter's name appears in line NN of `auspac/scenario/DISCLOSURES.txt` [stated]. "topic NN" = line NN describes the same item without naming the parameter [inferred, from reading the line].

**Variables asked for and not found as equations** [stated]: none. All 39 listed names have an equation. Two notes on names: `AU_HH_DIR` is real compensation of employees, not disposable income (the disposable-income object is `AU_YH_DIS_REP`); `AU_YHD` is the income ratio's deviation from its reference, not a disposable-income level.

**Exogenous variables on these right-hand sides** (declared `varexo`, lines 2075-2305; no equation) [stated]: `X_AU_PIWEDGE`, `X_AU_PIWEDGE_L`, `X_AU_PCREF`, `X_AU_YHREF`, `X_AU_YHPREF`, `X_AU_HYREF`, `X_AU_TGXREF`, `X_AU_TGRREF`, `X_AU_RPREF`, `X_AU_DELSREF`, `X_AU_DWHREF`, `X_AU_YHDREF`, `X_AU_RYREF`, `X_AU_CITREF`, `X_AU_OWNREF` (reference paths of the gap-form rows), `AU_PADJ_C`, `AU_PROPADJ`, `AU_EFF_L`, `AU_LSUP_L`, `AU_NSUP_L`, `AU_QM_TREND`, `AU_G_GAP`, `AU_ESH_*`, and the residuals `res_*`.

## PART 1 - Equations (quoted in full from `auspac/model/consumption_joint.mod`)

Every equation line below is copied by script from the generated model; the line number is the equation line (the tag line is one above). Descriptions carry their own evidence mark.

### pe_pi_gap  (line 2378) [stated]
```
pe_pi_gap =  h_pac_consumption_component3_constant + h_pac_consumption_component3_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component3_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component3_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component3_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component3_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component3_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component3_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component3_var_AU_PI_M_lag_1*AU_PI_M(-1);
```
- What it is: PAC expectation, component 3: the companion (belief VAR) forecast of the inflation-gap leg of the consumption target; a constant plus 18 lagged states at minted `h_pac_consumption_component3_*` weights. [stated]
- Unit class: Enters AU_HH_COR times `au_c_tw_pi` = a_c_pi/100, so the percent-to-fraction /100 sits inside that weight (consumption.m:256-258). [stated]

### pe_yh  (line 2381) [stated]
```
pe_yh =  h_pac_consumption_component4_constant + h_pac_consumption_component4_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component4_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component4_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component4_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component4_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component4_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component4_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component4_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1)+au_cyx_on*(au_cyx_y1*AU_YHD(-1)+au_cyx_y2*AU_YHD(-2)+au_cyx_p1*AU_YHP(-1)+au_cyx_p2*AU_YHP(-2));
```
- What it is: PAC expectation, component 4: the forecast of the income-ratio leg. Only `AU_YH_RATIO(-1)` has a non-zero minted weight (-0.025688); row CO2 adds four terms on `AU_YHD` and `AU_YHP` lags under `au_cyx_on`. [stated]
- Unit class: Fraction (log ratio). [inferred]

### AU_HH_COR  (line 2384) [stated]
```
diff(log(AU_HH_COR)) =  au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+b3_c*AU_Y_GAP+alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF))+au_c_dsr*AU_DSR_GAP-au_c_dsr*AU_DSR_GAP(-1)+au_c_dep*AU_DEP_INC_GAP-au_c_dep*AU_DEP_INC_GAP(-1)+au_c_trwb*AU_TR_H_REAL_GAP(-1)-au_c_trwb*AU_TR_H_REAL_GAP(-2)+pe_ocor+pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))+au_c_tw_i*pe_i_gap+au_c_tw_pi*pe_pi_gap+au_c_tw_yh*pe_yh+res_AU_HH_COR;
```
- What it is: Consumption PAC host: growth of household consumption = error correction (0.12) on the gap between last quarter's target and log consumption + own lag (0.01) + output gap (0.08) + lagged change of after-tax real labour income, with the trend step added back (0.18) + debt-service and deposit-income changes (both 0) + lagged change of the transfers gap (0.0309) + four PAC expectation terms + growth-neutrality correction + residual. [stated]
- Unit class: LHS log difference (fraction). AU_Y_GAP fraction. DSR / deposit gaps are percent class; their /100 is folded into `au_c_dsr`, `au_c_dep` (consumption.m:137-138). [stated]

### AU_HH_OCOR_L  (line 2387) [stated]
```
AU_HH_OCOR_L =  res_AU_HH_OCOR+au_consumption_tar_const+au_hh_ypot*log(AU_HH_YPOT(-1))+au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)-au_tgm_on*au_c_tgm*log(1+au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100)-exp(X_AU_RPREF))/AU_HH_YPOT(-1));
```
- What it is: Trend ("O") part of the consumption target: constant + 1 x log household potential income (lagged) + trading-gain add-on, held on its exogenous reference `X_AU_TGXREF` because `au_trx_on = 1` - import-mirror term (multiplied by `au_c_tgm = 0`). [stated]
- Unit class: Log level (fraction). Price levels `AU_P_*_L` are percent class; the /100 is visible. [stated]

### AU_TGAIN  (line 2390) [stated]
```
AU_TGAIN =  log(1+au_tg_res*(AU_VN_M(-1)/exp((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1))/100)-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1));
```
- What it is: Trading-gain add-on: log(1 + public share x (real mining value added at consumption prices - launch relative price x mining volume) / household potential). Read only by AU_HH_OCOR_L, under the factor (1 - au_trx_on) = 0. [stated]
- Unit class: Log (fraction); /100 visible on the price levels. [stated]

### AU_HH_YPOT  (line 2393) [stated]
```
AU_HH_YPOT =  exp(AU_YSTAR_L)*(1-phi_fo_w_qn_m*(exp(AU_QNM_CYC-au_ypot_qk*(AU_ELS_L-AU_QM_TREND-au_elsqmt_launch))-1));
```
- What it is: Household potential income (a level, not a log): potential output exp(AU_YSTAR_L) less the foreign-owned mining slice (0.0826) of the cyclical move in mining capacity relative to efficiency labour. [stated]
- Unit class: Level; exponents are logs (fraction). [stated]

### AU_WB_L  (line 2396) [stated]
```
AU_WB_L =  log(AU_HH_DIR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L-au_wb_l_launch;
```
- What it is: Labour-income gap: log real compensation of employees (AU_HH_DIR) less the efficiency-labour trend (NSTAR + EFF + LSUP - NSUP) less a launch constant, so it is zero at launch. [stated]
- Unit class: Fraction (log). [stated]

### AU_HH_TARGET  (line 2399) [stated]
```
AU_HH_TARGET =  AU_PV_YH+AU_HH_OCOR_L+AU_I_GAP*au_c_tw_i_live+(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)*au_c_tw_pi_live+AU_TAU_PAYG_GAP*au_c_pvtax+au_c_w*AU_WEALTH_GAP(-1)-au_ctw_on*au_c_w*((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1)-AU_P_QNM_L(-1))/100-X_AU_PCREF);
```
- What it is: Consumption target (log): present value of the income ratio + trend part + policy-rate gap x (-0.011456) + expected-inflation gap x (+0.011456) + income-tax gap x 0 + 0.1 x lagged wealth gap - a real-wealth price term (switched off, `au_ctw_on = 0`). [stated]
- Unit class: Log (fraction). AU_I_GAP and the inflation gaps are %/q; the weights are a_c_i/100, a_c_pi/100 (consumption.m:257-258), so the bridge is inside the weight, not visible in the equation. [stated]

### AU_YH_RATIO  (line 2402) [stated]
```
AU_YH_RATIO =  (1-au_cty_on)*(res_AU_YH_RATIO+a_yh_u*AU_U_GAP(-1)/100+rho_yh_aux*AU_YH_RATIO(-1)+a_yh_y*AU_Y_GAP(-1))+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-au_hy_on*AU_HYDEEP);
```
- What it is: Income ratio read by the target. With `au_cty_on = 1` it is AU_YH_DIS_REP less its reference less AU_HYDEEP; the old autoregressive law (rho_yh_aux, a_yh_y, a_yh_u) is multiplied by (1 - au_cty_on) = 0. [stated]
- Unit class: Fraction (log). The /100 on AU_U_GAP is visible in the switched-off law. [stated]

### AU_HYDEEP  (line 2405) [stated]
```
AU_HYDEEP =  log(AU_HH_YPOT)-AU_ELS_L-X_AU_HYREF;
```
- What it is: Log household potential less the efficiency-labour trend AU_ELS_L, as a deviation from its reference path (row A1). [stated]
- Unit class: Fraction (log). [stated]

### AU_TAU_PAYG_GAP  (line 2408) [stated]
```
AU_TAU_PAYG_GAP =  res_c_taupayg+rho_tau_PAYG*AU_TAU_PAYG_GAP(-1)+AU_Y_GAP(-1)*alpha_tau;
```
- What it is: Household income-tax (PAYG) rate gap: AR(0.776) + 0.05 x lagged output gap + residual. [stated]
- Unit class: A tax rate over compensation of employees less its mean (consumption.m:313-318): fraction. [inferred]

### AU_DLN_C  (line 2411) [stated]
```
AU_DLN_C =  diff(log(AU_HH_COR))+au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1));
```
- What it is: Consumption growth including the rent-supply leg: host growth + chi_csup x rent share x change of the dwelling output gap. [stated]
- Unit class: Fraction. [stated]

### AU_PV_YH  (line 2414) [stated]
```
AU_PV_YH =  AU_YH_RATIO(-1)*0.569638212343+AU_BS_YHAT_NM(-1)*0.000000000000-0.000000000000*AU_BS_U_GAP(-1)/100+AU_BS_YHAT_DW_GAP(-1)*0.000000000000+AU_BS_QM_GAP(-1)*0.000000000000+AU_BS_YHAT_US(-1)/100*0.000000000000+AU_BS_YHAT_NMK_GAP(-1)*0.000000000000+AU_BS_G_GAP(-1)*0.000000000000-AU_BS_I_GAP(-1)*0.000000000000+AU_BS_PI_GAP(-1)*0.000000000000-0.000000000000*AU_BS_S_GAP_LAG(-1)/100+0.000000000000*AU_BS_S_GAP(-1)/100+100*AU_DPCOM(-1)*0.000000000000+au_yp_on*(1-0.569638212343)*AU_YHP(-1);
```
- What it is: Present value of the income ratio: 0.569638 x lagged income ratio + 13 belief-state legs, every one at a literal 0.000000000000 + au_yp_on x (1 - 0.569638) x lagged permanent part AU_YHP. [stated]
- Unit class: Fraction. The /100 and x100 bridges on the zero-weighted legs are written out. [stated]

### AU_YHP  (line 2417) [stated]
```
AU_YHP =  au_yp_rho*AU_YHP(-1)+(1-au_yp_rho)*(AU_YH_RATIO-X_AU_YHPREF);
```
- What it is: Permanent part of the income ratio: a slow average (0.95) of the ratio less its reference. [stated]
- Unit class: Fraction. [stated]

### AU_YHD  (line 2420) [stated]
```
AU_YHD =  AU_YH_RATIO-X_AU_YHPREF;
```
- What it is: Income ratio as a deviation from its reference (read only by pe_yh). [stated]
- Unit class: Fraction. [stated]

### AU_I_LH  (line 2651) [stated]
```
AU_I_LH =  au_rho_lh*AU_I_LH(-1)+(1-au_rho_lh)*(AU_I_AU*au_omega_lh+au_spread_lh)+res_AU_I_LH;
```
- What it is: Housing lending rate: partial adjustment (0.7917) towards cash rate x 1 + spread 0.6183. [stated]
- Unit class: Percent per quarter, the class of AU_I_AU. [inferred]

### AU_OWN_GAP  (line 2675) [stated]
```
AU_OWN_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP);
```
- What it is: Foreign owners' income, the commodity-price form: foreign share x mining weight x 100 x (A$ commodity price gap + bulk wedge + mining output gap). [stated]
- Unit class: Percent of GDP (x100 visible). [stated]

### AU_OWN_N  (line 2678) [stated]
```
AU_OWN_N =  100*au_phi_fo*((1-au_chi_cit_gos)*(AU_GOS_M-au_owd_on*au_delta_k_m*exp(AU_KM_L(-1)+(AU_P_IB_L+AU_P_STAR_L+AU_PADJ_IB)/100))/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1))-100*au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP-X_AU_CITREF)*(1-AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M));
```
- What it is: Foreign owners' income on the nominal layer: 100 x foreign share x (after-company-tax mining surplus net of depreciation, over nominal GDP, less royalties) less their share of a company-tax change. [stated]
- Unit class: Percent of GDP (x100 visible). [stated]

### AU_PH_EQ  (line 2738) [stated]
```
AU_PH_EQ =  AU_UC_TREND(-1)*(-au_theta_uc)-AU_TAU_STAMP_GAP(-1)*au_theta_stamp;
```
- What it is: House-price equilibrium gap: -4 x trend user cost - 2 x stamp-duty gap. [stated]
- Unit class: Fraction. [inferred]

### AU_DLN_PH  (line 2741) [stated]
```
AU_DLN_PH =  AU_DLN_PH(-1)*au_rho_ph+au_alpha_ph_y*AU_Y_GAP(-1)+(AU_I_GAP(-1)-(au_dwei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_dwei_on)*AU_PI_GAP(-1)))/100*au_alpha_ph_r-au_lambda_ph*(AU_PH_GAP(-1)-AU_PH_EQ(-1))+AU_HD_GAP(-1)*au_alpha_ph_hd+res_AU_DLN_PH;
```
- What it is: House-price growth: own lag (0.5645) + output gap (0) + real rate on expected inflation, /100, x (-0.47) - correction speed (0.0303) x (price gap less equilibrium) + housing-demand gap (0.1409) + residual. [stated]
- Unit class: Fraction; the /100 on the %/q real rate is visible. [stated]

### AU_PH_GAP  (line 2744) [stated]
```
AU_PH_GAP =  AU_DLN_PH+AU_PH_GAP(-1);
```
- What it is: House-price gap: cumulated house-price growth. [stated]
- Unit class: Fraction (log). [stated]

### AU_TR_H_FISC  (line 3167) [stated]
```
AU_TR_H_FISC =  au_rho_tr*AU_TR_H_FISC(-1)+(1-au_rho_tr)*au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1)+au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1)))/au_tau_G_ss;
```
- What it is: The part of household transfers driven by the budget stabiliser: AR(0.5) on the lagged stabiliser tax gap over tau_G_ss, at 0.743. [stated]
- Unit class: Fraction. [inferred]

### AU_I_DEP_GAP  (line 3197) [stated]
```
AU_I_DEP_GAP =  au_rho_idep*AU_I_DEP_GAP(-1)+(1-au_rho_idep)*(au_omega_dep*(AU_I_AU-au_i_ss-AU_PITAR_EFF)+AU_I10Y_GAP*(1-au_omega_dep))+res_AU_I_DEP;
```
- What it is: Deposit-rate gap: partial adjustment (0.8) to 0.7 x the cash-rate gap + 0.3 x the 10-year gap. [stated]
- Unit class: Percent per quarter. [inferred]

### AU_DEP_INC_GAP  (line 3200) [stated]
```
AU_DEP_INC_GAP =  au_rho_dep_inc*AU_DEP_INC_GAP(-1)+AU_I_DEP_GAP*(1-au_rho_dep_inc)*au_dep2y_ss+res_AU_DEP_INC;
```
- What it is: Deposit-income gap: AR(0.2897) + deposit-rate gap x (1 - 0.2897) x deposits-to-income 3.1939. Read only by AU_HH_COR, at coefficient 0. [stated]
- Unit class: Percent class (reference comment: "pp per %/q"). [inferred]

### AU_DY_BAR_GAP  (line 3212) [stated]
```
AU_DY_BAR_GAP =  AU_DY_BAR_GAP(-1)+res_AU_DY_BAR;
```
- What it is: A random walk with its own residual. No other equation reads it. [stated]
- Unit class: not evident

### AU_TO_GAP  (line 3215) [stated]
```
AU_TO_GAP =  au_rho_to*AU_TO_GAP(-1)+au_a_to_ph*AU_DLN_PH(-1)-au_a_to_stamp*AU_TAU_STAMP_GAP(-1)-au_a_to_r*AU_I_GAP(-1)/100+res_AU_TO;
```
- What it is: Housing-turnover gap: AR(0.75) + 0.5 x lagged house-price growth - 1.5 x stamp-duty gap - 0.5 x policy-rate gap/100. [stated]
- Unit class: Fraction; /100 on AU_I_GAP visible. [stated]

### AU_D2Y_GAP  (line 3218) [stated]
```
AU_D2Y_GAP =  au_rho_d2y*AU_D2Y_GAP(-1)+AU_TO_GAP(-1)*au_a_d2y_to+res_AU_D2Y;
```
- What it is: Household debt-to-income gap: AR(0.68) + 0.1 x lagged turnover gap. [stated]
- Unit class: Fraction. [inferred]

### AU_WT_H_REAL_GAP  (line 3221) [stated]
```
AU_WT_H_REAL_GAP =  AU_WB_L+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)+res_AU_WT_H;
```
- What it is: After-tax real labour-income gap: AU_WB_L - 0.4 x lagged income-tax gap + residual. [stated]
- Unit class: Fraction. [stated]

### AU_TR_H_REAL_GAP  (line 3224) [stated]
```
AU_TR_H_REAL_GAP =  (1-au_rho_tr)*au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1)+au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1)))/au_tau_G_ss+au_rho_tr*AU_TR_H_REAL_GAP(-1)+au_alpha_tr_u*AU_U_GAP(-1)/100+AU_TAU_PAYG_GAP(-1)*au_alpha_tr_payg+res_AU_TR_H;
```
- What it is: Real transfer-income gap: stabiliser leg (as AU_TR_H_FISC) + AR(0.5) + 0.3 x unemployment gap/100 + 0 x income-tax gap + residual. [stated]
- Unit class: Fraction; the /100 on AU_U_GAP (percentage points) is visible. [stated]

### AU_PROP_H_REAL_GAP  (line 3227) [stated]
```
AU_PROP_H_REAL_GAP =  log(AU_PROP_HR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L-au_prop_launch+res_AU_PROP_H;
```
- What it is: Real property-income gap: log real property income less the efficiency-labour trend less a launch constant + residual. [stated]
- Unit class: Fraction (log). [stated]

### AU_S_H_GAP  (line 3230) [stated]
```
AU_S_H_GAP =  AU_WT_H_REAL_GAP*au_w_sav_l+AU_TR_H_REAL_GAP*au_w_sav_t+AU_PROP_H_REAL_GAP*au_w_sav_p+AU_TAU_PAYG_GAP*(au_w_sav_p+au_w_sav_l+au_w_sav_t)*au_dis_tax-au_c_share_sav*(log(AU_HH_COR)-AU_HH_OCOR_L)+au_dwi_on*au_w_sav_d*(AU_DWH_REAL-X_AU_DWHREF);
```
- What it is: Household saving gap: raw-weighted income legs (after-tax labour 0.896, transfers 0.154, property 0.132) + the income-tax payable leg (weights sum x au_dis_tax) - consumption share 0.826 x (log consumption less the trend target) + dwelling-surplus leg 0.1329. Read only by AU_FWSTOCK_GAP. [stated]
- Unit class: Fraction; linear in the gaps, weights not normalised. [stated]

### AU_YH_INC_AGG  (line 3233) [stated]
```
AU_YH_INC_AGG =  log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC)+au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/(au_w_sav_p+au_w_sav_l+au_w_sav_t));
```
- What it is: Pre-tax household income aggregate: log of the share-weighted sum of exp(labour gap), exp(transfers gap less its fiscal part), exp(property gap), divided by the weight sum. Read only by AU_YH_DIS_REP. [stated]
- Unit class: Fraction (log). [stated]

### AU_YH_DIS_REP  (line 3236) [stated]
```
AU_YH_DIS_REP =  log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_p+au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax + au_dwi_on*au_w_sav_d/(au_w_sav_p+au_w_sav_l+au_w_sav_t+au_w_sav_d)*((AU_DWH_REAL-X_AU_DWHREF)-(log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_p+au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax-X_AU_YHDREF));
```
- What it is: Household disposable income (the object the target and the wealth law read): the aggregate with the fiscal part of transfers added back + au_dis_tax x income-tax gap, then mixed with the dwelling-surplus leg at share au_w_sav_d/(sum of four weights). [stated]
- Unit class: Fraction (log). [stated]

### AU_DWH_REAL  (line 3239) [stated]
```
AU_DWH_REAL =  log(AU_VN_DW)-(AU_P_C_L+AU_P_STAR_L+AU_PADJ_C)/100-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L;
```
- What it is: Real dwelling surplus leg: log nominal dwelling value added less the consumption price level less the efficiency-labour trend. [stated]
- Unit class: Fraction (log); /100 on the price levels visible. [stated]

### AU_DSR_GAP  (line 3242) [stated]
```
AU_DSR_GAP =  au_rho_dsr*AU_DSR_GAP(-1)+(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)*(1-au_rho_dsr)*au_d2y_ss+AU_D2Y_GAP*au_kappa_dsr_d2y+res_AU_DSR;
```
- What it is: Debt-service-ratio gap: AR(0.2897) + (lending rate less its anchor less the perceived target) x (1 - 0.2897) x debt-to-income 5.9098 + 0.05 x debt-to-income gap + residual. Read only by AU_HH_COR, at coefficient 0. [stated]
- Unit class: Percent class (reference comment: "pp per %/q"). [inferred]

### AU_FWSTOCK_GAP  (line 3245) [stated]
```
AU_FWSTOCK_GAP =  (1-au_theta_fw)*AU_FWSTOCK_GAP(-1)+au_s_fw*AU_S_H_GAP(-1)+AU_Y_GAP(-1)*au_alpha_fw_y+AU_I_GAP(-1)/100*au_alpha_fw_i+au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))+res_AU_FW;
```
- What it is: Household financial-wealth gap: carry (0.95) + 0.0625 x lagged saving gap + 0.1 x lagged output gap + 0 x policy-rate gap + revaluation on the change of the cost-of-equity gap (-0.23128) and of the 10-year gap (-0.08938) + residual. [stated]
- Unit class: Fraction; /100 on AU_I_GAP visible; the two revaluation loadings multiply %/q changes with no /100. [stated]

### AU_WEALTH_GAP  (line 3248) [stated]
```
AU_WEALTH_GAP =  au_rho_wlth*AU_WEALTH_GAP(-1)+(1-au_rho_wlth)*(au_kappa_ph*AU_PH_GAP(-1)+au_kappa_ihq*(log(AU_IH(-1))-AU_IH_O(-1))-au_kappa_nwy*(au_cty_on*(AU_YH_DIS_REP(-1)-X_AU_YHREF(-1)+(AU_P_C_L(-2)+AU_P_STAR_L(-2)+AU_PADJ_C(-2)-AU_P_QNM_L(-2))/100-X_AU_PCREF(-1)))-AU_D2Y_GAP(-1)*au_kappa_debt+AU_FWSTOCK_GAP(-1)*au_kappa_fw)+res_AU_WEALTH;
```
- What it is: Household wealth gap: (with au_rho_wlth = 0) 0.6887 x lagged house-price gap + 0 x dwelling-investment gap - 0.6887 x (lagged disposable-income gap + consumer-to-value-added price term) - 0.2016 x lagged debt-to-income gap + 0.5129 x lagged financial-wealth gap + residual. [stated]
- Unit class: Fraction; /100 on price levels visible. [stated]

### AU_COE  (line 3497) [stated]
```
AU_COE =  AU_W*(AU_N_M*AU_ESH_M + AU_N_NMK*AU_ESH_NMK + AU_N_AG*AU_ESH_AG + AU_N_MKT*AU_ESH_MKT) + res_AU_COE;
```
- What it is: Nominal compensation of employees: wage per employee x sum over four sectors of heads x employee share + residual. [stated]
- Unit class: Nominal level. [stated]

### AU_HH_DIR  (line 3500) [stated]
```
AU_HH_DIR =  AU_COE / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100) + res_AU_HH_DIR;
```
- What it is: Real compensation of employees: AU_COE deflated by the consumption price level. NOTE: despite the name this is NOT household disposable income; disposable income is AU_YH_DIS_REP. [stated]
- Unit class: Level; /100 on price levels visible. [stated]

### AU_GOS_DIST  (line 3704) [stated]
```
AU_GOS_DIST =  AU_GOS_NM + AU_GOS_AG + (1 - au_phi_fo)*AU_GOS_M;
```
- What it is: Distributable gross operating surplus: non-mining market + farm + resident share (1 - 0.7) of mining. [stated]
- Unit class: Nominal level. [stated]

### AU_VA_DIST  (line 3707) [stated]
```
AU_VA_DIST =  AU_VN_NM + AU_VN_AG + (1 - au_phi_fo)*AU_VN_M;
```
- What it is: Value added on the same coverage as AU_GOS_DIST. [stated]
- Unit class: Nominal level. [stated]

### AU_SH_DIST  (line 3710) [stated]
```
AU_SH_DIST =  AU_GOS_DIST / AU_VA_DIST;
```
- What it is: Distributable profit share: AU_GOS_DIST / AU_VA_DIST. [stated]
- Unit class: Ratio. [stated]

### AU_PROPN  (line 3713) [stated]
```
AU_PROPN =  exp(AU_PROPADJ + (AU_SH_DIST - au_ry_on*(1-au_phi_fo)*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-X_AU_RYREF)*AU_YEN/AU_VA_DIST - au_sh_dist0)/au_sh_dist0)*AU_VA_DIST - AU_YEN*au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP-X_AU_CITREF)*AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M);
```
- What it is: Nominal household property income: exp(adjustment + proportional deviation of the profit share, net of residents' royalties, from its launch value) x AU_VA_DIST, less residents' share of a company-tax change. [stated]
- Unit class: Nominal level. [stated]

### AU_PROP_HR  (line 3716) [stated]
```
AU_PROP_HR =  AU_PROPN / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100);
```
- What it is: Real household property income: AU_PROPN deflated by the consumption price level. [stated]
- Unit class: Level. [stated]

### Followed one level (right-hand sides of AU_HH_TARGET, AU_PV_YH, AU_S_H_GAP, AU_FWSTOCK_GAP, AU_WEALTH_GAP)

**AU_I_GAP** (line 2459) [stated] - Policy-rate gap (Taylor rule). RHS of AU_HH_TARGET, AU_FWSTOCK_GAP.
```
AU_I_GAP =  au_taylor_rho*AU_I_GAP(-1)+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP;
```

**AU_BS_PI_GAP** (line 2450) [stated] - Belief-VAR inflation gap (literal coefficients from the shared belief core). RHS of AU_HH_TARGET, AU_PV_YH (weight 0).
```
AU_BS_PI_GAP =  AU_BS_PI_GAP(-1)*0.2578+5.1182*(AU_BS_QM_GAP(-1)*0.118+AU_BS_YHAT_NM(-1)*0.6042999999999999+AU_BS_YHAT_NMK_GAP(-1)*0.1849+AU_BS_YHAT_DW_GAP(-1)*0.0928)+(AU_PI_M(-1)-AU_PIBAR(-1))*0.0193+100*AU_DPCOM(-1)*0.0048+res_bs_pi_gap;
```

**AU_PI_GAP** (line 2468) [stated] - Realised inflation gap; in AU_HH_TARGET under (1 - au_cei_on) = 0.
```
AU_PI_GAP =  100*diff(log(AU_PQ))-AU_PIBAR+res_AU_PI_GAP;
```

**AU_P_C_L** (line 2828) [stated] - Consumption price level relative to the target path (percent class). RHS of AU_HH_TARGET, AU_WEALTH_GAP.
```
AU_P_C_L =  AU_PITAR_DEV+au_piss_au+AU_P_C_L(-1)+AU_PI_C-AU_PIBAR;
```

**AU_P_STAR_L** (line 2873) [stated] - Target-path price level (percent class).
```
AU_P_STAR_L =  AU_P_STAR_L(-1)+AU_PIBAR-au_piss_au-AU_PITAR_DEV;
```

**AU_P_QNM_L** (line 2918) [stated] - Non-mining value-added price level (percent class).
```
AU_P_QNM_L =  100*diff(log(AU_PQ_NM))+AU_P_QNM_L(-1);
```

**AU_DPCOM** (line 2504) [stated] - Commodity-price growth; in AU_PV_YH at literal 0.
```
AU_DPCOM =  AU_DPCOM(-1)*au_rho_pcom+AU_YHAT_US*au_b_us_pcom/100+AU_CN_GAP(-1)*au_b_cn_pcom/100+res_AU_PCOM;
```

**AU_Y_GAP** (line 3485) [stated] - Output gap (fraction). RHS of AU_FWSTOCK_GAP.
```
AU_Y_GAP =  log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;
```

**AU_I_COE_GAP** (line 2663) [stated] - Cost-of-equity gap. RHS of AU_FWSTOCK_GAP.
```
AU_I_COE_GAP =  AU_S_COE_GAP+au_omega_coe*(AU_I_AU-au_i_ss-AU_PITAR_EFF)+AU_I10Y_GAP*(1-au_omega_coe);
```

**AU_I10Y_GAP** (line 2609) [stated] - 10-year yield gap. RHS of AU_FWSTOCK_GAP.
```
AU_I10Y_GAP =  AU_PV_I+AU_TP_GAP+res_AU_I10Y;
```

**AU_IH** (line 2720) [stated] - Dwelling-investment PAC host; log(AU_IH(-1)) is in AU_WEALTH_GAP at au_kappa_ihq = 0.
```
diff(log(AU_IH)) =  au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+au_ih_pac_L1*diff(log(AU_IH(-1)))+pe_ih_o+pac_ih_component1_pac_growth_neutrality_correction*diff(AU_IH_O(-1))+au_ih_hat_w*pe_ih_hat+au_ih_ygap_sr*diff(AU_Y_GAP)+au_ih_pop*diff(AU_POP_L)+au_ih_dy*diff(log(AU_YER))+au_ih_ceg*AU_DLN_PH(-1)+res_AU_IH;
```

**AU_IH_O** (line 2723) [stated] - Trend part of the dwelling-investment target; in AU_WEALTH_GAP at au_kappa_ihq = 0.
```
AU_IH_O =  res_AU_IH_O+au_dwl_tar_const+au_dwl_scale*AU_ELS_L(-1);
```

**AU_B_H** (line 3140) [stated] - ALSO FOUND (not on the list): the household sector balance of the flow-of-funds block. It does not read AU_S_H_GAP or AU_YH_DIS_REP.
```
AU_B_H =  au_w_c*(AU_Y_GAP-(AU_DLN_C-AU_G_QNM/100))-au_w_ih*(diff(log(AU_IH))-AU_G_QNM/100)+AU_I_H_GAP/100*(-(au_w_G_ss+au_w_F_ss+au_w_N_ss));
```

**Belief states that appear in AU_PV_YH only at a literal 0.000000000000** [stated]: AU_BS_YHAT_NM (line 2423), AU_BS_U_GAP (line 2453), AU_BS_YHAT_DW_GAP (line 2441), AU_BS_QM_GAP (line 2435), AU_BS_YHAT_US (line 2456), AU_BS_YHAT_NMK_GAP (line 2438), AU_BS_G_GAP (line 2426), AU_BS_I_GAP (line 2444), AU_BS_S_GAP_LAG (line 2432), AU_BS_S_GAP (line 2429). Their equations are not quoted: each is multiplied by zero in AU_PV_YH.


## PART 2 - Parameters

One table, ordered by the equation in which the parameter first appears (Part 1 order of the model file's consumption host first, then target, trend, income, saving, wealth, debt, rates, house prices, tax, then the followed-one-level equations).

Abbreviations: `cons.m` = `auspac/blocks/consumption.m`; `fisc.m` = `auspac/blocks/fiscal.m`; `dwel.m` = `auspac/blocks/dwelling.m`; `fin.m` = `auspac/blocks/financial.m`; `ARR` = `auspac/model/apply_review_rows.m`; `CBR` / `FBR` / `DBR` / `PBR` = the consumption / fiscal / dwelling / policy `_block_report.txt` in `auspac/blocks/`; `SP` = `auspac/aux/auspac_structure_pin.txt` (section X-S4, exactly-zero live parameters); `REF` = the comment beside the assignment in the frozen reference `archive/au_pac.mod` (quoted as text only). "ref" = the value from `model_facts.py --prod`. All values and file:line cites are [stated]; "disclosure topic" entries are [inferred].

Classes: ESTIMATED / PORTED / DATA SHARE / IMPOSED-CALIBRATED LITERAL / DERIVED, exactly one each. A launch-quarter value read from a data series is classed DATA SHARE (the definition "computed from a data series mean / last value"), with "launch constant" noted.

| parameter | value | class | set at (file:line) | evidence / reason quoted | disclosure lines |
|---|---|---|---|---|---|
| **AU_HH_COR** | | | | | |
| `au_ecm_pac_consumption` | 0.12 | IMPOSED-CALIBRATED LITERAL | cons.m:94 `calib_ec_consumption = 0.12;`, set cons.m:1081 | cons.m:91-93: "ROW SP.D4 (R223, register §1.-823): the EC speed is CALIBRATED at 0.12, no longer ported (b0_c 0.2006). AU data, PAC-consistent (SP.D2/D3b/D3d, §1.-818..-822): 0.04-0.14 across every spec with the COVID dummies, 0.2006 rejected in all but one; 0.12 sits inside most intervals and is FR-BDF's. An R214 exception". ref `b0_c` = 0.2006. CBR:22 "ANCHOR TEST ... NOT ESTIMABLE HERE ... this block has no pac.estimate.nls call". No estimator runs in the block. | topic 30, 37 |
| `au_hh_cor_pac_L1` | 0.01 | PORTED (`b1_c`) | cons.m:95, set cons.m:1082 | ref `b1_c` = 0.01. No reason at the set site. REF :3924 "Dc lag (hit clamp; full-sample raw estimate still negative -> clamp retained, treat as calibrated". CBR:23 "NOT ESTIMABLE HERE ... no native estimator in this block". | topic 38 ("the short-run legs were also re-estimated ... none is identified ... so they stay at the reference's values") |
| `b3_c` | 0.08 | IMPOSED-CALIBRATED LITERAL | cons.m:100 `b3c_port = port.b3_c; port.b3_c = 0.08;` (after cons.m:96 `pprod('b3_c')`) | cons.m:97-99: "R380 (register §1.-1079, the principal 2026-10-30): b3_c CALIBRATED at 0.08. The output-gap leg is not identified on AU data ex-2020-21 (IV 0.165, t 1.28; OLS 0.216 ...): 0.08 and the ported value above are both inside its interval. The IV point itself failed D2' ... Disclosed." ref `b3_c` = 0.0265. CBR:38 prints it under the heading "PORTED (READ from auspac/ported/model_object.json ...)" (CBR:32). | topic 38, 47 |
| `alpha_c_wb` | 0.18 | PORTED (`alpha_c_wb`) | cons.m:109; asserted == 0.18 at cons.m:1021 | ref 0.18. Set-site comment (cons.m:106-108) gives the leg's role, no estimate. REF :4103 "real wage-bill growth -> dln_c (FR-BDF-update WP1044: Dlog real (wages+transfers) replaced the output-gap RoT proxy)". | topic 38 |
| `au_cwg_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:373 (anchor ARR:369-370) | Model line 2350: "ROW CW: the consumption wage leg nets the trend step (0: the change of the gap, the form before the row)". ARR:363-367: "ROW CW (programme A3, audit 3 finding 7; ruling R448) ... actual real labour-income growth less the trend growth of the no-shock path (FR-BDF 2026 eq. 35)". Baseline sets 0 on the reference pass (`auspac_baseline.m:1100`). | name 82 |
| `au_c_dsr` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | cons.m:988 `g8_imp0 = {'au_c_dsr', 'au_c_dep'};`, set 0 at cons.m:1063 (ported value computed at cons.m:142 `pprod('alpha_DSR') / 100` = -0.001006) | cons.m:984-987: "ROW CF0 (programme A3, audit 3 finding 12; ruling R448 ...): the debt-service and deposit-income legs are IMPOSED 0. Production's loadings were impact values it marked insignificant; in this host's own frame on AUSPAC's history both are unidentified and wrong-signed (debt service +0.004 per pp, t +1.0; deposits -0.002, t -0.2; ex-2020-21) ... no reference model carries either leg." SP:199 `S4:au_c_dsr EXPECTED`: "+0.0040, t 1.04; joint Wald with the deposit leg p 0.12 ... Cost, disclosed (line 82): R0 consumption has no first-quarter response to the policy rate." CBR:274. | topic 82 |
| `au_c_dep` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | cons.m:988, set 0 at cons.m:1063 (ported value cons.m:143 `pprod('alpha_dep') / 100` = +0.0005) | Same row CF0 text. SP:200 `S4:au_c_dep EXPECTED`: "wrong-signed and not identified (-0.0018, t -0.23; the same test as au_c_dsr). The leg stays written in the host". CBR:275. | topic 82 |
| `au_c_trwb` | 0.0309375 | DERIVED | cons.m:144 `port.au_c_trwb = pprod('alpha_c_wb') * pprod('w_sav_T') / pprod('w_sav_L');`, set cons.m:1065 | = 0.18 x 0.154 / 0.896, all three reference values. cons.m:139: "the THIRD element of production's alpha_c_wb bracket". Asserted cons.m:1019. | none |
| `pac_consumption_component1_pac_growth_neutrality_correction` | 0.1250505079910336 | DERIVED (minted) | cons.m:1086-1087 `pac.initialize('pac_consumption'); pac.update.expectation('pac_consumption');` | Dynare's PAC mint from the host speeds, the discount `au_beta_discount_consumption` (0.98, CBR:87; not a parameter of the joint) and the companion VAR. CBR "minted PAC expectation parameters". | none |
| `au_c_tw_i` | -0.01145584725536993 | PORTED (`a_c_i`/100) | cons.m:257 `direct_i = pprod('a_c_i') / 100;`, set cons.m:671; asserted cons.m:698 | ref `a_c_i` = -1.1455847255369929. REF :3985 "SR real-rate anchor, DISPLAY SPACE (x100; /100 in equation); = -a_c_pi. (-0.48 x 2.3866, LR preserved)". | topic 32 (lists the "consumption real-rate term" among six calibrated legs) |
| `au_c_tw_pi` | +0.01145584725536993 | PORTED (`a_c_pi`/100) | cons.m:258, set cons.m:672 | ref `a_c_pi` = 1.1455847255369929. REF :3986 "pair of a_c_i (user cost = real rate (i_gap-pi_au_gap)/100)". | topic 32 |
| `au_c_tw_yh` | 1 | PORTED (`a_c_yh`) | cons.m:265 `a_c_yh = pprod('a_c_yh');`, set cons.m:673; asserted == 1 cons.m:696 | ref 1. REF :3995 "pair of a_c_y (base+ratio collapse to ln YH - one economic coefficient)". | none |
| **AU_HH_TARGET** | | | | | |
| `au_c_tw_i_live` | -0.01145584725536993 | PORTED (`a_c_i`/100) | cons.m:663 | Same `direct_i` as `au_c_tw_i`; asserted equal to it at cons.m:713. `auspac/aux/param_shadow_pin.txt:38` records the name pair. | topic 32 |
| `au_cei_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:188 (anchor ARR:185-186) | Model line 2336: "REVIEW ROW 4.1: the consumption target's real rate reads EXPECTED inflation, gap form". ARR:176-180: "ROW 4.1 (finding D1; register 1.-1173) ... deflated the policy-rate gap by SAME-QUARTER headline CPI inflation, so a price spike ... RAISED the target." Baseline sets 0 on the reference pass (`auspac_baseline.m:1093`). | name 72 |
| `au_c_tw_pi_live` | +0.01145584725536993 | PORTED (`a_c_pi`/100) | cons.m:664 | Same `direct_pi`; asserted equal at cons.m:714. | topic 32 |
| `au_c_pvtax` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | cons.m:690 `set_param_value('au_c_pvtax', 0);`, asserted cons.m:692 | cons.m:677-683: "ROW TX1 (2026-11-14 ...): THE SEPARATE PRESENT-VALUE TAX TERM RETIRES. Since row CT (R404) the target's income leg is disposable income, so the gap reached the target four times ... a long-run loading of -1.44 against about -0.70." SP:193 `S4:au_c_pvtax EXPECTED`: "row TX1 (2026-11-14, ruling R437, register §1.-1175) ... Disclosed at DISCLOSURES 39." | topic 39 |
| `au_c_w` | 0.1 | IMPOSED-CALIBRATED LITERAL | cons.m:123 `port.au_c_w = 0.1;` (after the ported read at cons.m:119-122) | cons.m:123: "ROW NW: the Tier 0 estimate on ABS household wealth, the model's own form (t 0.74, not identified; calibrated at the estimate)". ref `a_c_w` = 0.11933174224343678. CBR:44 prints it under "PORTED"; CBR:233 prints "au_c_w = +0.1 <- production a_c_w". | name 38 (which quotes "au_c_w 0.1193"); topic 40, 50 ("The weight 0.100 is NOT identified (t 0.74; ECB-BASE's 0.078 and the earlier 0.119 fit as well)", R405) |
| `au_ctw_on` | 0 | IMPOSED-CALIBRATED LITERAL (0/1 switch, off) | `auspac/model/apply_income_ratio_gap.m:21` | Model line 2323: "TEST ROW CT: the real-wealth leg". SP:181 `S4:au_ctw_on EXPECTED`: "row CT (R404, register §1.-1119): the real-wealth switch built off; variant C moved the fuel arm by -0.02 on other loadings and was not run on the landed form." | topic 49 ("the real-wealth leg stays off") |
| **AU_HH_OCOR_L** | | | | | |
| `au_consumption_tar_const` | -0.636612865310086 | ESTIMATED | cons.m:388 `dbase = dyn_ols(dbase, {'AU_HH_OCOR_TARGET', 'AU_HH_OCOR_L'}, {'AU_HH_OCOR_TARGET'}, {}, {{'au_consumption_tar_const'}}, rangeOLS);` | CBR:6-7 "estimated ... au_consumption_tar_const = -0.6366128653". No s.e. or t printed. cons.m:398: with the elasticity imposed the constant is "EXACTLY mean(y_t - log YPOT_exact(t-1))". | none |
| `au_hh_ypot` | 1 | IMPOSED-CALIBRATED LITERAL | `auspac/blocks/consumption.mod:320` `au_hh_ypot = 1;` | cons.m:387: "Target: constant estimated, income elasticity imposed at 1 (in the .mod)". CBR:85-86 "imposed (coefficient policy: targets imposed, disclosed)". | topic 23, 47 |
| `au_c_tg` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | written 0 by `auspac/model/apply_tg_income.m:26`, rewritten to 1 by ARR:27-28 | Model line 2317: "REVIEW ROW 1.4 (R434): the public share of the trading gain. [superseded] 0 (ROW CT)". ARR:9-13: the target "counts the PUBLIC share of the commodity trading gain (company tax + royalties ...)". In the live equation it multiplies `(1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF`, and `au_trx_on` = 1. SP:180 still carries `S4:au_c_tg EXPECTED` ("row CT (R404 ...): ... the separate trading-gain terms in the target are off") although the compiled value is 1. | name 67; topic 4, 49, 77 |
| `au_trx_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:292 (anchors ARR:280-286) | Model line 2342: "ROW TR: household transfers read the whole budget stabiliser and the target's trading-gain add-on is held on its reference path". ARR:273-279: "ROW TR (audit 2, finding F3; register 1.-1179) ... EMMA and AUS-M return a public windfall through the budget's instrument ... the reference models' consumption targets carry measured income only." Used in three equations. | name 77 |
| `au_tgm_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | `auspac/model/apply_import_income_gap.m:28` | "ROW DB5.3: the import-income gap term ON (auspac_baseline sets 0 for one no-shock simulation to read X_AU_RPREF)"; header cites R202, register §1.-772. The term it gates is multiplied by `au_c_tgm` = 0. | topic 11 |
| `au_c_tgm` | 0 | IMPOSED-CALIBRATED LITERAL (0/1 switch, off) | ARR:35 | "REVIEW ROW 1.4: the import mirror off (measured real income carries cheaper imports)". SP:190 `S4:au_c_tgm EXPECTED`: "a switch at its off value, read live by construction." | topic 11: the line says "Since row DB5.3 household income also carries the import mirror of the trading gain IN GAP FORM"; the compiled `au_c_tgm` is 0 [both stated]. I did not find a qualifier of that sentence in the line (6,600 characters; not searched exhaustively). |
| `au_tgm_res` | 0.5146111234838946 | DERIVED | `auspac/model/apply_import_income_gap.m:27` `au_tgm_res = w_iad_c;` | "ROW DB5.3 (R202): consumption's share of imports, the model's own import-content weight (CALIBRATED, IR8.2/R187)". `w_iad_c` = 0.5146111234838946 (model line 1860). Inert while `au_c_tgm` = 0. | topic 11 |
| **AU_HH_YPOT** | | | | | |
| `phi_fo_w_qn_m` | 0.0826 | PORTED (`phi_fo` x `w_qn_m`) | cons.m:105 | = 0.7 x 0.118. "P63: the mining slice of the income base". REF :1682 phi_fo "foreign-ownership share of mining equity. DATA-ANCHORED 2026-07-24: ABS 5302 Table 20"; REF :1524 w_qn_m "mining (supply block)". | none |
| `au_ypot_qk` | 0.51 | PORTED (`kappa_qk_m`) | cons.m:151 | ref 0.51. REF :1550 "mining capacity output elasticity w.r.t. reproducible capital (CRS-CES capital share)". | none |
| `au_elsqmt_launch` | 9.052780035159373 | DATA SHARE (launch constant) | cons.m:153 `port.au_elsqmt_launch = elsqmt_raw(find(isfinite(elsqmt_raw), 1, 'last'));` | Last finite value of `AU_ELS_L - AU_QM_TREND` on the dbase. CBR:49 lists it under "PORTED". | none |
| **AU_PV_YH** | | | | | |
| literal `0.569638212343` (not a parameter) | 0.569638212343 | DERIVED (typed literal, re-derived each build) | `auspac/blocks/consumption.mod:666`; history copy cons.m:508; re-derivation cons.m:504-507 | `pvW = (1 - pprod('beta_c')) * (pvE / (eye(np) - pprod('beta_c')*pvF)) * pvF;` with `pprod` passed through `auspac_income_rho_lookup` (rho 0.9636, a_yh_y = a_yh_u = 0). ref `beta_c` = 0.95. Arithmetic: 0.05 x 0.9636 / (1 - 0.95 x 0.9636) = 0.56964 [inferred]. The other 13 legs are literal zeros; SP:99 `S4:hpac_structural`: "+14 = the income component of the consumption PV reads AU_YH_RATIO alone (FR-BDF form)". | topic 49 |
| `au_yp_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:143 (equation edit ARR:138) | Model line 2334: "REVIEW ROW 2.3: the income expectation counts a sustained change in the income ratio in full". ARR:126-133: "R0 and HY project household income with a fixed weight (0.57) on the current income-ratio gap; MCE's forward recursion gives a PERMANENT change weight 1 ... The MCE builder replaces the whole AU_PV_YH equation, so the term exists in R0 and HY only." | name 71 |
| **pe_yh** | | | | | |
| `h_pac_consumption_component4_*` (19 names) | constant 0; `..._var_AU_YH_RATIO_lag_1` = -0.02568818709458783; the other 17 = 0 | DERIVED (minted) | cons.m:1086-1087 | CBR "minted PAC expectation parameters". ARR:504 re-computes the one non-zero weight with `hVectors([cx_a0; cx_a1; cx_beta], cx_rho, 'var', 'dl', 1)` and asserts equality (inputs 0.12, 0.01, `beta_pac` 0.98, 0.9636). | none |
| `au_cyx_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:521 | "ROW CO2 (programme CO): the income expectation forecasts the live income leg AU_PV_YH, gap form (AUSPAC_CYX=ported: 0 ...)". ARR:486-497 (register §1.-1174; finding E7): without it "R0 consumption [was left] at 1 + h_y/a0 = 0.786 of the target's move where MCE gives 1". | name 73 |
| `au_cyx_y1` | 0.03508065536604114 | DERIVED | ARR:508 `cx_y1 = cx_w*(cx_d0 - cx_d1) - cx_hy;` written ARR:522 | "coefficient on AU_YHD(-1), computed from this joint (w*(d0-d1) - h_y)". | none |
| `au_cyx_y2` | -0.06835658548116004 | DERIVED | ARR:508 `cx_y2 = -cx_d0*cx_w;` | "-d0*w". | none |
| `au_cyx_p1` | 0.1106075317285467 | DERIVED | ARR:508 `cx_p1 = cx_d0*(1 - cx_w) + cx_d1*cx_w;` | "d0*(1-w) + d1*w". | none |
| `au_cyx_p2` | -0.05164341451884002 | DERIVED | ARR:508 `cx_p2 = -cx_d0*(1 - cx_w);` | "-d0*(1-w)". ARR:509 asserts the four sum to -h_y. | none |
| **pe_pi_gap** | | | | | |
| `h_pac_consumption_component3_*` (19 names) | constant 0.001004588322145047; AU_YHAT_NM 0.1620142939394433; AU_PI_GAP -0.113880201728348; AU_YHAT_DW_GAP 0.0560384126887793; AU_QM_GAP 0.02889999999797637; AU_YHAT_NMK_GAP 0.02519421526923327; AU_DPCOM 0.01568579277991947; AU_G_GAP 0.01063736636324872; AU_I_GAP -0.002865641853634307; AU_PIBAR -0.002129183615175005; AU_PI_M 0.0005218422997429293; AU_U_GAP 0.0003389187462381082; AU_S_GAP_LAG -0.0002486414849470453; AU_YHAT_US 0.000145120699339733; AU_S_GAP 0.0001038348480330455; AUX_DIFF_10, AU_YH_RATIO, AU_TAU_PAYG_GAP, AU_I_GAP_LAG = 0 | DERIVED (minted) | cons.m:1086-1087 | Minted from the companion VAR `esat_consumption` (CBR:2), whose perceived laws are the shared belief core's literals, "generated from the compiled production model" (CBR:51-53). | none |
| **AU_YH_RATIO** | | | | | |
| `au_cty_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | `auspac/model/apply_income_ratio_gap.m:21` | "ROW CT (R404): the income ratio on actual income". File header: "the consumption target's income ratio reads ACTUAL real after-tax household income, the FR-BDF form c* = const + ybar + PV(yH - ybar) + a(r gap)". Also gates the income term of AU_WEALTH_GAP. | topic 49 |
| `rho_yh_aux` | 0.9636 | IMPOSED-CALIBRATED LITERAL (typed; described as an estimate) | `auspac/auspac_income_rho_lookup.m:8` `case 'rho_yh_aux', v = 0.9636;` (wraps `pprod` at cons.m:53; ported read cons.m:77) | Lookup header: "ROW CT (R404, register §1.-1119): rho_yh_aux is the persistence of ACTUAL real after-tax household income relative to potential, AU_YH_DIS_REP ex 2020-21 (0.9636, t 39); the reference's 0.7837 described its own proxy." ref 0.7837. The regression is not run in the block; CBR:34 prints the value under "PORTED". In the joint's AU_YH_RATIO equation it is multiplied by (1 - au_cty_on) = 0; it acts through the minted component-4 weight, the 0.5696 literal and row CO2's coefficients. | topic 49 ("the PV is income-only at AR 0.9636") |
| `a_yh_y` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | `auspac/auspac_income_rho_lookup.m:9` `case {'a_yh_y','a_yh_u'}, v = 0;` | Lookup header: "a_yh_y, a_yh_u are zero: neither is significant on actual income (t 0.08, -1.78), so PV reads income alone, the FR-BDF form." ref 0.12. SP:178 `S4:a_yh_y EXPECTED`: "the output-gap loading has t 0.08, not significant, dropped at the build." CBR:35 prints it under "PORTED". | topic 49 |
| `a_yh_u` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | same line | ref -0.07. SP:179 `S4:a_yh_u EXPECTED`: "the unemployment loading has t -1.78, not significant, dropped at the build." | topic 49 |
| `au_hy_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:272 (equation edit ARR:265-268) | Model line 2341: "ROW A1: the household income ratio is taken from household potential, the object the target adds back (FR-BDF form)". ARR:258-264 cites wp736 eq. 59-60, ECB-BASE eq. B.45, ECB-MC DE_HH_EDIR; register 1.-1178. | name 76 |
| **AU_YHP** | | | | | |
| `au_yp_rho` | 0.95 | IMPOSED-CALIBRATED LITERAL | ARR:144 | "REVIEW ROW 2.3: CALIBRATED, the discount factor of the MCE income recursion". ARR:128-129: "not identified on history, where the gap is the record's small proxy". | name 71 |
| **AU_TGAIN** | | | | | |
| `au_tg_res` | 0.21962315443186742 | DERIVED | ARR:31 `au_tg_res = au_chi_cit_gos + au_chi_roy_vn;` (replacing `apply_tg_income.m:27` `1 - au_phi_fo`) | "REVIEW ROW 1.4: company tax + royalties. [superseded] 1 - au_phi_fo". Only reader AU_TGAIN, which is read under (1 - au_trx_on) = 0. | topic 67, 77 |
| `au_tg_rp0` | 0.845140222287476 | DATA SHARE (launch constant) | `auspac/model/apply_tg_income.m:28` | "ROW DH5.2: launch relative price AU_VN_M/(AU_Q_M*P_C), READ from data/dbase_updated.mat row 134". | none |
| **AU_WB_L** | | | | | |
| `au_wb_l_launch` | -3.236860613906824 | DATA SHARE (launch constant) | cons.m:241 `wb_launch = wb_lvl_raw(find(isfinite(wb_lvl_raw), 1, 'last'));`, set cons.m:348 | CBR:113-116: "the wage-bill level's launch value, a re-centring CONSTANT with no economics". | none |
| **AU_WT_H_REAL_GAP** | | | | | |
| `au_alpha_wth_payg` | -0.4 | PORTED (`alpha_wtH_tau`) | fisc.m:532 (map), set fisc.m:545 | ref -0.4. FBR:192 "<- production alpha_wtH_tau". REF :4111 "KEPT CALIBRATED (B9): insignificant throughout; proxy quality uncertain." fisc.m:555 keeps it because "R231's host leg reads it". | topic 39 |
| **AU_TR_H_REAL_GAP** (and AU_TR_H_FISC) | | | | | |
| `au_rho_tr` | 0.5 | PORTED (`rho_tr`) | fisc.m:45 (map), set fisc.m:60 | ref 0.5. FBR:85. REF :1238 "transfer real-income gap persistence (B9 2026-07-24: est 0.21 t_NW=1.88 BORDERLINE" (comment truncated at the source line). | none |
| `au_alpha_tr_tauG` | 0.743036750483559 | DERIVED | fisc.m:73 `set_param_value('au_alpha_tr_tauG', pval('au_tau_G_ss')*(-fc1_sf_k)/(fc1_share_t*pval('au_w_bG_payg')));` re-checked fisc.m:567-568 | fisc.m:67-68: "FC1: ... ONE budget dollar of the stabiliser is ONE dollar of household transfers ... = 0.065 x 0.70 / (0.130288 x 0.47) = 0.743037. [superseded 2026-11-14, row FC1] the archived model's calibration 0.4". Inputs: `tau_G_ss` 0.065 (ported), `sf_k` -0.70 (typed, fisc.m:71), transfer share of the ported `w_sav` set, `au_w_bG_payg` 0.47 (ported). ref `alpha_tr_tauG` = 0.4. FBR:86. | topic 74 |
| `au_tau_G_ss` | 0.065 | PORTED (`tau_G_ss`) | fisc.m:40 (map), set fisc.m:60 | ref 0.065. FBR:71. REF :1800 has no comment. cons.m:770-771 calls 1/0.065 "a 15.4x AMPLIFIER on the debt-stabilising tax gap". | none |
| `au_alpha_tr_u` | 0.3 | PORTED (`alpha_tr_u`) | fisc.m:532 (map), set fisc.m:545 | ref 0.3. FBR:193. REF :1240 "countercyclical transfers (u_gap up -> transfer income up)". `auspac/aux/unit_bridges_pin.txt:33`: "the PERCENT->FRACTION /100 is VISIBLE on AU_U_GAP(-1) in fiscal.mod; was MISSING until this row (transfers ran 100x)". | none |
| `au_alpha_tr_payg` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | fisc.m:558 `set_param_value('au_alpha_tr_payg', 0);` (after the port at fisc.m:533) | fisc.m:553: "(a) the transfers leg retires: transfer history has been gross benefits since SP.M1c, so the reference's 'net transfer income' loading is a duplicate". ref `alpha_tr_tau` = -0.4. SP:194 `S4:au_alpha_tr_payg EXPECTED` (row TX1, R437, §1.-1175; "Disclosed at DISCLOSURES 39"). FBR:194. | topic 39 |
| **AU_PROP_H_REAL_GAP** | | | | | |
| `au_prop_launch` | -4.676316664796165 | DATA SHARE (launch constant) | fisc.m:666 `prraw = log(dbase.AU_PROP_HR.data) - prtrend; prlaunch = prraw(find(isfinite(prraw), 1, 'last'));`, set fisc.m:667 | FBR:102 "the launch value of log(AU_PROP_HR) - (NSTAR + PROD_LAB), a re-centring". Register 1.-575 cited at fisc.m:664. | none |
| **AU_PROPN / AU_GOS_DIST / AU_VA_DIST** | | | | | |
| `au_ry_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:326 (equation edit ARR:321-323) | Model line 2345: "ROW RY: residents' property income moves with their share of the mining surplus net of royalties, gap form (0: gross of royalties, the form before the row)". ARR:317-320: royalties were "counted twice"; register 1.-1182. | name 79 |
| `au_phi_fo` | 0.7 | PORTED (`phi_fo`) | fin.m:885 (map), set fin.m:889; also `auspac/data/build_sector_layer.m:278` | ref 0.7. REF :1682 "foreign-ownership share of mining equity. DATA-ANCHORED 2026-07-24: ABS 5302 Table 20". Read by six equations. | topic 63, 77 |
| `au_chi_roy_vn` | 0.09883041949434034 | DERIVED | fisc.m:257 `au_chi_roy_vn = chi_roy0 / d3_s_vn0;`, set fisc.m:260 | `chi_roy0 = pprod_e('chi_roy_gdp')` (fisc.m:95; ref 0.009) over `d3_s_vn0 = E.AU_VN_M(e7t1) / E.AU_YEN(e7t1)` (fisc.m:254, a launch-quarter data share). FBR:109. REF :1681 "royalty windfall, pp-of-GDP per pp commodity gap (lagged 1q)". | none |
| `au_sh_dist0` | 0.4611150381605833 | DATA SHARE (launch constant) | `auspac/data/build_sector_layer.m:312-313` `sh0 = shd(find(isfinite(shd), 1, 'last'));` | "the launch profit share, READ". | none |
| `au_cti_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:316 | Model line 2344: "ROW CT: a change in company tax is paid by owners, residents out of property income and the foreign owners of mining out of theirs, gap form (0: paid by no account, the form before the row)". Register 1.-1181. | name 78 |
| `au_w_bG_cit` | 0.2 | PORTED (`w_bG_cit`) | fisc.m:42 (map), set fisc.m:60 | ref 0.2. FBR:77. REF :1244 "CIT revenue base share ~ corporate GOS/GDP (ABS 5206 income side, approx). CALIBRATED-DISCLOSED." | none |
| **AU_OWN_N / AU_OWN_GAP** | | | | | |
| `au_chi_cit_gos` | 0.1207927349375271 | DERIVED | fisc.m:256 `au_chi_cit_gos = chi_cit0 / d3_s_vn0;` | `chi_cit0 = pprod_e('chi_cit_gdp')` (ref 0.011) over the same launch share. FBR:107. REF :1680 "company-tax resource windfall, pp-of-GDP per pp commodity gap". fisc.m:246-247: "UNIT PRICE PASS-THROUGH, DISCLOSED". | none |
| `au_owd_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:301 | Model line 2343: "ROW C2: the foreign owners are paid on the mining surplus net of depreciation (0: gross, the form before the row)". Register 1.-1179. | name 77 |
| `au_delta_k_m` | 0.0154 | PORTED (`delta_k_m`) | `auspac/blocks/mining.m:30-31` (loop `set_param_value(['au_' nm{1}], pprod(nm{1}))`) | ref 0.0154. REF :1549 "mining depreciation". | none |
| `au_wqn_m` | 0.118 | PORTED (`w_qn_m`) | fin.m:886 (map), set fin.m:889 | ref 0.118. REF :1524 "mining (supply block)". | none |
| `au_pcom_aud_norm` | -0.536939514290727 | DATA SHARE (sample mean) | fin.m:917 `h5_al = dbase.AU_PCOM_AUD_EQ.data; h5_norm = mean(h5_al(isfinite(h5_al)));`, set fin.m:918 | fin.m:906-907 cite R279 §1.-920 and R288 §1.-924. | none |
| `au_bw_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:207 | Model line 2337: "REVIEW ROW BW: the mining VA price reads the world bulk price wedge (deviation from its reference path)". | none |
| **AU_YH_INC_AGG / AU_YH_DIS_REP / AU_S_H_GAP** | | | | | |
| `au_w_sav_l` | 0.896 | PORTED (`w_sav_L`) | fisc.m:535 (map), set fisc.m:545 | ref 0.896. FBR:195. REF :4134 "labour-income share of GDI (compensation + gross mixed income) [SA re-pin 2026-07-10: was 0.899]". No data line in the dd block computes it. | none |
| `au_w_sav_t` | 0.154 | PORTED (`w_sav_T`) | fisc.m:535 | ref 0.154. FBR:196. REF :4135 "transfer-income share of GDI (total secondary income receivable) [SA re-pin 2026-07-10: was 0.152]". | none |
| `au_w_sav_p` | 0.132 | PORTED (`w_sav_P`) | fisc.m:535 | ref 0.132. FBR:197. REF :4136 "property-income share of GDI (dividends/rent/net interest received) [SA re-pin 2026-07-10: was 0.129]". | none |
| `au_dis_tax` | -0.3967851099830795 | DERIVED | fisc.m:562 `set_param_value('au_dis_tax', tx1_sf_k - (pval('au_w_sav_l')/(pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p')))*pval('au_alpha_wth_payg'));` | = -0.70 - 0.758037 x (-0.4). `tx1_sf_k = -0.70` typed at fisc.m:559 and asserted equal to cons.m:685 `sf_k = -0.70;`, whose comment (cons.m:675-676) reads "SP.F stage A: host -1.12, long run -0.72, never rejecting -0.70" (R229). FBR:215. | topic 39 |
| `au_dwi_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | ARR:361 | Model line 2348: "ROW DW: household income counts the operating surplus of dwellings owned by persons, gap form (0: it reaches no account, the form before the row)". Register 1.-1182, 1.-1184. | name 81 |
| `au_w_sav_d` | 0.132917696314 | DATA SHARE | ARR:349 `dww = mean(dwr(end-7:end));` (ratio built ARR:345-348 from `data/abs_rba/abs_5206_household_income.xlsx`), written ARR:362 | "ROW DW: CALIBRATED from data, GOS of dwellings owned by persons over gross disposable income (ABS 5206 A2303373F / A2302939L, SA, mean of the last eight quarters)". | topic 81 |
| `au_c_share_sav` | 0.826 | PORTED (`c_share_sav`) | fisc.m:536 (map), set fisc.m:545 | ref 0.826. FBR:198. REF :4137 "consumption share of gross disposable income". | none |
| **AU_FWSTOCK_GAP** | | | | | |
| `au_theta_fw` | 0.05 | PORTED (`theta_fw`) | fisc.m:537 | ref 0.05. FBR:202. REF :4125 "fin-wealth stock EC / decumulation rate ... Stationarity+BK safety, the nfa_gdp theta_nfa pattern." | topic 50 ("decumulation 0.05 kept") |
| `au_s_fw` | 0.0625 | PORTED (`s_fw`) | fisc.m:537 | ref 0.0625. FBR:203. REF :4126 "STRUCTURAL flow-to-stock rate = (S/Y)/(FW/Y) with household financial wealth ~16x quarterly GDP -> 1/16." | none |
| `au_alpha_fw_y` | 0.1 | PORTED (`alpha_fw_y`) | fisc.m:538 | ref 0.1. FBR:204. REF :4128 "procyclical (equities rise in booms)". | none |
| `au_alpha_fw_i` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | fisc.m:551 `set_param_value('au_alpha_fw_i', 0);` (after the port at fisc.m:538) | ref `alpha_fw_i` = -0.675. SP:184 `S4:au_alpha_fw_i EXPECTED`: "row FWV (R406, register §1.-1126): financial wealth is revalued on yield CHANGES ... as ECB-MC's DE_HH_FWN; the level leg on the short-rate gap (-0.675, calibrated) is off, its form not identified on AU data (t -1.2, §1.-1124)." FBR:205 prints "au_alpha_fw_i = +0 <- production alpha_fw_i". | topic 43, 50 |
| `au_fw_ve` | -0.23128 | IMPOSED-CALIBRATED LITERAL | fisc.m:551 `set_param_value('au_fw_ve', -0.23128);` | fisc.m:551: "ROW FWV: the ECB-MC revaluation, calibrated (apply_FWV.py)". Not printed in FBR (not found there). | topic 50 ("a CALIBRATION, not an estimate: market-valued equity 0.474 and bonds 0.094 of household financial assets (ABS 5232 T35, APRA superannuation allocation) times the price response of a perpetuity ..."; "neither the level form nor the change form is identified on Australian data"), 43 |
| `au_fw_vb` | -0.08938 | IMPOSED-CALIBRATED LITERAL | fisc.m:551 | Same comment. Not printed in FBR. | topic 50, 43 |
| **AU_WEALTH_GAP** | | | | | |
| `au_rho_wlth` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | fisc.m:550 | ref `rho_w` = 0.9. SP:183 `S4:au_rho_wlth EXPECTED`: "row NW (R405, register §1.-1124): the wealth law is an identity on ABS 5232 shares with no smoother, as ECB-MC (DE_HH_TWR is not smoothed)." FBR:206 prints "<- production rho_w". | topic 50 |
| `au_kappa_ph` | 0.6887 | IMPOSED-CALIBRATED LITERAL (typed data share) | fisc.m:550 `set_param_value('au_kappa_ph', 0.6887);` | fisc.m:551 comment: "ROW NW: ECB-BASE household wealth, ABS 5232 T35 shares (last 4 q)". The share is typed; no line in the block computes it. ref `kappa_ph` = 1. FBR:207 prints "au_kappa_ph = +0.6887 <- production kappa_ph". | topic 50 ("ABS shares 0.6887 / 0.5129 / 0.2016") |
| `au_kappa_ihq` | 0 | IMPOSED-CALIBRATED LITERAL (zero) | fisc.m:550 | ref 0.1. SP:182 `S4:au_kappa_ihq EXPECTED`: "row NW (R405 ...): the wealth law is the ECB-BASE share identity ...; the dwelling-investment flow leg is dropped, the housing stock leg left out (<= 0.007 in the target on 100 bp)." FBR:208 prints "<- production kappa_ihq". | topic 50 |
| `au_kappa_nwy` | 0.6887 | IMPOSED-CALIBRATED LITERAL (typed) | fisc.m:550 `set_param_value('au_kappa_nwy', 0.6887);` (default 0 at `auspac/blocks/fiscal.mod:329`) | `fiscal.mod:978`: "ROW NW: gross housing wealth as a ratio to disposable income (ECB-BASE eq 59, homogeneous eq 5)". Same number as `au_kappa_ph`. No reference counterpart in the map (fisc.m:524-540). Not printed in FBR (not found there). | topic 50 |
| `au_kappa_debt` | 0.2016 | IMPOSED-CALIBRATED LITERAL (typed data share) | fisc.m:550 | Same ROW NW comment. ref `kappa_debt` = 0.3. FBR:209 prints "<- production kappa_debt". | topic 50 |
| `au_kappa_fw` | 0.5129 | IMPOSED-CALIBRATED LITERAL (typed data share) | fisc.m:550 | Same ROW NW comment. ref `kappa_fw` = 0.5. FBR:210 prints "<- production kappa_fw". | topic 50 |
| **AU_D2Y_GAP** | | | | | |
| `au_rho_d2y` | 0.68 | PORTED (`rho_d2y`) | fisc.m:530 | ref 0.68. FBR:190. REF :4091 "leverage-gap persistence. ESTIMATED (estimate_leverage_d2y.m, RBA E2 housing debt/income, Hamilton filter t=10.1). Detrend range 0.68-0.98." | none |
| `au_a_d2y_to` | 0.1 | PORTED (`a_d2y_to`) | fisc.m:530 | ref 0.1. FBR:191. REF :4097 "leverage <- turnover ... CALIBRATED (unestimable w/o turnover data)". | none |
| **AU_TO_GAP** | | | | | |
| `au_rho_to` | 0.75 | PORTED (`rho_to`) | fisc.m:529 | ref 0.75. FBR:186. REF :4093 "C1: housing-turnover gap persistence." | none |
| `au_a_to_ph` | 0.5 | PORTED (`a_to_ph`) | fisc.m:529 | ref 0.5. FBR:187. REF :4094 "turnover <- house-price MOMENTUM (dln_ph); hot markets -> more transactions." | none |
| `au_a_to_stamp` | 1.5 | PORTED (`a_to_stamp`) | fisc.m:529 | ref 1.5. FBR:188. REF :4095 "turnover <- stamp duty (the AU LOCK-IN ...). KEY channel." `CLAUDE.md` lists `a_to_stamp=1.50` among closed items. | none |
| `au_a_to_r` | 0.5 | PORTED (`a_to_r`) | fisc.m:530 | ref 0.5. FBR:189. REF :4096 "turnover <- policy rate (affordability; rate up -> fewer buyers)". | none |
| **AU_DSR_GAP** | | | | | |
| `au_rho_dsr` | 0.2897 | PORTED (`rho_DSR`) | fisc.m:536 | ref 0.2897. FBR:199. REF :4088 "DSR-gap persistence given the rate regressor". | none |
| `au_lh_anchor` | 1.6674 | DERIVED | fisc.m:573 `f7_lh_anchor = pprod_e('i_ss') + (1 - pprod_e('omega_lh'))*pprod_e('tp_ss') + pprod_e('spread_lh');`, set fisc.m:574; the same derivation at dwel.m:159 | = 1.0491 + 0 x 0.3 + 0.6183. FBR:216. | none |
| `au_d2y_ss` | 5.9098 | PORTED (`d2y_ss`) | fisc.m:536 | ref 5.9098. FBR:200. REF :4089 "LR DSR slope on i_lh, pp per %/q (= 4x annual debt/income)". | none |
| `au_kappa_dsr_d2y` | 0.05 | PORTED (`kappa_dsr_d2y`) | fisc.m:537 | ref 0.05. FBR:201. REF :4092 "DSR response to the leverage gap (... ~SS debt-service rate, CALIBRATED)". | none |
| **AU_DEP_INC_GAP / AU_I_DEP_GAP** | | | | | |
| `au_rho_dep_inc` | 0.2897 | PORTED (`rho_dep_inc`) | fisc.m:527 | ref 0.2897. FBR:181. REF :4101 "deposit-income gap persistence (= rho_DSR mirror)". | none |
| `au_dep2y_ss` | 3.1939 | PORTED (`dep2y_ss`) | fisc.m:527 | ref 3.1939. FBR:182. REF :4100 "LR deposit-income slope on i_dep, pp per %/q (= 4x deposit/income)". | none |
| `au_rho_idep` | 0.8 | PORTED (`rho_dep`) | fisc.m:526 | ref 0.8. FBR:178. REF :2039 "deposit-rate repricing smoothing". | none |
| `au_omega_dep` | 0.7 | PORTED (`omega_dep`) | fisc.m:526 | ref 0.7. FBR:179. REF :2037 "CASH-rate share of the deposit-rate anchor". | none |
| `au_i_ss` | 1.0491 | PORTED (`i_ss`) | fisc.m:51 and fisc.m:525 (maps); fin.m:886 | ref 1.0491. FBR:92, 176. REF :1188 has no comment. Read by six equations. | none |
| **AU_I_LH** | | | | | |
| `au_rho_lh` | 0.7917 | PORTED (`rho_lh`) | fin.m:814 | ref 0.7917. REF :1769 "@prov data/pac_blocks/results_financial_block_xm.txt 0.7917, S2(b) omega=1 imposed, FILRHLBVD discounted vintage, t_HAC +11.48, N=86". | topic 43 |
| `au_omega_lh` | 1 | PORTED (`omega_lh`) | fin.m:816; asserted == 1 at fin.m:832 | ref 1. REF :1771 "@prov-exempt IMPOSED at 1 on institutional grounds (AU mortgages are variable-rate)". | topic 43 |
| `au_spread_lh` | 0.6183 | PORTED (`spread_lh`) | fin.m:815 | ref 0.6183. REF :1779 "@prov data/pac_blocks/results_financial_block_xm.txt 0.6183 ... N=86". | none |
| **AU_DLN_PH / AU_PH_EQ** | | | | | |
| `au_rho_ph` | 0.5645399861538045 | ESTIMATED | dwel.m:304 `ph4_b = ph4_X \ ph4_y; ... ph4_tv = ph4_b ./ ph4_se;`, adopted dwel.m:311-312 | DBR:207 "persistence +0.5645 (t 6.94) reference 0.5114 shipped 0.5645 ESTIMATED". dwel.m:290-291: "REVIEW ROW 4.3 (register §1.-1173; ruling R435) ... OLS of the law as it ships (no constant), sample 1995Q1 on without 2020Q1-2021Q4". ref 0.5114. | topic 72 |
| `au_alpha_ph_y` | 0 | PORTED (`alpha_ph_y`) | dwel.m:155 | ref 0. SP:161 `S4:au_alpha_ph_y EXPECTED`: "= production alpha_ph_y = 0 ... The ACTIVITY leg of dln_ph, which production's own comment at :3204 calls a 'BK exception'." | none |
| `au_dwei_on` | 1 | IMPOSED-CALIBRATED LITERAL (0/1 switch) | `auspac/model/apply_dwelling_expected_inflation.m:32` | "ROW DW1: the dwelling real rates read EXPECTED inflation in gap form" (register §1.-784). | topic 84 |
| `au_alpha_ph_r` | -0.47 | IMPOSED-CALIBRATED LITERAL | dwel.m:323 `if ph4_phr, ph4.r = -0.47; end`, set dwel.m:326 | dwel.m:318-322: "ROW PHR (register 1.-1184; ruling R446, the principal, 2026-11-17: 'take -0.47'). The loading is CALIBRATED at -0.47: the largest value the acceptance test below admits on this sample (the free estimate's 95 % interval reaches about -0.474) and close to the law's estimate to 2019Q4 (-0.52, t -1.83)." DBR:209 "real rate free estimate +0.0037 (t 0.02; not identified) reference -0.8253 (t against it +3.40) shipped -0.4700 (t against it +1.95)". ref -0.8253. | topic 83 |
| `au_lambda_ph` | 0.03033092162816333 | ESTIMATED | dwel.m:304, adopted dwel.m:311-312 | DBR:208 "speed +0.0303 (t 1.86) reference 0.1840 (t against it -9.41) shipped 0.0303 ESTIMATED". dwel.m:307-308: adopted "on the test AGAINST THE REFERENCE VALUE IT REPLACES ... not on its t against zero, which is borderline". ref 0.184. | topic 72 |
| `au_alpha_ph_hd` | 0.1408904278021261 | DERIVED | dwel.m:311 `ph4.hd = port_hp.au_alpha_ph_hd * ph4_b(3) / port_hp.au_lambda_ph;` | = 0.8547 x 0.03033 / 0.184 (the reference's long-run loading at the estimated speed). DBR:210 "housing demand -0.0506 (t -0.35) reference 0.8547 (t against it -6.18) shipped 0.1409 CALIBRATED: the reference's long-run loading (t of the fit against it -1.31)". | topic 72 |
| `au_theta_uc` | 4 | PORTED (`theta_uc`) | dwel.m:152 | ref 4. REF :2055 "user-cost-in-levels loading (falling trend real rate -> uc_trend down -> ph_eq up)". | none |
| `au_theta_stamp` | 2 | PORTED (`theta_stamp`) | dwel.m:153 | ref 2. REF :2056 "OTC-B: stamp-duty CAPITALISATION into the house-price target ph_eq." | none |
| **AU_TAU_PAYG_GAP** | | | | | |
| `rho_tau_PAYG` | 0.7761518512923614 | ESTIMATED | cons.m:320 `sfX = [ones(numel(sft),1) taug(sft-1) ygap(sft-1)]; sfb = sfX \ taug(sft);`, adopted cons.m:323, set cons.m:350 | CBR:28-30 "ESTIMATED (ROW SP.F: the PAYG gap's law on the observed ABS 5206 tax/COE gap, adopted iff abs(t) >= 1.96; T 126) ... rho t 13.30". ref 0.92. Rule R89 cited at cons.m:318; R229, register §1.-832 at cons.m:311. | topic 39 |
| `alpha_tau` | 0.05 | PORTED (`alpha_tau`) | cons.m:76 (kept because cons.m:324's test fails) | CBR:30 "alpha t 0.04 (not adopted -> the ported anchor, listed under PORTED)". ref 0.05. REF :1233 "revenue-side automatic stabiliser: tax-rate gaps load lagged yhat_au". | topic 39 |
| **AU_DLN_C** | | | | | |
| `au_chi_csup` | 1 | PORTED (`chi_csup`) | typed at `auspac/blocks/consumption.mod:314`; asserted equal to `pprod('chi_csup')` at cons.m:1310 | ref 1. REF :1657 "Stage H. DISABLE SWITCH: 0 zeroes the dln_c/ln_C push". | none |
| `au_s_crent` | 0.217552 | PORTED (`s_crent`) | typed at `auspac/blocks/consumption.mod:315`; asserted at cons.m:1311 | ref 0.217552. REF :1649 "gross-value share of rent (actual+imputed) in household consumption". | none |
| **Followed one level** | | | | | |
| `au_omega_coe` (AU_I_COE_GAP) | 0.15 | PORTED (`omega_coe`) | fin.m:886 | ref 0.15. REF :1775 "CASH-rate share of cost-of-equity anchor (equity duration-long)". | none |
| `au_taylor_rho` (AU_I_GAP) | 0.92 | IMPOSED-CALIBRATED LITERAL | `auspac/blocks/policy.m:132` | PBR:40 "CALIBRATED 0.92 (R384, §1.-1084; REVIEW ROW 5.1: the estimate without the floor quarters 2020Q2-2022Q1 is 0.9435, s.e. 0.0200, T 117, t against 0.92 +1.17 ...; the full-sample estimate 0.9600". | topic 33 |
| `au_taylor_pi_r` (AU_I_GAP) | 0.0815412048288683 | DERIVED | `auspac/blocks/policy.m:132` `port.au_taylor_pi_r = pir_est*(1 - 0.92)/(1 - rho_est);` | PBR:41 "RE-DERIVED (R384, §1.-1084): the estimate 0.040731 x (1-0.92)/(1-0.9600), the long-run inflation response 1.0193 held". | topic 33 |
| `au_taylor_u_r` (AU_I_GAP) | -0.0273056 | PORTED (-(1-`lambda_i`) x `beta_u`) | `auspac/blocks/policy.m:68` | = -(1 - 0.9576) x 0.644. PBR:56 "ANCHOR TEST ... native -0.021843 s.e. 0.013869 anchor -0.027306 t vs anchor +0.39 ... not distinguishable from the anchor". | topic 33 |
| `au_piss_au` (AU_P_C_L, AU_P_STAR_L) | 0.625 | PORTED (`pi_ss_au`) | `auspac/blocks/prices.m:344` | ref 0.625. Read by 25 equations. | none |
| `au_rho_pcom`, `au_b_us_pcom` (AU_DPCOM) | 0.3839, 0.2895 | PORTED (`rho_pcom`, `b_us_pcom`) | `auspac/blocks/mining.m:30-31` | ref 0.3839, 0.2895. AU_DPCOM enters AU_PV_YH at a literal 0. | none |
| `au_b_cn_pcom` (AU_DPCOM) | 1.0014 | PORTED (`b_cn_pcom`) | `auspac/blocks/mining.m:78` (map) | ref 1.0014. | none |
| `au_dwl_tar_const` (AU_IH_O) | -5.267346620360728 | ESTIMATED | dwel.m:395-396 `dbase = dyn_ols(dbase, {'AU_DWL_TARGET', 'AU_IH_O'}, {'AU_DWL_TARGET'}, {}, {{'au_dwl_tar_const'}}, rangeOLS);` | DBR:54. Enters AU_WEALTH_GAP only through `au_kappa_ihq` = 0. | none |
| `au_dwl_scale` (AU_IH_O) | 1 | IMPOSED-CALIBRATED LITERAL | `auspac/blocks/dwelling.mod:236` | DBR:59 "(unit LR elasticity; production imposes a_ih_y == 1-rho_ih_aux)". | none |
| `au_ecm_pac_ih` (AU_IH) | 0.05 | IMPOSED-CALIBRATED LITERAL (typed; described as an estimate) | dwel.m:456 | dwel.m:456 "ROW SP.L1 (R259, §1.-877): ESTIMATED, PAC-consistent profile (interval 0.020..0.080; b0_ih 0.5397 rejected, LR 236)"; dwel.m:454-455: "the two speeds below are SET AS LITERALS, the SP.L1 profile's point values". DBR:45 "ANCHOR TEST ... native +0.064868 s.e. 0.040817 anchor +0.050000 t vs anchor +0.36". | none |
| `au_ih_pac_L1` (AU_IH) | 0.2 | IMPOSED-CALIBRATED LITERAL (typed; described as an estimate) | dwel.m:457 | "ROW SP.L1 (R259): ESTIMATED jointly (set 0.05..0.30; the E1-ih value 0.5665 rejected)". DBR:46 native +0.221421 s.e. 0.069904, t vs anchor +0.31. | none |
| `pac_ih_component1_pac_growth_neutrality_correction` (AU_IH) | 0.179287031346035 | DERIVED (minted) | dwel.m:448 `pac.update.expectation('pac_ih');` | Dynare PAC mint. | none |
| `au_ih_hat_w` (AU_IH) | 1 | IMPOSED-CALIBRATED LITERAL | `auspac/blocks/dwelling.mod:223` | DBR:29 "the ll component's target weight, 1 BY CONSTRUCTION". | none |
| `au_ih_ygap_sr` (AU_IH) | 0.2179 | PORTED (`b3_ih`) | dwel.m:30 | DBR:16 "the ported value KEPT (R261): AU OLS 2.24 is mostly the mechanical part". | none |
| `au_ih_pop` (AU_IH) | 1 | PORTED (`kappa_ih_pop`) | dwel.m:127 | DBR:20. | none |
| `au_ih_dy` (AU_IH) | 0 | IMPOSED-CALIBRATED LITERAL (zero) | dwel.m:458 | SP:116 `S4:au_ih_dy EXPECTED`: "RETIRED at P61 (R3): production's dwelling host has no GDP-growth leg". DBR:47 native +0.438441, t vs anchor +1.56. | none |
| `au_ih_ceg` (AU_IH) | 0.5481 | PORTED (`c_eg`) | dwel.m:133 | DBR:68. | none |
| literals in `AU_BS_PI_GAP` and the other `AU_BS_*` laws (not parameters) | e.g. 0.2578, 5.1182, 0.0193, 0.0048 | PORTED (generated literals) | `auspac/blocks/belief_core_vals.inc` (generated); asserted against `pprod` at cons.m:357-367 | CBR:51-53: "supplied by the SHARED BELIEF CORE (belief_core_vals.inc, generated from the compiled production model)". | none |

**Also found, not on the list** [stated]: `AU_B_H` (model line 3140) uses `au_w_c` = 0.55 and `au_w_ih` = 0.06, both PORTED (`w_c`, `w_ih`; fisc.m:42-43; ref 0.55, 0.06), and `au_w_G_ss`, `au_w_F_ss`, `au_w_N_ss` (ported, fisc.m:38-39 map; values not looked up here).

**Counts** [inferred, from the table above; the first 108 rows = the listed equations, excluding the "followed one level" rows and the two families of minted vectors counted as one row each]: ESTIMATED 4 (`au_consumption_tar_const`, `rho_tau_PAYG`, `au_rho_ph`, `au_lambda_ph`); DATA SHARE 7 (`au_elsqmt_launch`, `au_tg_rp0`, `au_wb_l_launch`, `au_prop_launch`, `au_sh_dist0`, `au_pcom_aud_norm`, `au_w_sav_d`), of which only `au_w_sav_d` is an economic share (the other six are launch or mean constants); the rest are PORTED, IMPOSED-CALIBRATED LITERAL or DERIVED.

## PART 3 - Flags (facts only)

### (i) PORTED or IMPOSED-CALIBRATED parameters whose reason text does not cite an Australian estimate or data moment

"Reason text" = the comment at the dd model's set site, plus the block report line and the structure-pin row where one exists. Where the frozen reference's own comment (REF) or a disclosure line does cite Australian data, that is noted, because the set site itself does not. [stated for what each text says; the sorting is inferred]

**No Australian estimate or data moment anywhere in the texts read:**
- `alpha_c_wb` 0.18 (and `au_c_trwb` 0.0309375, derived from it): REF cites FR-BDF-update WP1044. Disclosure 38 says the short-run legs "were also re-estimated ... and none is identified on Australian data, so they stay at the reference's values" (no number given for this leg).
- `au_c_tw_i`, `au_c_tw_pi`, `au_c_tw_i_live`, `au_c_tw_pi_live` (-/+0.011456): REF "(-0.48 x 2.3866, LR preserved)". Disclosure 32 lists the "consumption real-rate term" among the calibrated legs.
- `au_c_tw_yh` 1, `au_hh_ypot` 1: imposed unit weights (theory target).
- `au_yp_rho` 0.95: "the discount factor of the MCE income recursion"; "not identified on history".
- `au_ypot_qk` 0.51: "CRS-CES capital share".
- `au_tau_G_ss` 0.065: no comment at either site.
- `au_alpha_tr_u` 0.3: sign description only.
- `au_theta_fw` 0.05 ("Stationarity+BK safety"), `au_alpha_fw_y` 0.1 ("procyclical").
- `au_rho_wlth` 0 and `au_kappa_ihq` 0: the reason is the ECB-MC / ECB-BASE form.
- `au_a_d2y_to` 0.1 ("CALIBRATED (unestimable w/o turnover data)"), `au_rho_to` 0.75, `au_a_to_ph` 0.5, `au_a_to_stamp` 1.5, `au_a_to_r` 0.5: descriptions only.
- `au_kappa_dsr_d2y` 0.05 ("CALIBRATED"), `au_rho_dsr` 0.2897 and `au_rho_dep_inc` 0.2897 ("persistence given the rate regressor", "= rho_DSR mirror": no estimator artefact named).
- `au_rho_idep` 0.8, `au_omega_dep` 0.7: descriptions only.
- `au_i_ss` 1.0491: no comment.
- `au_omega_lh` 1: "IMPOSED at 1 on institutional grounds (AU mortgages are variable-rate)".
- `au_theta_uc` 4, `au_theta_stamp` 2: descriptions only.
- `au_delta_k_m` 0.0154: "mining depreciation".
- `au_chi_csup` 1 (a switch in the reference).
- All fifteen 0/1 switches in (ii): each reason is a design statement (a row and its ruling), not an estimate.
- `au_c_pvtax` 0 and `au_alpha_tr_payg` 0: the reason is a double-count (accounting), not an estimate.

**The set site cites no Australian estimate or data moment, but the REF comment or a disclosure line does:**
- `au_hh_cor_pac_L1` 0.01: REF "hit clamp; full-sample raw estimate still negative -> clamp retained, treat as calibrated".
- `au_alpha_wth_payg` -0.4: REF "KEPT CALIBRATED (B9): insignificant throughout".
- `au_rho_tr` 0.5: REF "B9 2026-07-24: est 0.21 t_NW=1.88 BORDERLINE" (the ported value is 0.5).
- `au_w_sav_l` / `au_w_sav_t` / `au_w_sav_p` (0.896 / 0.154 / 0.132) and `au_c_share_sav` 0.826: REF describes them as shares of gross disposable income, "SA re-pin 2026-07-10"; no dd-side computation, no series ID quoted.
- `au_s_fw` 0.0625: REF "household financial wealth ~16x quarterly GDP -> 1/16".
- `au_d2y_ss` 5.9098, `au_dep2y_ss` 3.1939: REF "= 4x annual debt/income", "= 4x deposit/income".
- `au_rho_d2y` 0.68: REF "ESTIMATED (estimate_leverage_d2y.m, RBA E2 housing debt/income, Hamilton filter t=10.1)".
- `au_rho_lh` 0.7917, `au_spread_lh` 0.6183: REF "@prov data/pac_blocks/results_financial_block_xm.txt ... t_HAC +11.48, N=86".
- `au_phi_fo` 0.7 (and `phi_fo_w_qn_m`, `au_wqn_m` 0.118): REF "DATA-ANCHORED 2026-07-24: ABS 5302 Table 20"; `w_qn_m` has only "mining (supply block)".
- `au_w_bG_cit` 0.2: REF "~ corporate GOS/GDP (ABS 5206 income side, approx). CALIBRATED-DISCLOSED."
- `au_s_crent` 0.217552: REF "gross-value share of rent (actual+imputed) in household consumption".
- `au_fw_ve` -0.23128, `au_fw_vb` -0.08938: set site says only "the ECB-MC revaluation, calibrated (apply_FWV.py)"; disclosure 50 gives the build-up from ABS 5232 T35 shares and states neither form is identified.
- `au_kappa_ph` / `au_kappa_nwy` / `au_kappa_fw` / `au_kappa_debt`: the set site names "ABS 5232 T35 shares (last 4 q)" but the numbers are typed; no line computes them from the data.

**For contrast, the reason text does cite an Australian estimate or data moment** [stated]: `au_ecm_pac_consumption` (range 0.04-0.14), `b3_c` (IV 0.165, t 1.28), `au_c_w` (t 0.74), `au_c_dsr` / `au_c_dep` (t 1.04, -0.23), `rho_yh_aux` (t 39), `a_yh_y` / `a_yh_u` (t 0.08, -1.78), `alpha_tau` (t 0.04, not adopted), `au_alpha_fw_i` (t -1.2), `au_alpha_ph_r` (free estimate +0.0037, t 0.02; acceptance test), `au_alpha_ph_y` (ported zero).

**Report-tag facts** [stated]:
- `consumption_block_report.txt` prints `b3_c` (0.08), `au_c_w` (0.1), `rho_yh_aux` (0.9636), `a_yh_y`, `a_yh_u`, `au_c_dsr`, `au_c_dep` and `au_elsqmt_launch` under the heading "PORTED (READ from auspac/ported/model_object.json ...)" (lines 32-49); their model values differ from the reference values (0.0265, 0.1193, 0.7837, 0.12, -0.07, -0.001006, +0.0005; no reference counterpart for the last).
- `fiscal_block_report.txt` lines 205-210 tag `au_alpha_fw_i`, `au_rho_wlth`, `au_kappa_ph`, `au_kappa_ihq`, `au_kappa_debt`, `au_kappa_fw` as "<- production ..." while the model values (0, 0, 0.6887, 0, 0.2016, 0.5129) are the fisc.m:550-551 overrides, not the reference values (-0.675, 0.9, 1, 0.1, 0.3, 0.5). `au_kappa_nwy`, `au_fw_ve`, `au_fw_vb` are not printed in that report.
- DISCLOSURES line 38 quotes "au_c_w 0.1193"; the compiled value is 0.1 (line 50 says 0.100).
- `auspac_structure_pin.txt:180` lists `S4:au_c_tg` as an EXPECTED zero; the compiled value is 1.
- DISCLOSURES line 11 says "Since row DB5.3 household income also carries the import mirror of the trading gain IN GAP FORM"; in the compiled model that term is multiplied by `au_c_tgm` = 0 (model line 2325: "the import mirror off").

### (ii) Every 0/1 switch and the form it restores

All values [stated] from `model_facts.py`; "restores" is quoted or paraphrased from the assignment comment in the model file (lines 2317-2364).

| switch | value | equation(s) | at the other value it restores |
|---|---|---|---|
| `au_cwg_on` | 1 | AU_HH_COR | 0: the wage leg reads the change of the labour-income gap only ("the form before the row", row CW) |
| `au_cei_on` | 1 | AU_HH_TARGET | 0: the target's real rate is deflated by same-quarter realised inflation `AU_PI_GAP` (before review row 4.1) |
| `au_ctw_on` | 0 | AU_HH_TARGET | 1: switches ON the real-wealth leg (wealth weight times the consumer price relative to the non-mining value-added price, less its reference). Built off ("TEST ROW CT") |
| `au_c_tg` | 1 | AU_HH_OCOR_L | 0: no trading-gain add-on in the target (row CT's form). At 1 the add-on is on, but see `au_trx_on` |
| `au_trx_on` | 1 | AU_HH_OCOR_L, AU_TR_H_FISC, AU_TR_H_REAL_GAP | 0: transfers read the stabiliser net of its resource-driven part (`AU_TAU_G_GAP - AU_TAU_G_RES`) and the target carries the live `AU_TGAIN` add-on (the forms before row TR) |
| `au_tgm_on` | 1 | AU_HH_OCOR_L | 0: the import-income gap term off (the reference-pass setting). Inert while `au_c_tgm` = 0 |
| `au_c_tgm` | 0 | AU_HH_OCOR_L | 1: the import mirror of the trading gain on (the form before review row 1.4, when it shared `au_c_tg`) |
| `au_yp_on` | 1 | AU_PV_YH | 0: the present value weights the income ratio at 0.5696 only (no permanent-income term; before review row 2.3) |
| `au_cyx_on` | 1 | pe_yh | 0: the shipped (ported) income expectation without row CO2's correction ("AUSPAC_CYX=ported: 0") |
| `au_cty_on` | 1 | AU_YH_RATIO, AU_WEALTH_GAP | 0: the income ratio follows the autoregressive law `rho_yh_aux*AU_YH_RATIO(-1) + a_yh_y*AU_Y_GAP(-1) + a_yh_u*AU_U_GAP(-1)/100 + res`, and the wealth law's income term drops out (before row CT, R404) |
| `au_hy_on` | 1 | AU_YH_RATIO | 0: the ratio does not subtract `AU_HYDEEP` (before row A1) |
| `au_ry_on` | 1 | AU_PROPN | 0: residents' property income gross of royalties (before row RY) |
| `au_cti_on` | 1 | AU_PROPN, AU_OWN_N | 0: a company-tax change "paid by no account" (before row CT of batch FI) |
| `au_owd_on` | 1 | AU_OWN_N | 0: foreign owners paid on the mining surplus gross of depreciation (before row C2) |
| `au_bw_on` | 1 | AU_OWN_GAP, AU_PI_Q_M | 0: no world bulk-price wedge in the mining price or the owners' income gap (before review row BW) |
| `au_dwi_on` | 1 | AU_S_H_GAP, AU_YH_DIS_REP | 0: the dwelling surplus "reaches no account" (three income legs; before row DW) |
| `au_dwei_on` | 1 | AU_DLN_PH, AU_UC_TREND | 0: dwelling real rates deflated by realised `AU_PI_GAP(-1)` (before row DW1) |

Related, not 0/1 switches but zeros that keep a written leg [stated]: `au_c_dsr`, `au_c_dep`, `au_c_pvtax`, `a_yh_y`, `a_yh_u`, `au_alpha_tr_payg`, `au_alpha_fw_i`, `au_rho_wlth`, `au_kappa_ihq`, `au_alpha_ph_y`, and (followed level) `au_ih_dy`. `au_chi_csup` = 1 is described in the reference as a "DISABLE SWITCH" (0 zeroes the rent leg of AU_DLN_C).

`auspac/parity/auspac_baseline.m:1089-1112` sets these to 0 for one no-shock reference pass [stated]: `au_tgm_on`, `au_dwei_on`, `au_cty_on`, `au_ctw_on`, `au_cei_on`, `au_hy_on`, `au_trx_on`, `au_ry_on`, `au_dwi_on`, `au_cwg_on`, `au_cti_on`, `au_yp_on`, `au_cyx_on`.

### (iii) Weight sets used in more than one equation, with sums

Values [stated]; sums and ratios are my arithmetic [inferred].

- **`au_w_sav_l`, `au_w_sav_t`, `au_w_sav_p`** (0.896, 0.154, 0.132): read by AU_S_H_GAP, AU_YH_INC_AGG, AU_YH_DIS_REP; also inside two derived parameters (`au_dis_tax`, fisc.m:562; `au_alpha_tr_tauG`, fisc.m:73 and 567). Sum = **1.182**. Normalised shares 0.758037 / 0.130288 / 0.111675 (CBR C3 note prints the same three). AU_YH_INC_AGG and AU_YH_DIS_REP divide by the sum; AU_S_H_GAP uses the raw weights.
- **With `au_w_sav_d`** (0.132917696314): read by AU_S_H_GAP and AU_YH_DIS_REP. Four-weight sum = **1.314917696314**. The dwelling share used in AU_YH_DIS_REP is 0.132918 / 1.314918 = 0.101084; in AU_S_H_GAP the leg enters at the raw 0.132918 and the other three legs are not rescaled.
- **`au_c_share_sav`** 0.826 (AU_S_H_GAP only) against the raw income weights: 1.182 - 0.826 = 0.356; with the dwelling leg 1.3149 - 0.826 = 0.4889.
- **Wealth shares** `au_kappa_ph` 0.6887, `au_kappa_fw` 0.5129, `au_kappa_debt` 0.2016 (AU_WEALTH_GAP only, but one set): 0.6887 + 0.5129 - 0.2016 = **1.0000**. `au_kappa_nwy` = 0.6887 = `au_kappa_ph`.
- **`au_c_tw_i` / `au_c_tw_pi`** (AU_HH_COR) and **`au_c_tw_i_live` / `au_c_tw_pi_live`** (AU_HH_TARGET): -0.011456 / +0.011456 in both; each pair sums to **0** (a real-rate term); belief = live is asserted (cons.m:713).
- **`au_rho_tr`, `au_alpha_tr_tauG`, `au_tau_G_ss`**: the same stabiliser term in AU_TR_H_FISC and AU_TR_H_REAL_GAP. (1 - 0.5) x 0.743037 / 0.065 = 5.716 per unit of the lagged stabiliser tax gap on impact; long run 0.743037 / 0.065 = 11.43.
- **`au_phi_fo`** 0.7: six equations (AU_GOS_DIST, AU_VA_DIST, AU_PROPN, AU_OWN_N, AU_OWN_GAP, AU_TB_GAP). Resident share 1 - 0.7 = 0.3. The product `au_phi_fo*au_wqn_m` = 0.0826 appears in AU_OWN_GAP and AU_TB_GAP; AU_HH_YPOT reads the separately declared `phi_fo_w_qn_m` = 0.0826 (same number, a different parameter).
- **`au_chi_cit_gos` + `au_chi_roy_vn`** = 0.1207927 + 0.0988304 = **0.2196232** = `au_tg_res`. The pair is read by AU_OWN_N and AU_REV_RES_GAP; `au_chi_roy_vn` also by AU_PROPN.
- **`au_w_bG_cit`** 0.2: AU_PROPN (times the resident share `AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M)`), AU_OWN_N (times one minus that share), AU_B_G. The two owner shares sum to **1** by construction.
- **AU_PV_YH weights**: 0.569638212343 on the ratio and (1 - 0.569638212343) = 0.430361787657 on AU_YHP; sum **1** with `au_yp_on` = 1.
- **Row CO2 coefficients** `au_cyx_y1 + au_cyx_y2 + au_cyx_p1 + au_cyx_p2` = **+0.0256881871** = minus the minted `h_pac_consumption_component4_var_AU_YH_RATIO_lag_1` (-0.0256881871); asserted at ARR:509.
- **`au_lh_anchor`** 1.6674: AU_DSR_GAP and AU_BLR_HAT. **`au_i_ss`** 1.0491: AU_I_DEP_GAP, AU_I_COE_GAP and four others. **`au_cti_on`, `au_trx_on`, `au_cty_on`, `au_dwi_on`, `au_bw_on`, `au_dwei_on`**: each gates more than one equation (see (ii)).

### (iv) Terms in AU_S_H_GAP, AU_YH_INC_AGG, AU_YH_DIS_REP with no counterpart in the other two

What each carries [stated, from the three equations at lines 3230, 3233, 3236]:

| item | AU_S_H_GAP (saving gap) | AU_YH_INC_AGG | AU_YH_DIS_REP |
|---|---|---|---|
| after-tax labour income `AU_WT_H_REAL_GAP` | yes, raw weight 0.896 | yes, share 0.896/1.182 | yes (through INC_AGG) |
| transfers `AU_TR_H_REAL_GAP` | yes, whole gap, raw weight 0.154 | yes, but NET of the stabiliser part: `AU_TR_H_REAL_GAP - AU_TR_H_FISC` | yes, whole gap (the stabiliser part is added back) |
| property income `AU_PROP_H_REAL_GAP` | yes, raw weight 0.132 | yes, share 0.132/1.182 | yes (through INC_AGG) |
| income-tax payable leg `au_dis_tax*AU_TAU_PAYG_GAP` | yes, times the raw weight sum 1.182 | **no** | yes, coefficient `au_dis_tax` on the normalised log |
| dwelling surplus `AU_DWH_REAL - X_AU_DWHREF` | yes, raw weight 0.1329, added on top (no rescaling of the other legs) | **no** | yes, share 0.1011, with the three-leg income scaled by (1 - 0.1011) |
| reference `X_AU_YHDREF` | **no** | **no** | yes (inside the dwelling mix only) |
| consumption outlay `au_c_share_sav*(log(AU_HH_COR) - AU_HH_OCOR_L)` | yes | **no** | **no** |
| functional form | linear in the gaps, weights not normalised | log of a share-weighted sum of exponentials | log form, then a linear mix with the dwelling leg |

Items with no counterpart in the other two:
- **Only in AU_S_H_GAP**: the consumption outlay term. It is measured against the trend part of the target, `AU_HH_OCOR_L`, not against income.
- **Only in AU_YH_INC_AGG**: the subtraction of `AU_TR_H_FISC` from transfers (AU_YH_DIS_REP adds it back; AU_S_H_GAP never removes it).
- **Only in AU_YH_DIS_REP**: the reference `X_AU_YHDREF`, and the (1 - share) rescaling of the three-leg income when the dwelling leg is mixed in.
- **In two of the three, absent from AU_YH_INC_AGG**: the income-tax payable leg and the dwelling surplus leg.
- **Same item, different weight**: the dwelling leg (0.1329 raw in AU_S_H_GAP; 0.1011 in AU_YH_DIS_REP) and every income leg (raw weights summing to 1.182, or 1.3149 with dwellings, in AU_S_H_GAP; shares summing to 1 in the other two).
- **In none of the three**: interest paid (`AU_DSR_GAP`), deposit income (`AU_DEP_INC_GAP`), dwelling investment or any other outlay besides consumption. `AU_DSR_GAP` and `AU_DEP_INC_GAP` are read by one equation only, AU_HH_COR, at coefficients 0 (so no equation reads them at a non-zero weight).

### Reader facts that bear on the accounting [stated, from a scan of every equation in the model block]

- `AU_S_H_GAP` is read only by `AU_FWSTOCK_GAP`; `AU_FWSTOCK_GAP` only by `AU_WEALTH_GAP`; `AU_WEALTH_GAP` only by `AU_HH_TARGET` (at `au_c_w` = 0.1).
- `AU_YH_INC_AGG` is read only by `AU_YH_DIS_REP`; `AU_YH_DIS_REP` is read by `AU_YH_RATIO` and `AU_WEALTH_GAP`.
- `AU_D2Y_GAP` is read by `AU_DSR_GAP` and `AU_WEALTH_GAP`; `AU_TO_GAP` only by `AU_D2Y_GAP`.
- `AU_DY_BAR_GAP`, `AU_BLR_HAT`, `AU_MAPI_HAT`, `AU_MAPU_HAT` are read by no other equation.
- `AU_TGAIN` is read only by `AU_HH_OCOR_L`, under the factor (1 - `au_trx_on`) = 0.
- `AU_PROP_H_REAL_GAP` is read by `AU_S_H_GAP` and `AU_YH_INC_AGG` only (it has no leg in the consumption host); `AU_WT_H_REAL_GAP` and `AU_TR_H_REAL_GAP` also enter `AU_HH_COR` directly.
- `AU_TAU_PAYG_GAP` is read by ten equations: the four `pe_*` (all at minted weight 0), `AU_HH_TARGET` (at `au_c_pvtax` = 0), `AU_B_G`, `AU_WT_H_REAL_GAP` (-0.4), `AU_TR_H_REAL_GAP` (0), `AU_S_H_GAP` and `AU_YH_DIS_REP` (`au_dis_tax`).
- `AU_B_H` (the flow-of-funds household balance, line 3140) reads `AU_DLN_C`, `AU_IH`, `AU_Y_GAP` and `AU_I_H_GAP`; it reads neither `AU_S_H_GAP` nor `AU_YH_DIS_REP`, and neither reads it.
- `AU_HH_DIR` (real compensation of employees) is read only by `AU_WB_L`.

### Not found / not done

- `auspac/aux/zero_loaded_pin.txt`: not found (see the header).
- Standard errors or t-statistics for `au_consumption_tar_const`: not printed in the block report.
- The regression behind `rho_yh_aux` = 0.9636 (t 39) and behind `a_yh_y`, `a_yh_u` (t 0.08, -1.78): not found in any block `.m`; the numbers are typed in `auspac/auspac_income_rho_lookup.m`. Marked there as an estimate; artefact not traced [unverified].
- The computation of the ABS 5232 shares 0.6887 / 0.5129 / 0.2016 and of `au_fw_ve`, `au_fw_vb`: not found in the block; fisc.m:551 points to `apply_FWV.py`, which was not opened.
- The register (`research/open project issues.md`) was not read; ruling and section numbers above are those the code comments, pins and disclosures cite.
- MATLAB was not run; no generator was run; no file under `auspac/`, `archive/`, `data/` or `documentation/` was changed.

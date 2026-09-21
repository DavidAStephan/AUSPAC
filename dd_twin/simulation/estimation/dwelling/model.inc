[name='pe_ih_o']
pe_ih_o = h_pac_ih_component1_constant + h_pac_ih_component1_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component1_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1) + h_pac_ih_component1_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1) + h_pac_ih_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_ih_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_ih_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_ih_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_ih_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_ih_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_ih_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_ih_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_ih_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_ih_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_ih_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_ih_hat']
pe_ih_hat = h_pac_ih_component2_constant + h_pac_ih_component2_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component2_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1) + h_pac_ih_component2_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1) + h_pac_ih_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_ih_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_ih_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_ih_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_ih_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_ih_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_ih_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_ih_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_ih_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_ih_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='AU_DWL_PAC']
diff(log(AU_IH)) = au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+au_ih_pac_L1*diff(log(AU_IH(-1)))+pe_ih_o+pac_ih_component1_pac_growth_neutrality_correction*diff(AU_IH_O(-1))+au_ih_hat_w*pe_ih_hat+au_ih_ygap_sr*diff(AU_Y_GAP)+au_ih_pop*diff(AU_POP_L)+au_ih_dy*diff(log(AU_YER))+au_ih_ceg*AU_DLN_PH(-1)+res_AU_IH;

[name='AU_DWL_TARGET', rename='AU_IH_tmp->AU_IH_O']
AU_IH_O = res_AU_IH_O+au_dwl_tar_const+au_dwl_scale*AU_ELS_L(-1);

[name='AU_IH_TARGET_LIVE', rename='AU_IH_TARGET_tmp->AU_IH_TARGET']
AU_IH_TARGET = AU_IH_O+au_ih_uc*AU_UC_H_GAP(-1)+AU_HD_GAP(-1)*a_ih_hd_w+au_ih_ph*AU_PH_GAP(-1)-au_ih_pnew*(AU_P_IH_L(-1)-AU_P_C_L(-1))/100;

[name='AU_IH_HAT']
AU_IH_HAT = au_ih_hat_rho*AU_IH_HAT(-1)+(bc_w_qn_m*AU_QM_GAP(-1)+AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)+bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)+bc_w_qn_dw*AU_YHAT_DW_GAP(-1))*au_ih_hat_y+AU_I_GAP(-1)*au_ih_hat_i+AU_PI_GAP(-1)*au_ih_hat_pi+res_b_ihhat;

[name='AU_TAU_PROP_GAP']
AU_TAU_PROP_GAP = au_rho_tau_prop*AU_TAU_PROP_GAP(-1)+res_AU_TAU_PROP_GAP;

[name='AU_TAU_STAMP_GAP']
AU_TAU_STAMP_GAP = au_rho_tau_stamp*AU_TAU_STAMP_GAP(-1)+res_AU_TAU_STAMP_GAP;

[name='AU_UC_TREND']
AU_UC_TREND = au_rho_uc_tr*AU_UC_TREND(-1)+(1-au_rho_uc_tr)*(AU_I_GAP(-1)-AU_PI_GAP(-1))/100+res_AU_UC_TREND;

[name='AU_PH_EQ']
AU_PH_EQ = AU_UC_TREND(-1)*(-au_theta_uc)-AU_TAU_STAMP_GAP(-1)*au_theta_stamp;

[name='AU_DLN_PH']
AU_DLN_PH = AU_DLN_PH(-1)*au_rho_ph+au_alpha_ph_y*AU_Y_GAP(-1)+(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r-au_lambda_ph*(AU_PH_GAP(-1)-AU_PH_EQ(-1))+AU_HD_GAP(-1)*au_alpha_ph_hd+res_AU_DLN_PH;

[name='AU_PH_GAP']
AU_PH_GAP = AU_PH_GAP(-1)+AU_DLN_PH;

[name='AU_UC_H_GAP']
AU_UC_H_GAP = AU_TAU_PROP_GAP+(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)/100-AU_PI_GAP/100-AU_DLN_PH(-1)*au_c_eg_h;

[name='AU_DLN_IH_L1']
AU_DLN_IH_L1 = 100*diff(log(AU_IH(-1)));

[name='AU_PI_Q_DW']
AU_PI_Q_DW = au_rho_pdw*AU_PI_Q_DW(-1)+au_phi_w_pdw*AU_PIW_GAP+res_AU_PI_Q_DW;

[name='AU_P_QDW_LEVEL']
AU_P_QDW_LEVEL = AU_PI_Q_DW+AU_P_QDW_LEVEL(-1);


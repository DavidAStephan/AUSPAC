[name='pe_ih_o']
pe_ih_o = h_pac_ih_component1_constant + h_pac_ih_component1_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component1_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1) + h_pac_ih_component1_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1) + h_pac_ih_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_ih_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_ih_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_ih_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_ih_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_ih_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_ih_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_ih_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_ih_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_ih_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_ih_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_ih_hat']
pe_ih_hat = h_pac_ih_component2_constant + h_pac_ih_component2_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component2_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1) + h_pac_ih_component2_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1) + h_pac_ih_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_ih_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_ih_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_ih_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_ih_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_ih_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_ih_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_ih_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_ih_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_ih_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='AU_DWL_PAC']
diff(log(AU_IH)) = au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+au_ih_pac_L1*diff(log(AU_IH(-1)))+pe_ih_o+pac_ih_component1_pac_growth_neutrality_correction*diff(AU_IH_O(-1))+au_ih_hat_w*pe_ih_hat+au_ih_ygap_sr*diff(AU_Y_GAP)+au_ih_pop*diff(AU_POP_L)+au_ih_dy*diff(log(AU_YER))+res_AU_IH;

[name='AU_DWL_TARGET', rename='AU_IH_tmp->AU_IH_O']
AU_IH_O = res_AU_IH_O+au_dwl_tar_const+au_dwl_scale*AU_ELS_L(-1);

[name='AU_IH_TARGET_LIVE', rename='AU_IH_TARGET_tmp->AU_IH_TARGET']
AU_IH_TARGET = AU_IH_O+AU_I_GAP*a_ih_uc_w+AU_HD_GAP*a_ih_hd_w;

[name='AU_IH_HAT']
AU_IH_HAT = au_ih_hat_rho*AU_IH_HAT(-1)+(bc_w_qn_m*AU_QM_GAP(-1)+AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)+bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)+bc_w_qn_dw*AU_YHAT_DW_GAP(-1))*au_ih_hat_y+AU_I_GAP(-1)*au_ih_hat_i+AU_PI_GAP(-1)*au_ih_hat_pi+res_b_ihhat;


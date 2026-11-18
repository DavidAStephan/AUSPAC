[name='pe_l_o']
pe_l_o = h_pac_l_component1_constant + h_pac_l_component1_var_AUX_DIFF_10_lag_1*diff(AU_L_O(-1)) + h_pac_l_component1_var_AU_L_HAT_lag_1*AU_L_HAT(-1) + h_pac_l_component1_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1) + h_pac_l_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_l_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_l_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_l_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_l_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_l_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_l_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_l_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_l_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_l_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_l_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_l_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_l_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_l_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_l_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_l_hat']
pe_l_hat = h_pac_l_component2_constant + h_pac_l_component2_var_AUX_DIFF_10_lag_1*diff(AU_L_O(-1)) + h_pac_l_component2_var_AU_L_HAT_lag_1*AU_L_HAT(-1) + h_pac_l_component2_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1) + h_pac_l_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_l_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_l_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_l_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_l_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_l_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_l_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_l_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_l_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_l_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_l_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_l_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_l_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_l_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_l_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='AU_HRS_PAC']
diff(log(AU_L_MKT)) = au_ecm_pac_l*(AU_L_TARGET(-1)-log(AU_L_MKT(-1)))+diff(log(AU_L_MKT(-1)))*au_l_pac_L1+AU_DLN_L2*au_l_pac_L2+AU_DLN_L2(-1)*au_l_pac_L3+pe_l_o+pac_l_component1_pac_growth_neutrality_correction*diff(AU_L_O(-1))+au_l_hat_w*pe_l_hat+au_l_ygap_sr*AU_YHAT_NM_DEM+au_l_dy*diff(AU_YHAT_NM_DEM)+res_AU_L_MKT;

[name='AU_HRS_TARGET', rename='AU_L_tmp->AU_L_O']
AU_L_O = res_AU_L_O+au_hrs_tar_const+au_hrs_scale*AU_LSTAR_MKT_L(-1);

[name='AU_L_TARGET']
AU_L_TARGET = AU_L_O+AU_L_HAT*au_l_hat_w;

[name='AU_DLN_L1']
AU_DLN_L1 = diff(log(AU_L_MKT(-1)));

[name='AU_DLN_L2']
AU_DLN_L2 = AU_DLN_L1(-1);

[name='AU_DLN_L3']
AU_DLN_L3 = AU_DLN_L2(-1);

[name='AU_L_HAT']
AU_L_HAT = au_l_hat_rho*AU_L_HAT(-1)+au_l_hat_y*au_l_hat_okun*AU_U_GAP(-1)/100+au_l_hat_pop*AU_DPOP_BAR(-1)+res_b_lhat;

[name='AU_DPOP_BAR']
AU_DPOP_BAR = AU_DPOP_BAR(-1)*au_l_dpop_rho+res_b_dpopbar;


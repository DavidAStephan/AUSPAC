[name='pe_n_o']
pe_n_o = h_pac_n_component1_constant + h_pac_n_component1_var_AUX_DIFF_10_lag_1*diff(AU_N_O(-1)) + h_pac_n_component1_var_AU_N_HAT_lag_1*AU_N_HAT(-1) + h_pac_n_component1_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1) + h_pac_n_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_n_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_n_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_n_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_n_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_n_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_n_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_n_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_n_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_n_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_n_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_n_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_n_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_n_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_n_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_n_hat']
pe_n_hat = h_pac_n_component2_constant + h_pac_n_component2_var_AUX_DIFF_10_lag_1*diff(AU_N_O(-1)) + h_pac_n_component2_var_AU_N_HAT_lag_1*AU_N_HAT(-1) + h_pac_n_component2_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1) + h_pac_n_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_n_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_n_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_n_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_n_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_n_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_n_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_n_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_n_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_n_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_n_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_n_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_n_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_n_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_n_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='AU_EMP_PAC']
diff(log(AU_N_MKT)) = au_ecm_pac_n*(AU_N_TARGET(-1)-log(AU_N_MKT(-1)))+diff(log(AU_N_MKT(-1)))*au_n_pac_L1+AU_DLN_N2*au_n_pac_L2+AU_DLN_N2(-1)*au_n_pac_L3+pe_n_o+pac_n_component1_pac_growth_neutrality_correction*diff(AU_N_O(-1))+au_n_hat_w*pe_n_hat+au_n_ygap_sr*AU_YHAT_NM_DEM+au_n_dy*diff(log(AU_Q_NM))+res_AU_N_MKT;

[name='AU_EMP_TARGET', rename='AU_N_tmp->AU_N_O']
AU_N_O = res_AU_N_O+au_emp_tar_const+au_emp_scale*AU_NSTAR_MKT_L(-1);

[name='AU_N_TARGET']
AU_N_TARGET = AU_N_O+AU_N_HAT*au_n_hat_w;

[name='AU_DLN_N1']
AU_DLN_N1 = diff(log(AU_N_MKT(-1)));

[name='AU_DLN_N2']
AU_DLN_N2 = AU_DLN_N1(-1);

[name='AU_DLN_N3']
AU_DLN_N3 = AU_DLN_N2(-1);

[name='AU_N_HAT']
AU_N_HAT = au_n_hat_rho*AU_N_HAT(-1)+AU_YHAT_NM(-1)*au_n_hat_y+au_n_hat_pop*AU_DPOP_BAR(-1)+res_b_nhat;

[name='AU_DPOP_BAR']
AU_DPOP_BAR = AU_DPOP_BAR(-1)*au_n_dpop_rho+res_b_dpopbar;


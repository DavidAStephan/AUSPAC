[name='pe_ibnm_o']
pe_ibnm_o = h_pac_binv_component1_constant + h_pac_binv_component1_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component1_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1) + h_pac_binv_component1_var_AU_IB_NM_HAT_lag_1*AU_IB_NM_HAT(-1) + h_pac_binv_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_binv_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_binv_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_binv_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_binv_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_binv_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_binv_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_binv_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_binv_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_binv_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_binv_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_binv_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_ibhat']
pe_ibhat = h_pac_binv_component2_constant + h_pac_binv_component2_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component2_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1) + h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*AU_IB_NM_HAT(-1) + h_pac_binv_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_binv_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_binv_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_binv_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_binv_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_binv_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_binv_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_binv_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_binv_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_binv_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_binv_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_binv_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='AU_BINV_PAC']
diff(log(AU_IB_NM)) = au_ecm_pac_binv*(AU_IB_NM_TARGET(-1)-log(AU_IB_NM(-1)))+diff(log(AU_IB_NM(-1)))*au_ib_nm_pac_L1+au_ib_nm_pac_L2*AU_DLN_IB1(-1)+pe_ibnm_o+pac_binv_component1_pac_growth_neutrality_correction*diff(AU_IB_NM_O(-1))+au_binv_hat_w*pe_ibhat+AU_DF_G*au_binv_df+au_binv_kacc*AU_Q_GAP(-1)+res_AU_IB_NM;

[name='AU_BINV_TARGET', rename='AU_IB_NM_tmp->AU_IB_NM_O']
AU_IB_NM_O = res_AU_IB_NM_O+au_binv_tar_const+au_binv_scale*AU_ELS_L(-1);

[name='AU_IB_NM_TARGET_LIVE', rename='AU_IB_NM_TARGET_tmp->AU_IB_NM_TARGET']
AU_IB_NM_TARGET = AU_IB_NM_O+AU_IB_NM_HAT*au_binv_hat_w;

[name='AU_DLN_IB1']
AU_DLN_IB1 = diff(log(AU_IB_NM(-1)));

[name='AU_Q_GAP']
AU_Q_GAP = AU_ELS_L-AU_RKB_GAP*au_theta_kq/au_uc_k_ss-log(AU_KB_NM)-au_q_gap_launch;

[name='AU_IB_NM_HAT']
AU_IB_NM_HAT = rho_ib_aux_w*AU_IB_NM_HAT(-1)+(1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)+res_b_ibhat;

[name='AU_DLN_IB_AGG_L1']
AU_DLN_IB_AGG_L1 = 100*diff(log(AU_IB(-1)));

[name='AU_DLN_IB_STAR_BAR']
AU_DLN_IB_STAR_BAR = au_hyst_lam*au_kappa_ib_y*AU_Y_GAP;

[name='AU_IB_STAR_L']
AU_IB_STAR_L = au_g_ib/100+AU_DLN_IB_STAR_BAR+AU_IB_STAR_L(-1);

[name='AU_DF_G']
AU_DF_G = diff(log(AU_HH_COR+AU_IH+AU_G+AU_IG+AU_X))-au_g_ib/100;


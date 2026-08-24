[name='pe_ocor']
pe_ocor = h_pac_consumption_component1_constant + h_pac_consumption_component1_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component1_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component1_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);

[name='pe_i_gap']
pe_i_gap = h_pac_consumption_component2_constant + h_pac_consumption_component2_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component2_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component2_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);

[name='pe_pi_gap']
pe_pi_gap = h_pac_consumption_component3_constant + h_pac_consumption_component3_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component3_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component3_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component3_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);

[name='pe_yh']
pe_yh = h_pac_consumption_component4_constant + h_pac_consumption_component4_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component4_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component4_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component4_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component4_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);

[name='pe_c_ygap']
pe_c_ygap = h_pac_consumption_component5_constant + h_pac_consumption_component5_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component5_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component5_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component5_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component5_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component5_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component5_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);

[name='pe_c_ugap']
pe_c_ugap = h_pac_consumption_component6_constant + h_pac_consumption_component6_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component6_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component6_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component6_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component6_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component6_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component6_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component6_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);

[name='pe_c_tau']
pe_c_tau = h_pac_consumption_component7_constant + h_pac_consumption_component7_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component7_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component7_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component7_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component7_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component7_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component7_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component7_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);

[name='AU_CONSUMPTION_PAC']
diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+AU_Y_GAP*b3_c+alpha_c_wb*diff(AU_WB_L(-1))+pe_ocor+pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))+au_c_tw_i*pe_i_gap+au_c_tw_pi*pe_pi_gap+au_c_tw_yh*pe_yh+au_c_tw_y*pe_c_ygap+au_c_tw_u*pe_c_ugap+au_c_tw_tau*pe_c_tau+res_AU_HH_COR;

[name='AU_HH_OCOR_TARGET', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
AU_HH_OCOR_L = res_AU_HH_OCOR+au_consumption_tar_const+au_hh_ypot*log(AU_HH_YPOT(-1));

[name='AU_HH_YPOT']
AU_HH_YPOT = exp(AU_YSTAR_L)*(1-phi_fo_w_qn_m*AU_QNM_CYC)-w_nm_g*AU_G;

[name='AU_WB_L']
AU_WB_L = log(AU_HH_DIR)-AU_YSTAR_L-au_wb_l_launch;

[name='AU_HH_TARGET_LIVE', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']
AU_HH_TARGET = AU_TAU_PAYG_GAP*au_c_tw_tau+AU_U_GAP*au_c_tw_u+AU_HH_OCOR_L+AU_I_GAP*au_c_tw_i+AU_PI_GAP*au_c_tw_pi+AU_YH_RATIO*au_c_tw_yh+AU_Y_GAP*au_c_tw_y_live;

[name='AU_YH_RATIO']
AU_YH_RATIO = rho_yh_aux*AU_YH_RATIO(-1)+AU_Y_GAP(-1)*a_yh_y*w_qn_c_sum+a_yh_u*AU_U_GAP(-1)/100+res_AU_YH_RATIO;

[name='AU_TAU_PAYG_LIVE', rename='AU_TAU_PAYG_tmp->AU_TAU_PAYG_GAP']
AU_TAU_PAYG_GAP = res_c_taupayg+rho_tau_PAYG*AU_TAU_PAYG_GAP(-1)+AU_Y_GAP(-1)*alpha_tau;


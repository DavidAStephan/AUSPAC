[name='pe_ocor']
pe_ocor = h_pac_consumption_component1_constant + h_pac_consumption_component1_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component1_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_i_gap']
pe_i_gap = h_pac_consumption_component2_constant + h_pac_consumption_component2_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component2_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_pi_gap']
pe_pi_gap = h_pac_consumption_component3_constant + h_pac_consumption_component3_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component3_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component3_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component3_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component3_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component3_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component3_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component3_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_yh']
pe_yh = h_pac_consumption_component4_constant + h_pac_consumption_component4_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component4_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component4_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component4_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component4_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component4_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component4_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component4_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='pe_c_tau']
pe_c_tau = h_pac_consumption_component5_constant + h_pac_consumption_component5_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component5_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component5_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component5_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component5_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component5_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component5_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component5_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component5_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component5_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component5_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component5_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component5_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component5_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component5_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component5_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component5_var_AU_PI_M_lag_1*AU_PI_M(-1);

[name='AU_CONSUMPTION_PAC']
diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+b3_c*AU_Y_GAP+alpha_c_wb*diff(AU_WB_L(-1))+au_c_dsr*AU_DSR_GAP-au_c_dsr*AU_DSR_GAP(-1)+au_c_dep*AU_DEP_INC_GAP-au_c_dep*AU_DEP_INC_GAP(-1)+AU_TR_H_REAL_GAP(-1)*au_c_trwb-au_c_trwb*AU_TR_H_REAL_GAP(-2)+pe_ocor+pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))+au_c_tw_i*pe_i_gap+au_c_tw_pi*pe_pi_gap+au_c_tw_yh*pe_yh+au_c_tw_tau*pe_c_tau+res_AU_HH_COR;

[name='AU_HH_OCOR_TARGET', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
AU_HH_OCOR_L = res_AU_HH_OCOR+au_consumption_tar_const+au_hh_ypot*log(AU_HH_YPOT(-1));

[name='AU_HH_YPOT']
AU_HH_YPOT = exp(AU_YSTAR_L)*(1-phi_fo_w_qn_m*(exp(AU_QNM_CYC-au_ypot_qk*(AU_ELS_L-AU_QM_TREND-au_elsqmt_launch))-1))-w_nm_g*AU_G;

[name='AU_WB_L']
AU_WB_L = log(AU_HH_DIR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L-au_wb_l_launch;

[name='AU_HH_TARGET_LIVE', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']
AU_HH_TARGET = AU_TAU_PAYG_GAP*au_c_tw_tau+AU_PV_YH+AU_HH_OCOR_L+AU_I_GAP*au_c_tw_i_live+AU_PI_GAP*au_c_tw_pi_live+beta_cl*AU_WT_H_REAL_GAP(-1)-beta_cl*AU_YH_INC_AGG(-1)+beta_ct*AU_TR_H_REAL_GAP(-1)-beta_ct*AU_TR_H_FISC(-1)-AU_YH_INC_AGG(-1)*beta_ct+beta_cp*AU_PROP_H_REAL_GAP(-1)-AU_YH_INC_AGG(-1)*beta_cp+au_c_w*AU_WEALTH_GAP(-1)-AU_YH_INC_AGG(-1)*au_c_w;

[name='AU_YH_RATIO_LIVE', rename='AU_YH_RATIO_tmp->AU_YH_RATIO']
AU_YH_RATIO = res_AU_YH_RATIO+a_yh_u*AU_U_GAP(-1)/100+rho_yh_aux*AU_YH_RATIO(-1)+a_yh_y*AU_Y_GAP(-1);

[name='AU_TAU_PAYG_LIVE', rename='AU_TAU_PAYG_tmp->AU_TAU_PAYG_GAP']
AU_TAU_PAYG_GAP = res_c_taupayg+rho_tau_PAYG*AU_TAU_PAYG_GAP(-1)+AU_Y_GAP(-1)*alpha_tau;

[name='AU_DLN_C']
AU_DLN_C = diff(log(AU_HH_COR))+au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1));

[name='AU_PV_YH']
AU_PV_YH = AU_YH_RATIO(-1)*0.153374953520+AU_BS_YHAT_NM(-1)*0.047939909352-0.033395127595*AU_BS_U_GAP(-1)/100+AU_BS_YHAT_DW_GAP(-1)*0.022209168407+AU_BS_QM_GAP(-1)*0.007222000817+AU_BS_YHAT_US(-1)/100*0.006295684247+AU_BS_YHAT_NMK_GAP(-1)*0.005754057174+AU_BS_G_GAP(-1)*0.004584151597-AU_BS_I_GAP(-1)*0.001728858060+AU_BS_PI_GAP(-1)*0.000202790341-0.000246045400*AU_BS_S_GAP_LAG(-1)/100+0.000046643678*AU_BS_S_GAP(-1)/100+100*AU_DPCOM(-1)*0.000001455582;

[name='AU_BS_YHAT_NM']
AU_BS_YHAT_NM = 0.6769*AU_BS_YHAT_NM(-1)-0.0042*(AU_BS_I_GAP(-1)-AU_BS_PI_GAP(-1))+0.0033*AU_BS_YHAT_US(-1)/100+0.0284*AU_BS_G_GAP(-1)+res_bs_yhat_nm;

[name='AU_BS_G_GAP']
AU_BS_G_GAP = AU_BS_G_GAP(-1)*0.7399+res_bs_g_gap;

[name='AU_BS_S_GAP']
AU_BS_S_GAP = 0.775*AU_BS_S_GAP(-1)+res_bs_s_gap;

[name='AU_BS_S_GAP_LAG']
AU_BS_S_GAP_LAG = AU_BS_S_GAP(-1)+res_bs_s_gap_lag;

[name='AU_BS_QM_GAP']
AU_BS_QM_GAP = 0.6301*AU_BS_QM_GAP(-1)+AU_BS_YHAT_US(-1)/100*0.0467+res_bs_qm_gap;

[name='AU_BS_YHAT_NMK_GAP']
AU_BS_YHAT_NMK_GAP = 0.2134*AU_BS_YHAT_NMK_GAP(-1)+AU_BS_YHAT_US(-1)/100*0.08+AU_BS_YHAT_NM(-1)*0.12+res_bs_yhat_nmk_gap;

[name='AU_BS_YHAT_DW_GAP']
AU_BS_YHAT_DW_GAP = 0.945*AU_BS_YHAT_DW_GAP(-1)+res_bs_yhat_dw_gap;

[name='AU_BS_I_GAP']
AU_BS_I_GAP = AU_BS_I_GAP(-1)*0.93+AU_BS_PI_GAP(-1)*0.0294-0.048*AU_BS_U_GAP+res_bs_i_gap;

[name='AU_BS_I_GAP_LAG']
AU_BS_I_GAP_LAG = AU_BS_I_GAP(-1)+res_bs_i_gap_lag;

[name='AU_BS_PI_GAP']
AU_BS_PI_GAP = AU_BS_PI_GAP(-1)*0.2578+5.1182*(AU_BS_QM_GAP(-1)*0.118+AU_BS_YHAT_NM(-1)*0.6042999999999999+AU_BS_YHAT_NMK_GAP(-1)*0.1849+AU_BS_YHAT_DW_GAP(-1)*0.0928)+(AU_PI_M(-1)-AU_PIBAR(-1))*0.0193+100*AU_DPCOM(-1)*0.0048+res_bs_pi_gap;

[name='AU_BS_U_GAP']
AU_BS_U_GAP = 0.8261*AU_BS_U_GAP(-1)+(-11.43)*(AU_BS_QM_GAP*0.006637+AU_BS_YHAT_NM*0.885216+AU_BS_YHAT_NMK_GAP*0.108147)+res_bs_u_gap;

[name='AU_BS_YHAT_US']
AU_BS_YHAT_US = AU_BS_YHAT_US(-1)*0.8954+res_bs_yhat_us;


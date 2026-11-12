[name='pac_expectation_pac_mining']
pac_expectation_pac_mining = h_pac_mining_constant + h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+au_theta_feer*AU_FEER_L(-1))) + h_pac_mining_var_AU_PCOM_GAP_lag_1*AU_PCOM_GAP(-1) + h_pac_mining_var_AU_PCOM_BAR_lag_1*AU_PCOM_BAR(-1) + h_pac_mining_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_mining_var_AU_S_GAP_lag_1*AU_S_GAP(-1);

[name='AU_MINING_PAC']
diff(log(AU_IB_M)) = au_ecm_pac_mining*(AU_IB_M_O(-1)-log(AU_IB_M(-1)))+au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))+pac_expectation_pac_mining+pac_mining_pac_growth_neutrality_correction*diff(AU_IB_M_O(-1))+au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L)+au_ib_m_kgap*AU_KM_TGAP(-1)+res_AU_IB_M;

[name='AU_MINING_TARGET', rename='AU_IB_M_tmp->AU_IB_M_O']
AU_IB_M_O = res_AU_IB_M_O+au_mining_tar_const+au_ibm_cf_load*AU_CF_IBM_GAP+au_ibm_leff*AU_ELS_L;

[name='AU_CF_IBM_GAP']
AU_CF_IBM_GAP = AU_PCOM_AUD_L*(1-au_s_rent_m);

[name='AU_KM_L']
AU_KM_L = au_g_km/100+AU_DLN_KM+AU_KM_L(-1);

[name='AU_KM_TGAP']
AU_KM_TGAP = AU_IB_M_O-AU_KM_L-au_km_tgap_c;

[name='AU_YHAT_US']
AU_YHAT_US = au_lambda_q_us*AU_YHAT_US(-1)+res_AU_YHAT_US;

[name='AU_PCOM_L']
AU_PCOM_L = AU_DPCOM+AU_PCOM_L(-1)-au_lambda_pcom*(AU_PCOM_L(-1)-AU_PCOM_BAR(-1))+res_AU_PCOM_STEP;

[name='AU_PCOM_BAR']
AU_PCOM_BAR = AU_PCOM_BAR(-1)+res_AU_PCOM_BAR;

[name='AU_DPCOM']
AU_DPCOM = AU_DPCOM(-1)*au_rho_pcom+AU_YHAT_US*au_b_us_pcom/100+AU_CN_GAP(-1)*au_b_cn_pcom/100+res_AU_PCOM;

[name='AU_CN_GAP']
AU_CN_GAP = au_rho_cn*AU_CN_GAP(-1)+res_AU_CN;

[name='AU_PCOM_GAP_LIVE', rename='AU_PCOM_GAP_tmp->AU_PCOM_GAP']
AU_PCOM_GAP = AU_PCOM_L-AU_PCOM_BAR;

[name='AU_DLN_KM']
AU_DLN_KM = (1-au_delta_k_m-au_g_km/100)*AU_DLN_KM(-1)+(au_delta_k_m+au_g_km/100)*(diff(log(AU_IB_M))-au_g_km/100)+res_AU_DLN_KM;

[name='AU_DLN_KM_L1']
AU_DLN_KM_L1 = AU_DLN_KM(-1);

[name='AU_DLN_KM_L2']
AU_DLN_KM_L2 = AU_DLN_KM_L1(-1);

[name='AU_DLN_KM_L3']
AU_DLN_KM_L3 = AU_DLN_KM_L2(-1);

[name='AU_DLN_KM_L4']
AU_DLN_KM_L4 = AU_DLN_KM_L3(-1);

[name='AU_DLN_KM_L5']
AU_DLN_KM_L5 = AU_DLN_KM_L4(-1);

[name='AU_DLN_KM_L6']
AU_DLN_KM_L6 = AU_DLN_KM_L5(-1);

[name='AU_DLN_KM_L7']
AU_DLN_KM_L7 = AU_DLN_KM_L6(-1);

[name='AU_DLN_KM_L8']
AU_DLN_KM_L8 = AU_DLN_KM_L7(-1);

[name='AU_DLN_KM_L9']
AU_DLN_KM_L9 = AU_DLN_KM_L8(-1);

[name='AU_DLN_KM_L10']
AU_DLN_KM_L10 = AU_DLN_KM_L9(-1);

[name='AU_DLN_KM_L11']
AU_DLN_KM_L11 = AU_DLN_KM_L10(-1);

[name='AU_DLN_KM_L12']
AU_DLN_KM_L12 = AU_DLN_KM_L11(-1);

[name='AU_DLN_KM_L13']
AU_DLN_KM_L13 = AU_DLN_KM_L12(-1);

[name='AU_DLN_KM_L14']
AU_DLN_KM_L14 = AU_DLN_KM_L13(-1);

[name='AU_DLN_KM_L15']
AU_DLN_KM_L15 = AU_DLN_KM_L14(-1);

[name='AU_QNM_CYC']
AU_QNM_CYC = AU_QNM_CYC(-1)+au_kappa_qk_m*(AU_DLN_KM_L3(-1)*au_w_ttb4+AU_DLN_KM_L4(-1)*au_w_ttb5+AU_DLN_KM_L5(-1)*au_w_ttb6+AU_DLN_KM_L6(-1)*au_w_ttb7+AU_DLN_KM_L7(-1)*au_w_ttb8+AU_DLN_KM_L8(-1)*au_w_ttb9+AU_DLN_KM_L9(-1)*au_w_ttb10+AU_DLN_KM_L10(-1)*au_w_ttb11+AU_DLN_KM_L11(-1)*au_w_ttb12+AU_DLN_KM_L12(-1)*au_w_ttb13+AU_DLN_KM_L13(-1)*au_w_ttb14+AU_DLN_KM_L14(-1)*au_w_ttb15+au_w_ttb16*AU_DLN_KM_L15(-1));

[name='AU_P_OIL_USD_L']
AU_P_OIL_USD_L = AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))+res_AU_P_OIL_USD_L;

[name='AU_P_FUEL_USD_L']
AU_P_FUEL_USD_L = AU_P_FUEL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))*au_beta_fp+res_AU_P_FUEL_USD_L;

[name='AU_PCM_F_L']
AU_PCM_F_L = AU_PCM_F_L(-1)+au_beta_pcmf_us*(AU_PIBAR_US(-1)-au_piss_us)+100*au_beta_pcmf_com*(AU_PCOM_L(-1)-AU_PCOM_L(-2))+res_AU_PCM_F_L;


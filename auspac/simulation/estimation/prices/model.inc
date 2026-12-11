[name='pe_pq_o']
pe_pq_o = h_pac_pq_component1_constant + h_pac_pq_component1_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component1_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component1_var_AU_PQ_HAT_lag_1*AU_PQ_HAT(-1) + h_pac_pq_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_pq_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_pq_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_pq_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_pq_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_pq_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_pq_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_pq_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_pq_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_pq_component1_var_AU_PI_M_lag_1*AU_PI_M(-1) + h_pac_pq_component1_var_AU_TAU_GST_GAP_lag_1*AU_TAU_GST_GAP(-1);

[name='pe_pq_hat']
pe_pq_hat = h_pac_pq_component2_constant + h_pac_pq_component2_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component2_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component2_var_AU_PQ_HAT_lag_1*AU_PQ_HAT(-1) + h_pac_pq_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_pq_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_pq_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_pq_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_pq_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_pq_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_pq_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_pq_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_pq_component2_var_AU_PI_M_lag_1*AU_PI_M(-1) + h_pac_pq_component2_var_AU_TAU_GST_GAP_lag_1*AU_TAU_GST_GAP(-1);

[name='AU_PRICE_PAC']
diff(log(AU_PQ_NM)) = au_ecm_pac_pq*(AU_PQ_TARGET(-1)-log(AU_PQ_NM(-1)))+au_pq_pac_L1*diff(log(AU_PQ_NM(-1)))+pe_pq_o+pac_pq_component1_pac_growth_neutrality_correction*diff(AU_PQ_O(-1))+au_pq_hat_tw*pe_pq_hat+AU_PIW_GAP*au_pq_ulc_sr/100+AU_PITAR_DEV*au_pq_pitar/100+au_pq_rer*AU_RER_PQ_EQ(-1)+au_pq_mgn_m*AU_PQ_MGN_M(-1)+au_pq_mgn_c*AU_PQ_MGN_C(-1)+au_pq_ygap_sr*AU_YHAT_NM_DEM+au_pq_uck_sr*diff(AU_RKB_GAP)+res_AU_PQ_NM;

[name='AU_PRICE_TARGET', rename='AU_PQ_tmp->AU_PQ_O']
AU_PQ_O = res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB;

[name='AU_PQ_TARGET']
AU_PQ_TARGET = AU_PQ_O+AU_PQ_HAT*au_pq_hat_tw;

[name='AU_PIW_LIVE', rename='AU_PIW_tmp->AU_PIW_GAP']
AU_PIW_GAP = res_AU_PIW_GAP+100*(diff(log(AU_W))-diff(AU_PROD_LAB))-(au_piss_au+AU_PITAR_DEV);

[name='AU_PQ_HAT']
AU_PQ_HAT = au_pq_hat_rho*AU_PQ_HAT(-1)+AU_YHAT_NM(-1)*au_pq_hat_y+AU_I_GAP(-1)*au_pq_hat_i+AU_PI_GAP(-1)*au_pq_hat_pi+AU_U_GAP(-1)/100*au_pq_hat_u+AU_PIW_GAP(-1)*au_pq_hat_w+AU_TAU_GST_GAP(-1)*au_pq_hat_gst+res_b_pqhat;

[name='AU_PIQ_PHIL_REP']
AU_PIQ_PHIL_REP = au_lambda_yed*AU_PIQ_PHIL_REP(-1)+AU_PIBAR*(1-au_lambda_yed)+AU_Y_GAP(-1)*au_theta_yed+AU_PIW_GAP(-1)*au_gamma_yed_w;

[name='AU_TAU_GST_LIVE', rename='AU_TAU_GST_tmp->AU_TAU_GST_GAP']
AU_TAU_GST_GAP = res_pq_taugst+au_tau_gst_rho*AU_TAU_GST_GAP(-1)+au_tau_gst_y*AU_Y_GAP(-1);

[name='AU_PI_IB']
AU_PI_IB = au_rho_pib*AU_PI_IB(-1)+AU_PI_M*au_beta_pib_m+diff(log(AU_PQ_NM))*100*au_alpha_pib+(au_piss_au+AU_PITAR_DEV)*(1-au_rho_pib-au_alpha_pib-au_beta_pib_m)+au_b_ecm_pib*(AU_P_IB_STAR_L(-1)-au_pib_wq*AU_P_STAR_L(-1)-AU_P_IB_L(-1))+res_AU_PI_IB;

[name='AU_P_IB_L']
AU_P_IB_L = AU_PITAR_DEV+au_piss_au+AU_P_IB_L(-1)+AU_PI_IB-AU_PIBAR;

[name='AU_PI_IH']
AU_PI_IH = au_rho_pih*AU_PI_IH(-1)+diff(log(AU_PQ_NM))*100*au_alpha_pih+AU_PI_M*au_beta_pih_m+(au_piss_au+AU_PITAR_DEV)*(1-au_rho_pih-au_alpha_pih-au_beta_pih_m)+au_b_ecm_pih*(AU_P_IH_STAR_L(-1)-AU_P_STAR_L(-1)*au_pih_wq-AU_P_IH_L(-1))+res_AU_PI_IH;

[name='AU_P_IH_L']
AU_P_IH_L = AU_PITAR_DEV+au_piss_au+AU_P_IH_L(-1)+AU_PI_IH-AU_PIBAR;

[name='AU_P_IH_STAR_L']
AU_P_IH_STAR_L = au_pih_wq*AU_P_QNM_L+(1-au_pih_wq)*AU_P_M_L+au_pih_wmn*(AU_P_QM_L+AU_PTREND_L-AU_P_QNM_L-au_rp_qm0)+au_pih_wnk*(AU_P_QG_L+AU_P_STAR_L-AU_P_QNM_L-au_rp_qg0);

[name='AU_P_C_L']
AU_P_C_L = AU_PITAR_DEV+au_piss_au+AU_P_C_L(-1)+AU_PI_C-AU_PIBAR;

[name='AU_PI_XRES']
AU_PI_XRES = au_pxr_rho*AU_PI_XRES(-1)+au_pxr_b0*(AU_P_BULK_XD_L-AU_P_BULK_XD_L(-1))+au_pxr_b1*(AU_P_BULK_XD_L(-1)-AU_P_BULK_XD_L(-2))+(au_piss_au+AU_PITAR_DEV)*(1-au_pxr_rho-au_pxr_b0-au_pxr_b1)+au_pxr_ecm*(AU_P_XRES_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XRES_L(-1))+res_AU_PI_XRES;

[name='AU_P_XRES_L']
AU_P_XRES_L = AU_PITAR_DEV+au_piss_au+AU_P_XRES_L(-1)+AU_PI_XRES-AU_PIBAR;

[name='AU_P_XRES_STAR_L']
AU_P_XRES_STAR_L = AU_P_QNM_L+au_pxr_wb*(AU_P_BULK_XD_L-AU_P_QNM_L);

[name='AU_PI_XAG']
AU_PI_XAG = au_pxa_rho*AU_PI_XAG(-1)+au_pxa_f0*(AU_P_FARM_XD_L-AU_P_FARM_XD_L(-1))+au_pxa_c0*(AU_P_PCM_XD_L-AU_P_PCM_XD_L(-1))+au_pxa_c1*(AU_P_PCM_XD_L(-1)-AU_P_PCM_XD_L(-2))+(au_piss_au+AU_PITAR_DEV)*(1-au_pxa_rho-au_pxa_f0-au_pxa_c0-au_pxa_c1)+au_pxa_ecm*(AU_P_XAG_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XAG_L(-1))+res_AU_PI_XAG;

[name='AU_P_XAG_L']
AU_P_XAG_L = AU_PITAR_DEV+au_piss_au+AU_P_XAG_L(-1)+AU_PI_XAG-AU_PIBAR;

[name='AU_P_XAG_STAR_L']
AU_P_XAG_STAR_L = AU_P_QNM_L+au_pxa_wf*(AU_P_FARM_XD_L-AU_P_QNM_L)+au_pxa_wc*(AU_P_PCM_XD_L-AU_P_QNM_L);

[name='AU_PI_XNR']
AU_PI_XNR = au_pxn_rho*AU_PI_XNR(-1)+(AU_P_PCM_XD_L-AU_P_PCM_XD_L(-1))*au_pxn_c0+au_pxn_m0*(AU_P_COM_XD_L-AU_P_COM_XD_L(-1))+(AU_P_FARM_XD_L-AU_P_FARM_XD_L(-1))*au_pxn_f0+(au_piss_au+AU_PITAR_DEV)*(1-au_pxn_rho-au_pxn_c0-au_pxn_m0-au_pxn_f0)+au_pxn_ecm*(AU_P_XNR_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XNR_L(-1))+res_AU_PI_XNR;

[name='AU_P_XNR_L']
AU_P_XNR_L = AU_PITAR_DEV+au_piss_au+AU_P_XNR_L(-1)+AU_PI_XNR-AU_PIBAR;

[name='AU_P_XNR_STAR_L']
AU_P_XNR_STAR_L = AU_P_QNM_L+(AU_P_PCM_XD_L-AU_P_QNM_L)*au_pxn_wc+au_pxn_wm*(AU_P_COM_XD_L-AU_P_QNM_L)+(AU_P_FARM_XD_L-AU_P_QNM_L)*au_pxn_wf;

[name='AU_P_BULK_XD_L']
AU_P_BULK_XD_L = AU_S_GAP+AU_P_QNM_L+au_xd_lvl+100*(AU_PCOM_L+AU_PBULK_W+AU_XUSD_W)+AU_S_BAR;

[name='AU_P_COM_XD_L']
AU_P_COM_XD_L = AU_S_BAR+AU_S_GAP+AU_P_QNM_L+au_xd_lvl+100*(AU_PCOM_L+AU_XUSD_W);

[name='AU_P_FARM_XD_L']
AU_P_FARM_XD_L = AU_S_BAR+AU_S_GAP+AU_P_QNM_L+au_xd_lvl+AU_P_FARM_USD_L+100*AU_XUSD_W;

[name='AU_P_PCM_XD_L']
AU_P_PCM_XD_L = AU_P_QNM_L+AU_PCM_AUD_L-AU_PQ_NM_CYC;

[name='AU_P_M_L']
AU_P_M_L = AU_PITAR_DEV+au_piss_au+AU_P_M_L(-1)+AU_PI_M-AU_PIBAR;

[name='AU_P_STAR_L']
AU_P_STAR_L = AU_P_STAR_L(-1)+AU_PIBAR-au_piss_au-AU_PITAR_DEV;

[name='AU_MN_L']
AU_MN_L = log(AU_M)+AU_P_M_L/100;

[name='AU_IBN_L']
AU_IBN_L = log(AU_IB)+AU_P_IB_L/100;

[name='AU_XN_L']
AU_XN_L = log(AU_X)+AU_P_X_L/100;

[name='AU_CN_L']
AU_CN_L = log(AU_HH_COR)+AU_P_C_L/100;

[name='AU_IHN_L']
AU_IHN_L = log(AU_IH)+AU_P_IH_L/100;

[name='AU_PI_AU_TRAD']
AU_PI_AU_TRAD = AU_PI_M*au_delta_trad_pm+AU_PIBAR*(1-au_delta_trad_pm)+au_delta_trad_pcom*(AU_E_L+100*AU_DPCOM-AU_E_L(-1))+AU_S_GAP*au_delta_trad_s;

[name='AU_PI_AU_NONTRAD']
AU_PI_AU_NONTRAD = (AU_PI_AU-AU_PI_AU_TRAD*au_cpi_trad_w)/(1-au_cpi_trad_w);

[name='AU_PI_W_NMK']
AU_PI_W_NMK = au_rho_wnmk*AU_PI_W_NMK(-1)+diff(log(AU_W))*100*(1-au_rho_wnmk)+res_AU_PI_W_NMK;

[name='AU_PI_G']
AU_PI_G = au_rho_pg*AU_PI_G(-1)+au_alpha_pg*(AU_PI_W_NMK-au_prod_pub-diff(AU_PROD_LAB)*100*au_pg_eff_on)+diff(log(AU_PQ_NM))*100*(1-au_rho_pg-au_alpha_pg)+res_AU_PI_G;

[name='AU_P_QG_L']
AU_P_QG_L = AU_PITAR_DEV+au_piss_au+AU_P_QG_L(-1)+AU_PI_G-AU_PIBAR;

[name='AU_GN_L']
AU_GN_L = log(AU_G)+AU_P_QG_L/100;

[name='AU_PI_W_M']
AU_PI_W_M = au_rho_wm*AU_PI_W_M(-1)+diff(log(AU_W))*100*(1-au_rho_wm)+au_theta_wm*100*(diff(log(AU_IB_M))-AU_DLN_KM)+res_AU_PI_W_M;

[name='AU_CPI']
diff(log(AU_PQ)) = AU_PI_AU/100+res_AU_PQ_C;

[name='AU_PQ_NM_CYC']
AU_PQ_NM_CYC = AU_PQ_NM_CYC(-1)+100*diff(log(AU_PQ_NM))-au_piss_au-AU_PITAR_DEV;

[name='AU_P_QNM_L']
AU_P_QNM_L = 100*diff(log(AU_PQ_NM))+AU_P_QNM_L(-1);

[name='AU_P_IB_STAR_L']
AU_P_IB_STAR_L = au_pib_wq*AU_P_QNM_L+AU_P_M_L*(1-au_pib_wq)+(AU_P_QM_L+AU_PTREND_L-AU_P_QNM_L-au_rp_qm0)*au_pib_wmn+(AU_P_QG_L+AU_P_STAR_L-AU_P_QNM_L-au_rp_qg0)*au_pib_wnk;

[name='AU_E_L']
AU_E_L = AU_E_L(-1)+res_AU_E_L+AU_S_GAP-AU_S_GAP(-1)+AU_S_BAR-AU_S_BAR(-1)+AU_PQ_NM_CYC-AU_PQ_NM_CYC(-1)-(AU_PCM_F_L-AU_PCM_F_L(-1));

[name='AU_PCM_AUD_L']
AU_PCM_AUD_L = AU_E_L+AU_PCM_F_L;

[name='AU_P_FUEL_AUD_L']
AU_P_FUEL_AUD_L = AU_PQ_NM_CYC+100*AU_XUSD_W+AU_S_BAR+AU_S_GAP+AU_P_FUEL_USD_L+au_m9b_lvl;

[name='AU_P_M_NE_STAR_L']
AU_P_M_NE_STAR_L = AU_P_QNM_L+(AU_PCM_AUD_L-AU_PQ_NM_CYC)*(1-au_pmne_w);

[name='AU_PI_M_NE']
AU_PI_M_NE = au_pmne_rho*AU_PI_M_NE(-1)+100*diff(log(AU_PQ_NM))*au_pmne_alpha+(au_piss_au+AU_PITAR_DEV)*(1-au_pmne_rho-au_pmne_alpha)+au_pmne_sr*(AU_PCM_AUD_L-AU_PCM_AUD_L(-1))+au_pmne_ecm*(AU_P_M_NE_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_M_NE_L(-1))+res_AU_PI_M_NE;

[name='AU_P_M_NE_L']
AU_P_M_NE_L = AU_PITAR_DEV+au_piss_au+AU_P_M_NE_L(-1)+AU_PI_M_NE-AU_PIBAR;

[name='AU_P_M_E_STAR_L']
AU_P_M_E_STAR_L = AU_P_QNM_L+au_pme_w*(AU_P_FUEL_AUD_L-AU_PQ_NM_CYC);

[name='AU_PI_M_E']
AU_PI_M_E = AU_PITAR_DEV+au_piss_au+AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1)+res_AU_PI_M_E;

[name='AU_P_M_E_L']
AU_P_M_E_L = AU_PITAR_DEV+au_piss_au+AU_P_M_E_L(-1)+AU_PI_M_E-AU_PIBAR;

[name='AU_PI_Q_M']
AU_PI_Q_M = au_pqm_rho*AU_PI_Q_M(-1)+au_pqm_alpha0*(AU_PQ_NM_CYC+AU_S_GAP+AU_S_BAR+100*(AU_PCOM_L-AU_PCOM_L(-1))-(AU_S_GAP(-1)+AU_S_BAR(-1))+100*(AU_XUSD_W-AU_XUSD_W(-1))-AU_PQ_NM_CYC(-1))+au_pqm_alpha1*(AU_PQ_NM_CYC(-1)+AU_S_GAP(-1)+AU_S_BAR(-1)+100*(AU_PCOM_L(-1)-AU_PCOM_L(-2))-(AU_S_GAP(-2)+AU_S_BAR(-2))+100*(AU_XUSD_W(-1)-AU_XUSD_W(-2))-AU_PQ_NM_CYC(-2))-(AU_PQ_NM_CYC-AU_PQ_NM_CYC(-1))*(au_pqm_rho+au_pqm_alpha0+au_pqm_alpha1-1)+res_AU_PI_Q_M;

[name='AU_P_QM_L']
AU_P_QM_L = AU_PI_Q_M+AU_P_QM_L(-1);

[name='AU_P_OIL_AUD_L']
AU_P_OIL_AUD_L = au_m9b_lvl+AU_PQ_NM_CYC+100*AU_XUSD_W+AU_S_BAR+AU_S_GAP+AU_P_OIL_USD_L;

[name='AU_P_EN_STAR_L']
AU_P_EN_STAR_L = AU_P_QNM_L*(1-au_en_omega)+AU_P_M_E_L*au_en_omega;

[name='AU_PI_AU_EN']
AU_PI_AU_EN = AU_PIBAR+au_en_rho*(AU_PI_AU_EN(-1)-AU_PIBAR)+(1-au_en_rho)*(AU_P_EN_STAR_L-AU_P_EN_STAR_L(-1)+au_en_omega*(AU_P_STAR_L-AU_P_STAR_L(-1))-AU_PIBAR)+au_en_ecm*(AU_P_EN_STAR_L(-1)-AU_P_STAR_L(-1)*(1-au_en_omega)-AU_P_EN_L(-1))+res_AU_PI_AU_EN;

[name='AU_P_EN_L']
AU_P_EN_L = AU_PITAR_DEV+au_piss_au+AU_P_EN_L(-1)+AU_PI_AU_EN-AU_PIBAR;

[name='AU_P_FOOD_STAR_L']
AU_P_FOOD_STAR_L = AU_P_QNM_L+au_food_omega*(AU_P_OIL_AUD_L-AU_PQ_NM_CYC);

[name='AU_PI_AU_FOOD']
AU_PI_AU_FOOD = AU_PIBAR+au_food_rho*(AU_PI_AU_FOOD(-1)-AU_PIBAR)+(1-au_food_rho)*(AU_P_FOOD_STAR_L-AU_P_FOOD_STAR_L(-1)-AU_PIBAR)+au_food_ecm*(AU_P_FOOD_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_FOOD_L(-1))+res_AU_PI_AU_FOOD;

[name='AU_P_FOOD_L']
AU_P_FOOD_L = AU_PITAR_DEV+au_piss_au+AU_P_FOOD_L(-1)+AU_PI_AU_FOOD-AU_PIBAR;

[name='AU_PI_C']
AU_PI_C = au_pc_rho*AU_PI_C(-1)+diff(log(AU_PQ_NM))*100*au_pc_alpha+AU_PI_M*au_pc_sm+(au_piss_au+AU_PITAR_DEV)*(1-au_pc_rho-au_pc_alpha-au_pc_sm)+100*au_gstpt_sr*(diff(AU_TAU_GST_GAP)-au_pc_rho*diff(AU_TAU_GST_GAP(-1)))+au_b_ecm_pc*(AU_P_QNM_L(-1)*(1-au_pc_wn-au_pc_wdw-au_pc_wl)+au_pc_wn*(AU_P_STAR_L(-1)+AU_P_QG_L(-1))+au_pc_wmn*(AU_P_QM_L(-1)+AU_PTREND_L(-1)-AU_P_QNM_L(-1)-au_rp_qm0)+au_pc_wdw*(AU_PTREND_L(-1)+AU_P_QDW_LEVEL(-1))+au_pc_wl*(AU_P_STAR_L(-1)+AU_P_M_L(-1))-AU_P_C_L(-1)-AU_P_STAR_L(-1)-au_pc_lvl0+AU_TAU_GST_GAP(-1)*100*au_gstpt_lr)+(AU_PI_AU_EN-AU_PIBAR)*au_pc_en+(AU_PI_AU_FOOD-AU_PIBAR)*au_pc_food+res_AU_PI_C;

[name='AU_PI_AU_CORE']
AU_PI_AU_CORE = AU_PI_C-(AU_PI_AU_EN-AU_PIBAR)*au_pc_en-(AU_PI_AU_FOOD-AU_PIBAR)*au_pc_food+res_AU_PI_AU_CORE;

[name='AU_PI_AU']
AU_PI_AU = AU_PI_AU_FOOD*au_cpi_w_food+AU_PI_AU_EN*au_cpi_w_en+au_cpi_w_rent*AU_PI_AU_RENT+AU_PI_AU_CORE*(1-au_cpi_w_food-au_cpi_w_en-au_cpi_w_rent);

[name='AU_PI_AU_RENT']
AU_PI_AU_RENT = au_piss_au+AU_PITAR_DEV+AU_PI_Q_DW+res_AU_PI_AU_RENT;

[name='AU_RER_PQ_GAP']
AU_RER_PQ_GAP = (AU_PCM_AUD_L-AU_PQ_NM_CYC)/100;

[name='AU_RER_PQ_EQ']
AU_RER_PQ_EQ = AU_RER_PQ_GAP-(AU_S_BAR-AU_S_BAR_REF)/100;

[name='AU_PQ_MGN_M']
AU_PQ_MGN_M = AU_RER_PQ_GAP-AU_RER_PQ_GAP(-1);

[name='AU_PQ_MGN_C']
AU_PQ_MGN_C = AU_PCOM_L-AU_PCOM_L(-1)+(AU_S_GAP+AU_S_BAR-AU_S_GAP(-1)-AU_S_BAR(-1))/100-(AU_PQ_NM_CYC-AU_PQ_NM_CYC(-1))/100;


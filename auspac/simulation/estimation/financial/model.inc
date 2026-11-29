[name='AU_I10Y_GAP']
AU_I10Y_GAP = AU_PV_I+AU_TP_GAP+res_AU_I10Y;

[name='AU_S_GAP']
AU_S_GAP = au_s_rho*AU_S_GAP(-1)+AU_S_GAP(-1)*au_s_mom-au_s_mom*AU_S_GAP_LAG(-1)+au_s_mom*AU_S_BAR(-1)-au_s_mom*AU_S_BAR(-2)-au_s_uip*100*AU_PV_I_UIP-au_s_tot*(AU_PCOM_L-AU_PCOM_BAR)+au_s_pi*AU_PI_GAP-au_s_pi*AU_PI_US_GAP-au_s_nfa*100*AU_NFA_GDP(-1)+au_s_nfa*100*AU_NFA_BAR(-1)+res_AU_S_GAP;

[name='AU_S_GAP_LAG']
AU_S_GAP_LAG = AU_S_GAP(-1);

[name='AU_RKB_GAP']
AU_RKB_GAP = AU_I10Y_GAP*au_rkb_i10y+au_rkb_ar_L1*AU_RKB_GAP(-1)-au_rkb_fisher*(AU_PIBAR-au_pi_ss-AU_PITAR_EFF)+au_rkb_rpk*AU_RP_K/100-au_rkb_cgk*AU_CG_K+au_rkb_cit*AU_TAU_CIT_GAP+res_AU_RKB_GAP;

[name='AU_PIBAR_US']
AU_PIBAR_US = au_lam_pibarus*AU_PIBAR_US(-1)+(1-au_lam_pibarus)*au_piss_us+res_AU_PIBAR_US;

[name='AU_IBAR']
AU_IBAR = AU_IBAR(-1)*au_lam_ibar_dom+au_iss_dom*(1-au_lam_ibar_dom)+res_AU_IBAR;

[name='AU_IBAR_US']
AU_IBAR_US = au_lam_ibarus*AU_IBAR_US(-1)+(1-au_lam_ibarus)*au_iss_us+res_AU_IBAR_US;

[name='AU_USTP_GAP']
AU_USTP_GAP = au_rho_ustp*AU_USTP_GAP(-1)+res_AU_USTP_GAP;

[name='AU_PI_US_GAP']
AU_PI_US_GAP = AU_PI_US_GAP(-1)*au_lambda_pi_us+au_kappa_pi_us*AU_YHAT_US(-1)+res_AU_PI_US_GAP;

[name='AU_PI_US']
AU_PI_US = AU_PI_US_GAP+AU_PIBAR_US;

[name='AU_I_US']
AU_I_US = AU_IBAR_US+AU_PI_US_GAP(-1)*au_alpha_i_us+AU_YHAT_US(-1)*au_beta_i_us+res_AU_I_US;

[name='AU_S_BAR']
AU_S_BAR = 100*(-au_theta_rer_com)*(AU_PCOM_BAR-au_pcom_norm)-100*au_theta_feer*AU_FEER_L;

[name='AU_I_AU']
AU_I_AU = AU_I_GAP+AU_IBAR+AU_PITAR_EFF;

[name='AU_I_LH']
AU_I_LH = au_rho_lh*AU_I_LH(-1)+(1-au_rho_lh)*(AU_I_AU*au_omega_lh+au_spread_lh)+res_AU_I_LH;

[name='AU_S_COE_GAP']
AU_S_COE_GAP = au_rho_coe*AU_S_COE_GAP(-1)+res_AU_S_COE;

[name='AU_TP_GAP']
AU_TP_GAP = au_rho_tp*AU_TP_GAP(-1)+au_beta1_tp*AU_Y_GAP(-1)+AU_USTP_GAP*au_beta2_tp+res_AU_TP;

[name='AU_LEV_NFC_GAP']
AU_LEV_NFC_GAP = au_rho_lev*AU_LEV_NFC_GAP(-1)+AU_Y_GAP(-1)*au_alpha_lev_y+res_AU_LEV;

[name='AU_I_COE_GAP']
AU_I_COE_GAP = AU_S_COE_GAP+au_omega_coe*(AU_I_AU-au_i_ss-AU_PITAR_EFF)+AU_I10Y_GAP*(1-au_omega_coe);

[name='AU_NFA_BAR']
AU_NFA_BAR = AU_NFA_BAR(-1)*(1-au_theta_nfa+au_chi_nfa_i*(au_i_ss+au_tp_ss)/100)+res_AU_NFA_BAR;

[name='AU_TB_GAP']
AU_TB_GAP = 100*(AU_SHE_X*(1-exp(AU_X_GAP))-AU_SHE_M*(1-exp(AU_M_O-log(AU_M))))+exp(AU_X_GAP)*AU_SHE_X*100*au_w_x_res*(1-exp(AU_PCOM_BAR-AU_PCOM_L))+100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-au_pcom_aud_norm)+res_AU_TB_GAP;

[name='AU_INC_OUT_GAP']
AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+100*AU_QM_GAP)-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100+res_AU_INC_OUT_GAP;

[name='AU_NFA_GDP']
AU_NFA_GDP = AU_TB_GAP+AU_NFA_GDP(-1)-AU_NFA_GDP(-1)*au_theta_nfa-AU_INC_OUT_GAP+au_nfa_reval*(AU_S_BAR+AU_S_GAP-AU_S_GAP(-1)-AU_S_BAR(-1))+res_AU_NFA_GDP;

[name='AU_CA_GAP']
AU_CA_GAP = AU_TB_GAP-AU_INC_OUT_GAP;

[name='AU_GNI_GAP']
AU_GNI_GAP = 100*AU_Y_GAP+(AU_PCOM_AUD_EQ-au_pcom_aud_norm)*100*au_w_x_res*au_w_x-AU_INC_OUT_GAP;

[name='AU_FEER_L']
AU_FEER_L = au_rho_wdrcap*AU_FEER_L(-1)+(1-au_rho_wdrcap)*(AU_WDR_DD-AU_WDR_DD_BAR-(AU_ELS_L-AU_QM_TREND-AU_ELSQ_BAR));

[name='AU_S_LB_GAP']
AU_S_LB_GAP = au_rho_lb*AU_S_LB_GAP(-1)+AU_LEV_NFC_GAP(-1)*au_kappa_lev_lb+res_AU_S_LB;

[name='AU_S_BBB_GAP']
AU_S_BBB_GAP = au_rho_bbb*AU_S_BBB_GAP(-1)+AU_LEV_NFC_GAP(-1)*au_kappa_lev_bbb+res_AU_S_BBB;

[name='AU_RP_K']
AU_RP_K = AU_P_IB_L+AU_P_STAR_L-AU_P_QNM_L-au_rpk_launch;

[name='AU_CG_K']
AU_CG_K = au_rho_cg*AU_CG_K(-1)+(1-au_rho_cg)*(AU_RP_K-AU_RP_K(-1));

[name='AU_PV_I_UIP']
AU_PV_I_UIP = (-0.080000000000)*(AU_I_US-AU_IBAR_US)+AU_BS_G_GAP(-1)*0.253693928187+AU_BS_S_GAP(-1)/100*0.010729372277-AU_BS_S_GAP_LAG(-1)/100*0.038491623043+AU_BS_YHAT_NM(-1)*2.049440936593+AU_BS_QM_GAP(-1)*0.055964094429+AU_BS_YHAT_NMK_GAP(-1)*0.068317768005+AU_BS_YHAT_DW_GAP(-1)*0.114143322430+AU_BS_I_GAP(-1)*0.432276770508+AU_BS_PI_GAP(-1)*0.034114627263-AU_BS_U_GAP(-1)/100*7.892865301408-AU_BS_YHAT_US(-1)/100*0.042706705601-0.180501838070*AU_PI_US_GAP(-1)+(AU_PI_M(-1)-au_pi_ss)*0.000762089630+100*AU_DPCOM(-1)*0.000232911872;

[name='AU_PV_I']
AU_PV_I = 0.184840183326*AU_BS_G_GAP(-1)+0.002967893292*AU_BS_S_GAP(-1)/100-0.024559316990*AU_BS_S_GAP_LAG(-1)/100+1.314594692433*AU_BS_YHAT_NM(-1)+0.035919672713*AU_BS_QM_GAP(-1)+0.040829900866*AU_BS_YHAT_NMK_GAP(-1)+0.106713367904*AU_BS_YHAT_DW_GAP(-1)+0.206162049959*AU_BS_I_GAP(-1)+0.019305785109*AU_BS_PI_GAP(-1)-4.589843851045*AU_BS_U_GAP(-1)/100+0.125890785884*AU_BS_YHAT_US(-1)/100+1.000000000000*(AU_IBAR(-1)-au_iss_dom)+0.000461181849*(AU_PI_M(-1)-au_pi_ss)+0.000143220683*100*AU_DPCOM(-1);


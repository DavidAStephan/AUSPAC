[name='AU_KB']
AU_KB = (1-au_delta_k)*AU_KB(-1)+AU_IB_M+AU_IB_NM+res_AU_KB;

[name='AU_KH']
AU_KH = (1-au_delta_h)*AU_KH(-1)+AU_IH+res_AU_KH;

[name='AU_K']
AU_K = AU_KB+AU_KH;

[name='AU_NSTAR_L']
AU_NSTAR_L = AU_NSUP_L+log(1-AU_UBAR_EFF/100);

[name='AU_ELS_L']
AU_ELS_L = log(1-AU_UBAR_EFF/100)+AU_EFF_L+AU_LSUP_L;

[name='AU_YSTAR_L']
AU_YSTAR_L = AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_K)-AU_ELS_L))+1-au_ces_alpha);

[name='AU_PROD_TR']
AU_PROD_TR = AU_YSTAR_L-AU_NSTAR_L;

[name='AU_PROD_LAB']
AU_PROD_LAB = AU_EFF_L+AU_LSUP_L-AU_NSUP_L;

[name='AU_U_GAP']
AU_U_GAP = 100*(au_phi_lfp*AU_LFP_GAP-(AU_N_LEVEL*(1-au_nsec)+AU_N_LEVEL_AGG*au_nsec))+res_AU_U_GAP;

[name='AU_U']
AU_U = AU_UBAR_EFF+AU_U_GAP;

[name='AU_HD_GAP']
AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1)+diff(AU_POP_L)-au_g_pop/100-(diff(log(AU_KH))-AU_G_QNM/100)+res_AU_HD_GAP;

[name='AU_KB_NM']
AU_KB_NM = AU_IB_NM+(1-au_delta_k)*AU_KB_NM(-1)+res_AU_KB_NM;

[name='AU_WDR_DD']
AU_WDR_DD = AU_WDR_DD(-1)+diff(AU_WDR_L)-AU_G_WORLD/100;

[name='AU_WDR_CAP']
AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1)+AU_WDR_DD*(1-au_rho_wdrcap);

[name='AU_QN_NM_L']
AU_QN_NM_L = AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-AU_ELS_L-au_ces_kl0_nm)))+au_kappa_xq*(AU_WDR_DD*(1-au_chi_wdrcap)+AU_WDR_CAP*au_chi_wdrcap);

[name='AU_K_DW_G']
AU_K_DW_G = (1-au_delta_h-AU_G_QNM/100)*(AU_K_DW_G(-1)+AU_G_QNM(-1)/100-AU_G_QNM/100)+(au_delta_h+AU_G_QNM/100)*(diff(log(AU_IH))-AU_G_QNM/100);

[name='AU_K_DW_USE']
AU_K_DW_USE = AU_K_DW_G+au_chi_csup*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1));

[name='AU_X_RES_USE']
AU_X_RES_USE = au_eta_xm*diff(AU_QNM_CYC)+au_eta_xm*au_xres_leff*(diff(AU_ELS_L)-diff(AU_QM_TREND))+au_b_xres*AU_S_GAP/100+au_eta_xm*au_chi_xsup*diff(AU_QM_GAP)-au_chi_xdd*AU_XDD/(au_w_x_res*au_w_x*au_mn_xres_c);

[name='AU_YHAT_AG_GAP']
AU_YHAT_AG_GAP = au_rho_ag*AU_YHAT_AG_GAP(-1)+res_AU_YHAT_AG_GAP;

[name='AU_X_AG_CAP']
AU_X_AG_CAP = diff(AU_ELS_L)*au_eta_xag;

[name='AU_X_AG_USE']
AU_X_AG_USE = AU_X_AG_CAP*au_chi_xagcap+au_eta_xag*au_chi_xag*(AU_YHAT_AG_GAP-AU_YHAT_AG_GAP(-1));

[name='AU_IAD']
AU_IAD = diff(AU_IAD_L)-AU_G_IAD;

[name='AU_IAD_E']
AU_IAD_E = diff(AU_IAD_E_L)-AU_G_IAD;

[name='AU_Q_NM_DEM_L']
AU_Q_NM_DEM_L = AU_Q_NM_DEM_L(-1)+au_w_c*(au_m_cnr*(AU_DLN_C-AU_G_QNM/100)+AU_K_DW_USE*au_s_crent*(au_m_crent-au_m_cnr))+au_w_ib*au_m_ib*(diff(log(AU_IB))-AU_G_QNM/100-au_w_ib_m*diff(log(AU_IB_M)))+diff(log(AU_IB_M))*au_w_ib_m*au_w_ib*au_phi_mcapex_dom+(diff(log(AU_IH))-AU_G_QNM/100)*au_w_ih*au_m_ih+au_w_gc*au_m_g*(diff(log(AU_G))-AU_G_QNM/100)+au_w_gi*au_m_gi*(diff(log(AU_IG))-AU_G_QNM/100)+au_w_x*(au_m_xoth*(diff(log(AU_X))-AU_G_QNM/100)+AU_X_RES_USE*au_w_x_res*(au_m_xres-au_m_xoth)+AU_X_AG_USE*au_w_x_ag_val*(au_m_xag-au_m_xoth))-au_w_m*au_phi_msub*(diff(log(AU_M))-AU_G_QNM/100-(AU_IAD*au_w_m_ne+AU_IAD_E*au_w_m_e))-au_theta_dem*AU_YHAT_NM_DEM(-1)+AU_G_QNM*au_w_qn_nm/100;

[name='AU_QNM_ABS']
AU_QNM_ABS = au_rho_abs*AU_QNM_ABS(-1)+(1-au_rho_abs)*(AU_QNM_CYC+au_xres_leff*(AU_ELS_L-AU_QM_TREND-au_qm_els0));

[name='AU_YHAT_NMK_GAP']
AU_YHAT_NMK_GAP = au_rho_nmk*AU_YHAT_NMK_GAP(-1)+au_beta_nmk_xed*AU_YHAT_US/100+AU_YHAT_NM_DEM(-1)*au_beta_nmk_c+res_AU_YHAT_NMK_GAP;

[name='AU_YHAT_DW_GAP']
AU_YHAT_DW_GAP = AU_YHAT_DW_GAP(-1)*au_rho_dw+AU_YHAT_NM_DEM(-1)*au_beta_dw_c+res_AU_YHAT_DW_GAP;

[name='AU_IV_STOCK']
AU_IV_STOCK = (1-au_lambda_iv)*AU_IV_STOCK(-1)+AU_Y_GAP(-1)*au_psi_iv+res_AU_IV_STOCK;

[name='AU_IV_GAP']
AU_IV_GAP = AU_IV_STOCK-AU_IV_STOCK(-1);

[name='AU_IV_AG']
AU_IV_AG = AU_YHAT_AG_GAP*au_chi_ivag*(au_w_qn_ag-au_w_x_ag_val*au_w_x*au_eta_xag*au_chi_xag*au_ag_xag_c);

[name='AU_IV_M']
AU_IV_M = AU_QM_GAP*au_chi_ivm*(au_w_qn_m-au_mn_xres_c*au_w_x_res*au_w_x*au_eta_xm*au_chi_xsup)+(AU_QNM_CYC+au_xres_leff*(AU_ELS_L-AU_QM_TREND-au_qm_els0))*(au_w_qn_m-au_mn_xres_c*au_w_x_res*au_w_x*au_eta_xm*au_chi_xsup)*au_chi_ivmcap;

[name='AU_IV_L']
AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L)+AU_BUF_M;

[name='AU_YHAT_DOM']
AU_YHAT_DOM = AU_IV_M-AU_IV_M(-1)+AU_IV_AG-AU_IV_AG(-1)+AU_IV_GAP-AU_IV_GAP(-1)+au_w_c*(AU_DLN_C-AU_G_QNM/100)+au_w_ib*(diff(log(AU_IB))-AU_G_QNM/100)+au_w_ih*(diff(log(AU_IH))-AU_G_QNM/100)+(diff(log(AU_G))-AU_G_QNM/100)*au_w_gc*(1-au_w_nm_g)+au_w_gi*(diff(log(AU_IG))-AU_G_QNM/100)+au_w_x*(diff(log(AU_X))-AU_G_QNM/100)-au_w_m*(diff(log(AU_M))-AU_G_QNM/100);

[name='AU_YHAT_NM']
AU_YHAT_NM = au_rho_ynm*AU_YHAT_NM(-1)+AU_EPS_Q+AU_YHAT_DOM-diff(log(AU_IB_M))*au_w_ib*au_w_ib_m;

[name='AU_EPS_Q']
AU_EPS_Q = res_AU_EPS_Q;

[name='AU_N_LEVEL']
AU_N_LEVEL = log(AU_N)-AU_NSTAR_L;

[name='AU_LFP_GAP']
AU_LFP_GAP = au_rho_lfp*AU_LFP_GAP(-1)+au_alpha_lfp_u*AU_U_GAP(-1)/100+res_AU_LFP_GAP;

[name='AU_H_GAP']
AU_H_GAP = au_rho_h*AU_H_GAP(-1)+au_alpha_h_y*AU_Y_GAP(-1)-au_lambda_h*(AU_H_GAP(-1)-AU_H_STAR_GAP(-1))+res_AU_H_GAP;

[name='AU_H_STAR_GAP']
AU_H_STAR_GAP = AU_H_STAR_GAP(-1)*au_rhoh_star+res_AU_H_STAR_GAP;

[name='AU_LFP_STAR_GAP']
AU_LFP_STAR_GAP = au_lfpstar_rho*AU_LFP_STAR_GAP(-1)+res_AU_LFP_STAR;

[name='AU_DLN_H_STAR']
AU_DLN_H_STAR = AU_H_STAR_GAP-AU_H_STAR_GAP(-1);

[name='AU_USTAR_GAP']
AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1)+res_AU_USTAR;

[name='AU_UBAR_EFF']
AU_UBAR_EFF = AU_USTAR_GAP+AU_UBAR;

[name='AU_NAIRU_REP']
AU_NAIRU_REP = AU_USTAR_GAP+au_u_star_ss;

[name='AU_DLN_LFP_STAR']
AU_DLN_LFP_STAR = AU_LFP_STAR_GAP-AU_LFP_STAR_GAP(-1);

[name='AU_DLN_KAGG']
AU_DLN_KAGG = (1-au_delta_k-au_g_y/100)*AU_DLN_KAGG(-1)+(au_delta_k+au_g_y/100)*(diff(log(AU_IB))-au_g_ib/100);

[name='AU_KDW_L']
AU_KDW_L = au_g_y/100+AU_KDW_L(-1)+AU_K_DW_G;

[name='AU_DLN_YSTAR_DW_REP']
AU_DLN_YSTAR_DW_REP = au_kappa_qh*AU_K_DW_G(-1);

[name='AU_YHAT_NONFARM']
AU_YHAT_NONFARM = AU_Y_GAP-au_w_qn_ag*AU_YHAT_AG_GAP;

[name='AU_Q_DIV_L']
AU_Q_DIV_L = au_g_y/100+AU_Q_DIV_L(-1)+au_w_c*(AU_DLN_C-au_g_c/100)+(diff(log(AU_IB))-au_g_ib/100)*au_w_ib+au_w_ih*(diff(log(AU_IH))-au_g_ih/100)+au_w_gc*(diff(log(AU_G))-au_g_g/100)+au_w_gi*(diff(log(AU_IG))-au_g_g/100)+au_w_x*(diff(log(AU_X))-au_g_x/100)-au_w_m*(diff(log(AU_M))-au_g_m/100)+AU_IV_GAP-AU_IV_GAP(-1)+AU_IV_AG-AU_IV_AG(-1)+AU_IV_M-AU_IV_M(-1);

[name='AU_Q_NMK_DEM_L']
AU_Q_NMK_DEM_L = AU_Q_NMK_DEM_L(-1)+au_w_c*((AU_DLN_C-au_g_c/100)*au_n_cnr+au_s_crent*(au_n_crent-au_n_cnr)*AU_K_DW_USE)+au_w_ib*au_n_ib*(diff(log(AU_IB))-au_g_ib/100-au_w_ib_m*diff(log(AU_IB_M)))+diff(log(AU_IB_M))*au_w_ib_m*au_w_ib*au_phi_mcapex_nmk+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih*au_n_ih+(diff(log(AU_G))-au_g_g/100)*au_w_gc*au_w_nm_g+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_n_gi+au_w_x*((diff(log(AU_X))-au_g_x/100)*au_n_xoth+au_w_x_res*(au_n_xres-au_n_xoth)*AU_X_RES_USE+au_w_x_ag_val*(au_n_xag-au_n_xoth)*AU_X_AG_USE)+au_g_y*au_w_qn_nmk/100;

[name='AU_TILT_CST']
AU_TILT_CST = (1-au_theta_tilt)*AU_TILT_CST(-1)+(AU_DLN_C-au_g_c/100)*au_w_c*au_o_cst_c+(diff(log(AU_IB))-au_g_ib/100-au_w_ib_m*diff(log(AU_IB_M)))*au_w_ib*au_o_cst_ib+diff(log(AU_IB_M))*au_w_ib_m*au_w_ib*au_o_cst_ib/au_m_ib*au_phi_mcapex_dom+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih*au_o_cst_ib+(diff(log(AU_G))-au_g_g/100)*au_w_gc*au_o_cst_g+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_o_cst_ib+(diff(log(AU_X))-au_g_x/100)*au_w_x*au_o_cst_x-au_s_div_cst*(diff(AU_Q_NM_DEM_L)+au_theta_dem*AU_YHAT_NM_DEM(-1));

[name='AU_TILT_GDS']
AU_TILT_GDS = (1-au_theta_tilt)*AU_TILT_GDS(-1)+(AU_DLN_C-au_g_c/100)*au_w_c*au_o_gds_c+(diff(log(AU_IB))-au_g_ib/100-au_w_ib_m*diff(log(AU_IB_M)))*au_w_ib*au_o_gds_ib+diff(log(AU_IB_M))*au_w_ib_m*au_phi_mcapex_dom*au_w_ib*au_o_gds_ib/au_m_ib+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih*au_o_gds_ib+(diff(log(AU_G))-au_g_g/100)*au_w_gc*au_o_gds_g+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_o_gds_ib+(diff(log(AU_X))-au_g_x/100)*au_w_x*au_o_gds_x-(diff(AU_Q_NM_DEM_L)+au_theta_dem*AU_YHAT_NM_DEM(-1))*au_s_div_gds;

[name='AU_TILT_SVC']
AU_TILT_SVC = (1-au_theta_tilt)*AU_TILT_SVC(-1)+(AU_DLN_C-au_g_c/100)*au_w_c*au_o_svc_c+(diff(log(AU_IB))-au_g_ib/100-au_w_ib_m*diff(log(AU_IB_M)))*au_w_ib*au_o_svc_ib+diff(log(AU_IB_M))*au_w_ib_m*au_phi_mcapex_dom*au_w_ib*au_o_svc_ib/au_m_ib+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih*au_o_svc_ib+(diff(log(AU_G))-au_g_g/100)*au_w_gc*au_o_svc_g+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_o_svc_ib+(diff(log(AU_X))-au_g_x/100)*au_w_x*au_o_svc_x-(diff(AU_Q_NM_DEM_L)+au_theta_dem*AU_YHAT_NM_DEM(-1))*au_s_div_svc;

[name='AU_YHAT_CST_REP']
AU_YHAT_CST_REP = AU_TILT_CST+au_s_div_cst*AU_YHAT_NM_DEM;

[name='AU_YHAT_GDS_REP']
AU_YHAT_GDS_REP = AU_TILT_GDS+au_s_div_gds*AU_YHAT_NM_DEM;

[name='AU_YHAT_SVC_REP']
AU_YHAT_SVC_REP = AU_TILT_SVC+au_s_div_svc*AU_YHAT_NM_DEM;

[name='AU_YHAT_SAT_SUM_REP']
AU_YHAT_SAT_SUM_REP = AU_YHAT_SVC_REP+AU_YHAT_CST_REP+AU_YHAT_GDS_REP-AU_YHAT_NM_DEM;

[name='AU_D_IAD_E']
AU_D_IAD_E = AU_D_IAD_E(-1)+AU_IAD_E;

[name='AU_NLEAF_M']
AU_NLEAF_M = au_n_q_m*(log(AU_Q_M)-AU_ELS_L)+au_a3_nem*(log(AU_IB_M)-AU_KM_L)+AU_NADJ_M;

[name='AU_NLEAF_NMK']
AU_NLEAF_NMK = au_n_q_nmk*(log(AU_Q_NMK)-AU_ELS_L)+AU_NADJ_NMK;

[name='AU_NLEAF_AG']
AU_NLEAF_AG = au_n_q_ag*(log(AU_Q_AG)-AU_ELS_L)+AU_NADJ_AG;

[name='AU_N_LEVEL_AGG']
AU_N_LEVEL_AGG = AU_N_LEVEL*au_nmkt_share+AU_NLEAF_NMK*au_share_n_nmk+AU_NLEAF_M*au_share_n_m+AU_NLEAF_AG*au_share_n_ag;

[name='AU_DWS']
AU_DWS = au_rho_dw*AU_DWS(-1)+AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1)*au_rho_dw-AU_YHAT_NM_DEM(-1)*au_beta_dw_c+res_AU_DWS;


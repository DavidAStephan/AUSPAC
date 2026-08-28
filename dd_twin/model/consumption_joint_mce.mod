// --+ options: stochastic,json=compute +--
var
	PE_MCE_AU_HH_COR
	PE_MCE_AU_IB_M
	PE_MCE_AU_IB_NM
	PE_MCE_AU_IH
	PE_MCE_AU_N
	PE_MCE_AU_PQ
	AU_ABS
	AU_COE
	AU_DLN_IB1
	AU_DLN_KM
	AU_DLN_KM_L1
	AU_DLN_KM_L10
	AU_DLN_KM_L11
	AU_DLN_KM_L12
	AU_DLN_KM_L13
	AU_DLN_KM_L14
	AU_DLN_KM_L15
	AU_DLN_KM_L2
	AU_DLN_KM_L3
	AU_DLN_KM_L4
	AU_DLN_KM_L5
	AU_DLN_KM_L6
	AU_DLN_KM_L7
	AU_DLN_KM_L8
	AU_DLN_KM_L9
	AU_DLN_N1
	AU_DLN_N2
	AU_DLN_PH
	AU_DPCOM
	AU_DPOP_BAR
	AU_ELS_L
	AU_EPS_Q
	AU_G
	AU_G_O
	AU_HD_GAP
	AU_HH_COR
	AU_HH_DIR
	AU_HH_OCOR_L
	AU_HH_TARGET
	AU_HH_YPOT
	AU_H_GAP
	AU_H_STAR_GAP
	AU_I10Y_GAP
	AU_IAD
	AU_IAD_E
	AU_IAD_L
	AU_IB
	AU_IBAR
	AU_IBAR_US
	AU_IB_M
	AU_IB_M_O
	AU_IB_NM
	AU_IB_NM_HAT
	AU_IB_NM_O
	AU_IB_NM_TARGET
	AU_IG
	AU_IH
	AU_IH_HAT
	AU_IH_O
	AU_IH_TARGET
	AU_IV_AG
	AU_IV_GAP
	AU_IV_M
	AU_IV_STOCK
	AU_I_AU
	AU_I_GAP
	AU_I_GAP_LAG
	AU_I_LH
	AU_I_US
	AU_K
	AU_KB
	AU_KB_NM
	AU_KH
	AU_K_DW_G
	AU_K_DW_USE
	AU_K_G_G
	AU_K_G_L
	AU_LFP_GAP
	AU_M
	AU_M_O
	AU_N
	AU_NMK_TREND
	AU_NSTAR_L
	AU_N_HAT
	AU_N_LEVEL
	AU_N_O
	AU_N_TARGET
	AU_PCOM_BAR
	AU_PCOM_GAP
	AU_PCOM_L
	AU_PH_EQ
	AU_PH_GAP
	AU_PIBAR
	AU_PIBAR_US
	AU_PIQ_PHIL_REP
	AU_PIW_GAP
	AU_PI_GAP
	AU_PI_US
	AU_PI_US_GAP
	AU_PQ
	AU_PQ_HAT
	AU_PQ_O
	AU_PQ_TARGET
	AU_PROD_TR
	AU_QM_GAP
	AU_QNM_ABS
	AU_QNM_CYC
	AU_QN_GC_TARGET
	AU_QN_G_L
	AU_QN_G_TARGET
	AU_QN_NM_L
	AU_Q_GAP
	AU_Q_NM_DEM_L
	AU_RKB_GAP
	AU_RW_L
	AU_S_BAR
	AU_S_GAP
	AU_S_GAP_LAG
	AU_TAU_PAYG_GAP
	AU_TAU_PROP_GAP
	AU_TAU_STAMP_GAP
	AU_U
	AU_UC_H_GAP
	AU_UC_TREND
	AU_USTP_GAP
	AU_U_GAP
	AU_W
	AU_WB_L
	AU_WDR_CAP
	AU_WDR_DD
	AU_W_O
	AU_X
	AU_XDD
	AU_X_AG_CAP
	AU_X_AG_USE
	AU_X_O
	AU_X_RES_USE
	AU_YER
	AU_YHAT_AG_GAP
	AU_YHAT_DOM
	AU_YHAT_DW_GAP
	AU_YHAT_NM
	AU_YHAT_NMK_GAP
	AU_YHAT_NM_DEM
	AU_YHAT_US
	AU_YH_RATIO
	AU_YSTAR_L
	AU_YSTAR_NMK_G
	AU_Y_GAP
	pac_expectation_pac_mining
	pe_c_tau
	pe_i_gap
	pe_ibhat
	pe_ibnm_o
	pe_ih_hat
	pe_ih_o
	pe_n_hat
	pe_n_o
	pe_ocor
	pe_pi_gap
	pe_pq_hat
	pe_pq_o
	pe_yh
;
parameters
	a_ih_hd_w
	a_yh_u
	a_yh_y
	alpha_c_wb
	alpha_tau
	au_ag_xag_c
	au_alpha_h_y
	au_alpha_i_us
	au_alpha_lfp_u
	au_alpha_ph_hd
	au_alpha_ph_r
	au_alpha_ph_y
	au_b_ig
	au_b_us_pcom
	au_b_xres
	au_beta_dw_c
	au_beta_i_us
	au_beta_nmk_c
	au_beta_nmk_xed
	au_binv_hat_w
	au_binv_kacc
	au_binv_scale
	au_binv_tar_const
	au_binv_ygap
	au_c_eg_h
	au_c_tw_i
	au_c_tw_i_live
	au_c_tw_pi
	au_c_tw_pi_live
	au_c_tw_tau
	au_c_tw_u_live
	au_c_tw_y_live
	au_c_tw_yh
	au_c_tw_yh_live
	au_ces_alpha
	au_ces_gamma_l
	au_ces_sigma
	au_chi_csup
	au_chi_gnmk
	au_chi_ivag
	au_chi_ivm
	au_chi_ivmcap
	au_chi_wdrcap
	au_chi_xag
	au_chi_xagcap
	au_chi_xdd
	au_chi_xsup
	au_consumption_tar_const
	au_delta_h
	au_delta_k
	au_delta_k_g
	au_delta_k_m
	au_dwl_scale
	au_dwl_tar_const
	au_ecm_pac_binv
	au_ecm_pac_consumption
	au_ecm_pac_g
	au_ecm_pac_ih
	au_ecm_pac_m
	au_ecm_pac_mining
	au_ecm_pac_n
	au_ecm_pac_pq
	au_ecm_pac_w
	au_ecm_pac_x
	au_emp_scale
	au_emp_tar_const
	au_eta_xag
	au_eta_xm
	au_exp_tar_const
	au_fisc_tar_const
	au_g_c
	au_g_g
	au_g_iad
	au_g_iad_e
	au_g_iad_s
	au_g_ib
	au_g_ih
	au_g_m
	au_g_pac_L1
	au_g_qnm
	au_g_share
	au_g_world
	au_g_x
	au_g_y
	au_gamma_yed_w
	au_hh_cor_pac_L1
	au_hh_ypot
	au_i10y_i0
	au_i10y_i1
	au_ib_m_pac_L1
	au_ib_m_pcom_sr
	au_ib_nm_pac_L1
	au_ib_nm_pac_L2
	au_ibm_leff
	au_ig_tar_const
	au_ih_ceg
	au_ih_dy
	au_ih_hat_i
	au_ih_hat_pi
	au_ih_hat_rho
	au_ih_hat_w
	au_ih_hat_y
	au_ih_pac_L1
	au_ih_ph
	au_ih_pop
	au_ih_uc
	au_ih_ygap_sr
	au_imp_tar_const
	au_iss_dom
	au_iss_us
	au_kappa_mqc
	au_kappa_pi_us
	au_kappa_qk_g
	au_kappa_qk_m
	au_kappa_xq
	au_lam_ibar_dom
	au_lam_ibarus
	au_lam_pibarus
	au_lambda_h
	au_lambda_iv
	au_lambda_pcom
	au_lambda_ph
	au_lambda_pi_us
	au_lambda_pibar
	au_lambda_q_us
	au_lambda_yed
	au_lh_anchor
	au_m_abs
	au_m_cnr
	au_m_crent
	au_m_g
	au_m_gi
	au_m_ib
	au_m_ih
	au_m_pac_L1
	au_m_xag
	au_m_xoth
	au_m_xres
	au_mining_tar_const
	au_mn_xres_c
	au_n_dpop_rho
	au_n_dy
	au_n_gi
	au_n_hat_pop
	au_n_hat_rho
	au_n_hat_w
	au_n_hat_y
	au_n_pac_L1
	au_n_pac_L2
	au_n_pac_L3
	au_n_ygap_sr
	au_omega_lh
	au_omega_pibar
	au_phi_lfp
	au_phi_mcapex_dom
	au_phi_msub
	au_pi_ss
	au_piss_us
	au_pq_hat_i
	au_pq_hat_pi
	au_pq_hat_rho
	au_pq_hat_tw
	au_pq_hat_u
	au_pq_hat_w
	au_pq_hat_y
	au_pq_pac_L1
	au_pq_uck_sr
	au_pq_ulc
	au_pq_ulc_sr
	au_pq_ygap_sr
	au_price_tar_const
	au_psi_iv
	au_psi_qm
	au_psi_qm_wd
	au_q_gap_launch
	au_rho_abs
	au_rho_ag
	au_rho_dw
	au_rho_h
	au_rho_hd
	au_rho_ig
	au_rho_lfp
	au_rho_lh
	au_rho_nmk
	au_rho_nt
	au_rho_pcom
	au_rho_ph
	au_rho_qm
	au_rho_tau_prop
	au_rho_tau_stamp
	au_rho_uc_tr
	au_rho_ustp
	au_rho_wdrcap
	au_rho_ynm
	au_rhoh_star
	au_rkb_ar_L1
	au_rkb_fisher
	au_rkb_i10y
	au_s_crent
	au_s_pi
	au_s_rho
	au_s_tot
	au_s_uip
	au_spread_lh
	au_taylor_pi_r
	au_taylor_rho
	au_taylor_u_r
	au_theta_dem
	au_theta_kq
	au_theta_rer_com
	au_theta_stamp
	au_theta_uc
	au_theta_yed
	au_uc_k_ss
	au_w_anchor
	au_w_c
	au_w_gc
	au_w_gi
	au_w_hom
	au_w_ib
	au_w_ib_m
	au_w_ih
	au_w_m
	au_w_m_e
	au_w_m_ne
	au_w_nm_g
	au_w_o_ar_L1
	au_w_o_drift
	au_w_pac_L1
	au_w_prod_sr
	au_w_prod_tr
	au_w_qn_ag
	au_w_qn_m
	au_w_qn_nm
	au_w_rw_gap
	au_w_slack
	au_w_ttb10
	au_w_ttb11
	au_w_ttb12
	au_w_ttb13
	au_w_ttb14
	au_w_ttb15
	au_w_ttb16
	au_w_ttb4
	au_w_ttb5
	au_w_ttb6
	au_w_ttb7
	au_w_ttb8
	au_w_ttb9
	au_w_x
	au_w_x_ag_val
	au_w_x_res
	au_wage_tar_const
	au_wb_l_launch
	au_x_fx
	au_x_pac_L1
	au_x_qm_sr
	au_x_us
	au_x_wdr_eff
	au_x_xdd
	au_xdd_c
	au_xdd_g
	au_xdd_ib
	au_xdd_ih
	au_xdd_x
	au_yhat_nmdem_const
	b3_c
	bc_w_qn_ag
	bc_w_qn_dw
	bc_w_qn_m
	bc_w_qn_nm
	bc_w_qn_nmk
	chi_m_cyc_w
	gamma_m_w
	gamma_x_w
	h_pac_binv_component1_constant
	h_pac_binv_component1_var_AUX_DIFF_10_lag_1
	h_pac_binv_component1_var_AU_DPCOM_lag_1
	h_pac_binv_component1_var_AU_G_GAP_lag_1
	h_pac_binv_component1_var_AU_IB_NM_HAT_lag_1
	h_pac_binv_component1_var_AU_I_GAP_LAG_lag_1
	h_pac_binv_component1_var_AU_I_GAP_lag_1
	h_pac_binv_component1_var_AU_PIBAR_lag_1
	h_pac_binv_component1_var_AU_PI_GAP_lag_1
	h_pac_binv_component1_var_AU_PI_M_lag_1
	h_pac_binv_component1_var_AU_QM_GAP_lag_1
	h_pac_binv_component1_var_AU_RKB_GAP_lag_1
	h_pac_binv_component1_var_AU_S_GAP_LAG_lag_1
	h_pac_binv_component1_var_AU_S_GAP_lag_1
	h_pac_binv_component1_var_AU_U_GAP_lag_1
	h_pac_binv_component1_var_AU_YHAT_DW_GAP_lag_1
	h_pac_binv_component1_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_binv_component1_var_AU_YHAT_NM_lag_1
	h_pac_binv_component1_var_AU_YHAT_US_lag_1
	h_pac_binv_component2_constant
	h_pac_binv_component2_var_AUX_DIFF_10_lag_1
	h_pac_binv_component2_var_AU_DPCOM_lag_1
	h_pac_binv_component2_var_AU_G_GAP_lag_1
	h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1
	h_pac_binv_component2_var_AU_I_GAP_LAG_lag_1
	h_pac_binv_component2_var_AU_I_GAP_lag_1
	h_pac_binv_component2_var_AU_PIBAR_lag_1
	h_pac_binv_component2_var_AU_PI_GAP_lag_1
	h_pac_binv_component2_var_AU_PI_M_lag_1
	h_pac_binv_component2_var_AU_QM_GAP_lag_1
	h_pac_binv_component2_var_AU_RKB_GAP_lag_1
	h_pac_binv_component2_var_AU_S_GAP_LAG_lag_1
	h_pac_binv_component2_var_AU_S_GAP_lag_1
	h_pac_binv_component2_var_AU_U_GAP_lag_1
	h_pac_binv_component2_var_AU_YHAT_DW_GAP_lag_1
	h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_binv_component2_var_AU_YHAT_NM_lag_1
	h_pac_binv_component2_var_AU_YHAT_US_lag_1
	h_pac_consumption_component1_constant
	h_pac_consumption_component1_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component1_var_AU_DPCOM_lag_1
	h_pac_consumption_component1_var_AU_G_GAP_lag_1
	h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component1_var_AU_I_GAP_lag_1
	h_pac_consumption_component1_var_AU_PIBAR_lag_1
	h_pac_consumption_component1_var_AU_PI_GAP_lag_1
	h_pac_consumption_component1_var_AU_PI_M_lag_1
	h_pac_consumption_component1_var_AU_QM_GAP_lag_1
	h_pac_consumption_component1_var_AU_S_GAP_LAG_lag_1
	h_pac_consumption_component1_var_AU_S_GAP_lag_1
	h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component1_var_AU_U_GAP_lag_1
	h_pac_consumption_component1_var_AU_YHAT_DW_GAP_lag_1
	h_pac_consumption_component1_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_consumption_component1_var_AU_YHAT_NM_lag_1
	h_pac_consumption_component1_var_AU_YHAT_US_lag_1
	h_pac_consumption_component1_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component2_constant
	h_pac_consumption_component2_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component2_var_AU_DPCOM_lag_1
	h_pac_consumption_component2_var_AU_G_GAP_lag_1
	h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component2_var_AU_I_GAP_lag_1
	h_pac_consumption_component2_var_AU_PIBAR_lag_1
	h_pac_consumption_component2_var_AU_PI_GAP_lag_1
	h_pac_consumption_component2_var_AU_PI_M_lag_1
	h_pac_consumption_component2_var_AU_QM_GAP_lag_1
	h_pac_consumption_component2_var_AU_S_GAP_LAG_lag_1
	h_pac_consumption_component2_var_AU_S_GAP_lag_1
	h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component2_var_AU_U_GAP_lag_1
	h_pac_consumption_component2_var_AU_YHAT_DW_GAP_lag_1
	h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_consumption_component2_var_AU_YHAT_NM_lag_1
	h_pac_consumption_component2_var_AU_YHAT_US_lag_1
	h_pac_consumption_component2_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component3_constant
	h_pac_consumption_component3_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component3_var_AU_DPCOM_lag_1
	h_pac_consumption_component3_var_AU_G_GAP_lag_1
	h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component3_var_AU_I_GAP_lag_1
	h_pac_consumption_component3_var_AU_PIBAR_lag_1
	h_pac_consumption_component3_var_AU_PI_GAP_lag_1
	h_pac_consumption_component3_var_AU_PI_M_lag_1
	h_pac_consumption_component3_var_AU_QM_GAP_lag_1
	h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1
	h_pac_consumption_component3_var_AU_S_GAP_lag_1
	h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component3_var_AU_U_GAP_lag_1
	h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1
	h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_consumption_component3_var_AU_YHAT_NM_lag_1
	h_pac_consumption_component3_var_AU_YHAT_US_lag_1
	h_pac_consumption_component3_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component4_constant
	h_pac_consumption_component4_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component4_var_AU_DPCOM_lag_1
	h_pac_consumption_component4_var_AU_G_GAP_lag_1
	h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component4_var_AU_I_GAP_lag_1
	h_pac_consumption_component4_var_AU_PIBAR_lag_1
	h_pac_consumption_component4_var_AU_PI_GAP_lag_1
	h_pac_consumption_component4_var_AU_PI_M_lag_1
	h_pac_consumption_component4_var_AU_QM_GAP_lag_1
	h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1
	h_pac_consumption_component4_var_AU_S_GAP_lag_1
	h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component4_var_AU_U_GAP_lag_1
	h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1
	h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_consumption_component4_var_AU_YHAT_NM_lag_1
	h_pac_consumption_component4_var_AU_YHAT_US_lag_1
	h_pac_consumption_component4_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component5_constant
	h_pac_consumption_component5_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component5_var_AU_DPCOM_lag_1
	h_pac_consumption_component5_var_AU_G_GAP_lag_1
	h_pac_consumption_component5_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component5_var_AU_I_GAP_lag_1
	h_pac_consumption_component5_var_AU_PIBAR_lag_1
	h_pac_consumption_component5_var_AU_PI_GAP_lag_1
	h_pac_consumption_component5_var_AU_PI_M_lag_1
	h_pac_consumption_component5_var_AU_QM_GAP_lag_1
	h_pac_consumption_component5_var_AU_S_GAP_LAG_lag_1
	h_pac_consumption_component5_var_AU_S_GAP_lag_1
	h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component5_var_AU_U_GAP_lag_1
	h_pac_consumption_component5_var_AU_YHAT_DW_GAP_lag_1
	h_pac_consumption_component5_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_consumption_component5_var_AU_YHAT_NM_lag_1
	h_pac_consumption_component5_var_AU_YHAT_US_lag_1
	h_pac_consumption_component5_var_AU_YH_RATIO_lag_1
	h_pac_ih_component1_constant
	h_pac_ih_component1_var_AUX_DIFF_10_lag_1
	h_pac_ih_component1_var_AU_DPCOM_lag_1
	h_pac_ih_component1_var_AU_G_GAP_lag_1
	h_pac_ih_component1_var_AU_HD_GAP_lag_1
	h_pac_ih_component1_var_AU_IH_HAT_lag_1
	h_pac_ih_component1_var_AU_I_GAP_LAG_lag_1
	h_pac_ih_component1_var_AU_I_GAP_lag_1
	h_pac_ih_component1_var_AU_PIBAR_lag_1
	h_pac_ih_component1_var_AU_PI_GAP_lag_1
	h_pac_ih_component1_var_AU_PI_M_lag_1
	h_pac_ih_component1_var_AU_QM_GAP_lag_1
	h_pac_ih_component1_var_AU_S_GAP_LAG_lag_1
	h_pac_ih_component1_var_AU_S_GAP_lag_1
	h_pac_ih_component1_var_AU_U_GAP_lag_1
	h_pac_ih_component1_var_AU_YHAT_DW_GAP_lag_1
	h_pac_ih_component1_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_ih_component1_var_AU_YHAT_NM_lag_1
	h_pac_ih_component1_var_AU_YHAT_US_lag_1
	h_pac_ih_component2_constant
	h_pac_ih_component2_var_AUX_DIFF_10_lag_1
	h_pac_ih_component2_var_AU_DPCOM_lag_1
	h_pac_ih_component2_var_AU_G_GAP_lag_1
	h_pac_ih_component2_var_AU_HD_GAP_lag_1
	h_pac_ih_component2_var_AU_IH_HAT_lag_1
	h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1
	h_pac_ih_component2_var_AU_I_GAP_lag_1
	h_pac_ih_component2_var_AU_PIBAR_lag_1
	h_pac_ih_component2_var_AU_PI_GAP_lag_1
	h_pac_ih_component2_var_AU_PI_M_lag_1
	h_pac_ih_component2_var_AU_QM_GAP_lag_1
	h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1
	h_pac_ih_component2_var_AU_S_GAP_lag_1
	h_pac_ih_component2_var_AU_U_GAP_lag_1
	h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1
	h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_ih_component2_var_AU_YHAT_NM_lag_1
	h_pac_ih_component2_var_AU_YHAT_US_lag_1
	h_pac_mining_constant
	h_pac_mining_var_AU_DPCOM_lag_1
	h_pac_mining_var_AU_IB_M_O_lag_1
	h_pac_mining_var_AU_PCOM_BAR_lag_1
	h_pac_mining_var_AU_PCOM_GAP_lag_1
	h_pac_n_component1_constant
	h_pac_n_component1_var_AUX_DIFF_10_lag_1
	h_pac_n_component1_var_AU_DPCOM_lag_1
	h_pac_n_component1_var_AU_DPOP_BAR_lag_1
	h_pac_n_component1_var_AU_G_GAP_lag_1
	h_pac_n_component1_var_AU_I_GAP_LAG_lag_1
	h_pac_n_component1_var_AU_I_GAP_lag_1
	h_pac_n_component1_var_AU_N_HAT_lag_1
	h_pac_n_component1_var_AU_PIBAR_lag_1
	h_pac_n_component1_var_AU_PI_GAP_lag_1
	h_pac_n_component1_var_AU_PI_M_lag_1
	h_pac_n_component1_var_AU_QM_GAP_lag_1
	h_pac_n_component1_var_AU_S_GAP_LAG_lag_1
	h_pac_n_component1_var_AU_S_GAP_lag_1
	h_pac_n_component1_var_AU_U_GAP_lag_1
	h_pac_n_component1_var_AU_YHAT_DW_GAP_lag_1
	h_pac_n_component1_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_n_component1_var_AU_YHAT_NM_lag_1
	h_pac_n_component1_var_AU_YHAT_US_lag_1
	h_pac_n_component2_constant
	h_pac_n_component2_var_AUX_DIFF_10_lag_1
	h_pac_n_component2_var_AU_DPCOM_lag_1
	h_pac_n_component2_var_AU_DPOP_BAR_lag_1
	h_pac_n_component2_var_AU_G_GAP_lag_1
	h_pac_n_component2_var_AU_I_GAP_LAG_lag_1
	h_pac_n_component2_var_AU_I_GAP_lag_1
	h_pac_n_component2_var_AU_N_HAT_lag_1
	h_pac_n_component2_var_AU_PIBAR_lag_1
	h_pac_n_component2_var_AU_PI_GAP_lag_1
	h_pac_n_component2_var_AU_PI_M_lag_1
	h_pac_n_component2_var_AU_QM_GAP_lag_1
	h_pac_n_component2_var_AU_S_GAP_LAG_lag_1
	h_pac_n_component2_var_AU_S_GAP_lag_1
	h_pac_n_component2_var_AU_U_GAP_lag_1
	h_pac_n_component2_var_AU_YHAT_DW_GAP_lag_1
	h_pac_n_component2_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_n_component2_var_AU_YHAT_NM_lag_1
	h_pac_n_component2_var_AU_YHAT_US_lag_1
	h_pac_pq_component1_constant
	h_pac_pq_component1_var_AUX_DIFF_10_lag_1
	h_pac_pq_component1_var_AU_DPCOM_lag_1
	h_pac_pq_component1_var_AU_G_GAP_lag_1
	h_pac_pq_component1_var_AU_I_GAP_LAG_lag_1
	h_pac_pq_component1_var_AU_I_GAP_lag_1
	h_pac_pq_component1_var_AU_PIBAR_lag_1
	h_pac_pq_component1_var_AU_PIW_GAP_lag_1
	h_pac_pq_component1_var_AU_PI_GAP_lag_1
	h_pac_pq_component1_var_AU_PI_M_lag_1
	h_pac_pq_component1_var_AU_PQ_HAT_lag_1
	h_pac_pq_component1_var_AU_QM_GAP_lag_1
	h_pac_pq_component1_var_AU_S_GAP_LAG_lag_1
	h_pac_pq_component1_var_AU_S_GAP_lag_1
	h_pac_pq_component1_var_AU_U_GAP_lag_1
	h_pac_pq_component1_var_AU_YHAT_DW_GAP_lag_1
	h_pac_pq_component1_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_pq_component1_var_AU_YHAT_NM_lag_1
	h_pac_pq_component1_var_AU_YHAT_US_lag_1
	h_pac_pq_component2_constant
	h_pac_pq_component2_var_AUX_DIFF_10_lag_1
	h_pac_pq_component2_var_AU_DPCOM_lag_1
	h_pac_pq_component2_var_AU_G_GAP_lag_1
	h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1
	h_pac_pq_component2_var_AU_I_GAP_lag_1
	h_pac_pq_component2_var_AU_PIBAR_lag_1
	h_pac_pq_component2_var_AU_PIW_GAP_lag_1
	h_pac_pq_component2_var_AU_PI_GAP_lag_1
	h_pac_pq_component2_var_AU_PI_M_lag_1
	h_pac_pq_component2_var_AU_PQ_HAT_lag_1
	h_pac_pq_component2_var_AU_QM_GAP_lag_1
	h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1
	h_pac_pq_component2_var_AU_S_GAP_lag_1
	h_pac_pq_component2_var_AU_U_GAP_lag_1
	h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1
	h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_pq_component2_var_AU_YHAT_NM_lag_1
	h_pac_pq_component2_var_AU_YHAT_US_lag_1
	pac_binv_component1_pac_growth_neutrality_correction
	pac_consumption_component1_pac_growth_neutrality_correction
	pac_ih_component1_pac_growth_neutrality_correction
	pac_mining_pac_growth_neutrality_correction
	pac_n_component1_pac_growth_neutrality_correction
	pac_pq_component1_pac_growth_neutrality_correction
	phi_fo_w_qn_m
	rho_ib_aux_w
	rho_tau_PAYG
	rho_yh_aux
	sigma_nm_w
	theta_ibm
	w_iad_c
	w_iad_g
	w_iad_ibm
	w_iad_ibnm
	w_iad_ig
	w_iad_ih
	w_iad_x
	w_nm_g
;
a_yh_u = -0.07000000000000001;
a_yh_y = 0.12;
alpha_c_wb = 0.18;
alpha_tau = 0.05;
au_c_tw_i = -0.01145584725536993;
au_c_tw_i_live = -0.01284108406958816;
au_c_tw_pi = 0.01145584725536993;
au_c_tw_pi_live = 0.01156666531081938;
au_c_tw_tau = -0.2386634844868736;
au_c_tw_u_live = -2.790964974721313e-05;
au_c_tw_y_live = 0.03025925475794073;
au_c_tw_yh = 1;
au_c_tw_yh_live = 0.08621655875227403;
au_consumption_tar_const = -0.530731443500873;
au_ecm_pac_consumption = 0.2006;
au_hh_cor_pac_L1 = 0.01;
au_hh_ypot = 1;
au_wb_l_launch = -5.662953515626575;
b3_c = 0.0265;
h_pac_consumption_component1_constant = 0.006120406984621024;
h_pac_consumption_component1_var_AUX_DIFF_10_lag_1 = 0.02146706055355278;
h_pac_consumption_component1_var_AU_DPCOM_lag_1 = 0;
h_pac_consumption_component1_var_AU_G_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_PIBAR_lag_1 = 0;
h_pac_consumption_component1_var_AU_PI_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_PI_M_lag_1 = 0;
h_pac_consumption_component1_var_AU_QM_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_S_GAP_LAG_lag_1 = 0;
h_pac_consumption_component1_var_AU_S_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_YHAT_NM_lag_1 = 0;
h_pac_consumption_component1_var_AU_YHAT_US_lag_1 = 0;
h_pac_consumption_component1_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component2_constant = 0.0001908548530542759;
h_pac_consumption_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component2_var_AU_DPCOM_lag_1 = 0.004441242500753176;
h_pac_consumption_component2_var_AU_G_GAP_lag_1 = 0.03302770677371951;
h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component2_var_AU_I_GAP_lag_1 = 0.1416411518389273;
h_pac_consumption_component2_var_AU_PIBAR_lag_1 = -0.0004567728381707153;
h_pac_consumption_component2_var_AU_PI_GAP_lag_1 = 0.008274405940966805;
h_pac_consumption_component2_var_AU_PI_M_lag_1 = 0.0001514050732838738;
h_pac_consumption_component2_var_AU_QM_GAP_lag_1 = 0.009677282351127036;
h_pac_consumption_component2_var_AU_S_GAP_LAG_lag_1 = -6.491284714396707e-05;
h_pac_consumption_component2_var_AU_S_GAP_lag_1 = 3.602281149683374e-05;
h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component2_var_AU_U_GAP_lag_1 = -0.01731528646760956;
h_pac_consumption_component2_var_AU_YHAT_DW_GAP_lag_1 = 0.01174359474519032;
h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1 = 0.01399370257872016;
h_pac_consumption_component2_var_AU_YHAT_NM_lag_1 = 0.3566813236281198;
h_pac_consumption_component2_var_AU_YHAT_US_lag_1 = 0.0001661623212106669;
h_pac_consumption_component2_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component3_constant = 0.001658519005500503;
h_pac_consumption_component3_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component3_var_AU_DPCOM_lag_1 = 0.03826099669006199;
h_pac_consumption_component3_var_AU_G_GAP_lag_1 = 0.01938856360386049;
h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component3_var_AU_I_GAP_lag_1 = -0.004422300113470926;
h_pac_consumption_component3_var_AU_PIBAR_lag_1 = -0.003955952589929665;
h_pac_consumption_component3_var_AU_PI_GAP_lag_1 = 0.01544453679328936;
h_pac_consumption_component3_var_AU_PI_M_lag_1 = 0.00130232218112886;
h_pac_consumption_component3_var_AU_QM_GAP_lag_1 = 0.06647734176531572;
h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1 = -0.0005640237434122006;
h_pac_consumption_component3_var_AU_S_GAP_lag_1 = 0.0003129598677120793;
h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component3_var_AU_U_GAP_lag_1 = 0.0003858741613097598;
h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1 = 0.1017220909000047;
h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1 = 0.06312981010513465;
h_pac_consumption_component3_var_AU_YHAT_NM_lag_1 = 0.3729930431782008;
h_pac_consumption_component3_var_AU_YHAT_US_lag_1 = 0.0002436444371816468;
h_pac_consumption_component3_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component4_constant = 1.957564785397827e-06;
h_pac_consumption_component4_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component4_var_AU_DPCOM_lag_1 = 4.555437169415286e-05;
h_pac_consumption_component4_var_AU_G_GAP_lag_1 = 0.001188143903356973;
h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component4_var_AU_I_GAP_lag_1 = -0.0002709992902410849;
h_pac_consumption_component4_var_AU_PIBAR_lag_1 = -4.685092198258544e-06;
h_pac_consumption_component4_var_AU_PI_GAP_lag_1 = 8.509376285285542e-05;
h_pac_consumption_component4_var_AU_PI_M_lag_1 = 1.552988541622019e-06;
h_pac_consumption_component4_var_AU_QM_GAP_lag_1 = 0.003251493446854693;
h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1 = -6.657999598945211e-07;
h_pac_consumption_component4_var_AU_S_GAP_lag_1 = 3.694799699774126e-07;
h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_U_GAP_lag_1 = -0.0002000624054157311;
h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1 = 0.004943181865920649;
h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1 = 0.003132617095801686;
h_pac_consumption_component4_var_AU_YHAT_NM_lag_1 = 0.0206701121419767;
h_pac_consumption_component4_var_AU_YHAT_US_lag_1 = 1.293036084022107e-05;
h_pac_consumption_component4_var_AU_YH_RATIO_lag_1 = 0.08853166091318004;
h_pac_consumption_component5_constant = 0;
h_pac_consumption_component5_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component5_var_AU_DPCOM_lag_1 = 0;
h_pac_consumption_component5_var_AU_G_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component5_var_AU_I_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_PIBAR_lag_1 = 0;
h_pac_consumption_component5_var_AU_PI_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_PI_M_lag_1 = 0;
h_pac_consumption_component5_var_AU_QM_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_S_GAP_LAG_lag_1 = 0;
h_pac_consumption_component5_var_AU_S_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1 = 0.1434602626031178;
h_pac_consumption_component5_var_AU_U_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_YHAT_NM_lag_1 = 0;
h_pac_consumption_component5_var_AU_YHAT_US_lag_1 = 0;
h_pac_consumption_component5_var_AU_YH_RATIO_lag_1 = 0;
pac_consumption_component1_pac_growth_neutrality_correction = 0.07188178121187427;
phi_fo_w_qn_m = 0.08259999999999999;
rho_tau_PAYG = 0.92;
rho_yh_aux = 0.7837;
w_nm_g = 0.577098;
au_lambda_pibar = 0.93;
au_omega_pibar = 0.3;
au_pi_ss = 0.625;
au_taylor_pi_r = 0.01272424;
au_taylor_rho = 0.9576;
au_taylor_u_r = -0.0273056;
au_b_us_pcom = 0.2895;
au_delta_k_m = 0.0154;
au_ecm_pac_mining = 0.1269;
au_g_y = 0.75;
au_ib_m_pac_L1 = 0.0742;
au_ib_m_pcom_sr = 0.09859999999999999;
au_ibm_leff = 1;
au_kappa_qk_m = 0.51;
au_lambda_pcom = 0.1;
au_lambda_q_us = 0.8057;
au_mining_tar_const = -9.833405523820481;
au_rho_pcom = 0.3839;
au_w_ttb10 = 0.06623800000000001;
au_w_ttb11 = 0.054789;
au_w_ttb12 = 0.045141;
au_w_ttb13 = 0.037077;
au_w_ttb14 = 0.030377;
au_w_ttb15 = 0.024836;
au_w_ttb16 = 0.02027;
au_w_ttb4 = 0.155344;
au_w_ttb5 = 0.147789;
au_w_ttb6 = 0.130844;
au_w_ttb7 = 0.112481;
au_w_ttb8 = 0.095147;
au_w_ttb9 = 0.079667;
h_pac_mining_constant = 0;
h_pac_mining_var_AU_DPCOM_lag_1 = 0.1038844007828255;
h_pac_mining_var_AU_IB_M_O_lag_1 = -0.1269;
h_pac_mining_var_AU_PCOM_BAR_lag_1 = 0.12625281;
h_pac_mining_var_AU_PCOM_GAP_lag_1 = 0.08119812457211406;
pac_mining_pac_growth_neutrality_correction = 0.1010934985159645;
theta_ibm = 0.9949;
au_binv_hat_w = 1;
au_binv_kacc = 0.05;
au_binv_scale = 1;
au_binv_tar_const = -4.695347884581626;
au_binv_ygap = 1.183533447684391;
au_ecm_pac_binv = 0.096;
au_ib_nm_pac_L1 = 0.33;
au_ib_nm_pac_L2 = 0.11;
au_q_gap_launch = 0.3981438714028709;
au_theta_kq = 0.8255384615384614;
au_uc_k_ss = 2.473908;
h_pac_binv_component1_constant = 0.004281310893117932;
h_pac_binv_component1_var_AUX_DIFF_10_lag_1 = 0.01451507914273487;
h_pac_binv_component1_var_AU_DPCOM_lag_1 = 0;
h_pac_binv_component1_var_AU_G_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_IB_NM_HAT_lag_1 = 0;
h_pac_binv_component1_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_binv_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_PIBAR_lag_1 = 0;
h_pac_binv_component1_var_AU_PI_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_PI_M_lag_1 = 0;
h_pac_binv_component1_var_AU_QM_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_RKB_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_S_GAP_LAG_lag_1 = 0;
h_pac_binv_component1_var_AU_S_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_binv_component1_var_AU_YHAT_NM_lag_1 = 0;
h_pac_binv_component1_var_AU_YHAT_US_lag_1 = 0;
h_pac_binv_component2_constant = -6.472344675593016e-06;
h_pac_binv_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_binv_component2_var_AU_DPCOM_lag_1 = -0.0001233479067379616;
h_pac_binv_component2_var_AU_G_GAP_lag_1 = 0.0001705270717077608;
h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1 = 0.02287827130179921;
h_pac_binv_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_binv_component2_var_AU_I_GAP_lag_1 = -0.007102063174625664;
h_pac_binv_component2_var_AU_PIBAR_lag_1 = 1.45119426442386e-05;
h_pac_binv_component2_var_AU_PI_GAP_lag_1 = -0.0002155350654460893;
h_pac_binv_component2_var_AU_PI_M_lag_1 = -4.156191163289759e-06;
h_pac_binv_component2_var_AU_QM_GAP_lag_1 = -0.0003120277619733134;
h_pac_binv_component2_var_AU_RKB_GAP_lag_1 = -0.002597293440714688;
h_pac_binv_component2_var_AU_S_GAP_LAG_lag_1 = 1.874308287677472e-06;
h_pac_binv_component2_var_AU_S_GAP_lag_1 = -9.115815229611233e-07;
h_pac_binv_component2_var_AU_U_GAP_lag_1 = 0.0007563168192491739;
h_pac_binv_component2_var_AU_YHAT_DW_GAP_lag_1 = -0.0003771634996778146;
h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1 = -0.0004952613071109362;
h_pac_binv_component2_var_AU_YHAT_NM_lag_1 = 0.01037634841643209;
h_pac_binv_component2_var_AU_YHAT_US_lag_1 = -4.997840546911264e-06;
pac_binv_component1_pac_growth_neutrality_correction = 0.06063925956213045;
rho_ib_aux_w = 0.694;
sigma_nm_w = -0.2169037813855649;
au_alpha_i_us = 0.5;
au_beta_i_us = 0.5;
au_i10y_i0 = 0.4854053821887996;
au_i10y_i1 = 0;
au_iss_dom = 1.0491;
au_iss_us = 0.625;
au_kappa_pi_us = 0.0131;
au_lam_ibar_dom = 0.985;
au_lam_ibarus = 0.985;
au_lam_pibarus = 0.93;
au_lambda_pi_us = 0.6529;
au_omega_lh = 1;
au_piss_us = 0.5;
au_rho_lh = 0.7917;
au_rho_ustp = 0.9;
au_rkb_ar_L1 = 0.2328211852496823;
au_rkb_fisher = 0.7671788147503178;
au_rkb_i10y = 0.7209358306723797;
au_s_pi = 0.01;
au_s_rho = 0.775;
au_s_tot = 3;
au_s_uip = 0.3400358480286984;
au_spread_lh = 0.6183;
au_theta_rer_com = 0.214;
a_ih_hd_w = 0.301;
au_alpha_ph_hd = 0.8547;
au_alpha_ph_r = -0.8253;
au_alpha_ph_y = 0;
au_c_eg_h = 0.5481;
au_dwl_scale = 1;
au_dwl_tar_const = -5.147466774584517;
au_ecm_pac_ih = 0.5397;
au_ih_ceg = 0.5481;
au_ih_dy = 0;
au_ih_hat_i = -0.004966;
au_ih_hat_pi = 0.003132;
au_ih_hat_rho = 0.699;
au_ih_hat_w = 1;
au_ih_hat_y = 0.301;
au_ih_pac_L1 = 0.291;
au_ih_ph = 0.043390402075227;
au_ih_pop = 1;
au_ih_uc = -0.4966;
au_ih_ygap_sr = 0.2179;
au_lambda_ph = 0.184;
au_lh_anchor = 1.6674;
au_rho_ph = 0.5114;
au_rho_tau_prop = 0.9;
au_rho_tau_stamp = 0.95;
au_rho_uc_tr = 0.95;
au_theta_stamp = 2;
au_theta_uc = 4;
bc_w_qn_ag = 0.0213;
bc_w_qn_dw = 0.09279999999999999;
bc_w_qn_m = 0.118;
bc_w_qn_nm = 0.583;
bc_w_qn_nmk = 0.1849;
h_pac_ih_component1_constant = 0.004925535279973074;
h_pac_ih_component1_var_AUX_DIFF_10_lag_1 = 0.05987606168122114;
h_pac_ih_component1_var_AU_DPCOM_lag_1 = 0;
h_pac_ih_component1_var_AU_G_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_HD_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_IH_HAT_lag_1 = 0;
h_pac_ih_component1_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_ih_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_PIBAR_lag_1 = 0;
h_pac_ih_component1_var_AU_PI_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_PI_M_lag_1 = 0;
h_pac_ih_component1_var_AU_QM_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_S_GAP_LAG_lag_1 = 0;
h_pac_ih_component1_var_AU_S_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_YHAT_NM_lag_1 = 0;
h_pac_ih_component1_var_AU_YHAT_US_lag_1 = 0;
h_pac_ih_component2_constant = -2.595428501326205e-06;
h_pac_ih_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_ih_component2_var_AU_DPCOM_lag_1 = 0.0004019806907061948;
h_pac_ih_component2_var_AU_G_GAP_lag_1 = 0.001065981735977842;
h_pac_ih_component2_var_AU_HD_GAP_lag_1 = 0;
h_pac_ih_component2_var_AU_IH_HAT_lag_1 = 0.3295132375499349;
h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_ih_component2_var_AU_I_GAP_lag_1 = -0.003563276257518818;
h_pac_ih_component2_var_AU_PIBAR_lag_1 = -1.217563148045431e-05;
h_pac_ih_component2_var_AU_PI_GAP_lag_1 = 0.00185989581158702;
h_pac_ih_component2_var_AU_PI_M_lag_1 = 1.632831708257624e-05;
h_pac_ih_component2_var_AU_QM_GAP_lag_1 = 0.02316620707901363;
h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1 = -5.338475600066423e-07;
h_pac_ih_component2_var_AU_S_GAP_lag_1 = 1.373146454664341e-06;
h_pac_ih_component2_var_AU_U_GAP_lag_1 = 1.878596639522264e-05;
h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1 = 0.01968220438550034;
h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1 = 0.03018253315341518;
h_pac_ih_component2_var_AU_YHAT_NM_lag_1 = 0.122423576138264;
h_pac_ih_component2_var_AU_YHAT_US_lag_1 = 1.433953611720788e-05;
pac_ih_component1_pac_growth_neutrality_correction = -0.006877888094750872;
au_ecm_pac_n = 0.5034;
au_emp_scale = 0.996898039967119;
au_emp_tar_const = 0.01245445693774788;
au_n_dpop_rho = 0.5579;
au_n_dy = 0;
au_n_hat_pop = 1;
au_n_hat_rho = 0.743;
au_n_hat_w = 1;
au_n_hat_y = 0.257;
au_n_pac_L1 = 0.2391;
au_n_pac_L2 = -0.0048;
au_n_pac_L3 = 0.0201;
au_n_ygap_sr = -0.03962264150943396;
h_pac_n_component1_constant = 0.003466391419925496;
h_pac_n_component1_var_AUX_DIFF_10_lag_1 = 0.04006425809382608;
h_pac_n_component1_var_AU_DPCOM_lag_1 = 0;
h_pac_n_component1_var_AU_DPOP_BAR_lag_1 = 0;
h_pac_n_component1_var_AU_G_GAP_lag_1 = 0;
h_pac_n_component1_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_n_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_n_component1_var_AU_N_HAT_lag_1 = 0;
h_pac_n_component1_var_AU_PIBAR_lag_1 = 0;
h_pac_n_component1_var_AU_PI_GAP_lag_1 = 0;
h_pac_n_component1_var_AU_PI_M_lag_1 = 0;
h_pac_n_component1_var_AU_QM_GAP_lag_1 = 0;
h_pac_n_component1_var_AU_S_GAP_LAG_lag_1 = 0;
h_pac_n_component1_var_AU_S_GAP_lag_1 = 0;
h_pac_n_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_n_component1_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_n_component1_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_n_component1_var_AU_YHAT_NM_lag_1 = 0;
h_pac_n_component1_var_AU_YHAT_US_lag_1 = 0;
h_pac_n_component2_constant = -8.207207130455956e-07;
h_pac_n_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_n_component2_var_AU_DPCOM_lag_1 = 1.760584731496512e-05;
h_pac_n_component2_var_AU_DPOP_BAR_lag_1 = 0.5856872540991503;
h_pac_n_component2_var_AU_G_GAP_lag_1 = 0.002111487525371482;
h_pac_n_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_n_component2_var_AU_I_GAP_lag_1 = -0.0002948078793355051;
h_pac_n_component2_var_AU_N_HAT_lag_1 = 0.3218655722649503;
h_pac_n_component2_var_AU_PIBAR_lag_1 = 4.20575572233447e-07;
h_pac_n_component2_var_AU_PI_GAP_lag_1 = 0.0003131999627141178;
h_pac_n_component2_var_AU_PI_M_lag_1 = 8.925775686395058e-07;
h_pac_n_component2_var_AU_QM_GAP_lag_1 = 1.003497320832183e-05;
h_pac_n_component2_var_AU_S_GAP_LAG_lag_1 = 4.338412326361586e-07;
h_pac_n_component2_var_AU_S_GAP_lag_1 = -2.986021686858622e-07;
h_pac_n_component2_var_AU_U_GAP_lag_1 = -4.255309631026762e-06;
h_pac_n_component2_var_AU_YHAT_DW_GAP_lag_1 = -1.141472896875597e-05;
h_pac_n_component2_var_AU_YHAT_NMK_GAP_lag_1 = 4.596049066988335e-05;
h_pac_n_component2_var_AU_YHAT_NM_lag_1 = 0.1596555229533936;
h_pac_n_component2_var_AU_YHAT_US_lag_1 = 2.260057757981985e-06;
pac_n_component1_pac_growth_neutrality_correction = -0.001523585158421881;
au_ecm_pac_pq = 0.2577;
au_gamma_yed_w = 0.3;
au_lambda_yed = 0.5;
au_pq_hat_i = -0.021;
au_pq_hat_pi = 0.007;
au_pq_hat_rho = 0.334;
au_pq_hat_tw = 0.01;
au_pq_hat_u = -0.021;
au_pq_hat_w = 0.4367;
au_pq_hat_y = 0.043;
au_pq_pac_L1 = 0.3037;
au_pq_uck_sr = 0.001878;
au_pq_ulc = 1;
au_pq_ulc_sr = 0.3488;
au_pq_ygap_sr = -0.001303602058319039;
au_price_tar_const = 5.699698067380041;
au_theta_yed = 0.4286;
h_pac_pq_component1_constant = 0.004666926436306424;
h_pac_pq_component1_var_AUX_DIFF_10_lag_1 = 0.01614803761022775;
h_pac_pq_component1_var_AU_DPCOM_lag_1 = 0;
h_pac_pq_component1_var_AU_G_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_pq_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_PIBAR_lag_1 = 0;
h_pac_pq_component1_var_AU_PIW_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_PI_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_PI_M_lag_1 = 0;
h_pac_pq_component1_var_AU_PQ_HAT_lag_1 = 0;
h_pac_pq_component1_var_AU_QM_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_S_GAP_LAG_lag_1 = 0;
h_pac_pq_component1_var_AU_S_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_YHAT_NM_lag_1 = 0;
h_pac_pq_component1_var_AU_YHAT_US_lag_1 = 0;
h_pac_pq_component2_constant = 0.0001506522116207997;
h_pac_pq_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_pq_component2_var_AU_DPCOM_lag_1 = 0.008883818291323268;
h_pac_pq_component2_var_AU_G_GAP_lag_1 = 0.001922139538080258;
h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_pq_component2_var_AU_I_GAP_lag_1 = -0.006683745950237969;
h_pac_pq_component2_var_AU_PIBAR_lag_1 = -0.0005603944554607712;
h_pac_pq_component2_var_AU_PIW_GAP_lag_1 = 0.0533871447053588;
h_pac_pq_component2_var_AU_PI_GAP_lag_1 = 0.02096907092323378;
h_pac_pq_component2_var_AU_PI_M_lag_1 = 0.0003193509168674915;
h_pac_pq_component2_var_AU_PQ_HAT_lag_1 = 0.03324756660899748;
h_pac_pq_component2_var_AU_QM_GAP_lag_1 = 0.01348825005087198;
h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1 = -0.0001035125688893334;
h_pac_pq_component2_var_AU_S_GAP_lag_1 = 8.48549986757374e-05;
h_pac_pq_component2_var_AU_U_GAP_lag_1 = 0.0002495582599003702;
h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1 = 0.01398088715535402;
h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1 = 0.01545270666612927;
h_pac_pq_component2_var_AU_YHAT_NM_lag_1 = 0.07881480194976194;
h_pac_pq_component2_var_AU_YHAT_US_lag_1 = 2.084426322356517e-05;
pac_pq_component1_pac_growth_neutrality_correction = 0.01160304415546853;
au_ecm_pac_w = 0.055;
au_w_anchor = 0.5021;
au_w_hom = 1;
au_w_o_ar_L1 = 0.1751713733196541;
au_w_o_drift = 0.007464502479469695;
au_w_pac_L1 = 0.4979;
au_w_prod_sr = 0.5021;
au_w_prod_tr = 1;
au_w_rw_gap = 0.03;
au_w_slack = -0.00183405663053253;
au_wage_tar_const = -5.683694372436492;
au_ecm_pac_x = 0.3749;
au_exp_tar_const = 4.354004868879771;
au_g_c = 0.75;
au_g_g = 0.75;
au_g_ib = 0.75;
au_g_ih = 0.75;
au_g_x = 0.75;
au_psi_qm = 0;
au_psi_qm_wd = 0.1987;
au_rho_qm = 0.6352;
au_w_x_res = 0.515788;
au_x_fx = 0.1;
au_x_pac_L1 = 0.0979;
au_x_qm_sr = 0.515788;
au_x_us = 0.022;
au_x_wdr_eff = 0.484212;
au_x_xdd = 5.441717841488201;
au_xdd_c = 0.00678095;
au_xdd_g = 0.001234;
au_xdd_ib = 0.00322959;
au_xdd_ih = 0.0011976;
au_xdd_x = 0.0149255;
gamma_x_w = 0.003928;
au_ecm_pac_m = 0.048;
au_g_iad = 0.007499999999999999;
au_g_m = 0.75;
au_imp_tar_const = -0.322889323828451;
au_m_abs = 1;
au_m_pac_L1 = 0.0804;
chi_m_cyc_w = 0.857633;
gamma_m_w = -0.008614999999999999;
w_iad_c = 0.5146111234838946;
w_iad_g = 0.08331894256909451;
w_iad_ibm = 0.03720617710509342;
w_iad_ibnm = 0.1399660948239229;
w_iad_ig = 0.04573114931828882;
w_iad_ih = 0.04751761596716478;
w_iad_x = 0.1316488967325409;
au_b_ig = 0.05;
au_chi_gnmk = 1;
au_delta_k_g = 0.01229;
au_ecm_pac_g = 0.05;
au_fisc_tar_const = -1.668012087577812;
au_g_pac_L1 = 0.85;
au_g_share = 1;
au_ig_tar_const = 0.24958683376433;
au_kappa_qk_g = 0.1079;
au_n_gi = 0.019174845957;
au_rho_ig = 0.85;
au_rho_nt = 0.95;
au_w_gc = 0.2;
au_w_gi = 0.04;
au_w_nm_g = 0.577098;
au_ag_xag_c = 0.489347;
au_alpha_h_y = 0.5;
au_alpha_lfp_u = -0.15;
au_b_xres = 0;
au_beta_dw_c = 0.053;
au_beta_nmk_c = 0.12;
au_beta_nmk_xed = 0.08;
au_ces_alpha = 0.35;
au_ces_gamma_l = -2.37543862686364;
au_ces_sigma = 0.5366;
au_chi_csup = 1;
au_chi_ivag = 1;
au_chi_ivm = 1;
au_chi_ivmcap = 1;
au_chi_wdrcap = 1;
au_chi_xag = 1;
au_chi_xagcap = 1;
au_chi_xdd = 1;
au_chi_xsup = 1;
au_delta_h = 0.00718;
au_delta_k = 0.0134;
au_eta_xag = 1;
au_eta_xm = 1;
au_g_iad_e = 0.0075;
au_g_iad_s = 0.0075;
au_g_qnm = 0.75;
au_g_world = 1.299392424242424;
au_kappa_mqc = 0;
au_kappa_xq = 0.24;
au_lambda_h = 0.1;
au_lambda_iv = 0.2553;
au_m_cnr = 0.583593099397;
au_m_crent = 0.1438065284668316;
au_m_g = 0.310886456482;
au_m_gi = 0.686627188928;
au_m_ib = 0.625309159306;
au_m_ih = 0.766969862411;
au_m_xag = 0.332606961056;
au_m_xoth = 0.6456148135882658;
au_m_xres = 0.176129566508;
au_mn_xres_c = 0.735062;
au_phi_lfp = 0.5;
au_phi_mcapex_dom = 0.625309159306;
au_phi_msub = 1;
au_psi_iv = 0.1978;
au_rho_abs = 0.9;
au_rho_ag = 0.6766;
au_rho_dw = 0.945;
au_rho_h = 0.7;
au_rho_hd = 0.714;
au_rho_lfp = 0.85;
au_rho_nmk = 0.2134;
au_rho_wdrcap = 0.9;
au_rho_ynm = 0.3;
au_rhoh_star = 0.9;
au_s_crent = 0.217552;
au_theta_dem = 0;
au_w_c = 0.55;
au_w_ib = 0.13;
au_w_ib_m = 0.21;
au_w_ih = 0.06;
au_w_m = 0.23;
au_w_m_e = 0.05;
au_w_m_ne = 0.95;
au_w_qn_ag = 0.0213;
au_w_qn_m = 0.118;
au_w_qn_nm = 0.583;
au_w_x = 0.25;
au_w_x_ag_val = 0.040509;
au_yhat_nmdem_const = 0.03231856304552218;
varexo
	AU_EFF_L
	AU_G_GAP
	AU_IAD_E_L
	AU_LSUP_L
	AU_NSUP_L
	AU_PI_M
	AU_POP_L
	AU_QM_TREND
	AU_REST_DEM
	AU_UBAR
	AU_WDR_L
	res_AU_ABS
	res_AU_COE
	res_AU_DLN_PH
	res_AU_EPS_Q
	res_AU_G
	res_AU_G_O
	res_AU_HD_GAP
	res_AU_HH_COR
	res_AU_HH_DIR
	res_AU_HH_OCOR
	res_AU_H_GAP
	res_AU_H_STAR_GAP
	res_AU_I10Y
	res_AU_IAD_L
	res_AU_IBAR
	res_AU_IBAR_US
	res_AU_IB_M
	res_AU_IB_M_O
	res_AU_IB_NM
	res_AU_IB_NM_O
	res_AU_IG
	res_AU_IH
	res_AU_IH_O
	res_AU_IV_STOCK
	res_AU_I_GAP
	res_AU_I_LH
	res_AU_I_US
	res_AU_KB
	res_AU_KB_NM
	res_AU_KH
	res_AU_LFP_GAP
	res_AU_M
	res_AU_M_O
	res_AU_N
	res_AU_NMK_TREND
	res_AU_N_O
	res_AU_PCOM
	res_AU_PCOM_BAR
	res_AU_PIBAR
	res_AU_PIBAR_US
	res_AU_PIW_GAP
	res_AU_PI_GAP
	res_AU_PI_US_GAP
	res_AU_PQ
	res_AU_PQ_O
	res_AU_RKB_GAP
	res_AU_S_GAP
	res_AU_TAU_PROP_GAP
	res_AU_TAU_STAMP_GAP
	res_AU_UC_TREND
	res_AU_USTP_GAP
	res_AU_U_GAP
	res_AU_W
	res_AU_W_O
	res_AU_X
	res_AU_X_O
	res_AU_YER
	res_AU_YHAT_AG_GAP
	res_AU_YHAT_DW_GAP
	res_AU_YHAT_NMK_GAP
	res_AU_YHAT_US
	res_AU_YH_RATIO
	res_AU_YSTAR_NMK_G
	res_AU_Y_GAP
	res_b_dpopbar
	res_b_ibhat
	res_b_ihhat
	res_b_nhat
	res_b_pqhat
	res_c_taupayg
;
@#ifdef InvertModel
    @#if InvertModel
        @#include "model-inversion-setup.inc"
    @#endif
@#endif
model;
	[blockname='',name='pe_ocor']
	pe_ocor =  h_pac_consumption_component1_constant + h_pac_consumption_component1_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component1_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_i_gap']
	pe_i_gap =  h_pac_consumption_component2_constant + h_pac_consumption_component2_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component2_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_pi_gap']
	pe_pi_gap =  h_pac_consumption_component3_constant + h_pac_consumption_component3_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component3_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component3_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component3_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component3_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component3_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component3_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component3_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_yh']
	pe_yh =  h_pac_consumption_component4_constant + h_pac_consumption_component4_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component4_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component4_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component4_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component4_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component4_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component4_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component4_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_c_tau']
	pe_c_tau =  h_pac_consumption_component5_constant + h_pac_consumption_component5_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component5_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component5_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component5_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component5_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component5_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component5_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component5_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component5_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component5_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component5_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component5_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component5_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component5_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component5_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component5_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component5_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='AU_HH_COR']
	diff(log(AU_HH_COR)) =  au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+b3_c*AU_Y_GAP+alpha_c_wb*diff(AU_WB_L(-1))+PE_MCE_AU_HH_COR+res_AU_HH_COR;
	[blockname='',name='AU_HH_OCOR_L', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
	AU_HH_OCOR_L =  res_AU_HH_OCOR+au_consumption_tar_const+au_hh_ypot*log(AU_HH_YPOT(-1));
	[blockname='',name='AU_HH_YPOT']
	AU_HH_YPOT =  exp(AU_YSTAR_L)*(1-phi_fo_w_qn_m*AU_QNM_CYC)-w_nm_g*AU_G;
	[blockname='',name='AU_WB_L']
	AU_WB_L =  log(AU_HH_DIR)-AU_YSTAR_L-au_wb_l_launch;
	[blockname='',name='AU_HH_TARGET', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']
	AU_HH_TARGET =  AU_TAU_PAYG_GAP*au_c_tw_tau+AU_HH_OCOR_L+AU_I_GAP*au_c_tw_i_live+AU_PI_GAP*au_c_tw_pi_live+AU_YH_RATIO*au_c_tw_yh_live+AU_YHAT_NM*au_c_tw_y_live+AU_U_GAP*au_c_tw_u_live;
	[blockname='',name='AU_YH_RATIO', rename='AU_YH_RATIO_tmp->AU_YH_RATIO']
	AU_YH_RATIO =  res_AU_YH_RATIO+a_yh_u*AU_U_GAP(-1)/100+rho_yh_aux*AU_YH_RATIO(-1)+a_yh_y*AU_Y_GAP(-1);
	[blockname='',name='AU_TAU_PAYG_GAP', rename='AU_TAU_PAYG_tmp->AU_TAU_PAYG_GAP']
	AU_TAU_PAYG_GAP =  res_c_taupayg+rho_tau_PAYG*AU_TAU_PAYG_GAP(-1)+AU_Y_GAP(-1)*alpha_tau;
	[blockname='',name='AU_I_GAP']
	AU_I_GAP =  au_taylor_rho*AU_I_GAP(-1)+au_taylor_pi_r*AU_PI_GAP(-1)+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP;
	[blockname='',name='AU_I_GAP_LAG']
	AU_I_GAP_LAG =  AU_I_GAP(-1);
	[blockname='',name='AU_PIBAR']
	AU_PIBAR =  au_lambda_pibar*AU_PIBAR(-1)+(1-au_lambda_pibar)*((1-au_omega_pibar)*au_pi_ss+au_omega_pibar*100*diff(log(AU_PQ(-1))))+res_AU_PIBAR;
	[blockname='',name='AU_PI_GAP']
	AU_PI_GAP =  100*diff(log(AU_PQ))-AU_PIBAR+res_AU_PI_GAP;
	[blockname='',name='pac_expectation_pac_mining']
	pac_expectation_pac_mining =  h_pac_mining_constant + h_pac_mining_var_AU_IB_M_O_lag_1*AU_IB_M_O(-1) + h_pac_mining_var_AU_PCOM_GAP_lag_1*AU_PCOM_GAP(-1) + h_pac_mining_var_AU_PCOM_BAR_lag_1*AU_PCOM_BAR(-1) + h_pac_mining_var_AU_DPCOM_lag_1*AU_DPCOM(-1);
	[blockname='',name='AU_IB_M']
	diff(log(AU_IB_M)) =  au_ecm_pac_mining*(AU_IB_M_O(-1)-log(AU_IB_M(-1)))+au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))+au_ib_m_pcom_sr*diff(AU_PCOM_L)+PE_MCE_AU_IB_M+res_AU_IB_M;
	[blockname='',name='AU_IB_M_O', rename='AU_IB_M_tmp->AU_IB_M_O']
	AU_IB_M_O =  res_AU_IB_M_O+au_mining_tar_const+theta_ibm*AU_PCOM_L+au_ibm_leff*AU_ELS_L;
	[blockname='',name='AU_YHAT_US']
	AU_YHAT_US =  au_lambda_q_us*AU_YHAT_US(-1)+res_AU_YHAT_US;
	[blockname='',name='AU_PCOM_L']
	AU_PCOM_L =  AU_DPCOM+AU_PCOM_L(-1)-au_lambda_pcom*(AU_PCOM_L(-1)-AU_PCOM_BAR(-1));
	[blockname='',name='AU_PCOM_BAR']
	AU_PCOM_BAR =  AU_PCOM_BAR(-1)+res_AU_PCOM_BAR;
	[blockname='',name='AU_DPCOM']
	AU_DPCOM =  AU_DPCOM(-1)*au_rho_pcom+AU_YHAT_US*au_b_us_pcom/100+res_AU_PCOM;
	[blockname='',name='AU_PCOM_GAP', rename='AU_PCOM_GAP_tmp->AU_PCOM_GAP']
	AU_PCOM_GAP =  AU_PCOM_L-AU_PCOM_BAR;
	[blockname='',name='AU_DLN_KM']
	AU_DLN_KM =  (1-au_delta_k_m-au_g_y/100)*AU_DLN_KM(-1)+(au_delta_k_m+au_g_y/100)*(diff(log(AU_IB_M))-au_g_y/100);
	[blockname='',name='AU_DLN_KM_L1']
	AU_DLN_KM_L1 =  AU_DLN_KM(-1);
	[blockname='',name='AU_DLN_KM_L2']
	AU_DLN_KM_L2 =  AU_DLN_KM_L1(-1);
	[blockname='',name='AU_DLN_KM_L3']
	AU_DLN_KM_L3 =  AU_DLN_KM_L2(-1);
	[blockname='',name='AU_DLN_KM_L4']
	AU_DLN_KM_L4 =  AU_DLN_KM_L3(-1);
	[blockname='',name='AU_DLN_KM_L5']
	AU_DLN_KM_L5 =  AU_DLN_KM_L4(-1);
	[blockname='',name='AU_DLN_KM_L6']
	AU_DLN_KM_L6 =  AU_DLN_KM_L5(-1);
	[blockname='',name='AU_DLN_KM_L7']
	AU_DLN_KM_L7 =  AU_DLN_KM_L6(-1);
	[blockname='',name='AU_DLN_KM_L8']
	AU_DLN_KM_L8 =  AU_DLN_KM_L7(-1);
	[blockname='',name='AU_DLN_KM_L9']
	AU_DLN_KM_L9 =  AU_DLN_KM_L8(-1);
	[blockname='',name='AU_DLN_KM_L10']
	AU_DLN_KM_L10 =  AU_DLN_KM_L9(-1);
	[blockname='',name='AU_DLN_KM_L11']
	AU_DLN_KM_L11 =  AU_DLN_KM_L10(-1);
	[blockname='',name='AU_DLN_KM_L12']
	AU_DLN_KM_L12 =  AU_DLN_KM_L11(-1);
	[blockname='',name='AU_DLN_KM_L13']
	AU_DLN_KM_L13 =  AU_DLN_KM_L12(-1);
	[blockname='',name='AU_DLN_KM_L14']
	AU_DLN_KM_L14 =  AU_DLN_KM_L13(-1);
	[blockname='',name='AU_DLN_KM_L15']
	AU_DLN_KM_L15 =  AU_DLN_KM_L14(-1);
	[blockname='',name='AU_QNM_CYC']
	AU_QNM_CYC =  AU_QNM_CYC(-1)+au_kappa_qk_m*(AU_DLN_KM_L3(-1)*au_w_ttb4+AU_DLN_KM_L4(-1)*au_w_ttb5+AU_DLN_KM_L5(-1)*au_w_ttb6+AU_DLN_KM_L6(-1)*au_w_ttb7+AU_DLN_KM_L7(-1)*au_w_ttb8+AU_DLN_KM_L8(-1)*au_w_ttb9+AU_DLN_KM_L9(-1)*au_w_ttb10+AU_DLN_KM_L10(-1)*au_w_ttb11+AU_DLN_KM_L11(-1)*au_w_ttb12+AU_DLN_KM_L12(-1)*au_w_ttb13+AU_DLN_KM_L13(-1)*au_w_ttb14+AU_DLN_KM_L14(-1)*au_w_ttb15+au_w_ttb16*AU_DLN_KM_L15(-1));
	[blockname='',name='pe_ibnm_o']
	pe_ibnm_o =  h_pac_binv_component1_constant + h_pac_binv_component1_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component1_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1) + h_pac_binv_component1_var_AU_IB_NM_HAT_lag_1*AU_IB_NM_HAT(-1) + h_pac_binv_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_binv_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_binv_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_binv_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_binv_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_binv_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_binv_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_binv_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_binv_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_binv_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_binv_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_binv_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_ibhat']
	pe_ibhat =  h_pac_binv_component2_constant + h_pac_binv_component2_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component2_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1) + h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*AU_IB_NM_HAT(-1) + h_pac_binv_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_binv_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_binv_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_binv_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_binv_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_binv_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_binv_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_binv_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_binv_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_binv_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_binv_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_binv_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='AU_IB_NM']
	diff(log(AU_IB_NM)) =  au_ecm_pac_binv*(AU_IB_NM_TARGET(-1)-log(AU_IB_NM(-1)))+diff(log(AU_IB_NM(-1)))*au_ib_nm_pac_L1+au_ib_nm_pac_L2*AU_DLN_IB1(-1)+au_binv_ygap*diff(AU_YHAT_NM_DEM(-1))+au_binv_kacc*AU_Q_GAP(-1)+PE_MCE_AU_IB_NM+res_AU_IB_NM;
	[blockname='',name='AU_IB_NM_O', rename='AU_IB_NM_tmp->AU_IB_NM_O']
	AU_IB_NM_O =  res_AU_IB_NM_O+au_binv_tar_const+au_binv_scale*AU_ELS_L(-1);
	[blockname='',name='AU_IB_NM_TARGET', rename='AU_IB_NM_TARGET_tmp->AU_IB_NM_TARGET']
	AU_IB_NM_TARGET =  AU_IB_NM_O+AU_RKB_GAP*sigma_nm_w;
	[blockname='',name='AU_DLN_IB1']
	AU_DLN_IB1 =  diff(log(AU_IB_NM(-1)));
	[blockname='',name='AU_Q_GAP']
	AU_Q_GAP =  AU_ELS_L-AU_RKB_GAP*au_theta_kq/au_uc_k_ss-log(AU_KB)-au_q_gap_launch;
	[blockname='',name='AU_IB_NM_HAT']
	AU_IB_NM_HAT =  rho_ib_aux_w*AU_IB_NM_HAT(-1)+(1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)+res_b_ibhat;
	[blockname='',name='AU_I10Y_GAP']
	AU_I10Y_GAP =  (1/40)*(AU_I_GAP+AU_I_GAP(+1)+AU_I_GAP(+2)+AU_I_GAP(+3)+AU_I_GAP(+4)+AU_I_GAP(+5)+AU_I_GAP(+6)+AU_I_GAP(+7)+AU_I_GAP(+8)+AU_I_GAP(+9)+AU_I_GAP(+10)+AU_I_GAP(+11)+AU_I_GAP(+12)+AU_I_GAP(+13)+AU_I_GAP(+14)+AU_I_GAP(+15)+AU_I_GAP(+16)+AU_I_GAP(+17)+AU_I_GAP(+18)+AU_I_GAP(+19)+AU_I_GAP(+20)+AU_I_GAP(+21)+AU_I_GAP(+22)+AU_I_GAP(+23)+AU_I_GAP(+24)+AU_I_GAP(+25)+AU_I_GAP(+26)+AU_I_GAP(+27)+AU_I_GAP(+28)+AU_I_GAP(+29)+AU_I_GAP(+30)+AU_I_GAP(+31)+AU_I_GAP(+32)+AU_I_GAP(+33)+AU_I_GAP(+34)+AU_I_GAP(+35)+AU_I_GAP(+36)+AU_I_GAP(+37)+AU_I_GAP(+38)+AU_I_GAP(+39))+res_AU_I10Y;
	[blockname='',name='AU_S_GAP']
	AU_S_GAP =  au_s_rho*AU_S_GAP(-1)-AU_I10Y_GAP*au_s_uip-au_s_tot*(AU_PCOM_L-AU_PCOM_BAR)+au_s_pi*AU_PI_GAP-au_s_pi*AU_PI_US_GAP+res_AU_S_GAP;
	[blockname='',name='AU_S_GAP_LAG']
	AU_S_GAP_LAG =  AU_S_GAP(-1);
	[blockname='',name='AU_RKB_GAP']
	AU_RKB_GAP =  AU_I10Y_GAP*au_rkb_i10y+au_rkb_ar_L1*AU_RKB_GAP(-1)-au_rkb_fisher*(AU_PIBAR-au_pi_ss)+res_AU_RKB_GAP;
	[blockname='',name='AU_PIBAR_US']
	AU_PIBAR_US =  au_lam_pibarus*AU_PIBAR_US(-1)+(1-au_lam_pibarus)*au_piss_us+res_AU_PIBAR_US;
	[blockname='',name='AU_IBAR']
	AU_IBAR =  au_lam_ibar_dom*AU_IBAR(-1)+(1-au_lam_ibar_dom)*au_iss_dom+res_AU_IBAR;
	[blockname='',name='AU_IBAR_US']
	AU_IBAR_US =  au_lam_ibarus*AU_IBAR_US(-1)+(1-au_lam_ibarus)*au_iss_us+res_AU_IBAR_US;
	[blockname='',name='AU_USTP_GAP']
	AU_USTP_GAP =  au_rho_ustp*AU_USTP_GAP(-1)+res_AU_USTP_GAP;
	[blockname='',name='AU_PI_US_GAP']
	AU_PI_US_GAP =  au_lambda_pi_us*AU_PI_US_GAP(-1)+au_kappa_pi_us*AU_YHAT_US(-1)/100+res_AU_PI_US_GAP;
	[blockname='',name='AU_PI_US']
	AU_PI_US =  AU_PI_US_GAP+AU_PIBAR_US;
	[blockname='',name='AU_I_US']
	AU_I_US =  AU_IBAR_US+AU_PI_US_GAP(-1)*au_alpha_i_us+AU_YHAT_US(-1)/100*au_beta_i_us+res_AU_I_US;
	[blockname='',name='AU_S_BAR']
	AU_S_BAR =  AU_PCOM_BAR*(-au_theta_rer_com)*100;
	[blockname='',name='AU_I_AU']
	AU_I_AU =  AU_I_GAP+AU_IBAR;
	[blockname='',name='AU_I_LH']
	AU_I_LH =  au_rho_lh*AU_I_LH(-1)+(1-au_rho_lh)*(AU_I_AU*au_omega_lh+au_spread_lh)+res_AU_I_LH;
	[blockname='',name='pe_ih_o']
	pe_ih_o =  h_pac_ih_component1_constant + h_pac_ih_component1_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component1_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1) + h_pac_ih_component1_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1) + h_pac_ih_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_ih_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_ih_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_ih_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_ih_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_ih_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_ih_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_ih_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_ih_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_ih_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_ih_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_ih_hat']
	pe_ih_hat =  h_pac_ih_component2_constant + h_pac_ih_component2_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component2_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1) + h_pac_ih_component2_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1) + h_pac_ih_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_ih_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_ih_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_ih_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_ih_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_ih_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_ih_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_ih_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_ih_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_ih_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='AU_IH']
	diff(log(AU_IH)) =  au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+au_ih_pac_L1*diff(log(AU_IH(-1)))+au_ih_ygap_sr*diff(AU_Y_GAP)+au_ih_pop*diff(AU_POP_L)+au_ih_dy*diff(log(AU_YER))+au_ih_ceg*AU_DLN_PH(-1)+PE_MCE_AU_IH+res_AU_IH;
	[blockname='',name='AU_IH_O', rename='AU_IH_tmp->AU_IH_O']
	AU_IH_O =  res_AU_IH_O+au_dwl_tar_const+au_dwl_scale*AU_ELS_L(-1);
	[blockname='',name='AU_IH_TARGET', rename='AU_IH_TARGET_tmp->AU_IH_TARGET']
	AU_IH_TARGET =  AU_IH_O+au_ih_uc*AU_UC_H_GAP+AU_HD_GAP*a_ih_hd_w+au_ih_ph*AU_PH_GAP;
	[blockname='',name='AU_IH_HAT']
	AU_IH_HAT =  au_ih_hat_rho*AU_IH_HAT(-1)+(bc_w_qn_m*AU_QM_GAP(-1)+AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)+bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)+bc_w_qn_dw*AU_YHAT_DW_GAP(-1))*au_ih_hat_y+AU_I_GAP(-1)*au_ih_hat_i+AU_PI_GAP(-1)*au_ih_hat_pi+res_b_ihhat;
	[blockname='',name='AU_TAU_PROP_GAP']
	AU_TAU_PROP_GAP =  au_rho_tau_prop*AU_TAU_PROP_GAP(-1)+res_AU_TAU_PROP_GAP;
	[blockname='',name='AU_TAU_STAMP_GAP']
	AU_TAU_STAMP_GAP =  au_rho_tau_stamp*AU_TAU_STAMP_GAP(-1)+res_AU_TAU_STAMP_GAP;
	[blockname='',name='AU_UC_TREND']
	AU_UC_TREND =  au_rho_uc_tr*AU_UC_TREND(-1)+(1-au_rho_uc_tr)*(AU_I_GAP(-1)-AU_PI_GAP(-1))/100+res_AU_UC_TREND;
	[blockname='',name='AU_PH_EQ']
	AU_PH_EQ =  AU_UC_TREND(-1)*(-au_theta_uc)-AU_TAU_STAMP_GAP(-1)*au_theta_stamp;
	[blockname='',name='AU_DLN_PH']
	AU_DLN_PH =  AU_DLN_PH(-1)*au_rho_ph+au_alpha_ph_y*AU_Y_GAP(-1)+(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r-au_lambda_ph*(AU_PH_GAP(-1)-AU_PH_EQ(-1))+AU_HD_GAP(-1)*au_alpha_ph_hd+res_AU_DLN_PH;
	[blockname='',name='AU_PH_GAP']
	AU_PH_GAP =  AU_DLN_PH+AU_PH_GAP(-1);
	[blockname='',name='AU_UC_H_GAP']
	AU_UC_H_GAP =  AU_TAU_PROP_GAP+(AU_I_LH-au_lh_anchor)/100-AU_PI_GAP/100-AU_DLN_PH(-1)*au_c_eg_h;
	[blockname='',name='pe_n_o']
	pe_n_o =  h_pac_n_component1_constant + h_pac_n_component1_var_AUX_DIFF_10_lag_1*diff(AU_N_O(-1)) + h_pac_n_component1_var_AU_N_HAT_lag_1*AU_N_HAT(-1) + h_pac_n_component1_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1) + h_pac_n_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_n_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_n_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_n_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_n_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_n_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_n_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_n_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_n_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_n_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_n_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_n_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_n_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_n_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_n_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_n_hat']
	pe_n_hat =  h_pac_n_component2_constant + h_pac_n_component2_var_AUX_DIFF_10_lag_1*diff(AU_N_O(-1)) + h_pac_n_component2_var_AU_N_HAT_lag_1*AU_N_HAT(-1) + h_pac_n_component2_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1) + h_pac_n_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_n_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_n_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_n_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_n_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_n_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_n_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_n_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_n_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_n_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_n_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_n_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_n_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_n_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_n_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='AU_N']
	diff(log(AU_N)) =  au_ecm_pac_n*(AU_N_TARGET(-1)-log(AU_N(-1)))+diff(log(AU_N(-1)))*au_n_pac_L1+AU_DLN_N2*au_n_pac_L2+au_n_pac_L3*AU_DLN_N2(-1)+au_n_ygap_sr*AU_YHAT_NM_DEM+au_n_dy*diff(log(AU_YER))+PE_MCE_AU_N+res_AU_N;
	[blockname='',name='AU_N_O', rename='AU_N_tmp->AU_N_O']
	AU_N_O =  res_AU_N_O+au_emp_tar_const+au_emp_scale*AU_NSTAR_L(-1);
	[blockname='',name='AU_N_TARGET']
	AU_N_TARGET =  AU_N_O+AU_N_HAT*au_n_hat_w;
	[blockname='',name='AU_DLN_N1']
	AU_DLN_N1 =  diff(log(AU_N(-1)));
	[blockname='',name='AU_DLN_N2']
	AU_DLN_N2 =  AU_DLN_N1(-1);
	[blockname='',name='AU_N_HAT']
	AU_N_HAT =  au_n_hat_rho*AU_N_HAT(-1)+AU_YHAT_NM(-1)*au_n_hat_y+au_n_hat_pop*AU_DPOP_BAR(-1)+res_b_nhat;
	[blockname='',name='AU_DPOP_BAR']
	AU_DPOP_BAR =  AU_DPOP_BAR(-1)*au_n_dpop_rho+res_b_dpopbar;
	[blockname='',name='pe_pq_o']
	pe_pq_o =  h_pac_pq_component1_constant + h_pac_pq_component1_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component1_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component1_var_AU_PQ_HAT_lag_1*AU_PQ_HAT(-1) + h_pac_pq_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_pq_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_pq_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_pq_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_pq_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_pq_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_pq_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_pq_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_pq_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_pq_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_pq_hat']
	pe_pq_hat =  h_pac_pq_component2_constant + h_pac_pq_component2_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component2_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component2_var_AU_PQ_HAT_lag_1*AU_PQ_HAT(-1) + h_pac_pq_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_pq_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_pq_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_pq_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_pq_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_pq_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_pq_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_pq_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_pq_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='AU_PQ']
	diff(log(AU_PQ)) =  au_ecm_pac_pq*(AU_PQ_TARGET(-1)-log(AU_PQ(-1)))+au_pq_pac_L1*diff(log(AU_PQ(-1)))+au_pq_ulc_sr*diff(log(AU_COE/AU_YER))-AU_PIBAR*au_pq_ulc_sr/100+au_pq_ygap_sr*AU_YHAT_NM_DEM+au_pq_uck_sr*diff(AU_RKB_GAP)+PE_MCE_AU_PQ+res_AU_PQ;
	[blockname='',name='AU_PQ_O', rename='AU_PQ_tmp->AU_PQ_O']
	AU_PQ_O =  res_AU_PQ_O+au_price_tar_const+au_pq_ulc*(log(AU_W(-1))-AU_PROD_TR(-1));
	[blockname='',name='AU_PQ_TARGET']
	AU_PQ_TARGET =  AU_PQ_O+AU_PQ_HAT*au_pq_hat_tw;
	[blockname='',name='AU_PIW_GAP', rename='AU_PIW_tmp->AU_PIW_GAP']
	AU_PIW_GAP =  res_AU_PIW_GAP+100*(diff(log(AU_W))-diff(AU_PROD_TR))-AU_PIBAR;
	[blockname='',name='AU_PQ_HAT']
	AU_PQ_HAT =  au_pq_hat_rho*AU_PQ_HAT(-1)+AU_YHAT_NM(-1)*au_pq_hat_y+AU_I_GAP(-1)*au_pq_hat_i+AU_PI_GAP(-1)*au_pq_hat_pi+AU_U_GAP(-1)/100*au_pq_hat_u+AU_PIW_GAP(-1)*au_pq_hat_w+res_b_pqhat;
	[blockname='',name='AU_PIQ_PHIL_REP']
	AU_PIQ_PHIL_REP =  au_lambda_yed*AU_PIQ_PHIL_REP(-1)+AU_PIBAR*(1-au_lambda_yed)+au_theta_yed*AU_Y_GAP(-1)+AU_PIW_GAP(-1)*au_gamma_yed_w;
	[blockname='',name='AU_W']
	diff(log(AU_W)) =  au_w_pac_L1*diff(log(AU_W(-1)))+au_w_anchor*AU_PIBAR/100+au_w_prod_sr*diff(AU_PROD_TR)+au_w_slack*AU_U_GAP(-1)-au_w_rw_gap*diff(AU_RW_L(-1))-AU_RW_L(-1)*au_ecm_pac_w+res_AU_W;
	[blockname='',name='AU_RW_L']
	AU_RW_L =  log(AU_W)-log(AU_PQ)-AU_PROD_TR-au_wage_tar_const;
	[blockname='',name='AU_W_O', rename='AU_W_tmp->AU_W_O']
	AU_W_O =  res_AU_W_O+au_wage_tar_const+au_w_hom*log(AU_PQ(-1))+au_w_prod_tr*AU_PROD_TR(-1);
	[blockname='',name='AU_X']
	diff(log(AU_X)) =  au_g_x/100+au_ecm_pac_x*(AU_X_O(-1)-log(AU_X(-1)))+au_x_pac_L1*(diff(log(AU_X(-1)))-au_g_x/100)+au_x_us*AU_YHAT_US/100+au_x_fx*AU_S_GAP/100+au_x_qm_sr*diff(AU_QM_GAP)-AU_XDD*au_x_xdd+res_AU_X;
	[blockname='',name='AU_X_O', rename='AU_X_tmp->AU_X_O']
	AU_X_O =  res_AU_X_O+au_exp_tar_const+au_x_wdr_eff*AU_WDR_L+au_w_x_res*(AU_QNM_CYC+AU_QM_TREND)+AU_S_GAP*gamma_x_w;
	[blockname='',name='AU_IB']
	AU_IB =  AU_IB_M+AU_IB_NM;
	[blockname='',name='AU_QM_GAP']
	AU_QM_GAP =  au_rho_qm*AU_QM_GAP(-1)+au_psi_qm*(AU_PCOM_L-AU_PCOM_BAR)+au_psi_qm_wd*AU_YHAT_US(-1)/100;
	[blockname='',name='AU_XDD']
	AU_XDD =  au_xdd_c*(diff(log(AU_HH_COR))-au_g_c/100)+au_xdd_ib*(diff(log(AU_IB))-au_g_ib/100)+au_xdd_ih*(diff(log(AU_IH))-au_g_ih/100)+au_xdd_g*(diff(log(AU_G))-au_g_g/100)+au_xdd_x*(diff(log(AU_X))-au_g_x/100);
	[blockname='',name='AU_M']
	diff(log(AU_M)) =  au_g_m/100+au_ecm_pac_m*(AU_M_O(-1)-log(AU_M(-1)))+au_m_pac_L1*(diff(log(AU_M(-1)))-au_g_m/100)+diff(AU_IAD_L)-au_g_iad+res_AU_M;
	[blockname='',name='AU_M_O', rename='AU_M_tmp->AU_M_O']
	AU_M_O =  res_AU_M_O+au_imp_tar_const+AU_IAD_L*au_m_abs+gamma_m_w*AU_S_GAP+chi_m_cyc_w*AU_YHAT_NM_DEM(-1);
	[blockname='',name='AU_IAD_L']
	AU_IAD_L =  w_iad_c*log(AU_HH_COR)+w_iad_ibnm*log(AU_IB_NM)+w_iad_ibm*log(AU_IB_M)+w_iad_ih*log(AU_IH)+w_iad_g*log(AU_G)+w_iad_x*log(AU_X)+w_iad_ig*log(AU_IG)+res_AU_IAD_L;
	[blockname='',name='AU_G']
	diff(log(AU_G)) =  au_g_g/100+au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*(diff(log(AU_G(-1)))-au_g_g/100)+res_AU_G;
	[blockname='',name='AU_G_O', rename='AU_G_tmp->AU_G_O']
	AU_G_O =  res_AU_G_O+au_fisc_tar_const+au_g_share*AU_QN_GC_TARGET(-1);
	[blockname='',name='AU_QN_G_TARGET']
	AU_QN_G_TARGET =  AU_QN_G_TARGET(-1)+diff(AU_YSTAR_L)+(au_g_g-au_g_y)/100;
	[blockname='',name='AU_IG']
	diff(log(AU_IG)) =  au_g_g/100+au_rho_ig*(diff(log(AU_IG(-1)))-au_g_g/100)+au_b_ig*(AU_QN_G_TARGET(-1)+au_ig_tar_const-log(AU_IG(-1)))+res_AU_IG;
	[blockname='',name='AU_K_G_G']
	AU_K_G_G =  (1-au_delta_k_g-au_g_y/100)*AU_K_G_G(-1)+(au_delta_k_g+au_g_y/100)*(diff(log(AU_IG))-au_g_g/100);
	[blockname='',name='AU_K_G_L']
	AU_K_G_L =  au_g_y/100+AU_K_G_G+AU_K_G_L(-1);
	[blockname='',name='AU_NMK_TREND']
	AU_NMK_TREND =  au_rho_nt*AU_NMK_TREND(-1)+res_AU_NMK_TREND;
	[blockname='',name='AU_YSTAR_NMK_G']
	AU_YSTAR_NMK_G =  AU_NMK_TREND+au_g_y/100+AU_K_G_G(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(diff(AU_YSTAR_L(-1))-au_g_y/100)+res_AU_YSTAR_NMK_G;
	[blockname='',name='AU_QN_G_L']
	AU_QN_G_L =  AU_QN_G_L(-1)+au_w_gc*au_w_nm_g*(diff(log(AU_G))-au_g_g/100)+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_n_gi;
	[blockname='',name='AU_QN_GC_TARGET']
	AU_QN_GC_TARGET =  (au_g_g-au_g_y)/100+AU_QN_GC_TARGET(-1)+AU_YSTAR_NMK_G*au_chi_gnmk+diff(AU_YSTAR_L)*(1-au_chi_gnmk);
	[blockname='',name='AU_KB']
	AU_KB =  (1-au_delta_k)*AU_KB(-1)+AU_IB_M+AU_IB_NM+res_AU_KB;
	[blockname='',name='AU_KH']
	AU_KH =  (1-au_delta_h)*AU_KH(-1)+AU_IH+res_AU_KH;
	[blockname='',name='AU_K']
	AU_K =  AU_KB+AU_KH;
	[blockname='',name='AU_NSTAR_L']
	AU_NSTAR_L =  AU_NSUP_L+log(1-AU_UBAR/100);
	[blockname='',name='AU_ELS_L']
	AU_ELS_L =  log(1-AU_UBAR/100)+AU_EFF_L+AU_LSUP_L;
	[blockname='',name='AU_YSTAR_L']
	AU_YSTAR_L =  AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_K)-AU_ELS_L))+1-au_ces_alpha);
	[blockname='',name='AU_PROD_TR']
	AU_PROD_TR =  AU_YSTAR_L-AU_NSTAR_L;
	[blockname='',name='AU_U_GAP']
	AU_U_GAP =  100*(au_phi_lfp*AU_LFP_GAP-AU_N_LEVEL)+res_AU_U_GAP;
	[blockname='',name='AU_U']
	AU_U =  AU_UBAR+AU_U_GAP;
	[blockname='',name='AU_HD_GAP']
	AU_HD_GAP =  au_rho_hd*AU_HD_GAP(-1)+diff(AU_POP_L-log(AU_KH))+res_AU_HD_GAP;
	[blockname='',name='AU_KB_NM']
	AU_KB_NM =  AU_IB_NM+(1-au_delta_k)*AU_KB_NM(-1)+res_AU_KB_NM;
	[blockname='',name='AU_WDR_DD']
	AU_WDR_DD =  AU_WDR_DD(-1)+diff(AU_WDR_L)-au_g_world/100;
	[blockname='',name='AU_WDR_CAP']
	AU_WDR_CAP =  au_rho_wdrcap*AU_WDR_CAP(-1)+AU_WDR_DD*(1-au_rho_wdrcap);
	[blockname='',name='AU_QN_NM_L']
	AU_QN_NM_L =  AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-AU_ELS_L)))+au_kappa_xq*(AU_WDR_DD*(1-au_chi_wdrcap)+AU_WDR_CAP*au_chi_wdrcap);
	[blockname='',name='AU_K_DW_G']
	AU_K_DW_G =  (1-au_delta_h-au_g_y/100)*AU_K_DW_G(-1)+(au_delta_h+au_g_y/100)*(diff(log(AU_IH))-au_g_ih/100);
	[blockname='',name='AU_K_DW_USE']
	AU_K_DW_USE =  AU_K_DW_G+au_chi_csup*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1));
	[blockname='',name='AU_X_RES_USE']
	AU_X_RES_USE =  au_eta_xm*diff(AU_QNM_CYC)+au_b_xres*AU_S_GAP/100+au_eta_xm*au_chi_xsup*diff(AU_QM_GAP)-au_chi_xdd*AU_XDD/(au_mn_xres_c*au_w_x*au_w_x_res);
	[blockname='',name='AU_YHAT_AG_GAP']
	AU_YHAT_AG_GAP =  au_rho_ag*AU_YHAT_AG_GAP(-1)+res_AU_YHAT_AG_GAP;
	[blockname='',name='AU_X_AG_CAP']
	AU_X_AG_CAP =  au_eta_xag*diff(AU_ELS_L);
	[blockname='',name='AU_X_AG_USE']
	AU_X_AG_USE =  AU_X_AG_CAP*au_chi_xagcap+au_eta_xag*au_chi_xag*(AU_YHAT_AG_GAP-AU_YHAT_AG_GAP(-1));
	[blockname='',name='AU_IAD']
	AU_IAD =  diff(AU_IAD_L)-au_g_iad_s;
	[blockname='',name='AU_IAD_E']
	AU_IAD_E =  diff(AU_IAD_E_L)-au_g_iad_e;
	[blockname='',name='AU_Q_NM_DEM_L']
	AU_Q_NM_DEM_L =  AU_Q_NM_DEM_L(-1)+au_w_c*(au_m_cnr*(diff(log(AU_HH_COR))-au_g_c/100)+AU_K_DW_USE*au_s_crent*(au_m_crent-au_m_cnr))+au_w_ib*au_m_ib*(diff(log(AU_IB))-au_g_ib/100-au_w_ib_m*diff(log(AU_IB_M)))+diff(log(AU_IB_M))*au_w_ib_m*au_w_ib*au_phi_mcapex_dom+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih*au_m_ih+au_w_gc*au_m_g*(diff(log(AU_G))-au_g_g/100)+au_w_gi*au_m_gi*(diff(log(AU_IG))-au_g_g/100)+au_w_x*(au_m_xoth*(diff(log(AU_X))-au_g_x/100)+AU_X_RES_USE*au_w_x_res*(au_m_xres-au_m_xoth)+AU_X_AG_USE*au_w_x_ag_val*(au_m_xag-au_m_xoth))-au_phi_msub*au_w_m*(diff(log(AU_M))-au_g_m/100-(AU_IAD*au_w_m_ne+AU_IAD_E*au_w_m_e))-au_theta_dem*AU_YHAT_NM_DEM(-1)+au_w_qn_nm*au_g_qnm/100;
	[blockname='',name='AU_QNM_ABS']
	AU_QNM_ABS =  au_rho_abs*AU_QNM_ABS(-1)+AU_QNM_CYC*(1-au_rho_abs);
	[blockname='',name='AU_YHAT_NM_DEM']
	AU_YHAT_NM_DEM =  AU_Q_NM_DEM_L+au_yhat_nmdem_const-AU_QN_NM_L*au_w_qn_nm-AU_QNM_ABS*au_kappa_mqc+au_w_qn_nm*AU_EPS_Q;
	[blockname='',name='AU_YHAT_NMK_GAP']
	AU_YHAT_NMK_GAP =  au_rho_nmk*AU_YHAT_NMK_GAP(-1)+au_beta_nmk_xed*AU_YHAT_US/100+AU_YHAT_NM_DEM(-1)*au_beta_nmk_c+res_AU_YHAT_NMK_GAP;
	[blockname='',name='AU_YHAT_DW_GAP']
	AU_YHAT_DW_GAP =  AU_YHAT_DW_GAP(-1)*au_rho_dw+AU_YHAT_NM_DEM(-1)*au_beta_dw_c+res_AU_YHAT_DW_GAP;
	[blockname='',name='AU_IV_STOCK']
	AU_IV_STOCK =  (1-au_lambda_iv)*AU_IV_STOCK(-1)+AU_Y_GAP(-1)*au_psi_iv+res_AU_IV_STOCK;
	[blockname='',name='AU_IV_GAP']
	AU_IV_GAP =  AU_IV_STOCK-AU_IV_STOCK(-1);
	[blockname='',name='AU_IV_AG']
	AU_IV_AG =  AU_YHAT_AG_GAP*au_chi_ivag*(au_w_qn_ag-au_w_x_ag_val*au_w_x*au_eta_xag*au_chi_xag*au_ag_xag_c);
	[blockname='',name='AU_IV_M']
	AU_IV_M =  AU_QM_GAP*au_chi_ivm*(au_w_qn_m-au_mn_xres_c*au_w_x_res*au_eta_xm*au_chi_xsup*au_w_x)+AU_QNM_CYC*(au_w_qn_m-au_mn_xres_c*au_w_x_res*au_eta_xm*au_chi_xsup*au_w_x)*au_chi_ivmcap;
	[blockname='',name='AU_YHAT_DOM']
	AU_YHAT_DOM =  au_w_c*(diff(log(AU_HH_COR))-au_g_c/100)+au_w_ib*(diff(log(AU_IB))-au_g_ib/100)+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih+(diff(log(AU_G))-au_g_g/100)*au_w_gc*(1-au_w_nm_g)+au_w_gi*(diff(log(AU_IG))-au_g_g/100)+au_w_x*(diff(log(AU_X))-au_g_x/100)-au_w_m*(diff(log(AU_M))-au_g_m/100)+AU_IV_GAP-AU_IV_GAP(-1)+AU_IV_AG-AU_IV_AG(-1)+AU_IV_M-AU_IV_M(-1);
	[blockname='',name='AU_YHAT_NM']
	AU_YHAT_NM =  au_rho_ynm*AU_YHAT_NM(-1)+AU_EPS_Q+AU_YHAT_DOM-diff(log(AU_IB_M))*au_w_ib*au_w_ib_m;
	[blockname='',name='AU_EPS_Q']
	AU_EPS_Q =  res_AU_EPS_Q;
	[blockname='',name='AU_N_LEVEL']
	AU_N_LEVEL =  log(AU_N)-AU_NSTAR_L;
	[blockname='',name='AU_LFP_GAP']
	AU_LFP_GAP =  au_rho_lfp*AU_LFP_GAP(-1)+au_alpha_lfp_u*AU_U_GAP(-1)/100+res_AU_LFP_GAP;
	[blockname='',name='AU_H_GAP']
	AU_H_GAP =  au_rho_h*AU_H_GAP(-1)+au_alpha_h_y*AU_Y_GAP(-1)-au_lambda_h*(AU_H_GAP(-1)-AU_H_STAR_GAP(-1))+res_AU_H_GAP;
	[blockname='',name='AU_H_STAR_GAP']
	AU_H_STAR_GAP =  AU_H_STAR_GAP(-1)*au_rhoh_star+res_AU_H_STAR_GAP;
	[blockname='',name='AU_YER', type='longrun']
	AU_YER =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_REST_DEM + res_AU_YER;
	[blockname='',name='AU_ABS', type='longrun']
	AU_ABS =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_G + AU_REST_DEM + res_AU_ABS;
	[blockname='',name='AU_Y_GAP', type='longrun']
	AU_Y_GAP =  log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;
	[blockname='',name='AU_COE', type='longrun']
	AU_COE =  AU_W * AU_N + res_AU_COE;
	[blockname='',name='AU_HH_DIR', type='longrun']
	AU_HH_DIR =  AU_COE / AU_PQ + res_AU_HH_DIR;
	[blockname='',name='PE_MCE_AU_HH_COR']
	PE_MCE_AU_HH_COR =  (1-au_ecm_pac_consumption)*0.98*PE_MCE_AU_HH_COR(+1) + au_ecm_pac_consumption*(AU_HH_TARGET - AU_HH_TARGET(-1));

	[blockname='',name='PE_MCE_AU_IB_M']
	PE_MCE_AU_IB_M =  (1-au_ecm_pac_mining)*0.98*PE_MCE_AU_IB_M(+1) + au_ecm_pac_mining*(AU_IB_M_O - AU_IB_M_O(-1));

	[blockname='',name='PE_MCE_AU_IB_NM']
	PE_MCE_AU_IB_NM =  (1-au_ecm_pac_binv)*0.98*PE_MCE_AU_IB_NM(+1) + au_ecm_pac_binv*(AU_IB_NM_TARGET - AU_IB_NM_TARGET(-1));

	[blockname='',name='PE_MCE_AU_IH']
	PE_MCE_AU_IH =  (1-au_ecm_pac_ih)*0.98*PE_MCE_AU_IH(+1) + au_ecm_pac_ih*(AU_IH_TARGET - AU_IH_TARGET(-1));

	[blockname='',name='PE_MCE_AU_N']
	PE_MCE_AU_N =  (1-au_ecm_pac_n)*0.98*PE_MCE_AU_N(+1) + au_ecm_pac_n*(AU_N_TARGET - AU_N_TARGET(-1));

	[blockname='',name='PE_MCE_AU_PQ']
	PE_MCE_AU_PQ =  (1-au_ecm_pac_pq)*0.98*PE_MCE_AU_PQ(+1) + au_ecm_pac_pq*(AU_PQ_TARGET - AU_PQ_TARGET(-1));

end;

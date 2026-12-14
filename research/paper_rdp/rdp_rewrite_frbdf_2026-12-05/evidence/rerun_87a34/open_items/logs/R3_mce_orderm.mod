// --+ options: stochastic,json=compute +--
var
	PE_MCE_AU_HH_COR
	PE_MCE_AU_IB_M
	PE_MCE_AU_IB_NM
	PE_MCE_AU_IH
	PE_MCE_AU_L_MKT
	PE_MCE_AU_PQ_NM
	DT_MCE_AU_HH_COR
	DT_MCE_AU_IB_M
	DT_MCE_AU_IB_NM
	DT_MCE_AU_IH
	DT_MCE_AU_L_MKT
	DT_MCE_AU_PQ_NM
	AU_PIE_DW
	AU_PV_ANCHOR_UIP
	AU_PV_ANCHOR_U
	AU_GSC
	AU_S_PREM
	AU_PV_FRB
	AU_PDS
	AU_FEERW_L
	AU_I_SYS
	AU_PV_PID
	AU_RUX
	AU_SPR
	AU_SEI_L
	AU_NFD_L
	AU_YHD
	AU_S_AGS
	AU_IV_AGS
	AU_HH_YNP
	AU_HH_IFT
	AU_HH_RL
	AU_HH_RD
	AU_HH_NLF
	AU_HH_NLA
	AU_HH_IFA
	AU_HH_HA
	AU_DWH_REAL
	AU_TGAIN
	AU_HYDEEP
	AU_KDEEP
	AU_OWN_GAP
	AU_OWN_N
	AU_TB_EFF
	AU_PBW_DEV
	AU_YHP
	AU_PCIB_L
	AU_PCDV_L
	AU_ABS_L
	AU_NMK_XS
	AU_ABS
	AU_BLR_HAT
	AU_BS_G_GAP
	AU_BS_I_GAP
	AU_BS_I_GAP_LAG
	AU_BS_PI_GAP
	AU_BS_QM_GAP
	AU_BS_S_GAP
	AU_BS_S_GAP_LAG
	AU_BS_U_GAP
	AU_BS_YHAT_DW_GAP
	AU_BS_YHAT_NM
	AU_BS_YHAT_NMK_GAP
	AU_BS_YHAT_US
	AU_BUF_M
	AU_B_F
	AU_B_G
	AU_B_G_RES
	AU_B_H
	AU_B_N
	AU_B_ROW
	AU_CA_GAP
	AU_CF_IBM_GAP
	AU_CG_K
	AU_CN_GAP
	AU_CN_L
	AU_COE
	AU_COE_AG
	AU_COE_M
	AU_COE_MKT
	AU_COE_NMK
	AU_CP_GAP
	AU_C_RDEV
	AU_C_RENT_K
	AU_D2Y_GAP
	AU_DEP_INC_GAP
	AU_DF_G
	AU_DLN_C
	AU_DLN_G_REP
	AU_DLN_H_STAR
	AU_DLN_IB1
	AU_DLN_IB_AGG_L1
	AU_DLN_IB_STAR_BAR
	AU_DLN_KAGG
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
	AU_DLN_L1
	AU_DLN_L2
	AU_DLN_L3
	AU_DLN_LFP_STAR
	AU_DLN_PH
	AU_DLN_Q_NMK
	AU_DLN_YSTAR_DW_REP
	AU_DPCOM
	AU_DPOP_BAR
	AU_DSR_GAP
	AU_DWS
	AU_DY_BAR_GAP
	AU_D_IAD_E
	AU_ELS_L
	AU_EN_C
	AU_EN_G
	AU_EN_IB
	AU_EN_IG
	AU_EN_IH
	AU_EN_M
	AU_EN_X
	AU_EN_X_AG
	AU_EN_X_NR
	AU_EN_X_RES
	AU_EPS_NMK
	AU_EPS_Q
	AU_E_L
	AU_FEER_L
	AU_FWSTOCK_GAP
	AU_G
	AU_GDPI_N
	AU_GNI_GAP
	AU_GN_L
	AU_GOS_AG
	AU_GOS_DIST
	AU_GOS_M
	AU_GOS_NM
	AU_GOS_NMK
	AU_GOV_DEBT_RES
	AU_GVAN
	AU_G_DEM_GAP
	AU_G_O
	AU_HD_GAP
	AU_HH_COR
	AU_HH_DIR
	AU_HH_OCOR_L
	AU_HH_TARGET
	AU_HH_YPOT
	AU_HRS_TR_L
	AU_H_GAP
	AU_H_STAR_GAP
	AU_I10Y_GAP
	AU_IAD
	AU_IAD_E
	AU_IAD_E_L
	AU_IAD_L
	AU_IB
	AU_IBAR
	AU_IBAR_US
	AU_IBN_L
	AU_IB_M
	AU_IB_M_O
	AU_IB_NM
	AU_IB_NM_HAT
	AU_IB_NM_O
	AU_IB_NM_TARGET
	AU_IB_STAR_L
	AU_IG
	AU_IH
	AU_IHN_L
	AU_IH_HAT
	AU_IH_O
	AU_IH_TARGET
	AU_INC_OUT_GAP
	AU_IV_GAP
	AU_IV_L
	AU_IV_M
	AU_IV_STOCK
	AU_I_AU
	AU_I_COE_GAP
	AU_I_DEP_GAP
	AU_I_F_GAP
	AU_I_GAP
	AU_I_GAP_LAG
	AU_I_G_GAP
	AU_I_H_GAP
	AU_I_LH
	AU_I_N_GAP
	AU_I_US
	AU_K
	AU_KB
	AU_KB_AG
	AU_KB_NM
	AU_KDW_L
	AU_KH
	AU_KM_L
	AU_KM_TGAP
	AU_K_DW_G
	AU_K_DW_USE
	AU_K_G_G
	AU_K_G_L
	AU_LEV_NFC_GAP
	AU_LFP_GAP
	AU_LFP_STAR_GAP
	AU_LSTAR_MKT_L
	AU_L_HAT
	AU_L_MKT
	AU_L_O
	AU_L_TARGET
	AU_L_TOT
	AU_M
	AU_MAPI_HAT
	AU_MAPU_HAT
	AU_MARGIN_NM
	AU_MN_DOM
	AU_MN_L
	AU_M_O
	AU_N
	AU_NAIRU_REP
	AU_NFA_BAR
	AU_NFA_GDP
	AU_NLEAF_AG
	AU_NLEAF_M
	AU_NLEAF_NMK
	AU_NMKS
	AU_NMK_RESID
	AU_NMK_TREND
	AU_NSTAR_L
	AU_NSTAR_MKT_L
	AU_N_AG
	AU_N_LEVEL
	AU_N_M
	AU_N_MKT
	AU_N_NMK
	AU_PCM_AUD_L
	AU_PCM_F_L
	AU_PCOM_AUD_BAR
	AU_PCOM_AUD_EQ
	AU_PCOM_AUD_L
	AU_PCOM_BAR
	AU_PCOM_GAP
	AU_PCOM_L
	AU_PGDP
	AU_PGVA
	AU_PH_EQ
	AU_PH_GAP
	AU_PIBAR
	AU_PIBAR_US
	AU_PIQ_PHIL_REP
	AU_PITAR_EFF
	AU_PIW_GAP
	AU_PI_AU
	AU_PI_AU_CORE
	AU_PI_AU_EN
	AU_PI_AU_FOOD
	AU_PI_AU_NONTRAD
	AU_PI_AU_RENT
	AU_PI_AU_TRAD
	AU_PI_C
	AU_PI_G
	AU_PI_GAP
	AU_PI_GAP_TAR
	AU_PI_IB
	AU_PI_IH
	AU_PI_M
	AU_PI_M_E
	AU_PI_M_NE
	AU_PI_Q_DW
	AU_PI_Q_M
	AU_PI_US
	AU_PI_US_GAP
	AU_PI_W_M
	AU_PI_W_NMK
	AU_PI_XAG
	AU_PI_XNR
	AU_PI_XRES
	AU_POT_TREND
	AU_PQ
	AU_PQ_HAT
	AU_PQ_MGN_C
	AU_PQ_MGN_M
	AU_PQ_NM
	AU_PQ_NM_CYC
	AU_PQ_O
	AU_PQ_TARGET
	AU_PROD_LAB
	AU_PROD_TR
	AU_PROPN
	AU_PROP_HR
	AU_PROP_H_REAL_GAP
	AU_PTREND_L
	AU_PV_I
	AU_PV_I_UIP
	AU_PV_U
	AU_PV_YH
	AU_P_BULK_XD_L
	AU_P_COM_XD_L
	AU_P_C_L
	AU_P_EN_L
	AU_P_EN_STAR_L
	AU_P_FARM_XD_L
	AU_P_FOOD_L
	AU_P_FOOD_STAR_L
	AU_P_FUEL_AUD_L
	AU_P_FUEL_USD_L
	AU_P_IB_L
	AU_P_IB_STAR_L
	AU_P_IH_L
	AU_P_IH_STAR_L
	AU_P_M_E_L
	AU_P_M_E_STAR_L
	AU_P_M_L
	AU_P_M_NE_L
	AU_P_M_NE_STAR_L
	AU_P_OIL_AUD_L
	AU_P_OIL_USD_L
	AU_P_PCM_XD_L
	AU_P_QDW_LEVEL
	AU_P_QG_L
	AU_P_QM_L
	AU_P_QNM_L
	AU_P_STAR_L
	AU_P_XAG_L
	AU_P_XAG_STAR_L
	AU_P_XNR_L
	AU_P_XNR_STAR_L
	AU_P_XRES_L
	AU_P_XRES_STAR_L
	AU_P_X_L
	AU_QM_GAP
	AU_QNM_ABS
	AU_QNM_CYC
	AU_QN_GC_TARGET
	AU_QN_G_L
	AU_QN_G_TARGET
	AU_QN_NMK_L
	AU_QN_NM_L
	AU_Q_AG
	AU_Q_DIV_L
	AU_Q_DW
	AU_Q_GAP
	AU_Q_M
	AU_Q_NM
	AU_Q_NMK
	AU_Q_NMK_DEM_L
	AU_Q_NMK_L
	AU_Q_NM_DEM_L
	AU_Q_WEDGE
	AU_RER_PQ_EQ
	AU_RER_PQ_GAP
	AU_REV_RES_GAP
	AU_RKB_GAP
	AU_RPM_E_GAP
	AU_RPM_NE_GAP
	AU_RP_K
	AU_RW_L
	AU_SD_GDP
	AU_SD_N
	AU_SHE_C
	AU_SHE_G
	AU_SHE_IB
	AU_SHE_IG
	AU_SHE_IH
	AU_SHE_M
	AU_SHE_REST
	AU_SHE_X
	AU_SH_AG
	AU_SH_DIST
	AU_SH_DW
	AU_SH_M
	AU_SH_NM
	AU_SH_NMK
	AU_S_BAR
	AU_S_BBB_GAP
	AU_S_COE_GAP
	AU_S_GAP
	AU_S_GAP_LAG
	AU_S_H_GAP
	AU_S_LB_GAP
	AU_TAU_CIT_GAP
	AU_TAU_F_GAP
	AU_TAU_GST_GAP
	AU_TAU_G_GAP
	AU_TAU_G_RES
	AU_TAU_N_GAP
	AU_TAU_PAYG_GAP
	AU_TAU_STAMP_GAP
	AU_TBN_GDP
	AU_TB_GAP
	AU_TILT_CST
	AU_TILT_GDS
	AU_TILT_SVC
	AU_TLS
	AU_TLS_N
	AU_TO_GAP
	AU_TP_GAP
	AU_TR_H_FISC
	AU_TR_H_REAL_GAP
	AU_U
	AU_UBAR_EFF
	AU_UC_TREND
	AU_USTAR_GAP
	AU_USTP_GAP
	AU_U_GAP
	AU_VA_DIST
	AU_VN_AG
	AU_VN_DW
	AU_VN_M
	AU_VN_NM
	AU_VN_NMK
	AU_VN_NM_H
	AU_W
	AU_WB_L
	AU_WDR_CAP
	AU_WDR_DD
	AU_WEALTH_GAP
	AU_WT_H_REAL_GAP
	AU_W_F_GAP
	AU_W_G_GAP
	AU_W_G_RES
	AU_W_H_GAP
	AU_W_N_GAP
	AU_W_O
	AU_X
	AU_XDD
	AU_XN_L
	AU_X_AG
	AU_X_AG_GAP
	AU_X_AG_O
	AU_X_AG_USE
	AU_X_GAP
	AU_X_NR
	AU_X_NR_GAP
	AU_X_NR_O
	AU_X_O
	AU_X_RES
	AU_X_RES_GAP
	AU_X_RES_O
	AU_X_RES_USE
	AU_YEN
	AU_YER
	AU_YF_F
	AU_YF_G
	AU_YF_H
	AU_YF_N
	AU_YHAT_AG_GAP
	AU_YHAT_CST_REP
	AU_YHAT_DOM
	AU_YHAT_DW_GAP
	AU_YHAT_GDS_REP
	AU_YHAT_NM
	AU_YHAT_NMK_DEM
	AU_YHAT_NMK_GAP
	AU_YHAT_NM_DEM
	AU_YHAT_NONFARM
	AU_YHAT_SAT_SUM_REP
	AU_YHAT_SVC_REP
	AU_YHAT_US
	AU_YH_DIS_REP
	AU_YH_INC_AGG
	AU_YH_RATIO
	AU_YPH_L
	AU_YSTAR_L
	AU_YSTAR_NMK_G
	AU_Y_GAP
	pac_expectation_pac_mining
	pe_i_gap
	pe_ibhat
	pe_ibnm_o
	pe_ih_hat
	pe_ih_o
	pe_l_hat
	pe_l_o
	pe_ocor
	pe_pi_gap
	pe_pq_hat
	pe_pq_o
	pe_yh
;
parameters
	au_gn_mce_ih
	au_gn_mce_ib_nm
	au_gn_mce_ib_m
	au_gn_mce_hh_cor
	au_pq_pitar_mce
	au_l_ref_m
	au_l_ref_t
	au_pvu_live
	au_ibr_on
	au_gsc_on
	au_wdn_on
	au_stc_on
	au_frb_on
	au_frs_on
	au_fr_rho
	au_em_lk
	au_sp_rho
	au_pd_on
	au_pd_theta
	au_wd_on
	au_wd_theta
	au_em_s
	au_ru_on
	au_ru_k
	au_em_on
	au_em_a
	au_em_b
	au_nfw_on
	au_c_nfa
	au_cyx_on
	au_cyx_y1
	au_cyx_y2
	au_cyx_p1
	au_cyx_p2
	au_ags_on
	au_ags_d
	au_ags_cx
	au_hh3_on
	au_hh_np
	au_hh_gn
	au_hh_gi
	au_hh_gh
	au_hh_sc
	au_hh_sih
	au_hh_sdiv
	au_hh_simp
	au_hh_sdw
	au_hh_ssup
	au_hh_dl
	au_hh_dd
	au_hh_kl
	au_hh_kd
	au_hh_nla0
	au_hh_ifa0
	au_hh_ha0
	au_hh_g
	au_hh_dep
	au_dis_tax_np
	au_feer_qm_on
	au_feer_qm
	au_inv_y_on
	au_inv_k_on
	au_binv_k
	au_inv_kn_on
	au_inv_kn
	au_uipus_on
	au_uip_us_x
	au_gk_on
	au_cwg_on
	au_dwi_on
	au_w_sav_d
	au_ihk_on
	au_ih_k
	au_ry_on
	au_cti_on
	au_owd_on
	au_trx_on
	au_hy_on
	au_kd_on
	au_own_on
	au_tbn_on
	au_bw_on
	au_cei_on
	au_yp_on
	au_yp_rho
	au_pcib_theta
	au_pcib_rho
	au_ga_on
	au_ga_theta
	au_ga_rho
	au_ga_sh
	au_gn_on
	au_gn_rho
	au_gm_on
	au_rkb_wcash
	au_c_tgm
	au_dwei_on
	au_cty_on
	au_ctw_on
	au_tgm_res
	au_tgm_on
	au_c_tg
	au_tg_res
	au_tg_rp0
	au_nlive
	au_n_mkt_w
	au_n_rw
	a_yh_u
	a_yh_y
	alpha_c_wb
	alpha_tau
	au_a3_nem
	au_a_d2y_to
	au_a_to_ph
	au_a_to_r
	au_a_to_stamp
	au_alpha_bG_y
	au_alpha_fw_i
	au_alpha_fw_y
	au_alpha_h_y
	au_alpha_i_us
	au_alpha_lev_y
	au_alpha_lfp_u
	au_alpha_pg
	au_alpha_ph_hd
	au_alpha_ph_r
	au_alpha_ph_y
	au_alpha_pib
	au_alpha_pih
	au_alpha_tr_payg
	au_alpha_tr_tauG
	au_alpha_tr_u
	au_alpha_wth_payg
	au_b_cn_pcom
	au_b_ecm_pc
	au_b_ecm_pib
	au_b_ecm_pih
	au_b_ig
	au_b_us_pcom
	au_b_xres
	au_beta1_tp
	au_beta2_tp
	au_beta_dw_c
	au_beta_fp
	au_beta_i_us
	au_beta_nmk_c
	au_beta_nmk_xed
	au_beta_pcmf_com
	au_beta_pcmf_us
	au_beta_pib_m
	au_beta_pih_m
	au_binv_df
	au_binv_hat_w
	au_binv_kacc
	au_binv_scale
	au_binv_tar_const
	au_c_dep
	au_c_dsr
	au_c_pvtax
	au_c_share_sav
	au_c_trwb
	au_c_tw_i
	au_c_tw_i_live
	au_c_tw_pi
	au_c_tw_pi_live
	au_c_tw_yh
	au_c_w
	au_ces_alpha
	au_ces_gamma_l
	au_ces_kl0_nm
	au_ces_sigma
	au_chi_cit_gos
	au_chi_csup
	au_chi_gnmk
	au_chi_ivm
	au_chi_ivmcap
	au_chi_nfa_i
	au_chi_roy_vn
	au_chi_wdrcap
	au_chi_xdd
	au_chi_xsup
	au_cit_ygap
	au_consumption_tar_const
	au_cpi_trad_w
	au_cpi_w_en
	au_cpi_w_food
	au_cpi_w_rent
	au_d2y_ss
	au_delta_h
	au_delta_k
	au_delta_k_g
	au_delta_k_m
	au_delta_trad_pcom
	au_delta_trad_pm
	au_delta_trad_s
	au_dep2y_ss
	au_dis_tax
	au_dwl_scale
	au_dwl_tar_const
	au_ecm_pac_binv
	au_ecm_pac_consumption
	au_ecm_pac_g
	au_ecm_pac_ih
	au_ecm_pac_l
	au_ecm_pac_m
	au_ecm_pac_mining
	au_ecm_pac_pq
	au_ecm_pac_w
	au_ecm_pac_x
	au_ecm_xag
	au_ecm_xres
	au_elsqmt_launch
	au_en_ecm
	au_en_omega
	au_en_rho
	au_eta_xm
	au_exp_tar_const
	au_fisc_tar_const
	au_food_ecm
	au_food_omega
	au_food_rho
	au_fw_vb
	au_fw_ve
	au_g_c
	au_g_g
	au_g_ib
	au_g_ih
	au_g_km
	au_g_m
	au_g_pac_L1
	au_g_pop
	au_g_share
	au_g_x
	au_g_y
	au_gamma_m_e_w
	au_gamma_m_ne_w
	au_gamma_yed_w
	au_gosm_y0
	au_gstpt_lr
	au_gstpt_sr
	au_hh_cor_pac_L1
	au_hh_ypot
	au_hrs_scale
	au_hrs_tar_const
	au_hyst_lam
	au_i_ss
	au_ib_m_kgap
	au_ib_m_pac_L1
	au_ib_m_pcom_sr
	au_ib_nm_pac_L1
	au_ib_nm_pac_L2
	au_ibm_cf_load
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
	au_ih_pop
	au_ih_ygap_sr
	au_imp_tar_const
	au_imp_tar_shift
	au_iss_dom
	au_iss_us
	au_kappa_debt
	au_kappa_dsr_d2y
	au_kappa_fw
	au_kappa_ib_y
	au_kappa_ihq
	au_kappa_lev_bbb
	au_kappa_lev_lb
	au_kappa_nwy
	au_kappa_ph
	au_kappa_pi_us
	au_kappa_qh
	au_kappa_qk_g
	au_kappa_qk_m
	au_kappa_wG_stab
	au_kappa_xq
	au_km_tgap_c
	au_l_dpop_rho
	au_l_dy
	au_l_hat_pop
	au_l_hat_rho
	au_l_hat_w
	au_l_hat_y
	au_l_pac_L1
	au_l_pac_L2
	au_l_pac_L3
	au_l_ygap_sr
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
	au_ldsh_c
	au_ldsh_gc
	au_ldsh_gi
	au_ldsh_ibm
	au_ldsh_ibt
	au_ldsh_ih
	au_ldsh_m
	au_ldsh_x
	au_lfpstar_rho
	au_lh_anchor
	au_m9b_lvl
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
	au_mnio_c
	au_mnio_gc
	au_mnio_gi
	au_mnio_ibx
	au_mnio_ih
	au_mnio_xag
	au_mnio_xnr
	au_n_cnr
	au_n_crent
	au_n_gi
	au_n_ib
	au_n_ih
	au_n_q_ag
	au_n_q_m
	au_n_q_nmk
	au_n_xag
	au_n_xoth
	au_n_xres
	au_nfa_reval
	au_o_cst_c
	au_o_cst_g
	au_o_cst_ib
	au_o_cst_x
	au_o_gds_c
	au_o_gds_g
	au_o_gds_ib
	au_o_gds_x
	au_o_svc_c
	au_o_svc_g
	au_o_svc_ib
	au_o_svc_x
	au_od_rent
	au_omega_coe
	au_omega_dep
	au_omega_lh
	au_omega_pibar
	au_pc_alpha
	au_pc_en
	au_pc_food
	au_pc_lvl0
	au_pc_rho
	au_pc_sm
	au_pc_wdw
	au_pc_wl
	au_pc_wmn
	au_pc_wn
	au_pcom_aud_norm
	au_pcom_norm
	au_pg_eff_on
	au_phi_db
	au_phi_df
	au_phi_fo
	au_phi_lfp
	au_phi_mcapex_dom
	au_phi_mcapex_nmk
	au_phi_msub
	au_phi_w_pdw
	au_pi_ss
	au_pib_wmn
	au_pib_wnk
	au_pib_wq
	au_pih_wmn
	au_pih_wnk
	au_pih_wq
	au_piss_au
	au_piss_us
	au_pme_w
	au_pmne_alpha
	au_pmne_ecm
	au_pmne_rho
	au_pmne_sr
	au_pmne_w
	au_pq_c0
	au_pq_hat_gst
	au_pq_hat_i
	au_pq_hat_pi
	au_pq_hat_rho
	au_pq_hat_tw
	au_pq_hat_u
	au_pq_hat_w
	au_pq_hat_y
	au_pq_mgn_c
	au_pq_mgn_m
	au_pq_pac_L1
	au_pq_pitar
	au_pq_rer
	au_pq_uck_sr
	au_pq_ulc_sr
	au_pq_ygap_sr
	au_pqm_alpha0
	au_pqm_alpha1
	au_pqm_rho
	au_prod_pub
	au_prop_launch
	au_psi_iv
	au_psi_qm
	au_psi_qm_wd
	au_pxa_c0
	au_pxa_c1
	au_pxa_ecm
	au_pxa_f0
	au_pxa_rho
	au_pxa_wc
	au_pxa_wf
	au_pxn_c0
	au_pxn_ecm
	au_pxn_f0
	au_pxn_m0
	au_pxn_rho
	au_pxn_wc
	au_pxn_wf
	au_pxn_wm
	au_pxr_b0
	au_pxr_b1
	au_pxr_ecm
	au_pxr_rho
	au_pxr_wb
	au_q_gap_launch
	au_qm_els0
	au_rho_abs
	au_rho_ag
	au_rho_bbb
	au_rho_blr
	au_rho_cg
	au_rho_cn
	au_rho_coe
	au_rho_cp
	au_rho_d2y
	au_rho_dep_inc
	au_rho_dsr
	au_rho_dw
	au_rho_h
	au_rho_hd
	au_rho_i_asset
	au_rho_idep
	au_rho_ig
	au_rho_lb
	au_rho_lev
	au_rho_lfp
	au_rho_lh
	au_rho_mapi
	au_rho_mapu
	au_rho_nmk
	au_rho_nt
	au_rho_pcom
	au_rho_pdw
	au_rho_pg
	au_rho_ph
	au_rho_pib
	au_rho_pih
	au_rho_qm
	au_rho_stab_1
	au_rho_stab_2
	au_rho_tau_CIT
	au_rho_tau_stamp
	au_rho_to
	au_rho_tp
	au_rho_tr
	au_rho_uc_tr
	au_rho_ustar
	au_rho_ustp
	au_rho_wdrcap
	au_rho_wealth_smooth
	au_rho_wlth
	au_rho_wm
	au_rho_wnmk
	au_rho_ynm
	au_rhoh_star
	au_rkb_ar_L1
	au_rkb_cgk
	au_rkb_cit
	au_rkb_fisher
	au_rkb_i10y
	au_rkb_rpk
	au_rp_qg0
	au_rp_qm0
	au_rpk_launch
	au_rs0
	au_s_crent
	au_s_div_cst
	au_s_div_gds
	au_s_div_svc
	au_s_fw
	au_s_mom
	au_s_nfa
	au_s_pi
	au_s_rent_m
	au_s_rho
	au_s_tot
	au_s_uip
	au_sh_dist0
	au_share_n_ag
	au_share_n_m
	au_share_n_nmk
	au_she_gx0
	au_spread_lh
	au_tauG_ygap
	au_tau_G_ss
	au_tau_gst_rho
	au_tau_gst_y
	au_taylor_pi_r
	au_taylor_rho
	au_taylor_u_r
	au_theta_dem
	au_theta_feer
	au_theta_fw
	au_theta_kq
	au_theta_nfa
	au_theta_rer_com
	au_theta_stamp
	au_theta_tilt
	au_theta_uc
	au_theta_wm
	au_theta_yed
	au_tlsp_cnr
	au_tlsp_crent
	au_tlsp_gc
	au_tlsp_gi
	au_tlsp_ibx
	au_tlsp_ih
	au_tlsp_inv
	au_tlsp_x
	au_tp_ss
	au_u_star_ss
	au_uc_k_ss
	au_vnm_y0
	au_w_F_ss
	au_w_G_ss
	au_w_N_ss
	au_w_ag_x
	au_w_anchor
	au_w_bG_cit
	au_w_bG_payg
	au_w_c
	au_w_gc
	au_w_gi
	au_w_hom
	au_w_ib
	au_w_ib_m
	au_w_ih
	au_w_index
	au_w_kappa
	au_w_m
	au_w_m_e
	au_w_m_ne
	au_w_nm_g
	au_w_pac_L1
	au_w_prod_sr
	au_w_prod_tr
	au_w_qn_ag
	au_w_qn_m
	au_w_qn_nm
	au_w_qn_nmk
	au_w_rw_gap
	au_w_sav_l
	au_w_sav_p
	au_w_sav_t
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
	au_wage_mspill
	au_wage_tar_const
	au_wb_l_launch
	au_wm_e
	au_wm_ne
	au_wqn_m
	au_x_do
	au_x_fx
	au_x_pac_L1
	au_x_qm_leff
	au_x_us
	au_xag_a
	au_xag_const
	au_xd_lvl
	au_xdd_c
	au_xdd_g
	au_xdd_ib
	au_xdd_ih
	au_xdd_x
	au_xnr_gamma
	au_xnr_tau
	au_xnr_wdr
	au_xres_a
	au_xres_leff
	au_yhat_nmkdem_const
	au_ypot_qk
	b3_c
	bc_w_qn_ag
	bc_w_qn_dw
	bc_w_qn_m
	bc_w_qn_nm
	bc_w_qn_nmk
	chi_m_cyc_w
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
	h_pac_l_component1_constant
	h_pac_l_component1_var_AUX_DIFF_10_lag_1
	h_pac_l_component1_var_AU_DPCOM_lag_1
	h_pac_l_component1_var_AU_DPOP_BAR_lag_1
	h_pac_l_component1_var_AU_G_GAP_lag_1
	h_pac_l_component1_var_AU_I_GAP_LAG_lag_1
	h_pac_l_component1_var_AU_I_GAP_lag_1
	h_pac_l_component1_var_AU_L_HAT_lag_1
	h_pac_l_component1_var_AU_PIBAR_lag_1
	h_pac_l_component1_var_AU_PI_GAP_lag_1
	h_pac_l_component1_var_AU_PI_M_lag_1
	h_pac_l_component1_var_AU_QM_GAP_lag_1
	h_pac_l_component1_var_AU_S_GAP_LAG_lag_1
	h_pac_l_component1_var_AU_S_GAP_lag_1
	h_pac_l_component1_var_AU_U_GAP_lag_1
	h_pac_l_component1_var_AU_YHAT_DW_GAP_lag_1
	h_pac_l_component1_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_l_component1_var_AU_YHAT_NM_lag_1
	h_pac_l_component1_var_AU_YHAT_US_lag_1
	h_pac_l_component2_constant
	h_pac_l_component2_var_AUX_DIFF_10_lag_1
	h_pac_l_component2_var_AU_DPCOM_lag_1
	h_pac_l_component2_var_AU_DPOP_BAR_lag_1
	h_pac_l_component2_var_AU_G_GAP_lag_1
	h_pac_l_component2_var_AU_I_GAP_LAG_lag_1
	h_pac_l_component2_var_AU_I_GAP_lag_1
	h_pac_l_component2_var_AU_L_HAT_lag_1
	h_pac_l_component2_var_AU_PIBAR_lag_1
	h_pac_l_component2_var_AU_PI_GAP_lag_1
	h_pac_l_component2_var_AU_PI_M_lag_1
	h_pac_l_component2_var_AU_QM_GAP_lag_1
	h_pac_l_component2_var_AU_S_GAP_LAG_lag_1
	h_pac_l_component2_var_AU_S_GAP_lag_1
	h_pac_l_component2_var_AU_U_GAP_lag_1
	h_pac_l_component2_var_AU_YHAT_DW_GAP_lag_1
	h_pac_l_component2_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_l_component2_var_AU_YHAT_NM_lag_1
	h_pac_l_component2_var_AU_YHAT_US_lag_1
	h_pac_mining_constant
	h_pac_mining_var_AU_DPCOM_lag_1
	h_pac_mining_var_AU_IB_M_O_lag_1
	h_pac_mining_var_AU_PCOM_BAR_lag_1
	h_pac_mining_var_AU_PCOM_GAP_lag_1
	h_pac_mining_var_AU_S_GAP_lag_1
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
	h_pac_pq_component1_var_AU_TAU_GST_GAP_lag_1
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
	h_pac_pq_component2_var_AU_TAU_GST_GAP_lag_1
	h_pac_pq_component2_var_AU_U_GAP_lag_1
	h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1
	h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1
	h_pac_pq_component2_var_AU_YHAT_NM_lag_1
	h_pac_pq_component2_var_AU_YHAT_US_lag_1
	pac_binv_component1_pac_growth_neutrality_correction
	pac_consumption_component1_pac_growth_neutrality_correction
	pac_ih_component1_pac_growth_neutrality_correction
	pac_l_component1_pac_growth_neutrality_correction
	pac_mining_pac_growth_neutrality_correction
	pac_pq_component1_pac_growth_neutrality_correction
	phi_fo_w_qn_m
	rho_ib_aux_w
	rho_tau_PAYG
	rho_yh_aux
	sigma_nm_w
	w_iad_c
	w_iad_e_c
	w_iad_e_g
	w_iad_e_ibm
	w_iad_e_ibnm
	w_iad_e_ig
	w_iad_e_ih
	w_iad_e_x
	w_iad_g
	w_iad_ibm
	w_iad_ibnm
	w_iad_ig
	w_iad_ih
	w_iad_xag
	w_iad_xnr
	w_iad_xres
;
a_yh_u = 0;
a_yh_y = 0;
alpha_c_wb = 0.18;
alpha_tau = 0.05;
au_c_dep = 0;
au_c_dsr = 0;
au_c_pvtax = 0;
au_c_trwb = 0;
au_c_tw_i = -0.01145584725536993;
au_c_tw_i_live = -0.01145584725536993;
au_c_tw_pi = 0.01145584725536993;
au_c_tw_pi_live = 0.01145584725536993;
au_c_tw_yh = 1;
au_c_w = 0.1;
au_chi_csup = 1;
au_consumption_tar_const = -0.6367169055925177;
au_ecm_pac_consumption = 0.12;
au_elsqmt_launch = 9.052780035159373;
au_hh_cor_pac_L1 = 0.01;
au_hh_ypot = 1;
au_s_crent = 0.217552;
au_wb_l_launch = -3.236860613906824;
au_ypot_qk = 0.51;
b3_c = 0.08;
h_pac_consumption_component1_constant = 0.0047367796366872;   // ROW MC14: DERIVED on model growth (minted 0.00582402209519065 on the historical drift)
h_pac_consumption_component1_var_AUX_DIFF_10_lag_1 = 0.009442625571265659;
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
h_pac_consumption_component2_constant = 0.0002721701273232995;
h_pac_consumption_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component2_var_AU_DPCOM_lag_1 = 0.004995104061486708;
h_pac_consumption_component2_var_AU_G_GAP_lag_1 = 0.02442112320575077;
h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component2_var_AU_I_GAP_lag_1 = -0.0488034020361485;
h_pac_consumption_component2_var_AU_PIBAR_lag_1 = -0.0005779855725331651;
h_pac_consumption_component2_var_AU_PI_GAP_lag_1 = 0.006917892778585575;
h_pac_consumption_component2_var_AU_PI_M_lag_1 = 0.0001425133688158859;
h_pac_consumption_component2_var_AU_QM_GAP_lag_1 = 0.008878999215915997;
h_pac_consumption_component2_var_AU_S_GAP_LAG_lag_1 = -6.7369249957891e-05;
h_pac_consumption_component2_var_AU_S_GAP_lag_1 = 4.170907909300881e-05;
h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component2_var_AU_U_GAP_lag_1 = -0.0103777870157041;
h_pac_consumption_component2_var_AU_YHAT_DW_GAP_lag_1 = 0.01240562487697803;
h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1 = 0.01108559897149088;
h_pac_consumption_component2_var_AU_YHAT_NM_lag_1 = 0.232450717535045;
h_pac_consumption_component2_var_AU_YHAT_US_lag_1 = 0.000183146923787568;
h_pac_consumption_component2_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component3_constant = 0.001029359765200596;
h_pac_consumption_component3_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component3_var_AU_DPCOM_lag_1 = 0.01878754906916178;
h_pac_consumption_component3_var_AU_G_GAP_lag_1 = 0.01102243090442182;
h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component3_var_AU_I_GAP_lag_1 = -0.002969374960012763;
h_pac_consumption_component3_var_AU_PIBAR_lag_1 = -0.002181787843600185;
h_pac_consumption_component3_var_AU_PI_GAP_lag_1 = -0.1132546207699499;
h_pac_consumption_component3_var_AU_PI_M_lag_1 = 0.0005348122192792315;
h_pac_consumption_component3_var_AU_QM_GAP_lag_1 = 0.02916670442742215;
h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1 = -0.0002547730629882402;
h_pac_consumption_component3_var_AU_S_GAP_lag_1 = 0.000157723194006167;
h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component3_var_AU_U_GAP_lag_1 = 0.0003395643836174485;
h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1 = 0.04681567206421899;
h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1 = 0.02641629655325;
h_pac_consumption_component3_var_AU_YHAT_NM_lag_1 = 0.1671578904120349;
h_pac_consumption_component3_var_AU_YHAT_US_lag_1 = 0.0001918637799693613;
h_pac_consumption_component3_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component4_constant = 0;
h_pac_consumption_component4_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component4_var_AU_DPCOM_lag_1 = 0;
h_pac_consumption_component4_var_AU_G_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component4_var_AU_I_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_PIBAR_lag_1 = 0;
h_pac_consumption_component4_var_AU_PI_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_PI_M_lag_1 = 0;
h_pac_consumption_component4_var_AU_QM_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1 = 0;
h_pac_consumption_component4_var_AU_S_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_U_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_YHAT_NM_lag_1 = 0;
h_pac_consumption_component4_var_AU_YHAT_US_lag_1 = 0;
h_pac_consumption_component4_var_AU_YH_RATIO_lag_1 = -0.02568818709458783;
pac_consumption_component1_pac_growth_neutrality_correction = 0.1250505079910336;
phi_fo_w_qn_m = 0.08259999999999999;
rho_tau_PAYG = 0.7761518512923614;
rho_yh_aux = 0.9636;
au_lambda_pibar = 0.93;
au_omega_pibar = 0.3;
au_pi_ss = 0.625;
au_taylor_pi_r = 0.0815412048288683;
au_taylor_rho = 0.92;
au_taylor_u_r = -0.0273056;
au_b_cn_pcom = 1.0014;
au_b_us_pcom = 0.2895;
au_beta_fp = 0.9253;
au_beta_pcmf_com = 0.1;
au_beta_pcmf_us = 1;
au_delta_k_m = 0.0154;
au_ecm_pac_mining = 0.03;
au_g_km = 0.5536810775594332;
au_ib_m_kgap = 0.05497476688975798;
au_ib_m_pac_L1 = 0.1969039486550893;
au_ib_m_pcom_sr = 0.3152772322363796;
au_ibm_cf_load = 1.9898;
au_ibm_leff = 1;
au_kappa_qk_m = 0.51;
au_km_tgap_c = -3.672111189239795;
au_lambda_pcom = 0.1;
au_lambda_q_us = 0.8057;
au_mining_tar_const = -5.433432841662339;
au_piss_us = 0.5;
au_rho_cn = 0.365;
au_rho_pcom = 0.3839;
au_s_rent_m = 0.5;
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
h_pac_mining_constant = -0.00498164122481369;   // ROW MC15: the minted -0.00793928040951157 plus the trend-growth share 0.00295763918469788 (DERIVED)
h_pac_mining_var_AU_DPCOM_lag_1 = 0.01677259330987695;
h_pac_mining_var_AU_IB_M_O_lag_1 = -0.02999999999999988;
h_pac_mining_var_AU_PCOM_BAR_lag_1 = 0.02345974199999991;
h_pac_mining_var_AU_PCOM_GAP_lag_1 = 0.01096463158409895;
h_pac_mining_var_AU_S_GAP_lag_1 = 5.979505898024038e-05;
pac_mining_pac_growth_neutrality_correction = 0.2689186512909237;
au_binv_df = 0.7762;
au_binv_hat_w = 1;
au_binv_kacc = 0;
au_binv_scale = 1;
au_binv_tar_const = -4.902499193507535;
au_ecm_pac_binv = 0.08;
au_g_ib = 0.5536810775594332;
au_hyst_lam = 0;
au_ib_nm_pac_L1 = 0.33;
au_ib_nm_pac_L2 = 0.11;
au_kappa_ib_y = 0.06;
au_q_gap_launch = 0.8516215805261194;
au_theta_kq = 0.8255384615384614;
au_uc_k_ss = 2.473908;
h_pac_binv_component1_constant = 0.00266712126447776;   // ROW MC14: DERIVED on model growth (minted 0.00441090969155883 on the historical drift)
h_pac_binv_component1_var_AUX_DIFF_10_lag_1 = 0.002704384982861354;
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
h_pac_binv_component2_constant = -1.122689026690905e-06;
h_pac_binv_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_binv_component2_var_AU_DPCOM_lag_1 = -2.227147718527631e-05;
h_pac_binv_component2_var_AU_G_GAP_lag_1 = 0.001047998929191505;
h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1 = -0.06312682815787518;
h_pac_binv_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_binv_component2_var_AU_I_GAP_lag_1 = -0.001884237099316907;
h_pac_binv_component2_var_AU_PIBAR_lag_1 = 2.441982691944658e-06;
h_pac_binv_component2_var_AU_PI_GAP_lag_1 = -3.471702972100035e-05;
h_pac_binv_component2_var_AU_PI_M_lag_1 = -6.456802492392091e-07;
h_pac_binv_component2_var_AU_QM_GAP_lag_1 = -5.662407439944798e-05;
h_pac_binv_component2_var_AU_RKB_GAP_lag_1 = -0.008094425156467296;
h_pac_binv_component2_var_AU_S_GAP_LAG_lag_1 = 2.92599221737464e-07;
h_pac_binv_component2_var_AU_S_GAP_lag_1 = -1.876237716045476e-07;
h_pac_binv_component2_var_AU_U_GAP_lag_1 = 0.0002088293534442118;
h_pac_binv_component2_var_AU_YHAT_DW_GAP_lag_1 = -5.282555898939479e-05;
h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1 = -0.0001126010874654423;
h_pac_binv_component2_var_AU_YHAT_NM_lag_1 = 0.01612558201800496;
h_pac_binv_component2_var_AU_YHAT_US_lag_1 = 7.02100256606226e-07;
pac_binv_component1_pac_growth_neutrality_correction = 0.07558847844058314;
rho_ib_aux_w = 0.694;
sigma_nm_w = -0.2169037813855649;
au_alpha_i_us = 1.5;
au_alpha_lev_y = 0.4971;
au_beta1_tp = 0;
au_beta2_tp = 0.3;
au_beta_i_us = 0.2108464131319852;
au_chi_nfa_i = 0.5;
au_i_ss = 1.0491;
au_iss_dom = 1.0491;
au_iss_us = 0.625;
au_kappa_lev_bbb = 0.0191;
au_kappa_lev_lb = 0.0115;
au_kappa_pi_us = 0.0131;
au_lam_ibar_dom = 0.985;
au_lam_ibarus = 0.985;
au_lam_pibarus = 0.93;
au_lambda_pi_us = 0.6529;
au_nfa_reval = 0.45;
au_omega_coe = 0.15;
au_omega_lh = 1;
au_pcom_aud_norm = -0.5369395142907269;
au_pcom_norm = -1.242987273961941;
au_phi_fo = 0.7;
au_rho_bbb = 0.7611;
au_rho_cg = 0.975;
au_rho_coe = 0.92;
au_rho_lb = 0.7997;
au_rho_lev = 0.9340000000000001;
au_rho_lh = 0.7917;
au_rho_tp = 0.8807;
au_rho_ustp = 0.9;
au_rho_wdrcap = 0.9;
au_rkb_ar_L1 = 0.8907411805671234;
au_rkb_cgk = 0.1077947512524761;
au_rkb_cit = 0.3861375249507842;
au_rkb_fisher = 0.1092588194328766;
au_rkb_i10y = 0.1092588194328766;
au_rkb_rpk = 0.2702962674655489;
au_rpk_launch = -0.06072054804140609;
au_s_mom = 0.2371456465938211;
au_s_nfa = 0;
au_s_pi = 0;
au_s_rho = 0.775;
au_s_tot = 3;
au_s_uip = 0.0185;
au_spread_lh = 0.6183;
au_theta_feer = 0.5894640047284505;   // ROW RV4 (register 1.-1236): CALIBRATED, Marshall-Lerner at the frozen reference's trade elasticities (blocks/feer_theta.m); the live elasticities give 0.6748, read and not adopted (D4)
au_theta_nfa = 0.0118;
au_theta_rer_com = 0.214;
au_tp_ss = 0.3;
au_w_x = 0.25;
au_w_x_res = 0.515788;
au_wqn_m = 0.118;
au_alpha_ph_hd = 0.5245542774770174;
au_alpha_ph_r = -0.47;
au_alpha_ph_y = 0;
au_dwl_scale = 1;
au_dwl_tar_const = -5.267346620360728;
au_ecm_pac_ih = 0.15;
au_ih_ceg = 0.5481;
au_ih_dy = 0;
au_ih_hat_i = -0.015613472;
au_ih_hat_pi = 0.015613472;
au_ih_hat_rho = 0.699;
au_ih_hat_w = 1;
au_ih_hat_y = 0.301;
au_ih_pac_L1 = 0.2;
au_ih_pop = 1;
au_ih_ygap_sr = 0.2179;
au_lambda_ph = 0.1129261577814101;
au_phi_w_pdw = 0;
au_rho_pdw = 0.5905769740475095;
au_rho_ph = 0.5049633885873178;
au_rho_tau_stamp = 0.95;
au_rho_uc_tr = 0.95;
au_theta_stamp = 2;
au_theta_uc = 4;
bc_w_qn_ag = 0.0213;
bc_w_qn_dw = 0.09279999999999999;
bc_w_qn_m = 0.118;
bc_w_qn_nm = 0.583;
bc_w_qn_nmk = 0.1849;
h_pac_ih_component1_constant = 0.00407537814420069;   // ROW MC14: DERIVED on model growth (minted 0.0054301507287252 on the historical drift)
h_pac_ih_component1_var_AUX_DIFF_10_lag_1 = 0.007068392800610153;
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
h_pac_ih_component2_constant = 3.382250455526925e-05;
h_pac_ih_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_ih_component2_var_AU_DPCOM_lag_1 = 0.0008616127825165892;
h_pac_ih_component2_var_AU_G_GAP_lag_1 = 0.001478733197976573;
h_pac_ih_component2_var_AU_HD_GAP_lag_1 = 0;
h_pac_ih_component2_var_AU_IH_HAT_lag_1 = -0.1043516425503389;
h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_ih_component2_var_AU_I_GAP_lag_1 = -0.004607104049247856;
h_pac_ih_component2_var_AU_PIBAR_lag_1 = -7.956181755523076e-05;
h_pac_ih_component2_var_AU_PI_GAP_lag_1 = 0.001224267316614205;
h_pac_ih_component2_var_AU_PI_M_lag_1 = 2.544581026679996e-05;
h_pac_ih_component2_var_AU_QM_GAP_lag_1 = 0.006157176324406434;
h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1 = -1.128483870718221e-05;
h_pac_ih_component2_var_AU_S_GAP_lag_1 = 8.260161342770765e-06;
h_pac_ih_component2_var_AU_U_GAP_lag_1 = 0.0003668191441113192;
h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1 = 0.008692204568127812;
h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1 = 0.005698214343055064;
h_pac_ih_component2_var_AU_YHAT_NM_lag_1 = 0.03030906030361914;
h_pac_ih_component2_var_AU_YHAT_US_lag_1 = 2.701152594713818e-05;
pac_ih_component1_pac_growth_neutrality_correction = 0.0568800588668158;
au_ecm_pac_l = 0.3;
au_hrs_scale = 1;
au_hrs_tar_const = 0.004366127339769981;
au_l_dpop_rho = 0.5579;
au_l_dy = 0.2313605526606332;
au_l_hat_pop = 1;
au_l_hat_rho = 0.743;
au_l_hat_w = 1;
au_l_hat_y = 0.257;
au_l_pac_L1 = 0.4;
au_l_pac_L2 = -0.0048;
au_l_pac_L3 = 0.0201;
au_l_ygap_sr = -0.03962264150943396;
h_pac_l_component1_constant = 0.002189691960962005;
h_pac_l_component1_var_AUX_DIFF_10_lag_1 = -0.01412518775178265;
h_pac_l_component1_var_AU_DPCOM_lag_1 = 0;
h_pac_l_component1_var_AU_DPOP_BAR_lag_1 = 0;
h_pac_l_component1_var_AU_G_GAP_lag_1 = 0;
h_pac_l_component1_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_l_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_l_component1_var_AU_L_HAT_lag_1 = 0;
h_pac_l_component1_var_AU_PIBAR_lag_1 = 0;
h_pac_l_component1_var_AU_PI_GAP_lag_1 = 0;
h_pac_l_component1_var_AU_PI_M_lag_1 = 0;
h_pac_l_component1_var_AU_QM_GAP_lag_1 = 0;
h_pac_l_component1_var_AU_S_GAP_LAG_lag_1 = 0;
h_pac_l_component1_var_AU_S_GAP_lag_1 = 0;
h_pac_l_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_l_component1_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_l_component1_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_l_component1_var_AU_YHAT_NM_lag_1 = 0;
h_pac_l_component1_var_AU_YHAT_US_lag_1 = 0;
h_pac_l_component2_constant = -3.923154109270485e-07;
h_pac_l_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_l_component2_var_AU_DPCOM_lag_1 = 4.063075526972546e-06;
h_pac_l_component2_var_AU_DPOP_BAR_lag_1 = 0.3625030470162215;
h_pac_l_component2_var_AU_G_GAP_lag_1 = 0.0004008216870119323;
h_pac_l_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_l_component2_var_AU_I_GAP_lag_1 = -4.775729764677153e-05;
h_pac_l_component2_var_AU_L_HAT_lag_1 = -0.1340074087102686;
h_pac_l_component2_var_AU_PIBAR_lag_1 = 3.448753299801594e-07;
h_pac_l_component2_var_AU_PI_GAP_lag_1 = 6.370861340073515e-05;
h_pac_l_component2_var_AU_PI_M_lag_1 = 2.828293275031183e-07;
h_pac_l_component2_var_AU_QM_GAP_lag_1 = 6.65463275228238e-05;
h_pac_l_component2_var_AU_S_GAP_LAG_lag_1 = 1.05239635484585e-07;
h_pac_l_component2_var_AU_S_GAP_lag_1 = -6.540825100847186e-08;
h_pac_l_component2_var_AU_U_GAP_lag_1 = -0.001857182152311908;
h_pac_l_component2_var_AU_YHAT_DW_GAP_lag_1 = -7.019705487705927e-06;
h_pac_l_component2_var_AU_YHAT_NMK_GAP_lag_1 = 0.0003641890649559807;
h_pac_l_component2_var_AU_YHAT_NM_lag_1 = 0.009640992967670053;
h_pac_l_component2_var_AU_YHAT_US_lag_1 = 1.655544592618873e-06;
pac_l_component1_pac_growth_neutrality_correction = -0.003449176900966799;
au_alpha_pg = 0.83116053125;
au_alpha_pib = 0.2324224094512766;
au_alpha_pih = 0.4225499968053246;
au_b_ecm_pc = 0.06226612419478425;
au_b_ecm_pib = 0.1349284442040894;
au_b_ecm_pih = 0.07000000000000001;
au_beta_pib_m = 0.1512120969517429;
au_beta_pih_m = 0;
au_cpi_trad_w = 0.35;
au_cpi_w_en = 0.07000000000000001;
au_cpi_w_food = 0.17;
au_cpi_w_rent = 0.065;
au_delta_trad_pcom = 0.15;
au_delta_trad_pm = 0.85;
au_delta_trad_s = 0.1;
au_ecm_pac_pq = 0.05;
au_en_ecm = 0.0317;
au_en_omega = 0.3656;
au_en_rho = 0.1518;
au_food_ecm = 0.06950000000000001;
au_food_omega = 0;
au_food_rho = 0.3667;
au_gamma_yed_w = 0.3;
au_gstpt_lr = 1;
au_gstpt_sr = 0.403760738641407;
au_lambda_yed = 0.5;
au_m9b_lvl = -97.21662599486697;
au_pc_alpha = 0.3075748721875259;
au_pc_en = 0.0464772840023794;
au_pc_food = 0.09648926180206789;
au_pc_lvl0 = -1.680509757693674;
au_pc_rho = 0.07725161485149572;
au_pc_sm = 0.02030417165495884;
au_pc_wdw = 0.17655;
au_pc_wl = 0.229063;
au_pc_wmn = 0.010275;
au_pc_wn = 0.079612;
au_pg_eff_on = 1;
au_pib_wmn = 0.024843;
au_pib_wnk = 0.016901;
au_pib_wq = 0.678;
au_pih_wmn = 0.01996;
au_pih_wnk = 0.013869;
au_pih_wq = 0.9626;
au_piss_au = 0.625;
au_pme_w = 0.8;
au_pmne_alpha = 0.2062416673176695;
au_pmne_ecm = 0.1567377033308431;
au_pmne_rho = 0.1380038249850327;
au_pmne_sr = 0.6379251760554978;
au_pmne_w = 0.44;
au_pq_c0 = 7.755692929523097;
au_pq_hat_gst = 0;
au_pq_hat_i = -0.021;
au_pq_hat_pi = 0.007;
au_pq_hat_rho = 0.334;
au_pq_hat_tw = 0.01;
au_pq_hat_u = -0.021;
au_pq_hat_w = 0.4367;
au_pq_hat_y = 0.043;
au_pq_mgn_c = 0.01568326540052636;
au_pq_mgn_m = -0.02443163026220277;
au_pq_pac_L1 = 0.5880657935904949;
au_pq_pitar = 0.3796876754458602;
au_pq_rer = 0.001299961195188203;
au_pq_uck_sr = 0.001878;
au_pq_ulc_sr = 0;
au_pq_ygap_sr = 0.09;
au_pqm_alpha0 = 1.023674382771495;
au_pqm_alpha1 = -0.02224649101479794;
au_pqm_rho = 0.2226;
au_prod_pub = 0;
au_pxa_c0 = 0.5452679563958057;
au_pxa_c1 = -0.2740660983460368;
au_pxa_ecm = 0.4056870984258137;
au_pxa_f0 = 0.1936662060227672;
au_pxa_rho = 0.272532688070137;
au_pxa_wc = 0.3733136264715864;
au_pxa_wf = 0.5588491598064964;
au_pxn_c0 = 0.2179053613874743;
au_pxn_ecm = 0.07484412861773067;
au_pxn_f0 = 0.03179368912582427;
au_pxn_m0 = 0.09986376430114742;
au_pxn_rho = 0.05624777050336829;
au_pxn_wc = 0.2803407809206156;
au_pxn_wf = 0.1347728076630368;
au_pxn_wm = 0.1025678220410856;
au_pxr_b0 = 0.6237535655863111;
au_pxr_b1 = -0.223425420216028;
au_pxr_ecm = 0.07553767303832333;
au_pxr_rho = 0.357894077678374;
au_pxr_wb = 0.9021184411022226;
au_rho_pg = 0;
au_rho_pib = 0.2256087178868768;
au_rho_pih = 0.3180391515229851;
au_rho_wm = 0.7056;
au_rho_wnmk = 0.1957;
au_rp_qg0 = -0.188573130563373;
au_rp_qm0 = 0.4190913605744218;
au_tau_gst_rho = 0.9;
au_tau_gst_y = 0;
au_theta_wm = 0.0013;
au_theta_yed = 0.4286;
au_xd_lvl = 421.2669471207807;
h_pac_pq_component1_constant = 0.002372155376301879;
h_pac_pq_component1_var_AUX_DIFF_10_lag_1 = -0.0008458072209254073;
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
h_pac_pq_component1_var_AU_TAU_GST_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_YHAT_DW_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_YHAT_NMK_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_YHAT_NM_lag_1 = 0;
h_pac_pq_component1_var_AU_YHAT_US_lag_1 = 0;
h_pac_pq_component2_constant = 0.0001050450110564662;
h_pac_pq_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_pq_component2_var_AU_DPCOM_lag_1 = 0.001766494995097407;
h_pac_pq_component2_var_AU_G_GAP_lag_1 = 0.0010316022360271;
h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_pq_component2_var_AU_I_GAP_lag_1 = -0.001297763349889251;
h_pac_pq_component2_var_AU_PIBAR_lag_1 = -0.0002164985039763008;
h_pac_pq_component2_var_AU_PIW_GAP_lag_1 = 0.003040589343943812;
h_pac_pq_component2_var_AU_PI_GAP_lag_1 = 0.001912962066112456;
h_pac_pq_component2_var_AU_PI_M_lag_1 = 4.842648628595496e-05;
h_pac_pq_component2_var_AU_PQ_HAT_lag_1 = -0.0482847126236334;
h_pac_pq_component2_var_AU_QM_GAP_lag_1 = 0.002789276806210181;
h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1 = -2.527741198721748e-05;
h_pac_pq_component2_var_AU_S_GAP_lag_1 = 1.517907394652071e-05;
h_pac_pq_component2_var_AU_TAU_GST_GAP_lag_1 = 0;
h_pac_pq_component2_var_AU_U_GAP_lag_1 = 0.0001404899548848929;
h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1 = 0.00466077877320823;
h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1 = 0.00235171323068457;
h_pac_pq_component2_var_AU_YHAT_NM_lag_1 = 0.01512648925707286;
h_pac_pq_component2_var_AU_YHAT_US_lag_1 = 1.833633623255356e-05;
pac_pq_component1_pac_growth_neutrality_correction = 0.03330883668854656;
au_ecm_pac_w = 0;
au_w_anchor = 0.72;
au_w_hom = 1;
au_w_index = 0.14;
au_w_kappa = 917.0283152662644;
au_w_pac_L1 = 0.14;
au_w_prod_sr = 0.86;
au_w_prod_tr = 1;
au_w_rw_gap = 0;
au_wage_mspill = 0.007816;
au_wage_tar_const = -7.747004579121445;
au_ecm_pac_x = 0.1853035248092053;
au_ecm_xag = 0.1017583880527578;
au_ecm_xres = 0.722188706944317;
au_exp_tar_const = 3.22536719309012;
au_g_x = 0.5536810775594332;
au_mn_xres_c = 0.735062;
au_mnio_c = 0.010275;
au_mnio_gc = 0.00617;
au_mnio_gi = 0.020905;
au_mnio_ibx = 0.024843;
au_mnio_ih = 0.01996;
au_mnio_xag = 0.009578;
au_mnio_xnr = 0.059702;
au_psi_qm = 0;
au_psi_qm_wd = 0.1987;
au_rho_qm = 0.6352;
au_x_do = 0.3007012749139946;
au_x_fx = 0;
au_x_pac_L1 = -0.2213160292581374;
au_x_us = 0;
au_xag_a = 0.3750805178480579;
au_xag_const = -0.7367086310604588;
au_xdd_c = 0.00678095;
au_xdd_g = 0.001234;
au_xdd_ib = 0.00322959;
au_xdd_ih = 0.0011976;
au_xdd_x = 0.0149255;
au_xnr_gamma = 0.5357392081313632;
au_xnr_tau = -0.4413075435228975;
au_xnr_wdr = 1;
au_xres_a = 0.8822066724059119;
au_ecm_pac_m = 0.3037049987822274;
au_g_m = 0.5536810775594332;
au_gamma_m_e_w = -0.01499178590909091;
au_gamma_m_ne_w = -0.7935240865227273;
au_imp_tar_const = -0.5239472263471677;
au_imp_tar_shift = 0.104401732823588;
au_m_abs = 1;
au_m_pac_L1 = 0.0804;
au_wm_e = 0.07890413636363636;
au_wm_ne = 0.9210958636363636;
chi_m_cyc_w = 0.857633;
w_iad_c = 0.5146111234838946;
w_iad_e_c = 0.7956343849973438;
w_iad_e_g = 0.07818227666952961;
w_iad_e_ibm = 0.01042874206716848;
w_iad_e_ibnm = 0.03923193444315761;
w_iad_e_ig = 0.01281824711934217;
w_iad_e_ih = 0.003261795179183132;
w_iad_e_x = 0.06044261952427499;
w_iad_g = 0.08331894256909451;
w_iad_ibm = 0.03720617710509342;
w_iad_ibnm = 0.1399660948239229;
w_iad_ig = 0.04573114931828882;
w_iad_ih = 0.04751761596716478;
w_iad_xag = 0.006226351375261983;
w_iad_xnr = 0.08249735490527166;
w_iad_xres = 0.04292519045200726;
au_a_d2y_to = 0.1;
au_a_to_ph = 0.5;
au_a_to_r = 0.5;
au_a_to_stamp = 1.5;
au_alpha_bG_y = 0;
au_alpha_fw_i = 0;
au_alpha_fw_y = 0.1;
au_alpha_tr_payg = 0;
au_alpha_tr_tauG = 0.743036750483559;
au_alpha_tr_u = 0.3;
au_alpha_wth_payg = -0.4;
au_b_ig = 0.4347943218682883;
au_beta_nmk_c = -0.2555198152076967;
au_beta_nmk_xed = 0.08;
au_c_share_sav = 0.826;
au_chi_cit_gos = 0.1207927349375271;
au_chi_gnmk = 1;
au_chi_roy_vn = 0.09883041949434034;
au_cit_ygap = 0;
au_d2y_ss = 5.9098;
au_delta_k_g = 0.01229;
au_dep2y_ss = 3.1939;
au_dis_tax = -0.3967851099830795;
au_ecm_pac_g = 0.05;
au_fisc_tar_const = -1.674398500333708;
au_fw_vb = -0.08938;
au_fw_ve = -0.23128;
au_g_g = 0.5536810775594332;
au_g_ih = 0.5536810775594332;
au_g_pac_L1 = 0;
au_g_share = 1;
au_g_y = 0.5536810775594332;
au_gosm_y0 = 0.0521935299134105;
au_ig_tar_const = 0.2514800508916866;
au_kappa_debt = 0.2016;
au_kappa_dsr_d2y = 0.05;
au_kappa_fw = 0.5129;
au_kappa_ihq = 0;
au_kappa_nwy = 0.6887;
au_kappa_ph = 0.6887;
au_kappa_qk_g = 0.1079;
au_kappa_wG_stab = 0.25;
au_lh_anchor = 1.6674;
au_n_gi = 0.01506971382401212;
au_omega_dep = 0.7;
au_phi_db = 0.3;
au_phi_df = 0.15;
au_prop_launch = -4.676316664796165;
au_rho_blr = 0.9;
au_rho_cp = 0.85;
au_rho_d2y = 0.68;
au_rho_dep_inc = 0.2897;
au_rho_dsr = 0.2897;
au_rho_i_asset = 0.983;
au_rho_idep = 0.8;
au_rho_ig = -0.1368220165027352;
au_rho_mapi = 0.85;
au_rho_mapu = 0.8;
au_rho_nmk = 0.1363537336840409;
au_rho_nt = 0.95;
au_rho_stab_1 = 0.1;
au_rho_stab_2 = 0.1;
au_rho_tau_CIT = 0.9399999999999999;
au_rho_to = 0.75;
au_rho_tr = 0.5;
au_rho_wealth_smooth = 0.98;
au_rho_wlth = 0;
au_rs0 = 0.2681693475404633;
au_s_fw = 0.0625;
au_she_gx0 = 0.2743876716291631;
au_tauG_ygap = 0.05;
au_tau_G_ss = 0.065;
au_theta_fw = 0.05;
au_vnm_y0 = 0.06270199598825218;
au_w_F_ss = -7;
au_w_G_ss = -0.9;
au_w_N_ss = 0;
au_w_bG_cit = 0.2;
au_w_bG_payg = 0.47;
au_w_c = 0.55;
au_w_gc = 0.2;
au_w_gi = 0.04;
au_w_ib = 0.13;
au_w_ih = 0.06;
au_w_nm_g = 0.577098;
au_w_qn_nmk = 0.1849;
au_w_sav_l = 0.896;
au_w_sav_p = 0.132;
au_w_sav_t = 0.154;
au_yhat_nmkdem_const = 0.2328642021660751;
au_a3_nem = 0.1762;
au_alpha_h_y = 0.09165312732141041;
au_alpha_lfp_u = -0.075;
au_b_xres = 0;
au_beta_dw_c = 0.053;
au_ces_alpha = 0.35;
au_ces_gamma_l = -2.469849519715455;
au_ces_kl0_nm = -0.8506122986220443;
au_ces_sigma = 0.5366;
au_chi_ivm = 1;
au_chi_ivmcap = 1;
au_chi_wdrcap = 1;
au_chi_xdd = 1;
au_chi_xsup = 1;
au_delta_h = 0.00718;
au_delta_k = 0.0134;
au_eta_xm = 1;
au_g_c = 0.5536810775594332;
au_g_pop = 0.35;
au_kappa_qh = 1;
au_kappa_xq = 0.24;
au_lambda_h = 0.1;
au_lambda_iv = 0.2553;
au_ldsh_c = 0.5131994492902392;
au_ldsh_gc = 0.2282929284120201;
au_ldsh_gi = 0.03987641912844318;
au_ldsh_ibm = 0.02823188140582534;
au_ldsh_ibt = 0.1515369763289161;
au_ldsh_ih = 0.05445049831227187;
au_ldsh_m = 0.2418833930698066;
au_ldsh_x = 0.1018605577966463;
au_lfpstar_rho = 0.97;
au_m_cnr = 0.583593099397;
au_m_crent = 0.1438065284668316;
au_m_g = 0.310886456482;
au_m_gi = 0.686627188928;
au_m_ib = 0.625309159306;
au_m_ih = 0.766969862411;
au_m_xag = 0.332606961056;
au_m_xoth = 0.6456148135882658;
au_m_xres = 0.176129566508;
au_n_cnr = 0.09268101196038105;
au_n_crent = 0.001526014168971781;
au_n_ib = 0.01583734902666733;
au_n_ih = 0.01227894384756588;
au_n_q_ag = 0.25;
au_n_q_m = 0.2414;
au_n_q_nmk = 0.2538;
au_n_xag = 0.00560632637391759;
au_n_xoth = 0.05870080165504706;
au_n_xres = 0.005336947217688293;
au_o_cst_c = 0.017809337548;
au_o_cst_g = 0.023313814201;
au_o_cst_ib = 0.225677161498;
au_o_cst_x = 0.026296925979;
au_o_gds_c = 0.061002559327;
au_o_gds_g = 0.029055167573;
au_o_gds_ib = 0.074922083956;
au_o_gds_x = 0.066187871437;
au_o_svc_c = 0.409104754443;
au_o_svc_g = 0.258517474708;
au_o_svc_ib = 0.324709913852;
au_o_svc_x = 0.298295524453;
au_od_rent = 0.8115301169375598;
au_phi_lfp = 1;
au_phi_mcapex_dom = 0.625309159306;
au_phi_mcapex_nmk = 0.01583734902666733;
au_phi_msub = 1;
au_psi_iv = 0.1978;
au_qm_els0 = 9.052780035159373;
au_rho_abs = 0.9;
au_rho_ag = 0.6766;
au_rho_dw = 0.945;
au_rho_h = 0.8301850578716891;
au_rho_hd = 0.714;
au_rho_lfp = 0.85;
au_rho_ustar = 0.97;
au_rho_ynm = 0.3;
au_rhoh_star = 0.9;
au_s_div_cst = 0.129752;
au_s_div_gds = 0.138829;
au_s_div_svc = 0.731419;
au_theta_dem = 0;
au_theta_tilt = 0.05;
au_u_star_ss = 4.5;
au_w_ib_m = 0.21;
au_w_m = 0.23;
au_w_m_e = 0.07890413636363636;
au_w_m_ne = 0.9210958636363636;
au_w_qn_ag = 0.0213;
au_w_qn_m = 0.118;
au_w_qn_nm = 0.583;
au_w_x_ag_val = 0.040509;
au_xres_leff = 0.49;
au_tlsp_cnr = 0.096257;
au_tlsp_crent = 0.019415;
au_tlsp_ibx = 0.071871;
au_tlsp_ih = 0.124604;
au_tlsp_gc = 0.006683;
au_tlsp_gi = 0.011075;
au_tlsp_x = 0.012926;
au_tlsp_inv = -0.030399;
au_x_qm_leff = 0.49;
au_share_n_m = 0.01525473485743031;
au_share_n_nmk = 0.3065984157421058;
au_share_n_ag = 0.02918777640636359;
au_w_ag_x = 0.7;
au_sh_dist0 = 0.4611150381605833;
varexo
	X_AU_YGAPREF
	X_AU_RWREF
	X_AU_UREF
	X_AU_RKBREF
	X_AU_IBHREF
	X_AU_GSCREF
	X_AU_PDREF
	X_AU_FRBREF
	X_AU_RUREF
	X_AU_SPREF
	X_AU_NFREF
	X_AU_AGSREF
	X_AU_HHNREF
	X_AU_HHIREF
	X_AU_HHHREF
	X_AU_HHYREF
	X_AU_HHWREF
	X_AU_HHDREF
	X_AU_QMREF
	X_AU_GNMREF
	X_AU_QREF
	X_AU_KNMREF
	X_AU_GKREF
	X_AU_DWHREF
	X_AU_YHDREF
	X_AU_KHREF
	X_AU_RYREF
	X_AU_CITREF
	X_AU_TGRREF
	X_AU_TGXREF
	X_AU_HYREF
	X_AU_KDREF
	X_AU_OWNREF
	X_AU_TBNREF
	X_AU_PBWREF
	X_AU_YHPREF
	res_AU_PCDV_L
	X_AU_GAREF
	X_AU_NMKXREF
	X_AU_NMSREF
	X_AU_YHREF
	X_AU_PCREF
	X_AU_RPREF
	AU_EFF_L
	AU_ELSQ_BAR
	AU_ESH_AG
	AU_ESH_M
	AU_ESH_MKT
	AU_ESH_NMK
	AU_G_GAP
	AU_G_IAD
	AU_G_QNM
	AU_G_WORLD
	AU_HMKT_REL_L
	AU_IB_AG
	AU_IV_FARM
	AU_LSUP_L
	AU_M_SHIFT
	AU_NADJ_AG
	AU_NADJ_M
	AU_NADJ_NMK
	AU_NSUP_L
	AU_PADJ_AG
	AU_PADJ_C
	AU_PADJ_DW
	AU_PADJ_G
	AU_PADJ_IB
	AU_PADJ_IG
	AU_PADJ_IH
	AU_PADJ_IMP
	AU_PADJ_M
	AU_PADJ_NM
	AU_PADJ_NMK
	AU_PADJ_X
	AU_PADJ_XAG
	AU_PADJ_XNR
	AU_PADJ_XRES
	AU_PBULK_W
	AU_PITAR_DEV
	AU_POP_L
	AU_PROPADJ
	AU_P_FARM_USD_L
	AU_QADJ_AG
	AU_QADJ_DW
	AU_QADJ_M
	AU_QADJ_NM
	AU_QADJ_NMK
	AU_QM_TREND
	AU_REST_DEM
	AU_SD
	AU_SDN_S
	AU_S_BAR_REF
	AU_UBAR
	AU_WDR_DD_BAR
	AU_WDR_L
	AU_XNR_TR
	AU_XR_M
	AU_XR_TLS
	AU_XUSD_W
	res_AU_ABS
	res_AU_BLR
	res_AU_B_G
	res_AU_CN
	res_AU_COE
	res_AU_D2Y
	res_AU_DEP_INC
	res_AU_DLN_KM
	res_AU_DLN_PH
	res_AU_DSR
	res_AU_DWS
	res_AU_DY_BAR
	res_AU_EPS_Q
	res_AU_E_L
	res_AU_FW
	res_AU_G
	res_AU_G_O
	res_AU_HD_GAP
	res_AU_HH_COR
	res_AU_HH_DIR
	res_AU_HH_OCOR
	res_AU_H_GAP
	res_AU_H_STAR_GAP
	res_AU_I10Y
	res_AU_IAD_E_L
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
	res_AU_INC_OUT_GAP
	res_AU_IV_STOCK
	res_AU_I_DEP
	res_AU_I_GAP
	res_AU_I_LH
	res_AU_I_US
	res_AU_KB
	res_AU_KB_AG
	res_AU_KB_NM
	res_AU_KH
	res_AU_LEV
	res_AU_LFP_GAP
	res_AU_LFP_STAR
	res_AU_L_MKT
	res_AU_L_O
	res_AU_M
	res_AU_MAPI
	res_AU_MAPU
	res_AU_M_O
	res_AU_NFA_BAR
	res_AU_NFA_GDP
	res_AU_NMKS
	res_AU_NMK_RESID
	res_AU_NMK_TREND
	res_AU_PCM_F_L
	res_AU_PCOM
	res_AU_PCOM_BAR
	res_AU_PCOM_STEP
	res_AU_PIBAR
	res_AU_PIBAR_US
	res_AU_PIW_GAP
	res_AU_PI_AU_CORE
	res_AU_PI_AU_EN
	res_AU_PI_AU_FOOD
	res_AU_PI_AU_RENT
	res_AU_PI_C
	res_AU_PI_G
	res_AU_PI_GAP
	res_AU_PI_IB
	res_AU_PI_IH
	res_AU_PI_M_E
	res_AU_PI_M_NE
	res_AU_PI_Q_DW
	res_AU_PI_Q_M
	res_AU_PI_US_GAP
	res_AU_PI_W_M
	res_AU_PI_W_NMK
	res_AU_PI_XAG
	res_AU_PI_XNR
	res_AU_PI_XRES
	res_AU_PQ_C
	res_AU_PQ_NM
	res_AU_PQ_O
	res_AU_PROP_H
	res_AU_P_FUEL_USD_L
	res_AU_P_OIL_USD_L
	res_AU_QM_GAP
	res_AU_RKB_GAP
	res_AU_S_BBB
	res_AU_S_COE
	res_AU_S_GAP
	res_AU_S_LB
	res_AU_TAU_G
	res_AU_TAU_STAMP_GAP
	res_AU_TB_GAP
	res_AU_TO
	res_AU_TP
	res_AU_TR_H
	res_AU_UC_TREND
	res_AU_USTAR
	res_AU_USTP_GAP
	res_AU_U_GAP
	res_AU_W
	res_AU_WEALTH
	res_AU_WT_H
	res_AU_W_G
	res_AU_W_O
	res_AU_X_AG
	res_AU_X_AG_O
	res_AU_X_NR
	res_AU_X_NR_O
	res_AU_X_RES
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
	res_b_lhat
	res_b_pqhat
	res_bs_g_gap
	res_bs_i_gap
	res_bs_i_gap_lag
	res_bs_pi_gap
	res_bs_qm_gap
	res_bs_s_gap
	res_bs_s_gap_lag
	res_bs_u_gap
	res_bs_yhat_dw_gap
	res_bs_yhat_nm
	res_bs_yhat_nmk_gap
	res_bs_yhat_us
	res_c_taupayg
	res_fisc_taucit
	res_pq_taugst
;
@#ifdef InvertModel
    @#if InvertModel
        @#include "model-inversion-setup.inc"
    @#endif
@#endif
au_nlive = 1;   // ROW N1.12: 1 = the live legs of the employment target; 0 switches them off
au_n_mkt_w = 1;   // ROW IG5: IMPOSED 1 -- the host IS market employment (production's clone weight share_n_nm - share_n_nmk - share_n_ag retired)
au_n_rw = 0;   // REVIEW ROW 3.2a (R434, register §1.-1168): the real-wage leg OFF. Since ROW WP3 AU_RW_L is minus the MARKUP gap, so the leg hired into a cost push; a relative-factor-price leg is the open design. [superseded] -au_ces_sigma*(1-au_l_hat_rho) (ROW N1.14b)
au_c_tg = 1;   // REVIEW ROW 1.4 (R434): the public share of the trading gain. [superseded] 0 (ROW CT)   //   // ROW CT (R404, register §1.-1119): off, AU_YH_DIS_REP carries the terms of trade; was 1 (ROW DH5.2, R135)
au_tg_res = au_chi_cit_gos + au_chi_roy_vn;   // REVIEW ROW 1.4: company tax + royalties. [superseded] 1 - au_phi_fo   //   // ROW DH5.2: the RESIDENT share of mining value added, the model's own
au_tg_rp0 = 0.845140222287476;   // ROW DH5.2: launch relative price AU_VN_M/(AU_Q_M*P_C), READ from data/dbase_updated.mat row 134
au_tgm_res = w_iad_c;   // ROW DB5.3 (R202): consumption's share of imports, the model's own import-content weight (CALIBRATED, IR8.2/R187)
au_tgm_on = 1;   // ROW DB5.3: the import-income gap term ON (auspac_baseline sets 0 for one no-shock simulation to read X_AU_RPREF)
au_cty_on = 1;   // ROW CT (R404): the income ratio on actual income
au_ctw_on = 0;   // TEST ROW CT: the real-wealth leg
au_dwei_on = 1;   // ROW DW1: the dwelling real rates read EXPECTED inflation in gap form (auspac_baseline sets 0 for the reference simulation)
au_c_tgm = 0;   // REVIEW ROW 1.4: the import mirror off (measured real income carries cheaper imports)
au_rkb_wcash = 0.25;   // REVIEW ROW 4.4: CALIBRATED, the archived reference's cash-rate share of the business cost of debt
au_gm_on = 1;   // REVIEW ROW GM: market potential reads the market share of trend heads, gap form (auspac_baseline sets 0 for one no-shock simulation to read X_AU_NMSREF)
au_gn_on = 1;   // REVIEW ROW GN: the long-run unit elasticity of non-market heads, gap form (auspac_baseline sets 0 for one no-shock simulation)
au_gn_rho = 0.95;   // REVIEW ROW GN: ESTIMATED (grid; least squares on the heads' history with the long-run elasticity imposed 1)
au_ga_on = 0;   // ROW LG (register 1.-1215): OFF, the leg has no reference-model counterpart; [superseded] 1   // REVIEW ROW GA: the equilibrium real exchange rate reads public absorption, gap form (auspac_baseline sets 0 for one no-shock simulation)
au_ga_theta = 2.15959;   // ROW UF (R479): CALIBRATED on R0's own internal balance (stages/S11.md); [superseded] 0 (ROW EM)   //   // ROW EM (R471, 2026-11-24): ZERO, the spread integral closes the public-absorption arm (stages/S3E.md) [superseded] 1.8; REVIEW ROW GA: CALIBRATED (not identified on history); % of real appreciation per 1 % of GDP of government consumption above target; ROW GA5 (programme A3, R448 and R452): re-calibrated under the same rule on the model with the investment rows IKN, IQ and IY [superseded] 1.7 (ROW GA4), 1.0 (ROW GA3), 1.2 (ROW GA2)
au_ga_rho = 0.9;   // REVIEW ROW GA: CALIBRATED, the value of au_rho_wdrcap
au_ga_sh = 0.2233;   // REVIEW ROW GA: the share of government consumption in GDP (0.228 in the launch quarter)
au_pcib_theta = 0.185552;   // ROW UF (R479): CALIBRATED on R0's own internal balance (stages/S11.md); ROW OE3 (register 1.-1238): the long-run total with au_theta_rer_com, 0.3996, is not rejected by the levels regression of the real TWI on the real commodity price (0.404, NW s.e. 0.039; DOLS 0.424, NW t against the total +0.68; programme OB evidence/OE3_P.txt); the split between the two parts stays calibrated; [superseded] 0 (ROW EM)   //   // ROW EM (R471, 2026-11-24): ZERO, the spread integral closes the commodity arm (stages/S3E.md) [superseded] 0.211; REVIEW ROW AB: CALIBRATED by the solved-level rule (R0 unemployment gap zero at 100 years after a permanent commodity rise); real appreciation per 1 of log commodity trend, the slower part
au_pcib_rho = 0.944;   // REVIEW ROW AB: CALIBRATED, the speed of the slower part (a three-year half-life)
au_yp_on = 1;   // REVIEW ROW 2.3: the income expectation counts a sustained change in the income ratio in full (auspac_baseline sets 0 for one no-shock pass)
au_yp_rho = 0.95;   // REVIEW ROW 2.3: CALIBRATED, the discount factor of the MCE income recursion
au_cei_on = 1;   // REVIEW ROW 4.1: the consumption target's real rate reads EXPECTED inflation, gap form (auspac_baseline sets 0 for one no-shock pass)
au_bw_on = 1;   // REVIEW ROW BW: the mining VA price reads the world bulk price wedge (deviation from its reference path)
au_tbn_on = 1;   // REVIEW ROW TB: net foreign assets accumulate the nominal trade balance, gap form (auspac_baseline sets 0 for one no-shock pass)
au_own_on = 1;   // ROW CO8.E1: the owners' income on the nominal layer, gap form (auspac_baseline sets 0 for one no-shock pass)
au_kd_on = 1;   // REVIEW ROW KD: the market VA price target reads capital deepening, gap form (auspac_baseline sets 0 for one no-shock pass)
au_hy_on = 1;   // ROW A1: the household income ratio is taken from household potential, the object the target adds back (FR-BDF form), gap form (auspac_baseline sets 0 for one no-shock pass)
au_trx_on = 1;   // ROW TR: household transfers read the whole budget stabiliser and the target's trading-gain add-on is held on its reference path, gap form (auspac_baseline sets 0 for one no-shock pass)
au_owd_on = 1;   // ROW C2: the foreign owners are paid on the mining surplus net of depreciation (0: gross, the form before the row)
au_cti_on = 1;   // ROW CT: a change in company tax is paid by owners, residents out of property income and the foreign owners of mining out of theirs, gap form (0: paid by no account, the form before the row)
au_ry_on = 1;   // ROW RY: residents' property income moves with their share of the mining surplus net of royalties, gap form (0: gross of royalties, the form before the row)
au_ihk_on = 1;   // ROW IHK: the dwelling-investment target carries the dwelling stock, gap form (0: a flow target, the form before the row)
au_ih_k = 1.5;   // ROW IHK: CALIBRATED, the target's loading on the log dwelling stock (the data's point value about 1.5, not identified)
au_dwi_on = 1;   // ROW DW: household income counts the operating surplus of dwellings owned by persons, gap form (0: it reaches no account, the form before the row)
au_w_sav_d = 0.132917696314;   // ROW DW: CALIBRATED from data, GOS of dwellings owned by persons over gross disposable income (ABS 5206 A2303373F / A2302939L, SA, mean of the last eight quarters)
au_cwg_on = 1;   // ROW CW: the consumption wage leg nets the trend step (0: the change of the gap, the form before the row)
au_gk_on = 1;   // ROW GK: the government-consumption target follows aggregate potential in deviations (0: non-market potential, public capital included, the form before the row)
au_uipus_on = 1;   // ROW UIP: the R0 exchange-rate present value prices the live US rule (0: the frozen literal alone)
au_uip_us_x = -(0.08)*(au_alpha_i_us*(0.92*au_kappa_pi_us/((1-0.92*au_lambda_pi_us)*(1-0.92*0.9531690168784704)))+au_beta_i_us*(1/(1-0.92*0.9531690168784704)-1))+0.294788007862/100;   // ROW UIP: DERIVED, the live rule US leg per percent of gap less the part the literal carries
au_inv_kn_on = 1;   // ROW IKN: the business-investment scale carries the capital part of market potential, gap form (0: trend efficiency labour alone, the form before the row)
au_inv_kn = 1;   // ROW IKN: IMPOSED, the references' unit scale on output (the data's free loading does not reject it)
au_inv_k_on = 1;   // ROW IQ: the business-investment target carries the q gap (the stock against the desired stock), gap form (0: a flow target, the form before the row)
au_binv_k = 0.75;   // ROW IQ: CALIBRATED, the target's loading on the q gap (the data's point 0.36, s.e. 0.46: not identified; forward walls W2 and W3e fail at that point, the value is the walls' window, register 1.-1187)
au_inv_y_on = 1;   // ROW IY: the investment companions read the LEVEL market gap, gap form (0: the demand-growth filter AU_YHAT_NM, the form before the row)
au_feer_qm_on = 1;   // ROW FQ: the FEER reads a mining-capacity step at au_feer_qm, gap form (0: at one, the form before the row)
au_feer_qm = 0.186;   // ROW FQ: the FEER's weight on a mining-capacity step (0: relative supply only; the resource-export effect runs through the trade balance and net foreign assets)
au_dis_tax_np = -0.3586666666666666;   // ROW MC6 (register 1.-1222): DERIVED, the after-tax scale -0.70 less the two-way labour share 0.853333 x au_alpha_wth_payg
au_hh3_on = 1;   // ROW HH3 (R458): 1 = the consumption target reads the three household stocks in place of the wealth gap, gap form (0: the form before the row)
au_hh_np = 1;   // ROW HH3 (R458): 1 = disposable income is NON-PROPERTY income (property income and the dwelling surplus out), gap form (0: the form before the row)
au_hh_gn = 0.0095;   // ROW HH3: propensity on liquid assets net of debt over annual income (CALIBRATED at the wealth sensitivity before the row; the RBA state-panel values fail wall W3e)
au_hh_gi = 0.0095;   // ROW HH3: propensity on illiquid financial assets (CALIBRATED as au_hh_gn; the RBA state-panel 0.035 fails wall W3e)
au_hh_gh = 0.0095;   // ROW HH3: propensity on housing (CALIBRATED as au_hh_gn; the RBA state-panel 0.024 fails wall W3e)
au_hh_sc = 1.083;   // ROW HH3: consumption over non-property income (data share, latest eight quarters)
au_hh_sih = 0.168;   // ROW HH3: household capital formation over non-property income (data share, ABS 5232 Table 33)
au_hh_sdiv = 0.039;   // ROW HH3: dividends over non-property income (data share)
au_hh_simp = 0.124;   // ROW HH3: imputed interest over non-property income (data share); accrues to illiquid assets
au_hh_sdw = 0.171;   // ROW HH3: the dwelling surplus over non-property income (data share)
au_hh_ssup = 0.10;   // ROW HH3: employer contributions to illiquid assets over labour income (CALIBRATED, the statutory rate)
au_hh_dl = 2.501;   // ROW HH3: household liabilities over ANNUAL non-property income, 2026Q2 (ABS 5232 Table 35)
au_hh_dd = 1.429;   // ROW HH3: currency and deposits over annual non-property income, 2026Q2
au_hh_kl = 0.155;   // ROW HH3: ESTIMATED speed of the effective rate on liabilities toward the mortgage rate (s.e. 0.023; long run one imposed)
au_hh_kd = 0.121;   // ROW HH3: ESTIMATED speed of the effective rate on deposits toward the deposit rate (s.e. 0.026, on the cash rate; long run one imposed)
au_hh_nla0 = -1.072;   // ROW HH3: liquid assets net of debt over annual non-property income, 2026Q2
au_hh_ifa0 = 5.006;   // ROW HH3: illiquid financial assets over annual non-property income, 2026Q2
au_hh_ha0 = 8.654;   // ROW HH3: residential land and dwellings over annual non-property income, 2026Q2
au_hh_g = 0.013;   // ROW HH3: trend nominal income growth a quarter (CALIBRATED, the 2000-2019 mean)
au_hh_dep = 0.002;   // ROW HH3: depreciation of the housing stock a quarter (CALIBRATED)
au_ags_on = 1;   // REVIEW ROW CO7: the unshipped harvest goes to an in-transit stock, gap form (auspac_baseline sets 0 for one no-shock pass)
au_ags_d = 0.480509;   // REVIEW ROW CO7: the stock's draw-down speed, CALIBRATED at the diagonal-weight fit with omega = 1 imposed; weakly identified, 0.48 to 0.81 by procedure (tools/co7_t0.py)
au_ags_cx = 0.5120486727827404;   // REVIEW ROW CO7: farm VA per $ of farm exports = Check IOA alpha_xag on the launch quarter, COMPUTED in this build (ROW AF1.a; asserted there, S6)
au_cyx_on = 1;   // ROW CO2 (programme CO): the income expectation forecasts the live income leg AU_PV_YH, gap form (AUSPAC_CYX=ported: 0; auspac_baseline sets 0 for one no-shock pass)
au_cyx_y1 = 0.03508065536604114;   // ROW CO2: coefficient on AU_YHD(-1), computed from this joint (w*(d0-d1) - h_y)
au_cyx_y2 = -0.06835658548116004;   // ROW CO2: coefficient on AU_YHD(-2), -d0*w
au_cyx_p1 = 0.1106075317285467;   // ROW CO2: coefficient on AU_YHP(-1), d0*(1-w) + d1*w
au_cyx_p2 = -0.05164341451884002;   // ROW CO2: coefficient on AU_YHP(-2), -d0*(1-w)
au_em_on = 1;   // ROW EM (R471): the spread integral in the equilibrium real exchange rate, gap form (auspac_baseline sets 0 for one no-shock simulation)
au_em_a = 0;   // ROW SD (register 1.-1220): ZERO, the integral gets no input; [superseded] 1.0   // ROW EM: CALIBRATED, EMMA's 0.25 per annual point of spread a quarter, in %/q units (% of real rate per %/q of spread)
au_em_b = 0;   // ROW EU (R475): the hard-coded jump is replaced by the UIP expectation; [superseded] 3.0   //   // ROW EM: CALIBRATED, EMMA's 0.75 on the change of the spread, in %/q units
au_nfw_on = 1;   // ROW EM (R471): net foreign wealth in the consumption target, gap form (auspac_baseline sets 0 for one no-shock simulation)
au_c_nfa = 0.0197;   // ROW EM (2026-11-25, the principal: NFA in ONE private-net-worth aggregate, AUS-M VMZ): the household stocks' common loading au_hh_gn 0.0095 (per unit of annual non-property income) x nominal GDP / non-property income 2.076 (ABS 5206 / hh_account_q.csv, 2026Q2: 743.7 / 358.2 $bn); [superseded] 0.2 (a separate MPC of 0.10 on NFA). Stated limit: the household-financed part of NFA is also in AU_HH_NLA (no sector split of the foreign position)
au_em_s = 1;   // ROW EU (R475): the closure reads the rule's rate AU_I_SYS (0: the realised rate, row EM as landed)
au_ru_on = 1;   // ROW EU (R475): the real-rate UIP increment, gap form (auspac_baseline sets 0 for one no-shock simulation)
au_ru_k = (1-au_s_rho)/(1-0.92)/100;   // ROW EU (R475): DERIVED, the gap law's UIP loading at 1.0 of the discounted (0.92) expected sum of the real rate-gap spread
au_stc_on = 1;   // ROW ST: the commodity-cycle leg of the exchange-rate gap law inside row UF's branch (0: off, as from row UF to batch MD)
au_frb_on = 1;   // ROW UF (R478): 1 = FR-BDF's real-spread sum (discounted at 0.92) on this quarter's beliefs (0: row EU's gap law)
au_frs_on = 1;   // ROW UF (R478): the sum, GAP form (auspac_baseline sets 0 for one no-shock simulation)
au_em_lk = 0.98;   // ROW UF (R478): CALIBRATED, the integral's LEAK (half-life 34 quarters, inside W3e's bar 0.99288); 1 = the pure integral of rows EM/EU
au_fr_rho = au_s_rho;   // ROW UF (R478): PARTIAL ADJUSTMENT at the gap law's PORTED persistence (the reference's rho_s, financial_block_report.txt; native fit 0.866; label corrected by ROW OE3, register 1.-1238); MEASURED NEED: loading 1 with none failed forward walls W1 and W3e (chains UF3-UF6)
au_sp_rho = 0.3544026772756249;   // ROW UF (R478): ESTIMATED, the risk premium's AR(1) on its history (OLS through the origin; the root block)
au_pd_on = 0;   // ROW LG (register 1.-1215): OFF, the leg has no reference-model counterpart; [superseded] 1   // ROW UF (R479): the private-demand leg, gap form
au_pd_theta = 1.06434;   // ROW UF (R479): CALIBRATED on R0's own internal balance (stages/S11.md), % of real appreciation per 1 % shift of the consumption target
au_wd_on = 0;   // ROW SD (register 1.-1220): OFF, the world-demand correction of the trade term; [superseded] 1   // ROW UF (R479): the world-demand correction of the FEER leg
au_wd_theta = 0.100268;   // ROW UF (R479): CALIBRATED on R0's own internal balance (stages/S11.md), % of real depreciation per 1 % of world demand, net of the FEER's
au_gsc_on = 1;   // ROW XN (A3): the exogenous demand levels scale with efficiency and labour supply (0: they stay on the baseline's path)
au_wdn_on = 1;   // ROW XN (A2): the world-demand leg reads world demand net of home supply, the FEER's argument (0: world demand alone, row UF)
au_ibr_on = 1;   // ROW IBR: pe_ibhat reads the user-cost gap and the companion less their no-shock-path references (0: the raw levels)
au_pvu_live = 1;   // ROW 10.2r: 1 = the wage-slack PV reads the referenced slack; 0 ONLY inside pf_uref_auspac
au_l_ref_t = 2;   // R375: X_AU_YGAPREF carries ref_t - au_l_hat_rho*ref_(t-1) in column t (X_AU_RWREF unchanged)
au_l_ref_m = 1;   // REVIEW ROW 3.1: X_AU_YGAPREF is built from AU_YHAT_NM_DEM (the market gap), not AU_Y_GAP
au_pq_pitar_mce = 1 - au_pq_pac_L1 - 0.37862536972095767;   // R3 ORDER-M gain (clone only); ROW WP3: MCE homogeneity
au_gn_mce_hh_cor = 1 - (au_hh_cor_pac_L1) - 0.86494949200896643 - alpha_c_wb*au_cwg_on;   // R3 ORDER-M gain (clone only): MCE growth neutrality of AU_HH_COR
au_gn_mce_ib_m = 1 - (au_ib_m_pac_L1) - 0.53417740005399195;   // R3 ORDER-M gain (clone only): MCE growth neutrality of AU_IB_M
au_gn_mce_ib_nm = 1 - (au_ib_nm_pac_L1 + au_ib_nm_pac_L2) - 0.51806320079733692;   // R3 ORDER-M gain (clone only): MCE growth neutrality of AU_IB_NM
au_gn_mce_ih = 1 - (au_ih_pac_L1) - 0.74311994113318558;   // R3 ORDER-M gain (clone only): MCE growth neutrality of AU_IH
model;
	[blockname='',name='pe_ocor']
	pe_ocor =  h_pac_consumption_component1_constant + h_pac_consumption_component1_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component1_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_i_gap']
	pe_i_gap =  h_pac_consumption_component2_constant + h_pac_consumption_component2_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component2_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_pi_gap']
	pe_pi_gap =  h_pac_consumption_component3_constant + h_pac_consumption_component3_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component3_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component3_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component3_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component3_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component3_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component3_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component3_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component3_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component3_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_yh']
	pe_yh =  h_pac_consumption_component4_constant + h_pac_consumption_component4_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component4_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_consumption_component4_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component4_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component4_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_consumption_component4_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_consumption_component4_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_consumption_component4_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_consumption_component4_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_consumption_component4_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1)+au_cyx_on*(au_cyx_y1*AU_YHD(-1)+au_cyx_y2*AU_YHD(-2)+au_cyx_p1*AU_YHP(-1)+au_cyx_p2*AU_YHP(-2));
	[blockname='',name='AU_HH_COR']
	diff(log(AU_HH_COR)) =  au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+b3_c*AU_Y_GAP+alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cwg_on*diff(AU_ELS_L(-1)))+au_c_dsr*AU_DSR_GAP-au_c_dsr*AU_DSR_GAP(-1)+au_c_dep*AU_DEP_INC_GAP-au_c_dep*AU_DEP_INC_GAP(-1)+au_c_trwb*AU_TR_H_REAL_GAP(-1)-au_c_trwb*AU_TR_H_REAL_GAP(-2)+PE_MCE_AU_HH_COR+au_gn_mce_hh_cor*diff(AU_HH_OCOR_L(-1))+res_AU_HH_COR;
	[blockname='',name='AU_HH_OCOR_L', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
	AU_HH_OCOR_L =  res_AU_HH_OCOR+au_consumption_tar_const+au_hh_ypot*log(AU_HH_YPOT(-1))+au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)-au_tgm_on*au_c_tgm*log(1+au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100)-exp(X_AU_RPREF))/AU_HH_YPOT(-1));
	[blockname='',name='AU_TGAIN']
	AU_TGAIN =  log(1+au_tg_res*(AU_VN_M(-1)/exp((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1))/100)-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1));
	[blockname='',name='AU_HH_YPOT']
	AU_HH_YPOT =  exp(AU_YSTAR_L)*(1-phi_fo_w_qn_m*(exp(AU_QNM_CYC-au_ypot_qk*(AU_ELS_L-AU_QM_TREND-au_elsqmt_launch))-1));
	[blockname='',name='AU_WB_L']
	AU_WB_L =  log(AU_HH_DIR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L-au_wb_l_launch;
	[blockname='',name='AU_HH_TARGET', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']
	AU_HH_TARGET =  AU_PV_YH+AU_HH_OCOR_L+AU_I_GAP*au_c_tw_i_live+(au_cei_on*AU_PI_GAP(+1)+(1-au_cei_on)*AU_PI_GAP)*au_c_tw_pi_live+AU_TAU_PAYG_GAP*au_c_pvtax+au_c_w*AU_WEALTH_GAP(-1)-au_nfw_on*au_c_nfa*AU_NFD_L/400+au_hh3_on*(au_hh_gn*(AU_HH_NLA(-1)-X_AU_HHNREF)+au_hh_gi*(AU_HH_IFA(-1)-X_AU_HHIREF)+au_hh_gh*(AU_HH_HA(-1)-X_AU_HHHREF)-au_c_w*(AU_WEALTH_GAP(-1)-X_AU_HHWREF))-au_ctw_on*au_c_w*((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1)-AU_P_QNM_L(-1))/100-X_AU_PCREF);
	[blockname='',name='AU_YH_RATIO', rename='AU_YH_RATIO_tmp->AU_YH_RATIO']
	AU_YH_RATIO =  (1-au_cty_on)*(res_AU_YH_RATIO+a_yh_u*AU_U_GAP(-1)/100+rho_yh_aux*AU_YH_RATIO(-1)+a_yh_y*AU_Y_GAP(-1))+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-au_hy_on*AU_HYDEEP);
	[blockname='',name='AU_HYDEEP']
	AU_HYDEEP =  log(AU_HH_YPOT)-AU_ELS_L-X_AU_HYREF;
	[blockname='',name='AU_TAU_PAYG_GAP', rename='AU_TAU_PAYG_tmp->AU_TAU_PAYG_GAP']
	AU_TAU_PAYG_GAP =  res_c_taupayg+rho_tau_PAYG*AU_TAU_PAYG_GAP(-1)+AU_Y_GAP(-1)*alpha_tau;
	[blockname='',name='AU_DLN_C']
	AU_DLN_C =  diff(log(AU_HH_COR))+au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1));
	[blockname='',name='AU_PV_YH']
	AU_PV_YH =  (1-0.95)*AU_YH_RATIO+0.95*AU_PV_YH(+1);
	[blockname='',name='AU_YHP']
	AU_YHP =  au_yp_rho*AU_YHP(-1)+(1-au_yp_rho)*(AU_YH_RATIO-X_AU_YHPREF);
	[blockname='',name='AU_YHD']
	AU_YHD =  AU_YH_RATIO-X_AU_YHPREF;
	[blockname='',name='AU_BS_YHAT_NM']
	AU_BS_YHAT_NM =  0.6769*AU_BS_YHAT_NM(-1)-0.0042*(AU_BS_I_GAP(-1)-AU_BS_PI_GAP(-1))+0.0033*AU_BS_YHAT_US(-1)/100+0.0284*AU_BS_G_GAP(-1)+res_bs_yhat_nm;
	[blockname='',name='AU_BS_G_GAP']
	AU_BS_G_GAP =  AU_BS_G_GAP(-1)*0.7399+res_bs_g_gap;
	[blockname='',name='AU_BS_S_GAP']
	AU_BS_S_GAP =  0.9007174256118906*AU_BS_S_GAP(-1)+res_bs_s_gap;
	[blockname='',name='AU_BS_S_GAP_LAG']
	AU_BS_S_GAP_LAG =  AU_BS_S_GAP(-1)+res_bs_s_gap_lag;
	[blockname='',name='AU_BS_QM_GAP']
	AU_BS_QM_GAP =  0.6218355014764111*AU_BS_QM_GAP(-1)+AU_BS_YHAT_US(-1)/100*0.0467+res_bs_qm_gap;
	[blockname='',name='AU_BS_YHAT_NMK_GAP']
	AU_BS_YHAT_NMK_GAP =  0.23435128190927645*AU_BS_YHAT_NMK_GAP(-1)+AU_BS_YHAT_US(-1)/100*0.08+AU_BS_YHAT_NM(-1)*0.12+res_bs_yhat_nmk_gap;
	[blockname='',name='AU_BS_YHAT_DW_GAP']
	AU_BS_YHAT_DW_GAP =  0.8960836153747483*AU_BS_YHAT_DW_GAP(-1)+res_bs_yhat_dw_gap;
	[blockname='',name='AU_BS_I_GAP']
	AU_BS_I_GAP =  AU_BS_I_GAP(-1)*0.93+AU_BS_PI_GAP(-1)*0.05040890298536618-0.02710449302250936*AU_BS_U_GAP+res_bs_i_gap;
	[blockname='',name='AU_BS_I_GAP_LAG']
	AU_BS_I_GAP_LAG =  AU_BS_I_GAP(-1)+res_bs_i_gap_lag;
	[blockname='',name='AU_BS_PI_GAP']
	AU_BS_PI_GAP =  AU_BS_PI_GAP(-1)*0.2811250312954653+5.1182*(AU_BS_QM_GAP(-1)*0.118+AU_BS_YHAT_NM(-1)*0.6042999999999999+AU_BS_YHAT_NMK_GAP(-1)*0.1849+AU_BS_YHAT_DW_GAP(-1)*0.0928)+(AU_PI_M(-1)-AU_PIBAR(-1))*0.0193+100*AU_DPCOM(-1)*0.0048+res_bs_pi_gap;
	[blockname='',name='AU_BS_U_GAP']
	AU_BS_U_GAP =  0.9388498005935549*AU_BS_U_GAP(-1)+(-11.43)*(AU_BS_QM_GAP*0.006637+AU_BS_YHAT_NM*0.885216+AU_BS_YHAT_NMK_GAP*0.108147)+res_bs_u_gap;
	[blockname='',name='AU_BS_YHAT_US']
	AU_BS_YHAT_US =  AU_BS_YHAT_US(-1)*0.9531690168784704+res_bs_yhat_us;
	[blockname='',name='AU_I_GAP']
	AU_I_GAP =  au_taylor_rho*AU_I_GAP(-1)+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP;
	[blockname='',name='AU_I_GAP_LAG']
	AU_I_GAP_LAG =  AU_I_GAP(-1);
	[blockname='',name='AU_PIBAR']
	AU_PIBAR =  au_lambda_pibar*AU_PIBAR(-1)+(1-au_lambda_pibar)*((1-au_omega_pibar)*(au_pi_ss+AU_PITAR_DEV)+au_omega_pibar*100*diff(log(AU_PQ(-1))))+res_AU_PIBAR;
	[blockname='',name='AU_PI_GAP']
	AU_PI_GAP =  100*diff(log(AU_PQ))-AU_PIBAR+res_AU_PI_GAP;
	[blockname='',name='AU_PI_GAP_TAR']
	AU_PI_GAP_TAR =  100*diff(log(AU_PQ))-au_pi_ss-AU_PITAR_DEV;
	[blockname='',name='AU_PITAR_EFF']
	AU_PITAR_EFF =  au_lambda_pibar*AU_PITAR_EFF(-1)+(1-au_lambda_pibar)*AU_PITAR_DEV;
	[blockname='',name='pac_expectation_pac_mining']
	pac_expectation_pac_mining =  h_pac_mining_constant + h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+au_theta_feer*AU_FEER_L(-1)+au_ga_on*au_ga_theta*AU_ABS_L(-1)-au_em_on*AU_SEI_L(-1)/100+au_pd_on*au_pd_theta*AU_PDS(-1)-au_wd_on*au_wd_theta*AU_FEERW_L(-1)+au_pcib_theta*AU_PCIB_L(-1))) + h_pac_mining_var_AU_PCOM_GAP_lag_1*AU_PCOM_GAP(-1) + h_pac_mining_var_AU_PCOM_BAR_lag_1*AU_PCOM_BAR(-1) + h_pac_mining_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_mining_var_AU_S_GAP_lag_1*AU_S_GAP(-1);
	[blockname='',name='AU_IB_M']
	diff(log(AU_IB_M)) =  au_ecm_pac_mining*(AU_IB_M_O(-1)-log(AU_IB_M(-1)))+au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))+au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L)+au_ib_m_kgap*AU_KM_TGAP(-1)+PE_MCE_AU_IB_M+au_gn_mce_ib_m*diff(AU_ELS_L(-1))+res_AU_IB_M;
	[blockname='',name='AU_IB_M_O', rename='AU_IB_M_tmp->AU_IB_M_O']
	AU_IB_M_O =  res_AU_IB_M_O+au_mining_tar_const+au_ibm_cf_load*AU_CF_IBM_GAP+au_ibm_leff*AU_ELS_L;
	[blockname='',name='AU_CF_IBM_GAP']
	AU_CF_IBM_GAP =  AU_PCOM_AUD_L*(1-au_s_rent_m);
	[blockname='',name='AU_KM_L']
	AU_KM_L =  au_g_km/100+AU_DLN_KM+AU_KM_L(-1);
	[blockname='',name='AU_KM_TGAP']
	AU_KM_TGAP =  AU_IB_M_O-AU_KM_L-au_km_tgap_c;
	[blockname='',name='AU_YHAT_US']
	AU_YHAT_US =  au_lambda_q_us*AU_YHAT_US(-1)+res_AU_YHAT_US;
	[blockname='',name='AU_PCOM_L']
	AU_PCOM_L =  AU_DPCOM+AU_PCOM_L(-1)-au_lambda_pcom*(AU_PCOM_L(-1)-AU_PCOM_BAR(-1))+res_AU_PCOM_STEP;
	[blockname='',name='AU_PCOM_BAR']
	AU_PCOM_BAR =  AU_PCOM_BAR(-1)+res_AU_PCOM_BAR;
	[blockname='',name='AU_DPCOM']
	AU_DPCOM =  AU_DPCOM(-1)*au_rho_pcom+AU_YHAT_US*au_b_us_pcom/100+AU_CN_GAP(-1)*au_b_cn_pcom/100+res_AU_PCOM;
	[blockname='',name='AU_CN_GAP']
	AU_CN_GAP =  au_rho_cn*AU_CN_GAP(-1)+res_AU_CN;
	[blockname='',name='AU_PCOM_GAP', rename='AU_PCOM_GAP_tmp->AU_PCOM_GAP']
	AU_PCOM_GAP =  AU_PCOM_L-AU_PCOM_BAR;
	[blockname='',name='AU_DLN_KM']
	AU_DLN_KM =  (1-au_delta_k_m-au_g_km/100)*AU_DLN_KM(-1)+(au_delta_k_m+au_g_km/100)*(diff(log(AU_IB_M))-au_g_km/100)+res_AU_DLN_KM;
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
	[blockname='',name='AU_P_OIL_USD_L']
	AU_P_OIL_USD_L =  AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))+res_AU_P_OIL_USD_L;
	[blockname='',name='AU_P_FUEL_USD_L']
	AU_P_FUEL_USD_L =  AU_P_FUEL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))*au_beta_fp+res_AU_P_FUEL_USD_L;
	[blockname='',name='AU_PCM_F_L']
	AU_PCM_F_L =  AU_PCM_F_L(-1)+au_beta_pcmf_us*(AU_PIBAR_US(-1)-au_piss_us)+100*au_beta_pcmf_com*(AU_PCOM_L(-1)-AU_PCOM_L(-2))+res_AU_PCM_F_L;
	[blockname='',name='pe_ibnm_o']
	pe_ibnm_o =  h_pac_binv_component1_constant + h_pac_binv_component1_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component1_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1) + h_pac_binv_component1_var_AU_IB_NM_HAT_lag_1*AU_IB_NM_HAT(-1) + h_pac_binv_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_binv_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_binv_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_binv_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_binv_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_binv_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_binv_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_binv_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_binv_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_binv_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_binv_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_binv_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_binv_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_ibhat']
	pe_ibhat =  h_pac_binv_component2_constant + h_pac_binv_component2_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component2_var_AU_RKB_GAP_lag_1*(AU_RKB_GAP(-1)-au_ibr_on*X_AU_RKBREF) + h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*(AU_IB_NM_HAT(-1)-au_ibr_on*X_AU_IBHREF) + h_pac_binv_component2_var_AU_YHAT_NM_lag_1*(AU_YHAT_NM(-1)+au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF)) + h_pac_binv_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_binv_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_binv_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_binv_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_binv_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_binv_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_binv_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_binv_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_binv_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_binv_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_binv_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_binv_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='AU_IB_NM']
	diff(log(AU_IB_NM)) =  au_ecm_pac_binv*(AU_IB_NM_TARGET(-1)-log(AU_IB_NM(-1)))+diff(log(AU_IB_NM(-1)))*au_ib_nm_pac_L1+au_ib_nm_pac_L2*AU_DLN_IB1(-1)+AU_DF_G*au_binv_df+au_binv_kacc*AU_Q_GAP(-1)+PE_MCE_AU_IB_NM+au_gn_mce_ib_nm*diff(AU_IB_NM_O(-1))+res_AU_IB_NM;
	[blockname='',name='AU_IB_NM_O', rename='AU_IB_NM_tmp->AU_IB_NM_O']
	AU_IB_NM_O =  res_AU_IB_NM_O+au_binv_tar_const+au_binv_scale*AU_ELS_L(-1)+au_inv_kn_on*au_inv_kn*(au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_ces_kl0_nm)))-X_AU_KNMREF);
	[blockname='',name='AU_IB_NM_TARGET', rename='AU_IB_NM_TARGET_tmp->AU_IB_NM_TARGET']
	AU_IB_NM_TARGET =  AU_IB_NM_O+AU_IB_NM_HAT*au_binv_hat_w+au_inv_k_on*au_binv_k*(AU_Q_GAP(-1)-X_AU_QREF);
	[blockname='',name='AU_DLN_IB1']
	AU_DLN_IB1 =  diff(log(AU_IB_NM(-1)));
	[blockname='',name='AU_Q_GAP']
	AU_Q_GAP =  AU_ELS_L-AU_RKB_GAP*au_theta_kq/au_uc_k_ss-log(AU_KB_NM)-au_q_gap_launch;
	[blockname='',name='AU_IB_NM_HAT']
	AU_IB_NM_HAT =  rho_ib_aux_w*AU_IB_NM_HAT(-1)+(1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)+res_b_ibhat+au_inv_y_on*(1-rho_ib_aux_w)*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF);
	[blockname='',name='AU_DLN_IB_AGG_L1']
	AU_DLN_IB_AGG_L1 =  100*diff(log(AU_IB(-1)));
	[blockname='',name='AU_DLN_IB_STAR_BAR']
	AU_DLN_IB_STAR_BAR =  au_hyst_lam*au_kappa_ib_y*AU_Y_GAP;
	[blockname='',name='AU_IB_STAR_L']
	AU_IB_STAR_L =  au_g_ib/100+AU_DLN_IB_STAR_BAR+AU_IB_STAR_L(-1);
	[blockname='',name='AU_DF_G']
	AU_DF_G =  diff(log(AU_HH_COR+AU_IH+AU_G+AU_IG+AU_X))-au_g_ib/100;
	[blockname='',name='AU_I10Y_GAP']
	AU_I10Y_GAP =  (1/40)*(AU_I_GAP+AU_I_GAP(+1)+AU_I_GAP(+2)+AU_I_GAP(+3)+AU_I_GAP(+4)+AU_I_GAP(+5)+AU_I_GAP(+6)+AU_I_GAP(+7)+AU_I_GAP(+8)+AU_I_GAP(+9)+AU_I_GAP(+10)+AU_I_GAP(+11)+AU_I_GAP(+12)+AU_I_GAP(+13)+AU_I_GAP(+14)+AU_I_GAP(+15)+AU_I_GAP(+16)+AU_I_GAP(+17)+AU_I_GAP(+18)+AU_I_GAP(+19)+AU_I_GAP(+20)+AU_I_GAP(+21)+AU_I_GAP(+22)+AU_I_GAP(+23)+AU_I_GAP(+24)+AU_I_GAP(+25)+AU_I_GAP(+26)+AU_I_GAP(+27)+AU_I_GAP(+28)+AU_I_GAP(+29)+AU_I_GAP(+30)+AU_I_GAP(+31)+AU_I_GAP(+32)+AU_I_GAP(+33)+AU_I_GAP(+34)+AU_I_GAP(+35)+AU_I_GAP(+36)+AU_I_GAP(+37)+AU_I_GAP(+38)+AU_I_GAP(+39))+(1/40)*((AU_IBAR-au_iss_dom)+(AU_IBAR(+1)-au_iss_dom)+(AU_IBAR(+2)-au_iss_dom)+(AU_IBAR(+3)-au_iss_dom)+(AU_IBAR(+4)-au_iss_dom)+(AU_IBAR(+5)-au_iss_dom)+(AU_IBAR(+6)-au_iss_dom)+(AU_IBAR(+7)-au_iss_dom)+(AU_IBAR(+8)-au_iss_dom)+(AU_IBAR(+9)-au_iss_dom)+(AU_IBAR(+10)-au_iss_dom)+(AU_IBAR(+11)-au_iss_dom)+(AU_IBAR(+12)-au_iss_dom)+(AU_IBAR(+13)-au_iss_dom)+(AU_IBAR(+14)-au_iss_dom)+(AU_IBAR(+15)-au_iss_dom)+(AU_IBAR(+16)-au_iss_dom)+(AU_IBAR(+17)-au_iss_dom)+(AU_IBAR(+18)-au_iss_dom)+(AU_IBAR(+19)-au_iss_dom)+(AU_IBAR(+20)-au_iss_dom)+(AU_IBAR(+21)-au_iss_dom)+(AU_IBAR(+22)-au_iss_dom)+(AU_IBAR(+23)-au_iss_dom)+(AU_IBAR(+24)-au_iss_dom)+(AU_IBAR(+25)-au_iss_dom)+(AU_IBAR(+26)-au_iss_dom)+(AU_IBAR(+27)-au_iss_dom)+(AU_IBAR(+28)-au_iss_dom)+(AU_IBAR(+29)-au_iss_dom)+(AU_IBAR(+30)-au_iss_dom)+(AU_IBAR(+31)-au_iss_dom)+(AU_IBAR(+32)-au_iss_dom)+(AU_IBAR(+33)-au_iss_dom)+(AU_IBAR(+34)-au_iss_dom)+(AU_IBAR(+35)-au_iss_dom)+(AU_IBAR(+36)-au_iss_dom)+(AU_IBAR(+37)-au_iss_dom)+(AU_IBAR(+38)-au_iss_dom)+(AU_IBAR(+39)-au_iss_dom))+AU_TP_GAP+res_AU_I10Y;
	[blockname='',name='AU_S_GAP']
	AU_S_GAP =  (1-au_frb_on)*(au_s_rho*AU_S_GAP(-1)+AU_S_GAP(-1)*au_s_mom-au_s_mom*AU_S_GAP_LAG(-1)+au_s_mom*AU_S_BAR(-1)-au_s_mom*AU_S_BAR(-2)-au_s_uip*100*AU_PV_I_UIP-au_s_tot*(AU_PCOM_L-AU_PCOM_BAR)+au_s_pi*AU_PI_GAP-au_s_pi*AU_PI_US_GAP-au_s_nfa*100*AU_NFA_GDP(-1)+au_s_nfa*100*AU_NFA_BAR(-1)-au_ru_on*100*(AU_RUX-X_AU_RUREF))+au_frb_on*(au_fr_rho*AU_S_GAP(-1)-(1-au_fr_rho)*au_frs_on*AU_PV_FRB-au_stc_on*au_s_tot*(AU_PCOM_L-AU_PCOM_BAR))+AU_S_PREM;
	[blockname='',name='AU_PV_FRB']
	AU_PV_FRB =  ((AU_I_GAP-(AU_I_US-AU_IBAR_US))-(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1))-X_AU_FRBREF)+0.92*AU_PV_FRB(+1);
	[blockname='',name='AU_S_PREM']
	AU_S_PREM =  au_frb_on*au_sp_rho*AU_S_PREM(-1)+res_AU_S_GAP;
	[blockname='',name='AU_S_GAP_LAG']
	AU_S_GAP_LAG =  AU_S_GAP(-1);
	[blockname='',name='AU_RKB_GAP']
	AU_RKB_GAP =  (au_rkb_wcash*AU_I_GAP+(1-au_rkb_wcash)*AU_I10Y_GAP)*au_rkb_i10y+au_rkb_ar_L1*AU_RKB_GAP(-1)-au_rkb_fisher*(AU_PIBAR-au_pi_ss-AU_PITAR_EFF)+au_rkb_rpk*AU_RP_K/100-au_rkb_cgk*AU_CG_K+au_rkb_cit*AU_TAU_CIT_GAP+res_AU_RKB_GAP;
	[blockname='',name='AU_PIBAR_US']
	AU_PIBAR_US =  au_lam_pibarus*AU_PIBAR_US(-1)+(1-au_lam_pibarus)*au_piss_us+res_AU_PIBAR_US;
	[blockname='',name='AU_IBAR']
	AU_IBAR =  AU_IBAR(-1)*au_lam_ibar_dom+au_iss_dom*(1-au_lam_ibar_dom)+res_AU_IBAR;
	[blockname='',name='AU_IBAR_US']
	AU_IBAR_US =  au_lam_ibarus*AU_IBAR_US(-1)+(1-au_lam_ibarus)*au_iss_us+res_AU_IBAR_US;
	[blockname='',name='AU_USTP_GAP']
	AU_USTP_GAP =  au_rho_ustp*AU_USTP_GAP(-1)+res_AU_USTP_GAP;
	[blockname='',name='AU_PI_US_GAP']
	AU_PI_US_GAP =  AU_PI_US_GAP(-1)*au_lambda_pi_us+au_kappa_pi_us*AU_YHAT_US(-1)+res_AU_PI_US_GAP;
	[blockname='',name='AU_PI_US']
	AU_PI_US =  AU_PI_US_GAP+AU_PIBAR_US;
	[blockname='',name='AU_I_US']
	AU_I_US =  AU_IBAR_US+AU_PI_US_GAP(-1)*au_alpha_i_us+AU_YHAT_US(-1)*au_beta_i_us+res_AU_I_US;
	[blockname='',name='AU_S_BAR']
	AU_S_BAR =  100*(-au_theta_rer_com)*(AU_PCOM_BAR-au_pcom_norm)-100*au_theta_feer*AU_FEER_L-au_ga_on*100*au_ga_theta*AU_ABS_L-100*au_pcib_theta*AU_PCIB_L+au_em_on*AU_SEI_L-au_pd_on*100*au_pd_theta*AU_PDS+au_wd_on*100*au_wd_theta*AU_FEERW_L;
	[blockname='',name='AU_PDS']
	AU_PDS =  AU_HH_OCOR_L-(au_consumption_tar_const+au_hh_ypot*log(AU_HH_YPOT(-1))+au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)-au_tgm_on*au_c_tgm*log(1+au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100)-exp(X_AU_RPREF))/AU_HH_YPOT(-1)))-X_AU_PDREF;
	[blockname='',name='AU_FEERW_L']
	AU_FEERW_L =  au_rho_wdrcap*AU_FEERW_L(-1)+(1-au_rho_wdrcap)*((1-au_wdn_on)*(AU_WDR_DD-AU_WDR_DD_BAR)+au_wdn_on*(AU_WDR_DD-AU_WDR_DD_BAR-(AU_ELS_L-AU_QM_TREND-AU_ELSQ_BAR)-au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND-X_AU_QMREF)));
	[blockname='',name='AU_SPR']
	AU_SPR =  au_em_s*AU_I_SYS+(1-au_em_s)*AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF;
	[blockname='',name='AU_I_SYS']
	AU_I_SYS =  au_taylor_rho*AU_I_SYS(-1)+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+au_taylor_u_r*AU_U_GAP(-1);
	[blockname='',name='AU_PV_PID']
	AU_PV_PID =  (1-0.92)*(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1))+0.92*AU_PV_PID(+1);
	[blockname='',name='AU_RUX']
	AU_RUX =  (au_ru_k-au_s_uip)*AU_PV_I_UIP-au_ru_k*AU_PV_PID;
	[blockname='',name='AU_SEI_L']
	AU_SEI_L =  au_em_lk*AU_SEI_L(-1)-au_em_a*AU_SPR-au_em_b*(AU_SPR-AU_SPR(-1));
	[blockname='',name='AU_NFD_L']
	AU_NFD_L =  AU_NFA_BAR(-1)-AU_NFA_GDP(-1)-X_AU_NFREF;
	[blockname='',name='AU_PCIB_L']
	AU_PCIB_L =  au_pcib_rho*AU_PCIB_L(-1)+(1-au_pcib_rho)*AU_PCDV_L;
	[blockname='',name='AU_PCDV_L']
	AU_PCDV_L =  AU_PCDV_L(-1)+AU_PCOM_BAR-AU_PCOM_BAR(-1)+res_AU_PCDV_L;
	[blockname='',name='AU_ABS_L']
	AU_ABS_L =  au_ga_rho*AU_ABS_L(-1)+(1-au_ga_rho)*au_ga_sh*(log(AU_G)-AU_G_O-X_AU_GAREF);
	[blockname='',name='AU_I_AU']
	AU_I_AU =  AU_I_GAP+AU_IBAR+AU_PITAR_EFF;
	[blockname='',name='AU_I_LH']
	AU_I_LH =  au_rho_lh*AU_I_LH(-1)+(1-au_rho_lh)*(AU_I_AU*au_omega_lh+au_spread_lh)+res_AU_I_LH;
	[blockname='',name='AU_S_COE_GAP']
	AU_S_COE_GAP =  au_rho_coe*AU_S_COE_GAP(-1)+res_AU_S_COE;
	[blockname='',name='AU_TP_GAP']
	AU_TP_GAP =  au_rho_tp*AU_TP_GAP(-1)+au_beta1_tp*AU_Y_GAP(-1)+AU_USTP_GAP*au_beta2_tp+res_AU_TP;
	[blockname='',name='AU_LEV_NFC_GAP']
	AU_LEV_NFC_GAP =  au_rho_lev*AU_LEV_NFC_GAP(-1)+AU_Y_GAP(-1)*au_alpha_lev_y+res_AU_LEV;
	[blockname='',name='AU_I_COE_GAP']
	AU_I_COE_GAP =  AU_S_COE_GAP+au_omega_coe*(AU_I_AU-au_i_ss-AU_PITAR_EFF)+AU_I10Y_GAP*(1-au_omega_coe);
	[blockname='',name='AU_NFA_BAR']
	AU_NFA_BAR =  AU_NFA_BAR(-1)*(1-au_theta_nfa+au_chi_nfa_i*(au_i_ss+au_tp_ss)/100)+res_AU_NFA_BAR;
	[blockname='',name='AU_TB_GAP']
	AU_TB_GAP =  100*(AU_SHE_X*(1-exp(AU_X_GAP))-AU_SHE_M*(1-exp(AU_M_O-log(AU_M))))+exp(AU_X_GAP)*AU_SHE_X*100*au_w_x_res*(1-exp(AU_PCOM_BAR-AU_PCOM_L))+100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-au_pcom_aud_norm)+res_AU_TB_GAP;
	[blockname='',name='AU_INC_OUT_GAP']
	AU_INC_OUT_GAP =  AU_OWN_GAP+au_own_on*(AU_OWN_N-AU_OWN_GAP-X_AU_OWNREF)-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100+res_AU_INC_OUT_GAP;
	[blockname='',name='AU_OWN_GAP']
	AU_OWN_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP);
	[blockname='',name='AU_OWN_N']
	AU_OWN_N =  100*au_phi_fo*((1-au_chi_cit_gos)*(AU_GOS_M-au_owd_on*au_delta_k_m*exp(AU_KM_L(-1)+(AU_P_IB_L+AU_P_STAR_L+AU_PADJ_IB)/100))/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1))-100*au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP-X_AU_CITREF)*(1-AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M));
	[blockname='',name='AU_NFA_GDP']
	AU_NFA_GDP =  AU_TB_EFF+AU_NFA_GDP(-1)-AU_NFA_GDP(-1)*au_theta_nfa-AU_INC_OUT_GAP+au_nfa_reval*(AU_S_BAR+AU_S_GAP-AU_S_GAP(-1)-AU_S_BAR(-1))+res_AU_NFA_GDP;
	[blockname='',name='AU_CA_GAP']
	AU_CA_GAP =  AU_TB_EFF-AU_INC_OUT_GAP;
	[blockname='',name='AU_TB_EFF']
	AU_TB_EFF =  AU_TB_GAP+au_tbn_on*(AU_TBN_GDP-AU_TB_GAP-X_AU_TBNREF);
	[blockname='',name='AU_GNI_GAP']
	AU_GNI_GAP =  100*AU_Y_GAP+(AU_PCOM_AUD_EQ-au_pcom_aud_norm)*100*au_w_x_res*au_w_x-AU_INC_OUT_GAP;
	[blockname='',name='AU_FEER_L']
	AU_FEER_L =  au_rho_wdrcap*AU_FEER_L(-1)+(1-au_rho_wdrcap)*(AU_WDR_DD-AU_WDR_DD_BAR-(AU_ELS_L-AU_QM_TREND-AU_ELSQ_BAR)-au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND-X_AU_QMREF));
	[blockname='',name='AU_S_LB_GAP']
	AU_S_LB_GAP =  au_rho_lb*AU_S_LB_GAP(-1)+AU_LEV_NFC_GAP(-1)*au_kappa_lev_lb+res_AU_S_LB;
	[blockname='',name='AU_S_BBB_GAP']
	AU_S_BBB_GAP =  au_rho_bbb*AU_S_BBB_GAP(-1)+AU_LEV_NFC_GAP(-1)*au_kappa_lev_bbb+res_AU_S_BBB;
	[blockname='',name='AU_RP_K']
	AU_RP_K =  AU_P_IB_L+AU_P_STAR_L-AU_P_QNM_L-au_rpk_launch;
	[blockname='',name='AU_CG_K']
	AU_CG_K =  au_rho_cg*AU_CG_K(-1)+(1-au_rho_cg)*(AU_RP_K-AU_RP_K(-1));
	[blockname='',name='AU_PV_I_UIP']
	AU_PV_I_UIP =  (1-0.92)*(AU_I_GAP-(AU_I_US-AU_IBAR_US))+0.92*AU_PV_I_UIP(+1);
	[blockname='',name='AU_PV_I']
	AU_PV_I =  0.03*AU_I_GAP+0.97*(0.221428039226*AU_BS_G_GAP+0.008339733193*AU_BS_S_GAP/100-0.035111415714*AU_BS_S_GAP_LAG/100+1.588997594551*AU_BS_YHAT_NM+0.048497762024*AU_BS_QM_GAP+0.057233849249*AU_BS_YHAT_NMK_GAP+0.097219283999*AU_BS_YHAT_DW_GAP+0.190559647313*AU_I_GAP+0.027600663606*AU_BS_PI_GAP-6.121115203410*AU_BS_U_GAP/100+0.272849222121*AU_BS_YHAT_US/100+0.000659332164*(AU_PI_M-au_pi_ss)+0.000247448212*100*AU_DPCOM)+1.000000000000*(AU_IBAR-au_iss_dom);
	[blockname='',name='pe_ih_o']
	pe_ih_o =  h_pac_ih_component1_constant + h_pac_ih_component1_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component1_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1) + h_pac_ih_component1_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1) + h_pac_ih_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_ih_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_ih_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_ih_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_ih_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_ih_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_ih_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_ih_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_ih_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_ih_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_ih_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_ih_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_ih_hat']
	pe_ih_hat =  h_pac_ih_component2_constant + h_pac_ih_component2_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component2_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1) + h_pac_ih_component2_var_AU_IH_HAT_lag_1*AU_IH_HAT(-1) + h_pac_ih_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_ih_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_ih_component2_var_AU_PI_GAP_lag_1*(au_dwei_on*AU_PIE_DW(-1)+(1-au_dwei_on)*AU_PI_GAP(-1)) + h_pac_ih_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_ih_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_ih_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_ih_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_ih_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_ih_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_ih_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_ih_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_ih_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='AU_IH']
	diff(log(AU_IH)) =  au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+au_ih_pac_L1*diff(log(AU_IH(-1)))+au_ih_ygap_sr*diff(AU_Y_GAP)+au_ih_pop*(diff(AU_POP_L)-au_g_pop/100)+au_ih_dy*diff(log(AU_YER))+au_ih_ceg*AU_DLN_PH(-1)+PE_MCE_AU_IH+au_gn_mce_ih*diff(AU_IH_O(-1))+res_AU_IH;
	[blockname='',name='AU_IH_O', rename='AU_IH_tmp->AU_IH_O']
	AU_IH_O =  res_AU_IH_O+au_dwl_tar_const+au_dwl_scale*AU_ELS_L(-1);
	[blockname='',name='AU_IH_TARGET', rename='AU_IH_TARGET_tmp->AU_IH_TARGET']
	AU_IH_TARGET =  AU_IH_O+AU_IH_HAT*au_ih_hat_w-au_ihk_on*au_ih_k*(log(AU_KH(-1))-AU_ELS_L(-1)-X_AU_KHREF);
	[blockname='',name='AU_IH_HAT']
	AU_IH_HAT =  au_ih_hat_rho*AU_IH_HAT(-1)+(bc_w_qn_m*AU_QM_GAP(-1)+AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)+bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)+bc_w_qn_dw*AU_YHAT_DW_GAP(-1))*au_ih_hat_y+AU_I_GAP(-1)*au_ih_hat_i+(au_dwei_on*AU_PIE_DW(-1)+(1-au_dwei_on)*AU_PI_GAP(-1))*au_ih_hat_pi+res_b_ihhat;
	[blockname='',name='AU_TAU_STAMP_GAP']
	AU_TAU_STAMP_GAP =  au_rho_tau_stamp*AU_TAU_STAMP_GAP(-1)+res_AU_TAU_STAMP_GAP;
	[blockname='',name='AU_UC_TREND']
	AU_UC_TREND =  au_rho_uc_tr*AU_UC_TREND(-1)+(1-au_rho_uc_tr)*(AU_I_GAP(-1)-(au_dwei_on*AU_PIE_DW(-1)+(1-au_dwei_on)*AU_PI_GAP(-1)))/100+res_AU_UC_TREND;
	[blockname='',name='AU_PH_EQ']
	AU_PH_EQ =  AU_UC_TREND(-1)*(-au_theta_uc)-AU_TAU_STAMP_GAP(-1)*au_theta_stamp;
	[blockname='',name='AU_DLN_PH']
	AU_DLN_PH =  AU_DLN_PH(-1)*au_rho_ph+au_alpha_ph_y*AU_Y_GAP(-1)+(AU_I_GAP(-1)-(au_dwei_on*AU_PIE_DW(-1)+(1-au_dwei_on)*AU_PI_GAP(-1)))/100*au_alpha_ph_r-au_lambda_ph*(AU_PH_GAP(-1)-AU_PH_EQ(-1))+AU_HD_GAP(-1)*au_alpha_ph_hd+res_AU_DLN_PH;
	[blockname='',name='AU_PH_GAP']
	AU_PH_GAP =  AU_DLN_PH+AU_PH_GAP(-1);
	[blockname='',name='AU_PI_Q_DW']
	AU_PI_Q_DW =  diff(AU_PQ_NM_CYC)+au_rho_pdw*(AU_PI_Q_DW(-1)-diff(AU_PQ_NM_CYC(-1)))+au_phi_w_pdw*AU_PIW_GAP+res_AU_PI_Q_DW;
	[blockname='',name='AU_P_QDW_LEVEL']
	AU_P_QDW_LEVEL =  AU_PI_Q_DW+AU_P_QDW_LEVEL(-1);
	[blockname='',name='pe_l_o']
	pe_l_o =  h_pac_l_component1_constant + h_pac_l_component1_var_AUX_DIFF_10_lag_1*diff(AU_L_O(-1)) + h_pac_l_component1_var_AU_L_HAT_lag_1*AU_L_HAT(-1) + h_pac_l_component1_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1) + h_pac_l_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_l_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_l_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_l_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_l_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_l_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_l_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_l_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_l_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_l_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_l_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_l_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_l_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_l_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_l_component1_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='pe_l_hat']
	pe_l_hat =  h_pac_l_component2_constant + h_pac_l_component2_var_AUX_DIFF_10_lag_1*diff(AU_L_O(-1)) + h_pac_l_component2_var_AU_L_HAT_lag_1*AU_L_HAT(-1) + h_pac_l_component2_var_AU_DPOP_BAR_lag_1*AU_DPOP_BAR(-1) + h_pac_l_component2_var_AU_YHAT_NM_lag_1*(AU_YHAT_NM(-1)+au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF)) + h_pac_l_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_l_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_l_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_l_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_l_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_l_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_l_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_l_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_l_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_l_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_l_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_l_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_l_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_l_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);
	[blockname='',name='AU_L_MKT']
	diff(log(AU_L_MKT)) =  au_ecm_pac_l*(AU_L_TARGET(-1)-log(AU_L_MKT(-1)))+diff(log(AU_L_MKT(-1)))*au_l_pac_L1+AU_DLN_L2*au_l_pac_L2+AU_DLN_L2(-1)*au_l_pac_L3+au_l_ygap_sr*AU_YHAT_NM_DEM+au_l_dy*diff(AU_YHAT_NM_DEM)+PE_MCE_AU_L_MKT+res_AU_L_MKT;
	[blockname='',name='AU_L_O', rename='AU_L_tmp->AU_L_O']
	AU_L_O =  res_AU_L_O+au_hrs_tar_const+au_hrs_scale*AU_LSTAR_MKT_L(-1);
	[blockname='',name='AU_L_TARGET']
	AU_L_TARGET =  AU_L_O+AU_L_HAT*au_l_hat_w;
	[blockname='',name='AU_DLN_L1']
	AU_DLN_L1 =  diff(log(AU_L_MKT(-1)));
	[blockname='',name='AU_DLN_L2']
	AU_DLN_L2 =  AU_DLN_L1(-1);
	[blockname='',name='AU_DLN_L3']
	AU_DLN_L3 =  AU_DLN_L2(-1);
	[blockname='',name='AU_L_HAT']
	AU_L_HAT =  au_l_hat_rho*AU_L_HAT(-1)+au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-au_l_hat_rho*AU_YHAT_NM_DEM(-1)-X_AU_YGAPREF)/au_w_qn_nm+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))+au_l_hat_pop*AU_DPOP_BAR(-1)+res_b_lhat;
	[blockname='',name='AU_DPOP_BAR']
	AU_DPOP_BAR =  AU_DPOP_BAR(-1)*au_l_dpop_rho+res_b_dpopbar;
	[blockname='',name='pe_pq_o']
	pe_pq_o =  h_pac_pq_component1_constant + h_pac_pq_component1_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component1_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component1_var_AU_PQ_HAT_lag_1*AU_PQ_HAT(-1) + h_pac_pq_component1_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_pq_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_pq_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_pq_component1_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_pq_component1_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_pq_component1_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_pq_component1_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_pq_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_pq_component1_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_pq_component1_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_pq_component1_var_AU_PI_M_lag_1*AU_PI_M(-1) + h_pac_pq_component1_var_AU_TAU_GST_GAP_lag_1*AU_TAU_GST_GAP(-1);
	[blockname='',name='pe_pq_hat']
	pe_pq_hat =  h_pac_pq_component2_constant + h_pac_pq_component2_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component2_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component2_var_AU_PQ_HAT_lag_1*AU_PQ_HAT(-1) + h_pac_pq_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1) + h_pac_pq_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_pq_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_pq_component2_var_AU_QM_GAP_lag_1*AU_QM_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1*AU_YHAT_NMK_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_DW_GAP_lag_1*AU_YHAT_DW_GAP(-1) + h_pac_pq_component2_var_AU_G_GAP_lag_1*AU_G_GAP(-1) + h_pac_pq_component2_var_AU_YHAT_US_lag_1*AU_YHAT_US(-1) + h_pac_pq_component2_var_AU_DPCOM_lag_1*AU_DPCOM(-1) + h_pac_pq_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_pq_component2_var_AU_S_GAP_LAG_lag_1*AU_S_GAP_LAG(-1) + h_pac_pq_component2_var_AU_PIBAR_lag_1*AU_PIBAR(-1) + h_pac_pq_component2_var_AU_PI_M_lag_1*AU_PI_M(-1) + h_pac_pq_component2_var_AU_TAU_GST_GAP_lag_1*AU_TAU_GST_GAP(-1);
	[blockname='',name='AU_PQ_NM']
	diff(log(AU_PQ_NM)) =  au_ecm_pac_pq*(AU_PQ_TARGET(-1)-log(AU_PQ_NM(-1)))+au_pq_pac_L1*diff(log(AU_PQ_NM(-1)))+AU_PIW_GAP*au_pq_ulc_sr/100+AU_PITAR_DEV*au_pq_pitar_mce/100+au_pq_rer*AU_RER_PQ_EQ(-1)+au_pq_mgn_m*AU_PQ_MGN_M(-1)+au_pq_mgn_c*AU_PQ_MGN_C(-1)+au_pq_ygap_sr*AU_YHAT_NM_DEM+au_pq_uck_sr*diff(AU_RKB_GAP)+PE_MCE_AU_PQ_NM+res_AU_PQ_NM;
	[blockname='',name='AU_PQ_O', rename='AU_PQ_tmp->AU_PQ_O']
	AU_PQ_O =  res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*AU_KDEEP(-1);
	[blockname='',name='AU_KDEEP']
	AU_KDEEP =  AU_YSTAR_L-AU_ELS_L-X_AU_KDREF;
	[blockname='',name='AU_PQ_TARGET']
	AU_PQ_TARGET =  AU_PQ_O+AU_PQ_HAT*au_pq_hat_tw;
	[blockname='',name='AU_PIW_GAP', rename='AU_PIW_tmp->AU_PIW_GAP']
	AU_PIW_GAP =  res_AU_PIW_GAP+100*(diff(log(AU_W))-diff(AU_PROD_LAB))-(au_piss_au+AU_PITAR_DEV);
	[blockname='',name='AU_PQ_HAT']
	AU_PQ_HAT =  au_pq_hat_rho*AU_PQ_HAT(-1)+AU_YHAT_NM(-1)*au_pq_hat_y+AU_I_GAP(-1)*au_pq_hat_i+AU_PI_GAP(-1)*au_pq_hat_pi+AU_U_GAP(-1)/100*au_pq_hat_u+AU_PIW_GAP(-1)*au_pq_hat_w+AU_TAU_GST_GAP(-1)*au_pq_hat_gst+res_b_pqhat;
	[blockname='',name='AU_PIQ_PHIL_REP']
	AU_PIQ_PHIL_REP =  au_lambda_yed*AU_PIQ_PHIL_REP(-1)+AU_PIBAR*(1-au_lambda_yed)+AU_Y_GAP(-1)*au_theta_yed+AU_PIW_GAP(-1)*au_gamma_yed_w;
	[blockname='',name='AU_TAU_GST_GAP', rename='AU_TAU_GST_tmp->AU_TAU_GST_GAP']
	AU_TAU_GST_GAP =  res_pq_taugst+au_tau_gst_rho*AU_TAU_GST_GAP(-1)+au_tau_gst_y*AU_Y_GAP(-1);
	[blockname='',name='AU_PI_IB']
	AU_PI_IB =  au_rho_pib*AU_PI_IB(-1)+AU_PI_M*au_beta_pib_m+diff(log(AU_PQ_NM))*100*au_alpha_pib+(au_piss_au+AU_PITAR_DEV)*(1-au_rho_pib-au_alpha_pib-au_beta_pib_m)+au_b_ecm_pib*(AU_P_IB_STAR_L(-1)-au_pib_wq*AU_P_STAR_L(-1)-AU_P_IB_L(-1))+res_AU_PI_IB;
	[blockname='',name='AU_P_IB_L']
	AU_P_IB_L =  AU_PITAR_DEV+au_piss_au+AU_P_IB_L(-1)+AU_PI_IB-AU_PIBAR;
	[blockname='',name='AU_PI_IH']
	AU_PI_IH =  au_rho_pih*AU_PI_IH(-1)+diff(log(AU_PQ_NM))*100*au_alpha_pih+AU_PI_M*au_beta_pih_m+(au_piss_au+AU_PITAR_DEV)*(1-au_rho_pih-au_alpha_pih-au_beta_pih_m)+au_b_ecm_pih*(AU_P_IH_STAR_L(-1)-AU_P_STAR_L(-1)*au_pih_wq-AU_P_IH_L(-1))+res_AU_PI_IH;
	[blockname='',name='AU_P_IH_L']
	AU_P_IH_L =  AU_PITAR_DEV+au_piss_au+AU_P_IH_L(-1)+AU_PI_IH-AU_PIBAR;
	[blockname='',name='AU_P_IH_STAR_L']
	AU_P_IH_STAR_L =  au_pih_wq*AU_P_QNM_L+(1-au_pih_wq)*AU_P_M_L+au_pih_wmn*(AU_P_QM_L+AU_PTREND_L-AU_P_QNM_L-au_rp_qm0)+au_pih_wnk*(AU_P_QG_L+AU_P_STAR_L-AU_P_QNM_L-au_rp_qg0);
	[blockname='',name='AU_P_C_L']
	AU_P_C_L =  AU_PITAR_DEV+au_piss_au+AU_P_C_L(-1)+AU_PI_C-AU_PIBAR;
	[blockname='',name='AU_PI_XRES']
	AU_PI_XRES =  au_pxr_rho*AU_PI_XRES(-1)+au_pxr_b0*(AU_P_BULK_XD_L-AU_P_BULK_XD_L(-1))+au_pxr_b1*(AU_P_BULK_XD_L(-1)-AU_P_BULK_XD_L(-2))+(au_piss_au+AU_PITAR_DEV)*(1-au_pxr_rho-au_pxr_b0-au_pxr_b1)+au_pxr_ecm*(AU_P_XRES_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XRES_L(-1))+res_AU_PI_XRES;
	[blockname='',name='AU_P_XRES_L']
	AU_P_XRES_L =  AU_PITAR_DEV+au_piss_au+AU_P_XRES_L(-1)+AU_PI_XRES-AU_PIBAR;
	[blockname='',name='AU_P_XRES_STAR_L']
	AU_P_XRES_STAR_L =  AU_P_QNM_L+au_pxr_wb*(AU_P_BULK_XD_L-AU_P_QNM_L);
	[blockname='',name='AU_PI_XAG']
	AU_PI_XAG =  au_pxa_rho*AU_PI_XAG(-1)+au_pxa_f0*(AU_P_FARM_XD_L-AU_P_FARM_XD_L(-1))+au_pxa_c0*(AU_P_PCM_XD_L-AU_P_PCM_XD_L(-1))+au_pxa_c1*(AU_P_PCM_XD_L(-1)-AU_P_PCM_XD_L(-2))+(au_piss_au+AU_PITAR_DEV)*(1-au_pxa_rho-au_pxa_f0-au_pxa_c0-au_pxa_c1)+au_pxa_ecm*(AU_P_XAG_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XAG_L(-1))+res_AU_PI_XAG;
	[blockname='',name='AU_P_XAG_L']
	AU_P_XAG_L =  AU_PITAR_DEV+au_piss_au+AU_P_XAG_L(-1)+AU_PI_XAG-AU_PIBAR;
	[blockname='',name='AU_P_XAG_STAR_L']
	AU_P_XAG_STAR_L =  AU_P_QNM_L+au_pxa_wf*(AU_P_FARM_XD_L-AU_P_QNM_L)+au_pxa_wc*(AU_P_PCM_XD_L-AU_P_QNM_L);
	[blockname='',name='AU_PI_XNR']
	AU_PI_XNR =  au_pxn_rho*AU_PI_XNR(-1)+(AU_P_PCM_XD_L-AU_P_PCM_XD_L(-1))*au_pxn_c0+au_pxn_m0*(AU_P_COM_XD_L-AU_P_COM_XD_L(-1))+(AU_P_FARM_XD_L-AU_P_FARM_XD_L(-1))*au_pxn_f0+(au_piss_au+AU_PITAR_DEV)*(1-au_pxn_rho-au_pxn_c0-au_pxn_m0-au_pxn_f0)+au_pxn_ecm*(AU_P_XNR_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_XNR_L(-1))+res_AU_PI_XNR;
	[blockname='',name='AU_P_XNR_L']
	AU_P_XNR_L =  AU_PITAR_DEV+au_piss_au+AU_P_XNR_L(-1)+AU_PI_XNR-AU_PIBAR;
	[blockname='',name='AU_P_XNR_STAR_L']
	AU_P_XNR_STAR_L =  AU_P_QNM_L+(AU_P_PCM_XD_L-AU_P_QNM_L)*au_pxn_wc+au_pxn_wm*(AU_P_COM_XD_L-AU_P_QNM_L)+(AU_P_FARM_XD_L-AU_P_QNM_L)*au_pxn_wf;
	[blockname='',name='AU_P_BULK_XD_L']
	AU_P_BULK_XD_L =  AU_S_GAP+AU_P_QNM_L+au_xd_lvl+100*(AU_PCOM_L+AU_PBULK_W+AU_XUSD_W)+AU_S_BAR;
	[blockname='',name='AU_P_COM_XD_L']
	AU_P_COM_XD_L =  AU_S_BAR+AU_S_GAP+AU_P_QNM_L+au_xd_lvl+100*(AU_PCOM_L+AU_XUSD_W);
	[blockname='',name='AU_P_FARM_XD_L']
	AU_P_FARM_XD_L =  AU_S_BAR+AU_S_GAP+AU_P_QNM_L+au_xd_lvl+AU_P_FARM_USD_L+100*AU_XUSD_W;
	[blockname='',name='AU_P_PCM_XD_L']
	AU_P_PCM_XD_L =  AU_P_QNM_L+AU_PCM_AUD_L-AU_PQ_NM_CYC;
	[blockname='',name='AU_P_M_L']
	AU_P_M_L =  AU_PITAR_DEV+au_piss_au+AU_P_M_L(-1)+AU_PI_M-AU_PIBAR;
	[blockname='',name='AU_P_STAR_L']
	AU_P_STAR_L =  AU_P_STAR_L(-1)+AU_PIBAR-au_piss_au-AU_PITAR_DEV;
	[blockname='',name='AU_MN_L']
	AU_MN_L =  log(AU_M)+AU_P_M_L/100;
	[blockname='',name='AU_IBN_L']
	AU_IBN_L =  log(AU_IB)+AU_P_IB_L/100;
	[blockname='',name='AU_XN_L']
	AU_XN_L =  log(AU_X)+AU_P_X_L/100;
	[blockname='',name='AU_CN_L']
	AU_CN_L =  log(AU_HH_COR)+AU_P_C_L/100;
	[blockname='',name='AU_IHN_L']
	AU_IHN_L =  log(AU_IH)+AU_P_IH_L/100;
	[blockname='',name='AU_PI_AU_TRAD']
	AU_PI_AU_TRAD =  AU_PI_M*au_delta_trad_pm+AU_PIBAR*(1-au_delta_trad_pm)+au_delta_trad_pcom*(AU_E_L+100*AU_DPCOM-AU_E_L(-1))+AU_S_GAP*au_delta_trad_s;
	[blockname='',name='AU_PI_AU_NONTRAD']
	AU_PI_AU_NONTRAD =  (AU_PI_AU-AU_PI_AU_TRAD*au_cpi_trad_w)/(1-au_cpi_trad_w);
	[blockname='',name='AU_PI_W_NMK']
	AU_PI_W_NMK =  au_rho_wnmk*AU_PI_W_NMK(-1)+diff(log(AU_W))*100*(1-au_rho_wnmk)+res_AU_PI_W_NMK;
	[blockname='',name='AU_PI_G']
	AU_PI_G =  au_rho_pg*AU_PI_G(-1)+au_alpha_pg*(AU_PI_W_NMK-au_prod_pub-diff(AU_PROD_LAB)*100*au_pg_eff_on)+diff(log(AU_PQ_NM))*100*(1-au_rho_pg-au_alpha_pg)+res_AU_PI_G;
	[blockname='',name='AU_P_QG_L']
	AU_P_QG_L =  AU_PITAR_DEV+au_piss_au+AU_P_QG_L(-1)+AU_PI_G-AU_PIBAR;
	[blockname='',name='AU_GN_L']
	AU_GN_L =  log(AU_G)+AU_P_QG_L/100;
	[blockname='',name='AU_PI_W_M']
	AU_PI_W_M =  au_rho_wm*AU_PI_W_M(-1)+diff(log(AU_W))*100*(1-au_rho_wm)+au_theta_wm*100*(diff(log(AU_IB_M))-AU_DLN_KM)+res_AU_PI_W_M;
	[blockname='',name='AU_PQ']
	diff(log(AU_PQ)) =  AU_PI_AU/100+res_AU_PQ_C;
	[blockname='',name='AU_PQ_NM_CYC']
	AU_PQ_NM_CYC =  AU_PQ_NM_CYC(-1)+100*diff(log(AU_PQ_NM))-au_piss_au-AU_PITAR_DEV;
	[blockname='',name='AU_P_QNM_L']
	AU_P_QNM_L =  100*diff(log(AU_PQ_NM))+AU_P_QNM_L(-1);
	[blockname='',name='AU_P_IB_STAR_L']
	AU_P_IB_STAR_L =  au_pib_wq*AU_P_QNM_L+AU_P_M_L*(1-au_pib_wq)+(AU_P_QM_L+AU_PTREND_L-AU_P_QNM_L-au_rp_qm0)*au_pib_wmn+(AU_P_QG_L+AU_P_STAR_L-AU_P_QNM_L-au_rp_qg0)*au_pib_wnk;
	[blockname='',name='AU_E_L']
	AU_E_L =  AU_E_L(-1)+res_AU_E_L+AU_S_GAP-AU_S_GAP(-1)+AU_S_BAR-AU_S_BAR(-1)+AU_PQ_NM_CYC-AU_PQ_NM_CYC(-1)-(AU_PCM_F_L-AU_PCM_F_L(-1));
	[blockname='',name='AU_PCM_AUD_L']
	AU_PCM_AUD_L =  AU_E_L+AU_PCM_F_L;
	[blockname='',name='AU_P_FUEL_AUD_L']
	AU_P_FUEL_AUD_L =  AU_PQ_NM_CYC+100*AU_XUSD_W+AU_S_BAR+AU_S_GAP+AU_P_FUEL_USD_L+au_m9b_lvl;
	[blockname='',name='AU_P_M_NE_STAR_L']
	AU_P_M_NE_STAR_L =  AU_P_QNM_L+(AU_PCM_AUD_L-AU_PQ_NM_CYC)*(1-au_pmne_w);
	[blockname='',name='AU_PI_M_NE']
	AU_PI_M_NE =  au_pmne_rho*AU_PI_M_NE(-1)+100*diff(log(AU_PQ_NM))*au_pmne_alpha+(au_piss_au+AU_PITAR_DEV)*(1-au_pmne_rho-au_pmne_alpha)+au_pmne_sr*(AU_PCM_AUD_L-AU_PCM_AUD_L(-1))+au_pmne_ecm*(AU_P_M_NE_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_M_NE_L(-1))+res_AU_PI_M_NE;
	[blockname='',name='AU_P_M_NE_L']
	AU_P_M_NE_L =  AU_PITAR_DEV+au_piss_au+AU_P_M_NE_L(-1)+AU_PI_M_NE-AU_PIBAR;
	[blockname='',name='AU_P_M_E_STAR_L']
	AU_P_M_E_STAR_L =  AU_P_QNM_L+au_pme_w*(AU_P_FUEL_AUD_L-AU_PQ_NM_CYC);
	[blockname='',name='AU_PI_M_E']
	AU_PI_M_E =  AU_PITAR_DEV+au_piss_au+AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1)+res_AU_PI_M_E;
	[blockname='',name='AU_P_M_E_L']
	AU_P_M_E_L =  AU_PITAR_DEV+au_piss_au+AU_P_M_E_L(-1)+AU_PI_M_E-AU_PIBAR;
	[blockname='',name='AU_PI_Q_M']
	AU_PI_Q_M =  au_pqm_rho*AU_PI_Q_M(-1)+au_pqm_alpha0*(AU_PQ_NM_CYC+AU_S_GAP+AU_S_BAR+100*(AU_PCOM_L-AU_PCOM_L(-1))-(AU_S_GAP(-1)+AU_S_BAR(-1))+100*(AU_XUSD_W-AU_XUSD_W(-1))-AU_PQ_NM_CYC(-1))+au_pqm_alpha1*(AU_PQ_NM_CYC(-1)+AU_S_GAP(-1)+AU_S_BAR(-1)+100*(AU_PCOM_L(-1)-AU_PCOM_L(-2))-(AU_S_GAP(-2)+AU_S_BAR(-2))+100*(AU_XUSD_W(-1)-AU_XUSD_W(-2))-AU_PQ_NM_CYC(-2))-(AU_PQ_NM_CYC-AU_PQ_NM_CYC(-1))*(au_pqm_rho+au_pqm_alpha0+au_pqm_alpha1-1)+au_bw_on*100*(au_pqm_alpha0*(AU_PBW_DEV-AU_PBW_DEV(-1))+au_pqm_alpha1*(AU_PBW_DEV(-1)-AU_PBW_DEV(-2)))+res_AU_PI_Q_M;
	[blockname='',name='AU_PBW_DEV']
	AU_PBW_DEV =  AU_PBULK_W-X_AU_PBWREF;
	[blockname='',name='AU_P_QM_L']
	AU_P_QM_L =  AU_PI_Q_M+AU_P_QM_L(-1);
	[blockname='',name='AU_P_OIL_AUD_L']
	AU_P_OIL_AUD_L =  au_m9b_lvl+AU_PQ_NM_CYC+100*AU_XUSD_W+AU_S_BAR+AU_S_GAP+AU_P_OIL_USD_L;
	[blockname='',name='AU_P_EN_STAR_L']
	AU_P_EN_STAR_L =  AU_P_QNM_L*(1-au_en_omega)+AU_P_M_E_L*au_en_omega;
	[blockname='',name='AU_PI_AU_EN']
	AU_PI_AU_EN =  AU_PIBAR+au_en_rho*(AU_PI_AU_EN(-1)-AU_PIBAR)+(1-au_en_rho)*(AU_P_EN_STAR_L-AU_P_EN_STAR_L(-1)+au_en_omega*(AU_P_STAR_L-AU_P_STAR_L(-1))-AU_PIBAR)+au_en_ecm*(AU_P_EN_STAR_L(-1)-AU_P_STAR_L(-1)*(1-au_en_omega)-AU_P_EN_L(-1))+res_AU_PI_AU_EN;
	[blockname='',name='AU_P_EN_L']
	AU_P_EN_L =  AU_PITAR_DEV+au_piss_au+AU_P_EN_L(-1)+AU_PI_AU_EN-AU_PIBAR;
	[blockname='',name='AU_P_FOOD_STAR_L']
	AU_P_FOOD_STAR_L =  AU_P_QNM_L+au_food_omega*(AU_P_OIL_AUD_L-AU_PQ_NM_CYC);
	[blockname='',name='AU_PI_AU_FOOD']
	AU_PI_AU_FOOD =  AU_PIBAR+au_food_rho*(AU_PI_AU_FOOD(-1)-AU_PIBAR)+(1-au_food_rho)*(AU_P_FOOD_STAR_L-AU_P_FOOD_STAR_L(-1)-AU_PIBAR)+au_food_ecm*(AU_P_FOOD_STAR_L(-1)-AU_P_STAR_L(-1)-AU_P_FOOD_L(-1))+res_AU_PI_AU_FOOD;
	[blockname='',name='AU_P_FOOD_L']
	AU_P_FOOD_L =  AU_PITAR_DEV+au_piss_au+AU_P_FOOD_L(-1)+AU_PI_AU_FOOD-AU_PIBAR;
	[blockname='',name='AU_PI_C']
	AU_PI_C =  au_pc_rho*AU_PI_C(-1)+diff(log(AU_PQ_NM))*100*au_pc_alpha+AU_PI_M*au_pc_sm+(au_piss_au+AU_PITAR_DEV)*(1-au_pc_rho-au_pc_alpha-au_pc_sm)+100*au_gstpt_sr*(diff(AU_TAU_GST_GAP)-au_pc_rho*diff(AU_TAU_GST_GAP(-1)))+au_b_ecm_pc*(AU_P_QNM_L(-1)*(1-au_pc_wn-au_pc_wdw-au_pc_wl)+au_pc_wn*(AU_P_STAR_L(-1)+AU_P_QG_L(-1))+au_pc_wmn*(AU_P_QM_L(-1)+AU_PTREND_L(-1)-AU_P_QNM_L(-1)-au_rp_qm0)+au_pc_wdw*(AU_PTREND_L(-1)+AU_P_QDW_LEVEL(-1))+au_pc_wl*(AU_P_STAR_L(-1)+AU_P_M_L(-1))-AU_P_C_L(-1)-AU_P_STAR_L(-1)-au_pc_lvl0+AU_TAU_GST_GAP(-1)*100*au_gstpt_lr)+(AU_PI_AU_EN-AU_PIBAR)*au_pc_en+(AU_PI_AU_FOOD-AU_PIBAR)*au_pc_food+res_AU_PI_C;
	[blockname='',name='AU_PI_AU_CORE']
	AU_PI_AU_CORE =  AU_PI_C-(AU_PI_AU_EN-AU_PIBAR)*au_pc_en-(AU_PI_AU_FOOD-AU_PIBAR)*au_pc_food+res_AU_PI_AU_CORE;
	[blockname='',name='AU_PI_AU']
	AU_PI_AU =  AU_PI_AU_FOOD*au_cpi_w_food+AU_PI_AU_EN*au_cpi_w_en+au_cpi_w_rent*AU_PI_AU_RENT+AU_PI_AU_CORE*(1-au_cpi_w_food-au_cpi_w_en-au_cpi_w_rent);
	[blockname='',name='AU_PI_AU_RENT']
	AU_PI_AU_RENT =  au_piss_au+AU_PITAR_DEV+AU_PI_Q_DW+res_AU_PI_AU_RENT;
	[blockname='',name='AU_RER_PQ_GAP']
	AU_RER_PQ_GAP =  (AU_PCM_AUD_L-AU_PQ_NM_CYC)/100;
	[blockname='',name='AU_RER_PQ_EQ']
	AU_RER_PQ_EQ =  AU_RER_PQ_GAP-(AU_S_BAR-AU_S_BAR_REF)/100;
	[blockname='',name='AU_PQ_MGN_M']
	AU_PQ_MGN_M =  AU_RER_PQ_GAP-AU_RER_PQ_GAP(-1);
	[blockname='',name='AU_PQ_MGN_C']
	AU_PQ_MGN_C =  AU_PCOM_L-AU_PCOM_L(-1)+(AU_S_GAP+AU_S_BAR-AU_S_GAP(-1)-AU_S_BAR(-1))/100-(AU_PQ_NM_CYC-AU_PQ_NM_CYC(-1))/100;
	[blockname='',name='AU_W']
	diff(log(AU_W)) =  au_w_pac_L1*diff(log(AU_W(-1)))+au_w_anchor*(au_pi_ss+AU_PITAR_DEV)/100+au_w_index*diff(log(AU_PQ(-1)))+au_w_prod_sr*diff(AU_PROD_LAB)-au_w_kappa*AU_PV_U/100-au_w_rw_gap*diff(AU_RW_L(-1))-AU_RW_L(-1)*au_ecm_pac_w+au_wage_mspill*(diff(log(AU_IB_M))-au_g_km/100-AU_DLN_KM)+res_AU_W;
	[blockname='',name='AU_RW_L']
	AU_RW_L =  AU_PQ_O-log(AU_PQ_NM);
	[blockname='',name='AU_W_O', rename='AU_W_tmp->AU_W_O']
	AU_W_O =  res_AU_W_O+au_wage_tar_const+au_w_hom*log(AU_PQ_NM(-1))+au_w_prod_tr*AU_PROD_LAB(-1);
	[blockname='',name='AU_PV_U']
	AU_PV_U =  (1-0.98)*au_pvu_live*AU_U_GAP(-1)/100;
	[blockname='',name='AU_X_NR']
	diff(log(AU_X_NR)) =  au_g_x/100+au_ecm_pac_x*AU_X_NR_GAP(-1)+au_x_pac_L1*(diff(log(AU_X_NR(-1)))-au_g_x/100)+au_x_do*(diff(AU_X_NR_O)-au_g_x/100)+(au_x_us*AU_YHAT_US/100+au_x_fx*AU_S_GAP/100)/(1-au_w_x_res)+res_AU_X_NR;
	[blockname='',name='AU_X_NR_O', rename='AU_X_NR_tmp->AU_X_NR_O']
	AU_X_NR_O =  res_AU_X_NR_O+au_exp_tar_const+au_xnr_wdr*AU_WDR_L+au_xnr_gamma*AU_RER_PQ_GAP+au_xnr_tau*AU_XNR_TR;
	[blockname='',name='AU_X_NR_GAP']
	AU_X_NR_GAP =  AU_X_NR_O-log(AU_X_NR);
	[blockname='',name='AU_X_AG']
	diff(log(AU_X_AG)) =  diff(AU_X_AG_O(-1))+au_xag_a*(diff(AU_X_AG_O)-diff(AU_X_AG_O(-1)))+au_ecm_xag*AU_X_AG_GAP(-1)+res_AU_X_AG;
	[blockname='',name='AU_X_AG_GAP']
	AU_X_AG_GAP =  AU_X_AG_O-log(AU_X_AG);
	[blockname='',name='AU_X_AG_O']
	AU_X_AG_O =  log(AU_Q_AG)+au_xag_const+res_AU_X_AG_O;
	[blockname='',name='AU_X_RES']
	diff(log(AU_X_RES)) =  diff(AU_X_RES_O(-1))+au_xres_a*(diff(AU_X_RES_O)-diff(AU_X_RES_O(-1)))+au_ecm_xres*AU_X_RES_GAP(-1)+res_AU_X_RES;
	[blockname='',name='AU_X_RES_GAP']
	AU_X_RES_GAP =  AU_X_RES_O-log(AU_X_RES);
	[blockname='',name='AU_X_RES_O']
	AU_X_RES_O =  log((AU_Q_M-AU_XR_M*AU_MN_DOM)/(AU_XR_M*au_mn_xres_c));
	[blockname='',name='AU_MN_DOM']
	AU_MN_DOM =  au_mnio_c*AU_HH_COR+AU_IB*au_mnio_ibx+AU_IH*au_mnio_ih+AU_G*au_mnio_gc+au_mnio_gi*AU_IG+AU_X_NR*au_mnio_xnr+au_mnio_xag*AU_X_AG;
	[blockname='',name='AU_X']
	AU_X =  AU_X_AG+AU_X_NR+AU_X_RES;
	[blockname='',name='AU_X_O']
	AU_X_O =  log(exp(AU_X_RES_O)+exp(AU_X_NR_O)+exp(AU_X_AG_O));
	[blockname='',name='AU_X_GAP']
	AU_X_GAP =  AU_X_O-log(AU_X);
	[blockname='',name='AU_BUF_M']
	AU_BUF_M =  AU_Q_M-AU_XR_M*(AU_MN_DOM+AU_X_RES*au_mn_xres_c);
	[blockname='',name='AU_IB']
	AU_IB =  AU_IB_M+AU_IB_NM+AU_IB_AG*exp(AU_GSC);
	[blockname='',name='AU_QM_GAP']
	AU_QM_GAP =  au_rho_qm*AU_QM_GAP(-1)+au_psi_qm*(AU_PCOM_L-AU_PCOM_BAR)+au_psi_qm_wd*AU_YHAT_US(-1)/100+res_AU_QM_GAP;
	[blockname='',name='AU_XDD']
	AU_XDD =  au_xdd_c*(AU_DLN_C-AU_G_QNM/100)+au_xdd_ib*(diff(log(AU_IB))-AU_G_QNM/100)+au_xdd_ih*(diff(log(AU_IH))-AU_G_QNM/100)+au_xdd_g*(diff(log(AU_G))-AU_G_QNM/100)+au_xdd_x*(diff(log(AU_X))-AU_G_QNM/100);
	[blockname='',name='AU_M']
	diff(log(AU_M)) =  au_g_m/100+au_ecm_pac_m*(AU_M_O(-1)-log(AU_M(-1)))+au_m_pac_L1*(diff(log(AU_M(-1)))-au_g_m/100)+diff(AU_IAD_L)-AU_G_IAD+res_AU_M;
	[blockname='',name='AU_M_O', rename='AU_M_tmp->AU_M_O']
	AU_M_O =  res_AU_M_O+au_imp_tar_const+au_imp_tar_shift*AU_M_SHIFT+AU_IAD_L*au_m_abs+AU_RPM_NE_GAP*au_gamma_m_ne_w+AU_RPM_E_GAP*au_gamma_m_e_w+chi_m_cyc_w*AU_YHAT_NM_DEM(-1);
	[blockname='',name='AU_IAD_L']
	AU_IAD_L =  w_iad_c*log(AU_HH_COR)+w_iad_ibnm*log(AU_IB_NM+AU_IB_AG*exp(AU_GSC))+w_iad_ibm*log(AU_IB_M)+w_iad_ih*log(AU_IH)+w_iad_g*log(AU_G)+w_iad_xres*log(AU_X_RES)+w_iad_xnr*log(AU_X_NR)+w_iad_xag*log(AU_X_AG)+w_iad_ig*log(AU_IG)+res_AU_IAD_L;
	[blockname='',name='AU_IAD_E_L']
	AU_IAD_E_L =  log(AU_HH_COR)*w_iad_e_c+log(AU_IB_NM+AU_IB_AG*exp(AU_GSC))*w_iad_e_ibnm+log(AU_IB_M)*w_iad_e_ibm+log(AU_IH)*w_iad_e_ih+log(AU_G)*w_iad_e_g+w_iad_e_x*log(AU_X)+log(AU_IG)*w_iad_e_ig+res_AU_IAD_E_L;
	[blockname='',name='AU_RPM_NE_GAP']
	AU_RPM_NE_GAP =  (AU_P_M_NE_L+AU_P_STAR_L-AU_P_QNM_L)/100;
	[blockname='',name='AU_RPM_E_GAP']
	AU_RPM_E_GAP =  (AU_P_STAR_L+AU_P_M_E_L-AU_P_QNM_L)/100;
	[blockname='',name='AU_PI_M']
	AU_PI_M =  au_wm_ne*AU_PI_M_NE+au_wm_e*AU_PI_M_E;
	[blockname='',name='AU_G']
	diff(log(AU_G)) =  au_g_g/100+au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*(diff(log(AU_G(-1)))-au_g_g/100)+res_AU_G;
	[blockname='',name='AU_G_O', rename='AU_G_tmp->AU_G_O']
	AU_G_O =  res_AU_G_O+au_fisc_tar_const+au_g_share*AU_QN_GC_TARGET;
	[blockname='',name='AU_QN_G_TARGET']
	AU_QN_G_TARGET =  AU_QN_G_TARGET(-1)+diff(AU_YSTAR_L)+(au_g_g-au_g_y)/100;
	[blockname='',name='AU_IG']
	diff(log(AU_IG)) =  au_g_g/100+au_rho_ig*(diff(log(AU_IG(-1)))-au_g_g/100)+au_b_ig*(AU_QN_G_TARGET(-1)+au_ig_tar_const-log(AU_IG(-1)))+res_AU_IG;
	[blockname='',name='AU_K_G_G']
	AU_K_G_G =  (1-au_delta_k_g-AU_G_QNM/100)*(AU_K_G_G(-1)+AU_G_QNM(-1)/100-AU_G_QNM/100)+(au_delta_k_g+AU_G_QNM/100)*(diff(log(AU_IG))-AU_G_QNM/100);
	[blockname='',name='AU_K_G_L']
	AU_K_G_L =  AU_G_QNM/100+AU_K_G_G+AU_K_G_L(-1);
	[blockname='',name='AU_NMK_TREND']
	AU_NMK_TREND =  au_rho_nt*AU_NMK_TREND(-1)+res_AU_NMK_TREND;
	[blockname='',name='AU_YSTAR_NMK_G']
	AU_YSTAR_NMK_G =  AU_NMK_TREND+au_g_y/100+AU_K_G_G(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(diff(AU_YSTAR_L(-1))-au_g_y/100)+res_AU_YSTAR_NMK_G;
	[blockname='',name='AU_QN_G_L']
	AU_QN_G_L =  AU_QN_G_L(-1)+au_w_gc*au_w_nm_g*(diff(log(AU_G))-AU_G_QNM/100)+(diff(log(AU_IG))-AU_G_QNM/100)*au_w_gi*au_n_gi;
	[blockname='',name='AU_QN_GC_TARGET']
	AU_QN_GC_TARGET =  (au_g_g-au_g_y)/100+AU_QN_GC_TARGET(-1)+AU_YSTAR_NMK_G*au_chi_gnmk+diff(AU_YSTAR_L)*(1-au_chi_gnmk)-au_gk_on*au_chi_gnmk*(AU_YSTAR_NMK_G-diff(AU_YSTAR_L)-X_AU_GKREF);
	[blockname='',name='AU_I_F_GAP']
	AU_I_F_GAP =  (1-au_rho_i_asset)*AU_I10Y_GAP+au_rho_i_asset*AU_I_F_GAP(-1);
	[blockname='',name='AU_I_G_GAP']
	AU_I_G_GAP =  (1-au_rho_i_asset)*AU_I10Y_GAP+au_rho_i_asset*AU_I_G_GAP(-1);
	[blockname='',name='AU_I_H_GAP']
	AU_I_H_GAP =  (1-au_rho_i_asset)*AU_I10Y_GAP+au_rho_i_asset*AU_I_H_GAP(-1);
	[blockname='',name='AU_I_N_GAP']
	AU_I_N_GAP =  (1-au_rho_i_asset)*AU_I10Y_GAP+au_rho_i_asset*AU_I_N_GAP(-1);
	[blockname='',name='AU_TAU_F_GAP']
	AU_TAU_F_GAP =  (1-au_rho_stab_1)*AU_TAU_F_GAP(-1);
	[blockname='',name='AU_TAU_N_GAP']
	AU_TAU_N_GAP =  (1-au_rho_stab_1)*AU_TAU_N_GAP(-1);
	[blockname='',name='AU_TAU_G_GAP']
	AU_TAU_G_GAP =  (1-au_rho_stab_1)*AU_TAU_G_GAP(-1)-au_tauG_ygap*AU_Y_GAP+au_rho_stab_2*AU_B_G+au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1)+res_AU_TAU_G;
	[blockname='',name='AU_B_F']
	AU_B_F =  (-au_w_ib)*(diff(log(AU_IB))-AU_G_QNM/100)-AU_TAU_F_GAP+au_w_F_ss*AU_I_F_GAP/100;
	[blockname='',name='AU_B_G']
	AU_B_G =  (-au_she_gx0)*((AU_G+AU_IG)/AU_YER/au_rs0-1)+AU_Y_GAP*au_alpha_bG_y-AU_TAU_G_GAP+(AU_I_G_GAP+au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*(AU_W_G_GAP(-1)+au_w_G_ss)*AU_YEN(-1)/AU_YEN-au_w_G_ss*(au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*exp((-(AU_PITAR_DEV+au_g_y+au_pi_ss))/100)+au_w_c*AU_TAU_GST_GAP+au_w_bG_payg*AU_TAU_PAYG_GAP+au_w_bG_cit*AU_TAU_CIT_GAP+AU_REV_RES_GAP/100+res_AU_B_G;
	[blockname='',name='AU_B_H']
	AU_B_H =  au_w_c*(AU_Y_GAP-(AU_DLN_C-AU_G_QNM/100))-au_w_ih*(diff(log(AU_IH))-AU_G_QNM/100)+AU_I_H_GAP/100*(-(au_w_G_ss+au_w_F_ss+au_w_N_ss));
	[blockname='',name='AU_B_N']
	AU_B_N =  au_w_N_ss*AU_I_N_GAP/100;
	[blockname='',name='AU_W_F_GAP']
	AU_W_F_GAP =  AU_B_F+au_rho_wealth_smooth*AU_W_F_GAP(-1);
	[blockname='',name='AU_W_G_GAP']
	AU_W_G_GAP =  AU_B_G+(AU_W_G_GAP(-1)+au_w_G_ss)*AU_YEN(-1)/AU_YEN-au_w_G_ss*exp((-(AU_PITAR_DEV+au_g_y+au_pi_ss))/100)+res_AU_W_G;
	[blockname='',name='AU_W_H_GAP']
	AU_W_H_GAP =  AU_B_H+au_rho_wealth_smooth*AU_W_H_GAP(-1);
	[blockname='',name='AU_W_N_GAP']
	AU_W_N_GAP =  AU_B_N+au_rho_wealth_smooth*AU_W_N_GAP(-1);
	[blockname='',name='AU_B_G_RES']
	AU_B_G_RES =  AU_REV_RES_GAP/100-AU_TAU_G_RES+AU_YEN(-1)*(AU_I_G_GAP+au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*AU_W_G_RES(-1)/AU_YEN;
	[blockname='',name='AU_W_G_RES']
	AU_W_G_RES =  AU_B_G_RES+AU_YEN(-1)*AU_W_G_RES(-1)/AU_YEN;
	[blockname='',name='AU_TAU_G_RES']
	AU_TAU_G_RES =  (1-au_rho_stab_1)*AU_TAU_G_RES(-1)+au_rho_stab_2*AU_B_G_RES+au_rho_stab_1*au_kappa_wG_stab*AU_W_G_RES(-1);
	[blockname='',name='AU_TR_H_FISC']
	AU_TR_H_FISC =  au_rho_tr*AU_TR_H_FISC(-1)+(1-au_rho_tr)*au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1)+au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1)))/au_tau_G_ss;
	[blockname='',name='AU_B_ROW']
	AU_B_ROW =  (-(AU_B_N+AU_B_H+AU_B_G+AU_B_F));
	[blockname='',name='AU_REV_RES_GAP']
	AU_REV_RES_GAP =  100*au_chi_cit_gos*(AU_GOS_M/AU_YEN-au_gosm_y0)+100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-au_vnm_y0);
	[blockname='',name='AU_GOV_DEBT_RES']
	AU_GOV_DEBT_RES =  AU_GOV_DEBT_RES(-1)-AU_REV_RES_GAP;
	[blockname='',name='AU_TAU_CIT_GAP']
	AU_TAU_CIT_GAP =  au_rho_tau_CIT*AU_TAU_CIT_GAP(-1)+au_cit_ygap*AU_Y_GAP(-1)+res_fisc_taucit;
	[blockname='',name='AU_CP_GAP']
	AU_CP_GAP =  au_rho_cp*AU_CP_GAP(-1)-AU_W_G_GAP(-1)*au_phi_db-au_phi_df*AU_B_G(-1);
	[blockname='',name='AU_YF_F']
	AU_YF_F =  au_w_F_ss*AU_I_F_GAP/100-AU_TAU_F_GAP;
	[blockname='',name='AU_YF_G']
	AU_YF_G =  au_w_G_ss*AU_I_G_GAP/100;
	[blockname='',name='AU_YF_H']
	AU_YF_H =  AU_TAU_G_GAP+AU_TAU_N_GAP+AU_TAU_F_GAP+AU_I_H_GAP/100*(-(au_w_G_ss+au_w_F_ss+au_w_N_ss));
	[blockname='',name='AU_YF_N']
	AU_YF_N =  au_w_N_ss*AU_I_N_GAP/100-AU_TAU_N_GAP;
	[blockname='',name='AU_I_DEP_GAP']
	AU_I_DEP_GAP =  au_rho_idep*AU_I_DEP_GAP(-1)+(1-au_rho_idep)*(au_omega_dep*(AU_I_AU-au_i_ss-AU_PITAR_EFF)+AU_I10Y_GAP*(1-au_omega_dep))+res_AU_I_DEP;
	[blockname='',name='AU_DEP_INC_GAP']
	AU_DEP_INC_GAP =  au_rho_dep_inc*AU_DEP_INC_GAP(-1)+AU_I_DEP_GAP*(1-au_rho_dep_inc)*au_dep2y_ss+res_AU_DEP_INC;
	[blockname='',name='AU_BLR_HAT']
	AU_BLR_HAT =  au_rho_blr*AU_BLR_HAT(-1)+(1-au_rho_blr)*(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)+res_AU_BLR;
	[blockname='',name='AU_MAPI_HAT']
	AU_MAPI_HAT =  au_rho_mapi*AU_MAPI_HAT(-1)+(1-au_rho_mapi)*AU_PH_GAP+res_AU_MAPI;
	[blockname='',name='AU_MAPU_HAT']
	AU_MAPU_HAT =  au_rho_mapu*AU_MAPU_HAT(-1)+(1-au_rho_mapu)*(diff(log(AU_IH))-au_g_ih/100)+res_AU_MAPU;
	[blockname='',name='AU_DY_BAR_GAP']
	AU_DY_BAR_GAP =  AU_DY_BAR_GAP(-1)+res_AU_DY_BAR;
	[blockname='',name='AU_TO_GAP']
	AU_TO_GAP =  au_rho_to*AU_TO_GAP(-1)+au_a_to_ph*AU_DLN_PH(-1)-au_a_to_stamp*AU_TAU_STAMP_GAP(-1)-au_a_to_r*AU_I_GAP(-1)/100+res_AU_TO;
	[blockname='',name='AU_D2Y_GAP']
	AU_D2Y_GAP =  au_rho_d2y*AU_D2Y_GAP(-1)+AU_TO_GAP(-1)*au_a_d2y_to+res_AU_D2Y;
	[blockname='',name='AU_WT_H_REAL_GAP']
	AU_WT_H_REAL_GAP =  AU_WB_L+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)+res_AU_WT_H;
	[blockname='',name='AU_TR_H_REAL_GAP']
	AU_TR_H_REAL_GAP =  (1-au_rho_tr)*au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1)+au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1)))/au_tau_G_ss+au_rho_tr*AU_TR_H_REAL_GAP(-1)+au_alpha_tr_u*AU_U_GAP(-1)/100+AU_TAU_PAYG_GAP(-1)*au_alpha_tr_payg+res_AU_TR_H;
	[blockname='',name='AU_PROP_H_REAL_GAP']
	AU_PROP_H_REAL_GAP =  log(AU_PROP_HR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L-au_prop_launch+res_AU_PROP_H;
	[blockname='',name='AU_S_H_GAP']
	AU_S_H_GAP =  AU_WT_H_REAL_GAP*au_w_sav_l+AU_TR_H_REAL_GAP*au_w_sav_t+AU_PROP_H_REAL_GAP*au_w_sav_p+AU_TAU_PAYG_GAP*(au_w_sav_p+au_w_sav_l+au_w_sav_t)*au_dis_tax-au_c_share_sav*(log(AU_HH_COR)-AU_HH_OCOR_L)+au_dwi_on*au_w_sav_d*(AU_DWH_REAL-X_AU_DWHREF);
	[blockname='',name='AU_YH_INC_AGG']
	AU_YH_INC_AGG =  log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC)+au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/(au_w_sav_p+au_w_sav_l+au_w_sav_t));
	[blockname='',name='AU_YH_DIS_REP']
	AU_YH_DIS_REP =  log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_p+au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax + au_dwi_on*au_w_sav_d/(au_w_sav_p+au_w_sav_l+au_w_sav_t+au_w_sav_d)*((AU_DWH_REAL-X_AU_DWHREF)-(log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_p+au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax-X_AU_YHDREF)) + au_hh_np*((AU_HH_YNP-X_AU_HHYREF)-(log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_p+au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax + au_dwi_on*au_w_sav_d/(au_w_sav_p+au_w_sav_l+au_w_sav_t+au_w_sav_d)*((AU_DWH_REAL-X_AU_DWHREF)-(log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_p+au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax-X_AU_YHDREF))-X_AU_HHDREF));
	[blockname='',name='AU_DWH_REAL']
	AU_DWH_REAL =  log(AU_VN_DW)-(AU_P_C_L+AU_P_STAR_L+AU_PADJ_C)/100-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L;
	[blockname='',name='AU_DSR_GAP']
	AU_DSR_GAP =  au_rho_dsr*AU_DSR_GAP(-1)+(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)*(1-au_rho_dsr)*au_d2y_ss+AU_D2Y_GAP*au_kappa_dsr_d2y+res_AU_DSR;
	[blockname='',name='AU_FWSTOCK_GAP']
	AU_FWSTOCK_GAP =  (1-au_theta_fw)*AU_FWSTOCK_GAP(-1)+au_s_fw*AU_S_H_GAP(-1)+AU_Y_GAP(-1)*au_alpha_fw_y+AU_I_GAP(-1)/100*au_alpha_fw_i+au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))+res_AU_FW;
	[blockname='',name='AU_WEALTH_GAP']
	AU_WEALTH_GAP =  au_rho_wlth*AU_WEALTH_GAP(-1)+(1-au_rho_wlth)*(au_kappa_ph*AU_PH_GAP(-1)+au_kappa_ihq*(log(AU_IH(-1))-AU_IH_O(-1))-au_kappa_nwy*(au_cty_on*(AU_YH_DIS_REP(-1)-X_AU_YHREF(-1)+(AU_P_C_L(-2)+AU_P_STAR_L(-2)+AU_PADJ_C(-2)-AU_P_QNM_L(-2))/100-X_AU_PCREF(-1)))-AU_D2Y_GAP(-1)*au_kappa_debt+AU_FWSTOCK_GAP(-1)*au_kappa_fw)+res_AU_WEALTH;
	[blockname='',name='AU_HH_YNP']
	AU_HH_YNP =  log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP))/(au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax_np;
	[blockname='',name='AU_HH_IFT']
	AU_HH_IFT =  au_hh_ssup*AU_WT_H_REAL_GAP+au_hh_simp*AU_PROP_H_REAL_GAP;
	[blockname='',name='AU_HH_RL']
	AU_HH_RL =  AU_HH_RL(-1)+au_hh_kl*(AU_I_LH-AU_HH_RL(-1));
	[blockname='',name='AU_HH_RD']
	AU_HH_RD =  AU_HH_RD(-1)+au_hh_kd*(AU_I_DEP_GAP+AU_PITAR_EFF-AU_HH_RD(-1));
	[blockname='',name='AU_HH_NLF']
	AU_HH_NLF =  AU_HH_YNP+au_hh_sdiv*AU_PROP_H_REAL_GAP+au_hh_sdw*AU_DWH_REAL+4*au_hh_dd*AU_HH_RD/100-4*au_hh_dl*AU_HH_RL/100-au_hh_sc*(log(AU_HH_COR)-AU_ELS_L)-au_hh_sih*(log(AU_IH)-AU_ELS_L)-au_hh_ssup*AU_WT_H_REAL_GAP;
	[blockname='',name='AU_HH_NLA']
	AU_HH_NLA =  AU_HH_NLA(-1)/(1+au_hh_g)-au_hh_nla0*(AU_HH_YNP-AU_HH_YNP(-1)+(diff(AU_ELS_L)-au_g_y/100)+diff(log(AU_PQ)))+AU_HH_NLF/4;
	[blockname='',name='AU_HH_IFA']
	AU_HH_IFA =  AU_HH_IFA(-1)/(1+au_hh_g)+au_hh_ifa0*(au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+AU_HH_IFT/4+au_hh3_on*(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_IFA(-1)-X_AU_HHIREF);
	[blockname='',name='AU_HH_HA']
	AU_HH_HA =  AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+au_hh_ha0*(AU_DLN_PH-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4+au_hh3_on*(1-au_hh_dep)*(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_HA(-1)-X_AU_HHHREF);
	[blockname='',name='AU_POT_TREND']
	AU_POT_TREND =  au_g_y/100+AU_POT_TREND(-1);
	[blockname='',name='AU_NMK_RESID']
	AU_NMK_RESID =  AU_NMK_TREND+AU_NMK_RESID(-1)+res_AU_NMK_RESID;
	[blockname='',name='AU_DLN_G_REP']
	AU_DLN_G_REP =  diff(log(AU_G))*100;
	[blockname='',name='AU_G_DEM_GAP']
	AU_G_DEM_GAP =  AU_G_DEM_GAP(-1)+100*(diff(log(AU_G))-au_g_g/100);
	[blockname='',name='AU_EPS_NMK']
	AU_EPS_NMK =  AU_YHAT_NMK_GAP-au_rho_nmk*AU_YHAT_NMK_GAP(-1)-au_beta_nmk_xed*AU_YHAT_US/100-au_beta_nmk_c*AU_YHAT_NM_DEM(-1);
	[blockname='',name='AU_QN_NMK_L']
	AU_QN_NMK_L =  AU_NMK_RESID+AU_K_G_L(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(au_g_y/100+AU_YSTAR_L(-1))+au_g_y*au_kappa_qk_g/100;
	[blockname='',name='AU_YHAT_NMK_DEM']
	AU_YHAT_NMK_DEM =  au_yhat_nmkdem_const+AU_Q_NMK_DEM_L-AU_QN_NMK_L*au_w_qn_nmk;
	[blockname='',name='AU_Q_NMK_L']
	AU_Q_NMK_L =  AU_QN_NMK_L+AU_YHAT_NMK_DEM/au_w_qn_nmk;
	[blockname='',name='AU_DLN_Q_NMK']
	AU_DLN_Q_NMK =  AU_Q_NMK_L-AU_Q_NMK_L(-1);
	[blockname='',name='AU_KB']
	AU_KB =  AU_KB_NM+exp(AU_KM_L)+AU_KB_AG+res_AU_KB;
	[blockname='',name='AU_KH']
	AU_KH =  (1-au_delta_h)*AU_KH(-1)+AU_IH+res_AU_KH;
	[blockname='',name='AU_K']
	AU_K =  AU_KB+AU_KH;
	[blockname='',name='AU_NSTAR_L']
	AU_NSTAR_L =  AU_NSUP_L+log(1-AU_UBAR_EFF/100);
	[blockname='',name='AU_ELS_L']
	AU_ELS_L =  log(1-AU_UBAR_EFF/100)+AU_EFF_L+AU_LSUP_L;
	[blockname='',name='AU_YSTAR_L']
	AU_YSTAR_L =  AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_K)-AU_ELS_L))+1-au_ces_alpha);
	[blockname='',name='AU_PROD_TR']
	AU_PROD_TR =  AU_YSTAR_L-AU_NSTAR_L;
	[blockname='',name='AU_PROD_LAB']
	AU_PROD_LAB =  AU_EFF_L+AU_LSUP_L-AU_NSUP_L;
	[blockname='',name='AU_U_GAP']
	AU_U_GAP =  100*(1-AU_UBAR_EFF/100)*(1-exp(AU_N_LEVEL-au_phi_lfp*AU_LFP_GAP))+res_AU_U_GAP;
	[blockname='',name='AU_U']
	AU_U =  AU_UBAR_EFF+AU_U_GAP;
	[blockname='',name='AU_HD_GAP']
	AU_HD_GAP =  au_rho_hd*AU_HD_GAP(-1)+diff(AU_POP_L)-au_g_pop/100-(diff(log(AU_KH))-AU_G_QNM/100)+res_AU_HD_GAP;
	[blockname='',name='AU_KB_NM']
	AU_KB_NM =  (1-au_delta_k)*AU_KB_NM(-1)+AU_IB_NM+res_AU_KB_NM;
	[blockname='',name='AU_KB_AG']
	AU_KB_AG =  (1-au_delta_k)*AU_KB_AG(-1)+AU_IB_AG*exp(AU_GSC)+res_AU_KB_AG;
	[blockname='',name='AU_WDR_DD']
	AU_WDR_DD =  AU_WDR_DD(-1)+diff(AU_WDR_L)-AU_G_WORLD/100;
	[blockname='',name='AU_WDR_CAP']
	AU_WDR_CAP =  au_rho_wdrcap*AU_WDR_CAP(-1)+(1-au_rho_wdrcap)*AU_WDR_DD_BAR;
	[blockname='',name='AU_QN_NM_L']
	AU_QN_NM_L =  (AU_ELS_L+au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF))+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-(AU_ELS_L+au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF))-au_ces_kl0_nm)))+au_kappa_xq*(AU_WDR_DD*(1-au_chi_wdrcap)+AU_WDR_CAP*au_chi_wdrcap);
	[blockname='',name='AU_K_DW_G']
	AU_K_DW_G =  (1-au_delta_h-AU_G_QNM/100)*(AU_K_DW_G(-1)+AU_G_QNM(-1)/100-AU_G_QNM/100)+(au_delta_h+AU_G_QNM/100)*(diff(log(AU_IH))-AU_G_QNM/100);
	[blockname='',name='AU_K_DW_USE']
	AU_K_DW_USE =  AU_K_DW_G+au_chi_csup*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1));
	[blockname='',name='AU_X_RES_USE']
	AU_X_RES_USE =  au_eta_xm*diff(AU_QNM_CYC)+au_eta_xm*au_xres_leff*(diff(AU_ELS_L)-diff(AU_QM_TREND))+au_b_xres*AU_S_GAP/100+au_eta_xm*au_chi_xsup*diff(AU_QM_GAP)-au_chi_xdd*AU_XDD/(au_w_x*au_mn_xres_c*au_w_x_res);
	[blockname='',name='AU_YHAT_AG_GAP']
	AU_YHAT_AG_GAP =  au_rho_ag*AU_YHAT_AG_GAP(-1)+res_AU_YHAT_AG_GAP;
	[blockname='',name='AU_X_AG_USE']
	AU_X_AG_USE =  diff(log(AU_X_AG))-AU_G_QNM/100;
	[blockname='',name='AU_IAD']
	AU_IAD =  diff(AU_IAD_L)-AU_G_IAD;
	[blockname='',name='AU_IAD_E']
	AU_IAD_E =  diff(AU_IAD_E_L)-AU_G_IAD;
	[blockname='',name='AU_Q_NM_DEM_L']
	AU_Q_NM_DEM_L =  AU_Q_NM_DEM_L(-1)+au_w_c*(au_m_cnr*(AU_DLN_C-AU_G_QNM/100)+AU_K_DW_USE*au_s_crent*(au_m_crent-au_m_cnr))+au_w_ib*au_m_ib*(diff(log(AU_IB))-AU_G_QNM/100-au_w_ib_m*diff(log(AU_IB_M)))+diff(log(AU_IB_M))*au_w_ib_m*au_w_ib*au_phi_mcapex_dom+(diff(log(AU_IH))-AU_G_QNM/100)*au_w_ih*au_m_ih+au_w_gc*au_m_g*(diff(log(AU_G))-AU_G_QNM/100)+au_w_gi*au_m_gi*(diff(log(AU_IG))-AU_G_QNM/100)+au_w_x*(au_m_xoth*(diff(log(AU_X))-AU_G_QNM/100)+AU_X_RES_USE*au_w_x_res*(au_m_xres-au_m_xoth)+AU_X_AG_USE*au_w_x_ag_val*(au_m_xag-au_m_xoth))-au_w_m*au_phi_msub*(diff(log(AU_M))-AU_G_QNM/100-(AU_IAD*au_w_m_ne+AU_IAD_E*au_w_m_e))-AU_YHAT_NM_DEM(-1)*au_theta_dem+AU_G_QNM*au_w_qn_nm/100;
	[blockname='',name='AU_QNM_ABS']
	AU_QNM_ABS =  au_rho_abs*AU_QNM_ABS(-1)+(1-au_rho_abs)*(AU_QNM_CYC+au_xres_leff*(AU_ELS_L-AU_QM_TREND-au_qm_els0));
	[blockname='',name='AU_YHAT_NMK_GAP']
	AU_YHAT_NMK_GAP =  au_beta_nmk_c*AU_YHAT_NM_DEM(-1)+au_rho_nmk*AU_YHAT_NMK_GAP(-1)+au_beta_nmk_xed*AU_YHAT_US/100+res_AU_YHAT_NMK_GAP;
	[blockname='',name='AU_YHAT_DW_GAP']
	AU_YHAT_DW_GAP =  AU_YHAT_DW_GAP(-1)*au_rho_dw+AU_YHAT_NM_DEM(-1)*au_beta_dw_c+res_AU_YHAT_DW_GAP;
	[blockname='',name='AU_IV_STOCK']
	AU_IV_STOCK =  (1-au_lambda_iv)*AU_IV_STOCK(-1)+au_psi_iv*AU_Y_GAP(-1)+res_AU_IV_STOCK;
	[blockname='',name='AU_IV_GAP']
	AU_IV_GAP =  AU_IV_STOCK-AU_IV_STOCK(-1);
	[blockname='',name='AU_IV_M']
	AU_IV_M =  AU_QM_GAP*au_chi_ivm*(au_w_qn_m-au_mn_xres_c*au_w_x_res*au_w_x*au_eta_xm*au_chi_xsup)+(AU_QNM_CYC+au_xres_leff*(AU_ELS_L-AU_QM_TREND-au_qm_els0))*(au_w_qn_m-au_mn_xres_c*au_w_x_res*au_w_x*au_eta_xm*au_chi_xsup)*au_chi_ivmcap;
	[blockname='',name='AU_IV_L']
	AU_IV_L =  AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM*exp(AU_GSC)+AU_IV_AGS;
	[blockname='',name='AU_S_AGS']
	AU_S_AGS =  (1-au_ags_d)*AU_S_AGS(-1)+au_ags_on*(AU_Q_AG-au_ags_cx*AU_X_AG-exp(AU_ELS_L)*X_AU_AGSREF);
	[blockname='',name='AU_IV_AGS']
	AU_IV_AGS =  AU_S_AGS-AU_S_AGS(-1);
	[blockname='',name='AU_YHAT_DOM']
	AU_YHAT_DOM =  AU_IV_GAP-AU_IV_GAP(-1)+(AU_DLN_C-AU_G_QNM/100)*au_ldsh_c+(diff(log(AU_IB))-AU_G_QNM/100)*au_ldsh_ibt+(diff(log(AU_IH))-AU_G_QNM/100)*au_ldsh_ih+(diff(log(AU_G))-AU_G_QNM/100)*(1-au_w_nm_g)*au_ldsh_gc+(diff(log(AU_IG))-AU_G_QNM/100)*au_ldsh_gi+au_ldsh_x*(diff(log(AU_X_NR))-AU_G_QNM/100)-(diff(log(AU_M))-AU_G_QNM/100)*au_ldsh_m;
	[blockname='',name='AU_YHAT_NM']
	AU_YHAT_NM =  au_rho_ynm*AU_YHAT_NM(-1)+AU_EPS_Q+AU_YHAT_DOM-au_ldsh_ibm*(diff(log(AU_IB_M))-AU_G_QNM/100);
	[blockname='',name='AU_EPS_Q']
	AU_EPS_Q =  res_AU_EPS_Q;
	[blockname='',name='AU_N_LEVEL']
	AU_N_LEVEL =  log(AU_N)-AU_NSTAR_L;
	[blockname='',name='AU_LFP_GAP']
	AU_LFP_GAP =  au_rho_lfp*AU_LFP_GAP(-1)+au_alpha_lfp_u*AU_U_GAP(-1)/100+res_AU_LFP_GAP;
	[blockname='',name='AU_H_GAP']
	AU_H_GAP =  au_rho_h*AU_H_GAP(-1)+au_alpha_h_y*AU_YHAT_NM_DEM/au_w_qn_nm-au_lambda_h*(AU_H_GAP(-1)-AU_H_STAR_GAP(-1))+res_AU_H_GAP;
	[blockname='',name='AU_H_STAR_GAP']
	AU_H_STAR_GAP =  AU_H_STAR_GAP(-1)*au_rhoh_star+res_AU_H_STAR_GAP;
	[blockname='',name='AU_LFP_STAR_GAP']
	AU_LFP_STAR_GAP =  au_lfpstar_rho*AU_LFP_STAR_GAP(-1)+res_AU_LFP_STAR;
	[blockname='',name='AU_DLN_H_STAR']
	AU_DLN_H_STAR =  AU_H_STAR_GAP-AU_H_STAR_GAP(-1);
	[blockname='',name='AU_USTAR_GAP']
	AU_USTAR_GAP =  au_rho_ustar*AU_USTAR_GAP(-1)+res_AU_USTAR;
	[blockname='',name='AU_UBAR_EFF']
	AU_UBAR_EFF =  AU_USTAR_GAP+AU_UBAR;
	[blockname='',name='AU_NAIRU_REP']
	AU_NAIRU_REP =  AU_USTAR_GAP+au_u_star_ss;
	[blockname='',name='AU_DLN_LFP_STAR']
	AU_DLN_LFP_STAR =  AU_LFP_STAR_GAP-AU_LFP_STAR_GAP(-1);
	[blockname='',name='AU_DLN_KAGG']
	AU_DLN_KAGG =  (1-au_delta_k-au_g_y/100)*AU_DLN_KAGG(-1)+(au_delta_k+au_g_y/100)*(diff(log(AU_IB))-au_g_ib/100);
	[blockname='',name='AU_KDW_L']
	AU_KDW_L =  log(AU_KH);
	[blockname='',name='AU_DLN_YSTAR_DW_REP']
	AU_DLN_YSTAR_DW_REP =  au_kappa_qh*AU_K_DW_G(-1);
	[blockname='',name='AU_YHAT_NONFARM']
	AU_YHAT_NONFARM =  AU_Y_GAP-au_w_qn_ag*AU_YHAT_AG_GAP;
	[blockname='',name='AU_Q_DIV_L']
	AU_Q_DIV_L =  au_g_y/100+AU_Q_DIV_L(-1)+au_w_c*(AU_DLN_C-au_g_c/100)+(diff(log(AU_IB))-au_g_ib/100)*au_w_ib+au_w_ih*(diff(log(AU_IH))-au_g_ih/100)+au_w_gc*(diff(log(AU_G))-au_g_g/100)+au_w_gi*(diff(log(AU_IG))-au_g_g/100)+au_w_x*(diff(log(AU_X))-au_g_x/100)-au_w_m*(diff(log(AU_M))-au_g_m/100)+AU_IV_GAP-AU_IV_GAP(-1)+AU_IV_M-AU_IV_M(-1);
	[blockname='',name='AU_Q_NMK_DEM_L']
	AU_Q_NMK_DEM_L =  au_w_qn_nmk*log(au_n_cnr*(AU_HH_COR-AU_C_RENT_K)+AU_C_RENT_K*au_n_crent*exp(AU_YHAT_DW_GAP*au_chi_csup)+au_n_ib*(AU_IB_NM+AU_IB_AG*exp(AU_GSC))+AU_IB_M*au_phi_mcapex_nmk+AU_IH*au_n_ih+AU_G*au_w_nm_g+AU_IG*au_n_gi+au_n_xoth*AU_X_NR+au_n_xres*AU_X_RES+au_n_xag*AU_X_AG);
	[blockname='',name='AU_C_RENT_K']
	AU_C_RENT_K =  AU_Q_DW*exp((-AU_YHAT_DW_GAP))/au_od_rent;
	[blockname='',name='AU_TILT_CST']
	AU_TILT_CST =  (1-au_theta_tilt)*AU_TILT_CST(-1)+(AU_DLN_C-au_g_c/100)*au_w_c*au_o_cst_c+au_w_ib*au_o_cst_ib*(diff(log(AU_IB))-au_g_ib/100-au_w_ib_m*diff(log(AU_IB_M)))+diff(log(AU_IB_M))*au_w_ib_m*au_w_ib*au_o_cst_ib/au_m_ib*au_phi_mcapex_dom+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih*au_o_cst_ib+(diff(log(AU_G))-au_g_g/100)*au_w_gc*au_o_cst_g+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_o_cst_ib+(diff(log(AU_X))-au_g_x/100)*au_w_x*au_o_cst_x-au_s_div_cst*(diff(AU_Q_NM_DEM_L)+AU_YHAT_NM_DEM(-1)*au_theta_dem);
	[blockname='',name='AU_TILT_GDS']
	AU_TILT_GDS =  (1-au_theta_tilt)*AU_TILT_GDS(-1)+(AU_DLN_C-au_g_c/100)*au_w_c*au_o_gds_c+(diff(log(AU_IB))-au_g_ib/100-au_w_ib_m*diff(log(AU_IB_M)))*au_w_ib*au_o_gds_ib+diff(log(AU_IB_M))*au_w_ib_m*au_phi_mcapex_dom*au_w_ib*au_o_gds_ib/au_m_ib+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih*au_o_gds_ib+(diff(log(AU_G))-au_g_g/100)*au_w_gc*au_o_gds_g+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_o_gds_ib+(diff(log(AU_X))-au_g_x/100)*au_w_x*au_o_gds_x-(diff(AU_Q_NM_DEM_L)+AU_YHAT_NM_DEM(-1)*au_theta_dem)*au_s_div_gds;
	[blockname='',name='AU_TILT_SVC']
	AU_TILT_SVC =  (1-au_theta_tilt)*AU_TILT_SVC(-1)+(AU_DLN_C-au_g_c/100)*au_w_c*au_o_svc_c+(diff(log(AU_IB))-au_g_ib/100-au_w_ib_m*diff(log(AU_IB_M)))*au_w_ib*au_o_svc_ib+diff(log(AU_IB_M))*au_w_ib_m*au_phi_mcapex_dom*au_w_ib*au_o_svc_ib/au_m_ib+(diff(log(AU_IH))-au_g_ih/100)*au_w_ih*au_o_svc_ib+(diff(log(AU_G))-au_g_g/100)*au_w_gc*au_o_svc_g+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_o_svc_ib+(diff(log(AU_X))-au_g_x/100)*au_w_x*au_o_svc_x-(diff(AU_Q_NM_DEM_L)+AU_YHAT_NM_DEM(-1)*au_theta_dem)*au_s_div_svc;
	[blockname='',name='AU_YHAT_CST_REP']
	AU_YHAT_CST_REP =  AU_TILT_CST+AU_YHAT_NM_DEM*au_s_div_cst;
	[blockname='',name='AU_YHAT_GDS_REP']
	AU_YHAT_GDS_REP =  AU_TILT_GDS+AU_YHAT_NM_DEM*au_s_div_gds;
	[blockname='',name='AU_YHAT_SVC_REP']
	AU_YHAT_SVC_REP =  AU_TILT_SVC+AU_YHAT_NM_DEM*au_s_div_svc;
	[blockname='',name='AU_YHAT_SAT_SUM_REP']
	AU_YHAT_SAT_SUM_REP =  AU_YHAT_SVC_REP+AU_YHAT_CST_REP+AU_YHAT_GDS_REP-AU_YHAT_NM_DEM;
	[blockname='',name='AU_D_IAD_E']
	AU_D_IAD_E =  AU_D_IAD_E(-1)+AU_IAD_E;
	[blockname='',name='AU_NLEAF_M']
	AU_NLEAF_M =  au_n_q_m*(log(AU_Q_M)-AU_ELS_L)+au_a3_nem*(log(AU_IB_M)-AU_KM_L)+AU_NADJ_M;
	[blockname='',name='AU_NLEAF_NMK']
	AU_NLEAF_NMK =  au_n_q_nmk*(log(AU_Q_NMK)-AU_ELS_L-AU_NMKS)+au_gn_on*(1-au_n_q_nmk)*(AU_NMK_XS(-1)-X_AU_NMKXREF)+AU_NADJ_NMK;
	[blockname='',name='AU_NMK_XS']
	AU_NMK_XS =  au_gn_rho*AU_NMK_XS(-1)+(1-au_gn_rho)*(log(AU_Q_NMK)-AU_ELS_L-AU_NMKS);
	[blockname='',name='AU_NLEAF_AG']
	AU_NLEAF_AG =  au_n_q_ag*(log(AU_Q_AG)-AU_ELS_L)+AU_NADJ_AG;
	[blockname='',name='AU_DWS']
	AU_DWS =  au_rho_dw*AU_DWS(-1)+AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1)*au_rho_dw-AU_YHAT_NM_DEM(-1)*au_beta_dw_c+res_AU_DWS;
	[blockname='',name='AU_NMKS']
	AU_NMKS =  au_rho_nmk*AU_NMKS(-1)+AU_YHAT_NMK_GAP-au_rho_nmk*AU_YHAT_NMK_GAP(-1)-au_beta_nmk_xed*AU_YHAT_US/100-au_beta_nmk_c*AU_YHAT_NM_DEM(-1)+res_AU_NMKS;
	[blockname='',name='AU_YER', type='longrun']
	AU_YER =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IB_AG*exp(AU_GSC) + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM*exp(AU_GSC) + res_AU_YER + AU_C_RDEV;
	[blockname='',name='AU_ABS', type='longrun']
	AU_ABS =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IB_AG*exp(AU_GSC) + AU_IH + AU_G + AU_IG + AU_IV_L + AU_REST_DEM*exp(AU_GSC) + res_AU_ABS + AU_C_RDEV;
	[blockname='',name='AU_Y_GAP', type='longrun']
	AU_Y_GAP =  log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;
	[blockname='',name='AU_PCOM_AUD_L']
	AU_PCOM_AUD_L =  AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W;
	[blockname='',name='AU_PCOM_AUD_BAR']
	AU_PCOM_AUD_BAR =  AU_PCOM_BAR + AU_S_BAR/100 + AU_XUSD_W;
	[blockname='',name='AU_PCOM_AUD_EQ']
	AU_PCOM_AUD_EQ =  AU_PCOM_L + AU_S_BAR/100 + AU_XUSD_W;
	[blockname='',name='AU_COE', type='longrun']
	AU_COE =  AU_W*(AU_N_M*AU_ESH_M + AU_N_NMK*AU_ESH_NMK + AU_N_AG*AU_ESH_AG + AU_N_MKT*AU_ESH_MKT) + res_AU_COE;
	[blockname='',name='AU_HH_DIR', type='longrun']
	AU_HH_DIR =  AU_COE / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100) + res_AU_HH_DIR;
	[blockname='',name='AU_Q_M', type='longrun']
	AU_Q_M =  exp(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND) + AU_QM_GAP + AU_QADJ_M);
	[blockname='',name='AU_Q_NM', type='longrun']
	AU_Q_NM =  AU_YER - AU_TLS - AU_SD - AU_Q_M - AU_Q_NMK - AU_Q_DW - AU_Q_AG;
	[blockname='',name='AU_YHAT_NM_DEM', type='longrun']
	AU_YHAT_NM_DEM =  au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM);
	[blockname='',name='AU_Q_NMK', type='longrun']
	AU_Q_NMK =  exp(AU_Q_NMK_L + AU_QADJ_NMK);
	[blockname='',name='AU_Q_DW', type='longrun']
	AU_Q_DW =  exp(au_kappa_qh*AU_KDW_L(-1) + (1-au_kappa_qh)*AU_ELS_L + AU_YHAT_DW_GAP + AU_QADJ_DW);
	[blockname='',name='AU_Q_AG', type='longrun']
	AU_Q_AG =  exp(AU_ELS_L + AU_YHAT_AG_GAP + AU_QADJ_AG);
	[blockname='',name='AU_Q_WEDGE', type='longrun']
	AU_Q_WEDGE =  AU_YER - AU_Q_M - AU_Q_NM - AU_Q_NMK - AU_Q_DW - AU_Q_AG;
	[blockname='',name='AU_PTREND_L', type='longrun']
	AU_PTREND_L =  AU_PTREND_L(-1) + au_piss_au + AU_PITAR_DEV;
	[blockname='',name='AU_VN_M', type='longrun']
	AU_VN_M =  AU_Q_M*exp((AU_P_QM_L + AU_PTREND_L + AU_PADJ_M)/100);
	[blockname='',name='AU_VN_NM_H', type='longrun']
	AU_VN_NM_H =  AU_Q_NM*exp((AU_P_QNM_L + AU_PADJ_NM)/100);
	[blockname='',name='AU_VN_NM', type='longrun']
	AU_VN_NM =  AU_YEN*(1 - AU_SDN_S) - AU_VN_M - AU_VN_NMK - AU_VN_DW - AU_VN_AG - AU_TLS_N;
	[blockname='',name='AU_MARGIN_NM', type='longrun']
	AU_MARGIN_NM =  100*(AU_VN_NM/AU_VN_NM_H - 1);
	[blockname='',name='AU_VN_NMK', type='longrun']
	AU_VN_NMK =  AU_Q_NMK*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_NMK)/100);
	[blockname='',name='AU_VN_DW', type='longrun']
	AU_VN_DW =  AU_Q_DW*exp((AU_P_QDW_LEVEL + AU_PTREND_L + AU_PADJ_DW)/100);
	[blockname='',name='AU_VN_AG', type='longrun']
	AU_VN_AG =  AU_Q_AG*exp(((1 - au_w_ag_x)*AU_P_QNM_L + au_w_ag_x*(AU_P_XAG_L + AU_P_STAR_L) + AU_PADJ_AG)/100);
	[blockname='',name='AU_GVAN', type='longrun']
	AU_GVAN =  AU_VN_M + AU_VN_NM + AU_VN_NMK + AU_VN_DW + AU_VN_AG;
	[blockname='',name='AU_PGVA', type='longrun']
	AU_PGVA =  AU_GVAN/(AU_YER - AU_Q_WEDGE);
	[blockname='',name='AU_SH_M', type='longrun']
	AU_SH_M =  AU_VN_M/AU_GVAN;
	[blockname='',name='AU_SH_NM', type='longrun']
	AU_SH_NM =  AU_VN_NM/AU_GVAN;
	[blockname='',name='AU_SH_NMK', type='longrun']
	AU_SH_NMK =  AU_VN_NMK/AU_GVAN;
	[blockname='',name='AU_SH_DW', type='longrun']
	AU_SH_DW =  AU_VN_DW/AU_GVAN;
	[blockname='',name='AU_SH_AG', type='longrun']
	AU_SH_AG =  AU_VN_AG/AU_GVAN;
	[blockname='',name='AU_EN_C', type='longrun']
	AU_EN_C =  AU_HH_COR*exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100);
	[blockname='',name='AU_EN_IB', type='longrun']
	AU_EN_IB =  AU_IB*exp((AU_P_IB_L + AU_P_STAR_L + AU_PADJ_IB)/100);
	[blockname='',name='AU_EN_IH', type='longrun']
	AU_EN_IH =  AU_IH*exp((AU_P_IH_L + AU_P_STAR_L + AU_PADJ_IH)/100);
	[blockname='',name='AU_EN_G', type='longrun']
	AU_EN_G =  AU_G*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_G)/100);
	[blockname='',name='AU_EN_IG', type='longrun']
	AU_EN_IG =  AU_IG*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_IG)/100);
	[blockname='',name='AU_EN_X_RES', type='longrun']
	AU_EN_X_RES =  AU_X_RES*exp((AU_P_XRES_L + AU_P_STAR_L + AU_PADJ_XRES)/100);
	[blockname='',name='AU_EN_X_AG', type='longrun']
	AU_EN_X_AG =  AU_X_AG*exp((AU_P_XAG_L + AU_P_STAR_L + AU_PADJ_XAG)/100);
	[blockname='',name='AU_EN_X_NR', type='longrun']
	AU_EN_X_NR =  AU_X_NR*exp((AU_P_XNR_L + AU_P_STAR_L + AU_PADJ_XNR)/100);
	[blockname='',name='AU_EN_X', type='longrun']
	AU_EN_X =  AU_EN_X_RES + AU_EN_X_AG + AU_EN_X_NR;
	[blockname='',name='AU_P_X_L']
	AU_P_X_L =  100*log(AU_EN_X/AU_X) - AU_P_STAR_L - AU_PADJ_X;
	[blockname='',name='AU_EN_M', type='longrun']
	AU_EN_M =  AU_M*exp((AU_P_M_L + AU_P_STAR_L + AU_PADJ_IMP)/100);
	[blockname='',name='AU_YEN', type='longrun']
	AU_YEN =  (AU_EN_C + AU_EN_IB + AU_EN_IH + AU_EN_G + AU_EN_IG + AU_EN_X - AU_EN_M)*AU_YER/(AU_HH_COR + AU_IB + AU_IH + AU_G + AU_IG + AU_X - AU_M);
	[blockname='',name='AU_PGDP', type='longrun']
	AU_PGDP =  AU_YEN/AU_YER;
	[blockname='',name='AU_SHE_C', type='longrun']
	AU_SHE_C =  AU_EN_C/AU_YEN;
	[blockname='',name='AU_SHE_IB', type='longrun']
	AU_SHE_IB =  AU_EN_IB/AU_YEN;
	[blockname='',name='AU_SHE_IH', type='longrun']
	AU_SHE_IH =  AU_EN_IH/AU_YEN;
	[blockname='',name='AU_SHE_G', type='longrun']
	AU_SHE_G =  AU_EN_G/AU_YEN;
	[blockname='',name='AU_SHE_IG', type='longrun']
	AU_SHE_IG =  AU_EN_IG/AU_YEN;
	[blockname='',name='AU_SHE_X', type='longrun']
	AU_SHE_X =  AU_EN_X/AU_YEN;
	[blockname='',name='AU_SHE_M', type='longrun']
	AU_SHE_M =  AU_EN_M/AU_YEN;
	[blockname='',name='AU_SHE_REST', type='longrun']
	AU_SHE_REST =  1 - AU_SHE_C - AU_SHE_IB - AU_SHE_IH - AU_SHE_G - AU_SHE_IG - AU_SHE_X + AU_SHE_M;
	[blockname='',name='AU_N_M', type='longrun']
	AU_N_M =  au_share_n_m*exp((AU_NSTAR_L + AU_NSTAR_L(-1) + AU_NSTAR_L(-2) + AU_NSTAR_L(-3))/4 + AU_NLEAF_M);
	[blockname='',name='AU_N_NMK', type='longrun']
	AU_N_NMK =  au_share_n_nmk*exp((AU_NSTAR_L + AU_NSTAR_L(-1) + AU_NSTAR_L(-2) + AU_NSTAR_L(-3))/4 + AU_NLEAF_NMK);
	[blockname='',name='AU_N_AG', type='longrun']
	AU_N_AG =  au_share_n_ag*exp((AU_NSTAR_L + AU_NSTAR_L(-1) + AU_NSTAR_L(-2) + AU_NSTAR_L(-3))/4 + AU_NLEAF_AG);
	[blockname='',name='AU_N_MKT']
	AU_N_MKT =  AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP + AU_HMKT_REL_L);
	[blockname='',name='AU_HRS_TR_L']
	AU_HRS_TR_L =  AU_LSUP_L - AU_NSUP_L;
	[blockname='',name='AU_LSTAR_MKT_L', type='longrun']
	AU_LSTAR_MKT_L =  AU_NSTAR_MKT_L + AU_HRS_TR_L + AU_HMKT_REL_L;
	[blockname='',name='AU_L_TOT']
	AU_L_TOT =  AU_N*exp(AU_HRS_TR_L + AU_H_GAP);
	[blockname='',name='AU_YPH_L']
	AU_YPH_L =  log(AU_YER) - log(AU_L_TOT);
	[blockname='',name='AU_N', type='longrun']
	AU_N =  AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG;
	[blockname='',name='AU_NSTAR_MKT_L', type='longrun']
	AU_NSTAR_MKT_L =  log(exp(AU_NSTAR_L) - AU_N_M - AU_N_NMK - AU_N_AG);
	[blockname='',name='AU_TBN_GDP', type='longrun']
	AU_TBN_GDP =  100*(AU_SHE_X - AU_SHE_M);
	[blockname='',name='AU_C_RDEV', type='longrun']
	AU_C_RDEV =  AU_Q_DW*(1 - exp(-AU_DWS))/au_od_rent;
	[blockname='',name='AU_TLS', type='longrun']
	AU_TLS =  AU_XR_TLS*(au_tlsp_cnr*(AU_HH_COR - AU_C_RENT_K) + au_tlsp_crent*AU_C_RENT_K + au_tlsp_ibx*AU_IB + au_tlsp_ih*AU_IH + au_tlsp_gc*AU_G + au_tlsp_gi*AU_IG + au_tlsp_x*AU_X + au_tlsp_inv*AU_IV_L);
	[blockname='',name='AU_SD_GDP', type='longrun']
	AU_SD_GDP =  100*AU_SD/AU_YER;
	[blockname='',name='AU_TLS_N', type='longrun']
	AU_TLS_N =  AU_XR_TLS*((au_tlsp_cnr + (au_tlsp_crent - au_tlsp_cnr)*AU_C_RENT_K/AU_HH_COR)*AU_EN_C + au_tlsp_ibx*AU_EN_IB + au_tlsp_ih*AU_EN_IH + au_tlsp_gc*AU_EN_G + au_tlsp_gi*AU_EN_IG + au_tlsp_x*AU_EN_X + au_tlsp_inv*AU_IV_L*AU_PGDP) + AU_TAU_GST_GAP*AU_EN_C;
	[blockname='',name='AU_SD_N', type='longrun']
	AU_SD_N =  AU_YEN - AU_GVAN - AU_TLS_N;
	[blockname='',name='AU_COE_M', type='longrun']
	AU_COE_M =  AU_W*AU_N_M*AU_ESH_M;
	[blockname='',name='AU_COE_NMK', type='longrun']
	AU_COE_NMK =  AU_W*AU_N_NMK*AU_ESH_NMK;
	[blockname='',name='AU_COE_AG', type='longrun']
	AU_COE_AG =  AU_W*AU_N_AG*AU_ESH_AG;
	[blockname='',name='AU_COE_MKT', type='longrun']
	AU_COE_MKT =  AU_W*AU_N_MKT*AU_ESH_MKT;
	[blockname='',name='AU_GOS_M', type='longrun']
	AU_GOS_M =  AU_VN_M - AU_COE_M;
	[blockname='',name='AU_GOS_NM', type='longrun']
	AU_GOS_NM =  AU_VN_NM - AU_COE_MKT;
	[blockname='',name='AU_GOS_NMK', type='longrun']
	AU_GOS_NMK =  AU_VN_NMK - AU_COE_NMK;
	[blockname='',name='AU_GOS_AG', type='longrun']
	AU_GOS_AG =  AU_VN_AG - AU_COE_AG;
	[blockname='',name='AU_GOS_DIST', type='longrun']
	AU_GOS_DIST =  AU_GOS_NM + AU_GOS_AG + (1 - au_phi_fo)*AU_GOS_M;
	[blockname='',name='AU_VA_DIST', type='longrun']
	AU_VA_DIST =  AU_VN_NM + AU_VN_AG + (1 - au_phi_fo)*AU_VN_M;
	[blockname='',name='AU_SH_DIST', type='longrun']
	AU_SH_DIST =  AU_GOS_DIST / AU_VA_DIST;
	[blockname='',name='AU_PROPN', type='longrun']
	AU_PROPN =  exp(AU_PROPADJ + (AU_SH_DIST - au_ry_on*(1-au_phi_fo)*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-X_AU_RYREF)*AU_YEN/AU_VA_DIST - au_sh_dist0)/au_sh_dist0)*AU_VA_DIST - AU_YEN*au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP-X_AU_CITREF)*AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M);
	[blockname='',name='AU_PROP_HR', type='longrun']
	AU_PROP_HR =  AU_PROPN / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100);
	[blockname='',name='AU_GDPI_N', type='longrun']
	AU_GDPI_N =  AU_COE_M + AU_COE_NMK + AU_COE_AG + AU_COE_MKT + AU_GOS_M + AU_GOS_NM + AU_GOS_NMK + AU_VN_DW + AU_GOS_AG + AU_TLS_N;
	[blockname='',name='AU_GSC']
	AU_GSC =  au_gsc_on*(AU_EFF_L+AU_LSUP_L-X_AU_GSCREF);
	[blockname='',name='PE_MCE_AU_HH_COR']
	PE_MCE_AU_HH_COR =  0.8722*PE_MCE_AU_HH_COR(+1)-0.009604*PE_MCE_AU_HH_COR(+2)+au_ecm_pac_consumption*(DT_MCE_AU_HH_COR-0.009604*DT_MCE_AU_HH_COR(+1));

	[blockname='',name='PE_MCE_AU_IB_M']
	PE_MCE_AU_IB_M =  1.143565869681987*PE_MCE_AU_IB_M(+1)-0.1891065522883477*PE_MCE_AU_IB_M(+2)+au_ecm_pac_mining*(DT_MCE_AU_IB_M-0.1891065522883477*DT_MCE_AU_IB_M(+1));

	[blockname='',name='PE_MCE_AU_IB_NM']
	PE_MCE_AU_IB_NM =  1.225*PE_MCE_AU_IB_NM(+1)-0.211288*PE_MCE_AU_IB_NM(+2)-0.10353112*PE_MCE_AU_IB_NM(+3)+au_ecm_pac_binv*(DT_MCE_AU_IB_NM-0.31481912*DT_MCE_AU_IB_NM(+1)-0.10353112*DT_MCE_AU_IB_NM(+2));

	[blockname='',name='PE_MCE_AU_IH']
	PE_MCE_AU_IH =  1.029*PE_MCE_AU_IH(+1)-0.19208*PE_MCE_AU_IH(+2)+au_ecm_pac_ih*(DT_MCE_AU_IH-0.19208*DT_MCE_AU_IH(+1));

	[blockname='',name='PE_MCE_AU_L_MKT']
	PE_MCE_AU_L_MKT =  1.078*PE_MCE_AU_L_MKT(+1)-0.38876992*PE_MCE_AU_L_MKT(+2)+0.0234356808*PE_MCE_AU_L_MKT(+3)-0.018539600016*PE_MCE_AU_L_MKT(+4)+au_ecm_pac_l*(DT_MCE_AU_L_MKT-0.3838738392159999*DT_MCE_AU_L_MKT(+1)+0.004896080784000001*DT_MCE_AU_L_MKT(+2)-0.018539600016*DT_MCE_AU_L_MKT(+3));

	[blockname='',name='PE_MCE_AU_PQ_NM']
	PE_MCE_AU_PQ_NM =  1.507304477718685*PE_MCE_AU_PQ_NM(+1)-0.5647783881643113*PE_MCE_AU_PQ_NM(+2)+au_ecm_pac_pq*(DT_MCE_AU_PQ_NM-0.5647783881643113*DT_MCE_AU_PQ_NM(+1));

	[blockname='',name='DT_MCE_AU_HH_COR']
	DT_MCE_AU_HH_COR =  AU_HH_TARGET-AU_HH_TARGET(-1);

	[blockname='',name='DT_MCE_AU_IB_M']
	DT_MCE_AU_IB_M =  AU_IB_M_O-AU_IB_M_O(-1);

	[blockname='',name='DT_MCE_AU_IB_NM']
	DT_MCE_AU_IB_NM =  AU_IB_NM_TARGET-AU_IB_NM_TARGET(-1);

	[blockname='',name='DT_MCE_AU_IH']
	DT_MCE_AU_IH =  AU_IH_TARGET-AU_IH_TARGET(-1);

	[blockname='',name='DT_MCE_AU_L_MKT']
	DT_MCE_AU_L_MKT =  AU_L_TARGET-AU_L_TARGET(-1);

	[blockname='',name='DT_MCE_AU_PQ_NM']
	DT_MCE_AU_PQ_NM =  AU_PQ_TARGET-AU_PQ_TARGET(-1);

	[blockname='',name='AU_PIE_DW']
	AU_PIE_DW =  AU_PI_GAP(+1);

	[blockname='',name='AU_PV_ANCHOR_UIP']
	AU_PV_ANCHOR_UIP =  0.995*AU_PV_ANCHOR_UIP(-1)+(1-0.995)*(AU_I_GAP-(AU_I_US-AU_IBAR_US));

	[blockname='',name='AU_PV_ANCHOR_U']
	AU_PV_ANCHOR_U =  0.995*AU_PV_ANCHOR_U(-1)+(1-0.995)*au_pvu_live*(AU_U_GAP-X_AU_UREF)/100;

end;

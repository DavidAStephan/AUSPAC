// --+ options: stochastic,json=compute +--
var
	PE_MCE_AU_HH_COR
	PE_MCE_AU_IB_M
	PE_MCE_AU_IB_NM
	PE_MCE_AU_IH
	PE_MCE_AU_N
	PE_MCE_AU_PQ
	PE_MCE_AU_W
	PE_MCE_AU_X
	PE_MCE_AU_M
	PE_MCE_AU_G
	AU_ABS
	AU_COE
	AU_ELS_L
	AU_G
	AU_G_O
	AU_HD_GAP
	AU_HH_COR
	AU_HH_DIR
	AU_HH_OCOR_L
	AU_HH_TARGET
	AU_I10Y_GAP
	AU_IAD_L
	AU_IB_M
	AU_IB_M_O
	AU_IB_NM
	AU_IB_NM_O
	AU_IB_NM_TARGET
	AU_IH
	AU_IH_O
	AU_IH_TARGET
	AU_I_GAP
	AU_I_GAP_LAG
	AU_K
	AU_KB
	AU_KH
	AU_M
	AU_M_O
	AU_M_TARGET
	AU_N
	AU_NSTAR_L
	AU_N_O
	AU_N_TARGET
	AU_PCOM_L
	AU_PIBAR
	AU_PIW_GAP
	AU_PI_GAP
	AU_PQ
	AU_PQ_O
	AU_PQ_TARGET
	AU_PROD_TR
	AU_RKB_GAP
	AU_S_GAP
	AU_TAU_PAYG_GAP
	AU_U
	AU_U_GAP
	AU_W
	AU_W_O
	AU_X
	AU_X_O
	AU_X_TARGET
	AU_YER
	AU_YH_RATIO
	AU_YSTAR_L
	AU_Y_GAP
	pac_expectation_pac_g
	pac_expectation_pac_mining
	pac_expectation_pac_w
	pe_c_tau
	pe_c_ugap
	pe_c_ygap
	pe_i_gap
	pe_ibnm_o
	pe_ih_hd
	pe_ih_igap
	pe_ih_o
	pe_m_o
	pe_m_s
	pe_m_ygap
	pe_n_o
	pe_n_ygap
	pe_ocor
	pe_pi_gap
	pe_pq_igap
	pe_pq_o
	pe_pq_pigap
	pe_pq_piw
	pe_pq_ugap
	pe_pq_ygap
	pe_rkb
	pe_x_o
	pe_x_s
	pe_yh
;
parameters
	a_ih_hd_w
	a_ih_uc_w
	a_n_y_w
	a_pQ_i_w
	a_pQ_pi_w
	a_pQ_u_w
	a_pQ_w_w
	a_pQ_y_w
	a_yh_u
	a_yh_y
	alpha_tau
	au_binv_scale
	au_binv_tar_const
	au_binv_ygap
	au_c_tw_i
	au_c_tw_pi
	au_c_tw_tau
	au_c_tw_u
	au_c_tw_y
	au_c_tw_y_live
	au_c_tw_yh
	au_ces_alpha
	au_ces_gamma_l
	au_ces_sigma
	au_consumption_tar_const
	au_delta_h
	au_delta_k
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
	au_exp_tar_const
	au_fisc_tar_const
	au_g_pac_L1
	au_g_share
	au_hh_cor_pac_L1
	au_hh_dir
	au_i10y_i0
	au_i10y_i1
	au_ib_m_pac_L1
	au_ib_m_pcom_sr
	au_ib_nm_pac_L1
	au_ibm_leff
	au_ih_dy
	au_ih_pac_L1
	au_imp_tar_const
	au_lambda_pibar
	au_m_abs
	au_m_pac_L1
	au_mining_tar_const
	au_n_dy
	au_n_pac_L1
	au_okun
	au_omega_pibar
	au_pi_ss
	au_pq_pac_L1
	au_pq_ulc
	au_pq_ulc_sr
	au_price_tar_const
	au_rho_hd
	au_rkb_ar_L1
	au_rkb_i10y
	au_s_rho
	au_s_uip
	au_taylor_pi_r
	au_taylor_rho
	au_taylor_u_r
	au_u_rho
	au_w_hom
	au_w_pac_L1
	au_w_prod_sr
	au_w_prod_tr
	au_w_slack
	au_wage_tar_const
	au_x_pac_L1
	au_x_us
	au_x_wdr
	b3_c
	chi_m_cyc_w
	gamma_m_w
	gamma_x_w
	h_pac_binv_component1_constant
	h_pac_binv_component1_var_AUX_DIFF_10_lag_1
	h_pac_binv_component1_var_AU_RKB_GAP_lag_1
	h_pac_binv_component2_constant
	h_pac_binv_component2_var_AUX_DIFF_10_lag_1
	h_pac_binv_component2_var_AU_RKB_GAP_lag_1
	h_pac_consumption_component1_constant
	h_pac_consumption_component1_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component1_var_AU_I_GAP_lag_1
	h_pac_consumption_component1_var_AU_PI_GAP_lag_1
	h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component1_var_AU_U_GAP_lag_1
	h_pac_consumption_component1_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component1_var_AU_Y_GAP_lag_1
	h_pac_consumption_component2_constant
	h_pac_consumption_component2_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component2_var_AU_I_GAP_lag_1
	h_pac_consumption_component2_var_AU_PI_GAP_lag_1
	h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component2_var_AU_U_GAP_lag_1
	h_pac_consumption_component2_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component2_var_AU_Y_GAP_lag_1
	h_pac_consumption_component3_constant
	h_pac_consumption_component3_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component3_var_AU_I_GAP_lag_1
	h_pac_consumption_component3_var_AU_PI_GAP_lag_1
	h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component3_var_AU_U_GAP_lag_1
	h_pac_consumption_component3_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component3_var_AU_Y_GAP_lag_1
	h_pac_consumption_component4_constant
	h_pac_consumption_component4_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component4_var_AU_I_GAP_lag_1
	h_pac_consumption_component4_var_AU_PI_GAP_lag_1
	h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component4_var_AU_U_GAP_lag_1
	h_pac_consumption_component4_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component4_var_AU_Y_GAP_lag_1
	h_pac_consumption_component5_constant
	h_pac_consumption_component5_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component5_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component5_var_AU_I_GAP_lag_1
	h_pac_consumption_component5_var_AU_PI_GAP_lag_1
	h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component5_var_AU_U_GAP_lag_1
	h_pac_consumption_component5_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component5_var_AU_Y_GAP_lag_1
	h_pac_consumption_component6_constant
	h_pac_consumption_component6_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component6_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component6_var_AU_I_GAP_lag_1
	h_pac_consumption_component6_var_AU_PI_GAP_lag_1
	h_pac_consumption_component6_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component6_var_AU_U_GAP_lag_1
	h_pac_consumption_component6_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component6_var_AU_Y_GAP_lag_1
	h_pac_consumption_component7_constant
	h_pac_consumption_component7_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component7_var_AU_I_GAP_LAG_lag_1
	h_pac_consumption_component7_var_AU_I_GAP_lag_1
	h_pac_consumption_component7_var_AU_PI_GAP_lag_1
	h_pac_consumption_component7_var_AU_TAU_PAYG_GAP_lag_1
	h_pac_consumption_component7_var_AU_U_GAP_lag_1
	h_pac_consumption_component7_var_AU_YH_RATIO_lag_1
	h_pac_consumption_component7_var_AU_Y_GAP_lag_1
	h_pac_g_constant
	h_pac_g_var_AUX_DIFF_11_lag_1
	h_pac_ih_component1_constant
	h_pac_ih_component1_var_AUX_DIFF_10_lag_1
	h_pac_ih_component1_var_AU_HD_GAP_lag_1
	h_pac_ih_component1_var_AU_I_GAP_lag_1
	h_pac_ih_component2_constant
	h_pac_ih_component2_var_AUX_DIFF_10_lag_1
	h_pac_ih_component2_var_AU_HD_GAP_lag_1
	h_pac_ih_component2_var_AU_I_GAP_lag_1
	h_pac_ih_component3_constant
	h_pac_ih_component3_var_AUX_DIFF_10_lag_1
	h_pac_ih_component3_var_AU_HD_GAP_lag_1
	h_pac_ih_component3_var_AU_I_GAP_lag_1
	h_pac_m_component1_constant
	h_pac_m_component1_var_AUX_DIFF_10_lag_1
	h_pac_m_component1_var_AU_S_GAP_lag_1
	h_pac_m_component1_var_AU_Y_GAP_lag_1
	h_pac_m_component2_constant
	h_pac_m_component2_var_AUX_DIFF_10_lag_1
	h_pac_m_component2_var_AU_S_GAP_lag_1
	h_pac_m_component2_var_AU_Y_GAP_lag_1
	h_pac_m_component3_constant
	h_pac_m_component3_var_AUX_DIFF_10_lag_1
	h_pac_m_component3_var_AU_S_GAP_lag_1
	h_pac_m_component3_var_AU_Y_GAP_lag_1
	h_pac_mining_constant
	h_pac_mining_var_AU_IB_M_O_lag_1
	h_pac_n_component1_constant
	h_pac_n_component1_var_AUX_DIFF_10_lag_1
	h_pac_n_component1_var_AU_Y_GAP_lag_1
	h_pac_n_component2_constant
	h_pac_n_component2_var_AUX_DIFF_10_lag_1
	h_pac_n_component2_var_AU_Y_GAP_lag_1
	h_pac_pq_component1_constant
	h_pac_pq_component1_var_AUX_DIFF_10_lag_1
	h_pac_pq_component1_var_AU_I_GAP_lag_1
	h_pac_pq_component1_var_AU_PIW_GAP_lag_1
	h_pac_pq_component1_var_AU_PI_GAP_lag_1
	h_pac_pq_component1_var_AU_U_GAP_lag_1
	h_pac_pq_component1_var_AU_Y_GAP_lag_1
	h_pac_pq_component2_constant
	h_pac_pq_component2_var_AUX_DIFF_10_lag_1
	h_pac_pq_component2_var_AU_I_GAP_lag_1
	h_pac_pq_component2_var_AU_PIW_GAP_lag_1
	h_pac_pq_component2_var_AU_PI_GAP_lag_1
	h_pac_pq_component2_var_AU_U_GAP_lag_1
	h_pac_pq_component2_var_AU_Y_GAP_lag_1
	h_pac_pq_component3_constant
	h_pac_pq_component3_var_AUX_DIFF_10_lag_1
	h_pac_pq_component3_var_AU_I_GAP_lag_1
	h_pac_pq_component3_var_AU_PIW_GAP_lag_1
	h_pac_pq_component3_var_AU_PI_GAP_lag_1
	h_pac_pq_component3_var_AU_U_GAP_lag_1
	h_pac_pq_component3_var_AU_Y_GAP_lag_1
	h_pac_pq_component4_constant
	h_pac_pq_component4_var_AUX_DIFF_10_lag_1
	h_pac_pq_component4_var_AU_I_GAP_lag_1
	h_pac_pq_component4_var_AU_PIW_GAP_lag_1
	h_pac_pq_component4_var_AU_PI_GAP_lag_1
	h_pac_pq_component4_var_AU_U_GAP_lag_1
	h_pac_pq_component4_var_AU_Y_GAP_lag_1
	h_pac_pq_component5_constant
	h_pac_pq_component5_var_AUX_DIFF_10_lag_1
	h_pac_pq_component5_var_AU_I_GAP_lag_1
	h_pac_pq_component5_var_AU_PIW_GAP_lag_1
	h_pac_pq_component5_var_AU_PI_GAP_lag_1
	h_pac_pq_component5_var_AU_U_GAP_lag_1
	h_pac_pq_component5_var_AU_Y_GAP_lag_1
	h_pac_pq_component6_constant
	h_pac_pq_component6_var_AUX_DIFF_10_lag_1
	h_pac_pq_component6_var_AU_I_GAP_lag_1
	h_pac_pq_component6_var_AU_PIW_GAP_lag_1
	h_pac_pq_component6_var_AU_PI_GAP_lag_1
	h_pac_pq_component6_var_AU_U_GAP_lag_1
	h_pac_pq_component6_var_AU_Y_GAP_lag_1
	h_pac_w_constant
	h_pac_w_var_AUX_DIFF_11_lag_1
	h_pac_x_component1_constant
	h_pac_x_component1_var_AUX_DIFF_10_lag_1
	h_pac_x_component1_var_AU_S_GAP_lag_1
	h_pac_x_component2_constant
	h_pac_x_component2_var_AUX_DIFF_10_lag_1
	h_pac_x_component2_var_AU_S_GAP_lag_1
	pac_binv_component1_pac_growth_neutrality_correction
	pac_consumption_component1_pac_growth_neutrality_correction
	pac_g_pac_growth_neutrality_correction
	pac_ih_component1_pac_growth_neutrality_correction
	pac_m_component1_pac_growth_neutrality_correction
	pac_mining_pac_growth_neutrality_correction
	pac_n_component1_pac_growth_neutrality_correction
	pac_pq_component1_pac_growth_neutrality_correction
	pac_w_pac_growth_neutrality_correction
	pac_x_component1_pac_growth_neutrality_correction
	rho_tau_PAYG
	rho_yh_aux
	sigma_nm_w
	theta_ibm
	w_iad_c
	w_iad_g
	w_iad_ibm
	w_iad_ibnm
	w_iad_ih
	w_iad_x
	w_qn_c_sum
;
a_yh_u = -0.07000000000000001;
a_yh_y = 0.12;
alpha_tau = 0.05;
au_c_tw_i = -0.01284108406958816;
au_c_tw_pi = 0.01156666531081938;
au_c_tw_tau = -0.2386634844868736;
au_c_tw_u = -2.790964974721313e-05;
au_c_tw_y = 0.9263592547579407;
au_c_tw_y_live = 0.03025925475794073;
au_c_tw_yh = 0.08621655875227403;
au_consumption_tar_const = 5.021952129399079;
au_ecm_pac_consumption = 0.2006;
au_hh_cor_pac_L1 = 0.01;
au_hh_dir = 1;
b3_c = 0.0265;
h_pac_consumption_component1_constant = 0.006788881932364607;
h_pac_consumption_component1_var_AUX_DIFF_10_lag_1 = 0.02220031995632793;
h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_PI_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_consumption_component1_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component1_var_AU_Y_GAP_lag_1 = 0;
h_pac_consumption_component2_constant = 0;
h_pac_consumption_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component2_var_AU_I_GAP_lag_1 = 0.1405320782683462;
h_pac_consumption_component2_var_AU_PI_GAP_lag_1 = 0.00862253360018278;
h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component2_var_AU_U_GAP_lag_1 = -0.01721849853467967;
h_pac_consumption_component2_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component2_var_AU_Y_GAP_lag_1 = 0.4156828494853785;
h_pac_consumption_component3_constant = 0;
h_pac_consumption_component3_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component3_var_AU_I_GAP_lag_1 = -0.00713030315422039;
h_pac_consumption_component3_var_AU_PI_GAP_lag_1 = 0.01629481921404832;
h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component3_var_AU_U_GAP_lag_1 = 0.000622165275219428;
h_pac_consumption_component3_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component3_var_AU_Y_GAP_lag_1 = 0.6025710047735517;
h_pac_consumption_component4_constant = 0;
h_pac_consumption_component4_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component4_var_AU_I_GAP_lag_1 = -0.0004014534672154888;
h_pac_consumption_component4_var_AU_PI_GAP_lag_1 = 0.0001260561810169367;
h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component4_var_AU_U_GAP_lag_1 = -0.0001886795822850272;
h_pac_consumption_component4_var_AU_YH_RATIO_lag_1 = 0.08853166091318004;
h_pac_consumption_component4_var_AU_Y_GAP_lag_1 = 0.03148242380942912;
h_pac_consumption_component5_constant = 0;
h_pac_consumption_component5_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component5_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component5_var_AU_I_GAP_lag_1 = -0.001421884659083098;
h_pac_consumption_component5_var_AU_PI_GAP_lag_1 = 0.0004444666814735688;
h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component5_var_AU_U_GAP_lag_1 = 0.0001243235924389189;
h_pac_consumption_component5_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component5_var_AU_Y_GAP_lag_1 = 0.06417802497542444;
h_pac_consumption_component6_constant = 0;
h_pac_consumption_component6_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component6_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component6_var_AU_I_GAP_lag_1 = 0.04585669710283717;
h_pac_consumption_component6_var_AU_PI_GAP_lag_1 = -0.01437606449684301;
h_pac_consumption_component6_var_AU_TAU_PAYG_GAP_lag_1 = 0;
h_pac_consumption_component6_var_AU_U_GAP_lag_1 = 0.09807783267672181;
h_pac_consumption_component6_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component6_var_AU_Y_GAP_lag_1 = -2.076806366689055;
h_pac_consumption_component7_constant = 0;
h_pac_consumption_component7_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component7_var_AU_I_GAP_LAG_lag_1 = 0;
h_pac_consumption_component7_var_AU_I_GAP_lag_1 = 0;
h_pac_consumption_component7_var_AU_PI_GAP_lag_1 = 0;
h_pac_consumption_component7_var_AU_TAU_PAYG_GAP_lag_1 = 0.1434602626031178;
h_pac_consumption_component7_var_AU_U_GAP_lag_1 = 0;
h_pac_consumption_component7_var_AU_YH_RATIO_lag_1 = 0;
h_pac_consumption_component7_var_AU_Y_GAP_lag_1 = 0;
pac_consumption_component1_pac_growth_neutrality_correction = 0.07188178121187427;
rho_tau_PAYG = 0.92;
rho_yh_aux = 0.7837;
w_qn_c_sum = 0.9786999999999999;
au_lambda_pibar = 0.93;
au_omega_pibar = 0.3;
au_pi_ss = 0.625;
au_taylor_pi_r = 0.04111171180216968;
au_taylor_rho = 0.9615795805098047;
au_taylor_u_r = -0.0228738145383458;
au_ecm_pac_mining = 0.03471547466169555;
au_ib_m_pac_L1 = 0.2310560710524384;
au_ib_m_pcom_sr = 0.1012077873183639;
au_ibm_leff = 1;
au_mining_tar_const = -9.923583575598999;
h_pac_mining_constant = 0.009559791453670651;
h_pac_mining_var_AU_IB_M_O_lag_1 = 0;
pac_mining_pac_growth_neutrality_correction = 0.2231660373305262;
theta_ibm = 0.9949;
au_binv_scale = 1;
au_binv_tar_const = -4.785545123444749;
au_binv_ygap = 0.9953929633870338;
au_ecm_pac_binv = 0.05855897140420199;
au_ib_nm_pac_L1 = -0.1936730656124538;
h_pac_binv_component1_constant = 0.006530947740178865;
h_pac_binv_component1_var_AUX_DIFF_10_lag_1 = 0.005374415215617122;
h_pac_binv_component1_var_AU_RKB_GAP_lag_1 = 0;
h_pac_binv_component2_constant = 0;
h_pac_binv_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_binv_component2_var_AU_RKB_GAP_lag_1 = 0.004156033377185114;
pac_binv_component1_pac_growth_neutrality_correction = 0.338192474072302;
sigma_nm_w = -0.005366;
au_i10y_i0 = 0.514930849137575;
au_i10y_i1 = 0;
au_rkb_ar_L1 = 0.2497796509754648;
au_rkb_i10y = 0.681115500336668;
au_s_rho = 0.9420081441727373;
au_s_uip = 0.3400358480286984;
a_ih_hd_w = 0.301;
a_ih_uc_w = -0.004966;
au_dwl_scale = 1;
au_dwl_tar_const = -5.23766401344764;
au_ecm_pac_ih = 0.07899986961375891;
au_ih_dy = 0.7402154236060351;
au_ih_pac_L1 = 0.3014438780961179;
h_pac_ih_component1_constant = 0.004532565340461003;
h_pac_ih_component1_var_AUX_DIFF_10_lag_1 = 0.009362343236541157;
h_pac_ih_component1_var_AU_HD_GAP_lag_1 = 0;
h_pac_ih_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_ih_component2_constant = 0;
h_pac_ih_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_ih_component2_var_AU_HD_GAP_lag_1 = 0;
h_pac_ih_component2_var_AU_I_GAP_lag_1 = 0.06603839539967662;
h_pac_ih_component3_constant = 0;
h_pac_ih_component3_var_AUX_DIFF_10_lag_1 = 0;
h_pac_ih_component3_var_AU_HD_GAP_lag_1 = 0.07162771556922114;
h_pac_ih_component3_var_AU_I_GAP_lag_1 = 0;
pac_ih_component1_pac_growth_neutrality_correction = 0.08520333313529238;
a_n_y_w = 0.257;
au_ecm_pac_n = 0.07167329103040142;
au_emp_scale = 0.996898039967119;
au_emp_tar_const = 0.01245445693774788;
au_n_dy = 0.3531782958924058;
au_n_pac_L1 = 0.1417131667268375;
h_pac_n_component1_constant = 0.003368879593331845;
h_pac_n_component1_var_AUX_DIFF_10_lag_1 = 0.005906113361649842;
h_pac_n_component1_var_AU_Y_GAP_lag_1 = 0;
h_pac_n_component2_constant = 0;
h_pac_n_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_n_component2_var_AU_Y_GAP_lag_1 = 0.02574231247335159;
pac_n_component1_pac_growth_neutrality_correction = 0.1503418266658245;
a_pQ_i_w = -0.00021;
a_pQ_pi_w = 7.000000000000001e-05;
a_pQ_u_w = -2.1e-06;
a_pQ_w_w = 0.004366999999999999;
a_pQ_y_w = 0.0007375643224699828;
au_ecm_pac_pq = 0.04908830854854945;
au_pq_pac_L1 = 0.3098716374229606;
au_pq_ulc = 1;
au_pq_ulc_sr = -0.02279324834204242;
au_price_tar_const = 5.699706867392416;
h_pac_pq_component1_constant = 0.003861559621476843;
h_pac_pq_component1_var_AUX_DIFF_10_lag_1 = 0.003097194667794793;
h_pac_pq_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_PIW_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_PI_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_U_GAP_lag_1 = 0;
h_pac_pq_component1_var_AU_Y_GAP_lag_1 = 0;
h_pac_pq_component2_constant = 0;
h_pac_pq_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_pq_component2_var_AU_I_GAP_lag_1 = 0;
h_pac_pq_component2_var_AU_PIW_GAP_lag_1 = 3.618062672026289e-05;
h_pac_pq_component2_var_AU_PI_GAP_lag_1 = 0;
h_pac_pq_component2_var_AU_U_GAP_lag_1 = 0;
h_pac_pq_component2_var_AU_Y_GAP_lag_1 = 0;
h_pac_pq_component3_constant = 0;
h_pac_pq_component3_var_AUX_DIFF_10_lag_1 = 0;
h_pac_pq_component3_var_AU_I_GAP_lag_1 = 0.03887719631372621;
h_pac_pq_component3_var_AU_PIW_GAP_lag_1 = 0;
h_pac_pq_component3_var_AU_PI_GAP_lag_1 = 0;
h_pac_pq_component3_var_AU_U_GAP_lag_1 = 0;
h_pac_pq_component3_var_AU_Y_GAP_lag_1 = 0;
h_pac_pq_component4_constant = 0;
h_pac_pq_component4_var_AUX_DIFF_10_lag_1 = 0;
h_pac_pq_component4_var_AU_I_GAP_lag_1 = 0;
h_pac_pq_component4_var_AU_PIW_GAP_lag_1 = 0;
h_pac_pq_component4_var_AU_PI_GAP_lag_1 = 0;
h_pac_pq_component4_var_AU_U_GAP_lag_1 = 0;
h_pac_pq_component4_var_AU_Y_GAP_lag_1 = 0.008725598080027278;
h_pac_pq_component5_constant = 0;
h_pac_pq_component5_var_AUX_DIFF_10_lag_1 = 0;
h_pac_pq_component5_var_AU_I_GAP_lag_1 = 0;
h_pac_pq_component5_var_AU_PIW_GAP_lag_1 = 0;
h_pac_pq_component5_var_AU_PI_GAP_lag_1 = 0.0008445071009262472;
h_pac_pq_component5_var_AU_U_GAP_lag_1 = 0;
h_pac_pq_component5_var_AU_Y_GAP_lag_1 = 0;
h_pac_pq_component6_constant = 0;
h_pac_pq_component6_var_AUX_DIFF_10_lag_1 = 0;
h_pac_pq_component6_var_AU_I_GAP_lag_1 = 0;
h_pac_pq_component6_var_AU_PIW_GAP_lag_1 = 0;
h_pac_pq_component6_var_AU_PI_GAP_lag_1 = 0;
h_pac_pq_component6_var_AU_U_GAP_lag_1 = 0.02432331197849176;
h_pac_pq_component6_var_AU_Y_GAP_lag_1 = 0;
pac_pq_component1_pac_growth_neutrality_correction = 0.1343022674892472;
au_ecm_pac_w = 0.06622290537364452;
au_w_hom = 1;
au_w_pac_L1 = -0.0005102946794012825;
au_w_prod_sr = 0.2193280549514849;
au_w_prod_tr = 1;
au_w_slack = -0.002219559306881217;
au_wage_tar_const = -5.683703172448868;
h_pac_w_constant = 0.006933404624890034;
h_pac_w_var_AUX_DIFF_11_lag_1 = 0.01369111070617225;
pac_w_pac_growth_neutrality_correction = 0.2201950126672036;
au_ecm_pac_x = 0.04756448112451631;
au_exp_tar_const = 3.670057609097466;
au_x_pac_L1 = 0.07154632828425653;
au_x_us = 0.001953584701705454;
au_x_wdr = 1;
gamma_x_w = 0.003928;
h_pac_x_component1_constant = 0.007371925576845972;
h_pac_x_component1_var_AUX_DIFF_10_lag_1 = 0.0182645702517824;
h_pac_x_component1_var_AU_S_GAP_lag_1 = 0;
h_pac_x_component2_constant = 0;
h_pac_x_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_x_component2_var_AU_S_GAP_lag_1 = 0.02466638563690482;
pac_x_component1_pac_growth_neutrality_correction = 0.2491778189520134;
au_ecm_pac_m = 0.06386235499906785;
au_imp_tar_const = -0.3598290237412611;
au_m_abs = 1;
au_m_pac_L1 = 0.1720755068451659;
chi_m_cyc_w = 0.857633;
gamma_m_w = -0.008614999999999999;
h_pac_m_component1_constant = 0.005723106019661987;
h_pac_m_component1_var_AUX_DIFF_10_lag_1 = -0.0009000612250961072;
h_pac_m_component1_var_AU_S_GAP_lag_1 = 0;
h_pac_m_component1_var_AU_Y_GAP_lag_1 = 0;
h_pac_m_component2_constant = 0;
h_pac_m_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_m_component2_var_AU_S_GAP_lag_1 = 0.03656603743058522;
h_pac_m_component2_var_AU_Y_GAP_lag_1 = 0;
h_pac_m_component3_constant = 0;
h_pac_m_component3_var_AUX_DIFF_10_lag_1 = 0;
h_pac_m_component3_var_AU_S_GAP_lag_1 = 0;
h_pac_m_component3_var_AU_Y_GAP_lag_1 = 0.01426246354968894;
pac_m_component1_pac_growth_neutrality_correction = 0.154944514012739;
w_iad_c = 0.5146111234838946;
w_iad_g = 0.08331894256909451;
w_iad_ibm = 0.03720617710509342;
w_iad_ibnm = 0.1856972441422117;
w_iad_ih = 0.04751761596716478;
w_iad_x = 0.1316488967325409;
au_ecm_pac_g = 0.02836178441704644;
au_fisc_tar_const = -1.656050380424656;
au_g_pac_L1 = 0.2529375588002402;
au_g_share = 1;
h_pac_g_constant = 0.003658463590112108;
h_pac_g_var_AUX_DIFF_11_lag_1 = -0.00237191634281189;
pac_g_pac_growth_neutrality_correction = 0.2458107530344645;
au_ces_alpha = 0.35;
au_ces_gamma_l = -2.433931586342517;
au_ces_sigma = 0.5366;
au_delta_h = 0.00718;
au_delta_k = 0.0134;
au_okun = 13.08313533112524;
au_rho_hd = 0.714;
au_u_rho = 0.8331907666657435;
varexo
	AU_EFF_L
	AU_LSUP_L
	AU_NSUP_L
	AU_POP_L
	AU_REST_DEM
	AU_UBAR
	AU_WDR_L
	AU_YHAT_US
	res_AU_ABS
	res_AU_COE
	res_AU_G
	res_AU_G_O
	res_AU_HD_GAP
	res_AU_HH_COR
	res_AU_HH_DIR
	res_AU_HH_OCOR
	res_AU_I10Y
	res_AU_IAD_L
	res_AU_IB_M
	res_AU_IB_M_O
	res_AU_IB_NM
	res_AU_IB_NM_O
	res_AU_IH
	res_AU_IH_O
	res_AU_I_GAP
	res_AU_KB
	res_AU_KH
	res_AU_M
	res_AU_M_O
	res_AU_N
	res_AU_N_O
	res_AU_PCOM
	res_AU_PIBAR
	res_AU_PIW_GAP
	res_AU_PI_GAP
	res_AU_PQ
	res_AU_PQ_O
	res_AU_RKB_GAP
	res_AU_S_GAP
	res_AU_U_GAP
	res_AU_W
	res_AU_W_O
	res_AU_X
	res_AU_X_O
	res_AU_YER
	res_AU_YH_RATIO
	res_AU_Y_GAP
	res_c_taupayg
;
@#ifdef InvertModel
    @#if InvertModel
        @#include "model-inversion-setup.inc"
    @#endif
@#endif
model;
	[blockname='',name='pe_ocor']
	pe_ocor =  h_pac_consumption_component1_constant + h_pac_consumption_component1_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component1_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component1_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component1_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component1_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);
	[blockname='',name='pe_i_gap']
	pe_i_gap =  h_pac_consumption_component2_constant + h_pac_consumption_component2_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component2_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component2_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component2_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component2_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);
	[blockname='',name='pe_pi_gap']
	pe_pi_gap =  h_pac_consumption_component3_constant + h_pac_consumption_component3_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component3_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component3_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component3_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component3_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component3_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);
	[blockname='',name='pe_yh']
	pe_yh =  h_pac_consumption_component4_constant + h_pac_consumption_component4_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component4_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component4_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component4_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component4_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component4_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component4_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component4_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);
	[blockname='',name='pe_c_ygap']
	pe_c_ygap =  h_pac_consumption_component5_constant + h_pac_consumption_component5_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component5_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component5_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component5_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component5_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component5_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component5_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);
	[blockname='',name='pe_c_ugap']
	pe_c_ugap =  h_pac_consumption_component6_constant + h_pac_consumption_component6_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component6_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component6_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component6_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component6_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component6_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component6_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component6_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);
	[blockname='',name='pe_c_tau']
	pe_c_tau =  h_pac_consumption_component7_constant + h_pac_consumption_component7_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component7_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_consumption_component7_var_AU_I_GAP_LAG_lag_1*AU_I_GAP_LAG(-1) + h_pac_consumption_component7_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_consumption_component7_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + h_pac_consumption_component7_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_consumption_component7_var_AU_U_GAP_lag_1*AU_U_GAP(-1) + h_pac_consumption_component7_var_AU_TAU_PAYG_GAP_lag_1*AU_TAU_PAYG_GAP(-1);
	[blockname='',name='AU_HH_COR']
	diff(log(AU_HH_COR)) =  au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+AU_Y_GAP*b3_c+PE_MCE_AU_HH_COR+res_AU_HH_COR;
	[blockname='',name='AU_HH_OCOR_L', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
	AU_HH_OCOR_L =  res_AU_HH_OCOR+au_consumption_tar_const+au_hh_dir*log(AU_HH_DIR);
	[blockname='',name='AU_HH_TARGET', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']
	AU_HH_TARGET =  AU_TAU_PAYG_GAP*au_c_tw_tau+AU_U_GAP*au_c_tw_u+AU_HH_OCOR_L+AU_I_GAP*au_c_tw_i+AU_PI_GAP*au_c_tw_pi+AU_YH_RATIO*au_c_tw_yh+AU_Y_GAP*au_c_tw_y_live;
	[blockname='',name='AU_YH_RATIO']
	AU_YH_RATIO =  rho_yh_aux*AU_YH_RATIO(-1)+AU_Y_GAP(-1)*a_yh_y*w_qn_c_sum+a_yh_u*AU_U_GAP(-1)/100+res_AU_YH_RATIO;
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
	pac_expectation_pac_mining =  h_pac_mining_constant + h_pac_mining_var_AU_IB_M_O_lag_1*AU_IB_M_O(-1);
	[blockname='',name='AU_IB_M']
	diff(log(AU_IB_M)) =  au_ecm_pac_mining*(AU_IB_M_O(-1)-log(AU_IB_M(-1)))+au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))+au_ib_m_pcom_sr*diff(AU_PCOM_L)+PE_MCE_AU_IB_M+res_AU_IB_M;
	[blockname='',name='AU_IB_M_O', rename='AU_IB_M_tmp->AU_IB_M_O']
	AU_IB_M_O =  res_AU_IB_M_O+au_mining_tar_const+AU_PCOM_L*theta_ibm+au_ibm_leff*AU_ELS_L;
	[blockname='',name='AU_PCOM_L']
	AU_PCOM_L =  AU_PCOM_L(-1)+res_AU_PCOM;
	[blockname='',name='pe_ibnm_o']
	pe_ibnm_o =  h_pac_binv_component1_constant + h_pac_binv_component1_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component1_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1);
	[blockname='',name='pe_rkb']
	pe_rkb =  h_pac_binv_component2_constant + h_pac_binv_component2_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component2_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1);
	[blockname='',name='AU_IB_NM']
	diff(log(AU_IB_NM)) =  au_ecm_pac_binv*(AU_IB_NM_TARGET(-1)-log(AU_IB_NM(-1)))+au_ib_nm_pac_L1*diff(log(AU_IB_NM(-1)))+au_binv_ygap*diff(AU_Y_GAP(-1))+PE_MCE_AU_IB_NM+res_AU_IB_NM;
	[blockname='',name='AU_IB_NM_O', rename='AU_IB_NM_tmp->AU_IB_NM_O']
	AU_IB_NM_O =  res_AU_IB_NM_O+au_binv_tar_const+au_binv_scale*AU_ELS_L(-1);
	[blockname='',name='AU_IB_NM_TARGET']
	AU_IB_NM_TARGET =  AU_IB_NM_O+AU_RKB_GAP*sigma_nm_w;
	[blockname='',name='AU_I10Y_GAP']
	AU_I10Y_GAP =  au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+res_AU_I10Y;
	[blockname='',name='AU_S_GAP']
	AU_S_GAP =  au_s_rho*AU_S_GAP(-1)-AU_I10Y_GAP*au_s_uip+res_AU_S_GAP;
	[blockname='',name='AU_RKB_GAP']
	AU_RKB_GAP =  AU_I10Y_GAP*au_rkb_i10y+au_rkb_ar_L1*AU_RKB_GAP(-1)+res_AU_RKB_GAP;
	[blockname='',name='pe_ih_o']
	pe_ih_o =  h_pac_ih_component1_constant + h_pac_ih_component1_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component1_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1);
	[blockname='',name='pe_ih_igap']
	pe_ih_igap =  h_pac_ih_component2_constant + h_pac_ih_component2_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component2_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1);
	[blockname='',name='pe_ih_hd']
	pe_ih_hd =  h_pac_ih_component3_constant + h_pac_ih_component3_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component3_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1);
	[blockname='',name='AU_IH']
	diff(log(AU_IH)) =  au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+au_ih_pac_L1*diff(log(AU_IH(-1)))+au_ih_dy*diff(log(AU_YER))+PE_MCE_AU_IH+res_AU_IH;
	[blockname='',name='AU_IH_O', rename='AU_IH_tmp->AU_IH_O']
	AU_IH_O =  res_AU_IH_O+au_dwl_tar_const+au_dwl_scale*AU_ELS_L(-1);
	[blockname='',name='AU_IH_TARGET']
	AU_IH_TARGET =  AU_IH_O+AU_I_GAP*a_ih_uc_w+AU_HD_GAP*a_ih_hd_w;
	[blockname='',name='pe_n_o']
	pe_n_o =  h_pac_n_component1_constant + h_pac_n_component1_var_AUX_DIFF_10_lag_1*diff(AU_N_O(-1)) + h_pac_n_component1_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);
	[blockname='',name='pe_n_ygap']
	pe_n_ygap =  h_pac_n_component2_constant + h_pac_n_component2_var_AUX_DIFF_10_lag_1*diff(AU_N_O(-1)) + h_pac_n_component2_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);
	[blockname='',name='AU_N']
	diff(log(AU_N)) =  au_ecm_pac_n*(AU_N_TARGET(-1)-log(AU_N(-1)))+au_n_pac_L1*diff(log(AU_N(-1)))+au_n_dy*diff(log(AU_YER))+PE_MCE_AU_N+res_AU_N;
	[blockname='',name='AU_N_O', rename='AU_N_tmp->AU_N_O']
	AU_N_O =  res_AU_N_O+au_emp_tar_const+au_emp_scale*AU_NSTAR_L(-1);
	[blockname='',name='AU_N_TARGET']
	AU_N_TARGET =  AU_N_O+AU_Y_GAP*a_n_y_w;
	[blockname='',name='pe_pq_o']
	pe_pq_o =  h_pac_pq_component1_constant + h_pac_pq_component1_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component1_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component1_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1);
	[blockname='',name='pe_pq_piw']
	pe_pq_piw =  h_pac_pq_component2_constant + h_pac_pq_component2_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component2_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component2_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1);
	[blockname='',name='pe_pq_igap']
	pe_pq_igap =  h_pac_pq_component3_constant + h_pac_pq_component3_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component3_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component3_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component3_var_AU_U_GAP_lag_1*AU_U_GAP(-1);
	[blockname='',name='pe_pq_ygap']
	pe_pq_ygap =  h_pac_pq_component4_constant + h_pac_pq_component4_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component4_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component4_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component4_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component4_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component4_var_AU_U_GAP_lag_1*AU_U_GAP(-1);
	[blockname='',name='pe_pq_pigap']
	pe_pq_pigap =  h_pac_pq_component5_constant + h_pac_pq_component5_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component5_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component5_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component5_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component5_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component5_var_AU_U_GAP_lag_1*AU_U_GAP(-1);
	[blockname='',name='pe_pq_ugap']
	pe_pq_ugap =  h_pac_pq_component6_constant + h_pac_pq_component6_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component6_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component6_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component6_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component6_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component6_var_AU_U_GAP_lag_1*AU_U_GAP(-1);
	[blockname='',name='AU_PQ']
	diff(log(AU_PQ)) =  au_ecm_pac_pq*(AU_PQ_TARGET(-1)-log(AU_PQ(-1)))+au_pq_pac_L1*diff(log(AU_PQ(-1)))+au_pq_ulc_sr*diff(log(AU_COE/AU_YER))+PE_MCE_AU_PQ+res_AU_PQ;
	[blockname='',name='AU_PQ_O', rename='AU_PQ_tmp->AU_PQ_O']
	AU_PQ_O =  res_AU_PQ_O+au_price_tar_const+au_pq_ulc*(log(AU_W(-1))-AU_PROD_TR(-1));
	[blockname='',name='AU_PQ_TARGET']
	AU_PQ_TARGET =  AU_PQ_O+AU_PIW_GAP*a_pQ_w_w+AU_I_GAP*a_pQ_i_w+AU_Y_GAP*a_pQ_y_w+AU_PI_GAP*a_pQ_pi_w+AU_U_GAP*a_pQ_u_w;
	[blockname='',name='AU_PIW_GAP', rename='AU_PIW_tmp->AU_PIW_GAP']
	AU_PIW_GAP =  res_AU_PIW_GAP+100*(diff(log(AU_W))-diff(AU_PROD_TR))-AU_PIBAR;
	[blockname='',name='pac_expectation_pac_w']
	pac_expectation_pac_w =  h_pac_w_constant + h_pac_w_var_AUX_DIFF_11_lag_1*diff(AU_W_O(-1));
	[blockname='',name='AU_W']
	diff(log(AU_W)) =  au_ecm_pac_w*(AU_W_O(-1)-log(AU_W(-1)))+au_w_pac_L1*diff(log(AU_W(-1)))+au_w_prod_sr*diff(log(AU_YER/AU_N))+au_w_slack*AU_U_GAP(-1)+PE_MCE_AU_W+res_AU_W;
	[blockname='',name='AU_W_O', rename='AU_W_tmp->AU_W_O']
	AU_W_O =  res_AU_W_O+au_wage_tar_const+au_w_hom*log(AU_PQ(-1))+au_w_prod_tr*AU_PROD_TR(-1);
	[blockname='',name='pe_x_o']
	pe_x_o =  h_pac_x_component1_constant + h_pac_x_component1_var_AUX_DIFF_10_lag_1*diff(AU_X_O(-1)) + h_pac_x_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1);
	[blockname='',name='pe_x_s']
	pe_x_s =  h_pac_x_component2_constant + h_pac_x_component2_var_AUX_DIFF_10_lag_1*diff(AU_X_O(-1)) + h_pac_x_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1);
	[blockname='',name='AU_X']
	diff(log(AU_X)) =  au_ecm_pac_x*(AU_X_TARGET(-1)-log(AU_X(-1)))+au_x_pac_L1*diff(log(AU_X(-1)))+au_x_us*AU_YHAT_US+PE_MCE_AU_X+res_AU_X;
	[blockname='',name='AU_X_O', rename='AU_X_tmp->AU_X_O']
	AU_X_O =  res_AU_X_O+au_exp_tar_const+au_x_wdr*AU_WDR_L(-1);
	[blockname='',name='AU_X_TARGET']
	AU_X_TARGET =  AU_X_O+AU_S_GAP*gamma_x_w;
	[blockname='',name='pe_m_o']
	pe_m_o =  h_pac_m_component1_constant + h_pac_m_component1_var_AUX_DIFF_10_lag_1*diff(AU_M_O(-1)) + h_pac_m_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_m_component1_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);
	[blockname='',name='pe_m_s']
	pe_m_s =  h_pac_m_component2_constant + h_pac_m_component2_var_AUX_DIFF_10_lag_1*diff(AU_M_O(-1)) + h_pac_m_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_m_component2_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);
	[blockname='',name='pe_m_ygap']
	pe_m_ygap =  h_pac_m_component3_constant + h_pac_m_component3_var_AUX_DIFF_10_lag_1*diff(AU_M_O(-1)) + h_pac_m_component3_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_m_component3_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);
	[blockname='',name='AU_M']
	diff(log(AU_M)) =  au_ecm_pac_m*(AU_M_TARGET(-1)-log(AU_M(-1)))+au_m_pac_L1*diff(log(AU_M(-1)))+PE_MCE_AU_M+res_AU_M;
	[blockname='',name='AU_M_O', rename='AU_M_tmp->AU_M_O']
	AU_M_O =  res_AU_M_O+au_imp_tar_const+au_m_abs*AU_IAD_L(-1);
	[blockname='',name='AU_M_TARGET']
	AU_M_TARGET =  AU_M_O+AU_S_GAP*gamma_m_w+AU_Y_GAP*chi_m_cyc_w;
	[blockname='',name='AU_IAD_L']
	AU_IAD_L =  w_iad_c*log(AU_HH_COR)+w_iad_ibnm*log(AU_IB_NM)+w_iad_ibm*log(AU_IB_M)+w_iad_ih*log(AU_IH)+w_iad_g*log(AU_G)+w_iad_x*log(AU_X)+res_AU_IAD_L;
	[blockname='',name='pac_expectation_pac_g']
	pac_expectation_pac_g =  h_pac_g_constant + h_pac_g_var_AUX_DIFF_11_lag_1*diff(AU_G_O(-1));
	[blockname='',name='AU_G']
	diff(log(AU_G)) =  au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*diff(log(AU_G(-1)))+PE_MCE_AU_G+res_AU_G;
	[blockname='',name='AU_G_O', rename='AU_G_tmp->AU_G_O']
	AU_G_O =  res_AU_G_O+au_fisc_tar_const+au_g_share*log(AU_YER(-1));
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
	AU_U_GAP =  au_u_rho*AU_U_GAP(-1)-au_okun*AU_Y_GAP+res_AU_U_GAP;
	[blockname='',name='AU_U']
	AU_U =  AU_UBAR+AU_U_GAP;
	[blockname='',name='AU_HD_GAP']
	AU_HD_GAP =  au_rho_hd*AU_HD_GAP(-1)+diff(AU_POP_L-log(AU_KH))+res_AU_HD_GAP;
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

	[blockname='',name='PE_MCE_AU_W']
	PE_MCE_AU_W =  (1-au_ecm_pac_w)*0.98*PE_MCE_AU_W(+1) + au_ecm_pac_w*(AU_W_O - AU_W_O(-1));

	[blockname='',name='PE_MCE_AU_X']
	PE_MCE_AU_X =  (1-au_ecm_pac_x)*0.98*PE_MCE_AU_X(+1) + au_ecm_pac_x*(AU_X_TARGET - AU_X_TARGET(-1));

	[blockname='',name='PE_MCE_AU_M']
	PE_MCE_AU_M =  (1-au_ecm_pac_m)*0.98*PE_MCE_AU_M(+1) + au_ecm_pac_m*(AU_M_TARGET - AU_M_TARGET(-1));

	[blockname='',name='PE_MCE_AU_G']
	PE_MCE_AU_G =  (1-au_ecm_pac_g)*0.98*PE_MCE_AU_G(+1) + au_ecm_pac_g*(AU_G_O - AU_G_O(-1));

end;

// --+ options: stochastic,json=compute +--

// === EXPECTATION REGIME ============================================================================
// Operational design follows FR-BDF (wp736 Table 6.2.1) and ECB-BASE (wp2315): the BACKWARD VAR-expectations
// regime is the PRODUCTION / forecasting default; the forward (HYBRID/MCE) regimes are analytical options for
// IRFs and scenario analysis (FR-BDF fn 84: "for forecasting only VAR expectations are applied").
// REGIME selects how expectations form. EXACTLY THREE versions (set per run: dynare au_pac.mod -DREGIME=N):
//   0 = VAR    : all expectations backward (n_exp=0). **PRODUCTION / FORECASTING DEFAULT.** Gate: check_bk_var.m.
//                Belief rate = MONOTONE AR(1) at rho=0.85 (a1_i; Fix-C 2026-06-23, retires the lambda_i_belief=0.1
//                detune) -> peer-consistent persistence + a responsive term structure (i_10y monetary +0.034, was ~0).
//   1 = MCE    : full model-consistent expectations -- all PV objects + PAC blocks forward (n_exp=10). IRF/SCENARIO option.
//   2 = HYBRID : financial markets only forward (pv_i, pv_i_uip, pv_r_lh_gap, n_exp=3). Gate: check_bk.m. IRF/SCENARIO option.
// NOTE (Fix-C shared-coeff cost): alpha_s_uip/kappa_w are tuned to the production VAR belief, so the forward-regime
// FX is shallower (HYBRID -1.04 / MCE -0.66 vs VAR -1.83); acceptable as VAR is production. research/TERM_STRUCTURE_BELIEF_REVERSAL_2026-06-23.md.
@#ifndef REGIME
@#define REGIME = 0
@#endif
// STRONG_TAYLOR=1 raises the LIVE policy rule alpha_i_live 0.3001->1.04 (live-rule only). REJECTED
// (mutes monetary IRF 25x); default 0 = BIT-IDENTICAL. Flag retained for reproducibility.
@#ifndef STRONG_TAYLOR
@#define STRONG_TAYLOR = 0
@#endif
// W7 OPS: operational-layer switch. 0 = PRODUCTION (unconditional stoch_simul, BYTE-IDENTICAL).
// 1 = Kalman calib_smoother inversion (F1) + shock_decomposition (F2) on estimation_data_scaled.mat
// (REGIME=0 only). Adds NO vars/eqs/states -> production preprocessing unchanged. Driver: run_ops_layer.m.
@#ifndef OPS
@#define OPS = 0
@#endif
// Per-object expectation mode, DERIVED from REGIME (0 = VAR branch, 1 = forward jumper).
// Financial = {i, iuip, rlh}; real = {yh, ugap}.
@#if REGIME == 0
    @#define PVMODE_yh   = 0
    @#define PVMODE_ugap = 0
    @#define PVMODE_i    = 0
    @#define PVMODE_iuip = 0
    @#define PVMODE_rlh  = 0
@#elseif REGIME == 1
    @#define PVMODE_yh   = 1
    @#define PVMODE_ugap = 1
    @#define PVMODE_i    = 1
    @#define PVMODE_iuip = 1
    @#define PVMODE_rlh  = 1
@#else
    // REGIME == 2 : HYBRID -- financial markets forward, real side VAR
    @#define PVMODE_yh   = 0
    @#define PVMODE_ugap = 0
    @#define PVMODE_i    = 1
    @#define PVMODE_iuip = 1
    @#define PVMODE_rlh  = 1
@#endif

var
	b_F
	b_G
	b_H
	b_N
	b_ROW
	c_gap
	c_hat
	g_hat
	dln_c
	dln_c_star
	dln_c_star_bar
	dln_g
	dln_ig
	ln_IG
	dln_ib
	dln_ib_1
	dln_ib_star
	dln_ib_star_bar
	dln_ih
	dln_ih_1
	dln_ih_star
	dln_ih_star_bar
	dln_k
	dln_m
	dln_n
	dln_n_1
	dln_n_2
	dln_n_3
	dln_n_star
	dln_n_star_bar
	dln_pcom
	cn_gap
	dln_ph
	dln_prod
	dln_tfp
	dln_uc_k
	dln_ulc
	dln_x
	dln_y_star
	dln_y_star_m
	dln_y_star_nm
	dln_y_star_nmk
	dln_y_star_dw
	dy_bar_gap
	i_10y
	i_BBB
	i_COE
	i_F
	i_G
	i_H
	i_LB_firms
	i_N
	i_au
	i_gap
	i_lh
	iad
	iad_e
	dln_m_ne
	dln_m_e
	ln_m_ne_level
	ln_m_e_level
	ln_d_iad_ne
	ln_d_iad_e
	ln_m_ne_eq
	ln_m_e_eq
	m_ne_gap
	m_e_gap
	pi_m_ne
	pi_m_e
	p_M_ne_level
	ib_gap
	ib_hat
	ibar
	ih_gap
	ih_hat
	ln_C
	ln_C_star
	ln_IB
	ln_IB_star
	ln_IH
	ln_IH_star
	ln_K
	ln_N
	ln_N_star
	ln_P
	ln_P_star
	ln_Q
	ln_QN
	ln_QN_m
	ln_QN_nm
	ln_QN_nmk
	ln_QN_g
	ln_QN_dw
	ln_QN_recon
	ln_q_nm_real
	yhat_nm
	q_m_gap
	yhat_nmk_gap
	yhat_dw_gap
	yhat_E
	ln_Q_E
	sd_gap
	// ECB-MC bottom-up rebuild scaffold (P0a): FREE Divisia GDP primitive + residual-identity gap
	ln_Q_div
	yhat_div
	dln_Q_nm_dem
	ln_Q_nm_dem
	yhat_nm_resid
	qn_m_abs
	iv_gap
	tb_gap
	nfa_gdp
	ca_gap
	share_Qm_nom
	share_Qnm_nom
	share_Qnmk_nom
	share_Qdw_nom
	share_Qag_nom
	share_VA_sum_nom
	share_x_nom
	share_m_nom
	share_c_nom
	share_ib_nom
	share_ih_nom
	share_g_nom
	share_ig_nom
	share_E_sum_nom
	pcom_gap
	tot_gap
	ib_m_hat
	cf_ibm_gap
	dln_ib_m
	ln_ib_m_level
	p_Qm_level
	dln_k_m
	dln_k_nm
	ln_K_m
	ln_Q_m
	dln_Q_m
	ln_N_m
	pi_Q_m
	// non-market public services (O+P+Q) VA level + PEER-A HUC Leontief employment leaf
	ln_Q_nmk
	dln_Q_nmk
	ln_N_nmk
	// AGRICULTURE (farm) quasi-industry — PEER-A GAG=GAGU+GRAIN (carved from market)
	dln_y_star_ag
	ln_QN_ag
	yhat_ag_gap
	ln_Q_ag
	dln_Q_ag
	ln_N_ag
	// NON-FARM measures = aggregate minus farm. yhat_nonfarm is LIVE (drives the employment trend
	// dln_n_star_bar/dln_y_star_nm); ln_Q_nonfarm/ln_N_nonfarm/dln_prod_nf are report-only.
	ln_Q_nonfarm
	yhat_nonfarm
	ln_N_nonfarm
	dln_prod_nf
	// public capital -> public-services capacity
	dln_k_g
	ln_K_g
	// dwellings quasi-industry (Milestone-A / D1): PEER-A Production-of-Rent capacity ratchet
	dln_k_dw
	ln_K_dw
	hd_gap
	dln_y_star_dw_rep
	pi_Q_dw
	p_Qdw_level
	ln_Q_dw
	ln_c_level
	ln_ib_level
	ln_ih_level
	ln_m_level
	ln_n_level
	ln_tfp
	ln_tfp_LR
	ln_x_eq
	ln_wdr
	dln_wdr
	ln_x_level
	dln_x_res
	dln_x_nonres
	n_gap
	n_hat
	pQ_level
	pQ_level_nm
	ln_ib_level_nm
	ln_n_level_nm
	pac_expectation_pac_c
	pac_expectation_pac_ih
	pac_expectation_pac_pQ_nm
	pac_expectation_pac_ib_nm
	pac_expectation_pac_n_nm
	ph_gap
	piQ
	piQ_dom
	piQ_hat
	pi_au
	pi_au_gap
	pi_au_food
	pi_au_energy
	pi_au_core
	pi_au_trad
	pi_au_nontrad
	pi_au_trim
	dln_pop_bar
	nmk_trend
	i_us
	ibar_us
	ustp_gap
	tau_GST_gap
	tau_PAYG_gap
	tau_CIT_gap
	DSR_gap
	wt_H_real_gap
	tr_H_real_gap
	prop_H_real_gap
	fwstock_gap
	wealth_gap
	s_H_gap
	BLR_hat
	MAPI_hat
	MAPU_hat
	pi_c
	pi_g
	pi_w_m
	pi_w_nmk
	p_Qg_level
	rev_res_gap
	gov_debt_res
	inc_out_gap
	gni_gap
	pi_ib
	pi_ih
	pi_m
	pi_us
	pi_us_gap
	pi_w
	pi_w_gap
	p_C_level
	p_M_level
	p_C_star_level
	p_IB_level
	p_IB_star_level
	p_IH_level
	p_IH_star_level
	pi_x
	pibar_au
	pibar_us
	pv_c_aux
	pv_i
	pv_i_uip
	pv_ib_aux
	pv_ih_aux
	pv_n_aux
	pv_piQ_aux
	pv_rKB_aux
	pv_r_lh_gap
	pv_u_gap
	pv_yh
	rKB_hat
	rw_gap
	lev_nfc_gap
	s_BBB
	s_COE
	s_LB_firms
	s_gap
	tau_F
	tau_G
	tau_N
	tp
	u_gap
	u_star_gap
	nairu_rep
	lfp_gap
	h_gap
	u_meas_rep
	uc_k
	uc_k_gap
	w_F
	w_G
	w_H
	w_N
	wacc
	x_gap
	yf_F
	yf_G
	yf_H
	yf_N
	yh_ratio_hat
	yhat_au
	yhat_dom
	yhat_us
	// --- P-C/P-D: FR-BDF FX-bearing price-level infrastructure ---
	pcm_f_level
	e_level
	de_level
	ln_G
	dln_G_rep
	pcm_aud_level
	p_oil_usd_level
	p_oil_aud_level
	p_M_ne_star_level
	p_M_e_level
	p_M_e_star_level
	p_X_level
	p_X_star_level
;
parameters
	a_c_i
	a_c_PAYG
	a_c_pi
	a_c_u
	a_c_y
	a_c_yh
	a_c_w
	beta_cl
	beta_ct
	beta_cp
	a_ib_CIT
	a_ib_pi
	a_ib_u
	a_ib_y
	a_ih_i
	a_ih_pi
	a_ih_u
	a_ih_y
	a_n_i
	a_n_pi
	a_n_pop
	a_n_u
	a_n_y
	a_pQ_GST
	a_pQ_i
	a_pQ_pi
	a_pQ_u
	a_pQ_w
	a_pQ_y
	a_rKB_CIT
	a_rKB_i
	a_rKB_uc
	uc_k_ss
	a_yh_u
	a_yh_y
	alpha_c_r
	alpha_i
	alpha_i_live
	alpha_k
	// Phase-0 (ll->dd) balanced-growth trend rates, %/quarter; UNUSED in Phase 0 (BK-neutral).
	g_tfp g_pop g_prod g_y
	// Phase-3 (ll->dd) per-component expenditure de-drift rates, %/q; ALL=0 now -> bit-identical.
	// Each block (phases 4-8) flips ONLY its own param to that block's host_ss. DO NOT paste g_y here (over-subtracts).
	g_c g_ib g_ih g_x g_m g_g g_world g_qm g_qnm
	w_qn_m
	w_qn_nm
	w_qn_nmk
	w_qn_dw
	lambda_qn
	rho_ynm
	alpha_nm
	w_k_m
	eta_xm
	w_x_res
	b_xres
	omega_m_imp
	w_ib_m
	w_pq_nm
	w_pq_m
	w_ib_nm
	share_n_nm
	share_n_m
	share_n_nmk
	share_n_ag
	rho_qm
	psi_qm
	psi_qm_wd
	rho_pcomgap
	s_rent_m
	theta_ibm_cf
	sigma_ibm
	b0_ibm
	b1_ibm
	b3_ibm
	delta_k_m
	kappa_qk_m
	delta_k_g
	kappa_qk_g
	w_ttb4
	w_ttb5
	w_ttb6
	w_ttb7
	w_ttb8
	w_ttb9
	w_ttb10
	w_ttb11
	w_ttb12
	w_ttb13
	w_ttb14
	w_ttb15
	w_ttb16
	lambda_toti
	n_q_m
	a3_nem
	n_q_nmk
	alpha_pQm
	alpha_pQm1
	kappa_spill
	w_pq_dw
	rho_pQm
	delta_h
	kappa_qh
	rho_pdw
	phi_w_pdw
	w_cpi_rent
	rho_hd
	alpha_ph_hd
	c_eg
	rho_dw
	psi_dw
	beta_dw_c
	w_qn_ag
	rho_ag
	n_q_ag
	rho_nmk
	beta_nmk_xed
	beta_nmk_c
	rho_iv
	psi_iv
	lambda_iv
	w_nm_g
	theta_g_nmk
	dep_m
	chi_cit_gdp
	chi_roy_gdp
	phi_fo
	w_pq_nmk
	alpha_pc
	alpha_pc_lag
	alpha_pcom
	alpha_pg
	alpha_ph_r
	alpha_ph_y
	alpha_pib
	alpha_pih
	alpha_px
	alpha_s_uip
	alpha_s_pi
	beta_s_tot
	b0_c
	b0_ib
	b0_ih
	b0_m
	b0_n
	b0_pQ
	b0_x
	b1_c
	b1_ib
	b1_ih
	b1_m
	b1_n
	b1_pQ
	b1_x
	b2_c
	b2_ib
	b2_ih
	b2_m
	b2_n
	b2_pQ
	b2_x
	gamma_ulc
	gamma_uck
	b3_c
	b3_ib
	b3_ih
	b3_m
	b3_n
	b3_x
	b4_ib
	b4_ih
	b4_n
	b5_n
	b_covid_bounce_c
	b_covid_bounce_ib
	b_covid_bounce_ih
	b_covid_bounce_n
	b_covid_bounce_pQ
	b_covid_crash_c
	b_covid_crash_ib
	b_covid_crash_ih
	b_covid_crash_n
	b_covid_crash_pQ
	b_ECM_pc
	b_ECM_pib
	b_ECM_pih
	omega_pib
	omega_pih
	kappa_spread_LB
	kappa_spread_BBB
	kappa_lev_LB
	kappa_lev_BBB
	rho_lev
	alpha_lev_y
	w_m_ne
	w_m_e
	w_iad_ne_c
	w_iad_ne_ib
	w_iad_ne_ih
	w_iad_ne_g
	w_iad_ne_x
	w_iad_e_c
	w_iad_e_ib
	w_iad_e_ih
	w_iad_e_g
	w_iad_e_x
	beta_m_ne
	gamma_m_ne
	b0_m_ne
	b1_m_ne
	beta_m_e
	gamma_m_e
	b0_m_e
	b1_m_e
	rho_pm_ne
	alpha_pm_ne
	rho_pm_e
	alpha_pm_e
	beta_pm_e_com
	b_ph_ih
	a1_i
	a2_i
	beta_i_belief
	beta_c
	beta_i
	beta_pac
	beta_pc_m
	beta_pib_m
	beta_pih_m
	beta_pm_com
	beta_px
	beta_uip
	beta_w
	beta_x
	kappa_xq
	kappa_mqc
	rho_abs
	theta_dem
	theta_E
	delta
	delta_k
	gamma_oil
	gamma_reval
	gamma_w
	gamma_x
	h_pac_c_constant
	h_pac_c_var_c_hat_lag_1
	h_pac_c_var_dln_pcom_lag_1
	h_pac_c_var_i_gap_lag_1
	h_pac_c_var_i_gap_lag_lag_1
	h_pac_c_var_ibar_lag_1
	h_pac_c_var_piQ_lag_1
	h_pac_c_var_pi_au_gap_lag_1
	h_pac_c_var_pi_m_lag_1
	h_pac_c_var_pi_us_gap_lag_1
	h_pac_c_var_pibar_au_lag_1
	h_pac_c_var_pibar_us_lag_1
	h_pac_c_var_tau_PAYG_gap_lag_1
	h_pac_c_var_u_gap_lag_1
	h_pac_c_var_wt_H_real_gap_lag_1
	h_pac_c_var_yh_ratio_hat_lag_1
	h_pac_c_var_yhat_nm_lag_1
	h_pac_c_var_q_m_gap_lag_1
	h_pac_c_var_yhat_nmk_gap_lag_1
	h_pac_c_var_yhat_dw_gap_lag_1
	h_pac_c_var_yhat_us_lag_1
	h_pac_ih_constant
	h_pac_ih_var_dln_pcom_lag_1
	h_pac_ih_var_i_gap_lag_1
	h_pac_ih_var_i_gap_lag_lag_1
	h_pac_ih_var_ibar_lag_1
	h_pac_ih_var_ih_hat_lag_1
	h_pac_ih_var_piQ_lag_1
	h_pac_ih_var_pi_au_gap_lag_1
	h_pac_ih_var_pi_m_lag_1
	h_pac_ih_var_pi_us_gap_lag_1
	h_pac_ih_var_pibar_au_lag_1
	h_pac_ih_var_pibar_us_lag_1
	h_pac_ih_var_u_gap_lag_1
	h_pac_ih_var_yhat_nm_lag_1
	h_pac_ih_var_q_m_gap_lag_1
	h_pac_ih_var_yhat_nmk_gap_lag_1
	h_pac_ih_var_yhat_dw_gap_lag_1
	h_pac_ih_var_yhat_us_lag_1
	h_pac_pQ_nm_constant
	h_pac_pQ_nm_var_dln_pcom_lag_1
	h_pac_pQ_nm_var_i_gap_lag_1
	h_pac_pQ_nm_var_i_gap_lag_lag_1
	h_pac_pQ_nm_var_ibar_lag_1
	h_pac_pQ_nm_var_piQ_hat_lag_1
	h_pac_pQ_nm_var_piQ_lag_1
	h_pac_pQ_nm_var_pi_au_gap_lag_1
	h_pac_pQ_nm_var_pi_m_lag_1
	h_pac_pQ_nm_var_pi_us_gap_lag_1
	h_pac_pQ_nm_var_pi_w_gap_lag_1
	h_pac_pQ_nm_var_pibar_au_lag_1
	h_pac_pQ_nm_var_pibar_us_lag_1
	h_pac_pQ_nm_var_tau_GST_gap_lag_1
	h_pac_pQ_nm_var_u_gap_lag_1
	h_pac_pQ_nm_var_yhat_nm_lag_1
	h_pac_pQ_nm_var_q_m_gap_lag_1
	h_pac_pQ_nm_var_yhat_nmk_gap_lag_1
	h_pac_pQ_nm_var_yhat_dw_gap_lag_1
	h_pac_pQ_nm_var_yhat_us_lag_1
	h_pac_ib_nm_constant
	h_pac_ib_nm_var_dln_pcom_lag_1
	h_pac_ib_nm_var_i_gap_lag_1
	h_pac_ib_nm_var_i_gap_lag_lag_1
	h_pac_ib_nm_var_ib_hat_lag_1
	h_pac_ib_nm_var_ibar_lag_1
	h_pac_ib_nm_var_piQ_lag_1
	h_pac_ib_nm_var_pi_au_gap_lag_1
	h_pac_ib_nm_var_pi_m_lag_1
	h_pac_ib_nm_var_pi_us_gap_lag_1
	h_pac_ib_nm_var_pibar_au_lag_1
	h_pac_ib_nm_var_pibar_us_lag_1
	h_pac_ib_nm_var_rKB_hat_lag_1
	h_pac_ib_nm_var_tau_CIT_gap_lag_1
	h_pac_ib_nm_var_u_gap_lag_1
	h_pac_ib_nm_var_yhat_nm_lag_1
	h_pac_ib_nm_var_q_m_gap_lag_1
	h_pac_ib_nm_var_yhat_nmk_gap_lag_1
	h_pac_ib_nm_var_yhat_dw_gap_lag_1
	h_pac_ib_nm_var_yhat_us_lag_1
	h_pac_n_nm_constant
	h_pac_n_nm_var_dln_pcom_lag_1
	h_pac_n_nm_var_dln_pop_bar_lag_1
	h_pac_n_nm_var_i_gap_lag_1
	h_pac_n_nm_var_i_gap_lag_lag_1
	h_pac_n_nm_var_ibar_lag_1
	h_pac_n_nm_var_n_hat_lag_1
	h_pac_n_nm_var_piQ_lag_1
	h_pac_n_nm_var_pi_au_gap_lag_1
	h_pac_n_nm_var_pi_m_lag_1
	h_pac_n_nm_var_pi_us_gap_lag_1
	h_pac_n_nm_var_pibar_au_lag_1
	h_pac_n_nm_var_pibar_us_lag_1
	h_pac_n_nm_var_u_gap_lag_1
	h_pac_n_nm_var_yhat_nm_lag_1
	h_pac_n_nm_var_q_m_gap_lag_1
	h_pac_n_nm_var_yhat_nmk_gap_lag_1
	h_pac_n_nm_var_yhat_dw_gap_lag_1
	h_pac_n_nm_var_yhat_us_lag_1
	// P3.4 non-mining CES re-slice params
	gamma_ulc_nm
	gamma_uck_nm
	i_F_prem
	i_H_prem
	i_N_prem
	i_ss
	kappa_10
	kappa_ib_y
	kappa_ih_inc
	kappa_ih_pop
	kappa_inc
	kappa_mort
	kappa_ph_hyst
	kappa_pi
	kappa_pi_us
	kappa_w
	kappa_wacc
	lambda_dom
	lambda_i lambda_i_belief
	lambda_pi_belief kappa_pi_belief alpha_pc_belief beta_pc_m_belief gamma_oil_belief   // BC6 audit (2026-06-21): explicit frozen belief-Phillips vintage for b_pi_au_gap (:1770); gamma_oil_belief deliberately != live gamma_oil
	lambda_ibar
	lambda_pi
	lambda_pi_us
	lambda_pibar
	omega_pibar
	lambda_pibar_us
	lambda_q
	lambda_q_us
	lambda_w
	okun_coeff
	rho_ustar
	kappa_unm
	u_star_ss
	rho_lfp
	alpha_lfp_u
	rho_h
	alpha_h_y
	lambda_rw
	rho_food
	prod_pub
	alpha_tau
	b_HtM_tr
	rho_tr
	alpha_tr_u
	alpha_tr_tau
	alpha_s_rlong
	alpha_s_nfa
	omega_c
	omega_ib
	omega_ih
	omega_pQ
	omega_pc
	w_c_nm_core
	w_c_nmk_core
	phi_g
	b0_g
	pi_ss_au
	pi_ss_us
	rho_BBB
	rho_COE
	rho_L
	rho_LB_firms
	rho_c_aux
	rho_c_star
	rho_g
	rho_i_asset
	rho_ib_aux
	rho_ib_star
	rho_ih_aux
	rho_ih_star
	rho_lh
	omega_lh
	omega_coe
	omega_lb
	omega_bbb
	rho_wm
	rho_wnmk
	theta_wm
	rho_n_aux
	rho_n_star
	rho_pQ_aux
	rho_pc
	rho_pcom
	b_us_pcom
	b_cn_pcom
	rho_cn
	rho_pg
	rho_ph
	lambda_ph
	rho_pib
	rho_pih
	rho_px
	rho_rKB_aux
	rho_s
	nfa_reval
	theta_nfa
	nfa_gdp_ss
	rho_stab_1
	rho_stab_2
	kappa_debt
	rho_tfp
	rho_tp
	rho_ustp
	beta1_tp
	beta2_tp
	rho_u_gap
	rho_wacc
	rho_yh_aux
	s_BBB_ss
	s_COE_ss
	s_LB_firms_ss
	sigma_ces
	sigma_nm
	lambda_hyst
	sigma_q
	spread_lh
	spread_ss
	tau_F_ss
	tau_G_ss
	tau_N_ss
	tp_ss
	w_BBB
	w_COE
	w_F_ss
	w_G_ss
	w_LB_firms
	w_N_ss
	w_c
	m_c
	m_ib
	m_ih
	m_g
	m_x
	m_xnr
	w_g
	w_gc
	w_gi
	rho_ig
	b_ig
	w_iad_c
	w_iad_g
	w_iad_ib
	w_iad_ih
	w_iad_x
	w_ib
	w_ih
	w_m
	w_x
	w_cpi_food
	w_cpi_energy
	w_cpi_trad
	delta_food_piQ
	delta_food_pcom
	delta_energy_pm
	delta_energy_pcom
	delta_trad_pm
	delta_trad_pcom
	delta_trad_s
	rho_trim
	delta_trim_piQ
	rho_pop
	rho_nt
	lambda_ibar_us
	i_ss_us
	alpha_i_us
	beta_i_us
	rho_tau_GST
	rho_tau_PAYG
	rho_tau_CIT
	alpha_GST
	alpha_PAYG
	alpha_CIT
	rho_DSR
	d2y_ss
	alpha_DSR
	dep2y_ss alpha_dep rho_dep_inc                        // deposit interest-income cash-flow channel (asset-side, nets DSR)
	rho_BLR
	rho_MAPI
	rho_MAPU
	rho_wtH
	alpha_wtH_y
	alpha_wtH_u
	alpha_wtH_tau
	rho_w
	kappa_ph
	kappa_nfa
	alpha_c_w
	w_sav_L
	w_sav_T
	w_sav_P
	c_share_sav
	omega_sav
	b_HtM
	b_HtM_pr
	rho_prop
	alpha_prop_y
	alpha_prop_ph
	alpha_prop_i
	rho_fw
	alpha_fw_y
	alpha_fw_i
	kappa_fw
	b_PAC_c
	kappa_c_gn
	beta0_pm
	b_ECM_pm_ne
	b_sr_pm
	beta0_pm_e
	b_ECM_pm_e
	b_sr_pm_e
	w_px_va
	b_ECM_px
	b_sr_px
	theta_rer
;

a_pQ_GST = 0.05;
// CES dual cost coeffs: pinned by CES calibration, NOT free params
gamma_ulc = 0.2951;   // (1-alpha_k)*sigma_ces: ULC passthrough into VA price
gamma_uck = 0.2415;   // alpha_k*sigma_ces: user-cost passthrough into VA price
a_c_PAYG = -0.1;
// === PAC c block policy function (from aux/aux_consumption.mod) ===
// VS3 audit note (2026-06-21): several states carry EXACTLY-ZERO loadings (ibar, pi_us_gap, pibar_us, wt_H_real_gap
// below). This is structural, not a bug: anchors are forecast-out of the gap PV (ibar/pibar pass 1:1 into pv_i only),
// and US-side / wt_H states are terminal/disconnected nodes for the consumption real-side target. The explicit zeros
// are emitted by build_pv_var/regen_hpac so the frozen policy function stays self-documenting; do not hand-prune them.
h_pac_c_constant = -0.0000021291415379;
h_pac_c_var_c_hat_lag_1 = 0.0392553022712836;
h_pac_c_var_dln_pcom_lag_1 = 0.0000136348838592;
h_pac_c_var_i_gap_lag_1 = -0.0038948678458058;
h_pac_c_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_c_var_ibar_lag_1 = 0.0000000000000000;
h_pac_c_var_piQ_lag_1 = 0.0000005902629206;
h_pac_c_var_pi_au_gap_lag_1 = 0.0003911467217212;
h_pac_c_var_pi_m_lag_1 = -0.0000016098782748;
h_pac_c_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_c_var_pibar_au_lag_1 = 0.0000044262418149;
h_pac_c_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_c_var_tau_PAYG_gap_lag_1 = -0.0257301124415751;
h_pac_c_var_u_gap_lag_1 = -0.0256316964398229;
// c_hat doesn't load on wt_H_real_gap (=0); b_HtM enters ln_c_level directly
h_pac_c_var_wt_H_real_gap_lag_1 = 0.0000000000000000;
h_pac_c_var_yh_ratio_hat_lag_1 = 0.1111825843102160;
h_pac_c_var_yhat_nm_lag_1 = 0.0177667525920052;
h_pac_c_var_q_m_gap_lag_1 = 0.0031268889078496;
h_pac_c_var_yhat_nmk_gap_lag_1 = 0.0029064654300140;
h_pac_c_var_yhat_dw_gap_lag_1 = 0.0049547115574915;
h_pac_c_var_yhat_us_lag_1 = 0.0093463928010870;
a_ib_CIT = -0.011;
a_rKB_CIT = 0.02;   // W1: now UNUSED in realized rKB_hat (CIT flows via uc_k's alpha_CIT); retained for belief-aux consistency
a_rKB_uc = 60.0;    // W1+W2: business user-cost-gap loading; CALIBRATED (sweep, W2-active) so the combined HYBRID 100bp-eps_i trough lands ~-0.33% (modestly deeper than the -0.3032% pre-baseline, within the documented -0.32/-0.35 band). Value-add: investment now responds to credit spreads / US term premium (W6) / cash-rate (W2) / expected inv-price inflation. Regime-dependent first-round response accepted (production=HYBRID). max|eig| flat 1.086956 across the grid.
b2_ih = 0;
// === PAC ih block policy function (from aux/aux_housing_inv.mod) ===
h_pac_ih_constant = -0.0000052519863074;
h_pac_ih_var_dln_pcom_lag_1 = 0.0000642147044605;
h_pac_ih_var_i_gap_lag_1 = -0.0078023023383889;
h_pac_ih_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_ih_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ih_var_ih_hat_lag_1 = 0.1407036812560154;
h_pac_ih_var_piQ_lag_1 = 0.0000021085283990;
h_pac_ih_var_pi_au_gap_lag_1 = 0.0024746346087521;
h_pac_ih_var_pi_m_lag_1 = -0.0000079192564571;
h_pac_ih_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ih_var_pibar_au_lag_1 = 0.0000142139061500;
h_pac_ih_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ih_var_u_gap_lag_1 = 0.0000000000000000;
h_pac_ih_var_yhat_nm_lag_1 = 0.0676898381291430;
h_pac_ih_var_q_m_gap_lag_1 = 0.0123195620606777;
h_pac_ih_var_yhat_nmk_gap_lag_1 = 0.0129979515393771;
h_pac_ih_var_yhat_dw_gap_lag_1 = 0.0147165796829508;
h_pac_ih_var_yhat_us_lag_1 = 0.0217689339947684;
a_n_pop = 1;
b2_n = -0.0048;   // L2 OLS Δn lag 2 (exact depth-3 chi, wp1044)
b3_n =  0.0201;   // L2 OLS Δn lag 3 (exact depth-3 chi, wp1044)
b4_n =  0;        // wp1044 is depth-3; b4 stays zero
// === P3.4 non-mining PAC clone h-vectors (pQ_nm / ib_nm / n_nm) ===
h_pac_pQ_nm_constant = -0.0000308390645559;
h_pac_pQ_nm_var_dln_pcom_lag_1 = 0.0005308641091357;
h_pac_pQ_nm_var_i_gap_lag_1 = -0.0066016874335645;
h_pac_pQ_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_piQ_hat_lag_1 = 0.0333198755801295;
h_pac_pQ_nm_var_piQ_lag_1 = 0.0000155327156026;
h_pac_pQ_nm_var_pi_au_gap_lag_1 = 0.0198556480689981;
h_pac_pQ_nm_var_pi_m_lag_1 = -0.0000664037149711;
h_pac_pQ_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_pi_w_gap_lag_1 = 0.0535005700208446;
h_pac_pQ_nm_var_pibar_au_lag_1 = 0.0001002135026580;
h_pac_pQ_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_tau_GST_gap_lag_1 = 0.0144950238085219;
h_pac_pQ_nm_var_u_gap_lag_1 = -0.0121028511321891;
h_pac_pQ_nm_var_yhat_nm_lag_1 = 0.0094327366700258;
h_pac_pQ_nm_var_q_m_gap_lag_1 = 0.0000174562400433;
h_pac_pQ_nm_var_yhat_nmk_gap_lag_1 = 0.0000231150725570;
h_pac_pQ_nm_var_yhat_dw_gap_lag_1 = 0.0000148690433216;
h_pac_pQ_nm_var_yhat_us_lag_1 = 0.0027758091672646;
h_pac_ib_nm_constant = 0.0000052993582077;
h_pac_ib_nm_var_dln_pcom_lag_1 = -0.0000468147643552;
h_pac_ib_nm_var_i_gap_lag_1 = -0.0116155851487154;
h_pac_ib_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_ib_hat_lag_1 = 0.0236578056710401;
h_pac_ib_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_piQ_lag_1 = -0.0000017558996731;
h_pac_ib_nm_var_pi_au_gap_lag_1 = -0.0015355336927172;
h_pac_ib_nm_var_pi_m_lag_1 = 0.0000056379234512;
h_pac_ib_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_pibar_au_lag_1 = -0.0000123609969105;
h_pac_ib_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_rKB_hat_lag_1 = -0.0067812729066146;
h_pac_ib_nm_var_tau_CIT_gap_lag_1 = -0.0006340071725703;
h_pac_ib_nm_var_u_gap_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_yhat_nm_lag_1 = 0.0279464386761309;
h_pac_ib_nm_var_q_m_gap_lag_1 = -0.0002265185689622;
h_pac_ib_nm_var_yhat_nmk_gap_lag_1 = -0.0002100303906925;
h_pac_ib_nm_var_yhat_dw_gap_lag_1 = -0.0003414095317611;
h_pac_ib_nm_var_yhat_us_lag_1 = 0.0156513248814894;
h_pac_n_nm_constant = 0.0000024462477243;
h_pac_n_nm_var_dln_pcom_lag_1 = 0.0000415492050465;
h_pac_n_nm_var_dln_pop_bar_lag_1 = 0.6763675866995610;
h_pac_n_nm_var_i_gap_lag_1 = -0.0048811433931829;
h_pac_n_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_n_hat_lag_1 = 0.3032293551160008;
h_pac_n_nm_var_piQ_lag_1 = 0.0000004284232113;
h_pac_n_nm_var_pi_au_gap_lag_1 = 0.0050952573849215;
h_pac_n_nm_var_pi_m_lag_1 = -0.0000061602281329;
h_pac_n_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_pibar_au_lag_1 = 0.0000018178085627;
h_pac_n_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_u_gap_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_yhat_nm_lag_1 = 0.1558607991101122;
h_pac_n_nm_var_q_m_gap_lag_1 = 0.0000101485946304;
h_pac_n_nm_var_yhat_nmk_gap_lag_1 = -0.0000062238845466;
h_pac_n_nm_var_yhat_dw_gap_lag_1 = 0.0000225931931808;
h_pac_n_nm_var_yhat_us_lag_1 = 0.0152538984780073;
// sigma_nm sector-estimated (ABS 5206 DFD deflator): 0.545 (t=12.9, R^2=0.61)
// belief VAR => no h_pac_pQ_nm regen needed (SS-invariant: dln_ulc=pibar_au, dln_uc_k=0 at SS).
gamma_ulc_nm = 0.3543;   // (1-alpha_nm)*sigma_nm; non-mining ULC passthrough (DFD-deflated)
gamma_uck_nm = 0.1908;   // alpha_nm*sigma_nm; non-mining user-cost passthrough
sigma_nm = 0.545;        // CES substitution elasticity; loads user-cost target ib_hat (:1452)
delta = 0.1989;
lambda_q = 0.6959;
sigma_q = 0.0648;
lambda_qn = 0.10;   // UNUSED (replaced by the CORE accumulator rewrite); kept declared for refs.
rho_ynm = 0.30;   // AR persistence of non-mining output GAP; DECOUPLED from belief lambda_q by design. Mean-reverts to 0.
lambda_i = 0.9576;
// Fix-C (2026-06-23, GE/peer-persistence belief): the belief policy rate is now a MONOTONE AR(1) at rho=0.85
// (a1_i; a2_i=0 -> the b_i_gap_lag state is INERT, retained for optional AR(2) re-activation). PEER-CONSISTENT
// (MARTIN 0.7 / FR-BDF 0.93 range), RETIRING the lambda_i_belief=0.1 detune. The rate-PV is bounded by the
// (1-beta_uip) NORMALIZED pv_i_uip weight (build_pv_var), NOT by detuning; the term structure now responds
// (i_10y monetary +0.034, was ~0; i_10y std 0.26->0.65). PARTIAL repair (belief 0.85<live 0.9576). See
// research/TERM_STRUCTURE_BELIEF_REVERSAL_2026-06-23.md. lambda_i_belief kept defined (now UNUSED in the rate law).
a1_i = 0.85;             // belief rate persistence (MONOTONE AR(1), peer-consistent MARTIN/FR-BDF range; replaces the lambda_i_belief=0.1 detune)
a2_i = 0.0;              // INERT: AR(2) second-lag OFF. A reversal would KILL the long rate (it averages over the cycle); see research doc. Kept for optional future use.
beta_i_belief = 0.10;    // belief Taylor output response (ungated; replaces (1-lambda)*beta_i)
lambda_i_belief = 0.1;   // DEPRECATED by Fix-C (no longer in the b_i_gap law). Former comment retained for history: belief-VAR rate persistence (live rule lambda_i=0.9576). STRUCTURALLY FORCED, not ad-hoc (proven 2026-06-23, retire-detuning test, EXPECTATIONS_MCE_INVESTIGATION sec.10): raising it toward a defensible value (the RBA MARTIN lagged-rate coef 0.7) BLOWS UP the BACKWARD production regime -- VAR FX -1.36->-7.5, CPI/wage ~3x over nom_ok -- via the whole i->pv_i->FX->output->Taylor resonance. It is the ENTIRE rate-PV chain, not one leg (zeroing the FX UIP leg still leaves VAR FX -3.84), so it cannot be slope-tuned away without muting every rate channel (more ad-hoc, not less). The reference models escape this only because their FX is EXOGENOUS (ECB-MC wp3119) / they lack an "overly powerful real-rate channel" (ECB-(RE)BASE wp2965); AUSPAC's endogenous commodity-currency FX cannot, so lambda is the PARSIMONIOUS one-number device that buys the boundedness they get for free from structure. Forward MCE (REGIME=1) is IMMUNE (never uses the belief-VAR) but rejected as production (forecasting needs a backward model). The dual-lambda (belief 0.1 / live 0.9576) is a disclosed structural device, not a fudge.
// BC6 audit (2026-06-21): the b_pi_au_gap belief-Phillips literals, named. These are the FROZEN aux_consumption.mod
// vintage the h-vectors were generated under — they must equal aux_consumption.mod's Phillips coefficients, NOT the
// live CPI-block params (which can be re-estimated independently). gamma_oil_belief=0.03 DELIBERATELY != live gamma_oil=0.0
// (live dropped the wrong-signed direct-petrol term; the frozen companion keeps it). check_belief_sync.m guards this.
lambda_pi_belief = 0.2588;    // == live lambda_pi today (coincides)
kappa_pi_belief  = -0.0336;   // == live kappa_pi today (coincides)
alpha_pc_belief  = 0.0006;    // == live alpha_pc today (coincides)
beta_pc_m_belief = -0.0042;   // == live beta_pc_m today (coincides)
gamma_oil_belief = 0.03;      // != live gamma_oil (=0.0): genuine belief-vs-live divergence
alpha_i = 0.3001;
@#if STRONG_TAYLOR == 1
alpha_i_live = 1.04;     // Taylor-principle live inflation response (FR-BDF wp1044 Table 3.2.1)
@#else
alpha_i_live = alpha_i;  // default -> live rule bit-identical to production
@#endif
beta_i = 0.0837;
lambda_q_us = 0.8057;
lambda_pi_us = 0.6529;
kappa_pi_us = 0.0131;
lambda_ibar = 0.985;
lambda_pibar = 0.93;
omega_pibar = 0.30;   // W5: realized-inflation weight in the anchor's LR target (de-anchoring). Effective per-q realized loading = (1-lambda_pibar)*omega_pibar = 0.021. CALIBRATED small (AU expectations well-anchored; ECB-BASE eq71). Persistence lambda_pibar unchanged -> SS-exact, eig-band-safe.
lambda_pibar_us = 0.93;
i_ss = 1.0491;
pi_ss_au = 0.625;
pi_ss_us = 0.5;
lambda_dom = 0.399;
omega_pQ = 0.46;
alpha_k = 0.45;   // gross BGP capital-share anchor; INCONSISTENT with CES alpha_nm=0.35 (~94% gross-vs-net wedge, levels_ss.m WARNs); disclosed not unified.
// === Phase-0 balanced-growth trend rates (ll->dd conversion scaffold) ====================
// Units: PERCENT per quarter. Master Harrod-neutral g_y = g_tfp/(1-alpha_k) + g_pop.
g_tfp  = 0.22;
g_pop  = 0.35;
g_prod = g_tfp/(1-alpha_k);   // = 0.40
g_y    = g_prod + g_pop;      // = 0.75
// Phase-3 per-component expenditure de-drift params; each block flips ONLY its own at conversion.
g_c  = g_y; // BGP drift (REGIME=0 reporting; de-drifted in yhat_dom/iad)
// ★ 2026-06-18 BALANCED-GROWTH CONSTRAINT (user-directed): all real-aggregate LONG-RUN drifts pinned to the supply
// BGP g_y, so exports/imports/investment grow IN LINE with potential. The off-BGP ABS rates (exports 1.06, imports
// 1.351, mining 1.06, business-inv 1.052, ...) were the 1990-2025 China-boom finite-sample rates; treating them as the
// SS trend made the trade balance & NIIP/GDP TREND (the I(2) wall) — the boom is a TRANSITIONAL deviation, not the BGP.
// Each g_* is de-drifted (cancels its LT trend) => BIT-IDENTICAL for the gap dynamics; the win is a stationary external
// sector (trade-balance/GDP & NIIP/GDP bounded), which UNBLOCKS the live current account (C1/C2).
g_ib = g_y;     // BGP (was 1.052 ABS); business investment grows with potential (I/Y const). Bit-identical (additive).
g_ih = g_y;     // BGP (was 0.554 ABS); dwellings investment grows with potential. Bit-identical (additive).
g_world = g_y;  // BGP (was 1.06 ABS); world-demand / non-resource-export leg grows with supply BGP. Bit-identical.
g_x  = g_y;     // BGP (was 1.06): export blend = (1-w_x_res)*beta_x*g_world + w_x_res*g_qm = g_y (all legs at g_y).
g_m  = g_y;     // BGP (was 1.351 ABS); imports grow with potential demand (M/Y const). Bit-identical (additive).
g_g  = g_y;     // BGP (was 0.857 ABS); govt consumption+investment grow with potential. Bit-identical (additive).
// ========================================================================================
rho_tfp = 0.95;
rho_pcom = 0.3839;  // re-estimated jointly with the China leg (t=4.4). Synced into aux belief generators.
b_us_pcom = 0.2895; // US-activity leg (t=0.86 insig right-signed, controlled for China)
b_cn_pcom = 1.0014; // CHINA leg (t=3.2 SIGNIFICANT) — the world-demand driver
rho_cn    = 0.3650; // China IP-yoy gap leaf persistence (t=3.9, N=99)
// b4_x (commodity->export channel) RETIRED: superseded by dln_x_res = eta_xm*dln_Q_m.
// Wage Phillips: BK-constrained OLS at binding lambda_w+gamma_w<=0.95 (unconstrained sum=1.69 BK-fails).
// AU wages near-fully indexed to CPI (gamma_w~0.86), weak lag persistence (lambda_w~0.09), substantial slope.
lambda_w = 0.0872;   // constrained OLS on SA unemployment (§6.14)
gamma_w  = 0.8628;   // constrained OLS (§6.14)
kappa_w  = 24.5;   // Fix-C recalibration (was 125): belief pv_u_gap 5.1x larger at rho=0.85    // wage-Phillips slack slope, SLOPE-ON-PV (2026-06-23, route #3). OLS 0.3432/pp (t=-2.96) was estimated on the CONTEMPORANEOUS u_gap but the live eq applies it to pv_u_gap (a discounted-mean ~0.27x the contemporaneous gap), so the old 34.32 MUTED the wage Phillips ~3.6x. FR-BDF (wp736:2611-2615) estimates the slope ON the PV; the consistent value = 0.343/pp / (pv_u_gap/u_gap scale ~0.275) = 1.25/pp = 125 (fraction). Reproduces the AU OLS transmission; CPI -0.10->-0.30 p.a. (peer-mid, ECB-(RE)BASE/MARTIN). All 3 regimes PASS (nom_ok=1) + agree (companion~=forward at lambda=0.1). See EXPECTATIONS_MCE_INVESTIGATION sec.8.2.
okun_coeff = -0.13;
rho_ustar = 0.97;     // W3: trend-NAIRU deviation persistence (ESTIMATED HP-trend(au_urate) AR1=0.973; <1 keeps the state stationary). estimate_okun_nairu.m
kappa_unm = 0.65;     // W3: NAIRU->potential pass-through = 1-alpha_nm (labour share); higher NAIRU lowers potential growth
u_star_ss = 4.5;      // W3: report-only NAIRU level (RBA ~4.5pp; sample-mean HP-trend 6.0pp 1992-2024). u_star_gap is the DEVIATION (SS=0); this only sets nairu_rep's level
rho_lfp = 0.85;       // W4: participation-rate gap persistence (CALIBRATED; AU participation trend-dominated)
alpha_lfp_u = -0.15;  // W4: discouraged-worker feedback (u_gap up -> participation down); fraction-on-fraction. estimate_lfp_hours.m
rho_h = 0.70;         // W4: hours-per-worker gap persistence (CALIBRATED)
alpha_h_y = 0.50;     // W4: labour-hoarding accelerator (yhat_au up -> hours up; hours ~2-3x more cyclical than heads)
lambda_rw = 0.03;     // W8(b): wage-norm EC -- real-wage-growth-gap rw_gap(-1) dampens pi_w (dis-inflationary; FR-BDF wage norm)
rho_food  = 0.40;     // W8(c): food CPI own-lag (inertia; food=17% of headline -> Taylor). SS-invariant
prod_pub  = 0.0;      // W8(d): public-sector productivity growth ~ 0 (Baumol) in the govt deflator
alpha_tau = 0.05;     // W8(e): revenue-side automatic stabiliser -- tax-rate gaps load lagged yhat_au (OECD/ECB elasticity; RATE channel only until financing block live)
b_HtM_tr  = 0.05;     // W8(a): EXTRA MPC on the transfer-income gap (transfers have higher MPC than the average b_HtM=0.32; transfer-source differential channel)
rho_tr    = 0.50;     // W8(a): transfer real-income gap persistence
alpha_tr_u   = 0.30;  // W8(a): COUNTERcyclical transfers (u_gap up -> benefits up -> transfer income up)
alpha_tr_tau = -0.40; // W8(a): higher PAYG tax lowers net transfer income
alpha_s_rlong = 0.02; // W8(f): real LONG-rate UIP leg on s_gap (small; AU FX is short-rate/commodity dominated). Lagged, gap-form -> SS-neutral; zeroed if it breaches the eig band
rho_u_gap = 0.946;
beta_w = 0.98;
rho_n_star = 0.95;
omega_c = 0.369;
rho_c_star = 0.95;
kappa_inc = 1.0;     // D2-weight (2026-06-23): FR-BDF UNIT MPC out of permanent income (wp736 eq 59: c*=a0+PV(yH)+a1*rate, unit coef on PV(yH); eq 61 SR-PAC carries PV2(yH-ybar) unit). dln_c_star_bar = kappa_inc*d(pv_yh) is the differenced FR-BDF target; pv_yh (D1) = annuity PV(yH-ybar), so kappa_inc=1 imposes the theory target (was 0.05, a 20x muting). IMMATERIAL for IRFs: dln_c_star_bar->ln_C_star is WALLED OFF from yhat_au (yhat_dom reads dln_c=d(ln_c_level), the cyclical leg, not the trend) -> D1+this stay bit-identical on every gate IRF; the value only sets the reported consumption-trend's permanent-income response (now unit, FR-BDF-faithful).
beta_c = 0.95;
alpha_c_r = 0;   // real-rate Euler channel DEMOTED (ECB consumption has no direct real-rate term -> their MCE dampens). Was -0.95; the forward-summed amplifier is what made AUSPAC full MCE amplify.
omega_ib = 0.35;
b4_ib = -0.03;
rho_ib_star = 0.95;
kappa_wacc = 0.038;
delta_k = 0.0134;
omega_ih = 0.3;
b4_ih = 0;
// Tobin-Q house-price channel b_ph_ih*ph_gap(-1) ACTIVE: house prices DRIVE residential construction
// (FR-BDF wp1044 Eq 67). Monetary impulse transmits THROUGH house prices, so no separate direct user-cost
// term (would double-count). Makes ph_gap LIVE -> feeds dln_ih -> yhat_dom + dwelling capital dln_k_dw. Host-only.
b_ph_ih = 0.0778;  // Tobin-Q elasticity, PRICE-TO-COST regressor, jointly estimated with c_eg (t=0.62 right-signed verbatim)
c_eg    = 0.5481;  // adaptive expected-capital-gains loading on dln_ph(-1) (t=2.53 SIGNIFICANT; brackets ECB-MC 0.4)
rho_ih_star = 0.95;
kappa_mort = 0.048;
rho_L = 0.9;
kappa_10 = 0.97;
tp_ss = 0.3;       // term premium SS (calibrated; AU mean spread ~0.125q noted for future recal)
rho_tp = 0.8807;   // AR(1) of (au_i10/4 - au_irate), N=127, t=22, R2=0.79
beta1_tp = 1.0;    // W6-D1 domestic cyclical TP loading on yhat_au(-1), NATIVE FRACTION units (=>~1bp/q TP per 1% gap; stabilising +; sign-checked, halve-then-zero if it resonates)
beta2_tp = 0.30;   // W6-D2 US->AU term-premium pass-through (ADOPTED; AU 10Y tracks UST; estimate_term_premium.m)
rho_ustp = 0.90;   // W6-D2 US 10Y term-premium gap AR(1) (CALIBRATED; FRED ACMTP10 unreachable, ACM TP AR(1)~0.85-0.95)
rho_wacc = 0.9;
spread_ss = 0.5;
w_COE = 0.5;
w_LB_firms = 0.3;
w_BBB = 0.2;
rho_COE = 0.92;
rho_LB_firms = 0.7997;  // A-rated corporate spread persistence (RBA F3 10y A - govt, t=11.4)
rho_BBB = 0.7611;  // BBB corporate spread persistence (RBA F3 10y BBB - govt, t=10.2). kappa_spread_BBB kept calibrated.
s_COE_ss = 0.8;
s_LB_firms_ss = 0.25;
s_BBB_ss = 0.05;
// W1/W2: uc_k_ss is assigned AFTER omega_coe/omega_lb/omega_bbb (a few lines below) because it depends on them (Dynare evaluates param assignments top-to-bottom).
rho_s = 0.775;
// s_gap FX re-spec: split the legacy single alpha_s into a UIP leg and a relative-inflation/PPP leg.
// Both terms are gaps (=0 at SS) -> SS-preserving; pv_i_uip belief literal unchanged -> no belief regen.
alpha_s_uip = 0.0185;  // Fix-C recalibration (was 0.075): normalized FX pv_i_uip 2.9x larger at rho=0.85  // UIP / interest-rate-differential FX strength. 2026-06-23: HALVED 0.15->0.075 (FX-cooling, §9.10/§9.11). The old 0.15 was the REGIME-SHARED-COEFFICIENT over-calibration (cf. kappa_w-on-pv_u_gap, D6 FX legs): calibrated against the tame VAR belief pv_i_uip (lambda=0.1) but applied to the LARGE MCE forward pv_i_uip jumper -> MCE FX over-amplified (-3.05). The AU FX is also 4.2x too volatile (check_moments) and empirical UIP is weak (Fama puzzle). At 0.075: production VAR FX -1.44->-1.36 (NEGLIGIBLE, still in the empirical band -- the VAR FX is PPP/persistence-driven, ~insensitive to alpha_s_uip), MCE FX -3.05->-1.85 (MCE/VAR yhat 1.24->1.11, MCE no longer over-amplifies), FX vol 4.2x->2.9x. All 3 regimes PASS nom_ok=1.
alpha_s_pi  = 0.05;   // relative-inflation (PPP) loading; ratified value (raising it FLIPS the commodity-currency sign at ~0.10)
beta_uip = 0.92;
// commodity-currency term: AUD appreciates with WORLD commodity prices (DSGE RER ~1.4% on a 10% boom).
// Estimated on the world-USD GRCPAIUSD (the A$ index embeds the FX, spurious negative). Enters s_gap with a
// MINUS (s_gap up=DEPRECIATION): commodity boom -> pcom_gap>0 -> AUD appreciation -> cheaper imports/disinflation.
// Re-conditioned 0.003->0.0012->0.0003 each time another leg (UIP, then honest CPI) reduced the offsetting
// monetary-reaction appreciation; 0.0003 holds the ratified TOTAL -5.414% @Q4 for a 10% boom.
// SCOPE/DISCLOSURE: fixes the structural double-counting only; the ABSOLUTE -5.4% (~1.9x paper hybrid, ~3.8x
// DSGE ~1.4%) is the OPEN §4.2 units/scale + commodity-magnitude calibration item (deferred, needs ratification).
beta_s_tot = 0.0003;
// net-foreign-assets / external-position REPORTING block. nfa_reval = FX valuation loading on the NFA stock
// (~+45% of GDP net foreign currency exposure, RBA-measured); MEASURED accounting quantity, not fitted (lacks
// ABS 5352 for OLS). Whole NFA block REPORTING-ONLY (feeds nothing live) -> zero IRF, BK-safe.
nfa_reval = 0.45;
theta_nfa = 0.05;     // W9 Stage B: stock-EC on NIIP/GDP -> nfa_gdp root 1.0->0.95 (stationary, BK-IMPROVING; half-life ~14q). Calibrated to complete reversion within the 200q gate window (theta=0.02 left it still drifting at Q200). REPORT-ONLY block stays kappa_nfa=0.
nfa_gdp_ss = 0.0;     // W9: NIIP/GDP gap reverts to 0 (gap form)
// D2 (2026-06-19): FX COMPETITIVENESS stabiliser. -alpha_s_nfa*nfa_gdp(-1) on s_gap = the ECB DE_NFAN competitiveness loop
// AUSPAC's report-only external block lacked (worse NFA -> weaker AUD -> stronger exports via gamma_x>0 -> trade balance ->
// NFA recovers). Sign: nfa_gdp<0 -> -alpha_s_nfa*(neg)=+ -> s_gap UP = AUD depreciation. UNIDENTIFIED on AU data (like
// gamma_x) -> CALIBRATED small (FEER / external-sustainability anchor; same fraction class as beta_s_tot=0.0003, << the
// dominant alpha_s_uip=0.15). NB this is a small, faithful, reversion-neutral leg on the ALREADY-CONVERGING nfa_gdp block
// (tail-drift 0.0007); it does NOT "cure" the unbuilt actual-CA +1136%/+499% blow-up (a separate nominal-P·Q item). D2a INERT=0.
alpha_s_nfa = 0.002;  // D2b ON: small FEER-anchored competitiveness elasticity (NFA up -> AUD appreciates -> exports down
                      // -> tb falls -> NFA reverts = stabilising negative feedback). Fraction class (cf. beta_s_tot=0.0003),
                      // << alpha_s_uip=0.15. CALIBRATED (unidentified on AU, like gamma_x). Reversion-neutral; verified gates.
// FX-bearing levels pcm_f_level/e_level are random walks (single unit root each, BK-tolerated, cf. ln_P_star:1665),
// driven only by eps_pcm_f/eps_e_perm (orthogonal to eps_i) so the permanent FX channel is Q200-neutral under eps_i.
// --- Trade quantity coefficients (re-estimated on SA data §6.13 2026-05-30) ---
// Exports OLS: N=121, R²=0.20. One-step ECM on ABS 5206 exports vol (SA) + FRED yhat_us + RBA F11 TWI gap + I02 dln_pcom.
// §6.13 BUG FIX: prior estimation used the ABS Trend (Henderson-smoothed) series whose mechanical AR(1)=0.74
// drove an 11Q IRF oscillation. Re-estimated SA: b1_x=0.092 (insig), b0_x=0.363, naturally damped, no constraint.
b0_x   =  0.3632;   // SA-OLS cyclical reversion speed (t=-4.4). The genuine US-GDP LR coint speed (0.051, resid AR
                    // 0.93) is TOO SLOW: couples the export gap to a near-unit-root mode (|eig|=0.993) -> wrong-signed
                    // monetary IRF (+0.24%@Q21). So keep the stable cyclical speed. estimate_trade_exports_dl.m
b1_x   =  0.0923;   // dln_x AR(1) (SA OLS, insig)
b2_x   =  0.0220;   // yhat_us contemp (insig; wp1044 0.25)
b3_x   =  0.10;     // D2c (2026-06-19): SR export-vs-FX response IMPOSED to the wp1044 theory value (+0.10), like the sibling
                    // export params gamma_x/b2_x/beta_x (all wp1044). The AU SA-OLS estimate -0.3610 was WRONG-SIGNED + insig,
                    // and (diag_b3x_sweep.m) caused TWO genuine sign bugs: (1) depreciation (s_gap+3%) made exports FALL -1.19%
                    // (should rise — fixed to +1.15%); (2) a commodity-price boom CONTRACTED GDP -0.027% (should expand — fixed to
                    // +0.054%); it also INFLATED the nfa_gdp monetary response 4-5x (+6.61% -> a sensible -1.14%, the standard
                    // tightening->appreciation->trade-deficit->NFA-down sign). The wrong sign was MUTING monetary transmission
                    // (the project's de-muting pattern): production REGIME=0 -0.2568%->-0.2718% (modest, TOWARD the -0.36% paper
                    // target); HYBRID -0.30%->-0.43% (the forward FX jumper ~7x larger). CONSERVATIVE ALTERNATIVE b3_x=0 (zero the
                    // insig term, LR competitiveness via gamma_x): fixes both signs too, HYBRID -0.40%, nfa +1.42% — dial back to 0
                    // if the SR competitiveness kick is unwanted. See WEALTH_CONSUMPTION_DEFERRED_C3_D2_D3_D5_SCOPING §D2.
// FULL dl MIGRATION: AU exports cointegrate to the trading-partner demand LEVEL (US real GDP, FRED GDPC1) with
// THEORY UNIT elasticity (EG coint, EC term z(-1) t=-2.02), so beta_x=1.0 is DATA-CONFIRMED. Kept the SA cyclical
// speed (the genuine LR speed b0_x=0.051 is too slow, flips the IRF wrong-signed); the foreign-demand trend is
// IRF-neutral in deviation form (balanced-growth SS). gamma_x unidentifiable in AU -> calibrated 0.4.
beta_x =  1.0;      // dl: THEORY unit foreign-demand elasticity IMPOSED (was 1.2 wp1044)
// export-capacity channel into MARKET potential: a permanent world-demand shift (ln_wdr) must raise market
// POTENTIAL (else a permanent gap). Pure-accounting value 0.0766; GE fixed point (raising ln_QN_nm induces
// investment demand) gives the zero-drift kappa_xq=0.1125. ln_wdr is MP-exogenous => ZERO under eps_i => monetary
// bit-identical.
kappa_xq = 0.1125;
// commodity-income ABSORPTION channel into the MARKET residual gap: a commodity boom raises mining capacity
// ln_QN_m -> SUSTAINABLE (ToT-funded) absorption, not a cyclical gap. ln_QN_m is MP-exogenous => monetary
// bit-identical. ln_QN_m/100 = percent->fraction; ln_QN_m SS=0 preserves yhat_nm_resid SS=0.
kappa_mqc = 0.0;   // RETIRED. Was 5.5 (cancelling a spurious surge); the x100 mining-capacity inflation is now fixed at source, so there is no surge to absorb.
// commodity-absorption SMOOTHING: qn_m_abs = rho_abs*qn_m_abs(-1)+(1-rho_abs)*ln_QN_m. mean lag ~9q; MP-exogenous.
rho_abs = 0.90;
// DEMAND-POTENTIAL COINTEGRATION: dln_Q_nm_dem -= theta_dem*yhat_nm_resid(-1) error-corrects demand to the
// (absorption-adjusted) potential so the residual cointegrates under PERMANENT trend shocks too -> properly
// stationary realized gap (was near-unit-root AR 0.9975 from the trend-shock leak). SS-safe (yhat_nm_resid SS=0).
theta_dem = 0.05;
// GDP-E reconciliation EC speed: ln_Q_E error-corrects to ln_Q so the GDP-E-vs-GDP-P sd_gap is STATIONARY/bounded
// (not an I(1) drift). REPORT-ONLY (feeds only yhat_E/sd_gap) -> live IRFs bit-identical.
theta_E = 0.10;
gamma_x =  0.4;     // calibrated (wp1044): AU can't identify RER elasticity (US-GDP-coint -23.8 wrong-signed)
// Imports OLS: N=103, R²=0.64 (non-energy block, 95% of imports)
b0_m   =  0.1580;   // ECM speed (AU OLS; wp1044 0.06) — kept for legacy uses
b1_m   =  0.7427;   // AR(1) (AU OLS; wp1044 0.23)
b2_m   =  0.3591;   // unused in current model (energy/non-energy split)
b3_m   = -0.08;     // unused in current model
rho_pc = 0.67;
omega_pc     = 0.2162; // import content of HFCE (V3 mechanical CPI weight). GROUNDED in ABS 5209 I-O tables
                       // (data/io_tables_australia.xlsx): total (direct+indirect) import content of household
                       // final consumption at BASIC prices = direct imported HFCE (Table 3) + indirect imports
                       // (Table 17 P6 imports, total-requirements basis) / HFCE basic. Two methods agree to 4dp;
                       // reproduces economy-wide imports to 0.2%. Direct-only = 0.142. (Was 0.23, FR-BDF eq79 borrow.)
// V3 LEVEL-2 domestic-leg concordance (2026-06-21): the domestic core-CPI price is a CONSUMPTION-weighted blend
// of the non-mining-MARKET VA inflation (pQ_level_nm diff) and the non-market-PUBLIC price inflation (pi_g),
// NOT the VA-weighted ex-mining aggregate piQ_dom (which mis-weighted by VA share AND double-counted dwelling vs
// the separate CPI rent leg). Weights = ABS 5209 I-O composition of CORE HFCE (ex food/energy/rent), VA-embodied
// basis (data/decompose_hfce_domestic.py): non-mining-market 84.84%, non-market-public 15.16% (renorm to 1;
// ag/mining residual ~3% folded to market). Direct-domestic cross-check 81/19. Sums to 1; SS-exact (all legs=pi_ss_au).
w_c_nm_core  = 0.8484;  // core-consumption weight on non-mining-MARKET VA inflation (ABS I-O HFCE concordance)
w_c_nmk_core = 0.1516;  // core-consumption weight on non-market-PUBLIC price pi_g (health/edu/pubadmin private HFCE)
// --- Other deflator OLS (Phase L2 2026-05-28; N=139, AU sample) ---
rho_pib   =  0.4742;   // AU OLS (was 0.70)
alpha_pib = -0.0861;   // AU OLS, insig + wrong-signed (was 0.19)
beta_pib_m = 0.0971;   // AU OLS (was 0.12)
b_ECM_pib  = 0.07;     // wp1044 (no AU p*_IB regressor)
omega_pib  = 0.678;    // domestic-VA weight in the business-inv ECM target p_IB_star. GROUNDED in ABS 5209 I-O:
                       // business-investment import content = 0.322 (data/decompose_finaldemand_domestic.py;
                       // most import-intensive final-demand category — imported machinery/equipment) => VA weight
                       // 1-0.322. Kept as a slow ECM (NOT mechanized like pi_c): no policy-rule role + high import
                       // content => mechanizing would be the most FX-volatile deflator (see EXPENDITURE_DEFLATOR_MAPPING_SCOPING).
                       // (Was 0.72, wp1044 borrow.)
rho_pih   =  0.3663;   // AU OLS (was 0.49)
alpha_pih = -0.0554;   // AU OLS, insig (was 0.40)
beta_pih_m = -0.0194;  // AU OLS, insig (was 0.08)
// housing-inv deflator ECM now AU-estimated (ABS 5206 IPD two-step EG, T=184): omega_pih jumps 0.17->0.96
// (dwelling deflator tracks the GDP deflator ~1:1, dwellings domestically produced). Reporting-only -> bit-identical.
b_ECM_pih  = 0.0080;   // housing-inv deflator EC speed (two-step EG, t=1.38 weak; was wp1044 0.07)
omega_pih  = 0.9626;   // VA-price share of p_IH_star target (t=107; was wp1044 0.17)
rho_px    =  0.0430;   // AU OLS, insig (was 0.21)
alpha_px  = -0.0333;   // AU OLS, insig + wrong-signed (was 0.20)
beta_px   = -0.2439;   // RETIRED — FX now enters via p_oil_aud_level in the ECM target; kept declared
alpha_pcom = 0.5843;   // RETIRED — replaced by b_sr_px on d(p_oil_aud_level); kept declared
// P-E export deflator: two-step EG ECM. AU is a commodity price-taker -> "competitors' price in AUD" is the world
// commodity in AUD (p_oil_aud_level = world-USD commodity + e_level). LR target weights AU est (w_va=0.25, w_com=0.52).
w_px_va   =  0.32;     // VA-price weight in export LR target; (1-w_px_va) on commodity-in-AUD
b_sr_px   =  0.5565;   // short-run pass-through on d(p_oil_aud_level) (t=27, incl FX)
b_ECM_px  =  0.0347;   // ECM speed (t=-1.5 borderline)
// P-F VA-price <-> real-RER closure: non-mining VA price error-corrects toward pcm_aud_level (real RER pins the
// VA-price LEVEL in the LR). BACKWARD ECM (both lags) -> no contemporaneous feedback, bypasses the belief VAR, no regen.
theta_rer =  0.0067;   // AU est two-step EG, t=5.0; small (low FX pass-through on domestic VA)
// pi_m OLS R²=0.34: beta_pm_com (OLS 0.2207) assigned at line ~818 (single canonical assignment)
kappa_spread_LB  = -0.05;   // DEPRECATED (output-gap proxy, AU wrong-signed); superseded by kappa_lev_* below
kappa_spread_BBB = -0.03;   // DEPRECATED — see leverage-based accelerator
// NFC financial accelerator — AU-estimated from RBA D2 business credit + F3 spreads (estimate_nfc_accelerator.m)
kappa_lev_LB     = 0.0115;  // A-rated spread response to leverage gap (t=3.2, RIGHT-signed)
kappa_lev_BBB    = 0.0191;  // BBB spread response to leverage gap (t=3.0)
rho_lev          = 0.9340;  // business-credit leverage-gap persistence (t=31)
alpha_lev_y      = 0.4971;  // leverage gap responds to output gap (t=2.1) — closes the accelerator loop
// P-G govt deflator (FR-BDF Eq 92, mechanical): pi_g = 0.54*(pi_w-dln_prod) + 0.46*pibar_au, no AR. FR-BDF calibrates this.
rho_pg    =  0.0;      // no AR (FR-BDF Eq 92; AU OLS had -0.4711)
alpha_pg  =  0.54;     // public-sector wage share (FR-BDF)
// FISCAL EC COEFFICIENTS — CALIBRATED (data-rejected as behavioural; G is a trending policy process, no cointegration).
rho_g = 0.85;  // d(ln_G) AR — calibrated
phi_g = -0.1;  // countercyclical response to yhat_au — calibrated automatic-stabiliser
b0_g = 0.05;   // govt level-EC speed to g_hat(=potential); kills the eps_g permanent demand drift. SS-neutral. Calibrated reduced-form debt-stabiliser.
w_c = 0.55;
w_ib = 0.13;
w_ih = 0.06;
w_g = 0.24;    // TOTAL government demand weight (= w_gc + w_gi)
// GOVT CONSUMPTION/INVESTMENT SPLIT (Stage 2): GFCE + public GFCF, keeping C+Ib+Ih+G+X−M=1 exact.
w_gc = 0.20;   // govt CONSUMPTION (GFCE) expenditure weight
w_gi = 0.04;   // govt INVESTMENT (general-government GFCF) expenditure weight
rho_ig = 0.85; // govt investment growth AR — CALIBRATED
b_ig = 0.05;   // govt investment level-EC speed to g_hat(=potential) — CALIBRATED reduced-form (mirror b0_g)
w_x = 0.25;
w_m = 0.23;
// F2 market-VA-content coefficients (data/io_bridge_coefficients.csv; non-market AND agriculture carved out of non-mining).
// Closure: Sum w_i*m_i = 0.5948.
// ★ COMMENT-TRAP: this closure (Sum w_i*m_i ~= w_qn_nm) is LOAD-BEARING for the GDP-P=GDP-E reconciliation. If io_bridge
// is RE-ESTIMATED, RE-PIN w_qn_nm (or re-derive these m_i) so the two stay close, else yhat_nm_resid acquires a non-zero
// response under PERMANENT trend shocks (transitory headline IRFs still revert via theta_dem). Net wedge +0.012 immaterial.
m_c  = 0.535742;   // market-EX-AGRICULTURE VA content
m_ib = 0.670678;
m_ih = 0.670678;
m_g  = 0.299821;   // I-O MARKET (non-mining-market ex-ag) VA content of govt. Distinct from w_nm_g=0.5817 (non-market content).
m_x  = 0.343808;   // total-export basis (resource + ag exports excluded)
m_xnr = 0.533312;
sigma_ces = 0.5366;
// FIVE-way GVA potential-output partition (chain-volume FY2022-23, data/market_sector_gva_splits.csv; sum to 1.0).
// Dwellings is a separate statistical-trend branch; non-market = public admin + education + health.
//   mining / non-mining-market / non-market-public / dwellings / agriculture
//     = 0.1180 / 0.5830 / 0.1849 / 0.0928 / 0.0213
w_qn_m   = 0.1180;   // mining (supply block)
w_qn_nm  = 0.5830;   // non-mining market EX-AGRICULTURE (CES + FOC + PAC core)
w_qn_nmk = 0.1849;   // non-market public services (pubadm + edu + health)
w_qn_dw  = 0.0928;   // ownership of dwellings (separate statistical trend)
// MINING supply block (data/pac_blocks/estimate_mining_supply.py):
rho_qm      = 0.6352;   // mining utilisation-gap AR persistence (t=9.3)
psi_qm_wd   = 0.1987;   // QUANTITY world-demand rationing leg yhat_us(-1) -> q_m_gap (t=2.21)
psi_qm      = 0.0;      // mining utilisation response to commodity PRICE -> ZERO: mining is supply/capacity-constrained;
                        // commodity channel runs ONLY through investment -> capacity -> output (the correct supply route).
rho_pcomgap = 0.745;    // commodity-price (terms-of-trade) gap persistence — ESTIMATED (95% band [0.695,0.785], corr 0.74)
// MINING-investment ECM (estimate_mining_investment_ecm.py): restricted ECM, model-consistent comgap accumulator, pp units.
// theta_ibm reparameterized through the rent share:
s_rent_m     = 0.50;    // resource-rent share of mining GOS accruing to the FIXED factor (calibrated; PEER-B range 0.42-0.59)
theta_ibm_cf = 1.9898;  // mining-investment target loading on the QUASI-RENT cash-flow gap (= theta 0.9949 / (1-s_rent_m))
sigma_ibm   = 0.0;      // mining-investment domestic-rate sensitivity: DROPPED (insig t=0.92, wrong-signed; rate-insensitive)
b0_ibm      = 0.1269;   // mining-investment ECM speed (=-a3, t=-2.51)
b1_ibm      = 0.0742;   // mining-investment growth persistence (insig verbatim)
b3_ibm      = 0.0986;   // mining-investment response to dln_pcom (insig verbatim)
delta_k_m   = 0.0154;   // mining depreciation (PIM ~6%/yr)
kappa_qk_m  = 0.51;     // mining capacity OUTPUT ELASTICITY w.r.t. reproducible capital (PEER-A CRS-CES capital share;
                        // estimated kK=0.514, net-of-rent PEER-B range 0.42-0.59).
// PUBLIC-CAPITAL -> public-services CAPACITY. dln(I_g) ~= dln(G); at cost (output==COE+CFC) so capital COST SHARE is the
// output elasticity (no public user-cost FOC). ABS 5204 public-services industries, estimate_public_capital.m, 2021-25:
delta_k_g   = 0.01229;  // public-services capital depreciation = CFC/K (~4.9%/yr)
kappa_qk_g  = 0.1079;   // public-capital output elasticity = capital cost share CFC/(COE+CFC)
// Mining distributed TIME-TO-BUILD (estimate_mining_ttb.m): w_ttbJ = weight on dln_k_m(-J), Sum_j=4..16 = 1 exactly
// (timing-only; kappa_qk_m unchanged). Mean lag 7.8q. BK-trivial (lags of a predetermined state).
w_ttb4      = 0.155344;
w_ttb5      = 0.147789;
w_ttb6      = 0.130844;
w_ttb7      = 0.112481;
w_ttb8      = 0.095147;
w_ttb9      = 0.079667;
w_ttb10     = 0.066238;
w_ttb11     = 0.054789;
w_ttb12     = 0.045141;
w_ttb13     = 0.037077;
w_ttb14     = 0.030377;
w_ttb15     = 0.024836;
w_ttb16     = 0.020270;
// Non-mining CES + capital/export/import shares:
alpha_nm    = 0.35;     // non-mining-market CES capital share (ces_2026_calibration_nm.mat)
w_k_m       = 0.247;    // mining share of MARKET capital, FY2022-23; B1-residual weight
eta_xm      = 1.0;      // resource-export volume / mining-VA volume growth elasticity. REPORTING-ONLY (feeds only the
                        // dln_x_nonres reporting decomposition; no IRF/real-economy impact).
w_x_res     = 0.513;    // resource (mining) share of total exports by gross value
b_xres      = 0.0;      // RER (s_gap) elasticity of resource exports — calibrated 0 (aggregate RER elasticity insig)
omega_m_imp = 0.174;    // import content of mining capex (I-O investment import content ~0.16-0.18)
w_ib_m      = 0.21;     // mining share of business investment FLOW, CVM (ABS 5204 T64). Distinct from w_k_m=0.247 STOCK.
// Sector composites (aggregate factor-demand blocks retired into clone+mining composites):
w_pq_nm     = 0.6022;   // non-mining-market weight in composite VA-price level
w_pq_m      = 0.1166;   // mining weight in composite VA-price level
w_ib_nm     = 0.79;     // non-mining share of business investment (=1-w_ib_m)
share_n_nm  = 0.98;     // non-mining-market share of employment (additive carve-out: effective clone weight is 0.73 once
                        // non-market public is split out; three-way composite still sums to 1.0).
share_n_m   = 0.02;     // mining share of employment
share_n_ag  = 0.026;    // AGRICULTURE (forestry & fishing, ANZSIC A) share of TOTAL employment — CALIBRATED v1. Exceeds
                        // VA share w_qn_ag=0.0213 (labour-intensive). Additive carve-out off the market clone slice.
share_n_nmk = 0.31;     // non-market public (O+P+Q) share of TOTAL employment (ABS Labour Account persons, latest ~31%;
                        // PERSONS share, much larger than VA share w_qn_nmk=0.185). NOT IRF-neutral: ln_N_nmk feeds u_gap.
// PHASE 2 couplings (data/pac_blocks workflow estimates):
lambda_toti = 0.0;      // ToT income effect on consumption: ZERO (channel absent; re-est -0.0047 t=-0.50, statistically
                        // zero, and a persistent gap in a growth eq drifts the level — phantom-IRF hazard). PEER-A agrees.
n_q_m       = 0.2414;   // mining employment elasticity to mining VA (AU OLS, t=2.07; joint with a3_nem). Reporting-only
                        // branch -> ln_n_level at share_n_m=0.02, no PAC, near-zero IRF.
a3_nem      = 0.1762;   // PEER-A NEMIN short-run investment-rate accelerator on Delta log(I/K) (t=+6.02). Backward leaf,
                        // no forward jumper (n_exp stays 5, no h_pac regen). Long-run MPL=w/p FOC stays BLOCKED.
n_q_nmk     = 0.2538;   // non-market public (O+P+Q) employment elasticity to non-market VA (AU OLS, t=2.93). PEER-A Leontief
                        // unit-elastic prior REJECTED as a short-run quarterly object (public hiring budget-driven/smooth).
alpha_pQm   = 1.2194;   // contemporaneous AUD-ICP pass-through (t=20.9; >1 = bulk-vs-broad-index composition)
alpha_pQm1  = -0.0265;  // 1-quarter contract lag (t=-0.22 verbatim ~0)
rho_pQm     = 0.2226;   // mining VA-deflator persistence (t=2.9; LR pass-through 1.53)
// --- dwellings quasi-industry (Milestone-A / D1) — AU OLS, estimate_dwelling_supply.py ---
delta_h     = 0.00718;  // dwelling depreciation (quarterly; ABS 5204 PIM 2.84%/yr)
kappa_qh    = 0.95;     // ownership-of-dwellings VA elasticity to dwelling capital (t=6.7 ~1; PEER-A cre=xrcre*kdw)
rho_pdw     = 0.6848;   // rent-deflator persistence GIVEN the wage regressor (t=11.2)
phi_w_pdw   = 0.0967;   // contemporaneous pi_w_gap -> rent inflation pass-through (t=3.3)
w_cpi_rent  = 0.065;    // CPI rent basket weight (ABS 6401 ~6-7%; calibrated)
rho_dw      = 0.945;    // dwelling-services utilisation-gap persistence (AU OLS, t=25.6)
psi_dw      = 0.0;      // FALLBACK 0: decouples realized dwelling gap from ph_gap so realized==belief (breaks the near-
                        // unit-root ph_gap(0.98)->yhat_dw_gap(0.945) chain — the Q200 non-reversion hazard).
beta_dw_c   = 0.0530;   // CONSUMPTION->dwellings demand link (estimated, t=2.9, lagged rental-market adjustment). REALIZED
                        // gap only; belief stays pure AR(1) -> NO h_pac regen.
rho_nmk     = 0.2134;   // non-market gap persistence (AU OLS, t=2.5)
// AGRICULTURE (farm) quasi-industry — PEER-A approach (GAG = GAGU + GRAIN). estimate_farm_gap.m (ABS 5206 CVM SA).
w_qn_ag     = 0.0213;   // ag+forestry+fishing VA share of GVA (carved from w_qn_nm; nominal I-O cross-check 0.0217)
// dd-GATEWAY A1: SECTOR-POTENTIAL trends. AU grew two-speed (mining boom / non-mining lag), GDP at trend. Aggregate
// dln_y_star is held EXACTLY at g_y by the g_qnm offset (GDP potential bit-identical). Closes the export resource seam.
g_qm  = g_y;     // BGP (was 1.06 ABS): mining-capacity/resource-export potential grows with supply BGP (user-directed balanced growth). g_qnm below then auto-resolves to g_y (the VA-weighted offset). Live intercept :2486 + de-drift :2595 + SS :3917.
g_qnm = (g_y - w_qn_m*g_qm - (w_qn_nmk + w_qn_dw + w_qn_ag)*g_y) / w_qn_nm;   // non-mining-mkt potential, OFFSET so VA-weighted dln_y_star stays EXACTLY g_y. With g_qm=g_y (BGP) and Sum(w)=1 this resolves to g_qnm = g_y = 0.75 EXACTLY (all 5 sector potentials share the single BGP rate). Live intercept :2509 + de-drift :2597 + SS :3918.
rho_ag      = 0.6766;   // farm-VA gap AR(1) persistence (t=11.0) = PEER-A GRAIN distributed-lag (rainfall) effect.
n_q_ag      = 0.25;     // farm Leontief employment loading (CALIBRATED v1; bumper harvest raises yield not headcount)
// INTERNATIONAL-EDUCATION channel: the only genuinely market+cyclical slice of the otherwise-acyclical non-market block
// (~$40bn export, ~8% of nmk VA; COVID halved it). Loads yhat_nmk_gap on the foreign-demand gap yhat_us. Fills the
// education-export VA that io_bridge m_x carves out. MONETARY BIT-IDENTICAL (yhat_us exogenous to AU MP). CALIBRATED.
beta_nmk_xed = 0.08;
// CONSUMPTION -> NON-MARKET demand channel (demand-side mirror): routes the discretionary private health/education slice
// of consumption (carved out of m_c) to nmk via yhat_nm_resid(-1). CALIBRATED SMALL, bounded by the acyclical evidence
// (own beta_nmk=-0.045 insig + literature cap). Makes the monetary IRF slightly deeper (economically-correct).
beta_nmk_c = 0.12;
// INVENTORIES / stockbuilding (ECB-MC transfer B1): iv_gap = cyclical changes-in-inventories/GDP rate (pp), AR(1) with a
// weak procyclical accelerator (estimate_inventories_ecm.py). Wired REPORT-ONLY into yhat_E/sd_gap (live IRFs bit-identical).
rho_iv      = 0.3278;   // inventory-rate gap persistence (AU OLS, t=4.68)
psi_iv      = 0.1978;   // inventory STOCK accelerator: stock-gap response to the output gap (AU OLS stock-EC, t=7.58, estimate_inventories_stock_ec.m). Was 0.0228 (the FLOW-form accelerator, insig t=0.78) — the stock-EC reveals a strong, significant accelerator the flow form missed.
lambda_iv   = 0.2553;   // §3c IRF-MOVING: inventory STOCK-EC reversion speed (ECB DE_SIVR form). ESTIMATED on the ABS 5206 inventory STOCK/GDP gap (cumsum of changes-in-inv = the model identity iv_gap=Δiv_stock; estimate_inventories_stock_ec.m: phi=0.745 t=20.9, R2=0.79, half-life 2.4q). Was a calibrated 0.20 placeholder. (rho_iv, the old FLOW-AR persistence, is superseded by this stock-EC.)
w_nm_g      = 0.581727; // G->non-market routing share = NON-MARKET (public-services excl dwellings) VA content of G
                        // (io_bridge_coefficients.csv). ★ COMMENT-TRAP: keep SYNCED with io_bridge; HARD CONSTRAINT
                        // w_nm_g*w_g <= w_qn_nmk (govt own-production VA is a subset of the non-market industry).
theta_g_nmk = w_nm_g * w_gc / w_qn_nmk;   // own-production G -> non-market VA growth loading (=0.7551); GDP-P contribution
                                         // w_qn_nmk*theta = w_nm_g*w_g (=0.1396) exactly.
dep_m       = 0.0;      // resource-depletion scenario wedge on mining capacity growth (%/q; default 0)
chi_cit_gdp = 0.011;    // company-tax resource windfall, pp-of-GDP per pp commodity gap (0.24 elasticity x CIT/GDP ~4.5%; ESTIMATED, t=3.8)
chi_roy_gdp = 0.009;    // royalty windfall, pp-of-GDP per pp commodity gap (lagged 1q). CALIBRATED (royalty ~7% of resource export value x exports/GDP ~13%).
phi_fo      = 0.70;     // foreign-ownership share of mining equity (CALIBRATED, ABS 5352 IIP ~70-80%; PEER-A D17 dividend-outflow analogue)
rho_wnmk    = 0.1957;   // public-wage follower smoothing (ABS 6345 sector WPI, t=2.6, R2=0.52; h=0 wins the lag grid)
rho_wm      = 0.7056;   // mining-wage persistence (AU OLS yr-ended WPI, t=15.3, R2=0.94)
theta_wm    = 0.0013;   // NEMIN build-phase wage premium (tracks construction, not output; t=2.85)
w_pq_dw     = 0.0928;   // dwelling weight in the composite VA-price level (weights sum 0.9965 ~ 1)
kappa_spill = 0.3908;   // aggregate wage spillover of mining build-phase pressure (insig at share_n_m=0.02)
w_pq_nmk    = 0.1849;   // non-market weight in composite VA-price level (wires pi_g ADDITIVELY; never renormalise)
// lambda_hyst: LR-neutrality switch on transitory-gap-into-trend channels. =0 => temporary nominal
//   shock leaves NO permanent level shift; =1 recovers FR-BDF hysteresis. Gates dln_n_star_bar (FEEDS
//   dynamics), dln_ih_star_bar + dln_ib_star_bar (reporting-only). Set 0 (wrong-signed Q200 hysteresis).
lambda_hyst = 0;
// beta_pc_m, gamma_oil assigned in CPI Phillips OLS block (~line 1862); beta_pib_m, beta_pih_m in deflator-OLS block above.
beta_pm_com = 0.2207;   // AU OLS from pi_m equation
w_iad_c = 0.12;
w_iad_ib = 0.25;
w_iad_ih = 0.15;
w_iad_g = 0.08;
w_iad_x = 0.3;
// Energy / non-energy import split (wp1044 §3.8.1). AU energy imports ~5% of total (ABS 5368).
w_m_ne     = 0.95;      // non-energy share of total imports (AU)
w_m_e      = 0.05;      // energy share of total imports
// Non-energy import IAD weights (wp1044 Eq 106). NOTE: import-CONTENT coefficients, NOT shares — need not sum to 1.
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;
// Energy import IAD weights (wp1044 Eq 107 — small for AU)
w_iad_e_c   = 0.027;
w_iad_e_ib  = 0.007;
w_iad_e_ih  = 0.001;
w_iad_e_g   = 0.009;
w_iad_e_x   = 0.014;
// Non-energy import ECM (dl Phase 3): LR target = THEORY unit-income-elasticity cointegration; beta IMPOSED,
// only dynamics (b0/b1) estimated. AU can't identify relative-price elasticity (EG gamma=+55.9 wrong-signed).
beta_m_ne  =  1.00;     // dl: THEORY unit demand elasticity IMPOSED
gamma_m_ne = -0.40;     // calibrated (wp1044): AU can't identify relative price
b0_m_ne    =  0.0625;   // dl: EC speed on unit-elasticity demand cointegration (t=-2.35). DATA-AUDIT 2026-06-22 (TX-F1): re-estimated on the CORRECTED SA Dwellings-Total (A2304098T) in iad — was 0.0618 off a Trend "ownership-transfer-costs" mis-read; EC speed robust.
b1_m_ne    =  0.0950;   // dln_m AR(1) (t=1.25, insig — written back verbatim, cf. b1_x precedent). DATA-AUDIT 2026-06-22: was 0.2320, INFLATED by the old Trend (Henderson-smoothed) dln_ih series; the SA series gives the honest, lower persistence.
// Energy import ECM (5% of imports — wp1044 calibration; no AU split)
beta_m_e   = 1.00;
gamma_m_e  = -0.19;
b0_m_e     = 0.11;
b1_m_e     = 0.38;
// Non-energy import deflator (AU OLS from aggregate pi_m, 95% share)
rho_pm_ne  =  0.2230;
alpha_pm_ne =  0.0568;  // insig
// P-D: non-energy import two-step Engle-Granger ECM (estimate_import_price_ecm.m, AU 1970-2025).
beta0_pm    =  0.44;    // VA-price weight in import LR target; (1-beta0_pm)=0.56 = LR FX pass-through
b_ECM_pm_ne =  0.0255;  // ECM speed, +(target-level) convention (t=-2.3)
b_sr_pm     =  0.5494;  // short-run FX pass-through on d(pcm_aud) (t=-15.1, fast at-the-dock ERPT)
// Energy import deflator
rho_pm_e   = 0.10;      // less persistent (energy prices move fast)
alpha_pm_e = 0.05;      // small VA-price passthrough (energy is a global price)
beta_pm_e_com = 0.80;   // RETIRED — replaced by b_sr_pm_e; kept declared
// P-B: energy import two-step ECM onto oil-in-AUD (FR-BDF Eq 90-91). p_oil_aud_level = world-USD oil + e_level (FX).
beta0_pm_e  = 0.80;     // oil-in-AUD weight in energy import LR target (oil-dominated)
b_sr_pm_e   = 0.80;     // short-run pass-through on d(p_oil_aud_level)=dln_pcom+d(e_level)
b_ECM_pm_e  = 0.10;     // ECM speed +(target-level) (calibrated; energy adjusts fast)
rho_lh = 0.7996;   // mortgage-rate smoothing, blended-anchor form (t=20.7, R2=0.95, N=127)
omega_lh = 0.8829; // CASH-rate share of the mortgage anchor (variable-rate AU mortgages reprice off cash)
omega_coe = 0.15;   // W2: CASH-rate share of cost-of-equity anchor (CALIBRATED; equity duration-long)
omega_lb  = 0.5188; // W2: CASH-rate share of business-loan anchor (ESTIMATED, RBA F5 FILRLBWAV 1978-2019; cash t=6.6, i10 t=6.8, R2=0.98; estimate_corp_rate_anchor.m)
omega_bbb = 0.10;   // W2: CASH-rate share of BBB-bond anchor (CALIBRATED; long-duration bonds)
uc_k_ss = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE_ss) + w_LB_firms*(i_ss+(1-omega_lb)*tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB_ss) + 100*delta_k - pi_ss_au;   // W1/W2: real-WACC user-cost SS (SAME blended expression as steady_state_model uc_k; not a literal -> cannot desync). Assigned here, after omega_* above.
spread_lh = 0.6851; // mean margin of mortgage rate over blended anchor (%/q ~ 2.7% annual)
// House-price block ERROR-CORRECTS to fundamental trend (estimate_houseprice_ecm.py; ABS 6416 + dataset.csv, N=113).
// ph_gap mean-reverts at root 1-lambda_ph=0.81. Reporting-only (feeds only MAPI_hat) -> live IRFs bit-identical.
// T1.3: ECM re-estimated jointly with alpha_ph_hd demand-pressure term (estimate_housing_demand_pressure.m).
rho_hd = 0.7140;        // hd_gap persistence (AR(1) of dwellings-per-capita gap)
alpha_ph_hd = 0.8547;   // house-price response to hd_gap(-1) (t=2.21; only ADOPTED hd leg)
rho_ph = 0.5114;        // dln_ph persistence (t=6.18)
alpha_ph_y = 0.0;       // output-gap forcing on house prices: SET 0 (BK exception — AU est wrong-signed insig,
                        // closes a ph_gap->ih->yhat->dln_ph loop that breaks BK once b_ph_ih is live)
alpha_ph_r = -0.8253;   // REAL-rate-gap forcing i_gap-pi_au_gap (t=-2.85)
lambda_ph = 0.1840;     // house-price EC speed to trend (t=-4.29)
kappa_ph_hyst = 0.03;   // 2026-06-19: RENAMED from kappa_ph (a name collision with the wealth-composite weight
                        // kappa_ph=1.00 -> last-assignment-wins silently set the housing-investment hysteresis term to
                        // 1.00). Used ONLY by the lambda_hyst-gated dln_ih_star_bar; lambda_hyst=0 -> inert -> bit-identical.
kappa_ih_inc = 0.03;
// Housing forward dwelling-stock anticipation (dl §3.1 Route A): desired stock trends with population
// (kappa_qh~1 validates VA ∝ dwelling capital) => dln_I_H ≈ dln_pop. dln_pop_bar is EXOGENOUS, so this
// is monetary-IRF-NEUTRAL and BK-safe; activates housing's forward response ONLY to demographic shocks.
kappa_ih_pop = 1.0;     // unit pass-through of population-driven desired-stock growth to housing investment
kappa_ib_y = 0.06;
w_F_ss = -2.8;
w_G_ss = -1.6;
w_N_ss = 0.08;
tau_F_ss = 0.026;
tau_G_ss = 0.16;
tau_N_ss = 0.00026;
rho_stab_1 = 0.1;
rho_stab_2 = 0.25;
kappa_debt = 0.05;   // debt-stabilising transfer-rule speed (CALIBRATED; transfers tau_G error-correct
                     // to debt target w_G_ss, making the report-only financing block SFC-rule-consistent)
rho_i_asset = 0.983;
i_F_prem = -0.0037;
i_H_prem = -0.0007;
i_N_prem = -0.001;
gamma_reval = -0.018;
beta_pac = 0.98;
b_covid_crash_pQ = 0;
b_covid_crash_c = 0;
b_covid_crash_ib = 0;
b_covid_crash_ih = 0;
b_covid_crash_n = 0;
b_covid_bounce_pQ = 0;
b_covid_bounce_c = 0;
b_covid_bounce_ib = 0;
b_covid_bounce_ih = 0;
b_covid_bounce_n = 0;


varexo
	eps_10y
	eps_BBB
	eps_COE
	eps_LB_firms
	eps_lev
	eps_c
	eps_g
	eps_ig
	eps_i
	eps_ibar
	eps_ih
	eps_lh
	eps_wm
	eps_wnmk
	eps_m_ne
	eps_m_e
	eps_pQ_nm
	eps_ib_nm
	eps_n_nm
	eps_pc
	eps_pcom
	eps_cn
	eps_q_m
	eps_ib_m
	eps_y_nmk
	eps_pdw
	eps_q_dw
	eps_nmk
	eps_ag
	eps_y_ag
	eps_iv
	eps_pg
	eps_ph
	eps_tau_prop
	eps_dep
	eps_dep_inc
	eps_hstar
	eps_uc_tr
	eps_pi
	eps_pi_us
	eps_pib
	eps_pibar_au
	eps_pibar_us
	eps_pih
	eps_pm_ne
	eps_pm_e
	eps_px
	eps_q
	eps_q_us
	eps_wdr
	eps_s
	eps_tfp_LR
	eps_tp
	eps_var_c
	eps_var_ib
	eps_var_ih
	eps_var_n
	eps_var_pQ
	eps_var_rKB
	eps_var_yh
	eps_w
	eps_ustar
	eps_lfp
	eps_h
	eps_tr
	eps_x
	eps_pop_bar
	eps_nt
	eps_ibar_us
	eps_i_us
	eps_ustp
	eps_tau_GST
	eps_tau_PAYG
	eps_tau_CIT
	eps_DSR
	eps_BLR
	eps_MAPI
	eps_MAPU
	eps_wtH
	eps_prop
	eps_fw
	eps_dy_bar
	eps_pcm_f
	eps_e_perm
	eps_tot_perm
;

// W7: the old model-inversion include hook was DEAD (model-inversion-setup.inc never existed in
// git history). The operational/inversion layer is now the OPS==1 branch of the terminal driver
// below (varobs + calib_smoother + shock_decomposition), driven by run_ops_layer.m.

// === INSULATED BELIEF VAR (Phase-0 T0.1 falsification pilot, REGIME=0 only) ====================
// Shadow copies (b_*) of the 8 GE-feedback belief-VAR states. Under pure-VAR the 5 pv_*_var objects read
// THESE instead of live gaps, forming the belief from a self-contained STABLE policy/GE-DECOUPLED companion
// (FR-BDF E-SAT / ECB-MC design) — breaking the live i_gap->pv->s_gap->trade->yhat->Taylor->i_gap resonance
// that blows up the un-insulated pure-VAR. Laws replicate aux_consumption.mod's esat_consumption belief VAR.
// Compiles whenever ANY PV object uses its VAR branch (REGIME=0, or REGIME=2 real-side pv_yh/pv_u_gap);
// VAR-branch literals bake the tamed lambda_i_belief=0.1.
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
var
    b_yhat_nm   b_q_m_gap   b_yhat_nmk_gap   b_yhat_dw_gap
    b_i_gap     b_i_gap_lag b_pi_au_gap b_u_gap          b_yhat_us
;
@#endif

// ===== LAYER-B PILOT (2026-06-15): ECB-BASE trending-SS form via Dynare log_trend_var/log_deflator =====
// PROOF-OF-CONCEPT on the SELF-CONTAINED import level (ln_m_level feeds nothing live; pure GDP-identity report).
// ECB-BASE TRENDING form ln_m_level = ...(+ dln_m): Dynare detrends by the declared log-trend LT_M internally,
// so the DETRENDED system == the old de-drifted system => BIT-IDENTICAL dynamics, but reads as a trending I(1)
// level. steady_state_model still sets ln_m_level=0 (the DETRENDED SS).
log_trend_var(log_growth_factor = g_m) LT_M;
var(log_deflator = LT_M) ln_m_level;

// ===== LAYER-B CORE PASS (override test): supply/VA/GDP/exports/govt TRENDING closure =====
var ln_QN_g_target;
var ln_QN_nm_cyc;
var ln_QN_cyc;
var ln_QN_m_cyc;
var pQ_level_nm_cyc;   // de-drifted (SS=0) companion of the trending VA-price keystone pQ_level_nm (B2-integrated)
var ln_YEN ln_XN ln_MN ln_CN ln_IBN ln_IHN ln_GN tbn_gdp;   // C1/C2 NOMINAL-P*Q HUB: nominal GDP/C/IB/IH/G/exports/imports (ECB DE_YEN/...) trending I(1) + nominal trade-balance/GDP (tbn_gdp, stationary)
var iv_stock;             // §3c IRF-MOVING: cyclical inventory STOCK/GDP gap (ECB DE_SIVR); iv_gap = its flow (Delta)
var ln_ib_m_cyc;          // de-drifted (SS=0) companion of trending mining investment ln_ib_m_level (routes its EC)
var ln_K_nm ln_N_eff ln_wdr_dd;   // FR-BDF CES inputs: non-mining capital level, effective-labour level (both trend g_y), de-drifted world-demand
var ln_pot_trend ln_nmk_resid;    // shared g_y potential-trend intercept (level); non-market trend/shock residual level (int(nmk_trend+eps_y_nmk))
log_trend_var(log_growth_factor = g_world)        LT_W;
log_trend_var(log_growth_factor = g_x)            LT_X;
log_trend_var(log_growth_factor = w_qn_nm*g_qnm)  LT_QNMc;
log_trend_var(log_growth_factor = g_y)            LT_Y;
// BGP COLLAPSE (2026-06-20): the sector-POTENTIAL trends LT_QM(g_qm), LT_QNM(g_qnm), LT_G(g_g) all resolve to
// the single BGP rate g_y (g_qm=g_y; Sum(w)=1 => g_qnm=g_y; g_g=g_y) — on a balanced growth path every sector
// potential MUST share one rate, so separate trend-var OBJECTS are redundant. Merged onto LT_Y. BIT-IDENTICAL
// (same numeric detrend). KEPT: LT_QNMc (rate w_qn_nm*g_qnm != g_y, the share-scaled coupling object). The
// g_qm/g_qnm/g_g params remain (= g_y), still used as the level-law +offset / de-drift / SS values.
var(log_deflator = LT_W)    ln_wdr;
var(log_deflator = LT_X)    ln_x_eq ln_x_level;
var(log_deflator = LT_QNMc) ln_Q_nm_dem;
var(log_deflator = LT_Y)    ln_QN_nmk ln_QN_dw ln_QN_ag ln_QN_recon ln_QN ln_Q_nmk ln_Q_dw ln_Q_ag ln_Q g_hat ln_Q_E ln_Q_div ln_Q_nonfarm ln_QN_m ln_Q_m ln_QN_nm ln_q_nm_real ln_K_nm ln_N_eff ln_G ln_IG ln_QN_g_target;

// ===== LEVELS-MIGRATION (2026-06-18): DEFLATOR/FX BLOCK to ECB-BASE trending-levels =====
// Governing design: ALL nominal deflators trend at the SINGLE anchor pi_ss_au; commodity/FX legs are
// DRIFTLESS real-relative-price RWs (log_growth_factor=0). Keeps one nominal anchor (correct monetary-model
// property), every ECM gap stays SS=0 => bit-identical. (LEVELS_MIGRATION_EXECUTION_PLAN_2026-06-18.md)
// B1: driftless commodity/FX leaves (dln_pcom/pi_Q_m/pi_Q_dw=0 at SS) — a 0-growth detrend is a no-op.
log_trend_var(log_growth_factor = 0) LT_RW;
var(log_deflator = LT_RW) pcm_f_level e_level pcm_aud_level p_oil_usd_level p_oil_aud_level p_Qm_level p_Qdw_level;
// B2-INTEGRATED: ALL nominal deflators + the VA-price keystone + composites + ECM targets trend at the single
// anchor pi_ss_au (LT_P). Bit-identical via: (i) +pi_ss_au offset on each de-drifted accumulator law; (ii) the
// pQ_level_nm self-EC/momentum/theta_rer routed through the de-drifted companion pQ_level_nm_cyc; (iii) the
// commodity-blended star-targets + pQ_level composite respec'd to LIFT their driftless legs to pi_ss_au via the
// (pQ_level_nm - pQ_level_nm_cyc) trend (=0 detrended); (iv) piQ/piQ_dom subtract the constant pi_ss_au from the
// trending level-diffs. All four cancel in the detrended dynamics => production REGIME=0 byte-identical.
log_trend_var(log_growth_factor = pi_ss_au) LT_P;
var(log_deflator = LT_P) p_C_level p_M_level p_IB_level p_IH_level p_M_ne_level p_M_e_level p_X_level p_Qg_level pQ_level_nm pQ_level p_C_star_level p_IB_star_level p_IH_star_level p_M_ne_star_level p_M_e_star_level p_X_star_level;
// §3a DEMAND-QUANTITY tranche: expenditure quantity levels -> trending I(1) (consumers = P0b reporting shares only;
// no diff-consumer/composite coupling => clean, bit-identical via +g_X offset on each _star accumulator law).
// C trends at g_c=g_y (LT_Y); business inv at g_ib (LT_IB); housing inv at g_ih (LT_IH).
log_trend_var(log_growth_factor = g_ib) LT_IB;
log_trend_var(log_growth_factor = g_ih) LT_IH;
var(log_deflator = LT_Y)  ln_C ln_C_star ln_K;
// Capital side -> trending I(1) at g_y, consistent with ECB-MC (DE_SKHR residential capital PIM; DE_BU_ITR investment).
// ln_K_m/ln_K_g/ln_K_dw are reporting-only (clean +g_y offset); ln_ib_m_level (mining capex) is in its own EC, so its
// self-reference is routed through the de-drifted companion ln_ib_m_cyc (= production ln_ib_m_level). All bit-identical.
var(log_deflator = LT_Y)  ln_K_m ln_K_g ln_K_dw ln_ib_m_level ln_pot_trend;   // ln_pot_trend = the g_y BGP intercept as a level (shared by the sector level-production fns)
var(log_deflator = LT_IB) ln_IB ln_IB_star;
var(log_deflator = LT_IH) ln_IH ln_IH_star;
// EMPLOYMENT side -> trending I(1) at g_pop (employment grows at population; output g_y = employment g_pop + productivity
// g_prod), the trend-labour LEVEL the CES production function needs. ln_N/ln_N_star feed only ln_N_nonfarm -> dln_prod_nf
// (reporting); the CYCLICAL ln_n_level (-> live u_gap) correctly stays a deviation. Bit-identical live; +g_pop offset on
// ln_N_star, and dln_prod_nf now reports the CORRECT non-farm productivity g_y-g_pop=g_prod (was g_y).
log_trend_var(log_growth_factor = g_pop) LT_N;
var(log_deflator = LT_N) ln_N ln_N_star ln_N_nonfarm;
// C1/C2 nominal-P*Q hub: nominal = real LEVEL (log-class) + deflator/100. The deflators (pQ_level/p_X_level/p_M_level)
// are PERCENT-class (=100xlog; they accumulate %/q inflation) -> /100 bridges them to the LOG-class real legs
// (ln_Q/ln_x_level/ln_m_level) so each nominal aggregate is a CLEAN log-class object (x100 display = percent, exactly
// like ln_Q). Trend = g_y (real, BGP) + pi_ss_au/100 (log-class inflation); shares (ln_XN-ln_YEN) stationary -> bounded.
log_trend_var(log_growth_factor = g_y + pi_ss_au/100) LT_YEN;
var(log_deflator = LT_YEN) ln_YEN ln_XN ln_MN ln_CN ln_IBN ln_IHN ln_GN;   // tbn_gdp stationary -> not trended
// ln_N (employment) stays de-drifted: it is entangled with the agriculture/non-farm carve (ln_N_nonfarm =
// ln_N - share_n_ag*ln_N_ag -> yhat_nonfarm -> live potential), so trending it requires co-trending ln_N_ag +
// the non-farm chain (a separate careful step). Employment-as-deviation is a defensible representation.
// ============================================================================
// === W1-W5 ECB-MC App E/F gap-closure (2026-06-20, branch ecbmc-gap-closure-w1-w5) ===
// Theory targets IMPOSED; speeds calibrated-with-anchor + // FLAG for estimation. Objects
// land BIT-IDENTICAL first (live coefficients = 0); the live flips are a 2nd pass (R2).
parameters
    beta_phy beta_phuc c_eg_h rho_tau_prop a_ih_uc      // W1 housing: price-level target + composite user cost
    omega_dep spread_dep rho_dep                         // W2 household deposit/savings rate
    lambda_h rho_hstar phi_lfp                           // W3 trend-hours EC + participation-into-u_gap
    theta_yed lambda_yed gamma_yed_w                     // W4 GDP-deflator activity Phillips (report-only)
    phi_db phi_df rho_cp                                 // W5 sovereign debt->spread premium
    theta_uc rho_uc_tr beta_rent_ph;                     // LEVELS MIGRATION: house-price user-cost-in-levels (SS price-rent ratio)
beta_phy     = 0.0;     // W1.1 RETIRED (Issue 1 RESOLVED): cyclical house-price LEVEL target NOT AU-identified for income OR rent/user-cost (estimate_houseprice_usercost, ext 1994-2024Q4 incl. rate-hike: gap-form b_rent t=0.96, b_uc t=-1.29, both insig). The link is a TREND not cyclical-gap phenomenon -> ph_eq inert, reverts to trend. research/HOUSE_PRICE_RESPEC_SCOPING_2026-06-20.md
beta_phuc    = 0.0;     // W1.1 RETIRED: cyclical user-cost LEVEL target not AU-identified. The cyclical real-rate already enters dln_ph via the estimated alpha_ph_r=-0.83; the user-cost-in-LEVELS relation (theta_uc~0.08/pp est) is for the levels migration (SS price-rent ratio), NOT the gap
c_eg_h       = 0.5481;  // expected-capital-gain loading in the housing user cost (= c_eg; brackets ECB-MC 0.4)
rho_tau_prop = 0.90;    // property-tax-rate gap persistence (CALIBRATED; FLAG estimate ABS 5506)
a_ih_uc      = 0.0;     // W1.3 RETIRED: composite user-cost LEVEL not AU-identified; residential-inv rate channel is the estimated a_ih_i. uc_h_gap + tau_prop_gap kept report-only (the housing-tax lever)
omega_dep    = 0.70;    // CASH-rate share of the deposit-rate anchor (FLAG estimate RBA F4/F8 pass-through)
spread_dep   = -0.15;   // mean deposit-rate margin BELOW the blended anchor (pct/q; CALIBRATED, FLAG)
rho_dep      = 0.80;    // deposit-rate repricing smoothing (CALIBRATED; mirrors rho_lh)
lambda_h     = 0.10;    // W3.1 CALIBRATED (AU hours trend/COVID-dominated per estimate_lfp_hours): hours-gap EC to trend-hours target (half-life ~7q); report-only
rho_hstar    = 0.90;    // trend-hours (h_star_gap) exogenous persistence (CALIBRATED; mirror u_star_gap)
phi_lfp      = 0.50;    // W3.2 CALIBRATED (AU lfp feedback weak/COVID-dominated per estimate_lfp_hours): small-effect participation re-activation into the live u_gap
theta_yed    = 0.4286;  // W4 ECB DE_A_YED benchmark (report-only). AU is FLAT (kappa_pi=-0.015, t=-0.27, results_cpi_phillips) -> EMPIRICAL_ISSUES Issue 3
lambda_yed   = 0.50;    // report-only GDP-deflator-Phillips inertia
gamma_yed_w  = 0.30;    // wage-gap pass-through into the report-only GDP-deflator Phillips
phi_db       = 0.02;    // W5 IMPOSED (ECB DE_CP_10Y). AU-NEGLIGIBLE/AAA (kappa_sov~0, insig, results_sovereign_premium) -> EMPIRICAL_ISSUES Issue 2
phi_df       = 0.01;    // W5 IMPOSED deficit premium. AU: not separately identified -> EMPIRICAL_ISSUES Issue 2
rho_cp       = 0.85;    // sovereign-premium smoothing (CALIBRATED)
// --- LEVELS MIGRATION: house-price user-cost-in-LEVELS (2026-06-20; research/HOUSE_PRICE_RESPEC_SCOPING_2026-06-20.md §8) ---
// The user-cost arbitrage P=Rent/uc is a TREND relationship (estimate_houseprice_usercost: theta_uc~0.08/pp t=-8.6 in
// LEVELS; cyclically insignificant). uc_trend = slowly-reverting real-rate trend; ph_eq capitalizes it (+ the rent
// p_Qdw_level) into the SS price-rent ratio. BK-safe (the de_level idiom, no belief regen): the economics live in the
// deterministic SS slope. Bit-identical-first (loadings=0), then flip theta_uc, then beta_rent_ph (rent is I(1)).
theta_uc     = 4.0;     // LIVE: user-cost-in-levels loading (dampened from the ~7.9 fraction-class levels estimate; user-cost puzzle). Falling trend real rate -> uc_trend down -> ph_eq up (higher SS price-rent ratio)
rho_uc_tr    = 0.95;    // trend real-user-cost persistence (slow, reverting <1 -> BK-safe; CALIBRATED)
beta_rent_ph = 0.0;     // RENT-CAPITALIZATION BK-INFEASIBLE (tested, reverted): loading the I(1) rent p_Qdw_level into the reverting ph_eq injects a near-unit-root mode (VAR trough -0.82%@Q32) and BREAKS full-MCE (won't solve). p_Qdw_level permanently shifts under shocks (wage->rent) -> can't anchor a reverting gap. Rent = the flat-trend capitalized base (in the constant); the user-cost TREND (uc_trend) is the active price-rent-ratio driver. A genuine rent<->price I(1) COINTEGRATION needs the full house-price-trending re-arch (the documented housing BK wall)

var ph_eq uc_h_gap tau_prop_gap;   // W1: house-price fundamentals target, composite housing user-cost gap, property-tax gap
var uc_trend;                       // LEVELS MIGRATION: slowly-reverting trend real user cost -> ph_eq SS price-rent ratio
var i_dep;                          // W2: household deposit/savings rate (ECB DE_HH_L_DEP). NOW LOAD-BEARING via dep_inc_gap (was report-only).
var dep_inc_gap;                    // household deposit interest-income cash-flow gap (asset-side net-saver leg; loads i_dep) -> nets DSR_gap in consumption
var h_star_gap;                     // W3: exogenous trend-hours-per-worker target (mirror u_star_gap)
var piQ_phil_rep;                   // W4: report-only GDP-deflator activity Phillips (ECB DE_A_YED benchmark)
var cp_gap;                         // W5: sovereign/country risk premium (ECB DE_CP_10Y)

model(balanced_growth_test_tol = 1e6);   // skip Dynare SYMBOLIC BGP test (false-positives on scaled yhat_nm_resid); ss_ok is the real safety net

// === INSULATED BELIEF VAR equations (REGIME=0 only) ==============================
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
    [blockname='',name='b_yhat_nm']
    b_yhat_nm = lambda_q*b_yhat_nm(-1) - sigma_q*(b_i_gap(-1) - b_pi_au_gap(-1)) + delta*b_yhat_us(-1) + eps_q;

    [blockname='',name='b_q_m_gap']
    b_q_m_gap = rho_qm*b_q_m_gap(-1) + psi_qm*dln_pcom(-1) + psi_qm_wd*b_yhat_us(-1) + eps_q_m;

    [blockname='',name='b_yhat_nmk_gap']
    b_yhat_nmk_gap = rho_nmk*b_yhat_nmk_gap(-1);                         // acyclical (beta_nmk=0)

    [blockname='',name='b_yhat_dw_gap']
    b_yhat_dw_gap = rho_dw*b_yhat_dw_gap(-1) + eps_q_dw;

    // Fix-C (2026-06-23): MONOTONE AR(1) belief rate at rho=0.85 (a1_i; a2_i=0 -> b_i_gap_lag INERT) REPLACING the
    // lambda_i_belief=0.1 detune. Peer-consistent; rate-PV bounded by the (1-beta_uip) NORMALIZED pv_i_uip weight.
    [blockname='',name='b_i_gap']
    b_i_gap = a1_i*b_i_gap(-1) + a2_i*b_i_gap_lag(-1) + alpha_i*b_pi_au_gap(-1) + beta_i_belief*(w_qn_m*b_q_m_gap(-1) + w_qn_nm*b_yhat_nm(-1) + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1)) + eps_i;

    [blockname='',name='b_i_gap_lag']
    b_i_gap_lag = b_i_gap(-1);

    [blockname='',name='b_pi_au_gap']
    // belief Phillips uses the FROZEN AUX vintage (not the live GE block) so b_* matches the h-generating companion.
    // BC6 audit (2026-06-21): bare literals -> named *_belief params (:1026). gamma_oil_belief=0.03 != live gamma_oil=0.0,
    // and beta_pc_m_belief decouples from the live import-pass-through param. Values numerically identical to prior.
    b_pi_au_gap = lambda_pi_belief*b_pi_au_gap(-1) + kappa_pi_belief*(w_qn_m*b_q_m_gap(-1) + w_qn_nm*b_yhat_nm(-1) + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1)) + alpha_pc_belief*(piQ(-1) - pibar_au(-1)) + beta_pc_m_belief*(pi_m(-1) - pibar_au(-1)) + gamma_oil_belief*dln_pcom(-1) + eps_pi;

    [blockname='',name='b_u_gap']
    b_u_gap = rho_u_gap*b_u_gap(-1) + okun_coeff*(w_qn_m*b_q_m_gap(-1) + w_qn_nm*b_yhat_nm(-1) + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1));

    [blockname='',name='b_yhat_us']
    b_yhat_us = lambda_q_us*b_yhat_us(-1) + eps_q_us;
@#endif

	[blockname='',name='pQ_level']
	// CES dual-cost VA-price composite: non-mining clone + mining + govt (Baumol) + dwelling slices
	// B2-integrated: GDP-deflator composite now TRENDS at pi_ss_au (LT_P). The driftless mining/dwelling VA-price
	// slices are LIFTED by the pi_ss_au trend (pQ_level_nm - pQ_level_nm_cyc) so the weighted blend trends at the
	// single anchor (weights sum to 1); the lift = 0 in detrended terms => bit-identical.
	pQ_level =  w_pq_nm*pQ_level_nm + w_pq_m*(p_Qm_level + (pQ_level_nm - pQ_level_nm_cyc)) + w_pq_nmk*p_Qg_level + w_pq_dw*(p_Qdw_level + (pQ_level_nm - pQ_level_nm_cyc));
	[blockname='',name='p_Qg_level']
	p_Qg_level = p_Qg_level(-1) + (pi_g - pibar_au) + pi_ss_au;   // B2 trending(LT_P): +pi_ss_au offset; cancels Dynare's detrend => dynamics unchanged

	// non-mining-clone ECM-target beliefs (piQ_hat/ib_hat/n_hat) load yhat_nm, not yhat_au
	[blockname='',name='piQ_hat']
	piQ_hat =  rho_pQ_aux*piQ_hat(-1)+yhat_nm(-1)*a_pQ_y+i_gap(-1)*a_pQ_i+pi_au_gap(-1)*a_pQ_pi+u_gap(-1)*a_pQ_u+pi_w_gap(-1)*a_pQ_w+tau_GST_gap(-1)*a_pQ_GST+eps_var_pQ;

	[blockname='',name='pac_expectation_pac_c']
@#if REGIME == 1
	// MCE-PAC (ECB-(RE)BASE Eq27 m=1): hand-rolled forward recursion. NOT a native pac_expectation(pac_c) because
	// native trend-component PAC on the I(1) target is ARCHITECTURALLY blocked (verified by bisection 2026-06-20,
	// research/STEP1_NATIVE_PAC_CRASH_BISECTION): (a) ln_QN's law uses the CONTEMPORANEOUS dln_y_star increment,
	// which a trend_component_model target forbids ("may not have contemporaneous endogenous on RHS"); (b) the
	// stationary belief states can't be all-I(1) companion members. The old "native pac_expectation crashes on
	// I(1) c_hat" std::optional-SIGABRT rationale is STALE — it no longer reproduces on Dynare 7.0 (or 6.5).
	pac_expectation_pac_c =  -(b0_c - 1)*beta_pac*pac_expectation_pac_c(+1) + b0_c*(c_hat - c_hat(-1));
@#else
	pac_expectation_pac_c =  h_pac_c_constant + h_pac_c_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_c_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_c_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_c_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_c_var_i_gap_lag_1*i_gap(-1) + h_pac_c_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_c_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_c_var_u_gap_lag_1*u_gap(-1) + h_pac_c_var_yhat_us_lag_1*yhat_us(-1) + h_pac_c_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_c_var_ibar_lag_1*ibar(-1) + h_pac_c_var_pibar_au_lag_1*pibar_au(-1) + h_pac_c_var_pibar_us_lag_1*pibar_us(-1) + h_pac_c_var_piQ_lag_1*piQ(-1) + h_pac_c_var_pi_m_lag_1*pi_m(-1) + h_pac_c_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_c_var_tau_PAYG_gap_lag_1*tau_PAYG_gap(-1) + h_pac_c_var_wt_H_real_gap_lag_1*wt_H_real_gap(-1) + h_pac_c_var_yh_ratio_hat_lag_1*yh_ratio_hat(-1) + h_pac_c_var_c_hat_lag_1*c_hat(-1);
@#endif

	[blockname='',name='ln_c_level']
	// SR consumption PAC: b_HtM hand-to-mouth, kappa_c_gn structural growth-neutrality, pv_r_lh_gap, alpha_c_w wealth (B0: alpha_c_w=0 INERT), lambda_toti ToT
	// GROWTH-NEUTRALITY (native-GN upgrade 2026-06-20): the forward trend-growth anticipation now loads the MINTED
	// coefficient kappa_c_gn on the STRUCTURAL potential-output growth deviation (dln_y_star-g_y), replacing the
	// retired estimated proxy b_PAC_c*dy_bar_gap. SS-neutral ((dln_y_star-g_y) SS=0); keeps the 18-state ll forecast.
	diff(ln_c_level) =  b0_c*(c_hat(-1)-ln_c_level(-1))+b1_c*diff(ln_c_level(-1))+pac_expectation_pac_c+(i_gap(-1)/100)*b2_c+yhat_au*b3_c+alpha_c_r*pv_r_lh_gap+b_HtM*(wt_H_real_gap-yhat_au)+b_HtM_tr*(tr_H_real_gap-yhat_au)+b_HtM_pr*(prop_H_real_gap-yhat_au)+alpha_c_w*wealth_gap+kappa_c_gn*(dln_y_star(-1)-g_y)+lambda_toti*tot_gap+eps_c;

	[blockname='',name='yh_ratio_hat']
	yh_ratio_hat =  rho_yh_aux*yh_ratio_hat(-1)+yhat_au(-1)*a_yh_y+u_gap(-1)*a_yh_u+eps_var_yh;

	[blockname='',name='c_hat']
	// permanent-income target; income base NET of own-production G slice (ln_QN_cyc-ln_QN_g) = balanced-budget stand-in. i_gap/pi_au_gap rate/100 (percent->fraction)
	// Layer C (OCOR): + a_c_w*wealth_gap (wealth anchor) + beta_c{l,t,p}*income_gap_i (permanent-income legs).
	// ★ C3 (forward per-source income PVs = ECB EDIRL/EDIRP) ASSESSED & NOT BUILT 2026-06-19: the income gaps are AR(1), so
	// their forward PV (1-beta_c)/(1-beta_c*rho) is a CONSTANT rescaling already absorbed in beta_cl — the contemporaneous
	// leg ALREADY encodes the permanent-income content in the production regimes (REGIME 0/2 run the consumption belief on
	// VAR, PVMODE_yh=0). An explicit pv_wt/pv_tr adds only cross-variable forecasting (scoped negligible) + new forward
	// objects + promoting wt_H/tr_H to belief-companion members + a literal re-paste => cosmetic complexity. C3a verified the
	// build_pv_var regen pipeline is FAITHFUL (the 5 pv_* literals reproduce byte-identical, so C3 stays BUILDABLE if ever
	// wanted for the formal ECB EDIRL/EDIRP placement). C3-FULL (self-referential belief) refuted (beyond ECB, BK-hostile).
	// ADDITIVE form (NOT the ECB log(income_i)-log(TWR) deviation): the ECB "(income - wealth)" subtraction is a LEVELS
	// homogeneity-degree-1 normalisation; in AUSPAC's gap space every term is already a detrended SS=0 deviation, so the
	// subtraction is unnecessary AND it entangles the wealth sign (net wealth loading would become a_c_w-Σβ<0, flipping
	// the wealth->target response negative — caught by diag_ocor_signature). Additive gives wealth a clean +a_c_w loading.
	// All LAGGED (predetermined, no within-quarter loop). The new regressors are NOT c_hat belief states: the realized law
	// loads wealth_gap/income gaps but the belief companion var_c (aux_consumption.mod) does NOT -> documented seam, the
	// h_pac_c literals (:pac_expectation_pac_c) are UNCHANGED, no build_pv_var regen. (Mirrors the existing realized-vs-belief
	// asymmetry: c_hat already loads I(1) ln_QN_cyc the belief omits.) C0: a_c_w=beta_c*=0 -> bit-identical.
	c_hat =  rho_c_aux*c_hat(-1)+(ln_QN_cyc(-1)-ln_QN_g(-1))*a_c_y+(i_gap(-1)/100)*a_c_i+(pi_au_gap(-1)/100)*a_c_pi+u_gap(-1)*a_c_u+yh_ratio_hat(-1)*a_c_yh+tau_PAYG_gap(-1)*a_c_PAYG+a_c_w*wealth_gap(-1)+beta_cl*wt_H_real_gap(-1)+beta_ct*tr_H_real_gap(-1)+beta_cp*prop_H_real_gap(-1)+eps_var_c;

	[blockname='',name='ln_ib_level']
	ln_ib_level =  w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_level;

	// DISCLOSURE: realized targets (ib_hat/n_hat/ih_hat/c_hat) load I(1) ln_QN, beliefs do not -> expectations blind to potential channel (full regen BK-infeasible)
	[blockname='',name='ib_hat']
	// non-mining business-inv PAC target = structural CES user-cost: yhat_nm - sigma_nm*rKB_hat (policy-rate channel via rKB_hat)
	ib_hat =  rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib;

	[blockname='',name='rKB_hat']
	// W1: live business user cost now driven by the REAL WACC gap (uc_k_gap), not the policy rate alone.
	// uc_k_gap carries i_10y (=pv_i+tp, incl. W6 US term premium) + corporate spreads (w/ live NFC accelerator
	// lev_nfc_gap) + Fisher/relative-price terms. /100 converts percent-class uc_k_gap -> fraction-class rKB_hat.
	// CIT flows via uc_k's alpha_CIT only (old a_rKB_CIT dropped: double-count). Belief var_rKB stays policy-rate-only
	// (M8 seam: tp/spreads/pv_i are not belief-VAR states; h_pac_ib_nm unchanged, no regen) -- documented.
	rKB_hat =  rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100) + eps_var_rKB;

	[blockname='',name='pac_expectation_pac_ih']
@#if REGIME == 1
	pac_expectation_pac_ih =  (1 - b0_ih)*beta_pac*pac_expectation_pac_ih(+1) + b0_ih*(ih_hat - ih_hat(-1));   // MCE-PAC (Eq27 m=1), housing investment
@#else
	pac_expectation_pac_ih =  h_pac_ih_constant + h_pac_ih_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_ih_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_ih_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_ih_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_ih_var_i_gap_lag_1*i_gap(-1) + h_pac_ih_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_ih_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_ih_var_u_gap_lag_1*u_gap(-1) + h_pac_ih_var_yhat_us_lag_1*yhat_us(-1) + h_pac_ih_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_ih_var_ibar_lag_1*ibar(-1) + h_pac_ih_var_pibar_au_lag_1*pibar_au(-1) + h_pac_ih_var_pibar_us_lag_1*pibar_us(-1) + h_pac_ih_var_piQ_lag_1*piQ(-1) + h_pac_ih_var_pi_m_lag_1*pi_m(-1) + h_pac_ih_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_ih_var_ih_hat_lag_1*ih_hat(-1);
@#endif

	[blockname='',name='ln_ih_level']
	// Tobin-Q price-to-cost ph_gap-(p_IH-p_C)/100 + c_eg capital-gains momentum; ph->ih->yhat->ph loop CLOSED (alpha_ph_y=0)
diff(ln_ih_level) =  b0_ih*(ih_hat(-1)-ln_ih_level(-1))+b1_ih*diff(ln_ih_level(-1))+b2_ih*diff(ln_ih_level(-2))+pac_expectation_pac_ih+yhat_au*b3_ih+b_ph_ih*(ph_gap(-1)-(p_IH_level(-1)-p_C_level(-1))/100)+c_eg*dln_ph(-1)+kappa_ih_pop*dln_pop_bar+eps_ih;

	[blockname='',name='ih_hat']
	// housing-inv target; a_ih_i/a_ih_pi in display space (i_gap/pi_au_gap /100 explicit)
	ih_hat =  rho_ih_aux*ih_hat(-1)+ln_QN_cyc(-1)*a_ih_y+(i_gap(-1)/100)*a_ih_i+(pi_au_gap(-1)/100)*a_ih_pi+u_gap(-1)*a_ih_u+a_ih_uc*uc_h_gap(-1)+eps_var_ih;   // W1.3: +composite housing user-cost gap (a_ih_uc, R2-live)

	[blockname='',name='ln_n_level']
	// employment composite: market clone (carved) + non-market public + mining + agriculture (weights sum to 1.0)
	ln_n_level =  (share_n_nm - share_n_nmk - share_n_ag)*ln_n_level_nm + share_n_nmk*ln_N_nmk + share_n_m*ln_N_m + share_n_ag*ln_N_ag;

	[blockname='',name='n_hat']
	n_hat =  rho_n_aux*n_hat(-1)+ln_QN_nm_cyc(-1)*a_n_y+i_gap(-1)*a_n_i+pi_au_gap(-1)*a_n_pi+u_gap(-1)*a_n_u+dln_pop_bar(-1)*a_n_pop+eps_var_n;

	// === PHASE 3 non-mining-MARKET PAC CLONES (pac_pQ_nm, pac_n_nm, pac_ib_nm) ===
	// LIVE: own levels wired into aggregate composites; belief = yhat_nm + q_m_gap (frozen h-vectors)
	[blockname='',name='pac_expectation_pac_pQ_nm']
@#if REGIME == 1
	pac_expectation_pac_pQ_nm =  (1 - b0_pQ)*beta_pac*pac_expectation_pac_pQ_nm(+1) + b0_pQ*(piQ_hat - piQ_hat(-1));   // MCE-PAC (Eq27 m=1), non-market VA price; target piQ_hat
@#else
	pac_expectation_pac_pQ_nm =  h_pac_pQ_nm_constant + h_pac_pQ_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_pQ_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_pQ_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_pQ_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_pQ_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_pQ_nm_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_pQ_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_pQ_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_pQ_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_pQ_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_pQ_nm_var_ibar_lag_1*ibar(-1) + h_pac_pQ_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_pQ_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_pQ_nm_var_piQ_lag_1*piQ(-1) + h_pac_pQ_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_pQ_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_pQ_nm_var_pi_w_gap_lag_1*pi_w_gap(-1) + h_pac_pQ_nm_var_tau_GST_gap_lag_1*tau_GST_gap(-1) + h_pac_pQ_nm_var_piQ_hat_lag_1*piQ_hat(-1);
@#endif

	[blockname='',name='pQ_level_nm']
	// B2-integrated: keystone now TRENDS at pi_ss_au (LT_P). Self-EC, momentum, and theta_rer read the de-drifted
	// companion pQ_level_nm_cyc (= production pQ_level_nm detrended) so they stay stationary; +pi_ss_au offset makes
	// the diff SS = the trend. Detrended dynamics == production => bit-identical. Belief (pac_expectation_pac_pQ_nm)
	// reads piQ_hat + gaps, NOT pQ_level_nm => NO h_pac regen.
	// explicit accumulator (NOT diff(): a diff() aux on a trending var would default its SS to 0, not pi_ss_au).
	pQ_level_nm =  pQ_level_nm(-1) + b0_pQ*(piQ_hat(-1)-pQ_level_nm_cyc(-1))+b1_pQ*(pQ_level_nm_cyc(-1)-pQ_level_nm_cyc(-2))+pac_expectation_pac_pQ_nm+yhat_nm*b2_pQ+gamma_ulc_nm*(dln_ulc-pibar_au)+gamma_uck_nm*dln_uc_k+theta_rer*(pcm_aud_level(-1)-pQ_level_nm_cyc(-1))+eps_pQ_nm+pi_ss_au;

	[blockname='',name='pQ_level_nm_cyc']
	pQ_level_nm_cyc =  pQ_level_nm_cyc(-1) + (pQ_level_nm - pQ_level_nm(-1) - pi_ss_au);   // de-drifted (SS=0) companion = production pQ_level_nm

	[blockname='',name='pac_expectation_pac_ib_nm']
@#if REGIME == 1
	pac_expectation_pac_ib_nm =  (1 - b0_ib)*beta_pac*pac_expectation_pac_ib_nm(+1) + b0_ib*(ib_hat - ib_hat(-1));   // MCE-PAC (Eq27 m=1), non-market business investment; target ib_hat (CES user-cost)
@#else
	pac_expectation_pac_ib_nm =  h_pac_ib_nm_constant + h_pac_ib_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_ib_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_ib_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_ib_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_ib_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_ib_nm_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_ib_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_ib_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_ib_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_ib_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_ib_nm_var_ibar_lag_1*ibar(-1) + h_pac_ib_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_ib_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_ib_nm_var_piQ_lag_1*piQ(-1) + h_pac_ib_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_ib_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_ib_nm_var_tau_CIT_gap_lag_1*tau_CIT_gap(-1) + h_pac_ib_nm_var_ib_hat_lag_1*ib_hat(-1) + h_pac_ib_nm_var_rKB_hat_lag_1*rKB_hat(-1);
@#endif

	// PAC restriction REJECTED on ex-mining series (R^2=0.185) -> wp1044 Option-1 ECM speeds retained; SR driver = yhat_nm
	[blockname='',name='ln_ib_level_nm']
	diff(ln_ib_level_nm) =  b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1))+b1_ib*diff(ln_ib_level_nm(-1))+b2_ib*diff(ln_ib_level_nm(-2))+pac_expectation_pac_ib_nm+yhat_nm*b3_ib+eps_ib_nm;

	[blockname='',name='pac_expectation_pac_n_nm']
@#if REGIME == 1
	pac_expectation_pac_n_nm =  (1 - b0_n)*beta_pac*pac_expectation_pac_n_nm(+1) + b0_n*(n_hat - n_hat(-1));   // MCE-PAC (Eq27 m=1), non-market employment; target n_hat
@#else
	pac_expectation_pac_n_nm =  h_pac_n_nm_constant + h_pac_n_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_n_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_n_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_n_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_n_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_n_nm_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_n_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_n_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_n_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_n_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_n_nm_var_ibar_lag_1*ibar(-1) + h_pac_n_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_n_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_n_nm_var_piQ_lag_1*piQ(-1) + h_pac_n_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_n_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_n_nm_var_dln_pop_bar_lag_1*dln_pop_bar(-1) + h_pac_n_nm_var_n_hat_lag_1*n_hat(-1);
@#endif

	[blockname='',name='ln_n_level_nm']
	diff(ln_n_level_nm) =  b0_n*(n_hat(-1)-ln_n_level_nm(-1))+b1_n*diff(ln_n_level_nm(-1))+b2_n*diff(ln_n_level_nm(-2))+b3_n*diff(ln_n_level_nm(-3))+b4_n*diff(ln_n_level_nm(-4))+pac_expectation_pac_n_nm+yhat_nm*b5_n+eps_n_nm;

	[blockname='',name='i_au']
	i_au =  i_gap + ibar;

	// pi_au from structural aggregator (food/energy/core); pi_au_gap definitional
	[blockname='',name='pi_au_gap']
	pi_au_gap = pi_au - pibar_au;

[name='def_pi_w_gap']
	pi_w_gap = pi_w - pibar_au;

	[blockname='',name='pi_us']
	pi_us =  pi_us_gap + pibar_us;

	[blockname='',name='yhat_au']
	// output gap = ECB-MC residual identity (GDP primitive ln_Q minus potential ln_QN); ~bit-identical to prior 4-sector form (~1e-13)
	yhat_au = ln_Q - ln_QN;

	[blockname='',name='yhat_nm']
	// non-mining-market gap: additive narrowing (yhat_dom minus mining demand, no renormalisation, BK-stable);
	// cointegrating realized-minus-potential gap, error-corrects to ln_QN_nm (mean-reverts, level persists)
	// h_pac read yhat_nm(-1); belief self-consistency REGEN still pending (Stage-2).
	// PATH-B: free near-unit-root demand accumulator REPLACED by STATIONARY AR(rho_ynm) gap with
	// LAGGED forcing (breaks the within-period yhat_dom->yhat_au->demand cycle; mean-reverts to 0).
	// yhat_nm = BELIEF-ONLY proxy the h_pac PAC expectations read (realized gap = yhat_nm_resid).
	// Kept as the DAMPED proxy; the self-consistent belief law amplifies monetary -0.408->-1.405%.
	yhat_nm = rho_ynm * yhat_nm(-1) + (yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q);
	ln_q_nm_real = ln_QN_nm + yhat_nm_resid / w_qn_nm;   // reporting-only realized non-mining-mkt output
	// Mining utilisation gap: SUPPLY-driven AR(1) around capacity, insignificant ToT response.
	[blockname='',name='q_m_gap']
	// + psi_qm_wd*yhat_us(-1): QUANTITY world-demand leg (psi_qm PRICE channel stays 0).
	q_m_gap = rho_qm * q_m_gap(-1) + psi_qm * pcom_gap + psi_qm_wd * yhat_us(-1) + eps_q_m;
	[blockname='',name='yhat_nmk_gap']
	// realized non-market gap: +beta_nmk_c (consumption->private health/edu demand) +beta_nmk_xed (intl-education world-demand)
	yhat_nmk_gap = rho_nmk * yhat_nmk_gap(-1) + beta_nmk_xed * yhat_us + beta_nmk_c * yhat_nm_resid(-1) + eps_nmk;
	[blockname='',name='yhat_dw_gap']
	// realized dwelling util gap; +beta_dw_c = consumption->dwellings demand link
	yhat_dw_gap = rho_dw * yhat_dw_gap(-1) + psi_dw * ph_gap(-1) + beta_dw_c * yhat_nm_resid(-1) + eps_q_dw;

	[blockname='',name='i_gap']
	// Policy rule: alpha_i=0.3001<1 (AU E-SAT estimate); nominal anchoring carried by exogenous pibar_au.
	i_gap =  lambda_i * i_gap(-1) + (1 - lambda_i) * (alpha_i_live * pi_au_gap(-1) + beta_i * yhat_au(-1)) + eps_i;   // alpha_i_live = alpha_i; STRONG_TAYLOR=1 -> 1.04 (live rule only)

	[blockname='',name='pi_au']
	// CPI as structural aggregate of food/energy/core deflators (FR-BDF §4.7);
	// + w_cpi_rent*(pibar_au + pi_Q_dw) rent leg (pi_Q_dw deviation-form, SS-exact).
	pi_au = w_cpi_food * pi_au_food + w_cpi_energy * pi_au_energy + w_cpi_rent * (pibar_au + pi_Q_dw) + (1 - w_cpi_food - w_cpi_energy - w_cpi_rent) * pi_au_core;

[blockname='',name='def_p_C_level']
	// accumulates consumption-deflator gap so pi_c error-corrects to p_C_star_level (FR-BDF Eq 80)
	p_C_level = p_C_level(-1) + (pi_c - pibar_au) + pi_ss_au;   // B2 trending offset (LT_P)

[blockname='',name='def_p_M_level']
	p_M_level = p_M_level(-1) + (pi_m - pibar_au) + pi_ss_au;   // B2 trending offset (LT_P)

[blockname='',name='def_p_C_star_level']
	// CPI LR target uses non-energy import price (wp1044 Eq 52; energy enters via gamma_oil)
	p_C_star_level = (1 - omega_pc) * pQ_level_nm + omega_pc * p_M_ne_level;

	// BI deflator level accumulator + LR target (wp1044 §3.6.3 Eq 55)
	[blockname='',name='def_p_IB_level']
	p_IB_level = p_IB_level(-1) + (pi_ib - pibar_au) + pi_ss_au;   // B2 trending offset (LT_P)

	[blockname='',name='def_p_IB_star_level']
	p_IB_star_level = omega_pib * pQ_level_nm + (1 - omega_pib) * p_M_level;

	// Housing-inv deflator level accumulator + LR target (wp1044 §3.6.2 Eq 54)
	[blockname='',name='def_p_IH_level']
	p_IH_level = p_IH_level(-1) + (pi_ih - pibar_au) + pi_ss_au;   // B2 trending offset (LT_P)

	[blockname='',name='def_p_IH_star_level']
	p_IH_star_level = omega_pih * pQ_level_nm + (1 - omega_pih) * p_M_level;

	[blockname='',name='yhat_us']
	yhat_us =  lambda_q_us * yhat_us(-1) + eps_q_us;

	[blockname='',name='pi_us_gap']
	pi_us_gap =  lambda_pi_us * pi_us_gap(-1) + kappa_pi_us * yhat_us(-1) + eps_pi_us;

	[blockname='',name='ibar']
	ibar =  lambda_ibar * ibar(-1) + (1 - lambda_ibar) * i_ss + eps_ibar;

	[blockname='',name='pibar_au']
	// W5: endogenous inflation anchor (ECB-BASE eq71). The LR target the anchor reverts to is now a
	// blend of pi_ss_au and LAGGED realized inflation pi_au(-1), so persistent inflation surprises
	// partially de-anchor pibar_au. Persistence lambda_pibar=0.93 UNCHANGED (SS-exact since pi_au=pi_ss_au
	// at SS; backward since pi_au(-1) is predetermined). Belief VAR still treats pibar_au as the old
	// anchor (small documented seam; full belief-companion regen GATED -- omega kept small so the realized
	// de-anchoring loading (1-lambda_pibar)*omega_pibar=0.021 stays well inside the thin eig band).
	pibar_au =  lambda_pibar * pibar_au(-1) + (1 - lambda_pibar) * ((1 - omega_pibar) * pi_ss_au + omega_pibar * pi_au(-1)) + eps_pibar_au;

	[blockname='',name='pibar_us']
	pibar_us =  lambda_pibar_us * pibar_us(-1) + (1 - lambda_pibar_us) * pi_ss_us + eps_pibar_us;

	[blockname='',name='piQ']
	// Phase 2 (nominal-PxQ GO-LIVE): DIVISIA GDP deflator — current-nominal-share-weighted sector VA inflation rather than
	// the FIXED w_pq_* composite. The +(1/100)*Sum term is the reweighting correction = LAGGED nominal-VA-share DEVIATION
	// (share_Q*_nom/100) x sector VA inflation. It is SECOND-ORDER (deviation x deviation) => IDENTICALLY ZERO at order=1
	// (production stays bit-identical), and goes LIVE at order>=2: a permanent ToT shift that raises a sector's nominal
	// share then makes the GDP deflator (and, via piQ, the component deflators/CPI/beliefs) weight that sector's price more
	// -- the FR-BDF/ECB-MC current-weighted deflator. Lagged share-weights (the plan's guard against contemporaneous loops).
	// B2-integrated: pQ_level now trends pi_ss_au, so (pQ_level - pQ_level(-1)) already carries pi_ss_au => drop the
	// explicit +pi_ss_au. The Divisia diffs subtract the constant trend (pi_ss_au for the LT_P legs pQ_level_nm/p_Qg;
	// 0 for the driftless LT_RW legs p_Qm/p_Qdw) so each is the CYCLICAL sector inflation (SS=0) => the reweighting
	// term stays a deviation*deviation product (2nd-order, zero at order 1) exactly as before. Bit-identical.
	piQ =  (pQ_level - pQ_level(-1))
	      + (1/100)*( share_Qnm_nom(-1) *(pQ_level_nm - pQ_level_nm(-1) - pi_ss_au)
	                + share_Qm_nom(-1)  *(p_Qm_level  - p_Qm_level(-1))
	                + share_Qnmk_nom(-1)*(p_Qg_level  - p_Qg_level(-1) - pi_ss_au)
	                + share_Qdw_nom(-1) *(p_Qdw_level - p_Qdw_level(-1)) );

	[blockname='',name='piQ_dom']
	// DOMESTIC VA-price inflation = pQ_level EXCLUDING mining slice (export prices households never pay),
	// renormalized to the domestic basket. Consumed by food/trimmed-mean/pi_c SR; producer-side stays on aggregate piQ.
	piQ_dom = ((pQ_level - pQ_level(-1) - pi_ss_au) - w_pq_m * (p_Qm_level - p_Qm_level(-1))) / (1 - w_pq_m) + pi_ss_au;   // B2-integrated: subtract the pi_ss_au trend from the now-trending pQ_level diff (p_Qm driftless) => bit-identical

	[blockname='',name='dln_c']
	dln_c =  (ln_c_level - ln_c_level(-1)) + g_y;   // BGP reporting drift

	[blockname='',name='dln_ib']
	dln_ib =  (ln_ib_level - ln_ib_level(-1)) + g_ib;   // dd-GATEWAY: SS=g_ib (matches SS-block + (dln_ib-g_ib) consumers)

	[blockname='',name='dln_ih']
	dln_ih =  (ln_ih_level - ln_ih_level(-1)) + g_ih;   // dd-GATEWAY: SS=g_ih (matches SS-block + (dln_ih-g_ih) consumers)

	[blockname='',name='dln_n']
	dln_n =  (ln_n_level - ln_n_level(-1)) + g_pop;   // BGP: employment grows at g_pop

	[blockname='',name='dln_k']
	// exact log-linear PIM weights: dln_k = (1-d)/(1+g)*dln_k(-1) + (I/K)/(1+g)*dln_i, BGP I/K = g+d
	dln_k =  (1 - delta_k - g_y/100) * dln_k(-1) + (delta_k + g_y/100) * (dln_ib - g_ib);

	[blockname='',name='ln_QN']
	ln_QN =  ln_QN(-1) + dln_y_star;
	[blockname='',name='ln_QN_cyc']
	ln_QN_cyc = ln_QN_cyc(-1) + (dln_y_star - g_y);   // Fix-C de-drift

	// === PHASE 2 (industry split): sector potential-output growth + the MINING supply block ===
	// Mining = thin SUPPLY block: commodity-price (ToT) gap -> lumpy mining inv -> mining capital ->
	// capacity RATCHET for mining potential (capital lag h_m=4). NO PAC, NO factor-cost FOC, NO hysteresis.
	// nmk/dw still use the aggregate CES potential as a PLACEHOLDER. dln_y_star = VA-weighted sum of the
	// four sector growths => ln_QN_recon == ln_QN by construction.

	// -- commodity-price (terms-of-trade) gap: stationary level-gap accumulator of dln_pcom --
	[blockname='',name='pcom_gap']
	pcom_gap = rho_pcomgap * pcom_gap(-1) + dln_pcom;
	[blockname='',name='tot_gap']
	tot_gap = pcom_gap;     // mining terms-of-trade proxy (reporting alias)

	// -- mining investment: ECM toward a quasi-rent cash-flow target; tiny domestic-rate channel --
	// Target reads the cash flow to REPRODUCIBLE capital (s_rent_m=0.50 = resource rent to the fixed factor);
	// theta_ibm_cf = theta_ibm/(1-s_rent_m) is an EXACT reparam of the M9 estimate (IRF unchanged).
	// Block is FRACTION-internal (coupling-rescale): /100 at the two percent inputs, x100 at the capacity ratchet.
	[blockname='',name='cf_ibm_gap']
	cf_ibm_gap = (1 - s_rent_m) * pcom_gap;
	[blockname='',name='ib_m_hat']
	ib_m_hat = theta_ibm_cf * (cf_ibm_gap / 100) - sigma_ibm * (i_gap / 100);
	[blockname='',name='dln_ib_m']
	dln_ib_m = b0_ibm * (ib_m_hat(-1) - ln_ib_m_cyc(-1)) + b1_ibm * dln_ib_m(-1) + b3_ibm * (dln_pcom / 100) + eps_ib_m;   // EC reads the de-drifted companion (= production ln_ib_m_level) so the now-trending level doesn't blow the EC
	[blockname='',name='ln_ib_m_level']
	ln_ib_m_level = ln_ib_m_level(-1) + dln_ib_m + g_y;   // trending I(1) at g_y (ECB DE_BU_ITR-style); +g_y offset cancels detrend
	[blockname='',name='ln_ib_m_cyc']
	ln_ib_m_cyc = ln_ib_m_cyc(-1) + dln_ib_m;   // de-drifted (SS=0) companion = production ln_ib_m_level (carries the EC)
	[blockname='',name='p_Qm_level']
	p_Qm_level = p_Qm_level(-1) + pi_Q_m;

	// -- mining capital (perpetual inventory, mining depreciation delta_k_m) --
	[blockname='',name='dln_k_m']
	dln_k_m = (1 - delta_k_m - g_y/100) * dln_k_m(-1) + (delta_k_m + g_y/100) * dln_ib_m;   // BGP I/K = g+d loading
	[blockname='',name='ln_K_m']
	ln_K_m = ln_K_m(-1) + dln_k_m + g_y;   // trending I(1) at g_y (ECB capital-PIM-style); reporting-only, +g_y offset (bit-identical)

	// -- mining capacity ratchet: potential grows with lagged mining capital (kappa_qk_m=0.51, h_m=4) --
	// kappa_qk_m<1 = decreasing returns to reproducible mining capital; + dln_tfp = capital-augmenting (PEER-A effminc), SS-invariant.
	[blockname='',name='dln_y_star_m']
	// dep_m = optional resource-depletion wedge (default 0). Distributed time-to-build Sum_j=4..16 w_ttbJ*dln_k_m(-j), Sum w=1.
	// ln_QN_m is FRACTION-class (ratchet x100 removed 2026-06-14 -> corrects potential; honest commodity GDP ~+0.17%/1-std).
	dln_y_star_m   = g_qm + kappa_qk_m * ((w_ttb4*dln_k_m(-4) + w_ttb5*dln_k_m(-5) + w_ttb6*dln_k_m(-6)
	               + w_ttb7*dln_k_m(-7) + w_ttb8*dln_k_m(-8) + w_ttb9*dln_k_m(-9) + w_ttb10*dln_k_m(-10)
	               + w_ttb11*dln_k_m(-11) + w_ttb12*dln_k_m(-12) + w_ttb13*dln_k_m(-13) + w_ttb14*dln_k_m(-14)
	               + w_ttb15*dln_k_m(-15) + w_ttb16*dln_k_m(-16)) + dln_tfp) - dep_m;   // BGP: +g_y
	// non-mining-MARKET potential uses its OWN capital + share. dln_k_nm strips mining capital out of
	// aggregate dln_k at the investment-FLOW weight w_ib_m (FIX #4: not the stock weight w_k_m -> mining coeff 0).
	[blockname='',name='dln_k_nm']
	dln_k_nm = (dln_k - w_ib_m * dln_k_m) / (1 - w_ib_m);
	[blockname='',name='dln_y_star_nm']
	dln_y_star_nm  = g_qnm + alpha_nm * dln_k_nm + (1 - alpha_nm) * (dln_n_star_bar - (yhat_nonfarm - yhat_nonfarm(-1))) + dln_tfp + kappa_xq * (dln_wdr - g_world) - kappa_unm * (u_star_gap - u_star_gap(-1)) / 100;   // dd-GATEWAY A1 intercept g_qnm; PATH-B: no hysteresis; +kappa_xq export-capacity; AG CARVE preserves PATH-B cancellation; W3: -kappa_unm*Delta(u_star_gap)/100 = trend-NAIRU lowers potential growth (SS=0 since Delta u_star=0)
	[blockname='',name='dln_y_star_nmk']
	// govt OWN-PRODUCTION leg: theta_g_nmk = w_nm_g*w_g/w_qn_nmk (w_nm_g=0.5817 = non-market VA content of G);
	// own-production raises non-market ACTUAL and POTENTIAL VA one-for-one, no gap.
	// + nmk_trend = NDIS/care-economy trend leaf (rho_nt=0.95 calibrated).
	// + kappa_qk_g*dln_k_g(-1) = PUBLIC-CAPITAL -> public-services capacity channel (at cost, slow hump, SS=0).
	dln_y_star_nmk = g_y + theta_g_nmk * (dln_g - g_g) + kappa_qk_g * dln_k_g(-1) + nmk_trend + eps_y_nmk;   // BGP: +g_y
	// public-capital PIM + reporting leaf. Driver = govt-investment flow (dln_ig); ln_K_g feeds nothing live.
	[blockname='',name='dln_k_g']
	dln_k_g = (1 - delta_k_g - g_y/100) * dln_k_g(-1) + (delta_k_g + g_y/100) * (dln_ig - g_g);
	[blockname='',name='ln_K_g']
	ln_K_g = ln_K_g(-1) + dln_k_g + g_y;   // trending I(1) at g_y (ECB public-capital PIM); reporting-only, +g_y offset (bit-identical)
	[blockname='',name='nmk_trend']
	nmk_trend = rho_nt * nmk_trend(-1) + eps_nt;
	[blockname='',name='ln_QN_g']
	// cumulated GDP-P contribution of the own-production G slice (= w_nm_g*w_g per pp of G growth);
	// subtracted from ln_QN inside c_hat (tax-financed provision is not net private income)
	ln_QN_g = ln_QN_g(-1) + w_qn_nmk * theta_g_nmk * (dln_g - g_g);
	[blockname='',name='dln_y_star_dw']
	dln_y_star_dw  = g_y + dln_y_star_dw_rep;   // BGP: +g_y; Production-of-Rent ratchet into potential (live monetary channel, reverts)
	// mining VA (reporting) = mining potential + utilisation gap
	[blockname='',name='ln_Q_m']
	// ln_QN_m now FRACTION-class (ratchet x100 removed); q_m_gap x100 removed too
	ln_Q_m = ln_QN_m + q_m_gap;
	// mining VA growth feeds employment (resource-export link wired in Phase 3); thin output-derived
	// mining employment (NO PAC); world-price-taker mining VA deflator (full commodity pass-through).
	[blockname='',name='dln_Q_m']
	dln_Q_m = ln_Q_m - ln_Q_m(-1);
	// + PEER-A NEMIN short-run investment-rate accelerator a3_nem*(dln_ib_m-dln_k_m): build-phase mining
	//   hiring leads VA. Backward leaf (predetermined) => no forward jumper, n_exp stays 5.
	[blockname='',name='ln_N_m']
	// ln_N_m feeds ln_n_level (fraction composite) at share_n_m => NOT IRF-neutral.
	ln_N_m = ln_N_m(-1) + n_q_m * (dln_Q_m - g_qm) + a3_nem * (dln_ib_m - dln_k_m);
	// mining wage-premium SATELLITE (reporting only; feeds nothing live)
	[blockname='',name='pi_w_m']
	pi_w_m = rho_wm * pi_w_m(-1) + (1 - rho_wm) * pi_w + theta_wm * (100 * (dln_ib_m - dln_k_m)) + eps_wm;
	// public-sector wage follower satellite (additive; aggregate pi_w never recomposed)
	[blockname='',name='pi_w_nmk']
	pi_w_nmk = rho_wnmk * pi_w_nmk(-1) + (1 - rho_wnmk) * pi_w + eps_wnmk;
	[blockname='',name='pi_Q_m']
	// mining VA deflator = USD commodity index at nominal FX; live via pQ_level -> piQ -> pi_c/pi_w
	pi_Q_m = rho_pQm * pi_Q_m(-1) + alpha_pQm * (dln_pcom + e_level - e_level(-1) + eps_tot_perm) + alpha_pQm1 * (dln_pcom(-1) + e_level(-1) - e_level(-2));   // Phase 1: + eps_tot_perm in the contemp pass-through -> a permanent ToT shift durably lifts the mining VA deflator (full world-price-taker pass-through)
	[blockname='',name='ln_QN_m']
	// LEVEL production function (mining capacity): decreasing-returns reproducible capital (kappa_qk_m<1, time-to-build
	// smoothed) + capital-augmenting TFP; the rest of the g_qm trend via ln_pot_trend. = int(dln_y_star_m), bit-identical.
	ln_QN_m   = kappa_qk_m * ((w_ttb4*ln_K_m(-4) + w_ttb5*ln_K_m(-5) + w_ttb6*ln_K_m(-6)
	               + w_ttb7*ln_K_m(-7) + w_ttb8*ln_K_m(-8) + w_ttb9*ln_K_m(-9) + w_ttb10*ln_K_m(-10)
	               + w_ttb11*ln_K_m(-11) + w_ttb12*ln_K_m(-12) + w_ttb13*ln_K_m(-13) + w_ttb14*ln_K_m(-14)
	               + w_ttb15*ln_K_m(-15) + w_ttb16*ln_K_m(-16)) + ln_tfp) + (1 - kappa_qk_m) * ln_pot_trend
	               + kappa_qk_m * g_y * (4*w_ttb4 + 5*w_ttb5 + 6*w_ttb6 + 7*w_ttb7 + 8*w_ttb8 + 9*w_ttb9 + 10*w_ttb10
	                 + 11*w_ttb11 + 12*w_ttb12 + 13*w_ttb13 + 14*w_ttb14 + 15*w_ttb15 + 16*w_ttb16);   // absorbs the time-to-build lag-offsets of trending ln_K_m (constant => bit-identical); dep_m=0 default
	[blockname='',name='ln_QN_m_cyc']
	ln_QN_m_cyc = ln_QN_m_cyc(-1) + (dln_y_star_m - g_qm);   // de-drifted (mining capacity trends at g_qm; SS=0)
	// === FR-BDF CES PRODUCTION FUNCTION (non-mining market), level form (2026-06-18) ===========================
	// ln_QN_nm (potential VA) = the GENUINELY NONLINEAR CES (FR-BDF wp736 Eq.43), intensive/normalized form. sigma_nm=0.545
	// now BITES IN THE AGGREGATOR (capital-labour substitution curvature), not only in the factor demands / VA-price frontier
	// (gamma_ulc_nm/gamma_uck_nm, ib_hat). Intensive form q=Q/(E.H.N): ln q = (s/(s-1))*log[ a*k^((s-1)/s) + (1-a) ], k=K/N_eff
	// (written below with k in logs). NORMALIZED at k*=1 (z*=ln_K_nm-ln_N_eff=0 at SS, verified ys: K=N=Q=0) so the local
	// capital share is exactly alpha_nm and the level pins to 0 with NO extra constant (lnk_star=0, ces_const=0; if a future
	// change makes ys K!=N, re-pin). ln_tfp (Hicks-neutral), export-capacity and trend-NAIRU stay ADDITIVE (not K-L inputs).
	// Effective labour ln_N_eff trends g_y (labour-augmenting) => the CES trends g_y with no alpha_nm-vs-alpha_k wedge.
	// ★ ORDER-1 BIT-IDENTICAL: g'(0)=alpha_nm => to first order this log-linearizes EXACTLY to alpha_nm*ln_K_nm +
	// (1-alpha_nm)*ln_N_eff (the prior share-weighted form). The CES curvature is a pure 2nd-order term (wedge ~
	// 1/2*a(1-a)*((s-1)/s)*z^2; s<1 => potential rises LESS under capital deepening than Cobb-Douglas) -- INVISIBLE to Dynare
	// order=1 (all production gates stay bit-identical), VISIBLE only under the nonlinear backward solve (report_nl_irfs.m /
	// check_nl.m, NL_ROWS=2). This is the P-C model change; the nonlinear reporting PATH (P-A/P-B) was built+validated+gated first.
	[blockname='',name='ln_K_nm']
	ln_K_nm  = ln_K_nm(-1)  + dln_k_nm + g_y;                                                  // non-mining-market capital LEVEL (trends g_y)
	[blockname='',name='ln_N_eff']
	ln_N_eff = ln_N_eff(-1) + (dln_n_star_bar - (yhat_nonfarm - yhat_nonfarm(-1))) + g_y;       // effective-labour LEVEL (labour-augmenting, trends g_y)
	[blockname='',name='ln_wdr_dd']
	ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world);                                            // de-drifted world demand (export-capacity CES leg; SS=0)
	// shared BGP-trend intercept as a LEVEL (= g_y*t), used by the sector level-production functions below so each
	// ln_QN_X trends g_y with the input-level contributions carrying the rest. Deterministic trend (LT_Y).
	[blockname='',name='ln_pot_trend']
	ln_pot_trend = ln_pot_trend(-1) + g_y;
	// non-market trend/shock residual LEVEL = int(nmk_trend + eps_y_nmk) (the non-capital, non-govt part of nmk potential).
	[blockname='',name='ln_nmk_resid']
	ln_nmk_resid = ln_nmk_resid(-1) + nmk_trend + eps_y_nmk;
	[blockname='',name='ln_QN_nm']
	ln_QN_nm  = ln_N_eff + (sigma_nm/(sigma_nm - 1)) * log( alpha_nm * exp(((sigma_nm - 1)/sigma_nm) * (ln_K_nm - ln_N_eff)) + (1 - alpha_nm) ) + ln_tfp + kappa_xq * ln_wdr_dd - kappa_unm * u_star_gap / 100;   // GENUINE NONLINEAR CES (intensive, k*=1)
	// dln_y_star_nm (growth, kept above) still feeds the VA-weighted aggregate dln_y_star + the de-drifted companion below.
	// ln_QN_nm_cyc reads dln_y_star_nm (the LINEAR share-weighted growth), so the cyclical-gap machinery is unchanged and the
	// CES nonlinearity is CONFINED TO THE LEVEL ln_QN_nm (matches FR-BDF: potential nonlinear, gap dynamics linear). Hence
	// ln_QN_nm - ln_QN_nm(-1) == dln_y_star_nm to FIRST ORDER (differs only by the 2nd-order CES curvature wedge).
	[blockname='',name='ln_QN_nm_cyc']
	ln_QN_nm_cyc = ln_QN_nm_cyc(-1) + (dln_y_star_nm - g_qnm);   // de-drifted (non-mining-mkt capacity trends at g_qnm; SS=0)
	[blockname='',name='ln_QN_nmk']
	// LEVEL production function (non-market): govt own-production + public-capital capacity + the care-economy/NDIS
	// residual; rest of the g_y trend via ln_pot_trend. = int(dln_y_star_nmk), bit-identical.
	ln_QN_nmk = theta_g_nmk * ln_G + kappa_qk_g * ln_K_g(-1) + ln_nmk_resid + (1 - theta_g_nmk - kappa_qk_g) * ln_pot_trend + kappa_qk_g * g_y;   // +kappa_qk_g*g_y absorbs the lag-offset of trending ln_K_g(-1)
	// === NON-MARKET public (O+P+Q) VA level + PEER-A HUC Leontief employment leaf ===
	// Recursive backward leaves (no forward jumper; n_exp stays 5). ln_N_nmk feeds ln_n_level
	// at share_n_nmk (additive carve-out) => NOT IRF-neutral.
	[blockname='',name='ln_Q_nmk']
	ln_Q_nmk = ln_QN_nmk + yhat_nmk_gap;
	[blockname='',name='dln_Q_nmk']
	dln_Q_nmk = ln_Q_nmk - ln_Q_nmk(-1);
	[blockname='',name='ln_N_nmk']
	// trend top-up makes total trend->employment loading ~1 (Leontief); cyclical loading stays n_q_nmk
	ln_N_nmk = ln_N_nmk(-1) + n_q_nmk * (dln_Q_nmk - g_y) + (1 - n_q_nmk) * nmk_trend;
	// === AGRICULTURE (farm) quasi-industry — PEER-A GAG = GAGU + GRAIN, LIVE (Phase 2) ===
	// Farm VA = supply potential (GAGU = ln_QN_ag) + the rainfall/weather gap (GRAIN = yhat_ag_gap,
	// ACYCLICAL; eps_ag = rainfall innovation). w_qn_ag carved from market weight; yhat_au inherits
	// w_qn_ag*yhat_ag_gap; ln_N_ag wired into ln_N via share_n_ag carve.
	[blockname='',name='dln_y_star_ag']
	dln_y_star_ag = g_y + eps_y_ag;   // ag potential growth (GAGU); BGP +g_y
	[blockname='',name='ln_QN_ag']
	ln_QN_ag = ln_QN_ag(-1) + dln_y_star_ag;   // ag potential level (GAGU); de-drifted, SS=0
	[blockname='',name='yhat_ag_gap']
	yhat_ag_gap = rho_ag * yhat_ag_gap(-1) + eps_ag;   // GRAIN/weather gap (rainfall-driven, ACYCLICAL)
	[blockname='',name='ln_Q_ag']
	ln_Q_ag = ln_QN_ag + yhat_ag_gap;   // realized farm VA = GAGU + GRAIN = GAG
	[blockname='',name='dln_Q_ag']
	dln_Q_ag = ln_Q_ag - ln_Q_ag(-1);
	[blockname='',name='ln_N_ag']
	ln_N_ag = ln_N_ag(-1) + n_q_ag * (dln_Q_ag - g_y);   // Leontief farm-employment leaf (mirror ln_N_nmk)
	[blockname='',name='ln_QN_dw']
	// LEVEL production function (dwellings / production-of-rent): dwelling-capital capacity (kappa_qh) + the rest of the
	// g_y trend via ln_pot_trend. = int(dln_y_star_dw), bit-identical.
	ln_QN_dw  = kappa_qh * ln_K_dw(-1) + (1 - kappa_qh) * ln_pot_trend + kappa_qh * g_y;   // +kappa_qh*g_y absorbs the 1-period lag-offset of trending ln_K_dw (constant => bit-identical)
	// === DWELLINGS quasi-industry — PEER-A Production-of-Rent capacity (REPORT-ONLY, bit-identical) ===
	// All eqs are recursive leaves feeding nothing in the aggregate identities. Params: estimate_dwelling_supply.py.
	// [A] dwelling capital accumulator: residential construction (dln_ih PAC) -> dwelling STOCK (mirror dln_k_m).
	[blockname='',name='dln_k_dw']
	dln_k_dw = (1 - delta_h - g_y/100) * dln_k_dw(-1) + (delta_h + g_y/100) * (dln_ih - g_ih);   // BGP I/K = g+d loading
	[blockname='',name='ln_K_dw']
	ln_K_dw = ln_K_dw(-1) + dln_k_dw + g_y;   // trending I(1) at g_y (ECB DE_SKHR residential-capital PIM); reporting-only, +g_y offset (bit-identical)
	// housing demand-pressure: mean-reverting dwellings-per-capita gap (+ = shortage ~ inverse vacancy).
	// Fraction class; SS=0. rho_hd=0.7140; house-price leg (alpha_ph_hd) closes the loop via construction.
	[blockname='',name='hd_gap']
	hd_gap = rho_hd * hd_gap(-1) + (dln_pop_bar - dln_k_dw);
	// [B] Production of Rent (PEER-A cre=xrcre*kdw(-1)): dwelling-services potential ~ lagged dwelling capital (capital-only).
	[blockname='',name='dln_y_star_dw_rep']
	dln_y_star_dw_rep = kappa_qh * dln_k_dw(-1);
	// [D] rent / dwelling-services VA deflator (wage cost-pass-through; deviation space SS=0).
	[blockname='',name='pi_Q_dw']
	pi_Q_dw = rho_pdw * pi_Q_dw(-1) + phi_w_pdw * pi_w_gap + eps_pdw;
	[blockname='',name='p_Qdw_level']
	p_Qdw_level = p_Qdw_level(-1) + pi_Q_dw;
	// dwelling-services VA (reporting): ln_QN_dw + (placeholder) yhat_dw_gap.
	[blockname='',name='ln_Q_dw']
	ln_Q_dw = ln_QN_dw + yhat_dw_gap;
	[blockname='',name='ln_QN_recon']
	ln_QN_recon = w_qn_m * ln_QN_m + w_qn_nm * ln_QN_nm + w_qn_nmk * ln_QN_nmk + w_qn_dw * ln_QN_dw + w_qn_ag * ln_QN_ag;   // 5-way partition sums to 1; keeps ln_QN_recon==ln_QN

	[blockname='',name='ln_Q']
	// GDP built BOTTOM-UP (ECB-MC primitive) as sum of sector VA contributions + inventories, NOT potential+gap:
	// mining + market (w_qn_nm*ln_QN_nm + yhat_nm_resid) + non-market + dwellings + inventories (iv_gap) + agriculture.
	// gap yhat_au = ln_Q - ln_QN (:2148) is the residual.
	ln_Q = w_qn_m * ln_Q_m + w_qn_nm * ln_QN_nm + yhat_nm_resid + w_qn_nmk * ln_Q_nmk + w_qn_dw * ln_Q_dw + iv_gap + w_qn_ag * ln_Q_ag;   // yhat_au inherits w_qn_ag*yhat_ag_gap

	// === NOMINAL P*Q OVERLAY (Phase P0, REPORTING-ONLY, bit-identical) =========================================
	// First step of the FR-BDF/ECB-MC nominal-aggregate migration (NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md).
	// Builds ENDOGENOUS nominal VA & trade SHARE DEVIATIONS as leaf reporting vars: share_i = w_i*(nom_i - nom_GDP),
	// nom_i = (real volume) + (deflator level) in logs, nom_GDP = ln_Q + pQ_level. In a linearised model the share
	// aggregator weights ARE the SS shares (w_qn_*/w_x/w_m), so these report the FIRST-ORDER share MOVEMENT: how the
	// nominal composition reweights when relative prices/volumes move (e.g. a commodity boom raises the mining VA
	// deflator p_Qm_level -> share_Qm_nom > 0). Feeds NOTHING live (pure reporting) -> all live IRFs bit-identical.
	// UNITS (two-class doctrine): volume levels (ln_Q_*, ln_x/m_level) are FRACTION-class (log) -> x100 to pp; price
	// levels (p_*_level, pQ_level) are PERCENT-class (accumulate percent inflation) -> already pp, x1. So each share-dev
	// (pp) = 100*w_i*(vol_i - ln_Q) + w_i*(price_i - pQ_level). AG VA-deflator uses pQ_level_nm as a P0 proxy (-> P0b).
	[blockname='',name='share_Qm_nom']
	share_Qm_nom   = 100*w_qn_m  *(ln_Q_m   - ln_Q) + w_qn_m  *(p_Qm_level  - pQ_level);
	[blockname='',name='share_Qnm_nom']
	share_Qnm_nom  = 100*w_qn_nm *(ln_QN_nm - ln_Q) + w_qn_nm *(pQ_level_nm - pQ_level);
	[blockname='',name='share_Qnmk_nom']
	share_Qnmk_nom = 100*w_qn_nmk*(ln_Q_nmk - ln_Q) + w_qn_nmk*(p_Qg_level  - pQ_level);
	[blockname='',name='share_Qdw_nom']
	share_Qdw_nom  = 100*w_qn_dw *(ln_Q_dw  - ln_Q) + w_qn_dw *(p_Qdw_level - pQ_level);
	[blockname='',name='share_Qag_nom']
	share_Qag_nom  = 100*w_qn_ag *(ln_Q_ag  - ln_Q) + w_qn_ag *(pQ_level_nm - pQ_level);
	[blockname='',name='share_VA_sum_nom']
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;   // closure check (~0; residual = yhat_nm_resid+iv_gap + w_pq-vs-w_qn wedge)
	[blockname='',name='share_x_nom']
	share_x_nom = 100*w_x*(ln_x_level - ln_Q) + w_x*(p_X_level - pQ_level);
	[blockname='',name='share_m_nom']
	share_m_nom = 100*w_m*(ln_m_level - ln_Q) + w_m*((w_m_ne*p_M_ne_level + w_m_e*p_M_e_level) - pQ_level);
	// --- P0b: expenditure-side nominal share-devs (C/IB/IH/G/IG) ---
	// Same units doctrine: 100*w*(volume - ln_Q) [fraction->pp] + w*(price - pQ_level) [percent, already pp]. Reuses the
	// EXISTING deflator levels (p_C_level, p_IB_level/p_IH_level [def at :1781/:1788], p_Qg_level for govt). Expenditure
	// weights (w_c..w_gi,w_x,-w_m) sum to 1, so the components share GDP (sum ~ sd_gap statistical discrepancy).
	[blockname='',name='share_c_nom']
	share_c_nom  = 100*w_c *(ln_C  - ln_Q) + w_c *(p_C_level  - pQ_level);
	[blockname='',name='share_ib_nom']
	share_ib_nom = 100*w_ib*(ln_IB - ln_Q) + w_ib*(p_IB_level - pQ_level);
	[blockname='',name='share_ih_nom']
	share_ih_nom = 100*w_ih*(ln_IH - ln_Q) + w_ih*(p_IH_level - pQ_level);
	[blockname='',name='share_g_nom']
	share_g_nom  = 100*w_gc*(ln_G  - ln_Q) + w_gc*(p_Qg_level - pQ_level);   // govt consumption (deflator = p_Qg_level)
	[blockname='',name='share_ig_nom']
	share_ig_nom = 100*w_gi*(ln_IG - ln_Q) + w_gi*(p_Qg_level - pQ_level);   // govt investment (govt-deflator proxy)
	[blockname='',name='share_E_sum_nom']
	share_E_sum_nom = share_c_nom + share_ib_nom + share_ih_nom + share_g_nom + share_ig_nom + share_x_nom - share_m_nom;   // expenditure closure check (~sd_gap; imports enter with MINUS)
	// === end NOMINAL P*Q OVERLAY (P0) =========================================================================

	[blockname='',name='ln_C_star']
	ln_C_star =  ln_C_star(-1) + dln_c_star_bar + g_c;   // §3a trending(LT_Y): +g_c offset cancels detrend => bit-identical

	[blockname='',name='ln_C']
	ln_C =  ln_C_star + ln_c_level;

	[blockname='',name='ln_IB_star']
	ln_IB_star =  ln_IB_star(-1) + dln_ib_star_bar + g_ib;   // §3a trending(LT_IB): +g_ib offset (bit-identical)

	[blockname='',name='ln_IB']
	ln_IB =  ln_IB_star + ln_ib_level;

	[blockname='',name='ln_IH_star']
	ln_IH_star =  ln_IH_star(-1) + dln_ih_star_bar + g_ih;   // §3a trending(LT_IH): +g_ih offset (bit-identical)

	[blockname='',name='ln_IH']
	ln_IH =  ln_IH_star + ln_ih_level;

	[blockname='',name='ln_N_star']
	ln_N_star =  ln_N_star(-1) + dln_n_star_bar + g_pop;   // trending I(1) at g_pop (LT_N); +g_pop offset cancels detrend => bit-identical. dln_n_star_bar (the labour-input growth feeding the production fn) is UNCHANGED.

	[blockname='',name='ln_N']
	ln_N =  ln_N_star + ln_n_level;

	[blockname='',name='ln_K']
	ln_K =  ln_K(-1) + dln_k + g_y;   // §3a trending(LT_Y): aggregate capital trends at g_y (K/Y constant); reporting-only (feeds nothing live) so the +g_y offset is purely representational. Bit-identical.

	[blockname='',name='ln_P_star']
	ln_P_star =  ln_P_star(-1) + (pibar_au - pi_ss_au);

	[blockname='',name='ln_P']
	ln_P =  ln_P_star + pQ_level;

	// === P-C (FR-BDF pricing port): FX-bearing price-level infrastructure (INERT — feeds nothing yet) ===
	// Permanent foreign-price / nominal-FX levels (backward accumulators off the gap manifold). Driven ONLY by
	// eps_pcm_f / eps_e_perm (orthogonal to eps_i) + the transitory s_gap delta, so a monetary shock makes zero
	// permanent FX movement (Q200 neutrality preserved). Will enter only deflator ECM targets, never a jumper/gap.
	// Random-walk permanent levels (single unit root each, like ln_P_star).
	[blockname='',name='pcm_f_level']
	pcm_f_level =  pcm_f_level(-1) + eps_pcm_f;

	[blockname='',name='e_level']
	// Cyclical inflation-differential leg TESTED AND REJECTED (imposes instantaneous quarterly PPP, flips the
	// commodity-currency response); SS differential lives in de_level's drift, cyclical adjustment in real s_gap.
	e_level =  e_level(-1) + eps_e_perm + (s_gap - s_gap(-1));

	// de_level: PPP-drift companion = balanced-growth drift (pi_ss_au - pi_ss_us, symbolic) + cyclical FX-growth
	// term. REPORTING-ONLY: referenced by no live equation, no lead, no own shock -> BK-neutral. Reported offline
	// as e_level + (pi_ss_au-pi_ss_us)*t (report_levels.m).
	[blockname='',name='de_level']
	de_level =  (pi_ss_au - pi_ss_us) + (s_gap - s_gap(-1));

	// Phase-2 (ll->dd) FISCAL reporting companions (feed NOTHING live -> BK-neutral). The substantive fiscal real
	// drift (dln_g SS=g_y) is BK-INFEASIBLE standalone (4 break paths) -> deferred to atomic Phase 3; dln_g stays a
	// stationary gap (SS=0). ln_G: balanced-growth LEVEL cumulating only the stationary dln_g gap (e_level idiom).
	// dln_G_rep: report-only realized govt-spending growth = stationary gap + drift (de_level idiom).
	[blockname='',name='ln_G']
	ln_G =  ln_G(-1) + dln_g;
	[blockname='',name='dln_G_rep']
	dln_G_rep =  (dln_g - g_g) + g_g;   // realized govt growth reports SS=g_g=0.857 (the new govt trend)

	[blockname='',name='pcm_aud_level']
	pcm_aud_level =  pcm_f_level + e_level;

	[blockname='',name='p_oil_usd_level']
	p_oil_usd_level =  p_oil_usd_level(-1) + dln_pcom + eps_tot_perm;   // Phase 1: + eps_tot_perm = PERMANENT ToT/commodity price-LEVEL innovation, ORTHOGONAL to the transitory cycle (NOT in pcom_gap) -> permanently re-levels the export & energy-import deflator targets (p_X_star_level/p_oil_aud_level) and hence the nominal shares; real gap stays neutral

	[blockname='',name='p_oil_aud_level']
	p_oil_aud_level =  p_oil_usd_level + e_level;

	[blockname='',name='dln_y_star']
	// aggregate potential growth = VA-weighted sum of the four sector potentials (single-sector CES now in dln_y_star_nm).
	dln_y_star =  w_qn_m * dln_y_star_m + w_qn_nm * dln_y_star_nm + w_qn_nmk * dln_y_star_nmk + w_qn_dw * dln_y_star_dw + w_qn_ag * dln_y_star_ag;   // + agriculture (SS=g_y => aggregate trend preserved)

	[blockname='',name='ln_tfp_LR']
	ln_tfp_LR =  ln_tfp_LR(-1) + eps_tfp_LR;

	[blockname='',name='ln_tfp']
	ln_tfp =  rho_tfp * ln_tfp(-1) + (1 - rho_tfp) * ln_tfp_LR;

	[blockname='',name='dln_tfp']
	dln_tfp =  ln_tfp - ln_tfp(-1);

	[blockname='',name='dln_prod']
	dln_prod =  dln_tfp / (1 - alpha_k);

	[blockname='',name='dln_ulc']
	dln_ulc =  pi_w - dln_prod;

	// ===== DEAD / REPORTING-ONLY (MD9 audit 2026-06-21) ==============================================
	// The 6 pv_*_aux AR(1) accumulators below are read by NO behavioural equation (SS=0; verified in the audit).
	// They are vestigial reduced-form belief proxies superseded by the b_*-shadow companion + frozen h-vectors.
	// KEPT (not deleted) to avoid a BK re-verification churn and because some coefficients (e.g. a_rKB_i) are SHARED
	// with the LIVE var_* belief laws and must stay declared. Safe to prune the equations+vars in a dedicated cleanup.
	[blockname='',name='pv_piQ_aux']
	pv_piQ_aux =  rho_pQ_aux * pv_piQ_aux(-1) + a_pQ_y * yhat_au(-1) + a_pQ_i * i_gap(-1) + a_pQ_pi * pi_au_gap(-1) + a_pQ_u * u_gap(-1) + a_pQ_w * pi_w_gap(-1);

	[blockname='',name='pv_n_aux']
	pv_n_aux =  rho_n_aux * pv_n_aux(-1) + a_n_y * yhat_au(-1) + a_n_i * i_gap(-1) + a_n_pi * pi_au_gap(-1) + a_n_u * u_gap(-1);

	[blockname='',name='pv_c_aux']
	pv_c_aux =  rho_c_aux * pv_c_aux(-1) + a_c_y * yhat_au(-1) + a_c_i * i_gap(-1) + a_c_pi * pi_au_gap(-1) + a_c_u * u_gap(-1);

	[blockname='',name='pv_ib_aux']
	pv_ib_aux =  rho_ib_aux * pv_ib_aux(-1) + a_ib_y * yhat_au(-1) + a_ib_pi * pi_au_gap(-1) + a_ib_u * u_gap(-1);

	[blockname='',name='pv_rKB_aux']
	pv_rKB_aux =  rho_rKB_aux * pv_rKB_aux(-1) + a_rKB_i * i_gap(-1);

	[blockname='',name='pv_ih_aux']
	pv_ih_aux =  rho_ih_aux * pv_ih_aux(-1) + a_ih_y * yhat_au(-1) + a_ih_i * i_gap(-1) + a_ih_pi * pi_au_gap(-1) + a_ih_u * u_gap(-1);

	[blockname='',name='u_gap']
	// u_gap defined STRUCTURALLY from labour-market accounting (FR-BDF §4.5.1): unemployment gap = negative of the
	// cyclical employment gap, with exogenous LF trend (ln_LF_gap=0) => u_gap = -ln_n_level. Supersedes the
	// Okun-shortcut form (implausible LR multiplier -2.4).
	// VA-price forecasting only; actual unemployment gap from labour-market accounting.
	u_gap = -ln_n_level + phi_lfp * lfp_gap;   // W3.2: participation (discouraged-worker) into the live unemployment gap (phi_lfp, R2-live)

	[blockname='',name='pv_u_gap']
@#if PVMODE_ugap == 0
	pv_u_gap = -0.063512674600*b_yhat_nm(-1) -0.010447682332*b_q_m_gap(-1) -0.007814342049*b_yhat_nmk_gap(-1) -0.041972326968*b_yhat_dw_gap(-1) +0.024151550226*b_i_gap(-1) +0.004112690830*b_pi_au_gap(-1) +0.259462424575*b_u_gap(-1) -0.068505199028*b_yhat_us(-1) +0.000014480612*(piQ(-1)-pi_ss_au) -0.000021661807*(pi_m(-1)-pi_ss_au) +0.000193839973*dln_pcom(-1);   // belief companion (regen via build_pv_var); piQ/pi_m in DEVIATION form (SS-exact)
@#else
	pv_u_gap =  (1 - beta_w) * u_gap + beta_w * pv_u_gap(+1);
@#endif

	[blockname='',name='pi_w']
	// kappa_spill term = aggregate mining build-phase wage spillover (estimated ~0). SS-exact; x100 = fraction->percent.
	pi_w =  lambda_w * pi_w(-1) + gamma_w * pi_c - kappa_w * pv_u_gap + kappa_w * (u_star_gap / 100) + (1 - lambda_w - gamma_w) * pibar_au + (1 - lambda_w) * dln_prod + kappa_spill * share_n_m * (100 * (dln_ib_m - dln_k_m)) - lambda_rw * rw_gap(-1) + eps_w;   // W3: +kappa_w*(u_star_gap/100) NAIRU leg; W8(b): -lambda_rw*rw_gap(-1) wage-norm EC (real wage above productivity last q dampens pi_w; rw_gap(-1) predetermined, 0 at SS)

	[blockname='',name='dln_n_star']
	dln_n_star =  rho_n_star * dln_n_star(-1) + (1 - rho_n_star) * dln_n_star_bar;

	[blockname='',name='dln_n_star_bar']
	// AG CARVE: reads the NON-FARM gap so a drought doesn't move the structural employment trend; monetary bit-identical.
	dln_n_star_bar =  (yhat_nonfarm - yhat_nonfarm(-1)) - dln_tfp / (1 - alpha_k) - lambda_hyst * sigma_ces * rw_gap + dln_pop_bar;

	[blockname='',name='u_star_gap']
	// W3 trend-NAIRU: exogenous, STATIONARY (rho_ustar<1) NAIRU-rate deviation (pp, SS=0). Feeds the wage-Phillips
	// slack as +kappa_w*(u_star_gap/100) (so slack = cyclical - NAIRU; NAIRU up -> less slack -> wages up) and
	// potential output as -kappa_unm*Delta(u_star_gap)/100 (NAIRU up -> potential down). Exogenous -> not in the
	// belief VAR -> NO regen; bit-identical for all non-eps_ustar shocks (mirror of the W6 ustp_gap seam).
	u_star_gap = rho_ustar * u_star_gap(-1) + eps_ustar;

	[blockname='',name='nairu_rep']
	nairu_rep = u_star_ss + u_star_gap;   // W3 report-only: time-varying NAIRU level (pp)

	[blockname='',name='lfp_gap']
	// W4-B2 participation-rate gap (FRACTION, SS=0): discouraged-worker feedback from the lagged
	// employment/unemployment gap (alpha_lfp_u<0). Stationary AR(1)+lagged forcing. DRIVEN LEAF:
	// feeds only the report-only u_meas_rep (live feedback into the wage-slack u_gap is GATED).
	lfp_gap = rho_lfp * lfp_gap(-1) + alpha_lfp_u * u_gap(-1) + eps_lfp;

	[blockname='',name='h_gap']
	// W4-B3 hours-per-worker gap (FRACTION, SS=0): labour hoarding (yhat_au(-1), alpha_h_y>0).
	// Purely cyclical (reads the lagged output gap only -> no leak into the heads trend/potential). DRIVEN LEAF.
	h_gap = rho_h * h_gap(-1) + alpha_h_y * yhat_au(-1) - lambda_h * (h_gap(-1) - h_star_gap(-1)) + eps_h;   // W3.1: EC to trend-hours target h_star_gap (lambda_h, R2-live)

	[blockname='',name='u_meas_rep']
	// W4 report-only: participation-adjusted measured unemployment-rate gap (pp). Discouraged-worker
	// withdrawal (lfp_gap<0 in a downturn) lowers measured u below the heads-only -100*ln_n_level.
	u_meas_rep = 100 * (-ln_n_level + lfp_gap);

	[blockname='',name='n_gap']
	n_gap =  n_gap(-1) + dln_n_star - (dln_n - g_pop);   // Fix-C de-drift (employment grows at g_pop)

	[blockname='',name='dln_n_1']
	dln_n_1 =  dln_n(-1);

	[blockname='',name='dln_n_2']
	dln_n_2 =  dln_n_1(-1);

	[blockname='',name='dln_n_3']
	dln_n_3 =  dln_n_2(-1);

	[blockname='',name='dln_c_star']
	dln_c_star =  rho_c_star * dln_c_star(-1) + (1 - rho_c_star) * dln_c_star_bar;

	[blockname='',name='pv_yh']
@#if PVMODE_yh == 0
	pv_yh = +0.149388198729*b_yhat_nm(-1) +0.024928833633*b_q_m_gap(-1) +0.019429442818*b_yhat_nmk_gap(-1) +0.076034994242*b_yhat_dw_gap(-1) -0.047773181890*b_i_gap(-1) -0.005865698381*b_pi_au_gap(-1) -0.296573726110*b_u_gap(-1) +0.140389787802*b_yhat_us(-1) -0.000017368561*(piQ(-1)-pi_ss_au) +0.000029695028*(pi_m(-1)-pi_ss_au) -0.000263141381*dln_pcom(-1) +0.399141630901*yh_ratio_hat(-1);   // belief companion (regen via build_pv_var); piQ/pi_m in DEVIATION form (SS-exact)
@#else
	pv_yh =  (1 - beta_c) * yh_ratio_hat + beta_c * pv_yh(+1);   // D1 (2026-06-23): discount the DISPOSABLE-INCOME gap (FR-BDF wp736 eq 60 PV(yH-ybar)), not the output gap yhat_au. yh_ratio_hat = income-to-output ratio gap. MCE jumper mirrors the VAR-companion flow (build_pv_var pv_yh row).
@#endif

	[blockname='',name='pv_r_lh_gap']
@#if PVMODE_rlh == 0
	// Option A (ECB-MC/FR-BDF-faithful): real lending-rate gap forecast via the real policy-rate gap; spread + term premium fixed.
	pv_r_lh_gap = +0.042212386037*b_yhat_nm(-1) +0.007044100924*b_q_m_gap(-1) +0.005490146797*b_yhat_nmk_gap(-1) +0.021485087554*b_yhat_dw_gap(-1) +0.207280028652*b_i_gap(-1) +0.084544108857*b_pi_au_gap(-1) +0.039669719353*b_yhat_us(-1) +0.000094494244*(piQ(-1)-pi_ss_au) -0.000161556803*(pi_m(-1)-pi_ss_au) +0.001431629562*dln_pcom(-1);   // belief companion (regen via build_pv_var); DEVIATION form (SS-exact)
@#else
	pv_r_lh_gap =  (1 - beta_c) * (i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au)) + beta_c * pv_r_lh_gap(+1);
@#endif

	[blockname='',name='dln_c_star_bar']
	// + tax drag (alpha_PAYG) + debt-service drag (alpha_DSR, Δ form, /100 fraction-vs-pp seam).
	dln_c_star_bar =  kappa_inc * (pv_yh - pv_yh(-1)) + alpha_c_r * ((i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au)) - (i_lh(-1) - pi_c(-1) - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au))) - alpha_PAYG * (tau_PAYG_gap - tau_PAYG_gap(-1)) + alpha_DSR * ((DSR_gap - DSR_gap(-1)) / 100) + alpha_dep * ((dep_inc_gap - dep_inc_gap(-1)) / 100);   // +alpha_dep deposit interest-income offset (asset-side net-saver cash flow; nets the DSR borrower drain)

	[blockname='',name='c_gap']
	c_gap =  c_gap(-1) + dln_c_star - (dln_c - g_c);   // Fix-C de-drift (dln_c SS=g_c); REGIME=0 bit-identical, reporting-only

	[blockname='',name='dln_ib_star']
	dln_ib_star =  rho_ib_star * dln_ib_star(-1) + (1 - rho_ib_star) * dln_ib_star_bar;

	[blockname='',name='uc_k']
	// Jorgenson REAL user cost, %/q: Fisher (deduct pibar_au) + delta_k x100 (fraction->%/q). SS = wacc_ss + 100*delta_k - pi_ss_au.
	uc_k =  (wacc - pibar_au) + 100 * delta_k - (pi_ib - piQ_dom) + alpha_CIT * tau_CIT_gap;   // W1-fix: deflate the NON-MINING user cost by the ex-mining VA price piQ_dom (not the commodity-inflated aggregate piQ) -> a terms-of-trade windfall no longer spikes the user cost / craters non-mining investment

	[blockname='',name='uc_k_gap']
	uc_k_gap = uc_k - uc_k_ss;   // W1: stationary real-WACC user-cost gap (%/q) -> feeds the live business-investment user cost rKB_hat

	[blockname='',name='dln_uc_k']
	dln_uc_k =  uc_k - uc_k(-1);

	[blockname='',name='dln_ib_star_bar']
	// Reporting-only (ln_IB/ib_gap feed no dynamics); lambda_hyst=0 keeps only the neutral user-cost term so ln_IB reverts.
	// Uses live D1 capital-FOC objects (sigma_nm, rKB_hat); legacy uc_k/dln_uc_k retained for pQ_level_nm (:1687) only.
	dln_ib_star_bar =  lambda_hyst * kappa_ib_y * yhat_au - sigma_nm * (rKB_hat - rKB_hat(-1));

	[blockname='',name='ib_gap']
	ib_gap =  ib_gap(-1) + dln_ib_star - (dln_ib - g_ib);   // Fix-C de-drift (see c_gap)

	[blockname='',name='dln_ib_1']
	dln_ib_1 =  dln_ib(-1);

	[blockname='',name='dln_ih_star']
	dln_ih_star =  rho_ih_star * dln_ih_star(-1) + (1 - rho_ih_star) * dln_ih_star_bar;

	[blockname='',name='dln_ih_star_bar']
	// Reporting-only (ln_IH feeds no dynamics); lambda_hyst=0 keeps only the neutral income term so ln_IH reverts.
	dln_ih_star_bar =  kappa_ih_inc * (pv_yh - pv_yh(-1)) - lambda_hyst * kappa_mort * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + lambda_hyst * kappa_ph_hyst * ph_gap(-1);

	[blockname='',name='ih_gap']
	ih_gap =  ih_gap(-1) + dln_ih_star - (dln_ih - g_ih);   // Fix-C de-drift (see c_gap)

	[blockname='',name='dln_ih_1']
	dln_ih_1 =  dln_ih(-1);

	[blockname='',name='tp']
	tp =  rho_tp * tp(-1) + (1 - rho_tp) * tp_ss + beta1_tp * yhat_au(-1) + beta2_tp * ustp_gap + eps_tp;   // W6: + D1 cyclical (yhat_au(-1), backward) + D2 US spillover (ustp_gap); both 0 at SS so tp_ss preserved

	[blockname='',name='pv_i']
@#if PVMODE_i == 0
	// long rate = anchor ibar (1:1) + VAR-PV of the policy-rate gap i_gap
	// PV5 audit note (2026-06-21): the ibar anchor is passed through 1:1 (forecast-out-then-add). This is SS-EXACT
	// (pv_i -> i_ss) and matches the references' RW-endpoint treatment, but it treats ibar as a pure random walk;
	// because the live ibar mean-reverts at lambda_ibar=0.985 the true discounted-average loading on a TRANSITIONAL
	// ibar deviation is ~0.66, not 1.0. Materiality is tiny (eps_ibar=0.01, slow decay). DO NOT change the 1:1
	// loading (it preserves SS-exactness across the VAR-branch vs forward-jumper seam) — documented assumption only.
	pv_i = +0.026040519256*b_yhat_nm(-1) +0.004304902749*b_q_m_gap(-1) +0.003265218883*b_yhat_nmk_gap(-1) +0.015591648770*b_yhat_dw_gap(-1) +0.135972633172*b_i_gap(-1) +0.067053995221*b_pi_au_gap(-1) +0.026794394462*b_yhat_us(-1) +1.000000000000*ibar(-1) +0.000222367095*(piQ(-1)-pi_ss_au) -0.000348579128*(pi_m(-1)-pi_ss_au) +0.003109015946*dln_pcom(-1);   // belief companion (regen via build_pv_var); DEVIATION form (SS-exact)
@#else
	pv_i =  (1 - kappa_10) * i_au + kappa_10 * pv_i(+1);
@#endif

	[blockname='',name='i_10y']
	i_10y =  pv_i + tp + cp_gap + eps_10y;   // W5: +sovereign/country premium cp_gap (ECB DE_YRB = OIS + CP; phi_db/phi_df R2-live)

	[blockname='',name='s_COE']
	s_COE =  (1 - rho_COE) * s_COE_ss + rho_COE * s_COE(-1) + eps_COE;

	// NFC financial accelerator (wp1044 §3.5.3 Eq 50): spreads respond to the business-credit LEVERAGE gap (kappa_lev>0, t≈3), not the output gap.
	[blockname='',name='lev_nfc_gap']
	lev_nfc_gap = rho_lev * lev_nfc_gap(-1) + alpha_lev_y * yhat_au(-1) + eps_lev;

	[blockname='',name='s_LB_firms']
	s_LB_firms =  (1 - rho_LB_firms) * s_LB_firms_ss + rho_LB_firms * s_LB_firms(-1) + kappa_lev_LB * lev_nfc_gap(-1) + eps_LB_firms;

	[blockname='',name='s_BBB']
	s_BBB =  (1 - rho_BBB) * s_BBB_ss + rho_BBB * s_BBB(-1) + kappa_lev_BBB * lev_nfc_gap(-1) + eps_BBB;

	[blockname='',name='i_COE']
	i_COE =  omega_coe*i_au + (1-omega_coe)*i_10y + s_COE;   // W2: blended cash+long anchor (mirror i_lh)

	[blockname='',name='i_LB_firms']
	i_LB_firms =  omega_lb*i_au + (1-omega_lb)*i_10y + s_LB_firms;   // W2: blended cash+long anchor (omega_lb estimated, RBA F5)

	[blockname='',name='i_BBB']
	i_BBB =  omega_bbb*i_au + (1-omega_bbb)*i_10y + s_BBB;   // W2: blended cash+long anchor (mirror i_lh)

	[blockname='',name='wacc']
	wacc =  w_COE * i_COE + w_LB_firms * i_LB_firms + w_BBB * i_BBB;

	[blockname='',name='pv_i_uip']
@#if PVMODE_iuip == 0
	pv_i_uip = -0.080000000000*(i_us-ibar_us) +0.051993524673*b_yhat_nm(-1) +0.008788480122*b_q_m_gap(-1) +0.007121674156*b_yhat_nmk_gap(-1) +0.021995246072*b_yhat_dw_gap(-1) +0.297708046023*b_i_gap(-1) +0.143459616710*b_pi_au_gap(-1) -0.076273460858*b_yhat_us(-1) -0.060167279357*pi_us_gap(-1) +0.000363255543*(piQ(-1)-pi_ss_au) -0.000697408232*(pi_m(-1)-pi_ss_au) +0.006121539831*dln_pcom(-1);   // belief companion (regen via build_pv_var); DEVIATION form (SS-exact)
@#else
	pv_i_uip =  (1 - beta_uip) * ((i_au - ibar) - (i_us - ibar_us)) + beta_uip * pv_i_uip(+1);   // ECB Eq 10 rate DIFFERENTIAL; (1-beta_uip) prefactor = discounted-average rate gap (loading ~1). alpha_s_uip kept 0.15.
@#endif

	[blockname='',name='s_gap']
@#if PVMODE_iuip == 0
	s_gap =  rho_s * s_gap(-1) - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap) - beta_s_tot * pcom_gap - alpha_s_rlong * ( ((i_10y(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au)) - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) ) - alpha_s_nfa * nfa_gdp(-1) + eps_s;   // W8(f): + real LONG-rate UIP gap leg; D2: - alpha_s_nfa*nfa_gdp(-1) FX competitiveness stabiliser (lagged, SS=0)
@#else
	s_gap =  - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap) - alpha_s_rlong * ( ((i_10y(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au)) - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) ) - alpha_s_nfa * nfa_gdp(-1) + eps_s;   // clean ECB one-period UIP jumper (WP2965 Eq10) + W8(f) real-long UIP gap leg + D2 FX competitiveness stabiliser (lagged)
@#endif

	[blockname='',name='ln_x_level']
	ln_x_level =  ln_x_level(-1) + dln_x;          // TOTAL exports (composite) — reporting / GDP identity

	[blockname='',name='ln_m_level']
	ln_m_level =  ln_m_level(-1) + dln_m;   // LAYER-B PILOT: TRENDING form; Dynare detrends via LT_M (bit-identical detrended system, .mod trending I(1))

	// === ECB-MC transfer B2 Phase-1: external position (trade balance + NFA-to-GDP), REPORTING-ONLY (kappa_nfa=0) ===
	// === C1/C2 LIVE CURRENT ACCOUNT (2026-06-18, ratified IRF-moving) — now BK-safe via the BGP constraint ===
	// NOMINAL-P*Q HUB (native, first-class): nominal = real LEVEL (log-class) + deflator/100. The deflators are PERCENT-class
	// (=100xlog) so /100 bridges them to the log-class real legs -> each is a clean log-class nominal aggregate (x100 display
	// = percent, like ln_Q). ECB DE_YEN/XTN/MTN, trending I(1). [Earlier `+ pQ_level` (no /100) mixed classes -> 100x-inflated
	// deflator term; fixed 2026-06-18. Report-only leaves => bit-identical to all live gates.]
	[blockname='',name='ln_YEN']
	ln_YEN =  ln_Q + pQ_level/100;            // nominal GDP = real GDP x GDP deflator (100bp eps_i: -0.37% = real -0.25% + price -0.12%)
	[blockname='',name='ln_XN']
	ln_XN  =  ln_x_level + p_X_level/100;     // nominal exports = real exports x export deflator
	[blockname='',name='ln_MN']
	ln_MN  =  ln_m_level + p_M_level/100;     // nominal imports = real imports x import deflator
	// nominal expenditure components (same /100 class-bridge; all real legs trend g_y under BGP -> share LT_YEN)
	[blockname='',name='ln_CN']
	ln_CN  =  ln_C  + p_C_level/100;          // nominal consumption
	[blockname='',name='ln_IBN']
	ln_IBN =  ln_IB + p_IB_level/100;         // nominal business investment
	[blockname='',name='ln_IHN']
	ln_IHN =  ln_IH + p_IH_level/100;         // nominal housing investment
	[blockname='',name='ln_GN']
	ln_GN  =  ln_G  + p_Qg_level/100;         // nominal government (govt VA deflator p_Qg_level)
	[blockname='',name='tbn_gdp']
	tbn_gdp =  w_x*(ln_XN - ln_YEN) - w_m*(ln_MN - ln_YEN);   // nominal trade balance / GDP (x100 = pp of GDP); SS=0
	// C1/C2 RESULT: the BGP constraint CURED the DETERMINISTIC I(2) trend (the volume wall: trade-balance/GDP no longer
	// has the w_x*g_x - w_m*g_m deterministic drift). The nominal-P*Q hub (ln_YEN/XN/MN above, ECB DE_YEN/XTN/MTN) is now
	// LIVE as genuine trending nominal aggregates. BUT a fully-ACTUAL nominal current account STILL drifts under the
	// HYBRID forward-jumper regime: both the nominal price LEVELS (price-level non-neutrality) AND the real shares
	// (ln_x_level-ln_Q carry permanent FX / export-capacity->potential components under the forward jumpers) fail to
	// revert, blowing nfa_gdp (tested: nominal +1136%, real-share +499%, tail drift ~10 >> 0.05). So tb_gap RETAINS the
	// bounded STATIONARY cointegrating-residual (EC-gap) construction — the only form that keeps nfa_gdp BK-safe in BOTH
	// regimes. The residual frontier (actual nominal CA under HYBRID) is the forward-jumper permanent-component problem,
	// deeper than the deterministic I(2) trend the BGP constraint removed. Still REPORT-ONLY (kappa_nfa=0; C3 AU-rejected).
	[blockname='',name='tb_gap']
	tb_gap =  -w_x * x_gap + w_m * (w_m_ne * m_ne_gap + w_m_e * m_e_gap) + w_x_res * w_x * pcom_gap;   // bounded EC-residual trade balance; BK-safe both regimes (nfa_gdp converges)
	// T0.2 PRIMARY-INCOME leg: foreign owners (~phi_fo of mining equity) receive the windfall as dividend outflows; closes the accounting (households 0, government chi via rev_res_gap, foreigners phi_fo here).
	// Wealth->consumption: HOUSING leg is wired live (alpha_c_w via wealth_gap); this whole external block stays REPORT-ONLY (kappa_nfa=0) — nfa_gdp permanently SHIFTS under a monetary shock (+5.14%@100bp) so loading it on consumption would break gap-reversion. SFC NFA->property-income loop data-gated.
	[blockname='',name='inc_out_gap']
	inc_out_gap = phi_fo * w_qn_m * (pcom_gap + 100 * q_m_gap);
	[blockname='',name='nfa_gdp']
	nfa_gdp =  nfa_gdp(-1) - theta_nfa * (nfa_gdp(-1) - nfa_gdp_ss) + tb_gap - inc_out_gap + nfa_reval * (s_gap - s_gap(-1));   // T0.2 + W9 Stage B: -theta_nfa*(nfa_gdp(-1)-ss) stock-EC -> NIIP/GDP mean-reverts (root 0.98, stationary). REPORT-ONLY (kappa_nfa=0).

	[blockname='',name='ca_gap']
	// W9: current-account/GDP gap = trade-balance gap minus net income outflows (the flow nfa_gdp accumulates).
	// Stationary by construction (tb_gap, inc_out_gap both stationary). REPORT-ONLY -- feeds nothing live; NOT
	// consumption (C3 NFA->C is AU-rejected). pp-of-GDP class (inherits the existing external block's convention).
	ca_gap = tb_gap - inc_out_gap;
	// real-GDI-style gap: GDP gap + ToT trading gain - net income outflows.
	[blockname='',name='gni_gap']
	gni_gap = 100 * yhat_au + w_x_res * w_x * pcom_gap - inc_out_gap;
	// T0.1 RESOURCE-FISCAL satellite: estimated CIT windfall (t=3.8) + calibrated royalty leg, pp-of-GDP. NOT routed through tau_CIT_gap; no spending leg; recycling off. gov_debt_res = cumulative windfall (reporting).
	[blockname='',name='rev_res_gap']
	rev_res_gap = chi_cit_gdp * pcom_gap + chi_roy_gdp * pcom_gap(-1);
	[blockname='',name='gov_debt_res']
	gov_debt_res = gov_debt_res(-1) - rev_res_gap;

	[blockname='',name='dln_wdr']
	dln_wdr =  g_world + eps_wdr;          // world demand growth (SS=g_world)
	[blockname='',name='ln_wdr']
	ln_wdr =  ln_wdr(-1) + dln_wdr;   // Fix-C: I(1) world-demand TREND

	[blockname='',name='ln_x_eq']
	// Export resource/non-resource split: world-demand elasticity (beta_x) on the non-resource share only; resource share (w_x_res) is supply-driven, tracks mining capacity ln_QN_m. RER (gamma_x) on both. ln_QN_m now fraction class.
	ln_x_eq =  (1 - w_x_res) * beta_x * ln_wdr + w_x_res * ln_QN_m + gamma_x * s_gap;

	[blockname='',name='x_gap']
	x_gap =  ln_x_eq - ln_x_level;

	// === PHASE 3 P3.3 (C3 resource-export split — DECOMPOSITION; aggregate stays marginal) ===
	// dln_x keeps the existing foreign-demand/RER ECM (b4_x*dln_pcom commodity term RETIRED, inert under MP shocks); then decomposed into resource (eta_xm*dln_Q_m) + non-resource by construction. Both reporting-only for now.
	[blockname='',name='dln_x']
	dln_x =  g_x + b0_x * x_gap(-1) + b1_x * (dln_x(-1) - g_x) + b2_x * yhat_us + b3_x * s_gap + eps_x;   // dl: drift g_x + deviation-form AR (EC to trending ln_wdr)

	[blockname='',name='dln_x_res']
	// dln_Q_m now fraction class (pairs with dln_x_nonres/dln_x).
	dln_x_res =  eta_xm * (dln_Q_m - g_qm) + b_xres * s_gap;

	[blockname='',name='dln_x_nonres']
	dln_x_nonres =  (dln_x - w_x_res * dln_x_res) / (1 - w_x_res);

	[blockname='',name='dln_m']
	// Composite import growth (GDP identity + backward compat); driven by non-energy + energy sub-components.
	dln_m =  w_m_ne * dln_m_ne + w_m_e * dln_m_e + g_m;   // dd-GATEWAY: intercept g_m so dln_m SS=g_m (matches SS-block :3798 and (dln_m-g_m) consumers)

	// --- Energy / non-energy import split (wp1044 §3.8.1) ---

	// Non-energy IAD (wp1044 Eq 106). P3.5/P3.7-FIX#2: mining capex is import-heavy; strip it from the generic dln_ib term
	// (dln_ib - w_ib_m*dln_ib_m carries generic content) and route the sole mining channel via omega_m_imp*w_ib_m*dln_ib_m (leak = 0.174).
	[blockname='',name='iad_ne']
	iad =  w_iad_ne_c * (dln_c - g_c) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (dln_x - g_x) + omega_m_imp * w_ib_m * dln_ib_m;

	// Energy IAD (wp1044 Eq 107). P3.7-FIX#2: strip mining capex from the generic dln_ib term (no energy-good import content).
	[blockname='',name='iad_e']
	iad_e =  w_iad_e_c * (dln_c - g_c) + w_iad_e_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_e_ih * (dln_ih - g_ih) + w_iad_e_g * (dln_g - g_g) + w_iad_e_x * (dln_x - g_x);

	// Non-energy import level accumulator
	[blockname='',name='ln_m_ne_level']
	ln_m_ne_level = ln_m_ne_level(-1) + dln_m_ne;

	// Non-energy import IAD accumulator
	[blockname='',name='ln_d_iad_ne']
	ln_d_iad_ne = ln_d_iad_ne(-1) + iad;

	// Non-energy import LR target (wp1044 Eq 108)
	[blockname='',name='ln_m_ne_eq']
	ln_m_ne_eq = beta_m_ne * ln_d_iad_ne + gamma_m_ne * s_gap;

	// Non-energy import ECM gap
	[blockname='',name='m_ne_gap']
	m_ne_gap = ln_m_ne_eq - ln_m_ne_level;

	// Non-energy import SR equation (wp1044 Eq 109)
	[blockname='',name='dln_m_ne']
	dln_m_ne = b0_m_ne * m_ne_gap(-1) + b1_m_ne * dln_m_ne(-1) + iad + eps_m_ne;

	// Energy import level accumulator
	[blockname='',name='ln_m_e_level']
	ln_m_e_level = ln_m_e_level(-1) + dln_m_e;

	// Energy import IAD accumulator
	[blockname='',name='ln_d_iad_e']
	ln_d_iad_e = ln_d_iad_e(-1) + iad_e;

	// Energy import LR target (wp1044 Eq 110)
	[blockname='',name='ln_m_e_eq']
	ln_m_e_eq = beta_m_e * ln_d_iad_e + gamma_m_e * s_gap;

	// Energy import ECM gap
	[blockname='',name='m_e_gap']
	m_e_gap = ln_m_e_eq - ln_m_e_level;

	// Energy import SR equation (wp1044 Eq 111)
	[blockname='',name='dln_m_e']
	dln_m_e = b0_m_e * m_e_gap(-1) + b1_m_e * dln_m_e(-1) + iad_e + eps_m_e;

	// Non-energy import deflator (wp1044 §3.8.2 Eq 115): two-step ECM toward
	// cointegrating LEVEL target embedding the FX-bearing competitors' price.
	// Permanent under eps_pcm_f/eps_e_perm; transitory under eps_i (neutrality holds).
	[blockname='',name='p_M_ne_star_level']
	p_M_ne_star_level = pQ_level_nm + (1 - beta0_pm) * (pcm_aud_level - pQ_level_nm_cyc);   // B2: =beta0_pm*pQ_level_nm+(1-beta0_pm)*pcm_aud detrended; trends pi_ss_au so the pi_m_ne EC gap is stationary

	[blockname='',name='pi_m_ne']
	pi_m_ne = rho_pm_ne * pi_m_ne(-1) + alpha_pm_ne * piQ + (1 - rho_pm_ne - alpha_pm_ne) * pibar_au + b_sr_pm * (pcm_aud_level - pcm_aud_level(-1)) + b_ECM_pm_ne * (p_M_ne_star_level(-1) - p_M_ne_level(-1)) + eps_pm_ne;

	// Energy import deflator: two-step ECM onto oil-in-AUD (FR-BDF Eq 90-91).
	// Permanent pass-through under permanent FX/oil shock; transitory under eps_i.
	[blockname='',name='p_M_e_star_level']
	p_M_e_star_level = pQ_level_nm + beta0_pm_e * (p_oil_aud_level - pQ_level_nm_cyc);   // B2: =beta0_pm_e*p_oil_aud+(1-beta0_pm_e)*pQ_level_nm detrended; trends pi_ss_au

	[blockname='',name='p_M_e_level']
	p_M_e_level = p_M_e_level(-1) + (pi_m_e - pibar_au) + pi_ss_au;   // B2 trending offset (LT_P)

	[blockname='',name='pi_m_e']
	pi_m_e = rho_pm_e * pi_m_e(-1) + alpha_pm_e * piQ + (1 - rho_pm_e - alpha_pm_e) * pibar_au + b_sr_pm_e * (p_oil_aud_level - p_oil_aud_level(-1)) + b_ECM_pm_e * (p_M_e_star_level(-1) - p_M_e_level(-1)) + eps_pm_e;

	// Composite import deflator (backward compat + GDP deflator identity)
	[blockname='',name='pi_m']
	pi_m = w_m_ne * pi_m_ne + w_m_e * pi_m_e;

	// Non-energy import price level (for deflator LR targets)
	[blockname='',name='p_M_ne_level']
	p_M_ne_level = p_M_ne_level(-1) + (pi_m_ne - pibar_au) + pi_ss_au;   // B2 trending offset (LT_P)

	[blockname='',name='pi_c']
	// Consumer deflator — UNIFIED FR-BDF Eq-80 ECM (2026-06-22): core consumer-price inflation = the V3
	// fast-pass-through composite (contemporaneous non-mining-MARKET VA inflation pQ_level_nm-diff + the
	// non-market-PUBLIC price pi_g, blended at the ABS I-O CORE-HFCE weights w_c_nm_core/w_c_nmk_core; + the
	// non-energy import leg pi_m_ne at omega_pc=0.2162) PLUS a lagged price-LEVEL error-correction
	// b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)). The level anchor (FR-BDF Eq-80 device #1) makes the
	// contemporaneous V3 MCE-compatible: it pins the consumer-price LEVEL, so the forward VA-price PAC jumper
	// can't leave it indeterminate under full MCE. SERVES ALL THREE REGIMES with one block — retiring the
	// 2026-06-22 REGIME=1 regime-gate to the old slow-ECM deflator and its "MCE uses a different deflator"
	// caveat. Production CPI preserved (the slow EC, b_ECM_pc=0.089, does NOT re-mute the ~0.665 contemporaneous
	// pass-through: pi_au -0.097 vs the old V3's -0.098); MCE now shares the production deflator, so its CPI is
	// un-muted and regime-consistent. SS-exact (the V3 legs sum to pi_ss_au; the EC term = 0 at SS). b9655bc had
	// dropped the EC for fast pass-through — this restores the FR-BDF level anchor WITHOUT re-muting (best of
	// both, and MCE-compatible). RETIRED (now unused): rho_pc, alpha_pc, beta_pc_m, gamma_oil.
	pi_c =  (1 - omega_pc) * (w_c_nm_core * (pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core * pi_g) + omega_pc * pi_m_ne + b_ECM_pc * (p_C_star_level(-1) - p_C_level(-1)) + alpha_GST * tau_GST_gap + eps_pc;

	[blockname='',name='pi_ib']
	// BI deflator (wp1044 §3.6.3) with ECM toward LR target p*_IB
	pi_ib =  rho_pib * pi_ib(-1) + alpha_pib * piQ + beta_pib_m * pi_m + (1 - rho_pib - alpha_pib - beta_pib_m) * pibar_au + b_ECM_pib * (p_IB_star_level(-1) - p_IB_level(-1)) + eps_pib;

	[blockname='',name='pi_ih']
	// Housing-inv deflator (wp1044 §3.6.2) with ECM toward LR target p*_IH
	pi_ih =  rho_pih * pi_ih(-1) + alpha_pih * piQ + beta_pih_m * pi_m + (1 - rho_pih - alpha_pih - beta_pih_m) * pibar_au + b_ECM_pih * (p_IH_star_level(-1) - p_IH_level(-1)) + eps_pih;

	// Export deflator: two-step ECM onto commodity-in-AUD (AU is a price-taker).
	// Permanent under permanent FX/commodity shock; transitory under eps_i.
	[blockname='',name='p_X_star_level']
	p_X_star_level = pQ_level_nm + (1 - w_px_va) * (p_oil_aud_level - pQ_level_nm_cyc);   // B2: =w_px_va*pQ_level_nm+(1-w_px_va)*p_oil_aud detrended; trends pi_ss_au

	[blockname='',name='p_X_level']
	p_X_level = p_X_level(-1) + (pi_x - pibar_au) + pi_ss_au;   // B2 trending offset (LT_P)

	[blockname='',name='pi_x']
	pi_x =  rho_px * pi_x(-1) + alpha_px * piQ + (1 - rho_px - alpha_px) * pibar_au + b_sr_px * (p_oil_aud_level - p_oil_aud_level(-1)) + b_ECM_px * (p_X_star_level(-1) - p_X_level(-1)) + eps_px;

	[blockname='',name='dln_pcom']
	// Commodity price AR + world-demand leg (China cn_gap; US leg insignificant).
	// eps_pcom = residual world-demand shock.
	dln_pcom =  rho_pcom * dln_pcom(-1) + b_us_pcom * (100 * yhat_us) + b_cn_pcom * cn_gap(-1) + eps_pcom;
	[blockname='',name='cn_gap']
	// China IP-yoy gap leaf (pp, percent class); data ends 2023m11, scenarios via eps_cn.
	cn_gap = rho_cn * cn_gap(-1) + eps_cn;

	// GOVT EC TARGET (Stage 1): explicit potential-linked target so the fiscal block
	// error-corrects like every other component (ECB-MC form). g_hat = ln_QN (de-drifted
	// potential) ⇒ BIT-IDENTICAL to the prior inline ln_QN; scaffolds the Stage-3 debt rule.
	// Behavioural level-EC is DATA-REJECTED (G/Y trended up, not cointegrated) ⇒
	// b0_g/rho_g/phi_g stay CALIBRATED structural devices.
	[blockname='',name='g_hat']
	g_hat = ln_QN;
	[blockname='',name='ln_QN_g_target']
	ln_QN_g_target = ln_QN_g_target(-1) + (dln_y_star + (g_g - g_y));
	[blockname='',name='dln_g']
	dln_g =  g_g + rho_g * (dln_g(-1) - g_g) + b0_g * (ln_QN_g_target(-1) - ln_G(-1)) + phi_g * yhat_au + eps_g;   // dd-GATEWAY: drift+AR-deviation g_y->g_g so SS=g_g; level-EC to g_hat (=potential); lagged ⇒ no within-period loop. dln_g = govt CONSUMPTION (Stage 2 split).

	// GOVT INVESTMENT (Stage 2): public-GFCF demand flow (ECB-MC DE_GO_ITR analogue),
	// anchored to potential (g_hat); own shock eps_ig; drives ln_K_g. rho_ig/b_ig CALIBRATED.
	[blockname='',name='dln_ig']
	dln_ig =  g_g + rho_ig * (dln_ig(-1) - g_g) + b_ig * (ln_QN_g_target(-1) - ln_IG(-1)) + eps_ig;   // dd-GATEWAY: g_y->g_g so SS=g_g; govt investment shares the govt-consumption drift
	[blockname='',name='ln_IG']
	ln_IG =  ln_IG(-1) + dln_ig;   // de-drifted govt-investment level (SS=0)

	[blockname='',name='pi_g']
	pi_g =  rho_pg * pi_g(-1) + alpha_pg * (pi_w_nmk - prod_pub) + (1 - rho_pg - alpha_pg) * pibar_au + eps_pg;   // W8(d): re-point to PUBLIC-sector wage pi_w_nmk + Baumol prod_pub~0 (was economy-wide pi_w - dln_prod); SS-invariant (pi_w_nmk=pi_ss_au at SS)

	[blockname='',name='yhat_dom']
	// FISCAL I-O ROUTING: the non-own-production share of G (1-w_nm_g) drives the belief-proxy
	// non-mining-MARKET gap; the own-production share (w_nm_g, measured at cost ⇒ ~no gap) lands in
	// non-market POTENTIAL (dln_y_star_nmk), NOT a market demand gap. iad G debit stays on FULL G.
	// BELIEF/REPORT-ONLY (feeds yhat_nm proxy, not yhat_au). Govt enters three aggregates at THREE
	// distinct weights ((1-w_nm_g)*w_g here; m_g*w_g in dln_Q_nm_dem; w_g full) — NOT interchangeable.
	yhat_dom =  w_c * (dln_c - g_c) + w_ib * (dln_ib - g_ib) + w_ih * (dln_ih - g_ih) + (1 - w_nm_g) * w_gc * (dln_g - g_g) + w_gi * (dln_ig - g_g) + w_x * (dln_x - g_x) - w_m * (dln_m - g_m) + (iv_gap - iv_gap(-1));   // Stage 2: govt = consumption market-input slice + investment (all market)

	// GDP-E = GDP-P reconciliation DIAGNOSTIC. yhat_E = pure expenditure gap accumulator;
	// sd_gap = its discrepancy vs the post-split production/demand-HYBRID yhat_au. Both
	// REPORTING-ONLY (no feedback) ⇒ cannot affect BK/IRFs; they make the wedge observable.
	// iv_gap = cyclical changes-in-inventories/GDP rate (pp); mean-reverting AR(1) (rho_iv=0.3278)
	// with weak procyclical accelerator psi_iv. Now enters yhat_au DIRECTLY (:2035) as the
	// stockbuilding LEVEL contribution (eps_iv moves real GDP); yhat_dom/yhat_E carry the OLD
	// (iv_gap-iv_gap(-1)) form but feed only belief/report-only (no double count).
	// §3c IRF-MOVING: inventories as an ECB DE_SIVR STOCK-EC instead of a flow-AR(1). The cyclical inventory STOCK/GDP
	// (iv_stock) builds procyclically (psi_iv accelerator) and error-corrects to its trend ratio (speed lambda_iv); the
	// FLOW that enters GDP (iv_gap, unchanged role in ln_Q :2052 + yhat_dom growth) is the stock CHANGE. A demand pulse
	// now builds the stock then draws it down (hump-and-reverse), so eps_iv has NO permanent GDP level effect (cumulative
	// flow = 0 as the stock reverts) — the ECB stock-flow behaviour, vs the old flow-AR's persistent positive bump.
	[blockname='',name='iv_stock']
	iv_stock = (1 - lambda_iv) * iv_stock(-1) + psi_iv * yhat_au(-1) + eps_iv;
	[blockname='',name='iv_gap']
	iv_gap = iv_stock - iv_stock(-1);   // changes-in-inventories/GDP = the stock flow (still the ln_Q contribution)
	// === GDP-E (expenditure approach), built as a PROPER output GAP to RECONCILE with GDP-P ====
	// Full-coverage import-netted expenditure-GDP LEVEL minus the SAME aggregate potential ln_QN
	// that GDP-P uses ⇒ reconciles up to a small STATIONARY discrepancy sd_gap. REPORT-ONLY (live
	// IRFs bit-identical). Uses the FULL govt weight w_g (expenditure-side concept), unlike yhat_dom.
	[blockname='',name='ln_Q_E']
	// de-drifted GDP-E LEVEL: full-coverage import-netted final demand + the -theta_E EC to ln_Q.
	ln_Q_E = ln_Q_E(-1) + w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1)) - theta_E*(ln_Q_E(-1) - ln_Q(-1)) + g_y;   // Stage 2: govt = consumption (w_gc) + investment (w_gi)
	[blockname='',name='yhat_E']
	yhat_E = ln_Q_E - ln_QN;   // GDP-E output GAP = expenditure-GDP level minus aggregate potential (same ln_QN as GDP-P)
	// === ECB-MC BOTTOM-UP DIVISIA DIAGNOSTIC — gross-expenditure residual, report-only ====
	// ln_Q_div = the FREE gross-expenditure Divisia level (= ln_Q_E without the -theta_E EC anchor);
	// yhat_div = ln_Q_div - ln_QN. REPORT-ONLY (feeds NOTHING live) ⇒ provably bit-identical.
	// FINDING: yhat_div does NOT match the production gap yhat_au (gross-vs-VA wedge + the expenditure
	// Divisia cannot see supply-driven gaps) ⇒ the F2 4-sector hybrid yhat_au IS the correct ECB-MC
	// bottom-up residual; sd_gap is the intrinsic, bounded, stationary gross-vs-VA discrepancy.
	[blockname='',name='ln_Q_div']
	ln_Q_div = ln_Q_div(-1) + w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1)) + g_y;
	[blockname='',name='yhat_div']
	yhat_div = ln_Q_div - ln_QN;
	[blockname='',name='sd_gap']
	// sd_gap = GDP-E gap minus GDP-P gap = the genuine STATISTICAL DISCREPANCY (both output gaps vs
	// the same potential ln_QN, EC-anchored ⇒ stationary). Small + reconciling across shocks.
	// REPORT-ONLY (BK/IRFs intact).
	sd_gap = yhat_E - yhat_au;

	// === PHASE 3 NON-FARM measures (RBA's preferred cyclical signals) ====
	// Strip the weather-driven farm sector (acyclical, volatile) out of the headline; all de-drifted.
	// yhat_nonfarm is LIVE: drives the employment-trend (:2848 + paired :2475 cancellation) so labour
	// demand follows the NON-FARM cycle (monetary bit-identical). The others are REPORT-ONLY.
	[blockname='',name='ln_Q_nonfarm']
	ln_Q_nonfarm = ln_Q - w_qn_ag * ln_Q_ag;             // non-farm GVA level (deviation)
	[blockname='',name='yhat_nonfarm']
	yhat_nonfarm = yhat_au - w_qn_ag * yhat_ag_gap;      // NON-FARM output gap (strips the eps_ag weather spike)
	[blockname='',name='ln_N_nonfarm']
	ln_N_nonfarm = ln_N - share_n_ag * ln_N_ag;          // non-farm employment (deviation)
	[blockname='',name='dln_prod_nf']
	dln_prod_nf  = (ln_Q_nonfarm - ln_Q_nonfarm(-1)) - (ln_N_nonfarm - ln_N_nonfarm(-1));   // non-farm labour-productivity growth
	// ============================ F2 MARKET-DEMAND RESIDUAL GAP (LIVE post-flip) ============================
	// yhat_nm_resid below FEEDS yhat_au (:2035), hence headline ln_Q. m_i = MARKET VA content per $;
	// NO -w_m import leg (netted inside m_i), NO iv_gap, govt at m_g. De-drifted (each leg minus g_*) ⇒ SS=0.
	// CARVE B: the business-investment leg uses NON-MINING investment ((dln_ib-g_ib) - w_ib_m*dln_ib_m),
	// re-weighted by m_ib — strips the mining-capex level contribution (else a supercycle over-amps the gap);
	// sigma_ibm=0 ⇒ dln_ib_m~0 under eps_i ⇒ MONETARY BIT-IDENTICAL.
	[blockname='',name='dln_Q_nm_dem']
	dln_Q_nm_dem = w_c*m_c*(dln_c-g_c) + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_ib*(dln_ig-g_g) + w_x*m_x*(dln_x-g_x) - theta_dem*yhat_nm_resid(-1) + w_qn_nm*g_qnm;   // Stage 2: govt consumption (w_gc*m_g) + investment (w_gi*m_ib) ; -theta_dem*resid(-1) = demand error-corrects to potential
	[blockname='',name='ln_Q_nm_dem']
	ln_Q_nm_dem = ln_Q_nm_dem(-1) + dln_Q_nm_dem;   // de-drifted market-demand GDP level (driftless I(1), SS=0)
	[blockname='',name='qn_m_abs']
	qn_m_abs = rho_abs * qn_m_abs(-1) + (1 - rho_abs) * ln_QN_m_cyc;   // smoothed mining capacity (commodity-income accrual proxy) for the absorption channel; SS=0; MP-exogenous
	[blockname='',name='yhat_nm_resid']
	// market residual gap = market-demand VA contribution - market-potential contribution minus the
	// smoothed commodity-income absorption (kappa_mqc RETIRED to 0); eps_q = transitory AU-demand gap
	// shock at w_qn_nm. SS=0. LIVE post-flip: the market term of yhat_au (:2035).
	yhat_nm_resid = ln_Q_nm_dem - w_qn_nm * ln_QN_nm - kappa_mqc * qn_m_abs + w_qn_nm * eps_q;

	[blockname='',name='rw_gap']
	rw_gap =  pi_w - piQ - dln_prod;

	// iad (non-energy IAD) is defined in the energy/non-energy import split block (line ~1316)

	[blockname='',name='i_lh']
	// Mortgage rate: BLENDED anchor — omega_lh on the CASH rate (variable-rate repricing)
	// + (1-omega_lh) on the 10y (was i_10y-only, which broke the cash-flow channel).
	i_lh =  rho_lh * i_lh(-1) + (1 - rho_lh) * (omega_lh * i_au + (1 - omega_lh) * i_10y + spread_lh) + eps_lh;

	// House prices (ECB-MC C1): real-house-price growth + EC term -lambda_ph*ph_gap(-1)
	// (mean-reversion) + the REAL-rate gap as user cost.
	[blockname='',name='dln_ph']
	// + alpha_ph_hd*hd_gap(-1) = population/vacancy pressure (the only significant hd leg; +0.85,
	// t=2.2). alpha_ph_y=0 (BK exception). The rate forcing carries an EXPLICIT /100 — alpha_ph_r was
	// estimated pp-on-pp but multiplies the PERCENT-class real-rate gap into FRACTION-class dln_ph
	// (avoids a x100 cross-class coupling); post-fix the 100bp response is ~-4% cumulative.
	dln_ph =  rho_ph * dln_ph(-1) + alpha_ph_y * yhat_au(-1) + alpha_ph_r * ((i_gap(-1) - pi_au_gap(-1)) / 100) - lambda_ph * (ph_gap(-1) - ph_eq(-1)) + alpha_ph_hd * hd_gap(-1) + eps_ph;   // W1.1 RESOLVED: ph_eq inert (beta_phy/beta_phuc=0) -> reverts to TREND (gap-form lambda~0.22, t=-5.4 AU-confirmed). AU-supported cyclical drivers = alpha_ph_r real-rate + alpha_ph_hd scarcity + momentum. rent/user-cost link is TREND/levels (HOUSE_PRICE_RESPEC_SCOPING_2026-06-20)

	// ph_gap is a clean RW accumulator; the -lambda_ph*ph_gap(-1) in dln_ph provides the
	// (estimated) mean reversion ⇒ effective AR root 1-lambda_ph=0.81 (fixes the old 0.98 near-unit-root).
	[blockname='',name='ph_gap']
	ph_gap =  ph_gap(-1) + dln_ph;

	[blockname='',name='i_F']
	i_F =  i_F_prem * (1 - rho_i_asset) + (1 - rho_i_asset) * i_10y + rho_i_asset * i_F(-1);

	[blockname='',name='i_G']
	i_G =  (1 - rho_i_asset) * i_10y + rho_i_asset * i_G(-1);

	[blockname='',name='i_H']
	i_H =  i_H_prem * (1 - rho_i_asset) + (1 - rho_i_asset) * i_10y + rho_i_asset * i_H(-1);

	[blockname='',name='i_N']
	i_N =  i_N_prem * (1 - rho_i_asset) + (1 - rho_i_asset) * i_10y + rho_i_asset * i_N(-1);

	[blockname='',name='yf_F']
	yf_F =  i_F * w_F_ss - tau_F;

	[blockname='',name='yf_G']
	yf_G =  i_G * w_G_ss;

	[blockname='',name='yf_H']
	// + tau_G — government transfers now REACH the household sector (previously leaked to b_ROW).
	yf_H =  i_H * (-(w_F_ss + w_G_ss + w_N_ss)) + tau_F + tau_N + tau_G;

	[blockname='',name='yf_N']
	yf_N =  i_N * w_N_ss - tau_N;

	[blockname='',name='tau_F']
	tau_F =  (1 - rho_stab_1) * tau_F(-1) + rho_stab_1 * tau_F_ss;

	[blockname='',name='tau_N']
	tau_N =  (1 - rho_stab_1) * tau_N(-1) + rho_stab_1 * tau_N_ss;

	[blockname='',name='tau_G']
	// Transfers: automatic STABILISER (-0.05*yhat_au) + DEBT-STABILISING rule
	// +kappa_debt*(w_G(-1)-w_G_ss) (FR-BDF wp1044 p.74 rho_stab rule). Negative feedback (govt is a
	// net debtor): debt rising lowers tau_G ⇒ b_G rises ⇒ w_G recovers. Lagged ⇒ no within-period loop.
	// STILL REPORTING-ONLY (the financing block feeds NOTHING live) ⇒ BIT-IDENTICAL.
	tau_G =  (1 - rho_stab_1) * tau_G(-1) + rho_stab_1 * tau_G_ss - 0.05 * yhat_au + kappa_debt * (w_G(-1) - w_G_ss);

	[blockname='',name='b_F']
	b_F =  -w_ib * (dln_ib - g_ib) - (tau_F - tau_F_ss) + (i_F - (i_ss + tp_ss + i_F_prem)) * w_F_ss;

	[blockname='',name='b_G']
	b_G =  -w_gc * (dln_g - g_g) - w_gi * (dln_ig - g_g) + 0.30 * yhat_au - (tau_G - tau_G_ss) + (i_G - (i_ss + tp_ss)) * w_G_ss;

	[blockname='',name='b_H']
	b_H =  w_c * (yhat_au - (dln_c - g_c)) - w_ih * (dln_ih - g_ih) + (i_H - (i_ss + tp_ss + i_H_prem)) * (-(w_F_ss+w_G_ss+w_N_ss));

	[blockname='',name='b_N']
	b_N =  (i_N - (i_ss + tp_ss + i_N_prem)) * w_N_ss;

	[blockname='',name='w_F']
	w_F =  0.98 * w_F(-1) + 0.02 * w_F_ss + b_F;

	[blockname='',name='w_G']
	w_G =  0.98 * w_G(-1) + 0.02 * w_G_ss + b_G;

	[blockname='',name='w_H']
	w_H =  0.98 * w_H(-1) + 0.02 * (-(w_F_ss+w_G_ss+w_N_ss)) + b_H;

	[blockname='',name='w_N']
	w_N =  0.98 * w_N(-1) + 0.02 * w_N_ss + b_N;

	[blockname='',name='b_ROW']
	b_ROW =  -(b_F + b_G + b_H + b_N);

	// HICP-style headline-CPI decomposition (report-only, zero feedback).
	// Commodity legs are USD: converted to AUD with FX change (dln_pcom + Δe_level); SS unchanged.

	[blockname='',name='pi_au_food']
	// Domestic-VA leg reads piQ_dom (ex-mining); world-commodity leg via delta_food_pcom.
	pi_au_food = rho_food * pi_au_food(-1) + (1 - rho_food) * (delta_food_piQ * piQ_dom + (1 - delta_food_piQ) * pibar_au + delta_food_pcom * (dln_pcom + e_level - e_level(-1)));   // W8(c): + own-lag inertia (rho_food); SS-invariant

	[blockname='',name='pi_au_energy']
	pi_au_energy = delta_energy_pm * pi_m + (1 - delta_energy_pm) * pibar_au + delta_energy_pcom * (dln_pcom + e_level - e_level(-1));

	[blockname='',name='pi_au_core']
	// Structural: consumption deflator pi_c plus CPI-specific residual eps_pi.
	pi_au_core = pi_c + eps_pi;

	[blockname='',name='pi_au_trad']
	pi_au_trad = delta_trad_pm * pi_m + (1 - delta_trad_pm) * pibar_au + delta_trad_pcom * (dln_pcom + e_level - e_level(-1)) + delta_trad_s * s_gap;

	[blockname='',name='pi_au_nontrad']
	pi_au_nontrad = (pi_au - w_cpi_trad * pi_au_trad) / (1 - w_cpi_trad);

	[blockname='',name='pi_au_trim']
	// Trimmed mean reads piQ_dom (trims the commodity spikes); reporting-only.
	pi_au_trim = rho_trim * pi_au_trim(-1) + (1 - rho_trim) * (delta_trim_piQ * piQ_dom + (1 - delta_trim_piQ) * pibar_au);

	// =====================================================================
	// Round 4-8 — new model blocks
	// =====================================================================

	[blockname='',name='dln_pop_bar']
	dln_pop_bar = rho_pop * dln_pop_bar(-1) + eps_pop_bar;

	[blockname='',name='ibar_us']
	ibar_us = lambda_ibar_us * ibar_us(-1) + (1 - lambda_ibar_us) * i_ss_us + eps_ibar_us;

	[blockname='',name='i_us']
	i_us = ibar_us + alpha_i_us * pi_us_gap(-1) + beta_i_us * yhat_us(-1) + eps_i_us;

	[blockname='',name='ustp_gap']
	ustp_gap = rho_ustp * ustp_gap(-1) + eps_ustp;   // W6-D2 US 10Y term-premium gap (exogenous, stationary, SS=0; feeds tp only)

	[blockname='',name='tau_GST_gap']
	tau_GST_gap = rho_tau_GST * tau_GST_gap(-1) + alpha_tau * yhat_au(-1) + eps_tau_GST;   // W8(e): +automatic-stabiliser cyclicality (lagged yhat; belief stays AR(1) -> documented seam, no regen)

	[blockname='',name='tau_PAYG_gap']
	tau_PAYG_gap = rho_tau_PAYG * tau_PAYG_gap(-1) + alpha_tau * yhat_au(-1) + eps_tau_PAYG;   // W8(e): +automatic-stabiliser cyclicality (lagged yhat)

	[blockname='',name='DSR_gap']
	// Household debt-service ratio gap (endogenized): loads on mortgage-rate deviation,
	// long-run slope d2y_ss = 4 x annual debt-to-income. Feeds dln_c_star_bar.
	DSR_gap = rho_DSR * DSR_gap(-1) + (1 - rho_DSR) * d2y_ss * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + eps_DSR;

	[blockname='',name='dep_inc_gap']
	// Household DEPOSIT interest-income gap (asset-side cash-flow; the saver leg of ECB DE_HH_B_IRN). Loads the
	// DEPOSIT-rate deviation (i_dep - i_dep_ss), LR slope dep2y_ss = 4x annual deposit/income. Symmetric to DSR_gap
	// but on the asset side; nets the borrower drain in dln_c_star_bar. This is what makes i_dep load-bearing.
	// i_dep_ss = i_ss + (1-omega_dep)*tp_ss + spread_dep (the deposit-rate SS, matches :3576). SS=0 (gap); not a belief state.
	dep_inc_gap = rho_dep_inc * dep_inc_gap(-1) + (1 - rho_dep_inc) * dep2y_ss * (i_dep - (i_ss + (1 - omega_dep) * tp_ss + spread_dep)) + eps_dep_inc;

	[blockname='',name='tau_CIT_gap']
	tau_CIT_gap = rho_tau_CIT * tau_CIT_gap(-1) + alpha_tau * yhat_au(-1) + eps_tau_CIT;   // W8(e): +automatic-stabiliser cyclicality (distinct from the commodity-windfall chi_cit_gdp channel)

	// Household wage+transfer real-income gap (AR(1) matching aux_consumption companion).
	[blockname='',name='wt_H_real_gap']
	wt_H_real_gap = rho_wtH * wt_H_real_gap(-1) + alpha_wtH_y * yhat_au(-1) + alpha_wtH_u * u_gap(-1) + alpha_wtH_tau * tau_PAYG_gap(-1) + eps_wtH;

	[blockname='',name='tr_H_real_gap']
	// W8(a): transfer real-income gap (COUNTERcyclical benefits: u_gap up -> transfers up). Feeds consumption
	// with the higher transfer MPC b_HtM_tr (transfer-source differential, on top of the combined b_HtM=0.32).
	// Stationary AR(1)+lagged forcing, SS=0. Not in the belief VAR (small documented seam, no regen).
	tr_H_real_gap = rho_tr * tr_H_real_gap(-1) + alpha_tr_u * u_gap(-1) + alpha_tr_tau * tau_PAYG_gap(-1) + eps_tr;

	// Layer A (2026-06-18): PROPERTY real-income gap = the 3rd ECB-MC income source (dividends + imputed rent + net
	// interest received; ECB DE_HH_DINP). AR(1) + cyclical/housing/rate forcing, SS=0, mirrors wt_H/tr_H. Feeds
	// consumption via the hand-to-mouth b_HtM_pr (A0: =0 INERT -> bit-identical). Not in the belief VAR (documented seam).
	[blockname='',name='prop_H_real_gap']
	prop_H_real_gap = rho_prop * prop_H_real_gap(-1) + alpha_prop_y * yhat_au(-1) + alpha_prop_ph * ph_gap(-1) + alpha_prop_i * (i_gap(-1)/100) + eps_prop;

	// WEALTH->CONSUMPTION: stationary composite-wealth gap built only from bounded in-model gaps
	// (housing ph_gap, external nfa_gdp). Inputs LAGGED so wealth is predetermined; rho_w-smoothed.
	// CAUTION: kappa_nfa>0 injects a permanent consumption level (nfa_gdp shifts under shocks) ->
	// threatens the gap-reversion gate; keep housing-dominant (kappa_nfa small/0).
	// ★ D3 RETIRED 2026-06-19 (kappa_nfa stays 0 PERMANENTLY): a DIRECT NFA->consumption leg is (i) reversion-unsafe
	// (loads the live accumulator onto a consumption level; theta_nfa is a mechanical EC, NOT an economic stabiliser),
	// (ii) AU-DATA-REJECTED (fin-wealth MPC alpha_c_fw t=-0.2 wrong-signed; property b_HtM_pr t=-0.26), (iii) double-counts
	// inc_out_gap (the ~70%-foreign mining-dividend leak, already live). The FAITHFUL ECB channel is INDIRECT (exogenous
	// NFA share -> net interest income B_IRN -> property income DINP -> OCOR), whose active half AUSPAC ALREADY carries via
	// prop_H_real_gap's alpha_prop_i. RE-OPEN TRIGGER: a re-estimated NFA (or net-foreign-INTEREST) -> household-consumption
	// MPC that returns +significant on AU data (|t|>2, right sign, controlling for housing+fin wealth). See
	// WEALTH_CONSUMPTION_DEFERRED_C3_D2_D3_D5_SCOPING_2026-06-19.md §D3.
	// Layer B (2026-06-19): FINANCIAL-wealth gap (ECB DE_HH_FWN; equities/super/deposits) = the 2nd wealth source.
	// rho_fw/alpha_fw_i ESTIMATED on ABS 5232 (A83722657A): alpha_fw_i<0 = financial wealth FALLS with rates (equity/bond
	// valuations) -> the wealth channel of monetary policy. Enters consumption via the composite wealth_gap (kappa_fw).
	// Layer D-lite-2 (2026-06-19): fwstock_gap = the SFC financial-wealth STOCK (was Layer B's fw_gap). Keeps Layer B's
	// revaluation dynamics (rho_fw=0.802 persistence + alpha_fw_i/alpha_fw_y equity/bond valuation — DOMINANT at business-
	// cycle frequency, so the sign stays right: tightening -> fwstock_gap FALLS) and ADDS the household SAVING inflow
	// omega_sav*s_H_gap(-1) — the ECB DE_HH_FWN = revalued lag + net lending B9N accounting tie that Layer B's pure
	// reduced-form gap lacked. omega_sav SMALL by design: per-quarter valuation moves (~0.7%/100bp) >> saving flows
	// (~0.06%), so saving is the slow secular accumulation, NOT the cyclical driver. (A separate root-0.95 accumulator was
	// REJECTED: saving rises in a downturn -> a saving-dominated stock rises under tightening, wrong sign + a slow tail
	// that broke HYBRID reversion.) Reverts at root rho_fw=0.802 -> reversion-safe both regimes (Layer B precedent).
	[blockname='',name='fwstock_gap']
	fwstock_gap = rho_fw * fwstock_gap(-1) + alpha_fw_y * yhat_au(-1) + alpha_fw_i * (i_gap(-1)/100) + omega_sav * s_H_gap(-1) + eps_fw;

	[blockname='',name='wealth_gap']
	// D-lite-2: the financial leg reads the SFC stock fwstock_gap (Layer B revaluation + saving inflow) = ECB TWR=FWN+HWN.
	wealth_gap = rho_w * wealth_gap(-1) + (1 - rho_w) * (kappa_ph * ph_gap(-1) + kappa_fw * fwstock_gap(-1) + kappa_nfa * nfa_gdp(-1));

	// Layer D-lite-0 (2026-06-19): household SAVING gap = disposable-income gap MINUS consumption gap
	// (ECB-MC GSN = DIN − CON, in deviation/share-of-GDP form) — the income→savings accounting tie the model
	// lacked. A sum of REVERTING gaps -> s_H_gap reverts -> bounded (reversion-safe by construction). REPORT-ONLY
	// leaf: nothing reads it (D-lite-0 bit-identical); D-lite-2's fwstock_gap reads s_H_gap(-1). Not a belief state.
	// ★ D5 (2026-06-19): THIS line IS the ECB-MC nominal-disposable-income identity (DINL/DINT/DINP -> DIN, minus CON), in
	// AUSPAC's deviation/share form — the three income gaps wt_H/tr_H/prop_H ARE DINL/DINT/DINP (shares 0.71/0.12/0.10 of
	// gross disposable income), c_share_sav*ln_c_level IS CON. An accounting-grade nominal-LEVEL DIN (DE_WAN=comp/head x
	// employees etc.) adds NO behavioural channel (c_hat/ln_c_level already read all 3 income gaps) and the OCOR target uses
	// REAL deflated income — so D5a (a report-only DINL/DINT/DINP decomposition overlay) is DEFERRED unless a downstream
	// report consumes a nominal DIN level; D5c (the live nominal rebuild) folds into the nominal-P·Q migration + needs D2.
	// See WEALTH_CONSUMPTION_DEFERRED_C3_D2_D3_D5_SCOPING_2026-06-19.md §D5.
	[blockname='',name='s_H_gap']
	s_H_gap = w_sav_L * wt_H_real_gap + w_sav_T * tr_H_real_gap + w_sav_P * prop_H_real_gap - c_share_sav * ln_c_level;

	[blockname='',name='BLR_hat']
	BLR_hat = rho_BLR * BLR_hat(-1) + (1 - rho_BLR) * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + eps_BLR;

	[blockname='',name='MAPI_hat']
	MAPI_hat = rho_MAPI * MAPI_hat(-1) + (1 - rho_MAPI) * ph_gap + eps_MAPI;

	[blockname='',name='MAPU_hat']
	MAPU_hat = rho_MAPU * MAPU_hat(-1) + (1 - rho_MAPU) * (dln_ih - g_ih) + eps_MAPU;

	// Growth-neutrality trend (wp1044 Eq 35): RW around zero in production model;
	// varobs in au_pac_bayesian.mod (Kalman pulls it onto the HP-trend data path).
	[blockname='',name='dy_bar_gap']
	dy_bar_gap = dy_bar_gap(-1) + eps_dy_bar;

	// ===== W1-W5 ECB-MC App E/F gap-closure equations (2026-06-20) =====
	// W1.2 composite REAL housing user cost (ECB DE_HH_U_IHR), fraction form: mortgage-rate gap
	//   - expected-inflation gap + property-tax gap - expected capital gain.
	[blockname='',name='uc_h_gap']
	uc_h_gap = (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) / 100 - pi_au_gap / 100 + tau_prop_gap - c_eg_h * dln_ph(-1);

	// W1.2 property-tax / land-tax RATE gap (exogenous AR(1), fraction; ECB S_TIH housing-tax lever).
	[blockname='',name='tau_prop_gap']
	tau_prop_gap = rho_tau_prop * tau_prop_gap(-1) + eps_tau_prop;

	// W1.1 house-price LEVEL fundamentals target (ECB DE_OS_RPPD): household real income gaps
	//   (labour+transfer+property) + composite user cost. dln_ph error-corrects to this (live in R2).
	[blockname='',name='ph_eq']
	ph_eq = beta_phy * (wt_H_real_gap(-1) + tr_H_real_gap(-1) + prop_H_real_gap(-1)) + beta_phuc * uc_h_gap(-1) + beta_rent_ph * p_Qdw_level(-1) - theta_uc * uc_trend(-1);   // LEVELS MIGRATION: + rent capitalization (p_Qdw_level) - user-cost-in-levels (uc_trend). beta_phy/beta_phuc=0 (W1.1 retired); beta_rent_ph/theta_uc are the levels loadings

	// LEVELS MIGRATION: trend real user cost = slowly-reverting (rho_uc_tr<1) accumulator of the real-rate gap.
	// Captures the LOW-FREQUENCY user-cost -> price-rent-ratio channel the estimation identified (theta_uc levels-SIG,
	// cyclically insig). Reverts -> ph_eq reverts -> ph_gap reverts (BK-safe). Feeds ph_eq only (R2-flip).
	[blockname='',name='uc_trend']
	uc_trend = rho_uc_tr * uc_trend(-1) + (1 - rho_uc_tr) * ((i_gap(-1) - pi_au_gap(-1)) / 100) + eps_uc_tr;

	// W2 household DEPOSIT/savings rate (ECB DE_HH_L_DEP): cash/long blend + below-cash spread, AR(1) repricing.
	[blockname='',name='i_dep']
	i_dep = rho_dep * i_dep(-1) + (1 - rho_dep) * (omega_dep * i_au + (1 - omega_dep) * i_10y + spread_dep) + eps_dep;

	// W3.1 exogenous trend-hours-per-worker target (ECB DE_T_C_LNH), gap form (mirror u_star_gap).
	[blockname='',name='h_star_gap']
	h_star_gap = rho_hstar * h_star_gap(-1) + eps_hstar;

	// W4 report-only GDP-deflator activity Phillips (ECB DE_A_YED): output-gap slope theta_yed + wage gap
	//   + anchor. Routes NOTHING live; built for the flat-vs-sloped AU comparison (decision: test -> document).
	[blockname='',name='piQ_phil_rep']
	piQ_phil_rep = lambda_yed * piQ_phil_rep(-1) + (1 - lambda_yed) * pibar_au + theta_yed * yhat_au(-1) + gamma_yed_w * pi_w_gap(-1);

	// W5 sovereign/country risk premium (ECB DE_CP_10Y): govt net-worth gap (debt) + budget deficit (b_G).
	//   w_G is net worth (SS -1.6): debt up => (w_G-w_G_ss)<0 => premium up. Lagged => no within-period loop. Live in R2.
	[blockname='',name='cp_gap']
	cp_gap = rho_cp * cp_gap(-1) - phi_db * (w_G(-1) - w_G_ss) - phi_df * b_G(-1);

end;

steady_state_model;

    // E-SAT
    ibar     = i_ss;
    pibar_au = pi_ss_au;
    pibar_us = pi_ss_us;
    yhat_au  = 0;
    yhat_us  = 0;
    i_au     = i_ss;
    pi_au    = pi_ss_au;
    pi_us    = pi_ss_us;
    i_gap    = 0;
    pi_au_gap = 0;
    pi_us_gap = 0;

    // Production function (Section 4.3)
    dln_k        = 0;         // zero capital growth at SS (gap model)
    dln_y_star   = g_y;       // BGP: potential grows at g_y in ALL regimes (dl conversion)
    dln_tfp      = 0;         // zero TFP growth at SS
    ln_tfp_LR    = 0;         // FR-BDF residual at baseline (gap model)
    ln_tfp       = 0;         // smoothed TFP level converges to ln_tfp_LR = 0 at SS

    // Wage-price spiral (Stage 9c)
    dln_prod     = 0;         // zero productivity growth at SS
    dln_ulc      = pi_ss_au;  // ULC grows at inflation rate at SS

    // VA price block
    piQ          = pi_ss_au;
    piQ_dom      = pi_ss_au;   // domestic (ex-mining) VA inflation

    // Wage Phillips curve
    u_gap        = 0;
    u_star_gap   = 0;         // W3 NAIRU deviation zero at SS
    nairu_rep    = u_star_ss; // W3 NAIRU level at SS
    lfp_gap      = 0;         // W4 participation gap zero at SS
    h_gap        = 0;         // W4 hours gap zero at SS
    u_meas_rep   = 0;         // W4 measured-u gap zero at SS
    pv_u_gap     = 0;         // PV of future unemployment gaps = 0 at SS
    pi_w         = pi_ss_au;  // wages grow at LR inflation rate at SS
    pi_w_gap     = 0;

    // Employment PAC
    dln_n          = g_pop;   // BGP (all regimes): employment grows at g_pop
    dln_n_star     = 0;
    dln_n_star_bar = 0;
    n_gap          = 0;
    dln_n_1        = g_pop;   // lag-of-dln_n siblings at the employment drift
    dln_n_2        = g_pop;
    dln_n_3        = g_pop;

    // Household consumption PAC
    pv_yh          = 0;       // permanent income PV = 0 at SS (gap model)
    pv_r_lh_gap    = 0;       // real lending rate PV = 0 at SS (FR-BDF eq 61)
    dln_c          = g_c;     // BGP (all regimes): consumption grows at g_c=g_y
    dln_c_star     = 0;
    dln_c_star_bar = 0;
    c_gap          = 0;

    // User cost of capital: uc_k = wacc + delta_k at SS (real, %/q; pi_ib=piQ at SS)
    uc_k           = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE_ss) + w_LB_firms*(i_ss+(1-omega_lb)*tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB_ss) + 100*delta_k - pi_ss_au;
    uc_k_gap       = 0;    // W1: user-cost gap zero at SS
    dln_uc_k       = 0;

    // Business investment PAC
    dln_ib         = g_ib;    // BGP (all regimes): business investment grows at g_ib=g_y
    dln_ib_star    = 0;
    dln_ib_star_bar = 0;
    ib_gap         = 0;
    dln_ib_1       = g_ib;   // lag-of-dln_ib at the investment drift

    // Household investment PAC
    dln_ih         = g_ih;    // BGP (all regimes): housing investment grows at g_ih=g_y
    dln_ih_star    = 0;
    dln_ih_star_bar = 0;
    ih_gap         = 0;
    dln_ih_1       = g_ih;   // lag-of-dln_ih at the housing-investment drift

    // Financial block
    tp             = tp_ss;                         // term premium at SS
    pv_i           = i_ss;                          // PV of future short rates = current rate at SS
    i_10y          = i_ss + tp_ss;                  // 10Y yield = short rate + term premium
    s_COE          = s_COE_ss;                      // equity spread at SS
    s_LB_firms     = s_LB_firms_ss;                 // bank lending spread at SS
    s_BBB          = s_BBB_ss;                      // BBB bond spread at SS
    i_COE          = i_ss + (1-omega_coe)*tp_ss + s_COE_ss;       // W2 blended cost of equity at SS
    i_LB_firms     = i_ss + (1-omega_lb)*tp_ss + s_LB_firms_ss;   // W2 blended bank lending rate firms at SS
    i_BBB          = i_ss + (1-omega_bbb)*tp_ss + s_BBB_ss;        // W2 blended BBB bond rate at SS
    wacc           = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE_ss) + w_LB_firms*(i_ss+(1-omega_lb)*tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB_ss);
    s_gap          = 0;                             // PPP holds at SS
    pv_i_uip       = 0;                             // forward UIP PV = 0 at SS (i_au = ibar)

    // Trade block (proper ECM, all level deviations zero at SS)
    dln_x          = g_x;     // dl: host_ss = g_x (= g_world)
    dln_x_res      = 0;       // resource export growth (decomposition)
    dln_x_nonres   = g_x / (1 - w_x_res);   // dl: dln_x_res_ss=0
    ln_x_level     = 0;
    ln_x_eq        = 0;
    ln_wdr         = 0;
    dln_wdr        = g_world;
    x_gap          = 0;
    dln_m          = g_m;     // BGP (all regimes): imports grow at g_m=g_y
    ln_m_level     = 0;

    // Demand deflators: all converge to pi_ss_au at SS
    pi_c           = pi_ss_au;
    pi_ib          = pi_ss_au;
    pi_ih          = pi_ss_au;
    pi_x           = pi_ss_au;
    pi_m           = pi_ss_au;

    // Commodity prices (Stage 11b)
    dln_pcom       = 0;       // zero commodity price growth at SS
    cn_gap         = 0;       // China IP-yoy gap leaf

    // Government
    dln_g          = g_g;     // BGP (all regimes): govt consumption grows at g_g=g_y
    dln_ig         = g_g;     // govt investment grows at g_g=g_y at SS
    ln_IG          = 0;       // de-drifted govt-investment level, SS=0
    pi_g           = pi_ss_au;
    pi_w_m         = pi_ss_au;   // satellite
    pi_w_nmk       = pi_ss_au;   // public-wage follower satellite

    // GDP identity
    yhat_dom       = 0;       // zero at SS (all components zero)

    // Stage 12: new variables
    rw_gap         = 0;                            // pi_w - piQ - dln_prod = 0
    iad            = 0;                            // all dln_j = 0 => iad = 0
    i_lh           = i_ss + (1 - omega_lh) * tp_ss + spread_lh;     // bank lending rate at SS (blended anchor)
    dln_ph         = 0;                            // zero real housing price growth at SS
    ph_gap         = 0;                            // housing prices at trend at SS

    // Sector financial accounts
    w_F            = w_F_ss;                       // firms at SS net asset ratio
    w_G            = w_G_ss;                       // government at SS debt ratio
    w_N            = w_N_ss;                       // NPISH at SS
    w_H            = -(w_F_ss + w_G_ss + w_N_ss); // households = residual (closed economy)
    i_F            = i_ss + tp_ss + i_F_prem;      // firms effective return at SS
    i_G            = i_ss + tp_ss;                  // government return = i_10y at SS
    i_H            = i_ss + tp_ss + i_H_prem;      // households effective return at SS
    i_N            = i_ss + tp_ss + i_N_prem;      // NPISH effective return at SS
    tau_F          = tau_F_ss;
    tau_G          = tau_G_ss;
    tau_N          = tau_N_ss;
    yf_F           = i_F * w_F_ss - tau_F_ss;      // firms property income at SS
    yf_G           = i_G * w_G_ss;                  // government property income at SS
    yf_H           = i_H * (-(w_F_ss+w_G_ss+w_N_ss)) + tau_F_ss + tau_N_ss + tau_G_ss;   // + tau_G routed to households
    yf_N           = i_N * w_N_ss - tau_N_ss;
    b_F            = 0;                             // firms balanced at SS (deviations = 0)
    b_G            = 0;                             // government balanced at SS
    b_H            = 0;                             // households balanced at SS
    b_N            = 0;                             // NPISH balanced at SS
    b_ROW          = 0;                             // ROW balanced at SS

    // PAC TCM variables (zero at SS)
    piQ_aux_l      = 0;
    piQ_star_l     = 0;

    // Log-level / PAC variables: zero at SS (gap model, demeaned)
    pQ_level       = 0;
    pQ_level_nm    = 0;
    pQ_level_nm_cyc = 0;

    // ECM consumer price-level accumulators (gap form, SS=0)
    p_C_level       = 0;
    p_M_level       = 0;
    p_C_star_level  = 0;
    p_IB_level      = 0;
    p_IB_star_level = 0;
    p_IH_level      = 0;
    p_IH_star_level = 0;
    // Energy / non-energy import split SS
    dln_m_ne        = 0;
    dln_m_e         = 0;
    ln_m_ne_level   = 0;
    ln_m_e_level    = 0;
    ln_d_iad_ne     = 0;
    ln_d_iad_e      = 0;
    ln_m_ne_eq      = 0;
    ln_m_e_eq       = 0;
    m_ne_gap        = 0;
    m_e_gap         = 0;
    iad_e           = 0;
    pi_m_ne         = pi_ss_au;
    pi_m_e          = pi_ss_au;
    p_M_ne_level    = 0;
    p_M_ne_star_level = 0;
    p_M_e_level       = 0;
    p_M_e_star_level  = 0;
    p_X_level         = 0;
    p_X_star_level    = 0;

    // Consumption PAC TCM + level variables
    c_aux_l        = 0;
    c_star_l       = 0;
    ln_c_level     = 0;

    // Business investment PAC TCM + level variables
    ib_aux_l       = 0;
    ib_star_l      = 0;
    ln_ib_level    = 0;
    ln_ib_level_nm = 0;

    // Household investment PAC TCM + level variables
    ih_aux_l       = 0;
    ih_star_l      = 0;
    ln_ih_level    = 0;

    // Employment PAC TCM + level variables
    n_aux_l        = 0;
    n_star_l       = 0;
    ln_n_level     = 0;
    ln_n_level_nm  = 0;

    // Trend level accumulators (all zero at SS)
    ln_QN          = 0;
    ln_QN_g_target = 0;
    ln_QN_nm_cyc   = 0;
    ln_QN_cyc      = 0;
    ln_QN_m_cyc    = 0;
    g_hat          = 0;       // govt EC target = ln_QN

    ln_Q           = 0;
    // Sector potential-output reporting aggregates
    dln_y_star_m   = g_qm;    // mining potential SS (two-speed)
    dln_y_star_nm  = g_qnm;   // non-mining-mkt potential SS (offset holds aggregate dln_y_star=g_y)
    dln_y_star_nmk = g_y;
    dln_y_star_dw  = g_y;
    ln_QN_m        = 0;
    ln_QN_nm       = 0;
    ln_K_nm        = 0;       // CES capital input (detrended SS)
    ln_N_eff       = 0;       // CES effective-labour input (detrended SS)
    ln_wdr_dd      = 0;       // de-drifted world-demand (export-capacity CES leg)
    ln_QN_nmk      = 0;
    ln_QN_g        = 0;   // cumulated own-production-G GDP contribution
    ln_QN_dw       = 0;
    ln_pot_trend   = 0;       // BGP-trend intercept level (detrended SS)
    ln_nmk_resid   = 0;       // non-market trend/shock residual level
    ln_QN_recon    = 0;
    ln_q_nm_real   = 0;
    yhat_nm        = 0;
    q_m_gap        = 0;
    yhat_nmk_gap   = 0;
    yhat_dw_gap    = 0;
    yhat_E         = 0;       // GDP-E output gap = ln_Q_E - ln_QN (diagnostic)
    ln_Q_E         = 0;       // GDP-E (expenditure) de-drifted level accumulator (diagnostic)
    sd_gap         = 0;       // GDP-E minus GDP-P statistical discrepancy (diagnostic)
    ln_Q_div       = 0;       // free bottom-up Divisia GDP primitive (report-only)
    yhat_div       = 0;       // pure residual-identity gap ln_Q_div - ln_QN (report-only)
    dln_Q_nm_dem   = w_qn_nm*g_qnm;       // de-drifted market-demand VA growth
    ln_Q_nm_dem    = 0;       // de-drifted market-demand GDP level
    yhat_nm_resid  = 0;       // market residual gap
    qn_m_abs       = 0;       // smoothed mining-capacity absorption driver
    iv_stock       = 0;       // §3c inventory stock-EC (detrended SS)
    iv_gap         = 0;       // inventories/stockbuilding gap (report-only)
    ln_YEN         = 0;       // C1/C2 nominal-P*Q hub (detrended SS)
    ln_XN          = 0;
    ln_MN          = 0;
    ln_CN          = 0;
    ln_IBN         = 0;
    ln_IHN         = 0;
    ln_GN          = 0;
    tbn_gdp        = 0;
    tb_gap         = 0;       // trade-balance (net-exports) gap (report-only)
    nfa_gdp        = 0;       // NFA-to-GDP accumulator (report-only)
    ca_gap         = 0;       // W9 current-account/GDP gap (report-only)
    inc_out_gap    = 0;
    gni_gap        = 0;
    rev_res_gap    = 0;
    gov_debt_res   = 0;
    p_Qg_level     = 0;   // pi_g = pi_ss_au at SS -> zero increment
    pcom_gap       = 0;
    cf_ibm_gap     = 0;    // quasi-rent cash flow to reproducible mining capital
    tot_gap        = 0;
    ib_m_hat       = 0;
    dln_ib_m       = 0;
    ln_ib_m_level  = 0;
    ln_ib_m_cyc    = 0;
    p_Qm_level     = 0;
    dln_k_m        = 0;
    dln_k_nm       = 0;
    ln_K_m         = 0;
    ln_Q_m         = 0;
    dln_Q_m        = g_qm;
    ln_N_m         = 0;
    pi_Q_m         = 0;
    ln_Q_nmk       = 0;
    dln_Q_nmk      = g_y;
    ln_N_nmk       = 0;
    dln_y_star_ag  = g_y;     // ag potential growth = trend at SS
    ln_QN_ag       = 0;
    yhat_ag_gap    = 0;
    ln_Q_ag        = 0;
    dln_Q_ag       = g_y;
    ln_N_ag        = 0;
    ln_Q_nonfarm   = 0;       // non-farm reporting measures (de-drifted, SS=0)
    yhat_nonfarm   = 0;
    ln_N_nonfarm   = 0;
    dln_prod_nf    = g_y - g_pop;   // = g_prod: non-farm productivity growth now CORRECT (employment ln_N trends g_pop)
    dln_k_g        = 0;
    ln_K_g         = 0;
    dln_k_dw          = 0;
    ln_K_dw           = 0;
    hd_gap            = 0;   // housing demand pressure
    dln_y_star_dw_rep = 0;
    pi_Q_dw           = 0;
    p_Qdw_level       = 0;
    ln_Q_dw           = 0;
    ln_C_star      = 0;
    ln_C           = 0;
    ln_IB_star     = 0;
    ln_IB          = 0;
    ln_IH_star     = 0;
    ln_IH          = 0;
    ln_N_star      = 0;
    ln_N           = 0;
    ln_K           = 0;
    ln_P_star      = 0;
    ln_P           = 0;

    // FX-bearing price-level infrastructure (gap-model SS=0)
    pcm_f_level     = 0;
    e_level         = 0;
    de_level        = pi_ss_au - pi_ss_us;   // PPP nominal-depreciation drift = 0.125 %/q (percent-scaled)
    ln_G            = 0;                      // fiscal device-F level (drift reported off-model as ln_G + g_y*t)
    dln_G_rep       = g_g;                    // report-only realized govt-spending growth (SS=g_g)
    pcm_aud_level   = 0;
    p_oil_usd_level = 0;
    p_oil_aud_level = 0;

    // HICP reporting block — all components at SS = pi_ss_au (identity-preserving)
    pi_au_food     = pi_ss_au;
    pi_au_energy   = pi_ss_au;
    pi_au_core     = pi_ss_au;
    pi_au_trad     = pi_ss_au;
    pi_au_nontrad  = pi_ss_au;
    pi_au_trim     = pi_ss_au;

    // Demographic trend gap, zero at SS
    dln_pop_bar    = 0;
    nmk_trend      = 0;    // NDIS/care-economy trend leaf

    // US monetary policy block
    ibar_us        = i_ss_us;
    i_us           = i_ss_us;
    ustp_gap       = 0;    // W6-D2 US term-premium gap, zero at SS

    // Tax gaps, zero at SS
    tau_GST_gap    = 0;
    tau_PAYG_gap   = 0;
    tau_CIT_gap    = 0;
    DSR_gap        = 0;    // credit/DSR block
    dep_inc_gap    = 0;    // deposit interest-income cash-flow gap (asset-side net-saver leg)
    lev_nfc_gap    = 0;    // NFC leverage gap

    // Household wage+transfer income gap, zero at SS
    wt_H_real_gap  = 0;
    tr_H_real_gap  = 0;    // W8(a) transfer-income gap zero at SS
    prop_H_real_gap = 0;   // Layer A property-income gap zero at SS
    fwstock_gap    = 0;    // Layer D-lite-2 SFC financial-wealth stock (Layer B fw_gap + saving inflow) zero at SS
    // Nominal P*Q overlay (P0) reporting share-deviations: zero at SS (all component levels are 0 at SS)
    share_Qm_nom     = 0;
    share_Qnm_nom    = 0;
    share_Qnmk_nom   = 0;
    share_Qdw_nom    = 0;
    share_Qag_nom    = 0;
    share_VA_sum_nom = 0;
    share_x_nom      = 0;
    share_m_nom      = 0;
    // P0b expenditure-side overlay (all leaf reporting, SS=0)
    share_c_nom      = 0;
    share_ib_nom     = 0;
    share_ih_nom     = 0;
    share_g_nom      = 0;
    share_ig_nom     = 0;
    share_E_sum_nom  = 0;
    // Household wealth gap, zero at SS (pure-gap model)
    wealth_gap     = 0;
    s_H_gap        = 0;    // Layer D-lite household saving gap zero at SS


    // Auxiliary forecasters, zero at SS
    BLR_hat        = 0;
    MAPI_hat       = 0;
    MAPU_hat       = 0;

    // HP-filtered trend GDP growth, demeaned
    dy_bar_gap     = 0;

    // Insulated belief VAR shadow states (REGIME=0 only): all gaps -> 0 at SS
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
    b_yhat_nm = 0; b_q_m_gap = 0; b_yhat_nmk_gap = 0; b_yhat_dw_gap = 0;
    b_i_gap = 0; b_i_gap_lag = 0; b_pi_au_gap = 0; b_u_gap = 0; b_yhat_us = 0;
@#endif
    // === W1-W5 gap-closure SS (gaps SS=0; i_dep/piQ_phil_rep at their anchors) ===
    ph_eq          = 0;
    uc_trend       = 0;
    uc_h_gap       = 0;
    tau_prop_gap   = 0;
    i_dep          = i_ss + (1 - omega_dep) * tp_ss + spread_dep;
    h_star_gap     = 0;
    piQ_phil_rep   = pi_ss_au;
    cp_gap         = 0;
end;


// ===================================================================
// Equation-by-equation OLS/calibration writeback (wp1044 methodology,
// no joint MCMC; PAC blocks Phase L2 iterative-OLS, non-PAC single-eq OLS)
// ===================================================================

// --- VA-price PAC (L2 OLS, wp1044 Eq 16, N=108, R2=0.41) ---
b0_pQ       = 0.2580;   // ECM speed on p*_Q - p_Q
b1_pQ       = 0.3039;   // piQ lag
b2_pQ       = -0.0760;  // yhat_au contemp (AU wrong-signed, insig)

// --- Consumption PAC (L2 OLS, wp1044 Eq 35, N=103, R2=0.81) ---
b0_c        = 0.1816;   // ECM speed on c*-c (t=2.56). DATA-AUDIT 2026-06-22 (GDP-F3): re-estimated on ABS 5206 HH FCE A2304081W (was 0.2307 off the FRED proxy), per ABS-for-AU-data sourcing policy; c_star re-anchored to the ABS trend. -> h_pac_c regenerated.
b1_c        = 0.0100;   // Δc lag (hit clamp)
b2_c        = -0.71;    // SR rate semi-elasticity, DISPLAY SPACE (x100; /100 in equation).
                        // Calibration at FR-BDF anchor (-1.07); live regressor is i_gap LEVEL.
b3_c        =  0.0265;  // HtM level-diff (AU not identified)

// --- BI PAC (wp1044 Table 3.5.13, Option 1) ---

// --- Housing inv PAC (L2 OLS, wp1044 Eq 37, N=70, R2=0.50) ---
b0_ih       = 0.3165;   // ECM speed on I*_H/I_H (t=4.15). DATA-AUDIT 2026-06-22 (GDP-F4 REFRESH): was 0.5996, re-estimated on MEASURED SA ABS Dwellings-Total (A2304098T) — the old synthetic 0.30*total-GFCF split carried total-investment growth, inflating the speed.
b1_ih       = 0.0684;   // Δlog I_H lag (t=0.55, insig — written back verbatim). DATA-AUDIT 2026-06-22: was 0.3539; the synthetic split (=total-GFCF growth) was smoother/more persistent than measured dwelling investment.
b3_ih       = 0.2179;   // contemp Δy-ỹ (t=0.70, insig but now CORRECTLY signed: output gap -> dwelling inv +). DATA-AUDIT 2026-06-22: was -0.0723 (wrong-signed) off the synthetic split.

// --- Employment PAC (L2 OLS, wp1044 Eq 30, depth 3, N=124, R2=0.81) ---
b0_n        = 0.4798;   // ECM speed on n*_S-n_S (exact depth-3 chi)
b1_n        = 0.2506;   // Δn lag 1
b5_n        = -0.0231;  // contemp Δq̂ (insig)

// --- Wage Phillips curve (wp1044 Eq 24) ---
// lambda_w=0.2017, gamma_w=0.4579, kappa_w=+0.0544 declared lines 709-711.
// kappa_w>0 required so wages fall with slack (u_gap>0=slack).

// --- CPI Phillips / deflator channel (single-eq OLS on AU CPI gap; wp1044 Eq 51).
//     AU "flat Phillips": only persistence identified. N=121, R^2=0.063. ---
alpha_pc     =  0.0006;  // contemp VA→CPI
kappa_pi     = -0.0336;  // Phillips slope (insig + wrong-signed)
lambda_pi    =  0.2588;  // CPI persistence (t=2.76)
a_pQ_w       =  0.4367;  // wage→piQ_hat aux
alpha_pc_lag =  0;       // dropped: corr(piQ_gap_lag, pi_m_gap)=0.9998
beta_pc_m    = -0.0042;  // import→CPI passthrough
b_ECM_pc     =  0.0888;  // ECM speed (AU Engle-Granger, t=9.6); AU import weight 0.20 ~= omega_pc
gamma_oil    = 0.0;      // ZEROED (AU OLS -0.0147 t=-1.61 insig + wrong-signed). Belief aux keeps 0.03.

// ====================================================================
// Phase W: calibration.inc Bayesian-posterior overrides for the
// aux-regression parameters.
//
// The auto-generated parameter block above inherits PLACEHOLDER values
// from dynare/aux/aux_*.mod; the Bayesian posteriors live in
// simulation/identities/calibration.inc which is not @#included by any
// .mod — without this block the *_hat processes run stale dynamics.
// These overrides change piQ_hat/c_hat/ib_hat/ih_hat/n_hat/yh_ratio_hat/
// rKB_hat at runtime, feeding PAC eqs via the b0_*·(*_hat(-1)-level(-1))
// ECM term and the h_pac_*_var_*_hat_lag_1 policy-function coefficient.
//
// Caveat: the h_pac coefficients were generated by pac.print() against
// the placeholder VAR, so the policy-function projection is not fully
// self-consistent with the runtime *_hat process (full consistency needs
// re-templating the aux .mod files + re-running cherrypick/aggregate).
// The non-mining clones (piQ_hat/ib_hat/n_hat re-pointed to yhat_nm) ARE
// aligned with their belief VARs; the aggregate aux mismatch still stands.
// ====================================================================

// VA-price PAC auxiliary
rho_pQ_aux   =  0.334;
a_pQ_y       =  0.043;
a_pQ_i       = -0.021;
a_pQ_pi      =  0.007;
a_pQ_u       = -0.021;
// a_pQ_w overridden at line 1425 to AU posterior 0.4367.

// Employment PAC auxiliary
// dl: STRUCTURAL trend-labour-FOC target (FR-BDF DE_OLNN) — unit LR output
// elasticity + demographic trend; reduced-form cyclical proxies dropped.
rho_n_aux    =  0.743;
a_n_y        =  0.257;   // (1-rho_n_aux)*1.0 — unit output elasticity
a_n_i        =  0.0;
a_n_pi       =  0.0;
a_n_u        =  0.0;     // tautological w/ u_gap=-ln_n

// Household income-output ratio auxiliary
rho_yh_aux   =  0.93;    // AU smoother (s.e. 0.002)
a_yh_y       =  0.12;    // AU smoother (s.e. 0.006)
a_yh_u       = -0.07;    // AU smoother (s.e. 0.003)

// Consumption PAC auxiliary
// dl: ECB-BASE structural target (Ando-Modigliani PIH) — desired consumption
// tracks PERMANENT INCOME minus REAL user cost; disposable-income channel kept.
rho_c_aux    =  0.581;
a_c_y        =  0.419;   // dl REGIME=0: unit permanent-income elasticity (=1-rho_c_aux)
a_c_i        = -0.48;    // FR-BDF theory anchor (wp1044 alpha1=-1.15). DISPLAY SPACE (x100;
                         // /100 in equation). a_c_i = -a_c_pi (real rate).
a_c_pi       =  0.48;    // pair of a_c_i (user cost = real rate (i_gap-pi_au_gap)/100)
a_c_u        =  0.0;
a_c_yh       =  0.419;   // D2 (2026-06-23, SHIPPED): ECB/FR-BDF UNIT perm-income elasticity (=1-rho_c_aux) on the cyclical disposable-income leg (yh_ratio_hat) of the consumption target c_hat. THEORY TARGET IMPOSED: the legacy "unit breaks BK edim 5->7" no longer binds (re-tested on the current model: VAR max|eig|=1.000, all 3 regimes PASS, nom_ok=1). Was calibrated to 0.10 for that now-defunct constraint. Effect: monetary output IRF VAR yhat -0.35->-0.39 (peer-mid, ECB/FR-BDF ~-0.4..-0.5); PRICES UNCHANGED (flat AU price-Phillips: CPI -0.30 p.a., wage -0.99 both bit-identical); dln_c moment 1.02->1.03. Re-enables a (tame, +10%) consumption->output accelerator. See EXPECTATIONS_MCE_INVESTIGATION sec.9.

// Layer C (2026-06-19): wealth-anchored OCOR consumption target legs (ECB-MC DE_HH_OCOR, App-E line 92:
//   log(OCOR)=log(TWR)+c+Σ de_beta_cons_i*(log income_i − log TWR)+trend). C0 = all INERT (=0 -> bit-identical).
// BOUNDED variant: wealth anchor + SMALL income legs — ECB STRUCTURE, AU MAGNITUDE. The ECB labour-dominant
// betas (~0.8) are reversion-INFEASIBLE (wt_H_real_gap loads yhat_au=0.50 -> rebuilds the consumption->output
// amplifier that forced a_c_yh down to 0.10; at beta_cl~0.8 the monetary IRF sign-flips +0.59%@Q31) AND 3-25x
// the AU level-OLS (free wealth loading ~0.12-0.20, MPC ~0.6c). NOT promoted to belief states (var_c untouched)
// -> documented seam (like tau_PAYG_gap auto-stabiliser / wt_H / fw_gap), NO h_pac_c regen. See
// WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING_2026-06-19.md §1.
a_c_w        =  0.05;    // C1 ON: wealth anchor in the OCOR LEVEL target c_hat (replaces the retired SR alpha_c_w).
                         // Calibrated to the level-OLS housing-wealth MPC (estimate_wealth_consumption_level.m: +0.047,
                         // t=0.69, RBA Dvornak-Kohler 2007 range) — the SAME anchor the SR term used. With rho_c_aux=0.581
                         // the effective cointegrating loading is a_c_w/(1-rho_c_aux)=0.12, the lower end of the OCOR-
                         // regression free wealth loading (0.12-0.20). DATA, not BK, binds (the C-scoping sweep held BK +
                         // reversion across a_c_w in 0..0.419 REGIME=0); kept small. wealth_gap reverts -> reversion-safe.
beta_cl      =  0.03;    // C2 ON: labour permanent-income leg (beta_cl*wt_H_real_gap) in the OCOR target (additive form).
                         // Imposes the ECB labour-DOMINANT relative SHAPE (beta_l>beta_t>beta_p, level-OLS ~0.8:0.11) at a
                         // SMALL ABSOLUTE loading: the ECB ~0.8 is reversion-INFEASIBLE (wt_H_real_gap loads yhat_au at
                         // alpha_wtH_y=0.50 -> rebuilds the consumption->output amplifier; beta_cl~0.8 sign-flips the monetary
                         // IRF +0.59%@Q31). Trimmed 0.05->0.03 at D-lite finalisation to restore HYBRID reversion margin
                         // (the labour leg's yhat_au persistence is amplified by the forward jumpers). SR hand-to-mouth
                         // b_HtM=0.32 stays (TANK: liquidity-constrained share in SR + small permanent-income share in LR).
beta_ct      =  0.02;    // C2 ON: transfer leg (beta_ct*tr_H_real_gap), additive. Smaller (transfers ~1/4 labour share); countercyclical.
beta_cp      =  0.0;     // C2: property leg DROPPED — wrong-signed/insignificant on AU (gross -0.008 t=-0.4; net -0.044), the same Layer-A b_HtM_pr finding.

// Business-investment PAC auxiliary
rho_ib_aux   =  0.694;
a_ib_y       =  0.050;
a_ib_pi      =  0.023;
a_ib_u       =  0.004;

// Business-investment USER COST gap auxiliary
rho_rKB_aux  =  0.162;
a_rKB_i      =  0.242;

// Housing-investment PAC auxiliary
rho_ih_aux   =  0.699;
// dl: STRUCTURAL housing target (FR-BDF flexible accelerator wp1044 Eq 67):
// ih_hat = rho*ih_hat(-1) + (1-rho)*(income - sigma_h*(i_gap-pi_au_gap)), sigma_h=0.26.
a_ih_y       =  0.3010;  // (1-rho_ih_aux)*1.0 — unit income elasticity
a_ih_i       = -0.3132;  // DISPLAY SPACE, /100 in ih_hat. = -(1-rho)*sigma_h x4 (rate %/q)
a_ih_pi      =  0.3132;  // pair (a_ih_i=-a_ih_pi => real rate (i_gap-pi_au_gap)/100)
a_ih_u       =  0.0;

// ====================================================================
// HICP-style headline-decomposition reporting block. Weights from ABS
// Cat. 6401.0 + RBA Bulletin. Identity-preserving, one-way (zero feedback):
//   pi_au ≡ w_food·pi_au_food + w_energy·pi_au_energy + (rest)·pi_au_core
//   pi_au ≡ w_trad·pi_au_trad + (1-w_trad)·pi_au_nontrad
// ====================================================================
w_cpi_food        = 0.17;    // Food + non-alc bev (ABS 6401)
w_cpi_energy      = 0.07;    // Auto fuel + electricity + gas
w_cpi_trad        = 0.35;    // RBA tradeables share
// Component legs ESTIMATED on ABS 6401 components (estimate_cpi_components.m, N=142;
// food leg on piQ_dom):
delta_food_piQ    = 0.2831;  // Food ← domestic VA price piQ_dom (t=3.25 sig)
delta_food_pcom   = 0.0346;  // Food ← world-commodity passthrough (t=2.51)
delta_energy_pm   = 0.0660;  // Energy ← imported fuel (t=0.51 insig, right-signed)
delta_energy_pcom = 0.0989;  // Energy ← commodity passthrough (t=1.85)
delta_trad_pm     = 0.85;    // Tradeables ← imports (dominant)
delta_trad_pcom   = 0.15;    // Tradeables ← commodity passthrough
delta_trad_s      = +0.10;   // depreciation RAISES tradables prices (s-up=depreciation). Reporting-only.
rho_trim          = 0.85;    // Trimmed-mean persistence
delta_trim_piQ    = 0.70;    // Trimmed mean ← underlying VA-price trend

// ====================================================================
// Foreign monetary policy, demographic trends, tax decomposition,
// branch decomposition, BLR/MAPI/MAPU auxiliary forecasters.
// ====================================================================
rho_pop           = 0.95;
rho_nt            = 0.95;    // NDIS/care-economy trend persistence — calibrated leaf
lambda_ibar_us    = 0.985;
i_ss_us           = 0.625;
alpha_i_us        = 0.5;
beta_i_us         = 0.5;
rho_tau_GST       = 0.90;
rho_tau_PAYG      = 0.92;
rho_tau_CIT       = 0.94;
alpha_GST         = 0.05;
alpha_PAYG        = 0.10;
alpha_CIT         = 0.02;
// Credit/DSR block (wp1044 §3.7.2) — AU-estimated, endogenized (estimate_dsr_endogenous.m).
rho_DSR           = 0.2897;  // DSR-gap persistence GIVEN rate regressor (t=3.8, N=128)
d2y_ss            = 5.9098;  // LR DSR slope on i_lh, pp per %/q (= 4x annual D/Y 1.48; RBA E2 1.4-1.9)
alpha_DSR         = -0.1006; // Δ(DSR_gap)→dln_c, PERCENT-on-pp (insig, right-signed). /100 in dln_c_star_bar.
// Deposit interest-income cash-flow channel (asset-side net-saver leg; ECB DE_HH_B_IRN saver half). Mirrors DSR but
// loads the DEPOSIT rate i_dep, netting the borrower drain -> wires i_dep load-bearing (was report-only).
dep2y_ss          = 3.1939;  // LR deposit-income slope on i_dep, pp per %/q (= 4x deposit/income 0.80; ABS 5232 col20 deposits / ABS 5206 GDI, estimate_deposit_to_income.m; cf. d2y_ss=5.91 debt -> ~44% stock offset). Last-10yr mean (rising trend; conservative vs the higher current ~1.0+ ratio).
rho_dep_inc       = 0.2897;  // deposit-income gap persistence (CALIBRATED = rho_DSR mirror; FLAG estimate ABS 5206 interest receivable).
alpha_dep         = 0.05;    // Δ(dep_inc_gap)→dln_c, PERCENT-on-pp (>0: deposit income up -> consumption up). CALIBRATED ~0.5x|alpha_DSR|: savers' cash-flow MPC < leveraged borrowers' (Auclert 2019 redistribution channel) -> conservative net offset (~21% of the DSR drag). FLAG estimate. /100 in dln_c_star_bar.
rho_BLR           = 0.90;
rho_MAPI          = 0.85;
rho_MAPU          = 0.80;
// Wage+transfer income channel for rule-of-thumb consumers (FR-BDF wp1044 §3.5.1 eq 35).
rho_wtH           = 0.50;
alpha_wtH_y       = 0.50;
alpha_wtH_u       = 0.30;
alpha_wtH_tau     = -0.40;
// Layer A: property-income gap (dividends + imputed rent + net interest received); calibrated placeholders
// (A1 = estimate on ABS 5206 Household Income Account). b_HtM_pr=0 => INERT/bit-identical until A1 turns it on.
rho_prop          = 0.644;   // A1-EST (ABS 5206 A2302916W, t=7.2): property-income gap persistence
alpha_prop_y      = 0.377;   // A1-EST (t=1.1): procyclical (dividends/rent up in booms)
alpha_prop_ph     = 0.256;   // A1-EST (t=3.0, SIG): housing/rent-valuation loading on ph_gap
alpha_prop_i      = 0.50;    // interest-income loading on the rate gap (i_gap/100); KEPT conservative — the A1
                             // reduced-form estimate (1.68, t=2.3) is CYCLE-CONFOUNDED (booms have high rates AND high
                             // property income), so not mechanically mapped; sign robustly positive (interest received).
b_HtM_pr          = 0.05;    // Layer A1: property-income MPC. The A1 single-eq estimate (ABS 5206) is INSIGNIFICANT
                             // (-0.004, t=-0.26) => the direct property-income consumption channel is WEAK (low-MPC
                             // capital-income recipients + the offsetting debt-service side already in DSR_gap). So
                             // CALIBRATED small + positive to the theoretical low property-income MPC (cf. the housing
                             // leg alpha_c_w=0.03, also insig-estimate-calibrated). << labour b_HtM=0.32. Minor refinement.
// Wealth->consumption channel. rho_w = wealth-stock smoothing; kappa_ph/kappa_nfa =
// housing vs external weights (share-like). nfa_gdp leg OFF (kappa_nfa=0): PERMANENT-shifting (LR-unsafe).
// ★ D3 RETIRED 2026-06-19 — kappa_nfa stays 0 permanently (reversion-unsafe + AU-data-rejected + double-counts
// inc_out_gap). The hook is kept ONLY for the re-open trigger in the wealth_gap block comment; do not turn on.
rho_w             = 0.90;
kappa_ph          = 1.00;
kappa_nfa         = 0.00;
// Layer B: financial-wealth gap process (ABS 5232 A83722657A) + its composite weight kappa_fw.
rho_fw            = 0.802;   // B-EST (t=13.7): financial-wealth gap persistence (high — equities/super sticky)
alpha_fw_y        = 0.10;    // procyclical prior (equities rise in booms; B-EST -0.08 insig -> small positive)
alpha_fw_i        = -0.675;  // B-EST (t=-2.56, SIG): financial wealth FALLS with rates (equity/bond valuations) -> the
                             // wealth channel of monetary policy. Verified IRF-sane (B1); same (i_gap/100) convention as alpha_prop_i.
kappa_fw          = 0.50;    // B1: financial-wealth weight in the composite wealth_gap. The single-eq MPC alpha_c_fw is
                             // INSIGNIFICANT (-0.031, t=-0.42, joint w/ housing; ABS 5232) like housing/property, so
                             // CALIBRATED conservative (effective fin-wealth MPC = alpha_c_w*kappa_fw = 0.015, < housing
                             // 0.03; reflects super illiquidity). REVERSION-SAFE: fw_gap reverts (rho_fw<1), unlike kappa_nfa.
// Layer D-lite (2026-06-19): household SAVING identity (the income->savings accounting tie ECB-MC has,
// AUSPAC lacked) + a bounded domestic wealth-STOCK accumulator. s_H_gap = Σ w_sav_i*income_gap_i -
// c_share_sav*ln_c_level = disposable-income gap MINUS consumption gap (ECB GSN=DIN-CON, deviation/share form).
// w_sav_* = household income-source shares of GDP; c_share_sav = consumption share. D-lite-0 = report-only
// leaf (nothing reads s_H_gap -> bit-identical). D-lite-1 pins to ABS 5206/5232 saving-ratio data.
// D-lite-1 (2026-06-19): CALIBRATED to ABS 5206 shares of GROSS DISPOSABLE INCOME (the ABS household-saving-ratio
// denominator), estimate_sfc_saving_lite.m (n=239, 1959Q3-2019Q1): labour(comp A2302888X + GMI A2302887W)/GDI=0.713,
// transfers(A2302924W)/GDI=0.119, property(A2302916W)/GDI=0.101. The saving-ratio GAP is STATIONARY (AR(1)=0.732<1)
// -> safe to feed the D-lite-2 stock. c_share_sav anchored to 0.88 (= 1 - the published AU ~12% saving ratio), NOT the
// raw estimate 0.653: that is biased low by a chain-volume-consumption vs current-price-GDI level mismatch (implies a
// 35% saving ratio, implausible). 0.88 also makes a uniform income+consumption rise leave the saving gap ~flat (correct).
w_sav_L           = 0.899;   // labour-income share of GDI (compensation + gross mixed income). DATA-AUDIT 2026-06-22 (HGI-01): re-estimated on the CORRECTED GDI denominator (A2302912L; was 0.71 off the larger TOTAL-GROSS-INCOME A2302898C). estimate_sfc_saving_lite.m.
w_sav_T           = 0.152;   // transfer-income share of GDI (total secondary income receivable). DATA-AUDIT 2026-06-22: was 0.12.
w_sav_P           = 0.129;   // property-income share of GDI (dividends/rent/net interest received). DATA-AUDIT 2026-06-22: was 0.10. (Gross receivable legs sum >1 of NET GDI by taxes+payables — correct.)
c_share_sav       = 0.88;    // consumption share of GDI (= 1 - AU published saving ratio ~0.12). ANCHORED — NOT re-estimated (the gross-basis 0.827 implies a 17% gross saving ratio; the model uses the published net anchor). Audit HGI-02.
omega_sav         = 0.10;    // D-lite-2: SAVING-inflow weight into the fin-wealth stock fwstock_gap. SMALL by design
                             // (valuation moves ~0.7%/100bp >> saving flows ~0.06%) -> revaluation stays the cyclical
                             // driver (correct sign), saving is the slow secular accumulation (the SFC flow->stock tie).
// alpha_c_w CALIBRATED to RBA MPC-out-of-housing-wealth anchor (~0.03-0.04; Dvornak-Kohler
// 2007). Weakly identified: level-spec OLS gives +0.047 (t=0.69, N=113), correct sign + RBA
// magnitude, insignificant -> calibrate. A wealth effect is a LEVEL/stock effect.
// Estimator: data/pac_blocks/estimate_wealth_consumption_level.m.
alpha_c_w         = 0.0;    // Layer C1 (2026-06-19): RETIRED. Wealth moved from the SR consumption equation to the
                            // LR OCOR target c_hat (a_c_w). ECB-MC puts wealth in the target only; keeping both the SR
                            // term and the LR anchor double-counts the wealth->consumption pass-through. Was 0.03 (the
                            // RBA housing-MPC SR effect, which fully UNWOUND because wealth_gap reverts -> zero LR effect;
                            // the LR-target placement is what gives wealth a genuine cointegrating MPC). SR term kept in
                            // the equation (:ln_c_level) but zeroed for traceability.
b_HtM             = 0.32;
// wp1044 Eq 35 growth-neutrality coefficient on HP-filtered trend GDP growth.
b_PAC_c           = 0.8263;  // hybrid MCMC posterior [0.332, 1.360]. RETIRED from ln_c_level 2026-06-20:
                             // loaded the EXOGENOUS degenerate-RW proxy dy_bar_gap. Replaced by kappa_c_gn on the
                             // STRUCTURAL potential-growth deviation (dln_y_star-g_y). Param kept (dy_bar_gap stays
                             // an inert observable); reinstate the term only if reverting the native-GN upgrade.
// Consumption growth-neutrality correction MINTED from aux_consumption_dd.mod (dd trend_component_model on the
// permanent-income target; pac_c_pac_growth_neutrality_correction). Dimensionless (percent host x percent trend
// growth), so applies directly to (dln_y_star-g_y) with NO /100. ECB-MC-faithful: keeps the rich 18-state ll
// forecast, swaps only the additive forward trend-growth-anticipation term off an estimated proxy onto theory.
kappa_c_gn        = 0.0607862979381021;  // = aux_consumption_dd mint (b0_c=0.2307,b1_c=0.0100,beta_pac=0.98)

// ====================================================================
// BI block: wp1044 calibration import. AU business investment data
// structurally REJECTS the wp1044 PAC restriction (free PV(Δq̂) comes out
// ~-5 not structural +1; every strict-PAC config gives R^2<0). DECISION
// (PAC_BI_AU_EXPLORATION.md §7): import the French calibration for the BI
// block; AU mining-cycle dynamics enter via the E-SAT VAR / trade shocks.
// ====================================================================
b0_ib       = 0.096;   // wp1044 Table 3.5.13
b1_ib       = 0.33;    // wp1044 Table 3.5.13
b2_ib       = 0.11;    // wp1044 Table 3.5.13 (depth-2 PAC)
b3_ib       = 0.69;    // wp1044 Table 3.5.13 (coef on Δdf gap)
// omega_ib already 0.35; sigma_ces already 0.5366 (match wp1044)

// Equation-by-equation OLS residual standard deviations (wp1044 methodology)
shocks;
// ============================ SHOCK-STD UNITS DOCTRINE =============================
// Two-class system (classify_scale.m):
//   PERCENT/q  : rates, inflation, price growth (i_*, pi_*, tp, spreads, dln_pcom) — display x1.
//   FRACTION   : real-quantity log-deviations & growth deviations (yhat_*, q_m_gap, dln_c/ib/ih/
//                x/m/g/n deviations, s_gap, ph_gap, ln_*-levels) — display x100.
// Estimation layer works in PERCENT; estimated residual stds entering FRACTION-class equations
// are converted /100 below (coefficients are scale-invariant within blocks).
// CAVEAT: cross-class couplings estimated percent-on-percent (b2_c, kappa_pi, sigma_q, okun_coeff,
// a_c_PAYG, ...) are implicitly reinterpreted ~100x stronger than literal OLS provenance — that IS
// the project's published transmission (monetary -0.35% etc.); native fraction re-estimation is the
// eventual clean-up. kappa_w (:2622) is the MIRROR case (fraction INPUT -> percent OUTPUT): the
// significant wage-slack slope (u_hat coef -0.3387, t=-2.96) was muted ~100x, so kappa_w was
// re-scaled 0.3432 -> 34.32 (:1019) to apply the empirical slope (CPI monetary ~-0.010 %/q, gates PASS).
// ================================================================================================
    // E-SAT core: eps_i/eps_pi PERCENT-class; eps_q enters the LIVE fraction-class demand
    // bracket (:1810) + shadow belief — converted /100.
    var eps_q;          stderr 0.005356;  // E-SAT IS residual 0.5356% -> fraction
    var eps_i;          stderr 0.1105;    // Taylor rule OLS residual (percent)
    var eps_pi;         stderr 0.4867;    // Phillips OLS residual (percent)
    var eps_q_us;       stderr 0.011118;  // US output-gap AR residual -> fraction
    var eps_pi_us;      stderr 0.2625;    // US inflation-gap OLS residual (percent)
    var eps_ibar;       stderr 0.01;      // percent-class anchor drift (calibrated)
    var eps_pibar_au;   stderr 0.01;
    var eps_pibar_us;   stderr 0.01;
    var eps_w;          stderr 0.1397;    // wage Phillips OLS residual (percent)
    var eps_ustar;      stderr 0.1;       // W3 trend-NAIRU innovation (pp class, small; calibrated)
    var eps_lfp;        stderr 0.001;     // W4 participation-gap innovation (fraction class; calibrated)
    var eps_h;          stderr 0.005;     // W4 hours-per-worker-gap innovation (fraction class; calibrated)
    var eps_c;          stderr 0.018362;  // consumption L2 residual -> fraction
    var eps_pQ_nm;      stderr 0.6975;    // non-mining VA-price shock (percent)
    var eps_ib_nm;      stderr 0.027211;  // business-inv L2 residual -> fraction
    var eps_n_nm;       stderr 0.004852;  // employment L2 residual -> fraction
    var eps_ih;         stderr 0.013938;  // housing-inv L2 residual -> fraction
    var eps_10y;        stderr 0.0656;    // term-structure OLS residual (percent)
    var eps_tp;         stderr 0.05;      // (percent, calibrated)
    var eps_ustp;       stderr 0.06;      // W6-D2 US 10Y term-premium gap (percent class, calibrated)
    var eps_COE;        stderr 0.1;
    var eps_LB_firms;   stderr 0.1;
    var eps_BBB;        stderr 0.1;
    var eps_lev;        stderr 1.403;     // NFC leverage-gap AR residual (pp; reporting satellite)
    var eps_s;          stderr 0.03;      // FX/RER shock: fraction class (s_gap); ~AUD-TWI std 3% (calibrated)
    var eps_wdr;        stderr 0.005;     // world-demand trend innovation -> fraction
    var eps_x;          stderr 0.01;      // export shock -> fraction
    var eps_m_ne;       stderr 0.01;      // non-energy import shock -> fraction
    var eps_m_e;        stderr 0.03;      // energy import shock (volatile) -> fraction
    var eps_pc;         stderr 0.15;       // deflator inflations: percent class
    var eps_pib;        stderr 0.5;
    var eps_pih;        stderr 0.5;
    var eps_px;         stderr 0.5;
    var eps_pm_ne;      stderr 0.5;
    var eps_pm_e;       stderr 2.0;       // energy import prices volatile (percent)
    var eps_g;          stderr 0.003;     // govt-CONSUMPTION growth shock -> fraction
    var eps_ig;         stderr 0.006;     // govt-INVESTMENT growth shock (~2x eps_g; calibrated, disclosed)
    var eps_pg;         stderr 0.5;       // (percent class)
    var eps_tfp_LR;     stderr 0.001;     // permanent TFP level innovation: fraction class
    var eps_pcom;       stderr 6.4933;    // residual world-demand shock (percent; honest A$ ICP residual std)
    var eps_cn;         stderr 2.0853;    // China IP-yoy gap innovation (pp, percent)
    var eps_q_m;        stderr 0.01797;   // mining util-gap residual (FRACTION)
    var eps_ib_m;       stderr 0.07706;   // mining-inv residual -> fraction (block now fraction-internal)
    var eps_y_nmk;      stderr 0.0005;    // non-market potential-growth innovation -> fraction
    var eps_pdw;        stderr 0.3622;    // dwelling rent-deflator shock (percent, %/q)
    var eps_q_dw;       stderr 0.00239;   // dwelling util-gap residual -> fraction
    var eps_nmk;        stderr 0.00824;   // non-market util-gap residual -> fraction
    var eps_ag;         stderr 0.05854;   // AGRICULTURE weather/GRAIN innovation -> fraction (drives yhat_ag_gap)
    var eps_y_ag;       stderr 0.002;     // ag potential-growth (GAGU) innovation (small, calibrated)
    var eps_iv;         stderr 0.00432;   // inventory STOCK-EC residual (estimate_inventories_stock_ec.m: 0.4317pp/100); was 0.00483 (legacy FLOW-AR residual). fraction class.
    var eps_lh;         stderr 0.0882;    // OLS residual std, results_mortgage_anchor.txt
    var eps_wm;         stderr 0.09;      // mining-wage satellite (percent class)
    var eps_wnmk;       stderr 0.1766;    // public-wage follower residual (quarterly WPI, %/q percent)
    var eps_ph;         stderr 0.016239;  // house-price residual -> fraction (keeps b_ph_ih/lambda_ph consistent)
    var eps_tau_prop;   stderr 0.0005;    // W1 property-tax rate-gap innovation (fraction; CALIBRATED, FLAG ABS 5506)
    var eps_dep;        stderr 0.05;      // W2 deposit-spread innovation (percent; CALIBRATED ~eps_lh scale)
    var eps_dep_inc;    stderr 0.25;      // deposit interest-income gap residual (pp; CALIBRATED ~eps_DSR*dep2y/d2y; FLAG estimate ABS 5206)
    var eps_hstar;      stderr 0.002;     // W3 trend-hours innovation (fraction; CALIBRATED, mirror eps_h)
    var eps_uc_tr;      stderr 0.0005;    // levels-migration trend real-user-cost innovation (fraction; tiny, CALIBRATED)
    var eps_pop_bar;    stderr 0.0005;    // population trend growth -> fraction
    var eps_nt;         stderr 0.000698;  // care-economy trend innovation -> fraction (Labour Account std at rho=0.95)
    var eps_ibar_us;    stderr 0.01;      // (percent class)
    var eps_i_us;       stderr 0.15;      // US policy rate (percent class)
    var eps_tau_GST;    stderr 0.001;     // tax-rate gaps feed c_hat (fraction class) -> /100
    var eps_tau_PAYG;   stderr 0.002;
    var eps_tau_CIT;    stderr 0.003;
    var eps_DSR;        stderr 0.4688;    // DSR-gap residual (pp; endogenous law)
    var eps_BLR;        stderr 0.05;
    var eps_MAPI;       stderr 0.50;
    var eps_MAPU;       stderr 0.30;
    var eps_wtH;        stderr 0.012;     // household wage+transfer income gap (fraction class, 1.2%)
    var eps_tr;         stderr 0.008;     // W8(a) transfer-income gap innovation (fraction class; calibrated)
    var eps_prop;       stderr 0.015;     // Layer A property-income gap innovation (fraction class; more volatile than wages; placeholder, A1 re-est on ABS 5206)
    var eps_fw;         stderr 0.020;     // Layer B financial-wealth gap innovation (fraction class; equities volatile; placeholder)
    var eps_dy_bar;     stderr 0.0005;    // trend-GDP-growth gap (fraction-consistent small)
    var eps_pcm_f;      stderr 1.0;       // foreign commodity PRICE level innovation (percent; inert until P-B/P-D)
    var eps_e_perm;     stderr 0.01;      // permanent nominal FX level innovation: e_level fraction class
    var eps_tot_perm;   stderr 0.50;      // Phase 1 (nominal-PxQ migration): PERMANENT terms-of-trade / commodity relative-price LEVEL innovation (percent class). Feeds the price-level channels (p_oil_usd_level, pi_Q_m) NOT the real cycle (pcom_gap) -> permanent nominal-share reweighting with a neutral real gap. stderr a calibration placeholder ("start small").
end;

// HYBRID (REGIME=2): real-side PV objects use their frozen-h VAR branch reading LIVE piQ/pi_m
// (SS=pi_ss_au!=0) with tiny loadings -> a tiny nonzero VAR-PV (<6e-4) cascading into machine-small
// gap-SS residuals that do not materially move the IRF, so accept the analytic SS without the residual
// throw FOR HYBRID ONLY. Full-MCE (REGIME=1) and VAR (REGIME=0) keep strict SS validation; the IRF-
// magnitude bound in check_bk.m backstops this.
@#if (REGIME != 0) && ( (PVMODE_yh==0) || (PVMODE_ugap==0) || (PVMODE_i==0) || (PVMODE_iuip==0) || (PVMODE_rlh==0) )
options_.steadystate.nocheck = 1;
@#endif

@#if OPS == 0
stoch_simul(order=1, irf=200, nograph, noprint) yhat_au pi_au i_au piQ dln_c dln_ib dln_ih dln_n dln_x dln_x_res dln_x_nonres dln_m dln_m_ne pi_w s_gap i_10y ln_Q ln_C ln_IB ln_IH ln_N ln_QN ln_QN_m ln_QN_nm ln_QN_nmk ln_QN_dw ln_QN_recon yhat_nm q_m_gap ln_Q_m ln_K_m ln_ib_m_level dln_ib_m pcom_gap dln_Q_m ln_N_m pi_Q_m ln_Q_nmk dln_Q_nmk ln_N_nmk ln_Q_ag yhat_ag_gap ln_QN_ag ln_N_ag ln_Q_nonfarm yhat_nonfarm ln_N_nonfarm dln_prod_nf dln_k_dw ln_K_dw hd_gap dln_y_star_dw_rep pi_Q_dw p_Qdw_level ln_Q_dw pQ_level pQ_level_nm ln_ib_level ln_ib_level_nm ln_n_level ln_n_level_nm pi_au_food pi_au_energy pi_au_core pi_au_trad pi_au_nontrad pi_au_trim dln_pop_bar i_us ibar_us tau_GST_gap tau_PAYG_gap tau_CIT_gap BLR_hat MAPI_hat MAPU_hat uc_k pi_c wt_H_real_gap prop_H_real_gap fwstock_gap wealth_gap DSR_gap lev_nfc_gap sd_gap yhat_E ln_Q_E iv_gap ph_gap dln_ph tb_gap nfa_gdp ca_gap ln_YEN ln_XN ln_MN ln_CN ln_IBN ln_IHN ln_GN tbn_gdp pi_m_ne p_M_ne_level p_M_ne_star_level p_C_level pcm_aud_level e_level de_level ln_G dln_G_rep g_hat dln_ig ln_IG ln_K_g p_oil_aud_level pi_m_e p_M_e_level pi_x p_X_level pi_g ustp_gap u_star_gap nairu_rep lfp_gap h_gap u_meas_rep tr_H_real_gap share_Qm_nom share_Qnm_nom share_Qnmk_nom share_Qdw_nom share_Qag_nom share_VA_sum_nom share_x_nom share_m_nom share_c_nom share_ib_nom share_ih_nom share_g_nom share_ig_nom share_E_sum_nom;
@#else
// W7 OPS==1: Kalman-smoother inversion (F1) + shock decomposition (F2). REGIME=0, no IRFs.
// Data: estimation_data_scaled.mat (run_ops_layer.m divides the 5 fraction-class observables by 100).
varobs yhat_au pi_au i_au yhat_us pi_us pi_w dln_c dln_ib i_10y dy_bar_gap;
// W7 refinement (a): MEASUREMENT ERROR on the 10 observables. The smoother is under-determined
// (76 structural shocks vs 10 observables), so without ME it inflates the smoothed structural shocks
// 2-52x their declared std to fit every wiggle. ME (~15-35% of each observable's std; largest on the
// filtered/synthetic ones -- yhat_au HP-gap, pi_w synthetic ULC) absorbs that residual variance so the
// smoothed STRUCTURAL stds fall back toward O(declared). ME lives in M_.H -> ignored by stoch_simul,
// so OPS=0 production stays byte-identical.
// MEASUREMENT ERROR on the 10 observables (absorbs residual/transient variance; larger on the
// filtered/synthetic ones -- yhat_au HP-gap, pi_w synthetic ULC). ME lives in M_.H -> ignored by
// stoch_simul, so OPS=0 production stays byte-identical. NB: ME (and a 12-shock subset, tested) only
// PARTLY tames the smoothed-shock inflation -- the deeper cause is that AUSPAC is CALIBRATED, not
// full-system-estimated, so a Kalman inversion onto the joint data needs large offsetting shocks
// regardless. A clean/interpretable decomposition requires full-system (Bayesian/ML) estimation,
// which was deliberately retired (OLS pivot, 7995ce7). See run_ops_layer.m note.
shocks;
    var yhat_au;    stderr 0.004;
    var pi_au;      stderr 0.08;
    var i_au;       stderr 0.02;
    var yhat_us;    stderr 0.005;
    var pi_us;      stderr 0.06;
    var pi_w;       stderr 0.20;
    var dln_c;      stderr 0.005;
    var dln_ib;     stderr 0.008;
    var i_10y;      stderr 0.08;
    var dy_bar_gap; stderr 0.0005;
end;
// W7 refinement (b): SHOCK GROUPS for an interpretable F2 decomposition. Within-group shock
// identification is not unique under 76-vs-10, but the GROUP totals are well-defined. The belief-VAR
// duplicate shocks (eps_var_*) are deliberately left OUT of the groups (-> 'Residual other') to avoid
// double-counting their live counterparts.
shock_groups(name=ops);
    'Monetary'         = eps_i, eps_ibar;
    'Commodity/mining' = eps_pcom, eps_cn, eps_q_m, eps_ib_m, eps_ag, eps_y_ag, eps_tot_perm;
    'Foreign/FX'       = eps_q_us, eps_pi_us, eps_pibar_us, eps_ibar_us, eps_i_us, eps_wdr, eps_ustp, eps_s, eps_x, eps_pcm_f, eps_e_perm;
    'Fiscal'           = eps_g, eps_ig, eps_pg, eps_tau_GST, eps_tau_PAYG, eps_tau_CIT;
    'Supply/prices'    = eps_pQ_nm, eps_w, eps_pibar_au, eps_pc, eps_pi, eps_pib, eps_pih, eps_pm_ne, eps_pm_e, eps_px, eps_tfp_LR, eps_pdw, eps_wm, eps_wnmk, eps_ustar, eps_wtH, eps_prop, eps_fw, eps_dy_bar, eps_nt, eps_pop_bar, eps_lfp, eps_h, eps_tr;
    'Private demand'   = eps_c, eps_ih, eps_iv, eps_q, eps_q_dw, eps_y_nmk, eps_nmk, eps_ib_nm, eps_n_nm, eps_m_ne, eps_m_e, eps_ph;
    'Financial'        = eps_10y, eps_tp, eps_BBB, eps_COE, eps_LB_firms, eps_lev, eps_lh, eps_DSR, eps_BLR, eps_MAPI, eps_MAPU;
end;
stoch_simul(order=1, irf=0, nograph, noprint, periods=0);
calib_smoother(datafile='estimation_data_scaled.mat', first_obs=1, diffuse_filter) yhat_au pi_au i_au pi_w s_gap ln_Q dln_c dln_ib;
shock_decomposition(nograph, use_shock_groups=ops) yhat_au pi_au i_au pi_w s_gap;
@#endif

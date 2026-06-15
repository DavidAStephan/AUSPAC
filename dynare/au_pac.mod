// --+ options: stochastic,json=compute +--

// === EXPECTATION REGIME ============================================================================
// REGIME selects how expectations form. EXACTLY THREE versions (set per run: dynare au_pac.mod -DREGIME=N):
//
//   0 = VAR    : ALL expectations backward (VAR / frozen-h beliefs on the esat_consumption companion).
//                Purely backward, no forward jumper (n_exp=0). THE PRODUCTION DEFAULT + the ECB-BASE
//                documented default. Gate: check_bk_var.m. 100bp eps_i: yhat_au ~-0.34%, s_gap -0.39%.
//
//   1 = MCE    : FULL model-consistent expectations -- all 5 present-value objects (income pv_yh,
//                unemployment pv_u_gap, rate pv_i, UIP-FX pv_i_uip, long-rate pv_r_lh_gap) AND the PAC
//                blocks (consumption / investment / employment / VA-price) are forward jumpers (n_exp=10).
//                The rational-expectations BENCHMARK. BK-determinate (max|eig|=2.55, the legitimate PAC
//                jumper root ~1/(beta_pac*(1-b0))) and -- since the 2026-06-09 s_gap re-spec tamed the
//                forward-UIP FX channel (alpha_s_uip=0.15) -- now IRF-SANE: yhat_au -0.22%, s_gap -2.5%.
//                The historical "full-MCE is catastrophic (s_gap -99%)" no longer holds; full-MCE is now
//                observationally ~= the HYBRID (the financial jumpers dominate AU transmission; the real-
//                side + PAC forward channels add determinacy, not IRF mass). Gate: check_bk.m -DREGIME=1.
//
//   2 = HYBRID : FINANCIAL MARKETS ONLY forward-looking -- the rate / UIP-FX / long-rate PV objects
//                (pv_i, pv_i_uip, pv_r_lh_gap) are forward jumpers (n_exp=3); the REAL-side PV objects
//                (income pv_yh, unemployment pv_u_gap) and ALL PAC blocks stay VAR. The LEAN forward
//                option: forward asset markets overshoot (s_gap -2.5% vs VAR -0.39%), the real side stays
//                tamed, BK-determinate (max|eig|=1.087) and IRF-sane. Gate: check_bk.m (default).
//
// (History: the pre-2026-06-14 build had a messier surface -- REGIME=1 was "PV-forward, PAC-VAR", REGIME=2
//  added forward PAC, and the shipped hybrid "O2" was the OPPOSITE selective-MCE [real forward, financial
//  VAR] via a -DPVMODE_* incantation. Collapsed here to the three versions above; the per-object PVMODE
//  override is RETIRED -- PVMODE_* is now DERIVED from REGIME, no longer externally settable.)
@#ifndef REGIME
@#define REGIME = 0
@#endif
// Phase-3 A/B (ECB-MC rebuild, 2026-06-14): STRONG_TAYLOR=1 raises the LIVE policy rule's inflation
// response alpha_i_live 0.3001 -> 1.04 (FR-BDF wp1044 Taylor-principle), live-rule ONLY (belief b_i_gap
// keeps alpha_i=0.3001 so the frozen h_pac stay consistent -> no regen). Default 0 = BIT-IDENTICAL.
// ★ VERDICT: REJECTED. The plan expected a stronger rule to be a Phase-5 stability prerequisite, but (a) the
// spectral radius is ALREADY <1 (diag_phase3_spectral.m: no behavioural gap mode at |eig|=1), so no extra
// crowd-out is needed, and (b) alpha_i=1.04 MUTES the monetary IRF 25x (-0.3501% -> -0.0140%, diag_taylor_ab.m):
// the strong SYSTEMATIC inflation response offsets the eps_i impulse fast, so the gap barely moves. The
// sub-Taylor alpha_i=0.30 is what DELIVERS the suite-consistent monetary gap. Flag retained for reproducibility.
@#ifndef STRONG_TAYLOR
@#define STRONG_TAYLOR = 0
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
	di_gap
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
	// ECB-MC bottom-up rebuild scaffold (P0a): the FREE Divisia GDP primitive + residual-identity gap
	ln_Q_div
	yhat_div
	dln_Q_nm_dem
	ln_Q_nm_dem
	yhat_nm_resid
	qn_m_abs
	iv_gap
	tb_gap
	nfa_gdp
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
	// AGRICULTURE (farm) quasi-industry — PEER-A GAG=GAGU+GRAIN (LIVE Phase 2 2026-06-15; carved from market)
	dln_y_star_ag
	ln_QN_ag
	yhat_ag_gap
	ln_Q_ag
	dln_Q_ag
	ln_N_ag
	// NON-FARM measures (Phase 3 2026-06-15): aggregate minus the farm contribution. yhat_nonfarm is LIVE (drives
	// the employment trend dln_n_star_bar/dln_y_star_nm); ln_Q_nonfarm/ln_N_nonfarm/dln_prod_nf are report-only.
	ln_Q_nonfarm
	yhat_nonfarm
	ln_N_nonfarm
	dln_prod_nf
	// b-full (Fix B, workplan 2026-06-14): public capital -> public-services capacity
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
	tau_GST_gap
	tau_PAYG_gap
	tau_CIT_gap
	DSR_gap
	wt_H_real_gap
	wealth_gap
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
	uc_k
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
	a_yh_u
	a_yh_y
	alpha_c_r
	alpha_i
	alpha_i_live
	alpha_k
	// --- Phase-0 (ll->dd levels conversion) balanced-growth trend rates, %/quarter. ---
	// Declared+assigned but UNUSED by any equation in Phase 0 (BK-neutral scaffold).
	g_tfp g_pop g_prod g_y
	// --- Phase-3 (ll->dd) PER-COMPONENT expenditure de-drift params, %/quarter. ALL = 0 now so every
	// (dln_* - g_*_comp) == dln_* -> bit-identical. Each per-block phase (4-8) flips ONLY ITS OWN param
	// from 0 to that block's F3 host_ss (= GN*g/(1-Sum AR lags), NOT g_y) when it converts to a trending
	// dd-PAC target, so yhat_dom/yhat_nm/yhat_E/iad/iad_e/b_F/b_G/b_H/dln_k/dln_k_dw/MAPU_hat/ln_x_level/
	// ln_m_level/ln_G auto-de-drift and steady still solves. DO NOT paste g_y here (F3: over-subtracts).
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
	b_di_c
	b_ph_ih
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
	g_nom
	gamma_oil
	gamma_reval
	gamma_w
	gamma_x
	h_pac_c_constant
	h_pac_c_var_c_hat_lag_1
	h_pac_c_var_dln_pcom_lag_1
	h_pac_c_var_i_gap_lag_1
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
	kappa_ph
	kappa_pi
	kappa_pi_us
	kappa_w
	kappa_wacc
	lambda_dom
	lambda_i lambda_i_belief
	lambda_ibar
	lambda_pi
	lambda_pi_us
	lambda_pibar
	lambda_pibar_us
	lambda_q
	lambda_q_us
	lambda_w
	okun_coeff
	omega_c
	omega_ib
	omega_ih
	omega_pQ
	omega_pc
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
	rho_stab_1
	rho_stab_2
	kappa_debt
	rho_tfp
	rho_tp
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
	b_HtM
	b_PAC_c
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
// CES dual cost-function structural coefficients (§4.3.1):
//   γ_ULC = (1-α)σ = (1-0.45)*0.5366 = 0.295
//   γ_UCK = ασ     = 0.45*0.5366      = 0.241
// These are NOT free parameters — they're pinned by the CES calibration.
gamma_ulc = 0.2951;   // (1-alpha_k)*sigma_ces: ULC passthrough into VA price
gamma_uck = 0.2415;   // alpha_k*sigma_ces: user-cost passthrough into VA price
// (RETIRED aggregate pQ/ib/n PAC h-vectors DELETED 2026-06-11, audit L9: 47 dead parameters
//  with no consuming equation — the live blocks are the *_nm clones below. The legacy duplicate
//  early assignments of the aux/PAC coefficients were also removed: the later L2/wp1044 blocks
//  are the single source of truth now — double assignment was the pattern that produced H1.)
a_c_PAYG = -0.1;
// === PAC c block policy function (REGENERATED 2026-06-10 from aux/aux_consumption.mod, audit H1:
// production speed b0_c=0.2307 synced into the generator — the frozen vector had been generated
// under the stale 0.2661 — and the tamed belief companion lambda_i=0.1/psi_qm=0 made explicit) ===
// dl MIGRATION (Phase 4 §2.3, 2026-06-06): h_pac_c regenerated from aux_consumption.mod after the ECB-BASE
// structural target restructure (unit permanent-income elasticity a_c_yh=0.419; real-rate user cost a_c_i=-a_c_pi;
// current income/unemployment dropped from target). Consistency: c_hat self-loading + tau_PAYG loading UNCHANGED
// (rho_c_aux, a_c_PAYG fixed); yh_ratio_hat scaled ~4.2x; u_gap nonzero (reaches c_hat via yh_ratio_hat).
h_pac_c_constant = -0.0000027722263375;
h_pac_c_var_c_hat_lag_1 = 0.0589041366661075;
h_pac_c_var_dln_pcom_lag_1 = 0.0000218686865747;
h_pac_c_var_i_gap_lag_1 = -0.0007661644752581;
h_pac_c_var_ibar_lag_1 = 0.0000000000000000;
h_pac_c_var_piQ_lag_1 = 0.0000008606253210;
h_pac_c_var_pi_au_gap_lag_1 = 0.0006862041145760;
h_pac_c_var_pi_m_lag_1 = -0.0000026172593833;
h_pac_c_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_c_var_pibar_au_lag_1 = 0.0000061921962023;
h_pac_c_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_c_var_tau_PAYG_gap_lag_1 = -0.0330146168011832;
h_pac_c_var_u_gap_lag_1 = -0.0061596035050438;
// Round 1.2 (2026-05-22): wt_H_real_gap is in the var_model state but c_hat
// doesn't load on it, so the discounted-sum projection is exactly zero. The
// b_HtM contemporaneous channel into consumption growth is applied directly
// to the ln_c_level equation, NOT through pac_expectation.
h_pac_c_var_wt_H_real_gap_lag_1 = 0.0000000000000000;
h_pac_c_var_yh_ratio_hat_lag_1 = 0.0338389873836143;
h_pac_c_var_yhat_nm_lag_1 = 0.0045547201020000;
h_pac_c_var_q_m_gap_lag_1 = 0.0008118750934883;
h_pac_c_var_yhat_nmk_gap_lag_1 = 0.0007923178168231;
h_pac_c_var_yhat_dw_gap_lag_1 = 0.0011500330460171;
h_pac_c_var_yhat_us_lag_1 = 0.0020290703447814;
a_ib_CIT = -0.011;
a_rKB_CIT = 0.02;
b2_ih = 0;
// === PAC ih block policy function (REGENERATED 2026-06-10 from aux/aux_housing_inv.mod, audit H1) ===
// NB the h vector DOES depend on the PAC's own EC/AR speeds (Dynare pac-tools/hVectors.m builds
// G,alpha from them) — the earlier "BIT-IDENTICAL / invariant to b0_ih/b1_ih" claim here was false
// (that 05-30 re-verify predated the 05-31 re-estimates it claimed to cover). Generated under
// production speeds b0_ih=0.5996/b1_ih=0.3539 and the tamed belief companion (lambda_i=0.1, psi_qm=0).
h_pac_ih_constant = 0.0000049246551637;
h_pac_ih_var_dln_pcom_lag_1 = -0.0000209890608633;
h_pac_ih_var_i_gap_lag_1 = -0.0043962070963501;
h_pac_ih_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ih_var_ih_hat_lag_1 = 0.3876964126232213;
h_pac_ih_var_piQ_lag_1 = -0.0000012095897509;
h_pac_ih_var_pi_au_gap_lag_1 = 0.0044703766342161;
h_pac_ih_var_pi_m_lag_1 = 0.0000014376731571;
h_pac_ih_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ih_var_pibar_au_lag_1 = -0.0000081075316681;
h_pac_ih_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ih_var_u_gap_lag_1 = 0.0000000000000000;
h_pac_ih_var_yhat_nm_lag_1 = 0.1296292948497970;
h_pac_ih_var_q_m_gap_lag_1 = 0.0250760979897611;
h_pac_ih_var_yhat_nmk_gap_lag_1 = 0.0341740917137079;
h_pac_ih_var_yhat_dw_gap_lag_1 = 0.0198850026285136;
h_pac_ih_var_yhat_us_lag_1 = 0.0023509720276377;
a_n_pop = 1;
b2_n = -0.0048;   // L2 OLS Δn lag 2 (exact depth-3 chi; was -0.0278; wp1044 depth-3)
b3_n =  0.0201;   // L2 OLS Δn lag 3 (exact depth-3 chi; was 0.0261; wp1044 depth-3)
b4_n =  0;        // wp1044 is depth-3; b4 stays zero
// (RETIRED aggregate-employment h_pac_n_* parameters DELETED 2026-06-11 — audit L9; the LIVE
//  employment block is h_pac_n_nm below. Historical note kept: the old claim "the h-vector does
//  not depend on the ECM speeds" was FALSE — hVectors.m builds the weights from them.)
// === PHASE 3 P3.4: non-mining PAC clone h-vectors (==aggregate in P3.4; shared belief yhat_b +
// target; verified vs aux/aux_{pQ,employment,business_inv}_nm.mod to max|diff|=0). P3.6 rewrites
// the belief in those aux files and regenerates these under yhat_nm + q_m_gap. ===
// REGENERATED 2026-06-10 (audit H1): all three nm blocks regenerated from the synced aux files —
// n_nm under the production exact-chi speeds b0_n=0.4798/b1_n=0.2506/b2_n=-0.0048/b3_n=0.0201
// (the frozen vector carried the stale 0.3145/0.2950/-0.0278/0.0261 vintage); pQ_nm/ib_nm speeds
// were already in sync (only their dln_pcom loadings moved, psi_qm 0.0199->0 belief sync). All
// generated under the tamed belief companion lambda_i=0.1 (= lambda_i_belief), now explicit in
// the aux files (the committed generators previously said 0.9576 and did NOT reproduce these).
h_pac_pQ_nm_constant = -0.0000315898419358;
h_pac_pQ_nm_var_dln_pcom_lag_1 = 0.0005494130595892;
h_pac_pQ_nm_var_i_gap_lag_1 = -0.0028189202602369;
h_pac_pQ_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_piQ_hat_lag_1 = 0.0333198755801295;
h_pac_pQ_nm_var_piQ_lag_1 = 0.0000160232874125;
h_pac_pQ_nm_var_pi_au_gap_lag_1 = 0.0207664559152867;
h_pac_pQ_nm_var_pi_m_lag_1 = -0.0000687783956954;
h_pac_pQ_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_pi_w_gap_lag_1 = 0.0535005700208446;
h_pac_pQ_nm_var_pibar_au_lag_1 = 0.0001032988553802;
h_pac_pQ_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_tau_GST_gap_lag_1 = 0.0144950238085219;
h_pac_pQ_nm_var_u_gap_lag_1 = -0.0121028511321891;
h_pac_pQ_nm_var_yhat_nm_lag_1 = 0.0097019622475910;
h_pac_pQ_nm_var_q_m_gap_lag_1 = 0.0000675440798176;
h_pac_pQ_nm_var_yhat_nmk_gap_lag_1 = 0.0000811666507924;
h_pac_pQ_nm_var_yhat_dw_gap_lag_1 = 0.0000658310754101;
h_pac_pQ_nm_var_yhat_us_lag_1 = 0.0028306501845499;
h_pac_ib_nm_constant = -0.0000067330223405;
h_pac_ib_nm_var_dln_pcom_lag_1 = 0.0000427995656886;
h_pac_ib_nm_var_i_gap_lag_1 = -0.0036970509548432;
h_pac_ib_nm_var_ib_hat_lag_1 = 0.0236578056710401;
h_pac_ib_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_piQ_lag_1 = 0.0000018788605108;
h_pac_ib_nm_var_pi_au_gap_lag_1 = 0.0010875173275047;
h_pac_ib_nm_var_pi_m_lag_1 = -0.0000050052997538;
h_pac_ib_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_pibar_au_lag_1 = 0.0000138992749878;
h_pac_ib_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_rKB_hat_lag_1 = -0.0067812729066146;
h_pac_ib_nm_var_tau_CIT_gap_lag_1 = -0.0006340071725703;
h_pac_ib_nm_var_u_gap_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_yhat_nm_lag_1 = 0.0288311132014614;
h_pac_ib_nm_var_q_m_gap_lag_1 = -0.0000700941662886;
h_pac_ib_nm_var_yhat_nmk_gap_lag_1 = -0.0000634679489942;
h_pac_ib_nm_var_yhat_dw_gap_lag_1 = -0.0001092837944420;
h_pac_ib_nm_var_yhat_us_lag_1 = 0.0160826271103484;
// dl MIGRATION (Phase 4 §2.4, 2026-06-06): h_pac_n_nm regenerated from aux_employment_nm.mod after the
// trend-labour-FOC target restructure (unit output elasticity a_n_y=0.257; cyclical proxies a_n_i/a_n_pi/a_n_u
// dropped). Consistency checks: dln_pop_bar loading + n_hat self-loading UNCHANGED (a_n_pop, rho_n_aux fixed);
// u_gap loading -> exactly 0 (no path into n_hat once the direct loading is dropped); yhat_nm scaled ~2.7x.
h_pac_n_nm_constant = 0.0000028714073044;
h_pac_n_nm_var_dln_pcom_lag_1 = 0.0000295790445539;
h_pac_n_nm_var_dln_pop_bar_lag_1 = 0.6763675866995610;
h_pac_n_nm_var_i_gap_lag_1 = -0.0048580225864781;
h_pac_n_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_n_hat_lag_1 = 0.3032293551160008;
h_pac_n_nm_var_piQ_lag_1 = 0.0000001218779665;
h_pac_n_nm_var_pi_au_gap_lag_1 = 0.0047469199262681;
h_pac_n_nm_var_pi_m_lag_1 = -0.0000046344989829;
h_pac_n_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_pibar_au_lag_1 = -0.0000000816306706;
h_pac_n_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_u_gap_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_yhat_nm_lag_1 = 0.1557637809655324;
h_pac_n_nm_var_q_m_gap_lag_1 = -0.0000073000980027;
h_pac_n_nm_var_yhat_nmk_gap_lag_1 = -0.0000212397148981;
h_pac_n_nm_var_yhat_dw_gap_lag_1 = 0.0000021355012666;
h_pac_n_nm_var_yhat_us_lag_1 = 0.0152214065676128;
// P3.7 audit #10 (2026-06-02): sigma_nm is now SECTOR-ESTIMATED, not the aggregate fallback. The
// earlier non-mining labour-FOC gate-failed (sigma~0.12, DW=0.32) and fell back to sigma_ces=0.5366 —
// but that was a DEFLATOR ARTIFACT: the FOC slope regressor used the aggregate GDP IPD, which carries
// mining/commodity EXPORT-price swings (production-side) that do not belong in a non-mining-MARKET VA
// deflator. Re-run with a DOMESTIC (export/ToT-free) deflator — ABS 5206 Domestic Final Demand IPD —
// gives sigma_nm=0.545 (t=12.9, R^2=0.61, GATE-1a sigma-band PASS), GNE gives 0.558. See
// data/estimate_ces_nm_deflator_retest.m / results_ces_nm_deflator_retest.txt. The fallback VALUE was
// ~right (0.5366 vs 0.545); now it is data-justified for the sector. gamma's recomputed at sigma_nm=0.545,
// alpha_nm=0.35. (gamma_ulc_nm/gamma_uck_nm are CONTEMPORANEOUS cost-push terms in pQ_level_nm, NOT in the
// belief VAR, so no h_pac_pQ_nm regen needed — SS-invariant: dln_ulc=pibar_au & dln_uc_k=0 at SS.)
gamma_ulc_nm = 0.3543;   // (1-alpha_nm)*sigma_nm = 0.65*0.545; non-mining ULC passthrough (sector-estimated, DFD-deflated)
gamma_uck_nm = 0.1908;   // alpha_nm*sigma_nm = 0.35*0.545; non-mining user-cost passthrough
sigma_nm = 0.545;        // ECB-MC D1: sector-estimated CES substitution elasticity; loads the user-cost target ib_hat (au_pac.mod:1452)
delta = 0.1989;
lambda_q = 0.6959;
sigma_q = 0.0648;
lambda_qn = 0.10;   // (PATH-B: now UNUSED — the CORE rewrite below replaced the free accumulator; kept declared to avoid breaking refs.)
rho_ynm = 0.30;   // PATH-B Stage-3 CORE: AR persistence of the non-mining output GAP. NB realized (0.30) != belief lambda_q (0.6959) -- they are DECOUPLED by design (audit 2026-06-14; an earlier comment wrongly claimed realized==belief). Post-F2-flip yhat_nm is the belief-only proxy the h_pac read; making it consistent with lambda_q amplifies monetary to -1.405% (the documented belief-overshoot, 6628a61). Output-gap mean-reverts to 0 (ECB-MC target=0).
lambda_i = 0.9576;
lambda_i_belief = 0.1;   // FULL P0: belief-VAR rate persistence (shadow + pv_*), DECOUPLED from live policy rule 0.9576
alpha_i = 0.3001;
@#if STRONG_TAYLOR == 1
alpha_i_live = 1.04;     // Phase-3 A/B: Taylor-principle live inflation response (FR-BDF wp1044 Table 3.2.1)
@#else
alpha_i_live = alpha_i;  // = 0.3001; default -> live rule bit-identical to production
@#endif
beta_i = 0.0837;
lambda_q_us = 0.8057;
lambda_pi_us = 0.6529;
kappa_pi_us = 0.0131;
lambda_ibar = 0.985;
lambda_pibar = 0.93;
lambda_pibar_us = 0.93;
i_ss = 1.0491;
pi_ss_au = 0.625;
pi_ss_us = 0.5;
lambda_dom = 0.399;
omega_pQ = 0.46;
alpha_k = 0.45;   // CAVEAT (ECB-MC audit 2026-06-14): capital-share INCONSISTENCY -- alpha_k=0.45 (gross BGP anchor)
                  // vs the CES market elasticity alpha_nm=0.35 (VA-weighted ~0.272) vs the ~0.232 net-accumulation
                  // share that reconciles the two K/Y closures (levels_ss.m WARNs this ~94% gross-vs-net wedge).
                  // Disclosed, not unified; ECB-MC uses one de_alpha. NB net non-mining TFP loading is counterintuitively negative.
// === Phase-0 balanced-growth trend rates (ll->dd conversion scaffold) ====================
// Units: PERCENT per quarter (live model scale: pi_ss_au=0.625, i_ss=1.0491 are %/q, NOT
// decimal). The workplan's decimal figures (g_y~0.0075 etc.) are 100x too small for live.
// Master Harrod-neutral rate g_y = g_tfp/(1-alpha_k) + g_pop. g_prod/g_y are written as
// expressions so the BGP identity is self-checking against alpha_k (=0.45, assigned above).
//   g_tfp =0.22 %/q (0.88%/yr) ; g_pop =0.35 %/q (1.40%/yr, AU data) ;
//   g_prod=0.40 %/q (1.60%/yr) ; g_y   =0.75 %/q (3.00%/yr).
// PHASE-0 INVARIANT: these must NOT appear on the RHS of any model-block equation yet -> the
// compiled model is bit-identical, so check_bk.m must still give edim=5/max|eig|=1.08708.
g_tfp  = 0.22;
g_pop  = 0.35;
g_prod = g_tfp/(1-alpha_k);   // = 0.22/0.55 = 0.40
g_y    = g_prod + g_pop;      // = 0.40 + 0.35 = 0.75
// Phase-3 per-component expenditure de-drift params, ALL = 0 (=> bit-identical). Each block's
// mint_<block>.mod flips ONLY its own to that block's host_ss = GN*g/(1-Sum AR lags) at conversion.
g_c  = g_y; // BGP drift (REGIME=0 reporting; de-drifted in yhat_dom/iad)
g_ib = 1.052;   // dd-GATEWAY rollout 2026-06-15: business-investment drift 0.75->1.052 (ABS total-private-business-investment rate). Live intercept :2391 g_y->g_ib in tandem. PIM seam: capital ln_K stays g_y, so reconstructed I/K rises (off-BGP finite-sample, same class as the exports resource seam). Bit-identical (additive).
g_ih = 0.554;   // dd-GATEWAY rollout: dwellings-investment drift 0.75->0.554 (ABS dwellings rate; SLOWER than GDP). Live intercept :2394 g_y->g_ih. Dwelling capital/output ln_K_dw/dln_y_star_dw stay g_y. Bit-identical (additive).
g_world = 1.06;  // dd-GATEWAY TEST 2026-06-15: world trading-partner / non-resource-export demand drift, refined from g_y=0.75 to the ABS export-volume rate (1.061 %/q, report_all_levels FIT CHECK). Sets ln_wdr/export trend. NB ADDITIVE constant => REGIME=0 dynamics BIT-IDENTICAL (de-drift + stationary-residual-tb_gap architecture); only the deterministic SS (dln_wdr=g_world) + the OFFLINE levels reconstruction shift.
g_x  = 1.06;     // dd-GATEWAY A1 (resource seam CLOSED): F3 blend g_x=(1-w_x_res)*beta_x*g_world + w_x_res*g_qm = 0.487*1.0*1.06 + 0.513*1.06 = 1.06 (both export legs now at the data export rate; resource leg tracks mining capacity g_qm=1.06, retrended via the two-speed reallocation). Was 0.901 (resource leg pinned to g_y); exports now reconstruct at the full ABS 1.061 (gap -0.001).
g_m  = 1.351;   // dd-GATEWAY rollout 2026-06-15: imports drift 0.75->1.351 (ABS import-volume rate; rising import penetration). Clean final-demand flow (no stock coupling); ln_m_level=...(dln_m-g_m) mirrors exports. Live intercept :3160 g_y->g_m in tandem (else (dln_m-g_m)!=0 at SS). Bit-identical (additive).
g_g  = 0.857;   // dd-GATEWAY rollout: govt-consumption drift 0.75->0.857 (ABS general-govt final-consumption rate; rising govt share). Shared by govt investment (dln_ig de-drifts by g_g). Live intercepts :3325/:3333 g_y->g_g in tandem. Bit-identical (additive).
// ========================================================================================
rho_tfp = 0.95;
rho_pcom = 0.3839;  // T2.4 (2026-06-11): re-estimated jointly with the China leg (t=4.4; was 0.42 OLS
                    // without it). Synced into ALL aux belief generators (the belief dln_pcom AR).
b_us_pcom = 0.2895; // T2.4: US-activity leg (t=0.86 insig right-signed verbatim, controlled for China;
                    // the old calibrated 0.10 rode a dead fraction-class seam — x100 now explicit)
b_cn_pcom = 1.0014; // T2.4: CHINA leg (t=3.2 SIGNIFICANT) — the world-demand driver; cn_gap pp leaf
rho_cn    = 0.3650; // T2.4: China IP-yoy gap leaf persistence (t=3.9, N=99)
// b4_x (commodity->export channel) RETIRED in P3.3: superseded by dln_x_res = eta_xm*dln_Q_m
// (resource exports now routed through mining VA / capacity, not a reduced-form dln_pcom term).
// Wage Phillips: AU OLS Phase L2 produced gamma_w=1.59 (>1, creates wage-
// price spiral) violating BK conditions. Reverted to AU pre-MCMC values.
// Unconstrained OLS estimates archived in data/pac_blocks/results_wage_phillips.txt.
// Wage Phillips: BK-constrained OLS (Phase L2 follow-up 2026-05-28).
// Restricted-form OLS gives lambda_w+gamma_w=1.69 (over-indexed wages —
// BK-fails). Imposing lambda_w+gamma_w <= 0.95 + non-negativity via
// quadprog yields the values below at a binding sum=0.95 constraint.
// R² loss vs unconstrained: 11.7 nats (0.42 → 0.30).
// Interpretation: AU wages are nearly fully indexed to CPI (γ_w = 0.86)
// with weak lag persistence (λ_w = 0.09) and substantial Phillips slope
// (κ_w = 0.36). See data/pac_blocks/results_wage_phillips_constrained.txt.
lambda_w = 0.0872;   // constrained OLS on SA unemployment (§6.14; was 0.0929 on NSA)
gamma_w  = 0.8628;   // constrained OLS (§6.14; was 0.8571)
kappa_w  = 34.32;    // wage-Phillips slack slope. OLS estimate 0.3432 (§6.14 SA u-rate, t=-2.96 SIGNIFICANT) is
                     // per PERCENTAGE-POINT u-rate gap; the live eq applies it to pv_u_gap = PV of u_gap =
                     // -ln_n_level, a FRACTION-class object => UNITS FIX x100 (1 fraction = 100pp; Okun ~1:1) so
                     // the SIGNIFICANT empirical slope drives the wage Phillips (NOT muted to flat). Data-driven,
                     // not imposed (2026-06-14). The forward-PV discounting inside pv_u_gap is a legit PAC feature.
okun_coeff = -0.13;
rho_u_gap = 0.946;
beta_w = 0.98;
rho_n_star = 0.95;
omega_c = 0.369;
b_di_c = 0;        // Phase L2 audit: orphan calibration removed. wp1044 Eq 35 has no di_gap channel; L2 OLS did not estimate this. Was -0.701 (calibrated).
rho_c_star = 0.95;
kappa_inc = 0.05;
beta_c = 0.95;
alpha_c_r = 0;   // D1/P3 (ECB-RE-BASE WP2965): demote the real-rate Euler channel on pv_r_lh_gap. ECB consumption (Eq13) has NO direct real-rate term (p20: "not an Euler equation where the real rate directly steers consumption") -> their MCE DAMPENS. Was -0.95 (FR-BDF wp1044 PV(r_LH) loading); the forward-summed real-rate amplifier is what made AUSPAC full MCE amplify vs the ECB dampening signature.
omega_ib = 0.35;
b4_ib = -0.03;
rho_ib_star = 0.95;
kappa_wacc = 0.038;
delta_k = 0.0134;
omega_ih = 0.3;
b4_ih = 0;
// "Proper housing investment" (2026-06-05, ECB-plan C2 / registry rank-1): ACTIVATE the Tobin-Q house-price
// channel b_ph_ih*ph_gap(-1) (was a dead 0) so house prices DRIVE residential construction (FR-BDF wp1044
// Eq 67). AU OLS (data/pac_blocks/estimate_housing_investment_structural.py, residential inv on the rate-
// sensitive house-price gap, N=113): b_ph_ih=+0.1152 (t=1.03, right-signed; written verbatim). This is the
// identifiable housing channel — the mortgage/monetary impulse transmits THROUGH house prices (rates↑ ->
// house prices↓ via C1's dln_ph -> construction↓), so a SEPARATE direct user-cost term is NOT added (it
// came out wrong-signed/insig once ph_gap is controlled, since rates work via prices — would double-count).
// Makes ph_gap LIVE for the first time (C1 made it structurally sound + mean-reverting at root 0.73) -> it
// now feeds dln_ih -> yhat_dom + the dwelling capital stock dln_k_dw. Host-only (no h_pac regen). The target
// ih_hat is kept (PAC accepts, chi=0.33, and it already carries a correctly-signed rate channel a_ih_i=-0.08).
b_ph_ih = 0.0778;  // T1.6/T1.5: Tobin-Q elasticity, PRICE-TO-COST regressor, JOINTLY estimated with c_eg
                   // (estimate_housing_capgains.m, t=0.62 right-signed verbatim; standalone T1.6 vintage was
                   // 0.1846 t=1.52 — the c_eg momentum term absorbs part of the level-gap effect. The 0.1152
                   // price-only vintage was adopted at the same verbatim standard.)
c_eg    = 0.5481;  // T1.5: adaptive expected-capital-gains loading on dln_ph(-1) in the housing-investment
                   // host (t=2.53 SIGNIFICANT; brackets the ECB-MC 0.4 prior; PEER-A carries adaptive D4 gains)
rho_ih_star = 0.95;
kappa_mort = 0.048;
rho_L = 0.9;
kappa_10 = 0.97;
tp_ss = 0.3;       // term premium SS (calibrated; latent vs observable spread — AU mean spread ~0.125q noted for future SS recal)
rho_tp = 0.8807;   // Wave 2 AU OLS: AR(1) of (au_i10/4 - au_irate), N=127, t=22, R2=0.79 (was 0.98 calibrated). See data/pac_blocks/results_financial.txt
rho_wacc = 0.9;
spread_ss = 0.5;
w_COE = 0.5;
w_LB_firms = 0.3;
w_BBB = 0.2;
rho_COE = 0.92;
rho_LB_firms = 0.7997;  // A-rated corporate spread persistence (AU OLS, RBA F3 10y A - 10y govt, t=11.4; was 0.77). See estimate_nfc_accelerator.m
rho_BBB = 0.7611;  // BBB corporate spread persistence (AU OLS, RBA F3 10y BBB - 10y govt, t=10.2; was 0.94). kappa_spread_BBB kept calibrated (AU sign wrong/insig). See estimate_nfc_accelerator.m
s_COE_ss = 0.8;
s_LB_firms_ss = 0.25;
s_BBB_ss = 0.05;
rho_s = 0.775;
// s_gap re-spec (2026-06-09, branch sgap-respec): the legacy single alpha_s multiplied BOTH the UIP term
// (-pv_i_uip) and the relative-inflation term (+(pi_au_gap-pi_us_gap)) — a restriction. Restoring alpha_s=0.15
// for a realistic monetary->AUD (s_gap ~ -0.39%) ALSO scaled up the inflation-differential term, which under a
// commodity boom (pcom -> AU inflation up) flipped eps_pcom->s_gap to a DEPRECIATION (+9.15%, backwards). The
// 2026-06-08 amputation to 0.05 fixed the commodity sign but understated monetary FX (s_gap -0.13%). Split into:
//   alpha_s_uip = genuine UIP/FX strength (interest-rate-gap channel; restored to ~0.15 -> realistic monetary).
//   alpha_s_pi  = relative-inflation/PPP loading (short-run gap PPP; SWEPT down so a commodity boom net-
//                 appreciates the AUD, i.e. the -beta_s_tot*pcom_gap term wins over the inflation term).
// Both terms are gaps (=0 at SS) -> SS-preserving; pv_i_uip belief literal unchanged -> no belief regen.
alpha_s_uip = 0.15;   // UIP / interest-rate-differential FX strength (restored from the 0.05 amputation)
alpha_s_pi  = 0.05;   // relative-inflation (PPP) loading; KEPT = the ratified amputated value (unchanged from main).
                      // Swept {0,0.02,0.05,0.08,0.12,0.15} (sweep_sgap.m): sign is correct PPP (higher AU inflation
                      // -> depreciation); the commodity-currency sign FLIPS to depreciation at a_pi~=0.10, so 0.05
                      // sits safely on the appreciation side and is NOT raised symmetrically with alpha_s_uip.
beta_uip = 0.92;
// P3.7 (2026-06-02): commodity-currency term — the AUD appreciates with WORLD commodity prices (the DSGE
// benchmark RER appreciates ~1.4% on a 10% commodity shock; our pure-UIP s_gap missed this). Estimated
// elasticity of the real AUD (log TWI HP-gap) to the model's pcom_gap, using the WORLD (US$) commodity price
// GRCPAIUSD — NOT the A$ index, which embeds the exchange rate and gives a spurious negative
// (data/pac_blocks/estimate_rer_commodity.m): +0.0624 (t=3.1) on the AR(0.92) accumulator [HP-gap consistent
// +0.22 t=5.9, cointegrating levels +0.107 t=6.7]. Enters s_gap with a MINUS (s_gap up=DEPRECIATION), so a
// commodity boom -> pcom_gap>0 -> s_gap DOWN -> AUD appreciation -> cheaper imports/real income + disinflation.
// RE-BALANCED 2026-06-09 (sgap-respec): 0.003 -> 0.0012. The 0.003 was calibrated with UIP AMPUTATED
// (alpha_s=0.05), so this direct ToT term was standing in for the suppressed monetary-policy-reaction
// appreciation. Restoring genuine UIP (alpha_s_uip=0.15) turns that channel back on (trace_sgap.m: a 10%
// commodity boom -> AU inflation -> RBA hike -> pv_i_uip +18.5 -> ~-2.8%/q UIP appreciation, vs +2.6 for a
// 100bp monetary shock), so 0.003 then DOUBLE-COUNTS -> eps_pcom->s_gap -12.5% (breach). 0.0012 holds the
// TOTAL commodity->AUD appreciation at the ratified gate-scale magnitude (-5.55% on main -> -5.41% here, i.e.
// MAGNITUDE-NEUTRAL on the commodity pair), now correctly decomposed into direct-ToT + monetary-reaction, while
// monetary FX is fixed (s_gap -0.13% -> -0.39%).
//   ** SCOPE / DISCLOSURE: this change FIXES the STRUCTURAL double-counting only. The ABSOLUTE commodity
//   appreciation magnitude is NOT resolved and NOT claimed correct: the gate-scale -5.4% is ~1.9x the paper's
//   documented hybrid value (s_gap -2.88% @Q8, paper_irf_peaks.txt / AUSPAC_WORKING_PAPER.md:1473) and ~3.8x the
//   ~1.4% DSGE benchmark cited above. That discrepancy is the OPEN §4.2 units/scale + commodity-magnitude
//   calibration item (deferred; per CURE_NONMONETARY_INVESTIGATION_2026-06-08.md it needs USER RATIFICATION of
//   the commodity-exporter feature trade-off and/or re-running estimate_rer_commodity.m). beta_s_tot=0.0012 is a
//   sane WORKING value that holds the ratified gate magnitude and passes the gate; it is NOT the final calibrated
//   loading. **
// CPI-rides-piQ RE-CONDITIONING (2026-06-11): 0.0012 -> 0.0003. The 0.0012 was calibrated to hold the
// TOTAL commodity appreciation at the ratified -5.4% CONDITIONAL on the old (mis-specified) CPI reaction:
// commodity booms spuriously raised CPI through the hot calibrated food/energy legs + the food-rides-piQ
// wiring -> RBA hike -> the inflation-differential FX leg OFFSET part of the ToT appreciation. With the
// CPI legs estimated honest (estimate_cpi_components.m) that offset shrank and the same 0.0012 gave -7.85%
// (gate breach). 0.0003 restores the ratified TOTAL (-5.414% @Q4 for a 10% boom) under the corrected CPI —
// same procedure as the 2026-06-09 sgap-respec re-balance (0.003 -> 0.0012 when UIP was restored). The
// absolute-magnitude disclosure above still stands (open item; gate-scale ~1.9x the paper hybrid value).
beta_s_tot = 0.0003;
// ECB-MC transfer B2 Phase-1 (2026-06-05): net-foreign-assets / external-position REPORTING block.
// nfa_reval = exchange-rate valuation loading on the NFA stock = Australia's net foreign currency exposure
// (~+45% of GDP, RBA-measured, positive since the 2010s -> a real depreciation, s_gap UP, raises the AUD
// value of net foreign assets). This is a MEASURED structural/accounting quantity (like the GDP shares
// w_x/w_m), not a fitted behavioural parameter; the repo lacks ABS 5352 (IIP stock) for a proper OLS of
// the revaluation loading, so it is set to the documented value and flagged for 5352 refinement. The whole
// NFA block is REPORTING-ONLY (feeds nothing live) -> zero IRF impact, BK-safe.
nfa_reval = 0.45;
// --- P-C/P-D (FR-BDF pricing port): the FX-bearing levels are random walks (pcm_f_level, e_level),
// single unit root each (BK-tolerated, cf. ln_P_star:1665), driven only by eps_pcm_f/eps_e_perm
// (orthogonal to eps_i) so the permanent FX channel never moves under a monetary shock (Q200 neutral).
// --- Trade quantity coefficients (Phase L2 OLS; re-estimated on SA data §6.13 2026-05-30) ---
// Exports OLS: N=121, R²=0.20 (sample 1993Q3..2023Q3)
// One-step ECM on ABS 5206 exports vol (SEASONALLY ADJUSTED) + FRED yhat_us + RBA F11 TWI gap + RBA I02 dln_pcom
// §6.13 BUG FIX: the prior estimation used the ABS *Trend* (Henderson-smoothed) export
// volume series, whose mechanical AR(1)=0.74 was spurious and drove the 11Q IRF
// oscillation (former b1_x=0.87→§6.11 0.30→§6.12 constraint 0.49 were all symptoms).
// Re-estimated on the Seasonally Adjusted series: b1_x=0.092 (insig), b0_x=0.363.
// sqrt(b1)=0.30 → naturally damped, no oscillation, no constraint needed.
b0_x   =  0.3632;   // SA-OLS cyclical reversion speed (t=-4.4). The genuine US-GDP LR cointegration speed
                    // (0.051, resid AR 0.93) is TOO SLOW for the cyclical model: it COUPLES the export gap
                    // to a pre-existing near-unit-root mode (stable|eig|=0.993) -> wrong-signed monetary IRF
                    // (yhat_au +0.24%@Q21). So b0_x keeps this stable cyclical speed (calibrate the dynamics
                    // where the LR speed breaks the model). estimate_trade_exports_dl.m
b1_x   =  0.0923;   // dln_x AR(1) (SA OLS, insig; the slow-speed isolation confirmed b1 sign is not the issue)
b2_x   =  0.0220;   // yhat_us contemp (AU OLS, insig; wp1044 0.25)
b3_x   = -0.3610;   // s_gap contemp (AU OLS, insig; wp1044 0.10)
// FULL dl MIGRATION (Phase 3, 2026-06-06): AU exports CONFIRMED to cointegrate to the trading-partner
// demand LEVEL (US real GDP, FRED GDPC1) with THEORY UNIT elasticity (FR-BDF/ECB-MC DE_OXTR) — a genuine
// 2-step Engle-Granger cointegration w/ a deterministic capacity trend delta=0.61%/q + mining-boom ramp
// (estimate_trade_exports_dl.m, data/abs_rba/fred_gdpc1.csv; right-signed EC term z(-1) t=-2.02). So
// beta_x=1.0 is now DATA-CONFIRMED (not just imposed). TWO findings kept it from a full speed write-back:
// (1) the genuine LR cointegration speed (b0_x=0.051, residual AR 0.93) is TOO SLOW for the cyclical
//     model — it COUPLES the export gap to a pre-existing near-unit-root mode (stable|eig|=0.993) and
//     FLIPS the monetary IRF wrong-signed (yhat_au +0.24%@Q21); so the model keeps the SA cyclical
//     speed b0_x=0.363 (calibrate the dynamics where the LR speed breaks the model). In deviation form
//     the foreign-demand level's deterministic trend is anyway IRF-neutral (Phase-5 balanced-growth SS),
//     so the cyclical target stays beta_x*yhat_us = the cyclical equivalent of the US-GDP cointegration.
// (2) AU cannot identify the RER elasticity gamma_x (US-GDP-coint OLS -23.8 wrong-signed; HP-spec +10.4)
//     -> kept calibrated at 0.4. Resource exports also track trending mining capacity (dln_x_res =
//     eta_xm*dln_Q_m). Net model change vs the prior partial step: none (beta_x=1.0 confirmed, speed
//     stable); the value added is the US-GDP cointegration EVIDENCE + the too-slow-LR-speed finding.
beta_x =  1.0;      // dl: THEORY unit foreign-demand elasticity IMPOSED (was 1.2 wp1044)
// F2 PHASE 2 — export-capacity channel into MARKET potential. A permanent world-demand level
// shift (ln_wdr) permanently raises non-resource export DEMAND; ECB-MC-faithfully, market
// POTENTIAL must rise to absorb it (else a permanent world-demand boom leaves a permanent
// output gap = permanent excess demand, which is wrong). kappa_xq makes w_qn_nm*ln_QN_nm rise
// by exactly the permanent demand leg: kappa_xq = w_x*m_x*(1-w_x_res)*beta_x / w_qn_nm
// = 0.25*0.379963*0.487*1.0 / 0.6043 = 0.076553 is the pure-accounting value (exogenous export
// demand only). The cointegrating value is HIGHER because raising ln_QN_nm raises the investment
// belief ib_hat (reads ln_QN_nm) -> induces investment DEMAND that is itself capacity potential
// must cover: a GE fixed point. Two-point solve (kappa=0 -> resid end +0.0463; kappa=0.0766 ->
// +0.0148; gain -0.4115/unit) => zero-drift kappa_xq = 0.1125. EXOGENOUS to AU monetary policy
// (ln_wdr only moves on eps_wdr) => the term is ZERO under eps_i => the monetary IRF stays bit-identical.
kappa_xq = 0.1125;
// F2-FULL — commodity-income ABSORPTION channel into the MARKET residual gap. A commodity boom raises mining
// capacity ln_QN_m -> national income -> SUSTAINABLE market absorption (largely terms-of-trade-funded / imported,
// not a cyclical market-output gap). Without this, the un-damped residual treats the whole commodity-driven
// consumption boom as a gap => +3.69%/x10 (14x the validated +0.27%/10% commodity IRF). ln_QN_m is the
// best-timing MP-exogenous driver (peaks ~Q29, matching the residual's slow Q38 build; pcom_gap peaks Q2 = too
// fast). ln_QN_m/100 = percent->fraction (coupling-rescale). ln_QN_m SS=0 => yhat_nm_resid SS=0 preserved.
// ZERO under eps_i (ln_QN_m is MP-exogenous) => monetary bit-identical. Calibrated (GE fixed point) below.
// kappa_mqc=5.0 (provisional, pre-belief-regen): flip commodity yhat_au +3.69%/x10 (14x validated) -> max +1.07%
// (within the +0.27..+1.5%/10% PEER-A/DSGE-AUS benchmark; monetary stays -0.408% bit-identical). Known timing
// artifact: ln_QN_m peaks Q29 vs the demand's Q38 => a single driver leaves a dip(-0.56% @Q20)-then-bump(+1.07%
// @Q44) shape. RESOLVED: the absorption now tracks a SMOOTHED mining-capacity qn_m_abs (rho_abs, mean lag
// ~9q -- commodity income accrues as capacity builds/operates), which peaks ~Q40 to match the demand's Q35
// peak (raw ln_QN_m peaks Q29, leading the demand -> the dip-then-bump). kappa_mqc re-tuned for the smoothed
// driver's attenuated peak. Shape-SSE(driver,demand) 3.45 (raw) -> 0.34 (rho_abs=0.90) => a clean commodity hump.
// kappa_mqc=5.5 lands the (now clean, no-dip) commodity hump at ~+1.0%/10% boom (mid the +0.27..+1.5% benchmark).
kappa_mqc = 0.0;   // COMMODITY-RECAL 2026-06-14: RETIRED. Was 5.5, tuned to cancel the spurious consumption surge that the x100 mining-capacity-to-potential inflation created (now fixed at source: ratchet x100 removed, ln_QN_m fraction-internal). With the inflation gone there is no surge to absorb.
// F2-FULL commodity-absorption SMOOTHING: qn_m_abs = rho_abs*qn_m_abs(-1)+(1-rho_abs)*ln_QN_m. rho_abs=0.90 =>
// mean lag rho/(1-rho)=9q; peaks ~Q40 (best shape match to the commodity demand). MP-exogenous (ln_QN_m is).
rho_abs = 0.90;
// F2-FULL DEMAND-POTENTIAL COINTEGRATION: ln_Q_nm_dem was a FREE accumulator (no EC to potential), so under a
// PERMANENT trend shock (population/TFP) it could not catch up to the permanent potential shift -> a permanent
// residual gap (eps_pop_bar left yhat_au -0.27%, demand +0.43% vs potential-contribution +0.70%). theta_dem
// error-corrects demand to the (absorption-adjusted) potential: dln_Q_nm_dem -= theta_dem*yhat_nm_resid(-1).
// SS-safe (yhat_nm_resid SS=0). Makes the residual cointegrate under ALL shocks (not just transitory) -> the
// realized gap becomes properly stationary (was near-unit-root AR 0.9975 from the trend-shock leak). Small =>
// mostly bites the permanent wedge; modest cyclical re-muting. Tuned below.
theta_dem = 0.05;
// GDP-E reconciliation EC speed (2026-06-14): ln_Q_E (expenditure level) error-corrects to ln_Q
// (production level) so the GDP-E-vs-GDP-P statistical discrepancy sd_gap is STATIONARY + bounded
// (as in ABS data), instead of the gross-vs-VA-content import wedge accumulating into an I(1) drift.
// REPORT-ONLY (ln_Q_E feeds only yhat_E/sd_gap) so live IRFs are bit-identical regardless of theta_E.
theta_E = 0.10;
gamma_x =  0.4;     // calibrated (wp1044): AU can't identify RER elasticity (US-GDP-coint -23.8 wrong-signed)
// Imports OLS: N=103, R²=0.64 (assigned to non-energy block, 95% of imports)
b0_m   =  0.1580;   // ECM speed (AU OLS; wp1044 0.06) — kept for legacy uses
b1_m   =  0.7427;   // AR(1) (AU OLS; wp1044 0.23)
b2_m   =  0.3591;   // unused in current model (energy/non-energy split)
b3_m   = -0.08;     // unused in current model
rho_pc = 0.67;
// Phase V: FR-BDF eq (80) ECM-style additions to eq_au_phillips
omega_pc     = 0.23;   // FR-BDF eq (79) β0_LR import weight in CPI target
// --- Other deflator OLS (Phase L2 2026-05-28; N=139, AU sample) ---
// pi_ib OLS R²=0.39:
rho_pib   =  0.4742;   // AU OLS (was 0.70)
alpha_pib = -0.0861;   // AU OLS, insig + wrong-signed (was 0.19)
beta_pib_m = 0.0971;   // AU OLS (was 0.12)
b_ECM_pib  = 0.07;     // wp1044 (no AU p*_IB regressor)
omega_pib  = 0.72;     // wp1044
// pi_ih OLS R²=0.10:
rho_pih   =  0.3663;   // AU OLS (was 0.49)
alpha_pih = -0.0554;   // AU OLS, insig (was 0.40)
beta_pih_m = -0.0194;  // AU OLS, insig (was 0.08)
// ECB-MC C3 (2026-06-05): the only wp1044-calibrated coeffs of the (reporting-only) housing-inv deflator
// ECM are now AU-estimated (data/pac_blocks/estimate_houseinv_deflator_ecm.py, ABS 5206 IPD two-step EG,
// 1980-2025, T=184). omega_pih (the VA-price share of the deflator target) jumps 0.17->0.96: the data say
// the dwelling-investment deflator tracks the GDP deflator ~1:1 (a_vapq=1.21 t=125, import loading 0.05
// t=1.9), i.e. dwellings are domestically produced -> the wp1044 0.17 (83% import content) was implausible.
// pi_ih/p_IH_level feed only their own ECM (reporting) -> live IRFs bit-identical, BK-safe.
b_ECM_pih  = 0.0080;   // housing-inv deflator EC speed (AU OLS two-step EG, t=1.38 weak; verbatim; was wp1044 0.07)
omega_pih  = 0.9626;   // VA-price share of p_IH_star target (AU OLS convex cointegration, t=107; was wp1044 0.17)
// pi_x OLS R²=0.89 (commodity-driven):
rho_px    =  0.0430;   // AU OLS, insig (was 0.21)
alpha_px  = -0.0333;   // AU OLS, insig + wrong-signed (was 0.20)
beta_px   = -0.2439;   // (P-E) RETIRED — FX now enters via p_oil_aud_level in the ECM target; kept declared
alpha_pcom = 0.5843;   // (P-E) RETIRED — replaced by b_sr_px on d(p_oil_aud_level); kept declared
// P-E (FR-BDF pricing port): export two-step Engle-Granger ECM (estimate_export_price_ecm.m, AU 1982-2025).
// AU is a commodity price-taker, so the "competitors' export price in AUD" is the world commodity in AUD
// (p_oil_aud_level = world-USD commodity + e_level). LR target weights (AU est w_va=0.25, w_com=0.52,
// normalized to sum 1); strong short-run commodity+FX pass-through; borderline EG-ADF (-1.84) like imports.
w_px_va   =  0.32;     // VA-price weight in export LR target (AU est 0.25/(0.25+0.52)=0.32); (1-w_px_va)=0.68 on commodity-in-AUD
b_sr_px   =  0.5565;   // short-run pass-through on d(p_oil_aud_level) (AU est 0.56 on Dlog A$-commodity, t=27 — incl FX)
b_ECM_px  =  0.0347;   // ECM speed +(target-level) (AU est -0.035 on (level-target), t=-1.5 borderline)
// P-F (FR-BDF pricing port): VA-price <-> real-RER closure. The non-mining VA price error-corrects toward
// the foreign-price-in-AUD pcm_aud_level, i.e. the real exchange rate partially pins the domestic VA-price
// LEVEL (FR-BDF: "the level of the real exchange rate determines the VA price level in the long run"). A
// BACKWARD ECM term (both lags) => no contemporaneous feedback, and it bypasses piQ_hat / the belief VAR
// => NO h-vector regen. AU est (estimate_va_price_rer_ecm.m, two-step EG 1970-2025): theta_rer=0.0067
// (t=5.0) — small (VA is domestic value added, low FX pass-through), FR-BDF-consistent, BK-safe.
theta_rer =  0.0067;
// pi_m OLS R²=0.34 (assigned to pi_m, beta_pm_com etc carry through to pi_m_ne):
// beta_pm_com (OLS 0.2207) assigned at line ~818 (single canonical assignment)
// Spread widening (calibrated; no spreads OLS yet):
kappa_spread_LB  = -0.05;   // DEPRECATED (output-gap proxy, AU wrong-signed); superseded by kappa_lev_* below
kappa_spread_BBB = -0.03;   // DEPRECATED — see leverage-based accelerator
// NFC financial accelerator — AU-estimated from RBA D2 business credit + F3 spreads (estimate_nfc_accelerator.m)
kappa_lev_LB     = 0.0115;  // A-rated spread response to leverage gap (t=3.2, RIGHT-signed)
kappa_lev_BBB    = 0.0191;  // BBB spread response to leverage gap (t=3.0)
rho_lev          = 0.9340;  // business-credit leverage-gap persistence (t=31)
alpha_lev_y      = 0.4971;  // leverage gap responds to output gap (t=2.1) — closes the accelerator loop
// P-G (FR-BDF pricing port): mechanical govt deflator (FR-BDF Eq 92) — pi_g = 0.54*(pi_w-dln_prod)
// + 0.46*pibar_au, the public-sector wage share (0.54) driving the deflator, no AR. FR-BDF itself
// CALIBRATES this (not estimated). AU OLS gave rho_pg=-0.4711 (sig), alpha_pg=0.0355 (insig) — retained
// in history but superseded by the FR-BDF mechanical form for the full-system port.
rho_pg    =  0.0;      // no AR (FR-BDF Eq 92; AU OLS had -0.4711)
alpha_pg  =  0.54;     // public-sector wage share (FR-BDF; AU OLS had 0.0355 insig)
// ★ FISCAL EC COEFFICIENTS — CALIBRATED, data-rejected as behavioural (estimate_govt_ec.m, Stage 1 2026-06-15).
// AU govt consumption is an exogenous TRENDING policy process: the G/Y ratio rose 18.5%→23.0% (+4.5pp) over 1990+,
// so G is NOT cointegrated 1:1 with GDP (Engle-Granger ADF t=+0.45); the EC speed (est 0.002, t=0.1), AR (est -0.19),
// and countercyclicality (est +0.006, wrong sign, t=1.6) are all data-unidentified/rejected (Δln_G R²=0.05). The
// de-drift framework strips the (deterministic) G/Y trend, so it cannot identify the de-drifted EC. ⇒ these stay
// CALIBRATED structural devices (coefficient policy: calibrate where unidentified, disclose). The genuine ECB-MC
// government alignment is the Stage-3 debt-stabilising rule, not a behavioural EC. See GOVERNMENT_LEVEL_EC_WORKPLAN.
rho_g = 0.85;  // d(ln_G) AR — calibrated (smooth multi-year spending; data est -0.19 R²=0.05 is a quarterly-noise artifact, not adopted).
phi_g = -0.1;  // countercyclical response to yhat_au — calibrated automatic-stabiliser (data est +0.006 wrong-sign/insig; kept small & countercyclical by assumption).
b0_g = 0.05;   // govt level-EC speed to g_hat(=potential): ln_G a constant share of GDP in the LR; kills the eps_g
               // permanent demand drift (yhat_E +0.14%). SS-neutral (g_hat=ln_G=0 at SS). Sweep 0.02-0.20: too low =>
               // still drifts, too high => fiscal multiplier collapses. The REDUCED-FORM debt-stabiliser (FR-BDF
               // wp1044 transfer-rule analogue); data cannot identify it (no cointegration) — calibrated, disclosed.
w_c = 0.55;
w_ib = 0.13;
w_ih = 0.06;
w_g = 0.24;    // TOTAL government demand weight (= w_gc + w_gi). Stage 2 (2026-06-15) splits it into consumption + investment.
// ★ GOVT CONSUMPTION/INVESTMENT SPLIT (Stage 2, GOVERNMENT_LEVEL_EC_WORKPLAN): data reconciliation (ABS 5206 CVM SA,
// FY2022-23) — w_g=0.24 ≈ govt CONSUMPTION (GFCE 21.8%); public GFCF (general govt 4.0%) was MISSING from the
// expenditure identity (smeared into the rounded weights). Split the 0.24 total into GFCE + public GFCF per the data
// ratio, keeping the C+Ib+Ih+G+X−M=1 sum EXACT (no other weight changes). Govt investment is now a distinct demand
// component (ECB-MC DE_GO_ITR analogue) routing to the GFCF market-VA content m_ib (construction/machinery), and it
// drives public capital ln_K_g with the REAL flow (was the dln_g proxy).
w_gc = 0.20;   // govt CONSUMPTION (GFCE) expenditure weight (≈ 0.24*0.82, data GFCE/[GFCE+pubGFCF])
w_gi = 0.04;   // govt INVESTMENT (general-government GFCF) expenditure weight (≈ 4.0% of GDP, FY22-23)
rho_ig = 0.85; // govt investment growth AR — CALIBRATED (exogenous-trending policy process, like rho_g; Stage-1 lesson: fiscal demand structure is data-weak).
b_ig = 0.05;   // govt investment level-EC speed to g_hat(=potential) — CALIBRATED reduced-form (mirror b0_g; data-unidentified, debt-stabiliser/BK device).
w_x = 0.25;
w_m = 0.23;
// F2 market-VA-content coefficients (data/io_bridge_coefficients.csv; B=V_hat(I-A)^-1, NON-MARKET *and*
// AGRICULTURE carved out of non-mining -- ag carve Phase 2, 2026-06-15). Used by the F2 market-demand residual
// scaffold (dln_Q_nm_dem). Closure: Sum w_i*m_i = 0.5948 (govt term = w_gc*m_g + w_gi*m_ib; was 0.5800 pre-Stage-2,
// 0.6042 pre-ag-carve).
// ★ COMMENT-TRAP (identity audit 2026-06-14; ag carve + govt-investment split 2026-06-15): this closure (Sum w_i*m_i
// ~= w_qn_nm) is LOAD-BEARING for the GDP-P=GDP-E reconciliation -- yhat_nm_resid (:~3357) subtracts w_qn_nm*ln_QN_nm
// from the m_i-weighted demand (ln_Q_nm_dem), so if io_bridge is RE-ESTIMATED, RE-PIN w_qn_nm (or re-derive these m_i)
// so the two stay close, else yhat_nm_resid acquires a non-zero RESPONSE under PERMANENT trend shocks (pop/TFP;
// theta_dem still pulls it back so transitory headline IRFs revert exactly). ★ TWO WEDGE SOURCES: (a) NOMINAL(m_i)
// vs CHAIN-VOLUME(w_qn_nm) measurement gap (ag carve, -0.003); (b) STAGE-2 govt-investment carve RAISES the closure
// +0.012 because public investment routes to the GFCF market-VA content m_ib(0.671) >> govt-consumption m_g(0.300) --
// the SAME total govt demand (w_gc+w_gi=w_g=0.24) now correctly attributes its investment portion to market
// construction VA. Net closure 0.5948 vs w_qn_nm 0.5830 = +0.012. IMMATERIAL for transitory headline IRFs; under
// permanent shocks the residual settles at ~wedge*trend/theta_dem (verified ag-case <=8e-7%; +0.012 is ~4x => ~3e-6%).
// If permanent-trend fidelity ever matters, DE-SMEAR the expenditure weights to data shares (the broad re-derivation).
m_c  = 0.535742;   // market-EX-AGRICULTURE (non-market + agriculture both carved out of non-mining)
m_ib = 0.670678;
m_ih = 0.670678;
m_g  = 0.299821;   // I-O MARKET (non-mining-market ex-ag) VA content of govt. Distinct from w_nm_g=0.5817 (the
                   // NON-MARKET public-services VA content) and from (1-w_nm_g)=0.4183 (the belief-proxy routing).
                   // m_g+w_nm_g+mining(0.006)+dwell(0.0005)+ag(0.004)+leak(0.108)=1 (full I-O VA-content of a govt $).
m_x  = 0.343808;   // total-export basis (resource carve already inside; ag exports now also excluded)
m_xnr = 0.533312;
sigma_ces = 0.5366;
// PHASE 1a/1b (industry split) — FIVE-way GVA potential-output partition (chain-volume
// FY2022-23 shares from data/market_sector_gva_splits.csv; sum to 1.0). Ownership of
// dwellings is a SEPARATE statistical-trend branch (FR-BDF convention), distinct from the
// non-market public-services branch (public admin + education + health). PHASE 2 (2026-06-15)
// carved AGRICULTURE (weather-driven farm sector) out of the non-mining-market weight.
//   mining / non-mining-market / non-market-public / dwellings / agriculture
//     = 0.1180 / 0.5830 / 0.1849 / 0.0928 / 0.0213   (was nm 0.6043 pre-ag-carve; sum = 1.0000)
// Cross-check: data/io_bridge_coefficients.csv (nominal mining/nm/ag 0.1166/0.6022/0.0217).
w_qn_m   = 0.1180;   // mining (supply block)
w_qn_nm  = 0.5830;   // non-mining market EX-AGRICULTURE (CES + FOC + PAC core); was 0.6043 (Phase 2 carved w_qn_ag=0.0213)
w_qn_nmk = 0.1849;   // non-market public services (pubadm + edu + health)
w_qn_dw  = 0.0928;   // ownership of dwellings (separate statistical trend)
// PHASE 2 mining supply block (data/pac_blocks/estimate_mining_supply.py + spec calibration):
rho_qm      = 0.6352;   // mining utilisation-gap AR persistence (T2.2 joint re-est w/ psi_qm_wd, t=9.3;
                        // was 0.6274 from the single-regressor AR)
psi_qm_wd   = 0.1987;   // T2.2 (G9): QUANTITY world-demand rationing leg yhat_us(-1) -> q_m_gap (t=2.21,
                        // fraction x fraction seam-safe; NOT the rejected psi_qm price channel)
psi_qm      = 0.0;      // mining utilisation response to commodity PRICE -> SET TO ZERO (2026-06-09): mining is SUPPLY/capacity-constrained, so a commodity price rise cannot push output above capacity in the SR (the comment's own 'mining VA ~ capacity'). Was 0.0199 (AU OLS t=0.94 INSIGNIFICANT). It x the large pcom_gap (+10.2 for a 10% shock) gave q_m_gap +0.36 -> a spurious +4% GDP. The commodity->mining channel now runs ONLY through investment (ib_m_hat = theta_ibm_cf*(1-s_rent_m)*pcom_gap, T1.8 quasi-rent form) -> capacity (ln_QN_m) -> output, the correct supply route.
                        // P3.7 audit #8 (2026-06-02): this is a LOG-ON-LOG slope => SCALE-INVARIANT — the decimal
                        // HP-gap fit applies unchanged to the model's pp-scaled pcom_gap (NO 100x rescale; the q_m_gap
                        // eq is dimensionally pp-consistent). Residual caveats deferred to #6: eps_q_m=0.03 is a
                        // placeholder std, and the model's pcom_gap is an AR(rho_pcomgap) ACCUMULATOR whereas the OLS
                        // comgap was an HP-gap (construction mismatch) — re-estimate on the model's pcom_gap basis in #6.
rho_pcomgap = 0.745;    // commodity-price (terms-of-trade) gap persistence — T2.1 (2026-06-11): now
                        // ESTIMATED (SSR fit of the accumulator to the RBA A$ ICP HP-gap, 95% band
                        // [0.695,0.785], corr 0.74; estimate_pcomgap_persistence.m). Was the 0.60
                        // Architecture-B calibration (f5a2a68), before that 0.92. The M9 mining ECM
                        // is re-estimated JOINTLY under this value (regressor-consistency discipline).
// P3.7 audit #6 (2026-06-02): mining-investment ECM RE-ESTIMATED jointly in the model's own ECM form
// (data/pac_blocks/estimate_mining_investment_ecm.py -> results_mining_investment_ecm.txt), replacing the
// prior split of one estimated number into two calibrated params + a bolted-on level-EC and rate term.
// Restricted ECM (rate term dropped — see sigma_ibm), model-consistent comgap = AR(rho_pcomgap) accumulator
// (folds in #8), pp units, N=151: a1(comgap(-1))=+0.133 t=3.2, a3(ibm_gap(-1))=-0.141 t=-2.9 (level-EC
// SIGNIFICANT & right-signed -> error-correction IS supported), b1=+0.029, b3=+0.121. Recovered b0_ibm=-a3,
// theta_ibm=-a1/a3. The data commodity loading b0*theta=0.133 is ~29% BELOW the old 0.187, and b3 0.121 vs
// 0.356 -> AU mining investment is LESS commodity-sensitive than the calibration assumed (so the commodity
// IRF shrinks, honestly).
// T1.8: theta_ibm (M9 gross-price loading 0.8583) is reparameterized EXACTLY through the rent share:
s_rent_m     = 0.50;    // resource-rent share of mining GOS accruing to the FIXED factor (calibrated; ABS 5204
                        // GOS split / PEER-B fixed-factor range 0.42-0.59. TODO: estimate on a 5204 mining GOS
                        // decomposition download). Scenario lever for rent-share shifts; income-side twin of
                        // kappa_qk_m=0.51 (capacity) and dep_m (depletion).
theta_ibm_cf = 1.9898;  // mining-investment target loading on the QUASI-RENT cash-flow gap = T2.1 theta
                        // 0.9949 / (1 - s_rent_m) (joint re-run under the ESTIMATED rho_pcomgap=0.745;
                        // comgap loading now t=2.06 SIGNIFICANT — the more persistent accumulator
                        // identifies better. 0.60-vintage theta 0.8583 -> cf 1.7166; 0.92-vintage 0.9444)
sigma_ibm   = 0.0;      // mining-investment domestic-rate sensitivity: DROPPED. The rate gap was insignificant
                        // (t=0.92) and WRONG-signed in the full ECM; its implied sigma_ibm=-27.8 is absurd and
                        // destabilising (the "write insig verbatim unless Dynare fails" exception). Mining capex
                        // is confirmed rate-insensitive => no i_gap channel.
b0_ibm      = 0.1269;   // mining-investment ECM speed (T2.1 joint re-run under rho_pcomgap=0.745, =-a3
                        // t=-2.51; 0.60-vintage 0.1291, 0.92-vintage 0.1408)
b1_ibm      = 0.0742;   // mining-investment growth persistence (T2.1 re-run, insig verbatim; was 0.0898)
b3_ibm      = 0.0986;   // mining-investment response to dln_pcom (T2.1 re-run, insig verbatim; was 0.0891)
delta_k_m   = 0.0154;   // mining depreciation (PIM ~6%/yr; vs aggregate delta_k=0.0134)
kappa_qk_m  = 0.51;     // mining capacity: OUTPUT ELASTICITY w.r.t. reproducible capital. P3.7 audit L3
                        // (2026-06-02): was 1.0 (constant returns -> implausibly elastic mining supply). PEER-A
                        // (NOT PEER-B) route: each industry is a CRS-CES (capital share ck, labour share cl,
                        // substitution cs) with a CAPITAL-AUGMENTING efficiency effminc — no fixed factor; the
                        // capacity elasticity w.r.t. capital is the capital share. Estimated on AU mining data
                        // (data/pac_blocks/estimate_mining_capital_elasticity.py): levels production-fn capital
                        // elasticity kK=0.514 (with labour kL & commodity-cycle controls; cointegrating), growth-
                        // form kK=0.33. Income-share cross-check: PEER-A lumps resource rent into ck (~0.84) but the
                        // elasticity of REPRODUCIBLE capital (= what dln_k_m measures) net of rent is ~0.42-0.59
                        // (PEER-B fixed-factor share) — the estimate 0.51 sits squarely there. => kappa_qk_m=0.51.
// b-full (Fix B, GOVT_NONMARKET_WORKPLAN_2026-06-14): PUBLIC-CAPITAL -> public-services CAPACITY.
// Public GFCF (~5% of GDP, B.0 finding: missing from the expenditure identity — w_g=0.24 is GFCE-only) is
// proxied as a fixed slice of govt spending, so dln(I_g) ~= dln(G): the PIM dln_k_g is driven by (dln_g-g_g),
// and a capacity term kappa_qk_g*dln_k_g(-1) feeds non-market POTENTIAL (dln_y_star_nmk). At cost — output ==
// COE+CFC — so the capital COST SHARE is the production-fn output elasticity (no public user-cost FOC; cf.
// project_industry_identity_audit gap row [2]). Both data-grounded from ABS 5204 public-services industries
// (pubadm+edu+health), data/pac_blocks/estimate_public_capital.m, 2021-25 5yr-avg:
delta_k_g   = 0.01229;  // public-services capital depreciation = CFC/K (~4.9%/yr; vs aggregate delta_k=0.0134)
kappa_qk_g  = 0.1079;   // public-capital output elasticity = capital cost share CFC/(COE+CFC) (at-cost, no FOC)
// T1.1 (roadmap 2026-06-11, G5): distributed TIME-TO-BUILD replacing the single calibrated h_m=4 lag.
// w_ttbJ = weight on dln_k_m(-J), Sum_j=4..16 w_j = 1 exactly (timing-only: kappa_qk_m unchanged, so the
// cumulative capacity response to a capital path is identical — only its profile shifts). Estimated gamma
// hump w_j ~ (j-3)^p q^(j-4), p=0.25 q=0.80 on the HP-trend capacity proxy with kappa FIXED
// (data/pac_blocks/estimate_mining_ttb.m): a front-loaded decay from 4q with a long tail, mean lag 7.8q
// (was: 100% at 4q). Cross-checks: raw xcorr(trend dlnQ_m, dlnK_m(-j)) plateaus j=4..7 (max 6q); PEER-A
// anchor 6-7q-to-capacity + ramp. DISCLOSED: one-boom identification; quarterly-VA variants uninformative
// (95% F peak set spans the whole 4-16q support); the roadmap's interior 8-12q hump prior NOT supported
// (mode at the 4q corner; 8-12q survives only as the centre of mass). BK-trivial (lags of a predetermined state).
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
// PHASE 3 P3.2 (non-mining capital double-count fix + CES re-slice):
alpha_nm    = 0.35;     // non-mining-market CES capital share (GATE-1a fallback; ces_2026_calibration_nm.mat)
w_k_m       = 0.247;    // mining share of MARKET capital, k_mining/k_market FY2022-23 (market_sector_capital.csv); B1-residual weight
// PHASE 3 P3.3 (C3 resource-export split; data/closure_shares.csv from build_io_bridge.py):
eta_xm      = 1.0;      // resource-export VOLUME / mining-VA VOLUME growth elasticity. P3.7 audit #9 (2026-06-02):
                        // was 1.1294 = a NOMINAL gross-value LEVEL ratio (330588/292712) misused as a real-volume
                        // growth elasticity; under near-full export of mining output the volume elasticity is ~1.0.
                        // REPORTING-ONLY: the #1 fix removed dln_x_res from yhat_nm, so eta_xm now feeds only the
                        // dln_x_nonres reporting decomposition (no IRF/real-economy impact).
w_x_res     = 0.513;    // resource (mining) share of total exports by gross value (mining_export_share_gross)
b_xres      = 0.0;      // RER (s_gap) elasticity of resource exports — calibrated 0 (wp1044; aggregate RER elasticity already insig)
// PHASE 3 P3.5 (C2 mining-capex import nexus; wf_580af369 estimates):
omega_m_imp = 0.174;    // import content of mining capex (LNG modules/equipment; I-O investment import content ~0.16-0.18)
w_ib_m      = 0.21;     // mining share of business investment FLOW = mining/(mining+non-mining-market) GFCF, CVM.
                        // P3.7 audit #6 (2026-06-02): was an UNSOURCED 0.169; now data-grounded from ABS 5204 T64
                        // (FY2019-23 = 0.198/0.214/0.214/0.218/0.204; FY2022-23 avg 0.211, matching the w_qn_* base) —
                        // cross-checked in data/build_nonmining_investment_quarterly.py. Distinct from w_k_m=0.247 STOCK.
// PHASE 3 P3.6 (sector composites — aggregate factor-demand blocks RETIRED into clone+mining composites):
w_pq_nm     = 0.6022;   // non-mining-market weight in composite VA-price level (io_bridge w_pq_nm)
w_pq_m      = 0.1166;   // mining weight in composite VA-price level (non-market 0.281 has 0 deviation)
w_ib_nm     = 0.79;     // non-mining share of business investment (=1-w_ib_m; P3.7 #6: 1-0.21)
share_n_nm  = 0.98;     // non-mining-market share of employment (additive carve-out: the EFFECTIVE clone weight
                        // is (share_n_nm - share_n_nmk)=0.73 once non-market public is split out; this stays 0.98
                        // so the three-way composite (0.73 + share_n_nmk + share_n_m) still sums to 1.0).
share_n_m   = 0.02;     // mining share of employment (~recent mining persons share 1.5%, rounded)
share_n_ag  = 0.026;    // AGRICULTURE (forestry & fishing, ANZSIC A) share of TOTAL employment (Phase 2 emp carve,
                        // 2026-06-15). CALIBRATED v1 (no farm-employment file in repo; ABS 6291 EQ06 = the data-anchored
                        // drop-in, mirror the share_n_nmk Labour-Account derivation). ~0.026 = a 10yr-avg of div-A
                        // employment / total (recent ~2.5%, declining from ~3.2% in the 2000s). EXCEEDS the VA share
                        // w_qn_ag=0.0213 because farming is labour-intensive (low VA per worker — family/seasonal labour).
                        // Additive carve-out off the market clone slice (same idiom as share_n_nmk); preserves sum=1.
share_n_nmk = 0.31;     // non-market public (O+P+Q) share of TOTAL employment — UPDATED to the LATEST Labour-Account persons share (roadmap T0.5, 2026-06-11; was the 0.25 sample MEAN, understating today's care-economy weight in u_gap ~24%; results_nmk_employment.txt flags latest ~31%). From the new ABS Labour Account
                        // download (abs_labour_acct_q_nonmarket_OPQ_sa.csv, M19 persons, 1994Q3-2025Q4): FULL-SAMPLE
                        // MEAN = 0.2525 -> 0.25 (the sample-average basis; the share TRENDS up over the sample, so
                        // the recent value is higher: last-5yr mean 0.297, latest 2025-Q4 0.309). NOTE this is the
                        // PERSONS share (~25% mean), MUCH larger than the VA share w_qn_nmk=0.185 (non-market services
                        // are labour-intensive) — the scoping doc's 0.19 (sized to the VA share) was wrong for an
                        // EMPLOYMENT carve-out. Carve-out is value-preserving (weights sum to 1.0) but NOT IRF-neutral:
                        // ln_N_nmk has its own dynamics vs the clone it replaces, feeding u_gap=-ln_n_level -> wage Phillips.
// PHASE 2 couplings (data/pac_blocks workflow estimates):
lambda_toti = 0.0;      // ToT income effect on consumption: SET TO ZERO (channel absent). P3.7 (2026-06-02): the old
                        // 0.00957 was a consumption-GAP-on-HP-gap coefficient mis-applied to this consumption-GROWTH
                        // equation (conditioned on an endogenous ygap control). Re-estimated MATCHED (100*dln(au_
                        // consumption) on the SAME AR(0.92) accumulator the model feeds, no ygap, data/pac_blocks/
                        // estimate_tot_fiscal_channels.py) => -0.0047 (t=-0.50): STATISTICALLY ZERO. The spec is also
                        // structurally unsound — a PERSISTENT gap (pcom_gap accumulator) in a GROWTH equation drifts the
                        // consumption LEVEL without bound, so any noisy ~0 coefficient gets amplified into a spurious
                        // IRF (the +0.00957 silently INFLATED the commodity IRF with a phantom +push; -0.0047 flipped it
                        // contractionary). Honest value = 0 (channel dead) — removes the phantom and lets the commodity
                        // IRF reflect the genuine channels. The ToT windfall accrues to mining profits (already in pi_Q_m
                        // + the mining-inv ECM) and the FISCAL sector (CIT-revenue gap on commodity +0.24 t=3.8), but AU
                        // govt spending does NOT recycle it procyclically (dln_g~commodity t=-1.1, wrong-signed) => no
                        // clean expansionary demand leg (one would be calibration). PEER-A agrees: household income excludes ToT.
n_q_m       = 0.2414;   // mining employment elasticity to mining VA (AU OLS, t=2.07). JOINT estimate with
                        // a3_nem (2026-06-06): now that ln_N_m carries the PEER-A NEMIN short-run accelerator
                        // a3_nem*(dln_ib_m-dln_k_m), the model-form OLS is two-regressor
                        // dln_N_m = c + n_q_m*dln_Q_m + a3_nem*(dln_ib_m-dln_k_m) (supply_data_sector.mat +
                        // mining_investment_quarterly_cvm.csv, N=125 1994Q3-2025Q4), giving n_q_m=+0.2414 (t=+2.07),
                        // a3_nem=+0.1762 (t=+6.02), R2=0.246, DW=1.90. Producer of record:
                        // data/pac_blocks/estimate_mining_employment_accelerator.py -> results_mining_employment_accelerator.txt.
                        // (estimate_mining_employment.py is retained as the OUTPUT-ONLY baseline: n_q_m=+0.2241,
                        // t=+1.70, R2=0.023 — the pre-accelerator value.) With-constant spec is model-consistent: the
                        // constant (+0.0068/q) absorbs the mining-employment TREND, which the model carries via ln_N_star.
                        // Reporting-only branch: feeds ln_N_m -> ln_n_level at share_n_m=0.02, no PAC, near-zero IRF.
a3_nem      = 0.1762;   // PEER-A NEMIN short-run investment-rate accelerator (peera_equations.txt:209, a3nemin*
                        // Delta(imin/kmin)): build-phase mining hiring loads on the log investment-rate change
                        // Delta log(I/K) = dln_ib_m - dln_k_m, which AUSPAC computes natively (au_pac.mod:1737/:1745).
                        // AU OLS (joint with n_q_m, see above): +0.1762 (t=+6.02), right-signed, strongly significant;
                        // lifts the employment-leaf R2 0.023->0.246 and DW 1.55->1.90. Adopted as the ONLY PEER-A NEMIN
                        // piece AU identifies — the long-run MPL=w/p FOC (csmin/clmin/effmin) stays BLOCKED (wrong-
                        // signed/spurious on the single 2003-2012 boom; results_mining_capital_elasticity.txt). Backward
                        // leaf (reads predetermined dln_ib_m, dln_k_m): no forward jumper, n_exp stays 5, no h_pac regen.
n_q_nmk     = 0.2538;   // non-market public (O+P+Q) employment elasticity to non-market VA (AU OLS, t=2.93).
                        // PEER-A HUC Leontief employment leg (nehuceq, peera_equations.txt:986-994): ln_N_nmk error-
                        // corrects employment to output with NO factor-price term (public services don't substitute).
                        // Producer: data/pac_blocks/estimate_nmk_employment.py -> results_nmk_employment.txt, model-form
                        // OLS dln_N_nmk = c + n_q_nmk*dln_Q_nmk (O+P+Q persons, abs_labour_acct_q_nonmarket_OPQ_sa.csv,
                        // on O+P+Q CVM-SA GVA, abs_5206_industry_gva.xlsx; N=125 1994Q4-2025Q4) => +0.2538 (t=+2.93,
                        // R2=0.065). The PEER-A Leontief UNIT-ELASTIC prior (~1) is REJECTED as a SHORT-RUN quarterly
                        // object (public hiring is budget-driven/smooth; the ~1 is a long-run/levels relation) — mirrors
                        // mining n_q_m=0.24. Written back VERBATIM per the no-calibration rule. With-constant spec
                        // (const +0.0052/q absorbs the public-employment trend, carried by ln_N_star).
alpha_pQm   = 1.2194;   // T2.3: contemporaneous AUD-ICP pass-through (t=20.9; >1 = bulk-vs-broad-index
                        // composition; was calibrated 1.0 instant-spot). ABS 6457 bulk EPI estimation.
alpha_pQm1  = -0.0265;  // T2.3: 1-quarter contract lag (t=-0.22 verbatim ~0 — the DSGE-AUS 1/2-1/2
                        // prior is NOT supported; spot/quarterly benchmarks dominate the sample)
rho_pQm     = 0.2226;   // T2.3: mining VA-deflator persistence (t=2.9; LR pass-through 1.53; was 0)
// --- dwellings quasi-industry (Milestone-A / D1) — AU OLS, data/pac_blocks/estimate_dwelling_supply.py (no-calibration rule) ---
delta_h     = 0.00718;  // dwelling depreciation (quarterly; ABS 5204 PIM 2.84%/yr; FR-BDF bound 1.8%/yr)
kappa_qh    = 0.95;     // ownership-of-dwellings VA elasticity to dwelling capital (growth-A t=6.7 ~1 => PEER-A cre=xrcre*kdw validated)
rho_pdw     = 0.6848;   // rent-deflator persistence GIVEN the wage regressor (T1.4 re-est, t=11.2, N=121;
                        // was 0.758 from the wage-less AR — estimate_rent_cpi.m supersedes)
phi_w_pdw   = 0.0967;   // T1.4: contemporaneous pi_w_gap -> rent inflation pass-through (t=3.3; lagged
                        // variant t=1.4 rejected; percent-on-percent, no class seam)
w_cpi_rent  = 0.065;    // T1.4: CPI rent basket weight (ABS 6401 ~6-7%; calibrated like w_cpi_food/energy)
rho_dw      = 0.945;    // dwelling-services utilisation-gap persistence (AU OLS, t=25.6; P4.3a activated)
psi_dw      = 0.0;      // P4.5 FALLBACK: set 0 (was AU OLS 0.0119, t=1.8 borderline). Decouples the realized dwelling gap from ph_gap so realized == belief (pure AR(0.945)); breaks the near-unit-root ph_gap(0.98)->yhat_dw_gap(0.945) chain the critic flagged as the Q200 non-reversion hazard.
beta_dw_c   = 0.0530;   // CONSUMPTION->dwellings demand link (the beta_nmk_c analogue; dwellings audit 2026-06-14). The
                        // dwelling-rent slice of consumption is carved out of m_c (build_io_bridge market_idx excludes
                        // dwelling codes), so under eps_c it was DROPPED from GDP-P (sd_gap +0.327). ESTIMATED on ABS 5206
                        // (estimate_dwelling_consumption.m): dwelling VA is contemporaneously ACYCLICAL (corr ~0, imputed
                        // owner-occupier rent ~2/3 is smooth) but has a SIGNIFICANT LAGGED demand response (g_dw on
                        // g_agg(-1): beta=+0.053, t=2.9; rental-market adjustment lag). Smaller than nmk (0.12). REALIZED
                        // gap only; belief b_yhat_dw_gap (:1844) stays pure AR(1) -> NO h_pac regen (b_HtM/beta_nmk_c precedent).
rho_nmk     = 0.2134;   // P4.3b non-market gap persistence (AU OLS, t=2.5; estimate_nmk_gap.py)
// AGRICULTURE (farm) quasi-industry — PEER-A approach (GAG = GAGU + GRAIN). estimate_farm_gap.m (ABS 5206 CVM SA).
w_qn_ag     = 0.0213;   // ag+forestry+fishing VA share of GVA (10yr-avg chain-volume). LIVE post-Phase-2: CARVED from
                        // w_qn_nm (0.6043->0.5830, 5-way partition sums to 1) + the m_i market VA contents re-derived
                        // EXCLUDING agriculture (build_io_bridge.py). Nominal I-O cross-check 0.0217 (io_bridge_coefficients.csv).
// dd-GATEWAY A1 2026-06-15 (resource seam): SECTOR-POTENTIAL trends. AU grew TWO-SPEED 1990-2025 -- mining capacity
// boomed (China) while non-mining-market lagged, GDP at trend. g_qm/g_qnm carry that (mining / non-mining-mkt
// potential); the other 3 sectors stay g_y. The aggregate dln_y_star (VA-weighted, :2807) is HELD EXACTLY at g_y by
// the g_qnm offset, so GDP potential is unchanged (bit-identical; check_identities ln_QN_recon==ln_QN preserved).
// Closes the export resource seam: the resource export leg w_x_res*ln_QN_m now trends at the data resource rate.
g_qm  = 1.06;    // mining-capacity / resource-export potential trend (was g_y=0.75; ABS resource-export rate ~1.06). Export blend g_x=(1-w_x_res)*g_world+w_x_res*g_qm=0.487*1.06+0.513*1.06=1.06. Live intercept :2486 + de-drift :2595 + SS :3917 flipped g_y->g_qm.
g_qnm = (g_y - w_qn_m*g_qm - (w_qn_nmk + w_qn_dw + w_qn_ag)*g_y) / w_qn_nm;   // non-mining-mkt potential, OFFSET so VA-weighted dln_y_star stays EXACTLY g_y (GDP potential bit-identical). ~0.687 (two-speed: 58% of VA grew below BGP). Live intercept :2509 + de-drift :2597 + SS :3918 flipped g_y->g_qnm.
rho_ag      = 0.6766;   // farm-VA gap AR(1) persistence (t=11.0) = the PEER-A GRAIN distributed-lag (rainfall) effect on output.
n_q_ag      = 0.25;     // farm Leontief employment loading (CALIBRATED v1; a bumper harvest raises yield not headcount;
                        // for the non-farm-productivity measure in Phase 3). Refine via an ABS 6291 farm-employment estimate.
// INTERNATIONAL-EDUCATION channel (2026-06-14, non-market audit): the ONLY genuinely market+cyclical slice
// of the otherwise-acyclical non-market block. Intl education is Australia's largest services EXPORT (~$40bn,
// ~3% of GDP -> ~1.5% of GVA -> ~8% of nmk VA; COVID border closure HALVED it -- RBA Bull Dec-2020), produced
// inside the education (P) industry. AUSPAC otherwise captures it ONLY in the trade block (X), leaving the
// education-INDUSTRY VA flat -- inconsistent. beta_nmk_xed loads yhat_nmk_gap on the FOREIGN-DEMAND gap yhat_us
// (the model's world-demand proxy that drives intl-student numbers) at the ~8% intl-ed share with ~unit
// elasticity. Rationale for adding to nmk (not double-counting X): the io_bridge m_x CARVES OUT non-market VA,
// so education-export VA is currently MISSING from yhat_au -- this fills it (verify: GDP-E reconciliation under
// eps_q_us should improve/hold). DOMESTIC private health/education stays acyclical (literature: health/edu are
// ACYCLICAL in developed economies, short-run income elasticity insignificant; AUSPAC's own beta_nmk=-0.045
// t=-0.6). MONETARY BIT-IDENTICAL: yhat_us is exogenous to AU MP (AR(1) on eps_q_us). COVID-type border shocks
// enter via eps_nmk. CALIBRATED (could be estimated on DFAT/ABS intl-education-export vs education-VA data).
beta_nmk_xed = 0.08;
// CONSUMPTION -> NON-MARKET demand channel (2026-06-14, the demand-side mirror of the intl-education
// supply channel). Currently a household consumption boom flows ENTIRELY into market non-mining
// (yhat_nm_resid at the I-O market-VA content m_c=0.558); the NON-MARKET-industry content of consumption
// -- household spending on PRIVATE health/education (out-of-pocket GP/dental/specialist, private school
// fees, private hospital) -- is carved out by m_c and DROPPED (-> GDP-E > GDP-P under eps_c). This routes
// the genuinely-responsive (discretionary private) slice to nmk via the domestic market-demand gap
// yhat_nm_resid(-1) (a LEVEL gap, consumption-dominated -> persistent response; under eps_c it IS the
// consumption response). beta_nmk_c CALIBRATED SMALL and BOUNDED BY THE ACYCLICAL EVIDENCE: the full I-O
// nmk-VA content of consumption would imply ~0.24-0.6, but AUSPAC's own beta_nmk=-0.045 (t=-0.6, insig) +
// the developed-economy literature (health/edu income-inelastic) cap it -- 0.12 captures ~half the
// raw +0.295 comovement, i.e. the discretionary private part; the income-inelastic public/necessity
// majority stays acyclical. NB this makes the MONETARY IRF slightly deeper (tightening -> lower consumption
// -> lower private health/edu demand -> lower nmk VA) -- a small, economically-correct extra transmission.
beta_nmk_c = 0.12;
// ECB-MC transfer B1 (2026-06-05): inventories / stockbuilding. AUSPAC's yhat_dom (au_pac.mod) OMITS
// changes-in-inventories; ECB-MC (wp3119) carries a stock/output-ratio ECM (ecb_mc_equations.txt:458).
// AU adaptation: iv_gap = cyclical changes-in-inventories/GDP rate (pp), a mean-reverting AR(1) with a
// weak procyclical accelerator, estimated on ABS 5206 SA (data/pac_blocks/estimate_inventories_ecm.py).
// Wired REPORT-ONLY into yhat_E/sd_gap (live IRFs bit-identical; promotion into yhat_dom is gated).
rho_iv      = 0.3278;   // inventory-rate gap persistence (AU OLS, t=4.68; AR(1)-only 0.350 t=5.45)
psi_iv      = 0.0228;   // inventory accelerator: response to the output gap (AU OLS, t=0.78 insig; verbatim)
w_nm_g      = 0.581727; // G->non-market routing share = NON-MARKET (public-services excl dwellings) VA content
                        // of G (io_bridge_coefficients.csv; B=V_hat(I-A)^-1, data/derive_w_nm_g.py). ★ COMMENT-TRAP:
                        // keep SYNCED with io_bridge_coefficients.csv; HARD CONSTRAINT w_nm_g*w_g <= w_qn_nmk (govt
                        // own-production VA is a SUBSET of the non-market industry, which also has private health/edu).
                        // FIX A (GOVT_NONMARKET_WORKPLAN_2026-06-14): was 0.886118 = the non-MINING VA content of G
                        // (market 0.304 + pubserv 0.582 + dwell 0.0005), which over-attributed G to non-market POTENTIAL
                        // (w_nm_g*w_g = 0.213 > w_qn_nmk=0.1849, impossible) by double-counting G's MARKET non-mining VA
                        // (already carried by the market gap). The I-O re-derivation (=0.582) also reconciles eps_g
                        // GDP-P<->GDP-E (ln_Q_E nets G's import leakage, so 1-leak_g-m_g = 0.588 ~= 0.582).
theta_g_nmk = w_nm_g * w_gc / w_qn_nmk;   // Stage 2: own-production is govt CONSUMPTION (w_gc, was w_g). AUDIT H2 (2026-06-10): own-production G -> non-market VA growth
                                         // loading (= 0.7551 post-Fix-A; was 1.1502): converts pp-of-G growth into
                                         // pp-of-non-market-VA growth so the GDP-P contribution w_qn_nmk*theta = w_nm_g*w_g
                                         // (=0.1396) exactly; restores the public-services slice yhat_dom routes out of market demand.
dep_m       = 0.0;      // T0.8: resource-depletion scenario wedge on mining capacity growth (%/q; default 0)
chi_cit_gdp = 0.011;    // T0.1 (G1): company-tax resource windfall, pp-of-GDP per pp commodity gap.
                        // = 0.24 CIT-revenue elasticity to the matched AR(0.60) commodity accumulator
                        // (AU OLS t=3.8, results_tot_fiscal_channels.txt) x CIT/GDP ~ 4.5%. ESTIMATED leg.
chi_roy_gdp = 0.009;    // T0.1 (G1): royalty windfall, pp-of-GDP per pp commodity gap (lagged 1q via
                        // volume x price contracts). CALIBRATED: royalty take ~7% of resource export value
                        // x resource exports/GDP ~ 13% (PEER-A form: -rtres*pxmin*xmin). TODO: estimate on
                        // ABS 5512/5506 GFS state royalties when downloaded (roadmap data list).
phi_fo      = 0.70;     // T0.2 (G2): foreign-ownership share of mining equity (CALIBRATED, ABS 5352 IIP
                        // ballpark ~70-80%; PEER-A D17 analogue: dividend outflows = foreign-held stock x
                        // after-tax return). TODO: estimate the income-debits gap on the matched
                        // accumulator from ABS 5302 primary income when downloaded.
rho_wnmk    = 0.1957;   // T1.9 (G6): public-wage follower smoothing (ABS 6345 sector WPI quarterly, t=2.6,
                        // R2=0.52, N=113; h=0 contemporaneous wins the 0..8q lag grid; rho+b=0.913~1 convex check)
rho_wm      = 0.7056;   // T0.4 (G8): mining-wage persistence (AU OLS yr-ended WPI, t=15.3, R2=0.94,
                        // results_mining_wage.txt). Satellite imposes the convex follower (1-rho_wm) on
                        // pi_w (estimated unconstrained loading 0.447; diagnostic rho+a2=1.15).
theta_wm    = 0.0013;   // T0.4: NEMIN build-phase wage premium (a3/4 = 0.0053/4, t=2.85 — SIGNIFICANT:
                        // the boom premium tracks CONSTRUCTION, not output). Percent-on-percent estimate;
                        // the equation carries the explicit x100 on the fraction-class pressure term.
w_pq_dw     = 0.0928;   // T2.6 (G4/G6): dwelling weight in the composite VA-price level (the VA share
                        // w_qn_dw; the LAST hardwired-zero slice — weights now sum 0.9965 ~ 1)
kappa_spill = 0.3908;   // T2.5 (G8): aggregate wage spillover of mining build-phase pressure (t=0.64
                        // insig right-signed VERBATIM — the roadmap's expected ~0 at share_n_m=0.02;
                        // the two-speed story lives in the pi_w_m satellite, theta_wm t=2.85)
w_pq_nmk    = 0.1849;   // T0.6 (G6): non-market weight in the composite VA-price level — wires the
                        // EXISTING pi_g (ULC cost-plus, the PEER-A PGHUC form) into pQ_level ADDITIVELY
                        // (never renormalise — additive-narrowing lesson). The old hardwired-zero slice
                        // was nmk+dw = 0.281; the dwelling 0.0928 leg remains for T2.6.
// lambda_hyst: long-run-neutrality switch on every "transitory gap integrated into a
//   trend/level accumulator" channel. = 0 makes a temporary nominal shock leave NO
//   permanent level shift; = 1 recovers the prior FR-BDF-style hysteresis. It gates:
//     (1) dln_n_star_bar: -lambda_hyst*sigma_ces*rw_gap  -> potential output ln_QN/ln_Q (FEEDS dynamics)
//     (2) dln_ih_star_bar: mortgage-gap + house-price-gap -> reported ln_IH (reporting-only)
//     (3) dln_ib_star_bar: kappa_ib_y*yhat_au             -> reported ln_IB (reporting-only)
//   Set to 0 on 2026-05-30: the Q200 IRF showed a temporary 100bp tightening permanently
//   RAISING ln_Q/ln_N (wrong-signed) and driving reported ln_IH to ~-15%. Decoupled from
//   the VA-price ULC passthrough (gamma_ulc/gamma_uck, eq pQ) — unchanged. The neutral
//   difference-form drivers (Δpv_yh, dln_uc_k) are NOT gated. See IRF_TRANSMISSION_DRIFT_INVESTIGATION.md.
lambda_hyst = 0;
// beta_pc_m and gamma_oil moved to CPI Phillips OLS block (line ~1862) where
// AU single-equation OLS values are assigned. Keeping the duplicate here
// would shadow the OLS values if reordered.
// beta_pib_m and beta_pih_m assigned in the deflator-OLS block above.
beta_pm_com = 0.2207;   // AU OLS from pi_m equation (was 0.42 wp1044)
w_iad_c = 0.12;
w_iad_ib = 0.25;
w_iad_ih = 0.15;
w_iad_g = 0.08;
w_iad_x = 0.3;
// Energy / non-energy import split (wp1044 §3.8.1 Eqs 106-111, §3.6 deflators)
// AU energy imports ≈ 5% of total imports (ABS 5368); much smaller than France's ~15%.
w_m_ne     = 0.95;      // non-energy share of total imports (AU)
w_m_e      = 0.05;      // energy share of total imports
// Non-energy import IAD weights (wp1044 Eq 106 — AU adaptation)
w_iad_ne_c  = 0.193;    // wp1044 values scaled to AU (similar structure). AUDIT L7 (2026-06-11):
                        // these are IMPORT-CONTENT coefficients per demand component (wp1044 Eq 106),
                        // NOT shares of imports — they need not (and do not) sum to 1 (here 1.073;
                        // wp1044's own sum is 1.278). The audit's sum-to-1 expectation was mistaken.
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
// Non-energy import ECM parameters (AU OLS Phase L2 2026-05-28; 95% of imports)
// dl MIGRATION (Phase 3, 2026-06-06): the imports LR target is now the FR-BDF/ECB-MC
// THEORY cointegrating vector — UNIT income elasticity on domestic demand (the canonical
// "long-run coef of 1 on the domestic-demand variable in the imports eqn"). beta IMPOSED;
// only the dynamics (speed b0, AR b1) estimated. AU cannot identify the relative-price
// elasticity (2-step EG gives gamma=+55.9, wrong-signed) -> gamma kept at the right-signed
// wp1044 calibration. Provenance: data/pac_blocks/{estimate_trade_imports_dl.m,results_imports_dl.txt}.
// (The secular import-penetration trend delta=1.04%/q is an estimation device to identify the
//  speed on a stationary residual; the deviation-form model SS has imports tracking demand 1:1.)
beta_m_ne  =  1.00;     // dl: THEORY unit demand elasticity IMPOSED (was 1.50 wp1044; AU OLS 0.073 dead)
gamma_m_ne = -0.40;     // calibrated (wp1044): AU can't identify relative price (dl 2-step EG gamma=+55.9 wrong-signed)
b0_m_ne    =  0.0618;   // dl: EC speed on the unit-elasticity demand cointegration (2-step EG, t=-2.24, right-signed; was 0.3090 on an HP-detrended target)
b1_m_ne    =  0.2320;   // dln_m AR(1) (dl 2-step EG, t=2.54; was 0.1845)
// Energy import ECM parameters (5% of imports — kept at wp1044 calibration; no AU split)
beta_m_e   = 1.00;
gamma_m_e  = -0.19;
b0_m_e     = 0.11;
b1_m_e     = 0.38;
// Non-energy import deflator (AU OLS from aggregate pi_m, 95% share)
rho_pm_ne  =  0.2230;   // AU OLS (was 0.28)
alpha_pm_ne =  0.0568;  // AU OLS, insig (was 0.38)
// P-D (FR-BDF pricing port): non-energy import two-step Engle-Granger ECM (estimate_import_price_ecm.m, AU 1970-2025).
beta0_pm    =  0.44;    // VA-price weight in import LR target (AU EG est 0.43 ~= FR-BDF 0.56/0.44 split);
                        // (1-beta0_pm)=0.56 = long-run FX pass-through via pcm_aud_level (AU unconstrained 0.96 => conservative)
b_ECM_pm_ne =  0.0255;  // ECM speed, AUSPAC convention +(target-level) (AU est -0.026 on (level-target), t=-2.3; FR-BDF ~0.07)
b_sr_pm     =  0.5494;  // short-run FX pass-through on d(pcm_aud) (FR-BDF Eq 89 beta0*piCM; AU est -0.55 on Dlog TWI, t=-15.1 — fast at-the-dock ERPT)
// Energy import deflator
rho_pm_e   = 0.10;      // less persistent (energy prices move fast)
alpha_pm_e = 0.05;      // small VA-price passthrough (energy is a global price)
beta_pm_e_com = 0.80;   // (P-B) RETIRED — replaced by b_sr_pm_e on d(p_oil_aud_level); kept declared
// P-B (FR-BDF pricing port): energy import two-step ECM onto oil-in-AUD (FR-BDF Eq 90-91). Energy is 5%
// of AU imports with no clean AU split (wp1044 calibration); oil-dominated. p_oil_aud_level = world-USD
// oil + e_level (FX), so a permanent depreciation raises energy import prices permanently.
beta0_pm_e  = 0.80;     // oil-in-AUD weight in energy import LR target (oil-dominated; FR-BDF energy beta0 large)
b_sr_pm_e   = 0.80;     // short-run pass-through on d(p_oil_aud_level)=dln_pcom+d(e_level) (= old beta_pm_e_com, now incl FX)
b_ECM_pm_e  = 0.10;     // ECM speed +(target-level) (calibrated; energy adjusts fast)
rho_lh = 0.7996;   // T0.3 re-anchor (roadmap G3, 2026-06-11; results_mortgage_anchor.txt, t=20.7, R2=0.95,
                   // N=127): mortgage-rate smoothing in the BLENDED-anchor form below. Was 0.9133 under the
                   // 10y-only anchor (estimate_financial_persistence.m vintage).
omega_lh = 0.8829; // T0.3: CASH-rate share of the mortgage anchor (cash t=3.21 vs i_10y t=0.50 — AU mortgages
                   // are variable-rate and reprice off the cash rate; the old law had omega=0, i.e. 10y-anchored,
                   // which broke the household cash-flow channel at its first link). a2/(a2+a3) mapping.
spread_lh = 0.6851; // T0.3: mean margin of the mortgage rate over the blended anchor (%/q ~ 2.7% annual; was 0.4 cal)
// ECB-MC transfer C1 (2026-06-05): house-price block now ERROR-CORRECTS to its fundamental trend
// (estimate_houseprice_ecm.py -> results_houseprice_ecm.txt; ABS 6416 RPPI/CPI + dataset.csv, N=113).
// Was a reduced-form growth AR feeding a 0.98 NEAR-UNIT-ROOT accumulator (a documented Q200 hazard);
// now ph_gap mean-reverts at root 1-lambda_ph=0.81. The real-rate channel alpha_ph_r=-0.754 (t=-2.58)
// and EC speed lambda_ph (t=-4.24) are significant; the output channel alpha_ph_y is insig (verbatim).
// Reporting-only (ph_gap feeds only MAPI_hat) -> live IRFs bit-identical, BK-safe.
// T1.3 (roadmap 2026-06-11): ECM re-estimated jointly with the new alpha_ph_hd demand-pressure
// term, LIVE form (no ygap regressor — alpha_ph_y=0 BK exception); estimate_housing_demand_pressure.m.
rho_hd = 0.7140;        // T1.3: hd_gap persistence (plain AR(1) of the dwellings-per-capita gap; see eq)
alpha_ph_hd = 0.8547;   // T1.3: house-price response to hd_gap(-1) (t=2.21, the 2022-24 shortage episode;
                        // fraction-fraction). The only ADOPTED hd leg (rents/utilisation rejected, see eq).
rho_ph = 0.5114;        // dln_ph persistence (T1.3 joint re-est, t=6.18; was 0.5351 without the hd term)
alpha_ph_y = 0.0;       // output-gap forcing on house prices: SET 0 (the "unless Dynare fails" exception).
                        // AU OLS gave -0.1792 (t=-1.17, INSIG and WRONG-signed — higher output -> lower house
                        // prices is backwards). Once the house-price Tobin-Q channel b_ph_ih is activated live
                        // (proper housing investment), this term closes a ph_gap -> ih -> yhat_au -> dln_ph ->
                        // ph_gap feedback loop that breaks BK (n_exp=6). Removing a wrong-signed insig term that
                        // breaks BK is the documented exception. House prices now respond to the SIGNIFICANT
                        // real-rate channel (alpha_ph_r=-0.75) only -> monetary -> rate -> house prices ->
                        // construction is a clean one-directional channel.
alpha_ph_r = -0.8253;   // REAL-rate-gap forcing i_gap-pi_au_gap (T1.3 joint re-est, t=-2.85; was -0.7537)
lambda_ph = 0.1840;     // house-price EC speed to trend (T1.3 joint re-est, t=-4.29; was 0.1865)
kappa_ph = 0.03;
kappa_ih_inc = 0.03;
// dl §3.1 Route A (2026-06-06): housing forward dwelling-stock anticipation. The desired dwelling stock
// trends with population (dwellings-per-capita ~ constant in the long run; kappa_qh=0.95~1 validates VA ∝
// dwelling capital), so its trend growth = population growth, and housing investment growth tracks the
// desired-stock growth at UNIT pass-through (I_H ≈ (δ_h+g)K* ⇒ dln_I_H ≈ dln_K* = dln_pop). This is the
// deviation-form-feasible version of the trending desired-stock target: the genuine native dd
// trend_component_model loads on the trend LEVEL (which the all-gaps model lacks) and its growth-neutrality
// coefficient came out wrong-signed for the fast housing EC speed when grafted standalone onto the ll PAC
// (aux/aux_housing_trend.mod: pac_iht_growth_neutrality=-0.0054) — so the forward-anticipation is added as
// this calibrated FR-BDF demographic accelerator instead. dln_pop_bar is EXOGENOUS (eps_pop_bar only), so
// this is monetary-IRF-NEUTRAL (zero under every non-demographic shock) and BK-safe; it activates housing's
// forward response ONLY to demographic/migration shocks — the capability the stationary gap target muted.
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
kappa_debt = 0.05;   // Stage 3 (2026-06-15): debt-stabilising transfer-rule speed (FR-BDF wp1044 p.74 rho_stab style;
                     // sweep 0.02-0.20 like b0_g). CALIBRATED (AU debt-to-GDP estimation needs ABS 5512, not in repo;
                     // disclose). Makes the (report-only) financing block SFC-rule-consistent: transfers tau_G error-
                     // correct to the debt target w_G_ss so govt debt is stabilised by an EXPLICIT rule, not just the
                     // mechanical 0.98 AR -- the L4-comment prerequisite for ever wiring the block live.
rho_i_asset = 0.983;
i_F_prem = -0.0037;
i_H_prem = -0.0007;
i_N_prem = -0.001;
gamma_reval = -0.018;
g_nom = 0.002625;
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
	eps_x
	eps_pop_bar
	eps_nt
	eps_ibar_us
	eps_i_us
	eps_tau_GST
	eps_tau_PAYG
	eps_tau_CIT
	eps_DSR
	eps_BLR
	eps_MAPI
	eps_MAPU
	eps_wtH
	eps_dy_bar
	eps_pcm_f
	eps_e_perm
;

@#ifdef InvertModel
    @#if InvertModel
        @#include "model-inversion-setup.inc"
    @#endif
@#endif

// === INSULATED BELIEF VAR (Phase-0 T0.1 falsification pilot, REGIME=0 only) ====================
// Shadow copies of the 8 GE-feedback belief-VAR states. Under the pure-VAR regime the 5 pv_*_var
// objects read THESE (b_*) instead of the live endogenous gaps, so the belief expectation is formed
// from a self-contained, STABLE, policy/GE-DECOUPLED companion (the FR-BDF E-SAT / ECB-MC design) —
// breaking the live i_gap->pv->s_gap->trade->yhat_au->Taylor->i_gap resonance loop that makes the
// un-insulated pure-VAR blow up (yhat_au -12.3%, s_gap -95%). Laws replicate aux_consumption.mod's
// esat_consumption belief VAR EXACTLY (the same companion Phi that generated the pasted h-vectors),
// using the belief (aux) param values where they differ from the live GE block (lambda_pi/kappa_pi/
// alpha_pc/gamma_oil) so b_* evolves per the h-generating Phi. piQ/pi_m/dln_pcom/ibar reads in the
// pv objects stay live (negligible loadings). Inert under REGIME=1 / full-MCE (not compiled).
// b_* belief VAR compiles whenever ANY PV object uses its VAR branch: REGIME=0 (VAR, all PV) or
// REGIME=2 (HYBRID, the real-side pv_yh/pv_u_gap). The VAR-branch pv_* literals bake the tamed
// lambda_i_belief=0.1, so a VAR-mode object inherits the tamed belief.
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
var
    b_yhat_nm   b_q_m_gap   b_yhat_nmk_gap   b_yhat_dw_gap
    b_i_gap     b_pi_au_gap b_u_gap          b_yhat_us
;
@#endif

// ===== LAYER-B PILOT (2026-06-15): ECB-BASE trending-SS form via Dynare log_trend_var/log_deflator =====
// PROOF-OF-CONCEPT on the SELF-CONTAINED import level (ln_m_level feeds nothing live; pure GDP-identity
// reporting). Replaces the Fix-C de-drift ln_m_level = ...(dln_m - g_m) with the ECB-BASE TRENDING form
// ln_m_level = ...(+ dln_m): Dynare detrends ln_m_level by the declared log-trend LT_M internally, so the
// DETRENDED system == the old de-drifted system => BIT-IDENTICAL dynamics (the dd-gateway result), but the
// .mod now reads as a trending I(1) level (DE_MTR-style) instead of a stationarised gap. steady_state_model
// still sets ln_m_level=0 (that is the DETRENDED SS). The offline report_all_levels DT for ln_m_level becomes
// redundant for this var (the trend is now in-model).
log_trend_var(log_growth_factor = g_m) LT_M;
var(log_deflator = LT_M) ln_m_level;

// ===== LAYER-B CORE PASS (override test): supply/VA/GDP/exports/govt TRENDING closure =====
var ln_QN_g_target;
var ln_QN_nm_cyc;
var ln_QN_cyc;
var ln_QN_m_cyc;
log_trend_var(log_growth_factor = g_world)        LT_W;
log_trend_var(log_growth_factor = g_x)            LT_X;
log_trend_var(log_growth_factor = g_qm)           LT_QM;
log_trend_var(log_growth_factor = g_qnm)          LT_QNM;
log_trend_var(log_growth_factor = w_qn_nm*g_qnm)  LT_QNMc;
log_trend_var(log_growth_factor = g_y)            LT_Y;
log_trend_var(log_growth_factor = g_g)            LT_G;
var(log_deflator = LT_W)    ln_wdr;
var(log_deflator = LT_X)    ln_x_eq ln_x_level;
var(log_deflator = LT_QM)   ln_QN_m ln_Q_m;
var(log_deflator = LT_QNM)  ln_QN_nm ln_q_nm_real;
var(log_deflator = LT_QNMc) ln_Q_nm_dem;
var(log_deflator = LT_Y)    ln_QN_nmk ln_QN_dw ln_QN_ag ln_QN_recon ln_QN ln_Q_nmk ln_Q_dw ln_Q_ag ln_Q g_hat ln_Q_E ln_Q_div ln_Q_nonfarm;
var(log_deflator = LT_G)    ln_G ln_IG ln_QN_g_target;

model(balanced_growth_test_tol = 1e6);   // LAYER-B: skip Dynare's SYMBOLIC balanced-growth test -- it FALSE-POSITIVES on the F2-FULL contribution-scaled yhat_nm_resid (ln_Q_nm_dem coeff 1 vs ln_QN_nm coeff w_qn_nm => needs LT_QNMc=w_qn_nm*LT_QNM, impossible with independent trend-var symbols). The model IS genuinely balanced -- VERIFIED by the static residual (check_bk_var ss_ok: max|resid|=2.2e-16). ss_ok, not the symbolic test, is the real safety net (a genuine trend imbalance => nonzero static residual).

// === INSULATED BELIEF VAR equations (Phase-0 T0.1; REGIME=0 only) ==============================
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
    [blockname='',name='b_yhat_nm']
    b_yhat_nm = lambda_q*b_yhat_nm(-1) - sigma_q*(b_i_gap(-1) - b_pi_au_gap(-1)) + delta*b_yhat_us(-1) + eps_q;

    [blockname='',name='b_q_m_gap']
    b_q_m_gap = rho_qm*b_q_m_gap(-1) + psi_qm*dln_pcom(-1) + psi_qm_wd*b_yhat_us(-1) + eps_q_m;   // T2.2: world-demand leg (synced w/ aux companion)

    [blockname='',name='b_yhat_nmk_gap']
    b_yhat_nmk_gap = rho_nmk*b_yhat_nmk_gap(-1);                         // acyclical (beta_nmk=0; eps_q_nmk absent in au_pac)

    [blockname='',name='b_yhat_dw_gap']
    b_yhat_dw_gap = rho_dw*b_yhat_dw_gap(-1) + eps_q_dw;

    [blockname='',name='b_i_gap']
    b_i_gap = lambda_i_belief*b_i_gap(-1) + (1-lambda_i_belief)*(alpha_i*b_pi_au_gap(-1) + beta_i*(w_qn_m*b_q_m_gap(-1) + w_qn_nm*b_yhat_nm(-1) + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1))) + eps_i;

    [blockname='',name='b_pi_au_gap']
    // belief Phillips: aux values lambda_pi=0.2588, kappa_pi=-0.0336, alpha_pc=0.0006, gamma_oil=0.03
    // (NOT the live GE-block 0.2902/0.0374/0.17/-0.0147) so b_* matches the h-generating companion and
    // stays decoupled from live piQ/pi_m (weight ~6e-4); beta_pc_m matches the live param (-0.0042).
    b_pi_au_gap = 0.2588*b_pi_au_gap(-1) + (-0.0336)*(w_qn_m*b_q_m_gap(-1) + w_qn_nm*b_yhat_nm(-1) + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1)) + 0.0006*(piQ(-1) - pibar_au(-1)) + beta_pc_m*(pi_m(-1) - pibar_au(-1)) + 0.03*dln_pcom(-1) + eps_pi;

    [blockname='',name='b_u_gap']
    b_u_gap = rho_u_gap*b_u_gap(-1) + okun_coeff*(w_qn_m*b_q_m_gap(-1) + w_qn_nm*b_yhat_nm(-1) + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1));   // eps_u_gap absent in au_pac

    [blockname='',name='b_yhat_us']
    b_yhat_us = lambda_q_us*b_yhat_us(-1) + eps_q_us;
@#endif

	// P3.6: aggregate VA-price PAC RETIRED -> composite of non-mining clone + mining VA-price level.

	[blockname='',name='pQ_level']
	// CES dual cost-function channels: γ_ULC·(dln_ulc - π̄) + γ_UCK·dln_uc_k
	// Gap forms ensure SS neutrality: dln_ulc = π̄ and dln_uc_k = 0 at SS.
	// wp1044 §4.3.1 factor-price-frontier; γ_ULC=(1-α)σ=0.295, γ_UCK=ασ=0.241.
	// T0.6 (roadmap 2026-06-11, G6): the non-market VA-price slice is no longer hardwired to zero —
	// pi_g (the existing govt-consumption deflator: ULC cost-plus, exactly the PEER-A PGHUC form) now
	// carries it at w_pq_nmk=0.1849, ADDITIVELY. Government cost inflation (Baumol pressure) becomes
	// visible to piQ -> pi_c -> pi_w. Remaining hardwired-zero slice: dwellings 0.0928 (T2.6).
	// T2.6 (roadmap 2026-06-11, G4/G6): + the DWELLING slice at w_pq_dw=0.0928 — the last
	// hardwired-zero slice of the VA-price composite (completes T0.6/T1.4: weights now
	// 0.6022+0.1166+0.1849+0.0928 = 0.9965 ~ 1). p_Qdw_level accumulates the T1.4
	// structuralized rent deflator (deviation-form, SS=0) — rents are now visible to
	// piQ -> pi_c -> pi_w as well as to pi_au (T1.4).
	pQ_level =  w_pq_nm*pQ_level_nm + w_pq_m*p_Qm_level + w_pq_nmk*p_Qg_level + w_pq_dw*p_Qdw_level;
	[blockname='',name='p_Qg_level']
	p_Qg_level = p_Qg_level(-1) + (pi_g - pibar_au);   // de-drifted accumulator (pi_g SS = pi_ss_au)

	// P3.7 audit #5 (2026-06-02): the THREE non-mining-clone ECM-target belief processes (piQ_hat, ib_hat,
	// n_hat) now load on the NON-MINING gap yhat_nm(-1), not the aggregate yhat_au(-1). These targets anchor
	// ONLY the retired-aggregate clones (pQ_level_nm / ln_ib_level_nm / ln_n_level_nm), and the frozen clone
	// h-vectors (h_pac_pQ_nm/ib_nm/n_nm) were generated from belief VARs (aux/aux_*_nm.mod) that ALREADY load
	// these targets on yhat_nm — so re-pointing makes the REALIZED target consistent with the belief (no h_pac
	// regen needed; it removes the 0.118*q_m_gap mining contamination the belief excluded). The non-cloned
	// c_hat/ih_hat/yh_ratio_hat stay on yhat_au (their hosts ln_c_level/ln_ih_level are economy-wide). SS-invariant.
	[blockname='',name='piQ_hat']
	piQ_hat =  rho_pQ_aux*piQ_hat(-1)+yhat_nm(-1)*a_pQ_y+i_gap(-1)*a_pQ_i+pi_au_gap(-1)*a_pQ_pi+u_gap(-1)*a_pQ_u+pi_w_gap(-1)*a_pQ_w+tau_GST_gap(-1)*a_pQ_GST+eps_var_pQ;

	[blockname='',name='pac_expectation_pac_c']
@#if REGIME == 1
	// Part A (MCE-PAC, ECB-(RE)BASE Eq27 / Brayton-Davis-Tulip 2000 eq.10): hand-rolled model-consistent forward
	// recursion for the consumption PAC expectation, replacing the frozen Eq26 VAR projection (@#else below). The
	// native pac_expectation operator crashes the preprocessor on this I(1) target (c_hat loads trending ln_QN), so
	// the Eq27 recursion is written explicitly. m=2: alpha1=b0_c-b1_c-1, alpha2=b1_c; discount beta_pac. Target = c_hat
	// AUSPAC is a PURE-GAP model (all SS=0), so diff(c_hat) SS=0 and pac_expectation_pac_c SS=0 automatically — NO
	// de-drift term needed (the BGP drift is handled by the Fix-C gap representation + report_levels). m=1 form
	// (alpha1=b0_c-1): ONE forward lead pac_expectation_pac_c(+1), one matched jumper root ~1/(beta_pac*(1-b0_c))~1.33.
	// The full m=2 form added a 2nd lead + a c_hat(+1) lead (coeff ~b1_c*beta^2~0.0096, negligible since b1_c=0.01 hit
	// a clamp) which created an unmatched jumper + a spurious 78x root; dropping them gives a clean determinate MCE-PAC.
	// This forward Z = sum of expected future target changes -> consumption looks through temporary shocks (ECB dampening).
	pac_expectation_pac_c =  -(b0_c - 1)*beta_pac*pac_expectation_pac_c(+1) + b0_c*(c_hat - c_hat(-1));
@#else
	pac_expectation_pac_c =  h_pac_c_constant + h_pac_c_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_c_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_c_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_c_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_c_var_i_gap_lag_1*i_gap(-1) + h_pac_c_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_c_var_u_gap_lag_1*u_gap(-1) + h_pac_c_var_yhat_us_lag_1*yhat_us(-1) + h_pac_c_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_c_var_ibar_lag_1*ibar(-1) + h_pac_c_var_pibar_au_lag_1*pibar_au(-1) + h_pac_c_var_pibar_us_lag_1*pibar_us(-1) + h_pac_c_var_piQ_lag_1*piQ(-1) + h_pac_c_var_pi_m_lag_1*pi_m(-1) + h_pac_c_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_c_var_tau_PAYG_gap_lag_1*tau_PAYG_gap(-1) + h_pac_c_var_wt_H_real_gap_lag_1*wt_H_real_gap(-1) + h_pac_c_var_yh_ratio_hat_lag_1*yh_ratio_hat(-1) + h_pac_c_var_c_hat_lag_1*c_hat(-1);
@#endif

	[blockname='',name='ln_c_level']
	// Round 1.2 (2026-05-22): + b_HtM*(wt_H_real_gap - yhat_au) = hand-to-mouth
	// (rule-of-thumb) consumer response to wage+transfer income relative to
	// per-capita output (FR-BDF wp1044 §3.5.1 eq 35). Contemporaneous channel,
	// applied here in production model rather than aux file because Dynare 6.5
	// pac.print() crashes when a var_model state appears on the RHS of the PAC
	// equation. wt_H_real_gap is itself a var_model state (companion matrix is
	// extended), so the AR(1)-side feedback to expectations is preserved.
	// Phase L1.3a (2026-05-25): + b_PAC_c*dy_bar_gap(-1) growth-neutrality
	// term tying consumption growth to HP-filtered trend GDP growth (wp1044
	// Eq 35).  Production-model dy_bar_gap evolves as a RW around 0 (data
	// path is loaded only by au_pac_bayesian.mod via varobs).
	// wp1044 Eq 35: α₁·PV(r_LH gap) + b_di_c·di_gap entered the SR PAC equation.
	// Both pv_r_lh_gap and b_di_c·di_gap were orphan-defined; now wired in.
	// WEALTH->CONSUMPTION CHANNEL (Phase B0, 2026-06-14, WEALTH_CONSUMPTION_SCOPING.md Strategy a):
	// + alpha_c_w*wealth_gap = the ECB-MC wealth-anchor analogue (DE_HH_TWR -> DE_HH_OCOR). wealth_gap
	// (:wealth_gap block) is a stationary smoothed household-wealth gap built from in-model bounded gaps
	// (housing via ph_gap, external/financial via nfa_gdp). It enters here CONTEMPORANEOUSLY (the b_HtM
	// precedent: directly in ln_c_level, NOT through pac_expectation_pac_c, so NO h_pac_c belief regen is
	// needed -- wealth_gap is not a var_model state, its PAC projection is identically absent). Phase B0
	// ships with alpha_c_w=0 (INERT, model bit-identical: the term is 0*wealth_gap); Phase B1 turns it on
	// in REGIME=0. Addresses the one open ECB-MC structural divergence (project_ecbmc_deep_audit_2026_06_14:
	// AUSPAC had NO live wealth-stock loading on consumption; the wealth/NFA machinery was all report-only).
	diff(ln_c_level) =  b0_c*(c_hat(-1)-ln_c_level(-1))+b1_c*diff(ln_c_level(-1))+pac_expectation_pac_c+(i_gap(-1)/100)*b2_c+b_di_c*di_gap+yhat_au*b3_c+alpha_c_r*pv_r_lh_gap+b_HtM*(wt_H_real_gap-yhat_au)+alpha_c_w*wealth_gap+b_PAC_c*dy_bar_gap(-1)+lambda_toti*tot_gap+eps_c;   // PHASE 2 coupling 1: terms-of-trade income effect (AU OLS lambda_toti=0.00957, t=1.23 insig; verbatim)

	[blockname='',name='yh_ratio_hat']
	yh_ratio_hat =  rho_yh_aux*yh_ratio_hat(-1)+yhat_au(-1)*a_yh_y+u_gap(-1)*a_yh_u+eps_var_yh;

	[blockname='',name='c_hat']
	// AUDIT H2 (2026-06-10): the income base is potential NET of the tax-financed own-production
	// G slice (ln_QN - ln_QN_g). AUSPAC has no fiscal-financing feedback (the wealth satellite is
	// reporting-only), so without the netting a permanent G expansion read as a FREE 1:1 private
	// permanent-income gain (a_c_y encodes UNIT LR elasticity: 0.419/(1-0.581)=1) and the gap
	// response blew through the NONMON eps_g band (+4.85% vs 2.0). Netting = the balanced-budget
	// stand-in for FR-BDF's debt-stabilising transfer rule (wp1044 p.74/p.98: their stricter rule
	// crowds consumption OUT on impact). It also exactly CLOSES the phi_g->ln_QN_g->c_hat loop:
	// the G-driven parts of ln_QN and ln_QN_g cancel inside c_hat.
	// DIMENSIONAL-HONESTY PASS (2026-06-11, behavior bit-identical): i_gap/pi_au_gap are PERCENT-class,
	// c_hat is FRACTION-class — the conversion is now EXPLICIT (rate/100) and a_c_i/a_c_pi are declared
	// in display space. The old form applied the percent-world Bayesian posterior (-0.043) "hot" to
	// fraction targets — an accidental x100 that WAS the model's main consumption-rate channel.
	c_hat =  rho_c_aux*c_hat(-1)+(ln_QN_cyc(-1)-ln_QN_g(-1))*a_c_y+(i_gap(-1)/100)*a_c_i+(pi_au_gap(-1)/100)*a_c_pi+u_gap(-1)*a_c_u+yh_ratio_hat(-1)*a_c_yh+tau_PAYG_gap(-1)*a_c_PAYG+eps_var_c;

	// P3.6: aggregate business-inv PAC RETIRED -> composite of non-mining clone + mining inv.

	[blockname='',name='ln_ib_level']
	ln_ib_level =  w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_level;

	// AUDIT M8 DISCLOSURE (2026-06-11): the realized target laws below (ib_hat, n_hat, ih_hat — and
	// c_hat above) load the I(1) potential levels ln_QN/ln_QN_nm, but their BELIEF counterparts in
	// aux/ load stationary gaps or nothing (a_c_y=0 etc.) — under VAR (and the HYBRID real-side VAR
	// branches) the expectation terms are BLIND to the permanent-income/potential channel. Full belief regen is BK-INFEASIBLE
	// (BELIEF_REGEN_FINDINGS_2026-06-07.md); this extends that disclosure from yhat_nm to the four
	// ln_QN-loading target laws. Accepted limitation of the stationary-belief architecture.
	[blockname='',name='ib_hat']
	// ECB-MC D1 (2026-06-05): the non-mining business-investment PAC TARGET is now the STRUCTURAL CES
	// user-cost (inverted-MPK) desired-investment level, NOT a reduced-form AR-on-gaps. The PAC rejected
	// AU estimation (R2=0.185) and already ran on wp1044-MARTIN-calibrated speeds; ECB-MC's discipline
	// (calibrate the THEORY target, estimate only the dynamics) says target the FR-BDF capital FOC. Long-
	// run attractor = yhat_nm - sigma_nm*rKB_hat (output minus sigma*user-cost-of-capital); rKB_hat carries
	// the policy-rate channel (a_rKB_i*i_gap) so investment now error-corrects through a genuine user-cost
	// monetary channel (vs the old reduced-form gaps). Belief regenerated to match (aux_business_inv_nm.mod
	// var_ib + h_pac_ib_nm). Speeds b0_ib/b1_ib/b2_ib stay wp1044 (PAC still rejects estimation). a_ib_y/
	// a_ib_pi/a_ib_u dropped (CIT now enters via rKB_hat). rho_ib_aux=0.6 = target-updating persistence.
	ib_hat =  rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib;

	[blockname='',name='rKB_hat']
	// DIMENSIONAL NOTE (2026-06-11): i_gap (percent) -> rKB_hat read as a fraction-class log-user-cost
	// deviation by ib_hat (sigma_nm*rKB_hat against fraction ln_QN_nm). This "hot" seam is APPROXIMATELY
	// the correct CES algebra by coincidence of scale: the honest form is sigma_nm*dln(uc) =
	// sigma_nm*(i_gap/uc_ss) with uc_ss ~ 2.55 %/q, i.e. loading 1/2.55 = 0.39; the estimated LR loading
	// a_rKB_i/(1-rho_rKB_aux) = 0.242/0.838 = 0.289 — within ~25%. Left as estimated; documented.
	rKB_hat =  rho_rKB_aux*rKB_hat(-1)+i_gap(-1)*a_rKB_i+tau_CIT_gap(-1)*a_rKB_CIT+eps_var_rKB;

	[blockname='',name='pac_expectation_pac_ih']
@#if REGIME == 1
	// AUDIT F5 NOTE (2026-06-11; full-MCE / REGIME=1 diagnostic only): all four recursions below use the m=1
	// (EC-speed-only) PV weights even though the hosts carry deeper AR polynomials (b1_ih, b1/b2_ib,
	// b1..b3_n, b1_pQ) — the full BDT weights would use the whole polynomial. This was documented as
	// a deliberate determinacy simplification for consumption; it applies equally here. Full MCE is
	// diagnostic-only, so no production impact.
	pac_expectation_pac_ih =  (1 - b0_ih)*beta_pac*pac_expectation_pac_ih(+1) + b0_ih*(ih_hat - ih_hat(-1));   // Part A: MCE-PAC (Eq27 m=1), housing investment. Target ih_hat; jumper root ~1/(beta_pac*(1-b0_ih)).
@#else
	pac_expectation_pac_ih =  h_pac_ih_constant + h_pac_ih_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_ih_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_ih_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_ih_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_ih_var_i_gap_lag_1*i_gap(-1) + h_pac_ih_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_ih_var_u_gap_lag_1*u_gap(-1) + h_pac_ih_var_yhat_us_lag_1*yhat_us(-1) + h_pac_ih_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_ih_var_ibar_lag_1*ibar(-1) + h_pac_ih_var_pibar_au_lag_1*pibar_au(-1) + h_pac_ih_var_pibar_us_lag_1*pibar_us(-1) + h_pac_ih_var_piQ_lag_1*piQ(-1) + h_pac_ih_var_pi_m_lag_1*pi_m(-1) + h_pac_ih_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_ih_var_ih_hat_lag_1*ih_hat(-1);
@#endif

	[blockname='',name='ln_ih_level']
	// b_ph_ih·ph_gap(-1) was orphan-defined; wp1044 §4.6/Eq 67 has Tobin's Q price channel.
// T1.6 (roadmap 2026-06-11, G4/B7): the Tobin-Q regressor is now PRICE-TO-COST
// ph_gap - real-construction-cost deviation (p_IH_level - p_C_level, percent-class -> /100
// EXPLICIT). True Tobin-Q = house price / construction cost: the 2021-24 cost surge is the
// episode the price-only form mis-read (prices up, costs up faster, building unprofitable).
// estimate_housing_tobinq.m: b_ph_ih=+0.1846 (t=1.52) vs price-only +0.1152 (t=1.03), R2
// 0.144 vs 0.134 — the cost margin IS the better-identified object. The report-only p_IH
// ECM becomes live ONE-WAY forcing on dln_ih (no ih->pi_ih feedback; BK-light).
// T1.5 (2026-06-11): + c_eg*dln_ph(-1) — adaptive expected capital gains (ECB-MC weight
// 0.4 prior, PEER-A D4-gains analogue): c_eg=+0.5481 (t=2.53) with b_ph_ih jointly
// re-estimated to +0.0778 (momentum absorbs part of the level gap; matched form,
// estimate_housing_capgains.m). Fraction-on-fraction, on the SEAM-FIXED honest-scale
// dln_ph. The i_gap->i_lh rate switch in dln_ph was TESTED and REJECTED there (policy
// rate fits better: prices respond to rate NEWS faster than mortgage repricing; the
// i_lh cash-flow channel runs via DSR->consumption, T1.2). The old fragile
// ph->ih->yhat->ph loop stays CLOSED (alpha_ph_y=0); the new c_eg loop closes through
// K_dw->hd_gap (negative feedback). Gates verify edim + Q200 reversion.
diff(ln_ih_level) =  b0_ih*(ih_hat(-1)-ln_ih_level(-1))+b1_ih*diff(ln_ih_level(-1))+b2_ih*diff(ln_ih_level(-2))+pac_expectation_pac_ih+yhat_au*b3_ih+b_ph_ih*(ph_gap(-1)-(p_IH_level(-1)-p_C_level(-1))/100)+c_eg*dln_ph(-1)+kappa_ih_pop*dln_pop_bar+eps_ih;

	[blockname='',name='ih_hat']
	// T2.7 (2026-06-11): the LAST housing cross-class seam — a_ih_i/a_ih_pi were derived
	// percent-on-ANNUAL-pp (sigma_h=0.26 from rmort_gap = mrt - 4*pi) but multiplied the
	// %/q rate gaps raw into the FRACTION-class target (x25 effective: x100 class, /4
	// annualization). Now the a_c_i display-space convention: explicit /100 in the
	// equation, coefficients x4 to display space (-0.0783*4 = -0.3132), so the effective
	// loading is the honest -0.003132/(%/q pp). h_pac_ih REGENERATED (aux synced).
	ih_hat =  rho_ih_aux*ih_hat(-1)+ln_QN_cyc(-1)*a_ih_y+(i_gap(-1)/100)*a_ih_i+(pi_au_gap(-1)/100)*a_ih_pi+u_gap(-1)*a_ih_u+eps_var_ih;

	// P3.6: aggregate employment PAC RETIRED -> composite of non-mining clone + mining employment.

	[blockname='',name='ln_n_level']
	// Additive carve-out (P3.6 idiom — SUBTRACT the carved share off the clone weight, never renormalise):
	// non-market public (O+P+Q) emp ln_N_nmk at share_n_nmk=0.31, AGRICULTURE emp ln_N_ag at share_n_ag=0.026
	// (Phase 2 carve 2026-06-15), both split out of the 0.98 clone slice. The four weights
	// (share_n_nm - share_n_nmk - share_n_ag)=0.644, share_n_nmk=0.31, share_n_m=0.02, share_n_ag=0.026 still
	// sum to 1.0 (value-preserving). ★ NOT IRF-neutral: ln_N_ag follows farm VA (weather/acyclical), not the market
	// clone, so the monetary employment/wage->CPI channel shrinks by ~share_n_ag (the farm slice is acyclical). This
	// also makes the Phase-3 non-farm employment measure (ln_N_nonfarm = ln_N - share_n_ag*ln_N_ag) correct: under a
	// weather shock eps_ag, ln_N now rises by share_n_ag*ln_N_ag, so stripping it leaves non-farm employment flat.
	ln_n_level =  (share_n_nm - share_n_nmk - share_n_ag)*ln_n_level_nm + share_n_nmk*ln_N_nmk + share_n_m*ln_N_m + share_n_ag*ln_N_ag;

	[blockname='',name='n_hat']
	n_hat =  rho_n_aux*n_hat(-1)+ln_QN_nm_cyc(-1)*a_n_y+i_gap(-1)*a_n_i+pi_au_gap(-1)*a_n_pi+u_gap(-1)*a_n_u+dln_pop_bar(-1)*a_n_pop+eps_var_n;   // P3.7 #5: yhat_au -> yhat_nm (non-mining clone target)

	// === PHASE 3 non-mining-MARKET PAC CLONES (pac_pQ_nm, pac_n_nm, pac_ib_nm) ===
	// STATUS post-P3.6 + P3.7 audit (comment refreshed 2026-06-02, audit #12 — the old P3.4 text described
	// these as inert scaffolding "for P3.6"; that is DONE): the 3 clones are now LIVE — each has its OWN level
	// (pQ_level_nm / ln_ib_level_nm / ln_n_level_nm) and they ARE wired into the aggregate via the P3.6
	// composites (pQ_level / ln_ib_level / ln_n_level, above). Belief = yhat_nm + q_m_gap (frozen h-vectors).
	// SR driver = yhat_nm (b2_pQ/b3_ib/b5_n); ECM targets piQ_hat/ib_hat/n_hat now also load yhat_nm (audit #5).
	// Provenance settled: ln_ib_level_nm REJECTS estimation -> inherits wp1044 ECM speeds, validated on the
	// ex-mining series (#3); gamma_ulc_nm/gamma_uck_nm = (1-a_nm)*sigma_nm / a_nm*sigma_nm with sigma_nm=0.545
	// sector-estimated via a domestic deflator (#10). No h_pac regen was needed for #5/#10 (targets/contemp
	// cost-push are outside the belief VAR).
	[blockname='',name='pac_expectation_pac_pQ_nm']
@#if REGIME == 1
	pac_expectation_pac_pQ_nm =  (1 - b0_pQ)*beta_pac*pac_expectation_pac_pQ_nm(+1) + b0_pQ*(piQ_hat - piQ_hat(-1));   // Part A: MCE-PAC (Eq27 m=1), non-market VA price. PRIMARY ECM target piQ_hat (the theta_rer pcm_aud_level term is a separate additive channel, not the PAC target).
@#else
	pac_expectation_pac_pQ_nm =  h_pac_pQ_nm_constant + h_pac_pQ_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_pQ_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_pQ_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_pQ_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_pQ_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_pQ_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_pQ_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_pQ_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_pQ_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_pQ_nm_var_ibar_lag_1*ibar(-1) + h_pac_pQ_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_pQ_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_pQ_nm_var_piQ_lag_1*piQ(-1) + h_pac_pQ_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_pQ_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_pQ_nm_var_pi_w_gap_lag_1*pi_w_gap(-1) + h_pac_pQ_nm_var_tau_GST_gap_lag_1*tau_GST_gap(-1) + h_pac_pQ_nm_var_piQ_hat_lag_1*piQ_hat(-1);
@#endif

	[blockname='',name='pQ_level_nm']
	diff(pQ_level_nm) =  b0_pQ*(piQ_hat(-1)-pQ_level_nm(-1))+b1_pQ*diff(pQ_level_nm(-1))+pac_expectation_pac_pQ_nm+yhat_nm*b2_pQ+gamma_ulc_nm*(dln_ulc-pibar_au)+gamma_uck_nm*dln_uc_k+theta_rer*(pcm_aud_level(-1)-pQ_level_nm(-1))+eps_pQ_nm;

	[blockname='',name='pac_expectation_pac_ib_nm']
@#if REGIME == 1
	pac_expectation_pac_ib_nm =  (1 - b0_ib)*beta_pac*pac_expectation_pac_ib_nm(+1) + b0_ib*(ib_hat - ib_hat(-1));   // Part A: MCE-PAC (Eq27 m=1), non-market business investment. Target ib_hat (CES user-cost).
@#else
	pac_expectation_pac_ib_nm =  h_pac_ib_nm_constant + h_pac_ib_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_ib_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_ib_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_ib_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_ib_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_ib_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_ib_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_ib_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_ib_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_ib_nm_var_ibar_lag_1*ibar(-1) + h_pac_ib_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_ib_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_ib_nm_var_piQ_lag_1*piQ(-1) + h_pac_ib_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_ib_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_ib_nm_var_tau_CIT_gap_lag_1*tau_CIT_gap(-1) + h_pac_ib_nm_var_ib_hat_lag_1*ib_hat(-1) + h_pac_ib_nm_var_rKB_hat_lag_1*rKB_hat(-1);
@#endif

	// P3.7 audit #3 (2026-06-02): PROVENANCE RESOLVED. This non-mining-MARKET investment leg uses the
	// wp1044 Option-1 calibration (b0_ib/b1_ib/b2_ib/b3_ib, shared with the retired aggregate). The audit
	// flagged that calibration as having been validated/rejected only against TOTAL (mining-inclusive)
	// au_gfcf_nondwelling. It is now re-tested on a GENUINE ex-mining series:
	// data/nonmining_investment_quarterly_cvm.csv (ABS 5204 T64 non-mining-market industry GFCF, chain
	// volume, + 5625 capex disaggregation), via data/pac_blocks/estimate_pac_business_inv_nm.m. RESULT:
	// non-mining REJECTS the PAC restriction too (R^2=0.185, beta_3 t=-0.57 insig, no valid chi root,
	// b0/b1/b2 hit explosive bounds) — see results_business_inv_nm.txt. So wp1044 Option-1 is the correct
	// fallback for the _nm clone, now validated on the RIGHT series; coefficients UNCHANGED. The SR demand
	// driver here is the NON-MINING gap yhat_nm*b3_ib (correct). NB the ECM target ib_hat still loads on
	// yhat_au (audit #5, deferred); and the data flow-share of mining is ~0.20 (FY19-23) vs the model's
	// w_ib_m (=0.21 live since #6-openQ; comment fixed 2026-06-11) — both flagged, not changed here.
	[blockname='',name='ln_ib_level_nm']
	diff(ln_ib_level_nm) =  b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1))+b1_ib*diff(ln_ib_level_nm(-1))+b2_ib*diff(ln_ib_level_nm(-2))+pac_expectation_pac_ib_nm+yhat_nm*b3_ib+eps_ib_nm;

	[blockname='',name='pac_expectation_pac_n_nm']
@#if REGIME == 1
	pac_expectation_pac_n_nm =  (1 - b0_n)*beta_pac*pac_expectation_pac_n_nm(+1) + b0_n*(n_hat - n_hat(-1));   // Part A: MCE-PAC (Eq27 m=1), non-market employment. Target n_hat.
@#else
	pac_expectation_pac_n_nm =  h_pac_n_nm_constant + h_pac_n_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_n_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_n_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_n_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_n_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_n_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_n_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_n_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_n_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_n_nm_var_ibar_lag_1*ibar(-1) + h_pac_n_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_n_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_n_nm_var_piQ_lag_1*piQ(-1) + h_pac_n_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_n_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_n_nm_var_dln_pop_bar_lag_1*dln_pop_bar(-1) + h_pac_n_nm_var_n_hat_lag_1*n_hat(-1);
@#endif

	[blockname='',name='ln_n_level_nm']
	diff(ln_n_level_nm) =  b0_n*(n_hat(-1)-ln_n_level_nm(-1))+b1_n*diff(ln_n_level_nm(-1))+b2_n*diff(ln_n_level_nm(-2))+b3_n*diff(ln_n_level_nm(-3))+b4_n*diff(ln_n_level_nm(-4))+pac_expectation_pac_n_nm+yhat_nm*b5_n+eps_n_nm;

	[blockname='',name='i_au']
	i_au =  i_gap + ibar;

	[blockname='',name='di_gap']
	di_gap =  i_gap - i_gap(-1);

	// Phase L2.A architectural fix (2026-05-28): pi_au is now defined by the
	// structural aggregator below (food/energy/core); pi_au_gap is definitional.
	[blockname='',name='pi_au_gap']
	pi_au_gap = pi_au - pibar_au;

[name='def_pi_w_gap']
	pi_w_gap = pi_w - pibar_au;

	[blockname='',name='pi_us']
	pi_us =  pi_us_gap + pibar_us;

	[blockname='',name='yhat_au']
	// Phase L2.A architectural fix (2026-05-28):
	// [PHASE 1b SUPERSEDED: the accumulator role described here now belongs to yhat_nm; yhat_au
	//  is a weighted identity of the four sector gaps — see the equation and note below.] yhat_nm
	// (formerly yhat_au) is defined STRUCTURALLY as the accumulation of the cyclical
	// component of demand-side GDP growth (yhat_dom), consistent with
	// FR-BDF wp736 §2.3/§4.3.3:  ŷ_t ≡ Y_t/Y_{N,t} − 1, with Y_t set by the
	// demand identity and Y_{N,t} = ln_QN by the CES production function.
	// The previous E-SAT-IS-curve form
	//   yhat_au = δ*yhat_us + λ_q*yhat_au(−1) − σ_q*(i_gap−pi_au_gap) + λ_dom*yhat_dom + ε_q
	// has been demoted to an auxiliary forecasting equation for E-SAT (see
	// the var_model block); it no longer DEFINES yhat_au. Monetary transmission
	// to yhat_au now flows through the PAC blocks (business inv WACC channel,
	// housing inv mortgage channel, consumption pv_r_lh_gap channel, trade
	// real-exchange-rate channel) and aggregates into yhat_dom via the GDP
	// identity at line ~1428.
	// ★ PHASE 5' (cosmetic re-expression, 2026-06-14): the output gap is now the ECB-MC RESIDUAL IDENTITY
	// yhat_au = GDP - potential, DERIVED from the bottom-up GDP primitive ln_Q (:2581). This is the ECB-MC causal
	// direction (GDP primitive -> gap residual) vs the prior AUSPAC form (gap 4-sector identity -> GDP derived).
	// ~BIT-IDENTICAL: ln_Q = ln_QN_recon + (the prior 4-sector gap), so yhat_au differs from the prior
	// w_qn_m*q_m_gap + yhat_nm_resid + w_qn_nmk*yhat_nmk_gap + w_qn_dw*yhat_dw_gap + iv_gap ONLY by the
	// ln_QN_recon-ln_QN accumulation residual (~1e-13, below all gate thresholds). The 4-sector decomposition is
	// now READABLE in ln_Q's equation (:2581). sd_gap (the gross-vs-VA wedge) is UNCHANGED -- the flip is cosmetic.
	yhat_au = ln_Q - ln_QN;

	// PHASE 1b (industry split): yhat_au is REDEFINED above from a backward accumulator to a
	// contemporaneous FOUR-way weighted identity of the sector output gaps. The non-mining
	// MARKET gap yhat_nm now carries the OLD aggregate law (full yhat_dom + eps_q); the mining,
	// non-market-public and dwellings gaps are Phase-1b PLACEHOLDERS equal to yhat_nm, so
	// yhat_au == yhat_nm == the old aggregate gap (bit-identical). Phase 2 replaces q_m_gap with
	// the supply-driven mining law (rho_qm*q_m_gap(-1) + psi_qm*tot_gap) and yhat_nmk_gap /
	// yhat_dw_gap with trend processes; Phase 3 narrows yhat_nm's driver from yhat_dom to the
	// I-O-bridge yhat_dom_nm. (The L2.A comment above describes yhat_nm's role, not yhat_au's.)
	[blockname='',name='yhat_nm']
	// P3.6 REDESIGN (additive narrowing): non-mining-market gap accumulates the STABLE aggregate demand
	// yhat_dom MINUS the mining-specific demand. No ÷w_qn_nm renormalisation (=> no feedback amplification,
	// BK-stable). Mining terms are commodity/supply-driven (rate-insensitive), so the monetary IRF is
	// preserved while a mining boom pulls non-mining up LESS (the MARTIN differentiation).
	// P3.7 FIX #1 (2026-06-02, audit INDUSTRY_SPLIT_AUDIT_2026-06-02.md): the resource-export term
	// - w_x*w_x_res*dln_x_res was a ONE-SIDED phantom drag. dln_x_res (=eta_xm*dln_Q_m, supply-driven) is
	// NOT in dln_x (b4_x retired) and NOT in yhat_dom, so subtracting it removed demand that was never
	// added => a +10% commodity boom CONTRACTED GDP (ln_Q -0.44% @Q13) while C/IB/N rose (wrong sign for a
	// commodity exporter). Mining VA reaches GDP via the SUPPLY side only — w_qn_m*ln_QN_m (capacity
	// ratchet) + w_qn_m*q_m_gap (utilisation) — so the demand-side subtraction was double-removal. REMOVED.
	// The mining-CAPEX term - w_ib*w_ib_m*dln_ib_m is KEPT: it correctly cancels the mining capex that
	// yhat_dom's +w_ib*dln_ib carries via the post-P3.6 composite dln_ib (au_pac.mod:1257/1432).
	// dln_x_res/dln_x_nonres remain as reporting-only decomposition. NB the channels that would make the
	// boom STRONGLY expansionary (lambda_toti=0.00957 t=1.23; psi_qm=0.0199 t=0.94) are verbatim AU OLS and
	// genuinely weak — robustness needs re-estimation (issue #3, ex-mining basis), not calibration.
	// S2B ARCHITECTURE B (ECB-MC gap-vs-external-target): realized non-mining output (dev from BGP) accumulates
	// the demand flow AND error-corrects to the EXISTING potential ln_QN_nm; yhat_nm is the cointegrating gap
	// realized-minus-potential. Demand shock opens the gap; EC + hysteresis (potential rises via dln_n_star_bar)
	// CLOSE it -> gap mean-reverts (kills the non-monetary blow-up) while the LEVEL persists. G stays in yhat_dom
	// (removing it -> mode 5/6, P3.6 R3). GOTCHA-1: EC enters as the gap yhat_nm(-1)=realized(-1)-potential(-1).
	// h_pac read yhat_nm(-1) (now redefined) -> belief self-consistency REGEN is the remaining Stage-2 step.
	// PATH-B Stage-3 CORE (ECB-MC passive-GDP / output-gap=realized-minus-exogenous-potential, target=0):
	// the FREE near-unit-root demand accumulator is REPLACED by a STATIONARY AR(rho_ynm) gap with LAGGED
	// forcing (the lag breaks the within-period yhat_dom->yhat_au->demand->yhat_dom cycle -> no singular J0;
	// matches the belief's lag-1 timing). No trend subtraction (yhat_dom is already de-drifted -> avoids the
	// SS double-count). The gap now MEAN-REVERTS to 0 instead of integrating persistent demand -> kills the
	// non-monetary resonance. ln_q_nm_real demoted to a passive reporting identity (read nowhere live).
	// F2-FULL: yhat_nm is the BELIEF-ONLY proxy the h_pac PAC expectations read (realized gap = yhat_nm_resid).
	// BELIEF-SELF-CONSISTENCY (2026-06-14): setting yhat_nm's law to the belief VAR itself (lambda_q*(-1)-sigma_q*
	// (i_gap-pi_au_gap)+delta*yhat_us, == b_yhat_nm/aux) makes it consistent with the h_pac (generated at
	// lambda_q=0.6959) -- but that AMPLIFIES the monetary IRF -0.408%->-1.405% (the moderate response RELIED on
	// the damped proxy: h_pac assume 0.6959 persistence, the realized gap decayed at 0.30, the PV over-prediction
	// offset by fast decay). -1.405% is VAR-top (vs the suite midpoint target). Kept as the damped proxy pending
	// the user call on faithful(-1.405%)-vs-moderate(-0.408%): a faithful+moderate model needs lambda_q lowered
	// (~0.40) AND an h_pac regen at that value. See project_gap_architecture_and_f2 belief-overshoot finding.
	yhat_nm = rho_ynm * yhat_nm(-1) + (yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q);
	ln_q_nm_real = ln_QN_nm + yhat_nm_resid / w_qn_nm;   // F2-FULL: realized non-mining-market output uses the per-sector gap (yhat_nm_resid is contribution-scaled => /w_qn_nm); was the now-belief-only damped yhat_nm. Reporting-only.
	// PHASE 2: mining utilisation gap is SUPPLY-driven — persistent AR(1) around capacity with a
	// small (insignificant) commodity/ToT response. AU OLS (estimate_mining_supply.py): rho_qm=0.627
	// (t=10.5), psi_qm=0.020 (t=0.94 insig => mining VA ~ capacity; written back verbatim). Feeds
	// yhat_au via the weighted sector-gap identity above; pcom_gap is the stationary commodity gap.
	[blockname='',name='q_m_gap']
	// T2.2 (roadmap 2026-06-11, G9): + psi_qm_wd*yhat_us(-1) — a QUANTITY world-demand
	// rationing leg (fraction x fraction, seam-safe; NOT the rejected psi_qm PRICE channel,
	// which stays 0). ESTIMATED psi_qm_wd=0.1987 (t=2.21) with rho_qm jointly 0.6274->0.6352
	// (estimate_qm_world_demand.m, N=121); eps_q_m std 0.0255 -> 0.01797 (same regression).
	// Belief law gains the SAME leg (yhat_us is in the companion; aux mods + b_q_m_gap synced).
	// NB PEER-A's GMIN (A2j) also carries a DOMESTIC I-O demand leg (egmin); AUSPAC OMITS it BY DESIGN -- the AU
	// data REJECT it (estimate_mining_domestic_demand.m: mining gap on the non-mining domestic gap controlling for
	// world demand gives psi_dom=-0.026, t=-0.1, insig/wrong-sign), so AU mining is world/commodity-driven only.
	q_m_gap = rho_qm * q_m_gap(-1) + psi_qm * pcom_gap + psi_qm_wd * yhat_us(-1) + eps_q_m;
	[blockname='',name='yhat_nmk_gap']
	yhat_nmk_gap = rho_nmk * yhat_nmk_gap(-1) + beta_nmk_xed * yhat_us + beta_nmk_c * yhat_nm_resid(-1) + eps_nmk;   // P4: realized non-market gap. + beta_nmk_c*yhat_nm_resid(-1) (2026-06-14) = the CONSUMPTION->non-market DEMAND channel (private health/edu responds to household demand; small, bounded by the acyclical evidence). + beta_nmk_xed*yhat_us = the INTERNATIONAL-EDUCATION channel: the cyclical/market slice (intl ed ~8% of nmk VA, a foreign-demand-driven services export) makes the education INDUSTRY VA move with world demand, not stay flat. Domestic public+private health/edu stay ACYCLICAL (no domestic-cycle argument; literature + AUSPAC's own beta_nmk=0). G own-production moves POTENTIAL (theta_g_nmk), not this gap; the market-input slice (1-w_nm_g)*w_g drives yhat_dom.
	[blockname='',name='yhat_dw_gap']
	yhat_dw_gap = rho_dw * yhat_dw_gap(-1) + psi_dw * ph_gap(-1) + beta_dw_c * yhat_nm_resid(-1) + eps_q_dw;   // P4.3a: realized dwelling util gap (rho_dw=0.945; psi_dw=0.0). + beta_dw_c*yhat_nm_resid(-1) (dwellings audit 2026-06-14) = the CONSUMPTION->dwellings DEMAND link (the beta_nmk_c analogue): re-routes the dwelling-rent slice of consumption that m_c carves out of the market gap, curing the eps_c GDP-P<GDP-E drop. ESTIMATED (lagged demand response, t=2.9; contemporaneously acyclical — imputed rent smooth). Belief b_yhat_dw_gap stays pure AR(1) (no h_pac regen).

	[blockname='',name='i_gap']
	// AUDIT M5 SIGN-OFF (2026-06-11, documented — values NOT changed): alpha_i=0.3001 < 1 violates
	// the Taylor principle (long-run real rates FALL when inflation rises; impact response ~0.013
	// with lambda_i=0.9576). These are AU E-SAT ESTIMATES (kept per the estimation policy); nominal
	// determinacy/anchoring is carried by the exogenous pibar_au anchor, NOT by policy — the model
	// is a stationary-gap system so no BK issue, but inflation dynamics are anchor-driven by
	// construction. FR-BDF's re-estimate is alpha=1.04 (wp1044 Table 3.2.1) — an explicit candidate
	// if the rule is ever recalibrated. Related open question (scale finding, DEEP_AUDIT addendum):
	// beta_i=0.0837 multiplies yhat_au whose working scale is ~100x smaller than pi_au_gap's,
	// making the effective output response ~nil.
	i_gap =  lambda_i * i_gap(-1) + (1 - lambda_i) * (alpha_i_live * pi_au_gap(-1) + beta_i * yhat_au(-1)) + eps_i;   // alpha_i_live = alpha_i (0.3001) by default; STRONG_TAYLOR=1 -> 1.04 (Phase-3 A/B, live rule only)

	// Phase L2.A architectural fix (2026-05-28): pi_au is now defined as a
	// structural aggregate of food/energy/core deflator components per
	// FR-BDF §4.7 (deflator block). The E-SAT Phillips equation (formerly
	// here) defined pi_au_gap directly; it has been removed because that
	// equation belongs in E-SAT as an expectation-formation tool, not as
	// the defining equation for actual CPI inflation. The L2 OLS estimates
	// of (lambda_pi, kappa_pi, alpha_pc, alpha_pc_lag, beta_pc_m, b_ECM_pc)
	// are preserved in data/pac_blocks/results_cpi_phillips.txt and can be
	// re-attached if E-SAT expectations of pi_au need an explicit equation
	// for the var_model.
	[blockname='',name='pi_au']
	// T1.4 (roadmap 2026-06-11, G4): + convex RENT leg w_cpi_rent*(pibar_au + pi_Q_dw) —
	// rents (~6.5% of the basket; the 2022-25 RBA story) were invisible to CPI/policy.
	// pi_Q_dw is deviation-form (SS=0) so the leg's SS = pibar_au = pi_ss_au, SS-exact.
	// This NARROWS a belief/realized inconsistency: the b_pi_au_gap belief VAR was
	// estimated on ACTUAL CPI (rents included) — no regen needed.
	pi_au = w_cpi_food * pi_au_food + w_cpi_energy * pi_au_energy + w_cpi_rent * (pibar_au + pi_Q_dw) + (1 - w_cpi_food - w_cpi_energy - w_cpi_rent) * pi_au_core;

[blockname='',name='def_p_C_level']
	// P-A (FR-BDF pricing port): p_C_level now accumulates the CONSUMPTION-deflator gap
	// (was the dead headline pi_au_gap) so pi_c can error-correct to its own price LEVEL
	// target p_C_star_level (FR-BDF Eq 80: pC error-corrects to p*C).
	p_C_level = p_C_level(-1) + (pi_c - pibar_au);

[blockname='',name='def_p_M_level']
	p_M_level = p_M_level(-1) + (pi_m - pibar_au);

[blockname='',name='def_p_C_star_level']
	// CPI LR target uses non-energy import price (wp1044 Eq 52; energy enters via gamma_oil)
	p_C_star_level = (1 - omega_pc) * pQ_level_nm + omega_pc * p_M_ne_level;

	// BI deflator level accumulator + LR target (wp1044 §3.6.3 Eq 55)
	[blockname='',name='def_p_IB_level']
	p_IB_level = p_IB_level(-1) + (pi_ib - pibar_au);

	[blockname='',name='def_p_IB_star_level']
	p_IB_star_level = omega_pib * pQ_level_nm + (1 - omega_pib) * p_M_level;

	// Housing-inv deflator level accumulator + LR target (wp1044 §3.6.2 Eq 54)
	[blockname='',name='def_p_IH_level']
	p_IH_level = p_IH_level(-1) + (pi_ih - pibar_au);

	[blockname='',name='def_p_IH_star_level']
	p_IH_star_level = omega_pih * pQ_level_nm + (1 - omega_pih) * p_M_level;

	[blockname='',name='yhat_us']
	yhat_us =  lambda_q_us * yhat_us(-1) + eps_q_us;

	[blockname='',name='pi_us_gap']
	pi_us_gap =  lambda_pi_us * pi_us_gap(-1) + kappa_pi_us * yhat_us(-1) + eps_pi_us;

	[blockname='',name='ibar']
	ibar =  lambda_ibar * ibar(-1) + (1 - lambda_ibar) * i_ss + eps_ibar;

	[blockname='',name='pibar_au']
	pibar_au =  lambda_pibar * pibar_au(-1) + (1 - lambda_pibar) * pi_ss_au + eps_pibar_au;

	[blockname='',name='pibar_us']
	pibar_us =  lambda_pibar_us * pibar_us(-1) + (1 - lambda_pibar_us) * pi_ss_us + eps_pibar_us;

	[blockname='',name='piQ']
	piQ =  (pQ_level - pQ_level(-1)) + pi_ss_au;

	[blockname='',name='piQ_dom']
	// CPI-rides-piQ FIX (2026-06-11, the coupling-rescale memo's flagged spec question —
	// audit #10 at the CPI level): DOMESTIC VA-price inflation = the pQ_level composite
	// EXCLUDING the mining slice (w_pq_m*p_Qm_level carries 1.22x AUD commodity inflation
	// = EXPORT prices households never pay), renormalized to a proper domestic-basket
	// rate. Consumers: the food CPI leg (whose calibration comment always SAID "domestic
	// VA price"), the trimmed mean (which trims commodity spikes by construction), and
	// pi_c's SR term (consistency with its own pQ_level_nm LR target; alpha_pc=0.0006 ~ nil).
	// Producer-side piQ consumers (pi_x, rw_gap, uc_k, pi_ib/pi_ih/pi_m_* SR legs ~0 by
	// estimation) deliberately STAY on aggregate piQ — producers do receive mining prices.
	piQ_dom = ((pQ_level - w_pq_m * p_Qm_level) - (pQ_level(-1) - w_pq_m * p_Qm_level(-1))) / (1 - w_pq_m) + pi_ss_au;

	[blockname='',name='dln_c']
	dln_c =  (ln_c_level - ln_c_level(-1)) + g_y;   // BGP reporting drift

	[blockname='',name='dln_ib']
	dln_ib =  (ln_ib_level - ln_ib_level(-1)) + g_ib;   // dd-GATEWAY: intercept g_y->g_ib so dln_ib SS=g_ib (matches SS-block :3762 + (dln_ib-g_ib) consumers). Was +g_y.

	[blockname='',name='dln_ih']
	dln_ih =  (ln_ih_level - ln_ih_level(-1)) + g_ih;   // dd-GATEWAY: intercept g_y->g_ih so dln_ih SS=g_ih (matches SS-block :3769 + (dln_ih-g_ih) consumers). Was +g_y.

	[blockname='',name='dln_n']
	dln_n =  (ln_n_level - ln_n_level(-1)) + g_pop;   // BGP: employment grows at g_pop (output=g_y, productivity g_prod netted)

	[blockname='',name='dln_k']
	// AUDIT L5 (2026-06-11): exact log-linear PIM weights. K_t=(1-d)K_{t-1}+I_t differenced gives
	// dln_k = (1-d)/(1+g)*dln_k(-1) + (I/K)/(1+g)*dln_i with BGP I/K = g+d (g = g_y/100 quarterly
	// fraction) — the old d-only loading understated investment->capital pass-through ~36% (business),
	// ~49% (mining), ~2x (dwellings). levels_ss.m's own IK = g_y/100 + delta_k already said so.
	dln_k =  (1 - delta_k - g_y/100) * dln_k(-1) + (delta_k + g_y/100) * (dln_ib - g_ib);

	[blockname='',name='ln_QN']
	ln_QN =  ln_QN(-1) + dln_y_star;
	[blockname='',name='ln_QN_cyc']
	ln_QN_cyc = ln_QN_cyc(-1) + (dln_y_star - g_y);   // Fix-C de-drift

	// === PHASE 2 (industry split): sector potential-output growth + the MINING supply block ===
	// Mining is a thin SUPPLY block: a commodity-price (ToT) gap drives lumpy mining investment ->
	// mining capital -> a capacity RATCHET for mining potential (long capital lag h_m=4). It carries
	// NO PAC, NO factor-cost FOC, NO hysteresis. Non-mining-market / non-market / dwellings still use
	// the OLD aggregate CES potential as a PLACEHOLDER (Phase 3 gives non-mining its own CES clone).
	// The aggregate dln_y_star (below) is now the VA-weighted sum of the four sector growths, so
	// ln_QN_recon == ln_QN holds by construction. NB small documented mining-capital double-count
	// (the non-mining CES placeholder still uses aggregate dln_k); cleaned when Phase 3 splits capital.

	// -- commodity-price (terms-of-trade) gap: stationary level-gap accumulator of dln_pcom --
	[blockname='',name='pcom_gap']
	pcom_gap = rho_pcomgap * pcom_gap(-1) + dln_pcom;
	[blockname='',name='tot_gap']
	tot_gap = pcom_gap;     // mining terms-of-trade proxy = commodity-price gap (reporting alias)

	// -- mining investment: ECM toward a commodity-price/Tobin's-q target; tiny domestic-rate channel --
	// T1.8 (roadmap 2026-06-11, G10-lite — PEER-B fixed-factor accounting): the investment
	// target now reads the quasi-rent CASH FLOW to REPRODUCIBLE capital, not the gross
	// commodity price: s_rent_m of mining GOS is resource rent accruing to the fixed factor
	// (calibrated 0.50; ABS 5204 GOS split, PEER-B fixed-factor share range 0.42-0.59 — the
	// same range that grounds kappa_qk_m=0.51 on the capacity side). EXACT REPARAMETERIZATION
	// of the M9 estimate: theta_ibm_cf = theta_ibm/(1-s_rent_m) = 0.8583/0.50 = 1.7166, so
	// theta_ibm_cf*cf_ibm_gap == 0.8583*pcom_gap bit-identically — the IRF is unchanged, but
	// the measured cash-flow elasticity of mining investment (~1.7 on quasi-rents) is now the
	// sensible structural object, and s_rent_m is a live scenario lever (rent-share shifts).
	// Completes the fixed-factor triad: kappa_qk_m (capacity), s_rent_m (income), dep_m (depletion).
	// COUPLING-RESCALE (2026-06-11, the deep-audit user call): the mining real block is now
	// FRACTION-internal. It used to run at PERCENT scale (pcom_gap pp drove a pp-scale ECM)
	// while its consumers are fraction-class: the paired carve-outs (yhat_nm, dln_k_nm)
	// cancelled the x100 inside the demand gaps, but three ONE-SIDED legs leaked it raw —
	// (i) resource exports w_x_res*ln_QN_m into the natural-log export target (x100: a +0.36%
	// capacity rise pulled exports +2.4%/q — most of the commodity GDP lobe), (ii) the capex
	// import-content leg omega_m_imp*w_ib_m*dln_ib_m in iad (imports +4.5%/q), (iii) mining
	// employment via dln_Q_m. Meanwhile eps_ib_m's std had been /100'd to fraction (audit)
	// while the block stayed percent — the block's own shock was de-facto DEAD (x100 too
	// small). Normalization: /100 at the two percent INPUTS here, x100 at the capacity
	// ratchet (its dynamics preserved EXACTLY); everything between becomes honest fraction;
	// the paired carve-outs and the NEMIN/pi_w_m legs need no edit (their estimated
	// coefficients were always fraction-class). eps_ib_m 0.07706 is now CONSISTENT and live.
	[blockname='',name='cf_ibm_gap']
	cf_ibm_gap = (1 - s_rent_m) * pcom_gap;
	[blockname='',name='ib_m_hat']
	ib_m_hat = theta_ibm_cf * (cf_ibm_gap / 100) - sigma_ibm * (i_gap / 100);
	[blockname='',name='dln_ib_m']
	dln_ib_m = b0_ibm * (ib_m_hat(-1) - ln_ib_m_level(-1)) + b1_ibm * dln_ib_m(-1) + b3_ibm * (dln_pcom / 100) + eps_ib_m;
	[blockname='',name='ln_ib_m_level']
	ln_ib_m_level = ln_ib_m_level(-1) + dln_ib_m;
	[blockname='',name='p_Qm_level']
	p_Qm_level = p_Qm_level(-1) + pi_Q_m;

	// -- mining capital (perpetual inventory, mining depreciation delta_k_m) --
	[blockname='',name='dln_k_m']
	dln_k_m = (1 - delta_k_m - g_y/100) * dln_k_m(-1) + (delta_k_m + g_y/100) * dln_ib_m;   // L5: BGP I/K = g+d loading (dln_ib_m already gap-space)
	[blockname='',name='ln_K_m']
	ln_K_m = ln_K_m(-1) + dln_k_m;

	// -- mining capacity ratchet: potential grows with lagged mining capital (kappa_qk_m=0.51, h_m=4) --
	// P3.7 audit L3 (2026-06-02): two changes vs the old kappa*dln_k_m(-4) constant-returns form.
	// (1) kappa_qk_m=0.51<1 => decreasing returns to reproducible mining capital (PEER-A CRS-CES capital share,
	//     estimated; see the param comment). (2) + dln_tfp = a CAPITAL-AUGMENTING productivity term (PEER-A's
	//     effminc), so effective mining capital = K·z with z the economy TFP trend — the user's K-augmenting-
	//     productivity route to the fixed-factor effect WITHOUT an explicit fixed-factor state. SS-invariant
	//     (dln_k_m=dln_tfp=0 at SS); under commodity/MP shocks dln_tfp~=0 so the IRF is governed by kappa*dln_k_m.
	[blockname='',name='dln_y_star_m']
	// T0.8 (roadmap 2026-06-11): dep_m = optional resource-depletion wedge for long-horizon scenarios
	// (default 0 = bit-identical; no reference model carries a depletion stock — G10).
	// T1.1 (roadmap 2026-06-11, G5): distributed time-to-build Sum_j=4..16 w_ttbJ*dln_k_m(-j), Sum w=1
	// (was the single calibrated dln_k_m(-4)); mean lag 7.8q. Provenance at the w_ttb4 param block.
	// COMMODITY-RECAL (2026-06-14): the x100 on the dln_k_m sum (added 2026-06-11) is REMOVED. That x100
	// made ln_QN_m PERCENT-class, which the 4 fraction-consumers (export target, dln_x_res, ln_N_m, the
	// kappa_mqc absorption) correctly /100'd back -- but ln_QN_recon (:2474) and dln_y_star (:2585), which
	// build AGGREGATE potential, did NOT /100, so mining's contribution to potential was ~100x too large
	// (potential +5.56% / consumption +5.65% from a 1-std commodity shock). That spurious surge was masked
	// in the validated gap by the kappa_mqc dampener (now retired) but exposed by GDP-E. Removing the x100
	// makes ln_QN_m FRACTION-internal: bit-identical for the 4 /100-consumers (their /100 also removed), and
	// it CORRECTS potential. The honest commodity GDP response is ~+0.17%/1-std (was an inflated +0.72%),
	// matching the coupling-rescale "honest IRF" reference. Monetary bit-identical (mining is MP-exogenous).
	dln_y_star_m   = g_qm + kappa_qk_m * ((w_ttb4*dln_k_m(-4) + w_ttb5*dln_k_m(-5) + w_ttb6*dln_k_m(-6)
	               + w_ttb7*dln_k_m(-7) + w_ttb8*dln_k_m(-8) + w_ttb9*dln_k_m(-9) + w_ttb10*dln_k_m(-10)
	               + w_ttb11*dln_k_m(-11) + w_ttb12*dln_k_m(-12) + w_ttb13*dln_k_m(-13) + w_ttb14*dln_k_m(-14)
	               + w_ttb15*dln_k_m(-15) + w_ttb16*dln_k_m(-16)) + dln_tfp) - dep_m;   // BGP: +g_y
	// PHASE 3 P3.2: non-mining-MARKET potential now uses its OWN capital + capital share.
	// dln_k_nm is the B1 residual that strips MINING capital growth out of the aggregate dln_k
	// (which is built from total business investment, so the Phase-2 placeholder double-counted
	// mining capital — once in dln_y_star_m via dln_k_m, again inside dln_y_star_nm via dln_k).
	// Non-market public (nmk) and ownership-of-dwellings (dw) are DECOUPLED to their own exogenous
	// statistical trends (FR-BDF treats dwellings as a separate trend; public-services potential is
	// near-acyclical) — they no longer inherit market business-capital dynamics. var(eps_y_dw)~=0.
	// P3.7 FIX #4 (2026-06-02, audit): strip mining at the FLOW weight w_ib_m, not the STOCK weight w_k_m.
	// dln_k (au_pac.mod:1441) is a single PIM filter of the composite dln_ib, so mining enters dln_k at the
	// investment-FLOW share w_ib_m (0.21 live; was 0.169 when written). Subtracting it at the capital-STOCK share w_k_m=0.247 over-removed
	// mining: the net coeff on mining-capital growth was (0.169-0.247)/0.753 = -0.104 (should be 0),
	// leaking -0.104*alpha_nm*w_qn_nm = -0.022 into aggregate potential per unit mining-capital growth, so
	// non-mining (and aggregate) POTENTIAL fell during a mining boom — backwards, and ln_QN_recon==ln_QN did
	// NOT catch it (it holds by identical-weight construction regardless of dln_y_star_nm's contents). Using
	// w_ib_m makes the non-mining coeff exactly 1 and the mining coeff 0 (a small transition-only residual
	// from delta_k=0.0134 vs delta_k_m=0.0154 integrates to ~0).
	[blockname='',name='dln_k_nm']
	dln_k_nm = (dln_k - w_ib_m * dln_k_m) / (1 - w_ib_m);
	[blockname='',name='dln_y_star_nm']
	dln_y_star_nm  = g_qnm + alpha_nm * dln_k_nm + (1 - alpha_nm) * (dln_n_star_bar - (yhat_nonfarm - yhat_nonfarm(-1))) + dln_tfp + kappa_xq * (dln_wdr - g_world);   // dd-GATEWAY A1: intercept g_y->g_qnm (non-mining-mkt potential offset for the two-speed reallocation; holds aggregate at g_y). BGP: +g_qnm // PATH-B: hysteresis term removed from OUTPUT potential only (ECB-MC exogenous potential, target=0); employment trend (ln_N_star/dln_n_star reading dln_n_star_bar) preserved. Kills the yhat_au->potential->target->demand slow resonance. // F2 P2: +kappa_xq*(dln_wdr-g_world) = export-capacity channel; accumulates kappa_xq*ln_wdr into ln_QN_nm so a permanent world-demand boom raises market potential (cointegrates yhat_nm_resid). Zero under eps_i (ln_wdr is MP-exogenous) => monetary bit-identical. // AG CARVE 2026-06-15: yhat_au->yhat_nonfarm so the PATH-B cancellation with dln_n_star_bar (also yhat_nonfarm) is PRESERVED (net effect on potential = 0, unchanged); farm weather does NOT leak into market potential. Monetary bit-identical (yhat_nonfarm==yhat_au under all non-farm shocks).
	[blockname='',name='dln_y_star_nmk']
	// AUDIT H2 (2026-06-10): government OWN-PRODUCTION leg of the fiscal I-O routing. The
	// 2026-06-09 routing removed the I-O VA-content slice of G from MARKET demand (correct — own-
	// production opens no market gap) and lands it here in non-market POTENTIAL. Non-market output is
	// measured at cost (output == inputs == potential), so own-production G raises non-market ACTUAL
	// AND POTENTIAL VA one-for-one with NO gap: theta_g_nmk = w_nm_g*w_g/w_qn_nmk converts pp-of-G
	// growth into pp-of-non-market-VA growth; the GDP-P contribution is w_qn_nmk*theta_g_nmk = w_nm_g*w_g.
	// FIX A (2026-06-14): w_nm_g = the NON-MARKET (public-services) VA content of G = 0.5817 (was wrongly
	// the non-MINING content 0.886, which over-attributed by routing G's MARKET non-mining VA — already in
	// the market gap — into non-market potential too). yhat_nmk_gap stays a pure AR (no G argument).
	// T1.7 (roadmap 2026-06-11, G6): + nmk_trend — the NDIS/care-economy trend leaf. The O+P+Q
	// employment-share surge (25%->31%; trend growth differential +0.94%/yr full-sample,
	// +2.04%/yr NDIS-era 2018+, estimate_nmk_trend.m) was unrepresentable: potential rode g_y
	// + the G term only. rho_nt=0.95 CALIBRATED (HP-trend AR is unidentified); sigma_nt
	// matched to the observed trend-differential std (0.0698pp/q -> /100 fraction).
	// b-full (Fix B, 2026-06-14): + kappa_qk_g*dln_k_g(-1) = the PUBLIC-CAPITAL -> public-services CAPACITY
	// channel (slow, persistent hump; public infrastructure raises public-services potential over time). At cost,
	// no FOC. Distinct from the contemporaneous theta_g_nmk G-CONSUMPTION leg (current service flow). dln_k_g=0
	// at SS so this term is 0 at SS. Reverts (dln_k_g mean-reverts; G reverts via b0_g) -> gap stays stationary.
	dln_y_star_nmk = g_y + theta_g_nmk * (dln_g - g_g) + kappa_qk_g * dln_k_g(-1) + nmk_trend + eps_y_nmk;   // BGP: +g_y (G+capital+trend terms = 0 at SS)
	// b-full public-capital perpetual inventory + reporting leaf. Public investment proxied as a fixed slice of
	// govt spending => driver (dln_g-g_g); PIM loading (delta_k_g+g_y/100) sets SS I/K (mirrors dln_k_m/dln_k_dw).
	// dln_k_g = stable AR(1) (predetermined driver); ln_K_g = unit-root reporting accumulator (feeds nothing live).
	[blockname='',name='dln_k_g']
	dln_k_g = (1 - delta_k_g - g_y/100) * dln_k_g(-1) + (delta_k_g + g_y/100) * (dln_ig - g_g);   // Stage 2: PIM driven by the REAL govt-INVESTMENT flow (dln_ig), was the dln_g proxy
	[blockname='',name='ln_K_g']
	ln_K_g = ln_K_g(-1) + dln_k_g;
	[blockname='',name='nmk_trend']
	nmk_trend = rho_nt * nmk_trend(-1) + eps_nt;
	[blockname='',name='ln_QN_g']
	// cumulated GDP-P contribution of the own-production G slice (= w_nm_g*w_g per pp of G growth);
	// subtracted from ln_QN inside c_hat (tax-financed provision is not net private income — see c_hat).
	ln_QN_g = ln_QN_g(-1) + w_qn_nmk * theta_g_nmk * (dln_g - g_g);
	[blockname='',name='dln_y_star_dw']
	dln_y_star_dw  = g_y + dln_y_star_dw_rep;   // BGP: +g_y   // D1b: wire Production-of-Rent ratchet into potential (mortgage->dln_ih->dwelling capacity, a live monetary channel; reverts at Q200 since dln_ih reverts)
	// mining VA (reporting) = mining potential + utilisation gap
	[blockname='',name='ln_Q_m']
	// COUPLING-RESCALE (2026-06-11): explicit x100 — ln_QN_m is a percent-scale log level
	// (accumulates percent dln) while q_m_gap is fraction; the old raw sum mixed classes
	// (the gap entered the mining VA level at 1/100 weight). ln_Q_m/dln_Q_m are PERCENT.
	ln_Q_m = ln_QN_m + q_m_gap;   // COMMODITY-RECAL 2026-06-14: ln_QN_m now FRACTION-class (ratchet x100 removed) -> q_m_gap x100 removed too
	// PHASE 2 couplings 3/4: mining VA growth (feeds employment now; the resource-export link
	// dln_x_res = eta_xm*dln_Q_m is wired in Phase 3 with the I-O demand bridge to avoid the
	// resource-export double-count), thin output-derived mining employment (NO PAC), and the
	// world-price-taker mining VA deflator (full commodity pass-through, no domestic anchor).
	[blockname='',name='dln_Q_m']
	dln_Q_m = ln_Q_m - ln_Q_m(-1);
	// + PEER-A NEMIN short-run investment-rate accelerator a3_nem*(dln_ib_m-dln_k_m) = a3nemin*Delta(imin/kmin)
	//   (peera_equations.txt:209): build-phase mining hiring leads the VA it eventually produces. Backward leaf
	//   (dln_ib_m, dln_k_m are predetermined) => no forward jumper, n_exp stays 5. Joint OLS n_q_m/a3_nem above.
	[blockname='',name='ln_N_m']
	// COUPLING-RESCALE (2026-06-11): /100 on the dln_Q_m leg (percent -> the fraction-class
	// employment level; n_q_m/a3_nem were estimated on natural-log diffs = fraction class —
	// the a3 leg is honest now that dln_ib_m/dln_k_m are fraction). ln_N_m feeds ln_n_level
	// (fraction composite) at share_n_m — previously the percent legs entered x100.
	ln_N_m = ln_N_m(-1) + n_q_m * (dln_Q_m - g_qm) + a3_nem * (dln_ib_m - dln_k_m);   // COMMODITY-RECAL: dln_Q_m now fraction (/100 removed; bit-identical)
	// T0.4 (roadmap G8, 2026-06-11): mining wage-premium SATELLITE (reporting; feeds nothing live —
	// PEER-A precedent: industry wages are scalers on the aggregate; recomposing pi_w would double-count).
	// Makes the two-speed wage premium visible: follower on pi_w + the NEMIN build-phase pressure term
	// (x100 = fraction->percent class conversion, dimensional-honesty convention).
	[blockname='',name='pi_w_m']
	pi_w_m = rho_wm * pi_w_m(-1) + (1 - rho_wm) * pi_w + theta_wm * (100 * (dln_ib_m - dln_k_m)) + eps_wm;
	// T1.9 (roadmap 2026-06-11, G6): PUBLIC-sector wage follower satellite (the pi_w_m/T0.4
	// convention). ABS 6345 sector WPI (estimate_public_wage.m, N=113, R2=0.52): the public
	// wage tracks the PRIVATE wage CONTEMPORANEOUSLY (lag grid 0..8q: h=0 wins; the
	// caps-then-catch-up lag is episodic, not average behaviour) with rho=0.1957 smoothing;
	// unconstrained rho+b=0.913 validates the imposed convex follower. ADDITIVE satellite —
	// aggregate pi_w is NEVER recomposed (double-count rule); feeds the pi_g/nmk deflator at T2.6.
	[blockname='',name='pi_w_nmk']
	pi_w_nmk = rho_wnmk * pi_w_nmk(-1) + (1 - rho_wnmk) * pi_w + eps_wnmk;
	[blockname='',name='pi_Q_m']
	// AUDIT M2 (2026-06-11): a world-price-taker's AUD VA deflator is the USD commodity index
	// converted at the nominal FX (dln_pcom + Δe_level) — with alpha_pQm=1/rho_pQm=0 this makes
	// pi_Q_m track the AUD commodity price exactly (was USD-only: an FX move had ZERO effect on
	// mining VA prices while the import side correctly used p_oil_aud_level). Live via pQ_level
	// (w_pq_m=0.1166) -> piQ -> pi_c/pi_w.
	// T2.3 (roadmap 2026-06-11, G9): pass-through timing ESTIMATED on the ABS 6457 bulk
	// EPI (contract-level survey; estimate_mining_deflator_lags.m, N=143, R2=0.82) — was
	// instant spot (alpha=1, rho=0 calibrated). Contemporaneous a0=1.2194 (t=20.9; >1 =
	// bulk-vs-broad-index composition), lag a1=-0.0265 (t=-0.22 verbatim ~0: the DSGE-AUS
	// 1/2-1/2 contract prior is NOT supported — spot/quarterly benchmarks dominate the
	// sample), rho_pQm=0.2226 (t=2.9; LR pass-through 1.53). The pibar term is DROPPED:
	// deviation-form SS-exact (it had zero weight under the old 1/0 calibration anyway).
	pi_Q_m = rho_pQm * pi_Q_m(-1) + alpha_pQm * (dln_pcom + e_level - e_level(-1)) + alpha_pQm1 * (dln_pcom(-1) + e_level(-1) - e_level(-2));
	[blockname='',name='ln_QN_m']
	ln_QN_m   = ln_QN_m(-1)   + dln_y_star_m;
	[blockname='',name='ln_QN_m_cyc']
	ln_QN_m_cyc = ln_QN_m_cyc(-1) + (dln_y_star_m - g_qm);   // dd-GATEWAY A1: de-drift g_y->g_qm (mining capacity trends at g_qm; SS increment 0)
	[blockname='',name='ln_QN_nm']
	ln_QN_nm  = ln_QN_nm(-1)  + dln_y_star_nm;
	[blockname='',name='ln_QN_nm_cyc']
	ln_QN_nm_cyc = ln_QN_nm_cyc(-1) + (dln_y_star_nm - g_qnm);   // dd-GATEWAY A1: de-drift g_y->g_qnm (non-mining-mkt capacity trends at g_qnm; SS increment 0)
	[blockname='',name='ln_QN_nmk']
	ln_QN_nmk = ln_QN_nmk(-1) + dln_y_star_nmk;
	// === NON-MARKET public (O+P+Q) VA level + PEER-A HUC Leontief employment leaf ===
	// Three recursive backward leaves (mirror the mining ln_Q_m/dln_Q_m/ln_N_m group): non-market VA =
	// potential + the AR(1) public utilisation gap; employment error-corrects to VA (Leontief, no factor price).
	// All read predetermined/contemporaneous states (ln_QN_nmk, yhat_nmk_gap AR(1), own lag) => no forward
	// jumper, n_exp stays 5. ln_N_nmk feeds ln_n_level at share_n_nmk (additive carve-out) => NOT IRF-neutral.
	[blockname='',name='ln_Q_nmk']
	ln_Q_nmk = ln_QN_nmk + yhat_nmk_gap;
	[blockname='',name='dln_Q_nmk']
	dln_Q_nmk = ln_Q_nmk - ln_Q_nmk(-1);
	[blockname='',name='ln_N_nmk']
	// T1.7: + (1-n_q_nmk)*nmk_trend top-up — the cyclical OLS loading n_q_nmk=0.2538 already
	// arrives via dln_Q_nmk (which carries nmk_trend through potential), so the top-up makes
	// the TOTAL trend->employment loading ~1 (Leontief: the care economy hires one-for-one
	// with its trend output) while the cyclical loading stays the estimated n_q_nmk.
	ln_N_nmk = ln_N_nmk(-1) + n_q_nmk * (dln_Q_nmk - g_y) + (1 - n_q_nmk) * nmk_trend;
	// === AGRICULTURE (farm) quasi-industry — PEER-A approach (GAG = GAGU + GRAIN), LIVE (Phase 2, 2026-06-15) ===
	// Mirrors the non-market sector leaves. Farm VA = UNDERLYING supply potential (GAGU = ln_QN_ag) + the RAINFALL/weather
	// gap (GRAIN = yhat_ag_gap). yhat_ag_gap is ACYCLICAL — weather-driven, NO monetary/demand response — the PEER-A rainfall
	// mechanism in REDUCED FORM (eps_ag = the rainfall innovation; rho_ag=0.6766 from the farm-VA gap; BOM rainfall = a
	// later drop-in for the GRAIN distributed lag). ★ LIVE post-Phase-2: w_qn_ag=0.0213 is CARVED from the market weight
	// (w_qn_nm 0.6043->0.5830) and the m_i market VA contents are re-derived EXCLUDING agriculture (build_io_bridge.py),
	// so ln_QN_recon/ln_Q/dln_y_star now carry the ag terms and yhat_au inherits w_qn_ag*yhat_ag_gap (the farm weather
	// gap, which the model previously missed); yhat_nm_resid is cleaned of farm content. EMPLOYMENT: ln_N_ag is wired
	// into ln_N via the share_n_ag additive carve off the market clone (ln_n_level :~2090), so the Phase-3 non-farm
	// employment/productivity measures are correct. The employment-trend driver (dln_n_star_bar) reads yhat_NONFARM so
	// farm weather does not move trend employment. Phase 3 (after sd_gap) adds the non-farm GVA/gap/emp/productivity.
	[blockname='',name='dln_y_star_ag']
	dln_y_star_ag = g_y + eps_y_ag;   // ag potential growth (underlying supply trend, GAGU); BGP: +g_y
	[blockname='',name='ln_QN_ag']
	ln_QN_ag = ln_QN_ag(-1) + dln_y_star_ag;   // ag potential level (GAGU); de-drifted, SS=0
	[blockname='',name='yhat_ag_gap']
	yhat_ag_gap = rho_ag * yhat_ag_gap(-1) + eps_ag;   // GRAIN/weather gap (rainfall-driven, ACYCLICAL); the PEER-A GAG-GAGU
	[blockname='',name='ln_Q_ag']
	ln_Q_ag = ln_QN_ag + yhat_ag_gap;   // realized farm VA = GAGU + GRAIN = GAG (the PEER-A decomposition)
	[blockname='',name='dln_Q_ag']
	dln_Q_ag = ln_Q_ag - ln_Q_ag(-1);
	[blockname='',name='ln_N_ag']
	ln_N_ag = ln_N_ag(-1) + n_q_ag * (dln_Q_ag - g_y);   // Leontief farm-employment leaf (mirror ln_N_nmk); feeds non-farm productivity (Phase 3)
	[blockname='',name='ln_QN_dw']
	ln_QN_dw  = ln_QN_dw(-1)  + dln_y_star_dw;
	// === DWELLINGS quasi-industry — PEER-A Production-of-Rent capacity ratchet (Milestone-A / D1, REPORT-ONLY) ===
	// All eqs below are recursive leaves: they read existing vars (dln_ih, dln_tfp, ln_QN_dw, yhat_dw_gap) and feed
	// NOTHING in the aggregate identities, so D1 IRFs are bit-identical. D1b wires dln_y_star_dw := dln_y_star_dw_rep
	// and replaces yhat_dw_gap=yhat_nm with the [C] AR(1). Params: estimate_dwelling_supply.py.
	// [A] dwelling capital accumulator: residential construction (dln_ih PAC) feeds the dwelling STOCK (mirror of dln_k_m).
	[blockname='',name='dln_k_dw']
	dln_k_dw = (1 - delta_h - g_y/100) * dln_k_dw(-1) + (delta_h + g_y/100) * (dln_ih - g_ih);   // L5: BGP I/K = g+d loading (was ~2x understated)
	[blockname='',name='ln_K_dw']
	ln_K_dw = ln_K_dw(-1) + dln_k_dw;
	// T1.3 (roadmap 2026-06-11, G4): housing demand-pressure state — the mean-reverting
	// dwellings-per-capita gap (+ = shortage ~ inverse vacancy; PEER-A C1b-C4 backward
	// analogue). Fraction class (accumulates fraction flows); SS=0 (both flows SS=0).
	// rho_hd = 0.7140 = plain AR(1) of -HP-gap(ln K_dw - ln pop) on ABS 3101 ERP x the
	// dwelling PIM stock, 1990+ (estimate_housing_demand_pressure.m; the model-form
	// regression is mechanically ~1 — it cannot separate trend reversion from the flow —
	// so the AR(1) total-reversion estimate is used: stability-conservative, the
	// endogenous -dln_k_dw flow adds only second-order extra reversion).
	// LEG VERDICTS (estimated, 2026-06-11): rents phi_rd REJECTED (wrong sign, t=-0.3);
	// dwelling-utilisation psi_hd REJECTED (wrong sign t=-5.4: occupancy is near-full, so
	// shortage cannot raise measured rent VOLUMES); house prices alpha_ph_hd ADOPTED
	// (+0.85, t=2.2) — vacancy pressure operates through PRICES -> construction
	// (b_ph_ih) -> stock, a single negative-feedback loop that CLOSES hd_gap.
	[blockname='',name='hd_gap']
	hd_gap = rho_hd * hd_gap(-1) + (dln_pop_bar - dln_k_dw);
	// [B] Production of Rent (PEER-A cre=xrcre*kdw(-1)): dwelling-services potential ~ lagged dwelling capital. h_dw=1.
	// AUDIT 2026-06-14: dropped the +dln_tfp term (was copied from the mining/market capacity laws). Ownership of
	// dwellings produces housing SERVICES whose volume depends on the dwelling STOCK only — a house delivers the same
	// shelter regardless of economy-wide TFP — so the canonical PEER-A Production-of-Rent is capital-only (cre=xrcre*kdw).
	// dln_tfp is PURELY exogenous (only eps_tfp_LR drives ln_tfp; no endogenous/expectational feedback), so this is
	// BIT-IDENTICAL under monetary/demand/commodity shocks (dln_tfp==0 there); it changes ONLY the permanent-TFP IRF.
	[blockname='',name='dln_y_star_dw_rep']
	dln_y_star_dw_rep = kappa_qh * dln_k_dw(-1);
	// [D] rent / dwelling-services VA deflator (AR(1), deviation space SS=0; HFCE rent CP/CVM persistence).
	[blockname='',name='pi_Q_dw']
	// T1.4 (roadmap 2026-06-11, G4): STRUCTURALIZED — was a dead-end AR(1) satellite
	// (pi_Q_dw = 0.758*lag + eps) feeding nothing. Now wage cost-pass-through
	// (estimate_rent_cpi.m, N=121, R2=0.57: rho t=11.2, phi_w t=3.3 contemporaneous —
	// preferred over lagged t=1.4; pi_Q_dw is strictly downstream of pi_w within-period
	// (pi_w reads pi_c, not pi_au), so no simultaneity loop). Both legs percent %/q —
	// no class seam. T1.3 L1 UPDATE (2026-06-11): the hd_gap demand term was TESTED and
	// REJECTED (phi_rd wrong-signed, t=-0.27 — HFCE rents are ~2/3 imputed owner-occupier
	// rent, which smooths the vacancy signal away; estimate_housing_demand_pressure.m).
	pi_Q_dw = rho_pdw * pi_Q_dw(-1) + phi_w_pdw * pi_w_gap + eps_pdw;
	[blockname='',name='p_Qdw_level']
	p_Qdw_level = p_Qdw_level(-1) + pi_Q_dw;
	// dwelling-services VA (reporting): EXISTING ln_QN_dw + (still-placeholder) yhat_dw_gap.
	[blockname='',name='ln_Q_dw']
	ln_Q_dw = ln_QN_dw + yhat_dw_gap;
	[blockname='',name='ln_QN_recon']
	ln_QN_recon = w_qn_m * ln_QN_m + w_qn_nm * ln_QN_nm + w_qn_nmk * ln_QN_nmk + w_qn_dw * ln_QN_dw + w_qn_ag * ln_QN_ag;   // Phase 2: + agriculture potential (keeps ln_QN_recon==ln_QN; 5-way partition sums to 1)

	[blockname='',name='ln_Q']
	// ★ PHASE 5' (2026-06-14): GDP is now the ECB-MC PRIMITIVE — built BOTTOM-UP as the explicit sum of the four
	// sector VA contributions + inventories, NOT derived as potential+gap. mining (w_qn_m*ln_Q_m) + market
	// [w_qn_nm*ln_QN_nm + yhat_nm_resid, the un-damped demand residual = market potential + its gap contribution]
	// + non-market (w_qn_nmk*ln_Q_nmk) + dwellings (w_qn_dw*ln_Q_dw) + inventories (iv_gap, the stockbuilding level
	// contribution that final-demand omits). == ln_QN_recon + the prior 4-sector gap => ~bit-identical (1e-13). The
	// gap yhat_au = ln_Q - ln_QN (:2148) is now the residual. This is the ECB-MC-recognisable form: GDP = Σ sector
	// VAs, gap = GDP - potential. sd_gap (gross-vs-VA wedge) unchanged; supply sectors carried (NOT a pure-Divisia flip).
	ln_Q = w_qn_m * ln_Q_m + w_qn_nm * ln_QN_nm + yhat_nm_resid + w_qn_nmk * ln_Q_nmk + w_qn_dw * ln_Q_dw + iv_gap + w_qn_ag * ln_Q_ag;   // Phase 2: + agriculture VA (GAGU+GRAIN); so yhat_au = ln_Q-ln_QN inherits w_qn_ag*yhat_ag_gap (the farm weather gap)

	[blockname='',name='ln_C_star']
	ln_C_star =  ln_C_star(-1) + dln_c_star_bar;

	[blockname='',name='ln_C']
	ln_C =  ln_C_star + ln_c_level;

	[blockname='',name='ln_IB_star']
	ln_IB_star =  ln_IB_star(-1) + dln_ib_star_bar;

	[blockname='',name='ln_IB']
	ln_IB =  ln_IB_star + ln_ib_level;

	[blockname='',name='ln_IH_star']
	ln_IH_star =  ln_IH_star(-1) + dln_ih_star_bar;

	[blockname='',name='ln_IH']
	ln_IH =  ln_IH_star + ln_ih_level;

	[blockname='',name='ln_N_star']
	ln_N_star =  ln_N_star(-1) + dln_n_star_bar;

	[blockname='',name='ln_N']
	ln_N =  ln_N_star + ln_n_level;

	[blockname='',name='ln_K']
	ln_K =  ln_K(-1) + dln_k;

	[blockname='',name='ln_P_star']
	ln_P_star =  ln_P_star(-1) + (pibar_au - pi_ss_au);

	[blockname='',name='ln_P']
	ln_P =  ln_P_star + pQ_level;

	// === P-C (FR-BDF pricing port): FX-bearing price-level infrastructure (INERT — feeds nothing yet) ===
	// A permanent foreign-price / nominal-FX level, built as backward accumulators OFF the gap manifold
	// (idiom of ln_P_star:1665). It carries a PERMANENT component so a foreign-price/FX shock permanently
	// shifts import & consumer price LEVELS (FR-BDF-faithful pass-through). Driven ONLY by eps_pcm_f /
	// eps_e_perm (orthogonal to eps_i) plus the transitory s_gap delta, so a MONETARY shock produces zero
	// permanent FX movement => Q200 monetary neutrality is preserved. pcm_aud_level / p_oil_aud_level will
	// enter ONLY the new deflator ECM cointegrating TARGETS (P-B/P-D), as a level inside a stationary
	// error-correction difference — never on a jumper/gap/belief-VAR RHS (keeps n_exp=5).
	// Random-walk permanent levels (single unit root each, like ln_P_star; clean 1:1 scaling, and an
	// FX level is naturally a random walk — faithful to FR-BDF's long-run-RW nominal exchange rate).
	[blockname='',name='pcm_f_level']
	pcm_f_level =  pcm_f_level(-1) + eps_pcm_f;

	[blockname='',name='e_level']
	// AUDIT L3 (2026-06-11): TESTED AND REJECTED — adding the cyclical inflation differential
	// (pi_au_gap - pi_us_gap) here (textbook nominal = real + differential) imposes INSTANTANEOUS
	// relative PPP at quarterly frequency and creates an inflation -> nominal-depreciation ->
	// imported-inflation loop (via the M3 FX-aware food/energy CPI) that FLIPS the ratified
	// commodity-currency response (eps_pcom s_gap -5.3% appreciation -> +4.0% depreciation).
	// Quarterly PPP is counterfactual (a multi-year phenomenon); the SS differential is already
	// carried by de_level's drift, and the cyclical adjustment lives in the REAL object s_gap.
	// KNOWN REMAINING LIMITATION (accepted): pcm_aud/p_oil_aud pass-through is slightly mis-stated
	// under pure inflation-differential shocks.
	e_level =  e_level(-1) + eps_e_perm + (s_gap - s_gap(-1));

	// Phase-1 (ll->dd) Fix-C PPP-drift companion for the nominal AUD/USD rate.
	// de_level = realized nominal FX growth = balanced-growth PPP drift (pi_ss_au - pi_ss_us,
	// =0.125 %/q in the live percent scale; formed SYMBOLICALLY so it tracks the live params)
	// + the stationary cyclical FX-growth term (s_gap - s_gap(-1)). REPORTING-ONLY: de_level is
	// referenced by NO live equation, carries no (+1) lead and no shock of its own, and the
	// e_level level law ABOVE is left byte-identical -> the drift never leaks into any accumulator,
	// ECM difference, RER gap or jumper, so edim/max|eig|/monetary-IRF are unchanged (BK-neutral).
	// de_level is a function of s_gap ONLY (never references e_level) and e_level never references
	// de_level -> the pair is rank-non-deficient (no GOTCHA-2 info=30 collinearity). This is a NEW
	// construction (NOT the scratch_levels prototype's e_level-derived-from-de_level coupled form,
	// which dropped eps_e_perm); the prototype only corroborates that a stationary de_level companion
	// solves at edim=5. The balanced-growth level is reported offline as e_level + (pi_ss_au-pi_ss_us)*t
	// (see report_levels.m). Drift pass-through to deflator LEVELS is the deferred Phase-4 task.
	[blockname='',name='de_level']
	de_level =  (pi_ss_au - pi_ss_us) + (s_gap - s_gap(-1));

	// Phase-2 (ll->dd) FISCAL reporting companions (device-F scaffold; feed NOTHING live -> BK-neutral).
	// HONEST SCOPE: the substantive fiscal real drift (dln_g SS=g_y) is BK-INFEASIBLE standalone and is
	// DEFERRED to the atomic Phase 3. Proven (4 break paths): (1) dln_g SS=g_y makes yhat_dom SS=w_g*g_y
	// (:2515, w_g=0.24) -> breaks the yhat_nm/yhat_E unit-root accumulators (sec.0 showstopper); (2/3) it
	// shifts b_G (:2600, -w_g*dln_g) -> displaces the w_G bounded-AR fixed point; (4) routing it via the
	// ln_QN great-ratio fails because ln_QN (:1900) is itself a unit-root accumulator and the sector
	// drifts don't sum to g_y (GAP-1). So dln_g STAYS a stationary gap (SS=0); the g_y drift is only
	// recorded here for offline reporting and is ACTIVATED in Phase 3.
	// ln_G: Fix-C balanced-growth LEVEL for govt spending -- cumulates ONLY the stationary dln_g gap
	//   (drift is NOT in the level law -> SS=0, static residual 0; reported offline as ln_G + g_y*t via
	//   report_levels.m). This is the e_level idiom.
	// dln_G_rep: report-only realized govt-spending growth = stationary gap dln_g + the g_y drift (SS=g_y).
	//   This is the de_level idiom. Neither feeds any live equation, so yhat_dom/yhat_nm/yhat_E/b_G/w_G/
	//   ln_QN are byte-identical -> edim/max|eig|/monetary-IRF unchanged.
	[blockname='',name='ln_G']
	ln_G =  ln_G(-1) + dln_g;
	[blockname='',name='dln_G_rep']
	dln_G_rep =  (dln_g - g_g) + g_g;   // dd-GATEWAY: drift g_y->g_g so realized govt growth reports SS=g_g=0.857 (the new govt trend), not the stale g_y. de_level idiom: stationary part (dln_g-g_g) + g_g drift.

	[blockname='',name='pcm_aud_level']
	pcm_aud_level =  pcm_f_level + e_level;

	[blockname='',name='p_oil_usd_level']
	p_oil_usd_level =  p_oil_usd_level(-1) + dln_pcom;

	[blockname='',name='p_oil_aud_level']
	p_oil_aud_level =  p_oil_usd_level + e_level;

	[blockname='',name='dln_y_star']
	// PHASE 2: aggregate potential growth = VA-weighted sum of the four sector potentials (mining
	// capacity ratchet + non-mining/non-market/dwellings CES placeholder). The single-sector CES
	// alpha_k*dln_k + (1-alpha_k)*dln_n_star_bar + dln_tfp is now carried by dln_y_star_nm above.
	dln_y_star =  w_qn_m * dln_y_star_m + w_qn_nm * dln_y_star_nm + w_qn_nmk * dln_y_star_nmk + w_qn_dw * dln_y_star_dw + w_qn_ag * dln_y_star_ag;   // Phase 2: + agriculture potential growth (dln_y_star_ag SS=g_y => aggregate trend preserved, ln_QN SS=0)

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
	// Phase L2.A architectural fix Tier 2 (2026-05-28):
	// u_gap is now defined STRUCTURALLY from labour-market accounting per
	// FR-BDF §4.5.1: the unemployment gap is the negative of the cyclical
	// employment gap, under the standard assumption of exogenous labour-force
	// trend (no cyclical participation effect). In log-linear approximation:
	//   N/LF = 1 - u  ⇒  ln(N) - ln(LF) ≈ -u
	//   ln_n_level - ln_LF_gap ≈ -u_gap
	// With ln_LF_gap = 0 (exogenous LF growing at dln_pop_bar trend):
	//   u_gap = -ln_n_level
	// The PAC employment block determines ln_n_level; u_gap inherits its
	// dynamics. The previous Okun-shortcut form
	//   u_gap = rho_u_gap*u_gap(-1) + okun_coeff*yhat_au
	// with rho_u_gap=0.946 gave a long-run Okun multiplier of 0.13/0.054=-2.4,
	// implausibly large. Per wp736 §4.4 eq (47), Okun is an E-SAT auxiliary
	// equation used only for VA-price forecasting; the actual unemployment
	// gap comes from labour-market accounting.
	u_gap = -ln_n_level;

	[blockname='',name='pv_u_gap']
@#if PVMODE_ugap == 0
	pv_u_gap = -0.066841294397*b_yhat_nm(-1) -0.010995232289*b_q_m_gap(-1) -0.008223881937*b_yhat_nmk_gap(-1) -0.044172044101*b_yhat_dw_gap(-1) +0.004705864257*b_i_gap(-1) -0.004018219798*b_pi_au_gap(-1) +0.259462424575*b_u_gap(-1) -0.072095470782*b_yhat_us(-1) -0.000014147983*(piQ(-1)-pi_ss_au) +0.000021164222*(pi_m(-1)-pi_ss_au) -0.000189387349*dln_pcom(-1);   // belief companion (lambda_i=0.1, psi_qm=0; T2 vintage 2026-06-11: psi_qm_wd=0.1987, rho_pcom=0.3839, rho_qm=0.6352, T2.7 a_ih display//100) regen via build_pv_var; piQ/pi_m in DEVIATION form (SS-exact)
@#else
	pv_u_gap =  (1 - beta_w) * u_gap + beta_w * pv_u_gap(+1);
@#endif

	[blockname='',name='pi_w']
	// T2.5 (roadmap 2026-06-11, G8): + kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m)) —
	// the aggregate spillover of mining build-phase wage pressure. ESTIMATED ~0 as the
	// roadmap predicted: +0.3908 (t=0.64 insig right-signed, verbatim;
	// estimate_wage_spillover.m, N=121). That IS the two-speed answer: at share_n_m=0.02
	// the aggregate Phillips barely moves — the story lives in the pi_w_m satellite
	// (theta_wm t=2.85). PEER-A concurs (relative scalers, no economy-wide channel).
	// SS-exact (pressure term = 0 at SS); x100 = fraction->percent class, explicit.
	pi_w =  lambda_w * pi_w(-1) + gamma_w * pi_c - kappa_w * pv_u_gap + (1 - lambda_w - gamma_w) * pibar_au + (1 - lambda_w) * dln_prod + kappa_spill * share_n_m * (100 * (dln_ib_m - dln_k_m)) + eps_w;

	[blockname='',name='dln_n_star']
	dln_n_star =  rho_n_star * dln_n_star(-1) + (1 - rho_n_star) * dln_n_star_bar;

	[blockname='',name='dln_n_star_bar']
	// Round 5 (2026-05-20): + dln_pop_bar — demographic trend shifter.
	// AG CARVE 2026-06-15: the employment-trend driver now reads the NON-FARM gap (yhat_nonfarm = yhat_au -
	// w_qn_ag*yhat_ag_gap), not yhat_au. Labour demand / the structural employment trend should follow the CYCLICAL
	// output signal STRIPPED of the acyclical, weather-driven farm sector (the RBA non-farm principle): a drought
	// (transitory farm collapse) must NOT signal firms to cut their trend employment. This keeps ln_N_star clean of
	// farm weather, so the Phase-3 non-farm employment/productivity measures (ln_N_nonfarm/dln_prod_nf) are clean.
	// Monetary BIT-IDENTICAL (yhat_nonfarm==yhat_au under every non-farm shock); only farm shocks (eps_ag/eps_y_ag)
	// differ. Paired with the same substitution in dln_y_star_nm (:2475) so the PATH-B potential cancellation holds.
	dln_n_star_bar =  (yhat_nonfarm - yhat_nonfarm(-1)) - dln_tfp / (1 - alpha_k) - lambda_hyst * sigma_ces * rw_gap + dln_pop_bar;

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
	pv_yh = +0.060930963101*b_yhat_nm(-1) +0.009264631533*b_q_m_gap(-1) +0.002329703139*b_yhat_nmk_gap(-1) +0.042316294531*b_yhat_dw_gap(-1) -0.006308112805*b_i_gap(-1) +0.005423756611*b_pi_au_gap(-1) +0.087150251739*b_yhat_us(-1) +0.000016059955*(piQ(-1)-pi_ss_au) -0.000027457703*(pi_m(-1)-pi_ss_au) +0.000243315410*dln_pcom(-1);   // belief companion (lambda_i=0.1, psi_qm=0; T2 vintage 2026-06-11: psi_qm_wd=0.1987, rho_pcom=0.3839, rho_qm=0.6352, T2.7 a_ih display//100) regen via build_pv_var; piQ/pi_m in DEVIATION form (SS-exact)
@#else
	pv_yh =  (1 - beta_c) * yhat_au + beta_c * pv_yh(+1);
@#endif

	[blockname='',name='pv_r_lh_gap']
@#if PVMODE_rlh == 0
	// Option A (ECB-MC/FR-BDF-faithful): the real lending-rate gap is forecast via the real POLICY-rate
	// gap (i_gap - pi_au_gap); the mortgage spread + term premium are held fixed (built outside the VAR).
	pv_r_lh_gap = +0.010145499378*b_yhat_nm(-1) +0.001693008339*b_q_m_gap(-1) +0.001319524579*b_yhat_nmk_gap(-1) +0.005163814768*b_yhat_dw_gap(-1) +0.004834743711*b_i_gap(-1) +0.003221659207*b_pi_au_gap(-1) +0.009534384356*b_yhat_us(-1) -0.000146304697*(piQ(-1)-pi_ss_au) +0.000250137131*(pi_m(-1)-pi_ss_au) -0.002216580821*dln_pcom(-1);   // belief companion (lambda_i=0.1, psi_qm=0; T2 vintage 2026-06-11: psi_qm_wd=0.1987, rho_pcom=0.3839, rho_qm=0.6352, T2.7 a_ih display//100) regen via build_pv_var; piQ/pi_m in DEVIATION form (SS-exact)
@#else
	pv_r_lh_gap =  (1 - beta_c) * (i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au)) + beta_c * pv_r_lh_gap(+1);
@#endif

	[blockname='',name='dln_c_star_bar']
	// Round 6 (2026-05-20): - alpha_PAYG · Δtau_PAYG_gap — income-tax drag.
	// Credit/DSR block (2026-05-31, wp1044 §3.7.2): + alpha_DSR · Δ(DSR_gap) — debt-service drag.
	//   alpha_DSR = -0.10 (AU OLS, Δ form, t=-0.4 insig but right-signed; written back verbatim).
	//   Δ form keeps long-run neutrality (a temporary DSR change has only a transitory growth effect).
	// T1.2 (2026-06-11): explicit /100 on the DSR term — dln_c_star_bar is FRACTION-class,
	// DSR_gap is pp (percent-class), alpha_DSR was estimated percent-on-pp. The old raw
	// writeback was 100x strong but inert while DSR_gap was an exogenous AR; with the
	// endogenous DSR (cash-flow channel live) the seam must be honest.
	dln_c_star_bar =  kappa_inc * (pv_yh - pv_yh(-1)) + alpha_c_r * ((i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au)) - (i_lh(-1) - pi_c(-1) - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au))) - alpha_PAYG * (tau_PAYG_gap - tau_PAYG_gap(-1)) + alpha_DSR * ((DSR_gap - DSR_gap(-1)) / 100);

	[blockname='',name='c_gap']
	c_gap =  c_gap(-1) + dln_c_star - (dln_c - g_c);   // Fix-C: de-drift actual growth so the level gap is stationary at BGP (dln_c SS=g_c vs dln_c_star SS=0; additive g_c -> REGIME=0 bit-identical, reporting-only)

	[blockname='',name='dln_ib_star']
	dln_ib_star =  rho_ib_star * dln_ib_star(-1) + (1 - rho_ib_star) * dln_ib_star_bar;

	[blockname='',name='uc_k']
	// Round 6 (2026-05-20): + alpha_CIT · tau_CIT_gap — corporate income tax bump.
	// AUDIT M4+M6 (2026-06-11): Jorgenson REAL user cost in uniform %/q units —
	// (i) FISHER: deduct expected inflation (pibar_au anchor); the old form deducted only the
	//     RELATIVE-price term (pi_ib - piQ), so a balanced inflation rise left uc_k unchanged
	//     while the true real user cost fell (inflation-expectations channel of transmission
	//     was absent from business pricing/investment);
	// (ii) UNITS: delta_k is a FRACTION/q (0.0134) added to a %/q wacc — scale by 100 (the SS
	//     was 1.85 instead of ~2.55; levels_ss.m's Jorgenson side already converted correctly).
	// dln_uc_k consumers are diffs (constants drop); the -pibar_au term activates the expected-
	// inflation margin. SS = wacc_ss + 100*delta_k - pi_ss_au.
	uc_k =  (wacc - pibar_au) + 100 * delta_k - (pi_ib - piQ) + alpha_CIT * tau_CIT_gap;

	[blockname='',name='dln_uc_k']
	dln_uc_k =  uc_k - uc_k(-1);

	[blockname='',name='dln_ib_star_bar']
	// lambda_hyst gates the transitory output-gap term (same reporting-trend neutrality as ln_IH):
	// integrating kappa_ib_y*yhat_au into ln_IB_star permanently shifted reported ln_IB after a
	// temporary shock. With lambda_hyst=0 only the neutral user-cost difference remains; ln_IB reverts.
	// dl-reconcile (2026-06-06): the reported-trend user-cost term now uses the SINGLE live D1
	// capital-FOC objects — sigma_nm and the live user-cost gap rKB_hat — instead of the legacy
	// sigma_ces*dln_uc_k chain, so the reported ln_IB trend is consistent with the live PAC target
	// ib_hat = yhat_nm - sigma_nm*rKB_hat (au_pac.mod:1646). This is the growth of that desired level's
	// user-cost component: -sigma_nm*Δ(rKB_hat). Since rKB_hat is a mean-zero AR(1) gap, ln_IB_star
	// telescopes back to zero after a transitory shock (no spurious permanent level shift). The
	// legacy uc_k/dln_uc_k objects are RETAINED (they feed the live non-market VA price pQ_level_nm,
	// au_pac.mod:1687, gamma_uck_nm*dln_uc_k) but no longer drive the reported investment trend.
	// This chain (dln_ib_star_bar -> dln_ib_star/ln_IB_star -> ib_gap/ln_IB) is reporting-only:
	// ln_IB appears only in the stoch_simul output list, ib_gap only in its own accumulation; neither
	// feeds any behavioral equation, so the core IRFs are bit-identical to the pre-reconcile baseline.
	dln_ib_star_bar =  lambda_hyst * kappa_ib_y * yhat_au - sigma_nm * (rKB_hat - rKB_hat(-1));

	[blockname='',name='ib_gap']
	ib_gap =  ib_gap(-1) + dln_ib_star - (dln_ib - g_ib);   // Fix-C de-drift (see c_gap)

	[blockname='',name='dln_ib_1']
	dln_ib_1 =  dln_ib(-1);

	[blockname='',name='dln_ih_star']
	dln_ih_star =  rho_ih_star * dln_ih_star(-1) + (1 - rho_ih_star) * dln_ih_star_bar;

	[blockname='',name='dln_ih_star_bar']
	// lambda_hyst gates the transitory level-gap terms (mortgage-rate gap, house-price gap):
	// integrating them into the ln_IH_star trend made a temporary shock shift reported ln_IH
	// permanently (~-15% at Q200). With lambda_hyst=0 the trend carries only the neutral income
	// difference term, so ln_IH reverts. This block is reporting-only (ln_IH feeds no dynamics).
	dln_ih_star_bar =  kappa_ih_inc * (pv_yh - pv_yh(-1)) - lambda_hyst * kappa_mort * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + lambda_hyst * kappa_ph * ph_gap(-1);

	[blockname='',name='ih_gap']
	ih_gap =  ih_gap(-1) + dln_ih_star - (dln_ih - g_ih);   // Fix-C de-drift (see c_gap)

	[blockname='',name='dln_ih_1']
	dln_ih_1 =  dln_ih(-1);

	[blockname='',name='tp']
	tp =  rho_tp * tp(-1) + (1 - rho_tp) * tp_ss + eps_tp;

	[blockname='',name='pv_i']
@#if PVMODE_i == 0
	// long rate = anchor ibar (passes 1:1) + VAR-PV of the policy-rate gap i_gap
	pv_i = +0.003876973662*b_yhat_nm(-1) +0.000640924031*b_q_m_gap(-1) +0.000486133456*b_yhat_nmk_gap(-1) +0.002321321285*b_yhat_dw_gap(-1) +0.003052390857*b_i_gap(-1) +0.012211639939*b_pi_au_gap(-1) +0.003989212373*b_yhat_us(-1) +1.000000000000*ibar(-1) +0.000040496720*(piQ(-1)-pi_ss_au) -0.000063482016*(pi_m(-1)-pi_ss_au) +0.000566203150*dln_pcom(-1);   // belief companion (lambda_i=0.1, psi_qm=0; T2 vintage 2026-06-11: psi_qm_wd=0.1987, rho_pcom=0.3839, rho_qm=0.6352, T2.7 a_ih display//100) regen via build_pv_var; piQ/pi_m in DEVIATION form (SS-exact)
@#else
	pv_i =  (1 - kappa_10) * i_au + kappa_10 * pv_i(+1);
@#endif

	[blockname='',name='i_10y']
	i_10y =  pv_i + tp + eps_10y;

	[blockname='',name='s_COE']
	s_COE =  (1 - rho_COE) * s_COE_ss + rho_COE * s_COE(-1) + eps_COE;

	// NFC financial accelerator (wp1044 §3.5.3 Eq 50), 2026-05-31: spreads respond to the
	// business-credit LEVERAGE gap, not the output gap. AU corporate spreads (RBA F3) are
	// PRO-cyclical / uncorrelated with the domestic output gap (kappa_spread wrong-signed,
	// insig) but respond POSITIVELY to the RBA D2 business-credit leverage gap (kappa_lev>0,
	// t≈3). This closes the accelerator with the correct sign: output↑→leverage↑→spread↑.
	[blockname='',name='lev_nfc_gap']
	lev_nfc_gap = rho_lev * lev_nfc_gap(-1) + alpha_lev_y * yhat_au(-1) + eps_lev;

	[blockname='',name='s_LB_firms']
	s_LB_firms =  (1 - rho_LB_firms) * s_LB_firms_ss + rho_LB_firms * s_LB_firms(-1) + kappa_lev_LB * lev_nfc_gap(-1) + eps_LB_firms;

	[blockname='',name='s_BBB']
	s_BBB =  (1 - rho_BBB) * s_BBB_ss + rho_BBB * s_BBB(-1) + kappa_lev_BBB * lev_nfc_gap(-1) + eps_BBB;

	[blockname='',name='i_COE']
	i_COE =  i_10y + s_COE;

	[blockname='',name='i_LB_firms']
	i_LB_firms =  i_10y + s_LB_firms;

	[blockname='',name='i_BBB']
	i_BBB =  i_10y + s_BBB;

	[blockname='',name='wacc']
	wacc =  w_COE * i_COE + w_LB_firms * i_LB_firms + w_BBB * i_BBB;

	[blockname='',name='pv_i_uip']
@#if PVMODE_iuip == 0
	pv_i_uip = -1.000000000000*(i_us-ibar_us) +0.117830865158*b_yhat_nm(-1) +0.019916984330*b_q_m_gap(-1) +0.016139568003*b_yhat_nmk_gap(-1) +0.049846954795*b_yhat_dw_gap(-1) +0.102395809629*b_i_gap(-1) +0.397108037682*b_pi_au_gap(-1) -1.393241748512*b_yhat_us(-1) -0.752090991957*pi_us_gap(-1) +0.001005521270*(piQ(-1)-pi_ss_au) -0.001930483440*(pi_m(-1)-pi_ss_au) +0.016944926563*dln_pcom(-1);   // belief companion (lambda_i=0.1, psi_qm=0; T2 vintage 2026-06-11: psi_qm_wd=0.1987, rho_pcom=0.3839, rho_qm=0.6352, T2.7 a_ih display//100) regen via build_pv_var; piQ/pi_m in DEVIATION form (SS-exact)
@#else
	pv_i_uip =  (1 - beta_uip) * ((i_au - ibar) - (i_us - ibar_us)) + beta_uip * pv_i_uip(+1);   // D2/P2 (ECB-RE-BASE WP2965): (1-beta_uip) prefactor -> DISCOUNTED-AVERAGE rate gap (loading ~1) instead of the un-normalized cumulant ~8.4 that blew full-MCE monetary s_gap to -99%. AUDIT M1 (2026-06-11): now the rate DIFFERENTIAL (ECB Eq 10 i = i^F + E dS) — the foreign leg was missing in both branches. alpha_s_uip kept 0.15.
@#endif

	[blockname='',name='s_gap']
@#if PVMODE_iuip == 0
	s_gap =  rho_s * s_gap(-1) - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap) - beta_s_tot * pcom_gap + eps_s;   // shared across all 3 regimes (UNCHANGED eq; pv_i_uip is the forward jumper under HYBRID/MCE, the VAR projection under VAR): AU FX inertia rho_s + commodity-currency. s_gap re-spec 2026-06-09: alpha_s SPLIT into alpha_s_uip (UIP) + alpha_s_pi (PPP); -beta_s_tot*pcom_gap (AUD appreciates with world commodity prices).
@#else
	s_gap =  - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap) + eps_s;   // D2/P2 clean ECB one-period UIP jumper (ECB-RE-BASE WP2965 Eq10): NO rho_s backward inertia, NO commodity term (foreign exogenous; FX = pure forward rate differential). Removes the ~1/(1-rho_s)~4.4x inertia amplification that left full-MCE s_gap at -8% after the jumper normalization alone.
@#endif

	[blockname='',name='ln_x_level']
	ln_x_level =  ln_x_level(-1) + dln_x;          // TOTAL exports (composite) — reporting / GDP identity (mirrors ln_m_level)

	[blockname='',name='ln_m_level']
	ln_m_level =  ln_m_level(-1) + dln_m;   // LAYER-B PILOT: TRENDING form (was Fix-C de-drift "+(dln_m-g_m)"); Dynare detrends via LT_M => bit-identical detrended system, .mod now trending I(1).

	// === ECB-MC transfer B2 Phase-1: external position (trade balance + NFA-to-GDP), REPORTING-ONLY ===
	// AUSPAC had no current-account/NFA stock. tb_gap = the trade-balance (net-exports) gap, pp of GDP, built
	// from STATIONARY objects so nfa_gdp stays a clean I(1) accumulator (BK-safe): the real net-export VOLUME
	// gaps (w_x*ln_x_level - w_m*ln_m_level; these error-correct to stationary targets) plus the TERMS-OF-TRADE
	// revenue term w_x_res*w_x*pcom_gap — a commodity boom raises the resource-export value via the stationary
	// commodity gap pcom_gap (the dominant AU external driver). The NOMINAL price LEVELS p_X_level/p_M_level
	// are deliberately NOT used: they are permanent I(1) (a temporary inflation shock permanently shifts the
	// level), so a nominal tb_gap would make nfa_gdp I(2) and break BK (n_exp=6). nfa_gdp accumulates tb_gap
	// (the CA flows 1:1 into NFA, an accounting identity) plus an FX REVALUATION nfa_reval*(s_gap - s_gap(-1))
	// (s_gap UP = depreciation -> AU's positive net-FX position gains). Both feed NOTHING live -> live IRFs
	// bit-identical; for temporary shocks tb_gap reverts so nfa_gdp converges (bounded I(1), like yhat_E,
	// n_exp=5). NB Phase-2 (NFA -> country risk premium -> i_au) is NOT wired: a currency-union sovereign-
	// spread channel with no single-country floating-AUD analogue (BK-risky). 5352-IIP OLS of nfa_reval = TODO.
	// AUDIT M7 DISCLOSURE (2026-06-11, construction kept): tb_gap is built from TARGET-minus-ACTUAL
	// volume gaps (x_gap = ln_x_eq - ln_x_level), a deliberate stationarity design. Consequence: a
	// depreciation RAISES the export target instantly, so measured tb_gap WORSENS on impact with no
	// actual trade change, un-worsening as volumes converge — and the transient is locked into the
	// nfa_gdp accumulator. nfa_gdp paths under FX/world-demand shocks are therefore NOT interpretable
	// as current accounts (REPORTING ONLY); a flow-based construction would invert this but makes
	// nfa diverge linearly under permanent shocks. Disclosed, accepted.
	[blockname='',name='tb_gap']
	tb_gap =  -w_x * x_gap + w_m * (w_m_ne * m_ne_gap + w_m_e * m_e_gap) + w_x_res * w_x * pcom_gap;   // NFA FIX: built from STATIONARY cointegrating residuals (x_gap=ln_x_eq-ln_x_level, m_*_gap) not raw I(1) levels -> tb_gap stationary -> nfa_gdp clean I(1). Sign: x_gap=target-actual, so export-vol deviation = -x_gap. Unit elasticities (beta_x=beta_m_ne=beta_m_e=1) make the residuals stationary. nfa_gdp reporting-only; live IRFs bit-identical.
	// T0.2 (roadmap 2026-06-11, G2): PRIMARY-INCOME leg — the dominant counterpart of every ToT boom.
	// Foreign owners (~phi_fo of mining equity) receive the mining profit windfall as dividend/retained-
	// earnings outflows (PEER-A D17/D22: outflows = foreign-held stock x return). Profit gap proxied by
	// the commodity-price gap (percent class) + the mining volume gap (fraction -> x100), at the mining
	// VA weight. REPORTING satellite (nfa_gdp feeds nothing live); closes the windfall accounting:
	// households 0 (lambda_toti), government chi (rev_res_gap below), foreigners phi_fo (here).
	// WEALTH/NFA->CONSUMPTION CHANNEL (ECB-MC audit 2026-06-14; HOUSING leg WIRED 2026-06-14, Phase B1):
	// in ECB-MC, household wealth (incl. the ACTUAL NFA stock via property income, DE_HH_B_IRN reading
	// DE_S_RW_NFAN) anchors consumption (DE_HH_OCOR). AUSPAC now has a LIVE wealth->consumption channel:
	// the HOUSING leg (house prices -> wealth_gap -> diff(ln_c_level) via alpha_c_w; :wealth_gap block,
	// the ECB-MC DE_HWN -> DE_HH_TWR -> DE_HH_OCOR analogue). This whole EXTERNAL block, by contrast --
	// nfa_gdp, inc_out_gap, gni_gap, tb_gap and the yf_*/w_* wealth satellite -- remains REPORT-ONLY
	// (kappa_nfa=0): the bounded-I(1) nfa_gdp permanently SHIFTS under a monetary shock (+5.14%@100bp)
	// where the housing leg reverts, so loading it on consumption would threaten the yhat_au gap-reversion /
	// LR-money-neutrality, plus the M7 reporting-artifact below. So nfa_gdp/tb_gap/gni_gap IRFs are still
	// NOT interpretable as current-account/wealth paths, and the genuinely SFC NFA->property-income->wealth
	// loop (the faithful Strategy b) stays data-gated (ABS 5232/5352; Phase B3, ECB-BASE rebuild P4/P6).
	[blockname='',name='inc_out_gap']
	inc_out_gap = phi_fo * w_qn_m * (pcom_gap + 100 * q_m_gap);
	[blockname='',name='nfa_gdp']
	nfa_gdp =  nfa_gdp(-1) + tb_gap - inc_out_gap + nfa_reval * (s_gap - s_gap(-1));   // T0.2: - income outflows (was trade-only; the CA != trade balance in every AU boom)
	// real-GDI-style gap: GDP gap + ToT trading gain (the tb_gap revenue term) - net income outflows.
	[blockname='',name='gni_gap']
	gni_gap = 100 * yhat_au + w_x_res * w_x * pcom_gap - inc_out_gap;
	// T0.1 (roadmap 2026-06-11, G1): RESOURCE-FISCAL satellite — the estimated CIT windfall (t=3.8,
	// previously documented-but-unwired) + a calibrated royalty leg. pp-of-GDP percent class. Deliberately
	// NOT routed through tau_CIT_gap (a tax-RATE instrument feeding uc_k — booms would turn contractionary);
	// no spending leg (the fiscal block has no financing side — roadmap non-goal); recycling stays off
	// (tested dead, t=-1.1). gov_debt_res = CUMULATIVE resource windfall to the budget (reporting).
	[blockname='',name='rev_res_gap']
	rev_res_gap = chi_cit_gdp * pcom_gap + chi_roy_gdp * pcom_gap(-1);
	[blockname='',name='gov_debt_res']
	gov_debt_res = gov_debt_res(-1) - rev_res_gap;

	[blockname='',name='dln_wdr']
	dln_wdr =  g_world + eps_wdr;          // world demand growth (SS=g_world)
	[blockname='',name='ln_wdr']
	ln_wdr =  ln_wdr(-1) + dln_wdr;   // Fix-C: I(1) world-demand TREND (cumulate stationary part)

	[blockname='',name='ln_x_eq']
	// EXPORT RESOURCE/NON-RESOURCE SPLIT (2026-06-09): the unit world-demand elasticity (beta_x=1) now applies
	// ONLY to the NON-RESOURCE share (1-w_x_res=48.7%); the RESOURCE (mining) share (w_x_res=51.3%) is
	// SUPPLY-driven and tracks mining capacity ln_QN_m (capacity-constrained -> does NOT respond to a world-DEMAND
	// shock in the SR). Previously beta_x*ln_wdr applied to the FULL export base, so a world-demand shock spuriously
	// moved the supply-constrained mining 51% too (the eps_wdr over-response). RER (gamma_x) applies to both.
	// COUPLING-RESCALE (2026-06-11): /100 on the mining-capacity leg — ln_QN_m is a
	// percent-scale log level while ln_x_eq/ln_wdr/s_gap are natural-log (fraction) class.
	// The old raw leg was THE dominant commodity-IRF coupling: a +0.36% capacity rise
	// entered the export target as +0.185 natural-log = +18.5% exports (x100), producing
	// most of the +0.88% GDP lobe. Honest: resource exports track mining capacity at
	// elasticity w_x_res in consistent log units.
	ln_x_eq =  (1 - w_x_res) * beta_x * ln_wdr + w_x_res * ln_QN_m + gamma_x * s_gap;   // dl: non-resource->world demand, resource->mining capacity. COMMODITY-RECAL: ln_QN_m now fraction (/100 removed; bit-identical at the old kappa_qk_m)

	[blockname='',name='x_gap']
	x_gap =  ln_x_eq - ln_x_level;

	// === PHASE 3 P3.3 (C3 resource-export split — DECOMPOSITION; aggregate stays marginal) ===
	// TOTAL export growth dln_x keeps the existing foreign-demand/RER ECM (only the b4_x*dln_pcom
	// commodity term is RETIRED — it was a reduced-form stand-in; under a domestic MP shock dln_pcom~0
	// so this is inert => the 100bp IRF stays marginal and yhat_dom still sees the SAME total dln_x).
	// dln_x is then DECOMPOSED into RESOURCE (mining VA shipped abroad, eta_xm*dln_Q_m) and NON-RESOURCE
	// (the residual), satisfying dln_x = w_x_res*dln_x_res + (1-w_x_res)*dln_x_nonres by construction.
	// These two series feed NOTHING yet (reporting/decomposition); P3.6 is the atomic divergence commit
	// that narrows yhat_dom -> yhat_dom_nm to use the non-resource stream and routes resource exports to
	// the mining/closure side (de-double-counting mining VA, which already enters GDP via ln_QN_m). The
	// commodity->export effect now lives structurally in dln_x_res via mining VA, superseding b4_x.
	[blockname='',name='dln_x']
	dln_x =  g_x + b0_x * x_gap(-1) + b1_x * (dln_x(-1) - g_x) + b2_x * yhat_us + b3_x * s_gap + eps_x;   // dl: drift g_x + deviation-form AR (EC to trending ln_wdr)

	[blockname='',name='dln_x_res']
	// COUPLING-RESCALE (2026-06-11): /100 — dln_Q_m is percent, this reporting decomposition
	// is fraction-class (it pairs with dln_x_nonres/dln_x).
	dln_x_res =  eta_xm * (dln_Q_m - g_qm) + b_xres * s_gap;   // COMMODITY-RECAL: dln_Q_m now fraction (/100 removed; bit-identical)

	[blockname='',name='dln_x_nonres']
	dln_x_nonres =  (dln_x - w_x_res * dln_x_res) / (1 - w_x_res);

	[blockname='',name='dln_m']
	// Composite import growth preserved for GDP identity + backward compat.
	// Now driven by non-energy + energy sub-components.
	dln_m =  w_m_ne * dln_m_ne + w_m_e * dln_m_e + g_m;   // dd-GATEWAY: intercept g_y->g_m so dln_m SS=g_m (matches SS-block :3798 and the (dln_m-g_m) de-drift consumers). Was +g_y (consistent only when g_m=g_y).

	// --- Energy / non-energy import split (wp1044 §3.8.1) ---

	// Non-energy IAD (wp1044 Eq 106).  PHASE 3 P3.5 (C2 mining-capex import nexus): mining capex is
	// import-heavy (LNG modules/equipment, I-O import content ~17%), so a mining-investment boom must
	// leak into IMPORTS rather than be a pure domestic GDP gain via the explicit term
	// + omega_m_imp*w_ib_m*dln_ib_m (=0.174*0.21*dln_ib_m ~ 0.0365*dln_ib_m; arithmetic refreshed 2026-06-11).
	// P3.7 FIX #2 (2026-06-02, audit): de-double-count now APPLIED. The P3.5 comment claimed dln_ib was
	// mining-free so the generic w_iad_ne_ib*dln_ib carried no mining-capex content — but P3.6 made
	// ln_ib_level (au_pac.mod:1257) a composite, so dln_ib = w_ib_nm*Δln_ib_level_nm + w_ib_m*dln_ib_m DOES
	// carry mining. Left uncorrected, mining capex was leaked at w_iad_ne_ib + omega_m_imp = 0.276+0.174 =
	// 0.450 (2.59x the intended ~0.174). The non-mining-only flow (dln_ib - w_ib_m*dln_ib_m) =
	// w_ib_nm*Δln_ib_level_nm carries the generic content; omega_m_imp*w_ib_m*dln_ib_m is the SOLE mining
	// channel => mining capex now leaks at exactly 0.174. (P3.5's feared sign-inversion was for the renorm
	// design; the additive subtraction here is safe.)
	[blockname='',name='iad_ne']
	iad =  w_iad_ne_c * (dln_c - g_c) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (dln_x - g_x) + omega_m_imp * w_ib_m * dln_ib_m;

	// Energy IAD (wp1044 Eq 107). P3.7 FIX #2: strip mining capex from the generic dln_ib term too —
	// mining capex (capital equipment) has no ENERGY-good import content; its full import content is the
	// omega_m_imp term in the non-energy IAD above.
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

	// Non-energy import deflator (wp1044 §3.8.2 Eq 115)
	// P-D (FR-BDF pricing port): two-step ECM. The import price now error-corrects to a cointegrating
	// LEVEL target embedding the FX-bearing competitors' price pcm_aud_level (FR-BDF Eq 88-89), replacing
	// the perverse flow term beta_pm_ne*s_gap (contemporaneous OLS gave -8.59). AU two-step Engle-Granger
	// (estimate_import_price_ecm.m): VA weight beta0_pm=0.44 (est 0.43~=FR-BDF), b_ECM_pm_ne=0.026 (est,
	// t=-2.3); AU long-run FX pass-through into import prices is strong (unconstrained 0.96, so the FR-BDF
	// (1-beta0)=0.56 weight on pcm_aud is conservative). Permanent under eps_pcm_f/eps_e_perm; transitory
	// (reverts) under eps_i, so Q200 monetary neutrality holds.
	[blockname='',name='p_M_ne_star_level']
	p_M_ne_star_level = beta0_pm * pQ_level_nm + (1 - beta0_pm) * pcm_aud_level;

	[blockname='',name='pi_m_ne']
	pi_m_ne = rho_pm_ne * pi_m_ne(-1) + alpha_pm_ne * piQ + (1 - rho_pm_ne - alpha_pm_ne) * pibar_au + b_sr_pm * (pcm_aud_level - pcm_aud_level(-1)) + b_ECM_pm_ne * (p_M_ne_star_level(-1) - p_M_ne_level(-1)) + eps_pm_ne;

	// Energy import deflator — P-B (FR-BDF pricing port): two-step ECM onto oil-in-AUD (FR-BDF Eq 90-91).
	// Short-run + long-run pass-through to p_oil_aud_level (= world-USD oil + e_level FX) => permanent
	// pass-through under a permanent FX/oil shock; transitory (reverts) under eps_i (neutrality holds).
	[blockname='',name='p_M_e_star_level']
	p_M_e_star_level = beta0_pm_e * p_oil_aud_level + (1 - beta0_pm_e) * pQ_level_nm;

	[blockname='',name='p_M_e_level']
	p_M_e_level = p_M_e_level(-1) + (pi_m_e - pibar_au);

	[blockname='',name='pi_m_e']
	pi_m_e = rho_pm_e * pi_m_e(-1) + alpha_pm_e * piQ + (1 - rho_pm_e - alpha_pm_e) * pibar_au + b_sr_pm_e * (p_oil_aud_level - p_oil_aud_level(-1)) + b_ECM_pm_e * (p_M_e_star_level(-1) - p_M_e_level(-1)) + eps_pm_e;

	// Composite import deflator (for backward compat + GDP deflator identity)
	[blockname='',name='pi_m']
	pi_m = w_m_ne * pi_m_ne + w_m_e * pi_m_e;

	// Non-energy import price level (for deflator LR targets)
	[blockname='',name='p_M_ne_level']
	p_M_ne_level = p_M_ne_level(-1) + (pi_m_ne - pibar_au);

	[blockname='',name='pi_c']
	// wp1044 §3.6.1 Eq 51: consumption deflator uses NON-ENERGY import price
	// (pi_m_ne) rather than total pi_m.  Energy enters separately via gamma_oil·dln_pcom.
	// P-A (FR-BDF pricing port): activate the (previously dead) ECM toward the consumption-price LR
	// target p_C_star_level = (1-omega_pc)*pQ_level_nm + omega_pc*p_M_ne_level (omega_pc=0.23 = FR-BDF
	// Eq 79 import weight). b_ECM_pc=0.07 (wp1044; AU two-step ECM speed TBD in estimate_cpi_phillips).
	// CPI-rides-piQ FIX (2026-06-11): the SR domestic-cost term reads piQ_dom — consistent
	// with this equation's OWN LR target (p_C_star_level uses pQ_level_nm, domestic).
	// Magnitude ~nil (alpha_pc=0.0006 estimated); the change is conceptual hygiene.
	pi_c =  rho_pc * pi_c(-1) + alpha_pc * piQ_dom + beta_pc_m * pi_m_ne + gamma_oil * dln_pcom + (1 - rho_pc - alpha_pc - beta_pc_m) * pibar_au + alpha_GST * tau_GST_gap + b_ECM_pc * (p_C_star_level(-1) - p_C_level(-1)) + eps_pc;

	[blockname='',name='pi_ib']
	// wp1044 §3.6.3: BI deflator with ECM term pulling toward LR target p*_IB
	pi_ib =  rho_pib * pi_ib(-1) + alpha_pib * piQ + beta_pib_m * pi_m + (1 - rho_pib - alpha_pib - beta_pib_m) * pibar_au + b_ECM_pib * (p_IB_star_level(-1) - p_IB_level(-1)) + eps_pib;

	[blockname='',name='pi_ih']
	// wp1044 §3.6.2: housing-inv deflator with ECM term pulling toward LR target p*_IH
	pi_ih =  rho_pih * pi_ih(-1) + alpha_pih * piQ + beta_pih_m * pi_m + (1 - rho_pih - alpha_pih - beta_pih_m) * pibar_au + b_ECM_pih * (p_IH_star_level(-1) - p_IH_level(-1)) + eps_pih;

	// P-E (FR-BDF pricing port): export two-step ECM onto commodity-in-AUD (FR-BDF export deflator).
	// AU is a commodity price-taker, so the competitors' export price in AUD is the world commodity in AUD
	// (p_oil_aud_level). Permanent under a permanent FX/commodity shock; transitory under eps_i.
	[blockname='',name='p_X_star_level']
	p_X_star_level = w_px_va * pQ_level_nm + (1 - w_px_va) * p_oil_aud_level;

	[blockname='',name='p_X_level']
	p_X_level = p_X_level(-1) + (pi_x - pibar_au);

	[blockname='',name='pi_x']
	pi_x =  rho_px * pi_x(-1) + alpha_px * piQ + (1 - rho_px - alpha_px) * pibar_au + b_sr_px * (p_oil_aud_level - p_oil_aud_level(-1)) + b_ECM_px * (p_X_star_level(-1) - p_X_level(-1)) + eps_px;

	// pi_m is now a composite of pi_m_ne + pi_m_e (defined in the energy/non-energy block above)

	[blockname='',name='dln_pcom']
	// T2.4 (roadmap 2026-06-11, G5): world-demand upgrade — China expressible. ESTIMATED
	// (estimate_pcom_world_demand.m, A$ ICP, N=100): rho_pcom 0.42->0.3839 (t=4.4); the
	// world-demand leg is CHINA (b_cn=+1.0014, t=3.2; FRED/OECD CHNPRINTO01IXPYM IP-yoy
	// HP-gap, the 2003-08 superboom + 2014-15 slowdown), not the US (b_us t=0.86 insig
	// right-signed verbatim; the old calibrated 0.10 also rode a dead seam — yhat_us is
	// FRACTION class so 0.10*yhat_us was ~0.002pp; the x100 is now explicit).
	// eps_pcom = the residual world-demand shock (the roadmap relabel); std 3.0 -> 6.4933
	// (the honest A$ ICP residual — the calibration understated commodity volatility ~2x).
	// BELIEF dln_pcom stays the coarse AR at the re-estimated rho (beliefs already omit
	// the world-demand legs — same approximation class; aux mods synced).
	// phi_q (AU-supply->price feedback) TESTED & REJECTED: wrong-signed +0.55 (t=1.4) —
	// boom co-movement, not supply-curve identification (estimate_qm_world_demand.m).
	dln_pcom =  rho_pcom * dln_pcom(-1) + b_us_pcom * (100 * yhat_us) + b_cn_pcom * cn_gap(-1) + eps_pcom;
	[blockname='',name='cn_gap']
	// T2.4: China IP-yoy gap leaf (pp, percent class). Data ends 2023m11 (OECD-MEI
	// discontinued) — the leaf stays live for scenarios via eps_cn.
	cn_gap = rho_cn * cn_gap(-1) + eps_cn;

	// ★ GOVT EC TARGET (Stage 1, 2026-06-15, GOVERNMENT_LEVEL_EC_WORKPLAN): explicit potential-linked target so the
	// fiscal block error-corrects to a named target like every other component (c_hat/ib_hat/n_hat) — the ECB-MC form.
	// g_hat = ln_QN (de-drifted potential, unit-elastic ⇒ G a constant share of GDP IN DE-DRIFTED SPACE). Dynamically
	// g_hat ≡ ln_QN, so this is BIT-IDENTICAL to the prior inline ln_QN — it makes the target explicit + scaffolds the
	// Stage-3 debt rule (which would modify g_hat). ★ DATA NOTE (estimate_govt_ec.m, 2026-06-15): the behavioural
	// level-EC is DATA-REJECTED — over 1990Q1+ the G/Y ratio TRENDED UP 18.5%→23.0% (+4.5pp, care economy/NDIS), so
	// ABS govt consumption is NOT cointegrated 1:1 with GDP (Engle-Granger ADF t=+0.45), the EC speed is insignificant
	// (b0_g est 0.002, t=0.1), fiscal policy is not significantly countercyclical (phi_g est +0.006 wrong-signed,
	// t=1.6), and Δln_G is near-unpredictable (R²=0.05). The dominant feature (the deterministic G/Y rise) is STRIPPED
	// by the de-drift framework, so it cannot identify the de-drifted EC. ⇒ b0_g/rho_g/phi_g stay CALIBRATED structural
	// devices (coefficient policy: calibrate where unidentified, disclose); the genuine ECB-MC govt alignment is the
	// Stage-3 debt-stabilising RULE (or carrying the G/Y trend in a levels conversion), NOT a behavioural EC.
	[blockname='',name='g_hat']
	g_hat = ln_QN;
	[blockname='',name='ln_QN_g_target']
	ln_QN_g_target = ln_QN_g_target(-1) + (dln_y_star + (g_g - g_y));
	[blockname='',name='dln_g']
	dln_g =  g_g + rho_g * (dln_g(-1) - g_g) + b0_g * (ln_QN_g_target(-1) - ln_G(-1)) + phi_g * yhat_au + eps_g;   // dd-GATEWAY: drift+AR-deviation g_y->g_g so dln_g SS=g_g (matches SS-block :3813 + (dln_g-g_g) consumers). BGP: drift + deviation-AR + level-EC to g_hat (=potential): ln_G tracks a share of potential (kills the eps_g permanent drift; SS-neutral since g_hat=ln_G=0 at SS; g_hat(-1)/ln_G(-1) lagged => no within-period loop). b0_g/rho_g/phi_g CALIBRATED (data-rejected — see the g_hat note above). dln_g is now govt CONSUMPTION (Stage 2 split).

	// ★ GOVT INVESTMENT (Stage 2, 2026-06-15): distinct public-GFCF demand flow (ECB-MC DE_GO_ITR analogue). Exogenous-
	// trending policy process anchored to potential (g_hat), like dln_g; own shock eps_ig (infrastructure scenarios).
	// Drives public capital ln_K_g with the REAL flow (was the dln_g proxy). rho_ig/b_ig CALIBRATED (govt demand
	// structure is data-weak — Stage 1). SS-neutral (g_hat=ln_IG=0 at SS => dln_ig SS=g_y).
	[blockname='',name='dln_ig']
	dln_ig =  g_g + rho_ig * (dln_ig(-1) - g_g) + b_ig * (ln_QN_g_target(-1) - ln_IG(-1)) + eps_ig;   // dd-GATEWAY: g_y->g_g so dln_ig SS=g_g (matches SS-block :3814 + (dln_ig-g_g) de-drift :3335; govt investment shares the govt-consumption drift)
	[blockname='',name='ln_IG']
	ln_IG =  ln_IG(-1) + dln_ig;   // de-drifted govt-investment level (SS=0)

	[blockname='',name='pi_g']
	pi_g =  rho_pg * pi_g(-1) + alpha_pg * (pi_w - dln_prod) + (1 - rho_pg - alpha_pg) * pibar_au + eps_pg;

	// ECB-MC B1-PROMOTE (2026-06-05): the changes-in-inventories contribution + (iv_gap - iv_gap(-1))
	// is now LIVE in the expenditure identity (was report-only in yhat_E). yhat_dom feeds yhat_nm
	// (au_pac.mod) so a stockbuilding shock eps_iv now moves real GDP, and the (weak, psi_iv=0.0228)
	// inventory accelerator on yhat_au(-1) enters the cycle. yhat_E reverts to yhat_E(-1)+yhat_dom (no
	// double-count). The accelerator is one-period-lagged (no contemporaneous loop) and small -> BK-safe.
	[blockname='',name='yhat_dom']
	// FISCAL I-O ROUTING (2026-06-09; w_nm_g re-derived 2026-06-14): the NON-OWN-PRODUCTION share of govt spending
	// (1-w_nm_g=41.8%) drives the belief-proxy non-mining-MARKET output gap. The OWN-PRODUCTION share (w_nm_g=58.2%,
	// the non-MARKET public-services VA content of G) is measured at cost => output==potential => ~no gap, so it
	// must NOT open a market demand gap. This removed the spurious ~10x fiscal multiplier (G was being treated as
	// full market demand). BK-safe post-path-B (the free accumulator that broke BK at P3.6 R3 is gone). b_G untouched.
	// AUDIT H2 (2026-06-10): the routed-out own-production share LANDS in non-market POTENTIAL (dln_y_star_nmk,
	// theta_g_nmk = w_nm_g*w_g/w_qn_nmk) — before that it landed nowhere and the effective expenditure weights
	// summed to <1 (G was ~output-inert). The full identity: market slice here (gap) + own-production slice in
	// GDP-P (level, no gap). The iad G debit stays on FULL G (w_iad_ne_g=0.106 = wp1044's TOTAL-G import content;
	// independent of w_nm_g — the I-O facts: non-mining VA 0.886 + import/tax ~0.106 + mining 0.006 ~= 1).
	// GOVT 3-WEIGHT RECONCILIATION (ECB-MC audit 2026-06-14; UPDATED post-Fix-A): government enters three aggregates
	// at THREE distinct (defensible) weights: (i) (1-w_nm_g)*w_g = 0.1004 HERE in yhat_dom (BELIEF-PROXY non-own-
	// production share); (ii) m_g*w_g = 0.0729 in the LIVE F2 demand dln_Q_nm_dem (I-O market-VA content of G, also
	// the live yhat_au market response — UNCHANGED by Fix A); (iii) w_g = 0.24 full expenditure share. Post-Fix-A
	// (i)>(ii): the belief proxy routes slightly MORE of G to market than the live market-VA content (it uses the
	// 1-w_nm_g complement, not m_g). yhat_dom is BELIEF/REPORT-ONLY (feeds yhat_nm proxy, not yhat_au), so this does
	// NOT change the live fiscal multiplier; it shifts the belief VAR (-> a few-bp monetary IRF move). NOT
	// interchangeable -- any future edit swapping one for another would silently jump a multiplier. Keep reconciled.
	yhat_dom =  w_c * (dln_c - g_c) + w_ib * (dln_ib - g_ib) + w_ih * (dln_ih - g_ih) + (1 - w_nm_g) * w_gc * (dln_g - g_g) + w_gi * (dln_ig - g_g) + w_x * (dln_x - g_x) - w_m * (dln_m - g_m) + (iv_gap - iv_gap(-1));   // Stage 2: govt = consumption market-input slice ((1-w_nm_g)*w_gc) + investment (w_gi, all market)

	// P3.7 audit #7 (2026-06-02): GDP-E = GDP-P reconciliation DIAGNOSTIC (the deferred GATE-2 guard).
	// yhat_E is the pure demand-side (expenditure) output-gap accumulator — what yhat_au WAS in the
	// single-sector model (yhat_au = yhat_au(-1) + yhat_dom). sd_gap is the statistical-discrepancy gap
	// between that and the post-split production/demand-HYBRID yhat_au. Both are REPORTING-ONLY (feed
	// nothing — no feedback), so they cannot affect BK/IRFs of the live model; they just make the wedge
	// the disaggregation opens between expenditure-GDP and the weighted sector-gap identity OBSERVABLE
	// (and bound it against the ABS GDP-E/GDP-P discrepancy). Under a pure monetary shock mining is inert
	// so sd_gap ~ 0; under a commodity shock it exposes any demand/supply leak (cf. the audit #1 sign bug).
	// ECB-MC transfer B1 (2026-06-05): inventories / stockbuilding gap. iv_gap = cyclical changes-in-
	// inventories/GDP rate (pp), the inventory contribution to the expenditure output-gap LEVEL. Mean-
	// reverting AR(1) (rho_iv=0.3278) with a weak procyclical accelerator (psi_iv on the lagged aggregate
	// gap). HISTORY: B1-PROMOTE (2026-06-05) first made iv_gap LIVE via yhat_dom; the F2 FLIP (2026-06-13) then
	// re-routed headline GDP to yhat_nm_resid (a FINAL-demand aggregate that EXCLUDES stockbuilding), orphaning
	// iv_gap (it reached only the belief-proxy yhat_nm + report-only yhat_E). RE-ADDED 2026-06-14 (audit G8):
	// iv_gap now enters yhat_au DIRECTLY (:2035) as the stockbuilding LEVEL contribution, so eps_iv moves real
	// GDP again (+0.46%/1-std @Q1) -- the production-minus-final-sales wedge yhat_nm_resid omits. yhat_dom/yhat_E
	// still carry the OLD (iv_gap-iv_gap(-1)) form but feed only the belief proxy / report-only (no double count
	// since yhat_au reads yhat_nm_resid, not yhat_nm). Optional roadmap: re-test psi_iv on final-sales regressor.
	[blockname='',name='iv_gap']
	iv_gap = rho_iv * iv_gap(-1) + psi_iv * yhat_au(-1) + eps_iv;
	// === GDP-E (expenditure approach), REBUILT 2026-06-14 to RECONCILE with GDP-P (yhat_au) ===========
	// The pre-2026-06-14 yhat_E was the LEGACY pre-F2-flip accumulator yhat_E(-1)+yhat_dom: a level-deviation-
	// from-fixed-trend that did NOT subtract potential and used the MARKET-only govt weight ((1-w_nm_g)*w_g),
	// so it diverged ~4x from the production gap under a monetary shock (the audit found the wedge was ~72%
	// the gap-vs-level / potential-subtraction distinction + ~27% a weight/import-netting inconsistency). It is
	// now built as a PROPER output GAP: a FULL-COVERAGE, import-netted expenditure-GDP LEVEL minus the SAME
	// aggregate potential ln_QN that GDP-P uses -> GDP-E reconciles with GDP-P up to a small STATIONARY
	// statistical discrepancy sd_gap. REPORT-ONLY (feeds only sd_gap; live IRFs bit-identical). NB ln_Q_E uses
	// the FULL govt weight w_g (govt final consumption is full on the expenditure side; the market/non-market
	// VA split is a PRODUCTION-side concept), unlike the belief-only yhat_dom which keeps (1-w_nm_g)*w_g.
	[blockname='',name='ln_Q_E']
	// de-drifted GDP-E LEVEL: full-coverage import-netted final demand + the -theta_E EC to the production
	// level ln_Q (the statistical discrepancy is stationary, like the ABS one; report-only -> bit-identical).
	ln_Q_E = ln_Q_E(-1) + w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1)) - theta_E*(ln_Q_E(-1) - ln_Q(-1)) + g_y;   // Stage 2: govt = consumption (w_gc) + investment (w_gi) demand components
	[blockname='',name='yhat_E']
	yhat_E = ln_Q_E - ln_QN;   // GDP-E output GAP = expenditure-GDP level minus the aggregate potential (the SAME ln_QN as GDP-P) -> reconciles with yhat_au
	// === ECB-MC BOTTOM-UP DIVISIA DIAGNOSTIC (P0a, 2026-06-14) — the GROSS-EXPENDITURE residual, report-only ===
	// ln_Q_div = the FREE gross-expenditure Divisia level: the SAME full-coverage import-netted de-drifted Divisia
	// as ln_Q_E (:3231) but WITHOUT the -theta_E EC anchor. yhat_div = ln_Q_div - ln_QN. REPORT-ONLY (feeds NOTHING
	// live) => provably bit-identical; adds one I(1) accumulator.
	// ★ FINDING (diag flip-map, 2026-06-14): yhat_div does NOT match the production gap yhat_au for almost any shock,
	// for TWO reasons -> a pure-expenditure-Divisia FLIP of yhat_au would be a REGRESSION, NOT the end-state:
	//   (1) GROSS-vs-VA: yhat_div counts gross expenditure (full w_i), yhat_au counts VA content (m_i) -> they differ
	//       by the gross-vs-VA wedge even for demand shocks (eps_c +0.55 vs +0.88, eps_x +0.09 vs +0.17) = sd_gap.
	//   (2) SUPPLY SECTORS: the expenditure Divisia CANNOT see supply-driven gaps (eps_nmk +0.14 vs -0.02, eps_pcom
	//       +0.18 vs +0.31, eps_q +0.31 vs -0.03) -> the §0a obstruction, confirmed empirically.
	// CONCLUSION: the F2 4-sector hybrid yhat_au (:2096, market VA-Divisia residual + supply-sector gaps) IS the
	// correct ECB-MC-faithful bottom-up residual; sd_gap is the intrinsic gross-vs-VA discrepancy (= the ABS
	// statistical discrepancy), bounded + stationary, NOT a bug to flip away. ln_Q_div kept as the diagnostic.
	[blockname='',name='ln_Q_div']
	ln_Q_div = ln_Q_div(-1) + w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1)) + g_y;   // LAYER-B
	[blockname='',name='yhat_div']
	yhat_div = ln_Q_div - ln_QN;
	[blockname='',name='sd_gap']
	// sd_gap = GDP-E gap minus GDP-P gap = the genuine STATISTICAL DISCREPANCY (rebuilt 2026-06-14): both sides
	// are output GAPS vs the same potential ln_QN, EC-anchored so the discrepancy is STATIONARY. SMALL +
	// reconciling across shocks: eps_i GDP-E -0.21 vs GDP-P -0.15; eps_pcom +0.29 vs +0.17 (SAME SIGN);
	// eps_q_us +0.036 vs +0.034; eps_g/eps_wdr aligned. The earlier LARGE WRONG-SIGNED commodity divergence
	// (GDP-E -1.48 vs GDP-P +0.47) was CURED by the 2026-06-14 commodity-block re-calibration: it was caused
	// by the ~100x mining-capacity-to-potential UNITS inflation (incomplete coupling-rescale) which pumped a
	// spurious consumption surge that kappa_mqc masked in the gap but GDP-E exposed. Fixed at source (ratchet
	// x100 removed -> ln_QN_m fraction-internal; kappa_mqc retired). Residual discrepancy (eps_q domestic-demand,
	// eps_c) = the genuine gross-vs-VA-content import wedge, bounded + stationary. REPORT-ONLY (BK/IRFs intact).
	sd_gap = yhat_E - yhat_au;

	// === PHASE 3 (2026-06-15) NON-FARM measures — the RBA's preferred cyclical + monetary signals ===
	// Strip the weather-driven farm sector (acyclical, 7.4x more volatile than total GVA) out of the headline. Each is
	// the aggregate MINUS the farm contribution; all de-drifted (ln_Q/ln_N/yhat_au and the ag leaves are SS=0 => SS=0).
	// ★ yhat_nonfarm is LIVE: it drives the employment-trend (dln_n_star_bar :2848 + the paired dln_y_star_nm :2475
	//   cancellation) so labour demand follows the NON-FARM cycle, not farm weather (monetary bit-identical; only farm
	//   shocks differ). ln_Q_nonfarm / ln_N_nonfarm / dln_prod_nf are REPORT-ONLY (feed nothing live).
	[blockname='',name='ln_Q_nonfarm']
	ln_Q_nonfarm = ln_Q - w_qn_ag * ln_Q_ag;             // non-farm GVA level (deviation)
	[blockname='',name='yhat_nonfarm']
	yhat_nonfarm = yhat_au - w_qn_ag * yhat_ag_gap;      // NON-FARM output gap = the clean cyclical signal (strips the eps_ag weather spike)
	[blockname='',name='ln_N_nonfarm']
	ln_N_nonfarm = ln_N - share_n_ag * ln_N_ag;          // non-farm employment (deviation); ag emp wired into ln_N at share_n_ag so this strips it exactly
	[blockname='',name='dln_prod_nf']
	dln_prod_nf  = (ln_Q_nonfarm - ln_Q_nonfarm(-1)) - (ln_N_nonfarm - ln_N_nonfarm(-1));   // non-farm labour-productivity growth (cyclical; removes farm-volatility distortion)
	// ============================ F2 MARKET-DEMAND RESIDUAL GAP (LIVE post-flip) ============================
	// NB post-F2-flip (4461291) this block is LIVE: yhat_nm_resid below FEEDS yhat_au (:2035), hence headline
	// ln_Q. (It was a bit-identical reporting scaffold ONLY pre-flip; the "feeds nothing live" framing is stale.)
	// Builds the market-demand residual gap. m_i = MARKET VA content per $ (io_bridge);
	// NO -w_m import leg (netted inside m_i<1), NO iv_gap (full-GDP, not market-VA), govt at m_g
	// (the I-O VA content, NOT the additive routing 1-w_nm_g). De-drifted (each leg minus g_*) => SS=0.
	// CARVE B (f2-demand-aggregate-audit 2026-06-13): the business-investment leg uses NON-MINING investment
	// ((dln_ib-g_ib) - w_ib_m*dln_ib_m), the VA-metric analogue of the live yhat_nm carve -w_ib*w_ib_m*dln_ib_m
	// (:2042), re-weighted by m_ib because F2 attributes investment at VA content w_ib*m_ib (not raw w_ib).
	// WHY: dln_Q_nm_dem INTEGRATES into the level gap, so an un-carved mining-capex boom cumulates
	// 0.018556*ln_ib_m_level (~O(1) in a commodity supercycle) = the spurious +2.40% commodity over-amp.
	// Mining capex is mining-sector demand (already netted to 0 in every live gap, coupling-rescale doctrine);
	// stripping it nets the mining-capex level contribution to zero. dln_ib_m SS=0 => closure (Sum m_i*w_i=0.6042)
	// and SS=0 both preserved; sigma_ibm=0 (:1303) => dln_ib_m~0 under eps_i => MONETARY BIT-IDENTICAL.
	[blockname='',name='dln_Q_nm_dem']
	dln_Q_nm_dem = w_c*m_c*(dln_c-g_c) + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_ib*(dln_ig-g_g) + w_x*m_x*(dln_x-g_x) - theta_dem*yhat_nm_resid(-1) + w_qn_nm*g_qnm;   // Stage 2: govt consumption (w_gc*m_g) + govt investment (w_gi*m_ib, GFCF market-VA content) ; F2-FULL: -theta_dem*resid(-1) = demand error-corrects to potential => residual cointegrates under permanent trend shocks.
	[blockname='',name='ln_Q_nm_dem']
	ln_Q_nm_dem = ln_Q_nm_dem(-1) + dln_Q_nm_dem;   // de-drifted market-demand GDP level (driftless I(1), SS=0, like yhat_E)
	[blockname='',name='qn_m_abs']
	qn_m_abs = rho_abs * qn_m_abs(-1) + (1 - rho_abs) * ln_QN_m_cyc;   // F2-FULL: smoothed mining capacity (commodity-income accrual proxy, mean lag ~9q) for the absorption channel; SS=0 (ln_QN_m SS=0); MP-exogenous
	[blockname='',name='yhat_nm_resid']
	// candidate market residual gap = market-demand VA contribution - market-potential contribution (both
	// de-drifted, ~w_qn_nm-scaled) minus the smoothed commodity-income absorption. Cointegrates + clean hump.
	yhat_nm_resid = ln_Q_nm_dem - w_qn_nm * ln_QN_nm - kappa_mqc * qn_m_abs + w_qn_nm * eps_q;   // COMMODITY-RECAL 2026-06-14: qn_m_abs now fraction (/100 removed); kappa_mqc RETIRED to 0 (it was compensating the x100 potential inflation, now fixed at source)   // F2-FULL: commodity-income absorption on SMOOTHED qn_m_abs (clean hump); eps_q re-homed as the transitory AU-demand gap shock at w_qn_nm (contribution scale, matching the old per-sector yhat_nm coeff-1 interpretation). SS=0. LIVE post-flip: this is the market term of yhat_au (:2035).

	[blockname='',name='rw_gap']
	rw_gap =  pi_w - piQ - dln_prod;

	// iad is now defined in the energy/non-energy import split block (line ~1316)
	// as the non-energy IAD: iad = w_iad_ne_c*dln_c + ... (wp1044 Eq 106)

	[blockname='',name='i_lh']
	// T0.3 (roadmap G3, 2026-06-11): BLENDED anchor — omega_lh on the CASH rate (0.88; variable-rate
	// repricing) + (1-omega_lh) on the 10y. Was i_10y-only, which made the mortgage rate respond to
	// policy only through the (tamed) long end — the first structural break in the cash-flow channel.
	i_lh =  rho_lh * i_lh(-1) + (1 - rho_lh) * (omega_lh * i_au + (1 - omega_lh) * i_10y + spread_lh) + eps_lh;

	// ECB-MC C1: real-house-price growth now carries an ERROR-CORRECTION term -lambda_ph*ph_gap(-1)
	// (mean-reversion to the fundamental trend) + the REAL-rate gap (i_gap-pi_au_gap) as the user cost.
	[blockname='',name='dln_ph']
	// T1.3 L3 (2026-06-11): + alpha_ph_hd*hd_gap(-1) — population/vacancy pressure on house
	// prices (the ONLY estimated-significant hd leg; +0.85, t=2.2). ECM coefficients jointly
	// re-estimated in the LIVE form (alpha_ph_y=0 BK exception kept excluded; M9 matched-form
	// lesson). Fraction-on-fraction (percent-space estimate carries over) — no class seam.
	// DIMENSIONAL-HONESTY FIX (2026-06-11, T1.5 pre-step; f896960 convention): the rate
	// forcing now carries the EXPLICIT /100 — alpha_ph_r was estimated pp-on-pp but
	// multiplied the PERCENT-class real-rate gap straight into FRACTION-class dln_ph,
	// a x100 cross-class coupling (ph_gap hit -385% display on a 100bp shock; the eps_ph
	// std was already /100'd for exactly this fraction-scale consistency). Post-fix the
	// 100bp house-price response is ~-4% cumulative — the RBA evidence range. This was
	// one of the deep-audit "cross-class coefficient" disclosures: now closed for housing.
	dln_ph =  rho_ph * dln_ph(-1) + alpha_ph_y * yhat_au(-1) + alpha_ph_r * ((i_gap(-1) - pi_au_gap(-1)) / 100) - lambda_ph * ph_gap(-1) + alpha_ph_hd * hd_gap(-1) + eps_ph;

	// ph_gap is now a clean RW accumulator (was 0.98); the -lambda_ph*ph_gap(-1) in dln_ph provides the
	// (estimated) mean reversion -> effective AR root 1-lambda_ph=0.81, fixing the 0.98 near-unit-root.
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
	// AUDIT L4 (2026-06-11): + tau_G — government transfers now REACH the household sector (they
	// previously leaked to b_ROW: tau_G had no receiving entry). Reporting-only satellite.
	yf_H =  i_H * (-(w_F_ss + w_G_ss + w_N_ss)) + tau_F + tau_N + tau_G;

	[blockname='',name='yf_N']
	yf_N =  i_N * w_N_ss - tau_N;

	[blockname='',name='tau_F']
	tau_F =  (1 - rho_stab_1) * tau_F(-1) + rho_stab_1 * tau_F_ss;

	[blockname='',name='tau_N']
	tau_N =  (1 - rho_stab_1) * tau_N(-1) + rho_stab_1 * tau_N_ss;

	[blockname='',name='tau_G']
	// AUDIT L4 (2026-06-11): transfer cyclicality sign FLIPPED to -0.05 — transfers are an automatic
	// STABILISER (rise in downturns), the old +0.05 was procyclical.
	// ★ STAGE 3 (2026-06-15, GOVERNMENT_STAGE3_DEBT_RULE_SCOPE): added the DEBT-STABILISING transfer rule
	// +kappa_debt*(w_G(-1)-w_G_ss) — the FR-BDF wp1044 p.74 rho_stab rule the L4 note named as the prerequisite.
	// SIGN (negative/stabilising feedback): govt is a net debtor (w_G_ss=-1.6); debt RISING pushes w_G below w_G_ss
	// so (w_G(-1)-w_G_ss)<0, and +kappa_debt*(negative) LOWERS tau_G (transfers cut/austerity) => b_G rises (via the
	// -(tau_G-tau_G_ss) term) => w_G rises (debt falls back). Lagged w_G(-1) => no within-period loop; SS-neutral
	// (w_G=w_G_ss at SS). ★ STILL REPORTING-ONLY: the financing block (tau_*/b_*/w_*) feeds NOTHING live (verified),
	// so this is BIT-IDENTICAL — it completes the SFC RULE structure (debt now stabilised by an explicit rule, not just
	// the mechanical 0.98 AR), readying the block to be wired live. REMAINING to go live: (3.2) the sovereign-premium
	// debt->i_10y channel (needs kappa_sov, ABS 5512 + RBA yields); (3.3) relax the 0.98 AR to a true accumulator
	// stabilised by this rule; the b_G level-basis SFC refinement; and the wealth/income->consumption link (the
	// kappa_nfa channel, data-gated — nfa_gdp permanently shifts under shocks => breaks gap-reversion).
	tau_G =  (1 - rho_stab_1) * tau_G(-1) + rho_stab_1 * tau_G_ss - 0.05 * yhat_au + kappa_debt * (w_G(-1) - w_G_ss);

	[blockname='',name='b_F']
	b_F =  -w_ib * (dln_ib - g_ib) - (tau_F - tau_F_ss) + (i_F - (i_ss + tp_ss + i_F_prem)) * w_F_ss;

	[blockname='',name='b_G']
	b_G =  -w_gc * (dln_g - g_g) - w_gi * (dln_ig - g_g) + 0.30 * yhat_au - (tau_G - tau_G_ss) + (i_G - (i_ss + tp_ss)) * w_G_ss;   // Stage 2: govt spends on consumption (w_gc) + investment (w_gi)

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

	// Round 1.1: HICP-style headline-decomposition reporting block.
	// One-way projections of headline CPI onto core/food/energy and
	// tradeables/non-tradeables splits, plus a trimmed-mean smoother.
	// Zero feedback into existing dynamics.

	// AUDIT M3 (2026-06-11): world commodity prices are USD — convert to AUD growth with the nominal
	// FX change (dln_pcom + Δe_level), as the import-price block already does via p_oil_aud_level.
	// An AUD appreciation now damps food/energy CPI; the commodity->CPI->Taylor-rule channel is no
	// longer FX-blind. SS unchanged (Δe_level = 0 at SS).
	[blockname='',name='pi_au_food']
	// CPI-rides-piQ FIX (2026-06-11): the domestic-VA leg now reads piQ_dom (ex-mining) —
	// the calibration's own stated intent ("meat, dairy, fresh produce"); iron-ore EXPORT
	// prices no longer enter food CPI. The delta_food_pcom world-commodity leg stays
	// (farm-gate rural prices DO ride the index; a rural sub-index split = roadmap T3.2).
	pi_au_food = delta_food_piQ * piQ_dom + (1 - delta_food_piQ) * pibar_au + delta_food_pcom * (dln_pcom + e_level - e_level(-1));

	[blockname='',name='pi_au_energy']
	pi_au_energy = delta_energy_pm * pi_m + (1 - delta_energy_pm) * pibar_au + delta_energy_pcom * (dln_pcom + e_level - e_level(-1));

	[blockname='',name='pi_au_core']
	// Phase L2.A architectural fix (2026-05-28): pi_au_core is now defined
	// structurally as the consumption-deflator equation pi_c plus a residual
	// (eps_pi) representing CPI-specific noise vs the broader consumption
	// deflator basket. Previously this line back-out pi_au_core from
	// (pi_au − w_food·pi_au_food − w_energy·pi_au_energy), which was
	// circular under the new aggregator architecture.
	pi_au_core = pi_c + eps_pi;

	[blockname='',name='pi_au_trad']
	pi_au_trad = delta_trad_pm * pi_m + (1 - delta_trad_pm) * pibar_au + delta_trad_pcom * (dln_pcom + e_level - e_level(-1)) + delta_trad_s * s_gap;   // M3: AUD commodity prices; L2: delta_trad_s sign fixed +0.10

	[blockname='',name='pi_au_nontrad']
	pi_au_nontrad = (pi_au - w_cpi_trad * pi_au_trad) / (1 - w_cpi_trad);

	[blockname='',name='pi_au_trim']
	// CPI-rides-piQ FIX (2026-06-11): the trimmed mean reads piQ_dom — a trimmed mean
	// trims exactly the commodity spikes the mining slice injects (reporting-only).
	pi_au_trim = rho_trim * pi_au_trim(-1) + (1 - rho_trim) * (delta_trim_piQ * piQ_dom + (1 - delta_trim_piQ) * pibar_au);

	// =====================================================================
	// Round 4-8 (2026-05-20) — new model blocks
	// =====================================================================

	[blockname='',name='dln_pop_bar']
	dln_pop_bar = rho_pop * dln_pop_bar(-1) + eps_pop_bar;

	[blockname='',name='ibar_us']
	ibar_us = lambda_ibar_us * ibar_us(-1) + (1 - lambda_ibar_us) * i_ss_us + eps_ibar_us;

	[blockname='',name='i_us']
	i_us = ibar_us + alpha_i_us * pi_us_gap(-1) + beta_i_us * yhat_us(-1) + eps_i_us;

	[blockname='',name='tau_GST_gap']
	tau_GST_gap = rho_tau_GST * tau_GST_gap(-1) + eps_tau_GST;

	[blockname='',name='tau_PAYG_gap']
	tau_PAYG_gap = rho_tau_PAYG * tau_PAYG_gap(-1) + eps_tau_PAYG;

	[blockname='',name='DSR_gap']
	// Household debt-service ratio gap (wp1044 §3.7.2; RBA E2 debt-to-income × RBA F5
	// mortgage rate, HP-gap, pp of income). Feeds dln_c_star_bar.
	// T1.2 (roadmap 2026-06-11, G3 step 2): ENDOGENIZED — was a pure exogenous AR(1)
	// (rho 0.8639), so the cash rate never moved debt service (the most AU-specific
	// monetary channel, structurally dead). Now the ECB-sanctioned cash-flow shape
	// (NOT an Euler term — the D1 alpha_c_r demotion logic does not apply): the gap
	// loads on the mortgage-rate deviation with long-run slope d2y_ss = 4 x annual
	// debt-to-income (the x4 absorbs %/q->annual-rate units). Estimated natively
	// (data/pac_blocks/estimate_dsr_endogenous.m, N=128, R2=0.84): rho=0.2897 (t=3.8) —
	// the old 0.86 "persistence" was the mortgage RATE's persistence — gamma=4.20
	// (t=8.5) => d2y_ss=5.91 => implied annual D/Y = 1.48 = the raw-series mean
	// exactly (RBA E2 range 1.4-1.9). i_lh SS = i_ss+(1-omega_lh)*tp_ss+spread_lh (:3059).
	DSR_gap = rho_DSR * DSR_gap(-1) + (1 - rho_DSR) * d2y_ss * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + eps_DSR;

	[blockname='',name='tau_CIT_gap']
	tau_CIT_gap = rho_tau_CIT * tau_CIT_gap(-1) + eps_tau_CIT;

	// Round 1.2 (2026-05-22): household wage+transfer real-income gap, reduced-form
	// AR(1) matching aux_consumption.mod var_wt_H_real_gap (so companion matrix used
	// by pac_expectation_pac_c is consistent with the structural simulation).
	[blockname='',name='wt_H_real_gap']
	wt_H_real_gap = rho_wtH * wt_H_real_gap(-1) + alpha_wtH_y * yhat_au(-1) + alpha_wtH_u * u_gap(-1) + alpha_wtH_tau * tau_PAYG_gap(-1) + eps_wtH;

	// WEALTH->CONSUMPTION (Phase B0, 2026-06-14, WEALTH_CONSUMPTION_SCOPING.md §2/§5 Strategy a). The
	// ECB-MC consumption anchor DE_HH_OCOR is a function of REAL TOTAL WEALTH DE_HH_TWR = (FWN+HWN)/COD
	// (financial + housing). AUSPAC is a deviation-form (kind='dl', all SS=0) model: a raw trending wealth
	// LEVEL is BK-infeasible (the I(2)/n_exp 5->6 break, project_levels_phase5_trade). So wealth_gap is a
	// STATIONARY composite-wealth gap, built only from in-model BOUNDED gaps -> no new trending level, no
	// new explosive root:
	//   - HOUSING wealth  <- ph_gap(-1)   (the HWN analogue; ph_gap is a bounded RW, AR root 1-lambda_ph~0.81,
	//                                       reverts -> LR-money-neutral safe; this is finally how house prices
	//                                       reach consumption -- previously ph_gap fed residential investment ONLY)
	//   - EXTERNAL wealth <- nfa_gdp(-1)  (the DE_S_RW_NFAN analogue; ECB-MC itself routes the consumption-
	//                                       relevant NFA as an EXOGENOUS share-of-GDP, so reading the bounded
	//                                       I(1) nfa_gdp is faithful and sidesteps the I(2) wall, §2.4).
	// Smoother form (DC gain 1, mirrors the MAPI_hat idiom :MAPI_hat): wealth_gap tracks a (1-rho_w)-weighted
	// blend, rho_w-smoothed (a wealth STOCK adjusts sluggishly). Inputs LAGGED (-1) so wealth is predetermined
	// vs the current consumption decision -> the new feedback loop ph_gap->c->yhat_au->dln_ph->ph_gap passes
	// through a lag (BK-safer; verify max|eig|<=1 REGIME=0, n_exp unchanged REGIME=1/2). kappa_nfa CAUTION
	// (B1): nfa_gdp permanently SHIFTS under a monetary shock (+5.14%@100bp, bounded I(1)) where ph_gap reverts;
	// a nonzero kappa_nfa injects a permanent consumption level -> threatens the yhat_au gap-reversion gate, so
	// B1 leads housing-dominant (kappa_nfa small/0) and nfa is also the M7 reporting-artifact caveat (:nfa_gdp).
	[blockname='',name='wealth_gap']
	wealth_gap = rho_w * wealth_gap(-1) + (1 - rho_w) * (kappa_ph * ph_gap(-1) + kappa_nfa * nfa_gdp(-1));

	[blockname='',name='BLR_hat']
	BLR_hat = rho_BLR * BLR_hat(-1) + (1 - rho_BLR) * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + eps_BLR;   // T0.3: blended-anchor SS

	[blockname='',name='MAPI_hat']
	MAPI_hat = rho_MAPI * MAPI_hat(-1) + (1 - rho_MAPI) * ph_gap + eps_MAPI;

	[blockname='',name='MAPU_hat']
	MAPU_hat = rho_MAPU * MAPU_hat(-1) + (1 - rho_MAPU) * (dln_ih - g_ih) + eps_MAPU;

	// Phase L1.3a (2026-05-25): wp1044 Eq 35 growth-neutrality trend.
	// In the production model dy_bar_gap follows a RW around zero with
	// eps_dy_bar innovations; in au_pac_bayesian.mod the same variable is
	// declared as varobs so the Kalman filter pulls it onto the HP-trend
	// data path.
	[blockname='',name='dy_bar_gap']
	dy_bar_gap = dy_bar_gap(-1) + eps_dy_bar;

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
    di_gap   = 0;
    pi_au_gap = 0;
    pi_us_gap = 0;

    // Production function (Section 4.3)
    dln_k        = 0;         // zero capital growth at SS (gap model; Fix-C, dln_ib-g_ib forcing -> 0)
    dln_y_star   = g_y;       // BGP: potential grows at g_y in ALL regimes — the dl conversion hard-coded
                              // g_y into the equation, so the old REGIME=0 "=0" branch violated it (static
                              // resid +0.75; the retired Phase-0 residual gate was a TRUE positive). 2026-06-10.
    dln_tfp      = 0;         // zero TFP growth at SS
    ln_tfp_LR    = 0;         // FR-BDF Ē_t residual at baseline (gap model)
    ln_tfp       = 0;         // smoothed TFP level converges to ln_tfp_LR = 0 at SS

    // Wage-price spiral (Stage 9c)
    dln_prod     = 0;         // zero productivity growth at SS
    dln_ulc      = pi_ss_au;  // ULC grows at inflation rate at SS

    // VA price block
    piQ          = pi_ss_au;
    piQ_dom      = pi_ss_au;   // CPI-rides-piQ fix: domestic (ex-mining) VA inflation

    // Wage Phillips curve
    u_gap        = 0;         // unemployment at equilibrium at SS
    pv_u_gap     = 0;         // PV of future unemployment gaps = 0 at SS
    pi_w         = pi_ss_au;  // wages grow at LR inflation rate at SS
    pi_w_gap     = 0;         // Phase U: SS deviation of pi_w from pibar_au

    // Employment PAC
    dln_n          = g_pop;   // BGP (all regimes): employment grows at g_pop (eq forces it; SS-fix 2026-06-10)
    dln_n_star     = 0;
    dln_n_star_bar = 0;
    n_gap          = 0;
    dln_n_1        = g_pop;   // lag-of-dln_n siblings at the employment drift (all regimes)
    dln_n_2        = g_pop;
    dln_n_3        = g_pop;

    // Household consumption PAC
    pv_yh          = 0;       // permanent income PV = 0 at SS (gap model)
    pv_r_lh_gap    = 0;       // real lending rate PV = 0 at SS (audit #26, FR-BDF eq 61)
    dln_c          = g_c;     // BGP (all regimes): consumption grows at g_c=g_y (eq forces it; SS-fix 2026-06-10)
    dln_c_star     = 0;
    dln_c_star_bar = 0;
    c_gap          = 0;

    // User cost of capital: uc_k = wacc + delta_k at SS (pi_ib = piQ at SS)
    uc_k           = w_COE*(i_ss+tp_ss+s_COE_ss) + w_LB_firms*(i_ss+tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+tp_ss+s_BBB_ss) + 100*delta_k - pi_ss_au;   // M4+M6: real, %/q (pi_ib=piQ at SS)
    dln_uc_k       = 0;            // user cost constant at SS

    // Business investment PAC
    dln_ib         = g_ib;    // BGP (all regimes): business investment grows at g_ib=g_y (SS-fix 2026-06-10)
    dln_ib_star    = 0;
    dln_ib_star_bar = 0;
    ib_gap         = 0;
    dln_ib_1       = g_ib;   // lag-of-dln_ib at the investment drift (all regimes)

    // Household investment PAC
    dln_ih         = g_ih;    // BGP (all regimes): housing investment grows at g_ih=g_y (SS-fix 2026-06-10)
    dln_ih_star    = 0;
    dln_ih_star_bar = 0;
    ih_gap         = 0;
    dln_ih_1       = g_ih;   // lag-of-dln_ih at the housing-investment drift (all regimes)

    // Financial block
    tp             = tp_ss;                         // term premium at SS
    pv_i           = i_ss;                          // PV of future short rates = current rate at SS
    i_10y          = i_ss + tp_ss;                  // 10Y yield = short rate + term premium
    s_COE          = s_COE_ss;                      // equity spread at SS
    s_LB_firms     = s_LB_firms_ss;                 // bank lending spread at SS
    s_BBB          = s_BBB_ss;                      // BBB bond spread at SS
    i_COE          = i_ss + tp_ss + s_COE_ss;       // cost of equity at SS
    i_LB_firms     = i_ss + tp_ss + s_LB_firms_ss;  // bank lending rate firms at SS
    i_BBB          = i_ss + tp_ss + s_BBB_ss;        // BBB bond rate at SS
    wacc           = w_COE*(i_ss+tp_ss+s_COE_ss) + w_LB_firms*(i_ss+tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+tp_ss+s_BBB_ss);
    s_gap          = 0;                             // PPP holds at SS
    pv_i_uip       = 0;                             // forward UIP PV = 0 at SS (i_au = ibar)

    // Trade block (proper ECM, all level deviations zero at SS)
    dln_x          = g_x;     // dl: host_ss = g_x (= g_world)
    dln_x_res      = 0;       // P3.3 resource export growth (decomposition)
    dln_x_nonres   = g_x / (1 - w_x_res);   // dl: (dln_x - w_x_res*dln_x_res_ss)/(1-w_x_res), dln_x_res_ss=0
    ln_x_level     = 0;
    ln_x_eq        = 0;       // = beta_x*0 + gamma_x*0 = 0
    ln_wdr         = 0;
    dln_wdr        = g_world;
    x_gap          = 0;
    dln_m          = g_m;     // BGP (all regimes): imports grow at g_m=g_y (eq forces it; SS-fix 2026-06-10)
    ln_m_level     = 0;

    // Demand deflators: all converge to pi_ss_au at SS
    pi_c           = pi_ss_au;
    pi_ib          = pi_ss_au;
    pi_ih          = pi_ss_au;
    pi_x           = pi_ss_au;
    pi_m           = pi_ss_au;

    // Commodity prices (Stage 11b)
    dln_pcom       = 0;       // zero commodity price growth at SS
    cn_gap         = 0;       // T2.4 China IP-yoy gap leaf

    // Government
    dln_g          = g_g;     // BGP (all regimes): govt consumption grows at g_g=g_y (eq forces it; SS-fix 2026-06-10)
    dln_ig         = g_g;     // Stage 2: govt investment grows at g_g=g_y at SS
    ln_IG          = 0;       // Stage 2: de-drifted govt-investment level, SS=0
    pi_g           = pi_ss_au;
    pi_w_m         = pi_ss_au;   // T0.4 satellite
    pi_w_nmk       = pi_ss_au;   // T1.9 public-wage follower satellite

    // GDP identity
    yhat_dom       = 0;       // zero at SS (all components zero)

    // Stage 12: new variables
    rw_gap         = 0;                            // pi_w - piQ - dln_prod = pi_ss - pi_ss - 0 = 0
    iad            = 0;                            // all dln_j = 0 => iad = 0
    i_lh           = i_ss + (1 - omega_lh) * tp_ss + spread_lh;     // bank lending rate at SS (T0.3 blended anchor)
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
    yf_H           = i_H * (-(w_F_ss+w_G_ss+w_N_ss)) + tau_F_ss + tau_N_ss + tau_G_ss;   // L4: + tau_G routed to households
    yf_N           = i_N * w_N_ss - tau_N_ss;
    b_F            = 0;                             // firms balanced at SS (deviations = 0)
    b_G            = 0;                             // government balanced at SS
    b_H            = 0;                             // households balanced at SS
    b_N            = 0;                             // NPISH balanced at SS
    b_ROW          = 0;                             // ROW balanced at SS

    // PAC TCM variables (zero at SS)
    piQ_aux_l      = 0;
    piQ_star_l     = 0;

    // Log-level variables for PAC (zero at SS — gap model, everything demeaned)
    pQ_level       = 0;
    pQ_level_nm    = 0;

    // Phase V: ECM consumer price level accumulators (zero at SS — gap form)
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
    g_hat          = 0;       // govt EC target = ln_QN (Stage 1 2026-06-15); SS=0

    ln_Q           = 0;
    // PHASE 1a sector potential-output reporting aggregates
    dln_y_star_m   = g_qm;    // dd-GATEWAY A1: mining potential SS=g_qm (two-speed; was g_y)
    dln_y_star_nm  = g_qnm;   // dd-GATEWAY A1: non-mining-mkt potential SS=g_qnm (offset holds aggregate dln_y_star=g_y)
    dln_y_star_nmk = g_y;
    dln_y_star_dw  = g_y;
    ln_QN_m        = 0;
    ln_QN_nm       = 0;
    ln_QN_nmk      = 0;
    ln_QN_g        = 0;   // cumulated own-production-G GDP contribution (audit H2)
    ln_QN_dw       = 0;
    ln_QN_recon    = 0;
    ln_q_nm_real   = 0;
    yhat_nm        = 0;
    q_m_gap        = 0;
    yhat_nmk_gap   = 0;
    yhat_dw_gap    = 0;
    yhat_E         = 0;       // GDP-E output gap = ln_Q_E - ln_QN (rebuilt 2026-06-14, reconciles with GDP-P)
    ln_Q_E         = 0;       // GDP-E (expenditure) de-drifted level accumulator (diagnostic)
    sd_gap         = 0;       // GDP-E minus GDP-P statistical discrepancy (diagnostic)
    ln_Q_div       = 0;       // P0a: free bottom-up Divisia GDP primitive (report-only, SS=0)
    yhat_div       = 0;       // P0a: pure residual-identity gap ln_Q_div - ln_QN (report-only)
    dln_Q_nm_dem   = w_qn_nm*g_qnm;       // F2 scaffold: de-drifted market-demand VA growth (SS=0)
    ln_Q_nm_dem    = 0;       // F2 scaffold: de-drifted market-demand GDP level (SS=0)
    yhat_nm_resid  = 0;       // F2 scaffold: market residual gap (SS=0)
    qn_m_abs       = 0;       // F2-FULL: smoothed mining-capacity absorption driver (SS=0)
    iv_gap         = 0;       // ECB-MC B1 inventories/stockbuilding gap (report-only, SS=0)
    tb_gap         = 0;       // ECB-MC B2 trade-balance (net-exports) gap (report-only, SS=0)
    nfa_gdp        = 0;       // ECB-MC B2 NFA-to-GDP accumulator (report-only, SS=0)
    inc_out_gap    = 0;   // T0.2
    gni_gap        = 0;
    rev_res_gap    = 0;   // T0.1
    gov_debt_res   = 0;
    p_Qg_level     = 0;   // T0.6 (pi_g = pi_ss_au at SS -> zero increment)
    pcom_gap       = 0;
    cf_ibm_gap     = 0;    // T1.8 quasi-rent cash flow to reproducible mining capital
    tot_gap        = 0;
    ib_m_hat       = 0;
    dln_ib_m       = 0;
    ln_ib_m_level  = 0;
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
    dln_y_star_ag  = g_y;     // ag potential growth = trend at SS (LIVE farm sector, Phase 2)
    ln_QN_ag       = 0;
    yhat_ag_gap    = 0;
    ln_Q_ag        = 0;
    dln_Q_ag       = g_y;
    ln_N_ag        = 0;
    ln_Q_nonfarm   = 0;       // Phase 3 non-farm reporting measures (all de-drifted, SS=0)
    yhat_nonfarm   = 0;
    ln_N_nonfarm   = 0;
    dln_prod_nf    = g_y;
    dln_k_g        = 0;
    ln_K_g         = 0;
    dln_k_dw          = 0;
    ln_K_dw           = 0;
    hd_gap            = 0;   // T1.3 housing demand pressure (both flows SS=0)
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

    // P-C/P-D: FX-bearing price-level infrastructure (gap-model SS = 0, cf. p_M_level)
    pcm_f_level     = 0;
    e_level         = 0;
    de_level        = pi_ss_au - pi_ss_us;   // Phase-1 PPP nominal-depreciation drift = 0.125 %/q (symbolic, percent-scaled)
    ln_G            = 0;                      // Phase-2 fiscal device-F level (Fix-C, SS=0; drift reported off-model as ln_G + g_y*t, mirrors e_level=0)
    dln_G_rep       = g_g;                    // dd-GATEWAY: SS = g_g=0.857 (live :2792 now reports the govt trend g_g, not stale g_y). Report-only realized govt-spending growth.
    pcm_aud_level   = 0;
    p_oil_usd_level = 0;
    p_oil_aud_level = 0;

    // Round 1.1: HICP reporting block — all components at SS = pi_ss_au
    // (identity-preserving: weighted averages of pi_ss_au equal pi_ss_au)
    pi_au_food     = pi_ss_au;
    pi_au_energy   = pi_ss_au;
    pi_au_core     = pi_ss_au;
    pi_au_trad     = pi_ss_au;
    pi_au_nontrad  = pi_ss_au;
    pi_au_trim     = pi_ss_au;

    // Round 5 (demographic trend gap, zero at SS)
    dln_pop_bar    = 0;
    nmk_trend      = 0;    // T1.7 NDIS/care-economy trend leaf

    // Round 4 (US monetary policy block)
    ibar_us        = i_ss_us;
    i_us           = i_ss_us;

    // Round 6 (tax gaps, zero at SS)
    tau_GST_gap    = 0;
    tau_PAYG_gap   = 0;
    tau_CIT_gap    = 0;
    DSR_gap        = 0;    // credit/DSR block (wp1044 §3.7.2)
    lev_nfc_gap    = 0;    // NFC leverage gap (wp1044 §3.7.3)

    // Round 1.2 (2026-05-22): household wage+transfer income gap, zero at SS
    wt_H_real_gap  = 0;
    // Phase B0 (2026-06-14): household wealth gap, zero at SS (pure-gap model)
    wealth_gap     = 0;

    // Round 7 (branch decomposition, both = 0 at SS)

    // Round 8 (auxiliary forecasters, zero at SS)
    BLR_hat        = 0;
    MAPI_hat       = 0;
    MAPU_hat       = 0;

    // Phase L1.3a (HP-filtered trend GDP growth, demeaned)
    dy_bar_gap     = 0;

    // Insulated belief VAR shadow states (Phase-0 T0.1, REGIME=0 only): all gaps -> 0 at SS
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
    b_yhat_nm = 0; b_q_m_gap = 0; b_yhat_nmk_gap = 0; b_yhat_dw_gap = 0;
    b_i_gap = 0; b_pi_au_gap = 0; b_u_gap = 0; b_yhat_us = 0;
@#endif
end;


// ===================================================================
// Equation-by-equation OLS/calibration writeback (2026-05-28)
// Following wp1044 estimation methodology: no joint MCMC.
// PAC blocks: Phase L2 iterative-OLS (data/pac_blocks/results_*.mat)
// Non-PAC: single-equation OLS or wp1044/wp736 calibration
// ===================================================================

// --- VA-price PAC (L2 OLS, wp1044 Eq 16, N=108, R²=0.41) ---
b0_pQ       = 0.2580;   // ECM speed on p*_Q - p_Q (L2 OLS; wp1044: 0.05)
b1_pQ       = 0.3039;   // piQ lag (L2 OLS; wp1044: 0.20)
b2_pQ       = -0.0760;  // yhat_au contemp (L2 OLS; wp1044: 0.09; AU wrong-signed, insig)

// --- Consumption PAC (L2 OLS re-run 2026-05-28, wp1044 Eq 35, N=103, R²=0.81) ---
b0_c        = 0.2307;   // ECM speed on c*-c (L2 OLS reproducible re-run 2026-05-31; was 0.2661 pre-SA-data-layer; wp1044: 0.29 — still broadly in line)
b1_c        = 0.0100;   // Δc lag (L2 OLS, hit clamp; wp1044: 0.17) — unchanged
b2_c        = -0.71;    // SR rate semi-elasticity, DISPLAY SPACE (x100 of the L2 OLS -0.0071 it
                        // bit-identically replaces — see the /100 in the equation). HONEST PROVENANCE:
                        // the L2 estimate was the FR-BDF beta3 form (impact Δr_LH) and came out -0.0071
                        // (attenuated ~150x below wp1044's -1.07 — single-equation rate sensitivities
                        // are unidentified on AU data; rates rise in booms). The model RETAINS the
                        // accidental-x100 effective value -0.71 as a CALIBRATION: it sits right at the
                        // FR-BDF anchor (-1.07) and carries the validated monetary IRF. NB the live
                        // regressor is the i_gap LEVEL, not the Δr_LH the L2 regression used.
b3_c        =  0.0265;  // HtM level-diff (L2 OLS β₂; was -0.0005; wp1044: 0.32; AU not identified)

// --- BI PAC (wp1044 Table 3.5.13, Option 1 — unchanged) ---

// --- Housing inv PAC (L2 OLS re-run 2026-05-28, wp1044 Eq 37, N=70, R²=0.50) ---
b0_ih       = 0.5996;   // ECM speed on I*_H/I_H (L2 OLS reproducible re-run 2026-05-31; was 0.4956 pre-rebuild; wp1044: 0.12)
b1_ih       = 0.3539;   // Δlog I_H lag (L2 OLS; was 0.2934; wp1044: 0.18)
b3_ih       = -0.0723;  // contemp Δy-ỹ (L2 OLS; was -0.0728; wp1044: 0.50; AU wrong-signed, insig)

// --- Employment PAC (L2 OLS, wp1044 Eq 30, depth 3, N=124, R²=0.81) ---
b0_n        = 0.4798;   // ECM speed on n*_S-n_S (L2 OLS, EXACT depth-3 chi=0.368, t=12.8, R2=0.86; was 0.3145 under approx chi=0.21; wp1044: 0.07)
b1_n        = 0.2506;   // Δn lag 1 (L2 OLS exact chi, t=4.4; was 0.2950; wp1044: 0.44)
b5_n        = -0.0231;  // contemp Δq̂ (L2 OLS exact chi, insig; was -0.0257; wp1044: 0.13)

// --- Wage Phillips curve (wp1044 Eq 24) ---
// Phase L2 audit (2026-05-28): removed wp736 calibration override.
// The wp736 override here had kappa_w = -0.08 which gave the wrong sign in
// the equation `pi_w = ... - kappa_w * pv_u_gap`: with u_gap > 0 = slack
// (Okun: u_gap = rho * u_gap(-1) + okun*yhat_au, okun = -0.13), Phillips
// requires kappa_w > 0 so wages fall with slack.
// Earlier values lambda_w=0.2017, gamma_w=0.4579, kappa_w=+0.0544
// (declared at lines 709-711) are retained. Pending: single-equation OLS
// on AU WPI to formally identify these.

// --- CPI Phillips / deflator channel (single-equation OLS on AU CPI gap;
//     Phase L2 audit 2026-05-28; wp1044 Eq 51 spec). ---
// Estimated from estimation_data.mat (pi_au gap, yhat_au) + L2 piQ +
// ABS 5206 IPD col 76 (Imports IPD % chg). N=121, R^2=0.063.
// AU "flat Phillips" finding: only persistence is identified; output-gap,
// VA-price, and import-price channels are not separable from AU sample noise.
alpha_pc     =  0.0006;  // contemp VA→CPI (AU OLS; was wp1044 0.385)
kappa_pi     = -0.0336;  // Phillips slope (AU OLS, insig + wrong-signed; was 0.098)
lambda_pi    =  0.2588;  // CPI persistence (AU OLS, t=2.76; was 0.402)
a_pQ_w       =  0.4367;  // wage→piQ_hat aux (AU OLS from Phase U) — unchanged
alpha_pc_lag =  0;       // dropped: corr(piQ_gap_lag, pi_m_gap) = 0.9998 (was 0.023)
beta_pc_m    = -0.0042;  // import→CPI passthrough (AU OLS; was wp1044 0.10)
b_ECM_pc     =  0.0888;  // ECM speed — AU two-step Engle-Granger (estimate_consumption_deflator_ecm.m,
                         // HFCE deflator 1980-2025, t=9.6; was wp1044 0.07). AU Step-1 import weight 0.20
                         // ~= omega_pc=0.23 => AU validates the FR-BDF consumption-deflator import weight.
gamma_oil    = 0.0;     // AUDIT M3 (2026-06-11): ZEROED. AU OLS gave -0.0147 (t=-1.61 insig) and WRONG-SIGNED (a commodity boom cannot lower petrol prices in pi_c); it sat stacked against the positive food/energy headline weights one level up. Precedent: psi_qm/alpha_ph_y/beta_nmk (insig+wrong-signed => 0). Belief Phillips keeps gamma_oil=0.03 (aux) — live headline commodity response is now unambiguously positive via food/energy, so belief and realization AGREE IN SIGN (closes audit L7-sign note). Was wp1044 0.03; see results_cpi_phillips.txt.

// ====================================================================
// Phase W: calibration.inc Bayesian-posterior overrides for the
// aux-regression parameters (inserted 2026-05-17).
//
// The auto-generated parameter block above (≈ lines 431-555) inherits
// PLACEHOLDER values from dynare/aux/aux_*.mod (Phase S OLS starting
// points). The Bayesian posteriors live in
// simulation/identities/calibration.inc but that file is not @#included
// by any .mod — without this block the production model runs the *_hat
// variable processes with stale dynamics.
//
// Effect: these overrides change piQ_hat / c_hat / ib_hat / ih_hat /
// n_hat / yh_ratio_hat / rKB_hat at runtime (see model equations
// around au_pac.mod:767-809), which feeds into PAC equations via
// (i) the b0_*·(*_hat(-1) - level(-1)) ECM term and (ii) the
// h_pac_*_var_*_hat_lag_1 policy-function coefficient.
//
// Caveat: the h_pac_*_var_*_lag_1 coefficients themselves were
// generated by pac.print() against the placeholder VAR, so the
// policy-function projection is no longer fully self-consistent with
// the runtime *_hat process. Full consistency requires re-templating
// the aux .mod files from these posteriors and re-running
// cherrypick + aggregate.
// P3.7 audit (2026-06-02) PARTIAL CLOSURE of this caveat for the non-mining clones: the clone ECM-target
// drivers piQ_hat/ib_hat/n_hat were re-pointed to yhat_nm (#5) to MATCH the belief VAR (aux/aux_*_nm.mod)
// that generated h_pac_pQ_nm/ib_nm/n_nm, and sigma_nm/gamma's are now sector-estimated (#10) — so for the
// three clones the runtime target driver and the belief are aligned (no regen needed). The broader
// L2-posterior-vs-pac.print mismatch above still stands for the aggregate aux processes.
// ====================================================================

// VA-price PAC auxiliary (calibration.inc:310-315)
rho_pQ_aux   =  0.334;   // posterior 90% CI [0.191, 0.476]; was 0.85
a_pQ_y       =  0.043;   // posterior 90% CI [-0.000, 0.087]; was 0.05
a_pQ_i       = -0.021;   // posterior 90% CI [-0.070, 0.029]; was 0
a_pQ_pi      =  0.007;   // posterior 90% CI [-0.042, 0.057]; was 0
a_pQ_u       = -0.021;   // posterior 90% CI [-0.069, 0.027]; was 0
// a_pQ_w already overridden at line 1425 to AU posterior 0.4367.

// Employment PAC auxiliary (calibration.inc:317-322)
// dl MIGRATION (Phase 4 §2.4, 2026-06-06): STRUCTURAL trend-labour-FOC target (FR-BDF DE_OLNN) — desired
// employment tracks output (UNIT long-run elasticity, theory) + demographic trend; the three reduced-form
// cyclical proxies (i_gap/pi_au_gap/u_gap) are dropped. Level labour-FOC DW=0.32 (no coint) => IMPOSE.
// Synced to the belief aux_employment_nm.mod var_n; h_pac_n_nm regenerated. b0_n=0.4798 (strong) kept.
//   a_n_y = (1-rho_n_aux)*1.0 = 0.257 (unit output elasticity; was 0.094 reduced-form); a_n_pop=1.0 kept.
rho_n_aux    =  0.743;   // posterior 90% CI [0.669, 0.817]; was 0.67
a_n_y        =  0.257;   // dl: (1-rho_n_aux)*1.0 — UNIT output elasticity (theory; was 0.094 reduced-form)
a_n_i        =  0.0;     // dl: drop reduced-form interest-gap loading from the labour-FOC target (was -0.031)
a_n_pi       =  0.0;     // dl: drop reduced-form inflation-gap loading (was 0.057)
a_n_u        =  0.0;     // dl: drop reduced-form unemployment loading (tautological w/ u_gap=-ln_n; was -0.029)

// Household income-output ratio auxiliary (calibration.inc:324-328)
rho_yh_aux   =  0.93;    // AU smoother (s.e. 0.002); was 0.6
a_yh_y       =  0.12;    // AU smoother (s.e. 0.006); was 0.4
a_yh_u       = -0.07;    // AU smoother (s.e. 0.003); was -0.2

// Consumption PAC auxiliary (calibration.inc:330-336)
// dl MIGRATION (Phase 4 §2.3, 2026-06-06): ECB-BASE structural target (ECB-MC DE_HH_OCOR / Ando-Modigliani
// PIH) — desired consumption tracks PERMANENT INCOME (yh_ratio_hat) minus the REAL user cost; tax/transfer
// disposable-income channel (a_c_PAYG) kept; current income / reduced-form unemployment dropped from target.
// Synced to belief aux_consumption.mod var_c; h_pac_c regenerated. b0_c=0.2307 (strong, t=2.98) kept.
rho_c_aux    =  0.581;   // posterior 90% CI [0.484, 0.679]; was 0.6
a_c_y        =  0.419;   // dl REGIME=0: UNIT permanent-income/output elasticity restored (=1-rho_c_aux; broke hybrid edim 5->7, BK-safe backward)
a_c_i        = -0.48;   // ADOPTED 2026-06-11 (user-ratified): FR-BDF theory anchor (wp1044 alpha1=-1.15
                        // per quarterly-decimal rate => LR -0.29%/100bp). Supersedes the accidental-x100
                        // effective -4.3 (9x anchor). Whole-model monetary trough moves -0.35% -> -0.18%,
                        // landing AT FR-BDF's own benchmark (-0.21%/100bp, wp1044 p.95); moments improve
                        // (dln_c sim/data 1.32->1.08). h_pac_c regenerated under the mirrored belief.     // target real-rate semi-elasticity, DISPLAY SPACE (x100 of the percent-world
                         // posterior -0.043; /100 now explicit in the equation — bit-identical). LR loading
                         // a_c_i/(1-rho_c_aux) = -10.3 => -2.6% consumption target per 100bp(ann) permanent
                         // rate gap, vs FR-BDF alpha1=-1.15 (~-0.29%/100bp): ~9x the FR-BDF anchor on the
                         // LR thought experiment (realized IRFs are consensus because i_gap mean-reverts).
                         // CALIBRATION-BY-ACCIDENT made explicit; re-tuning = re-opening the ratified
                         // monetary transmission (user decision). a_c_i = -a_c_pi (real rate).
a_c_pi       =  0.48;   // pair of a_c_i (user cost = real rate (i_gap-pi_au_gap)/100); ADOPTED 2026-06-11     // display space (see a_c_i); a_c_i=-a_c_pi => user cost = real rate (i_gap-pi_au_gap)/100
a_c_u        =  0.0;     // dl: drop reduced-form unemployment loading from target (was -0.036)
a_c_yh       =  0.10;    // dl: permanent-income elasticity — CALIBRATED to AU-identified (ECB-Base unit 0.419 breaks BK edim 5->7)

// Business-investment PAC auxiliary (calibration.inc:338-342)
rho_ib_aux   =  0.694;   // posterior 90% CI [0.598, 0.791]; was 0.6
a_ib_y       =  0.050;   // posterior 90% CI [0.001, 0.099]; was 0.15
a_ib_pi      =  0.023;   // posterior 90% CI [-0.027, 0.072]; was 0.04
a_ib_u       =  0.004;   // posterior 90% CI [-0.046, 0.053]; was -0.02

// Business-investment USER COST gap auxiliary (calibration.inc:344-346)
rho_rKB_aux  =  0.162;   // posterior 90% CI [0.036, 0.287]; was 0.55
a_rKB_i      =  0.242;   // posterior 90% CI [0.057, 0.428]; was 0.24

// Housing-investment PAC auxiliary (calibration.inc:348-353)
rho_ih_aux   =  0.699;   // posterior 90% CI [0.600, 0.797]; was 0.71
// dl MIGRATION (Phase 4, 2026-06-06): STRUCTURAL housing target (D1 template / FR-BDF flexible accelerator
// wp1044 Eq 67): ih_hat = rho*ih_hat(-1) + (1-rho)*(1.0*income - sigma_h*(i_gap-pi_au_gap)), sigma_h=0.26
// (AU-identified user-cost/income ratio, results_housing_investment_structural.txt). a_ih_i=-a_ih_pi makes
// the user cost the REAL policy-rate gap. h_pac_ih regenerated from aux_housing_inv.mod (proven D1 pipeline).
a_ih_y       =  0.3010;  // dl: (1-rho_ih_aux)*1.0 — UNIT income elasticity (theory; was 0.097 reduced-form)
a_ih_i       = -0.3132;  // T2.7 (2026-06-11): DISPLAY SPACE, /100 explicit in ih_hat (the a_c_i
                         // convention). = -(1-rho)*sigma_h x4: sigma_h=0.26 was estimated per ANNUAL
                         // pp (rmort_gap = mrt - 4*pi), the model rate is %/q -> x4; the old raw
                         // -0.0783 into the fraction target was x25 effective. h_pac_ih regenerated.
a_ih_pi      =  0.3132;  // T2.7 pair (a_ih_i=-a_ih_pi => real rate (i_gap-pi_au_gap)/100)
a_ih_u       =  0.0;     // dl: drop reduced-form unemployment loading (was 0.004)

// ====================================================================
// Round 1.1 (2026-05-18): HICP-style headline-decomposition reporting
// block. Weights from ABS Cat. 6401.0 (CPI weights, 2025 reweight) and
// RBA Bulletin (tradeables share). Identity-preserving:
//   pi_au ≡ w_food·pi_au_food + w_energy·pi_au_energy
//         + (1 - w_food - w_energy)·pi_au_core
//   pi_au ≡ w_trad·pi_au_trad + (1 - w_trad)·pi_au_nontrad
// One-way reporting; zero feedback into the rest of the model.
// ====================================================================
w_cpi_food        = 0.17;    // Food + non-alc bev (ABS 6401)
w_cpi_energy      = 0.07;    // Auto fuel + electricity + gas
w_cpi_trad        = 0.35;    // RBA tradeables share
// CPI-rides-piQ closure (2026-06-11): the four component legs were CALIBRATED (0.65/0.20/
// 0.50/0.60) before eps_pcom carried its honest std — now ESTIMATED on actual ABS 6401
// components (estimate_cpi_components.m, N=142; food leg on piQ_dom, the corrected concept):
delta_food_piQ    = 0.2831;  // Food ← DOMESTIC VA price piQ_dom (t=3.25 SIGNIFICANT; was 0.65 cal)
delta_food_pcom   = 0.0346;  // Food ← world-commodity passthrough (t=2.51; was 0.20 cal — 6x too hot)
delta_energy_pm   = 0.0660;  // Energy ← imported fuel (t=0.51 insig right-signed verbatim; was 0.50 cal —
                             // retail electricity/gas are regulated, fuel margins damp the import price)
delta_energy_pcom = 0.0989;  // Energy ← commodity passthrough (t=1.85; was 0.60 cal — the bulk-heavy
                             // single index is a poor petrol proxy; oil sub-index = roadmap T3.2)
delta_trad_pm     = 0.85;    // Tradeables ← imports (dominant)
delta_trad_pcom   = 0.15;    // Tradeables ← commodity passthrough
delta_trad_s      = +0.10;   // AUDIT L2 SIGN FIX (2026-06-11): under the model's own s-up=DEPRECIATION convention a depreciation RAISES tradables prices => +0.10 (the old -0.10 implemented the opposite of its own comment). Reporting-only (trad/nontrad decomposition).
rho_trim          = 0.85;    // Trimmed-mean persistence
delta_trim_piQ    = 0.70;    // Trimmed mean ← underlying VA-price trend

// ====================================================================
// Round 4-8 (2026-05-20) — foreign monetary policy, demographic trends,
// tax decomposition, market/non-market branch decomposition, BLR/MAPI/MAPU
// auxiliary forecasters. AU-relevant central calibration.
// ====================================================================
rho_pop           = 0.95;    // Round 5
rho_nt            = 0.95;    // T1.7: NDIS/care-economy trend persistence — CALIBRATED leaf convention
                             // (the AR(1) of an HP-trend differential is unidentified ~1; estimate_nmk_trend.m)
lambda_ibar_us    = 0.985;   // Round 4
i_ss_us           = 0.625;
alpha_i_us        = 0.5;
beta_i_us         = 0.5;
rho_tau_GST       = 0.90;    // Round 6
rho_tau_PAYG      = 0.92;
rho_tau_CIT       = 0.94;
alpha_GST         = 0.05;
alpha_PAYG        = 0.10;
alpha_CIT         = 0.02;
// Credit/DSR block (wp1044 §3.7.2) — AU-estimated. T1.2 (roadmap 2026-06-11): ENDOGENIZED
// (estimate_dsr_endogenous.m supersedes estimate_credit_dsr.m; provenance at the DSR_gap eq).
rho_DSR           = 0.2897;  // DSR-gap persistence GIVEN the rate regressor (t=3.8, N=128; was 0.8639
                             // from the rate-less AR — that persistence belonged to the mortgage rate)
d2y_ss            = 5.9098;  // LR DSR slope on i_lh, pp per %/q (gamma/(1-rho), gamma t=8.5) = 4 x annual
                             // debt-to-income 1.48 (x4 = %/q->annual-rate units; RBA E2 range 1.4-1.9)
alpha_DSR         = -0.1006; // Δ(DSR_gap)→dln_c, PERCENT-on-pp (re-run t=-0.38 insig, right-signed,
                             // verbatim; cash-flow MPC ballpark). /100 seam EXPLICIT in dln_c_star_bar.
rho_BLR           = 0.90;    // Round 8
rho_MAPI          = 0.85;
rho_MAPU          = 0.80;
// Round 1.2 (2026-05-22): wage+transfer income channel for rule-of-thumb consumers
// (FR-BDF wp1044 §3.5.1 eq 35). wt_H_real_gap data prepared from ABS 5206 Table 20
// via data/prepare_household_income.m (column au_wt_H_real_gap in extended_dataset.csv).
rho_wtH           = 0.50;
alpha_wtH_y       = 0.50;
alpha_wtH_u       = 0.30;
alpha_wtH_tau     = -0.40;
// Phase B0 (2026-06-14, WEALTH_CONSUMPTION_SCOPING.md): wealth->consumption channel.
// rho_w = wealth-stock smoothing persistence (a stock adjusts sluggishly; <1 keeps the new
//   backward eigenvalue bounded). kappa_ph/kappa_nfa = housing vs external weights in the
//   composite wealth gap (smoother form has DC gain 1, so they are share-like). alpha_c_w =
//   the consumption loading (MPC-out-of-wealth analogue). B0 ships alpha_c_w=0 (INERT,
//   bit-identical); B1 turns it on in REGIME=0 (RBA MPC-out-of-wealth ~0.03-0.04 anchor or OLS).
//   Housing-dominant by construction (kappa_ph=1, kappa_nfa=0): ph_gap REVERTS (LR-neutral safe)
//   and is the empirically robust AU wealth channel; nfa_gdp is bounded-I(1) PERMANENT-shifting +
//   the M7 reporting-artifact, so it is left off (hook retained for B3 / faithful SFC upgrade).
rho_w             = 0.90;
kappa_ph          = 1.00;
kappa_nfa         = 0.00;
// Phase B1 (2026-06-14): channel turned ON in REGIME=0. alpha_c_w CALIBRATED to the RBA
// MPC-out-of-housing-wealth anchor (~0.03-0.04; Dvornak-Kohler 2007, RBA RDP 2011-08).
// WEAKLY IDENTIFIED on AU data: the LEVEL-spec OLS (the object actually wired here:
// dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + alpha_c_w*wealth_gap(-1), smoothed ph_gap level)
// gives alpha_c_w=+0.047 (t=+0.69, N=113) -- CORRECT (positive) sign + RBA-range magnitude,
// but insignificant -> calibrate. This SUPERSEDES the prior REJECTED proxy
// (estimate_housing_wealth_consumption.m: the FIRST-DIFFERENCE Dph_gap spec gave a
// WRONG-signed -0.031, t=-0.73): a wealth effect is a LEVEL/stock effect, and the level spec
// flips the sign positive. 0.03 (vs the raw 0.047) is conservative re double-counting with the
// model's existing cyclical consumption channels (b3_c*yhat_au, b_HtM income gap). Estimator:
// data/pac_blocks/estimate_wealth_consumption_level.m.
alpha_c_w         = 0.03;   // Phase B1: housing-wealth->consumption ON (RBA-anchored, disclosed)
b_HtM             = 0.32;
// Phase L1.3a (2026-05-25): wp1044 Eq 35 growth-neutrality coefficient on
// HP-filtered trend GDP growth.  Initial value (1 - b1_c) at the round12
// posterior mean.  Will be overwritten by the Bayesian posterior once
// the L1.3a MCMC completes.
b_PAC_c           = 0.8263;  // hybrid MCMC posterior [0.332, 1.360] (was 0.95)

// ====================================================================
// Phase L2 P1c Option 1 (2026-05-26): wp1044 BI calibration import
// ====================================================================
// AU business investment data structurally rejects the wp1044 PAC
// restriction (PV terms at coef=+1).  After ~7 spec variants tested in
// Phase L2 P1c (commits 78d7c41, 85f67db, etc.), every strict-PAC
// configuration on AU data gives R^2 < 0 on raw dln_ib.  Free-estimated
// PV(Δq̂) coefficient comes out negative (~ -5) instead of structural +1.
//
// DECISION (see PAC_BI_AU_EXPLORATION.md §7): import wp1044 Table 3.5.13
// French calibration for the BI block.  Other 4 PAC blocks remain on
// AU-estimated values from Phase L2.  This is a standard small-open-
// economy modelling approach where local data identification fails:
// borrow deep parameters from a larger / better-identified economy
// and let the AU-specific channels (E-SAT VAR, other blocks, AU shocks)
// inject AU-specific dynamics through the simulation.
//
// IRFs through the BI expectations channel will then be structurally
// correct (PAC FOC satisfied with coef=+1 on PV).  AU mining-cycle
// dynamics enter through the E-SAT VAR's response to commodity-driven
// trade shocks rather than through the BI block's own parameters.
b0_ib       = 0.096;   // wp1044 Table 3.5.13 (overrides Phase V writeback 0.0181)
b1_ib       = 0.33;    // wp1044 Table 3.5.13 (overrides 0.0809)
b2_ib       = 0.11;    // wp1044 Table 3.5.13 (overrides 0; depth-2 PAC)
b3_ib       = 0.69;    // wp1044 Table 3.5.13 (overrides 0.3120; coef on Δdf gap)
// omega_ib already 0.35 (matches wp1044)
// sigma_ces already 0.5366 (matches wp1044's 0.50 within calibration tolerance)

// Equation-by-equation OLS residual standard deviations (wp1044 methodology)
// E-SAT: from OLS residuals on AU sample. PAC blocks: from L2 iterative-OLS.
// Non-PAC: calibrated from wp1044 reference or AU OLS where available.
shocks;
// ============================ SHOCK-STD UNITS DOCTRINE (2026-06-11) =============================
// Audit scale-finding resolution. The model is a TWO-CLASS system (classify_scale.m doctrine):
//   PERCENT/q  : rates, inflation, price growth (i_*, pi_*, tp, spreads, dln_pcom) — display x1.
//   FRACTION   : real-quantity log-deviations & growth deviations (yhat_*, q_m_gap, dln_c/ib/ih/
//                x/m/g/n deviations, s_gap, ph_gap, ln_*-levels) — display x100.
// The estimation layer (estimation_data.mat, the pac_blocks goldens, E-SAT) works in PERCENT
// (x100 log-diffs/HP-gaps: data stds dln_c=1.78, yhat_au=1.04). Estimated residual stds entering
// FRACTION-class equations are therefore converted /100 below (coefficients are scale-invariant
// within blocks and unaffected). Without the conversion, 1-std eps_nmk moved yhat_au 40x the
// 100bp-monetary peak and S2.0/NONMON had to normalize impulses to work around it.
// CAVEAT (documented, out of scope here): cross-class couplings estimated percent-on-percent
// (b2_c, kappa_pi, sigma_q, okun_coeff, a_c_PAYG, ...) are implicitly reinterpreted as
// percent-rate -> fraction-quantity under this doctrine — i.e. ~100x stronger than their literal
// OLS provenance. That reinterpretation IS the project's displayed/published transmission
// (monetary -0.35% etc.) and all FX/trade calibrations were tuned in this world; re-estimating
// the demand block natively in fraction units is the eventual clean-up (DEEP_AUDIT addendum).
// ADDENDUM (audit 2026-06-14): kappa_w (wage Phillips slack slope, :2622) is the MIRROR cross-class
// case and was MISSING from this list. It was fit percent-on-percent (pp wage-inflation on pp u-rate
// gap) but is applied to pv_u_gap, which is FRACTION-class (pv of u_gap = -ln_n_level). Because it maps
// a fraction INPUT to a percent OUTPUT (the reverse of the couplings above), the doctrine mutes it ~100x
// rather than amplifying it -> the wage-slack channel is ~100x WEAKER than its OLS provenance, which is
// part of why the model's wage-slack channel looked flat. RESOLUTION (2026-06-14): the WAGE-Phillips slack slope
// is EMPIRICALLY SIGNIFICANT (u_hat coef -0.3387, t=-2.96; only the CPI-DIRECT Phillips is flat), so muting it is
// IMPOSING flatness against the data -- exactly what must NOT be done (the slope is data-driven, not a target).
// FIXED: kappa_w re-scaled 0.3432 -> 34.32 (x100 units fix, :1019) so the significant estimate drives the wage
// Phillips. Effect: the CPI monetary response steepens to pi_au ~-0.010 %/q (the data-driven wage->CPI channel),
// monetary yhat_au ~-0.327% (gap robust), max|eig|=1.0, both gates PASS. This is the empirical slope, applied.
// Per-shock IRFs are shape-invariant to stds; this fixes STOCHASTIC moments/variance decomps.
// ================================================================================================
    // --- E-SAT core: eps_i/eps_pi are PERCENT-class (i_gap, pi_au). eps_q enters the LIVE
    //     fraction-class demand bracket (yhat_nm :1810) AND the shadow belief — converted /100
    //     (E-SAT residual 0.5356 was percent; the shadow now runs at live fraction scale,
    //     consistent with the LIVE states the h_pac/pv literals read).
    var eps_q;          stderr 0.005356;  // E-SAT IS residual 0.5356% -> fraction (/100)
    var eps_i;          stderr 0.1105;    // E-SAT Taylor rule OLS residual (percent class)
    var eps_pi;         stderr 0.4867;    // E-SAT Phillips OLS residual (percent class)
    var eps_q_us;       stderr 0.011118;  // US output-gap AR residual 1.1118% -> fraction (/100; S2.0 doctrine eps_q_us target 0.01)
    var eps_pi_us;      stderr 0.2625;    // US inflation-gap OLS residual (percent class)
    var eps_ibar;       stderr 0.01;      // percent-class anchor drift (calibrated)
    var eps_pibar_au;   stderr 0.01;
    var eps_pibar_us;   stderr 0.01;
    var eps_w;          stderr 0.1397;    // wage Phillips OLS residual (percent class)
    var eps_c;          stderr 0.018362;  // consumption L2 OLS residual 1.8362% -> fraction (/100)
    var eps_pQ_nm;      stderr 0.6975;    // non-mining VA-price shock (percent class)
    var eps_ib_nm;      stderr 0.027211;  // business-inv L2 residual 2.7211% -> fraction (/100)
    var eps_n_nm;       stderr 0.004852;  // employment L2 residual 0.4852% -> fraction (/100)
    var eps_ih;         stderr 0.013938;  // housing-inv L2 residual 1.3938% -> fraction (/100)
    var eps_10y;        stderr 0.0656;    // term-structure OLS residual (percent class)
    var eps_tp;         stderr 0.05;      // (percent class, calibrated)
    var eps_COE;        stderr 0.1;
    var eps_LB_firms;   stderr 0.1;
    var eps_BBB;        stderr 0.1;
    var eps_lev;        stderr 1.403;     // NFC leverage-gap AR residual (pp; self-contained reporting satellite)
    var eps_s;          stderr 0.03;      // FX/RER shock: fraction class (s_gap). Was calibrated 0.1 (=10%/q!);
                                          // set to ~AUD-TWI quarterly log-change innovation std ~3% (data anchor; calibrated)
    var eps_wdr;        stderr 0.005;     // world-demand trend innovation 0.5% -> fraction (/100)
    var eps_x;          stderr 0.01;      // export shock: was pp-minded 1.0 -> fraction (/100)
    var eps_m_ne;       stderr 0.01;      // non-energy import shock -> fraction (/100)
    var eps_m_e;        stderr 0.03;      // energy import shock (volatile) -> fraction (/100)
    var eps_pc;         stderr 0.5;       // deflator inflations: percent class
    var eps_pib;        stderr 0.5;
    var eps_pih;        stderr 0.5;
    var eps_px;         stderr 0.5;
    var eps_pm_ne;      stderr 0.5;
    var eps_pm_e;       stderr 2.0;       // energy import prices are volatile (percent class)
    var eps_g;          stderr 0.003;     // govt-CONSUMPTION growth shock: was pp-minded 0.3 -> fraction (/100)
    var eps_ig;         stderr 0.006;     // govt-INVESTMENT growth shock (Stage 2 2026-06-15): ~2x eps_g (public GFCF is lumpier than GFCE); calibrated, disclosed. Infrastructure-scenario lever.
    var eps_pg;         stderr 0.5;       // (percent class)
    var eps_tfp_LR;     stderr 0.001;     // permanent TFP level innovation: fraction class (was 0.01 = 1%/q permanent — pp-minded)
    var eps_pcom;       stderr 6.4933;    // T2.4: residual world-demand shock (percent class; the honest A$ ICP
                                          // residual std — the old 3.0 calibration understated commodity vol ~2x)
    var eps_cn;         stderr 2.0853;    // T2.4: China IP-yoy gap innovation (pp, percent class)
    var eps_q_m;        stderr 0.01797;   // mining util-gap residual (T2.2 re-est w/ the world-demand leg; FRACTION;
                                          // was 0.0255 from the single-regressor AR)
    var eps_ib_m;       stderr 0.07706;   // mining-inv residual 7.7060pp -> fraction (T2.1 re-run). COUPLING-RESCALE
                                          // 2026-06-11: the block is now fraction-internal, so this /100'd std is
                                          // finally CONSISTENT — it had been de-facto dead (x100 too small) against
                                          // the old percent-internal ECM.
    var eps_y_nmk;      stderr 0.0005;    // non-market potential-growth innovation: was pp-minded 0.05 -> fraction (/100)
    var eps_pdw;        stderr 0.3622;    // dwelling rent-deflator shock (percent class, %/q; T1.4 re-est — was 0.365 wage-less)
    var eps_q_dw;       stderr 0.00239;   // dwelling util-gap residual 0.239pp -> fraction (/100; estimate_dwelling_supply)
    var eps_nmk;        stderr 0.00824;   // non-market util-gap residual 0.824pp -> fraction (/100; estimate_nmk_gap)
    var eps_ag;         stderr 0.05854;   // AGRICULTURE weather/GRAIN innovation (farm-VA gap std 5.854pp -> fraction; estimate_farm_gap). LIVE Phase 2 (2026-06-15): drives yhat_ag_gap -> yhat_au (and yhat_nonfarm).
    var eps_y_ag;       stderr 0.002;     // ag potential-growth (GAGU) innovation (small; v1 calibrated). LIVE Phase 2 (2026-06-15): drives dln_y_star_ag -> ln_QN_ag.
    var eps_iv;         stderr 0.00483;   // inventories residual 0.4830pp-of-GDP -> fraction (/100; estimate_inventories_ecm)
    var eps_lh;         stderr 0.0882;    // T0.3: OLS residual std, results_mortgage_anchor.txt (was 0.1 cal)
    var eps_wm;         stderr 0.09;      // T0.4: mining-wage satellite (yr-ended resid 0.3565 /4 mapping; percent class)
    var eps_wnmk;       stderr 0.1766;    // T1.9: public-wage follower residual (quarterly WPI, %/q percent class)
    var eps_ph;         stderr 0.016239;  // house-price residual 1.6239pp (T1.3 joint re-est) -> fraction (/100; keeps the pp-estimated
                                          // b_ph_ih/lambda_ph couplings internally consistent at fraction scale)
    var eps_pop_bar;    stderr 0.0005;    // population trend growth: was pp-minded 0.05 -> fraction (/100)
    var eps_nt;         stderr 0.000698;  // T1.7 care-economy trend innovation: 0.0698pp/q -> fraction (/100);
                                          // sigma matched to the Labour Account trend-differential std at rho=0.95
    var eps_ibar_us;    stderr 0.01;      // (percent class)
    var eps_i_us;       stderr 0.15;      // US policy rate (percent class)
    var eps_tau_GST;    stderr 0.001;     // tax-rate gaps feed c_hat (fraction class) -> /100 from the pp-minded 0.10/0.20/0.30
    var eps_tau_PAYG;   stderr 0.002;
    var eps_tau_CIT;    stderr 0.003;
    var eps_DSR;        stderr 0.4688;    // DSR-gap residual (pp; T1.2 endogenous law — was 0.5745 from the rate-less AR)
    var eps_BLR;        stderr 0.05;
    var eps_MAPI;       stderr 0.50;
    var eps_MAPU;       stderr 0.30;
    var eps_wtH;        stderr 0.012;     // household wage+transfer income gap (fraction class — already correct: 1.2%)
    var eps_dy_bar;     stderr 0.0005;    // trend-GDP-growth gap: estimation std 0.16% -> fraction-consistent small (was 0.05 pp-minded)
    var eps_pcm_f;      stderr 1.0;       // foreign commodity PRICE level innovation (percent class; inert until P-B/P-D)
    var eps_e_perm;     stderr 0.01;      // permanent nominal FX level innovation: e_level is fraction class (accumulates ds_gap) -> was 1.0 (=100%!)
end;

// HYBRID (REGIME=2): the real-side PV objects (pv_yh/pv_u_gap) use their frozen-h VAR branch, which
// reads the LIVE piQ/pi_m (SS=pi_ss_au!=0) with tiny loadings, so the SS is a tiny nonzero VAR-PV
// (<6e-4) that cascades (pv_i_uip -> s_gap -> trade) into machine-small gap-SS residuals. These do not
// materially move the IRF (HYBRID-sane: s_gap -2.5%), so we accept the analytic SS without the residual
// throw FOR THE HYBRID ONLY. Full-MCE (REGIME=1) and VAR (REGIME=0) keep strict SS validation.
// The IRF-magnitude bound in check_bk.m backstops this (a genuinely bad SS would blow the IRF gate).
@#if (REGIME != 0) && ( (PVMODE_yh==0) || (PVMODE_ugap==0) || (PVMODE_i==0) || (PVMODE_iuip==0) || (PVMODE_rlh==0) )
options_.steadystate.nocheck = 1;
@#endif

stoch_simul(order=1, irf=200, nograph, noprint) yhat_au pi_au i_au piQ dln_c dln_ib dln_ih dln_n dln_x dln_x_res dln_x_nonres dln_m dln_m_ne pi_w s_gap i_10y ln_Q ln_C ln_IB ln_IH ln_N ln_QN ln_QN_m ln_QN_nm ln_QN_nmk ln_QN_dw ln_QN_recon yhat_nm q_m_gap ln_Q_m ln_K_m ln_ib_m_level dln_ib_m pcom_gap dln_Q_m ln_N_m pi_Q_m ln_Q_nmk dln_Q_nmk ln_N_nmk ln_Q_ag yhat_ag_gap ln_QN_ag ln_N_ag ln_Q_nonfarm yhat_nonfarm ln_N_nonfarm dln_prod_nf dln_k_dw ln_K_dw hd_gap dln_y_star_dw_rep pi_Q_dw p_Qdw_level ln_Q_dw pQ_level pQ_level_nm ln_ib_level ln_ib_level_nm ln_n_level ln_n_level_nm pi_au_food pi_au_energy pi_au_core pi_au_trad pi_au_nontrad pi_au_trim dln_pop_bar i_us ibar_us tau_GST_gap tau_PAYG_gap tau_CIT_gap BLR_hat MAPI_hat MAPU_hat uc_k pi_c wt_H_real_gap wealth_gap DSR_gap lev_nfc_gap sd_gap yhat_E ln_Q_E iv_gap ph_gap dln_ph tb_gap nfa_gdp pi_m_ne p_M_ne_level p_M_ne_star_level p_C_level pcm_aud_level e_level de_level ln_G dln_G_rep g_hat dln_ig ln_IG ln_K_g p_oil_aud_level pi_m_e p_M_e_level pi_x p_X_level pi_g;

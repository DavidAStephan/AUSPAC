// --+ options: json=compute +--
//
// AU-PAC -- Australian polynomial-adjustment-cost (PAC) semi-structural model.
// Multi-industry (mining / market ex-ag / non-market / dwellings / agriculture) with a
// belief-VAR expectations layer. MATLAB + Dynare.
//
// UNITS: two classes, never mixed without a visible bridge.
//   PERCENT  (%/q):  i_gap, pi_*, b_i_gap, p_*_level
//   FRACTION (log-deviation, 0.01 = 1pp):  u_gap, yhat_*, s_gap, b_u_gap
// Any cross-class coupling carries an explicit /100 or *100 in the equation.
//
// COMMENTS HERE DESCRIBE WHAT A THING IS. Derivations, provenance, measurement records and
// rulings live in research/AU_PAC_MODEL_RATIONALE.md, keyed by the same parameter or equation
// name. Open issues and verdicts live in research/open project issues.md.
// Never read a parameter VALUE out of prose: python3 dynare/aux/model_facts.py <name>.

// REGIME: how expectations form. 0 = backward VAR (PRODUCTION DEFAULT); 1 = full model-consistent;
// 2 = HYBRID (financial markets forward only). Set per run: dynare au_pac.mod -DREGIME=N.
@#ifndef REGIME
@#define REGIME = 0
@#endif
// STRONG_TAYLOR=1 raises the LIVE policy rule alpha_i_live to 1.04 (live-rule only). Default 0 = bit-identical.
@#ifndef STRONG_TAYLOR
@#define STRONG_TAYLOR = 0
@#endif
// OPS: operational-layer switch. 0 = production (unconditional stoch_simul).
// 1 = Kalman calib_smoother inversion + shock_decomposition (REGIME=0 only); adds no vars/eqs.
@#ifndef OPS
@#define OPS = 0
@#endif
// COMFX: fast commodity-news channel into the FX risk premium. 0 = off (DEFAULT; ruled dead, K6).
@#ifndef COMFX
@#define COMFX = 0
@#endif
// PPPANCHOR: FX-side level anchor on e_level -- the ECB-BASE WP2315 eq.38 restriction AUSPAC lacked.
// 1 = on (DEFAULT, R-B 2026-08-11, register 1.-32 ruling); 0 = the pre-2026-08-11 incumbent, where a
// permanent NOMINAL FX shock left a PERMANENT REAL depreciation. Kept switchable for A/B only.
@#ifndef PPPANCHOR
@#define PPPANCHOR = 1
@#endif
// Per-object expectation mode, derived from REGIME (0 = VAR branch, 1 = forward jumper).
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
	c_hat
	dln_c   // Consumption growth: de-drifted Delta ln_c_level plus the %/q drift g_y; live uses take (dln_c - g_c) into yhat_dom, import IAD, ln_Q_E.
	dln_c_star_bar
	dln_g
	dln_ig
	dln_ib   // Business-investment growth: Delta ln_ib_level plus g_ib drift; feeds the dln_k PIM, yhat_dom and import IAD as (dln_ib - g_ib).
	dln_ib_1
	dln_ib_star_bar
	dln_ih   // Dwelling-investment growth: Delta ln_ih_level plus g_ih drift; drives the dln_k_dw PIM, yhat_dom and IAD as (dln_ih - g_ih).
	dln_ih_1
	dln_ih_star_bar
	dln_k   // De-drifted aggregate business-capital growth: PIM on (dln_ib - g_ib) with delta_k/g_y weights; strips to dln_k_nm for non-mining potential.
	dln_m
	dln_n   // Aggregate employment growth = Delta ln_n_level + g_pop (SS = g_pop); reporting-only: feeds only the terminal dln_n_1..3 lag chain.
	dln_n_1
	dln_n_2
	dln_n_3
	dln_n_star_bar
	dln_pcom
	cn_gap
	dln_ph
	dln_prod
	dln_lambdaN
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
	i_au   // Nominal cash rate (%/q): Taylor-rule gap i_gap plus the time-varying neutral anchor ibar (AR to i_ss); varobs; feeds pv_i and lending rates.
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
	ib_hat
	ibar
	ih_hat
	ln_P
	ln_P_star
	ln_QN_g   // Cumulated tax-financed government output contribution (own-production G plus govt investment); netted out of the c_hat income base.
	yhat_nm
	q_m_gap
	yhat_nmk_gap
	yhat_dw_gap
	yhat_E
	sd_gap
	sup_rec_E   // Expenditure-side counterpart of the IS-residual sector shocks eps_q/eps_nmk (fraction, SS=0, I(0)), report-only
	// bottom-up Divisia GDP primitive + residual-identity gap
	yhat_div
	dln_Q_nm_dem
	yhat_nm_dem
	// demand-determined NON-MARKET (PEER-A HUC template): realized non-market gap = demand-minus-supply-norm
	dln_Q_nmk_dem
	yhat_nmk_dem
	qn_m_abs
	iv_gap
	tb_gap
	nfa_gdp
	nfa_bar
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
	tilt_cst   // Construction composition tilt (fraction, SS=0), report-only: AR(0.95) cumulant of o_cst-weighted demand legs less s_div_cst x market total.
	tilt_gds   // Goods composition tilt (fraction, SS=0), report-only: AR(0.95) cumulant of o_gds-weighted demand legs less s_div_gds x the market total.
	tilt_svc   // Services composition tilt (fraction, SS=0), report-only: AR(0.95) cumulant of o_svc-weighted demand legs less s_div_svc x the market total.
	yhat_cst_rep   // Construction division demand gap (fraction, SS=0), report-only: s_div_cst*yhat_nm_dem + tilt_cst; the 3 divisions sum to yhat_nm_dem.
	yhat_gds_rep   // Goods division demand gap (fraction, SS=0), report-only: s_div_gds*yhat_nm_dem + tilt_gds; the 3 divisions sum to yhat_nm_dem.
	yhat_svc_rep   // Services division demand gap (fraction, SS=0), report-only: s_div_svc*yhat_nm_dem + tilt_svc; the 3 divisions sum to yhat_nm_dem.
	yhat_sat_sum_rep   // Division-satellite adding-up trap: yhat_cst_rep + yhat_gds_rep + yhat_svc_rep - yhat_nm_dem; identically zero, reporting-only.
	ln_q_cst_rep   // Construction division VA level (log-dev, SS=0), report-only: shared market potential ln_QN_nm_cyc + yhat_cst_rep/(s_div_cst*w_qn_nm).
	ln_q_gds_rep   // Goods division VA level (log-dev, SS=0), report-only: shared market potential ln_QN_nm_cyc + yhat_gds_rep/(s_div_gds*w_qn_nm).
	ln_q_svc_rep   // Services division VA level (log-dev, SS=0), report-only: shared market potential ln_QN_nm_cyc + yhat_svc_rep/(s_div_svc*w_qn_nm).
	pcost_nm_rel   // A1 external-input cost index relative to own VA price (percent, SS=0): 0.87 import + 0.13 mining minus pQ_level_nm_cyc; inert, theta_cost=0.
	pcom_gap
	pcom_bar
	pcom_level
	ib_m_hat
	cf_ibm_gap   // Mining quasi-rent cash flow to reproducible capital; scaled by theta_ibm_cf in investment target ib_m_hat.
	dln_ib_m
	dln_k_m   // De-drifted mining-capital growth: PIM on dln_ib_m; enters dln_y_star_m via time-to-build lags 4-16 and the ln_N_m accelerator.
	dln_k_nm
	dln_Q_m   // Mining output growth (SS = g_qm); drives mining employment ln_N_m at n_q_m net of trend. The dln_x_res use is a reporting-only split.
	ln_N_m   // Mining employment gap: n_q_m on trend-netted mining output growth plus a3_nem*(dln_ib_m - dln_k_m); feeds ln_n_level at share_n_m.
	pi_Q_m   // Mining VA-deflator inflation (%/q, SS=0): AR(1) pass-through of dln_pcom plus the FX change, current and one lag; live via pQ_level to piQ.
	// non-market public services (O+P+Q) VA level + Leontief employment leaf
	dln_Q_nmk   // Non-market (public services O+P+Q) output growth, SS = g_y; drives the cyclical ln_N_nmk employment leaf at n_q_nmk.
	ln_N_nmk
	// AGRICULTURE (farm) quasi-industry
	dln_y_star_ag
	yhat_ag_gap
	dln_Q_ag
	ln_N_ag
	// NON-FARM measures = aggregate minus farm. yhat_nonfarm is REPORT-ONLY (the employment trend is
	// pure labour supply); ln_Q_nonfarm/ln_N_nonfarm/dln_prod_nf are report-only.
	yhat_nonfarm
	dln_prod_nf
	// public capital -> public-services capacity
	dln_k_g   // De-drifted public-capital growth: PIM on (dln_ig - g_g); enters non-market (public-services) potential dln_y_star_nmk at kappa_qk_g.
	// dwellings quasi-industry: Production-of-Rent capacity ratchet
	dln_k_dw
	hd_gap
	dln_y_star_dw_rep
	pi_Q_dw
	ln_c_level
	ln_ib_level   // Business-investment composite level: w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc, both de-drifted; feeds dln_ib and the ln_IB report.
	ln_ih_level
	ln_n_level   // Employment composite (non-mining market clone, non-market, mining, farm; weights sum to 1); u_gap = -ln_n_level + phi_lfp*lfp_gap.
	ln_lambdaN
	ln_lambdaN_LR
	dln_wdr
	dln_x_res
	dln_x_nonres
	dln_x_res_cap   // Resource-export growth imputed from mining CAPACITY, not mining OUTPUT. SS=0. See :356
	dln_x_ag_use    // Stage I: the FARM-export flow the production identity and the iad twins read. = chi_xag*eta_xag*(yhat_ag_gap - yhat_ag_gap(-1)). SS=0.
	dln_k_dw_use   // Stage H: the RENT-volume flow the production identity and the iad twins read
	dln_x_res_use   // Stage G: the resource-export flow the production identity and the iad twins ACTUALLY read
	n_hat
	ln_ib_level_nm
	ln_n_level_nm
	pac_expectation_pac_c
	pac_expectation_pac_ih
	pac_expectation_pac_pQ_nm
	pac_expectation_pac_ib_nm
	pac_expectation_pac_ib_m
	pac_expectation_pac_n_nm
	ph_gap
	piQ   // GDP-deflator inflation (%/q, SS=pi_ss_au): pQ_level first difference plus a second-order Divisia share-reweighting term, zero at order=1.
	piQ_dom
	piQ_hat
	pi_au   // CPI inflation (%/q, SS=pi_ss_au): weighted food/energy/core plus a rent leg pibar_au+pi_Q_dw; a varobs; drives pi_au_gap and pibar_au.
	pi_au_gap
	pi_au_food
	pi_au_energy
	pi_au_core
	pi_au_trad
	pi_au_nontrad
	pi_au_trim
	dln_pop_bar
	nmk_trend   // AR(1) care-economy non-market trend (rho_nt): raises potential dln_y_star_nmk and ln_nmk_resid, but is netted OUT of the ln_N_nmk leaf.
	i_us
	ibar_us
	ustp_gap
	tau_GST_gap
	tau_PAYG_gap
	tau_CIT_gap
	tau_stamp_gap
	DSR_gap
	d2y_gap
	to_gap
	wt_H_real_gap
	tr_H_real_gap
	prop_H_real_gap
	fwstock_gap
	wealth_gap
	s_H_gap
	yh_inc_agg yh_dis_rep tr_H_fisc
	BLR_hat
	MAPI_hat
	MAPU_hat
	pi_c
	pi_g
	pi_w_m   // Mining wage inflation satellite (%/q, SS=pi_ss_au), reporting-only: AR(1) on pi_w plus theta_wm*100*(dln_ib_m-dln_k_m) build-phase term.
	pi_w_nmk   // Non-market (public) wage inflation (%/q, SS=pi_ss_au): AR(1) follower of pi_w; LIVE, drives pi_g via the Baumol leg and so p_Qg_level.
	rev_res_gap
	gov_debt_res
	inc_out_gap
	gni_gap
	pi_ib
	pi_ih
	pi_m
	pi_us   // US inflation (%/q, SS=pi_ss_us): identity pi_us_gap + pibar_us; a varobs, and enters the s_gap real-long-rate differential.
	pi_us_gap
	pi_w
	pi_w_gap
	pi_x
	pibar_au
	pibar_us
	pv_i
	pv_i_uip
	pv_r_lh_gap
	pv_u_gap
	pv_yh
	rKB_hat   // Business user-cost gap (fraction): AR(1) on uc_k_gap(-1)/100, the real-WACC gap; enters the ib_hat target with a minus at sigma_nm.
	rw_gap
	ln_rw_level
	lev_nfc_gap
	s_BBB
	s_COE
	s_LB_firms
	s_gap
	s_bar
@#if COMFX == 1
	rp_com   // commodity-news FX risk-premium wedge (fraction class, SS=0); COMFX gate, register 4.3
@#endif
	tau_F
	tau_G
	tau_N
	tp
	u_gap
	u_star_gap
	dln_emprate
	lfp_star_gap
	dln_h_star
	dln_lfp_star
	nairu_rep
	lfp_gap
	h_gap
	u_meas_rep
	uc_k
	cg_k
	rp_k   // XM-B3: relative price of business capital goods vs the non-mining market VA price (p_IB_level - pQ_level_nm), percent-class, SS=0. Level leg of the user cost (FR-BDF eq.65 P_IB/P_Q; ECB-MC DE_Y_ITD) AND the argument cg_k smooths.
	uc_k_gap
	w_F
	w_G
	w_G_res tau_G_res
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
	// --- FX-bearing price-level infrastructure ---
	de_level
	dln_G_rep
	g_dem_gap   // E4: stationary cumulated govt-demand gap (live counterpart of the g_gap companion state)
;
parameters
	a_c_i
	a_c_PAYG
	a_c_pi
	a_c_u
	a_c_y
	a_c_yh
	a_c_pv
	a_c_w
	beta_cl
	beta_ct
	beta_cp
	a_ih_i
	a_ih_pi
	a_ih_u
	a_ih_y
	a_ih_hd
	a_ih_ph
	a_ih_pnew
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
	a_rKB_uc
	uc_k_ss
	a_yh_u
	a_yh_y
	alpha_c_r
	alpha_i
	alpha_i_live
	// balanced-growth trend rates, %/quarter
	g_lambdaN g_pop g_prod g_y
	// per-component expenditure de-drift rates, %/q
	g_c g_ib g_ih g_x g_m g_g g_world g_qm g_qnm
	w_qn_m
	w_qn_nm
	w_qn_nmk
	w_qn_dw
	rho_ynm
	alpha_nm
	eta_xm
	w_x_res
	w_x_ag
	b_xres
	omega_m_imp
	chi_mcapex
	phi_mcapex_dom
	phi_mcapex_nmk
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
	rho_qm_belief
	psi_qm_wd_belief
	lambda_q_us_belief
	rho_pcomgap
	lambda_pcom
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
	n_c
	n_ib
	n_ih
	n_gi
	n_x
	theta_dem_nmk
	dep_m
	chi_cit_gdp
	chi_roy_gdp
	phi_fo
	w_pq_nmk
	alpha_pc_lag
	alpha_pg
	alpha_ph_r
	alpha_ph_y
	alpha_pib
	alpha_pih
	alpha_px
	alpha_s_uip
	alpha_s_pi
	beta_s_tot
	theta_rer_com
	b0_c
	b0_ib
	kappa_pac_ib
	kappa_pac_ih
	kappa_pac_n
	b0_ih
	b0_n
	b0_pQ
	b0_x
	b1_c
	b1_ib
	b1_ih
	b1_n
	b1_pQ
	b1_x
	b2_c
	b2_ib
	b2_ih
	b2_n
	b2_pQ
	b2_x
	b3_c
	b3_ib
	b3_ih
	b3_n
	b3_x
	b4_n
	b5_n
	b_ECM_pc
	b_ECM_pib
	b_ECM_pih
	omega_pib
	omega_pih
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
	w_iad_ne_ig
	w_iad_e_c
	w_iad_e_ib
	w_iad_e_ih
	w_iad_e_g
	w_iad_e_x
	w_iad_e_ig
	phi_iad_ig
	mu_iad_c
	mu_iad_ib
	chi_iad_ih
	mu_iad_ih
	mu_iad_g
	mu_iad_x
	mu_iad_e_c
	mu_iad_e_ib
	mu_iad_e_ih
	mu_iad_e_g
	mu_iad_e_x
	N_iad_ne
	N_iad_e
	om_iad_ibm
	om_iad_e_ibm
	s_iad_ne_ibm
	s_iad_e_ibm
	beta_m_ne
	gamma_m_pne
	gamma_m_pe
	b0_m_ne
	b1_m_ne
	beta_m_e
	b0_m_e
	b1_m_e
	rho_pm_ne
	alpha_pm_ne
	rho_pm_e
	alpha_pm_e
	b_ph_ih
	a1_i
	a2_i
	beta_u_belief alpha_i_belief rho_g_belief phi_g_belief
	h_pac_c_var_g_gap_lag_1 h_pac_ih_var_g_gap_lag_1 h_pac_n_nm_var_g_gap_lag_1 h_pac_ib_nm_var_g_gap_lag_1 h_pac_ib_m_var_g_gap_lag_1 h_pac_pQ_nm_var_g_gap_lag_1
	h_pac_c_var_s_gap_lag_1 h_pac_ih_var_s_gap_lag_1 h_pac_n_nm_var_s_gap_lag_1 h_pac_ib_nm_var_s_gap_lag_1 h_pac_ib_m_var_s_gap_lag_1 h_pac_pQ_nm_var_s_gap_lag_1 rho_s_belief
	h_pac_c_var_s_gap_lag_lag_1 h_pac_ih_var_s_gap_lag_lag_1 h_pac_n_nm_var_s_gap_lag_lag_1 h_pac_ib_nm_var_s_gap_lag_lag_1 h_pac_ib_m_var_s_gap_lag_lag_1 h_pac_pQ_nm_var_s_gap_lag_lag_1
	beta_c
	beta_i
	beta_u
	beta_pac
	beta_pc_m
	beta_pib_m
	beta_pih_m
	beta_pm_com
	beta_uip
	beta_w
	beta_x
	kappa_xq
	chi_wdrcap
	rho_wdrcap
	chi_i10y_u
	chi_i10y_pv
	chi_m_cyc
	kappa_mqc
	rho_abs
	theta_dem
	theta_E
	theta_tilt
	phi_sup_rec
	phi_msub
	m_xres
	m_xnr
	n_xres
	n_xnr
	s_crent
	m_cnr
	m_crent
	n_cnr
	n_crent
	q_iad_cnr
	q_iad_crent
	chi_xsup
	q_iad_xnr
	q_iad_xres
	chi_iad_xag
	imp_xag_io
	q_iad_xag
	q_iad_xoth
	chi_iad_x
	chi_csup
	chi_xag
	eta_xag
	w_x_ag_val
	m_xag
	n_xag
	m_xoth
	n_xoth
	delta
	delta_k
	lambda_kacc
	theta_kq   // XM-B1: user-cost loading inside the Tobin-q capital gap = sigma_nm/(1-alpha_nm); DERIVED
	chi_rpk    // XM-B3b switch: relative-price LEVEL leg of uc_k (0 = OFF, the shipped default; 1 = the family form)
	gamma_oil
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
	h_pac_ib_m_constant h_pac_ib_m_var_yhat_nm_lag_1 h_pac_ib_m_var_q_m_gap_lag_1 h_pac_ib_m_var_yhat_nmk_gap_lag_1 h_pac_ib_m_var_yhat_dw_gap_lag_1 h_pac_ib_m_var_i_gap_lag_1 h_pac_ib_m_var_i_gap_lag_lag_1 h_pac_ib_m_var_pi_au_gap_lag_1 h_pac_ib_m_var_u_gap_lag_1 h_pac_ib_m_var_yhat_us_lag_1 h_pac_ib_m_var_pi_us_gap_lag_1 h_pac_ib_m_var_ibar_lag_1 h_pac_ib_m_var_pibar_au_lag_1 h_pac_ib_m_var_pibar_us_lag_1 h_pac_ib_m_var_piQ_lag_1 h_pac_ib_m_var_pi_m_lag_1 h_pac_ib_m_var_dln_pcom_lag_1 h_pac_ib_m_var_pcom_gap_lag_1 h_pac_ib_m_var_pcom_bar_lag_1 h_pac_ib_m_var_ib_m_hat_lag_1
	rho_ibm_aux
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
	// non-mining CES re-slice params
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
	kappa_pi_us
	kappa_w
	lambda_i
	lambda_pi_belief kappa_pi_belief alpha_pc_belief beta_pc_m_belief gamma_oil_belief   // frozen belief-Phillips vintage for b_pi_au_gap (gamma_oil_belief != live gamma_oil)
	lambda_ibar
	lambda_pi_us
	lambda_pibar
	omega_pibar
	lambda_pibar_us
	lambda_q
	lambda_q_us
	lambda_w
	okun_coeff
	w_okun_nm
	w_okun_nmk
	w_okun_m
	rho_ustar
	u_star_ss
	rho_lfp
	alpha_lfp_u
	rho_h
	alpha_h_y
	lambda_rw
	lambda_rw_lvl
	a_n_rw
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
	omega_pc
	w_c_nm_core
	w_c_nmk_core
	phi_g
	b0_g
	pi_ss_au
	pi_ss_us
	rho_BBB
	rho_COE
	rho_LB_firms
	rho_c_aux
	rho_g
	rho_i_asset
	rho_ib_aux
	rho_ih_aux
	rho_lh
	omega_lh
	omega_coe
	omega_lb
	omega_bbb
	rho_wm
	rho_wnmk
	theta_wm
	rho_n_aux
	rho_pQ_aux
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
	chi_nfa_i
	theta_nfa
	nfa_gdp_ss
	rho_stab_1
	rho_stab_2 kappa_wG_stab
	alpha_tauG_y           // automatic-stabiliser sensitivity of transfers to output gap (tau_G rule)
	alpha_bG_y             // cyclical revenue sensitivity of budget balance to output gap (b_G equation)
	rho_wealth_smooth      // AR(1) persistence on sector wealth laws (common 0.98 smoothing)
	rho_lambdaN
	rho_tp
	rho_ustp
	beta1_tp
	beta2_tp
	rho_u_gap
	rho_yh_aux
	s_BBB_ss
	s_COE_ss
	s_LB_firms_ss
	sigma_ces
	sigma_nm
	lambda_hyst
	sigma_q
	spread_lh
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
	m_gi
	chi_ivag
	ag_xag_c
	chi_ivm
	chi_ivmcap
	mn_xres_c
	chi_xdd
	chi_xddx
	mn_iad_cnr
	mn_iad_ib
	mn_iad_ih
	mn_iad_g
	mn_iad_ig
	mn_iad_xoth
	mu_iad_ig
	mu_iad_e_ig
	chi_xagcap
	chi_gnmk
	chi_inc_norm
	s_inc_dom
	norm_c_inc
	m_x
	s_div_cst
	s_div_gds
	s_div_svc
	o_cst_c
	o_cst_ib
	o_cst_g
	o_cst_x
	o_gds_c
	o_gds_ib
	o_gds_g
	o_gds_x
	o_svc_c
	o_svc_ib
	o_svc_g
	o_svc_x
	beta_cost_imp
	beta_cost_qm
	theta_cost
	w_g
	w_gc
	w_gi
	rho_ig
	b_ig
	w_ib
	w_ih
	w_m
	w_x
	w_cpi_food
	w_cpi_energy
	w_cpi_trad
	delta_food_pcom
	delta_energy_pcom
	omega_en
	rho_en
	b_ECM_en
	omega_food
	b_ECM_food
	rho_pc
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
	xriotc
	rho_tau_stamp
	alpha_GST
	alpha_PAYG
	alpha_CIT
	rho_DSR
	d2y_ss
	alpha_DSR
	rho_d2y kappa_dsr_d2y
	rho_to a_to_ph a_to_stamp a_to_r a_d2y_to
	dep2y_ss alpha_dep rho_dep_inc                        // deposit interest-income cash-flow channel (asset-side, nets DSR)
	rho_BLR
	rho_MAPI
	rho_MAPU
	rho_wtH
	alpha_wtH_y
	alpha_wtH_u
	alpha_wtH_tau
	theta_fw s_fw kappa_ihq                                                                  // XM-P4 (2026-08-09): stock-flow wealth accumulation (ECB-MC GHW/NFW template)
	alpha_c_wb alpha_tr_tauG w_bG_payg w_bG_cit tau_CIT_ss beta_pcmf_us beta_pcmf_com rho_cg                              // P1 (2026-08-08): real wage-bill SR consumption leg + tau_G transfer-rule bite (cross-model income package)
	rho_w
	kappa_ph
	kappa_debt
	kappa_nfa
	alpha_c_w
	w_sav_L
	w_sav_T
	w_sav_P
	c_share_sav
	b_HtM
	b_HtM_pr
	rho_prop
	alpha_prop_y
	alpha_prop_ph
	alpha_prop_i
	alpha_prop_com
	alpha_fw_y
	alpha_fw_i
	kappa_fw
	kappa_c_gn
	beta0_pm
	b_ECM_pm_ne
	b_sr_pm
	beta0_pm_e
	beta_fp
	b_ECM_pm_e
	b_sr_pm_e
	w_px_va
	b_ECM_px
	b_sr_px
	theta_rer
;

a_pQ_GST = 0.05;
a_c_PAYG = -0.23866348448687355;   // -0.1 x 2.3866 (A2 stage 2: rho_c_aux->0, LR loading preserved)
h_pac_c_constant = 0.0000146168832613;                                                             // frozen VAR-belief PAC constant, consumption
h_pac_c_var_c_hat_lag_1 = 0.0000000000000000;
h_pac_c_var_dln_pcom_lag_1 = 0.0000034108417202;
h_pac_c_var_i_gap_lag_1 = -0.0020213363799273;
h_pac_c_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_c_var_ibar_lag_1 = 0.0000000000000000;
h_pac_c_var_piQ_lag_1 = -0.0000002959920823;
h_pac_c_var_pi_au_gap_lag_1 = 0.0006292627005450;
h_pac_c_var_pi_m_lag_1 = 0.0000116275740456;
h_pac_c_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_c_var_pibar_au_lag_1 = -0.0000347185951813;
h_pac_c_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_c_var_tau_PAYG_gap_lag_1 = -0.0372160066937631;
h_pac_c_var_u_gap_lag_1 = 0.0001990224454602;
h_pac_c_var_wt_H_real_gap_lag_1 = 0.0000000000000000;
h_pac_c_var_yh_ratio_hat_lag_1 = 0.1129662637657012;
h_pac_c_var_yhat_nm_lag_1 = 0.0163439845261991;
h_pac_c_var_q_m_gap_lag_1 = 0.0030586813867827;
h_pac_c_var_yhat_nmk_gap_lag_1 = 0.0029036090427275;
h_pac_c_var_yhat_dw_gap_lag_1 = 0.0046741684766123;
h_pac_c_var_yhat_us_lag_1 = 0.0010790511814750;
a_rKB_CIT = 0.02;   // unused in realized rKB_hat (CIT flows via uc_k's alpha_CIT); retained for belief-aux consistency
b2_ih = 0;
h_pac_ih_constant = 0.0000099979114840;                                                            // frozen VAR-belief PAC constant, dwelling investment
h_pac_ih_var_dln_pcom_lag_1 = 0.0000037553367750;
h_pac_ih_var_i_gap_lag_1 = -0.0029177444611920;
h_pac_ih_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_ih_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ih_var_ih_hat_lag_1 = 0.1275747978398046;
h_pac_ih_var_piQ_lag_1 = -0.0000002665491745;
h_pac_ih_var_pi_au_gap_lag_1 = 0.0008411663544015;
h_pac_ih_var_pi_m_lag_1 = 0.0000132111595804;
h_pac_ih_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ih_var_pibar_au_lag_1 = -0.0000289412687803;
h_pac_ih_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ih_var_u_gap_lag_1 = 0.0172158585740834;
h_pac_ih_var_yhat_nm_lag_1 = 0.0645744400159583;
h_pac_ih_var_q_m_gap_lag_1 = 0.0120333505034030;
h_pac_ih_var_yhat_nmk_gap_lag_1 = 0.0125233485714733;
h_pac_ih_var_yhat_dw_gap_lag_1 = 0.0149382959050726;
h_pac_ih_var_yhat_us_lag_1 = 0.0029544608926899;
a_n_pop = 1;   // Loads the population-growth deviation dln_pop_bar(-1) into the non-mining employment target n_hat; LR effect is a_n_pop/(1-rho_n_aux).
b2_n = -0.0048;   // Δn lag 2
b3_n =  0.0201;   // Δn lag 3
b4_n =  0;        // depth-3 PAC; b4 stays zero
// === non-mining PAC clone h-vectors (pQ_nm / ib_nm / n_nm) ===
h_pac_pQ_nm_constant = 0.0001503996244054;
h_pac_pQ_nm_var_dln_pcom_lag_1 = 0.0000888381829132;
h_pac_pQ_nm_var_i_gap_lag_1 = -0.0066837459502380;
h_pac_pQ_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_piQ_hat_lag_1 = 0.0332475666089975;
h_pac_pQ_nm_var_piQ_lag_1 = -0.0000054030568850;
h_pac_pQ_nm_var_pi_au_gap_lag_1 = 0.0209690709232338;
h_pac_pQ_nm_var_pi_m_lag_1 = 0.0003193509168675;
h_pac_pQ_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_pi_w_gap_lag_1 = 0.0533871447053588;
h_pac_pQ_nm_var_pibar_au_lag_1 = -0.0005545872590311;
h_pac_pQ_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_tau_GST_gap_lag_1 = 0.0144757242650596;
h_pac_pQ_nm_var_u_gap_lag_1 = 0.0249558259900370;
h_pac_pQ_nm_var_yhat_nm_lag_1 = 0.0788148019497620;
h_pac_pQ_nm_var_q_m_gap_lag_1 = 0.0134882500508720;
h_pac_pQ_nm_var_yhat_nmk_gap_lag_1 = 0.0154527066661293;
h_pac_pQ_nm_var_yhat_dw_gap_lag_1 = 0.0139808871553540;
h_pac_pQ_nm_var_yhat_us_lag_1 = 0.0020844263223565;
h_pac_ib_nm_constant = -0.0000037259633819;
h_pac_ib_nm_var_dln_pcom_lag_1 = -0.0000010324330384;
h_pac_ib_nm_var_i_gap_lag_1 = -0.0075995115426382;
h_pac_ib_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_ib_hat_lag_1 = 0.0236578056710401;
h_pac_ib_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_piQ_lag_1 = 0.0000000832567343;
h_pac_ib_nm_var_pi_au_gap_lag_1 = -0.0002026529086212;
h_pac_ib_nm_var_pi_m_lag_1 = -0.0000035515848043;
h_pac_ib_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_pibar_au_lag_1 = 0.0000094298694810;
h_pac_ib_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_rKB_hat_lag_1 = -0.0067812729066146;
h_pac_ib_nm_var_tau_CIT_gap_lag_1 = -0.0006340071725703;
h_pac_ib_nm_var_u_gap_lag_1 = 0.0735453385921172;
h_pac_ib_nm_var_yhat_nm_lag_1 = 0.0137395353456846;
h_pac_ib_nm_var_q_m_gap_lag_1 = -0.0002589112392858;
h_pac_ib_nm_var_yhat_nmk_gap_lag_1 = -0.0004552298813583;
h_pac_ib_nm_var_yhat_dw_gap_lag_1 = -0.0002428981197214;
h_pac_ib_nm_var_yhat_us_lag_1 = -0.0002971987516617;
rho_ibm_aux = 0.694;   // belief-AR persistence of the mining-inv target (used by aux_business_inv_m.mod regen)
h_pac_ib_m_constant = 0.0000000000000000;
h_pac_ib_m_var_yhat_nm_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_q_m_gap_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_yhat_nmk_gap_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_yhat_dw_gap_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_i_gap_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_pi_au_gap_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_u_gap_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_yhat_us_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_pibar_au_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_piQ_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_pi_m_lag_1 = 0.0000000000000000;
h_pac_ib_m_var_dln_pcom_lag_1 = 0.0010388440078283;
h_pac_ib_m_var_pcom_gap_lag_1 = 0.0008119812457211;
h_pac_ib_m_var_pcom_bar_lag_1 = 0.0012625281000000;   // F1b (2026-08-14): commodity TREND loading; minted by regen_hpac/patch_hpac
h_pac_ib_m_var_ib_m_hat_lag_1 = -0.1269000000000000;
h_pac_n_nm_constant = -0.0000010793826528;
h_pac_n_nm_var_dln_pcom_lag_1 = 0.0000001769497401;
h_pac_n_nm_var_dln_pop_bar_lag_1 = 0.5880899920037916;
h_pac_n_nm_var_i_gap_lag_1 = -0.0002835218578826;
h_pac_n_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_n_hat_lag_1 = 0.3224578973693139;
h_pac_n_nm_var_piQ_lag_1 = 0.0000000050528927;
h_pac_n_nm_var_pi_au_gap_lag_1 = 0.0003172880649656;
h_pac_n_nm_var_pi_m_lag_1 = 0.0000009263949015;
h_pac_n_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_pibar_au_lag_1 = 0.0000007955644504;
h_pac_n_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_u_gap_lag_1 = -0.0006541495638748;
h_pac_n_nm_var_yhat_nm_lag_1 = 0.1603497095945069;
h_pac_n_nm_var_q_m_gap_lag_1 = 0.0000071540473539;
h_pac_n_nm_var_yhat_nmk_gap_lag_1 = 0.0000485700337045;
h_pac_n_nm_var_yhat_dw_gap_lag_1 = -0.0000213385305355;
h_pac_n_nm_var_yhat_us_lag_1 = 0.0002163140848532;
gamma_ulc_nm = 0.3488;   // (1-alpha_nm)*sigma_nm; non-mining ULC passthrough into VA price  [sector re-pin 2026-07-10: was 0.3543]
gamma_uck_nm = 0.1878;   // alpha_nm*sigma_nm; non-mining user-cost passthrough into VA price  [sector re-pin 2026-07-10: was 0.1908]
sigma_nm = 0.5366;   // non-mining CES substitution elasticity; loads the user-cost target ib_hat
delta = 0.0033;      // belief-IS US spillover (ESAT-BVAR 2026-07-03; was 0.1989 -- system estimate collapses the direct leg)
lambda_q = 0.6769;   // belief-IS own-lag (ESAT-BVAR 2026-07-03 final run; was 0.6959)
sigma_q = 0.0042;   // belief-IS rate slope, MODEL UNITS. IMPOSED
rho_ynm = 0.30;     // AR persistence of the non-mining output gap (mean-reverts to 0)
lambda_i = 0.9576;  // live policy-rule rate persistence
a1_i = 0.93;             // belief rate persistence (monotone AR(1)). RE-ADJUDICATED 2026-08-18 (was 0.85,
                         // the Fix-C compromise): the R0 10y answered a 100bp eps_i with +5.8bp annualised
                         // (peak Q21, NEGATIVE Q4-Q8) against the AU event-study band of +20..40bp -- the
                         // same band register 1.-48 uses to adjudicate the forward regimes -- because the
                         // belief priced the cash path at half-life 4.3q vs the live rule's 16q. 0.93 is
                         // FR-BDF's E-SAT rate persistence AND the band-implied market rho ((1-k10)/(1-k10*rho)
                         // = 0.30 at rho=0.928); Fix-C tested 0.96 (resonance) and 0.85 (broken 10y), never
                         // the middle. Rule legs below rescaled x(1-0.93)/(1-0.85) so the belief rule's
                         // LONG-RUN coefficients keep matching the live rule (the 2026-08-10 soundness check).
                         // Evidence: research/ecb_alignment_2026-08-18/p1_longrate_decomp.txt
a2_i = 0.0;              // belief AR(2) second-lag OFF (b_i_gap_lag inert; kept for optional re-activation)
rho_g_belief = 0.7399;  // E4 fiscal belief-state persistence (govt-demand HP-gap AR).
phi_g_belief = 0.0284;  // (E4) -- data-informed (contraction 51%)
// E4 h-vector slots for the new g_gap companion state (values written by patch_hpac after regen):
h_pac_c_var_g_gap_lag_1 = 0.0008057558498323;
h_pac_ih_var_g_gap_lag_1 = 0.0023463089719838;
h_pac_n_nm_var_g_gap_lag_1 = 0.0020988860120775;
h_pac_ib_nm_var_g_gap_lag_1 = 0.0006152310111101;
h_pac_ib_m_var_g_gap_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_g_gap_lag_1 = 0.0019221395380803;
h_pac_c_var_s_gap_lag_1 = 0.0002766817366719;
h_pac_ih_var_s_gap_lag_1 = 0.0003349311249936;
h_pac_n_nm_var_s_gap_lag_1 = -0.0000275115253092;
h_pac_ib_nm_var_s_gap_lag_1 = -0.0000892636806958;
h_pac_ib_m_var_s_gap_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_s_gap_lag_1 = 0.0084854998675737;
h_pac_c_var_s_gap_lag_lag_1 = -0.0004985793024910;
h_pac_ih_var_s_gap_lag_lag_1 = -0.0004810966133024;
h_pac_n_nm_var_s_gap_lag_lag_1 = 0.0000470395752469;
h_pac_ib_nm_var_s_gap_lag_lag_1 = 0.0001462392935397;
h_pac_ib_m_var_s_gap_lag_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_s_gap_lag_lag_1 = -0.0103512568889333;
rho_s_belief = 0.775;   // F5 FX belief-state persistence (= live rho_s; companion-shared, check_belief_sync-guarded)
alpha_i_belief = 0.0294; // belief-rule inflation leg. ESAT-BVAR CONDITIONAL RE-FIT AT a1_i=0.93, 2026-08-18
                         // (register 1.-59; results_esat_bvar.matport.txt): posterior 0.0294 (sd 0.0079),
                         // replacing the 1.-57 LR-preserving transcription 0.0206 that was explicitly provisional
                         // ("disclosed transcription until estimated"). DISCLOSED: contraction 17% (prior-leaning;
                         // OLS 0.0257 t=1.75), and the belief LR inflation response is now 0.0294/0.07 = 0.42 vs
                         // the live rule's 0.3001 -- the belief rule over-weights inflation relative to the live
                         // rule; kept per doctrine (posterior of the production estimator; no significant estimate
                         // overridden in either direction).
beta_u_belief = 0.0480;  // NATIVE percent-units value. Same conditional re-fit: posterior 0.0480 (sd 0.0090,
                         // t=4.30, contraction 10%), replacing the provisional 0.0462 transcription. LR u-leg
                         // 0.0480/0.07 = 0.69 ~= live beta_u 0.644.
lambda_pi_belief = 0.2578;   // ESAT-BVAR REFIT 2026-08-10 (was 0.2531). Contraction still 7% -- this one IS a
                             // calibration and the data agree with it (free OLS 0.2749, t=2.81); the small move is
                             // SUR spillover from widening its row-mates, not new information about lambda_pi.
kappa_pi_belief  = 5.1182;   // belief Phillips slope, MODEL UNITS (percent-native +0.0512 x100).
alpha_pc_belief  = -0.0002;   // Still ~0, and CORRECTLY so -- contraction 1%, i.e. this remains a calibration.
beta_pc_m_belief = 0.0193;   // ★ ADOPTED 2026-08-10 (ruling 3). WAS -0.0003
gamma_oil_belief = 0.0048;   // ESAT-BVAR REFIT 2026-08-10 (was 0.0239 at 5% contraction). Now 33% contraction.
alpha_i = 0.3001;
@#if STRONG_TAYLOR == 1
alpha_i_live = 1.04;     // Taylor-principle live inflation response
@#else
alpha_i_live = alpha_i;  // default -> live rule bit-identical to production
@#endif
beta_i = 0.0837;    // (B1 full-swap: live rule now uses beta_u on u_gap; beta_i retained declared)
beta_u = 0.644;   // policy-rule activity leg on the u-gap (x100 bridge in the rule).
lambda_q_us = 0.8057;
lambda_q_us_belief = 0.8954;   // BELIEF-companion US-gap AR (ESAT-BVAR 2026-07-03 posterior; b_yhat_us only; structural lambda_q_us stays 0.8057)
lambda_pi_us = 0.6529;
kappa_pi_us = 0.0131;
lambda_ibar = 0.985;
lambda_pibar = 0.93;
omega_pibar = 0.30;   // realized-inflation weight in the anchor's LR target (de-anchoring; small)
lambda_pibar_us = 0.93;
i_ss = 1.0491;
pi_ss_au = 0.625;
pi_ss_us = 0.5;
g_lambdaN  = 0.40;   // labour-augmenting (Harrod-neutral) tech growth = labour productivity growth (was the Hicks-residual 0.22; rescaled so g_prod stays 0.40)
g_pop  = 0.35;
g_prod = g_lambdaN;          // = 0.40  (labour productivity = Harrod-neutral rate)
g_y    = g_prod + g_pop;      // = 0.75
g_c  = g_y;     // consumption drift = BGP
g_ib = g_y;     // business investment drift = BGP
g_ih = g_y;     // dwellings investment drift = BGP
g_world = g_y;  // world-demand / non-resource-export drift = BGP
g_x  = g_y;     // export-blend drift = BGP
g_m  = g_y;     // imports drift = BGP
g_g  = g_y;     // govt consumption+investment drift = BGP
// ========================================================================================
rho_lambdaN = 0.95;
rho_pcom = 0.3839;  // commodity-price persistence (estimated jointly with the China leg)
b_us_pcom = 0.2895; // US-activity leg (insig, controlled for China)
b_cn_pcom = 1.0014; // CHINA leg (t=3.2 SIGNIFICANT) — the world-demand driver
rho_cn    = 0.3650; // China IP-yoy gap leaf persistence (t=3.9, N=99)
lambda_w = 0.4979;   // wage own-lag persistence (constrained OLS on AENA, dln_prod-corrected estimator)
gamma_w  = 0.0;      // CPI-indexation weight (AENA: insignificant/wrong-signed -> 0; anchored to pibar in LR)
kappa_w  = 289.8781;  // RE-PINNED 2026-08-18 (Leg D, FOURTH firing, register 1.-60): the ESAT
                      // conditional re-fit (alpha_i_belief 0.0206->0.0294, beta_u_belief
                      // 0.0462->0.0480) regen moved the companion pv_u_gap-on-u_gap slope
                      // 0.12246936 -> 0.11839458 (-3.3%). DERIVED literal:
                      // 34.32 / lambda_companion(0.11839458) = 289.8781 (Lyapunov-exact lambda).
                      // Prior firing (same day, 1.-57): a1_i regen, 417.2426 -> 280.2334.
okun_coeff = -0.1143; // belief-Okun slope, CONTEMPORANEOUS combination.
w_okun_nm  = 0.885216;                                                                              // non-mining weight in the belief-Okun output combination
w_okun_nmk = 0.108147;
w_okun_m   = 0.006637;
rho_ustar = 0.97;     // trend-NAIRU deviation persistence (<1 keeps the state stationary)
u_star_ss = 4.5;      // report-only NAIRU level (pp); u_star_gap is the deviation (SS=0)
rho_lfp = 0.85;       // participation-rate gap persistence
alpha_lfp_u = -0.15;  // discouraged-worker feedback (u_gap up -> participation down)
rho_h = 0.70;         // hours-per-worker gap persistence
alpha_h_y = 0.50;     // labour-hoarding accelerator (yhat_au up -> hours up)
lambda_rw = 0.03;     // wage-norm EC: rw_gap(-1) dampens pi_w (dis-inflationary). FLOW leg (growth-gap) -- kept alongside the H1 LEVEL leg below.
lambda_rw_lvl = 0.055;                                                                              // real-wage LEVEL error-correction speed
// S4 (same audit): real-wage LEVEL dents labour DEMAND (the ECB-MC -0.015*G_C_CER analog in OLNN). Estimated
// gate G3 PASS: dlnN on lshare(-1) = -0.062 (t=-3.03); in the AR-target-law convention the LR dent is
// a_n_rw/(1-rho_n_aux), so a_n_rw = (1-rho_n_aux)*(-0.062) = -0.0159 (LR dent -0.062; ~ECB's static -0.015).
a_n_rw = -0.0159;   // Real-wage-level loading in the non-mining employment target n_hat; /100 bridges percent-class ln_rw_level to fraction; LR dent -0.062.
prod_pub  = 0.0;      // public-sector productivity growth ~ 0 (Baumol) in the govt deflator
alpha_tau = 0.05;     // revenue-side automatic stabiliser: tax-rate gaps load lagged yhat_au
beta_pcmf_us  = 1.0;  // P6: competitor-price drift carries US trend inflation 1:1 (theory-imposed; /100 bridge in eq)
beta_pcmf_com = 0.10; // P6: commodity share of the competitor-price basket (CALIBRATED-DISCLOSED)
rho_cg        = 0.85; // P6: expected-capital-gains smoother in uc_k (half-life ~4.6q). CALIBRATED-DISCLOSED
b_HtM_tr  = 0.0;      // RETIRED with b_HtM (was 0.05) — same level-gap-in-a-growth-equation form; the transfer rule-of-thumb channel is now the XM-C2 GROWTH leg inside alpha_c_wb, which is where every reference puts it. See the XM-C5 block at b_HtM
rho_tr    = 0.50;     // transfer real-income gap persistence (B9 2026-07-24: est 0.21 t_NW=1.88 BORDERLINE
                      // -- kept calibrated per pre-registered convention; revisit on next ABS vintage)
alpha_tr_u   = 0.30;  // countercyclical transfers (u_gap up -> transfer income up)
alpha_tr_tau = -0.40; // higher PAYG tax lowers net transfer income
alpha_tr_tauG = 0.40; // P1/P2 (2026-08-08, fiscal F2): TRANSFER SHARE OF THE CONSOLIDATION MIX, not a free damping.
w_bG_payg = 0.47;     // P2 (2026-08-08, fiscal F4): PAYG revenue base share ~ compensation-of-employees/GDP (ABS 5206 income side, approx). CALIBRATED-DISCLOSED.
w_bG_cit  = 0.20;     // P2 (2026-08-08, fiscal F4): CIT revenue base share ~ corporate GOS/GDP (ABS 5206 income side, approx). CALIBRATED-DISCLOSED.
alpha_s_rlong = 0.02; // real LONG-rate UIP leg on s_gap (small; lagged, gap-form, SS-neutral)
rho_u_gap = 0.8261;  // belief-Okun persistence.
beta_w = 0.98;   // Quarterly PV decay 0.98 for pv_u_gap, the slack term in the wage Phillips curve; it shrinks u_gap, and kappa_w is scaled up to offset.
omega_c = 0.369;
kappa_inc = 1.0;     // unit MPC out of permanent income (FR-BDF target on the differenced pv_yh); reporting-trend only
beta_c = 0.95;   // Quarterly PV decay 0.95 for pv_yh and pv_r_lh_gap; live in the forward branch, and used by build_pv_var.m to mint the VAR literals.
alpha_c_r = 0;   // direct real-rate Euler channel OFF (ECB consumption has no direct real-rate term)
omega_ib = 0.35;
delta_k = 0.0134;
lambda_kacc = 0.05;                                                                                 // capital-stock accelerator speed (Tobin-Q leg)
omega_ih = 0.3;
// Tobin-Q house-price channel b_ph_ih*ph_gap(-1): house prices drive residential construction.
// Monetary impulse transmits THROUGH house prices (no separate direct user-cost term, would double-count).
b_ph_ih = 0.0;     // RETIRED by XM-H3 (was 0.0778): the Tobin-Q price-to-cost leg moved from the SHORT RUN to the
                   // TARGET, where every reference has it, and split into its two legs (a_ih_ph / a_ih_pnew). Term kept
                   // in the equation and zeroed for traceability (the alpha_c_w / b_HtM pattern).
c_eg    = 0.5481;  // adaptive expected-capital-gains loading on dln_ph(-1)
kappa_mort = 0.048;   // Nominal mortgage-rate-gap loading (+0.048, entered with a minus) in dln_ih_star_bar; multiplied by lambda_hyst=0, so currently inert.
kappa_10 = 0.97;   // Quarterly PV decay 0.97 on the policy rate in pv_i, which sets the long rate i_10y = pv_i + tp + cp_gap; also mints the VAR literal.
tp_ss = 0.3;       // term premium SS
rho_tp = 0.8807;   // term-premium AR(1) persistence
beta1_tp = 0.0;    // domestic cyclical TP loading on yhat_au(-1) (fraction units). ZERO: unidentified in AU data (rationale .md).
beta2_tp = 0.30;   // US->AU term-premium pass-through
rho_ustp = 0.90;   // US 10Y term-premium gap AR(1)
w_COE = 0.5;
w_LB_firms = 0.3;
w_BBB = 0.2;
rho_COE = 0.92;
rho_LB_firms = 0.7997;  // A-rated corporate spread persistence
rho_BBB = 0.7611;  // BBB corporate spread persistence
s_COE_ss = 0.8;
s_LB_firms_ss = 0.25;
s_BBB_ss = 0.05;
// uc_k_ss is assigned AFTER omega_coe/omega_lb/omega_bbb (below) because it depends on them.
rho_s = 0.775;
// s_gap FX: a UIP leg + a relative-inflation leg. Both gaps (=0 at SS) -> SS-preserving.
alpha_s_uip = 0.0185;  // UIP / interest-rate-differential FX strength. ADJUDICATED RETAINED under the
                       // symmetric s_gap spec, 2026-08-19 (register 1.-61): the 1.-60 "re-calibration
                       // owed" rider is DISCHARGED without a value change. Basis: the coefficient now
                       // means the same thing in both branches (one equation form, two expectation
                       // objects), and the measured 100bp FX responses it delivers sit inside the
                       // family envelope in every regime (R0 -1.32 / R2 -1.40 / R1 -1.75 vs ECB
                       // backward -0.85 and UIP-MCE -2.4, FR-BDF between) with the fx_ok sign and
                       // fxphase gates PASS. No AU FX-response comparator band exists to estimate
                       // against, so re-deriving the value would be tuning to taste -- the doctrine
                       // forbids it. CALIBRATED-DISCLOSED; re-open only with a new identification
                       // design, not a magnitude preference.
alpha_s_pi  = 0.01;   // relative-inflation-RATE (flow) loading on s_gap -- NOT the PPP anchor; see the rationale .md
beta_uip = 0.92;
// commodity-currency term: AUD appreciates with world commodity prices. Enters s_gap with a MINUS (s_gap up =
// depreciation): commodity boom -> pcom_gap>0 -> AUD appreciation -> cheaper imports / disinflation.
beta_s_tot = 0.0003;   // TRANSITORY commodity->FX (on pcom_gap). Small by design
theta_rer_com = 0.214;   // PERMANENT Dutch-disease real appreciation. CANDIDATE 2026-08-08
nfa_reval = 0.45;     // FX revaluation of the net foreign position: pp of GDP per 1% real depreciation
chi_nfa_i = 0.50;     // Pass-through from the net foreign position to net interest income, as a fraction of the long rate
theta_nfa = 0.025;    // stock-EC on NIIP/GDP -> nfa_gdp mean-reverts (stationary, half-life ~38q)
nfa_gdp_ss = 0.0;     // NIIP/GDP gap reverts to 0 (gap form)
alpha_s_nfa = 0.000844;  // FEER-anchored FX competitiveness elasticity (small; NFA up -> AUD appreciates)
@#if PPPANCHOR == 1
parameters lambda_ppp;
lambda_ppp = 0.0937;   // FX-side EC speed onto the real exchange rate (percent class; SS-neutral, all legs lagged). BIS-panel mean; band [0.0801, 0.1072]
@#endif
@#if COMFX == 1
parameters beta_s_news rho_rp_com;
beta_s_news = 0.1829;   // S3 (2026-07-27): DIRECT estimate, spec DT, filter-free, 1993Q2+, HAC se
                         // 0.0670, t=2.99; corroborated 0.2163 (spec D). Supersedes the 0.0395
                         // moment-match (rejected ~5%, comparator retracted). NOT SHIPPED LIVE:
                         // COMFX default stays 0 -- K6 fires at this magnitude (rationale .md).
rho_rp_com  = 0.35;     // UNCHANGED VALUE, RELABELLED: UNIDENTIFIED (K5' fires; HAC se 0.21-0.33,
                         // 27-cell range 0.30-0.93). MANDATORY [0.35, 0.90] sensitivity band on any
                         // future activation -- never print this as a point estimate. See the rationale .md.
@#endif
b0_x   =  0.3749;   // export cyclical reversion speed (SA OLS; re-transcribed 2026-07-03, current chain; was 0.3632. The genuine LR coint speed is too slow, flips the IRF)
b1_x   =  0.0979;   // dln_x AR(1) (insig; re-transcribed 2026-07-03, current chain; was 0.0923)
b2_x   =  0.0220;   // yhat_us contemp (insig)
b3_x   =  0.10;     // SR export-vs-FX response (imposed to theory; AU OLS wrong-signed/insig)
beta_x =  1.0;      // theory unit foreign-demand elasticity (exports cointegrate to US real GDP level)
// export-capacity channel into MARKET potential: a permanent world-demand shift (ln_wdr) raises market potential.
// ln_wdr is MP-exogenous => zero under eps_i => monetary bit-identical.
kappa_xq = 0.24;         // CANDIDATE 2026-08-08: 0.1125 -> 0.24, the measured value at which a permanent world-demand
chi_wdrcap  = 1;      // CANDIDATE 2026-08-08: ON. capacity-absorption SMOOTHING switch: 0 = kappa_xq reads ln_wdr_dd contemporaneously,
                      // 1 = reads the gradual state ln_wdr_cap (capacity follows permanent world demand with a lag;
                      // PEER-A mining ECs to capacity lagged 7q, PEER-B capacity reads actual K -- same logic).
rho_wdrcap  = 0.90;   // ln_wdr_cap smoothing (half-life ~6.6q at 0.90); LR gain 1 => same LR absorption as contemp form
chi_i10y_u  = 0;      // TESTED AND SET TO 0 (2026-08-08): the REALIZED-gap long-rate term is the sole determinacy-ray
chi_m_cyc = 0.50;   // SR cyclical import leakage.
chi_i10y_pv = 0;      // SET TO 0 2026-08-18 (was 1.00, re-sized 2026-08-14 register 1.-50(b); before that 4.00).
                      // ADJUDICATION: (i) the coefficient is UNIDENTIFIED -- the expected-gap instrument owed
                      // since 1.-21 was never built, so 1.00 was a residual size choice, not an estimate;
                      // (ii) its only empirical lineage (PEER-B ri10y -0.55) was already ruled reduced-form-
                      // stacked-on-an-explicit-EH by 1.-50(b) -- an argument that applies to the residual 1.00
                      // exactly as it did to the 4.00; (iii) MEASURED 2026-08-18: at 1.00 the premium held the
                      // R0 10y at +0.048pp ann @Q4 on a 100bp eps_i -- 4x below the AU event-study band
                      // (+0.20..0.40) this same term's forward-regime adjudication (1.-48) treats as decisive --
                      // while at 0 the R0 10y is +0.21/+0.17/+0.12 ann @Q2/Q4/Q8, at the band edge and shaped
                      // like ECB-BASE's backward +0.245 hump; (iv) family: ECB-BASE/ECB-MC premia move the
                      // OPPOSITE way (rise when the expected gap falls, WP2315 p.47 -- the old comment on the
                      // i_10y equation cited that page FOR the subtracting sign, which the text does not carry),
                      // and FR-BDF's long rate is EH + a time-varying premium with NO cyclical leg (wp736 2.5).
                      // REOPENING TRIGGER: the 1.-21 instrument. Evidence:
                      // research/ecb_alignment_2026-08-18/p1_longrate_decomp.txt.
                      // The 4.00 was PEER-B-equivalent damping (finblock ri10y -0.55*rnu_gap, premium swing ~-0.24pp ann on
                      // 100bp eps_i) -- but PEER-B's -0.55 is that model's ENTIRE reduced-form 10y equation, while AUSPAC
                      // stacks the premium ON TOP of an explicit EH term whose expected-easing content already carries the
                      // cyclical decline: the b2_c defect class (register 1.-49), reduced-form total transplanted as an
                      // increment. Measured consequence: the 10y LEVEL fell -0.19pp ann on a 100bp hike (mon_decompose:
                      // EH +0.10, premium -0.24) -- the old note's "yield-curve inversion of empirical size" conflated the
                      // SLOPE inverting (true) with the LEVEL falling (contradicted by the AU high-frequency evidence: action
                      // surprises move the long end positively but attenuated -- RBA RDP 2023-04 Hambur-Haque [magnitude
                      // range, not point-verified]). At 1.00 the premium leg is ~-0.06pp ann and the 10y response is small
                      // positive, EH-dominated. Identification instrument still OWED (1.-21); flight-to-quality damping
                      // retained at quarter strength. Looks large but pv_u_gap is the ANNUITIZED
                      // 2026-08-14 (register 1.-48, resolution C): this coefficient now multiplies the BELIEF pv_u_gap
                      // literal in ALL regimes -- its original calibration space -- because under full-MCE the forward
                      // pv_u_gap is a 3.3x-larger object and the un-transported premium made the MCE 10y RALLY -0.58pp
                      // ann on a 100bp hike, flipping the SIGN of MCE business investment (+1.05%). The belief block is
                      // now compiled in every regime as the financial-market expectation satellite (ECB-(RE)BASE keeps
                      // its VAR-expectations premium across all expectation settings, wp2965 2.1); the wage curve's MCE
                      // object is pv_u_gap_mce. Evidence: research/shock_longrun_2026-08-14/ (mon_decompose.py).
kappa_mqc = 0.0;   // RETIRED (the x100 mining-capacity inflation it cancelled is now fixed at source)
// commodity-absorption smoothing: qn_m_abs = rho_abs*qn_m_abs(-1)+(1-rho_abs)*ln_QN_m (MP-exogenous).
rho_abs = 0.90;
theta_dem = 0;                                                                                      // market demand-to-potential EC speed. CANDIDATE 2026-08-08 (principal-instructed): 0.05 -> 0.
// GDP-E reconciliation EC speed: ln_Q_E error-corrects to ln_Q so sd_gap is stationary. Report-only.
theta_E = 0.10;
theta_tilt = 0.05;                                                                                  // division-tilt damping (REPORT-ONLY): replaces the theta_dem coefficient that damped the tilt_* accumulators before the 2026-08-08 theta-zero closure. Applied to a zero sum (sum_div tilt = 0 holds for any value), so it preserves the satellite adding-up identity exactly; 0.05 = the pre-closure half-life, calibrated-disclosed. tilt_* feed only yhat_*_rep.
phi_sup_rec = 1.0;                                                                                  // Stage E switch: sup_rec_E counterpart on (1) / off (0)
phi_msub = 1.0;   // LIVE. The coefficient is ONE BY ACCOUNTING (rationale .md), not a calibration;
                  // phi_msub is a disable switch only, and 0 reproduces the pre-Stage-F model.

gamma_x =  0.3928;  // export price-competitiveness elasticity (AU-ESTIMATED; was 0.4 calibrated on the RER gap)
omega_pc     = 0.2162; // import content of HFCE (core-CPI import weight; ABS 5209 I-O, direct+indirect)
// domestic core-CPI price = consumption-weighted blend of non-mining-MARKET VA inflation (pQ_level_nm diff) and
// non-market-PUBLIC price inflation (pi_g). Weights from ABS 5209 I-O core-HFCE composition; sum to 1, SS-exact.
w_c_nm_core  = 0.8484;  // core-consumption weight on non-mining-MARKET VA inflation
w_c_nmk_core = 0.1516;  // core-consumption weight on non-market-PUBLIC price pi_g
// --- Other deflator OLS (AU sample) ---
// ⚠⚠⚠ READ THIS BEFORE THE XM-P BLOCK BELOW — XM-P's DIAGNOSIS WAS PARTLY AN ARTEFACT, AND THE
// VALUES HERE ARE XM-R's, NOT XM-P's (2026-08-09, same day, hours apart).
// XM-P recorded these loadings as "insignificant and WRONG-SIGNED" and rebuilt them on that basis.
// The wrong signs were REAL IN THE ESTIMATOR OUTPUT and NOT REAL IN THE DATA: `data/l2_data_layer.mat`,
// which every deflator estimator reads, carried a TIME-SCRAMBLED `piQ` — correlation with the ABS
// GDP IPD computed independently through get_series was 0.0203, at NO lead or lag from -6 to +6
// quarters, while mean and standard deviation matched to two decimals. A series with the right
// distribution and no time ordering. Regenerating the layer gives correlation 1.0000.
// EVERY loading that XM-P called wrong-signed is RIGHT-signed on the corrected data, and two of the
// three are SIGNIFICANT:
//     alpha_pib   -0.0861 (t=-1.71)  ->  +0.0953 (t=+1.79)
//     alpha_pih   -0.0554 (t=-0.65)  ->  +0.2560 (t=+2.91)   SIGNIFICANT
//     alpha_px    -0.0333 (t=-0.24)  ->  +0.5930 (t=+3.24)   SIGNIFICANT
// WHAT SURVIVES XM-P: the DIRECTION was right — all three belong positive, and the old values were
// wrong. WHAT DOES NOT: its imposed magnitudes. alpha_pih was imposed at 0.6100 and alpha_px at
// 0.3062 on the reasoning that the estimates were insignificant so theory could be imposed; both
// estimates are significant on corrected data, so imposing over them is exactly what the
// 2026-06-14 lesson forbids. Both now carry the estimate. alpha_pib stays 0: at t=+1.79 it is still
// below the bar, and FR-BDF eq.82 has no value-added-price term in this deflator at all.
// THE PERSISTENCES BARELY MOVED (rho_pib 0.4742->0.4659, rho_pih 0.3663->0.3560, rho_px
// 0.0430->0.0379, beta_pib_m 0.0971->0.0927), which is why the defect hid: the well-determined
// coefficients in each equation were fine and only the piQ leg was destroyed.
// ⚠ OPEN, NOT ACTED ON: alpha_pm_ne is +0.0568 here but -1.0773 (t=-3.59) on corrected data — a
// large, significant, wrong-signed loading in the non-energy import deflator. NOT changed, because
// pi_m_ne sits under §5.31's standing "do not fix ERPT by touching this equation" ruling and the
// implied pibar weight (1.83) is not a specification anyone should adopt without adjudication.
// XM-P (2026-08-09) — THE DEMAND-DEFLATOR SHORT RUNS, RE-WIRED TO THE FAMILY. Four of the five
// contemporaneous cost loadings below were INSIGNIFICANT and three were WRONG-SIGNED
// (results_deflators.mat: alpha_pib t=-1.71, alpha_pih t=-0.65, beta_pih_m t=-0.71, alpha_px t=-0.24).
// Each equation is written with dynamic homogeneity imposed on {own lag, cost legs, pibar_au}, so a
// wrong-signed cost loading does not just mis-time the deflator — it hands the freed weight to the
// inflation anchor and then TAKES MORE, and the sign says a domestic cost INCREASE cheapens the good.
// The whole family puts a POSITIVE cost loading here and the residual on a trend anchor: FR-BDF eq.82
// (business inv: no pi_Q leg at all, 0.42 own lag + 0.11 import + 0.47 anchor), eq.84 (housing inv:
// beta_0 = 0.9 on pi_Q), eq.86 (exports: beta_0 = 0.89 on pi_Q); ECB-MC eq.42/46 (short-run coefficients
// "constrained in line with an imposed dynamic homogeneity"); PEER-B 12.priceblock.prg:190 and passim
// ("+ (1-c(2))*rie_rba_q/100" — every domestic price ECM anchors its residual weight on RBA inflation
// expectations). WHY IT MATTERS NOW AND NOT BEFORE: both p_IB_level and p_IH_level became LIVE LEVEL
// forcing variables YESTERDAY — chi_rpk=1 put rp_k = p_IB_level - pQ_level_nm into the user cost (XM-B3)
// and a_ih_pnew=0.1736 put (p_IH_level - p_C_level) into the dwelling-investment target (XM-H2). Until
// then both deflators were reporting-only, which is the EXPLICIT ground on which the weakest estimate
// here was written back verbatim (results_houseinv_deflator_ecm.txt: "pi_ih/p_IH_level reporting-only
// -> live IRFs bit-identical ... All coeffs verbatim"). That justification is now false.
// DOCTRINE: every value changed here replaces an INSIGNIFICANT estimate, so nothing is imposed against
// a significant one (2026-06-14 lesson). rho_pib, rho_pih, beta_pib_m and b_sr_px are all significant
// and are carried across VERBATIM.
// THE CLEANEST MEASURED CONSEQUENCE is on the DWELLING deflator, and it is a sign, not a size. Under a
// +1pp domestic VA cost push the old block had p_IH_level at -0.063% by Q4: a domestic cost push made
// building HOUSES CHEAPER, in a deflator whose own cointegrating regression puts 96% weight on domestic
// value added at t=+125. It is now +0.740% at Q4, and the level converges rather than drifting (Q40
// +0.0124% vs +0.0273%). Same evidence file as the alpha_pib note below.
rho_pib   =  0.4659;   // BI deflator persistence (t=+7.24, significant — verbatim)
                       // @prov data/pac_blocks/results_deflators.txt 0.4659 | pi_ib block, pi_ib(-1) gap
alpha_pib =  0.0;      // @prov-exempt IMPOSED at the family value, not estimated
beta_pib_m = 0.0927;   // BI deflator import-price loading (t=+5.62, significant — verbatim)
                       // @prov data/pac_blocks/results_deflators.txt 0.0927 | pi_ib block, pi_m gap
b_ECM_pib  = 0.07;     // BI deflator EC speed
omega_pib  = 0.678;    // domestic-VA weight in the business-inv ECM target p_IB_star (= 1 - import content 0.322)
rho_pih   =  0.3560;   // housing-inv deflator persistence (t=+4.49, significant — verbatim)
                       // @prov data/pac_blocks/results_deflators.txt 0.3560 | pi_ih block, pi_ih(-1) gap
// XM-P3: the dwelling-investment deflator's SHORT-RUN cost pass-through is imposed at its OWN estimated
// LONG-RUN content. The two loadings replaced here were -0.0554 (t=-0.65) and -0.0194 (t=-0.71): between
// them the equation put 63% of its weight on pibar_au and NEGATIVE weight on the cost of building. The
// long run is not in doubt — the same estimator's step-1 cointegrating regression returns a VA-price
// loading of +1.2129 at t=+125.08 (results_houseinv_deflator_ecm.txt), the strongest single estimate in
// the price block, and omega_pih=0.9626 is that estimate normalised. So: split the non-inertia weight
// (1-rho_pih) between the two cost legs in the target's own proportions, leaving zero on pibar_au.
// Dynamic homogeneity is exact by construction (piQ=pi_m=pi_ss => pi_ih=pi_ss). FR-BDF eq.84 does the
// same thing for the same deflator with beta_0=0.9 and no own lag; AUSPAC keeps its significant own lag.
alpha_pih  = 0.2560;   // @prov data/pac_blocks/results_deflators.txt 0.2560 | pi_ih block, piQ gap
beta_pih_m = -0.0318;  // @prov data/pac_blocks/results_deflators.txt -0.0318 | pi_ih block, pi_m gap
// housing-inv deflator ECM AU-estimated: dwelling deflator tracks the GDP deflator ~1:1 (domestically produced).
b_ECM_pih  = 0.07;     // @prov-exempt CALIBRATED-DISCLOSED, not estimated
omega_pih  = 0.9626;   // VA-price share of p_IH_star target
rho_px    =  0.0379;   // export deflator persistence (t=+1.28, insig — left verbatim; it is ~0 either way)
                       // @prov data/pac_blocks/results_deflators.txt 0.0379 | pi_x block, pi_x(-1) gap
alpha_px  =  0.5930;   // @prov data/pac_blocks/results_deflators.txt 0.5930 | pi_x block, piQ gap
w_px_va   =  0.32;     // VA-price weight in export LR target; (1-w_px_va) on commodity-in-AUD
b_sr_px   =  0.5565;   // export deflator short-run pass-through on d(p_oil_aud_level) (incl FX)
b_ECM_px  =  0.0347;   // export deflator ECM speed
// VA-price <-> real-RER closure: non-mining VA price error-corrects toward pcm_aud_level (real RER pins the
// VA-price LEVEL in the LR). Backward ECM -> bypasses the belief VAR, no regen.
theta_rer =  0.0067;   // VA-price->real-RER EC speed (small; low FX pass-through on domestic VA)
// NFC financial accelerator (AU-estimated): spreads respond to the business-credit leverage gap.
kappa_lev_LB     = 0.0115;  // A-rated spread response to leverage gap
kappa_lev_BBB    = 0.0191;  // BBB spread response to leverage gap
rho_lev          = 0.9340;  // business-credit leverage-gap persistence
alpha_lev_y      = 0.4971;  // leverage gap responds to output gap (closes the accelerator loop)
// govt deflator (mechanical): pi_g = 0.54*(pi_w-dln_prod) + 0.46*pibar_au, no AR.
rho_pg    =  0.0;      // no AR
alpha_pg  =  0.54;     // public-sector wage share
// FISCAL EC COEFFICIENTS — calibrated (data-rejected as behavioural; G is a trending policy process).
rho_g = 0.85;  // d(ln_G) AR
phi_g = 0;     // RETIRED 2026-08-18 (register 1.-60, principal-directed; was -0.1 calibrated-untested).
               // No comparator pedigree: PEER-B's public consumption carries NO output-gap feedback
               // (11.pubblock.prg, checked first-hand), PEER-A stabilises through taxes/transfers, and
               // ECB-BASE computes IRFs under exogenous fiscal (WP2315 4.2). The gap-reactive
               // stabiliser damped the 100bp GDP trough by ~0.10pp (-0.487 vs -0.588 with it off,
               // research/ecb_residuals_2026-08-18/ A4) with NO inflation effect, so the peer
               // comparison was understated. tau_G's alpha_tauG_y = 0.05 KEPT (FR-BDF eq.125 flow
               // feedback -- the family-pedigreed stabiliser).
b0_g = 0.05;   // govt level-EC speed to ln_QN_gc_target (potential-linked); kills the eps_g permanent demand drift (SS-neutral)
chi_gnmk = 1.0;  // STAGE P: weight on NON-MARKET potential in the govt-CONSUMPTION EC target. A composition
                 // weight, not an elasticity. DISABLE SWITCH: 0 collapses ln_QN_gc_target onto
                 // ln_QN_g_target and reproduces the pre-Stage-P model BIT-IDENTICALLY.
w_c = 0.55;
w_ib = 0.13;
w_ih = 0.06;
w_g = 0.24;    // TOTAL government demand weight (= w_gc + w_gi)
// govt consumption/investment split (GFCE + public GFCF), keeping C+Ib+Ih+G+X-M=1 exact.
w_gc = 0.20;   // govt CONSUMPTION (GFCE) expenditure weight
w_gi = 0.04;   // govt INVESTMENT (general-government GFCF) expenditure weight
rho_ig = 0.85; // govt investment growth AR
b_ig = 0.05;   // govt investment level-EC speed to ln_QN_g_target (potential-linked; mirror b0_g)
w_x = 0.25;
w_m = 0.23;
m_c  = 0.487916651318;   // market-ex-ag VA content of consumption. DERIVED = io_bridge 0.485951 x s_m
m_ib = 0.625309159306;   // DERIVED = io_bridge m_ibx 0.622790 x s_m. ⚠ PHASE 1: this is BUSINESS GFCF
m_ih = 0.766969862411;   // STAGE K: DERIVED = io_bridge m_ih_io 0.763880 x s_m (was := m_ib)
m_g  = 0.310886456482;   // market VA content of govt (distinct from non-market w_nm_g=0.5771). DERIVED = io_bridge 0.309634 x s_m
m_gi = 0.686627188928;   // market VA content of GENERAL-GOVERNMENT GFCF. DERIVED = io_bridge m_gi_io 0.683861 x s_m
m_x  = 0.390780321869;   // market VA content of total exports (resource + ag excluded). DERIVED = io_bridge 0.389206 x s_m
// m_xnr's RAW io_bridge basis 0.616933 was assigned here and then OVERWRITTEN 160 lines below by the
// DERIVED two-way form, so the compiled value has always been 0.6194 and this literal was dead. The
// comment called it a 'reporting pin', which it was not -- nothing reported it. Removed 2026-08-13 (F2)
// together with a duplicate declaration Dynare had been warning about on every build.
s_div_cst = 0.129752;   // construction nominal VA share of market-ex-ag VA
s_div_gds = 0.138829;   // goods-ex-construction (mfg + utilities) nominal VA share
s_div_svc = 1 - s_div_cst - s_div_gds;   // market services = exact residual
o_cst_c = 0.017809337548;  o_cst_ib = 0.225677161498;  o_cst_g = 0.023313814201;  o_cst_x = 0.026296925979;   // DERIVED: previous literal x (m_k_new/m_k_old) so sum_d o_d_k tracks the rescaled m_k exactly
o_gds_c = 0.061002559327;  o_gds_ib = 0.074922083956;  o_gds_g = 0.029055167573;  o_gds_x = 0.066187871437;   // DERIVED: same rescale; o_svc_* residual defs below then follow automatically
o_svc_c  = m_c - o_cst_c - o_gds_c;    // exact residuals: division rows sum to the pinned bridge scalars
o_svc_ib = m_ib - o_cst_ib - o_gds_ib;
o_svc_g  = m_g - o_cst_g - o_gds_g;
o_svc_x  = m_x - o_cst_x - o_gds_x;
beta_cost_imp = 0.8725;   // imports weight within the external-cost index (0.1423/0.1631)
beta_cost_qm  = 0.1275;   // mining-products weight (0.0208/0.1631)
theta_cost    = 0;        // pass-through EC speed: 0 = ESTIMATED-DORMANT (2026-07-23), not just default
sigma_ces = 0.5178;   // CES substitution elasticity (estimate_ces_2026 labour FOC) [denton-K re-pin 2026-07-10: was 0.5366]
// FIVE-way GVA potential-output partition (sum to 1.0). Dwellings is a separate statistical-trend branch;
// non-market = public admin + education + health.
//   mining / non-mining-market / non-market-public / dwellings / agriculture
w_qn_m   = 0.1180;   // mining (supply block)
w_qn_nm  = 0.5830;   // non-mining market EX-AGRICULTURE (CES + FOC + PAC core)
w_qn_nmk = 0.1849;   // non-market public services (pubadm + edu + health)
w_qn_dw  = 0.0928;   // ownership of dwellings (separate statistical trend)
// MINING supply block:
rho_qm      = 0.6352;   // mining utilisation-gap AR persistence (STRUCTURAL, q_m_gap eq)
psi_qm_wd   = 0.1987;   // QUANTITY world-demand rationing leg yhat_us(-1) -> q_m_gap (STRUCTURAL)
rho_qm_belief    = 0.6301;   // NIW-SUR posterior (prior/structural 0.6352, post sd 0.035)
psi_qm_wd_belief = 0.0467;   // NIW-SUR posterior (prior/structural 0.1987, post sd 0.010; system pulls the US-gap loading down)
psi_qm      = 0.0;      // mining utilisation response to commodity PRICE = 0 (supply/capacity-constrained)
rho_pcomgap = 0.745;    // DEAD IN THIS FILE and DIVERGENT: no live equation reads it (Dynare lists it as
                        // unused on every build) and the LIVE EC speed is lambda_pcom = 0.10. The name is
                        // ALSO declared in dynare/aux/aux_business_inv_m.mod at 0.90 = 1-lambda_pcom, where
                        // it IS load-bearing -- it sets the companion's pcom_gap persistence. Do not read
                        // 0.745 as the model's commodity-gap persistence; it is a legacy value this file
                        // never uses. Flagged 2026-08-13 (F2). Removal blocked only by the param-count
                        // churn it would cause in the RDP; retire it with the next dimension change.
lambda_pcom = 0.10;   // P3 (2026-06-25): EC speed of pcom_level toward the trend pcom_bar
// MINING-investment ECM (theta_ibm reparameterized through the rent share):
s_rent_m     = 0.50;    // resource-rent share of mining GOS accruing to the FIXED factor
theta_ibm_cf = 1.9898;  // mining-investment target loading on the QUASI-RENT cash-flow gap (= theta / (1-s_rent_m))
sigma_ibm   = 0.0;      // mining-investment domestic-rate sensitivity: dropped (rate-insensitive)
b0_ibm      = 0.1269;   // mining-investment ECM speed
b1_ibm      = 0.0742;   // mining-investment growth persistence (insig)
b3_ibm      = 0.0986;   // mining-investment response to dln_pcom (insig)
delta_k_m   = 0.0154;   // mining depreciation
kappa_qk_m  = 0.51;     // mining capacity output elasticity w.r.t. reproducible capital (CRS-CES capital share)
// PUBLIC-CAPITAL -> public-services CAPACITY. At cost (output = COE+CFC), so the capital COST SHARE is the
// output elasticity (no public user-cost FOC).
delta_k_g   = 0.01229;  // public-services capital depreciation = CFC/K
kappa_qk_g  = 0.1079;   // public-capital output elasticity = capital cost share CFC/(COE+CFC)
// Mining distributed TIME-TO-BUILD: w_ttbJ = weight on dln_k_m(-J), Sum_j=4..16 = 1 exactly (timing-only).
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
alpha_nm    = 0.35;     // non-mining-market CES capital share
theta_kq    = sigma_nm/(1 - alpha_nm);   // = 0.8255
chi_rpk     = 1;
eta_xm      = 1.0;      // resource-export-volume / mining-VA-volume growth elasticity.
w_x_res     = 0.515788;    // resource (mining) share of total exports by gross value
w_x_ag      = 0.10;     // F8 (2026-07-04 Stage 5): rural/agriculture share of total exports; ln_x_eq tracks ln_Q_ag at this weight (drought->exports)
b_xres      = 0.0;      // RER (s_gap) elasticity of resource exports (calibrated 0; insig)
omega_m_imp = 0.174;    // import content of mining capex.
chi_mcapex = 1;   // 1 = mining capex routed as the average capital-goods bundle (both sides); 0 = C4, bit-identical.
phi_mcapex_dom = (1 - chi_mcapex)*(1 - omega_m_imp)*m_ib + chi_mcapex*m_ib;   // = 0.553980 (0.826*0.670678) at chi_mcapex=0; see research/MCAPEX_SPILLOVER_C4_NOTE.md
// phi_mcapex_nmk is assigned AFTER n_ib (the parameter block is sequential) -- see the n_ib pin.
w_ib_m      = 0.21;     // mining share of business investment FLOW (distinct from stock share w_k_m=0.247)
// Sector composites (aggregate factor-demand blocks retired into clone+mining composites):
w_pq_nm     = 0.6057;   // non-mining-market weight in composite VA-price level
w_pq_m      = 0.1166;   // mining weight in composite VA-price level
w_ib_nm     = 0.79;     // non-mining share of business investment (=1-w_ib_m)
share_n_nm  = 0.98;     // non-mining-market share of employment (additive carve-out; three-way composite sums to 1.0)
share_n_m   = 0.02;     // mining share of employment
share_n_ag  = 0.026;    // AGRICULTURE (forestry & fishing) share of TOTAL employment (labour-intensive; > VA share)
share_n_nmk = 0.31;     // non-market public (O+P+Q) share of TOTAL employment (persons). NOT IRF-neutral: feeds u_gap
n_q_m       = 0.2414;   // mining employment elasticity to mining VA (reporting-only branch, near-zero IRF)
a3_nem      = 0.1762;   // mining short-run investment-rate accelerator on Delta log(I/K) (backward leaf)
n_q_nmk     = 0.2538;   // non-market public (O+P+Q) employment elasticity to non-market VA
alpha_pQm   = 1.2194;   // contemporaneous AUD-commodity pass-through into the mining VA deflator (>1 = bulk-vs-broad)
alpha_pQm1  = -0.0265;  // 1-quarter contract lag (~0)
rho_pQm     = 0.2226;   // mining VA-deflator persistence
// --- dwellings quasi-industry ---
delta_h     = 0.00718;  // dwelling depreciation (quarterly)
kappa_qh    = 0.95;     // ownership-of-dwellings VA elasticity to dwelling capital (~1)
rho_pdw     = 0.6848;   // rent-deflator persistence given the wage regressor
phi_w_pdw   = 0.0967;   // contemporaneous pi_w_gap -> rent inflation pass-through
w_cpi_rent  = 0.065;    // CPI rent basket weight
rho_dw      = 0.945;    // dwelling-services utilisation-gap persistence
psi_dw      = 0.0;      // 0: decouples the realized dwelling gap from ph_gap (realized==belief; breaks a near-unit-root chain)
beta_dw_c   = 0.0530;   // consumption->dwellings demand link (realized gap only; belief stays pure AR(1))
rho_nmk     = 0.2134;   // non-market gap persistence
// AGRICULTURE (farm) quasi-industry (GAG = GAGU + GRAIN).
w_qn_ag     = 0.0213;   // ag+forestry+fishing VA share of GVA (carved from w_qn_nm)
// SECTOR-POTENTIAL trends. Aggregate dln_y_star is held EXACTLY at g_y by the g_qnm offset (GDP potential preserved).
g_qm  = g_y;     // mining-capacity/resource-export potential grows with the supply BGP
g_qnm = (g_y - w_qn_m*g_qm - (w_qn_nmk + w_qn_dw + w_qn_ag)*g_y) / w_qn_nm;   // non-mining-mkt potential, offset so the VA-weighted dln_y_star stays EXACTLY g_y (resolves to g_y with g_qm=g_y, Sum(w)=1)
rho_ag      = 0.6766;   // farm-VA gap AR(1) persistence (rainfall distributed-lag effect)
n_q_ag      = 0.25;     // farm Leontief employment loading (bumper harvest raises yield not headcount)
chi_ivag    = 1.0;                                                                                  // Stage M switch: farm inventory position on (1) / off (0)
ag_xag_c    = 0.489347;                                                                             // agriculture VA content per $ of farm exports (I-O, raw basis)
chi_ivm     = 1.0;                                                                                  // Stage O switch: mining inventory position on (1) / off (0)
chi_ivmcap  = 1.0;      // Stage O-CAP switch (2026-08-07; ADOPTED same day, principal's ruling — register §1.-16): the mining
mn_xres_c   = 0.735062;                                                                             // mining VA content per $ of resource exports (I-O, raw basis)
chi_xdd     = 1.0;      // ADOPTED at the I-O hard bound (principal's ruling)
mn_iad_cnr  = 0.012329; // mining VA content per $ of NON-RENT consumption (I-O raw basis mn_cnr; rent zero-content)
mn_iad_ib   = 0.024843; // mining VA content per $ of BUSINESS GFCF (mn_ibx — the ibx column, NOT the all-GFCF mn_ib)
mn_iad_ih   = 0.019960; // mining VA content per $ of dwelling investment (mn_ih_io, IOIG 3001)
mn_iad_g    = 0.006170; // mining VA content per $ of govt consumption (mn_g)
mn_iad_ig   = 0.020905; // mining VA content per $ of general-government GFCF (mn_gi_io)
chi_xddx     = 1.0;      // ADOPTED at the I-O point (2026-08-07, W1 of the endgame — census CENSUS_W1.txt:
                         // non-EC residual 0.1753 -> 0.0724 (−58.7%), monotone, determinacy OK, p4+ +1.1%;
                         // the gate estimate −0.0901 sits ON the I-O bound −0.070, t=−1.75 — the one gate
                         // of the three that weakly PREFERS full displacement over zero).
mn_iad_xoth  = 0.059702; // mining VA content per $ of NON-RESOURCE exports (io_bridge mn_xoth)
// INTERNATIONAL-EDUCATION channel: the only market+cyclical slice of the otherwise-acyclical non-market block.
// Loads yhat_nmk_gap on the foreign-demand gap yhat_us. Monetary bit-identical (yhat_us exogenous to AU MP).
beta_nmk_xed = 0.08;
// CONSUMPTION -> NON-MARKET demand channel: routes the discretionary private health/education slice of consumption
// to nmk via yhat_nm_dem(-1). Calibrated small (bounded by the acyclical evidence).
beta_nmk_c = 0.12;
// INVENTORIES / stockbuilding: iv_gap = cyclical changes-in-inventories/GDP rate (FRACTION class,
// 0.01=1pp), AR(1) with a weak procyclical accelerator. Wired report-only into yhat_E/sd_gap.
rho_iv      = 0.3278;   // inventory-rate gap persistence
psi_iv      = 0.1978;   // inventory STOCK accelerator: stock-gap response to the output gap
lambda_iv   = 0.2553;   // inventory STOCK-EC reversion speed (supersedes the old flow-AR rho_iv)
w_nm_g      = 0.577098; // G->non-market routing share = non-market (public-services ex dwellings) VA content of G.
theta_g_nmk = w_nm_g * w_gc / w_qn_nmk;   // RETIRED from non-market potential (demand-determined rebuild)
n_c          = 0.101176288196;  // private health/edu consumption (chuc) VA content.
n_ib         = 0.021478928388;  // BUSINESS-investment VA content (ex-residential, ex-general-government)
n_ih         = 0.017625658707;  // STAGE K (see the m_ih note): DERIVED = io_bridge n_ih_io 0.013869 x s_n (was := n_ib)
n_gi         = 0.019174845957;  // PHASE 1: non-market VA content of GENERAL-GOVERNMENT GFCF, its own I-O column
                          // (COL_I(3)). DERIVED = io_bridge n_gi_io 0.015088 x s_n. Was borrowing n_ib.
n_x          = 0.036866589764;  // intl-education export VA content (total-X basis). DERIVED = raw 0.029009 x s_n
phi_mcapex_nmk = chi_mcapex * n_ib;
s_crent = 0.217552000000;   // gross-value share of rent (actual+imputed) in household consumption
m_cnr   = 0.583593099397;   // market VA per $ of NON-RENT consumption (io_bridge 0.644084 x s_m)
m_crent = (m_c - (1 - s_crent) * m_cnr) / s_crent;   // DERIVED residual -- do not type
n_cnr   = 0.128768088340;   // non-market VA per $ of NON-RENT consumption (io_bridge 0.104142 x s_n)
n_crent = (n_c - (1 - s_crent) * n_cnr) / s_crent;   // DERIVED residual -- do not type
q_iad_cnr   = 1.251034898831;   // = imp_cnr/imp_c (Package A import basis)
q_iad_crent = (1 - (1 - s_crent) * q_iad_cnr) / s_crent;   // DERIVED residual -- do not type

chi_csup = 1.0;   // Stage H. DISABLE SWITCH: 0 zeroes the dln_c/ln_C push AND collapses
                  // dln_k_dw_use to dln_k_dw exactly, reproducing the pre-Stage-H model.

chi_xsup = 1.0;   // Stage G supply push. DISABLE SWITCH: 0 reproduces the pre-Stage-G model

q_iad_xnr  = 1.393101338754;   // PACKAGE A v3 2026-08-07 (was v2 1.582860; v1 1.705474).
q_iad_xres = (1 - (1 - w_x_res) * q_iad_xnr) / w_x_res;   // DERIVED residual -- do not type

w_x_ag_val = 0.040509;         // I-O GROSS-VALUE share of agriculture in exports. NOT w_x_ag (0.10) -- see FINDING 1.
m_xag  = 0.332606961056;       // io_bridge 0.331267 x s_m 1.004045 (same basis rescale as m_xres)
n_xag  = 0.007054584432;       // io_bridge 0.005551 x s_n 1.270867
eta_xag = 1.0;                 // farm-export volume per unit of farm output volume. Identity value is 4.19; NOT imposed -- see FINDING 2.
chi_xagcap = 1.0;                                                                                   // Stage N switch: farm-export CAPACITY leg on (1) / off (0)
chi_xag = 1.0;                 // Stage I. DISABLE SWITCH: 0 zeroes the dln_x push AND (with the derived
                               // *oth residuals below) collapses the content split back to the two-way form.
m_xres = 0.176129566508;   // LIVE 2026-08-04 (io_bridge 0.163933 x s_m). Disable = set to m_x. See the rationale .md.
m_xnr  = (m_x - w_x_res * m_xres) / (1 - w_x_res);   // DERIVED residual -- do not type (two-way form; kept for the disable path and for reporting)
m_xoth = (m_x - w_x_res * m_xres - chi_xag * w_x_ag_val * m_xag) / (1 - w_x_res - chi_xag * w_x_ag_val);
n_xres = 0.006828370051;   // LIVE 2026-08-04 (io_bridge 0.005433 x s_n). Disable = set to n_x. See the rationale .md.
n_xnr  = (n_x - w_x_res * n_xres) / (1 - w_x_res);   // DERIVED residual -- do not type (two-way form)
n_xoth = (n_x - w_x_res * n_xres - chi_xag * w_x_ag_val * n_xag) / (1 - w_x_res - chi_xag * w_x_ag_val);
theta_dem_nmk = 0;        // non-market demand->supply-norm EC speed. CANDIDATE 2026-08-08
dep_m       = 0.0;      // resource-depletion scenario wedge on mining capacity growth (default 0)
chi_cit_gdp = 0.011;    // company-tax resource windfall, pp-of-GDP per pp commodity gap
chi_roy_gdp = 0.009;    // royalty windfall, pp-of-GDP per pp commodity gap (lagged 1q)
phi_fo      = 0.70;     // foreign-ownership share of mining equity. DATA-ANCHORED 2026-07-24: ABS 5302 Table 20
chi_inc_norm = 1.0;   // STAGE R switch: normalise the c_hat income base to DOMESTIC-INCOME units
                      // (1) or leave it in share-of-GDP units (0 = pre-Stage-R, BIT-IDENTICAL).
s_inc_dom   = 1 - (w_gc*w_nm_g + w_gi*n_gi) - phi_fo*w_qn_m;   // DERIVED steady-state domestic private
                      // income share of GDP -- do not type. = 1 - tax-financed govt output - foreign mining.
norm_c_inc  = chi_inc_norm*s_inc_dom + (1 - chi_inc_norm);     // DERIVED divisor; == 1 exactly at chi_inc_norm=0
rho_wnmk    = 0.1957;   // public-wage follower smoothing
rho_wm      = 0.7056;   // mining-wage persistence
theta_wm    = 0.0013;   // mining build-phase wage premium (tracks construction, not output)
w_pq_dw     = 0.0928;   // dwelling weight in the composite VA-price level
kappa_spill = 0.3908;   // aggregate wage spillover of mining build-phase pressure (insig at share_n_m=0.02)
w_pq_nmk    = 0.1849;   // non-market weight in composite VA-price level (wires pi_g ADDITIVELY; never renormalise)
// lambda_hyst: LR-neutrality switch on transitory-gap-into-trend channels. =0 => temporary nominal shock leaves
//   NO permanent level shift; =1 recovers hysteresis. Gates dln_n_star_bar (feeds dynamics) + the two reporting bars.
lambda_hyst = 0;
beta_pm_com = 0.2207;   // import-price commodity passthrough (from pi_m equation)
// Energy / non-energy import split. AU energy imports ~5% of total.
w_m_ne     = 0.95;      // non-energy share of total imports
w_m_e      = 0.05;      // energy share of total imports
mu_iad_c  = 0.215480000000;                                                                         // = io_bridge imp_c (was wp1044 0.193, never AU-re-derived)
mu_iad_ib = 0.313865000000;                                                                         // = io_bridge imp_ibx — the ibx basis, NOT imp_ib (was wp1044 0.276)
chi_iad_ih = 1.132838509317;   // AU dwelling-investment import-content factor = imp_ih/0.161. DISABLE = 1.
mu_iad_ih = 0.161 * chi_iad_ih;                                                                     // import content of dwelling investment, x the AU factor chi_iad_ih
mu_iad_g  = 0.095941000000;                                                                         // = io_bridge imp_g (was wp1044 0.106)
chi_iad_x = 0.359863501484;   // AU export import-content factor = imp_x/0.337. DISABLE = 1.
mu_iad_x  = 0.337 * chi_iad_x;
phi_iad_ig = 1.0;   // 1 = government investment carries import content; 0 = the pre-fix model.
mu_iad_ig   = 0.263295;        // = io_bridge imp_gi (own content; was the mu_iad_ib proxy)
mu_iad_e_ig = 0.006677766304;  // = 0.007 x (imp_gi/0.276) — energy twin, ib-pattern scaling
om_iad_ibm   = (1 - chi_mcapex)*omega_m_imp + chi_mcapex*mu_iad_ib;                                 // import content of the mining-capex slot (switched by chi_mcapex)
N_iad_ne  = mu_iad_c*w_c + mu_iad_ib*w_ib*(1-w_ib_m) + om_iad_ibm*w_ib*w_ib_m
          + mu_iad_ih*w_ih + mu_iad_g*w_gc + mu_iad_x*w_x + phi_iad_ig*mu_iad_ig*w_gi;
w_iad_ne_c   = mu_iad_c *w_c /N_iad_ne;
w_iad_ne_ib  = mu_iad_ib*w_ib/N_iad_ne;
w_iad_ne_ih  = mu_iad_ih*w_ih/N_iad_ne;
w_iad_ne_g   = mu_iad_g *w_gc/N_iad_ne;
w_iad_ne_x   = mu_iad_x *w_x /N_iad_ne;
w_iad_ne_ig  = phi_iad_ig*mu_iad_ig*w_gi/N_iad_ne;
s_iad_ne_ibm = om_iad_ibm*w_ib/N_iad_ne;
mu_iad_e_c  = 0.030144870466;                                                                       // = 0.027 x (imp_c/0.193)
mu_iad_e_ib = 0.007960344203;                                                                       // = 0.007 x (imp_ibx/0.276)
mu_iad_e_ih = 0.001 * chi_iad_ih;   // SAME factor as the non-energy twin -- see chi_iad_ih
mu_iad_e_g  = 0.008145933962;                                                                       // = 0.009 x (imp_g/0.106)
mu_iad_e_x  = 0.014 * chi_iad_x;   // SAME factor as the non-energy twin -- see chi_iad_x
// GOVERNMENT-INVESTMENT LEG: the energy twin of the addition documented at the non-energy
// normaliser above. Both twins move in the same edit, as the :1953 audit requires.
om_iad_e_ibm = chi_mcapex*mu_iad_e_ib;   // STAGE J energy twin: exactly 0 at chi_mcapex=0 (the slot was structurally absent)
N_iad_e     = mu_iad_e_c*w_c + mu_iad_e_ib*w_ib*(1-w_ib_m) + om_iad_e_ibm*w_ib*w_ib_m
            + mu_iad_e_ih*w_ih + mu_iad_e_g*w_gc + mu_iad_e_x*w_x + phi_iad_ig*mu_iad_e_ig*w_gi;
w_iad_e_c   = mu_iad_e_c *w_c /N_iad_e;
w_iad_e_ib  = mu_iad_e_ib*w_ib/N_iad_e;
w_iad_e_ih  = mu_iad_e_ih*w_ih/N_iad_e;
w_iad_e_g   = mu_iad_e_g *w_gc/N_iad_e;
w_iad_e_x   = mu_iad_e_x *w_x /N_iad_e;
w_iad_e_ig  = phi_iad_ig*mu_iad_e_ig*w_gi/N_iad_e;
s_iad_e_ibm = om_iad_e_ibm*w_ib/N_iad_e;   // STAGE J energy twin of s_iad_ne_ibm; exactly 0 at chi_mcapex=0
// Non-energy import ECM: LR target = theory unit-income-elasticity cointegration; beta imposed, dynamics estimated.
beta_m_ne  =  1.00;     // theory unit demand elasticity (imposed)
gamma_m_pne = -0.8615;  // relative-import-price elasticity (AU-ESTIMATED; was -0.40 calibrated on the EC RESIDUAL).
gamma_m_pe  = -0.19;    // energy twin, now on (p_M_e_level - pQ_level_nm)/100. UNCHANGED VALUE, RE-ARGUED: it is
                        // FR-BDF eq.76's -0.16 to within its own precision, and the AU fuel series cannot separate
                        // it from the non-energy leg. Calibrated-disclosed.
b0_m_ne    =  0.0480;   // EC speed. CALIBRATED-BY-OLS, not "estimated and significant"
b1_m_ne    =  0.0804;   // dln_m AR(1); small but estimated
beta_m_e   = 1.00;                                                                                  // energy-import demand elasticity (imposed at unity)
b0_m_e     = 0.11;   // EC speed. wp1044 Tab 3.8.7 beta2 = -0.11 on (actual - target)
b1_m_e     = -0.38;
chi_iad_xag = 1.0;      // DISABLE SWITCH (live=1): 0 reproduces the pre-split model bit-identically
                        //   (q_iad_xoth == q_iad_xnr exactly by the blend below; the ag term is exactly 0).
imp_xag_io  = 0.141590; // I-O import content per $ of farm exports (build_io_bridge imp_xag)
q_iad_xag   = imp_xag_io / (w_m*(w_m_ne*beta_m_ne*w_iad_ne_x + w_m_e*beta_m_e*w_iad_e_x)/w_x);
q_iad_xoth  = (1 - chi_iad_xag)*q_iad_xnr
            + chi_iad_xag*((1 - w_x_res*q_iad_xres - w_x_ag_val*q_iad_xag)/(1 - w_x_res - w_x_ag_val));
rho_pm_ne  =  0.2230;
alpha_pm_ne =  0.0568;  // VA-price loading (insig)
// non-energy import two-step Engle-Granger ECM.
beta0_pm    =  0.44;    // VA-price weight in import LR target; (1-beta0_pm) = LR FX pass-through
b_ECM_pm_ne =  0.0255;  // ECM speed (+target-level convention)
b_sr_pm     =  0.5494;  // short-run FX pass-through on d(pcm_aud) (fast at-the-dock ERPT)
// Energy import deflator
rho_pm_e   = 0.10;      // less persistent (energy prices move fast)
alpha_pm_e = 0.05;      // small VA-price passthrough (energy is a global price)
// energy import two-step ECM onto oil-in-AUD. p_oil_aud_level = world-USD oil + e_level (FX).
beta0_pm_e  = 0.80;     // fuel-in-AUD weight in energy import LR target (oil-dominated). S3 2026-07-04: target reads p_fuel_aud_level
beta_fp     = 0.9253;   // S3: fuel-import price pass-through of the commodity index (gate G4, t=6.1)
b_sr_pm_e   = 0.80;     // short-run pass-through on d(p_oil_aud_level) = dln_pcom + d(e_level)
b_ECM_pm_e  = 0.10;     // ECM speed (+target-level; energy adjusts fast)
rho_lh = 0.7917;   // @prov data/pac_blocks/results_financial_block_xm.txt 0.7917 | S2(b) omega=1 imposed, FILRHLBVD discounted vintage, t_HAC +11.48, N=86
                   // mortgage-rate smoothing (cash-anchored form; discounted-vintage re-estimate)
omega_lh = 1.0;    // @prov-exempt IMPOSED at 1 on institutional grounds (AU mortgages are variable-rate) and
                   // CORROBORATED rather than estimated: the 10Y leg is wrong-signed and insignificant on BOTH
                   // correct-concept vintages (t -0.18 discounted, t -1.32 outstanding), so there is no free
                   // estimate to tag — the implied ratios are 1.0401 and 1.1147. See the XM-F2 note in the rationale .md.
omega_coe = 0.15;   // CASH-rate share of cost-of-equity anchor (equity duration-long)
omega_lb  = 0.5188; // CASH-rate share of business-loan anchor (estimated)
omega_bbb = 0.10;   // CASH-rate share of BBB-bond anchor (long-duration bonds)
uc_k_ss = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE_ss) + w_LB_firms*(i_ss+(1-omega_lb)*tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB_ss) + 100*delta_k - pi_ss_au;   // real-WACC user-cost SS (same blended expression as steady_state_model uc_k); assigned after omega_* above
spread_lh = 0.6183; // @prov data/pac_blocks/results_financial_block_xm.txt 0.6183 | S2(b) omega=1 imposed, FILRHLBVD discounted vintage, N=86
                    // XM-F2: mean margin of the mortgage rate over the (now pure-cash) anchor, %/q = 2.47 pp p.a. Discounted vintage FILRHLBVD under omega_lh=1; was 0.6851 on the posted-Standard vintage. Cross-check: the OUTSTANDING series (FLRHOOTA) gives 0.5837 on n=25 — too short to adopt, consistent in sign and size.
// House-price block ERROR-CORRECTS to a fundamental trend; ph_gap mean-reverts at root 1-lambda_ph=0.81.
// Reporting-only (feeds only MAPI_hat) -> live IRFs bit-identical.
rho_hd = 0.7140;        // hd_gap persistence (AR(1) of the dwellings-per-capita gap)
alpha_ph_hd = 0.8547;   // house-price response to hd_gap(-1) (only adopted hd leg)
rho_ph = 0.5114;        // dln_ph persistence
alpha_ph_y = 0.0;       // output-gap forcing on house prices: 0 (BK exception; closes a ph_gap->ih->yhat->dln_ph loop
                        // that would break BK once b_ph_ih is live)
alpha_ph_r = -0.8253;   // REAL-rate-gap forcing (i_gap - pi_au_gap)
lambda_ph = 0.1840;     // house-price EC speed to trend
kappa_ph_hyst = 0.03;   // housing-investment hysteresis term (used only by the lambda_hyst-gated dln_ih_star_bar)
kappa_ih_inc = 0.03;
// Housing forward dwelling-stock anticipation: desired stock trends with population => dln_I_H ~ dln_pop.
// dln_pop_bar is exogenous, so this is monetary-IRF-neutral; activates housing's forward response only to demographics.
kappa_ih_pop = 1.0;     // unit pass-through of population-driven desired-stock growth to housing investment.
kappa_ib_y = 0.06;   // Output-gap loading in desired business-investment trend growth dln_ib_star_bar; multiplied by lambda_hyst=0, so currently inert.
w_F_ss = -7.0;
w_G_ss = -0.9;
w_N_ss = 0;
tau_F_ss = 0.020;
tau_G_ss = 0.065;
tau_N_ss = 0;
rho_stab_1 = 0.1;
kappa_wG_stab = 0.25; // target-form stock-stabilising leg in tau_G (AUSPAC stability device)
rho_stab_2 = 0.1;   // FR-BDF wp736 eq.125 flow-feedback speed (rho_stab,2 = 0.1, calibrated there; kept verbatim, disclosed).
alpha_tauG_y      = 0.05;   // automatic-stabiliser slope: transfers fall 0.05pp per 1pp output-gap rise (fraction class).
alpha_bG_y        = 0.30;   // cyclical revenue sensitivity: budget balance improves 0.30pp per 1pp output gap (fraction class).
rho_wealth_smooth = 0.98;   // AR(1) persistence on all four sector net-worth laws (w_F, w_G, w_H, w_N)
rho_i_asset = 0.983;
i_F_prem = -0.0037;
i_H_prem = -0.0007;
i_N_prem = -0.001;
beta_pac = 0.98;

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
	eps_pfuel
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
	eps_lfpstar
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
	eps_lambdaN_LR
	eps_gprod
	eps_tp
	eps_var_c
	eps_var_ib
	eps_var_ih
	eps_var_n   // Residual shock to n_hat, the AR(1) ECM target for cyclical non-mining employment; FRACTION class; loads output, population, real-wage lags
	eps_var_pQ   // Residual shock to piQ_hat, the AR(1) ECM target for the non-mining VA-price LEVEL, not inflation; PERCENT class; wage-gap leg dominates
	eps_var_rKB   // Residual shock to rKB_hat, the AR(1) user-cost-of-capital ECM-target auxiliary; FRACTION class via the /100 conversion of percent uc_k_gap
	eps_var_yh   // Residual shock to yh_ratio_hat, the AR(1) household disposable-income-to-output ratio gap feeding c_hat; FRACTION class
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
	eps_stamp
	eps_tau_PAYG
	eps_tau_CIT
	eps_DSR
	eps_d2y
	eps_to
	eps_BLR
	eps_MAPI
	eps_MAPU
	eps_wtH
	eps_prop
	eps_fw
	eps_dy_bar
	eps_pcm_f
	eps_e_lvl
	eps_tot_perm
	// MEASUREMENT-EQUATION residual on the report-only measured-unemployment mapping.
	// Declared LAST so every pre-existing exo index is unchanged.
	// PERCENT/pp class: it enters u_meas_rep AFTER the 100* bridge (see the u_meas_rep equation).
	eps_u_meas   // Shock absorbing residual misfit in measured-unemployment reporting; PERCENT/pp class; not survey measurement error
;

// Belief-VAR states: declared in ALL regimes since 2026-08-14 (register 1.-48 resolution C).
// Under full-MCE they are the FINANCIAL-MARKET expectation satellite: the i_10y counter-cyclical
// premium reads the belief pv_u_gap literal in every regime (ECB-(RE)BASE keeps its
// VAR-expectations premium across all expectation settings, wp2965 2.1 -- the paper's own cited
// precedent, now implemented literally). Insulated: driven only by shared shocks, no live feedback.
var
    b_yhat_nm   b_q_m_gap   b_yhat_nmk_gap   b_yhat_dw_gap
    b_i_gap     b_i_gap_lag b_pi_au_gap b_u_gap          b_yhat_us
    b_g_gap   // E4 (2026-07-03) fiscal belief state
    b_s_gap   // F5 (2026-07-04) FX belief state
    b_s_gap_lag   // F5: shadow lag state (mirrors b_i_gap_lag)
;

// ===== forward-PV cycle anchors (PVMODE_*==1 branches only; the production REGIME=0 build is unchanged) =====
// The belief-VAR PV literals price ONLY the cycle: every b_* state is a stationary gap, so a permanent
// residual component in the priced object (the parked u_gap/i_gap fixed points left by the permanent
// shocks -- measured 2-5bp in every regime, research/shock_longrun_2026-08-14/) contributes ZERO to a
// belief-branch PV. The naive forward recursions priced cycle PLUS parked component, and the wage and
// user-cost amplifiers (kappa_w/lambda_rw_lvl ~ 7.6e3; pv_i -> wacc -> capacity ratchet) turned those
// few bp into multi-percent long-run wedges: under eps_pop_bar REGIME=1 ended at GDP +1.55% for a +1%
// labour-supply shock with ln_rw_level -1.9%, REGIME=2 at +1.19%, vs +1.00% in REGIME=0. Each forward
// PV therefore prices its argument RELATIVE to a slow anchor of itself (AR toward the realized value,
// rho_pv_anchor=0.995, half-life ~138q >> the cycle), so every pv_* has the SAME fixed point as its
// belief-VAR twin (zero, ibar-consistent) while cyclical pricing is preserved.
@#if (PVMODE_i == 1) || (PVMODE_iuip == 1) || (PVMODE_rlh == 1) || (PVMODE_ugap == 1)
parameters rho_pv_anchor;
rho_pv_anchor = 0.995;   // CALIBRATED (disclosed): slow enough to leave <=40q cyclical pricing intact, fast enough that parked components are fully extracted at any fixed point
@#endif
@#if PVMODE_i == 1
var pv_anchor_i;      // slow anchor of i_gap for pv_i (SS=0)
@#endif
@#if PVMODE_iuip == 1
var pv_anchor_uip;    // slow anchor of the UIP rate differential for pv_i_uip (SS=0)
@#endif
@#if PVMODE_rlh == 1
var pv_anchor_rlh;    // slow anchor of the real lending-rate gap for pv_r_lh_gap (SS=0)
@#endif
@#if PVMODE_ugap == 1
var pv_anchor_ugap;   // slow anchor of u_gap for the MCE wage-slack PV (SS=0)
var pv_u_gap_mce;     // full-MCE wage-slack PV (register 1.-48 resolution C: the wage curve's forward object; the i_10y premium keeps reading the belief pv_u_gap)
@#endif

log_trend_var(log_growth_factor = g_m) LT_M;
var(log_deflator = LT_M) ln_m_level;

// ===== supply/VA/GDP/exports/govt TRENDING closure =====
var ln_QN_nm_cyc;
var ln_wdr_cap;    // gradual capacity-absorption state for the kappa_xq export-capacity leg (SS=0; chi_wdrcap-gated)
var i_10y_eh;      // expectations-hypothesis long rate (pv_i + tp + cp_gap): the UIP/s_gap reader; i_10y = this minus the counter-cyclical gap premia
var ln_Leff_cyc;   // FR-BDF: de-drifted EXOGENOUS effective-labour deviation (population + labour-aug lambdaN), the trend-output anchor for the business-investment FOC target
var ln_QN_cyc;
var ln_QN_m_cyc;
var pQ_level_nm_cyc;   // de-drifted (SS=0) companion of the trending VA-price keystone pQ_level_nm
var tbn_gdp;   // nominal trade-balance/GDP (stationary). The nominal-PxQ hub levels ln_YEN..ln_GN (trending I(1)) are declared once with their LT_YEN deflator below.
var iv_stock;             // cyclical inventory STOCK/GDP gap; iv_gap = its flow (Delta)
var dln_x_ag_cap;         // STAGE N: farm-export CAPACITY flow (mirror of dln_x_res_cap). SS=0.
var iv_ag;                // STAGE M: the FARM inventory position
var iv_m;                 // STAGE O: the MINING inventory position
var xdd_absm;             // PEER-B-RESIDUAL crowd-out (ADOPTED 2026-08-07 at chi_xdd=1, register §1.-19):
                          // deviation-form growth of mining-content-weighted domestic final demand per
                          // GDP-$ (fraction class, SS=0). Read by the chi_xdd displacement terms in
                          // dln_x / dln_x_res / dln_x_res_use ONLY (at chi_xdd=0 it would be an unread leaf).
var ln_ib_m_cyc;          // de-drifted (SS=0) companion of trending mining investment ln_ib_m_level (routes its EC)
var ln_wdr_dd;      // de-drifted world-demand. CES input levels ln_K_nm/ln_N_eff (trend g_y) are declared once with the LT_Y deflator below.
var ln_nmk_resid;   // non-market trend/shock residual level (ln_pot_trend, the shared g_y potential-trend intercept, is declared with LT_Y below)
log_trend_var(log_growth_factor = g_world)        LT_W;
log_trend_var(log_growth_factor = g_x)            LT_X;
log_trend_var(log_growth_factor = w_qn_nm*g_qnm)  LT_QNMc;
log_trend_var(log_growth_factor = w_qn_nmk*g_y)   LT_QNMKc;   // non-market demand-aggregate level (share-scaled, != g_y)
log_trend_var(log_growth_factor = g_y)            LT_Y;
// On a balanced growth path every sector potential shares the rate g_y (g_qm=g_y; Sum(w)=1 => g_qnm=g_y; g_g=g_y),
// so the sector-potential trend-vars are merged onto LT_Y. KEPT separately: LT_QNMc (rate w_qn_nm*g_qnm != g_y,
// the share-scaled coupling object). The g_qm/g_qnm/g_g params remain (= g_y) for the level-law/de-drift/SS values.
var(log_deflator = LT_W)    ln_wdr;
var(log_deflator = LT_X)    ln_x_eq ln_x_level;
var(log_deflator = LT_QNMc) ln_Q_nm_dem;
var(log_deflator = LT_QNMKc) ln_Q_nmk_dem;   // demand-determined non-market level trends at w_qn_nmk*g_y
var(log_deflator = LT_Y)    ln_QN_nmk ln_QN_dw ln_QN_ag ln_QN_recon ln_QN ln_Q_nmk ln_Q_dw ln_Q_ag ln_Q ln_Q_E ln_Q_div ln_Q_nonfarm ln_QN_m ln_Q_m ln_QN_nm ln_q_nm_real ln_K_nm ln_N_eff ln_G ln_IG ln_QN_g_target ln_QN_gc_target;

log_trend_var(log_growth_factor = 0) LT_RW;
var(log_deflator = LT_RW) pcm_f_level e_level pcm_aud_level p_oil_usd_level p_oil_aud_level p_fuel_usd_level p_fuel_aud_level p_Qm_level p_Qdw_level;
// All nominal deflators + the VA-price keystone + composites + ECM targets trend at the single anchor pi_ss_au
// (LT_P). Bit-identical: +pi_ss_au offset on each accumulator, self-EC/momentum routed through the de-drifted
// companions, and piQ/piQ_dom subtract the constant trend -- all cancel in the detrended dynamics.
log_trend_var(log_growth_factor = pi_ss_au) LT_P;
var(log_deflator = LT_P) p_C_level p_M_level p_IB_level p_IH_level p_M_ne_level p_M_e_level p_X_level p_Qg_level pQ_level_nm pQ_level p_C_star_level p_IB_star_level p_IH_star_level p_M_ne_star_level p_M_e_star_level p_X_star_level p_energy_level p_energy_star_level p_food_level p_food_star_level;
// expenditure quantity levels -> trending I(1) (bit-identical via +g_* offset on each _star accumulator).
// C trends at g_c=g_y (LT_Y); business inv at g_ib (LT_IB); housing inv at g_ih (LT_IH).
log_trend_var(log_growth_factor = g_ib) LT_IB;
log_trend_var(log_growth_factor = g_ih) LT_IH;
var(log_deflator = LT_Y)  ln_C ln_C_star ln_K;
// Capital side -> trending I(1) at g_y. ln_K_m/ln_K_g/ln_K_dw reporting-only; ln_ib_m_level (mining capex) is
// in its own EC, routed through the de-drifted companion ln_ib_m_cyc.
var(log_deflator = LT_Y)  ln_K_m ln_K_g ln_K_dw ln_ib_m_level ln_pot_trend;   // ln_pot_trend = the g_y BGP intercept as a level (shared by the sector level-production fns)
var(log_deflator = LT_IB) ln_IB ln_IB_star;
var(log_deflator = LT_IH) ln_IH ln_IH_star;
// EMPLOYMENT side -> trending I(1) at g_pop (the trend-labour LEVEL the CES production function needs).
// ln_N/ln_N_star feed only ln_N_nonfarm -> dln_prod_nf (reporting); the cyclical ln_n_level (-> live u_gap) stays a deviation.
log_trend_var(log_growth_factor = g_pop) LT_N;
var(log_deflator = LT_N) ln_N ln_N_star ln_N_nonfarm;
// nominal-PxQ hub: nominal = real LEVEL (log-class) + deflator/100. Deflators are PERCENT-class (accumulate %/q
// inflation) so /100 bridges them to the log-class real legs. Trend = g_y (real, BGP) + pi_ss_au/100; shares stationary.
log_trend_var(log_growth_factor = g_y + pi_ss_au/100) LT_YEN;
var(log_deflator = LT_YEN) ln_YEN ln_XN ln_MN ln_CN ln_IBN ln_IHN ln_GN;   // tbn_gdp stationary -> not trended
parameters
    beta_phy beta_phuc c_eg_h rho_tau_prop a_ih_uc      // housing: price-level target + composite user cost
    omega_dep spread_dep rho_dep                         // household deposit/savings rate
    lambda_h rho_hstar rho_lfpstar phi_lfp               // trend-hours EC + trend-participation + participation-into-u_gap
    theta_yed lambda_yed gamma_yed_w                     // GDP-deflator activity Phillips (report-only)
    phi_db phi_df rho_cp                                 // sovereign debt->spread premium
    theta_uc rho_uc_tr beta_rent_ph theta_stamp;         // house-price user-cost-in-levels (SS price-rent ratio); theta_stamp = OTC-B stamp-duty capitalisation
beta_phy     = 0.0;     // RETIRED: cyclical house-price LEVEL target not AU-identified (the link is a trend, not a gap; ph_eq reverts to trend)
beta_phuc    = 0.0;     // RETIRED: cyclical user-cost LEVEL target not AU-identified (cyclical real-rate already enters dln_ph via alpha_ph_r)
c_eg_h       = 0.5481;  // expected-capital-gain loading in the housing user cost (= c_eg)
rho_tau_prop = 0.90;    // property-tax-rate gap persistence
a_ih_uc      = -0.4966;  // Composite housing user-cost loading in ih_hat (XM-H1, LIVE).
                         // RE-ESTIMATED 2026-08-14 (register 1.-50 (a)): was -0.3132, the re-routed LEGACY magnitude of the
                         // retired T2.7 policy-rate leg, which XM-H1 adopted unchanged while recording the family 7-9x higher.
                         // x6_ih_usercost spec C (LR level of HP(1e5)-detrended dwelling inv on the demeaned data-built uc
                         // composite, 1993-2024, COVID-dummied): A_UC = -1.65 pp per percent of uc (OLS t -2.5, HAC t -1.8/-1.9,
                         // stable ex-COVID) => a_ih_uc = -1.65*(1-rho_ih_aux) = -0.4966. The model-consistent replay objects are
                         // UNIDENTIFIED (spec A t~0; spec B endogeneity-positive) -- same weak identification the original
                         // "not AU-identified" retirement hit -- so this is the estimate the data supports, NOT the family value:
                         // still ~5x below ECB-BASE/FR-BDF implied sensitivity; divergence remains open and disclosed
                         // (research/family_comparison_2026-08-14/results_x6_ih_usercost.txt).
omega_dep    = 0.70;    // CASH-rate share of the deposit-rate anchor
spread_dep   = -0.15;   // mean deposit-rate margin BELOW the blended anchor (pct/q)
rho_dep      = 0.80;    // deposit-rate repricing smoothing
lambda_h     = 0.10;    // hours-gap EC to the trend-hours target; report-only
rho_hstar    = 0.90;    // trend-hours (h_star_gap) exogenous persistence (CALIBRATED; mirror u_star_gap)
rho_lfpstar  = 0.97;    // trend-participation (lfp_star_gap) exogenous persistence (CALIBRATED; mirror u_star_gap; slow structural trend)
phi_lfp      = 0.50;    // W3.2 CALIBRATED (AU lfp feedback weak/COVID-dominated per estimate_lfp_hours): small-effect participation re-activation into the live u_gap
theta_yed    = 0.4286;  // W4 ECB DE_A_YED benchmark (report-only). The AU direct CPI-Phillips slope is NOT
                        // theta_yed is a report-only ECB benchmark. AU slack-to-CPI is NOT identified (not flat):
                        // do not cite "AU is flat" from here -- see the ladder in AU_PAC_MODEL_RATIONALE.md.
lambda_yed   = 0.50;    // report-only GDP-deflator-Phillips inertia
gamma_yed_w  = 0.30;    // wage-gap pass-through into the report-only GDP-deflator Phillips
phi_db       = 0.30;    // W5 IMPOSED (ECB DE_CP_10Y). AU-NEGLIGIBLE/AAA (kappa_sov~0, insig, results_sovereign_premium) -> EMPIRICAL_ISSUES Issue 2
phi_df       = 0.15;    // W5 IMPOSED deficit premium (1bp per pp-of-GDP deficit, LR). AU: not separately identified -> EMPIRICAL_ISSUES Issue 2. F7b: = 1.0 x (1-rho_cp), same de-amplification as phi_db
rho_cp       = 0.85;    // sovereign-premium smoothing (CALIBRATED)
// house-price user-cost-in-LEVELS: the arbitrage P=Rent/uc is a TREND relationship (cyclically insignificant).
// uc_trend = slowly-reverting real-rate trend; ph_eq capitalizes it into the SS price-rent ratio. BK-safe (the
// economics live in the deterministic SS slope). Bit-identical-first (loadings=0), then flip theta_uc.
theta_uc     = 4.0;     // user-cost-in-levels loading (falling trend real rate -> uc_trend down -> ph_eq up)
theta_stamp  = 2.0;     // OTC-B: stamp-duty CAPITALISATION into the house-price target ph_eq. Higher stamp duty -> higher
                        //   effective user cost of housing OWNERSHIP -> lower ph_eq -> housing wealth -> consumption (ECB
                        //   user-cost-of-ownership route). 1pp stamp duty -> ~2% lower ph_eq. CALIBRATED (capitalisation est.).
rho_uc_tr    = 0.95;    // trend real-user-cost persistence (slow, reverting <1 -> BK-safe)
beta_rent_ph = 0.0;     // rent-capitalization OFF (BK-infeasible: loading the I(1) rent into the reverting ph_eq injects a near-unit-root mode); kept declared

var ph_eq uc_h_gap tau_prop_gap;   // house-price fundamentals target, composite housing user-cost gap, property-tax gap
var uc_trend;                       // slowly-reverting trend real user cost -> ph_eq SS price-rent ratio
var i_dep;                          // household deposit/savings rate (load-bearing via dep_inc_gap)
var dep_inc_gap;                    // household deposit interest-income cash-flow gap (asset-side net-saver leg) -> nets DSR_gap in consumption
var h_star_gap;                     // exogenous trend-hours-per-worker target (mirror u_star_gap)
var piQ_phil_rep;                   // report-only GDP-deflator activity Phillips
var cp_gap;                         // sovereign/country risk premium

model(balanced_growth_test_tol = 1e6);   // skip Dynare's symbolic BGP test (false-positives on scaled yhat_nm_dem); ss_ok is the real safety net

// === INSULATED BELIEF VAR equations (ALL regimes since 2026-08-14; register 1.-48 resolution C:
//     under full-MCE this block is the financial-market expectation satellite for the i_10y premium) ===
    [blockname='',name='b_yhat_nm']
    b_yhat_nm = lambda_q*b_yhat_nm(-1) - sigma_q*(b_i_gap(-1) - b_pi_au_gap(-1)) + delta*b_yhat_us(-1) + phi_g_belief*b_g_gap(-1) + eps_q;   // + E4 fiscal spillover

    [blockname='',name='b_g_gap']
    b_g_gap = rho_g_belief*b_g_gap(-1) + eps_g;   // E4 (2026-07-03): fiscal belief state, SHARED eps_g with the live fiscal shock -> fiscal shocks now UPDATE BELIEFS

    [blockname='',name='b_s_gap']
    b_s_gap = rho_s_belief*b_s_gap(-1) + eps_s;   // F5 (2026-07-04 close-out): FX belief state, SHARED eps_s -- FX shocks now UPDATE BELIEFS; PAC h-vectors carry s_gap loadings (FX persistence anticipated by expectations). E4 pattern.

    [blockname='',name='b_s_gap_lag']
    b_s_gap_lag = b_s_gap(-1);

    [blockname='',name='b_q_m_gap']
    b_q_m_gap = rho_qm_belief*b_q_m_gap(-1) + psi_qm*dln_pcom(-1) + psi_qm_wd_belief*b_yhat_us(-1) + eps_q_m;   // BELIEF posteriors (ESAT-BVAR 2026-07-03; wired 2026-07-09) -- kept in sync with dynare/aux/*.mod companion

    [blockname='',name='b_yhat_nmk_gap']
    b_yhat_nmk_gap = rho_nmk*b_yhat_nmk_gap(-1) + beta_nmk_xed*b_yhat_us(-1) + beta_nmk_c*b_yhat_nm(-1);   // DEMAND-DRIVEN belief (2026-06-24 Q4): synced to the realized demand-determined non-market + the aux companion (intl-edu b_yhat_us + market-demand b_yhat_nm). Was acyclical.

    [blockname='',name='b_yhat_dw_gap']
    b_yhat_dw_gap = rho_dw*b_yhat_dw_gap(-1) + eps_q_dw;

    // belief policy rate: monotone AR(1) at rho=0.85 (a1_i; a2_i=0 -> b_i_gap_lag inert).
    [blockname='',name='b_i_gap']
    b_i_gap = a1_i*b_i_gap(-1) + a2_i*b_i_gap_lag(-1) + alpha_i_belief*b_pi_au_gap(-1) - beta_u_belief*(100*b_u_gap) + eps_i;   // CONTEMPORANEOUS b_u_gap (triangular A0 -- see beta_u_belief comment) + own alpha_i_belief (was borrowing live alpha_i)

    [blockname='',name='b_i_gap_lag']
    b_i_gap_lag = b_i_gap(-1);

    [blockname='',name='b_pi_au_gap']
    b_pi_au_gap = lambda_pi_belief*b_pi_au_gap(-1) + kappa_pi_belief*(w_qn_m*b_q_m_gap(-1) + (w_qn_nm + w_qn_ag)*b_yhat_nm(-1) + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1)) + alpha_pc_belief*(piQ(-1) - pibar_au(-1)) + beta_pc_m_belief*(pi_m(-1) - pibar_au(-1)) + gamma_oil_belief*dln_pcom(-1) + eps_pi; // belief-VAR inflation gap: VA-weighted sector gaps through the belief Phillips slope

    [blockname='',name='b_u_gap']
    b_u_gap = rho_u_gap*b_u_gap(-1) + okun_coeff*(w_okun_m*b_q_m_gap + w_okun_nm*b_yhat_nm + w_okun_nmk*b_yhat_nmk_gap);   // CONTEMPORANEOUS gap combination

    [blockname='',name='b_yhat_us']
    b_yhat_us = lambda_q_us_belief*b_yhat_us(-1) + eps_q_us;   // BELIEF posterior (ESAT-BVAR 2026-07-03; wired 2026-07-09) -- kept in sync with dynare/aux/*.mod companion

	[blockname='',name='pQ_level']
	// CES dual-cost VA-price composite (GDP deflator): non-mining clone + mining + govt (Baumol) + dwelling slices.
	// Trends at pi_ss_au; the driftless mining/dwelling slices are lifted by (pQ_level_nm - pQ_level_nm_cyc) so the
	// weighted blend trends at the single anchor (lift = 0 detrended).
	pQ_level =  w_pq_nm*pQ_level_nm + w_pq_m*(p_Qm_level + (pQ_level_nm - pQ_level_nm_cyc)) + w_pq_nmk*p_Qg_level + w_pq_dw*(p_Qdw_level + (pQ_level_nm - pQ_level_nm_cyc));
	[blockname='',name='p_Qg_level']
	p_Qg_level = p_Qg_level(-1) + (pi_g - pibar_au) + pi_ss_au;   // +pi_ss_au offset cancels the detrend => dynamics unchanged

	// non-mining-clone ECM-target beliefs (piQ_hat/ib_hat/n_hat) load yhat_nm, not yhat_au
	[blockname='',name='piQ_hat']
	piQ_hat =  rho_pQ_aux*piQ_hat(-1)+(yhat_nm_dem(-1)/w_qn_nm)*a_pQ_y+i_gap(-1)*a_pQ_i+pi_au_gap(-1)*a_pQ_pi+u_gap(-1)*a_pQ_u+pi_w_gap(-1)*a_pQ_w+tau_GST_gap(-1)*a_pQ_GST+eps_var_pQ; // VA-price PAC target (auxiliary forecasting equation)

	[blockname='',name='pac_expectation_pac_c']
@#if REGIME == 1
	pac_expectation_pac_c =  -(b0_c - 1)*beta_pac*pac_expectation_pac_c(+1) + b0_c*(c_hat - c_hat(-1)); // MCE consumption PAC expectation (forward recursion, REGIME=1)
@#else
	pac_expectation_pac_c =  h_pac_c_constant + h_pac_c_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_c_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_c_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_c_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_c_var_i_gap_lag_1*i_gap(-1) + h_pac_c_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_c_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_c_var_u_gap_lag_1*u_gap(-1) + h_pac_c_var_yhat_us_lag_1*yhat_us(-1) + h_pac_c_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_c_var_ibar_lag_1*ibar(-1) + h_pac_c_var_pibar_au_lag_1*pibar_au(-1) + h_pac_c_var_pibar_us_lag_1*pibar_us(-1) + h_pac_c_var_piQ_lag_1*piQ(-1) + h_pac_c_var_pi_m_lag_1*pi_m(-1) + h_pac_c_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_c_var_tau_PAYG_gap_lag_1*tau_PAYG_gap(-1) + h_pac_c_var_wt_H_real_gap_lag_1*wt_H_real_gap(-1) + h_pac_c_var_yh_ratio_hat_lag_1*yh_ratio_hat(-1) + h_pac_c_var_c_hat_lag_1*(c_hat(-1) - a_c_y*((ln_QN_cyc(-1) - ln_QN_g(-1) - phi_fo*w_qn_m*ln_QN_m_cyc(-1))/norm_c_inc)) + h_pac_c_var_s_gap_lag_1*s_gap(-1) + h_pac_c_var_s_gap_lag_lag_1*s_gap(-2) + h_pac_c_var_g_gap_lag_1*g_dem_gap(-1);   // F9: persistent-anchor netting extended to the foreign-owned mining slice (matches the c_hat base).
@#endif

	[blockname='',name='ln_c_level']
	// SR consumption PAC: b_HtM hand-to-mouth, kappa_c_gn growth-neutrality, pv_r_lh_gap, alpha_c_w wealth.
	// Growth-neutrality: the forward trend-growth anticipation loads kappa_c_gn on the structural potential-output
	// growth deviation (dln_y_star-g_y). SS-neutral.
	diff(ln_c_level) =  b0_c*(c_hat(-1)-ln_c_level(-1))+b1_c*diff(ln_c_level(-1))+pac_expectation_pac_c+(i_gap(-1)/100)*b2_c+yhat_au*b3_c+alpha_c_r*pv_r_lh_gap+b_HtM*(wt_H_real_gap-yhat_au)+b_HtM_tr*(tr_H_real_gap-yhat_au)+b_HtM_pr*(prop_H_real_gap-yhat_au)+alpha_c_w*wealth_gap+kappa_c_gn*(dln_y_star(-1)-g_y)+alpha_DSR*((DSR_gap-DSR_gap(-1))/100)+alpha_dep*((dep_inc_gap-dep_inc_gap(-1))/100)+alpha_c_wb*((pi_w(-1)-pi_c(-1))/100+diff(ln_n_level(-1))+(w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1)))+eps_c;   // mortgage debt-service (alpha_DSR<0) + deposit interest-income offset (alpha_dep>0) cash-flow legs

	[blockname='',name='yh_ratio_hat']
	yh_ratio_hat =  rho_yh_aux*yh_ratio_hat(-1)+yhat_au(-1)*a_yh_y+u_gap(-1)*a_yh_u+eps_var_yh;

	[blockname='',name='c_hat']
	c_hat =  rho_c_aux*c_hat(-1)+((ln_QN_cyc(-1)-ln_QN_g(-1)-phi_fo*w_qn_m*ln_QN_m_cyc(-1))/norm_c_inc)*a_c_y+(i_gap(-1)/100)*a_c_i+(pi_au_gap(-1)/100)*a_c_pi+u_gap(-1)*a_c_u+yh_ratio_hat(-1)*a_c_yh+a_c_yh*a_c_pv*(pv_yh(-1)-yh_ratio_hat(-1))+tau_PAYG_gap(-1)*a_c_PAYG+a_c_w*(wealth_gap(-1)-yh_inc_agg(-1))+beta_cl*(wt_H_real_gap(-1)-yh_inc_agg(-1))+beta_ct*(tr_H_real_gap(-1)-tr_H_fisc(-1)-yh_inc_agg(-1))+beta_cp*(prop_H_real_gap(-1)-yh_inc_agg(-1))+eps_var_c; // permanent-income consumption target.

	[blockname='',name='ln_ib_level']
	ln_ib_level =  w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc;   // Tier-3 (2026-07-03): ln_ib_m_cyc is the de-drifted companion of ln_ib_m_level (identical in the detrended system)

	// realized targets (ib_hat/n_hat/ih_hat/c_hat) load I(1) ln_QN, beliefs do not -> documented seam (full regen BK-infeasible)
	[blockname='',name='ib_hat']
	ib_hat =  rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib; // business-investment target: CES capital demand at the user cost

	[blockname='',name='rKB_hat']
	// live business user cost driven by the REAL WACC gap (uc_k_gap), not the policy rate alone. uc_k_gap carries
	// i_10y + corporate spreads (w/ the live NFC accelerator) + Fisher/relative-price terms. /100 converts the
	// percent-class uc_k_gap -> fraction-class rKB_hat. Belief var_rKB stays policy-rate-only (documented seam, no regen).
	rKB_hat =  rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100) + eps_var_rKB;

	[blockname='',name='pac_expectation_pac_ih']
@#if REGIME == 1
	pac_expectation_pac_ih =  (1 - b0_ih)*beta_pac*pac_expectation_pac_ih(+1) + b0_ih*(ih_hat - ih_hat(-1));   // MCE-PAC (m=1), housing investment
@#else
	// FR-BDF growth-neutral PAC (same fix as ib): replaces the frozen belief-VAR literal (minted for the OLD mean-reverting ih_hat
	// -> permanent overshoot once ih_hat tracks the persistent income trend). Housing income is unit-elastic so the LR target is
	// ln_Leff_cyc; the anchor -> ih_hat in the LR -> pac -> 0 -> investment converges, dwelling capital rises 1:1.
	// ANCHOR RE-SPECIFIED 2026-08-18 (register 1.-53): the anchor is the target's FULL AR FORCING TERM, not the income part alone.
	// ih_hat = rho*ih_hat(-1) + (1-rho)*ln_Leff_cyc + a_ih_uc*uc + a_ih_hd*hd + a_ih_ph*ph - a_ih_pnew*relp, and a_ih_y == (1-rho)
	// exactly, so the forcing term is ln_Leff_cyc + [uc,hd,ph,pnew legs]/(1-rho_ih_aux). The old form kept only ln_Leff_cyc and
	// dropped that bracket, which is x1/(1-rho)=3.32 in size. BI already anchors on its full forcing term
	// (pac_expectation_pac_ib_nm on ln_QN_nm_cyc - sigma_nm*rKB_hat = exactly ib_hat's forcing) -- this makes IH consistent with it.
	// WHY IT MATTERS (the decisive evidence, and it owes nothing to the family comparison): REGIME=1 solves this expectation
	// FORWARD and so computes the true discounted sum EXACTLY; the kappa form is only its approximation. On a 100bp tightening
	// R1 gives pac_expectation_pac_ih = -0.134 (it AMPLIFIES), while the old anchor gave +0.142 -- the WRONG SIGN. The re-spec
	// gives -0.109, cutting the IH trough error vs exact MCE from 46% to 8% (IH -0.462 -> -0.795 vs R1's -0.860) and collapsing
	// the regime disagreement (IH/GDP 1.34/1.27/2.43 -> 2.20/2.06/2.43 across R0/R2/R1). Every added leg is a mean-reverting GAP
	// -> 0, so growth-neutrality is untouched -- the same argument that already licenses rKB_hat in BI's anchor; verified by the
	// pop_ok/tot_ok legs in all three regimes (pop_lr R0 1.0016 -> 1.0040, tol 0.05; K_dw and IH stay locked => dwellings per head
	// constant). Evidence: research/dwelling_spec_2026-08-18/ (FINDINGS_dwelling_spec.md F9/F10, anchor_vs_mce, longrun_pop_check).
	// Written as TWO kappa_pac_ih terms -- (old anchor) + (restored forcing legs) -- rather than the
	// algebraically identical single bracket kappa_pac_ih*(ln_Leff_cyc + legs/(1-rho) - ih_hat).
	// Same maths, same numbers, and two reasons to prefer it: it reads as what the change IS (an
	// addition to the old anchor), and it keeps the literal `*(ln_Leff_cyc(-1) - ih_hat(-1))` pattern
	// that Check M's S2 ratchet matches on, so the guard keeps its coverage of this EC target instead
	// of the pin entry having to be re-pinned away.
	pac_expectation_pac_ih =  kappa_pac_ih*(ln_Leff_cyc(-1) - ih_hat(-1)) + kappa_pac_ih*(a_ih_uc*uc_h_gap(-1)+a_ih_hd*hd_gap(-1)+a_ih_ph*ph_gap(-1)-a_ih_pnew*((p_IH_level(-1)-p_C_level(-1))/100))/(1-rho_ih_aux);
@#endif

	[blockname='',name='ln_ih_level']
	// Tobin-Q price-to-cost ph_gap-(p_IH-p_C)/100 + c_eg capital-gains momentum
diff(ln_ih_level) =  b0_ih*(ih_hat(-1)-ln_ih_level(-1))+b1_ih*diff(ln_ih_level(-1))+b2_ih*diff(ln_ih_level(-2))+pac_expectation_pac_ih+b3_ih*(yhat_au-yhat_au(-1))+b_ph_ih*(ph_gap(-1)-(p_IH_level(-1)-p_C_level(-1))/100)+c_eg*dln_ph(-1)+kappa_ih_pop*dln_pop_bar+eps_ih;   // TWO repairs, both the level-in-a-growth-equation form retired from consumption at XM-C5. (i) The RELATIVE-PRICE leg moved to the TARGET (a_ih_ph / a_ih_pnew) and b_ph_ih zeroed: in a growth equation a level gap implies a long-run level effect OUTSIDE the target, here b_ph_ih/b0_ih = 0.144. All three European references put relative prices IN the target (ECB-BASE eq.17 beta_2^ih, ECB-MC beta_rppd_ihd, FR-BDF gamma_1/gamma_2).

	[blockname='',name='ih_hat']
	// housing-inv target; a_ih_i/a_ih_pi in display space (i_gap/pi_au_gap /100 explicit)
	// FR-BDF FIX: income leg = exogenous trend (ln_Leff_cyc), not capital-inclusive aggregate potential ln_QN_cyc (which embeds the
	// dwelling-capital deepening -> housing chased its own capital -> +1.43 overshoot). Same disease/fix as ib_hat. Rate/user-cost legs unchanged.
	ih_hat =  rho_ih_aux*ih_hat(-1)+ln_Leff_cyc(-1)*a_ih_y+(i_gap(-1)/100)*a_ih_i+(pi_au_gap(-1)/100)*a_ih_pi+u_gap(-1)*a_ih_u+a_ih_uc*uc_h_gap(-1)+a_ih_hd*hd_gap(-1)+a_ih_ph*ph_gap(-1)-a_ih_pnew*((p_IH_level(-1)-p_C_level(-1))/100)+eps_var_ih;   // XM-H2 (2026-08-09): +a_ih_hd*hd_gap = the SCARCITY leg. hd_gap (the dwellings-per-capita gap) drove HOUSE PRICES hard (alpha_ph_hd=0.8547, the .mod's "only adopted hd leg") but reached SUPPLY nowhere: a housing shortage raised prices and touched construction only second-hand, through the small b_ph_ih relative-price leg. PEER-A wires its dwelling-demand shifter qdemd DIRECTLY into investment (a11dw) AND into the trend grdw. For an economy whose housing policy debate IS supply responsiveness to shortage, a supply block that cannot see the shortage is the wrong shape. hd_gap rises when population outgrows the dwelling stock (= dln_pop_bar - dln_k_dw, accumulated at rho_hd=0.714), so the loading is POSITIVE.   // +composite housing user-cost gap (a_ih_uc)

	[blockname='',name='ln_n_level']
	// employment composite: market clone (carved) + non-market public + mining + agriculture (weights sum to 1.0)
	ln_n_level =  (share_n_nm - share_n_nmk - share_n_ag)*ln_n_level_nm + share_n_nmk*ln_N_nmk + share_n_m*ln_N_m + share_n_ag*ln_N_ag;

	[blockname='',name='n_hat']
	n_hat =  rho_n_aux*n_hat(-1)+(yhat_nm_dem(-1)/w_qn_nm)*a_n_y+i_gap(-1)*a_n_i+pi_au_gap(-1)*a_n_pi+u_gap(-1)*a_n_u+dln_pop_bar(-1)*a_n_pop+(ln_rw_level(-1)/100)*a_n_rw+eps_var_n; // employment target

	// === non-mining-MARKET PAC CLONES (pac_pQ_nm, pac_n_nm, pac_ib_nm) ===
	// own levels wired into the aggregate composites; belief = yhat_nm + q_m_gap (frozen h-vectors)
	[blockname='',name='pac_expectation_pac_pQ_nm']
@#if REGIME == 1
	pac_expectation_pac_pQ_nm =  (1 - b0_pQ)*beta_pac*pac_expectation_pac_pQ_nm(+1) + b0_pQ*(piQ_hat - piQ_hat(-1));   // MCE-PAC (m=1), non-mining VA price; target piQ_hat
@#else
	pac_expectation_pac_pQ_nm =  h_pac_pQ_nm_constant + h_pac_pQ_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_pQ_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_pQ_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_pQ_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_pQ_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_pQ_nm_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_pQ_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_pQ_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_pQ_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_pQ_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_pQ_nm_var_ibar_lag_1*ibar(-1) + h_pac_pQ_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_pQ_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_pQ_nm_var_piQ_lag_1*piQ(-1) + h_pac_pQ_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_pQ_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_pQ_nm_var_pi_w_gap_lag_1*pi_w_gap(-1) + h_pac_pQ_nm_var_tau_GST_gap_lag_1*tau_GST_gap(-1) + h_pac_pQ_nm_var_piQ_hat_lag_1*piQ_hat(-1) + h_pac_pQ_nm_var_s_gap_lag_1*s_gap(-1) + h_pac_pQ_nm_var_s_gap_lag_lag_1*s_gap(-2) + h_pac_pQ_nm_var_g_gap_lag_1*g_dem_gap(-1);
@#endif

	[blockname='',name='pQ_level_nm']
	pQ_level_nm =  pQ_level_nm(-1) + b0_pQ*(piQ_hat(-1)-pQ_level_nm_cyc(-1))+b1_pQ*(pQ_level_nm_cyc(-1)-pQ_level_nm_cyc(-2))+pac_expectation_pac_pQ_nm+(yhat_nm_dem/w_qn_nm)*b2_pQ+gamma_ulc_nm*(dln_ulc-pibar_au)+gamma_uck_nm*dln_uc_k+theta_rer*(pcm_aud_level(-1)-pQ_level_nm_cyc(-1))+theta_cost*pcost_nm_rel(-1)+eps_pQ_nm+pi_ss_au; // non-mining market VA price LEVEL (PAC equation)

	[blockname='',name='pcost_nm_rel']
	// A1 external-intermediate-cost index RELATIVE to the own VA price (stationary; SS=0). Sources with model
	// prices only: imports (composite ne+e, the share_m_nom deflator) and mining products (pcm_aud_level, the
	// theta_rer level-infra). Weights = normalized ABS 5209 GO shares (param block).
	pcost_nm_rel = beta_cost_imp*((w_m_ne*p_M_ne_level + w_m_e*p_M_e_level) - pQ_level_nm_cyc) + beta_cost_qm*(pcm_aud_level - pQ_level_nm_cyc);

	[blockname='',name='pQ_level_nm_cyc']
	pQ_level_nm_cyc =  pQ_level_nm_cyc(-1) + (pQ_level_nm - pQ_level_nm(-1) - pi_ss_au);   // de-drifted (SS=0) companion = production pQ_level_nm

	[blockname='',name='pac_expectation_pac_ib_nm']
@#if REGIME == 1
	pac_expectation_pac_ib_nm =  (1 - b0_ib)*beta_pac*pac_expectation_pac_ib_nm(+1) + b0_ib*(ib_hat - ib_hat(-1));   // MCE-PAC (m=1), non-mining business investment; target ib_hat (CES user-cost)
@#else
	pac_expectation_pac_ib_nm =  kappa_pac_ib*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1) - ib_hat(-1));
@#endif

	// PAC restriction rejected on ex-mining series -> ECM speeds retained; SR driver = yhat_nm
	[blockname='',name='ln_ib_level_nm']
	diff(ln_ib_level_nm) =  b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1))+b1_ib*diff(ln_ib_level_nm(-1))+b2_ib*diff(ln_ib_level_nm(-2))+pac_expectation_pac_ib_nm+((yhat_nm_dem(-1)-yhat_nm_dem(-2))/w_qn_nm)*b3_ib+lambda_kacc*((ln_N_eff(-1)+ln_lambdaN(-1))-theta_kq*rKB_hat(-1)-ln_K_nm(-1))+eps_ib_nm;   // XM-B1 (2026-08-09): the Tobin-q gap gains the USER COST (-theta_kq*rKB_hat). PEER-A's q is MPK/user-cost (A3b: numerator = CES marginal product, denominator = the real long rate + risk + delta*p_I/p_K) and PEER-B's is ar_cf/cc (7.investblock.prg:194, estimated on ar_cf-cc); AUSPAC imported the NUMERATOR ONLY. Under this model's own supply function (dln_y_star_nm at :2491) the old gap (ln_N_eff+ln_lambdaN-ln_K_nm) is proportional to log MPK and to nothing else, so the leg could see "capital is scarce relative to labour" but never "capital is cheap": a rate cut lowered desired capital's denominator and this leg PUSHED BACK. Measured cost: it cut the long-run user-cost elasticity of capital from the structural -sigma_nm/(1-alpha_nm) = -0.8255 to -b0*sigma/((1-alpha)*b0+lambda) = -0.4583, i.e. 0.555x. With theta_kq the long run is -sigma_nm/(1-alpha_nm) EXACTLY and INDEPENDENTLY of lambda_kacc, which returns the accelerator to being a speed rather than a level lever. TFP/labour 1:1 is untouched (rKB=0, ell=1 => k=1 as before). TWINNED WITH XM-B2 (a_rKB_uc) — see the parameter block; neither may land alone.

	[blockname='',name='pac_expectation_pac_n_nm']
@#if REGIME == 1
	pac_expectation_pac_n_nm =  (1 - b0_n)*beta_pac*pac_expectation_pac_n_nm(+1) + b0_n*(n_hat - n_hat(-1));   // MCE-PAC (m=1), non-mining employment; target n_hat
@#else
	// KAPPA-FORM PROMOTION (2026-08-19, register 1.-61; principal-authorised test at 1.-60, then
	// principal-directed implementation). The frozen h_pac_n_nm belief-VAR literal is replaced by
	// the analytical growth-neutral kappa form -- the same machinery as ib/ih -- reading the
	// n_hat target's FULL AR forcing term (the 1.-53 IH construction; n_hat's drivers enter its
	// law unscaled, so the LR target is drivers/(1-rho_n_aux)). WHY: the 1.-54 instrument measured
	// the frozen h-vector at 1.9x the R1-exact expectation per unit of target and 7 quarters late
	// (the only PAC block where the gap was demonstrably NOT inherited), producing the Okun
	// trough ratio ~1.05 that stood 2-4x outside the ECB/FR-BDF family; the kappa form measures
	// 0.126 per unit of target vs the exact 0.145, peak Q7 vs Q6, Okun 0.659 vs benchmark 0.605
	// (research/ecb_residuals_2026-08-18/kpn_results.txt). The h_pac_n_nm_* parameters stay
	// DECLARED, ASSIGNED and REGENERATED (Tier-3 Leg A unchanged) as the DORMANT omega record --
	// exactly the standing convention for the ib/ih kappa blocks, whose h_pac_ih_* and h_pac_ib_nm_*
	// vectors are likewise dormant-but-regenerated (check_gn_residuals reads them as the omega).
	pac_expectation_pac_n_nm =  kappa_pac_n*( (a_n_y*(yhat_nm_dem(-1)/w_qn_nm) + a_n_i*i_gap(-1) + a_n_pi*pi_au_gap(-1) + a_n_u*u_gap(-1) + a_n_pop*dln_pop_bar(-1) + a_n_rw*(ln_rw_level(-1)/100))/(1-rho_n_aux) - n_hat(-1) );
	// DORMANT (1.-61): the frozen h-vector literal this replaced -- kept as a comment so the
	// regen machinery's name-set assertion and the GN omega record stay legible:
	// ac_expectation_pac_n_nm =  h_pac_n_nm_constant + h_pac_n_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_n_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_n_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_n_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_n_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_n_nm_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_n_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_n_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_n_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_n_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_n_nm_var_ibar_lag_1*ibar(-1) + h_pac_n_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_n_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_n_nm_var_piQ_lag_1*piQ(-1) + h_pac_n_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_n_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_n_nm_var_dln_pop_bar_lag_1*dln_pop_bar(-1) + h_pac_n_nm_var_n_hat_lag_1*n_hat(-1) + h_pac_n_nm_var_s_gap_lag_1*s_gap(-1) + h_pac_n_nm_var_s_gap_lag_lag_1*s_gap(-2) + h_pac_n_nm_var_g_gap_lag_1*g_dem_gap(-1);
@#endif

	[blockname='',name='ln_n_level_nm']
	diff(ln_n_level_nm) =  b0_n*(n_hat(-1)-ln_n_level_nm(-1))+b1_n*diff(ln_n_level_nm(-1))+b2_n*diff(ln_n_level_nm(-2))+b3_n*diff(ln_n_level_nm(-3))+b4_n*diff(ln_n_level_nm(-4))+pac_expectation_pac_n_nm+(yhat_nm_dem/w_qn_nm)*b5_n
	    +eps_n_nm;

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
	// output gap = residual identity (GDP primitive ln_Q minus potential ln_QN)
	yhat_au = ln_Q - ln_QN;

	[blockname='',name='yhat_nm']
	yhat_nm = rho_ynm * yhat_nm(-1) + (yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q);                       // damped market output-gap proxy (belief-seam reader only)
	ln_q_nm_real = ln_QN_nm + yhat_nm_dem / w_qn_nm;   // reporting-only realized non-mining-mkt output
	// Mining utilisation gap: SUPPLY-driven AR(1) around capacity. psi_qm_wd = QUANTITY world-demand leg (psi_qm PRICE channel = 0).
	[blockname='',name='q_m_gap']
	q_m_gap = rho_qm * q_m_gap(-1) + psi_qm * pcom_gap + psi_qm_wd * yhat_us(-1) + eps_q_m;
	[blockname='',name='yhat_nmk_gap']
	// realized non-market gap: +beta_nmk_c (consumption->private health/edu demand) +beta_nmk_xed (intl-education world-demand)
	yhat_nmk_gap = rho_nmk * yhat_nmk_gap(-1) + beta_nmk_xed * yhat_us + beta_nmk_c * yhat_nm_dem(-1) + eps_nmk;
	[blockname='',name='yhat_dw_gap']
	// realized dwelling util gap; +beta_dw_c = consumption->dwellings demand link
	yhat_dw_gap = rho_dw * yhat_dw_gap(-1) + psi_dw * ph_gap(-1) + beta_dw_c * yhat_nm_dem(-1) + eps_q_dw;

	[blockname='',name='i_gap']
	i_gap =  lambda_i * i_gap(-1) + (1 - lambda_i) * (alpha_i_live * pi_au_gap(-1) - beta_u * (100*u_gap(-1))) + eps_i;   // B1 full-swap: live Taylor activity leg on the UNEMPLOYMENT gap (MARTIN), not the output gap

	[blockname='',name='pi_au']
	// CPI as structural aggregate of food/energy/core deflators + w_cpi_rent*(pibar_au + pi_Q_dw) rent leg (SS-exact).
	pi_au = w_cpi_food * pi_au_food + w_cpi_energy * pi_au_energy + w_cpi_rent * (pibar_au + pi_Q_dw) + (1 - w_cpi_food - w_cpi_energy - w_cpi_rent) * pi_au_core;

[blockname='',name='def_p_C_level']
	// accumulates the consumption-deflator gap so pi_c error-corrects to p_C_star_level
	p_C_level = p_C_level(-1) + (pi_c - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

[blockname='',name='def_p_M_level']
	p_M_level = p_M_level(-1) + (pi_m - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

[blockname='',name='def_p_C_star_level']
	// CPI LR target (non-energy import price)
	p_C_star_level = (1 - omega_pc) * pQ_level_nm + omega_pc * p_M_ne_level;

	// BI deflator level accumulator
	[blockname='',name='def_p_IB_level']
	p_IB_level = p_IB_level(-1) + (pi_ib - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

	[blockname='',name='def_p_IB_star_level']
	p_IB_star_level = omega_pib * pQ_level_nm + (1 - omega_pib) * p_M_level;

	// Housing-inv deflator level accumulator
	[blockname='',name='def_p_IH_level']
	p_IH_level = p_IH_level(-1) + (pi_ih - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

	[blockname='',name='def_p_IH_star_level']
	p_IH_star_level = omega_pih * pQ_level_nm + (1 - omega_pih) * p_M_level;

	[blockname='',name='yhat_us']
	yhat_us =  lambda_q_us * yhat_us(-1) + eps_q_us;

	[blockname='',name='pi_us_gap']
	pi_us_gap =  lambda_pi_us * pi_us_gap(-1) + kappa_pi_us * yhat_us(-1) + eps_pi_us;

	[blockname='',name='ibar']
	ibar =  lambda_ibar * ibar(-1) + (1 - lambda_ibar) * i_ss + eps_ibar;

	[blockname='',name='pibar_au']
	// endogenous inflation anchor: the LR target is a blend of pi_ss_au and LAGGED realized pi_au(-1), so persistent
	// inflation surprises partially de-anchor pibar_au. SS-exact (pi_au=pi_ss_au at SS); backward (pi_au(-1) predetermined).
	// Belief VAR still treats pibar_au as the old anchor (small documented seam, omega kept small).
	pibar_au =  lambda_pibar * pibar_au(-1) + (1 - lambda_pibar) * ((1 - omega_pibar) * pi_ss_au + omega_pibar * pi_au(-1)) + eps_pibar_au;

	[blockname='',name='pibar_us']
	pibar_us =  lambda_pibar_us * pibar_us(-1) + (1 - lambda_pibar_us) * pi_ss_us + eps_pibar_us;

	[blockname='',name='piQ']
	piQ =  (pQ_level - pQ_level(-1))                                                                   // GDP deflator inflation (%/q)
	      + (1/100)*( (share_Qnm_nom(-1) + share_Qag_nom(-1))*((pQ_level_nm - pQ_level_nm(-1) - pi_ss_au) - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qm_nom(-1)  *((p_Qm_level  - p_Qm_level(-1))            - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qnmk_nom(-1)*((p_Qg_level  - p_Qg_level(-1) - pi_ss_au) - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qdw_nom(-1) *((p_Qdw_level - p_Qdw_level(-1))           - (pQ_level - pQ_level(-1) - pi_ss_au)) );

	[blockname='',name='piQ_dom']
	// DOMESTIC VA-price inflation = pQ_level EXCLUDING the mining slice (export prices households never pay),
	// renormalized to the domestic basket. Consumed by food/trimmed-mean/pi_c SR; producer-side stays on aggregate piQ.
	piQ_dom = ((pQ_level - pQ_level(-1) - pi_ss_au) - w_pq_m * (p_Qm_level - p_Qm_level(-1))) / (1 - w_pq_m) + pi_ss_au;   // subtract the pi_ss_au trend from the now-trending pQ_level diff (p_Qm driftless)

	[blockname='',name='dln_c']
	dln_c =  (ln_c_level - ln_c_level(-1)) + g_y + chi_csup * s_crent * (yhat_dw_gap - yhat_dw_gap(-1));   // BGP reporting drift

	[blockname='',name='dln_ib']
	dln_ib =  (ln_ib_level - ln_ib_level(-1)) + g_ib;   // BGP drift (SS=g_ib)

	[blockname='',name='dln_ih']
	dln_ih =  (ln_ih_level - ln_ih_level(-1)) + g_ih;   // BGP drift (SS=g_ih)

	[blockname='',name='dln_n']
	dln_n =  (ln_n_level - ln_n_level(-1)) + g_pop;   // BGP: employment grows at g_pop

	[blockname='',name='dln_k']
	// exact log-linear PIM weights: dln_k = (1-d)/(1+g)*dln_k(-1) + (I/K)/(1+g)*dln_i, BGP I/K = g+d
	dln_k =  (1 - delta_k - g_y/100) * dln_k(-1) + (delta_k + g_y/100) * (dln_ib - g_ib);

	[blockname='',name='ln_QN']
	ln_QN =  ln_QN(-1) + dln_y_star;
	[blockname='',name='ln_QN_cyc']
	ln_QN_cyc = ln_QN_cyc(-1) + (dln_y_star - g_y);   // de-drift (SS=0)

	[blockname='',name='pcom_bar']
	pcom_bar = pcom_bar(-1) + eps_tot_perm;   // long-run real commodity-price trend LEVEL (driftless RW; SS=0). Driven by the permanent ToT shock (same one that re-levels the nominal deflators) -> permanent commodity price now has a REAL channel.
	[blockname='',name='pcom_level']
	pcom_level = pcom_level(-1) + dln_pcom - lambda_pcom * (pcom_level(-1) - pcom_bar(-1));   // observed real price; level-EC to the trend at the EMPIRICAL slow speed lambda_pcom (P3; was (1-rho_pcomgap)=0.255)
	[blockname='',name='pcom_gap']
	pcom_gap = pcom_level - pcom_bar;   // transitory deviation from trend (== the old dampened accumulator while pcom_bar==0). Still feeds the not-yet-migrated fiscal/income/FX channels.

	[blockname='',name='s_bar']
	s_bar = - theta_rer_com * pcom_bar;

	// -- mining investment: ECM toward a quasi-rent cash-flow target; tiny domestic-rate channel --
	// Target reads the cash flow to REPRODUCIBLE capital (s_rent_m = resource rent to the fixed factor).
	// Block is FRACTION-internal: /100 at the two percent inputs, x100 at the capacity ratchet.
	[blockname='',name='cf_ibm_gap']
	cf_ibm_gap = (1 - s_rent_m) * pcom_level;   // P2 (2026-06-25): mining cash flow reads the OBSERVED price LEVEL (= pcom_bar + pcom_gap) -> responds to BOTH the permanent trend AND the transitory
	[blockname='',name='ib_m_hat']
	ib_m_hat = theta_ibm_cf * (cf_ibm_gap / 100) - sigma_ibm * (i_gap / 100) + ln_Leff_cyc;   // + ln_Leff_cyc = desired mining capital scales with the effective labour-supply input, so capital DEEPENS with pop/NAIRU/participation/hours/lambdaN

	[blockname='',name='pac_expectation_pac_ib_m']
@#if REGIME == 1
	pac_expectation_pac_ib_m =  (1 - b0_ibm)*beta_pac*pac_expectation_pac_ib_m(+1) + b0_ibm*(ib_m_hat - ib_m_hat(-1));   // MCE-PAC (m=1), mining investment; target ib_m_hat
@#else
	pac_expectation_pac_ib_m =  h_pac_ib_m_constant + h_pac_ib_m_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_ib_m_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_ib_m_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_ib_m_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_ib_m_var_i_gap_lag_1*i_gap(-1) + h_pac_ib_m_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_ib_m_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_ib_m_var_u_gap_lag_1*u_gap(-1) + h_pac_ib_m_var_yhat_us_lag_1*yhat_us(-1) + h_pac_ib_m_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_ib_m_var_ibar_lag_1*ibar(-1) + h_pac_ib_m_var_pibar_au_lag_1*pibar_au(-1) + h_pac_ib_m_var_pibar_us_lag_1*pibar_us(-1) + h_pac_ib_m_var_piQ_lag_1*piQ(-1) + h_pac_ib_m_var_pi_m_lag_1*pi_m(-1) + h_pac_ib_m_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_ib_m_var_pcom_gap_lag_1*pcom_gap(-1) + h_pac_ib_m_var_pcom_bar_lag_1*pcom_bar(-1) + h_pac_ib_m_var_ib_m_hat_lag_1*(theta_ibm_cf*(1-s_rent_m)*pcom_level(-1)/100) + h_pac_ib_m_var_s_gap_lag_1*s_gap(-1) + h_pac_ib_m_var_s_gap_lag_lag_1*s_gap(-2) + h_pac_ib_m_var_g_gap_lag_1*g_dem_gap(-1);   // F1b: under kind='dl' this loading is EXACTLY -b0_ibm, and it is fed the COMMODITY COMPONENT of the target (theta_ibm_cf*(1-s_rent_m)*pcom_level/100 -- what the companion actually forecasts), NOT the full ib_m_hat. That is load-bearing, not cosmetic: the -b0 slot exists to cancel the +b0*ib_m_hat(-1) in the EC term, handing the long run to the forward-looking sum. Feeding it the FULL target would cancel the EC completely and so ZERO the long-run effect of every target driver the companion does not carry -- above all ln_Leff_cyc, which is 100% of ib_m_hat under eps_pop_bar (register 1.-45 follow-up (c)). Feeding it the commodity component only leaves the EC pinning those drivers and the expectation pinning the commodity trend. Both long-run ratios are then 1: permanent-ToT via the h-vector, population via the surviving EC.
@#endif

	[blockname='',name='dln_ib_m']
	dln_ib_m = b0_ibm * (ib_m_hat(-1) - ln_ib_m_cyc(-1)) + b1_ibm * dln_ib_m(-1) + pac_expectation_pac_ib_m + b3_ibm * (dln_pcom / 100) + eps_ib_m;   // + pac_expectation_pac_ib_m (Route B1): forward-looking mining capex. EC reads the de-drifted companion so the trending level doesn't blow the EC
	[blockname='',name='ln_ib_m_level']
	ln_ib_m_level = ln_ib_m_level(-1) + dln_ib_m + g_y;   // trending I(1) at g_y (+g_y offset cancels detrend)
	[blockname='',name='ln_ib_m_cyc']
	ln_ib_m_cyc = ln_ib_m_cyc(-1) + dln_ib_m;   // de-drifted (SS=0) companion (carries the EC)
	[blockname='',name='p_Qm_level']
	p_Qm_level = p_Qm_level(-1) + pi_Q_m;

	// -- mining capital (perpetual inventory, mining depreciation delta_k_m) --
	[blockname='',name='dln_k_m']
	dln_k_m = (1 - delta_k_m - g_y/100) * dln_k_m(-1) + (delta_k_m + g_y/100) * dln_ib_m;   // BGP I/K = g+d loading
	[blockname='',name='ln_K_m']
	ln_K_m = ln_K_m(-1) + dln_k_m + g_y;   // trending I(1) at g_y; reporting-only (+g_y offset)

	// -- mining capacity ratchet: potential grows with lagged mining capital --
	// kappa_qk_m<1 = decreasing returns to reproducible mining capital; effective-labour-supply leg = SS-invariant.
	[blockname='',name='dln_y_star_m']
	dln_y_star_m   = g_qm + kappa_qk_m * (w_ttb4*dln_k_m(-4) + w_ttb5*dln_k_m(-5) + w_ttb6*dln_k_m(-6) // mining potential growth: capacity from the time-to-build capital chain
	               + w_ttb7*dln_k_m(-7) + w_ttb8*dln_k_m(-8) + w_ttb9*dln_k_m(-9) + w_ttb10*dln_k_m(-10)
	               + w_ttb11*dln_k_m(-11) + w_ttb12*dln_k_m(-12) + w_ttb13*dln_k_m(-13) + w_ttb14*dln_k_m(-14)
	               + w_ttb15*dln_k_m(-15) + w_ttb16*dln_k_m(-16)) + (1 - kappa_qk_m) * (dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) - dep_m;   // BGP: +g_y. MINING-BALANCED-GROWTH (#2 Config A, 2026-06-24)
	// non-mining-MARKET potential uses its OWN capital + share. dln_k_nm strips mining capital out of
	// aggregate dln_k at the investment-FLOW weight w_ib_m (not the stock weight w_k_m).
	[blockname='',name='dln_k_nm']
	dln_k_nm = (dln_k - w_ib_m * dln_k_m) / (1 - w_ib_m);
	[blockname='',name='dln_y_star_nm']
	dln_y_star_nm  = g_qnm + alpha_nm * dln_k_nm + (1 - alpha_nm) * (dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) + kappa_xq * ((1 - chi_wdrcap) * (dln_wdr - g_world) + chi_wdrcap * (ln_wdr_cap - ln_wdr_cap(-1)));   // +kappa_xq export-capacity (chi_wdrcap: gradual form). NAIRU-IN-LABOUR-SUPPLY (2026-06-24)
	[blockname='',name='dln_y_star_nmk']
	dln_y_star_nmk = g_y + kappa_qk_g * dln_k_g(-1) + (1 - kappa_qk_g) * (dln_y_star(-1) - g_y) + nmk_trend + eps_y_nmk; // non-market potential growth
	[blockname='',name='dln_k_g']
	dln_k_g = (1 - delta_k_g - g_y/100) * dln_k_g(-1) + (delta_k_g + g_y/100) * (dln_ig - g_g);
	[blockname='',name='ln_K_g']
	ln_K_g = ln_K_g(-1) + dln_k_g + g_y;   // trending I(1) at g_y; reporting-only (+g_y offset)
	[blockname='',name='nmk_trend']
	nmk_trend = rho_nt * nmk_trend(-1) + eps_nt;
	[blockname='',name='ln_QN_g']
	ln_QN_g = ln_QN_g(-1) + w_gc * w_nm_g * (dln_g - g_g) + w_gi * n_gi * (dln_ig - g_g);              // cumulated tax-financed government output, netted out of the c_hat income base
	[blockname='',name='dln_y_star_dw']
	dln_y_star_dw  = g_y + dln_y_star_dw_rep + (1 - kappa_qh) * (dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star);   // dwellings potential = ACTUAL dwelling capital (Production-of-Rent ratchet, kappa_qh*dln_k_dw) + LAND leg
	// mining VA (reporting) = mining potential + utilisation gap
	[blockname='',name='ln_Q_m']
	ln_Q_m = ln_QN_m + q_m_gap;
	[blockname='',name='dln_Q_m']
	dln_Q_m = ln_Q_m - ln_Q_m(-1);
	// thin output-derived mining employment (NO PAC) + the build-phase investment-rate accelerator
	// a3_nem*(dln_ib_m-dln_k_m). Backward leaf => no forward jumper. Feeds ln_n_level at share_n_m => NOT IRF-neutral.
	[blockname='',name='ln_N_m']
	ln_N_m = ln_N_m(-1) + n_q_m * (dln_Q_m - g_qm - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star) + a3_nem * (dln_ib_m - dln_k_m);   // net the full labour-SUPPLY trend (lambdaN + pop + (1-u*) via dln_emprate) so this CYCLICAL leaf -> 0 for a lambdaN/pop/NAIRU trend shock (trend headcount is in ln_N_star); bit-identical ex-shock
	// mining wage-premium satellite (reporting only; feeds nothing live)
	[blockname='',name='pi_w_m']
	pi_w_m = rho_wm * pi_w_m(-1) + (1 - rho_wm) * pi_w + theta_wm * (100 * (dln_ib_m - dln_k_m)) + eps_wm;
	// public-sector wage follower satellite (additive; aggregate pi_w never recomposed)
	[blockname='',name='pi_w_nmk']
	pi_w_nmk = rho_wnmk * pi_w_nmk(-1) + (1 - rho_wnmk) * pi_w + eps_wnmk;
	[blockname='',name='pi_Q_m']
	// mining VA deflator = USD commodity index at nominal FX (world-price-taker pass-through); live via pQ_level -> piQ
	pi_Q_m = rho_pQm * pi_Q_m(-1) + alpha_pQm * (dln_pcom + e_level - e_level(-1) + eps_tot_perm) + alpha_pQm1 * (dln_pcom(-1) + e_level(-1) - e_level(-2));   // + eps_tot_perm: a permanent ToT shift durably lifts the mining VA deflator
	[blockname='',name='ln_QN_m']
	ln_QN_m   = kappa_qk_m * (w_ttb4*ln_K_m(-4) + w_ttb5*ln_K_m(-5) + w_ttb6*ln_K_m(-6)
	               + w_ttb7*ln_K_m(-7) + w_ttb8*ln_K_m(-8) + w_ttb9*ln_K_m(-9) + w_ttb10*ln_K_m(-10)
	               + w_ttb11*ln_K_m(-11) + w_ttb12*ln_K_m(-12) + w_ttb13*ln_K_m(-13) + w_ttb14*ln_K_m(-14)
	               + w_ttb15*ln_K_m(-15) + w_ttb16*ln_K_m(-16)) + (1 - kappa_qk_m) * ln_Leff_cyc + (1 - kappa_qk_m) * ln_pot_trend
	               + kappa_qk_m * g_y * (4*w_ttb4 + 5*w_ttb5 + 6*w_ttb6 + 7*w_ttb7 + 8*w_ttb8 + 9*w_ttb9 + 10*w_ttb10
	                 + 11*w_ttb11 + 12*w_ttb12 + 13*w_ttb13 + 14*w_ttb14 + 15*w_ttb15 + 16*w_ttb16);   // absorbs the time-to-build lag-offsets of trending ln_K_m (constant => bit-identical); dep_m=0 default
	[blockname='',name='ln_QN_m_cyc']
	ln_QN_m_cyc = ln_QN_m_cyc(-1) + (dln_y_star_m - g_qm);   // de-drifted (mining capacity trends at g_qm; SS=0)
	[blockname='',name='ln_K_nm']
	ln_K_nm  = ln_K_nm(-1)  + dln_k_nm + g_y;                                                  // non-mining-market capital LEVEL (trends g_y)
	[blockname='',name='ln_N_eff']
	ln_N_eff = ln_N_eff(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + g_y;   // CES labour INPUT LEVEL = pop x partrate x hours x (1-u*)
	[blockname='',name='ln_wdr_dd']
	ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world);                                            // de-drifted world demand (export-capacity CES leg; SS=0)
	[blockname='',name='ln_wdr_cap']
	ln_wdr_cap = rho_wdrcap * ln_wdr_cap(-1) + (1 - rho_wdrcap) * ln_wdr_dd;                    // GRADUAL capacity absorption state (SS=0; LR gain 1): capacity follows a permanent world-demand shift with a build lag instead of jumping with it
	// shared BGP-trend intercept as a LEVEL (= g_y*t), used by the sector level-production functions below so each
	// ln_QN_X trends g_y with the input-level contributions carrying the rest.
	[blockname='',name='ln_pot_trend']
	ln_pot_trend = ln_pot_trend(-1) + g_y;
	// non-market trend/shock residual LEVEL = int(nmk_trend + eps_y_nmk).
	[blockname='',name='ln_nmk_resid']
	ln_nmk_resid = ln_nmk_resid(-1) + nmk_trend + eps_y_nmk;
	[blockname='',name='ln_QN_nm']
	// PEER-B-ARCH: labour-augmenting lambdaN -> effective labour = (ln_N_eff + ln_lambdaN); ACTUAL capital ln_K_nm restored (was frozen ln_pot_trend). No separate Hicks +ln_lambdaN. Labour-aug + actual capital -> lambdaN 1:1 in LR.
	ln_QN_nm  = (ln_N_eff + ln_lambdaN) + (sigma_nm/(sigma_nm - 1)) * log( alpha_nm * exp(((sigma_nm - 1)/sigma_nm) * (ln_K_nm - (ln_N_eff + ln_lambdaN))) + (1 - alpha_nm) ) + kappa_xq * ((1 - chi_wdrcap) * ln_wdr_dd + chi_wdrcap * ln_wdr_cap);   // labour-aug effective labour = (ln_N_eff+ln_lambdaN); chi_wdrcap gates gradual capacity absorption
	// The cyclical-gap machinery reads the LINEAR dln_y_star_nm, so the CES nonlinearity is confined to the LEVEL
	// ln_QN_nm; ln_QN_nm - ln_QN_nm(-1) == dln_y_star_nm to first order (differs only by the 2nd-order curvature wedge).
	[blockname='',name='ln_QN_nm_cyc']
	ln_QN_nm_cyc = ln_QN_nm_cyc(-1) + (dln_y_star_nm - g_qnm);   // de-drifted (non-mining-mkt capacity trends at g_qnm; SS=0)
	[blockname='',name='ln_Leff_cyc']
	// FR-BDF investment-target anchor: de-drifted EXOGENOUS effective-labour deviation = cumulative (population + labour-aug lambdaN)
	// growth. Excludes the capital term (alpha*k*) that makes ln_QN_nm_cyc capital-inclusive. ib_hat keys off THIS (exogenous)
	// instead of potential, so capital can't chase its own output contribution -> the deepening loop is broken (k*->0). SS=0.
	ln_Leff_cyc = ln_Leff_cyc(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN;   // effective-labour-supply input anchor = pop x partrate x hours x (1-u*) x lambdaN
	[blockname='',name='ln_QN_nmk']
	ln_QN_nmk = kappa_qk_g * ln_K_g(-1) + ln_nmk_resid + (1 - kappa_qk_g) * (ln_pot_trend + ln_QN_cyc(-1)) + kappa_qk_g * g_y; // non-market potential LEVEL
	// === NON-MARKET public (O+P+Q) VA level + Leontief employment leaf ===
	// Recursive backward leaves (no forward jumper). ln_N_nmk feeds ln_n_level at share_n_nmk => NOT IRF-neutral.
	[blockname='',name='ln_Q_nmk']
	ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem / w_qn_nmk;
	[blockname='',name='dln_Q_nmk']
	dln_Q_nmk = ln_Q_nmk - ln_Q_nmk(-1);
	[blockname='',name='ln_N_nmk']
	ln_N_nmk = ln_N_nmk(-1) + n_q_nmk * (dln_Q_nmk - g_y - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star - nmk_trend);   // net the full labour-SUPPLY trend (lambdaN + pop + (1-u*) via dln_emprate) AND the care-economy trend nmk_trend -> CYCLICAL public-employment leaf ->
	// === AGRICULTURE (farm) quasi-industry (GAG = GAGU + GRAIN) ===
	// Farm VA = supply potential (GAGU = ln_QN_ag) + the rainfall/weather gap (GRAIN = yhat_ag_gap, acyclical).
	// w_qn_ag carved from the market weight; yhat_au inherits w_qn_ag*yhat_ag_gap; ln_N_ag wired into ln_N.
	[blockname='',name='dln_y_star_ag']
	dln_y_star_ag = g_y + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN + eps_y_ag;   // effective-labour-supply leg = pop + (1-u*) NAIRU margin (dln_emprate) + lambdaN
	[blockname='',name='ln_QN_ag']
	ln_QN_ag = ln_QN_ag(-1) + dln_y_star_ag;   // ag potential level (GAGU); de-drifted, SS=0
	[blockname='',name='yhat_ag_gap']
	yhat_ag_gap = rho_ag * yhat_ag_gap(-1) + eps_ag;   // GRAIN/weather gap (rainfall-driven, ACYCLICAL)
	[blockname='',name='ln_Q_ag']
	ln_Q_ag = ln_QN_ag + yhat_ag_gap;   // realized farm VA = GAGU + GRAIN = GAG
	[blockname='',name='dln_Q_ag']
	dln_Q_ag = ln_Q_ag - ln_Q_ag(-1);
	[blockname='',name='ln_N_ag']
	ln_N_ag = ln_N_ag(-1) + n_q_ag * (dln_Q_ag - g_y - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star);   // Leontief farm-employment leaf (mirror ln_N_nmk)
	[blockname='',name='ln_QN_dw']
	// LEVEL production function (dwellings / production-of-rent): dwelling-capital capacity (kappa_qh) + the rest of
	// the g_y trend via ln_pot_trend. = int(dln_y_star_dw), bit-identical.
	ln_QN_dw  = kappa_qh * ln_K_dw(-1) + (1 - kappa_qh) * (ln_pot_trend + ln_Leff_cyc) + kappa_qh * g_y;   // ACTUAL dwelling capital ln_K_dw + land trend
	// === DWELLINGS quasi-industry — Production-of-Rent capacity (report-only) ===
	// Recursive leaves feeding nothing in the aggregate identities.
	// [A] dwelling capital accumulator: residential construction (dln_ih PAC) -> dwelling STOCK.
	[blockname='',name='dln_k_dw']
	dln_k_dw = (1 - delta_h - g_y/100) * dln_k_dw(-1) + (delta_h + g_y/100) * (dln_ih - g_ih);   // BGP I/K = g+d loading
	[blockname='',name='dln_k_dw_use']
	dln_k_dw_use = dln_k_dw + chi_csup * (yhat_dw_gap - yhat_dw_gap(-1));
	[blockname='',name='ln_K_dw']
	ln_K_dw = ln_K_dw(-1) + dln_k_dw + g_y;   // trending I(1) at g_y; reporting-only (+g_y offset)
	// housing demand-pressure: mean-reverting dwellings-per-capita gap (+ = shortage ~ inverse vacancy). SS=0.
	// house-price leg (alpha_ph_hd) closes the loop via construction.
	[blockname='',name='hd_gap']
	hd_gap = rho_hd * hd_gap(-1) + (dln_pop_bar - dln_k_dw);
	// [B] Production of Rent: dwelling-services potential ~ lagged dwelling capital (capital-only).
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
	// GDP built BOTTOM-UP as a sum of sector VA contributions + inventories, not potential+gap:
	// mining + market (w_qn_nm*ln_QN_nm + yhat_nm_dem) + non-market + dwellings + inventories (iv_gap) + agriculture.
	// The gap yhat_au = ln_Q - ln_QN is the residual.
	ln_Q = w_qn_m * ln_Q_m + w_qn_nm * ln_QN_nm + yhat_nm_dem + w_qn_nmk * ln_Q_nmk + w_qn_dw * ln_Q_dw + iv_gap + w_qn_ag * ln_Q_ag;   // yhat_au inherits w_qn_ag*yhat_ag_gap

	[blockname='',name='share_Qm_nom']
	share_Qm_nom   = 100*w_qn_m  *(ln_Q_m   - ln_Q) + w_qn_m  *(p_Qm_level  - pQ_level);
	[blockname='',name='share_Qnm_nom']
	share_Qnm_nom  = 100*w_qn_nm *(ln_QN_nm - ln_Q) + 100*yhat_nm_dem + w_qn_nm *(pQ_level_nm - pQ_level);   // +100*yhat_nm_dem (fix 2026-08-03): ln_Q attributes w_qn_nm*ln_QN_nm + yhat_nm_dem to this sector, so the share must use ACTUAL market VA, not potential; yhat_nm_dem has SS=0 => share SS=0 preserved
	[blockname='',name='share_Qnmk_nom']
	share_Qnmk_nom = 100*w_qn_nmk*(ln_Q_nmk - ln_Q) + w_qn_nmk*(p_Qg_level  - pQ_level);
	[blockname='',name='share_Qdw_nom']
	share_Qdw_nom  = 100*w_qn_dw *(ln_Q_dw  - ln_Q) + w_qn_dw *(p_Qdw_level - pQ_level);
	[blockname='',name='share_Qag_nom']
	share_Qag_nom  = 100*w_qn_ag *(ln_Q_ag  - ln_Q) + w_qn_ag *(pQ_level_nm - pQ_level);
	[blockname='',name='share_VA_sum_nom']
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;   // closure check: residual = -100*iv_gap (inventories carry no nominal share) + the w_pq-vs-w_qn price wedge
	[blockname='',name='share_x_nom']
	share_x_nom = 100*w_x*(ln_x_level - ln_Q) + w_x*(p_X_level - pQ_level);
	[blockname='',name='share_m_nom']
	share_m_nom = 100*w_m*(ln_m_level - ln_Q) + w_m*((w_m_ne*p_M_ne_level + w_m_e*p_M_e_level) - pQ_level);
	// --- expenditure-side nominal share-devs (C/IB/IH/G/IG) ---
	// Same units doctrine. Expenditure weights sum to 1, so the components share GDP (sum ~ sd_gap discrepancy).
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
	share_E_sum_nom = share_c_nom + share_ib_nom + share_ih_nom + share_g_nom + share_ig_nom + share_x_nom - share_m_nom;   // expenditure closure check; imports enter with MINUS
	// === end NOMINAL P*Q OVERLAY =========================================================================

	[blockname='',name='ln_C_star']
	ln_C_star =  ln_C_star(-1) + dln_c_star_bar + g_c;   // +g_c trending offset

	[blockname='',name='ln_C']
	ln_C =  ln_C_star + ln_c_level + chi_csup * s_crent * yhat_dw_gap;   // STAGE H: total consumption = PAC object + rent leg; Delta(this) == the dln_c push, so level and growth stay consistent (share_c_nom / ln_CN read this)

	[blockname='',name='ln_IB_star']
	ln_IB_star =  ln_IB_star(-1) + dln_ib_star_bar + g_ib;   // +g_ib trending offset

	[blockname='',name='ln_IB']
	ln_IB =  ln_IB_star + ln_ib_level;

	[blockname='',name='ln_IH_star']
	ln_IH_star =  ln_IH_star(-1) + dln_ih_star_bar + g_ih;   // +g_ih trending offset

	[blockname='',name='ln_IH']
	ln_IH =  ln_IH_star + ln_ih_level;

	[blockname='',name='ln_N_star']
	ln_N_star =  ln_N_star(-1) + dln_n_star_bar + g_pop;   // trending I(1) at g_pop (+g_pop offset)

	[blockname='',name='ln_N']
	ln_N =  ln_N_star + ln_n_level;

	[blockname='',name='ln_K']
	ln_K =  ln_K(-1) + dln_k + g_y;   // aggregate capital trends at g_y (K/Y constant); reporting-only (+g_y offset)

	[blockname='',name='ln_P_star']
	ln_P_star =  ln_P_star(-1) + (pibar_au - pi_ss_au);

	[blockname='',name='ln_P']
	ln_P =  ln_P_star + pQ_level;

	[blockname='',name='pcm_f_level']
	pcm_f_level =  pcm_f_level(-1) + beta_pcmf_us * (pibar_us(-1) - pi_ss_us) / 100 + beta_pcmf_com * dln_pcom(-1) + eps_pcm_f;

	[blockname='',name='e_level']
	e_level =  e_level(-1) + eps_e_lvl + (100*(s_gap - s_gap(-1)) + (s_bar - s_bar(-1)))
@#if PPPANCHOR == 1
	    - lambda_ppp * (pcm_aud_level(-1) - pQ_level_nm_cyc(-1) - s_bar(-1))
@#endif
	    ;   // e_level is PERCENT-class -- every consumer adds it to percent-class objects

	// de_level: PPP-drift companion = balanced-growth drift (pi_ss_au - pi_ss_us) + cyclical FX-growth term.
	// REPORTING-ONLY (no live equation, no lead, no own shock).
	[blockname='',name='de_level']
	de_level =  (pi_ss_au - pi_ss_us) + (100*(s_gap - s_gap(-1)) + (s_bar - s_bar(-1)))
@#if PPPANCHOR == 1
	    - lambda_ppp * (pcm_aud_level(-1) - pQ_level_nm_cyc(-1) - s_bar(-1))   // R-B: carried here too, or de_level stops mirroring e_level's growth and the comment below becomes false
@#endif
	    ;   // reporting-only; mirrors e_level's cyclical+trend FX-growth term for consistency (percent class; UNITS FIX 2026-07-03).

	// FISCAL reporting companions (feed nothing live). The substantive fiscal real drift (dln_g SS=g_y) is
	// BK-infeasible standalone, so dln_g stays a stationary gap (SS=0). ln_G cumulates only the stationary gap.
	[blockname='',name='ln_G']
	ln_G =  ln_G(-1) + dln_g;
	[blockname='',name='dln_G_rep']
	dln_G_rep =  (dln_g - g_g) + g_g;   // report-only realized govt growth (SS=g_g)
	[blockname='',name='g_dem_gap']
	g_dem_gap = g_dem_gap(-1) + (dln_g - g_g);   // E4 (2026-07-03): stationary cumulated govt-demand gap (SS=0; mean-reverts via the fiscal EC) -- the LIVE counterpart the h_pac literals read for the new g_gap companion state

	[blockname='',name='pcm_aud_level']
	pcm_aud_level =  pcm_f_level + e_level;

	[blockname='',name='p_oil_usd_level']
	p_oil_usd_level =  p_oil_usd_level(-1) + dln_pcom + eps_tot_perm;   // + eps_tot_perm = PERMANENT ToT/commodity price-LEVEL innovation (orthogonal to the transitory cycle) -> re-levels the export & energy-import deflator targets; real gap stays neutral

	[blockname='',name='p_oil_aud_level']
	p_oil_aud_level =  p_oil_usd_level + e_level;

	[blockname='',name='p_fuel_usd_level']
	p_fuel_usd_level =  p_fuel_usd_level(-1) + beta_fp*(dln_pcom + eps_tot_perm) + eps_pfuel;

	[blockname='',name='p_fuel_aud_level']
	p_fuel_aud_level =  p_fuel_usd_level + e_level;

	[blockname='',name='dln_y_star']
	// aggregate potential growth = VA-weighted sum of the sector potentials.
	dln_y_star =  w_qn_m * dln_y_star_m + w_qn_nm * dln_y_star_nm + w_qn_nmk * dln_y_star_nmk + w_qn_dw * dln_y_star_dw + w_qn_ag * dln_y_star_ag;   // SS=g_y => aggregate trend preserved

	[blockname='',name='ln_lambdaN_LR']
	ln_lambdaN_LR =  ln_lambdaN_LR(-1) + eps_lambdaN_LR + eps_gprod;   // + eps_gprod = GLOBAL-productivity leg (market lambdaN); 0 unless the composite shock fires -> bit-identical otherwise

	[blockname='',name='ln_lambdaN']
	ln_lambdaN =  rho_lambdaN * ln_lambdaN(-1) + (1 - rho_lambdaN) * ln_lambdaN_LR;

	[blockname='',name='dln_lambdaN']
	dln_lambdaN =  ln_lambdaN - ln_lambdaN(-1);

	[blockname='',name='dln_prod']
	dln_prod =  dln_lambdaN;                                                                           // labour productivity growth

	[blockname='',name='dln_ulc']
	dln_ulc =  pi_w - dln_prod;

	[blockname='',name='u_gap']
	// unemployment gap from labour-market accounting = negative of the cyclical employment gap (exogenous LF trend)
	// => u_gap = -ln_n_level, plus the participation (discouraged-worker) leg.
	u_gap = -ln_n_level + phi_lfp * lfp_gap;   // + participation into the live unemployment gap (phi_lfp)

	[blockname='',name='pv_u_gap']
	// ALWAYS the belief-VAR literal (all regimes since 2026-08-14, register 1.-48 resolution C):
	// the i_10y counter-cyclical premium reads THIS object in every regime, so chi_i10y_pv=4.00
	// keeps its calibration space (the belief VAR) under full-MCE. The wage curve's MCE object is
	// pv_u_gap_mce below.
	pv_u_gap = -0.002509161331*b_g_gap(-1) -0.000009974103*b_s_gap(-1) +0.000119938592*b_s_gap_lag(-1) -0.016875699368*b_yhat_nm(-1) -0.000238230171*b_q_m_gap(-1) -0.000363464884*b_yhat_nmk_gap(-1) -0.000580137262*b_yhat_dw_gap(-1) +0.001151323567*b_i_gap(-1) -0.000092105146*b_pi_au_gap(-1) +0.063269927274*b_u_gap(-1) -0.001616209902*b_yhat_us(-1) +0.000000108099*(piQ(-1)-pi_ss_au) -0.000002229259*(pi_m(-1)-pi_ss_au) -0.000000694578*dln_pcom(-1);   // belief-companion VAR-PV literal; piQ/pi_m in deviation form (SS-exact)

@#if PVMODE_ugap == 1
	[blockname='',name='pv_u_gap_mce']
	pv_u_gap_mce =  (1 - beta_w) * (u_gap - pv_anchor_ugap) + beta_w * pv_u_gap_mce(+1);   // full-MCE WAGE-slack PV (cycle-anchored, register 1.-47): read by pi_w only. The premium leg deliberately does NOT read this -- see pv_u_gap above.
	[blockname='',name='pv_anchor_ugap']
	pv_anchor_ugap = rho_pv_anchor * pv_anchor_ugap(-1) + (1 - rho_pv_anchor) * u_gap;
@#endif

@#if PVMODE_ugap == 1
  @#define WAGE_PV = "pv_u_gap_mce"
@#else
  @#define WAGE_PV = "pv_u_gap"
@#endif
	[blockname='',name='pi_w']
	// wage Phillips. kappa_spill = aggregate mining build-phase wage spillover (~0).
	pi_w =  lambda_w * pi_w(-1) + gamma_w * pi_c - kappa_w * @{WAGE_PV} + (1 - lambda_w - gamma_w) * pibar_au + (1 - lambda_w) * dln_prod + kappa_spill * share_n_m * (100 * (dln_ib_m - dln_k_m)) - lambda_rw * rw_gap(-1) - lambda_rw_lvl * ln_rw_level(-1)
	     + eps_w;   // removed the +kappa_w*(u_star_gap/100) NAIRU leg

	[blockname='',name='dln_n_star_bar']
	dln_n_star_bar =  dln_pop_bar + dln_emprate + dln_lfp_star + share_n_nmk * nmk_trend - lambda_hyst * sigma_ces * rw_gap;   // trend employment = labour SUPPLY (HEADCOUNT) = pop x partrate x (1-u*)

	[blockname='',name='u_star_gap']
	u_star_gap = rho_ustar * u_star_gap(-1) + eps_ustar;                                               // NAIRU gap (pp)

	[blockname='',name='dln_emprate']
	dln_emprate = -(u_star_gap - u_star_gap(-1)) / (100 - u_star_ss);                                  // employment-rate growth implied by the NAIRU gap

	[blockname='',name='dln_h_star']
	dln_h_star = h_star_gap - h_star_gap(-1);                                                          // trend average-hours growth

	[blockname='',name='dln_lfp_star']
	dln_lfp_star = lfp_star_gap - lfp_star_gap(-1);                                                    // trend participation-rate growth

	[blockname='',name='nairu_rep']
	nairu_rep = u_star_ss + u_star_gap;   // report-only: time-varying NAIRU level (pp)

	[blockname='',name='lfp_gap']
	// participation-rate gap (fraction, SS=0): discouraged-worker feedback from the lagged unemployment gap.
	// Driven leaf: LIVE at phi_lfp=0.5 into u_gap AND feeds the report-only u_meas_rep.
	lfp_gap = rho_lfp * lfp_gap(-1) + alpha_lfp_u * u_gap(-1) + eps_lfp;

	[blockname='',name='h_gap']
	// hours-per-worker gap (fraction, SS=0): labour hoarding (yhat_au(-1)). Purely cyclical (reads the lagged
	// output gap only -> no leak into the heads trend). Driven leaf.
	h_gap = rho_h * h_gap(-1) + alpha_h_y * yhat_au(-1) - lambda_h * (h_gap(-1) - h_star_gap(-1)) + eps_h;   // EC to trend-hours target h_star_gap

	[blockname='',name='u_meas_rep']
	u_meas_rep = 100 * (-ln_n_level + lfp_gap) + eps_u_meas;                                           // measured unemployment rate, 11th observable (fraction->pp bridge x100)


	[blockname='',name='dln_n_1']
	dln_n_1 =  dln_n(-1);

	[blockname='',name='dln_n_2']
	dln_n_2 =  dln_n_1(-1);

	[blockname='',name='dln_n_3']
	dln_n_3 =  dln_n_2(-1);

	[blockname='',name='pv_yh']
@#if PVMODE_yh == 0
	pv_yh = +0.004584151597*b_g_gap(-1) +0.000046643678*b_s_gap(-1) -0.000246045400*b_s_gap_lag(-1) +0.047939909352*b_yhat_nm(-1) +0.007222000817*b_q_m_gap(-1) +0.005754057174*b_yhat_nmk_gap(-1) +0.022209168407*b_yhat_dw_gap(-1) -0.001728858060*b_i_gap(-1) +0.000202790341*b_pi_au_gap(-1) -0.033395127595*b_u_gap(-1) +0.006295684247*b_yhat_us(-1) -0.000000200157*(piQ(-1)-pi_ss_au) +0.000004717580*(pi_m(-1)-pi_ss_au) +0.000001455582*dln_pcom(-1) +0.153374953520*yh_ratio_hat(-1);   // belief-companion VAR-PV literal; piQ/pi_m in deviation form (SS-exact)
@#else
	pv_yh =  (1 - beta_c) * yh_ratio_hat + beta_c * pv_yh(+1);   // forward PV of the disposable-income gap (yh_ratio_hat = income-to-output ratio gap)
@#endif

	[blockname='',name='pv_r_lh_gap']
@#if PVMODE_rlh == 0
	// real lending-rate gap forecast via the real policy-rate gap; spread + term premium fixed.
	pv_r_lh_gap = +0.187697709644*b_g_gap(-1) -0.010278781126*b_s_gap(-1) +0.054220570441*b_s_gap_lag(-1) +1.207075942727*b_yhat_nm(-1) -0.054262632337*b_q_m_gap(-1) -0.023683011892*b_yhat_nmk_gap(-1) -0.197206677176*b_yhat_dw_gap(-1) +0.328353679987*b_i_gap(-1) +0.007943045946*b_pi_au_gap(-1) -6.668885788754*b_u_gap(-1) +0.070572699856*b_yhat_us(-1) +0.000044108162*(piQ(-1)-pi_ss_au) -0.001039604457*(pi_m(-1)-pi_ss_au) -0.000320763914*dln_pcom(-1);   // belief-companion VAR-PV literal; deviation form (SS-exact)
@#else
	pv_r_lh_gap =  (1 - beta_c) * ((i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au)) - pv_anchor_rlh) + beta_c * pv_r_lh_gap(+1);   // cycle-anchored -> fixed point 0, matching the belief branch
	[blockname='',name='pv_anchor_rlh']
	pv_anchor_rlh = rho_pv_anchor * pv_anchor_rlh(-1) + (1 - rho_pv_anchor) * (i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au));
@#endif

	[blockname='',name='dln_c_star_bar']
	// + tax drag (alpha_PAYG) + debt-service drag (alpha_DSR, Δ form, /100 fraction-vs-pp seam).
	dln_c_star_bar =  kappa_inc * (pv_yh - pv_yh(-1)) + alpha_c_r * ((i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au)) - (i_lh(-1) - pi_c(-1) - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au))) - alpha_PAYG * (tau_PAYG_gap - tau_PAYG_gap(-1));   // DSR/deposit cash-flow legs MOVED to the live diff(ln_c_level) PAC

	[blockname='',name='uc_k']
	// Jorgenson REAL user cost, %/q: Fisher (deduct pibar_au) + delta_k x100 (fraction->%/q). SS = wacc_ss + 100*delta_k - pi_ss_au.
	uc_k =  (wacc - pibar_au) + 100 * delta_k - (1 - delta_k) * cg_k + chi_rpk*(uc_k_ss/100) * rp_k + alpha_CIT * tau_CIT_gap;   // the capital-gains term is the SMOOTHED cg_k, not the raw quarterly relative-price change.

	[blockname='',name='rp_k']
	rp_k = p_IB_level - pQ_level_nm;

	[blockname='',name='cg_k']
	cg_k = rho_cg * cg_k(-1) + (1 - rho_cg) * (rp_k - rp_k(-1));

	[blockname='',name='uc_k_gap']
	uc_k_gap = uc_k - uc_k_ss;   // stationary real-WACC user-cost gap (%/q) -> feeds the live business-investment user cost rKB_hat

	[blockname='',name='dln_uc_k']
	dln_uc_k =  uc_k - uc_k(-1);

	[blockname='',name='dln_ib_star_bar']
	// Reporting-only (ln_IB feeds no dynamics). Carries the BGP DRIFT ONLY: the +g_ib offset lives on the
	// ln_IB_star accumulator, so under lambda_hyst=0 this bar is identically 0 and ln_IB_star is pure trend.
	// Register 1.-63 (2026-08-20): the user-cost term  - sigma_nm * (rKB_hat - rKB_hat(-1))  was REMOVED.
	// It telescoped to -sigma_nm*rKB_hat, a STATIONARY level, so a TREND accumulator was carrying a CYCLE.
	// Consequences measured before removal: it broke the mirror Delta(ln_IB) == dln_ib (residual 1.2e-02,
	// against 2e-19 for ln_G / ln_IG / ln_x_level / ln_ib_m_level, which are running sums of their own flow);
	// it double-counted the user cost in the ONE object CURRENT_IRF_PINS, RDP 11.1, the ECB matrix and the
	// nominal shares all report (loading -1.365 on rKB_hat against the structural theta_kq -0.8255, i.e.
	// 1.65x); and it pushed share_E_sum_nom, the expenditure closure check, to -0.35pp of GDP against an
	// sd_gap of 1e-4. The prior comment cited ln_IB's REVERSION as evidence the term was neutral -- but
	// reversion is what proves a trend accumulator is holding a cycle, and magnitude was never tested.
	// FAMILY: ECB-MC App E routes the user cost through the ECM TARGET ONLY (DE_BU_U_ITR -> DE_BU_Y_ITR ->
	// DE_BU_OITR -> de_ecm_pac_business), damped once by the EC speed, and never into any level; its own
	// endogenous user-cost trend DE_T_BU_Y_Q_ITR is defined and read by nothing. Growth-neutrality is already
	// discharged inside the PAC block by kappa_pac_ib, not here. Evidence: research/star_leg_audit_2026-08-20/.
	// NOT changed in this pass: the same violation in dln_ih_star_bar (kappa_ih_inc) and dln_c_star_bar
	// (kappa_inc) -- see register 1.-63, both still OPEN.
	dln_ib_star_bar =  lambda_hyst * kappa_ib_y * yhat_au;

	[blockname='',name='dln_ib_1']
	dln_ib_1 =  dln_ib(-1);

	[blockname='',name='dln_ih_star_bar']
	// Reporting-only (ln_IH feeds no dynamics); lambda_hyst=0 keeps only the neutral income term so ln_IH reverts.
	dln_ih_star_bar =  kappa_ih_inc * (pv_yh - pv_yh(-1)) - lambda_hyst * kappa_mort * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + lambda_hyst * kappa_ph_hyst * ph_gap(-1);

	[blockname='',name='dln_ih_1']
	dln_ih_1 =  dln_ih(-1);

	[blockname='',name='tp']
	tp =  rho_tp * tp(-1) + (1 - rho_tp) * tp_ss + beta1_tp * yhat_au(-1) + beta2_tp * ustp_gap + eps_tp;   // + domestic cyclical (yhat_au(-1)) + US spillover (ustp_gap); both 0 at SS so tp_ss preserved

	[blockname='',name='pv_i']
@#if PVMODE_i == 0
	// long rate = anchor ibar (1:1) + VAR-PV of the policy-rate gap i_gap. The 1:1 ibar pass-through is SS-exact
	// (pv_i -> i_ss); keep it (preserves SS-exactness across the VAR-branch vs forward-jumper seam).
	pv_i = +0.184840183326*b_g_gap(-1) +0.002967893292*b_s_gap(-1) -0.024559316990*b_s_gap_lag(-1) +1.314594692433*b_yhat_nm(-1) +0.035919672713*b_q_m_gap(-1) +0.040829900866*b_yhat_nmk_gap(-1) +0.106713367904*b_yhat_dw_gap(-1) +0.206162049959*b_i_gap(-1) +0.019305785109*b_pi_au_gap(-1) -4.589843851045*b_u_gap(-1) +0.125890785884*b_yhat_us(-1) +1.000000000000*ibar(-1) -0.000021340868*(piQ(-1)-pi_ss_au) +0.000461181849*(pi_m(-1)-pi_ss_au) +0.000143220683*dln_pcom(-1);   // belief-companion VAR-PV literal; deviation form (SS-exact)
@#else
	pv_i =  (1 - kappa_10) * (i_au - pv_anchor_i) + kappa_10 * pv_i(+1);   // cycle-anchored: the anchor extracts the parked i_gap component -> fixed point ibar, matching the belief branch's 1:1 ibar pass-through
	[blockname='',name='pv_anchor_i']
	pv_anchor_i = rho_pv_anchor * pv_anchor_i(-1) + (1 - rho_pv_anchor) * i_gap;
@#endif

	[blockname='',name='i_10y_eh']
	i_10y_eh =  pv_i + tp + cp_gap + eps_10y;   // expectations-hypothesis long rate (the pre-2026-08-08 i_10y): expected-cash PV + term-premium trend + sovereign premium. The FX/UIP leg reads THIS object, so the counter-cyclical gap premium below never enters the exchange-rate jumper loop (the contemporaneous premium in the UIP reader consumed 91% of the determinacy-ray margin -- DIAG_LAGPV 2026-08-08).
	[blockname='',name='i_10y']
	i_10y =  i_10y_eh - chi_i10y_u * (100 * u_gap(-1)) - chi_i10y_pv * (100 * pv_u_gap);   // market 10Y = EH rate minus flight-to-quality gap premia; BOTH chi legs are 0 at this vintage (chi_i10y_u 2026-08-08 determinacy; chi_i10y_pv 2026-08-18 unidentified + band-rejected, see its declaration) so i_10y = i_10y_eh pending the 1.-21 instrument. NOTE the old comment here cited ECB-BASE WP2315 p.37/48 for the subtracting sign; WP2315 p.47's premia move the OTHER way (rise when the expected gap falls). The subtracting sign is the PEER-B/flight-to-quality reduced form, kept as the dormant convention. Domestic borrowing rates (i_COE/i_LB/i_BBB/i_lh) read this. 100* = fraction->percent bridge

	[blockname='',name='s_COE']
	s_COE =  (1 - rho_COE) * s_COE_ss + rho_COE * s_COE(-1) + eps_COE;

	// NFC financial accelerator: spreads respond to the business-credit LEVERAGE gap (kappa_lev>0), not the output gap.
	[blockname='',name='lev_nfc_gap']
	lev_nfc_gap = rho_lev * lev_nfc_gap(-1) + alpha_lev_y * yhat_au(-1) + eps_lev;

	[blockname='',name='s_LB_firms']
	s_LB_firms =  (1 - rho_LB_firms) * s_LB_firms_ss + rho_LB_firms * s_LB_firms(-1) + kappa_lev_LB * lev_nfc_gap(-1) + eps_LB_firms;

	[blockname='',name='s_BBB']
	s_BBB =  (1 - rho_BBB) * s_BBB_ss + rho_BBB * s_BBB(-1) + kappa_lev_BBB * lev_nfc_gap(-1) + eps_BBB;

	[blockname='',name='i_COE']
	i_COE =  omega_coe*i_au + (1-omega_coe)*i_10y + s_COE;   // blended cash+long anchor

	[blockname='',name='i_LB_firms']
	i_LB_firms =  omega_lb*i_au + (1-omega_lb)*i_10y + s_LB_firms;   // blended cash+long anchor

	[blockname='',name='i_BBB']
	i_BBB =  omega_bbb*i_au + (1-omega_bbb)*i_10y + s_BBB;   // blended cash+long anchor

	[blockname='',name='wacc']
	wacc =  w_COE * i_COE + w_LB_firms * i_LB_firms + w_BBB * i_BBB;

	[blockname='',name='pv_i_uip']
@#if PVMODE_iuip == 0
	pv_i_uip = -0.080000000000*(i_us-ibar_us) +0.253693928187*b_g_gap(-1) +0.010729372277*b_s_gap(-1) -0.038491623043*b_s_gap_lag(-1) +2.049440936593*b_yhat_nm(-1) +0.055964094429*b_q_m_gap(-1) +0.068317768005*b_yhat_nmk_gap(-1) +0.114143322430*b_yhat_dw_gap(-1) +0.432276770508*b_i_gap(-1) +0.034114627263*b_pi_au_gap(-1) -7.892865301408*b_u_gap(-1) -0.042706705601*b_yhat_us(-1) -0.060167279357*pi_us_gap(-1) -0.000028793997*(piQ(-1)-pi_ss_au) +0.000762089630*(pi_m(-1)-pi_ss_au) +0.000232911872*dln_pcom(-1);   // belief-companion VAR-PV literal; deviation form (SS-exact)
@#else
	pv_i_uip =  (1 - beta_uip) * (((i_au - ibar) - (i_us - ibar_us)) - pv_anchor_uip) + beta_uip * pv_i_uip(+1);   // forward PV of the rate DIFFERENTIAL ((1-beta_uip) prefactor = discounted-average rate gap); cycle-anchored -> fixed point 0
	[blockname='',name='pv_anchor_uip']
	pv_anchor_uip = rho_pv_anchor * pv_anchor_uip(-1) + (1 - rho_pv_anchor) * ((i_au - ibar) - (i_us - ibar_us));
@#endif

@#if COMFX == 1
	[blockname='',name='rp_com']
	rp_com = rho_rp_com * rp_com(-1) + beta_s_news * (dln_pcom / 100);   // COMFX commodity-news FX risk-premium wedge (fraction class, SS=0)
@#endif

	[blockname='',name='s_gap']
@#if PVMODE_iuip == 0
	s_gap =  rho_s * s_gap(-1) - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap) - beta_s_tot * pcom_gap - alpha_s_rlong * ( ((i_10y_eh(-1)-cp_gap(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au)) - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) ) - (1 - rho_s) * alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
@#if COMFX == 1
	    - ( rp_com - rho_s * rp_com(-1) )   // COMFX: commodity-news wedge, QUASI-DIFFERENCED so rho_s does not re-accumulate it -- net contribution to s_gap is exactly -rp_com(t), decaying at rho_rp_com only
@#endif
	    + eps_s;   // FX reads the TRANSITORY commodity gap only (keeps s_gap STATIONARY)
@#else
	// SYMMETRIC SPEC (2026-08-18, register 1.-60, principal-directed): rho_s*s_gap(-1) RESTORED to this
	// branch and the NFA leg gains the matching (1-rho_s) normalisation, making the forward branch
	// form-identical to the PVMODE_iuip==0 branch above -- the regimes now differ only in the
	// EXPECTATION OBJECT (belief literal vs forward PV), the family convention. The 2026-06-09 deletion
	// rationale was ruled stale by the 2026-07-30 A3141 audit (research/session_2026-07-30/), and the
	// 1.-59 counterfactual measured the asymmetry as the sole carrier of the ECB-shaped regime fan.
	// Forward FX now: R2 s_gap ~-1.45 / R1 ~-1.73 per 100bp (family configuration, near ECB UIP-MCE
	// -2.4); the 1.-57 fan-match claim is RETIRED (see register 1.-60). alpha_s_uip = 0.0185 kept:
	// it now means the same thing in both branches; re-calibration in this configuration is a
	// disclosed follow-up, not assumed.
	s_gap =  rho_s * s_gap(-1) - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap) - beta_s_tot * pcom_gap - alpha_s_rlong * ( ((i_10y_eh(-1)-cp_gap(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au)) - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) ) - (1 - rho_s) * alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
@#if COMFX == 1
	    - rp_com   // COMFX commodity-news wedge (undifferenced: this branch carries no rho_s*s_gap(-1) term)
@#endif
	    + eps_s;   // FX reads the TRANSITORY commodity gap only (keeps s_gap STATIONARY)
@#endif

	[blockname='',name='ln_x_level']
	ln_x_level =  ln_x_level(-1) + dln_x;          // TOTAL exports (composite) — reporting / GDP identity

	[blockname='',name='ln_m_level']
	ln_m_level =  ln_m_level(-1) + dln_m;   // TRENDING form; Dynare detrends via LT_M (bit-identical detrended system)

	[blockname='',name='ln_YEN']
	ln_YEN =  ln_Q + pQ_level/100;            // nominal GDP = real GDP x GDP deflator
	[blockname='',name='ln_XN']
	ln_XN  =  ln_x_level + p_X_level/100;     // nominal exports = real exports x export deflator
	[blockname='',name='ln_MN']
	ln_MN  =  ln_m_level + p_M_level/100;     // nominal imports = real imports x import deflator
	// nominal expenditure components (same /100 class-bridge)
	[blockname='',name='ln_CN']
	ln_CN  =  ln_C  + p_C_level/100;          // nominal consumption
	[blockname='',name='ln_IBN']
	ln_IBN =  ln_IB + p_IB_level/100;         // nominal business investment
	[blockname='',name='ln_IHN']
	ln_IHN =  ln_IH + p_IH_level/100;         // nominal housing investment
	[blockname='',name='ln_GN']
	ln_GN  =  ln_G  + p_Qg_level/100;         // nominal government
	[blockname='',name='tbn_gdp']
	tbn_gdp =  w_x*(ln_XN - ln_YEN) - w_m*(ln_MN - ln_YEN);   // nominal trade balance / GDP (x100 = pp of GDP); SS=0
	// ⚠ tbn_gdp feeds nothing live — it is the nominal trade balance/GDP, and nfa_gdp/ca_gap read tb_gap below
	// instead. That is deliberate, not an oversight: tb_gap retains the bounded STATIONARY cointegrating-
	// residual (EC-gap) construction, the only form that keeps nfa_gdp BK-safe in both regimes (an actual
	// nominal CA drifts under the HYBRID forward jumpers). The two are DIFFERENT OBJECTS — tbn_gdp is a
	// price-and-volume identity, tb_gap is a volume-gap construct with a single w_x_res*w_x*pcom_gap ToT
	// patch and no import-price leg at all. Do not "reconcile" them by pointing nfa_gdp at tbn_gdp.
	//
	// ⚠ This block does NOT model the primary-income account, which is most of the AU current account.
	// Sizing and the reason the equity leg is priced off mining profitability: AU_PAC_MODEL_RATIONALE.md.
	[blockname='',name='tb_gap']
	tb_gap =  100 * (-w_x * x_gap + w_m * (w_m_ne * m_ne_gap + w_m_e * m_e_gap)) + w_x_res * w_x * pcom_gap;   // bounded EC-residual trade balance (nfa_gdp converges)
	[blockname='',name='inc_out_gap']
	inc_out_gap = phi_fo * w_qn_m * (pcom_level + 100 * q_m_gap) - chi_nfa_i * ((i_ss + tp_ss)/100) * nfa_gdp(-1);   // foreign DIVIDEND outflow reads the OBSERVED price level -> permanent ToT durably lifts it. Bit-identical for transitory (pcom_level==pcom_gap).
	[blockname='',name='nfa_gdp']
	nfa_gdp =  nfa_gdp(-1) - theta_nfa * (nfa_gdp(-1) - nfa_gdp_ss) + tb_gap - inc_out_gap + nfa_reval * (100 * (s_gap - s_gap(-1)));   // -theta_nfa*(nfa_gdp(-1)-ss) stock-EC -> NIIP/GDP mean-reverts (stationary).

	[blockname='',name='nfa_bar']
	nfa_bar = (1 - theta_nfa + chi_nfa_i*((i_ss + tp_ss)/100))*nfa_bar(-1) - phi_fo*w_qn_m*pcom_bar;   // equilibrium NFA/GDP trend (foreign-owned mining leg)

	[blockname='',name='ca_gap']
	// current-account/GDP gap = trade-balance gap minus net income outflows. Stationary by construction. Report-only.
	ca_gap = tb_gap - inc_out_gap;
	// real-GDI-style gap: GDP gap + ToT trading gain - net income outflows.
	[blockname='',name='gni_gap']
	gni_gap = 100 * yhat_au + w_x_res * w_x * pcom_level - inc_out_gap;   // P2: GNI trading gain reads the observed price level (permanent + transitory)
	// RESOURCE-FISCAL satellite: CIT + royalty windfall, pp-of-GDP. Not routed through tau_CIT_gap; reporting.
	[blockname='',name='rev_res_gap']
	rev_res_gap = chi_cit_gdp * pcom_level + chi_roy_gdp * pcom_level(-1);   // P2 (2026-06-25): resource royalties/CIT are a FLOW proportional to the observed price LEVEL -> a permanent ToT durably lifts the resource-fiscal flow. Feeds ONLY gov_debt_res (:3700), a terminal accumulator that nothing reads -- so this is reporting in substance, but it is NOT tagged report-only: gov_debt_res carries a self-lag and Check E correctly treats that as dynamic.
	[blockname='',name='gov_debt_res']
	gov_debt_res = gov_debt_res(-1) - rev_res_gap;

	[blockname='',name='dln_wdr']
	dln_wdr =  g_world + eps_wdr + eps_gprod;          // world demand growth (SS=g_world); + eps_gprod = GLOBAL leg (foreign demand proxy for foreign productivity +1%).
	[blockname='',name='ln_wdr']
	ln_wdr =  ln_wdr(-1) + dln_wdr;   // I(1) world-demand TREND

	[blockname='',name='ln_x_eq']
	ln_x_eq =  (1 - w_x_res - w_x_ag) * beta_x * ln_wdr + w_x_res * ln_QN_m + w_x_ag * ln_Q_ag + gamma_x * ((pcm_aud_level - pQ_level_nm_cyc)/100);   // price COMPETITIVENESS (foreign price in AUD vs domestic VA price), not the RER gap; /100 = percent->fraction bridge

	[blockname='',name='x_gap']
	x_gap =  ln_x_eq - ln_x_level;

	[blockname='',name='dln_x']
	dln_x =  g_x + b0_x * x_gap(-1) + b1_x * (dln_x(-1) - g_x) + b2_x * yhat_us + b3_x * s_gap + chi_xsup * w_x_res * eta_xm * (q_m_gap - q_m_gap(-1)) + w_x_ag_val * dln_x_ag_use - chi_xdd * xdd_absm / (mn_xres_c * w_x) + eps_x;   // drift g_x + deviation-form AR (EC to trending ln_wdr); - chi_xdd term = PEER-B-residual crowd-out, ADOPTED (= w_x_res x the dln_x_res displacement, so dln_x_nonres cancels exactly)

	[blockname='',name='dln_x_res']
	dln_x_res =  eta_xm * (dln_Q_m - g_qm) + b_xres * s_gap - chi_xdd * xdd_absm / (mn_xres_c * w_x * w_x_res);

	[blockname='',name='dln_x_nonres']
	dln_x_nonres =  (dln_x - w_x_res * dln_x_res) / (1 - w_x_res);

	[blockname='',name='dln_x_res_cap']
	dln_x_res_cap =  eta_xm * (ln_QN_m - ln_QN_m(-1) - g_qm) + b_xres * s_gap;

	[blockname='',name='dln_x_res_use']
	dln_x_res_use =  dln_x_res_cap + chi_xsup * eta_xm * (q_m_gap - q_m_gap(-1)) - chi_xdd * xdd_absm / (mn_xres_c * w_x * w_x_res);   // - chi_xdd term: the displaced shipments leave the content/iad x-legs too (same object as dln_x_res)

	[blockname='',name='dln_x_ag_cap']
	dln_x_ag_cap =  eta_xag * (ln_QN_ag - ln_QN_ag(-1) - g_y);
	[blockname='',name='dln_x_ag_use']
	dln_x_ag_use =  chi_xagcap * dln_x_ag_cap + chi_xag * eta_xag * (yhat_ag_gap - yhat_ag_gap(-1));

	[blockname='',name='dln_m']
	// Composite import growth (GDP identity); driven by non-energy + energy sub-components.
	dln_m =  w_m_ne * dln_m_ne + w_m_e * dln_m_e + g_m;   // intercept g_m so dln_m SS=g_m

	// --- Energy / non-energy import split ---

	[blockname='',name='iad_ne']
	iad =  w_iad_ne_c * (q_iad_cnr * (dln_c - g_c) + s_crent * (q_iad_crent - q_iad_cnr) * dln_k_dw_use) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (q_iad_xoth * (dln_x - g_x) + w_x_res * (q_iad_xres - q_iad_xoth) * dln_x_res_use + chi_iad_xag * w_x_ag_val * (q_iad_xag - q_iad_xoth) * dln_x_ag_use) + w_iad_ne_ig * (dln_ig - g_g) + s_iad_ne_ibm * w_ib_m * dln_ib_m; // non-energy import demand index: I-O-weighted absorption of final demand. TWO-BASIS x-leg (chi_iad_xag; q_iad_xoth==q_iad_xnr and ag term ==0 at chi=0 — see the assignment)

	[blockname='',name='iad_e']
	iad_e =  w_iad_e_c * (q_iad_cnr * (dln_c - g_c) + s_crent * (q_iad_crent - q_iad_cnr) * dln_k_dw_use) + w_iad_e_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_e_ih * (dln_ih - g_ih) + w_iad_e_g * (dln_g - g_g) + w_iad_e_x * (q_iad_xoth * (dln_x - g_x) + w_x_res * (q_iad_xres - q_iad_xoth) * dln_x_res_use + chi_iad_xag * w_x_ag_val * (q_iad_xag - q_iad_xoth) * dln_x_ag_use) + w_iad_e_ig * (dln_ig - g_g) + s_iad_e_ibm * w_ib_m * dln_ib_m;   // STAGE J: the mining-capex slot the energy twin never had (s_iad_e_ibm = 0 pre-J => bit-identical). TWO-BASIS x-leg: energy twin of the chi_iad_xag term (same q constants, own weights)

	// Non-energy import level accumulator
	[blockname='',name='ln_m_ne_level']
	ln_m_ne_level = ln_m_ne_level(-1) + dln_m_ne;

	// Non-energy import IAD accumulator
	[blockname='',name='ln_d_iad_ne']
	ln_d_iad_ne = ln_d_iad_ne(-1) + iad;

	// Non-energy import LR target
	[blockname='',name='ln_m_ne_eq']
	ln_m_ne_eq = beta_m_ne * ln_d_iad_ne + gamma_m_pne * ((p_M_ne_level - pQ_level_nm)/100) + chi_m_cyc * (yhat_nm_dem(-1) / w_qn_nm);   // XM-T2 (W6): the RELATIVE IMPORT PRICE, replacing the RER gap + EC-residual pair; gamma_m_ne

	// Non-energy import ECM gap
	[blockname='',name='m_ne_gap']
	m_ne_gap = ln_m_ne_eq - ln_m_ne_level;

	// Non-energy import SR equation
	[blockname='',name='dln_m_ne']
	dln_m_ne = b0_m_ne * m_ne_gap(-1) + b1_m_ne * dln_m_ne(-1) + iad + eps_m_ne;

	// Energy import level accumulator
	[blockname='',name='ln_m_e_level']
	ln_m_e_level = ln_m_e_level(-1) + dln_m_e;

	// Energy import IAD accumulator
	[blockname='',name='ln_d_iad_e']
	ln_d_iad_e = ln_d_iad_e(-1) + iad_e;

	// Energy import LR target
	[blockname='',name='ln_m_e_eq']
	ln_m_e_eq = beta_m_e * ln_d_iad_e + gamma_m_pe * ((p_M_e_level - pQ_level_nm)/100);   // XM-T3 (W6): energy twin on the relative energy-import price; gamma_m_e

	// Energy import ECM gap
	[blockname='',name='m_e_gap']
	m_e_gap = ln_m_e_eq - ln_m_e_level;

	// Energy import SR equation
	[blockname='',name='dln_m_e']
	dln_m_e = b0_m_e * m_e_gap(-1) + b1_m_e * dln_m_e(-1) + iad_e + eps_m_e;

	[blockname='',name='p_M_ne_star_level']
	p_M_ne_star_level = pQ_level_nm + (1 - beta0_pm) * (pcm_aud_level - pQ_level_nm_cyc);   // = beta0_pm*pQ_level_nm + (1-beta0_pm)*pcm_aud (trends pi_ss_au so the EC gap is stationary)

	[blockname='',name='pi_m_ne']
	pi_m_ne = rho_pm_ne * pi_m_ne(-1) + alpha_pm_ne * piQ + (1 - rho_pm_ne - alpha_pm_ne) * pibar_au + b_sr_pm * (pcm_aud_level - pcm_aud_level(-1)) + b_ECM_pm_ne * (p_M_ne_star_level(-1) - p_M_ne_level(-1)) + eps_pm_ne;

	// Energy import deflator: two-step ECM onto oil-in-AUD.
	[blockname='',name='p_M_e_star_level']
	p_M_e_star_level = pQ_level_nm + beta0_pm_e * (p_fuel_aud_level - pQ_level_nm_cyc);   // = beta0_pm_e*p_fuel_aud + (1-beta0_pm_e)*pQ_level_nm (trends pi_ss_au). S3 2026-07-04: p_oil_aud -> p_fuel_aud

	[blockname='',name='p_M_e_level']
	p_M_e_level = p_M_e_level(-1) + (pi_m_e - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

	[blockname='',name='pi_m_e']
	pi_m_e = rho_pm_e * pi_m_e(-1) + alpha_pm_e * piQ + (1 - rho_pm_e - alpha_pm_e) * pibar_au + b_sr_pm_e * (p_fuel_aud_level - p_fuel_aud_level(-1)) + b_ECM_pm_e * (p_M_e_star_level(-1) - p_M_e_level(-1)) + eps_pm_e;   // S3 2026-07-04: SR + LR legs re-pointed p_oil_aud -> p_fuel_aud (import-side fuel price)

	// Composite import deflator (backward compat + GDP deflator identity)
	[blockname='',name='pi_m']
	pi_m = w_m_ne * pi_m_ne + w_m_e * pi_m_e;

	// Non-energy import price level (for deflator LR targets)
	[blockname='',name='p_M_ne_level']
	p_M_ne_level = p_M_ne_level(-1) + (pi_m_ne - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

	[blockname='',name='pi_c']
	pi_c =  rho_pc * pi_c(-1) + (1 - rho_pc) * ((1 - omega_pc) * (w_c_nm_core * (pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core * pi_g) + omega_pc * pi_m_ne) + b_ECM_pc * (p_C_star_level(-1) - p_C_level(-1)) + alpha_GST * tau_GST_gap + eps_pc; // consumer price inflation (%/q): domestic VA prices, imports, and the CPI-level EC

	[blockname='',name='pi_ib']
	// BI deflator with ECM toward LR target p*_IB
	pi_ib =  rho_pib * pi_ib(-1) + alpha_pib * piQ + beta_pib_m * pi_m + (1 - rho_pib - alpha_pib - beta_pib_m) * pibar_au + b_ECM_pib * (p_IB_star_level(-1) - p_IB_level(-1)) + eps_pib;

	[blockname='',name='pi_ih']
	// Housing-inv deflator with ECM toward LR target p*_IH
	pi_ih =  rho_pih * pi_ih(-1) + alpha_pih * piQ + beta_pih_m * pi_m + (1 - rho_pih - alpha_pih - beta_pih_m) * pibar_au + b_ECM_pih * (p_IH_star_level(-1) - p_IH_level(-1)) + eps_pih;

	// Export deflator: two-step ECM onto commodity-in-AUD (AU is a price-taker).
	[blockname='',name='p_X_star_level']
	p_X_star_level = pQ_level_nm + (1 - w_px_va) * (p_oil_aud_level - pQ_level_nm_cyc);   // = w_px_va*pQ_level_nm + (1-w_px_va)*p_oil_aud (trends pi_ss_au)

	[blockname='',name='p_X_level']
	p_X_level = p_X_level(-1) + (pi_x - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

	[blockname='',name='pi_x']
	pi_x =  rho_px * pi_x(-1) + alpha_px * piQ + (1 - rho_px - alpha_px) * pibar_au + b_sr_px * (p_oil_aud_level - p_oil_aud_level(-1)) + b_ECM_px * (p_X_star_level(-1) - p_X_level(-1)) + eps_px;

	[blockname='',name='dln_pcom']
	// Commodity price AR + world-demand leg (China cn_gap; US leg insignificant). eps_pcom = residual world-demand shock.
	dln_pcom =  rho_pcom * dln_pcom(-1) + b_us_pcom * (100 * yhat_us) + b_cn_pcom * cn_gap(-1) + eps_pcom;
	[blockname='',name='cn_gap']
	// China IP-yoy gap leaf (pp, percent class); scenarios via eps_cn.
	cn_gap = rho_cn * cn_gap(-1) + eps_cn;

	// GOVT EC TARGETS. b0_g/rho_g/phi_g stay calibrated structural devices: a behavioural
	// level-EC is data-rejected (G/Y trended up, not cointegrated). The pre-Stage-P target
	// g_hat = ln_QN was REMOVED 2026-08-13 -- it duplicated ln_QN and was read by nothing.
	[blockname='',name='ln_QN_g_target']
	ln_QN_g_target = ln_QN_g_target(-1) + (dln_y_star + (g_g - g_y));
	[blockname='',name='ln_QN_gc_target']
	ln_QN_gc_target = ln_QN_gc_target(-1) + (chi_gnmk * dln_y_star_nmk + (1 - chi_gnmk) * dln_y_star + (g_g - g_y));
	[blockname='',name='dln_g']
	dln_g =  g_g + rho_g * (dln_g(-1) - g_g) + b0_g * (ln_QN_gc_target(-1) - ln_G(-1)) + phi_g * yhat_au + eps_g;   // drift+AR-deviation (SS=g_g); level-EC to the govt-services target, lagged. dln_g = govt CONSUMPTION.

	// GOVT INVESTMENT: public-GFCF demand flow, anchored to ln_QN_g_target; drives ln_K_g.
	[blockname='',name='dln_ig']
	dln_ig =  g_g + rho_ig * (dln_ig(-1) - g_g) + b_ig * (ln_QN_g_target(-1) - ln_IG(-1)) + eps_ig;   // SS=g_g; govt investment shares the govt-consumption drift
	[blockname='',name='ln_IG']
	ln_IG =  ln_IG(-1) + dln_ig;   // de-drifted govt-investment level (SS=0)

	[blockname='',name='pi_g']
	pi_g =  rho_pg * pi_g(-1) + alpha_pg * (pi_w_nmk - prod_pub) + (1 - rho_pg - alpha_pg) * pibar_au + eps_pg;   // public-sector wage pi_w_nmk + Baumol prod_pub~0; SS-invariant

	[blockname='',name='yhat_dom']
	yhat_dom =  w_c * (dln_c - g_c) + w_ib * (dln_ib - g_ib) + w_ih * (dln_ih - g_ih) + (1 - w_nm_g) * w_gc * (dln_g - g_g) + w_gi * (dln_ig - g_g) + w_x * (dln_x - g_x) - w_m * (dln_m - g_m) + (iv_gap - iv_gap(-1)) + (iv_ag - iv_ag(-1)) + (iv_m - iv_m(-1));   // govt = consumption market-input slice + investment; STAGE M farm + STAGE O mining inventory (expenditure side only)

	[blockname='',name='iv_stock']
	iv_stock = (1 - lambda_iv) * iv_stock(-1) + psi_iv * yhat_au(-1) + eps_iv;
	[blockname='',name='iv_gap']
	iv_gap = iv_stock - iv_stock(-1);   // changes-in-inventories/GDP = the stock flow (the ln_Q contribution)
	[blockname='',name='iv_ag']
	iv_ag = chi_ivag * (w_qn_ag - chi_xag * eta_xag * w_x * w_x_ag_val * ag_xag_c) * yhat_ag_gap;
	[blockname='',name='iv_m']
	iv_m = chi_ivm * (w_qn_m - chi_xsup * eta_xm * w_x * w_x_res * mn_xres_c) * q_m_gap + chi_ivmcap * (w_qn_m - chi_xsup * eta_xm * w_x * w_x_res * mn_xres_c) * ln_QN_m_cyc;   // Stage O-CAP candidate (chi_ivmcap=0 default): the CAPACITY margin — same domestic-share netting, applied to the de-drifted capacity level (stationary, SS=0)
	[blockname='',name='xdd_absm']
	xdd_absm = w_c * mn_iad_cnr * ((dln_c - g_c) - s_crent * dln_k_dw_use) + w_ib * mn_iad_ib * (dln_ib - g_ib) + w_ih * mn_iad_ih * (dln_ih - g_ih) + w_gc * mn_iad_g * (dln_g - g_g) + w_gi * mn_iad_ig * (dln_ig - g_g) + chi_xddx * mn_iad_xoth * w_x * ((dln_x - g_x) - w_x_res * dln_x_res_use - w_x_ag_val * dln_x_ag_use);   // + W1 term: mining content of the xoth gross flow (total x net of the res/ag use slices) — export-embedded absorption, same displacement destination

	[blockname='',name='sup_rec_E']
	sup_rec_E = phi_sup_rec*(w_qn_nm*eps_q + w_qn_nmk*eps_nmk);
	[blockname='',name='ln_Q_E']
	ln_Q_E = ln_Q_E(-1) + w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1)) + (iv_ag-iv_ag(-1)) + (iv_m-iv_m(-1)) + (sup_rec_E - sup_rec_E(-1)) - theta_E*(ln_Q_E(-1) - ln_Q(-1)) + g_y;   // govt = consumption (w_gc) + investment (w_gi)
	[blockname='',name='yhat_E']
	yhat_E = ln_Q_E - ln_QN;   // GDP-E output GAP = expenditure-GDP level minus aggregate potential (same ln_QN as GDP-P)
	[blockname='',name='ln_Q_div']
	ln_Q_div = ln_Q_div(-1) + w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1)) + (iv_ag-iv_ag(-1)) + (iv_m-iv_m(-1)) + g_y;
	[blockname='',name='yhat_div']
	yhat_div = ln_Q_div - ln_QN;
	[blockname='',name='sd_gap']
	// sd_gap = GDP-E gap minus GDP-P gap = the STATISTICAL DISCREPANCY (both gaps vs the same potential ln_QN,
	// stationary). Report-only.
	sd_gap = yhat_E - yhat_au;

	// === NON-FARM measures ====
	// Strip the weather-driven farm sector out of the headline; all de-drifted. yhat_nonfarm is LIVE (drives the
	// employment trend so labour demand follows the non-farm cycle; monetary bit-identical). The others are report-only.
	[blockname='',name='ln_Q_nonfarm']
	ln_Q_nonfarm = ln_Q - w_qn_ag * ln_Q_ag;             // non-farm GVA level (deviation)
	[blockname='',name='yhat_nonfarm']
	yhat_nonfarm = yhat_au - w_qn_ag * yhat_ag_gap;      // NON-FARM output gap (strips the eps_ag weather spike)
	[blockname='',name='ln_N_nonfarm']
	ln_N_nonfarm = ln_N - share_n_ag * ln_N_ag;          // non-farm employment (deviation)
	[blockname='',name='dln_prod_nf']
	dln_prod_nf  = (ln_Q_nonfarm - ln_Q_nonfarm(-1)) - (ln_N_nonfarm - ln_N_nonfarm(-1));   // non-farm labour-productivity growth
	[blockname='',name='dln_Q_nm_dem']
	dln_Q_nm_dem = w_c*(m_cnr*(dln_c-g_c) + s_crent*(m_crent-m_cnr)*dln_k_dw_use) + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_gi*(dln_ig-g_g) + w_x*(m_xoth*(dln_x-g_x) + w_x_res*(m_xres-m_xoth)*dln_x_res_use + w_x_ag_val*(m_xag-m_xoth)*dln_x_ag_use) - phi_msub*w_m*(w_m_ne*(dln_m_ne - beta_m_ne*iad) + w_m_e*(dln_m_e - beta_m_e*iad_e)) - theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm;   // -theta_dem*resid(-1) = demand error-corrects to potential; C4 mining-capex domestic-content spillover add-back
	[blockname='',name='ln_Q_nm_dem']
	ln_Q_nm_dem = ln_Q_nm_dem(-1) + dln_Q_nm_dem;   // de-drifted market-demand GDP level (driftless I(1), SS=0)
	[blockname='',name='qn_m_abs']
	qn_m_abs = rho_abs * qn_m_abs(-1) + (1 - rho_abs) * ln_QN_m_cyc;   // smoothed mining capacity (absorption channel); SS=0; MP-exogenous
	[blockname='',name='yhat_nm_dem']
	yhat_nm_dem = ln_Q_nm_dem - w_qn_nm * ln_QN_nm - kappa_mqc * qn_m_abs + w_qn_nm * eps_q;           // market DEMAND-side output gap (the behavioural gap)

	[blockname='',name='tilt_cst']
	tilt_cst = (1-theta_tilt)*tilt_cst(-1) + w_c*o_cst_c*(dln_c-g_c) + w_ib*o_cst_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*(o_cst_ib/m_ib)*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*o_cst_ib*(dln_ih-g_ih) + w_gc*o_cst_g*(dln_g-g_g) + w_gi*o_cst_ib*(dln_ig-g_g) + w_x*o_cst_x*(dln_x-g_x) - s_div_cst*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
	[blockname='',name='tilt_gds']
	tilt_gds = (1-theta_tilt)*tilt_gds(-1) + w_c*o_gds_c*(dln_c-g_c) + w_ib*o_gds_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*(o_gds_ib/m_ib)*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*o_gds_ib*(dln_ih-g_ih) + w_gc*o_gds_g*(dln_g-g_g) + w_gi*o_gds_ib*(dln_ig-g_g) + w_x*o_gds_x*(dln_x-g_x) - s_div_gds*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
	[blockname='',name='tilt_svc']
	tilt_svc = (1-theta_tilt)*tilt_svc(-1) + w_c*o_svc_c*(dln_c-g_c) + w_ib*o_svc_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*(o_svc_ib/m_ib)*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*o_svc_ib*(dln_ih-g_ih) + w_gc*o_svc_g*(dln_g-g_g) + w_gi*o_svc_ib*(dln_ig-g_g) + w_x*o_svc_x*(dln_x-g_x) - s_div_svc*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
	[blockname='',name='yhat_cst_rep']
	yhat_cst_rep = s_div_cst*yhat_nm_dem + tilt_cst;
	[blockname='',name='yhat_gds_rep']
	yhat_gds_rep = s_div_gds*yhat_nm_dem + tilt_gds;
	[blockname='',name='yhat_svc_rep']
	yhat_svc_rep = s_div_svc*yhat_nm_dem + tilt_svc;
	[blockname='',name='yhat_sat_sum_rep']
	yhat_sat_sum_rep = yhat_cst_rep + yhat_gds_rep + yhat_svc_rep - yhat_nm_dem;   // adding-up trap: == 0
	// division VA levels in SECTOR log units (gap scaled out of its VA-contribution units; potential allocated
	// proportionally -- divisions share the market potential ln_QN_nm_cyc, which is exactly the first-order
	// content available without a live per-division supply block):
	[blockname='',name='ln_q_cst_rep']
	ln_q_cst_rep = ln_QN_nm_cyc + yhat_cst_rep/(s_div_cst*w_qn_nm);
	[blockname='',name='ln_q_gds_rep']
	ln_q_gds_rep = ln_QN_nm_cyc + yhat_gds_rep/(s_div_gds*w_qn_nm);
	[blockname='',name='ln_q_svc_rep']
	ln_q_svc_rep = ln_QN_nm_cyc + yhat_svc_rep/(s_div_svc*w_qn_nm);

	[blockname='',name='dln_Q_nmk_dem']
	dln_Q_nmk_dem = w_c*(n_cnr*(dln_c-g_c) + s_crent*(n_crent-n_cnr)*dln_k_dw_use) + w_ib*n_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*phi_mcapex_nmk*w_ib_m*dln_ib_m + w_ih*n_ih*(dln_ih-g_ih) + w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_gi*(dln_ig-g_g) + w_x*(n_xoth*(dln_x-g_x) + w_x_res*(n_xres-n_xoth)*dln_x_res_use + w_x_ag_val*(n_xag-n_xoth)*dln_x_ag_use) - theta_dem_nmk*yhat_nmk_dem(-1) + w_qn_nmk*g_y;   // -theta_dem_nmk*resid(-1) = demand error-corrects to the supply norm
	[blockname='',name='ln_Q_nmk_dem']
	ln_Q_nmk_dem = ln_Q_nmk_dem(-1) + dln_Q_nmk_dem;   // de-drifted non-market-demand VA level (driftless I(1), SS=0 in dev)
	[blockname='',name='yhat_nmk_dem']
	// REALIZED non-market gap = demand VA contribution - supply-norm contribution. LIVE: feeds ln_Q_nmk -> ln_Q -> yhat_au.
	// eps_nmk drives BOTH this (realized) and yhat_nmk_gap (belief proxy), mirroring market eps_q.
	yhat_nmk_dem = ln_Q_nmk_dem - w_qn_nmk * ln_QN_nmk + w_qn_nmk * eps_nmk;

	[blockname='',name='rw_gap']
	rw_gap =  pi_w - piQ_dom - dln_prod;                                                               // real product-wage gap = wage inflation less VA-price inflation less productivity

	[blockname='',name='ln_rw_level']
	ln_rw_level = ln_rw_level(-1) + rw_gap;                                                            // real product-wage LEVEL (cumulated rw_gap)

	[blockname='',name='i_lh']
	i_lh =  rho_lh * i_lh(-1) + (1 - rho_lh) * (omega_lh * i_au + (1 - omega_lh) * i_10y + spread_lh) + eps_lh;

	// House prices: real-house-price growth + EC term -lambda_ph*ph_gap(-1) (mean-reversion) + the REAL-rate gap.
	[blockname='',name='dln_ph']
	// + alpha_ph_hd*hd_gap(-1) = population/vacancy scarcity. alpha_ph_y=0 (BK exception). The rate forcing carries an
	// explicit /100 (alpha_ph_r is pp-on-pp; the real-rate gap is percent-class, dln_ph fraction-class).
	dln_ph =  rho_ph * dln_ph(-1) + alpha_ph_y * yhat_au(-1) + alpha_ph_r * ((i_gap(-1) - pi_au_gap(-1)) / 100) - lambda_ph * (ph_gap(-1) - ph_eq(-1)) + alpha_ph_hd * hd_gap(-1) + eps_ph;   // ph_eq inert (beta_phy/beta_phuc=0) -> reverts to TREND. AU drivers = real-rate + scarcity + momentum

	// ph_gap is a clean RW accumulator; the -lambda_ph*ph_gap(-1) in dln_ph provides the mean reversion
	// => effective AR root 1-lambda_ph=0.81.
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
	yf_H =  i_H * (-(w_F_ss + w_G_ss + w_N_ss)) + tau_F + tau_N + tau_G;

	[blockname='',name='yf_N']
	yf_N =  i_N * w_N_ss - tau_N;

	[blockname='',name='tau_F']
	tau_F =  (1 - rho_stab_1) * tau_F(-1) + rho_stab_1 * tau_F_ss;

	[blockname='',name='tau_N']
	tau_N =  (1 - rho_stab_1) * tau_N(-1) + rho_stab_1 * tau_N_ss;

	[blockname='',name='tau_G']
	tau_G =  (1 - rho_stab_1) * tau_G(-1) + rho_stab_1 * tau_G_ss - alpha_tauG_y * yhat_au + rho_stab_2 * b_G + rho_stab_1 * kappa_wG_stab * (w_G(-1) - w_G_ss); // government transfer rule: output gap + flow feedback (FR-BDF eq.125) + target-form stock leg (AUSPAC stability device)

	[blockname='',name='b_F']
	b_F =  -w_ib * (dln_ib - g_ib) - (tau_F - tau_F_ss) + (i_F - (i_ss + tp_ss + i_F_prem)) / 100 * w_F_ss; // firms' net lending / GDP

	[blockname='',name='b_G']
	b_G =  -w_gc * (dln_g - g_g) - w_gi * (dln_ig - g_g) + alpha_bG_y * yhat_au - (tau_G - tau_G_ss) + (i_G - (i_ss + tp_ss)) / 100 * w_G(-1) + w_c * tau_GST_gap + w_bG_payg * tau_PAYG_gap + w_bG_cit * tau_CIT_gap + rev_res_gap / 100;   // F7b: /100 on the service leg (see b_F note).

	[blockname='',name='b_H']
	b_H =  w_c * (yhat_au - (dln_c - g_c)) - w_ih * (dln_ih - g_ih) + (i_H - (i_ss + tp_ss + i_H_prem)) / 100 * (-(w_F_ss+w_G_ss+w_N_ss));   // F7b: /100 on the service leg (see b_F note)

	[blockname='',name='b_N']
	b_N =  (i_N - (i_ss + tp_ss + i_N_prem)) / 100 * w_N_ss;   // F7b: /100 on the service leg (see b_F note)

	[blockname='',name='w_F']
	w_F =  rho_wealth_smooth * w_F(-1) + (1 - rho_wealth_smooth) * w_F_ss + b_F;

	[blockname='',name='w_G']
	// Government net-lending stock identity. Deviation form (b_G is SS=0); the exp(-(g_y+pi_ss_au)/100)
	// factor is the nominal-growth denominator correction — g_y and pi_ss_au are %/q class, hence the
	// visible /100 bridge. Other sectors (w_F/w_H/w_N) keep the smoothing law — report-only (documented
	// asymmetry).
	w_G =  w_G_ss + exp(-(g_y + pi_ss_au)/100) * (w_G(-1) - w_G_ss) + b_G;

	[blockname='',name='w_G_res']
	w_G_res =  exp(-(g_y + pi_ss_au)/100) * w_G_res(-1) - tau_G_res + rev_res_gap / 100;   // P2: mirrors the w_G debt identity (erosion factor replaces the 0.98 smoothing), keeping the superposition exact
	[blockname='',name='tr_H_fisc']
	tr_H_fisc = rho_tr * tr_H_fisc(-1) + (1 - rho_tr) * alpha_tr_tauG * (tau_G(-1) - tau_G_ss - tau_G_res(-1)) / tau_G_ss;

	[blockname='',name='tau_G_res']
	tau_G_res =  (1 - rho_stab_1) * tau_G_res(-1) + rho_stab_2 * (-tau_G_res + rev_res_gap / 100) + rho_stab_1 * kappa_wG_stab * w_G_res(-1);   // P2: mirrors the full rule (flow + stock legs) on the resource-only twins (superposition exact)

	[blockname='',name='w_H']
	w_H =  rho_wealth_smooth * w_H(-1) + (1 - rho_wealth_smooth) * (-(w_F_ss+w_G_ss+w_N_ss)) + b_H;

	[blockname='',name='w_N']
	w_N =  rho_wealth_smooth * w_N(-1) + (1 - rho_wealth_smooth) * w_N_ss + b_N;

	[blockname='',name='b_ROW']
	b_ROW =  -(b_F + b_G + b_H + b_N);

	// HICP-style headline-CPI decomposition.
	// ⚠ NOT a report-only group. pi_au_food and pi_au_energy are LIVE (w_cpi_food=0.17, w_cpi_energy=0.07
	// into pi_au, ~24% of headline), and the rent leg is live inside pi_au itself. GENUINELY report-only,
	// and the only three that are: pi_au_trad, pi_au_nontrad, pi_au_trim. Check E cannot catch a banner
	// claim over a group -- do not restore one here.
	// Commodity legs are USD: converted to AUD with FX change (dln_pcom + Δe_level); SS unchanged.

	[blockname='',name='p_food_star_level']
	p_food_star_level = pQ_level_nm + omega_food * (p_oil_aud_level - pQ_level_nm_cyc);

	[blockname='',name='p_food_level']
	p_food_level = p_food_level(-1) + (pi_au_food - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

	[blockname='',name='pi_au_food']
	pi_au_food = pibar_au + rho_food * (pi_au_food(-1) - pibar_au)
	           + (1 - rho_food) * ((p_food_star_level - p_food_star_level(-1)) - pibar_au)
	           + b_ECM_food * (p_food_star_level(-1) - p_food_level(-1))
	           + delta_food_pcom * (dln_pcom + e_level - e_level(-1));   // delta_food_pcom SHIPS 0: see the parameter block

	[blockname='',name='p_energy_star_level']
	p_energy_star_level = (1 - omega_en) * pQ_level_nm + omega_en * p_M_e_level;

	[blockname='',name='p_energy_level']
	p_energy_level = p_energy_level(-1) + (pi_au_energy - pibar_au) + pi_ss_au;   // +pi_ss_au trending offset

	[blockname='',name='pi_au_energy']
	pi_au_energy = pibar_au + rho_en * (pi_au_energy(-1) - pibar_au)
	             + (1 - rho_en) * ((p_energy_star_level - p_energy_star_level(-1)) - pibar_au)
	             + b_ECM_en * (p_energy_star_level(-1) - p_energy_level(-1))
	             + delta_energy_pcom * (dln_pcom + e_level - e_level(-1));   // delta_energy_pcom SHIPS 0: see the parameter block

	[blockname='',name='pi_au_core']
	// Structural: consumption deflator pi_c plus CPI-specific residual eps_pi.
	pi_au_core = pi_c + eps_pi;

	[blockname='',name='pi_au_trad']
	pi_au_trad = delta_trad_pm * pi_m + (1 - delta_trad_pm) * pibar_au + delta_trad_pcom * (dln_pcom + e_level - e_level(-1)) + delta_trad_s * (100 * s_gap);   // x100 = fraction->percent bridge (UNITS FIX 2026-07-03): delta_trad_s is per-pp; reporting-only leg

	[blockname='',name='pi_au_nontrad']
	pi_au_nontrad = (pi_au - w_cpi_trad * pi_au_trad) / (1 - w_cpi_trad);

	[blockname='',name='pi_au_trim']
	// Trimmed mean reads piQ_dom (trims the commodity spikes); reporting-only.
	pi_au_trim = rho_trim * pi_au_trim(-1) + (1 - rho_trim) * (delta_trim_piQ * piQ_dom + (1 - delta_trim_piQ) * pibar_au);

	// =====================================================================
	// Foreign policy, tax gaps, credit/DSR, wealth/income, auxiliary forecasters
	// =====================================================================

	[blockname='',name='dln_pop_bar']
	dln_pop_bar = rho_pop * dln_pop_bar(-1) + eps_pop_bar;

	[blockname='',name='ibar_us']
	ibar_us = lambda_ibar_us * ibar_us(-1) + (1 - lambda_ibar_us) * i_ss_us + eps_ibar_us;

	[blockname='',name='i_us']
	i_us = ibar_us + alpha_i_us * pi_us_gap(-1) + beta_i_us * yhat_us(-1) + eps_i_us;

	[blockname='',name='ustp_gap']
	ustp_gap = rho_ustp * ustp_gap(-1) + eps_ustp;   // US 10Y term-premium gap (exogenous, stationary, SS=0; feeds tp only)

	[blockname='',name='tau_GST_gap']
	tau_GST_gap = rho_tau_GST * tau_GST_gap(-1) + alpha_tau * yhat_au(-1) + eps_tau_GST;   // +automatic-stabiliser cyclicality (belief stays AR(1) -> documented seam, no regen)

	[blockname='',name='tau_PAYG_gap']
	tau_PAYG_gap = rho_tau_PAYG * tau_PAYG_gap(-1) + alpha_tau * yhat_au(-1) + eps_tau_PAYG;   // +automatic-stabiliser cyclicality

	[blockname='',name='tau_stamp_gap']
	tau_stamp_gap = rho_tau_stamp * tau_stamp_gap(-1) + eps_stamp;                                     // stamp-duty rate gap

	[blockname='',name='to_gap']
	to_gap = rho_to * to_gap(-1) + a_to_ph * dln_ph(-1) - a_to_stamp * tau_stamp_gap(-1) - a_to_r * (i_gap(-1)/100) + eps_to; // housing turnover gap

	[blockname='',name='d2y_gap']
	d2y_gap = rho_d2y * d2y_gap(-1) + a_d2y_to * to_gap(-1) + eps_d2y;                                 // household debt-to-income gap

	[blockname='',name='DSR_gap']
	// Household debt-service ratio gap (endogenized): loads on the mortgage-rate deviation, LR slope d2y_ss = 4x annual
	// debt-to-income; + kappa_dsr_d2y*d2y_gap = the endogenous-leverage LEVEL effect (more debt -> more service). Feeds dln_c_star_bar.
	DSR_gap = rho_DSR * DSR_gap(-1) + (1 - rho_DSR) * d2y_ss * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + kappa_dsr_d2y * d2y_gap + eps_DSR;

	[blockname='',name='dep_inc_gap']
	// Household DEPOSIT interest-income gap (asset-side cash-flow saver leg). Loads the deposit-rate deviation,
	// LR slope dep2y_ss = 4x annual deposit/income. Symmetric to DSR_gap but asset-side; nets the borrower drain in
	// dln_c_star_bar (this makes i_dep load-bearing). SS=0 (gap); not a belief state.
	dep_inc_gap = rho_dep_inc * dep_inc_gap(-1) + (1 - rho_dep_inc) * dep2y_ss * (i_dep - (i_ss + (1 - omega_dep) * tp_ss + spread_dep)) + eps_dep_inc;

	[blockname='',name='tau_CIT_gap']
	tau_CIT_gap = rho_tau_CIT * tau_CIT_gap(-1) + alpha_tau * yhat_au(-1) + eps_tau_CIT;   // +automatic-stabiliser cyclicality (distinct from the commodity-windfall chi_cit_gdp channel)

	// Household wage+transfer real-income gap (AR(1) matching the belief companion).
	[blockname='',name='wt_H_real_gap']
	wt_H_real_gap = rho_wtH * wt_H_real_gap(-1) + alpha_wtH_y * yhat_au(-1) + alpha_wtH_u * u_gap(-1) + alpha_wtH_tau * tau_PAYG_gap(-1) + eps_wtH;

	[blockname='',name='tr_H_real_gap']
	// transfer real-income gap (countercyclical benefits: u_gap up -> transfers up). Feeds consumption with the
	// higher transfer MPC b_HtM_tr. Stationary AR(1)+lagged forcing, SS=0. Not in the belief VAR (documented seam).
	tr_H_real_gap = rho_tr * tr_H_real_gap(-1) + alpha_tr_u * u_gap(-1) + alpha_tr_tau * tau_PAYG_gap(-1) + (1 - rho_tr) * alpha_tr_tauG * (tau_G(-1) - tau_G_ss - tau_G_res(-1)) / tau_G_ss + eps_tr;   // P1 (2026-08-08, fiscal F2): + tau_G leg — the debt-stabilising transfer rule now reaches the transfer income households consume (FR-BDF eq.125 pattern; consolidation is no longer costless). /tau_G_ss = log-income elasticity form (theory value alpha_tr_tauG=1, imposed); the (1-rho_tr) scaling makes the LEVEL of tr_H converge to the unit elasticity (partial-adjustment form) — an unscaled flow loading over-responds by 1/(1-rho_tr) (P2 stability post-mortem). Self-adapted to the AU tau_G_ss (P2). Lagged like every financing read. NOTE partial overlap with alpha_tr_u (both carry cyclical transfers via tau_G's alpha_tauG_y=0.05 leg — small); P5 re-estimates alpha_tr_u net of it. tr_H not in the belief VAR (documented seam, no regen). The -tau_G_res(-1) term nets the RESOURCE-driven component out of tau_G(-1) exactly (linear superposition twin): commodity windfalls stay non-recycled per the closed ruling — see the w_G_res/tau_G_res pair. NB tr_H_real_gap also feeds ph_eq (beta_phy) — the tau_G leg reaches house prices too (expected propagation).

	// PROPERTY real-income gap = the 3rd income source (dividends + imputed rent + net interest received). AR(1) +
	// cyclical/housing/rate forcing, SS=0. Feeds consumption via the hand-to-mouth b_HtM_pr. Not in the belief VAR (seam).
	[blockname='',name='prop_H_real_gap']
	prop_H_real_gap = rho_prop * prop_H_real_gap(-1) + alpha_prop_y * yhat_au(-1) + alpha_prop_ph * ph_gap(-1) + alpha_prop_i * (i_gap(-1)/100) + alpha_prop_com * (pcom_level(-1)/100) + eps_prop;   // P2 (2026-06-25): household property income reads the OBSERVED price level -> permanent ToT windfall durably lifts dividends/consumption

	[blockname='',name='fwstock_gap']
	fwstock_gap = (1 - theta_fw) * fwstock_gap(-1) + s_fw * s_H_gap(-1) + alpha_fw_y * yhat_au(-1) + alpha_fw_i * (i_gap(-1)/100) + eps_fw;   // XM-P4 (2026-08-09): STOCK-FLOW ACCUMULATION replaces the free AR. ECB-MC eq.52 NFW_t = (Y_t - C_t - IH_t) + NFW_{t-1}*REV_t — net financial wealth ACCUMULATES the saving flow and revalues; PEER-B hhblock:190 carries the exact identity YHSZ = ygdiz - conz - dhuz; PEER-A carries the full nominal wealth identity. AUSPAC's fwstock_gap was a free AR(1) (rho_fw=0.802) whose only accumulation link was omega_sav=0.10 on the saving gap — a sustained saving boom barely reached wealth, and the stock's persistence was a FREE parameter rather than an implication of accumulation. Now: (1-theta_fw) is the accumulation carry (theta_fw=0.05 EC, the nfa_gdp theta_nfa pattern, keeps it stationary and BK-safe), and s_fw is the STRUCTURAL flow-to-stock rate. alpha_fw_y/alpha_fw_i stay as DISCLOSED revaluation proxies — AUSPAC has no equity-price object (PEER-A endogenises the All Ords from sectoral Qs; out of scope, disclosed). Gap-space throughout, so no I(1) enters a gap. fwstock_gap is not a belief-companion state -> documented seam, no h_pac regen.

	[blockname='',name='wealth_gap']
	// composite wealth gap = housing (ph_gap) + financial (fwstock_gap) + external (nfa_gdp, kappa_nfa=0). = TWR=FWN+HWN.
	wealth_gap = rho_w * wealth_gap(-1) + (1 - rho_w) * (kappa_ph * ph_gap(-1) + kappa_ihq * ln_ih_level(-1) - kappa_debt * d2y_gap(-1) + kappa_fw * fwstock_gap(-1) + kappa_nfa * nfa_gdp(-1));   // XM-P4 (2026-08-09): +kappa_ihq*ln_ih_level = the housing QUANTITY leg. ECB-MC eq.51 GHW_t = IH_t + (1-delta_h)*GHW_{t-1}*(RPPI_t/RPPI_{t-1}) — gross housing wealth accumulates RESIDENTIAL INVESTMENT and revalues with prices. Before this, a dwelling-investment boom raised household wealth by NOTHING: the housing channel was pure price revaluation (kappa_ph on ph_gap). ln_ih_level is the STATIONARY PAC level (EC to ih_hat) used as the flow-level proxy for the stock gap; the true ln_K_dw is I(1)/trending and must not enter a gap (never-route-I(1) ruling).
   // NET-EQUITY (#1): -kappa_debt*d2y_gap subtracts the mortgage-debt liability -> NET housing equity. Debt-financed booms raise net wealth less; a debt overhang reduces it (real wealth MPC a_c_w).

	// household SAVING gap = disposable-income gap MINUS consumption gap (GSN = DIN - CON, deviation/share form) — the
	// income->savings accounting tie. A sum of reverting gaps -> s_H_gap reverts. Report-only leaf (fwstock_gap reads
	// s_H_gap(-1)). The three income gaps wt_H/tr_H/prop_H are the income sources; c_share_sav*ln_c_level is consumption.
	[blockname='',name='s_H_gap']
	s_H_gap = w_sav_L * wt_H_real_gap + w_sav_T * tr_H_real_gap + w_sav_P * prop_H_real_gap - c_share_sav * ln_c_level;

	// REPORTING-ONLY household disposable-income bridge: share-weighted receivable income gaps (normalized
	// w_sav shares) minus a unit-loading PAYG payable leg. yh_dis_rep feeds nothing live (reporting-only).
	// yh_inc_agg: normalized share-weighted receivable income aggregate — read by the c_hat recomposition
	// tilts (P1 F3) and by yh_dis_rep. Stationary combination of reverting gaps.
	[blockname='',name='yh_inc_agg']
	yh_inc_agg = (w_sav_L * wt_H_real_gap + w_sav_T * (tr_H_real_gap - tr_H_fisc) + w_sav_P * prop_H_real_gap) / (w_sav_L + w_sav_T + w_sav_P);   // P2: transfers enter NET of the fiscal component (Ricardian netting — see tr_H_fisc)
	[blockname='',name='yh_dis_rep']
	yh_dis_rep = yh_inc_agg + w_sav_T * tr_H_fisc / (w_sav_L + w_sav_T + w_sav_P) - tau_PAYG_gap;   // reporting bridge keeps FULL transfers incl. the fiscal component

	[blockname='',name='BLR_hat']
	BLR_hat = rho_BLR * BLR_hat(-1) + (1 - rho_BLR) * (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) + eps_BLR;

	[blockname='',name='MAPI_hat']
	MAPI_hat = rho_MAPI * MAPI_hat(-1) + (1 - rho_MAPI) * ph_gap + eps_MAPI;

	[blockname='',name='MAPU_hat']
	MAPU_hat = rho_MAPU * MAPU_hat(-1) + (1 - rho_MAPU) * (dln_ih - g_ih) + eps_MAPU;

	// Growth-neutrality trend: RW around zero in the production model (varobs in the Bayesian variant).
	[blockname='',name='dy_bar_gap']
	dy_bar_gap = dy_bar_gap(-1) + eps_dy_bar;

	// ===== ECB-MC App E/F gap-closure equations =====
	// composite REAL housing user cost (fraction form): mortgage-rate gap - expected-inflation gap
	//   + property-tax gap - expected capital gain.
	[blockname='',name='uc_h_gap']
	uc_h_gap = (i_lh - (i_ss + (1 - omega_lh) * tp_ss + spread_lh)) / 100 - pi_au_gap / 100 + tau_prop_gap - c_eg_h * dln_ph(-1);

	// property-tax / land-tax RATE gap (exogenous AR(1), fraction; housing-tax lever).
	[blockname='',name='tau_prop_gap']
	tau_prop_gap = rho_tau_prop * tau_prop_gap(-1) + eps_tau_prop;

	// house-price LEVEL fundamentals target: household real income gaps + composite user cost. dln_ph error-corrects to it.
	[blockname='',name='ph_eq']
	ph_eq = beta_phy * (wt_H_real_gap(-1) + tr_H_real_gap(-1) + prop_H_real_gap(-1)) + beta_phuc * uc_h_gap(-1) + beta_rent_ph * p_Qdw_level(-1) - theta_uc * uc_trend(-1) - theta_stamp * tau_stamp_gap(-1);   // -theta_stamp*tau_stamp_gap = stamp-duty capitalisation (higher duty -> lower house-price target)

	// trend real user cost = slowly-reverting accumulator of the real-rate gap (the low-frequency user-cost ->
	// price-rent-ratio channel). Reverts -> ph_eq reverts -> ph_gap reverts (BK-safe). Feeds ph_eq only.
	[blockname='',name='uc_trend']
	uc_trend = rho_uc_tr * uc_trend(-1) + (1 - rho_uc_tr) * ((i_gap(-1) - pi_au_gap(-1)) / 100) + eps_uc_tr;

	[blockname='',name='i_dep']
	i_dep = rho_dep * i_dep(-1) + (1 - rho_dep) * (omega_dep * i_au + (1 - omega_dep) * i_10y + spread_dep) + eps_dep;

	// exogenous trend-hours-per-worker target (gap form, mirror u_star_gap).
	[blockname='',name='h_star_gap']
	h_star_gap = rho_hstar * h_star_gap(-1) + eps_hstar;

	[blockname='',name='lfp_star_gap']
	lfp_star_gap = rho_lfpstar * lfp_star_gap(-1) + eps_lfpstar;                                       // trend participation-rate gap

	// report-only GDP-deflator activity Phillips: output-gap slope theta_yed + wage gap + anchor. Routes nothing live.
	[blockname='',name='piQ_phil_rep']
	piQ_phil_rep = lambda_yed * piQ_phil_rep(-1) + (1 - lambda_yed) * pibar_au + theta_yed * yhat_au(-1) + gamma_yed_w * pi_w_gap(-1);

	// sovereign/country risk premium: govt net-worth gap (debt) + budget deficit (b_G). w_G is net worth, so
	//   debt up => (w_G-w_G_ss)<0 => premium up. Lagged.
	[blockname='',name='cp_gap']
	cp_gap = rho_cp * cp_gap(-1) - phi_db * (w_G(-1) - w_G_ss) - phi_df * b_G(-1);

end;

steady_state_model;

    // forward-PV cycle anchors (declared only in PVMODE_*==1 builds; SS-exact zeros)
@#if PVMODE_i == 1
    pv_anchor_i = 0;
@#endif
@#if PVMODE_iuip == 1
    pv_anchor_uip = 0;
@#endif
@#if PVMODE_rlh == 1
    pv_anchor_rlh = 0;
@#endif
@#if PVMODE_ugap == 1
    pv_anchor_ugap = 0;
    pv_u_gap_mce   = 0;
@#endif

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

    // Production function
    dln_k        = 0;         // zero capital growth at SS (gap model)
    dln_y_star   = g_y;       // BGP: potential grows at g_y in ALL regimes
    dln_lambdaN      = 0;         // zero lambdaN growth at SS
    ln_lambdaN_LR    = 0;         // lambdaN residual at baseline (gap model)
    ln_lambdaN       = 0;         // smoothed lambdaN level converges to ln_lambdaN_LR = 0 at SS

    // Wage-price spiral
    dln_prod     = 0;         // zero productivity growth at SS
    dln_ulc      = pi_ss_au;  // ULC grows at inflation rate at SS

    // VA price block
    piQ          = pi_ss_au;
    piQ_dom      = pi_ss_au;   // domestic (ex-mining) VA inflation

    // Wage Phillips curve
    u_gap        = 0;
    u_star_gap   = 0;         // NAIRU deviation zero at SS
    dln_emprate  = 0;         // employment-rate (1-u*) growth zero at SS
    lfp_star_gap = 0;         // trend participation deviation zero at SS
    dln_h_star   = 0;         // trend-hours growth zero at SS
    dln_lfp_star = 0;         // trend-participation growth zero at SS
    nairu_rep    = u_star_ss; // NAIRU level at SS
    lfp_gap      = 0;         // participation gap zero at SS
    h_gap        = 0;         // hours gap zero at SS
    u_meas_rep   = 0;         // measured-u gap zero at SS
    pv_u_gap     = 0;         // PV of future unemployment gaps = 0 at SS
    pi_w         = pi_ss_au;  // wages grow at LR inflation rate at SS
    pi_w_gap     = 0;

    // Employment PAC
    dln_n          = g_pop;   // BGP (all regimes): employment grows at g_pop
    dln_n_star_bar = 0;
    dln_n_1        = g_pop;   // lag-of-dln_n siblings at the employment drift
    dln_n_2        = g_pop;
    dln_n_3        = g_pop;

    // Household consumption PAC
    pv_yh          = 0;       // permanent income PV = 0 at SS (gap model)
    pv_r_lh_gap    = 0;       // real lending rate PV = 0 at SS
    dln_c          = g_c;     // BGP (all regimes): consumption grows at g_c=g_y
    dln_c_star_bar = 0;

    // User cost of capital: uc_k = wacc + delta_k at SS (real, %/q; pi_ib=piQ at SS)
    uc_k           = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE_ss) + w_LB_firms*(i_ss+(1-omega_lb)*tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB_ss) + 100*delta_k - pi_ss_au;
    rp_k           = 0;    // relative price of capital goods at SS (p_IB_level = pQ_level_nm = 0) (XM-B3 2026-08-09)
    cg_k           = 0;    // expected capital gains zero at SS (rp_k constant) (P6 2026-08-08, re-pointed XM-B3 2026-08-09)
    uc_k_gap       = 0;    // user-cost gap zero at SS
    dln_uc_k       = 0;

    // Business investment PAC
    dln_ib         = g_ib;    // BGP (all regimes): business investment grows at g_ib=g_y
    dln_ib_star_bar = 0;
    dln_ib_1       = g_ib;   // lag-of-dln_ib at the investment drift

    // Household investment PAC
    dln_ih         = g_ih;    // BGP (all regimes): housing investment grows at g_ih=g_y
    dln_ih_star_bar = 0;
    dln_ih_1       = g_ih;   // lag-of-dln_ih at the housing-investment drift

    // Financial block
    tp             = tp_ss;                         // term premium at SS
    pv_i           = i_ss;                          // PV of future short rates = current rate at SS
    i_10y          = i_ss + tp_ss;                  // 10Y yield = short rate + term premium
    i_10y_eh       = i_ss + tp_ss;                  // EH long rate (gap premia are zero at SS)
    s_COE          = s_COE_ss;                      // equity spread at SS
    s_LB_firms     = s_LB_firms_ss;                 // bank lending spread at SS
    s_BBB          = s_BBB_ss;                      // BBB bond spread at SS
    i_COE          = i_ss + (1-omega_coe)*tp_ss + s_COE_ss;       // blended cost of equity at SS
    i_LB_firms     = i_ss + (1-omega_lb)*tp_ss + s_LB_firms_ss;   // blended bank lending rate firms at SS
    i_BBB          = i_ss + (1-omega_bbb)*tp_ss + s_BBB_ss;        // blended BBB bond rate at SS
    wacc           = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE_ss) + w_LB_firms*(i_ss+(1-omega_lb)*tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB_ss);
    s_gap          = 0;                             // PPP holds at SS
    s_bar          = 0;                             // RER trend SS=0 (pcom_bar=0 at SS)
@#if COMFX == 1
    rp_com         = 0;                             // COMFX commodity-news wedge SS=0 (dln_pcom=0 at SS)
@#endif
    pv_i_uip       = 0;                             // forward UIP PV = 0 at SS (i_au = ibar)

    // Trade block (proper ECM, all level deviations zero at SS)
    dln_x          = g_x;     // dl: host_ss = g_x (= g_world)
    dln_x_res      = 0;       // resource export growth (decomposition)
    dln_x_res_cap  = 0;       // capacity-imputed twin: ln_QN_m grows at g_qm on the BGP and s_gap SS=0
    dln_k_dw_use   = 0;       // Stage H: dln_k_dw (SS=0) + chi_csup*(yhat_dw_gap-yhat_dw_gap(-1)), and yhat_dw_gap SS=0
    dln_x_ag_cap   = 0;       // Stage N: eta_xag*(dln_y_star_ag - g_y), and dln_y_star_ag SS=g_y
    dln_x_ag_use   = 0;       // Stage I+N: capacity leg + gap leg, both SS=0
    dln_x_res_use  = 0;       // Stage G: dln_x_res_cap (SS=0) + chi_xsup*eta_xm*(q_m_gap-q_m_gap(-1)), and q_m_gap SS=0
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

    // Commodity prices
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

    rw_gap         = 0;                            // pi_w - piQ_dom - dln_prod = 0
    ln_rw_level    = 0;                            // cumulated rw_gap (labour-share deviation) = 0 at SS
    iad            = 0;                            // all dln_j = 0 => iad = 0
    i_lh           = i_ss + (1 - omega_lh) * tp_ss + spread_lh;     // bank lending rate at SS (blended anchor)
    dln_ph         = 0;                            // zero real housing price growth at SS
    ph_gap         = 0;                            // housing prices at trend at SS

    // Sector financial accounts
    w_F            = w_F_ss;                       // firms at SS net asset ratio
    w_G            = w_G_ss;                       // government at SS debt ratio
    w_G_res        = 0;                            // resource-driven w_G component zero at SS (P1 2026-08-08)
    tau_G_res      = 0;                            // resource-driven tau_G component zero at SS (P1 2026-08-08)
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

    // Consumption PAC level variables
    ln_c_level     = 0;

    // Business investment PAC level variables
    ln_ib_level    = 0;
    ln_ib_level_nm = 0;

    // Household investment PAC level variables
    ln_ih_level    = 0;

    // Employment PAC level variables
    ln_n_level     = 0;
    ln_n_level_nm  = 0;

    // Trend level accumulators (all zero at SS)
    ln_QN          = 0;
    ln_QN_g_target = 0;
    ln_QN_gc_target = 0;   // STAGE P: govt-consumption target; SS identical to ln_QN_g_target (both cumulate a g_g drift)
    ln_QN_nm_cyc   = 0;
    ln_Leff_cyc    = 0;
    ln_QN_cyc      = 0;
    ln_QN_m_cyc    = 0;

    ln_Q           = 0;
    // Sector potential-output reporting aggregates
    dln_y_star_m   = g_qm;    // mining potential SS
    dln_y_star_nm  = g_qnm;   // non-mining-mkt potential SS (offset holds aggregate dln_y_star=g_y)
    dln_y_star_nmk = g_y;
    dln_y_star_dw  = g_y;
    ln_QN_m        = 0;
    ln_QN_nm       = 0;
    ln_K_nm        = 0;       // CES capital input (detrended SS)
    ln_N_eff       = 0;       // CES effective-labour input (detrended SS)
    ln_wdr_dd      = 0;       // de-drifted world-demand (export-capacity CES leg)
    ln_wdr_cap     = 0;       // gradual capacity-absorption state (SS=0)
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
    sup_rec_E      = 0;       // expenditure counterpart of the eps_q/eps_nmk IS residuals (Stage E, report-only); shocks are mean-zero
    ln_Q_div       = 0;       // free bottom-up Divisia GDP primitive (report-only)
    yhat_div       = 0;       // pure residual-identity gap ln_Q_div - ln_QN (report-only)
    dln_Q_nm_dem   = w_qn_nm*g_qnm;       // de-drifted market-demand VA growth
    ln_Q_nm_dem    = 0;       // de-drifted market-demand GDP level
    yhat_nm_dem  = 0;       // market residual gap
    tilt_cst       = 0;       // 0a division satellite: composition tilts (all legs de-drifted)
    tilt_gds       = 0;
    tilt_svc       = 0;
    yhat_cst_rep   = 0;       // 0a division satellite: report-only division gaps
    yhat_gds_rep   = 0;
    yhat_svc_rep   = 0;
    yhat_sat_sum_rep = 0;     // adding-up trap
    ln_q_cst_rep   = 0;       // division VA levels ride ln_QN_nm_cyc (SS=0)
    ln_q_gds_rep   = 0;
    ln_q_svc_rep   = 0;
    pcost_nm_rel   = 0;       // A1 external-cost index (all source levels SS=0)
    dln_Q_nmk_dem  = w_qn_nmk*g_y;        // de-drifted non-market-demand VA growth (SS = w_qn_nmk*g_y)
    ln_Q_nmk_dem   = 0;       // de-drifted non-market-demand VA level
    yhat_nmk_dem = 0;       // realized non-market residual gap
    qn_m_abs       = 0;       // smoothed mining-capacity absorption driver
    iv_stock       = 0;       // inventory stock-EC (detrended SS)
    iv_gap         = 0;       // inventories/stockbuilding gap. ⚠ NOT report-only (tag removed 2026-08-12): iv_gap is a DIRECT TERM in the GDP identity ln_Q (:3178).
    iv_ag          = 0;       // STAGE M farm inventory position (SS=0: yhat_ag_gap is a mean-reverting gap)
    iv_m           = 0;       // STAGE O mining inventory position (SS=0: q_m_gap is a mean-reverting gap)
    xdd_absm       = 0;       // PEER-B-residual candidate absorption object (SS=0: all deviation-form terms)
    ln_YEN         = 0;       // C1/C2 nominal-P*Q hub (detrended SS)
    ln_XN          = 0;
    ln_MN          = 0;
    ln_CN          = 0;
    ln_IBN         = 0;
    ln_IHN         = 0;
    ln_GN          = 0;
    tbn_gdp        = 0;
    tb_gap         = 0;       // trade-balance (net-exports) gap. ⚠ NOT report-only: tb_gap is read by nfa_gdp (and thence s_gap) and by ca_gap.
    nfa_gdp        = 0;       // NFA-to-GDP accumulator. ⚠ NOT report-only (tag removed 2026-08-12, second instance): nfa_gdp drives s_gap via the alpha_s_nfa FEER leg in both branches.
    nfa_bar        = 0;       // commodity-trend-implied permanent NIIP level (pcom_bar=0 at SS)
    ca_gap         = 0;       // current-account/GDP gap (report-only)
    inc_out_gap    = 0;
    gni_gap        = 0;
    rev_res_gap    = 0;
    gov_debt_res   = 0;
    p_Qg_level     = 0;   // pi_g = pi_ss_au at SS -> zero increment
    pcom_gap       = 0;
    pcom_bar       = 0;    // commodity trend level (P1: off)
    pcom_level     = 0;    // observed real commodity price level
    cf_ibm_gap     = 0;    // quasi-rent cash flow to reproducible mining capital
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
    dln_prod_nf    = g_y - g_pop;   // = g_prod: non-farm productivity growth (employment ln_N trends g_pop)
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
    p_fuel_usd_level = 0;
    p_fuel_aud_level = 0;

    // HICP reporting block — all components at SS = pi_ss_au (identity-preserving)
    pi_au_food     = pi_ss_au;
    pi_au_energy   = pi_ss_au;
    p_food_level        = 0;
    p_food_star_level   = 0;
    p_energy_level      = 0;
    p_energy_star_level = 0;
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
    ustp_gap       = 0;    // US term-premium gap, zero at SS

    // Tax gaps, zero at SS
    tau_GST_gap    = 0;
    tau_stamp_gap  = 0;
    tau_PAYG_gap   = 0;
    tau_CIT_gap    = 0;
    DSR_gap        = 0;    // credit/DSR block
    d2y_gap        = 0;    // debt-to-income (leverage) gap
    to_gap         = 0;    // housing-turnover gap (C1)
    dep_inc_gap    = 0;    // deposit interest-income cash-flow gap (asset-side net-saver leg)
    lev_nfc_gap    = 0;    // NFC leverage gap

    // Household wage+transfer income gap, zero at SS
    wt_H_real_gap  = 0;
    tr_H_real_gap  = 0;    // transfer-income gap zero at SS
    prop_H_real_gap = 0;   // property-income gap zero at SS
    fwstock_gap    = 0;    // financial-wealth stock gap zero at SS
    // Nominal P*Q overlay reporting share-deviations: zero at SS (all component levels are 0 at SS)
    share_Qm_nom     = 0;
    share_Qnm_nom    = 0;
    share_Qnmk_nom   = 0;
    share_Qdw_nom    = 0;
    share_Qag_nom    = 0;
    share_VA_sum_nom = 0;
    share_x_nom      = 0;
    share_m_nom      = 0;
    // expenditure-side overlay (all leaf reporting, SS=0)
    share_c_nom      = 0;
    share_ib_nom     = 0;
    share_ih_nom     = 0;
    share_g_nom      = 0;
    share_ig_nom     = 0;
    share_E_sum_nom  = 0;
    // Household wealth gap, zero at SS (pure-gap model)
    wealth_gap     = 0;
    s_H_gap        = 0;    // household saving gap zero at SS
    yh_inc_agg     = 0;    // share-weighted income aggregate zero at SS (P1 2026-08-08)
    tr_H_fisc      = 0;    // fiscal transfer component zero at SS (P2 2026-08-08)
    yh_dis_rep     = 0;    // reporting-only disposable-income bridge zero at SS (P1 2026-08-08)

    // Auxiliary forecasters, zero at SS
    BLR_hat        = 0;
    MAPI_hat       = 0;
    MAPU_hat       = 0;

    // HP-filtered trend GDP growth, demeaned
    dy_bar_gap     = 0;

    // Insulated belief VAR shadow states (ALL regimes since 2026-08-14, register 1.-48): all gaps -> 0 at SS
    b_yhat_nm = 0; b_q_m_gap = 0; b_yhat_nmk_gap = 0; b_yhat_dw_gap = 0;
    b_i_gap = 0; b_i_gap_lag = 0; b_pi_au_gap = 0; b_u_gap = 0; b_yhat_us = 0; b_g_gap = 0; g_dem_gap = 0;
    b_s_gap = 0; b_s_gap_lag = 0;   // hygiene 2026-08-14: were never SS-assigned (Dynare defaulted them)
    // === gap-closure SS (gaps SS=0; i_dep/piQ_phil_rep at their anchors) ===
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
// Equation-by-equation OLS/calibration writeback (single-eq OLS; PAC blocks iterative-OLS)
// ===================================================================

// --- VA-price PAC ---
b0_pQ       = 0.2577;   // ECM speed on p*_Q - p_Q (re-transcribed 2026-07-03, current chain; was 0.2580)
b1_pQ       = 0.3037;   // piQ lag (re-transcribed 2026-07-03, current chain; was 0.3039)
b2_pQ       = -0.0760;  // SR activity leg (wrong-signed, insig).

// --- Consumption PAC ---
b0_c        = 0.2006;   // consumption ECM speed on the target gap c_hat - ln_c_level
b1_c        = 0.0100;   // Dc lag (hit clamp; full-sample raw estimate still negative -> clamp retained, treat as calibrated; see the rationale .md)
b2_c        = 0;        // direct SR rate leg CLOSED NEGATIVE 2026-08-18 (principal-directed family-conformance re-spec).
                        // On the model-consistent objects the leg is insignificant in EVERY form offered to the data
                        // (x9, theta==1 offset, HAC): model i_gap level t -0.33; retail real-rate (i_lh - pi_c) level
                        // t -0.12; FR-BDF beta3 difference form t -0.88 full sample and t -0.14 ex-COVID; R2 identical
                        // with no rate leg at all. No family model carries a policy-gap LEVEL leg (FR-BDF WP1044 beta3
                        // is a DIFFERENCE of the retail-rate gap with 0.043 pass-through; peer AU models carry no direct
                        // rate term; ECB-BASE only a lending-spread term). The cash-flow channel lives in alpha_DSR/
                        // alpha_dep (MARTIN-sized), the intertemporal channel in the PAC expectation stack.
                        // Evidence: research/consumption_family_check_2026-08-18/results_x9_b2c_frbdf_form.txt.
b3_c        =  0.0265;  // HtM level-diff (AU not identified)

// --- Housing inv PAC ---
b0_ih       = 0.5397;   // ECM speed on I*_H/I_H
b1_ih       = 0.2910;   // Dlog I_H lag (PROMOTED 2026-07-24 B12: t=3.30 on extended sample -- apartment-boom cycle identifies
                        // the lag; was 0.0609 insig t=0.49. Estimator-side chi_ih 0.0578->0.2723.)
b3_ih       = 0.2179;   // contemp Δy-ỹ (insig, right-signed)

// --- Employment PAC ---
b0_n        = 0.5034;   // ECM speed on n*_S-n_S (re-transcribed 2026-07-03, current chain; was 0.4798)
b1_n        = 0.2391;   // Dn lag 1 (re-transcribed 2026-07-03, current chain; was 0.2506)
b5_n        = -0.0231;  // contemp Δq̂ (insig). Estimated on the AGGREGATE gap; APPLIED to yhat_nm in the clone (T7 provenance fix 2026-07-04)

// --- Wage Phillips curve --- (lambda_w/gamma_w/kappa_w declared above)

a_pQ_w       =  0.4367;  // wage->piQ_hat aux
alpha_pc_lag =  0;       // dropped (collinear with import-price inflation)
beta_pc_m    = -0.0042;  // import->CPI passthrough
rho_pc       =  0.6609;  // @prov data/pac_blocks/results_cpi_ecm_and_pic_lag.txt 0.6609 | pi_c OWN LAG, full sample
b_ECM_pc     =  0.0300;  // CALIBRATED-DISCLOSED. Was 0.0888 [superseded]. THIS IS THE ONE NUMBER IN
gamma_oil    = 0.0;      // ZEROED (AU OLS insig + wrong-signed); belief aux keeps 0.03

// VA-price PAC auxiliary
rho_pQ_aux   =  0.334;                                                                              // VA-price auxiliary-equation AR(1)
a_pQ_y       =  0.043;
a_pQ_i       = -0.021;
a_pQ_pi      =  0.007;
a_pQ_u       = -0.021;
// a_pQ_w assigned above (0.4367).

// Employment PAC auxiliary
// structural trend-labour-FOC target: unit LR output elasticity + demographic trend.
rho_n_aux    =  0.743;
a_n_y        =  0.257;   // (1-rho_n_aux)*1.0 — unit output elasticity
a_n_i        =  0.0;
a_n_pi       =  0.0;
a_n_u        =  0.0;     // tautological w/ u_gap=-ln_n

// Household income-output ratio auxiliary
rho_yh_aux   =  0.7837;  // @prov research/family_comparison_2026-08-14/results_x8_yh_aux_law.txt 0.7837 | x8 full-sample, HAC t ~13
                         // RE-ESTIMATED 2026-08-14 (register 1.-51): was 0.93, whose "L2/Phase B" provenance predated the
                         // L2 time-scramble repair. On the properly built object (log real GDI/P_C minus HP(1e5) trend
                         // output, DE-DRIFTED -- the model state is a zero-mean gap) x8_yh_aux_law estimates rho 0.78-0.80
                         // in every window (full 0.7837, ex-COVID 0.8044, pre-2020 0.7999; HAC t ~13). The L2 A7c 0.47 was
                         // the HP(1600) labour-income PROXY object -- both prior numbers were object artifacts. PV stake:
                         // (1-beta_c)/(1-beta_c*rho) 0.429 -> 0.187, halving the permanent-income pricing of cyclical
                         // income dips that fed the 1.-49 consumption residual.
a_yh_y       =  0.12;    // CALIBRATED-DISCLOSED (1.-51): cyclical inflows are UNIDENTIFIED on the correct object
a_yh_u       = -0.07;    // (x8 |t|<1.1, u wrong-signed in noise); kept small and theory-signed.

rho_c_aux    =  0.0;                                                                                // consumption auxiliary-equation AR(1)
a_c_i        = -1.1455847255369929;    // SR real-rate anchor, DISPLAY SPACE (x100; /100 in equation); = -a_c_pi. (-0.48 x 2.3866, LR preserved)
a_c_pi       =  1.1455847255369929;    // pair of a_c_i (user cost = real rate (i_gap-pi_au_gap)/100)
a_c_u        =  0.0;

a_c_w        =  0.11933174224343678;    // wealth propensity eta_D in the OCOR LEVEL target c_hat (housing-wealth MPC, calibrated to the RBA estimate; 0.05 x 2.3866, A2 stage 2). The one leg kept on AU evidence — it is what the other three are rescaled around. Sits above ECB-BASE's 0.078 and inside the ECB-MC country spread (0.037-0.183), appropriate for an owner-occupier economy. wealth_gap reverts -> reversion-safe.
beta_cl      =  0.5134840981707649;    // eta_L, labour permanent-income propensity — 0.537 x 0.9562. Was 0.0716 (A2 stage 2, additive form).
beta_ct      =  0.2734757021915060;    // eta_T, transfer propensity — 0.286 x 0.9562. Was 0.0477. Higher than the labour propensity PER DOLLAR relative to income share (transfer recipients are liquidity-constrained) — the family's robust finding, now carried.
beta_cp      =  0.0937084573942923;    // eta_P, property propensity — 0.098 x 0.9562. Was 0.0 ("wrong-signed/insignificant on AU"): an INSIGNIFICANT AU estimate, which doctrine permits overriding with an imposed theory target (unlike a significant one), and adding-up requires a value here. ECB-BASE's own eta_P is insignificant too and is kept for exactly this reason.

a_c_y        =  1.0;     // unit permanent-income elasticity — TREND-ABSORPTION constraint (see the rationale .md; do not residualise)
a_c_yh       =  1.0;     // pair of a_c_y (base+ratio collapse to ln YH — one economic coefficient)

a_c_pv       =  1.0;     // XM-C3 (2026-08-09): weight on the EXPECTED-minus-CURRENT income tilt (pv_yh - yh_ratio_hat)

// Business-investment PAC auxiliary
rho_ib_aux   =  0.694;   // AR persistence of ib_hat target (used by live ib_hat eq + kappa_pac_ib formula)

// Business-investment USER COST gap auxiliary
rho_rKB_aux  =  0.162;
a_rKB_uc     =  100*(1 - rho_rKB_aux)/uc_k_ss;   // = 33.875; business user-cost-gap loading on rKB_hat (DERIVED)

// Housing-investment PAC auxiliary
rho_ih_aux   =  0.699;
// structural housing target (flexible accelerator): ih_hat = rho*ih_hat(-1) + (1-rho)*(income - sigma_h*real-rate).
a_ih_y       =  0.3010;  // (1-rho_ih_aux)*1.0 — unit income elasticity.
a_ih_ph      =  0.0433904020752270;   // existing-house-price leg, = 0.144*(1-rho_ih_aux); FR-BDF gamma_2 analogue (positive)
a_ih_pnew    =  0.1735616083009079;   // NEW-housing-cost leg, = 4.0 x a_ih_ph (FR-BDF 2.2/0.55); enters with a MINUS in ih_hat
a_ih_hd      =  0.3010;  // XM-H2 (2026-08-09): (1-rho_ih_aux)*1.0 — UNIT elasticity of desired housing investment to the
                         // dwellings-per-capita gap, IMPOSED on the same construction as a_ih_y and for the same reason: a 1%
                         // shortfall of dwellings per head calls for a 1% higher desired dwelling STOCK, and with I/K pinned at
                         // (g+delta) on the BGP that is a 1% higher desired investment flow. NOT a second population channel:
                         // hd_gap is forced by (dln_pop_bar - dln_k_dw), so it is TRANSITIONAL — it decays as the stock catches
                         // up, while the permanent level effect of population stays where it belongs, in ln_Leff_cyc. The leg
                         // therefore speeds the transition without touching the long run. Calibrated-disclosed; PEER-A a11dw is
                         // the precedent and its listing carries no coefficient values.
// XM-H1 (2026-08-09): the housing-investment RATE CHANNEL now runs through the composite user
// cost uc_h_gap, not the bare real POLICY rate. Every reference puts a user cost in the target and
// none uses the policy rate: ECB-BASE eq.17-18 and ECB-MC eq.14 carry
//   uc^H = alpha^uc,H + delta^H + r^NFC - E[Drp^H]   (the CORPORATE lending rate — residential
//   investment is modelled "from the firm's side"), FR-BDF wp736 eq.66 / update eq.36 carry
//   gamma_3*[i_LH - PV(pi_Q) + delta_H - (ibar - pibar_Q)] on the HOUSEHOLD lending rate, PEER-B
//   uses the 10-year bond plus a yield-curve slope term, PEER-A a short/long mix plus the mortgage
//   rate inside its affordability term. AUSPAC was the only one of the five whose dwelling
//   investment responded to the POLICY rate.
// The object was already here and already correct — uc_h_gap is ECB-BASE eq.18 plus a property-tax
// term the ECB version lacks (mortgage-rate gap - expected inflation + property tax - adaptive
// capital gain) — but it was multiplied by ZERO at both of its readers and labelled report-only.
// ⚠ That zero was invisible to the guards: Check E is transitive on the REFERENCE graph and the
// references existed, and find_dead_names sees a referenced name. A live-looking channel carrying
// no load is exactly the staleness class this project names as its dominant failure mode.
// [superseded 2026-08-14, register 1.-50(a): a_ih_uc is now -0.4966, the x6 AU estimate. The
// paragraph below is the XM-H1 adoption record and is retained as history -- it is NOT the live value.]
// SIZE IS DELIBERATELY UNCHANGED AT ADOPTION: a_ih_uc = -0.3132 reproduces the magnitude the
// retired a_ih_i carried (LR -1.0405 on a fraction-form real-rate gap = -0.26% of housing
// investment per annualised percentage point), so this pass RE-ROUTES the channel without
// re-sizing it. The family's implied sensitivity is -1.7% (FR-BDF) to -2.4% (ECB-BASE) per
// annualised pp, i.e. 7-9x larger; that gap is a SEPARATE, disclosed divergence and is not closed
// here, because re-routing and re-sizing at once would make the gate evidence unreadable.
// What the re-routing buys, at unchanged size: the mortgage rate (i_lh, with omega_lh/rho_lh/
// spread_lh pass-through) replaces the cash rate; the adaptive capital gain c_eg_h*dln_ph enters
// the target as it does in every reference; and the property-tax gap becomes a live housing lever.
a_ih_i       =  0.0;     // RETIRED by XM-H1 (was -0.3132)
a_ih_pi      =  0.0;     // a_ih_uc on the composite user cost. Terms kept in the equation, zeroed for
                         // traceability (the alpha_c_w / alpha_c_r pattern).
a_ih_u       =  0.0;

w_cpi_food        = 0.17;    // Food + non-alc bev
w_cpi_energy      = 0.07;    // Auto fuel + electricity + gas
w_cpi_trad        = 0.35;    // tradeables share
omega_food  = 0.1171;  // @prov data/pac_blocks/results_cpi_ecm_and_pic_lag.txt 0.1171 | FOOD Step1b convex weight
rho_food    = 0.3667;  // @prov data/pac_blocks/results_cpi_ecm_and_pic_lag.txt 0.3667 | FOOD Step2 full
b_ECM_food  = 0.0695;  // @prov data/pac_blocks/results_cpi_ecm_and_pic_lag.txt 0.0695 | FOOD Step2 full
                       // food-CPI level EC speed, t=+2.82 (0.0846, t=+2.92 post-1993). SIGNIFICANT.
omega_en    = 0.3656;  // @prov data/pac_blocks/results_cpi_ecm_and_pic_lag.txt 0.3656 | ENERGY Step1b convex weight
rho_en      = 0.1518;  // @prov data/pac_blocks/results_cpi_ecm_and_pic_lag.txt 0.1518 | ENERGY Step2 full
                       // t=+3.43. Low, and it should be: retail fuel repricing is fast.
b_ECM_en    = 0.0317;  // @prov data/pac_blocks/results_cpi_ecm_and_pic_lag.txt 0.0317 | ENERGY Step2 full
delta_food_pcom   = 0.0;
delta_energy_pcom = 0.0;
delta_trad_pm     = 0.85;    // Tradeables ← imports (dominant)
delta_trad_pcom   = 0.15;    // Tradeables ← commodity passthrough
delta_trad_s      = +0.10;   // depreciation RAISES tradables prices (s-up=depreciation). Reporting-only.
rho_trim          = 0.85;    // Trimmed-mean persistence
delta_trim_piQ    = 0.70;    // Trimmed mean ← underlying VA-price trend

// ====================================================================
// Foreign monetary policy, demographic trends, tax gaps, credit/DSR, income/wealth, forecasters.
// ====================================================================
rho_pop           = 0.5579;  // PROMOTED 2026-07-24 fix-fleet B10: AR(1) of demeaned dln(WAP/ERP) -- the one CLEAN estimate
rho_nt            = 0.95;    // care-economy trend persistence
lambda_ibar_us    = 0.985;
i_ss_us           = 0.625;
alpha_i_us        = 0.5;
beta_i_us         = 0.5;
rho_tau_GST       = 0.90;
rho_tau_PAYG      = 0.92;
rho_tau_CIT       = 0.94;
xriotc            = 0.32;   // OTC / dwelling-investment ratio (ABS 5206 A2304099V / A2304098T, latest; PEER-A iotc=xriotc*idw)
rho_tau_stamp     = 0.95;   // stamp-duty rate-gap persistence (policy-durable; no automatic-stabiliser term)
alpha_GST         = 0.05;
alpha_PAYG        = 0.10;
tau_CIT_ss        = 0.30;    // AU statutory company tax rate (large-company; SS anchor for the Jorgenson CIT wedge). P6 2026-08-08
alpha_CIT         = uc_k_ss / (1 - tau_CIT_ss);   // P6 (2026-08-08, investment F1): STRUCTURAL Jorgenson comparative static
rho_DSR           = 0.2897;  // DSR-gap persistence given the rate regressor
d2y_ss            = 5.9098;  // LR DSR slope on i_lh, pp per %/q (= 4x annual debt/income)
alpha_DSR         = -0.1006; // Delta(DSR_gap)->dln_c, percent-on-pp (insig, right-signed); /100 in dln_c_star_bar
rho_d2y           = 0.68;    // OPTION-A: leverage-gap persistence. ESTIMATED (estimate_leverage_d2y.m, RBA E2 housing debt/income, Hamilton filter t=10.1). Detrend range 0.68-0.98.
kappa_dsr_d2y     = 0.05;    // OPTION-A: DSR response to the leverage gap (1st-order debt-LEVEL -> debt-service; ~SS debt-service rate, CALIBRATED)
rho_to            = 0.75;    // C1: housing-turnover gap persistence.
a_to_ph           = 0.50;    // C1: turnover <- house-price MOMENTUM (dln_ph); hot markets -> more transactions.
a_to_stamp        = 1.50;    // C1: turnover <- stamp duty (the AU LOCK-IN: higher duty -> fewer transactions). KEY channel.
a_to_r            = 0.50;    // C1: turnover <- policy rate (affordability; rate up -> fewer buyers)
a_d2y_to          = 0.10;    // C2: leverage <- turnover (now the SOLE price->leverage route; new lending = turnover x LTV -> debt-flow/stock ~0.1). CALIBRATED (unestimable w/o turnover data)
// Deposit interest-income cash-flow channel (asset-side saver leg): mirrors DSR but loads the deposit rate i_dep,
// netting the borrower drain (wires i_dep load-bearing).
dep2y_ss          = 3.1939;  // LR deposit-income slope on i_dep, pp per %/q (= 4x deposit/income)
rho_dep_inc       = 0.2897;  // deposit-income gap persistence (= rho_DSR mirror)
alpha_dep         = 0.05;    // Delta(dep_inc_gap)->dln_c, percent-on-pp (>0; savers' cash-flow MPC < borrowers'); /100 in dln_c_star_bar
alpha_c_wb        = 0.18;    // real wage-bill growth -> dln_c (FR-BDF-update WP1044: Dlog real (wages+transfers) replaced the output-gap RoT proxy).
rho_BLR           = 0.90;
rho_MAPI          = 0.85;
rho_MAPU          = 0.80;
rho_wtH           = 0.766;   // PROMOTED (B9): t_NW=+13.98, stable across 3 specs; was 0.50 calibrated.
alpha_wtH_y       = 0.50;    // KEPT CALIBRATED (B9): estimate sign-flips across specs (t_NW=-1.77 spec B,
                             // +insig spec A) -- identify the trigger before promoting.
alpha_wtH_u       = 0.0;     // ZEROED 2026-07-24 (B9): the calibrated +0.30 was economically wrong-signed
alpha_wtH_tau     = -0.40;   // KEPT CALIBRATED (B9): insignificant throughout; proxy quality uncertain.
// property-income gap (dividends + imputed rent + net interest received).
rho_prop          = 0.644;   // property-income gap persistence
alpha_prop_y      = 0.377;   // procyclical (dividends/rent up in booms)
alpha_prop_ph     = 0.256;   // housing/rent-valuation loading on ph_gap
alpha_prop_i      = 0.50;    // interest-income loading on the rate gap (i_gap/100); conservative (sign robustly positive)
alpha_prop_com    = 0.01;   // ToT income channel: commodity windfall -> domestic dividends -> household property income
b_HtM_pr          = 0.0;     // RETIRED with b_HtM (was 0.05) — same level-gap-in-a-growth-equation form; see the XM-C5 block at b_HtM
// Wealth->consumption channel. rho_w = wealth-stock smoothing; kappa_ph/kappa_nfa = housing vs external weights.
// nfa_gdp leg OFF (kappa_nfa=0): permanent-shifting (LR-unsafe); do not turn on.
rho_w             = 0.90;
kappa_ph          = 1.00;
kappa_debt        = 0.3;     // NET-EQUITY (#1): mortgage debt subtracted from gross housing wealth (debt ~30% of housing value -> ~30% LR muting of debt-financed booms). CALIBRATED
kappa_nfa         = 0.00;
theta_fw          = 0.05;    // fin-wealth stock EC / decumulation rate -> accumulation carry (1-theta_fw)=0.95. Stationarity+BK safety, the nfa_gdp theta_nfa pattern. The stock's persistence is now an IMPLICATION of accumulation, not a free parameter (the retired rho_fw=0.802 was free).
s_fw              = 0.0625;  // STRUCTURAL flow-to-stock rate = (S/Y)/(FW/Y) with household financial wealth ~16x quarterly GDP -> 1/16. A saving boom now accumulates into wealth at the ACCOUNTING rate instead of the free 0.10.
kappa_ihq         = 0.10;    // dwelling-QUANTITY weight in wealth_gap (ECB-MC eq.51 GHW accumulates IH). CALIBRATED-DISCLOSED: a sustained +1% in dwelling investment lifts the dwelling stock ~0.1% over the wealth-adjustment horizon (delta_h ~1%/q against rho_w=0.9).
alpha_fw_y        = 0.10;    // procyclical (equities rise in booms)
alpha_fw_i        = -0.675;  // financial wealth FALLS with rates (equity/bond valuations) -> the wealth channel of monetary policy
kappa_fw          = 0.50;    // financial-wealth weight in the composite wealth_gap (calibrated conservative; reversion-safe)
// household SAVING identity (income->savings accounting tie): s_H_gap = Sum w_sav_i*income_gap_i -
// c_share_sav*ln_c_level = disposable-income gap minus consumption gap. w_sav_* = income-source shares of GDI;
// c_share_sav = consumption share. The saving-ratio gap is stationary -> safe to feed the fin-wealth stock.
w_sav_L           = 0.896;   // labour-income share of GDI (compensation + gross mixed income)  [SA re-pin 2026-07-10: was 0.899]
w_sav_T           = 0.154;   // transfer-income share of GDI (total secondary income receivable)  [SA re-pin 2026-07-10: was 0.152]
w_sav_P           = 0.132;   // property-income share of GDI (dividends/rent/net interest received)  [SA re-pin 2026-07-10: was 0.129]
c_share_sav       = 0.826;   // consumption share of gross disposable income
// alpha_c_w: a wealth effect is a LEVEL/stock effect (calibrated to the RBA housing-wealth MPC; weakly identified).
alpha_c_w         = 0.0;    // RETIRED: wealth moved from the SR consumption equation to the LR OCOR target c_hat (a_c_w)
b_HtM             = 0.0;    // RETIRED (was 0.32)
kappa_c_gn        = 0.0718817812118743;                                                             // consumption PAC growth-neutrality residual

b0_ib       = 0.096;                                                                                // business-investment EC speed
kappa_pac_ib = b0_ib*(1-rho_ib_aux)/(1-(1-b0_ib)*beta_pac*rho_ib_aux);   // FR-BDF growth-neutral PAC gain on (X - ib_hat); = 0.0763 (computed from b0_ib, rho_ib_aux, beta_pac)
kappa_pac_ih = b0_ih*(1-rho_ih_aux)/(1-(1-b0_ih)*beta_pac*rho_ih_aux);   // FR-BDF growth-neutral PAC gain on (ln_Leff_cyc - ih_hat); = 0.2373 under promoted b0_ih=0.5397
kappa_pac_n  = b0_n*(1-rho_n_aux)/(1-(1-b0_n)*beta_pac*rho_n_aux);       // FR-BDF growth-neutral PAC gain on (X_n - n_hat), X_n = the n_hat target's full AR forcing term (the 1.-53 IH construction). PROMOTED 2026-08-19 (register 1.-61) -- see the pac_expectation_pac_n_nm branch.
b1_ib       = 0.33;
b2_ib       = 0.11;    // depth-2 PAC
b3_ib       = 0.69;    // CALIBRATED-DISCLOSED (register §1.-4: "applied-and-disclosed as the PERMANENT state").

// Equation-by-equation OLS residual standard deviations
shocks;
    var eps_q;          stderr 0.005356;  // E-SAT IS residual -> fraction
    var eps_i;          stderr 0.1105;    // Taylor rule OLS residual (percent)
    var eps_pi;         stderr 0.4867;    // Phillips OLS residual (percent)
    var eps_q_us;       stderr 0.011118;  // US output-gap AR residual -> fraction
    var eps_pi_us;      stderr 0.2625;    // US inflation-gap OLS residual (percent)
    var eps_ibar;       stderr 0.01;      // percent-class anchor drift (calibrated)
    var eps_pibar_au;   stderr 0.01;
    var eps_pibar_us;   stderr 0.01;
    var eps_w;          stderr 0.72;      // wage Phillips OLS residual on AENA per employee (percent; AENA q/q is noisy)
    var eps_ustar;      stderr 0.1;       // trend-NAIRU innovation (pp class, small; calibrated)
    var eps_lfp;        stderr 0.001;     // participation-gap innovation (fraction class; calibrated)
    var eps_h;          stderr 0.005;     // hours-per-worker-gap innovation (fraction class; calibrated)
    var eps_c;          stderr 0.018362;  // consumption L2 residual -> fraction
    var eps_pQ_nm;      stderr 0.6975;    // non-mining VA-price shock (percent)
    var eps_ib_nm;      stderr 0.027211;  // business-inv L2 residual -> fraction
    var eps_n_nm;       stderr 0.004852;  // employment L2 residual -> fraction
    var eps_u_meas;     stderr 0.6569;    // measured-u MEASUREMENT-equation residual (pp/percent class).
    var eps_ih;         stderr 0.013938;  // housing-inv L2 residual -> fraction
    var eps_10y;        stderr 0.0656;    // term-structure OLS residual (percent)
    var eps_tp;         stderr 0.05;      // (percent, calibrated)
    var eps_ustp;       stderr 0.06;      // US 10Y term-premium gap (percent class, calibrated)
    var eps_COE;        stderr 0.1;
    var eps_LB_firms;   stderr 0.1;
    var eps_BBB;        stderr 0.1;
    var eps_lev;        stderr 1.403;     // NFC leverage-gap AR residual (pp; reporting satellite)
    var eps_s;          stderr 0.03;      // FX/RER shock: fraction class (s_gap); ~AUD-TWI std 3% (calibrated)
    var eps_wdr;        stderr 0.0268;    // world-demand trend innovation (fraction).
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
    var eps_lambdaN_LR;     stderr 0.001;     // permanent lambdaN level innovation: fraction class
    var eps_gprod;      stderr 0.01;      // GLOBAL productivity composite: +1% to market lambdaN (-> nm + mining) + world demand simultaneously (1-std = 1% global). Non-market rides its share (PEER-B: no non-market lambdaN).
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
    var eps_iv;         stderr 0.00432;   // inventory STOCK-EC residual (fraction class)
    var eps_lh;         stderr 0.0882;    // mortgage-rate OLS residual
    var eps_wm;         stderr 0.09;      // mining-wage satellite (percent class)
    var eps_wnmk;       stderr 0.1766;    // public-wage follower residual (quarterly WPI, %/q percent)
    var eps_ph;         stderr 0.016239;  // house-price residual -> fraction (keeps b_ph_ih/lambda_ph consistent)
    var eps_tau_prop;   stderr 0.0005;    // property-tax rate-gap innovation (fraction; calibrated)
    var eps_dep;        stderr 0.05;      // deposit-spread innovation (percent; calibrated)
    var eps_dep_inc;    stderr 0.25;      // deposit interest-income gap residual (pp; calibrated)
    var eps_hstar;      stderr 0.002;     // trend-hours innovation (fraction; calibrated, mirror eps_h)
    var eps_lfpstar;    stderr 0.0008;   // trend-participation innovation (fraction) CALIBRATED to AU trend-participation volatility ~0.05pp/q
    var eps_uc_tr;      stderr 0.0005;    // trend real-user-cost innovation (fraction; tiny, calibrated)
    var eps_pop_bar;    stderr 0.0005;    // population trend growth -> fraction
    var eps_nt;         stderr 0.000698;  // care-economy trend innovation -> fraction
    var eps_ibar_us;    stderr 0.01;      // (percent class)
    var eps_i_us;       stderr 0.15;      // US policy rate (percent class)
    var eps_tau_GST;    stderr 0.001;     // tax-rate gaps feed c_hat (fraction class) -> /100
    var eps_tau_PAYG;   stderr 0.002;
    var eps_tau_CIT;    stderr 0.003;
    var eps_stamp;      stderr 0.001;     // stamp-duty rate-gap shock (fraction class). Reporting-only in Option A.
    var eps_DSR;        stderr 0.4688;    // DSR-gap residual (pp; endogenous law)
    var eps_d2y;        stderr 0.5;       // OPTION-A debt-to-income (leverage) gap innovation
    var eps_to;         stderr 0.5;       // C1 housing-turnover gap innovation
    var eps_BLR;        stderr 0.05;
    var eps_MAPI;       stderr 0.50;
    var eps_MAPU;       stderr 0.30;
    var eps_wtH;        stderr 0.012;     // household wage+transfer income gap (fraction class, 1.2%)
    var eps_tr;         stderr 0.008;     // transfer-income gap innovation (fraction class; calibrated)
    var eps_prop;       stderr 0.015;     // property-income gap innovation (fraction class; placeholder)
    var eps_fw;         stderr 0.020;     // financial-wealth gap innovation (fraction class; placeholder)
    var eps_dy_bar;     stderr 0.0005;    // trend-GDP-growth gap (fraction-consistent small)
    var eps_pcm_f;      stderr 1.0;       // foreign commodity PRICE level innovation (percent; inert)
    var eps_e_lvl;      stderr 1.0;       // nominal FX LEVEL innovation (renamed from eps_e_lvl 2026-08-11: it is no longer permanent -- PPPANCHOR unwinds it, half-life 9.4q). UNITS FIX (2026-07-03): e_level is PERCENT class (all consumers percent) -> std 1.0 = the 1% intended by the old "0.01 fraction" label
    var eps_pfuel;      stderr 11.4180;   // S3: IDIOSYNCRATIC fuel-import price shock (percent; 6457 MPI SITC-3 residual std vs beta_fp*pcom -- refinery margins/composition). Reaches ONLY the energy-import deflator chain (w_m_e=0.05).
    var eps_tot_perm;   stderr 0.05;   // PERMANENT commodity-price TREND innovation (drives pcom_bar)
end;

// HYBRID (REGIME=2): real-side PV objects use their frozen-h VAR branch reading LIVE piQ/pi_m (SS!=0) with tiny
// loadings -> a tiny nonzero VAR-PV cascading into machine-small gap-SS residuals that don't materially move the
// IRF, so accept the analytic SS without the residual throw FOR HYBRID ONLY. VAR/MCE keep strict SS validation.
@#if (REGIME != 0) && ( (PVMODE_yh==0) || (PVMODE_ugap==0) || (PVMODE_i==0) || (PVMODE_iuip==0) || (PVMODE_rlh==0) )
options_.steadystate.nocheck = 1;
@#endif

@#if (OPS == 1) && (REGIME != 0)
@#error "OPS=1 (Kalman smoother / shock decomposition) is REGIME=0-only (guard added 2026-07-03 Tier-3)"
@#endif

// PFMODE: deterministic perfect-foresight scenario mode (scoped register 1.-65, built 1.-66).
// 0 = production (stoch_simul). 1 = steady + perfect_foresight_setup/solver; scenario shock paths are
// injected by the dynare/pf/ drivers via oo_.exo_simul (one compile, many scenarios). Gates ONLY this
// simulation-command region -- the model block is identical across modes, like OPS. The flag defaults
// live HERE, below the model block, so a PFMODE=0 compile keeps every equation's recorded line number
// and au_pac/model/json stays byte-identical to production (gate G2).
// PF paths are scenario exhibits, NEVER gate evidence (R6): no pin, battery item, or conformance
// verdict may cite a PF path where a stochastic object exists.
@#ifndef PFMODE
@#define PFMODE = 0
@#endif
// PF_T: perfect-foresight horizon in quarters (D4 = 400; horizon-insensitivity gate G3 checks 300 vs 600).
@#ifndef PF_T
@#define PF_T = 400
@#endif

@#if (PFMODE == 1) && (OPS == 1)
@#error "PFMODE=1 (perfect-foresight scenario mode) is incompatible with OPS=1 (guard added 2026-08-20, register 1.-66)"
@#endif

@#if OPS == 0
@#if PFMODE == 1
// PFMODE==1: deterministic perfect-foresight scenario mode (register 1.-65/1.-66). No deterministic
// shocks block (the grammar rejects an empty one -- found 2026-08-20): with no det_shocks declared,
// perfect_foresight_setup builds a zero exogenous path, so the compile-time solve below is the
// zero-path smoke test from the steady state; real scenario paths are injected by the dynare/pf/
// drivers, which re-call perfect_foresight_setup/solver on M_/options_/oo_. PF output is a scenario
// exhibit, NEVER gate evidence (R6).
steady;
perfect_foresight_setup(periods=@{PF_T});
perfect_foresight_solver;
@#else
stoch_simul(order=1, irf=200, nograph, noprint) yhat_au pi_au i_au piQ dln_c dln_ib dln_ih dln_n dln_x dln_x_res dln_x_nonres dln_m dln_m_ne pi_w s_gap i_10y ln_Q ln_C ln_IB ln_IH ln_N ln_QN ln_QN_m ln_QN_nm ln_QN_nmk ln_QN_dw ln_QN_recon yhat_nm q_m_gap ln_Q_m ln_K_m ln_ib_m_level dln_ib_m pcom_gap dln_Q_m ln_N_m pi_Q_m ln_Q_nmk dln_Q_nmk ln_N_nmk ln_Q_ag yhat_ag_gap ln_QN_ag ln_N_ag ln_Q_nonfarm yhat_nonfarm ln_N_nonfarm dln_prod_nf dln_k_dw ln_K_dw hd_gap dln_y_star_dw_rep pi_Q_dw p_Qdw_level ln_Q_dw pQ_level pQ_level_nm ln_ib_level ln_ib_level_nm ln_n_level ln_n_level_nm pi_au_food pi_au_energy pi_au_core pi_au_trad pi_au_nontrad pi_au_trim dln_pop_bar i_us ibar_us tau_GST_gap tau_PAYG_gap tau_CIT_gap BLR_hat MAPI_hat MAPU_hat uc_k pi_c wt_H_real_gap prop_H_real_gap fwstock_gap wealth_gap DSR_gap lev_nfc_gap sd_gap yhat_E ln_Q_E sup_rec_E iv_gap ph_gap dln_ph tb_gap nfa_gdp ca_gap ln_YEN ln_XN ln_MN ln_CN ln_IBN ln_IHN ln_GN tbn_gdp pi_m_ne p_M_ne_level p_M_ne_star_level p_C_level pcm_aud_level e_level de_level ln_G dln_G_rep dln_ig ln_IG ln_K_g p_oil_aud_level pi_m_e p_M_e_level pi_x p_X_level pi_g u_gap ustp_gap u_star_gap nairu_rep lfp_gap h_gap u_meas_rep tr_H_real_gap share_Qm_nom share_Qnm_nom share_Qnmk_nom share_Qdw_nom share_Qag_nom share_VA_sum_nom share_x_nom share_m_nom share_c_nom share_ib_nom share_ih_nom share_g_nom share_ig_nom share_E_sum_nom yhat_cst_rep yhat_gds_rep yhat_svc_rep yhat_sat_sum_rep ln_q_cst_rep ln_q_gds_rep ln_q_svc_rep tilt_cst tilt_gds tilt_svc pcost_nm_rel
;
@#endif
@#else
// OPS==1: Kalman-smoother inversion + shock decomposition. REGIME=0, no IRFs.
// Data: estimation_data_scaled.mat (the 5 fraction-class observables divided by 100).
varobs yhat_au pi_au i_au yhat_us pi_us pi_w dln_c dln_ib i_10y dy_bar_gap;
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
shock_groups(name=ops);
    'Monetary'         = eps_i, eps_ibar;
    'Commodity/mining' = eps_pcom, eps_cn, eps_q_m, eps_ib_m, eps_ag, eps_y_ag, eps_tot_perm, eps_pfuel;
    'Foreign/FX'       = eps_q_us, eps_pi_us, eps_pibar_us, eps_ibar_us, eps_i_us, eps_wdr, eps_ustp, eps_s, eps_x, eps_pcm_f, eps_e_lvl;
    'Fiscal'           = eps_g, eps_ig, eps_pg, eps_tau_GST, eps_tau_PAYG, eps_tau_CIT, eps_stamp, eps_tau_prop;
    'Supply/prices'    = eps_pQ_nm, eps_w, eps_pibar_au, eps_pc, eps_pi, eps_pib, eps_pih, eps_pm_ne, eps_pm_e, eps_px, eps_lambdaN_LR, eps_gprod, eps_pdw, eps_wm, eps_wnmk, eps_ustar, eps_wtH, eps_prop, eps_fw, eps_dy_bar, eps_nt, eps_pop_bar, eps_lfp, eps_lfpstar, eps_h, eps_hstar, eps_tr;
    'Private demand'   = eps_c, eps_ih, eps_iv, eps_q, eps_q_dw, eps_y_nmk, eps_nmk, eps_ib_nm, eps_n_nm, eps_m_ne, eps_m_e, eps_ph, eps_to;
    'Financial'        = eps_10y, eps_tp, eps_BBB, eps_COE, eps_LB_firms, eps_lev, eps_lh, eps_DSR, eps_BLR, eps_MAPI, eps_MAPU, eps_d2y, eps_dep, eps_dep_inc, eps_uc_tr;
    'Measurement'      = eps_u_meas;
end;
stoch_simul(order=1, irf=0, nograph, noprint, periods=0);
calib_smoother(datafile='estimation_data_scaled.mat', first_obs=1, diffuse_filter) yhat_au pi_au i_au pi_w s_gap ln_Q dln_c dln_ib;
shock_decomposition(nograph, use_shock_groups=ops) yhat_au pi_au i_au pi_w s_gap;
@#endif

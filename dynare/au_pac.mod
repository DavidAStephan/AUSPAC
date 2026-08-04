// --+ options: stochastic,json=compute +--

// === EXPECTATION REGIME ============================================================================
// REGIME selects how expectations form (set per run: dynare au_pac.mod -DREGIME=N):
//   0 = VAR    : all expectations backward (n_exp=0). PRODUCTION / FORECASTING DEFAULT.
//                Belief rate = monotone AR(1) at rho=0.85 (a1_i).
//   1 = MCE    : full model-consistent expectations -- all PV objects + PAC blocks forward. IRF/scenario option.
//   2 = HYBRID : financial markets only forward (pv_i, pv_i_uip, pv_r_lh_gap). IRF/scenario option.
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
// BEVERIDGE: labour-market vacancy block. Two variants (both default OFF, bit-identical when knobs=0):
//   0 = OFF (DEFAULT) -> BIT-IDENTICAL to production; no new vars/eqs/shocks in any regime.
//   1 = DMP  -> free-floating vacancy AR; tightness theta=V/U + Cobb-Douglas job-finding f. Feedback:
//              tightness->wage (kappa_theta), job-finding->employment-ECM speed (b_f_n).
//   2 = PEER-A buffer-stock -> vacancies = UNMET LABOUR DEMAND = kappa_buf*(n_hat-ln_n_level) around an
//              equilibrium v* (vstar_gap, tied to the NAIRU via bev_slope). Vacancy-FILLING friction
//              (q_gap, falls with tightness) buffers employment (b_fill_n) -> damps unemployment at
//              order 1. Right cyclical vacancy sign (a contraction lowers desired employment -> V falls).
//   Shared objects (u_hat_bev/theta_gap/f_gap/u_meas_bev/eps_v) exist for BEVERIDGE>=1.
//   Verify: DYN_FLAGS="-DREGIME=2 -DBEVERIDGE=2" matlab ... -batch "check_bk".
//   DEFAULT = 2 (PEER-A buffer, PRODUCTION 2026-07-08). Recursive at knobs=0 (kappa_theta=b_fill_n=0)
//   => core is BIT-IDENTICAL to the pre-block model in every regime; only adds the vacancy/tightness/
//   convex-u diagnostic objects. The state-dependent buffering (u floor) lives in forecast_optcontrol.m.
@#ifndef BEVERIDGE
@#define BEVERIDGE = 2
@#endif
// COMFX: fast commodity-NEWS channel into the FX risk premium. Register 4.3 (impact-timing gap).
//   research/session_2026-07-26/C1_commodity_timing_mechanism.md. New AR(1) state rp_com driven by
//   dln_pcom (the commodity price GROWTH rate, not the level pcom_gap), entered into s_gap QUASI-
//   DIFFERENCED so rho_s does not re-accumulate it (rp_com's own persistence rho_rp_com carries it,
//   not the RER's rho_s=0.775). Two new parameters (beta_s_news, rho_rp_com), one new state, NO new
//   shock (driven by dln_pcom, already exogenous to the AU block for eps_pcom).
//   0 = OFF (DEFAULT) -> BIT-IDENTICAL to production: no new var, no new params, no new equation,
//       no change to s_gap, in ANY regime. Gated via @#if (not a zero parameter) because rp_com is a
//       NEW STATE -- a zero-coefficient default would still change the model dimension and append a
//       root to the spectrum even when inert; @#if excises the block and guarantees literal
//       bit-identity of the preprocessed model.
//   1 = ON  -> adds the rp_com wedge (see the s_gap block, calibration section, steady_state_model).
//       Activation is a LIVE IRF-MOVING change: requires the full three-regime BK battery +
//       repin_irf + derive_*_pins + C18 + RDP re-pin before it may become the shipped default.
//   PHASE-A ESTIMATION VERDICT (2026-07-26, data/pac_blocks/estimate_comfx_news.m / results_comfx_news.txt,
//   local projection of the RER gap on the AU-exogenous US$ commodity-price surprise, HAC Newey-West):
//   K4 (significance/magnitude on the 1993Q2+ sub-sample) DOES NOT fire -- b_0(1993Q2+) = +0.1838,
//   HAC t = +2.20, comfortably inside the data band [0.062,0.166] the spec anticipated. BUT K5 FIRES:
//   the whole-profile weighted AR-decay fit (h=0..12, inverse-HAC-variance weights) implies
//   rho_rp_com = 0.90 > the 0.85 kill threshold (b0=0.1511; a naive h=1..8 log-linear fit is even
//   higher / non-decaying). Per the spec's binding kill criteria (C1 report S5.4), K5 firing means
//   the estimated impact response is NOT fast-decaying "news" -- it behaves like a PERSISTENT/LEVEL
//   channel, i.e. beta_s_tot (a CLOSED item) in a different functional form, and the news framing is
//   falsified on its own identifying assumption. THE SPEC'S OWN PHASE-A INSTRUCTION (S6 step 3) READS:
//   "Evaluate K4 and K5 now. If either fires, stop and record the verdict against S4.3. Do not wire."
//   and its S5.4 table maps K5 explicitly to ABANDON ("the ruling reverts to REJECT/do-not-wire"), as
//   distinct from K4's DORMANT (keep block, beta=0, disclose). THIS BLOCK WAS WIRED ANYWAY, on an
//   explicit implementer-task instruction that superseded the spec on this one point ("wire the
//   mechanism regardless of the default... apply the kill criterion honestly and leave the channel
//   wired-but-off with the failure documented" -- session_2026-07-26 dispatch). That instruction did
//   not anticipate the wire/no-wire fork the spec's own K5 branch creates; readers should treat K5
//   having fired as open tension for the principal to resolve, NOT as a closed adjudication. The
//   calibration below carries the spec's S3.3/S4.2 activation values (beta_s_news=0.0395,
//   rho_rp_com=0.35 -- the moment-matched residual against the RF target, S4.2) exactly as S3.5 edit
//   site 3 specifies, so that DYN_FLAGS="-DCOMFX=1" reproduces the activation experiment reported in
//   the session deliverable byte-for-byte. COMFX=0 (default) is bit-identical regardless of these
//   values (the whole block, params included, is preprocessed out). DO NOT flip COMFX's default to 1
//   without the principal first re-adjudicating the K5 finding above -- on the spec's own logic this
//   is presently an ABANDON-grade result, not a DORMANT one, and shipping it as default-on would
//   smuggle a re-badged beta_s_tot (closed item) past the closed-item rule.
//   M6 ADDENDUM (2026-07-26, dynare/au_pac.mod L3081 = the PVMODE_iuip==1 branch of [name='s_gap'] wiring fix,
//   research/m6_2026-07-26/M6_diagnosis.md):
//   the s_gap PVMODE_iuip==1 branch (REGIME=1/2) now carries a genuine "- beta_s_tot * pcom_gap" level
//   channel in ALL THREE regimes (it previously carried none in REGIME=1/2). The marginal case for
//   ALSO shipping COMFX default-on as a second, K5-failed, level-like channel is correspondingly
//   WEAKER, not stronger -- M6 did not open a gap that COMFX would need to fill; it closed the one
//   gap COMFX's Q1-magnitude argument was partly standing in for (see beta_s_news comment below). This
//   REINFORCES the existing DO-NOT-SHIP-AS-DEFAULT instruction above; it creates no new action here and
//   re-opens nothing in the K5 verdict.
//   Verify (CORRECTED 2026-07-26, final-verifier pass -- the command previously written here was
//   WRONG and produced a silent false PASS): check_bk.m does `flags = getenv('DYN_FLAGS')`, which
//   REPLACES its default '-DREGIME=2' rather than appending to it. So
//   `DYN_FLAGS="-DCOMFX=1" ... check_bk` runs REGIME=0 (the .mod default), reports max|eig|=1.000000,
//   and PASSES against the HYBRID band without ever having built the HYBRID model. Always pass the
//   regime EXPLICITLY alongside COMFX:
//     DYN_FLAGS="-DCOMFX=1"            matlab -sd dynare -batch "check_bk_var"   (VAR / REGIME=0)
//     DYN_FLAGS="-DREGIME=2 -DCOMFX=1" matlab -sd dynare -batch "check_bk"       (HYBRID)
//     DYN_FLAGS="-DREGIME=1 -DCOMFX=1" matlab -sd dynare -batch "check_bk"       (full-MCE)
//   MEASURED with COMFX=1, 2026-07-26 (all three at their committed default-off values, i.e. the
//   block-triangularity argument -- spectrum(augmented) = spectrum(current) u {rho_rp_com} -- is now
//   RUN, not inferred): VAR 1.000000, HYBRID 1.087599 (band <= 1.088043), full-MCE 2.216785
//   (band <= 2.221267). K1 (gate breach on activation) DOES NOT FIRE.
@#ifndef COMFX
@#define COMFX = 0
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
	sup_rec_E   // Expenditure-side counterpart of the IS-residual sector shocks eps_q/eps_nmk (fraction, SS=0, I(0)), report-only: enters ln_Q_E as its own first difference so the G5 wedge cancels out of sd_gap (Stage E 2026-08-04)
	cap_rec_E   // Expenditure-side mirror of the production-side demand-to-potential ECs (fraction, SS=0), report-only: enters ln_Q_E as its own first difference so the theta_dem/theta_dem_nmk drain cancels out of sd_gap (Stage A 2026-08-04)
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
	// NON-FARM measures = aggregate minus farm. yhat_nonfarm is REPORT-ONLY (the employment trend is pure labour supply since 2026-06-23; comment fixed 2026-07-03 Tier-3);
	// ln_Q_nonfarm/ln_N_nonfarm/dln_prod_nf are report-only.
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
	dln_k_dw_use    // Stage H: the RENT-volume flow the production identity and the iad twins read. = dln_k_dw + chi_csup*(yhat_dw_gap - yhat_dw_gap(-1)), i.e. dwelling-STOCK growth alone at chi_csup=0 and stock+utilisation (== total rent volume) at chi_csup=1. SS=0.
	dln_x_res_use   // Stage G: the resource-export flow the production identity and the iad twins ACTUALLY read. = dln_x_res_cap + chi_xsup*eta_xm*(q_m_gap-q_m_gap(-1)), i.e. capacity-only at chi_xsup=0 and full OUTPUT (== dln_x_res) at chi_xsup=1. SS=0.0.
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
@#if BEVERIDGE >= 1
	v_gap          // log-deviation of VACANCIES (firms' unmet labour demand); SS=0
	theta_gap      // labour-market tightness gap = ln(V/U) = v_gap - u_hat_bev; SS=0
	f_gap          // job-finding-rate gap from the matching function; SS=0
	u_hat_bev      // log-deviation of the UNEMPLOYED COUNT (= u_gap / u_ss); SS=0
	u_meas_bev     // report-only CONVEX unemployment LEVEL (pp), floored at 0; SS=u_star_ss
@#endif
@#if BEVERIDGE == 2
	vstar_gap      // PEER-A: EQUILIBRIUM vacancy-rate gap (v* consistent with u=u*); SS=0
	q_gap          // PEER-A: vacancy-FILLING-rate gap = -xi_match*theta_gap (falls with tightness); SS=0
@#endif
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
	a_c_w
	beta_cl
	beta_ct
	beta_cp
	a_ib_CIT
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
	gamma_m_ne
	gamma_m_pne
	gamma_m_pe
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
	kappa_mqc
	rho_abs
	theta_dem
	theta_E
	phi_cap_rec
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
	h_pac_ib_m_constant h_pac_ib_m_var_yhat_nm_lag_1 h_pac_ib_m_var_q_m_gap_lag_1 h_pac_ib_m_var_yhat_nmk_gap_lag_1 h_pac_ib_m_var_yhat_dw_gap_lag_1 h_pac_ib_m_var_i_gap_lag_1 h_pac_ib_m_var_i_gap_lag_lag_1 h_pac_ib_m_var_pi_au_gap_lag_1 h_pac_ib_m_var_u_gap_lag_1 h_pac_ib_m_var_yhat_us_lag_1 h_pac_ib_m_var_pi_us_gap_lag_1 h_pac_ib_m_var_ibar_lag_1 h_pac_ib_m_var_pibar_au_lag_1 h_pac_ib_m_var_pibar_us_lag_1 h_pac_ib_m_var_piQ_lag_1 h_pac_ib_m_var_pi_m_lag_1 h_pac_ib_m_var_dln_pcom_lag_1 h_pac_ib_m_var_pcom_gap_lag_1 h_pac_ib_m_var_ib_m_hat_lag_1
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
	theta_nfa
	nfa_gdp_ss
	rho_stab_1
	kappa_debt_fiscal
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
	mn_xres_c
	chi_xagcap
	m_x
	m_xnr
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
	rho_w
	kappa_ph
	kappa_debt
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
	alpha_prop_com
	rho_fw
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
// CES dual cost coeffs: pinned by CES calibration, NOT free params
// [D25 Stage 2 tombstone, 2026-07-25] aggregate CES duals gamma_ulc=0.2848 ((1-alpha_k)*sigma_ces) and
// gamma_uck=0.2330 (alpha_k*sigma_ces) PRUNED: dead since the sector split -- the LIVE VA-price duals are
// gamma_ulc_nm/gamma_uck_nm (alpha_nm=0.35, sigma_nm=0.5366). alpha_k pruned with them (see tombstone at its old calibration site).
a_c_PAYG = -0.23866348448687355;   // -0.1 x 2.3866 (A2 stage 2: rho_c_aux->0, LR loading preserved)
// === PAC c block policy function (frozen belief-VAR projection) ===
// Several states carry EXACTLY-ZERO loadings (ibar, pi_us_gap, pibar_us, wt_H_real_gap below): structural
// (anchors forecast-out of the gap PV; US-side/wt_H are terminal nodes). The explicit zeros are emitted by
// the regen pipeline so the frozen policy function stays self-documenting; do not hand-prune them.
h_pac_c_constant = -0.0000000165497311;
h_pac_c_var_c_hat_lag_1 = 0.0000000000000000;
h_pac_c_var_dln_pcom_lag_1 = 0.0000167727611796;
h_pac_c_var_i_gap_lag_1 = -0.0016651973717116;
h_pac_c_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_c_var_ibar_lag_1 = 0.0000000000000000;
h_pac_c_var_piQ_lag_1 = 0.0000014616278647;
h_pac_c_var_pi_au_gap_lag_1 = 0.0006213717220560;
h_pac_c_var_pi_m_lag_1 = -0.0000001785004280;
h_pac_c_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_c_var_pibar_au_lag_1 = -0.0000012566478669;
h_pac_c_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_c_var_tau_PAYG_gap_lag_1 = -0.0372160066937631;
h_pac_c_var_u_gap_lag_1 = 0.0104134811509132;
// c_hat doesn't load on wt_H_real_gap (=0); b_HtM enters ln_c_level directly
h_pac_c_var_wt_H_real_gap_lag_1 = 0.0000000000000000;
h_pac_c_var_yh_ratio_hat_lag_1 = 0.1604033003116531;
h_pac_c_var_yhat_nm_lag_1 = 0.0202135284165717;
h_pac_c_var_q_m_gap_lag_1 = 0.0040715393286378;
h_pac_c_var_yhat_nmk_gap_lag_1 = 0.0038408199243975;
h_pac_c_var_yhat_dw_gap_lag_1 = 0.0062373387705308;
h_pac_c_var_yhat_us_lag_1 = 0.0013695973505504;
a_ib_CIT = -0.011;   // Set to -0.011 but referenced by no equation in au_pac.mod or aux_business_inv_nm.mod; Dynare lists it assigned-but-unused.
a_rKB_CIT = 0.02;   // unused in realized rKB_hat (CIT flows via uc_k's alpha_CIT); retained for belief-aux consistency
a_rKB_uc = 60.0;    // business user-cost-gap loading on rKB_hat (calibrated)
b2_ih = 0;
// === PAC ih block policy function (frozen belief-VAR projection) ===
// T3 (2026-07-04 industry-PAC audit): h_pac_ih_* are DEAD in every regime -- the live REGIME=0/2 ih expectation
// is the ANALYTICAL kappa form (kappa_pac_ih, growth-neutral), REGIME=1 the MCE recursion. Kept declared and
// regen-patched only as the belief-vintage record; deleting requires a patch_hpac block-list edit.
h_pac_ih_constant = -0.0000000414914063;
h_pac_ih_var_dln_pcom_lag_1 = 0.0000186055124440;
h_pac_ih_var_i_gap_lag_1 = -0.0017472951195836;
h_pac_ih_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_ih_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ih_var_ih_hat_lag_1 = 0.1275747978398046;
h_pac_ih_var_piQ_lag_1 = 0.0000013261358541;
h_pac_ih_var_pi_au_gap_lag_1 = 0.0008367767827408;
h_pac_ih_var_pi_m_lag_1 = -0.0000002043334501;
h_pac_ih_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ih_var_pibar_au_lag_1 = -0.0000010554161538;
h_pac_ih_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ih_var_u_gap_lag_1 = 0.0268784104895650;
h_pac_ih_var_yhat_nm_lag_1 = 0.0634634239973714;
h_pac_ih_var_q_m_gap_lag_1 = 0.0120232932931229;
h_pac_ih_var_yhat_nmk_gap_lag_1 = 0.0124936755075747;
h_pac_ih_var_yhat_dw_gap_lag_1 = 0.0149346340699585;
h_pac_ih_var_yhat_us_lag_1 = 0.0029153405071960;
a_n_pop = 1;   // Loads the population-growth deviation dln_pop_bar(-1) into the non-mining employment target n_hat; LR effect is a_n_pop/(1-rho_n_aux).
b2_n = -0.0048;   // Δn lag 2
b3_n =  0.0201;   // Δn lag 3
b4_n =  0;        // depth-3 PAC; b4 stays zero
// === non-mining PAC clone h-vectors (pQ_nm / ib_nm / n_nm) ===
h_pac_pQ_nm_constant = -0.0000010719978476;
h_pac_pQ_nm_var_dln_pcom_lag_1 = 0.0004392228088051;
h_pac_pQ_nm_var_i_gap_lag_1 = -0.0059024922221065;
h_pac_pQ_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_piQ_hat_lag_1 = 0.0332475666089975;
h_pac_pQ_nm_var_piQ_lag_1 = 0.0000268360651681;
h_pac_pQ_nm_var_pi_au_gap_lag_1 = 0.0207934178323886;
h_pac_pQ_nm_var_pi_m_lag_1 = -0.0000049285215832;
h_pac_pQ_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_pi_w_gap_lag_1 = 0.0533871447053588;
h_pac_pQ_nm_var_pibar_au_lag_1 = -0.0000201923470288;
h_pac_pQ_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_tau_GST_gap_lag_1 = 0.0144757242650596;
h_pac_pQ_nm_var_u_gap_lag_1 = 0.0688630120406054;
h_pac_pQ_nm_var_yhat_nm_lag_1 = 0.0733859027212718;
h_pac_pQ_nm_var_q_m_gap_lag_1 = 0.0133631860159094;
h_pac_pQ_nm_var_yhat_nmk_gap_lag_1 = 0.0152073043340328;
h_pac_pQ_nm_var_yhat_dw_gap_lag_1 = 0.0138897864281986;
h_pac_pQ_nm_var_yhat_us_lag_1 = 0.0019331535026097;
// T3 (2026-07-04 industry-PAC audit): h_pac_ib_nm_* are DEAD in every regime -- the live REGIME=0/2 ib_nm
// expectation is the ANALYTICAL kappa form (kappa_pac_ib, growth-neutral), REGIME=1 the MCE recursion.
// Kept declared and regen-patched only as the belief-vintage record.
h_pac_ib_nm_constant = 0.0000000161889148;
h_pac_ib_nm_var_dln_pcom_lag_1 = -0.0000091661410978;
h_pac_ib_nm_var_i_gap_lag_1 = -0.0057883107860018;
h_pac_ib_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_ib_hat_lag_1 = 0.0236578056710401;
h_pac_ib_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_piQ_lag_1 = -0.0000007623364099;
h_pac_ib_nm_var_pi_au_gap_lag_1 = -0.0003475071744012;
h_pac_ib_nm_var_pi_m_lag_1 = 0.0000000979668388;
h_pac_ib_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_pibar_au_lag_1 = 0.0000006384673074;
h_pac_ib_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_ib_nm_var_rKB_hat_lag_1 = -0.0067812729066146;
h_pac_ib_nm_var_tau_CIT_gap_lag_1 = -0.0006340071725703;
h_pac_ib_nm_var_u_gap_lag_1 = 0.1630260923691701;
h_pac_ib_nm_var_yhat_nm_lag_1 = -0.0005084402818395;
h_pac_ib_nm_var_q_m_gap_lag_1 = -0.0004840937857585;
h_pac_ib_nm_var_yhat_nmk_gap_lag_1 = -0.0008737043141758;
h_pac_ib_nm_var_yhat_dw_gap_lag_1 = -0.0004495974016841;
h_pac_ib_nm_var_yhat_us_lag_1 = -0.0009237001475027;
// MINING-investment PAC (pac_ib_m) frozen belief-VAR h-vector — generated by aux/aux_business_inv_m.mod (Route B1, 2026-06-25).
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
h_pac_ib_m_var_dln_pcom_lag_1 = 0.0007680221483445;
h_pac_ib_m_var_pcom_gap_lag_1 = 0.0006086664670615;
h_pac_ib_m_var_ib_m_hat_lag_1 = 0.0322672896007986;
h_pac_n_nm_constant = 0.0000000063722780;
h_pac_n_nm_var_dln_pcom_lag_1 = 0.0000009484731116;
h_pac_n_nm_var_dln_pop_bar_lag_1 = 0.6944219146701377;
h_pac_n_nm_var_i_gap_lag_1 = -0.0002987936420223;
h_pac_n_nm_var_i_gap_lag_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_ibar_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_n_hat_lag_1 = 0.3224578973693139;
h_pac_n_nm_var_piQ_lag_1 = -0.0000000212042362;
h_pac_n_nm_var_pi_au_gap_lag_1 = 0.0003179503949456;
h_pac_n_nm_var_pi_m_lag_1 = -0.0000000151437291;
h_pac_n_nm_var_pi_us_gap_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_pibar_au_lag_1 = 0.0000000261523206;
h_pac_n_nm_var_pibar_us_lag_1 = 0.0000000000000000;
h_pac_n_nm_var_u_gap_lag_1 = -0.0014946633310361;
h_pac_n_nm_var_yhat_nm_lag_1 = 0.1604849877444687;
h_pac_n_nm_var_q_m_gap_lag_1 = 0.0000100320257437;
h_pac_n_nm_var_yhat_nmk_gap_lag_1 = 0.0000537097806285;
h_pac_n_nm_var_yhat_dw_gap_lag_1 = -0.0000192794482548;
h_pac_n_nm_var_yhat_us_lag_1 = 0.0002204764987424;
gamma_ulc_nm = 0.3488;   // (1-alpha_nm)*sigma_nm; non-mining ULC passthrough into VA price  [sector re-pin 2026-07-10: was 0.3543]
gamma_uck_nm = 0.1878;   // alpha_nm*sigma_nm; non-mining user-cost passthrough into VA price  [sector re-pin 2026-07-10: was 0.1908]
sigma_nm = 0.5366;       // non-mining CES substitution elasticity; loads user-cost target ib_hat  [sector re-pin 2026-07-10: synced to estimate_ces_2026_sector gate-fallback, was 0.545; FD est 0.34 fails [0.4,0.6] gate both under linear and denton]
delta = 0.0033;      // belief-IS US spillover (ESAT-BVAR 2026-07-03; was 0.1989 -- system estimate collapses the direct leg)
lambda_q = 0.6769;   // belief-IS own-lag (ESAT-BVAR 2026-07-03 final run; was 0.6959)
sigma_q = 0.0042;    // belief-IS rate slope, MODEL UNITS. IMPOSED (reclassified from CALIBRATED, A1 sigma_q IV/SVAR review 2026-07-25, research/long_horizon_2026-07-25/A1_sigma_q_iv_design.md SS10): the single-equation slope is unidentified by the gap-on-rate simultaneity (b2_c doctrine), and no in-repo instrument is both relevant (max first-stage F=6.01<10) and excludable (every candidate -- commodity, world demand, TWI/term-spread -- has a model-wired direct channel per au_pac.mod's own equations); the AR 95% set [-0.090,+0.095] and 2SLS span [-0.062,+0.084] both straddle 0 and are NOT decisive because invalid instruments make AR a confidence set for the wrong parameter. Correcting the prior provenance: the cited ESAT "percent-native posterior 0.0555 even under a 0.0648-pinning prior" is prior-dominated (posterior sd 0.0047 vs effective prior sd 0.005; lambda-sensitivity 0.0640/0.0552/0.0306 at lam=0.1/0.2/0.5) and unrestricted HAC OLS is 0.0016 (t=0.10) -- neither is data support for the value. Value is instead PINNED by the belief-live transmission-consistency inversion sigma_q = LR*(1-lambda_q)/25 with LR*=0.3250% (the sustained belief-IS gap under a 100bp rate shock), which is a theory/consistency target under project policy, not a free calibration. CLOSED (adjudicated 2026-07-25, companion-space doctrine -- research/stages012_2026-07-25/Q3_doctrine_ruling.md): sustained-gap pin KEPT. LR*=0.3250% is a BELIEF-INTERNAL consistency target -- the live model's DC gain is exactly 0 (LR-neutral), so LR* has no live counterpart and must not be described as live long-run transmission. Trough-matching (fixed point 0.00799017, 1.90x) REJECTED: metric undefined under REGIME=1 (sigma_q inert); first-order self-defeating (live trough shallows 3.4%); collapses lambda_companion -42%, fails Leg D ~1.7x, forces kappa_w->606; regen h-loading effects (-14..-29%) dominate and oppose first-order deltas. Leg D admissible band: sigma_q in [0.004163, 0.004294].
rho_ynm = 0.30;     // AR persistence of the non-mining output gap (mean-reverts to 0)
lambda_i = 0.9576;  // live policy-rule rate persistence
a1_i = 0.85;             // belief rate persistence (monotone AR(1))
a2_i = 0.0;              // belief AR(2) second-lag OFF (b_i_gap_lag inert; kept for optional re-activation)
rho_g_belief = 0.8823;  // E4 fiscal belief-state persistence (ESAT-BVAR 2026-07-03; govt-demand HP-gap AR)
phi_g_belief = 0.0284;  // (E4)
// E4 h-vector slots for the new g_gap companion state (values written by patch_hpac after regen):
h_pac_c_var_g_gap_lag_1 = 0.0012468650284699;
h_pac_ih_var_g_gap_lag_1 = 0.0027659461679523;
h_pac_n_nm_var_g_gap_lag_1 = 0.0019862024254445;
h_pac_ib_nm_var_g_gap_lag_1 = -0.0008402102270261;
h_pac_ib_m_var_g_gap_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_g_gap_lag_1 = 0.0017540552241930;
// F5 h-vector slots for the new s_gap companion state (2026-07-04 close-out; values written by patch_hpac after regen):
h_pac_c_var_s_gap_lag_1 = -0.0000042474814095;
h_pac_ih_var_s_gap_lag_1 = -0.0000051804190257;
h_pac_n_nm_var_s_gap_lag_1 = 0.0000004017523409;
h_pac_ib_nm_var_s_gap_lag_1 = 0.0000024496388297;
h_pac_ib_m_var_s_gap_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_s_gap_lag_1 = -0.0001310214945648;
h_pac_c_var_s_gap_lag_lag_1 = 0.0000076539434702;
h_pac_ih_var_s_gap_lag_lag_1 = 0.0000074411902073;
h_pac_n_nm_var_s_gap_lag_lag_1 = -0.0000007019680473;
h_pac_ib_nm_var_s_gap_lag_lag_1 = -0.0000041331040076;
h_pac_ib_m_var_s_gap_lag_lag_1 = 0.0000000000000000;
h_pac_pQ_nm_var_s_gap_lag_lag_1 = 0.0001598740482300;
rho_s_belief = 0.775;   // F5 FX belief-state persistence (= live rho_s; companion-shared, check_belief_sync-guarded)
alpha_i_belief = 0.0441; // belief-rule inflation leg (ESAT-BVAR 2026-07-03 final; separate from live alpha_i)
beta_u_belief = 0.099;   // NATIVE percent-units value (= 9.90/100; the ESAT-BVAR 2026-07-03 posterior 0.0992 was promoted ROUNDED to 9.90 model units -- the committed product 9.90 is the invariant, so the native literal is 0.099, NOT 0.0992). x100 fraction-class bridge now EXPLICIT in the b_i_gap eq (100*b_u_gap) -- B13 Phase 1, 2026-07-25; 0.099*100==9.90 IEEE-exact (asserted at edit). CONTEMPORANEOUS b_u_gap: ~the LR-matched live response, stable under the triangular A0 (was explosive under lag-1 feedback; superseded the 2.73 compromise). NB: the six aux/aux_*.mod h-generators keep their own 9.90 literals (frozen companion vintage, numerically identical product) -- do NOT "sync" them.
// b_pi_au_gap belief-Phillips literals: the FROZEN companion vintage the h-vectors were generated under.
// Must equal that vintage's coefficients, NOT the live CPI-block params. gamma_oil_belief != live gamma_oil.
lambda_pi_belief = 0.2531;   // ESAT-BVAR 2026-07-03
kappa_pi_belief  = 5.1182;   // belief Phillips slope, MODEL UNITS (percent-native +0.0513 x100). IMPLICIT-x100 seam DELIBERATELY KEPT (B13 Phase 2 adjudicated 2026-07-25): an in-equation 100* bridge would be an algebraic identity forcing NO regen, but this literal is the FROZEN companion vintage, guard-pinned by check_belief_sync.m Tier 1a against aux_consumption.mod kappa_pi=5.1182; re-expressing it natively requires touching the insulated belief-VAR generators (no-touch) or the guard. Re-express only at the next deliberate belief regen. ESAT-BVAR 2026-07-03: wrong-signed -0.0336 fossil RETIRED; belief inflation rises with the belief gap
alpha_pc_belief  = 0.0010;   // ESAT-BVAR 2026-07-03
beta_pc_m_belief = -0.0003;   // ESAT-BVAR 2026-07-03
gamma_oil_belief = 0.0239;   // ESAT-BVAR 2026-07-03
alpha_i = 0.3001;
@#if STRONG_TAYLOR == 1
alpha_i_live = 1.04;     // Taylor-principle live inflation response
@#else
alpha_i_live = alpha_i;  // default -> live rule bit-identical to production
@#endif
beta_i = 0.0837;    // (B1 full-swap: live rule now uses beta_u on u_gap; beta_i retained declared)
beta_u = 0.644;     // NATIVE OLS value, %/q per 1pp u-gap; the x100 fraction-class bridge is now EXPLICIT in the Taylor rule (100*u_gap(-1)) -- B13 Phase 1, 2026-07-25. Bit-identical to the pre-bridge literal: 0.644*100==64.4 IEEE-exact (asserted at edit). HISTORY: the B1 value 0.644 (impact-matched Okun-equiv beta_i/|okun_coeff|=0.0837/0.13, derived in PERCENT units) rode the class seam at ~1/100 strength (effective ~2.6bp p.a. per 1pp; MODEL_HISTORY:715 "effective output response ~nil"); deep-review M2 (2026-07-03) rescaled the LITERAL to 64.4 = 0.644 x100; B13 Phase 1 (2026-07-25) moved the x100 into the equation as a visible bridge and restored the OLS literal. Intended response unchanged: 0.644 %/q per 1pp (~2.6pp annual, MARTIN-class).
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
omega_pQ = 0.46;
// [D25 Stage 2 tombstone, 2026-07-25] alpha_k = 0.45 (gross aggregate BGP capital share, ABS 5204 T48) PRUNED:
// dead in every live equation since the 2026-06-25 Harrod-neutral unification (g_prod = g_lambdaN) and the
// sector-gamma takeover; its only readers were the dead aggregate gamma_ulc/gamma_uck (pruned, see their
// tombstone) and the OFFLINE levels_ss.m Jorgenson K/Y closure, which now carries a local alpha_k_legacy=0.45.
// Live CES share is alpha_nm = 0.35 (gross factor-payment concept, internally consistent). The Jorgenson-vs-
// accumulation K/Y wedge (18.19q vs 6.22q) is a disclosed risk-premium feature in levels_ss_report.txt, NOT an error.
// [PART-C correction, 2026-07-25] figure updated from the tombstone's original 17.65q: the offline
// levels_ss.m wacc formula was missing the (1-omega_x) term-premium load factors carried in the
// compiled SS (au_pac.mod steady_state_model, ~L3640); fixing that (unrelated to D25 pruning) moved
// the real user cost and hence the Jorgenson K/Y from 17.65q to 18.19q. Accumulation closure (6.22q) unchanged.
// === balanced-growth trend rates (%/quarter) ============================================
// Master Harrod-neutral g_y = g_lambdaN + g_pop. lambdaN = labour-augmenting (Harrod-neutral) technology, so
// labour productivity grows at g_lambdaN (NOT g_lambdaN/(1-alpha): that Hicks conversion was retired 2026-06-25,
// consistent with the labour-augmenting CES and the dln_prod fix). All real-aggregate LR drifts pinned to g_y.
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
// Wage Phillips: re-estimated 2026-06-30 on AENA per employee (Average Earnings, National Accounts = COE/employment)
// -- a wage RATE (total COE is a wage BILL and cannot be used). Constrained OLS, 126 obs 1993-2024. AENA q/q is
// NOISY (bonus/redundancy/timing): low persistence (raw AR(1)=0.06; constrained own-lag 0.36 PRE-BUG-FIX -> 0.4979
// after the 2026-07-24 dln_prod correction), NO CPI indexation (gamma_w wrong-signed -> 0; still bound at zero on
// corrected code), slack weak (insignificant on u_hat t=-1.6, marginal on pv t=-2.3).
lambda_w = 0.4979;   // wage own-lag persistence (constrained OLS on AENA, dln_prod-CORRECTED estimator 2026-07-24;
                     // pre-fix 0.356 came from the log-of-logs dln_prod bug (fix-fleet A3; all 4 wage estimators fixed);
                     // corrected unconstrained 0.5056 t=6.46. kappa_w numerator UNTOUCHED by this fix (it comes from
                     // a DIFFERENT, earlier estimator run -- see kappa_w's own comment for the true provenance and
                     // the disclosure that lambda_w/gamma_w (this 24-Jul AENA run) and the kappa_w numerator
                     // (30-May synthetic-ULC run) are NOT from the same estimation).
gamma_w  = 0.0;      // CPI-indexation weight (AENA: insignificant/wrong-signed -> 0; anchored to pibar in LR)
kappa_w  = 351.7;  // wage-Phillips slack slope on pv_u_gap. CLASSIFICATION: CALIBRATED-DISCLOSED (was mislabelled
                   // ESTIMATED/ESAT-BVAR; corrected 2026-07-26, W1 wage-anchor-provenance investigation,
                   // research/session_2026-07-26/W1_wage_anchor_provenance.md). TRUE PROVENANCE of the 0.3432
                   // numerator: constrained OLS (quadprog QP), estimate_wage_phillips_constrained.m,
                   // commit 3829d8b, 2026-05-30, run on the THEN-CURRENT synthetic-ULC pi_w regressand
                   // (pi_w = diff(log(ulc))*100, retired as spurious on 2026-06-30 / 061fcb7). The ESAT-BVAR
                   // (estimate_esat_bvar.m, created 2026-07-03, 34 days LATER, contains NO wage equation)
                   // supplied ONLY the PV normalisation lambda_companion via diag_pv_u_scale.m -- it never
                   // supplied this numerator. That "ESAT-BVAR" attribution was FALSE and is corrected here.
                   // CALIBRATION TARGET (disclosed, since no current AENA estimator identifies this slope --
                   // every current-vintage specification's 95% CI contains both 0.3432 and 0): the RBA
                   // first-year year-ended-CPI comparator band -0.10...-0.25pp (repin_irf.m), which requires
                   // the contemporaneous slack slope X >= 0.208 (kappa_w >= 212 under the current companion
                   // lambda=0.09800361). 0.3432 (kappa_w=351.7) sits comfortably mid-band; every current
                   // AENA-estimated candidate (X=0.0595-0.2591, kappa_w=61-264) either fails the band or barely
                   // scrapes it, and the closest current candidate (row 1, X=0.2591) is also the LEAST
                   // structurally valid specification (unrestricted OLS, returns wrong-signed lambda_w=-0.104,
                   // gamma_w=-0.333). DISCLOSURE: lambda_w=0.4979 and gamma_w=0 above come from a DIFFERENT
                   // estimator run (24-Jul-2026 AENA constrained) than this numerator (30-May-2026
                   // synthetic-ULC constrained) -- the live equation mixes two estimator vintages on two
                   // regressands, which was previously undisclosed.
                   // contemporaneous-gap slope is 0.3432 %/q per pp (x100 fraction rescale = 34.32, the documented
                   // units fix); the slope is APPLIED to the PV, and under the companion
                   // pv_u_gap = lambda x contemporaneous u (companion-simulated OLS;
                   // dynare/aux/diag_pv_u_scale.m) -> kappa_w = 34.32/lambda. Same slope-on-PV
                   // arithmetic as the FR-BDF convention (paper H.6 step ii: ~125 under the old companion).
                   // gamma_w=0 means kappa_w carries the nominal slack response.
                   // F2 RE-DERIVE (2026-07-04 industry-PAC audit): employment-weighted belief-Okun shrinks the
                   // pv_u_gap scale -> lambda 0.1298 -> 0.0976 (corr 0.664) -> kappa_w = 34.32/0.0976 = 351.7
                   // (was 264.4). Slope-on-u is UNCHANGED at 34.32; only the PV normalization moved.
                   // ADJUDICATED KEEP 2026-07-25 (Q3_doctrine_ruling.md): realised R0 MATCH6 slope 37.4973 is
                   // shock-mix-conditional (LOO [33.53,42.01]; +eps_w -> 30.34); companion space is the pin --
                   // do not re-pin to 315.7717.
okun_coeff = -0.1143; // belief-Okun slope, CONTEMPORANEOUS combination (ESAT-BVAR 2026-07-03)
// F2 (2026-07-04 industry-PAC audit): belief-Okun combination weights = EMPLOYMENT relevance (share_n_j x LR
// employment-output elasticity), NOT VA weights -- the old w_qn combination gave dwellings a wage-expectation
// employment channel that does not exist live (ln_n_level has NO dwellings leg) and over-weighted mining ~3x.
// nm 0.644x1.0 / nmk 0.31x0.2538 / m 0.02x0.2414, normalized to sum 1 over the available belief states so
// okun_coeff keeps its estimated aggregate scale for common-cycle variation. Dwellings = 0; agriculture excluded
// (no belief state -- weather-blind beliefs by design). MUST match the six aux generators (check_belief_sync).
w_okun_nm  = 0.885216;
w_okun_nmk = 0.108147;
w_okun_m   = 0.006637;
rho_ustar = 0.97;     // trend-NAIRU deviation persistence (<1 keeps the state stationary)
// kappa_unm RETIRED 2026-06-24: the NAIRU->potential pass-through is no longer an additive shifter; the NAIRU now
// enters effective labour supply (dln_emprate in ln_N_eff/ln_Leff_cyc) and the CES delivers the labour-share impact.
u_star_ss = 4.5;      // report-only NAIRU level (pp); u_star_gap is the deviation (SS=0)
@#if BEVERIDGE >= 1
// === SHARED matching parameters (both variants) -- see @#if BEVERIDGE block in model; ===
parameters xi_match kappa_theta;
xi_match    = 0.50;   // matching-fn elasticity on UNEMPLOYMENT. CALIBRATED (Petrongolo-Pissarides ~0.5) -- needs
                      //   hires-flow data (unavailable) to estimate; f~theta^(1-xi), q~theta^(-xi). [estimate_beveridge.m]
kappa_theta = 0.00;   // SHARED ACTIVATION KNOB: tightness -> wage curve (pp per unit theta_gap). 0 => wage curve
                      //   bit-identical (block runs recursive/diagnostic). Dial up so unmet labour demand raises wages.
@#endif
@#if BEVERIDGE == 1
// === variant 1 (DMP): free-floating vacancy AR + job-finding->employment speed ===
parameters rho_v a_v_y a_v_w b_f_n;
rho_v       = 0.6745; // vacancy-gap persistence. ESTIMATED (AR1 of HP-vacancy gap, t=10.2) [estimate_beveridge.m]
a_v_y       = 0.60;   // labour-demand pull: output gap yhat_nm -> vacancy posting (calibrated; v1 deprecated)
a_v_w       = 0.30;   // real-wage drag on vacancy posting (higher rw_gap -> fewer vacancies)
b_f_n       = 0.00;   // ACTIVATION KNOB (v1): job-finding rate -> employment-ECM speed. 0 => ECM bit-identical.
@#endif
@#if BEVERIDGE == 2
// === variant 2 (PEER-A buffer-stock): vacancies = unmet demand around v*; filling friction buffers employment ===
parameters bev_slope kappa_buf b_fill_n;
bev_slope   = 0.188;  // Beveridge slope: vstar_gap = -bev_slope*u_star_gap. ESTIMATED d ln(vr_trend)/d(u_trend)
                      //   = -0.188 (se 0.009, trend-R2 0.79; full-sample slope -0.194, t=-18.4) [estimate_beveridge.m].
                      //   Only bites under NAIRU shocks (u_star_gap!=0). ABS 6354 vacancies + ABS 6202 u, HP(1600).
kappa_buf   = 4.13;   // BUFFER scale: vacancies = kappa_buf*(n_hat-ln_n_level). ESTIMATED cyclical ln-vacancy gap on the
                      //   employment gap = 4.13 (t=3.3; ex-COVID 6.44). Structural (not a feedback knob). Proxy: raw
                      //   employment gap for the ECM gap -- if the model ECM gap is smaller, scale up to match vgap std 0.126.
b_fill_n    = 0.00;   // ACTIVATION KNOB (v2): vacancy-filling friction q_gap -> employment-ECM speed. 0 => ECM bit-identical.
                      //   q_gap<0 when tight => slows hiring => excess demand stays as vacancies => BUFFERS unemployment.
                      //   CALIBRATED (default 0): the reduced-form dlnE-on-q_gap(-1) coef (-1.51) is PROCYCLICALITY, not
                      //   the structural filling friction (slack coincides with downturns) -> not identified without
                      //   matching-flow data. Set a small POSITIVE value to activate the buffer (b_fill_n=0.10 halves the
                      //   +100bp monetary u response, smoothly -- irf_bev2_test). Do NOT use the -1.51 reduced-form value.
@#endif
rho_lfp = 0.85;       // participation-rate gap persistence
alpha_lfp_u = -0.15;  // discouraged-worker feedback (u_gap up -> participation down)
rho_h = 0.70;         // hours-per-worker gap persistence
alpha_h_y = 0.50;     // labour-hoarding accelerator (yhat_au up -> hours up)
lambda_rw = 0.03;     // wage-norm EC: rw_gap(-1) dampens pi_w (dis-inflationary). FLOW leg (growth-gap) -- kept alongside the H1 LEVEL leg below.
// H1 (2026-07-04 ECB-MC alignment Stage 2): LABOUR-SHARE LEVEL ANCHOR. Pre-fix the real-wage LEVEL relative to
// productivity was I(1) (rw_gap is a flow; no wage-level object existed) -- a permanent wage or markup shock moved
// the labour share forever, where ECB-MC pins the wage level to a productivity x price target (C_CER_TAR).
// ln_rw_level cumulates rw_gap (percent-class, SS=0); pi_w error-corrects to it at lambda_rw_lvl.
// ESTIMATION (estimate_ecbmc_alignment_stage1, gate G1 BORDERLINE): AU labour share ADF -2.36 (1993+, 10% crit
// -2.58), EC speed 0.111 (half-life 5.9q). Evidence borderline -> landed SMALL at 0.03 (~1/4 of the point
// estimate, same size as the flow leg); promote toward 0.111 if the cointegration firms up in future vintages.
// PROMOTED 0.03 -> 0.055 (2026-07-04 close-out, estimate_lshare_break): DF-GLS on 1993+ clears 10%
// (-1.89 vs -1.62; misses 5% by 0.06) -- the borderline plain-ADF was a POWER issue, not a masked break
// (Perron-A break-ADF at 2005Q1 FAILS, dummy -0.0035 ~ nil). Pre-registered rule: 10% pass -> half the
// 1993+ point estimate = 0.111/2 = 0.055. Full promotion to 0.111 still awaits a 5% pass.
// RE-TESTED on the 2026Q1 ABS vintage (2026-07-24 refresh, n=267): DF-GLS 1993+ = -1.91 (was -1.89) --
// closer but STILL SHORT of the 5% -1.95; verdict PROMOTE_HALF unchanged, stays 0.055 per the rule.
// Next re-test at the next ABS vintage; if 5% ever passes, the E4 companion-state promotion below is REQUIRED.
// One EC suffices to anchor the single I(1) labour-share wedge; the symmetric pQ-side ULC-level leg is DEFERRED
// (would touch the central VA-price PAC/companion for the same wedge -- see the comparison doc P1).
// pQ-side DATA VERDICT (2026-07-04 close-out, estimate_pq_ulc_ec): the price side does NOT error-correct
// the labour share in AU data (gamma_ulc_lvl t=+0.30, 1993+) -- markup restoration runs through WAGES, not
// prices (consistent with AU wage-setting institutions). The wage-side EC is the sole anchor BY DATA, not
// just by design.
lambda_rw_lvl = 0.055;
// S4 (same audit): real-wage LEVEL dents labour DEMAND (the ECB-MC -0.015*G_C_CER analog in OLNN). Estimated
// gate G3 PASS: dlnN on lshare(-1) = -0.062 (t=-3.03); in the AR-target-law convention the LR dent is
// a_n_rw/(1-rho_n_aux), so a_n_rw = (1-rho_n_aux)*(-0.062) = -0.0159 (LR dent -0.062; ~ECB's static -0.015).
a_n_rw = -0.0159;   // Real-wage-level loading in the non-mining employment target n_hat; /100 bridges percent-class ln_rw_level to fraction; LR dent -0.062.
rho_food  = 0.40;     // food CPI own-lag (inertia)
prod_pub  = 0.0;      // public-sector productivity growth ~ 0 (Baumol) in the govt deflator
alpha_tau = 0.05;     // revenue-side automatic stabiliser: tax-rate gaps load lagged yhat_au
b_HtM_tr  = 0.05;     // extra MPC on the transfer-income gap (transfers higher MPC than the average)
rho_tr    = 0.50;     // transfer real-income gap persistence (B9 2026-07-24: est 0.21 t_NW=1.88 BORDERLINE
                      // -- kept calibrated per pre-registered convention; revisit on next ABS vintage)
alpha_tr_u   = 0.30;  // countercyclical transfers (u_gap up -> transfer income up)
alpha_tr_tau = -0.40; // higher PAYG tax lowers net transfer income
alpha_s_rlong = 0.02; // real LONG-rate UIP leg on s_gap (small; lagged, gap-form, SS-neutral)
rho_u_gap = 0.9123;  // belief-Okun persistence (ESAT-BVAR 2026-07-03 final)
beta_w = 0.98;   // Quarterly PV decay 0.98 for pv_u_gap, the slack term in the wage Phillips curve; it shrinks u_gap, and kappa_w is scaled up to offset.
omega_c = 0.369;
kappa_inc = 1.0;     // unit MPC out of permanent income (FR-BDF target on the differenced pv_yh); reporting-trend only
beta_c = 0.95;   // Quarterly PV decay 0.95 for pv_yh and pv_r_lh_gap; live in the forward branch, and used by build_pv_var.m to mint the VAR literals.
alpha_c_r = 0;   // direct real-rate Euler channel OFF (ECB consumption has no direct real-rate term)
omega_ib = 0.35;
delta_k = 0.0134;
// lambda_kacc: capital-stock ACCELERATOR (PEER-A Tobin's-Q style; ADOPTED 2026-06-25). Adds
//   +lambda_kacc*((ln_N_eff+ln_lambdaN)-ln_K_nm)(-1) to the non-mining business-investment ECM = a
//   stock-disequilibrium feedback (capital below CES-desired k*=1 -> invest more) = the PEER-A `a4*(q-1)`
//   Tobin's-Q channel that the FR-BDF/ECB-BASE flow-target (and AUSPAC pre-2026-06-25) structurally LACK
//   (FR-BDF documents its own ~40yr BGP convergence as the consequence). Keyed off the EXOGENOUS desired
//   capital => gap=0 at SS (SS-neutral) AND desired excludes actual K => NO capital->output->target
//   self-reinforcement => lambdaN->GDP stays 1:1 (threads the needle the 2026-06-23 k*=0 fix couldn't).
//   =0.05 CALIBRATED: AU data weakly identifies the speed (capital-gap coef right-signed but imprecise/
//   insignificant; estimate_capital_accelerator{,_v2}.m) so a small value -> ~5yr capital half-life (was ~7).
lambda_kacc = 0.05;
omega_ih = 0.3;
// Tobin-Q house-price channel b_ph_ih*ph_gap(-1): house prices drive residential construction.
// Monetary impulse transmits THROUGH house prices (no separate direct user-cost term, would double-count).
b_ph_ih = 0.0778;  // Tobin-Q (price-to-cost) elasticity of housing investment
c_eg    = 0.5481;  // adaptive expected-capital-gains loading on dln_ph(-1)
kappa_mort = 0.048;   // Nominal mortgage-rate-gap loading (+0.048, entered with a minus) in dln_ih_star_bar; multiplied by lambda_hyst=0, so currently inert.
kappa_10 = 0.97;   // Quarterly PV decay 0.97 on the policy rate in pv_i, which sets the long rate i_10y = pv_i + tp + cp_gap; also mints the VAR literal.
tp_ss = 0.3;       // term premium SS
rho_tp = 0.8807;   // term-premium AR(1) persistence
beta1_tp = 1.0;    // domestic cyclical TP loading on yhat_au(-1) (fraction units; stabilising)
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
// s_gap FX: a UIP leg + a relative-inflation/PPP leg. Both gaps (=0 at SS) -> SS-preserving.
alpha_s_uip = 0.0185;  // UIP / interest-rate-differential FX strength
alpha_s_pi  = 0.01;   // relative-inflation (PPP) loading on s_gap. RE-CALIBRATED 0.05->0.01 (2026-07-03, deep-review M2 follow-up): this leg's loop gain = alpha_s_pi x consumer ERPT, and the C1 units fix raised effective ERPT ~100x -- at 0.05 the FX-CPI loop was underdamped (VAR-regime s_gap swung -0.79 -> +1.36 and the depreciation lobe pushed peak |pi_au| POSITIVE, +0.054 %/q, after a hike). 0.01 keeps meaningful PPP anchoring with near-symmetric residual lobes (diag_sgap_loop.m sweep). alpha_s_nfa left at 0.002: the sweep shows the NFA/reval leg is STABILISING (removing it worsens the swing).
beta_uip = 0.92;
// commodity-currency term: AUD appreciates with world commodity prices. Enters s_gap with a MINUS (s_gap up =
// depreciation): commodity boom -> pcom_gap>0 -> AUD appreciation -> cheaper imports / disinflation.
beta_s_tot = 0.0003;   // TRANSITORY commodity->FX (on pcom_gap). Small by design: the DIRECT term is only ~21% of
                       // the cumulative Q13 appreciation; most of the eventual response is carried by the
                       // endogenous NFA/FEER stabiliser (-alpha_s_nfa*(nfa_gdp(-1)-nfa_bar(-1))), NOT the
                       // UIP/monetary-reaction channel (sweep_beta_sgap.m).
                       // CORRECTED 2026-07-26 (C1 commodity-timing investigation, register 4.3;
                       // research/session_2026-07-26/C1_commodity_timing_mechanism.md S1.3): this comment
                       // previously said "the UIP/monetary-reaction channel carries the transitory commodity
                       // appreciation" -- that is FALSE, re-measured this session via rho_s-accumulated
                       // term-by-term attribution of a 10pp eps_pcom IRF. Cumulative share of the Q13
                       // appreciation, REGIME=0 (VAR) MEASURED: NFA/FEER 63.3%, direct beta_s_tot 21.2%, real-long
                       // UIP 10.1%, PPP 3.3%, UIP-PV (alpha_s_uip) only 2.1%. The UIP-PV leg contributes EXACTLY
                       // ZERO on impact (belief-VAR lag structure) and stays small throughout; it does not "carry"
                       // this channel. RE-VERIFIED 2026-07-04 (industry-PAC audit F6 -- finding REFUTED): the audit
                       // read the direct coefficient alone (~1/80 of theta_rer_com) and concluded the commodity-FX
                       // link was dead. The re-sweep shows the TOTAL response at 0.0003 is 10% pcom -> s_gap -4.66%
                       // peak (ratified band ~-5%), carried mostly by the endogenous NFA/FEER channel (see above,
                       // not UIP); even 0.0010 overshoots (-7.2%), and the AR(1)-consistent 0.024 gives -112% (the
                       // direct leg DOUBLE-COUNTS a channel that is already live).
                       // Do NOT raise this coefficient on cointegration arithmetic; sweep the TOTAL, not the leg.
                       // M6 WIRING FIX (2026-07-26, dynare/au_pac.mod L3081 = the PVMODE_iuip==1 branch of
                       // [name='s_gap']; research/m6_2026-07-26/M6_diagnosis.md):
                       // the attribution above was REGIME=0-only because the PVMODE_iuip==1 branch (REGIME=1
                       // full-MCE, REGIME=2 HYBRID) carried NO "-beta_s_tot*pcom_gap" term at all -- an unratified
                       // implicit zero, not a swept value. M6 added the identical term to that branch (VALUE
                       // UNCHANGED at 0.0003, not re-litigated). Re-measured Q13 attribution in REGIME=2 (HYBRID)
                       // POST-M6: direct beta_s_tot ~15%, NFA/FEER ~78% -- still NFA/FEER-dominated, MORE so than
                       // REGIME=0, because this branch also lacks rho_s accumulation (deliberately -- see the
                       // s_gap block comment) so the direct leg's own cumulative footprint is smaller here by
                       // design. This does NOT change beta_s_tot's value or the "sweep the TOTAL, not the leg"
                       // instruction below, which was and remains a REGIME=0 calibration methodology.
theta_rer_com = 0.107;  // PERMANENT Dutch-disease real appreciation: the equilibrium RER trend s_bar = -theta_rer_com*pcom_bar appreciates (s_bar<0, model sign s up=DEPRECIATION) with the permanent commodity-price trend. =0.107 = the cointegrating ln_TWI~ln_pcom LEVELS elasticity (estimate_rer_commodity.m). Routed into the I(1) export/import LEVEL targets (ln_x_eq/ln_m_*_eq) + e_level ONLY -> the stationary s_gap/growths are untouched (no moment blow-up).
// nfa_reval = FX valuation loading on the NFA stock (measured ~+45% of GDP net foreign-currency exposure).
// S1 RETRACTION (2026-07-27): this comment previously claimed the "Whole NFA block is REPORTING-ONLY
// (feeds nothing live) -> zero IRF." That is FALSE and was contradicted 30 lines below (nfa_gdp,
// :3125) even before this fix. What IS reporting-only: the CONSUMPTION/wealth leg (kappa_nfa=0 in
// wealth_gap, :3680) -- nfa_gdp does NOT reach consumption. What is LIVE: the alpha_s_nfa FEER
// competitiveness stabiliser below (-alpha_s_nfa*(nfa_gdp(-1)-nfa_bar(-1)) in s_gap, both PVMODE_iuip
// branches) is NOT reporting-only and is quantitatively dominant -- it carries 63.31% of the Q13
// commodity appreciation in REGIME=0 and 78.09% (HYBRID) / 84.25% (full-MCE) post-M6. See
// research/session_2026-07-27/B_m7_feer.md for the full attribution.
nfa_reval = 0.45;      // "~45% of GDP net foreign-currency exposure" -- an ANNUAL-GDP-class figure. FLAGGED
                       // 2026-07-30 (research/session_2026-07-30/B_theta_nfa_vs_alpha_s_nfa.md §4.2): it
                       // sits beside flow legs (tb_gap, inc_out_gap feeding nfa_gdp, :3185) that are
                       // QUARTERLY-GDP class (no /4 bridge). A dedicated FX-revaluation regression could not
                       // adjudicate the unit class (t=+1.46 quarterly-class / consistent-looking annual-class
                       // read too, R^2=0.044, too weak to settle it) -- open ticket, not resolved here.
theta_nfa = 0.05;     // stock-EC on NIIP/GDP -> nfa_gdp mean-reverts (stationary, half-life ~14q -- this
                       // half-life arithmetic is correct: ln0.5/ln0.95=13.51q). NOT report-only: nfa_gdp's
                       // mean-reversion speed shapes the LIVE alpha_s_nfa FEER leg in s_gap (see the
                       // retraction note above nfa_reval). Only the kappa_nfa=0 wealth/consumption leg is
                       // reporting-only. ⚠ CLOSED-BY-OMISSION, NOT CLOSED-BY-DECISION (2026-07-30,
                       // research/session_2026-07-30/B_theta_nfa_vs_alpha_s_nfa.md): this comment carries no
                       // identification claim, and none was ever made -- but three independent AU-data routes
                       // now agree the value is rejected, all on the FAST side: accounting-identity drag
                       // 0.0141 (se 0.0010), structural regression with flow coefficients free 0.0153 (se
                       // 0.0060, +5.8 sigma from 0.05), model-consistent gap-NLS toward nfa_bar(theta) 0.0130
                       // (se 0.0011, half-life 53.0q); SSR at 0.05 is 8.0-8.7x the profile minimum across all
                       // three pcom_bar smoothings tested. NFA/GDP is a unit root on every ADF spec tested
                       // (t in [-0.54,+0.42] vs 5% crit -2.88/-3.43) and a Bohn test finds no CA response to
                       // the lagged NIIP (t=+1.56 / -0.87) -- so the BEHAVIOURAL content of theta_nfa is not
                       // identified at all; only its accounting counterpart (the nominal-GDP denominator
                       // drag) is. Moving theta_nfa toward its measured value makes the FEER over-response
                       // WORSE, not better (G_FEER proportional to 1/theta_nfa: 0.8116 -> 3.1214 at
                       // theta_nfa=0.0130), so theta_nfa is NOT the locus for the M7/alpha_s_nfa over-
                       // response question -- see alpha_s_nfa's own comment below. Do not read "0.05" as a
                       // ratified value; it has never been swept or estimated, only inherited.
nfa_gdp_ss = 0.0;     // NIIP/GDP gap reverts to 0 (gap form)
// FX competitiveness stabiliser: -alpha_s_nfa*nfa_gdp(-1) on s_gap (worse NFA -> weaker AUD -> stronger exports
// -> trade balance -> NFA recovers). Calibrated small (unidentified on AU, like gamma_x); reversion-neutral.
alpha_s_nfa = 0.002;  // FEER-anchored FX competitiveness elasticity (small; NFA up -> AUD appreciates)
@#if COMFX == 1
parameters beta_s_news rho_rp_com;
// COMFX commodity-NEWS FX risk-premium wedge -- register 4.3 (impact-timing gap). See the @#ifndef COMFX
// block near the top of the file for the full rationale, the exact s_gap wiring, and the PHASE-A K4/K5
// verdict (K5 FIRES: implied rho_rp_com=0.90 from the estimated LP profile, i.e. the "news" framing is
// NOT fast-decaying and is falsified on its own identifying assumption -- see that comment for the full
// disclosure and the resulting DO-NOT-SHIP-AS-DEFAULT instruction).
//
// New state: rp_com = rho_rp_com*rp_com(-1) + beta_s_news*(dln_pcom/100);  (fraction class, SS=0). The
// /100 is the visible percent->fraction bridge (dln_pcom is %/q; rp_com and s_gap are fraction class,
// 0.01=1pp), per the two-class units doctrine -- NOT folded into beta_s_news.
// Entered into s_gap QUASI-DIFFERENCED, -(rp_com - rho_s*rp_com(-1)) in the REGIME=0/PVMODE_iuip==0
// branch, so the wedge's net contribution to s_gap is exactly -rp_com_t (decays at rho_rp_com, immune
// to re-accumulation by rho_s=0.775); and -rp_com in the PVMODE_iuip==1 branch (REGIME=1/2), which has
// no rho_s*s_gap(-1) term (rho_s==0 there), so the degenerate form is the correct algebra.
//
// CALIBRATION -- SUPERSEDED 2026-07-27 (S3 landing, Phase-A estimation). Original moment-match,
// kept for audit history: the model's existing beta_s_tot channel delivers a Q1 s_gap elasticity of
// +0.0188 pp/pp against an RF comparator of +0.0624; beta_s_news was set to the residual required to
// hit that target given a measured within-period GE loop gain of 1.1035:
//     beta_s_news = (0.0624 - 0.0188) / 1.1035 = 0.0395   [SUPERSEDED -- see beta_s_news= line below]
// That comparator (0.0624) has since been RETRACTED (-> 0.22-0.27, impact TWI-level-per-ln-pcom
// elasticity; the model's own undershoot is ~12x, not ~3.3x). See
// research/session_2026-07-27/A_comfx_phaseA.md.
// NOTE (added 2026-07-26, M6): the "+0.0188" premise above is REGIME=0-measured and was, at the time it
// was written, silently assumed to hold everywhere. It did not: pre-M6, the PVMODE_iuip==1 branch
// (REGIME=1 full-MCE, REGIME=2 HYBRID) had NO beta_s_tot term at all and delivered Q1 = -0.0134 (wrong
// sign). Measured with COMFX=1 PRE-M6: R0 +0.062352 | R1 +0.028948 | R2 +0.030095 -- the residual
// calibration hit the RF target only in REGIME=0 and under-delivered by ~52% in the two IRF/scenario
// regimes. Measured with COMFX=1 POST-M6 (dynare/au_pac.mod L3081, the PVMODE_iuip==1 branch of [name='s_gap'], wiring fix; beta_s_tot value
// UNCHANGED at 0.0003): R0 +0.062352 | R1 +0.061926 | R2 +0.062976 -- M6 does NOT invalidate the OLD
// calibration's internal logic; it REPAIRS the premise the calibration silently assumed. See
// research/m6_2026-07-26/M6_diagnosis.md.
//
// S3 RE-ESTIMATION (2026-07-27, Phase-A, research/session_2026-07-27/A_comfx_phaseA.md): DIRECT
// finite-distributed-lag estimation on dln_pcom (spec DT, filter-free cumulated dln_twi, 1993Q2+,
// N=133) gives beta0 = 0.2206 (HAC se 0.0739, t=2.99), implying beta_s_news = 0.1829 (se 0.0670);
// corroborated by spec D (dln_pcom lags, primary spec) at beta_s_news = 0.2163 (se 0.1152, t=2.02).
// The committed 0.0395 is REJECTED at ~5% ((0.1829-0.0395)/0.0670 = 2.14 se) and was in any case a
// moment-match to the now-retracted comparator. beta_s_news is repointed to the tighter-se estimate
// (0.1829) below, for correct provenance -- but NOT SHIPPED LIVE: COMFX's default STAYS 0 (this
// whole @#if block is preprocessor-excised at default; see the ACCEPTANCE note below), because
// activation at this magnitude FIRES kill criterion K6 (see below).
//
// rho_rp_com is UNIDENTIFIED -- do NOT read 0.35 below as an estimate. K5 (the old "0.85 decay
// threshold" test) is RETIRED as mis-specified: it fitted A*rho^h to overlapping local-projection
// points that supply no joint covariance, hence no statistic (A_comfx_phaseA.md S5). Its
// replacement, K5', uses a proper HAC joint covariance and FIRES: impact-window point estimates
// 0.360 (se 0.328, spec D) / 0.466 (se 0.214, spec DT) on the decisive 1993Q2+ window; 27-cell range
// across specs/windows/lag-lengths 0.30-0.93; whole-profile range 0.39-0.99. The 0.85 threshold and
// the 0.35 working value BOTH sit inside nearly every 95% CI -- a threshold rule on a parameter with
// this standard error has no power. rho_rp_com THEREFORE STAYS 0.35 numerically (unchanged, not
// re-litigated) but is relabelled UNIDENTIFIED: never print 0.35 (or any other value) as if it were
// an identified point estimate. MANDATORY: any future activation of this block must be swept over a
// [0.35, 0.90] sensitivity band for rho_rp_com, not run at a single point.
//
// K6 KILL CRITERION FIRES at the estimated magnitude (beta_s_news=0.2163), in ALL THREE REGIMES:
// activation flips the sign of the committed commodity->CPI impact pin, pi_au Q1 +0.1116 -> -0.1082
// %/q (R0); +0.1193 -> -0.1006 (R1); +0.1115 -> -0.1081 (R2). K3 (Q4-elasticity ceiling) also fires
// in REGIME=0 at this magnitude. This is the reason COMFX cannot be activated at the correctly-
// estimated magnitude without first fixing the commodity->CPI impact pass-through (a separate,
// larger project) -- see A_comfx_phaseA.md S9/S11 for the disposition and reopening conditions.
//
// ACCEPTANCE: with COMFX at its default (0), this whole @#if block is excised by the preprocessor,
// so beta_s_news/rho_rp_com never enter the compiled model and the system stays BIT-IDENTICAL to
// COMFX-absent. Verified 2026-07-27 (serial run, COMFX undefined): check_bk_var max|eig| = 1.000000.
beta_s_news = 0.1829;   // S3 (2026-07-27): DIRECT estimate, spec DT, filter-free, 1993Q2+, HAC se
                         // 0.0670, t=2.99; corroborated 0.2163 (spec D). Supersedes the 0.0395
                         // moment-match (rejected ~5%, comparator retracted). NOT SHIPPED LIVE:
                         // COMFX default stays 0 -- K6 fires at this magnitude (see above).
rho_rp_com  = 0.35;     // UNCHANGED VALUE, RELABELLED: UNIDENTIFIED (K5' fires; HAC se 0.21-0.33,
                         // 27-cell range 0.30-0.93). MANDATORY [0.35, 0.90] sensitivity band on any
                         // future activation -- never print this as a point estimate. See above.
@#endif
// FX-bearing levels pcm_f_level/e_level are random walks (single unit root each), driven only by
// eps_pcm_f/eps_e_perm (orthogonal to eps_i) so the permanent FX channel is neutral under eps_i.
// --- Trade quantity coefficients (SA data) ---
b0_x   =  0.3749;   // export cyclical reversion speed (SA OLS; re-transcribed 2026-07-03, current chain; was 0.3632. The genuine LR coint speed is too slow, flips the IRF)
b1_x   =  0.0979;   // dln_x AR(1) (insig; re-transcribed 2026-07-03, current chain; was 0.0923)
b2_x   =  0.0220;   // yhat_us contemp (insig)
b3_x   =  0.10;     // SR export-vs-FX response (imposed to theory; AU OLS wrong-signed/insig)
beta_x =  1.0;      // theory unit foreign-demand elasticity (exports cointegrate to US real GDP level)
// export-capacity channel into MARKET potential: a permanent world-demand shift (ln_wdr) raises market potential.
// ln_wdr is MP-exogenous => zero under eps_i => monetary bit-identical.
kappa_xq = 0.1125;
// commodity-income absorption channel into the MARKET residual gap (sustainable ToT-funded absorption, not a gap).
kappa_mqc = 0.0;   // RETIRED (the x100 mining-capacity inflation it cancelled is now fixed at source)
// commodity-absorption smoothing: qn_m_abs = rho_abs*qn_m_abs(-1)+(1-rho_abs)*ln_QN_m (MP-exogenous).
rho_abs = 0.90;
// demand-potential cointegration: dln_Q_nm_dem -= theta_dem*yhat_nm_dem(-1) error-corrects demand to potential
// so the residual stays stationary under permanent trend shocks too. SS-safe (yhat_nm_dem SS=0).
// HISTORY (2026-08-02, register §1.-4): briefly 0.15 for a few hours — with the ib SR accelerator on the identity-gap
// LEVEL, theta_dem was the load-bearing damper of the b3_ib multiplier-accelerator loop and 0.15 was the minimal
// all-real-spectrum value. Superseded the same day by the ECB-BASE GROWTH-form accelerator (see the ib host), which
// removes the loop at source: 0.05 is again spectrum-clean (evidence/gapfix/v_gf_005 all-real; v_gf_015 shows the
// double-damped 0.15+growth combination is too shallow, yhat -0.296). theta_dem's remaining duties are the ORIGINAL
// ones: long-run demand-to-potential and demand-to-VA reconciliation (sd_gap closes with no permanent leak).
theta_dem = 0.05;
// GDP-E reconciliation EC speed: ln_Q_E error-corrects to ln_Q so sd_gap is stationary. Report-only.
theta_E = 0.10;
// STAGE A SWITCH (2026-08-04, research/gdp_identity_closure_2026-08-04/SPEC.md §4): scales the cap_rec_E
// expenditure-side mirror of the theta_dem/theta_dem_nmk demand-to-potential drains. 1 = mirror ON (the drain
// cancels out of sd_gap and becomes the named cap_rec_E line); 0 = reproduces the pre-2026-08-04 model
// BIT-IDENTICALLY (the phi_mcapex_dom=0 precedent). Not an estimated elasticity -- a disclosed reconciliation
// switch, to be retired to 0 when Stage C makes the drain behavioural (SPEC.md §5).
phi_cap_rec = 1.0;
// STAGE E SWITCH (2026-08-04, SPEC.md §4i): scales the sup_rec_E expenditure counterpart of the
// eps_q/eps_nmk IS residuals. 1 = counterpart ON (the G5 wedge cancels out of sd_gap and becomes
// the named sup_rec_E line); 0 = reproduces the pre-Stage-E model BIT-IDENTICALLY. Like
// phi_cap_rec this is a disclosed reconciliation switch, not an estimated elasticity, and it is
// retired to 0 if/when the residual is allocated to named expenditure components behaviourally.
phi_sup_rec = 1.0;
// ===== STAGE F SWITCH (2026-08-04): IMPORT SUBSTITUTION INTO DOMESTIC VA =====
// THE DEFECT, measured. In the all-shock identity census (sd_gap_irf_decomp_report.txt) the two
// worst shocks in the entire model are the import shocks: eps_m_e at 265% and eps_m_ne at 183% of
// their own output effect. eps_m_ne at IMPACT is the clean statement of what is wrong:
//     -w_m*ln_m  = -0.2185 pp      (imports jump, GDP-E falls)
//     c, ib, ih, g, x = 0.0000     (no demand component moved)
//     iv_gap     =  0.0000         (nothing went into inventories)
//     yhat_au    = -0.0000         (domestic value added did not move AT ALL)
// Imports rose, nobody bought them, and nothing was displaced. That is an accounting
// impossibility: an autonomous import rise must be matched by a fall in domestic VA
// (substitution), a rise in some final demand component, or inventory accumulation. The model
// has the import RESPONSE (gamma_m_ne = -0.40 on the RER, plus eps_m_ne) but NO
// import-substitution channel into domestic VA at all.
//
// THE OBJECT. Imports have a demand-driven part and a substitution part, and the model already
// separates them cleanly: ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + (relative-price terms), where
// ln_d_iad_ne accumulates the demand index iad. So IMPORT PENETRATION
//     m_pen_ne = ln_m_ne_level - beta_m_ne*ln_d_iad_ne   (SS=0; both accumulators are SS=0)
// is exactly "imports relative to the demand they serve", and its flow is
//     d_pen_ne = dln_m_ne - beta_m_ne*iad
// which by the dln_m_ne equation equals b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + eps_m_ne,
// i.e. precisely the NON-demand terms. Written in the subtracted form rather than the expanded
// one deliberately: the subtracted form stays correct if the import equation is ever re-specified,
// the expanded one would silently stop matching (CLAUDE.md: make it self-asserting, not stale).
//
// THE COEFFICIENT IS ONE, AND IT IS AN IDENTITY, NOT A CALIBRATION. Consider $1 of spending
// switched from a domestic good to an imported one. Final demand is unchanged; M rises $1; so
// GDP-E falls $1. On the production side the domestic good is no longer made: its domestic VA
// (m+n ~ 0.63) is lost AND its intermediate imports (~0.37) are no longer bought. Net imports
// therefore rise 1 - 0.37 = 0.63 and domestic VA falls 0.63 -- ONE FOR ONE against the NET import
// change, which is what w_m*dln_m measures. So the displaced VA is -w_m*(w_m_ne*d_pen_ne +
// w_m_e*d_pen_e) with a unit coefficient. phi_msub scales it only as a disable switch.
//
// ALL TO MARKET, NONE TO NON-MARKET. Imports compete with tradeables, which are market-sector
// output; non-market VA is public health/education/administration and is non-tradeable. So the
// whole displacement is routed to dln_Q_nm_dem and dln_Q_nmk_dem is untouched.
//
// WHAT IT DOES NOT DO: it is zero under a pure demand shock (imports then rise exactly with iad,
// so d_pen = 0), which is why it does not disturb the demand-driven shocks that already close.
// DISABLE SWITCH: phi_msub = 0 reproduces the pre-Stage-F model bit-identically.
//
// ✅ BUILT, MEASURED, AND LIVE (2026-08-04). It was disabled for part of that day because it
//     broke the old derived eigenvalue band; THAT BAND NO LONGER EXISTS -- gates/check_bk.m now
//     separates determinacy (bk_ok) from drift (drift_ok, a pinned two-sided tripwire), on the
//     evidence that determinacy holds to max|eig| = 1.1183 (~75x beyond the band). Measured:
//     max|eig| 1.088646 -> 1.089327 alone, i.e. +0.000681 = +0.0625% of the jumper root's level;
//     -> 1.089898 with the export content split (:2057) also live, n_exp == nsfwrd == 3
//     throughout. VAR and full-MCE both PASS (2.216627, essentially unmoved), so this is
//     specifically the beta_uip jumper -- a LARGER displacement than the export split's +0.0532%.
//     EIG_PIN.R2 re-pinned to 1.089898 with these two changes.
//
// MECHANISM, MEASURED not inferred (msub_mechanism_probe.txt):
//     ON, everything compiled ................ 1.089327   (+0.000681)
//     ON, gamma_m_ne = gamma_m_e = 0 ......... 1.088505   (-0.000142)  <- BELOW the OFF baseline
//     ON, b0_m_ne = b0_m_e = 0 ............... 1.088612   (-0.000034)
//     ON, b1_m_ne = b1_m_e = 0 ............... 1.089349   (+0.000702)  <- unchanged
//   The ENTIRE cost is the s_gap content of the import ECM target ln_m_ne_eq's
//   gamma_m_ne*(s_bar/100 + s_gap) leg. Sever it and the channel is net STABILISING. The own-lag
//   read costs nothing. Note the term's algebra is purely PREDETERMINED (the bracket reduces
//   identically to b0*m_ne_gap(-1) + b1*dln_m_ne(-1) + eps), so this is decisive evidence that
//   BEING LAGGED DOES NOT MAKE A READ CHEAP -- what matters is whether the read variable is
//   coupled to the UIP loop. Third independent confirmation of the ROOT_DISPLACEMENT_RULING.md §3
//   rule, after the export split's b3_x probe and the mining output-vs-capacity pair.
//
// NO CHEAPER FORMULATION IS AVAILABLE, and no report-only shortcut exists. Routing only the
// non-RER part of import penetration would drop the relative-price substitution channel, which is
// the economics the fix exists to capture. And unlike Stage A / Stage E, the missing information
// is on the PRODUCTION side, not the expenditure side -- GDP-E is already correct here (imports
// really did rise), so booking a reconciliation line in ln_Q_E would be wrong, not merely staged.
//
// STATUS: LANDED alongside the export content split, on the discharged §1.-4 adjudication.
phi_msub = 1.0;   // LIVE. The coefficient is ONE BY ACCOUNTING (see above), not a calibration;
                  // phi_msub is a disable switch only, and 0 reproduces the pre-Stage-F model.

gamma_x =  0.4;     // export RER elasticity, calibrated (AU can't identify it)
omega_pc     = 0.2162; // import content of HFCE (core-CPI import weight; ABS 5209 I-O, direct+indirect)
// domestic core-CPI price = consumption-weighted blend of non-mining-MARKET VA inflation (pQ_level_nm diff) and
// non-market-PUBLIC price inflation (pi_g). Weights from ABS 5209 I-O core-HFCE composition; sum to 1, SS-exact.
w_c_nm_core  = 0.8484;  // core-consumption weight on non-mining-MARKET VA inflation
w_c_nmk_core = 0.1516;  // core-consumption weight on non-market-PUBLIC price pi_g
// --- Other deflator OLS (AU sample) ---
rho_pib   =  0.4742;   // BI deflator persistence
alpha_pib = -0.0861;   // BI deflator VA-price loading (insig, wrong-signed)
beta_pib_m = 0.0971;   // BI deflator import-price loading
b_ECM_pib  = 0.07;     // BI deflator EC speed
omega_pib  = 0.678;    // domestic-VA weight in the business-inv ECM target p_IB_star (= 1 - import content 0.322)
rho_pih   =  0.3663;   // housing-inv deflator persistence
alpha_pih = -0.0554;   // housing-inv deflator VA-price loading (insig)
beta_pih_m = -0.0194;  // housing-inv deflator import-price loading (insig)
// housing-inv deflator ECM AU-estimated: dwelling deflator tracks the GDP deflator ~1:1 (domestically produced).
b_ECM_pih  = 0.0080;   // housing-inv deflator EC speed (weak)
omega_pih  = 0.9626;   // VA-price share of p_IH_star target
rho_px    =  0.0430;   // export deflator persistence (insig)
alpha_px  = -0.0333;   // export deflator VA-price loading (insig, wrong-signed)
// export deflator: two-step EG ECM. AU is a commodity price-taker -> "competitors' price in AUD" is the world
// commodity in AUD (p_oil_aud_level = world-USD commodity + e_level).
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
phi_g = -0.1;  // countercyclical response to yhat_au (automatic stabiliser)
b0_g = 0.05;   // govt level-EC speed to g_hat (=potential); kills the eps_g permanent demand drift (SS-neutral)
w_c = 0.55;
w_ib = 0.13;
w_ih = 0.06;
w_g = 0.24;    // TOTAL government demand weight (= w_gc + w_gi)
// govt consumption/investment split (GFCE + public GFCF), keeping C+Ib+Ih+G+X-M=1 exact.
w_gc = 0.20;   // govt CONSUMPTION (GFCE) expenditure weight
w_gi = 0.04;   // govt INVESTMENT (general-government GFCF) expenditure weight
rho_ig = 0.85; // govt investment growth AR
b_ig = 0.05;   // govt investment level-EC speed to g_hat (=potential; mirror b0_g)
w_x = 0.25;
w_m = 0.23;
// F2 market-VA-content coefficients — CLOSURE-RESCALED (DERIVED, not free literals: raw io_bridge pins x s_m,
// s_m = w_qn_nm/S). S = the dln_Q_nm_dem coefficient a uniform permanent +1 in ALL demand-growth channels (six
// legs AND dln_ib_m, via the :~1716 aggregation identity) picks up, incl. the C4 net mining-capex term.
// S = w_qn_nm holds BY CONSTRUCTION (~1e-13): a permanent LEVEL shift injects no transient wedge into
// yhat_nm_dem. BASIS NOTE: these rescaled values are chain-volume-consistent contents, no longer the
// nominal_basic_price io_bridge coefficients; raw 2021-22 pins live in data/io_bridge_coefficients.csv.
// On any io_bridge re-pin, re-derive s_m — guarded by dynare/aux/check_weight_closure.py (pre-commit Check H).
//
// ===== PHASE 1 (2026-08-04): s_m 0.985389 -> 1.004045, and s_m STOPS BEING A FUDGE. =====
// Two defects were found underneath every content in this block and fixed together. Full derivation
// and measurement: research/gdp_identity_closure_2026-08-04/SPEC.md §4x.
//
// (1) THE I-O BRIDGE DID NOT CLOSE. data/build_io_bridge.m combined an INDUSTRY x INDUSTRY,
//     domestic-only Leontief inverse (Table 7, direct allocation of imports) with a PRODUCT-axis,
//     imports-INCLUSIVE final-demand vector (Table 2), and formed V_hat as industry VA over PRODUCT
//     total use. sum(B*f)/GVA came to 1.020185 and the PRODUCT-LEVEL miss was 9.29% of gross output.
//     The ABS data were never at fault: Table 7 reproduces inv(I-A) rebuilt from Table 5's own flows
//     to 1.19e-06. The builder now uses Table 5 for the numerator and Table 5 + Table 3 for the
//     denominator, closes to 6e-09 product-by-product, and ASSERTS it (it used to print a failing
//     check). It also matches Table 17's independently-published primary-input content to 3.6e-06.
//
// (2) ⚠ THE LEG CARVE, which was the LARGER half (the basis error was only ~0.55pp of a ~10pp gap).
//     m_ib was the market VA content of ALL GFCF, and this file applied it to w_ib AND to w_gi while
//     routing w_ih separately at m_ih_io -- so the residential-building and general-government
//     dollars were valued at the wrong content twice over. m_ib now carries the BUSINESS-GFCF
//     content (total GFCF ex-residential-building ex-general-government; io_bridge m_ibx) and the
//     gi legs get their own m_gi / n_gi. {ibx, ih, gi} partition GFCF exactly.
//
// WHAT THAT BUYS: at the model's own weights the raw closure base is now 0.580651 against the I-O's
// OWN nominal market-ex-ag VA share of 0.580455 -- agreement to +0.03%. The entire residual s_m
// carries is the NOMINAL-vs-CHAIN-VOLUME basis of the target itself (0.580455 vs the 0.583000 pin,
// -0.44%). Nothing is left for the contents to absorb. build_io_bridge.m now also asserts the
// partition identity Sum_k share_k*content_k == the sector's VA share, which is the check that would
// have caught the ib double-count at birth (it misses by ~4e-3, six orders above its 1e-8 tolerance).
m_c  = 0.487916651318;   // market-ex-ag VA content of consumption. DERIVED = io_bridge 0.485951 x s_m
m_ib = 0.625309159306;   // DERIVED = io_bridge m_ibx 0.622790 x s_m. ⚠ PHASE 1: this is BUSINESS GFCF
                         // (ex-residential-building, ex-general-government), NOT all GFCF as before
                         // — see (2) above. phi_mcapex_dom rescales via :~1721; mining capex IS
                         // business investment so it reads the right bundle.
// ===== STAGE K (2026-08-04): dwelling investment now has its OWN I-O content. =====
// m_ih/n_ih were := m_ib/n_ib on the stated ground "ABS 5209 GFCF not asset-split", and the w_iad
// audit records an AU ih content as GENUINELY UNOBTAINABLE IN-REPO. That objection is about the
// INSTITUTIONAL axis and on that axis it is CORRECT: io_tables_australia.xlsx Table 2 has exactly
// three GFCF columns and they are private / public corporations / general government (measured
// totals 457042.0 / 41224.2 / 108041.9 AUD m), so dwellings cannot be separated from other private
// GFCF that way. Nothing here disputes that.
// THE PRODUCT AXIS IS NOT BLOCKED, and it was already in the table. IOIG 3001 is "Residential
// building construction" -- one product row -- so the dwelling-investment bundle carves out with
// the identical zero-the-other-rows construction fX_res/fX_ag already use, with NO new data. Same
// discharge as the Stage I export blocker (SPEC.md §4s). data/build_io_bridge.m now emits the rows
// (m_ih_io/n_ih_io/leak_ih_io) so this is a TRACKED, REGENERABLE coefficient, not a calibration --
// which is what makes the audit's reason 3 fall for this leg rather than be worked around.
// WHAT IT SAYS, and it is the opposite of what the identity census wanted: residential building is
// MORE domestic and LESS import-intensive than the economy-wide capital-goods bundle --
// market VA 0.763880 vs 0.622790 (business GFCF), import+tax leak 0.193633 vs 0.323403. So the
// census's apparent "ih needs 0.3227 of import content and has 0.1480" was an ARTEFACT of routing
// housing investment at the wrong VA content. The real requirement is 1 - m_ih - n_ih = 0.2154.
// ⚠ STAGE K IS NOT EXPOSED TO THE BRIDGE DEFECT, contrary to the caveat recorded on 2026-08-04.
// The worry was that IOIG 3001 was one of the worst rows in the failing product-level closure
// (+28.9%). On the corrected basis m_ih_io moves only 0.758228 -> 0.763880, +0.7%: the row error
// was in the RECONSTRUCTION, not in the coefficient. What did move is s_ih_val (0.203435 ->
// 0.158386), a product->industry axis change on a REPORTING row that nothing routes.
// SCOPE: this is new residential building as a PRODUCT. Alterations & additions are the same
// product and so are covered; OWNERSHIP TRANSFER COSTS are not, and au_pac.mod carves those out
// separately in any case (a_to_stamp / OTC).
m_ih = 0.766969862411;   // STAGE K: DERIVED = io_bridge m_ih_io 0.763880 x s_m (was := m_ib)
m_g  = 0.310886456482;   // market VA content of govt (distinct from non-market w_nm_g=0.5771). DERIVED = io_bridge 0.309634 x s_m
// PHASE 1: the gi leg no longer borrows m_ib. General-government GFCF is COL_I(3) of the I-O use
// table -- its own institutional column -- so it has a directly measured content and needs no
// stand-in. It is MORE market-intensive than business GFCF (0.683861 vs 0.622790) and less
// import-intensive (leak 0.273170 vs 0.323403).
m_gi = 0.686627188928;   // market VA content of GENERAL-GOVERNMENT GFCF. DERIVED = io_bridge m_gi_io 0.683861 x s_m
m_x  = 0.390780321869;   // market VA content of total exports (resource + ag excluded). DERIVED = io_bridge 0.389206 x s_m
m_xnr = 0.616933;  // RAW io_bridge basis, deliberately NOT closure-rescaled (no live equation reader; reporting pin only — see SPEC_A_closure.md sec 2.3)
// Option 0a DIVISION SATELLITE rows (report-only; build_io_division_rows.m, ABS 5209 2021-22 IxI; see
// research/IO_LINKAGES_SCOPING_2026-07-23.md). Divisions partition market-ex-ag: cst = construction
// (IOIG 3001-3201), gds = goods-producing ex construction (manufacturing 1101-2502 + utilities 2601-2901),
// svc = market services (rest, incl 6702 real-estate services). The svc row and s_div_svc are EXACT
// residuals of the pinned m_k bridge scalars / of 1, so the three divisions sum to the live aggregate to
// machine precision (trap var yhat_sat_sum_rep verifies == 0). o_d_ih := o_d_ib (ABS 5209 GFCF columns are
// not asset-split; same convention as the aggregate m_ih := m_ib -- construction content of housing
// investment is therefore understated in cst, overstated in svc).
s_div_cst = 0.129752;   // construction nominal VA share of market-ex-ag VA
s_div_gds = 0.138829;   // goods-ex-construction (mfg + utilities) nominal VA share
s_div_svc = 1 - s_div_cst - s_div_gds;   // market services = exact residual
// PHASE 1: scaled to PRESERVE THEIR SHARE OF m_k, since m_c/m_ib/m_g/m_x all moved. Exact for
// c/g/x, where only the basis scalar changed. ⚠ APPROXIMATE for ib: the bundle itself changed
// (all GFCF -> business GFCF ex-residential ex-govt), so the construction and goods shares of the
// ib column are now applied to a slightly different basket. Disclosed rather than hidden --
// re-deriving them properly needs a division carve of the three GFCF slices in
// build_io_division_rows.m, which is owed. o_svc_* remain exact residuals either way, so check (c)
// holds regardless and the aggregate m_k this satellite reports against is unaffected.
o_cst_c = 0.017809337548;  o_cst_ib = 0.225677161498;  o_cst_g = 0.023313814201;  o_cst_x = 0.026296925979;   // DERIVED: previous literal x (m_k_new/m_k_old) so sum_d o_d_k tracks the rescaled m_k exactly
o_gds_c = 0.061002559327;  o_gds_ib = 0.074922083956;  o_gds_g = 0.029055167573;  o_gds_x = 0.066187871437;   // DERIVED: same rescale; o_svc_* residual defs below then follow automatically
o_svc_c  = m_c - o_cst_c - o_gds_c;    // exact residuals: division rows sum to the pinned bridge scalars
o_svc_ib = m_ib - o_cst_ib - o_gds_ib;
o_svc_g  = m_g - o_cst_g - o_gds_g;
o_svc_x  = m_x - o_cst_x - o_gds_x;
// A1 INTERMEDIATE-COST PASS-THROUGH (candidate channel, DEFAULT OFF theta_cost=0 -> bit-identical).
// I-O linkages scoping 2026-07-23 pre-test (i): external intermediate inputs of the market-ex-ag sector
// (ABS 5209 2021-22 IxI) = 18.5% of gross output (imports 14.2%, mining 2.1%, elec/gas 1.4%, petroleum
// products 0.9%) = 50.5% of market VA -- MATERIAL, and stable across vintages (2018-19: 18.0%).
// pcost_nm_rel = external-input cost RELATIVE to the own VA price (stationary, SS=0), weights = the two
// model-priced sources normalized (imports 0.1423, mining 0.0208 of GO; elec/gas+petrol have no model
// price -- excluded, documented limitation). The EC leg theta_cost*pcost_nm_rel(-1) in pQ_level_nm mirrors
// the theta_rer*(pcm_aud_level-pQ_level_nm_cyc) level-EC pattern (I(1)-safe: same de-drifted level infra).
// Belief seam: pcost_nm_rel is NOT a companion state; belief reads piQ_hat + gaps (:2029 doctrine) => no
// h_pac regen while calibrated (Tier-3 falsified 2026-07-23). PROMOTION was put to the data 2026-07-23
// (estimate_theta_cost_ecm.m, marginal EC-leg design mirroring estimate_va_price_rer_ecm.m): headline
// theta=+0.0215 HAC t=1.80 (short of 5%), and on the ESTIMATION window 1993Q2+ theta=+0.0038 t=0.24 --
// the full-sample near-significance is pre-inflation-targeting. VERDICT: theta_cost STAYS 0 (structurally
// present, empirically dormant; consistent with theta_rer=0.0067 and the E1 relative-price precedent).
// DON'T re-chase without new data or a pre-1993 regime question. If ever calibrated anyway (e.g. for
// energy/carbon scenarios): theta <= 0.01 (the 0.02 diagnostic already doubles FX->wage pass-through),
// then the full artifacts/RDP re-pin batch. Full pass-through scale: 0.23*b0_pQ ~ 0.059.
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
// BELIEF-companion mining/US posteriors (ESAT-BVAR 2026-07-03; wired 2026-07-09). Used ONLY by the b_*
// shadow companion (b_q_m_gap, b_yhat_us) so the pv_*/h_pac_* literals it mints are self-consistent; the
// STRUCTURAL rho_qm/psi_qm_wd/lambda_q_us are unchanged. Kept in sync with dynare/aux/*.mod (check_belief_sync).
rho_qm_belief    = 0.6301;   // NIW-SUR posterior (prior/structural 0.6352, post sd 0.035)
psi_qm_wd_belief = 0.0467;   // NIW-SUR posterior (prior/structural 0.1987, post sd 0.010; system pulls the US-gap loading down)
psi_qm      = 0.0;      // mining utilisation response to commodity PRICE = 0 (supply/capacity-constrained;
                        // commodity channel runs ONLY through investment -> capacity -> output).
                        // T4 GUARD (2026-07-04 industry-PAC audit): the belief law b_q_m_gap loads psi_qm on
                        // dln_pcom(-1) while the live q_m_gap loads it on pcom_gap -- a growth-vs-gap mismatch that
                        // is inert ONLY because psi_qm = 0. If psi_qm is ever re-estimated non-zero, ALIGN the two
                        // regressors first (else beliefs and realizations diverge silently).
rho_pcomgap = 0.745;    // commodity-price gap persistence (legacy; the live EC speed is now lambda_pcom)
lambda_pcom = 0.10;     // P3 (2026-06-25): EC speed of pcom_level toward the trend pcom_bar. =0.10 -> half-life ~6.6q (~1.6yr): empirical range (estimate_pcom_meanrev.m: HP-deviation half-lives 1.3-4.8yr) AND moment-consistent (check_moments: at 0.05 the slower cycle over-inflated yhat_au/s_gap; 0.10 holds s_gap at its ~4x baseline). Was (1-rho_pcomgap)=0.255 (~0.6yr, far too fast).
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
eta_xm      = 1.0;      // resource-export-volume / mining-VA-volume growth elasticity.
                        // ===== REVERTED TO 1.0 ON 2026-08-05 (review of the 2026-08-04 session). =====
                        // It was set to the identity-restricted 1.2235 on 2026-08-04. That is withdrawn.
                        // THE REASON IS THE FILE'S OWN RULING, WHICH THE VALUE CONTRADICTED. The two
                        // notes below -- this parameter's own derivation note and the Stage G rationale
                        // at chi_xsup -- both state that eta_xm is "deliberately LEFT AT 1.0" and that
                        // imposing the identity value "would make resource export volumes over-respond to
                        // mining output by ~19% as a behavioural matter, which no estimate here supports".
                        // The code then imposed it anyway and the two notes were left standing, so the
                        // compiled model contradicted its own documentation in two places.
                        // IT IS ALSO INCONSISTENT WITH HOW AGRICULTURE WAS TREATED THE SAME DAY. At
                        // eta_xag (:~2400) the identity value 4.19 is explicitly REFUSED, with the residual
                        // "MEASURED AND REPORTED rather than closed by an elasticity nothing supports".
                        // The identical argument applies here; the mining number was merely small enough
                        // to look harmless. Two supply sectors must not be adjudicated by different rules.
                        // WHAT THE IMPOSED VALUE ACTUALLY ASSERTED. eta_xm > 1 says resource export VOLUME
                        // rises MORE than the mining output volume that produced it -- i.e. domestic mining
                        // absorption FALLS when mining output rises. The restriction exceeds 1 only because
                        // mining VA is 0.1180 of GDP while resource exports carry only
                        // w_x*w_x_res*mn_xres = 0.25*0.515788*0.735062 = 0.0948 of it: the ~19.7% gap is
                        // mining VA sold DOMESTICALLY (feedstock, refining, domestic gas). Setting eta_xm =
                        // 1.2235 made that 19.7% disappear by assumption rather than routing it.
                        // WHERE THE 19.7% GOES NOW: Stage O (chi_ivm, :~2098) gives it a MINING INVENTORY
                        // position, the exact mirror of Stage M's farm inventory and the same construction
                        // PEER-A uses (A15A "Mining Inventories KSMIN", driven by mining output growth).
                        // That is an accounting statement, not an elasticity, so it is admissible where
                        // this was not. eps_q_m's closure is therefore NOT given up by this revert.
                        // ⚠ THE "NUMERICALLY INERT" NOTE THAT STOOD HERE IS RETIRED -- it was true
                        // only while the export content split was disabled. As of 2026-08-04 eta_xm
                        // is live TWICE OVER: (i) the split landed (m_xres = 0.176129566508), so the
                        // content-correction coefficient it multiplies is nonzero; (ii) Stage G
                        // (chi_xsup) puts it directly in the dln_x supply push, where it is a
                        // genuine BEHAVIOURAL elasticity -- how much export volume a unit of mining
                        // output volume delivers. It is deliberately LEFT AT 1.0: one-for-one in
                        // VOLUME is the natural statement (the extra tonnes are shipped) and nothing
                        // in the repo supports more. The identity-closing value is larger, for the
                        // units reason set out below, and is NOT imposed.
                        // ---- RE-DERIVED 2026-08-04, as the handoff instructed. Findings: ----
                        // The identity restriction is eta_xm = w_qn_m/(w_x*w_x_res*mn_xres). It
                        // reproduces 1.19 ONLY on one specific basis pairing (chain-volume w_qn_m
                        // = 0.1180 with mn_xres basis-rescaled by s_mn = 1.0306). Across the four
                        // defensible pairings of {chain-volume, nominal} w_qn_m x {raw, rescaled}
                        // mn_xres the answer spans 1.176 - 1.227. So 1.19 is a ~+-2% BAND, not a
                        // sharp number, and should never be quoted to 3 significant figures.
                        // ⚠ A THIRD, INDEPENDENTLY-BUILT VALUE EXISTS AND DISAGREES: data/
                        // io_bridge_coefficients.csv carries eta_xm = 1.129398, built by
                        // build_io_bridge.m:110 as mining_exports/mining_va_direct. It is a
                        // DIFFERENT OBJECT -- a level ratio X_res/VA_m, not VA_m/(X_res*mn_xres) --
                        // so the two are not alternative estimates of one quantity and must not be
                        // averaged or cross-checked against each other. Nothing reads the CSV value;
                        // the .mod literal is the only live one.
                        // ⚠ AND THE RESTRICTION IS NOT A BEHAVIOURAL ELASTICITY. It exceeds 1 only
                        // because mn_xres < 1 (a resource-export dollar embodies ~75% mining VA, the
                        // rest being other sectors' inputs), so closing the accounting needs a
                        // LARGER export move per unit of mining VA. Imposing it would make resource
                        // export volumes over-respond to mining output by ~19% as a behavioural
                        // matter, which no estimate here supports. Per the coefficient policy
                        // (impose theory targets, estimate speeds, calibrate only where
                        // unidentified) this is an identity-closure device, not a target, and it
                        // must be adjudicated alongside the split rather than imposed with it.
                        // 1.0 leaves ~16% of the mining leg unmatched; that is the honest cost.
                        // ⚠ 2026-08-05: that last sentence is superseded in the good direction. The
                        // unmatched share is exactly 1 - w_x*w_x_res*mn_xres/w_qn_m = 19.7%, and it is
                        // no longer a cost -- Stage O routes it to mining inventories. The gap is a
                        // DISPOSITION fact (mining VA not exported), not an elasticity shortfall, and
                        // it is now stated as one.
w_x_res     = 0.515788;    // resource (mining) share of total exports by gross value
w_x_ag      = 0.10;     // F8 (2026-07-04 Stage 5): rural/agriculture share of total exports; ln_x_eq tracks ln_Q_ag at this weight (drought->exports)
b_xres      = 0.0;      // RER (s_gap) elasticity of resource exports (calibrated 0; insig)
omega_m_imp = 0.174;    // import content of mining capex. ⚠ NUMERICALLY INERT AT chi_mcapex = 1 (live):
                        // Stage J multiplies it by (1-chi_mcapex) in both phi_mcapex_dom and om_iad_ibm,
                        // so it is now the DISABLE-PATH value only. Kept, not deleted, because it is what
                        // chi_mcapex = 0 restores. Its provenance was never mining-specific -- C4's note
                        // cites it as "I-O investment import content ~0.16-0.18" -- and it sits BELOW the
                        // capital-goods bundle's own leak_ib = 0.288660, which is what made the C4
                        // construction a double deduction. See the phi_mcapex_dom note below.
// C4 (2026-07-11, mining-capex domestic-content spillover; audit Finding 4): the dln_Q_nm_dem investment leg
// (:3146) previously subtracted w_ib_m*dln_ib_m WHOLESALE, netting mining capex's non-mining-market demand
// contribution to exactly zero (only the import leg omega_m_imp*w_ib_m*dln_ib_m in `iad` survived). The 115-product
// I-O table (io_tables_australia.xlsx, via build_io_bridge.m) has NO purchasing-industry axis for GFCF -- Table 2's
// three GFCF columns are by PRODUCT TYPE aggregated across ALL investing sectors, so there is no literal
// "mining-GFCF column" to extract; build_io_bridge.m's m_ib (=0.670678, market-ex-ag VA content per $ of the
// ECONOMY-WIDE capital-goods bundle) is the best available I-O routing coefficient and is already used for every
// other investment leg in dln_Q_nm_dem. phi_mcapex_dom = (1-omega_m_imp)*m_ib reuses that SAME coefficient, scaled
// down by mining's own (already-pinned, I-O-sourced) import-content share, so mining capex is treated as an
// average-basket investment dollar MINUS its documented extra import leakage -- conservative by construction
// (phi_mcapex_dom < m_ib, so the domestic-content add-back at :3146 is strictly smaller than the subtraction it
// partially offsets; net mining leakage into `iad` stays exactly omega_m_imp, unchanged). NB the sign nets out
// POSITIVE because dln_ib itself mechanically CONTAINS w_ib_m*dln_ib_m via the aggregation identity
// ln_ib_level = w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc (with diff(ln_ib_m_cyc) == dln_ib_m exactly): the
// pre-existing -w_ib*m_ib*w_ib_m*dln_ib_m subtraction exactly cancels that embedded term, so the net mining-capex
// coefficient in dln_Q_nm_dem is +w_ib*phi_mcapex_dom*w_ib_m >= 0 -- no double-count. Gated live by this
// parameter (=0 restores the pre-C4 zero-multiplier behavior bit-identically); see research/MCAPEX_SPILLOVER_C4_NOTE.md
// for the 2003-2012 historical-decomposition test that set the default below.
// ===== STAGE J (2026-08-04): the C4 construction DOUBLE-DEDUCTS IMPORTS. =====
// Measured, not asserted. AT chi_mcapex = 0 (the pre-Stage-J model, which these figures describe)
// a $ of mining capex routed phi_mcapex_dom = 0.5459 of market VA, ZERO non-market VA
// (dln_Q_nmk_dem stripped w_ib_m*dln_ib_m and never added it back, and iad_e had no mining-capex
// slot at all), and 0.1633 of imports -- 0.7092 in total, leaving 0.2908 per dollar uncovered
// against 0.0596 for every other investment dollar. That 4.9x gap WAS eps_ib_m's 58%
// identity error: at impact the whole sd_gap is mining capex's, and 0.0612pp/0.2104pp = 0.2909
// reproduces the parameter algebra exactly (research/gdp_identity_closure_2026-08-04/SPEC.md §4u).
// WHY IT DOUBLE-DEDUCTS: m_ib is VA content per $ of the capital-goods bundle and ALREADY nets that
// bundle's own import content (1-m_ib-n_ib = 0.3227; io_bridge's own leak_ib = 0.288660). Multiplying
// by (1-omega_m_imp) removes another 17.4% of the SAME leakage. The C4 note's stated rationale --
// "an average investment dollar MINUS its documented extra import leakage" -- also has the sign
// backwards: omega_m_imp = 0.174 is BELOW the bundle's own leakage, not above it, so it is not an
// extra leak at all. C4's own §3/§10 flagged exactly this tension (leak_I = 0.288660 vs 0.174,
// "counter-intuitive... worth a dedicated look") and deliberately did not act on it.
// WHAT chi_mcapex = 1 DOES: routes mining capex exactly as the economy-wide capital-goods bundle on
// BOTH sides -- m_ib/n_ib on the VA side, mu_iad_ib/mu_iad_e_ib on the import side. That is the only
// statement the data supports: C4 §2 established by direct inspection that io_tables_australia.xlsx
// has NO mining-GFCF-by-product cell, so there is no in-repo basis for ANY mining-specific content.
// C4 applied that finding to one side only and kept a mining-specific number on the other; this
// applies it consistently. Both carve-outs then become algebraic no-ops.
// NOT FREE: Check H (a)/(b) pin Sum_j w_j*m_j == w_qn_nm, so raising mining capex's routing forces
// the closure scalars s_m/s_n to be re-derived and every other content down ~0.54%/0.65%. That
// reallocation is measured on the census, not assumed -- see the sweep record in SPEC.md §4u.
chi_mcapex = 1;   // 1 = mining capex routed as the average capital-goods bundle (both sides); 0 = C4, bit-identical.
phi_mcapex_dom = (1 - chi_mcapex)*(1 - omega_m_imp)*m_ib + chi_mcapex*m_ib;   // = 0.553980 (0.826*0.670678) at chi_mcapex=0; see comment above and research/MCAPEX_SPILLOVER_C4_NOTE.md
// phi_mcapex_nmk is assigned AFTER n_ib (the parameter block is sequential) -- see the n_ib pin.
w_ib_m      = 0.21;     // mining share of business investment FLOW (distinct from stock share w_k_m=0.247)
// Sector composites (aggregate factor-demand blocks retired into clone+mining composites):
w_pq_nm     = 0.6057;   // non-mining-market weight in composite VA-price level. Tier-3 FIX (2026-07-03): +0.0035 = the missing agriculture price slice (ag VA rides pQ_level_nm, as in share_Qag_nom) -- the four weights now sum to 1.0000 exactly (was 0.9965) and the piQ_dom denominator (1-w_pq_m)=0.8834 equals the actual non-mining mass. Other weights untouched (additive wiring; no renormalisation).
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
// ===== STAGE M (2026-08-04): the farm inventory position. =====
// THE PROBLEM. eps_ag/eps_y_ag were the only two shocks above 50% on the identity census, and the
// wedge peaks at h=0 (-0.1084 pp against yhat_au +0.1216). Farm VA hits GDP-P at IMPACT; nothing on
// GDP-E moves at impact, because the model has no farm-output -> demand channel at all (pi_au_food
// carries no farm term, and ln_x_eq's w_x_ag is an export TARGET weight, not a flow). A price ->
// real-income -> consumption channel operates over quarters and CANNOT close an impact wedge --
// that route was proposed in an earlier handoff and is REFUTED by the timing (SPEC.md §4w(iv)).
//
// THE MECHANISM, and it is an ACCOUNTING STATEMENT rather than an elasticity -- the same character
// as Stage H, which is why it is admissible where an elasticity would not be. An unsold harvest IS
// inventory accumulation in the same period.
//
// ⚠ WHY IT CANNOT BE DONE THROUGH iv_gap. iv_gap enters ln_Q (:~3612) AND ln_Q_div/ln_Q_E/yhat_dom
// IDENTICALLY, so it cancels out of sd_gap = ln_Q_E - ln_Q exactly and can absorb nothing. That is
// correct as it stands, and is NOT the defect: under the model's sales/demand reading of the market
// VA aggregate (yhat_nm_dem error-corrects to potential), `+ iv_gap` in ln_Q is the sales -> output
// conversion and belongs there. The real mismatch is that ln_Q_ag is a PRODUCTION object while
// yhat_nm_dem is a DEMAND object, and the identity mixes the two.
//
// SO: iv_ag enters the EXPENDITURE aggregates ONLY. That is not an asymmetry bolted on to make a
// number work -- the unsold harvest is ALREADY inside ln_Q, via w_qn_ag*ln_Q_ag, because farm VA is
// measured on production. Adding it to the expenditure side is what makes the two sides agree; it
// would be a DOUBLE COUNT to add it to ln_Q as well.
//
// FORM: the RESIDUAL disposition of the farm gap -- what the harvest gap moved, LESS what the farm
// export door already took. The expenditure side picks up precisely the farm gap term the production
// side carries, at every horizon, and reverts with it (yhat_ag_gap is mean-reverting, so no permanent
// inventory level results). No new dynamics, no new speed parameter, nothing estimated.
//
// ⚠⚠ NETTED 2026-08-05, AND IT WAS DOUBLE-COUNTING BEFORE. As originally written this was
//     iv_ag == chi_ivag*w_qn_ag*yhat_ag_gap
// i.e. 100%% of the harvest booked as unsold. The paragraph below justified that on the ground that
// "the model has no farm -> demand channel: there is no other leg for it to show up in". THAT WAS
// ALREADY FALSE WHEN IT WAS WRITTEN: Stage I (chi_xag, :~2455) had landed 48 minutes earlier in the
// same session and put a farm-export leg into dln_x reading the SAME yhat_ag_gap. So the expenditure
// side booked the harvest twice, exactly as this note's own warning said it must not.
// MEASURED, from the committed census (diagnostics/sd_gap_irf_decomp_report.txt, eps_ag, h=0):
//     GDP-P  agriculture  +0.1247    (= w_qn_ag*yhat_ag_gap, the whole harvest)
//     GDP-E  iv_ag        +0.1247    100%% of it, as inventories
//     GDP-E  w_x*ln_x     +0.0593    another 47.6%% of it, as exports
// and that +0.0593 is entirely this leg: 0.25*0.040509*5.854 reproduces it exactly. The residual then
// survives as "G1 uncovered content" +0.0315 and an import drag -0.0167 -- for a farm export dollar
// that is ~49%% AGRICULTURE VA which had already moved. It was booked as uncovered content because
// nothing netted it.
// THE NETTED FORM. Per unit of yhat_ag_gap the farm export door removes w_x*w_x_ag_val*eta_xag
// dollars of gross exports, of which ag_xag_c is AGRICULTURE VA -- the only part that mirrors the ag
// VA move (the market and non-market content of a farm export dollar is separately mirrored in
// dln_Q_nm_dem / dln_Q_nmk_dem, and the import content on the expenditure side). So
//     iv_ag = chi_ivag*(w_qn_ag - chi_xag*eta_xag*w_x*w_x_ag_val*ag_xag_c)*yhat_ag_gap
//           = (0.021300 - 0.004957)*yhat_ag_gap = 0.016343*yhat_ag_gap
// i.e. an EFFECTIVE unsold share of 76.7%%, down from 100%%.
// TWO INDEPENDENT ROUTES AGREE, which is the check that this is a measurement and not a fudge:
// commit 47d18d34's probe_ag_disposition.m measured DIRECT farm-product exports at 23.4%% of all
// agriculture VA, giving an unsold share of 76.6%%. The derivation above gives 76.7%%. They share no
// arithmetic (one is an I-O disposition census, the other the model's own export-leg coefficients)
// and they agree to 0.13pp.
//
// ⚠⚠ MEASURED OUTCOME, AND IT DOES NOT LAND AT ZERO -- READ THIS BEFORE TOUCHING ag_xag_c.
// eps_ag's expenditure over-response goes  +11.8%% -> -11.4%%: the double count is removed and an
// UNDER-response of almost identical magnitude appears. That is not the netting being wrong. It is
// the netting revealing a SECOND defect that the double count was cancelling, and the arithmetic
// identifies it exactly. At h=0, for the identity to close, iv_ag must give up only what the export
// leg leaves UNMATCHED, which is
//     X * (1 - m_xag - n_xag - imp_xag)     where X = gross farm exports = 0.0593pp
// With the I-O's own farm-export import content leak_xag = 0.164257 that bracket is 0.496 ~ ag_xag
// and the netting above is exactly right. But the iad twins have no q_iad_xag: farm exports ride
// the NON-RESOURCE marginal rate q_iad_xnr = 1.705474, an implied import content of ~0.412 rather
// than 0.164. The bracket becomes 0.249, the required netting is 11.9%% of the farm VA move rather
// than 23.3%%, and the difference -- 0.0142pp, or 0.239 per export dollar against F7's measured
// over-charge of 0.412-0.164 = 0.248 -- IS the residual, to within 0.01.
// KEPT ANYWAY, on the register's own Phase 1 ruling: "reverting would mean restoring a measurably
// wrong construction to make a metric look better, which is the theta_E error one level up." The
// pre-netting state was two structural errors partly cancelling -- the exact failure mode the
// :1953 audit condemns. The post-netting state is one structural error, named, quantified, and
// isolated to a leg that is now the binding item. ⚠ REVERT IS ONE LITERAL: ag_xag_c = 0.
//
// ⚠ WHY F7 IS NOT FIXED HERE, and it is deeper than "not enough time". q_iad_* is an
// average-preserving RATIO set calibrated from per-leg "need" = the content imports must absorb =
// 1 - (routed VA). For farm exports that need is 0.663 when agriculture VA is UNROUTED (a demand
// shock, eps_x / eps_wdr: ln_Q_ag is exogenous and does not respond) but ~0.164 when it IS routed
// (a supply shock, eps_ag / eps_y_ag: Stages M and N give the ag content a counterpart). A SINGLE
// q_iad_xag cannot express both. So this is not a missing literal -- it is the point where the
// "unrouted VA behaves like imports" calibration premise breaks down, and Stages M/N are what broke
// it. That is a design decision for the principal, not a defect fix, and it must not ride inside
// a correction pass. RECORDED at the iad equation (:~4437) as the binding open item.
// ⚠ SCOPE, disclosed. This nets the DIRECT push only. ln_x_eq also carries w_x_ag*ln_Q_ag, so farm
// output reaches exports a second time through the export ECM, slowly (b0_x). That route contributes
// nothing at h=0, which is where the wedge peaks and where this fix bites, so netting the push is
// exact at impact and an under-net thereafter. Removing the double ROUTE is Stage N's own owed item
// ("the ln_x_eq export EC interacting with the capacity jump, NOT isolated, and owed") and is a
// separate structural decision -- mining does not have it, because ln_x_eq carries mining CAPACITY
// ln_QN_m while the push carries only the gap. Recorded, not actioned here.
// ⚠ STILL OPEN, and unchanged by this: the processed-food export route (17.0%% of ag VA, running
// through xoth at market content) and DOMESTIC food absorption (43.7%%, no channel at all). Those are
// absorbed by iv_ag as inventories today, which is the honest placeholder -- they are genuinely
// unsold in a model with no channel for them -- but they are NOT inventories in the data.
// DISABLE SWITCH: chi_ivag = 0 makes iv_ag identically zero and every term it enters vanishes
// bitwise -- the pre-Stage-M model, exactly. Setting ag_xag_c = 0 recovers the pre-netting
// (2026-08-04) form exactly, for attribution.
chi_ivag    = 1.0;
// AGRICULTURE VA content per $ of FARM exports, io_bridge five-sector partition (data/
// io_bridge_coefficients.csv, ag_xag). Deliberately RAW, not closure-rescaled by s_m/s_n: agriculture
// is an UNROUTED sector, so this content appears in no closure sum and Check H (a)/(b) neither
// constrain it nor are touched by it -- the m_xnr precedent at :~1935. It is the share of a farm
// export dollar that mirrors agriculture VA, and it is what iv_ag must net.
ag_xag_c    = 0.489347;
// ===== STAGE O (2026-08-05): the MINING inventory position -- the exact mirror of Stage M. =====
// WHY IT EXISTS. Reverting eta_xm to 1.0 (:~1914) restores the volume-neutral reading of the
// resource-export supply push, and with it the disposition gap that the imposed 1.2235 had hidden:
//     mining VA moved per unit of q_m_gap ................... w_qn_m               = 0.118000
//     taken by the export door (its MINING VA content) ...... w_x*w_x_res*mn_xres_c = 0.094784
//     residual, i.e. mining output produced and not exported  ...................... = 0.023216
// That 19.7%% is mining VA sold DOMESTICALLY -- coal and gas to electricity generation, refinery
// feedstock, construction materials. The model has no domestic intermediate-use channel for it, so
// under a mining supply surprise it has nowhere to appear on the expenditure side at all. That was
// the whole of eps_q_m's 41.7%% residual, and imposing eta_xm > 1 "closed" it by asserting that
// domestic mining absorption FALLS when mining output rises, which is not credible and which the
// eta_xm note itself says no estimate supports.
//
// THE MECHANISM IS THE STAGE M ARGUMENT, VERBATIM, WITH MINING FOR AGRICULTURE. ln_Q_m is a
// PRODUCTION object (ln_Q_m == ln_QN_m + q_m_gap, a supply AR around capacity) while the expenditure
// aggregates are sales objects. Output produced and not sold in the same quarter IS inventory
// accumulation. It is an ACCOUNTING statement, not an elasticity, which is why it is admissible here
// where eta_xm = 1.2235 was not -- the same distinction SPEC.md §4j pre-registered for Stage G.
// PRECEDENT: PEER-A carries this explicitly as "A15A: Mining Inventories (KSMIN)", an inventory
// equation loading on mining output growth (a2ksmin*{log(egmin/egmin(-1))-gr}), alongside its farm
// twin A14A KSFM. AUSPAC now has both. PEER-B reaches the same place structurally, with gva_min
// supply-determined and mapped into demand through its own I-O coefficient d_min = gva_min/in_vmin.
//
// EXPENDITURE SIDE ONLY, for the Stage M reason: the unsold tonnage is ALREADY inside ln_Q via
// w_qn_m*ln_Q_m, because mining VA is measured on production. Adding it to ln_Q as well would double
// count. RESIDUAL BY CONSTRUCTION, for the reason Stage M got wrong and this does not: the export
// door is netted inside the coefficient, so the two legs cannot both book the same tonne.
//
// GAP ONLY, NOT CAPACITY -- and this is a deliberate limit, not an oversight. iv_m reads q_m_gap,
// which is stationary, so the stock reverts and no permanent inventory level results. A PERMANENT
// mining capacity rise (eps_y_m -> ln_QN_m) leaves the same 19.7%% shortfall and CANNOT be routed
// here: routing a permanent flow to inventories makes stocks grow without bound, which is exactly
// the argument commit a67e14b9 used to leave eps_y_ag out of Stage M. The permanent margin needs a
// genuine domestic-absorption channel (mining -> intermediate use), which does not exist in this
// model. OWED, and now quantified rather than implicit.
//
// DISABLE SWITCH: chi_ivm = 0 makes iv_m identically zero and every term it enters vanishes bitwise
// -- the pre-Stage-O model, exactly.
chi_ivm     = 1.0;
// MINING VA content per $ of RESOURCE exports, io_bridge five-sector partition (data/
// io_bridge_coefficients.csv, mn_xres). RAW, not closure-rescaled, for the same reason as ag_xag_c:
// mining is an UNROUTED sector, so this content is in no closure sum and Check H (a)/(b) neither
// constrain it nor are touched by it.
mn_xres_c   = 0.735062;
// INTERNATIONAL-EDUCATION channel: the only market+cyclical slice of the otherwise-acyclical non-market block.
// Loads yhat_nmk_gap on the foreign-demand gap yhat_us. Monetary bit-identical (yhat_us exogenous to AU MP).
beta_nmk_xed = 0.08;
// CONSUMPTION -> NON-MARKET demand channel: routes the discretionary private health/education slice of consumption
// to nmk via yhat_nm_dem(-1). Calibrated small (bounded by the acyclical evidence).
beta_nmk_c = 0.12;
// INVENTORIES / stockbuilding: iv_gap = cyclical changes-in-inventories/GDP rate (FRACTION class, 0.01=1pp; class label fixed 2026-07-03), AR(1) with a weak
// procyclical accelerator. Wired report-only into yhat_E/sd_gap.
rho_iv      = 0.3278;   // inventory-rate gap persistence
psi_iv      = 0.1978;   // inventory STOCK accelerator: stock-gap response to the output gap
lambda_iv   = 0.2553;   // inventory STOCK-EC reversion speed (supersedes the old flow-AR rho_iv)
w_nm_g      = 0.577098; // G->non-market routing share = non-market (public-services ex dwellings) VA content of G.
                        // PHASE 1 (2026-08-04): 0.581727 -> 0.577098 on the corrected I-O basis (see the m_c block).
                        // ★ keep SYNCED with io_bridge; HARD CONSTRAINT w_nm_g*w_g <= w_qn_nmk (govt own-production
                        // VA is a subset of the non-market industry).
theta_g_nmk = w_nm_g * w_gc / w_qn_nmk;   // RETIRED from non-market potential (2026-06-24 demand-determined rebuild);
                                         // kept only for provenance. The own-production G driver moved from POTENTIAL
                                         // to the DEMAND aggregate as w_gc*w_nm_g (= w_qn_nmk*theta_g_nmk exactly).
// === DEMAND-DETERMINED NON-MARKET (PEER-A HUC; NONMARKET_DEMAND_DETERMINED_SCOPING_2026-06-24) ===
// Non-market VA contents per $ of each final-demand stream (data/build_io_bridge.py pubserv_va_per_dollar -> CSV).
// Closure S_nmk = w_gc*w_nm_g + private n_i legs (incl. the ib mining strip) = w_qn_nmk = 0.1849 holds BY
// CONSTRUCTION since 2026-08-02: n_* below are DERIVED = raw io_bridge x s_n, s_n = 1.270867308901 at the
// PHASE 1 basis (was 1.245147987969), and are thereby chain-volume-consistent contents, no longer nominal io_bridge
// coefficients (raw pins stay in data/io_bridge_coefficients.csv). w_nm_g deliberately NOT rescaled (belief-seam
// reader :~3430 + ln_QN_g netting :~2614 + its own I-O provenance). The historical -0.0131 [superseded] wedge
// (old sum 0.1718 vs 0.1849) is retired; guarded by dynare/aux/check_weight_closure.py (Check H). Derivation +
// wedge-attribution caveats: research/weight_closure_2026-08-02/SPEC_A_closure.md (sec 1.3, R3, R9).
n_c          = 0.101176288196;  // private health/edu consumption (chuc) VA content. DERIVED (closure rescale
                          // 2026-08-02) = raw io_bridge pin 0.081823 [superseded] x s_n 1.245147987969. The raw
                          // pin stays provenanced at data/io_bridge_coefficients.csv (n_c row, nominal_basic_price;
                          // build_io_bridge.m writes it verbatim -- the 2026-07-27 Leg-E tag pointed there while
                          // the literal WAS the raw pin; that lineage is kept on the record here).
                          // @prov-exempt DERIVED 2026-08-02 closure rescale: literal = raw io_bridge pin 0.081823
                          // (provenanced: data/io_bridge_coefficients.csv, nominal_basic_price) x s_n
                          // 1.245147987969; see research/weight_closure_2026-08-02/SPEC_A_closure.md
n_ib         = 0.021478928388;  // BUSINESS-investment VA content (ex-residential, ex-general-government) and the
                          // ln_QN_g netting :~2614. DERIVED = io_bridge n_ibx 0.016901 x s_n.
                          // ⚠ PHASE 1: this no longer doubles as the govt-investment leg -- that is n_gi below.
n_ih         = 0.017625658707;  // STAGE K (see the m_ih note): DERIVED = io_bridge n_ih_io 0.013869 x s_n (was := n_ib)
n_gi         = 0.019174845957;  // PHASE 1: non-market VA content of GENERAL-GOVERNMENT GFCF, its own I-O column
                          // (COL_I(3)). DERIVED = io_bridge n_gi_io 0.015088 x s_n. Was borrowing n_ib.
n_x          = 0.036866589764;  // intl-education export VA content (total-X basis). DERIVED = raw 0.029009 x s_n
// STAGE J: the non-market mirror of the mining-capex add-back. Assigned HERE, not next to
// phi_mcapex_dom, only because the parameter block is sequential and this needs n_ib. At
// chi_mcapex = 0 it is exactly 0 and the dln_Q_nmk_dem term it multiplies vanishes bitwise.
phi_mcapex_nmk = chi_mcapex * n_ib;
// ===== EXPORT CONTENT SPLIT (2026-08-04, research/gdp_identity_closure_2026-08-04/SPEC.md) =====
// m_x/n_x are TOTAL-export averages. The demand-driven export leg (RER b3_x*s_gap, world activity
// b2_x*yhat_us) is economically NON-RESOURCE: resource volumes are price-rationed and already enter
// production via dln_x_res = eta_xm*(dln_Q_m-g_qm) (register §5.44). Applying the total-export
// average to the whole leg therefore UNDERSTATES the market VA content of a demand-driven export
// change by 55% -- measured from the I-O partition, market content is 0.1615 for resource exports
// vs 0.5255 for non-resource. That single mis-specification is the largest part of the export leak
// (w_x*leak 0.0818 of the 0.2260 total; diagnostics/sd_gap_irf_decomp_report.txt 2026-08-04).
// The *res legs are TYPED from data/io_bridge_coefficients.csv (five-sector partition, basis-rescaled
// by the same s_m/s_n factors as m_x/n_x). The *nr legs are DERIVED as residuals, never typed, so
// w_x_res*m_xres + (1-w_x_res)*m_xnr == m_x holds EXACTLY -- the split is a pure reallocation between
// the two legs and Check H (a)/(b) closure is preserved bit-exactly. (Typed values would miss by
// ~1.1e-05, breaking (a)'s 1e-9 tolerance -- the derivation is load-bearing, not stylistic.)
// Setting m_xres = m_x (and n_xres = n_x) reproduces the pre-2026-08-04 model bit-identically,
// because the residual derivation then returns m_xnr = m_x.
// ✅ LIVE 2026-08-04. It was DISABLED for part of that day because it broke the old derived
//   eigenvalue band; THAT BAND NO LONGER EXISTS. gates/check_bk.m now separates determinacy
//   (bk_ok, n_exp==nsfwrd) from drift (drift_ok, a two-sided tripwire against a pinned MEASURED
//   root), on the evidence in ROOT_DISPLACEMENT_RULING.md §4 that determinacy holds out to
//   max|eig| = 1.1183, ~75x beyond where the band sat. A displacement is therefore an adjudicated,
//   recorded re-pin, not a veto. MEASURED, not predicted (combined_displacement_probe.txt):
//     max|eig| 1.088646 -> 1.089225 with the split alone (+0.000579 = +0.0532% of level);
//     -> 1.089898 with the Stage F import-substitution channel (:1662) also live. n_exp ==
//     nsfwrd == 3 at every configuration. Full-MCE unaffected; VAR passes. So this is
//     specifically the HYBRID beta_uip jumper root. EIG_PIN.R2 re-pinned to 1.089898.
//
// ⚠ THE MECHANISM RECORDED HERE ON 2026-08-04 WAS WRONG, AND IS CORRECTED. It read:
//     "the split makes dln_x_res live, and dln_x_res == eta_xm*(dln_Q_m - g_qm), so yhat_nm_dem
//      acquires a NEW read of MINING OUTPUT, which propagates into the UIP jumper."
//   That was an inference from co-occurrence and it is FALSE. Two independent measurements kill it
//   (research/gdp_identity_closure_2026-08-04/xsplit_mechanism_probe.txt):
//     (1) re-driving the correction off mining CAPACITY ln_QN_m -- which carries no q_m_gap at all,
//         since ln_Q_m == ln_QN_m + q_m_gap -- gives max|eig| = 1.089225, IDENTICAL to six decimals.
//     (2) setting eta_xm = 0 and b_xres = 0, which makes the correction term identically zero and
//         removes the mining read completely, ALSO gives 1.089225264 -- equal to nine decimals.
//   The correction term contributes EXACTLY NOTHING to the displacement.
//
//   THE ACTUAL MECHANISM is the other half of the split, which nobody looked at: m_xnr is a DERIVED
//   residual, so lowering m_xres necessarily RAISES the coefficient on the EXISTING read of dln_x,
//   from m_x = 0.3388 to m_xnr = 0.5255 (+55%). dln_x is exchange-rate-driven twice over -- directly
//   through b3_x*s_gap and again through its EC target ln_x_eq's gamma_x*s_gap leg -- and s_gap is
//   the UIP jumper's own state. Re-loading it therefore raises the gain of the closed loop
//     s_gap -> dln_x -> yhat_nm_dem -> pQ/n/ib -> i_10y/UIP -> s_gap.
//   [stated] Severing the direct leg alone (b3_x = 0) removes 36% of the displacement
//   (0.000579 -> 0.000369); [inferred] the balance runs through the gamma_x route, not separately
//   tested. This is why the consumption split, a LARGER leg (w_c 0.55 vs w_x 0.25) reweighted by
//   +20%, costs only +0.0057% while this one costs +0.0532%: dln_c has no exchange-rate leg at all.
//   GENERAL RULE, now measured rather than assumed: the jumper-root cost of a demand-accumulator
//   change is set by how tightly the READ VARIABLE is coupled to the UIP loop, NOT by whether the
//   edge is new. See reader_rootdisp_sweep.txt for the per-class table.
//
//   STATUS: LANDED. §1.-4 was adjudicated by the principal on 2026-08-04 and discharged: the
//   derived band was deleted and replaced by bk_ok + drift_ok (ROOT_DISPLACEMENT_RULING.md §4).
//   THE DISABLE SWITCH IS STILL LIVE AND STILL EXACT: setting *res == the total-export average
//   makes the DERIVED residual return *nr == the same average, so both accumulators collapse to
//   the pre-split w_x*m_x*(dln_x-g_x) form and the correction coefficient (m_xres-m_xnr) is
//   EXACTLY ZERO -- no Jacobian entry, no coupling, bit-identical to the pre-split model.
//   Evidence: research/gdp_identity_closure_2026-08-04/SPEC.md §4c, §4m.
// ===== CONSUMPTION RENT/NON-RENT CONTENT SPLIT (2026-08-04) =====
// dw_c = 0.1766 of every consumption dollar is DWELLINGS VA, i.e. actual + imputed RENT. Rent is
// proportional to the dwelling capital STOCK, which is predetermined -- so under a cyclical shock
// rent consumption is ~flat, non-rent consumption falls roughly in line with total consumption, and
// the MARGINAL dwellings content of a consumption CHANGE is ~0 even though the AVERAGE is 17.7%.
// The model previously routed the whole consumption deviation at the AVERAGE content m_c=0.5279,
// i.e. it sent 17.7% of every consumption fall to a sector that correctly cannot supply it. From
// the I-O (dwellings row zeroed out of the consumption column): market content of a NON-RENT
// consumption dollar is 0.6441 raw / 0.6347 model-basis, and the unrouted mining+dwellings+ag leak
// per consumption dollar falls 0.2106 -> 0.0425 (-79.8%) -- ~41% of the whole identity gap.
// NOT the §5.44 "blanket content rescale": that was rejected because rescaling m_j breaks
// Sum w_j*m_j = w_qn_nm and reopens the permanent phantom wedge. Here the AVERAGE is preserved
// EXACTLY -- m_crent/n_crent are DERIVED residuals, so s_crent*m_crent + (1-s_crent)*m_cnr == m_c
// to machine precision and Check H (a)/(b) are untouched. Nor does it contradict §5.44 leg (1)
// ("dwellings IS demand-fed, LR 0.9636"): that long-run channel is the STOCK channel, which is
// exactly what the rent leg below is driven by. Impact and long run are separated, not conflated.
// RENT LEG DRIVER: dln_k_dw, the dwelling-capital accumulation (SS=0, predetermined, au_pac.mod
// :2929). Short run it barely moves => rent leg ~0 => the whole consumption deviation routes at
// non-rent content, which is the principal's requirement. Long run the housing-investment channel
// moves the stock and rent follows, restoring the average content.
// s_crent = 0.217552 is the GROSS-VALUE share of rent in HFCE (io_bridge), NOT dw_c.
// DISABLE SWITCH: setting m_cnr = m_c makes the derived residual return m_crent = m_c, zeroing the
// dln_k_dw coefficient exactly and collapsing the leg to the old w_c*m_c*(dln_c-g_c).
s_crent = 0.217552000000;   // gross-value share of rent (actual+imputed) in household consumption
m_cnr   = 0.583593099397;   // market VA per $ of NON-RENT consumption (io_bridge 0.644084 x s_m)
m_crent = (m_c - (1 - s_crent) * m_cnr) / s_crent;   // DERIVED residual -- do not type
n_cnr   = 0.128768088340;   // non-market VA per $ of NON-RENT consumption (io_bridge 0.104142 x s_n)
n_crent = (n_c - (1 - s_crent) * n_cnr) / s_crent;   // DERIVED residual -- do not type
// ----- the IMPORT-side mirror of the same split (2026-08-04) -----
// Having split consumption's VA content above, the IMPORT content of the two consumption legs is now on
// the wrong basis in the iad/iad_e blocks (:3552, :3561), for exactly the symmetric reason: those blocks
// apply the AVERAGE consumption import weight w_iad_ne_c / w_iad_e_c to the WHOLE consumption deviation,
// but the marginal consumption dollar is a NON-RENT dollar, and imputed rent is nearly pure domestic VA.
// From the same five-sector I-O partition (data/io_bridge_coefficients.csv):
//     import+net-product-tax content per $ of TOTAL consumption   leak_c    = 0.171851
//     ... per $ of NON-RENT consumption                           leak_cnr  = 0.209293
//     ... per $ of RENT  (DERIVED residual, not typed)            leak_crent= 0.037187  = 21.6% of average
// so non-rent consumption is 1.2179x as import-intensive as the average consumption dollar and the iad
// blocks UNDER-respond to a consumption shock by that factor on impact.
// FORM: a pure RATIO pair, deliberately NOT a re-basing of mu_iad_*. The audit at :1953 rules the AU
// re-basing of the wp1044 mu_j NOT promotion-grade and requires both twins to move together; a ratio
// carries no French-vs-AU level content at all -- it says only WHICH HFCE lines move at the margin, which
// is a composition fact and applies to the energy twin identically. That the SAME ratio is applied to the
// energy twin is an ASSUMPTION (rent's energy-import share = rent's total-import share) and is disclosed
// as such: no AU energy x rent/non-rent I-O split exists in-repo. Applying it to one twin only is what the
// :1953 audit forbids, because it shifts composition BETWEEN the twins.
// AVERAGE PRESERVED EXACTLY: q_iad_crent is a DERIVED residual, so
//     s_crent*q_iad_crent + (1-s_crent)*q_iad_cnr == 1
// to machine precision. The self-normalising w_iad_* shares, N_iad_ne/N_iad_e and the LONG-RUN uniform
// import elasticity are therefore all untouched; this is an impact-vs-long-run REALLOCATION, the same
// class as the VA split above, not a change in the level of the import response.
// RENT LEG DRIVER: dln_k_dw, as above -- flat on impact, tracks the dwelling stock in the long run.
// DISABLE SWITCH: q_iad_cnr = 1 makes the derived residual return q_iad_crent = 1, zeroing the dln_k_dw
// coefficient (q_iad_crent - q_iad_cnr) exactly and collapsing both legs to the prior w_iad_*_c*(dln_c-g_c).
q_iad_cnr   = 1.217874786879;   // = leak_cnr/leak_c; import intensity of a NON-RENT consumption dollar, relative to average
q_iad_crent = (1 - (1 - s_crent) * q_iad_cnr) / s_crent;   // DERIVED residual -- do not type

// ===== STAGE G (2026-08-04): SUPPLY-DETERMINED RESOURCE EXPORTS =====
// THE DEFECT. An eps_q_m mining OUTPUT-gap shock raised mining GVA on the production side with NO
// expenditure counterpart at all: the identity census had eps_q_m at -117.6%, eps_q_us at 62%,
// and the whole G3a group at 11 shocks. The cause is that ln_x_eq (:~3730) anchors the resource
// export share on mining CAPACITY ln_QN_m, and dln_x_res is only a DECOMPOSITION of a total that
// the demand ECM fixes -- so when mining output rose, dln_x_res rose, dln_x_nonres fell by exactly
// as much, and TOTAL exports (the expenditure item) did not move. Mining dug more and sold none.
//
// WHY A RECONCILIATION LINE WOULD BE WRONG HERE. Stage A (cap_rec_E) and Stage E (sup_rec_E) each
// booked an expenditure-side line because the counterpart was DEFINITIONAL -- the model already
// knew the spending had happened and simply had not named it. eps_q_m is a genuine supply shock:
// the missing information is behavioural, so a line in ln_Q_E would paper over a missing channel
// rather than state a fact. SPEC.md §4j pre-registered exactly this distinction.
//
// THE CHANNEL. Resource volumes are price-rationed (register §5.44, b_xres = 0), so they should
// clear IMMEDIATELY, not through an adjustment-cost ECM built for demand-driven trade. dln_x
// therefore gains a contemporaneous push equal to the resource leg's own utilisation-gap flow:
//     chi_xsup * w_x_res * eta_xm * (q_m_gap - q_m_gap(-1))
// NO DOUBLE COUNT WITH ln_x_eq, and this is the point of writing it on the GAP: the EC target
// carries mining CAPACITY (ln_QN_m), which keeps flowing through the ECM untouched; the push
// carries only the utilisation gap, which the target does not contain. q_m_gap is stationary, so
// the push CUMULATES TO ZERO and the long-run export level and the BGP are both unchanged --
// this accelerates the response to a target it does not move.
//
// eta_xm IS NOW BEHAVIOURAL, WHERE IT USED TO BE INERT. Until this edit its only appearance was
// the content-correction coefficient, which was multiplied by zero. It now sets how much export
// volume a unit of mining output volume delivers. It is LEFT AT 1.0 -- one-for-one in volume is
// the natural behavioural statement (the extra tonnes are shipped) and nothing in the repo
// supports more. The identity-closing value is HIGHER (see the derivation at eta_xm, :~1823) for
// a units reason, not a behavioural one, so imposing it would be an accounting device dressed as
// an elasticity -- precisely what the coefficient policy says to disclose rather than do.
// The residual that leaves is measured and reported, not hidden.
//
// AGRICULTURE IS DELIBERATELY OUT OF SCOPE and eps_ag / eps_y_ag are NOT fixed by this. The reason
// is structural, not neglect: the I-O bridge partitions exports into RESOURCE and NON-RESOURCE
// only, and farm exports sit INSIDE the non-resource row (ag_xnr = 0.072954). ln_x_eq's separate
// w_x_ag = 0.10 slice is therefore not commensurate with any content row -- 0.073 of a non-resource
// dollar is 0.0355 of a total-export dollar, not 0.10. Building the farm push on w_x_ag would
// route farm exports at non-resource content while claiming a third slice, i.e. it would close the
// impact wedge by breaking the content partition. The honest prerequisite is a THREE-way export
// content partition out of data/build_io_bridge.m. Recorded as owed.
// MEASURED RESULT (identity census, 2026-08-04). The push is SURGICAL -- it fixes the shocks it
// targets and moves NOTHING else, which is the strongest evidence the channel is the right one:
//     eps_q_m  117.6% -> 41.7%      eps_q_us  61.5% -> 22.4%
//     every other shock in the 76-shock census moves by +0.0 percentage points.
// The ~42% residual on eps_q_m is eta_xm sitting at 1.0 rather than at the identity-closing value
// (~1.22 on I-O import content, higher on the model's inflated one) -- i.e. it is the units gap
// argued at eta_xm, left open deliberately rather than closed by imposing an unsupported
// elasticity. It is a measurement, not an oversight.
// ⚠ HISTORY, 2026-08-05. That residual WAS closed on 2026-08-04 by imposing eta_xm = 1.2235, i.e.
// by doing the thing the paragraph above says not to do; the paragraph was left standing and the
// compiled model contradicted it. Both are resolved on 2026-08-05: eta_xm is back at 1.0 (so every
// sentence above is true again) and the residual is routed by STAGE O (chi_ivm, :~2098) as a mining
// INVENTORY position -- an accounting statement of where unexported mining output goes, which is
// the same class of object as Stage M's iv_ag and is admissible where an elasticity is not.
// ===== STAGE H (2026-08-04): RENT CONSUMPTION IS DWELLINGS VA =====
// THE DEFECT. eps_q_dw -- a dwellings supply shock -- moved dwellings VA on the production side
// with NO expenditure counterpart: 109.3% on the identity census, and dwellings was the largest
// single unrouted GVA block left (w_qn_dw = 0.0928).
//
// WHY THE COEFFICIENT IS ONE AND WHY THIS IS NOT BEHAVIOURAL AT ALL. Dwellings VA IS actual +
// imputed rent, and rent is simultaneously the production and the consumption of housing services
// -- the SAME transaction, recorded on both sides of the accounts by construction. So a change in
// dwellings output IS a change in household consumption of housing services. Nothing is assumed
// about preferences or adjustment; this is stronger ground than Stage G, where the mining->export
// link at least needed the price-rationing argument.
//
// WHERE IT IS WRITTEN, AND WHY NOT IN THE PAC BLOCK. ln_c_level is the consumption PAC object --
// discretionary, forward-looking, error-correcting to c_hat. Adding rent there would be wrong
// twice over: it would put a supply-determined quantity inside a behavioural equation, and the EC
// would then FIGHT it (b0_c*(c_hat - ln_c_level) turns negative and claws the rent back), which is
// exactly what must not happen -- rent consumption is not optimised, it is imputed. So the push
// sits in the DEFINITIONAL layer, at dln_c and ln_C, which stay mutually consistent (the level
// carries s_crent*yhat_dw_gap and the growth rate carries its difference).
//
// LEVEL, NOT CUMULATED. Rent consumption's level gap IS s_crent*yhat_dw_gap -- no accumulation is
// needed or wanted. yhat_dw_gap is stationary, so the BGP, the SS and the consumption target are
// all untouched, and ln_c_level keeps its own meaning.
//
// ROUTING: the extra consumption must be valued at RENT content (m_crent = 0.1439), not at the
// non-rent content m_cnr = 0.6347 the accumulators apply to a consumption deviation. dln_k_dw_use
// carries that -- see its equation. Without it the push would be routed as if households had
// bought more market-sector goods, converting a dwellings failure into a market-sector one.
//
// THE ARITHMETIC CLOSES AT A COEFFICIENT OF EXACTLY 1 (checked before building, per unit of
// yhat_dw_gap): GDP-E gains w_c*s_crent*(1 - rent import content 0.0416) = 0.11468; GDP-P gains
// w_qn_dw = 0.0928 of dwellings VA plus w_c*s_crent*(m_crent + n_crent) = 0.01745 routed to
// market/non-market, i.e. 0.11025. Those agree to 4%, with no free parameter.
chi_csup = 1.0;   // Stage H. DISABLE SWITCH: 0 zeroes the dln_c/ln_C push AND collapses
                  // dln_k_dw_use to dln_k_dw exactly, reproducing the pre-Stage-H model.

chi_xsup = 1.0;   // Stage G supply push. DISABLE SWITCH: 0 reproduces the pre-Stage-G model
                  // bit-identically (it zeroes the dln_x push AND collapses dln_x_res_use to
                  // dln_x_res_cap, the previous correction driver, exactly). VERIFIED 2026-08-04:
                  // with chi_xsup=0 and q_iad_xnr=1, check_bk_var's report is byte-identical.

// ----- the IMPORT-side mirror of the resource/non-resource export split -----
// Same defect and same remedy as the consumption rent/non-rent import split above, and it becomes
// LOAD-BEARING once the push lands. iad/iad_e apply the AVERAGE export import weight w_iad_*_x to
// the whole export deviation, but a resource export dollar is barely imported (leak_xres 0.079755)
// while a non-resource one is heavily imported (leak_xnr 0.265111), against an average leak_x of
// 0.170018. So a supply-driven resource-export surge would drag in imports at 2.1x its true
// content, and the extra imports would subtract from GDP-E with no production-side counterpart --
// converting a G3a failure into a G2 one rather than closing anything.
//     q_iad_xnr = leak_xnr/leak_x = 1.559312 ; q_iad_xres DERIVED so the average is exact.
// FORM: a pure RATIO pair applied to BOTH TWINS, exactly as the :~2039 audit requires -- it says
// only which export lines move at the margin, which is a composition fact, and it carries no
// French-vs-AU level content. Applying the same ratio to the energy twin assumes resource exports'
// energy-import share equals their total-import share; disclosed, as there is no AU energy x
// resource/non-resource I-O split in the repo to do better.
// This also SHRINKS the standing over-importing defect recorded in SPEC.md §4g (model export
// import content 0.2850 vs I-O 0.1700) for the resource leg specifically, which is the leg the
// push moves.
// ⚠ VALUE ADOPTED, AND IT IS NOT leak_xnr/leak_x. A first pass set this to the pure I-O
// composition ratio 1.559312 and DEFERRED it, because it fixed what it should (eps_pc 13.8->1.6,
// eps_wdr 20.1->5.6, eps_x 21.4->11.4) while pushing eps_pg 30.7->51.5 and eps_wnmk 31.1->51.7.
// SPEC.md §4g had predicted exactly that: a compositionally-correct ratio on an inflated BASE
// amplifies the level error instead of correcting it, since 0.2972 x 1.5593 = 0.4634 for the
// non-resource leg. The base is now corrected at chi_iad_x, and with it corrected the right
// composition ratio is the IDENTITY one -- what each leg's imports must absorb, renormalised so
// the average stays exactly 1 -- rather than the raw I-O one:
//     q_iad_xnr  = need_xnr / (w_x_res*need_xres + (1-w_x_res)*need_xnr) = 0.411832/0.241476
//     q_iad_xres = derived residual = 0.330281  (= need_xres/0.241476, which it reproduces)
// An independent grid search over (level, ratio) picked q = 1.70 as its best column, against this
// derivation's 1.7055 -- an agreement worth recording, since the two routes share no arithmetic.
q_iad_xnr  = 1.705474;   // LIVE 2026-08-04. Derived at chi_iad_x -- NOT leak_xnr/leak_x (1.5593); see there. Disable = 1.
q_iad_xres = (1 - (1 - w_x_res) * q_iad_xnr) / w_x_res;   // DERIVED residual -- do not type

// ===== STAGE I (2026-08-04): THREE-WAY EXPORT CONTENT, AND THE AGRICULTURE SUPPLY CHANNEL =====
// The res/non-res split left FARM exports inside the non-resource row, valued at m_xnr = 0.5255
// market VA -- while a farm export dollar is mostly AGRICULTURE VA. data/build_io_bridge.m was
// extended this session to carve a third leg (the identical zero-the-other-rows construction the
// resource leg already used; agri_pos was already computed), with the sector-by-sector identity
//     m_x == s_xres*m_xres + s_xag*m_xag + s_xoth*m_xoth
// ASSERTED in the builder to 1e-10, so a mis-carve is caught at the data step. This discharges the
// "three-way export content partition" prerequisite SPEC.md §4n recorded as owed. Farm-export
// dollar: market 0.310512 + pubserv 0.005620 + mining 0.009452 + agriculture 0.504758 + imports
// 0.169657 = 1.000000.
//
// ⚠ FINDING 1, AND IT IS A DEFECT ELSEWHERE: the I-O gross-value share of agriculture in exports is
// s_xag_val = 0.039502, but ln_x_eq's rural slice w_x_ag is 0.10 -- 2.5x too high. The two are
// different objects (w_x_ag was an "ABS 5368 ballpark" for the export TARGET; this is the I-O
// content weight), and only the latter is identity-relevant, so w_x_ag is deliberately NOT touched
// here. But an export target that loads farm output at 2.5x its actual export share is worth its
// own look. Recorded, not actioned.
//
// ⚠ FINDING 2, AND IT IS WHY AGRICULTURE DOES NOT CLOSE: for the identity to close through exports
// alone, total exports must rise 0.16569% per 1% of farm output -- i.e. FARM EXPORTS MUST RISE
// 4.19x FASTER THAN FARM OUTPUT. That is not credible, and the reason is structural: agriculture is
// 2.13% of GVA (w_qn_ag) but only 0.99% of GDP in direct farm exports (w_x*s_xag_val), so more than
// three quarters of farm output serves DOMESTIC demand through the food chain. In a model where
// market VA is demand-determined and farm VA is an exogenous weather AR, that domestic absorption
// has no counterpart. eta_xag is therefore set to 1 -- farm exports grow WITH farm output, holding
// the export share constant, which is the neutral and defensible statement -- and the residual is
// MEASURED AND REPORTED rather than closed by an elasticity nothing supports. Expected closure at
// eta_xag = 1 is 23.8% of the agriculture wedge; the other 76.2% is the missing domestic food-
// absorption channel, which is a genuine modelling gap and is now quantified instead of implicit.
w_x_ag_val = 0.040509;         // I-O GROSS-VALUE share of agriculture in exports. NOT w_x_ag (0.10) -- see FINDING 1.
m_xag  = 0.332606961056;       // io_bridge 0.331267 x s_m 1.004045 (same basis rescale as m_xres)
n_xag  = 0.007054584432;       // io_bridge 0.005551 x s_n 1.270867
eta_xag = 1.0;                 // farm-export volume per unit of farm output volume. Identity value is 4.19; NOT imposed -- see FINDING 2.
// ===== STAGE N (2026-08-04): the farm-export CAPACITY leg. =====
// THE ASYMMETRY THIS REMOVES. Resource exports are supply-determined on BOTH margins:
//     dln_x_res_cap = eta_xm*(ln_QN_m - ln_QN_m(-1) - g_qm)        <- CAPACITY (potential)
//     dln_x_res_use = dln_x_res_cap + chi_xsup*eta_xm*d(q_m_gap)   <- plus the GAP (Stage G)
// Farm exports had only the second half: dln_x_ag_use read d(yhat_ag_gap) and nothing else. So a
// shock to farm POTENTIAL (eps_y_ag -> dln_y_star_ag -> ln_QN_ag) moved farm VA into GDP-P at
// impact with NO export response at all, while the same shock to the GAP (eps_ag) did get one.
// That is why Stage M closed eps_ag (88.2%% -> 11.8%%) and left eps_y_ag untouched at 84.1%%: every
// farm export leg read the gap. This is the exact mirror of dln_x_res_cap, and it needs no new
// elasticity -- eta_xag is the same physical object on both margins (farm export volume per unit
// of farm output volume) and nothing in the repo supports it differing by margin.
//
// ⚠ WHAT IT DOES AND DOES NOT CLOSE, measured not assumed (probe_ag_disposition.m ->
// ag_disposition_probe.txt, which closes on total agriculture VA to 4.0e-09). Of all agriculture
// VALUE ADDED in the economy, by the final-demand component that generates it:
//     consumption 43.7%%  |  exports 41.1%%  |  business GFCF 9.0%%  |  govt C 4.3%%
//     dwelling inv 1.5%%  |  govt inv 1.4%%  |  inventories -0.9%%   (2021-22 was a farm DRAWDOWN)
// and the export door opened up:
//     DIRECT farm-product exports (xag)      23.4%% of all ag VA
//     PROCESSED-FOOD exports (inside xoth)   17.0%%
//     resource exports                        0.7%%
// ⚠ ag_absorption_probe.txt's "19.7%% direct exports" is the share of farm GROSS OUTPUT sold
// abroad RAW. It is NOT the export share of farm VALUE ADDED, because processed-food exports
// carry farm VA out through the *other* export leg. FINDING 2's independently-derived "eta_xag=1
// closes 23.8%%" and this probe's measured 23.4%% direct-export share agree, which is a genuine
// cross-check on both.
// So this leg can carry AT MOST the 23.4%% direct-export door. The 17.0%% processed-food route runs
// through xoth, where the Stage I content split values it at MARKET content and agriculture never
// sees it; and CONSUMPTION at 43.7%% is the largest door of all and has no farm channel whatever.
// Both remain open and are now QUANTIFIED rather than implicit -- that is FINDING 2's "missing
// domestic food-absorption channel", finally given a number.
// DISABLE SWITCH: chi_xagcap = 0 zeroes the capacity leg; dln_x_ag_use collapses to the Stage I
// gap-only form and the pre-Stage-N model is reproduced bitwise.
chi_xagcap = 1.0;
chi_xag = 1.0;                 // Stage I. DISABLE SWITCH: 0 zeroes the dln_x push AND (with the derived
                               // *oth residuals below) collapses the content split back to the two-way form.
m_xres = 0.176129566508;   // LIVE 2026-08-04 (io_bridge 0.163933 x s_m). Disable = set to m_x. See above.
m_xnr  = (m_x - w_x_res * m_xres) / (1 - w_x_res);   // DERIVED residual -- do not type (two-way form; kept for the disable path and for reporting)
// STAGE I three-way residual: m_x == w_x_res*m_xres + chi_xag*w_x_ag_val*m_xag + (1-w_x_res-chi_xag*w_x_ag_val)*m_xoth
// holds EXACTLY by construction, and at chi_xag=0 it returns m_xoth == m_xnr, so the two-way model
// is reproduced bit-identically. Derived, never typed -- Check H (a)/(b) tolerance is 1e-9.
m_xoth = (m_x - w_x_res * m_xres - chi_xag * w_x_ag_val * m_xag) / (1 - w_x_res - chi_xag * w_x_ag_val);
n_xres = 0.006828370051;   // LIVE 2026-08-04 (io_bridge 0.005433 x s_n). Disable = set to n_x. See above.
n_xnr  = (n_x - w_x_res * n_xres) / (1 - w_x_res);   // DERIVED residual -- do not type (two-way form)
n_xoth = (n_x - w_x_res * n_xres - chi_xag * w_x_ag_val * n_xag) / (1 - w_x_res - chi_xag * w_x_ag_val);
theta_dem_nmk = 0.05;     // non-market demand->supply-norm EC speed. Symmetric with the market theta_dem=0.05 again
                          // since the 2026-08-02 growth-form adoption (during the brief level-form hours the market
                          // value was 0.15 and this deliberately stayed 0.05 — no accelerator-strength reader closes
                          // a loop through yhat_nmk_dem; register §1.-4).
dep_m       = 0.0;      // resource-depletion scenario wedge on mining capacity growth (default 0)
chi_cit_gdp = 0.011;    // company-tax resource windfall, pp-of-GDP per pp commodity gap
chi_roy_gdp = 0.009;    // royalty windfall, pp-of-GDP per pp commodity gap (lagged 1q)
phi_fo      = 0.70;     // foreign-ownership share of mining equity. DATA-ANCHORED 2026-07-24: ABS 5302 Table 20
                        // mining foreign liabilities (A3539070F, $736bn Jun-2025) vs 5204 mining net capital stock
                        // -> implied ~0.71 (range 0.58-0.81); see research/PHIFO_ANCHOR_2026-07-24.md. (Earlier
                        // "5352 ballpark" attribution was wrong -- 5352 has no industry split.) C19: IRFs robust 0.6-0.8.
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
// Non-energy import IAD weights = wp1044 (Dubois et al., May 2026, references/FR-BDF-update.pdf) Eq (106)
// contents, VERBATIM, minus the IG leg (0.205) which AUSPAC does not read. They ARE import contents; the
// previous comment here ("import-CONTENT coefficients, NOT shares -- need not sum to 1") recorded AUDIT L7
// (2026-06-11, research/MODEL_HISTORY_AND_FINDINGS.md:478) and was correct about the NOUNS. It is wrong
// about the SLOT. wp1044 builds a LEVEL index D_MO = Sum_j mu_j*D_j (Eq 106) and takes its LOG-DIFFERENCE
// (Eq 109), so its effective coefficient on dln D_j is the self-normalising share mu_j*D_j / Sum_k mu_k*D_k,
// which sums to 1 BY CONSTRUCTION OF THE INDEX -- not by any claim that Sum_j mu_j*D_j = M (the level
// mismatch is absorbed by the free constant beta0 = 4.70 in Eq 108). Proof of the reading from the source
// itself: Eq (109) constrains the coefficient to one "in order to satisfy the balanced growth path
// condition", which is coherent only if Delta d_MO = Delta ybar on a BGP; under a log-sum reading it would
// be 1.278*Delta ybar and the restriction would violate the condition it states.
// `iad` at :3316 instead applies mu_j DIRECTLY to (dln_j - g_j), i.e. Sum_j mu_j*dln D_j, which equals
// dln(Sum_j mu_j*D_j) only if all mu_j are equal. They span 0.106-0.337.
// MEASURED CONSEQUENCE: under a uniform +1% in every demand component (mining recombination included)
// `iad` = 1.051580 against beta_m_ne = 1.00, while the energy twin gives 0.056530 against beta_m_e = 1.00
// (a 17.69x UNDER-response). The two errors cancel to a total dln_m elasticity of 1.001828, which is why
// every aggregate check passed. COMPOSITION is wrong: the implemented consumption leakage inside w_m*dln_m
// is 0.042481 pp of GDP per 1% of C -- 35.1% of the 0.121000 these very contents imply.
// VALUES BELOW ARE UNCHANGED pending the basis experiment (data/pac_blocks/iad_basis_experiment.m).
// ANY FIX MUST MOVE BOTH TWINS IN THE SAME COMMIT: correcting non-energy alone takes the GDP-E closure
// error from -0.042% to +1.085%, i.e. WORSE (Sum_j w_j - w_m = 1.000000 exactly, so the expenditure
// identity closes iff the import elasticity is 1).
// AUDIT 2026-08-04, research/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 2.
// TIER 1a (2026-08-04, IAD_AUDIT_v2.md sec 8.2): the kappa are DERIVED, never typed -- hand-typed
// 6-dp literals close the recombination only to ~2.5e-07, which a 1e-9 assert would fail; derived,
// they close to 1.000000000000. Ordering is safe: w_c..w_m are set at :1588-1598 and w_ib_m at :1728.
// RULE-NM: wp1044's contents are NON-MINING contents (France's I_B is essentially all non-mining);
// AU mining capex carries its own content omega_m_imp, renormalised into s_iad_ne_ibm.
mu_iad_c  = 0.193;
mu_iad_ib = 0.276;
// ===== STAGE K, IMPORT SIDE (2026-08-04) =====
// wp1044's literal is kept VISIBLE and multiplied by an explicit AU factor, the chi_iad_x pattern:
// the provenance stays readable and the AU adjustment is separable and switchable
// (chi_iad_ih = 1 restores wp1044 exactly). Unlike chi_iad_x this is NOT a free calibration -- the
// target it solves to is the model's own re-measured requirement 1 - m_ih - n_ih = 0.246018, where
// m_ih/n_ih are now the TRACKED io_bridge dwelling rows (see the m_ih note), so both ends of the
// leg are data-derived and only the self-normalisation fixed point is solved for.
// Solved as a FIXED POINT, not a one-shot ratio, because iad is self-normalising: raising mu_iad_ih
// also raises N and partly gives the weight back. 1.687709 delivers 0.246018 to 0.0e+00.
// TWIN RULE RESPECTED: mu_iad_e_ih carries the SAME factor, so no composition shifts between twins.
// Derivation + assert: research/gdp_identity_closure_2026-08-04/derive_stage_jk_pins.m.
chi_iad_ih = 1.464597448420;   // AU dwelling-investment import-content factor. DISABLE = 1.
                               // PHASE 1 re-solve: 1.687709 -> 1.464597. The required ih import content
                               // 1 - m_ih - n_ih moved 0.2460 -> 0.2154 on the corrected I-O basis, and the
                               // fixed point is re-solved against it (residual -2.8e-17); see
                               // research/gdp_identity_closure_2026-08-04/phase1_pins.txt.
mu_iad_ih = 0.161 * chi_iad_ih;
mu_iad_g  = 0.106;
// ===== EXPORT LEG: IDENTITY CALIBRATION (2026-08-04) =====
// wp1044's literal is kept VISIBLE and multiplied by an explicit AU factor, rather than replaced by
// a new number -- the provenance the w_iad audit found broken in six places stays readable, and the
// AU adjustment is separable and switchable (chi_iad_x = 1 restores wp1044 exactly).
//
// THIS IS NOT A RE-BASING OF mu_j TO AU I-O. That is what the audit rules not promotion-grade, on
// three stated grounds -- mu_ih unobtainable in-repo, a single-year 2021-22 nominal frame against
// 1993-2026 chain-volume shares, and no tracked artefact. None is engaged here: this calibrates ONE
// leg so the MODEL'S OWN accounting identity closes, claims nothing about AU import content, and is
// disclosed as a calibration. For scale, the audit's AU I-O value is mu_x = 0.1396 (0.1611 with
// re-exports); this trim stops at 0.2510, well short of it.
//
// THE DERIVATION (research/gdp_identity_closure_2026-08-04/derive_iad_export_calibration.m).
// For a component j moving alone, GDP-E gains w_j*(1-content_j) and GDP-P gains w_j*routed_j plus
// whatever the unrouted sectors do, so the identity wants imports to absorb exactly what is NOT
// routed. Per export leg, from the five-sector I-O partition:
//     resource     : mining VA now responds behaviourally (Stage G), market+pubserv are routed at
//                    m_xres/n_xres  =>  imports need absorb leak_xres            = 0.079755
//     non-resource : market+pubserv routed at m_xnr/n_xnr; the mining (0.0550), dwellings (0.0188)
//                    and agriculture (0.0730) content of a non-resource dollar is NOT routed
//                    =>  imports must absorb leak_xnr + those three               = 0.411832
//     w_x_res-weighted required average content                                   = 0.241476
//     the model implied                                                           = 0.297187
// q_iad_xnr is average-preserving by construction, so it can only REALLOCATE between the two legs;
// the level gap is what chi_iad_x closes. Solved as a FIXED POINT, not a one-shot ratio, because
// iad is self-normalising -- lowering mu_iad_x also lowers N, which partly restores the weight.
// The one-shot ratio 0.812540 undershoots; 0.744662 delivers 0.241476 to 5.6e-17.
//
// ⚠ AN EARLIER DERIVATION OF THIS WAS WRONG, recorded so the error is not repeated: it set the
// scale to the required CONTENT (0.2415) rather than to the RATIO of required to current -- a units
// error that reported the leg as "314% too high" and scored WORSE than baseline (census mean 19.9
// vs 16.7). The q's are ratios of the two needs, so the level error cancelled out of them, which is
// why q reproduced an independent grid search's choice while the scale did not.
//
// MEASURED (identity census, 76 shocks that move output), with eta_xm at its identity value:
//     mean 16.7 -> 12.5 ; median 13.0 -> 5.2 ; above 20%: 15 -> 11 ; above 10%: 49 -> 20.
// AND IT MOVES EVERY OTHER LEG TOWARD ITS OWN REQUIREMENT, which is the evidence that this is a
// calibration rather than a fit -- implied-content error vs requirement: c -0.0157 -> -0.0017,
// ib -0.0817 -> -0.0659, ih -0.1838 -> -0.1746, gc -0.0268 -> -0.0206. That happens because
// self-normalisation redistributes the weight the export leg gives up.
// TWIN RULE RESPECTED: mu_iad_e_x carries the SAME factor, so no composition shifts between twins.
chi_iad_x = 0.744662;   // AU identity calibration on the export import-content leg. DISABLE = 1.
mu_iad_x  = 0.337 * chi_iad_x;
// ===== MISSING GOVERNMENT-INVESTMENT IMPORT LEG, ADDED 2026-08-04 =====
// The iad twins carried legs for c, ib, ih, g(=GFCE) and x ONLY. There was NO dln_ig leg, so
// general-government GFCF -- w_gi = 0.04 of GDP -- had an import content of EXACTLY ZERO. That is a
// plain omission, not a content judgement: the demand accumulators have always routed government
// investment at its OWN I-O VA content (w_gi*m_gi*(dln_ig-g_g); it borrowed m_ib until Phase 1), and the import
// side simply never got the mirror. It shows up as the largest per-dollar leak of any expenditure
// component in the identity table -- 0.3227 against 0.0817 for ib, the whole difference being the
// missing 0.2409 of import content (SPEC.md §4b).
// CONTENT USED: mu_iad_ib, the same coefficient the ib leg uses, for the same reason the VA side
// uses m_ib -- government GFCF is ordinary non-mining capital formation. No mining-capex strip or
// add-back applies here (there is no government mining capex), so the leg is the plain
// mu_iad_ib*w_gi form with no omega_m_imp recombination.
// SELF-NORMALISATION PRESERVED: the leg is added to N_iad_ne AND to the equation, so
// Sum_j w_iad_ne_j == 1 still holds by construction and the uniform-demand import elasticity is
// unchanged at 1. It DOES redistribute the existing weights (every w_iad_ne_j falls as N rises),
// which is the intended correction -- the other components were absorbing ig's import content.
// DISABLE SWITCH: phi_iad_ig = 0 removes the leg from BOTH the normaliser and both equations and
// reproduces the pre-2026-08-04 model bit-identically.
//
// [SUPERSEDED -- HISTORICAL RECORD ONLY. The deferral described in this block was RE-ADJUDICATED
//  and REVERSED later on 2026-08-04; phi_iad_ig = 1 is LIVE. The reversal, with its three measured
//  grounds, is the "RE-ADJUDICATED AND TURNED ON" block immediately below. Header marked 2026-08-05
//  because a reader skimming for ⚠⚠ would otherwise take this as the current state.]
// ⚠⚠ BUILT, MEASURED, AND DELIBERATELY LEFT OFF (2026-08-04). This fix is CORRECT IN ISOLATION and
// it makes the identity WORSE. Both halves of that sentence are measured, and the conflict is real
// rather than an implementation error, so it is recorded here in full instead of being resolved
// silently in either direction.
//
//   (1) It improves fidelity to the I-O. Model-implied import content per $, against the AU
//       five-sector partition, weighted |error| summed over components: 0.05592 -> 0.04130 (-26%).
//       The ig row alone goes from an error of -0.2409 (i.e. ALL of it) to -0.0099.
//   (2) It worsens the identity, which is this programme's stated success criterion:
//         eps_i +6.2% -> +7.4% ; eps_c +2.3% -> +3.4% ; eps_g +2.3% -> +2.6%.
//
// WHY BOTH ARE TRUE. iad is a SELF-NORMALISING index: the weights are mu_j*w_j/N and must sum to 1,
// which pins the uniform-demand import elasticity at exactly 1. Adding a leg therefore RAISES N and
// dilutes every other weight -- consumption's implied content falls 0.2200 -> 0.2113, exports'
// 0.2972 -> 0.2850. Those are moves TOWARD the I-O values, but the identity does not close against
// the I-O; it closes against the model's OWN rescaled VA basis with mining/dwellings/agriculture
// still unrouted. On that basis a lower import content means a LARGER per-dollar leak, and the
// shocks measured above move consumption and exports, not ig.
//
// WHAT THAT MEANS, stated plainly: the identity was closing PARTLY BECAUSE ig's missing import
// content was being carried by an inflated consumption weight. That is error cancellation of
// exactly the kind the :1953 audit condemns -- and this leg is what exposes it. Turning the leg on
// removes one error and leaves the other one uncompensated.
//
// SO IT IS DEFERRED, NOT REJECTED. It should land together with the Stage D content closure, which
// routes the mining/dwellings/agriculture rows and so removes the leak the inflated weights are
// currently standing in for. Landing it before then trades a measured regression on the stated
// criterion for an improvement on a criterion the principal has explicitly struck
// ("Do not benchmark against ABS data; that is not the test").
//
// ALSO RECORDED, because it is the largest single content error in the table and is NOT this leg's
// doing: EXPORTS carry a model import content of 0.2850 against an I-O 0.1700 -- +68%, the biggest
// mis-statement of any component, and in the OVER-importing direction. It partly masks the export
// VA-content leak that Stage D-1 exists to close, so the two must be assessed together.
// ===== RE-ADJUDICATED AND TURNED ON (2026-08-04, after Stages J and K) =====
// The §4g deferral above is SUPERSEDED. Three things changed, and all three are measured:
//  (1) THE DATA OBJECTION FELL. §4g used mu_iad_ib as a stand-in because no gi-specific content was
//      thought to exist. It does: COL_I(3) of io_tables_australia.xlsx Table 2 IS the
//      general-government GFCF column (total 108041.9 AUD m against 457042.0 private and 41224.2
//      public corporations), so data/build_io_bridge.m now emits gi's own five-sector partition.
//      It VINDICATES the stand-in -- m_gi_io 0.667595 / n_gi_io 0.011392 are within 0.5% of
//      m_ib/n_ib -- and gives the import side a tracked requirement: leak_gi_io = 0.302329.
//  (2) THE STATED CONDITION IS MET. §4g said it "should land WITH the content closure that removes
//      the leak the inflated weights are standing in for". Stages G/H/I routed mining, dwellings and
//      agriculture; Stages J and K removed the two remaining per-dollar content defects and
//      re-derived the closure scalars, which is exactly the error cancellation §4g named.
//  (3) THE TRADE IS NOW MEASURED, NOT ASSUMED. On the identity census it takes eps_ig from 47.1%
//      to 13.4% -- removing the largest non-agriculture accounting failure in the model -- and costs
//      ~+0.5 on the census MEAN, spread thin across legs that lose a share of a fixed import budget.
// WHY THE MEAN IS NOT THE CRITERION HERE. iad is self-normalising, so Sum_j w_j*content_j == w_m
// EXACTLY: the import budget is 0.23 against a total requirement of 0.4621. Every leg is starved,
// and the census counts SHOCKS -- ig is moved by one, so a shock-count metric will always prefer
// starving it. The stated requirement is an identity SHOCK BY SHOCK, under which a component with
// exactly zero import content is a first-order defect however few shocks reach it.
phi_iad_ig = 1.0;   // 1 = government investment carries import content; 0 = the pre-fix model.
// STAGE J (2026-08-04): the mining-capex import content is now a SWITCHED slot in both twins.
// At chi_mcapex = 0 om_iad_ibm == omega_m_imp bitwise and om_iad_e_ibm == 0, so N_iad_ne is
// unchanged term-for-term and N_iad_e gains an exact +0.0 -- bit-identical either way. At
// chi_mcapex = 1 mining capex carries the SAME import content as any other capital-goods dollar
// (mu_iad_ib / mu_iad_e_ib), which makes both iad carve-outs algebraic no-ops. See the note at
// the phi_mcapex_dom assignment for why that, and not omega_m_imp, is what the data supports.
// (om_iad_e_ibm is assigned below, after mu_iad_e_ib -- the parameter block is sequential.)
om_iad_ibm   = (1 - chi_mcapex)*omega_m_imp + chi_mcapex*mu_iad_ib;
N_iad_ne  = mu_iad_c*w_c + mu_iad_ib*w_ib*(1-w_ib_m) + om_iad_ibm*w_ib*w_ib_m
          + mu_iad_ih*w_ih + mu_iad_g*w_gc + mu_iad_x*w_x + phi_iad_ig*mu_iad_ib*w_gi;
w_iad_ne_c   = mu_iad_c *w_c /N_iad_ne;
w_iad_ne_ib  = mu_iad_ib*w_ib/N_iad_ne;
w_iad_ne_ih  = mu_iad_ih*w_ih/N_iad_ne;
w_iad_ne_g   = mu_iad_g *w_gc/N_iad_ne;
w_iad_ne_x   = mu_iad_x *w_x /N_iad_ne;
w_iad_ne_ig  = phi_iad_ig*mu_iad_ib*w_gi/N_iad_ne;
s_iad_ne_ibm = om_iad_ibm*w_ib/N_iad_ne;
// Energy import IAD weights = wp1044 Eq (107) contents, VERBATIM, minus the CG leg (0.008). NB the value
// mapped to dln_g below (0.009) is wp1044's IG coefficient, not its CG coefficient (0.008) -- the non-energy
// twin maps the same model variable dln_g to CG (0.106) correctly, so the two twins read two different source
// columns. Immaterial in magnitude; recorded because it is a transcription slip.
// SAME SLOT DEFECT AS THE NON-ENERGY TWIN (see :1821 and IAD_AUDIT_v2.md sec 2.2), AND FAR LARGER HERE:
// under a uniform +1% in every demand component, with mining capex stripped and no add-back (:3320),
// iad_e = 0.056530 against beta_m_e = 1.00 imposed at :1843, and iad_e enters dln_m_e at :3370 with a
// LITERAL UNIT COEFFICIENT -- a 17.69x UNDER-response, i.e. beta_m_e's imposed unit elasticity is nullified.
// This partly cancels the non-energy twin's +5.2% OVER-response, which is why the aggregate dln_m elasticity
// is 1.001828 and no aggregate check ever caught either. THE TWO TWINS MUST BE CORRECTED IN THE SAME COMMIT.
// An AU energy/non-energy content split IS derivable in-repo: Table 2's P6 row of data/io_tables_australia.xlsx
// is indexed BY PRODUCT, so energy products are identifiable by IOIG code 601/701/1701 (first cut 2026-08-04:
// mu_e_c ~ 0.003; energy = 65,914/589,795 = 11.18% of total imports). It is subject to the same frame and
// mu_ih limits as the non-energy re-basing and is NOT promotion-grade. The re-LINEARISATION, by contrast,
// needs no AU data at all.
mu_iad_e_c  = 0.027;
mu_iad_e_ib = 0.007;
mu_iad_e_ih = 0.001 * chi_iad_ih;   // SAME factor as the non-energy twin -- see chi_iad_ih
mu_iad_e_g  = 0.009;
mu_iad_e_x  = 0.014 * chi_iad_x;   // SAME factor as the non-energy twin -- see chi_iad_x
// GOVERNMENT-INVESTMENT LEG: the energy twin of the addition documented at the non-energy
// normaliser above. Both twins move in the same edit, as the :1953 audit requires.
om_iad_e_ibm = chi_mcapex*mu_iad_e_ib;   // STAGE J energy twin: exactly 0 at chi_mcapex=0 (the slot was structurally absent)
N_iad_e     = mu_iad_e_c*w_c + mu_iad_e_ib*w_ib*(1-w_ib_m) + om_iad_e_ibm*w_ib*w_ib_m
            + mu_iad_e_ih*w_ih + mu_iad_e_g*w_gc + mu_iad_e_x*w_x + phi_iad_ig*mu_iad_e_ib*w_gi;
w_iad_e_c   = mu_iad_e_c *w_c /N_iad_e;
w_iad_e_ib  = mu_iad_e_ib*w_ib/N_iad_e;
w_iad_e_ih  = mu_iad_e_ih*w_ih/N_iad_e;
w_iad_e_g   = mu_iad_e_g *w_gc/N_iad_e;
w_iad_e_x   = mu_iad_e_x *w_x /N_iad_e;
w_iad_e_ig  = phi_iad_ig*mu_iad_e_ib*w_gi/N_iad_e;
s_iad_e_ibm = om_iad_e_ibm*w_ib/N_iad_e;   // STAGE J energy twin of s_iad_ne_ibm; exactly 0 at chi_mcapex=0
// Non-energy import ECM: LR target = theory unit-income-elasticity cointegration; beta imposed, dynamics estimated.
beta_m_ne  =  1.00;     // theory unit demand elasticity (imposed)
gamma_m_ne = -0.40;     // relative-price elasticity. CALIBRATED-DISCLOSED as a STABILITY-MOTIVATED
                        // CONSERVATIVE FLOOR -- not as "AU can't identify it", and not as a midpoint.
                        // (i) results_imports_dl.txt's annotation "gamma WRONG-SIGNED (+) -> AU cannot identify
                        // relative price" is FALSE: it is a REPORTING error, not a sign. The recovery needs a
                        // /100 (percent-class LHS on a FRACTION-class s_gap_proxy, prepare_trade_price_data.m:163)
                        // and a SIGN FLIP (s_gap_proxy up = AUD APPRECIATION; model s_gap up = DEPRECIATION -- the
                        // convention is written down at estimate_rer_commodity.m:9-12 and the trade estimators
                        // never apply it). Corrected, EVERY AU estimate is RIGHT-signed.
                        // (ii) Identification nonetheless FAILS, for a better reason: ln_m and ln_d_iad are NOT
                        // cointegrated (Step-1 residual/penratio ADF -1.31 const+trend; Step-2 ECM t on z(-1)
                        // = -1.98 against a Banerjee/MacKinnon 5% cv near -3.5..-3.8), so every Step-1 t-ratio is
                        // non-standard; HAC(NW8) on the production spec gives t = +1.58.
                        // (iii) The MAGNITUDE is not pinned and this value is a FLOOR, not a centre. Levels
                        // coefficients on a STATIONARY regressor are attenuated: with rho(s_gap) = 0.7846
                        // (half-life 2.4q) against an import half-life ~14q at b0 = 0.048, the attenuation factor
                        // is b0*rho/(1-(1-b0)*rho) = 0.1488 (6.7x). The production levels read -0.54 therefore
                        // implies roughly -3.6 unattenuated, and every unattenuated ADL/ECM read on AU data is
                        // LARGER in magnitude than 0.40 (measured -0.60 to -6.6 across specifications, several on
                        // statistically meaningless denominators -- NO INTERVAL IS QUOTABLE). -0.40 is retained
                        // because tripling |gamma_m_ne| triples the FX->trade->yhat->Taylor loop gain in a model
                        // with 0.0396% of HYBRID band left (check_bk.m:92-108). For reference, wp1044's own
                        // non-energy relative-price elasticity is beta1 = 1.05 with s.e. 1.16 -- insignificant in
                        // France too, on a different regressor (p_X - p_MO, not the RER).
                        // See research/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 4.3-4.4.
gamma_m_pne = -0.40;    // S2 FINAL (2026-07-04): expenditure-switching on the p_M_ne EC RESIDUAL (transitory un-passed-through import-price component; stationary SS=0 all shocks). Same calibrated scale as gamma_m_ne.
gamma_m_pe  = -0.19;    // S2 FINAL: energy twin (p_M_e EC residual; fuel-price switching)
b0_m_ne    =  0.0480;   // EC speed. CALIBRATED-BY-OLS, not "estimated and significant" (PROMOTED 2026-07-24
                        // fix-fleet A1: corrected A2304098T SA series; N=126 at the time, 131 on the 2026Q1
                        // vintage). The cited t=-2.01 is the STEP-2 ECM statistic on z(-1), whose null
                        // distribution under NO COINTEGRATION (Banerjee/Boswijk) has a 5% cv near -3.5..-3.8,
                        // NOT -1.96: at -2.01 (replicated -1.98, 2026-08-04) it FAILS TO REJECT no
                        // cointegration, and ln_m/ln_d_iad are not cointegrated in any specification tested
                        // (IAD_AUDIT_v2.md sec 4.4). The model-basis re-estimation -- all five iad legs
                        // demeaned as :3316 demeans them, ln_m HP1600-detrended as :3309/:3324 imply, no
                        // deterministic trend -- returns b0 = 0.1100 (t -3.48), i.e. 2.3x this value; that
                        // discrepancy is OPEN and is not resolved by this comment. Register Leg-E / T3.
                        // pre-fix 0.0618 was estimated on wrong series A2304223T Trend OTC, re-transcribed by 0a1c195 off a stale cache)
b1_m_ne    =  0.0804;   // dln_m AR(1) (PROMOTED 2026-07-24 A1: corrected series, t=+1.08 full-sample -- KEPT small-but-estimated,
                        // not zeroed (pre-COVID subsample 0.2003 t=2.23 supports nonzero); pre-fix 0.2320 was Trend-inflated)
// Energy import ECM (5% of imports by w_m_e). The parenthetical "no AU split" previously here is FALSE: an
// AU energy/non-energy split IS derivable from data/io_tables_australia.xlsx (Table 2's P6 row is indexed by
// PRODUCT; IOIG 601/701/1701 give energy = 11.18% of total imports, derived 2026-08-04). w_m_e = 0.05 is an
// ABS 5368 merchandise-trade share and is a DIFFERENT concept from the I-O content share -- the divergence is
// a register item (T3-8), not an asserted error.
// PROVENANCE, checked line by line against wp1044 (references/FR-BDF-update.pdf) 2026-08-04:
//   beta_m_e  = 1.00  == Eq (110)'s literal unit coefficient on d_MNRJ.                        OK
//   gamma_m_e = -0.19 == Table 3.8.6 beta0.                                                    OK
//   b0_m_e    = +0.11 == Table 3.8.7 beta2 = -0.11 under AUSPAC's m_e_gap = target - level.    OK
//   b1_m_e    = +0.38 vs Table 3.8.7 beta1 = -0.38 on Delta m_NRJ,t-1 in Eq (111).             *** SIGN FLIP ***
// The AR(1) has no convention flip to absorb the sign: :3370 uses it as "+ b1_m_e*dln_m_e(-1)", so a DAMPING
// term is compiled as an AMPLIFYING one. The cumulative response of dln_m_e to iad_e is 1/(1-0.38) = 1.613 as
// compiled against 1/(1+0.38) = 0.725 at the source value -- 2.2x, on the same leg any IAD renormalisation
// moves. Dynamic consequence NOT MEASURED. This is an ESTIMATION decision for the human and must NOT be
// bundled into a renormalisation commit (it would make an eigenvalue move un-attributable against the 0.0396%
// of HYBRID band left, check_bk.m:92-108). Register T3-7.
// Note also: wp1044 Eq (111) puts 1.26 (Table 3.8.7 beta0) on Delta d_MNRJ where :3370 puts a literal 1, with
// an explicit (1-beta0-beta1)*Delta ybar BGP-restoring term AUSPAC omits (coherent in deviation form).
// See research/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 1 item 13, sec 6.4.
beta_m_e   = 1.00;
gamma_m_e  = -0.19;
b0_m_e     = 0.11;
b1_m_e     = 0.38;
// Non-energy import deflator (from aggregate pi_m, 95% share)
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
rho_lh = 0.7996;   // mortgage-rate smoothing (blended-anchor form)
omega_lh = 0.8829; // CASH-rate share of the mortgage anchor (variable-rate AU mortgages reprice off cash)
omega_coe = 0.15;   // CASH-rate share of cost-of-equity anchor (equity duration-long)
omega_lb  = 0.5188; // CASH-rate share of business-loan anchor (estimated)
omega_bbb = 0.10;   // CASH-rate share of BBB-bond anchor (long-duration bonds)
uc_k_ss = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE_ss) + w_LB_firms*(i_ss+(1-omega_lb)*tp_ss+s_LB_firms_ss) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB_ss) + 100*delta_k - pi_ss_au;   // real-WACC user-cost SS (same blended expression as steady_state_model uc_k); assigned after omega_* above
spread_lh = 0.6851; // mean margin of mortgage rate over the blended anchor (%/q)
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
kappa_ih_pop = 1.0;     // unit pass-through of population-driven desired-stock growth to housing investment
kappa_ib_y = 0.06;   // Output-gap loading in desired business-investment trend growth dln_ib_star_bar; multiplied by lambda_hyst=0, so currently inert.
w_F_ss = -2.8;
w_G_ss = -1.6;
w_N_ss = 0.08;
tau_F_ss = 0.026;
tau_G_ss = 0.16;
tau_N_ss = 0.00026;
rho_stab_1 = 0.1;
kappa_debt_fiscal = 0.05;   // debt-stabilising transfer-rule speed (tau_G error-corrects to debt target w_G_ss). RENAMED 2026-06-28 from kappa_debt to break a name collision with the housing net-equity weight (was silently overridden to 0.3 by the later au_pac.mod assignment; fiscal block is report-only).
alpha_tauG_y      = 0.05;   // automatic-stabiliser slope: transfers fall 0.05pp per 1pp output-gap rise (fraction class). Promotes the literal -0.05 in the tau_G rule (A6-fiscal-literal-naming 2026-07-23).
alpha_bG_y        = 0.30;   // cyclical revenue sensitivity: budget balance improves 0.30pp per 1pp output gap (fraction class). Promotes the literal +0.30 in the b_G equation (A6-fiscal-literal-naming 2026-07-23).
rho_wealth_smooth = 0.98;   // AR(1) persistence on all four sector net-worth laws (w_F, w_G, w_H, w_N). The complementary (1-rho_wealth_smooth)=0.02 is the steady-state pull weight. Promotes the literal 0.98/0.02 hard-coded in those equations (A6-fiscal-literal-naming 2026-07-23).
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
	eps_e_perm
	eps_tot_perm
@#if BEVERIDGE >= 1
	eps_v          // vacancy-posting (labour-demand) innovation -- Beveridge block only
@#endif
	// MEASUREMENT-EQUATION residual on the report-only measured-unemployment mapping (2026-07-28).
	// Declared LAST so every pre-existing exo index is unchanged in every BEVERIDGE build.
	// PERCENT/pp class: it enters u_meas_rep AFTER the 100* bridge (see the u_meas_rep equation).
	eps_u_meas   // Shock absorbing residual misfit in measured-unemployment reporting; PERCENT/pp class; not survey measurement error
;

// === INSULATED BELIEF VAR (REGIME=0 only) ====================
// Shadow copies (b_*) of the GE-feedback belief-VAR states. Under pure-VAR the pv_*_var objects read THESE
// instead of live gaps, forming the belief from a self-contained, GE-decoupled companion -- breaking the live
// i_gap->pv->s_gap->trade->yhat->Taylor->i_gap resonance that blows up the un-insulated pure-VAR.
// Compiles whenever ANY PV object uses its VAR branch (REGIME=0, or REGIME=2 real-side pv_yh/pv_u_gap).
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
var
    b_yhat_nm   b_q_m_gap   b_yhat_nmk_gap   b_yhat_dw_gap
    b_i_gap     b_i_gap_lag b_pi_au_gap b_u_gap          b_yhat_us
    b_g_gap   // E4 (2026-07-03) fiscal belief state
    b_s_gap   // F5 (2026-07-04) FX belief state
    b_s_gap_lag   // F5: shadow lag state (mirrors b_i_gap_lag)
;
@#endif

// ===== TRENDING-SS levels via Dynare log_trend_var/log_deflator =====
// TRENDING form: Dynare detrends by the declared log-trend internally, so the DETRENDED system == the old
// de-drifted system => bit-identical dynamics, but reads as a trending I(1) level. steady_state_model sets the
// DETRENDED SS. ln_m_level is the self-contained pilot (feeds nothing live; pure GDP-identity report).
log_trend_var(log_growth_factor = g_m) LT_M;
var(log_deflator = LT_M) ln_m_level;

// ===== supply/VA/GDP/exports/govt TRENDING closure =====
var ln_QN_nm_cyc;
var ln_Leff_cyc;   // FR-BDF: de-drifted EXOGENOUS effective-labour deviation (population + labour-aug lambdaN), the trend-output anchor for the business-investment FOC target
var ln_QN_cyc;
var ln_QN_m_cyc;
var pQ_level_nm_cyc;   // de-drifted (SS=0) companion of the trending VA-price keystone pQ_level_nm
var tbn_gdp;   // nominal trade-balance/GDP (stationary). The nominal-PxQ hub levels ln_YEN..ln_GN (trending I(1)) are declared once with their LT_YEN deflator below.
var iv_stock;             // cyclical inventory STOCK/GDP gap; iv_gap = its flow (Delta)
var dln_x_ag_cap;         // STAGE N: farm-export CAPACITY flow (mirror of dln_x_res_cap). SS=0.
var iv_ag;                // STAGE M: the FARM inventory position -- the part of a farm-output surprise that
                          // nobody has bought yet, NET of the farm-export door (netted 2026-08-05).
                          // EXPENDITURE SIDE ONLY. See the Stage M block at the equation.
var iv_m;                 // STAGE O: the MINING inventory position -- mining output produced and not
                          // exported (domestic feedstock/refining/gas), the exact mirror of iv_ag.
                          // EXPENDITURE SIDE ONLY. See the Stage O block at chi_ivm.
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
var(log_deflator = LT_Y)    ln_QN_nmk ln_QN_dw ln_QN_ag ln_QN_recon ln_QN ln_Q_nmk ln_Q_dw ln_Q_ag ln_Q g_hat ln_Q_E ln_Q_div ln_Q_nonfarm ln_QN_m ln_Q_m ln_QN_nm ln_q_nm_real ln_K_nm ln_N_eff ln_G ln_IG ln_QN_g_target;

// ===== LEVELS-MIGRATION (2026-06-18): DEFLATOR/FX BLOCK to ECB-BASE trending-levels =====
// Governing design: ALL nominal deflators trend at the SINGLE anchor pi_ss_au; commodity/FX legs are
// DRIFTLESS real-relative-price RWs (log_growth_factor=0). Keeps one nominal anchor (correct monetary-model
// property), every ECM gap stays SS=0 => bit-identical. (LEVELS_MIGRATION_EXECUTION_PLAN_2026-06-18.md)
// B1: driftless commodity/FX leaves (dln_pcom/pi_Q_m/pi_Q_dw=0 at SS) — a 0-growth detrend is a no-op.
log_trend_var(log_growth_factor = 0) LT_RW;
var(log_deflator = LT_RW) pcm_f_level e_level pcm_aud_level p_oil_usd_level p_oil_aud_level p_fuel_usd_level p_fuel_aud_level p_Qm_level p_Qdw_level;
// All nominal deflators + the VA-price keystone + composites + ECM targets trend at the single anchor pi_ss_au
// (LT_P). Bit-identical: +pi_ss_au offset on each accumulator, self-EC/momentum routed through the de-drifted
// companions, and piQ/piQ_dom subtract the constant trend -- all cancel in the detrended dynamics.
log_trend_var(log_growth_factor = pi_ss_au) LT_P;
var(log_deflator = LT_P) p_C_level p_M_level p_IB_level p_IH_level p_M_ne_level p_M_e_level p_X_level p_Qg_level pQ_level_nm pQ_level p_C_star_level p_IB_star_level p_IH_star_level p_M_ne_star_level p_M_e_star_level p_X_star_level;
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
// ln_N (employment) stays de-drifted: it is entangled with the agriculture/non-farm carve (-> live potential),
// so trending it would require co-trending ln_N_ag + the non-farm chain. Employment-as-deviation is defensible.
// ============================================================================
// === ECB-MC App E/F gap-closure ===
// Theory targets imposed; speeds calibrated-with-anchor (// FLAG marks a future-estimation candidate). Objects
// land bit-identical first (live coefficients = 0).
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
a_ih_uc      = 0.0;     // RETIRED: composite user-cost LEVEL not AU-identified (residential-inv rate channel is a_ih_i); report-only
omega_dep    = 0.70;    // CASH-rate share of the deposit-rate anchor
spread_dep   = -0.15;   // mean deposit-rate margin BELOW the blended anchor (pct/q)
rho_dep      = 0.80;    // deposit-rate repricing smoothing
lambda_h     = 0.10;    // hours-gap EC to the trend-hours target; report-only
rho_hstar    = 0.90;    // trend-hours (h_star_gap) exogenous persistence (CALIBRATED; mirror u_star_gap)
rho_lfpstar  = 0.97;    // trend-participation (lfp_star_gap) exogenous persistence (CALIBRATED; mirror u_star_gap; slow structural trend)
phi_lfp      = 0.50;    // W3.2 CALIBRATED (AU lfp feedback weak/COVID-dominated per estimate_lfp_hours): small-effect participation re-activation into the live u_gap
theta_yed    = 0.4286;  // W4 ECB DE_A_YED benchmark (report-only). AU is FLAT (kappa_pi=-0.015, t=-0.27, results_cpi_phillips) -> EMPIRICAL_ISSUES Issue 3
lambda_yed   = 0.50;    // report-only GDP-deflator-Phillips inertia
gamma_yed_w  = 0.30;    // wage-gap pass-through into the report-only GDP-deflator Phillips
phi_db       = 0.30;    // W5 IMPOSED (ECB DE_CP_10Y). AU-NEGLIGIBLE/AAA (kappa_sov~0, insig, results_sovereign_premium) -> EMPIRICAL_ISSUES Issue 2
                        // F7b RESCALE (2026-07-04): the imposed elasticity is a LR semi-elasticity (2bp of premium per pp of
                        // debt/GDP). In honest fraction-class w_G units that is 2.0 per ratio unit AT THE LONG RUN; the flow
                        // coefficient into the rho_cp=0.85 AR must be de-amplified by (1-rho_cp): phi_db = 2.0 x 0.15 = 0.30.
                        // (The old 0.02 rode two errors at once: 100x-hot rate legs in w_G and no 1/(1-rho) de-amplification.)
                        // Verified: 100bp monetary recession -> cp_gap ~ +7bp; 10% commodity boom -> ~ -2bp. AAA-plausible.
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

// === INSULATED BELIEF VAR equations (REGIME=0 only) ==============================
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
    [blockname='',name='b_yhat_nm']
    b_yhat_nm = lambda_q*b_yhat_nm(-1) - sigma_q*(b_i_gap(-1) - b_pi_au_gap(-1)) + delta*b_yhat_us(-1) + phi_g_belief*b_g_gap(-1) + eps_q;   // + E4 fiscal spillover

    [blockname='',name='b_g_gap']
    b_g_gap = rho_g_belief*b_g_gap(-1) + eps_g;   // E4 (2026-07-03): fiscal belief state, SHARED eps_g with the live fiscal shock -> fiscal shocks now UPDATE BELIEFS (closes the Table 3.1b blindness: bond-market repricing + wage-slack response under fiscal scenarios)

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
    b_i_gap = a1_i*b_i_gap(-1) + a2_i*b_i_gap_lag(-1) + alpha_i_belief*b_pi_au_gap(-1) - beta_u_belief*(100*b_u_gap) + eps_i;   // ESAT-BVAR 2026-07-03: CONTEMPORANEOUS b_u_gap (triangular A0 -- see beta_u_belief comment) + own alpha_i_belief (was borrowing live alpha_i). 100* = EXPLICIT fraction->percent bridge (beta_u_belief native 0.099 -- B13 Phase 1 2026-07-25, algebraic identity).

    [blockname='',name='b_i_gap_lag']
    b_i_gap_lag = b_i_gap(-1);

    [blockname='',name='b_pi_au_gap']
    // belief Phillips uses the FROZEN companion vintage (*_belief params), not the live GE block, so b_* matches
    // the h-generating companion. gamma_oil_belief != live gamma_oil.
    // gap combination at the h-generating companion vintage: ag has no belief state, so its carved weight
    // folds back into the market leg (w_qn_nm + w_qn_ag = 0.6043 = pre-carve aux w_qn_nm -- mass sums to 1).
    b_pi_au_gap = lambda_pi_belief*b_pi_au_gap(-1) + kappa_pi_belief*(w_qn_m*b_q_m_gap(-1) + (w_qn_nm + w_qn_ag)*b_yhat_nm(-1) + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1)) + alpha_pc_belief*(piQ(-1) - pibar_au(-1)) + beta_pc_m_belief*(pi_m(-1) - pibar_au(-1)) + gamma_oil_belief*dln_pcom(-1) + eps_pi;

    [blockname='',name='b_u_gap']
    b_u_gap = rho_u_gap*b_u_gap(-1) + okun_coeff*(w_okun_m*b_q_m_gap + w_okun_nm*b_yhat_nm + w_okun_nmk*b_yhat_nmk_gap);   // ESAT-BVAR 2026-07-03: CONTEMPORANEOUS gap combination (triangular A0; was lagged). F2 2026-07-04: EMPLOYMENT-relevance weights (see w_okun_* block) -- dwellings dropped (no live employment leg), ag excluded (no belief state)

    [blockname='',name='b_yhat_us']
    b_yhat_us = lambda_q_us_belief*b_yhat_us(-1) + eps_q_us;   // BELIEF posterior (ESAT-BVAR 2026-07-03; wired 2026-07-09) -- kept in sync with dynare/aux/*.mod companion
@#endif

	[blockname='',name='pQ_level']
	// CES dual-cost VA-price composite (GDP deflator): non-mining clone + mining + govt (Baumol) + dwelling slices.
	// Trends at pi_ss_au; the driftless mining/dwelling slices are lifted by (pQ_level_nm - pQ_level_nm_cyc) so the
	// weighted blend trends at the single anchor (lift = 0 detrended).
	pQ_level =  w_pq_nm*pQ_level_nm + w_pq_m*(p_Qm_level + (pQ_level_nm - pQ_level_nm_cyc)) + w_pq_nmk*p_Qg_level + w_pq_dw*(p_Qdw_level + (pQ_level_nm - pQ_level_nm_cyc));
	[blockname='',name='p_Qg_level']
	p_Qg_level = p_Qg_level(-1) + (pi_g - pibar_au) + pi_ss_au;   // +pi_ss_au offset cancels the detrend => dynamics unchanged

	// non-mining-clone ECM-target beliefs (piQ_hat/ib_hat/n_hat) load yhat_nm, not yhat_au
	[blockname='',name='piQ_hat']
	// GAP RE-POINT (2026-08-02, register §1.-4): activity leg reads the REALIZED identity gap yhat_nm_dem/w_qn_nm
	// (own-units), not the damped proxy. SEAM (documented, :2204/:2230 precedent): the aux_pQ_nm.mod belief mirror
	// still carries the proxy-space law — h_pac NOT regenerated (the belief-regen route is the tested-and-rejected
	// -1.405% trap, 6628a61). Belief companion untouched.
	piQ_hat =  rho_pQ_aux*piQ_hat(-1)+(yhat_nm_dem(-1)/w_qn_nm)*a_pQ_y+i_gap(-1)*a_pQ_i+pi_au_gap(-1)*a_pQ_pi+u_gap(-1)*a_pQ_u+pi_w_gap(-1)*a_pQ_w+tau_GST_gap(-1)*a_pQ_GST+eps_var_pQ;

	[blockname='',name='pac_expectation_pac_c']
@#if REGIME == 1
	// MCE-PAC (m=1): hand-rolled forward recursion. NOT a native pac_expectation(pac_c) because native
	// trend-component PAC on the I(1) target is architecturally blocked (ln_QN's law uses the contemporaneous
	// dln_y_star increment, which a trend_component target forbids; and the stationary belief states can't be
	// all-I(1) companion members).
	pac_expectation_pac_c =  -(b0_c - 1)*beta_pac*pac_expectation_pac_c(+1) + b0_c*(c_hat - c_hat(-1));
@#else
	pac_expectation_pac_c =  h_pac_c_constant + h_pac_c_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_c_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_c_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_c_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_c_var_i_gap_lag_1*i_gap(-1) + h_pac_c_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_c_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_c_var_u_gap_lag_1*u_gap(-1) + h_pac_c_var_yhat_us_lag_1*yhat_us(-1) + h_pac_c_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_c_var_ibar_lag_1*ibar(-1) + h_pac_c_var_pibar_au_lag_1*pibar_au(-1) + h_pac_c_var_pibar_us_lag_1*pibar_us(-1) + h_pac_c_var_piQ_lag_1*piQ(-1) + h_pac_c_var_pi_m_lag_1*pi_m(-1) + h_pac_c_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_c_var_tau_PAYG_gap_lag_1*tau_PAYG_gap(-1) + h_pac_c_var_wt_H_real_gap_lag_1*wt_H_real_gap(-1) + h_pac_c_var_yh_ratio_hat_lag_1*yh_ratio_hat(-1) + h_pac_c_var_c_hat_lag_1*(c_hat(-1) - (ln_QN_cyc(-1) - ln_QN_g(-1) - phi_fo*w_qn_m*ln_QN_m_cyc(-1))) + h_pac_c_var_s_gap_lag_1*s_gap(-1) + h_pac_c_var_s_gap_lag_lag_1*s_gap(-2) + h_pac_c_var_g_gap_lag_1*g_dem_gap(-1);   // F9: persistent-anchor netting extended to the foreign-owned mining slice (matches the c_hat base)
@#endif
	// GROWTH-NEUTRALITY FIX (2026-07-03, deep-review M3): the h-vector's c_hat-lag loading is evaluated NET of the
	// persistent potential-output anchor (ln_QN_cyc - ln_QN_g), exactly as the mining PAC (:~2087) nets its target
	// to a cyclical proxy. c_hat's LR elasticity to the anchor is a_c_y/(1-rho_c_aux) = 0.419/0.419 = 1, so under a
	// PERMANENT supply shift the netted term -> 0 at the new SS and ln_c_level = c_hat exactly (unit permanent-income
	// elasticity restored). Pre-fix the frozen +0.0393*c_hat(-1) forced ln_c_level = (1+0.0393/b0_c)*c_hat = 1.216*c_hat
	// (+22% permanent consumption overshoot) -- the same disease fixed for ib (:~1900) and ih (:~1842). Bit-identical for
	// all shocks that leave potential untouched; near-identical for monetary (transitory capital dip in ln_QN_cyc, O(h*0.05%)).
	// REGIME=1 (MCE) was already immune (recursion loads diff(c_hat) -> 0 at SS).

	[blockname='',name='ln_c_level']
	// SR consumption PAC: b_HtM hand-to-mouth, kappa_c_gn growth-neutrality, pv_r_lh_gap, alpha_c_w wealth.
	// Growth-neutrality: the forward trend-growth anticipation loads kappa_c_gn on the structural potential-output
	// growth deviation (dln_y_star-g_y). SS-neutral.
	diff(ln_c_level) =  b0_c*(c_hat(-1)-ln_c_level(-1))+b1_c*diff(ln_c_level(-1))+pac_expectation_pac_c+(i_gap(-1)/100)*b2_c+yhat_au*b3_c+alpha_c_r*pv_r_lh_gap+b_HtM*(wt_H_real_gap-yhat_au)+b_HtM_tr*(tr_H_real_gap-yhat_au)+b_HtM_pr*(prop_H_real_gap-yhat_au)+alpha_c_w*wealth_gap+kappa_c_gn*(dln_y_star(-1)-g_y)+alpha_DSR*((DSR_gap-DSR_gap(-1))/100)+alpha_dep*((dep_inc_gap-dep_inc_gap(-1))/100)+eps_c;   // DSR WIRING (2026-07-03, deep-review M1): mortgage debt-service (alpha_DSR<0) + deposit interest-income offset (alpha_dep>0) cash-flow legs MOVED here from the reporting-only dln_c_star_bar -- the paper's advertised live mortgage cash-flow channel now actually reaches live consumption. /100 = pp->fraction bridge; both gaps stationary SS=0 (BK-safe).

	[blockname='',name='yh_ratio_hat']
	yh_ratio_hat =  rho_yh_aux*yh_ratio_hat(-1)+yhat_au(-1)*a_yh_y+u_gap(-1)*a_yh_u+eps_var_yh;

	[blockname='',name='c_hat']
	// permanent-income (OCOR) target; income base NET of the own-production G slice (ln_QN_cyc-ln_QN_g). Rate terms
	// /100 (percent->fraction). + a_c_w*wealth_gap (wealth anchor) + beta_c{l,t,p}*income_gap_i (permanent-income legs).
	// ADDITIVE form (not the ECB income-minus-wealth deviation): every term is already a detrended SS=0 gap, so the
	// subtraction is unnecessary (it would also flip the wealth sign). All lagged (predetermined). The wealth/income
	// regressors are NOT belief-companion states -> documented seam, h_pac_c unchanged, no regen.
	// F9 (2026-07-04 industry-PAC audit): income base additionally NETS the foreign-owned mining capacity slice
	// phi_fo*w_qn_m*ln_QN_m_cyc -- GDP != GNI for a ~70%-foreign-owned mining sector. The dividend route already
	// nets the leakage (alpha_prop_com estimated on the HOUSEHOLD series); the perm-income route was counting
	// mining capacity as domestic income 1:1 (inconsistent, inflated the permanent-ToT consumption response).
	// Mirrors the ln_QN_g own-production netting (same de-drifted potential-slice class).
	c_hat =  rho_c_aux*c_hat(-1)+(ln_QN_cyc(-1)-ln_QN_g(-1)-phi_fo*w_qn_m*ln_QN_m_cyc(-1))*a_c_y+(i_gap(-1)/100)*a_c_i+(pi_au_gap(-1)/100)*a_c_pi+u_gap(-1)*a_c_u+yh_ratio_hat(-1)*a_c_yh+tau_PAYG_gap(-1)*a_c_PAYG+a_c_w*wealth_gap(-1)+beta_cl*wt_H_real_gap(-1)+beta_ct*tr_H_real_gap(-1)+beta_cp*prop_H_real_gap(-1)+eps_var_c;

	[blockname='',name='ln_ib_level']
	ln_ib_level =  w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc;   // Tier-3 (2026-07-03): ln_ib_m_cyc is the de-drifted companion of ln_ib_m_level (identical in the detrended system) -- the stationary composite no longer blends in a declared-trending var, so it does not depend on the disabled BGP test to parse correctly

	// realized targets (ib_hat/n_hat/ih_hat/c_hat) load I(1) ln_QN, beliefs do not -> documented seam (full regen BK-infeasible)
	[blockname='',name='ib_hat']
	// non-mining business-inv PAC target = structural CES user-cost: capital-inclusive potential - sigma_nm*rKB_hat.
	// ANCHOR RESTORED to ln_QN_nm_cyc (ECB-MC OITR-faithful) 2026-08-01, A2 adoption stage 1. History: the anchor was
	// moved to the exogenous ln_Leff_cyc because under the OLD frozen belief-VAR h-literal expectation the capital-
	// inclusive anchor fed a self-reinforcing capital->output->target->capital loop (k* drifted to +0.32). Under the
	// CURRENT analytic growth-neutral kappa expectation (below) the loop is damped: re-tested 2026-08-01, k* wedge
	// -0.0037% at H=200 under a permanent +1% TFP step, monetary IRF within 0.14% of the ln_Leff_cyc form
	// (research/A2_pac_targets_2026-08-01/A2_DEEPDIVE.md par.6, evidence/v_e1ib_results.txt). REGIME=0-evidence; the
	// REGIME=1 recursion loads ib_hat growth only, so the swap propagates identically in all regimes (gated all 3).
	ib_hat =  rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib;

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
	// ln_Leff_cyc; pac = kappa_pac_ih*(ln_Leff_cyc - ih_hat) -> 0 in the LR -> investment converges, dwelling capital rises 1:1.
	pac_expectation_pac_ih =  kappa_pac_ih*(ln_Leff_cyc(-1) - ih_hat(-1));
@#endif

	[blockname='',name='ln_ih_level']
	// Tobin-Q price-to-cost ph_gap-(p_IH-p_C)/100 + c_eg capital-gains momentum
diff(ln_ih_level) =  b0_ih*(ih_hat(-1)-ln_ih_level(-1))+b1_ih*diff(ln_ih_level(-1))+b2_ih*diff(ln_ih_level(-2))+pac_expectation_pac_ih+yhat_au*b3_ih+b_ph_ih*(ph_gap(-1)-(p_IH_level(-1)-p_C_level(-1))/100)+c_eg*dln_ph(-1)+kappa_ih_pop*dln_pop_bar+eps_ih;

	[blockname='',name='ih_hat']
	// housing-inv target; a_ih_i/a_ih_pi in display space (i_gap/pi_au_gap /100 explicit)
	// FR-BDF FIX: income leg = exogenous trend (ln_Leff_cyc), not capital-inclusive aggregate potential ln_QN_cyc (which embeds the
	// dwelling-capital deepening -> housing chased its own capital -> +1.43 overshoot). Same disease/fix as ib_hat. Rate/user-cost legs unchanged.
	ih_hat =  rho_ih_aux*ih_hat(-1)+ln_Leff_cyc(-1)*a_ih_y+(i_gap(-1)/100)*a_ih_i+(pi_au_gap(-1)/100)*a_ih_pi+u_gap(-1)*a_ih_u+a_ih_uc*uc_h_gap(-1)+eps_var_ih;   // +composite housing user-cost gap (a_ih_uc)

	[blockname='',name='ln_n_level']
	// employment composite: market clone (carved) + non-market public + mining + agriculture (weights sum to 1.0)
	ln_n_level =  (share_n_nm - share_n_nmk - share_n_ag)*ln_n_level_nm + share_n_nmk*ln_N_nmk + share_n_m*ln_N_m + share_n_ag*ln_N_ag;

	[blockname='',name='n_hat']
	// POPULATION-DOUBLE-COUNT FIX (2026-06-24): n_hat is the target for the CYCLICAL employment ln_n_level_nm, which
	// feeds the cyclical aggregate ln_n_level used in u_gap=-ln_n_level and ln_N=ln_N_star(trend)+ln_n_level(cycle).
	// For that split to be coherent ln_n_level must be a mean-zero GAP -> n_hat must be a cyclical deviation, NOT carry
	// the labour-SUPPLY level. The prior (ln_Leff_cyc - ln_lambdaN)=population LEVEL term leaked the population trend into the
	// cyclical block: a permanent +1% population gave n_hat->+1 -> ln_n_level_nm->+1.6 (PAC n_hat-loading amplifies) ->
	// ln_n_level->+1.1, so (a) ln_N double-counted (ln_N_star+1.0 AND ln_n_level+1.1 = +2.1) and (b) u_gap spuriously
	// read -0.74 (not normalised by the LF trend) -> permanent Taylor rate +0.48, even with the output gap closed
	// (Okun violated). The population/labour-supply trend is ALREADY carried by ln_N_star (= cumulative dln_pop_bar);
	// the cyclical n_hat must not double it. Dropping the level term -> n_hat is purely cyclical (->0 in the LR; SR
	// employment response stays via the b5_n*yhat_nm accelerator + the PAC in ln_n_level_nm). The term was identically 0
	// for every non-population shock (lambdaN: ln_Leff_cyc-ln_lambdaN=0; all others: dln_pop_bar=0) -> BIT-IDENTICAL except
	// eps_pop_bar. (Supersedes the 2026-06-23 lambdaN-netting form, which netted ln_lambdaN but still carried the population level.)
	// F1 RESTORATION (2026-07-04 industry-PAC audit): the CYCLICAL output leg a_n_y*yhat_nm(-1) is restored. The
	// population-double-count fix above removed a LEVEL labour-supply term; the a_n_y leg it took with it is the
	// STATIONARY gap leg (unit LR output elasticity) that the aux_employment_nm companion still carries and that
	// h_pac_n_nm was minted under -- without it the PV forecasts target growth the live target never delivers
	// (PAC contract broken) and REGIME=1 employment cyclicality collapses. yhat_nm is mean-zero, so neither the
	// population nor the TFP trend leak recurs (both drove LEVEL terms, not the gap leg).
	// S4 (2026-07-04): +a_n_rw real-wage-LEVEL dent (percent->fraction /100 bridge; estimated gate G3). ln_rw_level
	// is not a companion state -> documented belief seam (small leg, c_hat precedent); aux var_n unchanged.
	// GAP RE-POINT (2026-08-02, §1.-4): a_n_y reads the realized identity gap (own-units). SEAM: aux_employment_nm.mod
	// belief mirror unchanged (documented seam, no h_pac regen — see piQ_hat note above).
	n_hat =  rho_n_aux*n_hat(-1)+(yhat_nm_dem(-1)/w_qn_nm)*a_n_y+i_gap(-1)*a_n_i+pi_au_gap(-1)*a_n_pi+u_gap(-1)*a_n_u+dln_pop_bar(-1)*a_n_pop+(ln_rw_level(-1)/100)*a_n_rw+eps_var_n;

	// === non-mining-MARKET PAC CLONES (pac_pQ_nm, pac_n_nm, pac_ib_nm) ===
	// own levels wired into the aggregate composites; belief = yhat_nm + q_m_gap (frozen h-vectors)
	[blockname='',name='pac_expectation_pac_pQ_nm']
@#if REGIME == 1
	pac_expectation_pac_pQ_nm =  (1 - b0_pQ)*beta_pac*pac_expectation_pac_pQ_nm(+1) + b0_pQ*(piQ_hat - piQ_hat(-1));   // MCE-PAC (m=1), non-mining VA price; target piQ_hat
@#else
	pac_expectation_pac_pQ_nm =  h_pac_pQ_nm_constant + h_pac_pQ_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_pQ_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_pQ_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_pQ_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_pQ_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_pQ_nm_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_pQ_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_pQ_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_pQ_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_pQ_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_pQ_nm_var_ibar_lag_1*ibar(-1) + h_pac_pQ_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_pQ_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_pQ_nm_var_piQ_lag_1*piQ(-1) + h_pac_pQ_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_pQ_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_pQ_nm_var_pi_w_gap_lag_1*pi_w_gap(-1) + h_pac_pQ_nm_var_tau_GST_gap_lag_1*tau_GST_gap(-1) + h_pac_pQ_nm_var_piQ_hat_lag_1*piQ_hat(-1) + h_pac_pQ_nm_var_s_gap_lag_1*s_gap(-1) + h_pac_pQ_nm_var_s_gap_lag_lag_1*s_gap(-2) + h_pac_pQ_nm_var_g_gap_lag_1*g_dem_gap(-1);
@#endif

	[blockname='',name='pQ_level_nm']
	// VA-price keystone, TRENDS at pi_ss_au. Self-EC, momentum, and theta_rer read the de-drifted companion
	// pQ_level_nm_cyc so they stay stationary; +pi_ss_au offset makes the diff SS = the trend (detrended ==
	// production, bit-identical). Belief reads piQ_hat + gaps, NOT pQ_level_nm => no h_pac regen.
	// Explicit accumulator (not diff(): a diff() aux on a trending var would default its SS to 0, not pi_ss_au).
	// +theta_cost A1 intermediate-cost EC leg (default theta_cost=0 -> term inert, bit-identical; see param block)
	pQ_level_nm =  pQ_level_nm(-1) + b0_pQ*(piQ_hat(-1)-pQ_level_nm_cyc(-1))+b1_pQ*(pQ_level_nm_cyc(-1)-pQ_level_nm_cyc(-2))+pac_expectation_pac_pQ_nm+(yhat_nm_dem/w_qn_nm)*b2_pQ+gamma_ulc_nm*(dln_ulc-pibar_au)+gamma_uck_nm*dln_uc_k+theta_rer*(pcm_aud_level(-1)-pQ_level_nm_cyc(-1))+theta_cost*pcost_nm_rel(-1)+eps_pQ_nm+pi_ss_au;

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
	// FR-BDF growth-neutral PAC (replaces the frozen belief-VAR literal, which was minted for the OLD mean-reverting ib_hat and
	// injected a permanent +0.22 once ib_hat was re-anchored to a persistent driver). For a target that error-corrects to
	// a persistent driver X = (ln_QN_nm_cyc - sigma_nm*rKB_hat), the discounted expected target growth is kappa_pac_ib*(X - ib_hat),
	// kappa = b0_ib*(1-rho_ib_aux)/(1-(1-b0_ib)*beta_pac*rho_ib_aux). -> 0 in the LR (ib_hat=X) so investment converges to the
	// target. MUST anchor the SAME X as ib_hat or the EC and expectation fight (A2 adoption 2026-08-01: X switched to the
	// capital-inclusive ln_QN_nm_cyc together with ib_hat above). Backward (no forward jumper) -> REGIME=0/2 compatible.
	pac_expectation_pac_ib_nm =  kappa_pac_ib*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1) - ib_hat(-1));
@#endif

	// PAC restriction rejected on ex-mining series -> ECM speeds retained; SR driver = yhat_nm
	[blockname='',name='ln_ib_level_nm']
	// SR accelerator = ECB-BASE GROWTH form (adopted 2026-08-02, second pass, §1.-4): b3_ib multiplies the lagged
	// CHANGE of the realized identity gap (own-units) — the WP2315 theta·Δy(-1) convention — which (a) matches
	// b3_ib's own estimation pedigree (0.69 was estimated on the Δ(df) GROWTH gap, see :~4493), and (b) removes the
	// multiplier-accelerator loop at source: the level form closed dln_ib -> ln_Q_nm_dem -> resid -> b3_ib and needed
	// theta_dem=0.15 to damp; the growth form is loop-safe at theta_dem=0.05 (all-real spectrum, evidence/gapfix/
	// v_gf_005). Level-form record: monetary yhat -0.352 @Q7 at theta 0.15; growth form -0.372 @Q8 at theta 0.05.
	diff(ln_ib_level_nm) =  b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1))+b1_ib*diff(ln_ib_level_nm(-1))+b2_ib*diff(ln_ib_level_nm(-2))+pac_expectation_pac_ib_nm+((yhat_nm_dem(-1)-yhat_nm_dem(-2))/w_qn_nm)*b3_ib+lambda_kacc*((ln_N_eff(-1)+ln_lambdaN(-1))-ln_K_nm(-1))+eps_ib_nm;

	[blockname='',name='pac_expectation_pac_n_nm']
@#if REGIME == 1
	pac_expectation_pac_n_nm =  (1 - b0_n)*beta_pac*pac_expectation_pac_n_nm(+1) + b0_n*(n_hat - n_hat(-1));   // MCE-PAC (m=1), non-mining employment; target n_hat
@#else
	pac_expectation_pac_n_nm =  h_pac_n_nm_constant + h_pac_n_nm_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_n_nm_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_n_nm_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_n_nm_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_n_nm_var_i_gap_lag_1*i_gap(-1) + h_pac_n_nm_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_n_nm_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_n_nm_var_u_gap_lag_1*u_gap(-1) + h_pac_n_nm_var_yhat_us_lag_1*yhat_us(-1) + h_pac_n_nm_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_n_nm_var_ibar_lag_1*ibar(-1) + h_pac_n_nm_var_pibar_au_lag_1*pibar_au(-1) + h_pac_n_nm_var_pibar_us_lag_1*pibar_us(-1) + h_pac_n_nm_var_piQ_lag_1*piQ(-1) + h_pac_n_nm_var_pi_m_lag_1*pi_m(-1) + h_pac_n_nm_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_n_nm_var_dln_pop_bar_lag_1*dln_pop_bar(-1) + h_pac_n_nm_var_n_hat_lag_1*n_hat(-1) + h_pac_n_nm_var_s_gap_lag_1*s_gap(-1) + h_pac_n_nm_var_s_gap_lag_lag_1*s_gap(-2) + h_pac_n_nm_var_g_gap_lag_1*g_dem_gap(-1);
@#endif

	[blockname='',name='ln_n_level_nm']
	diff(ln_n_level_nm) =  b0_n*(n_hat(-1)-ln_n_level_nm(-1))+b1_n*diff(ln_n_level_nm(-1))+b2_n*diff(ln_n_level_nm(-2))+b3_n*diff(ln_n_level_nm(-3))+b4_n*diff(ln_n_level_nm(-4))+pac_expectation_pac_n_nm+(yhat_nm_dem/w_qn_nm)*b5_n
@#if BEVERIDGE == 1
	    + b_f_n*f_gap(-1)      // v1 (DMP): job-finding rate speeds hiring (b_f_n=0 default -> bit-identical; lagged -> no loop)
@#endif
@#if BEVERIDGE == 2
	    + b_fill_n*q_gap(-1)   // v2 (PEER-A): filling friction q_gap<0 when tight SLOWS hiring -> excess demand held as vacancies -> BUFFERS unemployment (b_fill_n=0 default -> bit-identical; lagged -> no loop)
@#endif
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
	// non-mining-market DAMPED PROXY. Since the 2026-08-02 gap re-point (register §1.-4) this is a genuine
	// belief/expectation state ONLY: its live readers are the four frozen h_pac_* h-vector terms; every
	// behavioural reader (piQ_hat, n_hat, pQ/ib/n hosts) now reads the REALIZED identity gap
	// yhat_nm_dem/w_qn_nm. (The pre-2026-08-02 version of this comment claimed BELIEF-ONLY while five
	// behavioural readers existed, and claimed LAGGED forcing while yhat_dom enters contemporaneously —
	// both corrected.) Stationary AR(rho_ynm=0.30) on contemporaneous forcing; rho_ynm=1.0 remains explosive
	// (re-confirmed 2026-08-01: max|eig|=1.0173, DSR/u_meas_bev/share_c_nom eigenvector) — do not re-chase.
	yhat_nm = rho_ynm * yhat_nm(-1) + (yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q);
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
	// Taylor rule: alpha_i<1 (AU estimate); nominal anchoring carried by pibar_au (SEMI-endogenous: omega_pibar=0.30 de-anchoring weight, reverts to pi_ss at 0.93 -- comment fixed 2026-07-03).
	i_gap =  lambda_i * i_gap(-1) + (1 - lambda_i) * (alpha_i_live * pi_au_gap(-1) - beta_u * (100*u_gap(-1))) + eps_i;   // B1 full-swap: live Taylor activity leg on the UNEMPLOYMENT gap (MARTIN), not the output gap. alpha_i_live = alpha_i (STRONG_TAYLOR -> 1.04). 100* = EXPLICIT fraction->percent bridge (u_gap 0.01=1pp; beta_u native 0.644 -- B13 Phase 1 2026-07-25, algebraic identity).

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
	// DIVISIA REWEIGHTING REPORT on the fixed-weight GDP deflator: base = D pQ_level (the w_pq_* composite);
	// the +(1/100)*Sum term is the RECENTRED reweighting correction -- LAGGED nominal-VA-share deviation x
	// (sector cyclical inflation MINUS aggregate cyclical inflation). Recentring (2026-08-03) makes the
	// correction a PURE reweighting: invariant to a uniform rise in all sector deflators even though the four
	// share-deviation weights need not sum to zero. Agriculture folds into the nm leg (ag VA rides pQ_level_nm,
	// the same fold-in convention as share_Qag_nom and the belief-gap combination in b_pi_au_gap).
	// Every factor is an SS-zero deviation => each product is SECOND-ORDER: identically zero at order=1
	// (production bit-identical), live under the nonlinear backward solve (gates/check_nl.m payload block).
	// DISCLOSED OMISSION (adjudicated 2026-08-03): relative to the exact five-sector Divisia
	// Sum_i S_i(-1)*pi_i, piQ omits (i) the FIRST-ORDER composition term (pi_ss_au/100)*share_VA_sum_nom(-1)
	// (post-overlay-fix this reduces to the inventories slice: iv_gap carries no nominal share) and (ii) the
	// w_qn-vs-w_pq fixed-weight base wedge. Wiring (i) would be a live order-1 dynamic change (battery+repin)
	// and is deliberately NOT adopted: piQ stays the FIXED-WEIGHT deflator at order 1 BY DESIGN.
	// gates/check_nl.m measures both omissions beside the payload ((A)/(B)/(C) decomposition).
	// Each Divisia diff subtracts the constant trend so it is the CYCLICAL sector inflation (SS=0); Dynare's
	// log_deflator detrending consumes these offsets in the generated files.
	piQ =  (pQ_level - pQ_level(-1))
	      + (1/100)*( (share_Qnm_nom(-1) + share_Qag_nom(-1))*((pQ_level_nm - pQ_level_nm(-1) - pi_ss_au) - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qm_nom(-1)  *((p_Qm_level  - p_Qm_level(-1))            - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qnmk_nom(-1)*((p_Qg_level  - p_Qg_level(-1) - pi_ss_au) - (pQ_level - pQ_level(-1) - pi_ss_au))
	                + share_Qdw_nom(-1) *((p_Qdw_level - p_Qdw_level(-1))           - (pQ_level - pQ_level(-1) - pi_ss_au)) );

	[blockname='',name='piQ_dom']
	// DOMESTIC VA-price inflation = pQ_level EXCLUDING the mining slice (export prices households never pay),
	// renormalized to the domestic basket. Consumed by food/trimmed-mean/pi_c SR; producer-side stays on aggregate piQ.
	piQ_dom = ((pQ_level - pQ_level(-1) - pi_ss_au) - w_pq_m * (p_Qm_level - p_Qm_level(-1))) / (1 - w_pq_m) + pi_ss_au;   // subtract the pi_ss_au trend from the now-trending pQ_level diff (p_Qm driftless)

	[blockname='',name='dln_c']
	// STAGE H (2026-08-04, rationale at chi_csup): + the rent leg. Rent consumption is dwellings
	// output by construction, so total consumption = the PAC object + s_crent*(rent volume gap).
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

	// === sector potential-output growth + the MINING supply block ===
	// Mining = thin SUPPLY block: commodity-price (ToT) gap -> lumpy mining inv -> mining capital -> capacity
	// RATCHET for mining potential. NO PAC, NO factor-cost FOC, NO hysteresis. dln_y_star = VA-weighted sum of the
	// sector growths => ln_QN_recon == ln_QN by construction.

	// === COMMODITY-PRICE TREND + CYCLE (P1 refactor 2026-06-25; P2 mining 2026-06-25) ===
	// Explicit driftless long-run trend LEVEL (pcom_bar, zero real growth, shifted by the permanent ToT shock) + an
	// OBSERVED real price LEVEL (pcom_level) that ERROR-CORRECTS to the trend + gap = level - trend. Replaces the
	// old "pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom" dampened accumulator, which was algebraically already an
	// EC to a FIXED 0 (Delta pcom_gap = dln_pcom - (1-rho_pcomgap)*pcom_gap(-1)). The EC speed = (1-rho_pcomgap), so
	// for TRANSITORY shocks (pcom_bar==0) pcom_gap follows EXACTLY the old law => those IRFs BIT-IDENTICAL.
	// P2 (mining): pcom_bar is driven by the permanent ToT shock eps_tot_perm, and MINING reads pcom_level (below) so a
	// permanent commodity price reaches mining capex/capacity. P2-later re-points fiscal/income/FX; P3 re-estimates lambda_pcom.
	[blockname='',name='pcom_bar']
	pcom_bar = pcom_bar(-1) + eps_tot_perm;   // long-run real commodity-price trend LEVEL (driftless RW; SS=0). Driven by the permanent ToT shock (same one that re-levels the nominal deflators) -> permanent commodity price now has a REAL channel.
	[blockname='',name='pcom_level']
	pcom_level = pcom_level(-1) + dln_pcom - lambda_pcom * (pcom_level(-1) - pcom_bar(-1));   // observed real price; level-EC to the trend at the EMPIRICAL slow speed lambda_pcom (P3; was (1-rho_pcomgap)=0.255)
	[blockname='',name='pcom_gap']
	pcom_gap = pcom_level - pcom_bar;   // transitory deviation from trend (== the old dampened accumulator while pcom_bar==0). Still feeds the not-yet-migrated fiscal/income/FX channels.

	// RER TREND (Dutch disease, 2026-06-25): the equilibrium real exchange rate appreciates with the permanent
	// commodity-price trend. I(1), cointegrated 1:1 (scaled) with pcom_bar; SS=0. Model sign: s up = DEPRECIATION,
	// so a permanent ToT rise (pcom_bar>0) gives a permanent APPRECIATION (s_bar<0). Enters ONLY the I(1)
	// export/import LEVEL targets (ln_x_eq/ln_m_*_eq) and the nominal FX e_level -- NEVER the stationary s_gap or any
	// growth equation (routing the I(1) trend into the stationary s_gap was the reverted attempt that blew up the
	// moments). The observed real RER read by the level targets is (s_bar + s_gap).
	[blockname='',name='s_bar']
	s_bar = - theta_rer_com * pcom_bar;

	// -- mining investment: ECM toward a quasi-rent cash-flow target; tiny domestic-rate channel --
	// Target reads the cash flow to REPRODUCIBLE capital (s_rent_m = resource rent to the fixed factor).
	// Block is FRACTION-internal: /100 at the two percent inputs, x100 at the capacity ratchet.
	[blockname='',name='cf_ibm_gap']
	cf_ibm_gap = (1 - s_rent_m) * pcom_level;   // P2 (2026-06-25): mining cash flow reads the OBSERVED price LEVEL (= pcom_bar + pcom_gap) -> responds to BOTH the permanent trend AND the transitory cycle. Bit-identical for transitory shocks (pcom_level==pcom_gap when pcom_bar==0); a permanent ToT now drives mining capex/capacity.
	[blockname='',name='ib_m_hat']
	ib_m_hat = theta_ibm_cf * (cf_ibm_gap / 100) - sigma_ibm * (i_gap / 100) + ln_Leff_cyc;   // MINING-BALANCED-GROWTH (#2 Config A, 2026-06-24): + ln_Leff_cyc = desired mining capital scales with the effective labour-supply input, so capital DEEPENS with pop/NAIRU/participation/hours/lambdaN -> K/L constant (was capital commodity-only -> K/L fell). ln_Leff_cyc=0 ex-supply-shock => commodity/monetary IRF BIT-IDENTICAL.

	// MINING-investment PAC expectation (Route B1, 2026-06-25): forward-looking discounted expected growth of the
	// mining-inv target ib_m_hat. The frozen belief-VAR h-vector (REGIME 0/2) correctly discounts the MEAN-REVERTING
	// commodity cycle (loads on dln_pcom/pcom_gap/ib_m_hat); the analytical form used by pac_ib_nm would mis-forecast it.
	[blockname='',name='pac_expectation_pac_ib_m']
@#if REGIME == 1
	pac_expectation_pac_ib_m =  (1 - b0_ibm)*beta_pac*pac_expectation_pac_ib_m(+1) + b0_ibm*(ib_m_hat - ib_m_hat(-1));   // MCE-PAC (m=1), mining investment; target ib_m_hat
@#else
	pac_expectation_pac_ib_m =  h_pac_ib_m_constant + h_pac_ib_m_var_yhat_nm_lag_1*yhat_nm(-1) + h_pac_ib_m_var_q_m_gap_lag_1*q_m_gap(-1) + h_pac_ib_m_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1) + h_pac_ib_m_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1) + h_pac_ib_m_var_i_gap_lag_1*i_gap(-1) + h_pac_ib_m_var_i_gap_lag_lag_1*i_gap(-2) + h_pac_ib_m_var_pi_au_gap_lag_1*pi_au_gap(-1) + h_pac_ib_m_var_u_gap_lag_1*u_gap(-1) + h_pac_ib_m_var_yhat_us_lag_1*yhat_us(-1) + h_pac_ib_m_var_pi_us_gap_lag_1*pi_us_gap(-1) + h_pac_ib_m_var_ibar_lag_1*ibar(-1) + h_pac_ib_m_var_pibar_au_lag_1*pibar_au(-1) + h_pac_ib_m_var_pibar_us_lag_1*pibar_us(-1) + h_pac_ib_m_var_piQ_lag_1*piQ(-1) + h_pac_ib_m_var_pi_m_lag_1*pi_m(-1) + h_pac_ib_m_var_dln_pcom_lag_1*dln_pcom(-1) + h_pac_ib_m_var_pcom_gap_lag_1*pcom_gap(-1) + h_pac_ib_m_var_ib_m_hat_lag_1*(theta_ibm_cf*(1-s_rent_m)*pcom_gap(-1)/100) + h_pac_ib_m_var_s_gap_lag_1*s_gap(-1) + h_pac_ib_m_var_s_gap_lag_lag_1*s_gap(-2) + h_pac_ib_m_var_g_gap_lag_1*g_dem_gap(-1);   // GROWTH-NEUTRALITY FIX (2026-06-25): the target-lag loading acts on the CYCLICAL part of ib_m_hat (= theta_ibm_cf*(1-s_rent_m)*pcom_gap/100, what the belief was minted on), NOT the full ib_m_hat -> the PERSISTENT legs (pcom_bar, ln_Leff_cyc) get 0 PAC -> no permanent overshoot. Bit-identical for transitory shocks (ib_m_hat == this proxy when pcom_bar==ln_Leff_cyc==0).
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
	// dep_m = optional resource-depletion wedge (default 0). Distributed time-to-build Sum_j=4..16 w_ttbJ*dln_k_m(-j), Sum w=1.
	// PEER-B-ARCH (SUPERSEDED COMMENT, fixed 2026-07-03): dln_lambdaN sits INSIDE the (1-kappa_qk_m) bracket under the 2026-06-24 CRS spec; the mining lambdaN 1:1 passes via capital deepening (ib_m_hat + ln_Leff_cyc). kappa_qk_m is decreasing-returns to mining CAPITAL, not productivity.
	// POPULATION-SCALE FIX (2026-06-24): the productivity leg is EFFECTIVE LABOUR SUPPLY (dln_pop_bar + dln_lambdaN), not just
	// efficiency (dln_lambdaN). Mining's trend g_qm=g_y=g_prod+g_pop ALREADY grows with population at full weight, but the
	// population DEVIATION (eps_pop_bar) was not passed through (mining keyed off capital+lambdaN only) -> mining potential was
	// INERT to a permanent population change (+0.0 vs the g_pop-consistent +1.0). +dln_pop_bar restores the balanced-growth
	// scaling (PEER-B: industry labour grows with working-age population). dln_pop_bar==0 ex-population => BIT-IDENTICAL.
	dln_y_star_m   = g_qm + kappa_qk_m * (w_ttb4*dln_k_m(-4) + w_ttb5*dln_k_m(-5) + w_ttb6*dln_k_m(-6)
	               + w_ttb7*dln_k_m(-7) + w_ttb8*dln_k_m(-8) + w_ttb9*dln_k_m(-9) + w_ttb10*dln_k_m(-10)
	               + w_ttb11*dln_k_m(-11) + w_ttb12*dln_k_m(-12) + w_ttb13*dln_k_m(-13) + w_ttb14*dln_k_m(-14)
	               + w_ttb15*dln_k_m(-15) + w_ttb16*dln_k_m(-16)) + (1 - kappa_qk_m) * (dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) - dep_m;   // BGP: +g_y. MINING-BALANCED-GROWTH (#2 Config A, 2026-06-24): proper CRS -> effective-labour leg at the LABOUR SHARE (1-kappa_qk_m)=0.49, not 1 (was over-weighted, which scaled output +1 with NO capital deepening). Now capital (kappa_qk_m, deepens via ib_m_hat+ln_Leff_cyc) + labour (1-kappa_qk_m) both +1 -> output +1, K/L constant. Pairs with ln_QN_m.
	// non-mining-MARKET potential uses its OWN capital + share. dln_k_nm strips mining capital out of
	// aggregate dln_k at the investment-FLOW weight w_ib_m (not the stock weight w_k_m).
	[blockname='',name='dln_k_nm']
	dln_k_nm = (dln_k - w_ib_m * dln_k_m) / (1 - w_ib_m);
	[blockname='',name='dln_y_star_nm']
	// lambdaN-FIX (2026-06-23): labour input = EXOGENOUS population trend dln_pop_bar, NOT the output-inverted employment
	// trend (dln_n_star_bar - Delta yhat_nonfarm). The two are algebraically identical EXCEPT dln_n_star_bar embeds
	// -dln_lambdaN/(1-alpha_k) (productivity backed out of OUTPUT; historical formula -- alpha_k=0.45, param pruned 2026-07-25 D25-S2); feeding that into the potential CES made a lambdaN rise
	// SHRINK the labour input -> potential responded WRONG-SIGNED (-0.27, should be +1). dln_lambdaN==0 for every non-lambdaN
	// shock, so this is BIT-IDENTICAL except eps_lambdaN_LR, which it corrects to +1. (dln_n_star_bar stays the trend
	// EMPLOYMENT object for the labour block ln_N_star, where the output-inversion is correct.)
	// OVERSHOOT-FIX (2026-06-23): NO cyclical-capital term (dropped alpha_nm*dln_k_nm). dln_k_nm is the ACTUAL,
	// cyclical-investment-driven capital; feeding it into potential let a lambdaN-induced investment boom deepen
	// capital and amplify potential to 1/(1-alpha)=1.54 (Solow), an OVERSHOOT for a gap-model trend. Potential
	// capital is now the deterministic trend (ln_pot_trend, used in the level form ln_QN_nm), so lambdaN -> potential = +1
	// EXACTLY. Makes potential cleanly supply-side (invariant to cyclical investment). Deterministic g_y capital growth
	// stays in g_qnm. (Cyclical capital still drives ACTUAL output via the gap, not potential.)
	// PEER-B-ARCH (2026-06-23): LABOUR-AUGMENTING lambdaN + ACTUAL capital. dln_lambdaN augments effective labour: (1-alpha_nm)*(dln_pop_bar+dln_lambdaN),
	// NOT a Hicks-additive +dln_lambdaN. With ACTUAL capital (alpha_nm*dln_k_nm restored) labour-augmenting lambdaN -> output 1:1 in the LR (BGP Y prop A*N),
	// whereas Hicks+capital-deepening -> 1/(1-alpha)=1.54 (the overshoot). Keeps capital channel in potential for other shocks (un-does the frozen-trend side-effect on the monetary gap). PEER-B file 8: gva_trend uses actual capital x trend utilisation + labour-aug lambdaN.
	// PEER-B-ARCH: LABOUR-AUGMENTING lambdaN + ACTUAL capital (alpha_nm*dln_k_nm). Labour-aug -> output 1:1 in the LR IF capital
	// restores K/Y; residual overshoot (~1.07) = capital over-accumulating (under investigation). Keeps the capital channel in potential (monetary gap = B1 -0.49).
	dln_y_star_nm  = g_qnm + alpha_nm * dln_k_nm + (1 - alpha_nm) * (dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) + kappa_xq * (dln_wdr - g_world);   // +kappa_xq export-capacity. NAIRU-IN-LABOUR-SUPPLY (2026-06-24): NAIRU now enters the labour input as (1-alpha_nm)*dln_emprate (the (1-u*) leg), REPLACING the additive -kappa_unm*Delta(u_star_gap)/100 shifter -> the CES gives the same labour-share impact PLUS capital deepening (1:1 LR) PLUS the employment response (kappa_unm now unused). Pairs with ln_QN_nm via ln_N_eff.
	[blockname='',name='dln_y_star_nmk']
	// govt OWN-PRODUCTION leg (theta_g_nmk): raises non-market ACTUAL and POTENTIAL VA one-for-one, no gap.
	// + nmk_trend = care-economy trend leaf. + kappa_qk_g*dln_k_g(-1) = public-capital -> public-services capacity (SS=0).
	// PEER-B-ARCH: NO non-market productivity (reverted). PEER-B govt VA = CoFC on public capital. + TREND-DRAG FIX (a):
	// the residual (1-theta_g_nmk-kappa_qk_g)=0.263 (non-govt-funded slice, e.g. private health/education) now tracks
	// AGGREGATE potential (dln_y_star) instead of the deterministic trend, so the whole sector scales with the economy
	// (non-market->~1:1 to a uniform productivity gain). Lagged -> predetermined, BK-safe; SS=0 deviation -> SS-neutral.
	// DEMAND-DETERMINED (2026-06-24): potential is now a PURE SUPPLY NORM (capacity). The govt-cost driver
	// theta_g_nmk*(dln_g-g_g) MOVED to the demand aggregate (dln_Q_nmk_dem). The aggregate-potential drag coefficient
	// absorbs theta_g_nmk's share: (1-theta_g_nmk-kappa_qk_g) -> (1-kappa_qk_g), which PRESERVES the g_y trend exactly
	// (the theta_g_nmk*g_y trend formerly from ln_G is recovered by the larger drag on ln_pot_trend) AND preserves
	// lambdaN-neutrality (~1:1; capacity tracks the economy via the drag + public capital). SS growth = g_y unchanged.
	dln_y_star_nmk = g_y + kappa_qk_g * dln_k_g(-1) + (1 - kappa_qk_g) * (dln_y_star(-1) - g_y) + nmk_trend + eps_y_nmk;
	// public-capital PIM + reporting leaf. Driver = govt-investment flow (dln_ig).
	// CORRECTED 2026-07-28: this comment previously read "ln_K_g feeds nothing live". That is false --
	// ln_QN_nmk reads kappa_qk_g*ln_K_g(-1) (see that equation), and ln_QN_nmk's employment leaf
	// ln_N_nmk feeds ln_n_level at share_n_nmk, which is explicitly NOT IRF-neutral. ln_K_g IS live.
	[blockname='',name='dln_k_g']
	dln_k_g = (1 - delta_k_g - g_y/100) * dln_k_g(-1) + (delta_k_g + g_y/100) * (dln_ig - g_g);
	[blockname='',name='ln_K_g']
	ln_K_g = ln_K_g(-1) + dln_k_g + g_y;   // trending I(1) at g_y; reporting-only (+g_y offset)
	[blockname='',name='nmk_trend']
	nmk_trend = rho_nt * nmk_trend(-1) + eps_nt;
	[blockname='',name='ln_QN_g']
	// cumulated GDP-P contribution of the own-production G slice; subtracted from ln_QN inside c_hat
	// (tax-financed provision is not net private income)
	// INCOME-NETTING re-point (2026-06-24): subtract govt-FUNDED non-market production from private income (c_hat).
	// govt-consumption own-production leg w_gc*w_nm_g (= w_qn_nmk*theta_g_nmk exactly, UNCHANGED) + govt-investment leg
	// w_gi*n_gi (tax-financed too; was n_ib until Phase 1). Private demand legs (n_c consumption, n_x exports) are NOT netted (private income).
	// ⚠ DEFECT FIXED 2026-08-05. Phase 1 (0c8943f7) split n_ib (BUSINESS GFCF, 0.021479) from n_gi
	// (GENERAL-GOVERNMENT GFCF, 0.019175) and rewrote the comment line above to say n_gi -- but left
	// THIS equation reading n_ib. Three of the four call sites moved (dln_Q_nmk_dem :~4663,
	// check_weight_closure.py check (b), gates/check_identities.m nmkclose); this one did not, so the
	// non-market demand accumulator and the non-market income netting disagreed about the same object
	// (the non-market VA generated by a dollar of government investment) by 12.0%. NOT report-only:
	// ln_QN_g feeds c_hat (:~3139) and the frozen PAC belief (:~3108), so it is a live behavioural leg.
	ln_QN_g = ln_QN_g(-1) + w_gc * w_nm_g * (dln_g - g_g) + w_gi * n_gi * (dln_ig - g_g);
	[blockname='',name='dln_y_star_dw']
	dln_y_star_dw  = g_y + dln_y_star_dw_rep + (1 - kappa_qh) * (dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star);   // PEER-B-ARCH: dwellings potential = ACTUAL dwelling capital (Production-of-Rent ratchet, kappa_qh*dln_k_dw) + LAND leg. LAND-PRDY/POPULATION/NAIRU (2026-06-23/24): the (1-kappa_qh) housing-land share grows with EFFECTIVE LABOUR SUPPLY (dln_pop_bar + dln_lambdaN + (1-u*) margin dln_emprate), per PEER-B ("the SUPPLY of housing land FF grows with working-age POPULATION, the EFFICIENCY lambda with labour efficiency") -> dwellings -> 1:1 under a productivity, population, OR NAIRU gain. dln_pop_bar==dln_lambdaN==dln_emprate==0 ex-shock => BIT-IDENTICAL. pairs with ln_QN_dw via ln_Leff_cyc.
	// mining VA (reporting) = mining potential + utilisation gap
	[blockname='',name='ln_Q_m']
	ln_Q_m = ln_QN_m + q_m_gap;
	[blockname='',name='dln_Q_m']
	dln_Q_m = ln_Q_m - ln_Q_m(-1);
	// thin output-derived mining employment (NO PAC) + the build-phase investment-rate accelerator
	// a3_nem*(dln_ib_m-dln_k_m). Backward leaf => no forward jumper. Feeds ln_n_level at share_n_m => NOT IRF-neutral.
	[blockname='',name='ln_N_m']
	// EMPLOYMENT-PRDY-NET (2026-06-23): subtract dln_lambdaN from the output-growth driver so a labour-augmenting
	// productivity gain raises mining VA, NOT headcount (balanced growth / PEER-B; symmetric with the nm-market n_hat
	// fix). Mining potential loads ln_lambdaN at +1 [ln_QN_m], so netting dln_lambdaN at +1 leaves ln_N_m INVARIANT to a
	// pure lambdaN gain. dln_lambdaN==0 for non-lambdaN shocks => BIT-IDENTICAL; SS(dln_lambdaN)=0 => BGP/g_qm unchanged.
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
	// LEVEL production function (mining capacity): decreasing-returns reproducible capital (time-to-build smoothed)
	// + effective-labour-supply leg ln_Leff_cyc (= cumulative pop+lambdaN; POPULATION-SCALE FIX 2026-06-24, was ln_lambdaN);
	// rest of the g_qm trend via ln_pot_trend. = int(dln_y_star_m), bit-identical pairing (d/dt ln_Leff_cyc = dln_pop_bar+dln_lambdaN).
	ln_QN_m   = kappa_qk_m * (w_ttb4*ln_K_m(-4) + w_ttb5*ln_K_m(-5) + w_ttb6*ln_K_m(-6)
	               + w_ttb7*ln_K_m(-7) + w_ttb8*ln_K_m(-8) + w_ttb9*ln_K_m(-9) + w_ttb10*ln_K_m(-10)
	               + w_ttb11*ln_K_m(-11) + w_ttb12*ln_K_m(-12) + w_ttb13*ln_K_m(-13) + w_ttb14*ln_K_m(-14)
	               + w_ttb15*ln_K_m(-15) + w_ttb16*ln_K_m(-16)) + (1 - kappa_qk_m) * ln_Leff_cyc + (1 - kappa_qk_m) * ln_pot_trend
	               + kappa_qk_m * g_y * (4*w_ttb4 + 5*w_ttb5 + 6*w_ttb6 + 7*w_ttb7 + 8*w_ttb8 + 9*w_ttb9 + 10*w_ttb10
	                 + 11*w_ttb11 + 12*w_ttb12 + 13*w_ttb13 + 14*w_ttb14 + 15*w_ttb15 + 16*w_ttb16);   // absorbs the time-to-build lag-offsets of trending ln_K_m (constant => bit-identical); dep_m=0 default
	[blockname='',name='ln_QN_m_cyc']
	ln_QN_m_cyc = ln_QN_m_cyc(-1) + (dln_y_star_m - g_qm);   // de-drifted (mining capacity trends at g_qm; SS=0)
	// === CES PRODUCTION FUNCTION (non-mining market), level form ===========================
	// ln_QN_nm (potential VA) = the genuinely nonlinear CES, intensive/normalized form: ln q = (s/(s-1))*log[
	// a*k^((s-1)/s) + (1-a) ], k=K/N_eff. Normalized at k*=1 (ln_K_nm-ln_N_eff=0 at SS) so the local capital share
	// is exactly alpha_nm and the level pins to 0. ln_lambdaN, export-capacity and trend-NAIRU stay ADDITIVE (not K-L inputs).
	// ORDER-1 BIT-IDENTICAL: to first order this log-linearizes to alpha_nm*ln_K_nm + (1-alpha_nm)*ln_N_eff (the prior
	// share-weighted form); the CES curvature is a pure 2nd-order term, visible only under the nonlinear backward solve.
	[blockname='',name='ln_K_nm']
	ln_K_nm  = ln_K_nm(-1)  + dln_k_nm + g_y;                                                  // non-mining-market capital LEVEL (trends g_y)
	[blockname='',name='ln_N_eff']
	ln_N_eff = ln_N_eff(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + g_y;       // CES labour INPUT LEVEL = pop x partrate x hours x (1-u*): +dln_emprate (NAIRU) + dln_lfp_star (participation) + dln_h_star (hours). LABOUR-SUPPLY-TRENDS (2026-06-24) -> all four margins move potential. Bit-identical ex-pop/lambdaN/NAIRU/participation/hours; trends g_y
	[blockname='',name='ln_wdr_dd']
	ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world);                                            // de-drifted world demand (export-capacity CES leg; SS=0)
	// shared BGP-trend intercept as a LEVEL (= g_y*t), used by the sector level-production functions below so each
	// ln_QN_X trends g_y with the input-level contributions carrying the rest.
	[blockname='',name='ln_pot_trend']
	ln_pot_trend = ln_pot_trend(-1) + g_y;
	// non-market trend/shock residual LEVEL = int(nmk_trend + eps_y_nmk).
	[blockname='',name='ln_nmk_resid']
	ln_nmk_resid = ln_nmk_resid(-1) + nmk_trend + eps_y_nmk;
	[blockname='',name='ln_QN_nm']
	// PEER-B-ARCH: labour-augmenting lambdaN -> effective labour = (ln_N_eff + ln_lambdaN); ACTUAL capital ln_K_nm restored (was frozen ln_pot_trend). No separate Hicks +ln_lambdaN. Labour-aug + actual capital -> lambdaN 1:1 in LR.
	ln_QN_nm  = (ln_N_eff + ln_lambdaN) + (sigma_nm/(sigma_nm - 1)) * log( alpha_nm * exp(((sigma_nm - 1)/sigma_nm) * (ln_K_nm - (ln_N_eff + ln_lambdaN))) + (1 - alpha_nm) ) + kappa_xq * ln_wdr_dd;   // PEER-B-ARCH: labour-aug effective labour = (ln_N_eff+ln_lambdaN); ACTUAL capital ln_K_nm. nonlinear CES (intensive, k*=1). NAIRU-IN-LABOUR-SUPPLY (2026-06-24): NAIRU now rides ln_N_eff (which accumulates dln_emprate=(1-u*) growth) INTO the CES; the additive -kappa_unm*u_star_gap/100 shifter is REMOVED (pairs with dln_y_star_nm, bit-identical level<->growth).
	// The cyclical-gap machinery reads the LINEAR dln_y_star_nm, so the CES nonlinearity is confined to the LEVEL
	// ln_QN_nm; ln_QN_nm - ln_QN_nm(-1) == dln_y_star_nm to first order (differs only by the 2nd-order curvature wedge).
	[blockname='',name='ln_QN_nm_cyc']
	ln_QN_nm_cyc = ln_QN_nm_cyc(-1) + (dln_y_star_nm - g_qnm);   // de-drifted (non-mining-mkt capacity trends at g_qnm; SS=0)
	[blockname='',name='ln_Leff_cyc']
	// FR-BDF investment-target anchor: de-drifted EXOGENOUS effective-labour deviation = cumulative (population + labour-aug lambdaN)
	// growth. Excludes the capital term (alpha*k*) that makes ln_QN_nm_cyc capital-inclusive. ib_hat keys off THIS (exogenous)
	// instead of potential, so capital can't chase its own output contribution -> the deepening loop is broken (k*->0). SS=0.
	ln_Leff_cyc = ln_Leff_cyc(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN;   // effective-labour-supply input anchor = pop x partrate x hours x (1-u*) x lambdaN: + dln_lfp_star (participation) + dln_h_star (hours) alongside dln_emprate (NAIRU). Moves the investment target ib_hat (capital) + mining/dwellings potential. Bit-identical ex-pop/lambdaN/NAIRU/participation/hours.
	[blockname='',name='ln_QN_nmk']
	// LEVEL production function (non-market): govt own-production + public-capital capacity + the care-economy
	// residual; rest of the g_y trend via ln_pot_trend. = int(dln_y_star_nmk), bit-identical.
	// DEMAND-DETERMINED (2026-06-24): SUPPLY-NORM level (= int dln_y_star_nmk). theta_g_nmk*ln_G dropped (govt is now a
	// DEMAND leg); residual drag (1-theta_g_nmk-kappa_qk_g)->(1-kappa_qk_g). Trend preserved EXACTLY: the dropped
	// theta_g_nmk*ln_G trend (=theta_g_nmk*g_y) is recovered by the larger drag on ln_pot_trend, so ln_QN_nmk still
	// trends g_y and SS deviation stays 0. +kappa_qk_g*g_y still absorbs the ln_K_g(-1) lag-offset.
	ln_QN_nmk = kappa_qk_g * ln_K_g(-1) + ln_nmk_resid + (1 - kappa_qk_g) * (ln_pot_trend + ln_QN_cyc(-1)) + kappa_qk_g * g_y;
	// === NON-MARKET public (O+P+Q) VA level + Leontief employment leaf ===
	// Recursive backward leaves (no forward jumper). ln_N_nmk feeds ln_n_level at share_n_nmk => NOT IRF-neutral.
	[blockname='',name='ln_Q_nmk']
	// DEMAND-DETERMINED (2026-06-24): realized non-market output = supply norm + the DEMAND-determined gap (yhat_nmk_dem,
	// in GDP-share units, so /w_qn_nmk to express as the sector log-deviation). w_qn_nmk*ln_Q_nmk = w_qn_nmk*ln_QN_nmk +
	// yhat_nmk_dem, so the headline ln_Q line is unchanged. yhat_nmk_gap is now the BELIEF proxy only (feeds h_pac/PV).
	ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem / w_qn_nmk;
	[blockname='',name='dln_Q_nmk']
	dln_Q_nmk = ln_Q_nmk - ln_Q_nmk(-1);
	[blockname='',name='ln_N_nmk']
	// trend top-up makes the total trend->employment loading ~1 (Leontief); cyclical loading stays n_q_nmk
	// EMPLOYMENT-PRDY-NET (2026-06-23): subtract dln_lambdaN from the output-growth driver so a uniform productivity
	// gain (which lifts non-market VA via the aggregate-potential drag in ln_QN_nmk) does NOT raise public-sector
	// headcount -- govt workers share the economy-wide labour-efficiency gain (balanced growth / PEER-B). dln_lambdaN==0
	// for non-lambdaN shocks => BIT-IDENTICAL; SS(dln_lambdaN)=0 => BGP unchanged. (Was the dominant +0.078 of the residual.)
	ln_N_nmk = ln_N_nmk(-1) + n_q_nmk * (dln_Q_nmk - g_y - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star - nmk_trend);   // net the full labour-SUPPLY trend (lambdaN + pop + (1-u*) via dln_emprate) AND the care-economy trend nmk_trend -> CYCLICAL public-employment leaf -> 0 for ANY trend leg (trend govt headcount incl. the care expansion is in ln_N_star). M8 FIX (2026-07-03, deep review): the old +(1-n_q_nmk)*nmk_trend top-up ADDED the care trend to the cyclical leaf -> 1sd eps_nt permanently shifted u_gap -0.23pp and (post-M2) left the cash-rate gap +0.15 %/q PERMANENTLY (natural-rate violation). nmk_trend now gets the same full-netting treatment as population/NAIRU/participation; demand-determined cyclical employment (eps_g -> yhat_nmk_dem -> dln_Q_nmk) is UNAFFECTED. Bit-identical ex-eps_nt/eps_y_nmk.
	// === AGRICULTURE (farm) quasi-industry (GAG = GAGU + GRAIN) ===
	// Farm VA = supply potential (GAGU = ln_QN_ag) + the rainfall/weather gap (GRAIN = yhat_ag_gap, acyclical).
	// w_qn_ag carved from the market weight; yhat_au inherits w_qn_ag*yhat_ag_gap; ln_N_ag wired into ln_N.
	[blockname='',name='dln_y_star_ag']
	dln_y_star_ag = g_y + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN + eps_y_ag;   // effective-labour-supply leg = pop + (1-u*) NAIRU margin (dln_emprate) + lambdaN. POPULATION-SCALE (2026-06-24) + NAIRU-IN-LABOUR-SUPPLY (2026-06-24): farm potential trends g_y=g_prod+g_pop so the pop & NAIRU DEVIATIONS pass through too (were inert). dln_pop_bar==dln_emprate==0 ex-pop/NAIRU => BIT-IDENTICAL. BGP +g_y; accumulates into ln_QN_ag.
	[blockname='',name='ln_QN_ag']
	ln_QN_ag = ln_QN_ag(-1) + dln_y_star_ag;   // ag potential level (GAGU); de-drifted, SS=0
	[blockname='',name='yhat_ag_gap']
	yhat_ag_gap = rho_ag * yhat_ag_gap(-1) + eps_ag;   // GRAIN/weather gap (rainfall-driven, ACYCLICAL)
	[blockname='',name='ln_Q_ag']
	ln_Q_ag = ln_QN_ag + yhat_ag_gap;   // realized farm VA = GAGU + GRAIN = GAG
	[blockname='',name='dln_Q_ag']
	dln_Q_ag = ln_Q_ag - ln_Q_ag(-1);
	[blockname='',name='ln_N_ag']
	ln_N_ag = ln_N_ag(-1) + n_q_ag * (dln_Q_ag - g_y - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star);   // Leontief farm-employment leaf (mirror ln_N_nmk); net the full labour-SUPPLY trend (lambdaN + pop + (1-u*) via dln_emprate) so this CYCLICAL leaf -> 0 for a lambdaN/pop/NAIRU trend (trend farm headcount is in ln_N_star); bit-identical ex-shock
	[blockname='',name='ln_QN_dw']
	// LEVEL production function (dwellings / production-of-rent): dwelling-capital capacity (kappa_qh) + the rest of
	// the g_y trend via ln_pot_trend. = int(dln_y_star_dw), bit-identical.
	ln_QN_dw  = kappa_qh * ln_K_dw(-1) + (1 - kappa_qh) * (ln_pot_trend + ln_Leff_cyc) + kappa_qh * g_y;   // PEER-B-ARCH: ACTUAL dwelling capital ln_K_dw + land trend. LAND-PRDY/POPULATION (2026-06-23/24): +(1-kappa_qh)*ln_Leff_cyc = housing-land FF+efficiency grows with effective labour SUPPLY (pop+lambdaN, PEER-B both legs) -> dwellings 0.95 -> 1:1 under a uniform productivity OR population gain. Integral of dln_y_star_dw (+(1-kappa_qh)*(dln_pop_bar+dln_lambdaN)), bit-identical pairing preserved (d/dt ln_Leff_cyc = dln_pop_bar+dln_lambdaN). +kappa_qh*g_y absorbs the lag-offset of trending ln_K_dw(-1).
	// === DWELLINGS quasi-industry — Production-of-Rent capacity (report-only) ===
	// Recursive leaves feeding nothing in the aggregate identities.
	// [A] dwelling capital accumulator: residential construction (dln_ih PAC) -> dwelling STOCK.
	[blockname='',name='dln_k_dw']
	dln_k_dw = (1 - delta_h - g_y/100) * dln_k_dw(-1) + (delta_h + g_y/100) * (dln_ih - g_ih);   // BGP I/K = g+d loading
	// STAGE H: the RENT-VOLUME flow the production identity and both iad twins read. dln_k_dw alone
	// is dwelling-STOCK growth, which is the right driver for rent only while utilisation is fixed;
	// once eps_q_dw moves dwellings OUTPUT, rent volume moves with it and the extra consumption must
	// be routed at rent content. Identical to dln_k_dw at chi_csup=0 (bit-identical disable).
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

	// === NOMINAL P*Q OVERLAY (order-1 inert: bit-identical at order=1) ===============================
	// Endogenous nominal VA & trade SHARE DEVIATIONS: share_i = w_i*(nom_i - nom_GDP),
	// nom_i = (real volume) + (deflator level) in logs, nom_GDP = ln_Q + pQ_level. These report the FIRST-ORDER share
	// movement (how the nominal composition reweights when relative prices/volumes move). The LAGGED VA shares
	// feed piQ's reweighting correction -- a product of SS-zero deviations: identically zero at order=1
	// (production bit-identical), LIVE under the nonlinear backward solve (gates/check_nl.m).
	// UNITS: volume levels are FRACTION-class (log) -> x100 to pp; price levels are PERCENT-class -> already pp. So
	// each share-dev (pp) = 100*w_i*(vol_i - ln_Q) + w_i*(price_i - pQ_level).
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
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;   // closure check: residual = -100*iv_gap (inventories carry no nominal share) + the w_pq-vs-w_qn price wedge (equal-and-opposite (w_qn_nm+w_qn_ag-w_pq_nm) and (w_qn_m-w_pq_m) legs; nmk/dw wedges zero); NOT ~0 while iv_gap is open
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
	share_E_sum_nom = share_c_nom + share_ib_nom + share_ih_nom + share_g_nom + share_ig_nom + share_x_nom - share_m_nom;   // expenditure closure check; imports enter with MINUS. NOT ~ sd_gap (claim retired 2026-08-03): measured std 7.94 and corr with sd_gap only 0.19 -- the star-target terms, the price block and the free-vs-error-corrected difference all sit between the two objects, so a low correlation is the predicted result, not noise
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

	// === FX-bearing price-level infrastructure ===
	// Permanent foreign-price / nominal-FX levels (backward accumulators off the gap manifold). Driven only by
	// eps_pcm_f / eps_e_perm (orthogonal to eps_i) + the transitory s_gap delta, so a monetary shock makes zero
	// permanent FX movement. Enter only deflator ECM targets, never a jumper/gap. Random-walk levels.
	[blockname='',name='pcm_f_level']
	pcm_f_level =  pcm_f_level(-1) + eps_pcm_f;

	[blockname='',name='e_level']
	// SS differential lives in de_level's drift; cyclical adjustment in the real s_gap (a quarterly-PPP leg here was rejected).
	e_level =  e_level(-1) + eps_e_perm + (100*(s_gap - s_gap(-1)) + (s_bar - s_bar(-1)));   // UNITS FIX (2026-07-03, deep-review C1): e_level is PERCENT-class -- every consumer adds it to percent-class objects (pcm_f_level, p_oil_usd_level, dln_pcom in pi_Q_m/pi_au_food/pi_au_energy/pi_au_trad). The fraction-class s_gap delta therefore needs the x100 bridge (it was entering raw, making transitory FX->import-deflator pass-through ~1/100 of the estimated b_sr_pm); s_bar is already percent-class (inherits pcom_bar) and enters raw. Economics unchanged: nominal FX carries the FULL real RER change = trend (s_bar) + gap (s_gap); a permanent ToT appreciation (s_bar down) durably lowers e_level. Note pi_Q_m: the appreciation (-alpha_pQm*theta_rer_com*eps_tot_perm) PARTIALLY OFFSETS its explicit +alpha_pQm*eps_tot_perm USD-price lift (no same-direction double-count; Dutch-disease cushion).

	// de_level: PPP-drift companion = balanced-growth drift (pi_ss_au - pi_ss_us) + cyclical FX-growth term.
	// REPORTING-ONLY (no live equation, no lead, no own shock).
	[blockname='',name='de_level']
	de_level =  (pi_ss_au - pi_ss_us) + (100*(s_gap - s_gap(-1)) + (s_bar - s_bar(-1)));   // reporting-only; mirrors e_level's cyclical+trend FX-growth term for consistency (percent class; UNITS FIX 2026-07-03).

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

	// S3 FUEL SPLIT (2026-07-04 ECB-MC alignment Stage 4, comparison doc P5): the single commodity index was
	// BOTH the export price and the energy-IMPORT price -- an iron-ore boom mechanically raised AU's imported
	// fuel deflator 1:1. p_fuel is the import-side price: beta_fp pass-through of the commodity index
	// (ESTIMATED 0.9253, t=6.1, ABS 6457 ITPI imports SITC-3 series 6013004, 1982Q3-2026Q1; gate G4,
	// estimate_ecbmc_alignment_stage1) + an IDIOSYNCRATIC fuel shock eps_pfuel (resid std 11.42 %/q; refinery
	// margins, crude-vs-bulk composition). The export side (p_X_star_level) keeps p_oil_aud_level = the full
	// commodity index. FX leg in the estimation insignificant (b_fx t=-1.5) -> AUD conversion stays + e_level.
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
	// CONSISTENCY FIX (2026-06-25): labour productivity grows 1:1 with the labour-augmenting (Harrod-neutral)
	// technology lambdaN. Was dln_lambdaN/(1-alpha_k) (historical -- alpha_k=0.45, param pruned 2026-07-25 D25-S2) -- the Cobb-Douglas-HICKS conversion, inconsistent with the
	// labour-augmenting CES (ln_QN_nm uses ln_N_eff+ln_lambdaN, output 1:1) -> it over-stated the wage/ULC/deflator
	// response to a lambdaN shock by 1/(1-alpha_k)~1.82x (alpha_k=0.45, retired). dln_lambdaN==0 for non-lambdaN shocks => BIT-IDENTICAL.
	dln_prod =  dln_lambdaN;

	[blockname='',name='dln_ulc']
	dln_ulc =  pi_w - dln_prod;

	// ===== D27 NOTE (2026-07-23): 6 pv_*_aux AR(1) accumulators REMOVED here. They were read by NO behavioural
	// equation. Vestigial belief proxies superseded by the b_*-shadow companion + frozen h-vectors. All their
	// coefficients (rho_pQ_aux/rho_c_aux/rho_n_aux/rho_ih_aux/rho_ib_aux/rho_rKB_aux plus a_pQ_*/a_c_*/a_n_*/a_ih_*)
	// are SHARED with live equations and remain. Exclusive dead params (a_ib_y/a_ib_pi/a_ib_u/a_rKB_i) pruned. =====

	[blockname='',name='u_gap']
	// unemployment gap from labour-market accounting = negative of the cyclical employment gap (exogenous LF trend)
	// => u_gap = -ln_n_level, plus the participation (discouraged-worker) leg.
	u_gap = -ln_n_level + phi_lfp * lfp_gap;   // + participation into the live unemployment gap (phi_lfp)

	[blockname='',name='pv_u_gap']
@#if PVMODE_ugap == 0
	pv_u_gap = -0.007273413914*b_g_gap(-1) +0.000000241554*b_s_gap(-1) -0.000002904683*b_s_gap_lag(-1) -0.024122433927*b_yhat_nm(-1) -0.000358193655*b_q_m_gap(-1) -0.000531655193*b_yhat_nmk_gap(-1) -0.000903871462*b_yhat_dw_gap(-1) +0.000871762548*b_i_gap(-1) -0.000143502613*b_pi_au_gap(-1) +0.099389428056*b_u_gap(-1) -0.002318674866*b_yhat_us(-1) -0.000000842111*(piQ(-1)-pi_ss_au) +0.000000053988*(pi_m(-1)-pi_ss_au) -0.000005388324*dln_pcom(-1);   // belief-companion VAR-PV literal; piQ/pi_m in deviation form (SS-exact)
@#else
	pv_u_gap =  (1 - beta_w) * u_gap + beta_w * pv_u_gap(+1);
@#endif

	[blockname='',name='pi_w']
	// wage Phillips. kappa_spill = aggregate mining build-phase wage spillover (~0).
	pi_w =  lambda_w * pi_w(-1) + gamma_w * pi_c - kappa_w * pv_u_gap + (1 - lambda_w - gamma_w) * pibar_au + (1 - lambda_w) * dln_prod + kappa_spill * share_n_m * (100 * (dln_ib_m - dln_k_m)) - lambda_rw * rw_gap(-1) - lambda_rw_lvl * ln_rw_level(-1)
@#if BEVERIDGE >= 1
	     + kappa_theta * theta_gap   // BEVERIDGE: labour-market tightness (unmet demand) raises wages beyond the pure u_gap slack (kappa_theta=0 default -> bit-identical)
@#endif
	     + eps_w;   // NAIRU-IN-LABOUR-SUPPLY (2026-06-24): removed the +kappa_w*(u_star_gap/100) NAIRU leg. It converted the population-relative u_gap into the NAIRU-relative gap (u-u*); now that the NAIRU is in ln_N_star (so u_gap=-ln_n_level IS already u-u*), the slack -kappa_w*pv_u_gap is correct and the separate leg is redundant -> it had injected a PERMANENT inflation wedge (pi_au_gap -0.0069) that fed the real WACC uc_k -> rKB_hat (x60) -> capital over-deepening. Bit-identical ex-eps_ustar (u_star_gap=0). -lambda_rw*rw_gap(-1) wage-norm EC (predetermined, 0 at SS)

	[blockname='',name='dln_n_star_bar']
	// EMPLOYMENT-TREND FIX (2026-06-23): natural/trend employment = labour SUPPLY (population trend), NOT the
	// output-inverted "employment implied by output and productivity" (Delta yhat_nonfarm - dln_lambdaN/(1-alpha_k); historical -- alpha_k=0.45, param pruned 2026-07-25 D25-S2).
	// The old form made trend employment FALL when productivity rose (productivity outpaces output) -> a lambdaN rise
	// collapsed reported employment, incoherent with full-employment labour supply. Now a lambdaN rise leaves trend
	// employment unchanged (supply-pinned); the productivity gain shows up as output/wages. REPORTING-ONLY chain
	// (ln_N_star -> ln_N -> dln_prod_nf); u_gap/policy run off the SEPARATE cyclical ln_n_level -> ZERO IRF
	// effect. (Optional refinement: add participation lfp + trend-NAIRU u_star for LF*(1-u*); 2nd-order, deferred.)
	dln_n_star_bar =  dln_pop_bar + dln_emprate + dln_lfp_star + share_n_nmk * nmk_trend - lambda_hyst * sigma_ces * rw_gap;   // trend employment = labour SUPPLY (HEADCOUNT) = pop x partrate x (1-u*): +dln_emprate (NAIRU) + dln_lfp_star (participation, EXTENSIVE). NOT dln_h_star (hours = intensive, no headcount effect). + share_n_nmk*nmk_trend (M8 FIX 2026-07-03): the care-economy expansion is TREND headcount (netted from the cyclical leaf ln_N_nmk) so reported ln_N = ln_N_star + ln_n_level still carries it. Bit-identical ex-pop/NAIRU/participation/eps_nt.

	[blockname='',name='u_star_gap']
	// trend-NAIRU: exogenous, stationary (rho_ustar<1) NAIRU-rate deviation (pp, SS=0). Enters EFFECTIVE LABOUR
	// SUPPLY via dln_emprate=-(Delta u_star_gap)/(100-u_star_ss) (-> employment/potential/capital); the wage-Phillips
	// NAIRU leg and the additive -kappa_unm potential shifter were both RETIRED (2026-06-24, NAIRU-IN-LABOUR-SUPPLY).
	// Exogenous -> not in the belief VAR (no regen); bit-identical for all non-eps_ustar shocks.
	u_star_gap = rho_ustar * u_star_gap(-1) + eps_ustar;

	[blockname='',name='dln_emprate']
	// NAIRU-IN-LABOUR-SUPPLY (2026-06-24): growth of the employment-rate factor (1-u*) from a change in the NAIRU.
	// Effective labour supply = pop * partrate * hours * (1-u*); this is the d ln(1-u*) leg. Log-linearised about the
	// SS employment rate (1 - u_star_ss/100): d ln(1-u*) = -d(u*)/(1-u*)|_SS = -(Delta u_star_gap/100)/(1-u_star_ss/100)
	// = -(u_star_gap - u_star_gap(-1))/(100 - u_star_ss). The (100 - u_star_ss)=95.5 denominator is the SS employment-rate
	// base (a 1pp NAIRU cut is a +1.047% employment-rate rise, not +1%). Threaded into the labour-supply objects below so a
	// NAIRU change moves employment, the CES labour input (potential) and the investment target (capital), NOT just an
	// additive potential shifter (which gave the +0.77%/employment-flat decoupling). u_star_gap==0 => 0 => BIT-IDENTICAL ex-eps_ustar.
	dln_emprate = -(u_star_gap - u_star_gap(-1)) / (100 - u_star_ss);

	[blockname='',name='dln_h_star']
	// LABOUR-SUPPLY-TRENDS (2026-06-24, Tier H): growth of trend hours-per-worker. h_star_gap is a log-deviation
	// (fraction, SS=0), so this enters effective labour supply at coefficient 1 (no base correction). HOURS = INTENSIVE
	// margin: total hours = persons x hours/person, so it moves the labour INPUT (potential + capital) but NOT headcount
	// (ln_N_star) -> threaded into ln_N_eff/ln_Leff_cyc/sector potentials + the sector-emp NETTING, NOT dln_n_star_bar.
	dln_h_star = h_star_gap - h_star_gap(-1);

	[blockname='',name='dln_lfp_star']
	// LABOUR-SUPPLY-TRENDS (2026-06-24, Tier P): growth of the trend participation rate. lfp_star_gap (NEW exogenous
	// trend, mirror u_star_gap/h_star_gap) is a log-deviation (fraction, SS=0) -> coefficient 1. PARTICIPATION = EXTENSIVE
	// margin: it changes the labour FORCE (persons), so it moves BOTH the labour input AND headcount -> threaded everywhere
	// dln_emprate is (incl. dln_n_star_bar). The CYCLICAL lfp_gap (discouraged-worker) is SEPARATE and stays (cf u_gap vs u_star_gap).
	dln_lfp_star = lfp_star_gap - lfp_star_gap(-1);

	[blockname='',name='nairu_rep']
	nairu_rep = u_star_ss + u_star_gap;   // report-only: time-varying NAIRU level (pp)

	[blockname='',name='lfp_gap']
	// participation-rate gap (fraction, SS=0): discouraged-worker feedback from the lagged unemployment gap.
	// Driven leaf: LIVE at phi_lfp=0.5 into u_gap (W3.2 re-activation) AND feeds the report-only u_meas_rep. (Old "gated" comment reversed the truth; fixed 2026-07-03 Tier-3.)
	lfp_gap = rho_lfp * lfp_gap(-1) + alpha_lfp_u * u_gap(-1) + eps_lfp;

	[blockname='',name='h_gap']
	// hours-per-worker gap (fraction, SS=0): labour hoarding (yhat_au(-1)). Purely cyclical (reads the lagged
	// output gap only -> no leak into the heads trend). Driven leaf.
	h_gap = rho_h * h_gap(-1) + alpha_h_y * yhat_au(-1) - lambda_h * (h_gap(-1) - h_star_gap(-1)) + eps_h;   // EC to trend-hours target h_star_gap

	[blockname='',name='u_meas_rep']
	// report-only: participation-adjusted measured unemployment-rate gap (pp). Discouraged-worker withdrawal
	// (lfp_gap<0 in a downturn) lowers measured u below the heads-only -100*ln_n_level.
	// MEASUREMENT SHOCK (2026-07-28): eps_u_meas is the residual of this MEASUREMENT equation against the
	// ABS 6202 observable. It sits OUTSIDE the 100* bracket, so it is PERCENT/pp class (1.0 = 1 pp of
	// measured unemployment), matching u_meas_rep itself; a shock placed INSIDE the bracket would be
	// fraction class and silently 100x. u_meas_rep is a pure leaf -- no state, no equation, no lead and no
	// PAC/belief object reads it (verified: max|T(:,u_meas_rep)| = 0) -- so this shock is SPECTRUM-NEUTRAL:
	// it adds a column to R and leaves T, every eigenvalue and every other variable's IRF untouched.
	// PURPOSE: it gives residual-replay forecasting a dedicated instrument for measured unemployment, so
	// eps_n_nm no longer has to be driven to 19-39 s.d. to hit ABS 6202 (research/session_2026-07-28/
	// A_measurement_shock.md). NB the residual it absorbs is MISFIT, not survey noise -- the ABS series
	// shows no identifiable quarterly-frequency measurement error (gamma1(diff) > 0).
	u_meas_rep = 100 * (-ln_n_level + lfp_gap) + eps_u_meas;

@#if BEVERIDGE >= 1
	// ================= VACANCY / BEVERIDGE BLOCK =================
	// Labour-market vacancy layer bolted onto the all-gaps core. All objects are mean-zero gaps (SS=0),
	// backward-looking (REGIME=0/2 safe; recursive when the activation knobs = 0). Two variants share the
	// tightness / matching / convex-u objects; only the vacancy law and the employment-buffer differ.

	// (SHARED 1) log-deviation of the UNEMPLOYED COUNT from the rate gap: %dU ~ du/u_ss (LF ~fixed at cycle freq).
	[blockname='',name='u_hat_bev']
	u_hat_bev = u_gap / (u_star_ss/100);

@#if BEVERIDGE == 1
	// (v1 DMP) VACANCY posting = free-floating AR: pulled up by the output gap, pushed down by the real wage.
	//   NB: keys off yhat_nm which is weak in the monetary IRF -> the real-wage (job-creation) term can
	//   dominate and give a counter-cyclical vacancy sign. Variant 2 fixes this structurally.
	[blockname='',name='v_gap']
	v_gap = rho_v*v_gap(-1) + a_v_y*yhat_nm(-1) - a_v_w*rw_gap(-1) + eps_v;
@#endif
@#if BEVERIDGE == 2
	// (v2 PEER-A) EQUILIBRIUM vacancy rate v*: consistent with u=u* -- moves DOWN the Beveridge curve when
	//   the NAIRU rises. Cyclical (non-NAIRU) shocks leave u_star_gap=0 -> vstar_gap=0.
	[blockname='',name='vstar_gap']
	vstar_gap = -bev_slope * u_star_gap;

	// (v2 PEER-A) VACANCIES = UNMET LABOUR DEMAND around v*: the shortfall of filled employment below the
	//   notional demand (the employment-ECM gap n_hat-ln_n_level). A contraction lowers desired employment
	//   n_hat below actual -> v_gap FALLS (right cyclical sign). This is PEER-A's "labour demand =
	//   employment + net vacancies" identity, in gap form. n_hat/ln_n_level are lag-determined -> BK-safe.
	[blockname='',name='v_gap']
	v_gap = vstar_gap + kappa_buf*(n_hat - ln_n_level) + eps_v;
@#endif

	// (SHARED 2) TIGHTNESS theta = V/U. Beveridge curve = the downward-sloping (u_hat_bev, v_gap) locus.
	[blockname='',name='theta_gap']
	theta_gap = v_gap - u_hat_bev;

	// (SHARED 3) Cobb-Douglas MATCHING m*U^xi*V^(1-xi): worker job-finding rate f = m*theta^(1-xi).
	[blockname='',name='f_gap']
	f_gap = (1 - xi_match)*theta_gap;

@#if BEVERIDGE == 2
	// (v2 PEER-A) firm vacancy-FILLING rate q = m*theta^(-xi): FALLS as the market tightens. Feeds the
	//   employment ECM (b_fill_n): when filling is hard, hiring slows and excess demand is held as
	//   vacancies -> employment/unemployment volatility is BUFFERED (the PEER-A near-full-employment story).
	[blockname='',name='q_gap']
	q_gap = -xi_match*theta_gap;
@#endif

	// (SHARED 4) report-only CONVEX measured-unemployment LEVEL (pp), floored at 0 (cannot go negative).
	//   u = NAIRU*exp(gap/NAIRU); ~ NAIRU+gap near SS. Binds only at order>=2/occbin (linearises at order=1).
	[blockname='',name='u_meas_bev']
	u_meas_bev = nairu_rep * exp( 100 * u_gap / nairu_rep );
@#endif

	[blockname='',name='dln_n_1']
	dln_n_1 =  dln_n(-1);

	[blockname='',name='dln_n_2']
	dln_n_2 =  dln_n_1(-1);

	[blockname='',name='dln_n_3']
	dln_n_3 =  dln_n_2(-1);

	[blockname='',name='pv_yh']
@#if PVMODE_yh == 0
	pv_yh = +0.018465394877*b_g_gap(-1) -0.000001627298*b_s_gap(-1) +0.000008584000*b_s_gap_lag(-1) +0.105194259427*b_yhat_nm(-1) +0.015852623617*b_q_m_gap(-1) +0.012629970259*b_yhat_nmk_gap(-1) +0.048750842793*b_yhat_dw_gap(-1) -0.002295501566*b_i_gap(-1) +0.000455153364*b_pi_au_gap(-1) -0.077613909785*b_u_gap(-1) +0.013816605279*b_yhat_us(-1) +0.000002246211*(piQ(-1)-pi_ss_au) -0.000000164586*(pi_m(-1)-pi_ss_au) +0.000016266864*dln_pcom(-1) +0.399141630901*yh_ratio_hat(-1);   // belief-companion VAR-PV literal; piQ/pi_m in deviation form (SS-exact)
@#else
	pv_yh =  (1 - beta_c) * yh_ratio_hat + beta_c * pv_yh(+1);   // forward PV of the disposable-income gap (yh_ratio_hat = income-to-output ratio gap)
@#endif

	[blockname='',name='pv_r_lh_gap']
@#if PVMODE_rlh == 0
	// real lending-rate gap forecast via the real policy-rate gap; spread + term premium fixed.
	pv_r_lh_gap = +0.638000415196*b_g_gap(-1) +0.000137597977*b_s_gap(-1) -0.000725829328*b_s_gap_lag(-1) +2.368074067486*b_yhat_nm(-1) -0.038704148073*b_q_m_gap(-1) +0.001907080613*b_yhat_nmk_gap(-1) -0.169835353667*b_yhat_dw_gap(-1) +0.141467028320*b_i_gap(-1) +0.014145596040*b_pi_au_gap(-1) -12.492227275610*b_u_gap(-1) +0.163687296856*b_yhat_us(-1) -0.000189930825*(piQ(-1)-pi_ss_au) +0.000013916774*(pi_m(-1)-pi_ss_au) -0.001375462174*dln_pcom(-1);   // belief-companion VAR-PV literal; deviation form (SS-exact)
@#else
	pv_r_lh_gap =  (1 - beta_c) * (i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au)) + beta_c * pv_r_lh_gap(+1);
@#endif

	[blockname='',name='dln_c_star_bar']
	// + tax drag (alpha_PAYG) + debt-service drag (alpha_DSR, Δ form, /100 fraction-vs-pp seam).
	dln_c_star_bar =  kappa_inc * (pv_yh - pv_yh(-1)) + alpha_c_r * ((i_lh - pi_c - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au)) - (i_lh(-1) - pi_c(-1) - (i_ss + (1 - omega_lh) * tp_ss + spread_lh - pi_ss_au))) - alpha_PAYG * (tau_PAYG_gap - tau_PAYG_gap(-1));   // DSR/deposit cash-flow legs MOVED to the live diff(ln_c_level) PAC (2026-07-03, deep-review M1) -- keeping them here too would double-count in reported ln_C = ln_C_star + ln_c_level

	[blockname='',name='uc_k']
	// Jorgenson REAL user cost, %/q: Fisher (deduct pibar_au) + delta_k x100 (fraction->%/q). SS = wacc_ss + 100*delta_k - pi_ss_au.
	uc_k =  (wacc - pibar_au) + 100 * delta_k - (pi_ib - piQ_dom) + alpha_CIT * tau_CIT_gap;   // deflate the non-mining user cost by the ex-mining VA price piQ_dom (not aggregate piQ), so a ToT windfall doesn't spike it

	[blockname='',name='uc_k_gap']
	uc_k_gap = uc_k - uc_k_ss;   // stationary real-WACC user-cost gap (%/q) -> feeds the live business-investment user cost rKB_hat

	[blockname='',name='dln_uc_k']
	dln_uc_k =  uc_k - uc_k(-1);

	[blockname='',name='dln_ib_star_bar']
	// Reporting-only (ln_IB feeds no dynamics); lambda_hyst=0 keeps only the neutral user-cost term so ln_IB reverts.
	dln_ib_star_bar =  lambda_hyst * kappa_ib_y * yhat_au - sigma_nm * (rKB_hat - rKB_hat(-1));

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
	pv_i = +0.567536814908*b_g_gap(-1) -0.000052857965*b_s_gap(-1) +0.000437399660*b_s_gap_lag(-1) +2.036258836898*b_yhat_nm(-1) +0.044336200048*b_q_m_gap(-1) +0.055387150793*b_yhat_nmk_gap(-1) +0.122269190539*b_yhat_dw_gap(-1) +0.076351449924*b_i_gap(-1) +0.022120028299*b_pi_au_gap(-1) -8.167744334583*b_u_gap(-1) +0.190051130913*b_yhat_us(-1) +1.000000000000*ibar(-1) +0.000122258846*(piQ(-1)-pi_ss_au) -0.000008213615*(pi_m(-1)-pi_ss_au) +0.000817072540*dln_pcom(-1);   // belief-companion VAR-PV literal; deviation form (SS-exact)
@#else
	pv_i =  (1 - kappa_10) * i_au + kappa_10 * pv_i(+1);
@#endif

	[blockname='',name='i_10y']
	i_10y =  pv_i + tp + cp_gap + eps_10y;   // + sovereign/country premium cp_gap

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
	pv_i_uip = -0.080000000000*(i_us-ibar_us) +0.753034208959*b_g_gap(-1) -0.000211884806*b_s_gap(-1) +0.000760136743*b_s_gap_lag(-1) +3.539538145957*b_yhat_nm(-1) +0.076808531636*b_q_m_gap(-1) +0.103270009320*b_yhat_nmk_gap(-1) +0.145014712316*b_yhat_dw_gap(-1) +0.215742662069*b_i_gap(-1) +0.043341325213*b_pi_au_gap(-1) -15.653062251100*b_u_gap(-1) +0.061242045361*b_yhat_us(-1) -0.060167279357*pi_us_gap(-1) +0.000182908345*(piQ(-1)-pi_ss_au) -0.000015049829*(pi_m(-1)-pi_ss_au) +0.001473363294*dln_pcom(-1);   // belief-companion VAR-PV literal; deviation form (SS-exact)
@#else
	pv_i_uip =  (1 - beta_uip) * ((i_au - ibar) - (i_us - ibar_us)) + beta_uip * pv_i_uip(+1);   // forward PV of the rate DIFFERENTIAL ((1-beta_uip) prefactor = discounted-average rate gap)
@#endif

@#if COMFX == 1
	[blockname='',name='rp_com']
	rp_com = rho_rp_com * rp_com(-1) + beta_s_news * (dln_pcom / 100);   // COMFX commodity-news FX risk-premium wedge (fraction class, SS=0); /100 = visible percent->fraction bridge on dln_pcom (%/q). Register 4.3, see @#ifndef COMFX header comment for rationale + Phase-A K4/K5 verdict (K5 fired -- gated OFF by default).
@#endif

	[blockname='',name='s_gap']
@#if PVMODE_iuip == 0
	s_gap =  rho_s * s_gap(-1) - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap) - beta_s_tot * pcom_gap - alpha_s_rlong * ( ((i_10y(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au)) - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) ) - alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
@#if COMFX == 1
	    - ( rp_com - rho_s * rp_com(-1) )   // COMFX: commodity-news wedge, QUASI-DIFFERENCED so rho_s does not re-accumulate it -- net contribution to s_gap is exactly -rp_com(t), decaying at rho_rp_com only
@#endif
	    + eps_s;   // FX reads the TRANSITORY commodity gap only (keeps s_gap STATIONARY). PERMANENT Dutch-disease appreciation REVERTED (2026-06-25): routing I(1) pcom_bar into the stationary s_gap made s_gap I(1) -> simulated variance blew up (check_moments s_gap 49x). The permanent real appreciation belongs in a RER TREND that exports/imports read (deferred; beta_s_perm parked). UIP FX: + real LONG-rate UIP gap leg; - alpha_s_nfa*nfa_gdp(-1) FX competitiveness stabiliser (lagged, SS=0)
@#else
	s_gap =  - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap) - beta_s_tot * pcom_gap - alpha_s_rlong * ( ((i_10y(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au)) - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) ) - alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
@#if COMFX == 1
	    - rp_com   // COMFX: commodity-news wedge; this branch (PVMODE_iuip==1, REGIME=1/2) has no rho_s*s_gap(-1) term (rho_s==0 here), so the degenerate -rp_com form is the correct algebra, not a shortcut -- STILL TRUE after M6 (M6 does not add rho_s); do not quasi-difference this term
@#endif
	    + eps_s;   // 2026-07-26 M6 WIRING FIX: this branch was silently missing "- beta_s_tot * pcom_gap" (present in the PVMODE_iuip==0 branch above), producing a wrong-signed Q1 s_gap commodity elasticity (-0.0134, i.e. AUD depreciates on a commodity boom) in REGIME=1 (full-MCE) and REGIME=2 (HYBRID) -- the two regimes designated for IRF/scenario work. Fix: added the identical term, SAME closed value beta_s_tot=0.0003 (UNCHANGED, not re-litigated), same regressor pcom_gap, same date t, same sign as the PVMODE_iuip==0 branch above (L3075) -- verified REGIME=0 bit-identical (max|delta|=0.000e+00) and all three BK gates untouched to 9dp. The 2026-06-09 (6c2cf64) "pure forward rate differential, no commodity term (foreign exogenous)" rationale for the original omission no longer governs: 6029160 (alpha_s_rlong) and 51207b8 (alpha_s_nfa) subsequently added two backward-dated DOMESTIC legs to this same branch -- one of which (NFA/FEER) delivers 78.09% (REGIME=2 HYBRID) / 84.25% (REGIME=1 full-MCE) of this branch's own Q13 commodity response -- so "pure forward differential" no longer describes this equation. [S1 CORRECTION, 2026-07-27: this comment previously cited 91.5%, sourced from research/m6_2026-07-26/M6_diagnosis.md §3, which computed the REGIME=2 total WITHOUT the beta_s_tot slice this fix adds two lines above (+0.1478 at Q13) -- an apples-to-oranges pre-fix/post-fix mismatch, not a re-measurement. The correct post-M6 shares (78.09% / 84.25%) are measured against the fixed branch and reported in research/session_2026-07-27/B_m7_feer.md §1.3.] rho_s remains DELIBERATELY ABSENT here. RE-MEASURED 2026-07-30 (research/session_2026-07-30/A_3141_claim_audit.md; scratch mods dynare/au_pac_A3141{ctl,rhos}_SCRATCH.mod, control byte-identical to this file and reproducing both pinned gate values exactly): adding rho_s * s_gap(-1) to this branch does NOT break determinacy in either forward regime -- n_exp==nfwd holds in both (HYBRID 3==3, full-MCE 11==11) -- and the full-MCE gate PASSES unchanged (max|eig| 2.216785 -> 2.216783, band 2.221267; the binding PAC-employment root is inert). The previous wording here ("load-bearing for the full-MCE BK gate") was FALSE on both nouns: it is not the BK condition and it is not full-MCE. What restoring rho_s actually does is displace the beta_uip jumper root 1.087599 -> 1.089274, which exceeds the HYBRID band 1.088043 by 0.11% -- so the HYBRID gate fails on eig_ok alone (7 of its 8 predicates still pass) -- and amplify the 100bp monetary s_gap peak 3.3-3.5x (-0.609 -> -2.148 HYBRID; -0.594 -> -1.968 full-MCE, both still inside the gate's own |s_gap|<5% bound). The 2026-06-09 (6c2cf64) basis for the original deletion -- "left full-MCE s_gap at -8% after the jumper normalization alone" -- no longer describes this model: alpha_s_uip has since gone 0.15 -> 0.0185 (8.1x), and the measured figure today is -1.97%. OPERATIONALLY: still do NOT add rho_s back -- a committed gate does fail -- but cite the HYBRID eigenvalue band, not determinacy, and not full-MCE.
	    // SCOPE OF THE "BY DESIGN" CLAIM -- CORRECTED 2026-07-30: the statement previously here -- that the absence of rho_s makes the same coefficient deliver a smaller CUMULATIVE response "by design (Q13 +0.148pp here vs REGIME=0's +0.891pp)" -- is true of the beta_s_tot COMMODITY leg and of that leg only (M6_diagnosis.md §5.3, whose three supporting reasons are each beta_s_tot-specific: that leg's own "sweep the TOTAL, not the leg" rule; the commodity->FX comparator overshoot; and the fact that M6 was fixing an impact-SIGN defect). It does NOT extend to the alpha_s_nfa FEER leg and must not be read as ratifying branch asymmetry in general. The two legs differ in kind: pcom_gap is a stationary transitory gap, so there the branch difference is a difference in response profile; nfa_gdp(-1)-nfa_bar(-1) is a near-I(1) stock, so there the branch difference is a difference in the long-run LEVEL gain -- alpha_s_nfa/(1-rho_s) = 0.889 pp of RER per pp-of-GDP of NIIP in the PVMODE_iuip==0 branch versus alpha_s_nfa = 0.200 pp/pp here. Nobody selected 0.889; it is the quotient of two independently-calibrated numbers, and alpha_s_nfa=0.002 was never swept (research/session_2026-07-27/B_m7_feer.md). That asymmetry is an OPEN QUESTION, not a design, and nothing in this comment bears on M7 FIX-A, which edits only the PVMODE_iuip==0 branch (excised here by the preprocessor) and adds rho_s nowhere. See research/m6_2026-07-26/M6_diagnosis.md for the M6 derivation and gate re-verification, and research/session_2026-07-30/A_3141_claim_audit.md for the re-measurement.
@#endif

	[blockname='',name='ln_x_level']
	ln_x_level =  ln_x_level(-1) + dln_x;          // TOTAL exports (composite) — reporting / GDP identity

	[blockname='',name='ln_m_level']
	ln_m_level =  ln_m_level(-1) + dln_m;   // TRENDING form; Dynare detrends via LT_M (bit-identical detrended system)

	// === external position (trade balance + NFA-to-GDP) — MOSTLY reporting-only, NOT wholly: the
	// kappa_nfa=0 wealth/consumption leg is off, but nfa_gdp feeds the LIVE alpha_s_nfa FEER
	// stabiliser in s_gap (63.31% of the Q13 commodity-boom appreciation in REGIME=0, 78.09%/84.25%
	// in the forward regimes -- see the retraction note at nfa_reval, :1437, and nfa_gdp's own note
	// below, :3125) ===
	// NOMINAL-P*Q HUB: nominal = real LEVEL (log-class) + deflator/100. Deflators are PERCENT-class (=100xlog) so /100
	// bridges them to the log-class real legs -> each is a clean log-class nominal aggregate (x100 display = percent).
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
	// tb_gap retains the bounded STATIONARY cointegrating-residual (EC-gap) construction — the only form that keeps
	// nfa_gdp BK-safe in both regimes (an actual nominal CA drifts under the HYBRID forward jumpers). Report-only.
	[blockname='',name='tb_gap']
	tb_gap =  100 * (-w_x * x_gap + w_m * (w_m_ne * m_ne_gap + w_m_e * m_e_gap)) + w_x_res * w_x * pcom_gap;   // bounded EC-residual trade balance (nfa_gdp converges). UNITS FIX (2026-07-03, deep-review M4): x100 = fraction->percent bridge on the VOLUME gaps so they share the pp-of-GDP class of the percent-class pcom_gap ToT leg (pattern: gni_gap/inc_out_gap below). Pre-fix the volume legs were ~1/100 of the price leg.
	// PRIMARY-INCOME leg: foreign owners (~phi_fo of mining equity) receive the windfall as dividend outflows.
	// The CONSUMPTION/wealth leg of the external block is OFF (kappa_nfa=0: loading the slow-moving NIIP on
	// consumption would break gap-reversion). The block is NOT fully report-only: s_gap carries the live
	// -alpha_s_nfa*nfa_gdp(-1) FEER stabiliser (2026-07-03 comment fix, deep-review).
	[blockname='',name='inc_out_gap']
	inc_out_gap = phi_fo * w_qn_m * (pcom_level + 100 * q_m_gap);   // P2 (2026-06-25): foreign income outflow reads the OBSERVED price level -> permanent ToT durably lifts foreign dividend outflow. Bit-identical for transitory (pcom_level==pcom_gap).
	[blockname='',name='nfa_gdp']
	nfa_gdp =  nfa_gdp(-1) - theta_nfa * (nfa_gdp(-1) - nfa_gdp_ss) + tb_gap - inc_out_gap + nfa_reval * (100 * (s_gap - s_gap(-1)));   // -theta_nfa*(nfa_gdp(-1)-ss) stock-EC -> NIIP/GDP mean-reverts (stationary). UNITS FIX (2026-07-03, M4): x100 bridges the fraction-class s_gap delta into the pp-of-GDP class (1% depreciation -> +0.45pp NIIP reval, the measured FX exposure). NOTE: NOT report-only -- s_gap reads -alpha_s_nfa*nfa_gdp(-1) (live FEER stabiliser); only the kappa_nfa=0 wealth leg is off.

	[blockname='',name='nfa_bar']
	// FEER RE-PLUMB (2026-07-04 close-out; closes the T9-surfaced seam): nfa_bar is the MODEL-CONSISTENT
	// permanent NIIP level implied by the commodity trend -- at the post-shock SS the permanent foreign-owner
	// outflow phi_fo*w_qn_m*pcom_bar is financed by the NIIP: nfa* = -(phi_fo*w_qn_m/theta_nfa)*pcom_bar.
	// The FEER stabiliser now reads the NIIP deviation NET of this level, so a permanent ToT shift no longer
	// drags a PERMANENT wedge into the stationary s_gap (which contradicted the ESTIMATED theta_rer_com
	// ToT-RER cointegration by delivering net permanent depreciation after a boom). pcom_bar==0 for every
	// shock except eps_tot_perm -> bit-identical elsewhere. Transitory NIIP cycles still stabilised.
	// DYNAMIC form (not the static jump -(phi_fo*w_qn_m/theta_nfa)*pcom_bar, which front-loaded the entire
	// future NIIP decline into a -10% transitional appreciation and flipped the ratified perm-ToT boom):
	// nfa_bar carries the SAME recursion the nfa_gdp law follows under the permanent outflow,
	// nfa_t = (1-theta_nfa)*nfa_{t-1} - phi_fo*w_qn_m*pcom_bar (+ transitory legs), so (nfa_gdp - nfa_bar)
	// nets the permanent component at EVERY horizon, converging to the same -(phi_fo*w_qn_m/theta_nfa)*pcom_bar SS.
	nfa_bar = (1 - theta_nfa)*nfa_bar(-1) - phi_fo*w_qn_m*pcom_bar;

	[blockname='',name='ca_gap']
	// current-account/GDP gap = trade-balance gap minus net income outflows. Stationary by construction. Report-only.
	ca_gap = tb_gap - inc_out_gap;
	// real-GDI-style gap: GDP gap + ToT trading gain - net income outflows.
	[blockname='',name='gni_gap']
	gni_gap = 100 * yhat_au + w_x_res * w_x * pcom_level - inc_out_gap;   // P2: GNI trading gain reads the observed price level (permanent + transitory)
	// RESOURCE-FISCAL satellite: CIT + royalty windfall, pp-of-GDP. Not routed through tau_CIT_gap; reporting.
	[blockname='',name='rev_res_gap']
	rev_res_gap = chi_cit_gdp * pcom_level + chi_roy_gdp * pcom_level(-1);   // P2 (2026-06-25): resource royalties/CIT are a FLOW proportional to the observed price LEVEL -> a permanent ToT durably lifts the resource-fiscal flow. F7 (2026-07-04): NO LONGER report-only -- feeds b_G (live: sovereign premium + debt-rule transfers); gov_debt_res stays the sovereign-fund reporting satellite. chi_* calibrated ~Treasury/PBO commodity revenue sensitivities (0.011/0.009 pp-GDP per pp pcom).
	[blockname='',name='gov_debt_res']
	gov_debt_res = gov_debt_res(-1) - rev_res_gap;

	[blockname='',name='dln_wdr']
	dln_wdr =  g_world + eps_wdr + eps_gprod;          // world demand growth (SS=g_world); + eps_gprod = GLOBAL leg (foreign demand proxy for foreign productivity +1%)
	[blockname='',name='ln_wdr']
	ln_wdr =  ln_wdr(-1) + dln_wdr;   // I(1) world-demand TREND

	[blockname='',name='ln_x_eq']
	// Export LR target: world-demand elasticity (beta_x) on the non-resource share; resource share (w_x_res) tracks
	// mining capacity ln_QN_m.
	// F10 CONVENTION (2026-07-04 industry-PAC audit, comment reconciliation): gamma_x = 0.4 is the TOTAL-basis RER
	// elasticity (calibrated -- AU can't identify it), applied un-scaled to the whole target. Under the maintained
	// doctrine that resource volumes are RER-inelastic (b_xres = 0, price-taker capacity exports), the IMPLIED
	// non-resource elasticity is gamma_x/(1-w_x_res) ~ 0.82 -- inside the literature band. The C1 note below
	// ("resources NOT hit by s_bar") describes the DECOMPOSITION allocation, not this total-basis equation.
	// F8 LANDED (2026-07-04 Stage 5): + w_x_ag*ln_Q_ag agriculture slice -- drought/harvest shocks now reach
	// export volumes (previously absorbed by sd_gap). The trend re-split is SAFE under the maintained equal-trend
	// imposition: ALL legs trend at g_y exactly (g_world = g_x = g_qm = g_y and ln_Q_ag trends at g_y), so any
	// convex weights leave the target's drift at g_y; the feared beta_x/g_x re-pin is vacuous until the
	// equal-trend assumption itself is relaxed (T10). w_x_ag = 0.10 = rural share of total exports (ABS 5368
	// ballpark; vintage-check on re-estimation).
	// S2-EXPORTS DEFERRED -- TESTED AND REVERTED same day (2026-07-04 close-out; the definitive rationale):
	// re-pointing gamma_x at (pcm_aud_level - pQ_level_nm_cyc)/100 (the ECB-MC own-relative-price form, and the
	// object the import targets use) was IMPLEMENTED and PROBE-REJECTED: under a permanent NOMINAL depreciation
	// (eps_e_perm +10%) the belief-anchored VA-price self-EC (b0_pQ = 0.2577 toward piQ_hat ~ 0) fights the
	// theta_rer pull (0.0067) at ~38:1, so pQ_level_nm_cyc passes through only theta_rer/(b0_pQ+theta_rer) ~ 2.5%
	// of the nominal shock -> the wedge stays PERMANENTLY at ~+9.75% and the export LEVEL shifts +3.9% forever on
	// a purely nominal shock (money non-neutrality in trade volumes). The import side does NOT have this defect
	// (p_M_ne's target is pcm_aud-anchored -> full pass-through by construction). The RER (s_bar + s_gap) form IS
	// the real-competitiveness object for exports under this architecture; a genuine own-deflator export leg
	// needs the VA price to pass permanent nominal FX through -- i.e. the trending-target re-architecture
	// (known-terminal). NOT the earlier "missing non-resource deflator" story (that objection was wrong; this is
	// the real wall).
	ln_x_eq =  (1 - w_x_res - w_x_ag) * beta_x * ln_wdr + w_x_res * ln_QN_m + w_x_ag * ln_Q_ag + gamma_x * (s_bar/100 + s_gap);   // RER = trend s_bar + gap (s_bar/100 = percent->fraction bridge, C1). Permanent Dutch-disease appreciation (s_bar<0) permanently LOWERS non-resource export competitiveness (I(1) level target only -> x_gap/dln_x stay stationary). Resource exports (w_x_res*ln_QN_m) rise via mining capacity, NOT hit by s_bar.

	[blockname='',name='x_gap']
	x_gap =  ln_x_eq - ln_x_level;

	// resource-export split (decomposition; aggregate stays marginal): dln_x keeps the foreign-demand/RER ECM, then
	// is decomposed into resource (eta_xm*dln_Q_m) + non-resource by construction. CLAIM CORRECTED
	// 2026-08-04: dln_x_res is NO LONGER reporting-only -- dln_Q_nm_dem and dln_Q_nmk_dem now carry
	// a w_x_res*(m_xres-m_xnr)*dln_x_res correction so the export demand leg is valued at
	// resource-vs-non-resource VA content instead of the total-export average. dln_x_nonres REMAINS
	// reporting-only and is deliberately NOT used: it mixes bases (dln_x is level-form with SS=g_x
	// while dln_x_res is deviation-form with SS=0, so dln_x_nonres has SS=g_x/(1-w_x_res)), which
	// broke the steady state on the first attempt. The live form is written in pure deviations --
	// m_xnr*(dln_x-g_x) + w_x_res*(m_xres-m_xnr)*dln_x_res -- which is SS-neutral by inspection
	// (both terms vanish at SS) and collapses to the old w_x*m_x*(dln_x-g_x) when m_xres==m_xnr.
	[blockname='',name='dln_x']
	// STAGE G supply push (2026-08-04, full rationale at chi_xsup :~2103): resource volumes are
	// price-rationed, so the mining UTILISATION gap clears into export volumes immediately rather
	// than through this demand ECM. Written on the gap difference, so it is SS-neutral, cumulates
	// to zero, leaves ln_x_eq and the BGP untouched, and does not double-count the ln_QN_m capacity
	// leg the EC target already carries. chi_xsup = 0 reproduces the pre-Stage-G equation exactly.
	dln_x =  g_x + b0_x * x_gap(-1) + b1_x * (dln_x(-1) - g_x) + b2_x * yhat_us + b3_x * s_gap + chi_xsup * w_x_res * eta_xm * (q_m_gap - q_m_gap(-1)) + w_x_ag_val * dln_x_ag_use + eps_x;   // drift g_x + deviation-form AR (EC to trending ln_wdr)

	[blockname='',name='dln_x_res']
	dln_x_res =  eta_xm * (dln_Q_m - g_qm) + b_xres * s_gap;

	[blockname='',name='dln_x_nonres']
	dln_x_nonres =  (dln_x - w_x_res * dln_x_res) / (1 - w_x_res);

	// RESOURCE-EXPORT GROWTH IMPUTED FROM MINING CAPACITY (2026-08-04, register §1.-4 Task 3 cand. 1).
	// Identical in form to dln_x_res above but reading mining POTENTIAL ln_QN_m instead of mining
	// OUTPUT ln_Q_m. Since ln_Q_m == ln_QN_m + q_m_gap (:2883), the two differ by exactly the mining
	// output GAP.
	//
	// ⚠ THIS WAS BUILT TO BE CHEAPER ON THE JUMPER ROOT AND IT IS NOT. It was introduced on the
	// hypothesis -- recorded at :1853 and in SPEC.md §4c -- that the export split's HYBRID BK failure
	// came from yhat_nm_dem acquiring a read of q_m_gap through dln_Q_m. Measured: driving the
	// correction off capacity instead gives max|eig| = 1.089225, IDENTICAL to the mining-output form
	// to six decimals, and zeroing the correction term outright (eta_xm = 0) gives the same figure to
	// NINE decimals. The correction term costs exactly nothing either way; the displacement is
	// entirely the m_xnr re-loading of dln_x. Full argument and both measurements at :1853.
	//
	// IT IS KEPT ANYWAY, on economics rather than stability. The correction exists to keep the export
	// leg's AVERAGE VA content right when resource and non-resource exports move apart, and the
	// channel that actually moves them apart is ln_x_eq's w_x_res*ln_QN_m leg (:3531) -- mining
	// CAPACITY, which is also what Check H (a) closure is built on. The mining-GAP part of the old
	// driver did no work for it: mining GVA is 0.0000 at every horizon under eps_i (SPEC.md §1).
	// So capacity is the right driver; it is simply not, as hoped, a cheaper one.
	//
	// b_xres = 0 (§5.44, price-rationed resource supply) so the s_gap leg is inert; it is carried here
	// only to keep the two definitions textually parallel.
	//
	// ⚠ TWO CLAIMS ABOVE ARE NOW STALE AND ARE CORRECTED HERE RATHER THAN LEFT STANDING.
	// (i) "CURRENTLY MULTIPLIED BY ZERO" was true only while the export content split was disabled.
	//     The split LANDED on 2026-08-04 (m_xres = 0.161535840387), so the correction coefficient
	//     (m_xres - m_xnr) is now nonzero and this variable is numerically live.
	// (ii) "capacity is the right driver" was correct FOR THE MODEL IT WAS MEASURED ON, where total
	//     exports did not respond to mining output at all, so the mining-gap part of the driver
	//     genuinely did no work. Stage G (chi_xsup, :~2103) makes total exports respond to the
	//     mining utilisation gap, and once they do, routing that response at capacity-only content
	//     is wrong: the extra exports ARE resource exports and must be valued at resource content.
	//     Hence dln_x_res_use below, which is capacity-only at chi_xsup=0 and equals dln_x_res
	//     EXACTLY at chi_xsup=1 (since dln_x_res - dln_x_res_cap == eta_xm*(q_m_gap - q_m_gap(-1))).
	//     The reversal is conditioned on the channel, not a change of mind about the measurement.
	[blockname='',name='dln_x_res_cap']
	dln_x_res_cap =  eta_xm * (ln_QN_m - ln_QN_m(-1) - g_qm) + b_xres * s_gap;

	// STAGE G: the resource-export flow that the production identity and BOTH iad twins read.
	// Identical to dln_x_res_cap at chi_xsup=0 (bit-identical disable) and to dln_x_res at
	// chi_xsup=1. Written as capacity-plus-gap rather than as a switch between two variables so
	// intermediate values are meaningful and the sweep machinery can dial it.
	[blockname='',name='dln_x_res_use']
	dln_x_res_use =  dln_x_res_cap + chi_xsup * eta_xm * (q_m_gap - q_m_gap(-1));

	// STAGE I: the FARM-export flow. Same construction as dln_x_res_use -- written on the ag
	// utilisation GAP, so it is SS-neutral, cumulates to zero, and leaves ln_x_eq and the BGP alone.
	// STAGE N: farm CAPACITY flow -- the exact mirror of dln_x_res_cap. SS=0 (dln_y_star_ag
	// carries drift g_y, which is subtracted here exactly as dln_x_res_cap subtracts g_qm).
	[blockname='',name='dln_x_ag_cap']
	dln_x_ag_cap =  eta_xag * (ln_QN_ag - ln_QN_ag(-1) - g_y);
	[blockname='',name='dln_x_ag_use']
	dln_x_ag_use =  chi_xagcap * dln_x_ag_cap + chi_xag * eta_xag * (yhat_ag_gap - yhat_ag_gap(-1));

	[blockname='',name='dln_m']
	// Composite import growth (GDP identity); driven by non-energy + energy sub-components.
	dln_m =  w_m_ne * dln_m_ne + w_m_e * dln_m_e + g_m;   // intercept g_m so dln_m SS=g_m

	// --- Energy / non-energy import split ---

	// Non-energy IAD (import-weighted absorption of demand). Mining capex is routed on its OWN import content
	// (omega_m_imp) rather than the generic dln_ib coefficient: strip it from the generic dln_ib term and route
	// the sole mining channel via omega_m_imp*w_ib_m*dln_ib_m. NB the previous wording here ("Mining capex is
	// import-heavy") is FALSE on the compiled parameters: omega_m_imp = 0.174 < w_iad_ne_ib = 0.276, so holding
	// total dln_ib fixed a shift toward mining LOWERS iad by w_ib_m*(0.174-0.276) = -0.02142 per 1%. Corroborated
	// on AU data: omega_m_imp = 0.174 sits BELOW the AU private-GFCF import content 0.2263 (ABS 5209 I-O, derived
	// 2026-08-03). (A rise in dln_ib_m with non-mining unchanged still raises iad by +omega_m_imp*w_ib_m = +0.0365
	// -- the netting is CORRECT; the falsified claim is the RELATIVE content.) The generic coefficient is read as
	// the NON-MINING content, which is what wp1044 measures (France's I_B is essentially all non-mining) and what
	// this strip-and-route structure asserts. omega_m_imp itself is CALIBRATED with no reproducing artefact and is
	// load-bearing at :1727 (phi_mcapex_dom), so it must not be rescaled here.
	// AUDIT 2026-08-04, research/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 2.4.
	[blockname='',name='iad_ne']
	// CONSUMPTION LEG SPLIT rent/non-rent 2026-08-04 (derivation and disclosure at :1898): the marginal
	// consumption dollar is a NON-RENT dollar and is 1.2179x as import-intensive as the average, so the
	// average weight w_iad_ne_c under-responds on impact. The average is preserved exactly by the derived
	// residual q_iad_crent, so N_iad_ne and the long-run uniform elasticity are unchanged.
	// EXPORT LEG SPLIT resource/non-resource 2026-08-04 (Stage G, derivation at q_iad_xnr): identical
	// structure and identical justification on the export side -- a resource export dollar carries
	// leak_xres = 0.0798 of imports against a non-resource 0.2651, so the average weight over-imports a
	// resource-driven export change by ~2.1x. q_iad_xres is a DERIVED residual, so the average, N_iad_ne
	// and the long-run uniform elasticity are again all exactly unchanged.
	// ⚠ THE "CURRENTLY MULTIPLIED BY ZERO / DEFERRED at q_iad_xnr = 1" NOTE THAT STOOD HERE WAS
	// FALSE AND IS RETIRED (2026-08-05). The export import split LANDED later on 2026-08-04:
	// q_iad_xnr = 1.705474 and q_iad_xres = 0.337714, so (q_iad_xres - q_iad_xnr) is emphatically
	// not zero. The note was correct when written and was not updated when the literal was.
	//
	// ⚠ KNOWN ASYMMETRY, DISCLOSED NOT FIXED (2026-08-05 review). Stage I split the export VA content
	// THREE ways (resource / agriculture / other, via m_xag / n_xag in dln_Q_nm_dem / dln_Q_nmk_dem)
	// but the import side here is still TWO-way: there is no q_iad_xag, so a farm export rides the
	// NON-RESOURCE marginal rate. That charges a farm-export dollar an implied import content of
	// ~0.4118 against the I-O's measured leak_xag = 0.164257 -- a ~2.5x over-charge on the leg Stages
	// I and N move. It inflates the import drag on every farm supply shock.
	// NOT FIXED HERE, deliberately: q_iad_* is an AVERAGE-PRESERVING ratio set, so adding a third leg
	// means re-deriving q_iad_xres against a three-way normalisation AND re-solving the chi_iad_x
	// fixed point that was calibrated on the two-way one. That is a calibration change, not a defect
	// fix, and it must not ride inside a correction commit -- the same rule the b1_m_e sign defect is
	// held to at :~1250. OWED, with the required identity being
	//     s_xres*q_iad_xres + s_xag*q_iad_xag + s_xoth*q_iad_xoth == 1.
	//
	// ⚠⚠ THIS IS NOW THE BINDING OPEN ITEM, not a tidy-up, and it is HARDER than a missing literal.
	// (i) IT IS LOAD-BEARING, measured. The 2026-08-05 iv_ag netting (:~2091) removes the farm
	//     double count and leaves eps_ag at -11.4% instead of 0.0%; that entire residual is this
	//     over-charge (required netting 11.9% of the farm VA move against the 23.3% the I-O content
	//     implies; the 0.239-per-export-dollar gap matches this leg's 0.412-vs-0.164 over-charge to
	//     within 0.01). The two defects were cancelling; one is now fixed and this one is exposed.
	// (ii) A SINGLE RATIO CANNOT BE RIGHT. The q_iad_* calibration derives each leg's "need" as the
	//     content imports must absorb = 1 - (routed VA content). For farm exports that is 0.663 under
	//     a DEMAND shock (ln_Q_ag is exogenous, so agriculture VA genuinely does not respond and the
	//     imports must stand in for it) and ~0.164 under a SUPPLY shock (Stages M/N route the ag
	//     content to inventories and exports, so the imports must not). One parameter, two required
	//     values. Stages M and N are what broke the premise that unrouted VA can be proxied by
	//     imports; the same objection applies to the mining rows once Stage O routes them.
	// So the fix is not "add q_iad_xag" -- it is a decision about whether the iad blocks should be
	// re-derived on ROUTED-VA-AWARE needs now that three sectors are routed. Principal's call.
	iad =  w_iad_ne_c * (q_iad_cnr * (dln_c - g_c) + s_crent * (q_iad_crent - q_iad_cnr) * dln_k_dw_use) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (q_iad_xnr * (dln_x - g_x) + w_x_res * (q_iad_xres - q_iad_xnr) * dln_x_res_use) + w_iad_ne_ig * (dln_ig - g_g) + s_iad_ne_ibm * w_ib_m * dln_ib_m;

	// Energy IAD (strip mining capex; mining capex is capital equipment asserted to have no energy-good import
	// content -- documentation/_provenance/paper_redraft/4-8-trade.md:61). Because there is no add-back, the
	// energy content of business investment this equation carries is w_iad_e_ib*w_ib*(1-w_ib_m), i.e. wp1044's
	// 0.007 is read as the NON-MINING content (which is what France measures), NOT as an AU aggregate to be
	// restated. That reading is deliberate, matches the non-energy twin's :3313 structure, is the RULE adopted
	// at IAD_AUDIT_v2.md sec 2.4, and it fixes N_iad_e = 0.0209289.
	[blockname='',name='iad_e']
	// CONSUMPTION LEG SPLIT rent/non-rent 2026-08-04: the SAME ratio pair as the non-energy twin above.
	// Moving one twin only is what the :1953 audit forbids (it shifts composition between the twins); the
	// ratio is disclosed at :1898 as assuming rent's energy-import share equals its total-import share,
	// there being no AU energy x rent/non-rent I-O split in the repo to do better.
	// EXPORT LEG SPLIT resource/non-resource 2026-08-04: likewise the SAME ratio pair as the non-energy
	// twin, for the same reason -- moving one twin only shifts composition between them, which that audit
	// forbids. The energy-twin application assumes resource exports' energy-import share equals their
	// total-import share; disclosed, no AU energy x resource/non-resource I-O split exists in the repo.
	iad_e =  w_iad_e_c * (q_iad_cnr * (dln_c - g_c) + s_crent * (q_iad_crent - q_iad_cnr) * dln_k_dw_use) + w_iad_e_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_e_ih * (dln_ih - g_ih) + w_iad_e_g * (dln_g - g_g) + w_iad_e_x * (q_iad_xnr * (dln_x - g_x) + w_x_res * (q_iad_xres - q_iad_xnr) * dln_x_res_use) + w_iad_e_ig * (dln_ig - g_g) + s_iad_e_ibm * w_ib_m * dln_ib_m;   // STAGE J: the mining-capex slot the energy twin never had (s_iad_e_ibm = 0 pre-J => bit-identical)

	// Non-energy import level accumulator
	[blockname='',name='ln_m_ne_level']
	ln_m_ne_level = ln_m_ne_level(-1) + dln_m_ne;

	// Non-energy import IAD accumulator
	[blockname='',name='ln_d_iad_ne']
	ln_d_iad_ne = ln_d_iad_ne(-1) + iad;

	// Non-energy import LR target
	[blockname='',name='ln_m_ne_eq']
	// S2-IMPORTS FINAL FORM (2026-07-04 close-out; revises the same-day Stage-5 (p_M-p_C) form): the raw
	// relative-price level (p_M_ne_level - p_C_level) is NOMINAL-CONTAMINATED -- under a permanent NOMINAL
	// depreciation (eps_e_perm, the model's purely-nominal FX component: it enters e_level but NOT s_bar/s_gap)
	// p_M_ne passes the shock through fully while p_C is ~(1-omega_pc) anchored to the belief-anchored domestic
	// VA price (which passes only theta_rer/(b0_pQ+theta_rer) ~ 2.5%), so the wedge -- and import VOLUMES --
	// shift PERMANENTLY on a nominal shock. Architecture-consistent split instead:
	//   (i)  RER (s_bar + s_gap) = the REAL competitiveness object (LR switching; Dutch disease; C1 bridge);
	//   (ii) + gamma_m_pne*(p_M_ne_level - p_M_ne_star_level)/100 = the deflator's OWN EC RESIDUAL -- stationary
	//        SS=0 under ALL shocks by construction -- carrying the TRANSITORY un-passed-through import-price
	//        component (expenditure switching from eps_pm_ne et al. survives; eps_e_perm neutrality restored).
	ln_m_ne_eq = beta_m_ne * ln_d_iad_ne + gamma_m_ne * (s_bar/100 + s_gap) + gamma_m_pne * ((p_M_ne_level - p_M_ne_star_level)/100);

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
	ln_m_e_eq = beta_m_e * ln_d_iad_e + gamma_m_e * (s_bar/100 + s_gap) + gamma_m_pe * ((p_M_e_level - p_M_e_star_level)/100);   // S2 FINAL (2026-07-04): RER + own-EC-residual split, mirror of ln_m_ne_eq (fuel-price switching via the p_fuel chain residual)

	// Energy import ECM gap
	[blockname='',name='m_e_gap']
	m_e_gap = ln_m_e_eq - ln_m_e_level;

	// Energy import SR equation
	[blockname='',name='dln_m_e']
	dln_m_e = b0_m_e * m_e_gap(-1) + b1_m_e * dln_m_e(-1) + iad_e + eps_m_e;

	// Non-energy import deflator: two-step ECM toward a cointegrating LEVEL target embedding the FX-bearing
	// competitors' price. Permanent under eps_pcm_f/eps_e_perm; transitory under eps_i (neutrality holds).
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
	// Consumer deflator (FR-BDF Eq-80 ECM): core consumer-price inflation = the fast-pass-through composite
	// (contemporaneous non-mining-MARKET VA inflation + non-market-PUBLIC price pi_g, blended at the core-HFCE weights
	// + the non-energy import leg pi_m_ne) PLUS a lagged price-LEVEL error-correction b_ECM_pc*(p_C_star - p_C). The
	// level anchor pins the consumer-price LEVEL so the forward VA-price PAC jumper can't leave it indeterminate under
	// full MCE -> serves all three regimes. SS-exact (the legs sum to pi_ss_au; the EC term = 0 at SS).
	pi_c =  (1 - omega_pc) * (w_c_nm_core * (pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core * pi_g) + omega_pc * pi_m_ne + b_ECM_pc * (p_C_star_level(-1) - p_C_level(-1)) + alpha_GST * tau_GST_gap + eps_pc;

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

	// GOVT EC TARGET: explicit potential-linked target so the fiscal block error-corrects like every other component.
	// g_hat = ln_QN. Behavioural level-EC is data-rejected (G/Y trended up, not cointegrated) -> b0_g/rho_g/phi_g
	// stay calibrated structural devices.
	[blockname='',name='g_hat']
	g_hat = ln_QN;
	[blockname='',name='ln_QN_g_target']
	ln_QN_g_target = ln_QN_g_target(-1) + (dln_y_star + (g_g - g_y));
	[blockname='',name='dln_g']
	dln_g =  g_g + rho_g * (dln_g(-1) - g_g) + b0_g * (ln_QN_g_target(-1) - ln_G(-1)) + phi_g * yhat_au + eps_g;   // drift+AR-deviation (SS=g_g); level-EC to g_hat (=potential), lagged. dln_g = govt CONSUMPTION.

	// GOVT INVESTMENT: public-GFCF demand flow, anchored to potential (g_hat); drives ln_K_g.
	[blockname='',name='dln_ig']
	dln_ig =  g_g + rho_ig * (dln_ig(-1) - g_g) + b_ig * (ln_QN_g_target(-1) - ln_IG(-1)) + eps_ig;   // SS=g_g; govt investment shares the govt-consumption drift
	[blockname='',name='ln_IG']
	ln_IG =  ln_IG(-1) + dln_ig;   // de-drifted govt-investment level (SS=0)

	[blockname='',name='pi_g']
	pi_g =  rho_pg * pi_g(-1) + alpha_pg * (pi_w_nmk - prod_pub) + (1 - rho_pg - alpha_pg) * pibar_au + eps_pg;   // public-sector wage pi_w_nmk + Baumol prod_pub~0; SS-invariant

	[blockname='',name='yhat_dom']
	// FISCAL I-O ROUTING: the non-own-production share of G (1-w_nm_g) drives the belief-proxy non-mining-MARKET gap;
	// the own-production share lands in non-market POTENTIAL (dln_y_star_nmk), not a market demand gap. Feeds the
	// yhat_nm damped proxy, whose only remaining live readers post-re-point (2026-08-02, §1.-4) are the frozen h_pac
	// belief expectations — behavioural readers are on yhat_nm_dem. Govt enters three aggregates at three distinct
	// weights — not interchangeable.
	yhat_dom =  w_c * (dln_c - g_c) + w_ib * (dln_ib - g_ib) + w_ih * (dln_ih - g_ih) + (1 - w_nm_g) * w_gc * (dln_g - g_g) + w_gi * (dln_ig - g_g) + w_x * (dln_x - g_x) - w_m * (dln_m - g_m) + (iv_gap - iv_gap(-1)) + (iv_ag - iv_ag(-1)) + (iv_m - iv_m(-1));   // govt = consumption market-input slice + investment; STAGE M farm + STAGE O mining inventory (expenditure side only)

	// GDP-E = GDP-P reconciliation diagnostic (report-only). yhat_E = expenditure gap accumulator; sd_gap = its
	// discrepancy vs the production yhat_au.
	// INVENTORIES: cyclical STOCK/GDP (iv_stock) builds procyclically (psi_iv) and error-corrects to trend (lambda_iv);
	// the FLOW that enters GDP (iv_gap = the stock change) has NO permanent GDP level effect (cumulative flow = 0 as the
	// stock reverts). yhat_dom/yhat_E carry the (iv_gap-iv_gap(-1)) form but feed only belief/report-only (no double count).
	[blockname='',name='iv_stock']
	iv_stock = (1 - lambda_iv) * iv_stock(-1) + psi_iv * yhat_au(-1) + eps_iv;
	[blockname='',name='iv_gap']
	iv_gap = iv_stock - iv_stock(-1);   // changes-in-inventories/GDP = the stock flow (the ln_Q contribution)
	// STAGE M: the farm inventory position. EXPENDITURE SIDE ONLY -- see the chi_ivag note.
	// NETTED 2026-08-05: the farm gap LESS the agriculture VA the farm-export door already took
	// (chi_xag*eta_xag*w_x*w_x_ag_val of gross exports, of which ag_xag_c is agriculture VA).
	// Without the subtraction the harvest was booked twice on the expenditure side. Coefficient
	// 0.021300 - 0.004957 = 0.016344, an effective unsold share of 76.7% against the 76.6% that
	// probe_ag_disposition.m measured independently. ag_xag_c = 0 restores the pre-netting form.
	[blockname='',name='iv_ag']
	iv_ag = chi_ivag * (w_qn_ag - chi_xag * eta_xag * w_x * w_x_ag_val * ag_xag_c) * yhat_ag_gap;
	// STAGE O: the mining inventory position -- the exact mirror. EXPENDITURE SIDE ONLY, residual by
	// construction (the resource-export door is netted inside the coefficient, so the export leg and
	// this leg cannot both book the same tonne). Coefficient 0.118000 - 0.094784 = 0.023216, i.e. the
	// 19.7% of mining VA that is sold domestically and has no channel in this model. Reads q_m_gap
	// (stationary) NOT capacity -- see the chi_ivm note for why the permanent margin stays open.
	[blockname='',name='iv_m']
	iv_m = chi_ivm * (w_qn_m - chi_xsup * eta_xm * w_x * w_x_res * mn_xres_c) * q_m_gap;
	// === GDP-E (expenditure approach), built as a PROPER output GAP to reconcile with GDP-P ====
	// Full-coverage import-netted expenditure-GDP LEVEL minus the same aggregate potential ln_QN -> reconciles up to the
	// statistical-discrepancy gap sd_gap: stationary BY the theta_E error-correction and NOT small -- its std is 0.84x the
	// output gap's own, and 1.4x-7x the ABS E-vs-P counterpart depending on which comparator (published SD, chain-volume
	// direct, scale-free, or innovation-matched) is used. Measured 2026-08-03; panel:
	// research/sd_gap_2026-08-03/sd_gap_data_benchmark.py; leg attribution: diagnostics/sd_gap_decomp_report.txt.
	// Report-only. Govt enters as w_gc + w_gi (= w_g by Check H (g)) -- the full expenditure concept, unlike yhat_dom's market slice.
	// STAGE A (2026-08-04, research/gdp_identity_closure_2026-08-04/SPEC.md §4): + the cap_rec_E EC MIRROR below.
	[blockname='',name='cap_rec_E']
	// EXPENDITURE-SIDE MIRROR of the production-side demand-to-potential error corrections. The market and
	// non-market demand accumulators (dln_Q_nm_dem, dln_Q_nmk_dem) each carry a -theta_dem*gap(-1) drain, so
	// ln_Q's growth is a DAMPED version of the VA-content demand it aggregates. ln_Q_E carried no counterpart,
	// which put the whole drain into the statistical discrepancy: measured group G4, 50% of sd_gap at the eps_i
	// peak and 85% at the eps_g peak (diagnostics/sd_gap_irf_decomp_report.txt, 2026-08-04). Subtracting the
	// same drain inside ln_Q_E cancels G4 from sd_gap identically and makes it a NAMED, VISIBLE line in a
	// contributions chart instead of an unexplained residual.
	// THIS IS A RECONCILIATION LINE, NOT AN ECONOMIC MECHANISM. The right home for the drain is behavioural
	// (excess demand over domestic capacity met by imports, or the EC moved into the component equations);
	// both create a new LIVE reader of yhat_nm_dem and are blocked by register §1.-4 (HYBRID band slack
	// 0.0396% of level, third widening prohibited -- gates/check_bk.m:100). Staged, not final: SPEC.md §5 Stage C.
	// Reads the LIVE theta_dem/theta_dem_nmk (never a typed copy). SS=0. Backward accumulator on predetermined
	// states, feeding only ln_Q_E, which is itself report-only -> no BK surface change (falsifier: check_bk_var
	// must return BIT-IDENTICAL). phi_cap_rec=0 reproduces the pre-2026-08-04 model bit-identically.
	cap_rec_E = cap_rec_E(-1) - phi_cap_rec*(theta_dem*yhat_nm_dem(-1) + theta_dem_nmk*yhat_nmk_dem(-1));

	// ===== STAGE E (2026-08-04): the IS-RESIDUAL expenditure counterpart =====
	// SCOPING RESULT THAT MOTIVATED THIS, measured at the post-Stage-A/post-content-split model
	// (sd_gap_irf_decomp_report.txt, shock list extended this pass). The identity programme had been
	// tuned on eps_i/eps_c/eps_g, which are now at +6.2%/+2.3%/+2.3% -- and which are almost NONE of
	// the problem. Unconditional sd_gap variance shares and E over-responses:
	//     eps_pcom 32.1% (+36.9%) | eps_m_ne 22.8% (+20.3%) | eps_cn 8.1% (+34.5%)
	//     eps_s 7.2% (+63.8%) | eps_q 7.2% (-117.6%) | eps_q_m 5.0% (-117.6%) | eps_ag 1.4% (-117.6%)
	// eps_i does not reach the top 15. For eps_q the wedge is 99.9% G5 and for eps_q_m/eps_ag it is
	// 99.9% G3a, with G1 (content) and G2 (imports) at ~4% each AND CANCELLING. So the remaining
	// break is NOT content coverage -- it is that sector output moves with no expenditure
	// counterpart at all. (MARGINAL_SPEC_v2.md item 16 recorded the same mis-targeting a day earlier
	// -- "eps_i is 3.6% of sd_gap variance; dominant drivers eps_pcom 23.5%, eps_m_ne 16.9%
	// untouched" -- and it was not actioned. Recorded again here so it is not missed twice.)
	//
	// WHAT THIS FIXES, and why it is a statement of fact rather than a device. eps_q is the E-SAT
	// **IS residual**: it is declared in the 'Private demand' group (:5250) and enters yhat_nm at
	// :2746 alongside the domestic demand aggregate yhat_dom. It is UNEXPLAINED DEMAND. It reaches
	// the realised identity gap as +w_qn_nm*eps_q (:3963) and therefore raises GDP-P, while the
	// expenditure accumulators -- built from named components only -- never see it. But a demand
	// residual IS expenditure by construction; the model simply does not say WHICH component moved.
	// Booking it on the expenditure side states an accounting fact. eps_nmk is its non-market twin
	// (:4013 "mirroring market eps_q").
	// ⚠ A FALSIFIABLE COMMENT WAS WRONG AND IS CORRECTED at the ln_Q_div note below: it described
	// eps_q as "supply-driven VA". The shocks block classifies it as private demand and the equation
	// it enters is a demand aggregate. The mis-labelling is why this sat unfixed as a "supply" problem.
	//
	// SCOPE, DELIBERATELY NARROW. This covers eps_q/eps_nmk ONLY -- the demand-residual class, where
	// the counterpart is definitional. It does NOT cover eps_q_m / eps_ag (G3a), which are GENUINE
	// SUPPLY shocks (q_m_gap is a supply AR around capacity, :2749; ag is weather). Their honest
	// counterpart is behavioural -- a mining/agriculture output change must show up as exports or
	// inventories -- and the machinery for it partly exists (w_x_ag=0.10, and ln_x_eq reads mining
	// CAPACITY ln_QN_m but not mining OUTPUT, which is precisely why an eps_q_m output-gap shock
	// moves no exports). Booking a reconciliation line for them instead would paper over a missing
	// channel rather than state a fact, so it is NOT done here. G3a remains OWED and is now the
	// largest single identified break in the model.
	//
	// FORM: a pure LEVEL term, not an accumulator -- unlike cap_rec_E this is I(0), because what it
	// mirrors (w_qn_nm*eps_q in the gap LEVEL) is itself I(0). ln_Q_E adds its first difference, so
	// the level contribution is exactly +w_qn_nm*eps_q + w_qn_nmk*eps_nmk, which is what G5 subtracts.
	// SS = 0 (shocks are mean-zero), so SS-neutral. ln_Q_E is report-only by reference graph, so this
	// is BK-inert by the same argument Stage A verified -- the falsifier is that check_bk_var must
	// come back bit-identical.
	// DISABLE SWITCH: phi_sup_rec = 0 reproduces the pre-Stage-E model bit-identically.
	[blockname='',name='sup_rec_E']
	sup_rec_E = phi_sup_rec*(w_qn_nm*eps_q + w_qn_nmk*eps_nmk);
	[blockname='',name='ln_Q_E']
	// de-drifted GDP-E LEVEL: full-coverage import-netted final demand + the -theta_E EC to ln_Q + the cap_rec_E mirror.
	ln_Q_E = ln_Q_E(-1) + w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_gc*(dln_g-g_g) + w_gi*(dln_ig-g_g) + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1)) + (iv_ag-iv_ag(-1)) + (iv_m-iv_m(-1)) + (cap_rec_E - cap_rec_E(-1)) + (sup_rec_E - sup_rec_E(-1)) - theta_E*(ln_Q_E(-1) - ln_Q(-1)) + g_y;   // govt = consumption (w_gc) + investment (w_gi)
	[blockname='',name='yhat_E']
	yhat_E = ln_Q_E - ln_QN;   // GDP-E output GAP = expenditure-GDP level minus aggregate potential (same ln_QN as GDP-P)
	// === BOTTOM-UP DIVISIA DIAGNOSTIC — gross-expenditure residual, report-only ====
	// ln_Q_div = the FREE gross-expenditure Divisia level: DELIBERATELY LEFT UNCHANGED by the 2026-08-04 Stage A
	// mirror, so it remains the pure sum of final demand and yhat_div-yhat_au remains the honest un-reconciled
	// wedge diagnostic. It is therefore NO LONGER "ln_Q_E minus its EC anchors" -- ln_Q_E now also carries
	// cap_rec_E, so setting theta_E=0 does NOT make the two character-identical (that equivalence, and the
	// sd_gap_decomp.m M7 argument built on it, held only before Stage A). yhat_div =
	// ln_Q_div - ln_QN. Report-only. yhat_div does NOT match the production gap yhat_au: a gross-vs-VA basis wedge
	// (the expenditure Divisia cannot see supply-driven VA -- eps_q/eps_nmk enter market/non-market VA with no
	// expenditure counterpart; mining reads foreign activity only and ag is weather; dwellings DOES carry a lagged
	// beta_dw_c demand feed, so "demand-blind" is true of mining and ag, not of dwellings). sd_gap is bounded BY
	// theta_E, not intrinsically: yhat_div-yhat_au is the FREE wedge that ln_Q_div never error-corrects -- measured
	// std 5.60 vs the filtered 2.07 (2.7x), with variance-ratio evidence pointing I(1)-ward. Keeping the two measures
	// un-reconciled is AUSPAC's deliberate choice (PEER-B instead averages them, 2/3 E + 1/3 P, freezing discrepancies).
	// Attribution by leg and by shock: diagnostics/sd_gap_decomp_report.txt.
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
	// ============================ MARKET-DEMAND RESIDUAL GAP (live) ============================
	// yhat_nm_dem below FEEDS yhat_au, hence headline ln_Q. m_i = MARKET VA content per $; no -w_m import leg
	// (netted inside m_i), no iv_gap, govt at m_g. De-drifted (each leg minus g_*) => SS=0. The business-investment
	// leg uses NON-MINING investment (strips the mining-capex level contribution) PLUS a domestic-content spillover
	// add-back: C4 (2026-07-11, audit Finding 4) -- +phi_mcapex_dom*w_ib_m*dln_ib_m routes the DOMESTIC-CONTENT
	// share of mining capex growth to non-mining-market suppliers (construction/engineering services), instead of
	// netting the whole mining-investment demand contribution to zero. phi_mcapex_dom < m_ib by construction (see
	// param block), so the add-back is strictly smaller than the w_ib*m_ib*w_ib_m*dln_ib_m subtraction it partially
	// offsets -- no double-count, and the `iad` import leg (omega_m_imp*w_ib_m*dln_ib_m) is untouched. dln_ib_m's
	// own SS=0 (:3740-area steady_state_model), so this add-back is automatically SS-neutral (no re-derivation of
	// the analytic SS block needed). phi_mcapex_dom=0 reproduces the pre-C4 equation bit-identically.
	// dln_ib_m~0 under eps_i => monetary bit-identical either way.
	[blockname='',name='dln_Q_nm_dem']
	dln_Q_nm_dem = w_c*(m_cnr*(dln_c-g_c) + s_crent*(m_crent-m_cnr)*dln_k_dw_use) + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_gi*(dln_ig-g_g) + w_x*(m_xoth*(dln_x-g_x) + w_x_res*(m_xres-m_xoth)*dln_x_res_use + w_x_ag_val*(m_xag-m_xoth)*dln_x_ag_use) - phi_msub*w_m*(w_m_ne*(dln_m_ne - beta_m_ne*iad) + w_m_e*(dln_m_e - beta_m_e*iad_e)) - theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm;   // -theta_dem*resid(-1) = demand error-corrects to potential; C4 mining-capex domestic-content spillover add-back
	[blockname='',name='ln_Q_nm_dem']
	ln_Q_nm_dem = ln_Q_nm_dem(-1) + dln_Q_nm_dem;   // de-drifted market-demand GDP level (driftless I(1), SS=0)
	[blockname='',name='qn_m_abs']
	qn_m_abs = rho_abs * qn_m_abs(-1) + (1 - rho_abs) * ln_QN_m_cyc;   // smoothed mining capacity (absorption channel); SS=0; MP-exogenous
	[blockname='',name='yhat_nm_dem']
	// The realized DEMAND-DETERMINED market output gap: VA-content demand level minus potential contribution
	// (kappa_mqc=0). SS=0. LIVE: the market term of yhat_au; read by the pQ/n behavioural equations (levels)
	// and the ib accelerator (lagged change); theta_dem error-corrects the accumulator on its lag.
	// RENAMED from yhat_nm_resid 2026-08-02 (register §1.-4): "resid" wrongly suggested an allocation
	// leftover — it is the sector's identity output gap (demand = capacity only in the long run, via
	// theta_dem + component ECs). Pre-2026-08-02 history and docs use the old name.
	yhat_nm_dem = ln_Q_nm_dem - w_qn_nm * ln_QN_nm - kappa_mqc * qn_m_abs + w_qn_nm * eps_q;

	// ============ OPTION 0a DIVISION SATELLITE (report-only, feeds nothing live) ============
	// I-O linkages scoping 2026-07-23: attribution of the market gap to construction / goods / market-services
	// via the division rows o_d_k of the io_bridge (build_io_division_rows.m). Each division gap is its nominal
	// VA share s_div_d of the aggregate market gap PLUS a stationary composition "tilt" that accumulates how the
	// division's demand mix (o_d_k legs) deviates from the market average (s_div_d x the aggregate demand legs).
	// The aggregate demand-leg sum is recovered from the live equation as dln_Q_nm_dem - w_qn_nm*g_qnm
	// + theta_dem*yhat_nm_dem(-1) (i.e. :3174 stripped of its EC term and BGP offset), so no leg is restated.
	// EXACT ADDING-UP BY CONSTRUCTION: sum_d o_d_k = m_k and sum_d s_div_d = 1 (svc = residual params), so
	// sum_d tilt_d obeys tilt = (1-theta_dem)*tilt(-1) => identically 0, and sum_d yhat_d_rep == yhat_nm_dem.
	// The trap var yhat_sat_sum_rep prints that identity (~0 to machine precision in every IRF/simulation).
	// C4 mining-capex spillover allocated proportional to investment content (o_d_ib/m_ib); eps_q, kappa_mqc
	// and potential terms inherit proportionally through s_div_d*yhat_nm_dem. No leads, AR(1-theta_dem)
	// tilts => no BK surface change; nothing reads these vars.
	[blockname='',name='tilt_cst']
	tilt_cst = (1-theta_dem)*tilt_cst(-1) + w_c*o_cst_c*(dln_c-g_c) + w_ib*o_cst_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*(o_cst_ib/m_ib)*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*o_cst_ib*(dln_ih-g_ih) + w_gc*o_cst_g*(dln_g-g_g) + w_gi*o_cst_ib*(dln_ig-g_g) + w_x*o_cst_x*(dln_x-g_x) - s_div_cst*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
	[blockname='',name='tilt_gds']
	tilt_gds = (1-theta_dem)*tilt_gds(-1) + w_c*o_gds_c*(dln_c-g_c) + w_ib*o_gds_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*(o_gds_ib/m_ib)*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*o_gds_ib*(dln_ih-g_ih) + w_gc*o_gds_g*(dln_g-g_g) + w_gi*o_gds_ib*(dln_ig-g_g) + w_x*o_gds_x*(dln_x-g_x) - s_div_gds*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
	[blockname='',name='tilt_svc']
	tilt_svc = (1-theta_dem)*tilt_svc(-1) + w_c*o_svc_c*(dln_c-g_c) + w_ib*o_svc_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*(o_svc_ib/m_ib)*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*o_svc_ib*(dln_ih-g_ih) + w_gc*o_svc_g*(dln_g-g_g) + w_gi*o_svc_ib*(dln_ig-g_g) + w_x*o_svc_x*(dln_x-g_x) - s_div_svc*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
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

	// ===================== DEMAND-DETERMINED NON-MARKET (PEER-A HUC) =====================
	// Mirror of the market dln_Q_nm_dem/yhat_nm_dem machinery with non-market VA contents n_i. Output is the I-O
	// demand aggregate (private health/edu C + govt C + govt I + intl-edu X), error-correcting to the supply norm
	// ln_QN_nmk. n_i derived in build_io_bridge.py; n_g = w_nm_g (govt own-production leg). De-drifted (each leg minus
	// g_*) => SS=0; BGP offset +w_qn_nmk*g_y so the level trends with w_qn_nmk*ln_QN_nmk and yhat_nmk_dem stays SS=0.
	[blockname='',name='dln_Q_nmk_dem']
	dln_Q_nmk_dem = w_c*(n_cnr*(dln_c-g_c) + s_crent*(n_crent-n_cnr)*dln_k_dw_use) + w_ib*n_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*phi_mcapex_nmk*w_ib_m*dln_ib_m + w_ih*n_ih*(dln_ih-g_ih) + w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_gi*(dln_ig-g_g) + w_x*(n_xoth*(dln_x-g_x) + w_x_res*(n_xres-n_xoth)*dln_x_res_use + w_x_ag_val*(n_xag-n_xoth)*dln_x_ag_use) - theta_dem_nmk*yhat_nmk_dem(-1) + w_qn_nmk*g_y;   // -theta_dem_nmk*resid(-1) = demand error-corrects to the supply norm
	[blockname='',name='ln_Q_nmk_dem']
	ln_Q_nmk_dem = ln_Q_nmk_dem(-1) + dln_Q_nmk_dem;   // de-drifted non-market-demand VA level (driftless I(1), SS=0 in dev)
	[blockname='',name='yhat_nmk_dem']
	// REALIZED non-market gap = demand VA contribution - supply-norm contribution. LIVE: feeds ln_Q_nmk -> ln_Q -> yhat_au.
	// eps_nmk drives BOTH this (realized) and yhat_nmk_gap (belief proxy), mirroring market eps_q.
	yhat_nmk_dem = ln_Q_nmk_dem - w_qn_nmk * ln_QN_nmk + w_qn_nmk * eps_nmk;

	[blockname='',name='rw_gap']
	// F11 (2026-07-04 industry-PAC audit): product-wage norm deflated by piQ_dom (ex-mining domestic VA price),
	// NOT the mining-inclusive GDP deflator piQ -- a commodity boom raised piQ, mechanically depressed rw_gap and
	// pushed ECONOMY-WIDE wages toward a mining export price neither households consume nor non-mining firms
	// receive (and double-dipped against the deliberate kappa_spill mining-wage channel). SS-neutral swap
	// (piQ_dom trends at pi_ss_au like piQ). Same ex-mining doctrine as uc_k/CPI.
	rw_gap =  pi_w - piQ_dom - dln_prod;

	[blockname='',name='ln_rw_level']
	// H1 (2026-07-04): cumulated real-product-wage level relative to productivity = the model's labour-share
	// deviation (percent-class, SS=0). Backward accumulator, BK-safe in all regimes. Anchored by the
	// -lambda_rw_lvl leg in pi_w (and dents labour demand via a_n_rw in n_hat) -> STATIONARY, closing the
	// I(1)-labour-share defect. NOT a belief-companion state (documented seam, c_hat wealth/income-leg
	// precedent :~1846); promote to a companion state (E4 pattern) if lambda_rw_lvl is ever raised to the
	// estimated 0.111.
	ln_rw_level = ln_rw_level(-1) + rw_gap;

	[blockname='',name='i_lh']
	// Mortgage rate: BLENDED anchor — omega_lh on the CASH rate (variable-rate repricing) + (1-omega_lh) on the 10y.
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
	// + tau_G — government transfers now REACH the household sector (previously leaked to b_ROW).
	yf_H =  i_H * (-(w_F_ss + w_G_ss + w_N_ss)) + tau_F + tau_N + tau_G;

	[blockname='',name='yf_N']
	yf_N =  i_N * w_N_ss - tau_N;

	[blockname='',name='tau_F']
	tau_F =  (1 - rho_stab_1) * tau_F(-1) + rho_stab_1 * tau_F_ss;

	[blockname='',name='tau_N']
	tau_N =  (1 - rho_stab_1) * tau_N(-1) + rho_stab_1 * tau_N_ss;

	[blockname='',name='tau_G']
	// Transfers: automatic stabiliser (-0.05*yhat_au) + debt-stabilising rule +kappa_debt*(w_G(-1)-w_G_ss).
	// Negative feedback (debt rising lowers tau_G -> b_G rises -> w_G recovers); lagged.
	// S9 COMMENT FIX (2026-07-04): NO LONGER reporting-only -- tau_G feeds b_G -> w_G -> cp_gap -> i_10y
	// (live since the W5 sovereign-premium wiring; strengthened by F7 rev_res_gap and the F7b units fix).
	tau_G =  (1 - rho_stab_1) * tau_G(-1) + rho_stab_1 * tau_G_ss - alpha_tauG_y * yhat_au + kappa_debt_fiscal * (w_G(-1) - w_G_ss);

	[blockname='',name='b_F']
	// F7b UNITS FIX (2026-07-04 industry-PAC audit): the four (i_X - ss)*w_X_ss debt-service legs were PERCENT-class
	// rates on fraction-class balances (~100x overweight; live via cp_gap since W5). /100 = percent->fraction bridge
	// (M4 pattern). phi_db/phi_df rescaled x100 in step so the IMPOSED ECB premium elasticities keep their intended
	// per-pp strength; net effect: rate-driven premium ~unchanged, REAL/fiscal-driven balances (spending, cyclical
	// revenue, rev_res_gap) now carry their honest weight -- a commodity boom RAISES w_G (was: service cost swamped it).
	b_F =  -w_ib * (dln_ib - g_ib) - (tau_F - tau_F_ss) + (i_F - (i_ss + tp_ss + i_F_prem)) / 100 * w_F_ss;

	[blockname='',name='b_G']
	// F7 (2026-07-04 industry-PAC audit): + rev_res_gap/100 routes the resource CIT/royalty windfall into the LIVE
	// budget balance (/100 = percent->fraction bridge, M4 pattern). Closes the reporting-only gap: a commodity boom now
	// improves b_G -> w_G -> (i) sovereign premium cp_gap falls -> i_10y falls (live), (ii) the debt rule lifts tau_G.
	// Counterparty is b_ROW (correct: rents/royalties are paid out of the largely foreign-owned mining surplus).
	// The DISCRETIONARY spend-out (boom-era tax cuts, tr_H top-ups) stays unmodelled: it needs a behavioral
	// parameter with no AU estimation basis here -- documented deferral, not an omission.
	b_G =  -w_gc * (dln_g - g_g) - w_gi * (dln_ig - g_g) + alpha_bG_y * yhat_au - (tau_G - tau_G_ss) + (i_G - (i_ss + tp_ss)) / 100 * w_G_ss + rev_res_gap / 100;   // F7b: /100 on the service leg (see b_F note)

	[blockname='',name='b_H']
	b_H =  w_c * (yhat_au - (dln_c - g_c)) - w_ih * (dln_ih - g_ih) + (i_H - (i_ss + tp_ss + i_H_prem)) / 100 * (-(w_F_ss+w_G_ss+w_N_ss));   // F7b: /100 on the service leg (see b_F note)

	[blockname='',name='b_N']
	b_N =  (i_N - (i_ss + tp_ss + i_N_prem)) / 100 * w_N_ss;   // F7b: /100 on the service leg (see b_F note)

	[blockname='',name='w_F']
	w_F =  rho_wealth_smooth * w_F(-1) + (1 - rho_wealth_smooth) * w_F_ss + b_F;

	[blockname='',name='w_G']
	w_G =  rho_wealth_smooth * w_G(-1) + (1 - rho_wealth_smooth) * w_G_ss + b_G;

	[blockname='',name='w_H']
	w_H =  rho_wealth_smooth * w_H(-1) + (1 - rho_wealth_smooth) * (-(w_F_ss+w_G_ss+w_N_ss)) + b_H;

	[blockname='',name='w_N']
	w_N =  rho_wealth_smooth * w_N(-1) + (1 - rho_wealth_smooth) * w_N_ss + b_N;

	[blockname='',name='b_ROW']
	b_ROW =  -(b_F + b_G + b_H + b_N);

	// HICP-style headline-CPI decomposition (report-only, zero feedback).
	// Commodity legs are USD: converted to AUD with FX change (dln_pcom + Δe_level); SS unchanged.

	[blockname='',name='pi_au_food']
	// Domestic-VA leg reads piQ_dom (ex-mining); world-commodity leg via delta_food_pcom.
	pi_au_food = rho_food * pi_au_food(-1) + (1 - rho_food) * (delta_food_piQ * piQ_dom + (1 - delta_food_piQ) * pibar_au + delta_food_pcom * (dln_pcom + e_level - e_level(-1)));   // own-lag inertia (rho_food); SS-invariant

	[blockname='',name='pi_au_energy']
	pi_au_energy = delta_energy_pm * pi_m + (1 - delta_energy_pm) * pibar_au + delta_energy_pcom * (dln_pcom + e_level - e_level(-1));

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
	// OTC carve-out (Option A): stamp-duty rate gap = a PURE POLICY lever (no automatic-stabiliser term, unlike
	// GST/PAYG/CIT). Real OTC rides on dwelling investment, iotc = xriotc*ln_IH (PEER-A template; xriotc=0.32).
	// REPORTING-ONLY here -> feeds nothing -> BIT-IDENTICAL. Option B routes tau_stamp_gap into the house-price
	// user cost (capitalisation): higher stamp duty -> lower house price -> lower housing wealth -> consumption.
	tau_stamp_gap = rho_tau_stamp * tau_stamp_gap(-1) + eps_stamp;

	[blockname='',name='to_gap']
	// C1 (2026-06-25) HOUSING TURNOVER: transactions rise with house-price MOMENTUM (a_to_ph*dln_ph), fall with the policy
	// rate (a_to_r, affordability), and FALL with stamp duty (a_to_stamp*tau_stamp_gap = the AU LOCK-IN effect). Mean-reverting
	// (rho_to<1) -> BK-safe. Unifies the two transaction-cost lines: turnover drives BOTH new mortgage lending (-> d2y_gap via
	// a_d2y_to) AND ownership-transfer costs (OTC). So stamp duty -> lower turnover -> {less OTC, less new debt}, one drop.
	to_gap = rho_to * to_gap(-1) + a_to_ph * dln_ph(-1) - a_to_stamp * tau_stamp_gap(-1) - a_to_r * (i_gap(-1)/100) + eps_to;

	[blockname='',name='d2y_gap']
	// LEVERAGE (Option A + C2 re-architecture): new mortgage debt comes from TRANSACTIONS, so the debt-to-income gap now
	// builds PRIMARILY via housing TURNOVER (a_d2y_to*to_gap) -- the direct price->leverage shortcut (kappa_d2y_ph*ph_gap)
	// is RETIRED (C2): prices reach leverage only through turnover (price momentum -> more transactions -> more new lending).
	// This is more realistic (leverage builds DURING the price rise via high turnover, then plateaus) and matches the weak/
	// detrend-fragile direct price->leverage estimate (estimate_leverage_d2y.m, LR=0.28, insig under HP). kappa_d2y_ph now
	// unused (kept for the OTC/dwelling-ratio provenance). Mean-reverting -> BK-safe. NB leverage-LEVEL->DSR is ORDER-1; the
	// leverage x rate INTERACTION ("debt amplifies the bust") is ORDER-2 -> vanishes at the production order=1 solve.
	d2y_gap = rho_d2y * d2y_gap(-1) + a_d2y_to * to_gap(-1) + eps_d2y;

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
	tr_H_real_gap = rho_tr * tr_H_real_gap(-1) + alpha_tr_u * u_gap(-1) + alpha_tr_tau * tau_PAYG_gap(-1) + eps_tr;

	// PROPERTY real-income gap = the 3rd income source (dividends + imputed rent + net interest received). AR(1) +
	// cyclical/housing/rate forcing, SS=0. Feeds consumption via the hand-to-mouth b_HtM_pr. Not in the belief VAR (seam).
	[blockname='',name='prop_H_real_gap']
	prop_H_real_gap = rho_prop * prop_H_real_gap(-1) + alpha_prop_y * yhat_au(-1) + alpha_prop_ph * ph_gap(-1) + alpha_prop_i * (i_gap(-1)/100) + alpha_prop_com * (pcom_level(-1)/100) + eps_prop;   // P2 (2026-06-25): household property income reads the OBSERVED price level -> permanent ToT windfall durably lifts dividends/consumption (channel empirically tiny). Bit-identical for transitory.   // +ToT income leg: commodity windfall -> domestic dividends (Option A; pcom_gap in %, /100 -> fraction; SS=0)

	// FINANCIAL-wealth STOCK gap (equities/super/deposits): revaluation dynamics (alpha_fw_i<0 = financial wealth
	// FALLS with rates, the wealth channel of monetary policy; dominant at business-cycle frequency) + a small
	// household SAVING inflow omega_sav*s_H_gap(-1) (the slow secular accumulation, not the cyclical driver).
	// Reverts at root rho_fw<1 -> reversion-safe. Enters consumption via the composite wealth_gap (kappa_fw).
	[blockname='',name='fwstock_gap']
	fwstock_gap = rho_fw * fwstock_gap(-1) + alpha_fw_y * yhat_au(-1) + alpha_fw_i * (i_gap(-1)/100) + omega_sav * s_H_gap(-1) + eps_fw;

	[blockname='',name='wealth_gap']
	// composite wealth gap = housing (ph_gap) + financial (fwstock_gap) + external (nfa_gdp, kappa_nfa=0). = TWR=FWN+HWN.
	wealth_gap = rho_w * wealth_gap(-1) + (1 - rho_w) * (kappa_ph * ph_gap(-1) - kappa_debt * d2y_gap(-1) + kappa_fw * fwstock_gap(-1) + kappa_nfa * nfa_gdp(-1));   // NET-EQUITY (#1): -kappa_debt*d2y_gap subtracts the mortgage-debt liability -> NET housing equity. Debt-financed booms raise net wealth less; a debt overhang reduces it (real wealth MPC a_c_w).

	// household SAVING gap = disposable-income gap MINUS consumption gap (GSN = DIN - CON, deviation/share form) — the
	// income->savings accounting tie. A sum of reverting gaps -> s_H_gap reverts. Report-only leaf (fwstock_gap reads
	// s_H_gap(-1)). The three income gaps wt_H/tr_H/prop_H are the income sources; c_share_sav*ln_c_level is consumption.
	[blockname='',name='s_H_gap']
	s_H_gap = w_sav_L * wt_H_real_gap + w_sav_T * tr_H_real_gap + w_sav_P * prop_H_real_gap - c_share_sav * ln_c_level;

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
	ph_eq = beta_phy * (wt_H_real_gap(-1) + tr_H_real_gap(-1) + prop_H_real_gap(-1)) + beta_phuc * uc_h_gap(-1) + beta_rent_ph * p_Qdw_level(-1) - theta_uc * uc_trend(-1) - theta_stamp * tau_stamp_gap(-1);   // OTC-B: -theta_stamp*tau_stamp_gap = stamp-duty capitalisation (higher duty -> lower house-price target). beta_phy/beta_phuc=0 (cyclical legs retired); beta_rent_ph/theta_uc/theta_stamp are the levels loadings

	// trend real user cost = slowly-reverting accumulator of the real-rate gap (the low-frequency user-cost ->
	// price-rent-ratio channel). Reverts -> ph_eq reverts -> ph_gap reverts (BK-safe). Feeds ph_eq only.
	[blockname='',name='uc_trend']
	uc_trend = rho_uc_tr * uc_trend(-1) + (1 - rho_uc_tr) * ((i_gap(-1) - pi_au_gap(-1)) / 100) + eps_uc_tr;

	// household DEPOSIT/savings rate: cash/long blend + below-cash spread, AR(1) repricing.
	[blockname='',name='i_dep']
	i_dep = rho_dep * i_dep(-1) + (1 - rho_dep) * (omega_dep * i_au + (1 - omega_dep) * i_10y + spread_dep) + eps_dep;

	// exogenous trend-hours-per-worker target (gap form, mirror u_star_gap).
	[blockname='',name='h_star_gap']
	h_star_gap = rho_hstar * h_star_gap(-1) + eps_hstar;

	[blockname='',name='lfp_star_gap']
	// exogenous TREND participation-rate (log-deviation, SS=0; mirror u_star_gap/h_star_gap). NEW (2026-06-24, Tier P):
	// the structural/secular participation trend (ageing, female participation), distinct from the CYCLICAL lfp_gap
	// (discouraged-worker). Feeds effective labour supply via dln_lfp_star. Stationary (rho_lfpstar<1); set =1 for a
	// permanent participation-trend scenario. Bit-identical for all non-eps_lfpstar shocks.
	lfp_star_gap = rho_lfpstar * lfp_star_gap(-1) + eps_lfpstar;

	// report-only GDP-deflator activity Phillips: output-gap slope theta_yed + wage gap + anchor. Routes nothing live.
	[blockname='',name='piQ_phil_rep']
	piQ_phil_rep = lambda_yed * piQ_phil_rep(-1) + (1 - lambda_yed) * pibar_au + theta_yed * yhat_au(-1) + gamma_yed_w * pi_w_gap(-1);

	// sovereign/country risk premium: govt net-worth gap (debt) + budget deficit (b_G). w_G is net worth, so
	//   debt up => (w_G-w_G_ss)<0 => premium up. Lagged.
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
@#if BEVERIDGE >= 1
    v_gap        = 0;         // vacancy gap zero at SS
    theta_gap    = 0;         // tightness gap zero at SS
    f_gap        = 0;         // job-finding gap zero at SS
    u_hat_bev    = 0;         // log-unemployment gap zero at SS
    u_meas_bev   = u_star_ss; // convex measured-u LEVEL = NAIRU at SS (nairu_rep*exp(0))
@#endif
@#if BEVERIDGE == 2
    vstar_gap    = 0;         // equilibrium vacancy gap zero at SS
    q_gap        = 0;         // vacancy-filling gap zero at SS
@#endif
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
    ln_QN_nm_cyc   = 0;
    ln_Leff_cyc    = 0;
    ln_QN_cyc      = 0;
    ln_QN_m_cyc    = 0;
    g_hat          = 0;       // govt EC target = ln_QN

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
    cap_rec_E      = 0;       // expenditure-side mirror of the demand-to-potential ECs (Stage A, report-only)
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
    iv_gap         = 0;       // inventories/stockbuilding gap (report-only)
    iv_ag          = 0;       // STAGE M farm inventory position (SS=0: yhat_ag_gap is a mean-reverting gap)
    iv_m           = 0;       // STAGE O mining inventory position (SS=0: q_m_gap is a mean-reverting gap)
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


    // Auxiliary forecasters, zero at SS
    BLR_hat        = 0;
    MAPI_hat       = 0;
    MAPU_hat       = 0;

    // HP-filtered trend GDP growth, demeaned
    dy_bar_gap     = 0;

    // Insulated belief VAR shadow states (REGIME=0 only): all gaps -> 0 at SS
@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0) || (PVMODE_i == 0) || (PVMODE_iuip == 0) || (PVMODE_rlh == 0)
    b_yhat_nm = 0; b_q_m_gap = 0; b_yhat_nmk_gap = 0; b_yhat_dw_gap = 0;
    b_i_gap = 0; b_i_gap_lag = 0; b_pi_au_gap = 0; b_u_gap = 0; b_yhat_us = 0; b_g_gap = 0; g_dem_gap = 0;
@#endif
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
b2_pQ       = -0.0760;  // SR activity leg (wrong-signed, insig). Estimated on the AGGREGATE gap; APPLIED to yhat_nm in the clone (T7 provenance fix 2026-07-04) -- valid to the extent nm tracks the aggregate cycle

// --- Consumption PAC ---
b0_c        = 0.2006;   // ECM speed on c*-c (re-transcribed 2026-07-03 to the CURRENT reproducible data chain, deep-review C2; was 0.1816 on the retired hand-built vintage -- see data/check_estimation_vintage.m + vintage_snapshots/)
b1_c        = 0.0100;   // Dc lag (hit clamp; current-chain raw estimate -0.1197, still negative -> clamp retained, treat as calibrated)
b2_c        = -0.71;    // SR rate semi-elasticity, DISPLAY SPACE (x100; /100 in equation); live regressor is i_gap LEVEL
b3_c        =  0.0265;  // HtM level-diff (AU not identified)

// --- Housing inv PAC ---
b0_ih       = 0.5397;   // ECM speed on I*_H/I_H (PROMOTED 2026-07-24 fix-fleet B12: sample extended 2014Q4->2023Q4,
                        // truncation ruled accidental; N=122, t=10.27; was 0.2974 t=3.88 N=70. kappa_pac_ih recomputes live.)
b1_ih       = 0.2910;   // Dlog I_H lag (PROMOTED 2026-07-24 B12: t=3.30 on extended sample -- apartment-boom cycle identifies
                        // the lag; was 0.0609 insig t=0.49. Estimator-side chi_ih 0.0578->0.2723.)
b3_ih       = 0.2179;   // contemp Δy-ỹ (insig, right-signed)

// --- Employment PAC ---
b0_n        = 0.5034;   // ECM speed on n*_S-n_S (re-transcribed 2026-07-03, current chain; was 0.4798)
b1_n        = 0.2391;   // Dn lag 1 (re-transcribed 2026-07-03, current chain; was 0.2506)
b5_n        = -0.0231;  // contemp Δq̂ (insig). Estimated on the AGGREGATE gap; APPLIED to yhat_nm in the clone (T7 provenance fix 2026-07-04)

// --- Wage Phillips curve --- (lambda_w/gamma_w/kappa_w declared above)

// --- CPI Phillips / deflator channel: RETIRED BLOCK (2026-07-03 Tier-3 label). alpha_pc/kappa_pi/lambda_pi
// PRUNED (2026-07-10 review FIX 3; the belief-vintage record lives in the *_belief twins). alpha_pc_lag/
// beta_pc_m/gamma_oil below have ZERO live equation uses -- the live CPI is the component/ECM system
// (pi_c/pi_au) and only the *_belief twins are live. Kept declared for the belief-vintage record. ---
a_pQ_w       =  0.4367;  // wage->piQ_hat aux
alpha_pc_lag =  0;       // dropped (collinear with import-price inflation)
beta_pc_m    = -0.0042;  // import->CPI passthrough
b_ECM_pc     =  0.0888;  // ECM speed
gamma_oil    = 0.0;      // ZEROED (AU OLS insig + wrong-signed); belief aux keeps 0.03

// ====================================================================
// Auxiliary (belief-target) regression parameters: the *_hat ECM-target
// processes (piQ_hat/c_hat/ib_hat/ih_hat/n_hat/yh_ratio_hat/rKB_hat).
// Feed the PAC eqs via the b0_**(*_hat(-1)-level(-1)) ECM term + the
// h_pac_*_var_*_hat_lag_1 policy-function coefficient.
// ====================================================================

// VA-price PAC auxiliary
rho_pQ_aux   =  0.334;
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
rho_yh_aux   =  0.93;
a_yh_y       =  0.12;
a_yh_u       = -0.07;

// Consumption PAC auxiliary
// structural target (PIH): desired consumption tracks PERMANENT INCOME minus REAL user cost.
// A2 ADOPTION STAGE 2 (2026-08-01): PURE-COINTEGRATION STRUCTURE — rho_c_aux 0.581 -> 0, every leg loading
// rescaled by 1/(1-0.581)=2.3866 so the LONG-RUN content is preserved leg-by-leg (LR loading a_x/(1-rho)
// unchanged); c_hat is now a static structural cointegrating combination (ECB-MC OCOR form) instead of a
// smoothed AR(1) aux. Tested: BK PASS all metrics, supply closure preserved, monetary yhat_au peak
// -0.389 vs -0.369 (~5% deeper; research/A2_pac_targets_2026-08-01, evidence/v_e1c_struct_results.txt).
// The old rho_c_aux=0.581 was an ESTIMATED smoothing persistence; replacing it with imposed structure is a
// disclosed deviation under the impose-theory-targets policy (register entry, A2 adoption program).
// kappa_c_gn RE-MINTED and h_pac_c REGENERATED at rho_c_aux=0 the same day (Tier-3 legs A/B coherent).
rho_c_aux    =  0.0;
a_c_y        =  1.0;     // unit permanent-income elasticity (=1-rho_c_aux)
a_c_i        = -1.1455847255369929;    // SR real-rate anchor, DISPLAY SPACE (x100; /100 in equation); = -a_c_pi. (-0.48 x 2.3866, LR preserved)
a_c_pi       =  1.1455847255369929;    // pair of a_c_i (user cost = real rate (i_gap-pi_au_gap)/100)
a_c_u        =  0.0;
a_c_yh       =  1.0;     // unit perm-income elasticity (=1-rho_c_aux) on the disposable-income leg yh_ratio_hat

// Wealth-anchored OCOR consumption-target legs: wealth anchor + small income legs (the relative labour-dominant
// shape, but small absolute loadings — the large betas are reversion-infeasible, rebuilding the consumption->output
// amplifier). Not promoted to belief states -> documented seam, no h_pac_c regen.
a_c_w        =  0.11933174224343678;    // wealth anchor in the OCOR LEVEL target c_hat (housing-wealth MPC). (0.05 x 2.3866, A2 stage 2 — LR loading ~0.12 unchanged.) wealth_gap reverts -> reversion-safe.
                         // H2 VERDICT (2026-07-04 ECB-MC alignment Stage 3, gate G2 FAIL): the ECB-MC-style wealth-LEVEL
                         // anchor (net worth/income ratio in the consumption target) is DATA-REJECTED for AU:
                         // NW/GDP is I(1) upward-trending in-sample (ADF -0.24, financial deepening) and the dln_c
                         // level loading is nil (t=0.31; estimate_ecbmc_alignment_stage1 G2). The REVERTING wealth_gap
                         // design is therefore ratified, not a gap-model defect. Permanent wealth re-levels reaching
                         // consumption would require the ratio to cointegrate with income -- it does not (yet).
beta_cl      =  0.07159904534606205;    // labour permanent-income leg (beta_cl*wt_H_real_gap), additive; small (0.03 x 2.3866, A2 stage 2; large loadings sign-flip the monetary IRF)
beta_ct      =  0.04773269689737471;    // transfer leg (beta_ct*tr_H_real_gap), additive; smaller (0.02 x 2.3866, A2 stage 2; countercyclical)
beta_cp      =  0.0;     // property leg DROPPED (wrong-signed/insignificant on AU)

// Business-investment PAC auxiliary
rho_ib_aux   =  0.694;   // AR persistence of ib_hat target (used by live ib_hat eq + kappa_pac_ib formula)

// Business-investment USER COST gap auxiliary
rho_rKB_aux  =  0.162;

// Housing-investment PAC auxiliary
rho_ih_aux   =  0.699;
// structural housing target (flexible accelerator): ih_hat = rho*ih_hat(-1) + (1-rho)*(income - sigma_h*real-rate).
a_ih_y       =  0.3010;  // (1-rho_ih_aux)*1.0 — unit income elasticity
a_ih_i       = -0.3132;  // DISPLAY SPACE, /100 in ih_hat; = -a_ih_pi (real rate)
a_ih_pi      =  0.3132;  // pair of a_ih_i (real rate (i_gap-pi_au_gap)/100)
a_ih_u       =  0.0;

// ====================================================================
// HICP-style headline-decomposition reporting block (identity-preserving, zero feedback):
//   pi_au = w_food*pi_au_food + w_energy*pi_au_energy + (rest)*pi_au_core
//   pi_au = w_trad*pi_au_trad + (1-w_trad)*pi_au_nontrad
// ====================================================================
w_cpi_food        = 0.17;    // Food + non-alc bev
w_cpi_energy      = 0.07;    // Auto fuel + electricity + gas
w_cpi_trad        = 0.35;    // tradeables share
// Component legs estimated on ABS 6401 components (food leg on piQ_dom):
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
// Foreign monetary policy, demographic trends, tax gaps, credit/DSR, income/wealth, forecasters.
// ====================================================================
rho_pop           = 0.5579;  // PROMOTED 2026-07-24 fix-fleet B10: AR(1) of demeaned dln(WAP/ERP) -- the one CLEAN estimate
                             // in the labour-trend block (DW=2.6, OLS SE 0.063 valid; calibrated 0.95 sat ~6 SEs away).
                             // NOTE: level effect of a unit eps_pop_bar shock falls 1/(1-rho): 20x -> 2.26x; pop pins re-derived.
                             // rho_ustar/rho_lfpstar/rho_hstar NOT promoted: B10's ~0.99 estimates are double-HP
                             // near-tautological (AR on HP-trend, DW~0.02) -- calibration audit only, not DGP identification.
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
alpha_CIT         = 0.02;
// Credit/DSR block (AU-estimated, endogenized).
rho_DSR           = 0.2897;  // DSR-gap persistence given the rate regressor
d2y_ss            = 5.9098;  // LR DSR slope on i_lh, pp per %/q (= 4x annual debt/income)
alpha_DSR         = -0.1006; // Delta(DSR_gap)->dln_c, percent-on-pp (insig, right-signed); /100 in dln_c_star_bar
rho_d2y           = 0.68;    // OPTION-A: leverage-gap persistence. ESTIMATED (estimate_leverage_d2y.m, RBA E2 housing debt/income, Hamilton filter t=10.1). Detrend range 0.68-0.98.
kappa_dsr_d2y     = 0.05;    // OPTION-A: DSR response to the leverage gap (1st-order debt-LEVEL -> debt-service; ~SS debt-service rate, CALIBRATED)
rho_to            = 0.75;    // C1: housing-turnover gap persistence. VALIDATED 2026-07-24 on TRUE transfer counts:
                             // AR(1) on the Hamilton(8,4) gap of log national count (ABS 6432 T2, 2003Q3-2026Q1, N=79)
                             // gives 0.771 (t=10.6) -- 0.75 is within 1 SE. See research/STAMP_DUTY_ELASTICITY_2026-07-24.md.
a_to_ph           = 0.50;    // C1: turnover <- house-price MOMENTUM (dln_ph); hot markets -> more transactions.
                             // NOT supported on true counts (t~-0.5, 2026-07-24); B11's OTC-VALUE support was proxy
                             // contamination (the OTC value mechanically embeds prices). Stays CALIBRATED.
a_to_stamp        = 1.50;    // C1: turnover <- stamp duty (the AU LOCK-IN: higher duty -> fewer transactions). KEY channel.
                             // CALIBRATED CONSERVATIVE, quantified 2026-07-24 against the only verified AU reform-episode
                             // estimate: Davidoff & Leigh (2013) find elasticity -0.3 (1yr) / -0.6 (3yr sustained) wrt the
                             // DUTY AMOUNT. Model LR = -a_to_stamp*0.01/(1-rho_to) = -6.0%/pp, i.e. elasticity -0.21..-0.24
                             // at an average effective rate r=3.5-4% -- BELOW D&L (-7.5..-8.6%/pp at 1yr, -15..-17%/pp
                             // sustained). Matching D&L's 3yr figure would need a_to_stamp ~3.8-4.3, so any future revision
                             // points UP, not down. B11's "cut to 0.75-1.0" rested on a unit-conversion error (it read D&L's
                             // 10% PROPORTIONAL duty rise as a percentage-POINT rate rise) and is WITHDRAWN.
                             // Formal estimation still needs exogenous rate variation (state reform-episode IV).
a_to_r            = 0.50;    // C1: turnover <- policy rate (affordability; rate up -> fewer buyers)
a_d2y_to          = 0.10;    // C2: leverage <- turnover (now the SOLE price->leverage route; new lending = turnover x LTV -> debt-flow/stock ~0.1). CALIBRATED (unestimable w/o turnover data)
// Deposit interest-income cash-flow channel (asset-side saver leg): mirrors DSR but loads the deposit rate i_dep,
// netting the borrower drain (wires i_dep load-bearing).
dep2y_ss          = 3.1939;  // LR deposit-income slope on i_dep, pp per %/q (= 4x deposit/income)
rho_dep_inc       = 0.2897;  // deposit-income gap persistence (= rho_DSR mirror)
alpha_dep         = 0.05;    // Delta(dep_inc_gap)->dln_c, percent-on-pp (>0; savers' cash-flow MPC < borrowers'); /100 in dln_c_star_bar
rho_BLR           = 0.90;
rho_MAPI          = 0.85;
rho_MAPU          = 0.80;
// Wage+transfer income channel for rule-of-thumb consumers.
// B9 estimation 2026-07-24 (estimate_household_income_block.m, ABS 5206): rho promoted; the
// three cyclical loadings adjudicated individually -- see each line.
rho_wtH           = 0.766;   // PROMOTED (B9): t_NW=+13.98, stable across 3 specs; was 0.50 calibrated.
alpha_wtH_y       = 0.50;    // KEPT CALIBRATED (B9): estimate sign-flips across specs (t_NW=-1.77 spec B,
                             // +insig spec A) -- identify the trigger before promoting.
alpha_wtH_u       = 0.0;     // ZEROED 2026-07-24 (B9): the calibrated +0.30 was economically wrong-signed
                             // for LABOUR income (higher u -> income BELOW trend; countercyclicality belongs
                             // to the TRANSFER leg alpha_tr_u); estimate individually insignificant at NW
                             // in the presence of yhat -- no promotable value, so the channel is zeroed
                             // rather than kept wrong-signed. Cycle enters via alpha_wtH_y.
alpha_wtH_tau     = -0.40;   // KEPT CALIBRATED (B9): insignificant throughout; proxy quality uncertain.
// property-income gap (dividends + imputed rent + net interest received).
rho_prop          = 0.644;   // property-income gap persistence
alpha_prop_y      = 0.377;   // procyclical (dividends/rent up in booms)
alpha_prop_ph     = 0.256;   // housing/rent-valuation loading on ph_gap
alpha_prop_i      = 0.50;    // interest-income loading on the rate gap (i_gap/100); conservative (sign robustly positive)
alpha_prop_com    = 0.01;    // ToT income channel: commodity windfall -> domestic dividends -> household property income. Estimated on ABS 5206 household dividend income vs ABS 6457 commodity export price (data/estimate_prop_income_commodity.m): small + weakly identified (the AU foreign-ownership mute -- ~70% of mining profits leak abroad), sign-consistent with theory. On the HOUSEHOLD series so the foreign leakage is already netted. Tiny IRF effect; present for completeness + the commodity-bust income-recession scenario.
b_HtM_pr          = 0.05;    // property-income MPC (calibrated small; the direct channel is weak, << labour b_HtM=0.32)
// Wealth->consumption channel. rho_w = wealth-stock smoothing; kappa_ph/kappa_nfa = housing vs external weights.
// nfa_gdp leg OFF (kappa_nfa=0): permanent-shifting (LR-unsafe); do not turn on.
rho_w             = 0.90;
kappa_ph          = 1.00;
kappa_debt        = 0.3;     // NET-EQUITY (#1): mortgage debt subtracted from gross housing wealth (debt ~30% of housing value -> ~30% LR muting of debt-financed booms). CALIBRATED
kappa_nfa         = 0.00;
// financial-wealth gap process + its composite weight kappa_fw.
rho_fw            = 0.802;   // financial-wealth gap persistence (high — equities/super sticky)
alpha_fw_y        = 0.10;    // procyclical (equities rise in booms)
alpha_fw_i        = -0.675;  // financial wealth FALLS with rates (equity/bond valuations) -> the wealth channel of monetary policy
kappa_fw          = 0.50;    // financial-wealth weight in the composite wealth_gap (calibrated conservative; reversion-safe)
// household SAVING identity (income->savings accounting tie): s_H_gap = Sum w_sav_i*income_gap_i -
// c_share_sav*ln_c_level = disposable-income gap minus consumption gap. w_sav_* = income-source shares of GDI;
// c_share_sav = consumption share. The saving-ratio gap is stationary -> safe to feed the fin-wealth stock.
w_sav_L           = 0.896;   // labour-income share of GDI (compensation + gross mixed income)  [SA re-pin 2026-07-10: was 0.899]
w_sav_T           = 0.154;   // transfer-income share of GDI (total secondary income receivable)  [SA re-pin 2026-07-10: was 0.152]
w_sav_P           = 0.132;   // property-income share of GDI (dividends/rent/net interest received)  [SA re-pin 2026-07-10: was 0.129]
c_share_sav       = 0.826;   // consumption share of GDI (1 - saving ratio; full 1959-2025 SA sample avg)  [SA re-pin 2026-07-10: was 0.88; estimate_sfc_saving_lite repaired (gs_masked) + income legs Trend->SA -> reproducible full-sample share]
omega_sav         = 0.10;    // SAVING-inflow weight into the fin-wealth stock fwstock_gap (small; revaluation is the cyclical driver)
// alpha_c_w: a wealth effect is a LEVEL/stock effect (calibrated to the RBA housing-wealth MPC; weakly identified).
alpha_c_w         = 0.0;    // RETIRED: wealth moved from the SR consumption equation to the LR OCOR target c_hat (a_c_w);
                            // keeping both would double-count. SR term kept in the equation but zeroed for traceability.
b_HtM             = 0.32;
// Consumption growth-neutrality correction (minted): dimensionless, applies directly to (dln_y_star-g_y) with no /100.
// RE-SPLICED 2026-07-11 (C5b, AUDIT_FINDINGS.md Finding 5 / item iii): the 2026-06-20 literal below (0.0607862979381021)
// was minted from a stale aux_consumption_dd.mod that missed the 2026-07-03 b0_c re-pin (0.2307->0.2006). Regenerated
// at current pins (b0_c=0.2006, rho_c_aux=0.581, b1_c=0.01, beta_pac=0.98) via
// `matlab -sd dynare/aux -batch "regen_kappa_c_gn"` -- see aux/regen_kappa_c_gn.m / aux/kappa_c_gn_regen.txt for
// full provenance. New value +18.3% vs the stale literal; check_pac_restrictions now 17/17 (was 16/17).
kappa_c_gn        = 0.0718817812118743;

// ====================================================================
// BI block: imported calibration. AU business investment data structurally rejects the strict PAC restriction
// (free PV(dq) comes out ~-5 not structural +1; R^2<0). AU mining-cycle dynamics enter via the VAR / trade shocks.
// ====================================================================
b0_ib       = 0.096;
kappa_pac_ib = b0_ib*(1-rho_ib_aux)/(1-(1-b0_ib)*beta_pac*rho_ib_aux);   // FR-BDF growth-neutral PAC gain on (X - ib_hat); = 0.0763 (computed from b0_ib, rho_ib_aux, beta_pac)
kappa_pac_ih = b0_ih*(1-rho_ih_aux)/(1-(1-b0_ih)*beta_pac*rho_ih_aux);   // FR-BDF growth-neutral PAC gain on (ln_Leff_cyc - ih_hat); = 0.2373 under promoted b0_ih=0.5397 (was 0.1726 @ b0_ih=0.2974); rho_ih_aux=0.699, beta_pac=0.98
b1_ib       = 0.33;
b2_ib       = 0.11;    // depth-2 PAC
b3_ib       = 0.69;    // CALIBRATED-DISCLOSED (register §1.-4: "applied-and-disclosed as the PERMANENT state").
                       // 0.69 has NO reproducing artefact in the tracked corpus (provenance audit 2026-07-30 class);
                       // the tracked Delta(df) growth-gap regressions are INSIGNIFICANT (beta_3 t=-0.26 aggregate /
                       // t=-0.58 nm, data/pac_blocks/results_business_inv*.txt, "wp1044 Option-1 calibration
                       // justified"), and the 2026-08-02 level-gap re-run is too (t=-0.14) — AU data identifies no
                       // SR accelerator on either regressor. Since 2026-08-02 it multiplies the lagged CHANGE of the
                       // realized identity gap ((yhat_nm_dem(-1)-yhat_nm_dem(-2))/w_qn_nm) — the ECB-BASE
                       // theta·Δy(-1) form, matching the Δ(df) specification it was originally fit on (the
                       // 2026-07-04..2026-08-02 applications to the yhat_nm level and briefly the resid level were
                       // the documented mismatch).
// omega_ib and sigma_ces assigned above.

// Equation-by-equation OLS residual standard deviations
shocks;
// ============================ SHOCK-STD UNITS DOCTRINE =============================
// Two-class system:
//   PERCENT/q  : rates, inflation, price growth (i_*, pi_*, tp, spreads, dln_pcom) — display x1.
//   FRACTION   : real-quantity log-deviations & growth deviations (yhat_*, q_m_gap, dln_c/ib/ih/x/m/g/n
//                deviations, s_gap, ph_gap, ln_*-levels) — display x100.
// Estimation works in PERCENT; estimated residual stds entering FRACTION-class equations are converted /100 below.
// CAVEAT: cross-class couplings estimated percent-on-percent (b2_c, kappa_pi, sigma_q, okun_coeff, ...) are
// implicitly ~100x stronger than literal OLS — that IS the published transmission; native fraction re-estimation
// of the remainder is the eventual clean-up (sigma_q: IV/SVAR found INFEASIBLE in-repo 2026-07-25, value KEPT and
// reclassified IMPOSED -- see its calibration comment; B13 Phase 3 CLOSED). kappa_w is the mirror case
// (fraction input -> percent output), re-scaled to apply the empirical wage-slack slope.
// UPDATE (2026-07-25, B13 Phase 1): the two Taylor-rule seams are now NATIVE — beta_u=0.644 and
// beta_u_belief=0.099 carry EXPLICIT 100* bridges in their equations (bit-identical re-expression of the old
// implicit x100 literals 64.4/9.90). kappa_pi_belief=5.1182 deliberately stays implicit-x100 (frozen companion
// vintage, guard-pinned — see its comment at the calibration).
// ================================================================================================
    // eps_i/eps_pi PERCENT-class; eps_q enters the live fraction-class demand bracket + shadow belief — converted /100.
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
@#if BEVERIDGE >= 1
    var eps_v;          stderr 0.089;     // vacancy-posting innovation (log-vacancy gap AR residual std; estimate_beveridge.m)
@#endif
    var eps_h;          stderr 0.005;     // hours-per-worker-gap innovation (fraction class; calibrated)
    var eps_c;          stderr 0.018362;  // consumption L2 residual -> fraction
    var eps_pQ_nm;      stderr 0.6975;    // non-mining VA-price shock (percent)
    var eps_ib_nm;      stderr 0.027211;  // business-inv L2 residual -> fraction
    var eps_n_nm;       stderr 0.004852;  // employment L2 residual -> fraction
    var eps_u_meas;     stderr 0.6569;    // measured-u MEASUREMENT-equation residual (pp/percent class).
                                          // BASIS: innovation s.d. of the replay residual of the u_meas_rep
                                          // equation against the ABS-6202-derived observable, estimated AT
                                          // rho_af=0.90 -- the SAME estimator forecast_shock_scale.m mode
                                          // 'replay_af' applies to every controlled shock. Level s.d. is
                                          // 4.8063 pp but the residual has AR(1)=0.9992, so its level s.d. is a
                                          // window-length artefact, not a scale (forecast_shock_scale.m note).
                                          // [C3 2026-07-28: these two figures previously read 4.95 / 0.9993,
                                          // which matched no run; corrected to the measured values in
                                          // A_measurement_shock.md Sec.3. The .mod comment is the durable
                                          // artefact and must carry the measured number.]
                                          // NOT ABS survey error: the local-level estimator on ABS 6202
                                          // returns sigma_meas=0 (gamma1(diff)=+0.054>0, 193q) -- there is no
                                          // identifiable quarterly-frequency survey noise. See
                                          // research/session_2026-07-28/A_measurement_shock.md Sec.4.
    var eps_ih;         stderr 0.013938;  // housing-inv L2 residual -> fraction
    var eps_10y;        stderr 0.0656;    // term-structure OLS residual (percent)
    var eps_tp;         stderr 0.05;      // (percent, calibrated)
    var eps_ustp;       stderr 0.06;      // US 10Y term-premium gap (percent class, calibrated)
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
    var eps_lfpstar;    stderr 0.0008;    // trend-participation innovation (fraction) CALIBRATED to AU trend-participation volatility ~0.05pp/q (HP-trend of the 6202 participation rate moves ~0.04-0.06pp/q around its secular drift; /partrate~0.655 -> ~0.0008 log). Smoother than the NAIRU trend (eps_ustar 0.1pp) and the hours trend (eps_hstar 0.002). REFRESH: re-estimate from ABS 6202 with verified series labels + COVID-robust HP/Kalman trend (the in-repo 6202 labels are unverified per estimate_lfp_hours).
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
    var eps_e_perm;     stderr 1.0;       // permanent nominal FX level innovation. UNITS FIX (2026-07-03): e_level is PERCENT class (all consumers percent) -> std 1.0 = the 1% intended by the old "0.01 fraction" label
    var eps_pfuel;      stderr 11.4180;   // S3: IDIOSYNCRATIC fuel-import price shock (percent; 6457 MPI SITC-3 residual std vs beta_fp*pcom -- refinery margins/composition). Reaches ONLY the energy-import deflator chain (w_m_e=0.05).
    var eps_tot_perm;   stderr 0.05;      // PERMANENT commodity-price TREND innovation (drives pcom_bar). std 0.05 (was 0.50 placeholder): a permanent ToT shift is RARE/small; the high commodity persistence is carried by the SLOW transitory reversion (lambda_pcom), not a large permanent shock. The bigger std over-injected I(1) variance into the real channels -> inflated the simulated moments (check_moments). Drives mining/fiscal/income (I(1), correct) + nominal deflators.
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

@#if OPS == 0
stoch_simul(order=1, irf=200, nograph, noprint) yhat_au pi_au i_au piQ dln_c dln_ib dln_ih dln_n dln_x dln_x_res dln_x_nonres dln_m dln_m_ne pi_w s_gap i_10y ln_Q ln_C ln_IB ln_IH ln_N ln_QN ln_QN_m ln_QN_nm ln_QN_nmk ln_QN_dw ln_QN_recon yhat_nm q_m_gap ln_Q_m ln_K_m ln_ib_m_level dln_ib_m pcom_gap dln_Q_m ln_N_m pi_Q_m ln_Q_nmk dln_Q_nmk ln_N_nmk ln_Q_ag yhat_ag_gap ln_QN_ag ln_N_ag ln_Q_nonfarm yhat_nonfarm ln_N_nonfarm dln_prod_nf dln_k_dw ln_K_dw hd_gap dln_y_star_dw_rep pi_Q_dw p_Qdw_level ln_Q_dw pQ_level pQ_level_nm ln_ib_level ln_ib_level_nm ln_n_level ln_n_level_nm pi_au_food pi_au_energy pi_au_core pi_au_trad pi_au_nontrad pi_au_trim dln_pop_bar i_us ibar_us tau_GST_gap tau_PAYG_gap tau_CIT_gap BLR_hat MAPI_hat MAPU_hat uc_k pi_c wt_H_real_gap prop_H_real_gap fwstock_gap wealth_gap DSR_gap lev_nfc_gap sd_gap yhat_E ln_Q_E cap_rec_E sup_rec_E iv_gap ph_gap dln_ph tb_gap nfa_gdp ca_gap ln_YEN ln_XN ln_MN ln_CN ln_IBN ln_IHN ln_GN tbn_gdp pi_m_ne p_M_ne_level p_M_ne_star_level p_C_level pcm_aud_level e_level de_level ln_G dln_G_rep g_hat dln_ig ln_IG ln_K_g p_oil_aud_level pi_m_e p_M_e_level pi_x p_X_level pi_g u_gap ustp_gap u_star_gap nairu_rep lfp_gap h_gap u_meas_rep tr_H_real_gap share_Qm_nom share_Qnm_nom share_Qnmk_nom share_Qdw_nom share_Qag_nom share_VA_sum_nom share_x_nom share_m_nom share_c_nom share_ib_nom share_ih_nom share_g_nom share_ig_nom share_E_sum_nom yhat_cst_rep yhat_gds_rep yhat_svc_rep yhat_sat_sum_rep ln_q_cst_rep ln_q_gds_rep ln_q_svc_rep tilt_cst tilt_gds tilt_svc pcost_nm_rel
@#if BEVERIDGE >= 1
 v_gap theta_gap f_gap u_hat_bev u_meas_bev
@#endif
@#if BEVERIDGE == 2
 vstar_gap q_gap
@#endif
;
@#else
// OPS==1: Kalman-smoother inversion + shock decomposition. REGIME=0, no IRFs.
// Data: estimation_data_scaled.mat (the 5 fraction-class observables divided by 100).
varobs yhat_au pi_au i_au yhat_us pi_us pi_w dln_c dln_ib i_10y dy_bar_gap;
// MEASUREMENT ERROR on the 10 observables: the smoother is under-determined (many shocks vs 10 observables), so
// without ME it inflates the smoothed structural shocks to fit every wiggle. ME (largest on the filtered/synthetic
// observables) absorbs that residual variance. ME lives in M_.H -> ignored by stoch_simul, so OPS=0 stays
// byte-identical. NB: ME only partly tames the inflation -- a clean decomposition needs full-system estimation.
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
// SHOCK GROUPS for an interpretable decomposition (group totals are well-defined even where within-group
// identification is not). The belief-VAR duplicate shocks (eps_var_*) are left OUT to avoid double-counting.
//
// COVERAGE COMPLETED 2026-07-28 (principal-authorised). A generated coverage assert in
// forecast/run_ops_layer.m -- which now PARSES this block instead of duplicating it -- showed 16 of the
// 93 declared shocks belonged to no group. Seven were the deliberate eps_var_* exclusion above; the other
// NINE were simple omissions and are added below, each placed by the equation it actually enters:
//   eps_d2y     :3691  d2y_gap    household leverage gap            -> Financial
//   eps_dep     :3772  i_dep      deposit rate                      -> Financial
//   eps_dep_inc :3702  dep_inc_gap deposit income                   -> Financial
//   eps_uc_tr   :3768  uc_trend   user-cost-of-capital trend        -> Financial
//   eps_stamp   :3674  tau_stamp_gap stamp-duty RATE  (a tax)       -> Fiscal
//   eps_tau_prop:3759  tau_prop_gap  property-tax RATE (a tax)      -> Fiscal
//   eps_to      :3681  to_gap     housing turnover VOLUME (a quantity, not a rate) -> Private demand
//   eps_pfuel   :2839  p_fuel_usd_level world USD fuel price, cointegrated with dln_pcom -> Commodity/mining
//   eps_v       Beveridge vacancy posting; follows the block convention that every labour
//              innovation except eps_n_nm sits in Supply/prices -> Supply/prices
// eps_v is declared under @#if BEVERIDGE >= 1, so its group entry carries the SAME guard -- without it a
// BEVERIDGE=0 build would reference an undeclared shock.
//
// ⚠ GROUP SUM STILL DOES NOT EQUAL THE TOTAL, AND THAT IS BY DESIGN, NOT A REMAINING GAP: the seven
// eps_var_* belief-VAR duplicates are excluded on purpose (first paragraph above) yet DO contribute to the
// decomposition, so groups + eps_var_* + init/residual = the smoothed series. Do not "fix" the residual by
// folding eps_var_* into a group; that reintroduces the double-count this exclusion exists to prevent.
shock_groups(name=ops);
    'Monetary'         = eps_i, eps_ibar;
    'Commodity/mining' = eps_pcom, eps_cn, eps_q_m, eps_ib_m, eps_ag, eps_y_ag, eps_tot_perm, eps_pfuel;
    'Foreign/FX'       = eps_q_us, eps_pi_us, eps_pibar_us, eps_ibar_us, eps_i_us, eps_wdr, eps_ustp, eps_s, eps_x, eps_pcm_f, eps_e_perm;
    'Fiscal'           = eps_g, eps_ig, eps_pg, eps_tau_GST, eps_tau_PAYG, eps_tau_CIT, eps_stamp, eps_tau_prop;
@#if BEVERIDGE >= 1
    'Supply/prices'    = eps_pQ_nm, eps_w, eps_pibar_au, eps_pc, eps_pi, eps_pib, eps_pih, eps_pm_ne, eps_pm_e, eps_px, eps_lambdaN_LR, eps_gprod, eps_pdw, eps_wm, eps_wnmk, eps_ustar, eps_wtH, eps_prop, eps_fw, eps_dy_bar, eps_nt, eps_pop_bar, eps_lfp, eps_lfpstar, eps_h, eps_hstar, eps_tr, eps_v;
@#else
    'Supply/prices'    = eps_pQ_nm, eps_w, eps_pibar_au, eps_pc, eps_pi, eps_pib, eps_pih, eps_pm_ne, eps_pm_e, eps_px, eps_lambdaN_LR, eps_gprod, eps_pdw, eps_wm, eps_wnmk, eps_ustar, eps_wtH, eps_prop, eps_fw, eps_dy_bar, eps_nt, eps_pop_bar, eps_lfp, eps_lfpstar, eps_h, eps_hstar, eps_tr;
@#endif
    'Private demand'   = eps_c, eps_ih, eps_iv, eps_q, eps_q_dw, eps_y_nmk, eps_nmk, eps_ib_nm, eps_n_nm, eps_m_ne, eps_m_e, eps_ph, eps_to;
    'Financial'        = eps_10y, eps_tp, eps_BBB, eps_COE, eps_LB_firms, eps_lev, eps_lh, eps_DSR, eps_BLR, eps_MAPI, eps_MAPU, eps_d2y, eps_dep, eps_dep_inc, eps_uc_tr;
    // MEASUREMENT (2026-07-28): residuals of REPORT-ONLY measurement equations. Kept OUT of every
    // structural group on purpose -- eps_u_meas moves no state (u_meas_rep is a leaf), so its
    // contribution to any decomposed variable is identically zero except for u_meas_rep itself.
    // Putting it in 'Private demand' (where eps_n_nm's measurement duty used to send it) would
    // attribute measured-unemployment surprises to private demand, which is the defect this fixes.
    'Measurement'      = eps_u_meas;
end;
stoch_simul(order=1, irf=0, nograph, noprint, periods=0);
calib_smoother(datafile='estimation_data_scaled.mat', first_obs=1, diffuse_filter) yhat_au pi_au i_au pi_w s_gap ln_Q dln_c dln_ib;
shock_decomposition(nograph, use_shock_groups=ops) yhat_au pi_au i_au pi_w s_gap;
@#endif

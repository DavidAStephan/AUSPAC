// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC financial / FX block (register §1.-74 Phase A) — the TERM STRUCTURE the
// AUSPAC did not have, the exchange rate, and the realized law of the business user
// cost that together turn a policy innovation into an investment channel.
//
// WHY THIS BLOCK CAME NEXT, and it is a measurement not a preference. §1.-72 and
// §1.-73 both measured the same hole: a 100bp policy innovation could reach BUSINESS
// investment by no path at all. Mining's target is commodity-only (`sigma_ibm` = 0)
// and non-mining's kind-ll component is `AU_RKB_GAP`, whose law in AUSPAC was an
// AR(1) driven by its own residual — a state that is wired, weighted (pilot gate WALL
// 6 ratio 0.264) and never moves. Production's certified answer moves business
// investment −2.1568% on that shock and its 10y rises +0.2062pp; AUSPAC managed
// −0.0017%. This block supplies the missing link.
//
// THERE IS NO PAC TARGET HERE, and there should not be. Production's own long rate is
//   i_10y_eh = pv_i + tp + cp_gap        (au_pac.mod:2834)
// an EXPECTATIONS-HYPOTHESIS IDENTITY, not an error-correction block: the long rate
// is the average expected short rate plus a premium. So AUSPAC writes the identity,
// not a host. The precondition (§1.-72/§1.-73) does not apply — there is no target to
// read gap loadings off — and saying so explicitly matters, because the reflex of
// reaching for a composite target here would invent a block production does not have.
//
// THE EH WEIGHTS ARE IMPOSED, AND DERIVED RATHER THAN FITTED. Under the policy block's
// estimated AR(2) law the expected path is E_t[i_{t+h}] = e1'A^h z_t with
// z_t = [i_gap_t, i_gap_{t-1}]', so a 10-year (H=40 quarter) average rate is a FIXED
// linear function of the two states. financial.m computes those two weights from
// blocks/policy_block_report.txt and writes them here before cherrypick — no
// regression, no tuning, and they move automatically if the policy block is
// re-estimated. Coefficient policy: the term structure is a THEORY target, so it is
// imposed; the FX and user-cost speeds below are speeds, so they are estimated.
//
// ⚠ THE COMPARISON THIS SETS UP, stated before it is run. Production's `pv_i` is the
// PV of the BELIEF VAR's expected short rate at `a1_i` = 0.93, which is far more
// persistent than AUSPAC's realized AR(2) (L1 + L2 ≈ 0.66). The EH mapping is the
// same in both; the perceived persistence is not. So AUSPAC's long rate should move
// roughly a third of production's on the same shock, and if it does, that gap is
// attributable to the belief/realized wedge alone rather than to anything structural.
//
// THE TERM PREMIUM IS THE RESIDUAL, deliberately. `res_AU_I10Y` inverts on history to
// exactly the EH residual — the observed term premium — so the parity exercise, which
// zeroes every residual, delivers the PURE expectations response, and the same
// residual is the term-premium shock a future `eps_tp` parity leg needs.
//
// ⚠ R-B3(a) PROBED AND KILLED (register §1.-101, research/dd_twin_rb3a_2026-08-22/). Under
// PF the model-consistent EH object (1/40)*sum_{h=0}^{39} AU_I_GAP(+h) was built as a
// generator option (model/build_joint_mce.m, default OFF): it compiles, solves, leaves the
// PESTAR fixed point untouched, anticipates dated shocks (10y impact 0.4020 -> 0.2915 over
// k = 1..16, from 0.5149 then exactly 0) — and FAILS LEG C at 1.510e-03 against 1e-3,
// because the no-shock baseline's policy gap drifts (+2.0 %/q at Q201, D1/D3) and no
// constant terminal continuation of a drifting gap is correct. So the PERCEIVED-law EH
// weights below are the PERMANENT PF stance (option (b), §1.-89): a deliberate
// belief/realized wedge, production's insulated-belief design read one way. Re-runnable in
// one command if D1/D3 are ever paid: probes/run_rb3a_probe.m.
//
// OBJECT MISMATCH ON FX, disclosed: `AU_S_GAP` is built on the NOMINAL trade-weighted
// index (production's `s_gap` is a REAL exchange rate gap) because a real TWI needs a
// foreign price LEVEL the bridge does not carry. Sign convention is production's:
// NEGATIVE = APPRECIATION, carried in build_dbase.m in one place.

var
AU_I10Y_GAP
// ---- LADDER ROW 3.1: production's pv_i (au_pac.mod:2821-2825), the belief-companion VAR-PV of the
// policy-rate gap over AUSPAC's LIVE core states, PERCENT/q, SS 0 (deviation form); RESIDUAL-FREE.
AU_PV_I
// ---- LADDER ROW 3.2 (SOLO, 2026-09-07; extracted from apply_3_1_3_2_joint.py / STAGE_SPEC_
// 3_1_3_2_JOINT_v2.md § 1 A1 -- row 3.1's AU_PV_I is NOT built here, AU_I10Y_GAP keeps its
// pre-3.1 AR(2) law untouched): production's pv_i_uip (au_pac.mod:2864, PVMODE_iuip==0), the
// belief-companion VAR-PV literal for the UIP differential over production's INSULATED belief
// states AU_BS_* (ROW 3.2b; rows B1/B1b/B2 §1.-390..-392) plus the realised foreign/price terms,
// PERCENT/q, SS 0 (no anchor, build_pv_var.m:42). RESIDUAL-FREE.
AU_PV_I_UIP
AU_S_GAP
// ⭑⭑⭑ M4 STEP C (B4). The FX lag state, LIVE at last. It is declared by every block that
// includes the shared belief core, but NO block owned a live law for it, so `aggregate()`
// resolved it EXOGENOUS-FROM-DBASE and it was `varexo` in the joint model -- FROZEN under
// every shock. A frozen state's h contributes EXACTLY 0.000e+00 to any IRF (measured,
// probes/m4a_hprobe.m, eleven variants), and s_gap_lag carries 3.46 % of pQ_nm's belief
// vector -- MORE THAN HALF of what M4 STEP B's whole milestone bought that block.
// ⭑ THE PRECEDENT IS EXACT AND ONE FILE OVER: policy.mod:167 does this for the other core
// lag-state (AU_I_GAP_LAG = AU_I_GAP(-1)). This is not a new idiom.
AU_S_GAP_LAG
AU_RKB_GAP
// ======================================================================
// ⭑⭑⭑ M6 STAGE 5 — PRODUCTION'S FOREIGN BLOCK, SEVEN EQUATIONS, VERBATIM.
// Pre-registered in DECISION_RULE_M6S5.md. This is ledger row UP-financial (c),
// "the FOREIGN BLOCK absent (pibar_us, ibar_us, ustp_gap, pi_us, cp_gap) -- ex PD-8",
// and the reason UP-financial-null carries 123 legs with the ground "the whole shock is
// a NULL PORT until the UIP foreign leg ports".
// ⛔ THEY ARE LANDED WITH THE alpha_s_pi LEG BELOW AND NOT BEFORE IT. Their only LIVE
// AUSPAC reader is AU_S_GAP; without that leg all seven are inert, and porting an inert
// state is the wired-but-weightless class this programme guards against. No smaller unit
// closes -- the M5 STEP B+C precedent, for the same reason.
AU_PIBAR_US
AU_IBAR
AU_IBAR_US
AU_USTP_GAP
AU_PI_US_GAP
AU_PI_US
AU_I_US
// ======================================================================
// ⭑⭑⭑ M6 STEP `s_bar` — PRODUCTION'S RER TREND, au_pac.mod:2381, VERBATIM.
// Pre-registered in DECISION_RULE_M6_SBAR.md. ONE equation, no new data.
// ⛔ IT IS INERT IN THE MODEL AND THAT IS THE POINT, NOT A DEFECT. Production's ONLY
// readers of s_bar are e_level (:2623) and de_level (:2632), and BOTH are spine-blocked
// (§1.-193: e_level error-corrects to pQ_level_nm_cyc under PPPANCHOR=1). So there is no
// live AUSPAC reader to manufacture, and porting one would be the wired-but-weightless
// class this programme guards against.
// ⭐ WHAT IT DOES PAY IS THE **REPORTED** OBJECT. The certificate's real_exchange_rate_pct
// column is `100*s_gap + s_bar` — read at the generator, make_shock_csvs.m:128, not
// carried from a comment — while AUSPAC's leg map (parity/shock_legs.m) was AU_S_GAP
// ALONE. AUSPAC has been scoring a DIFFERENT OBJECT than the certificate on that leg
// for the whole equivalence programme. This equation is the missing term.
// ⛔ NOT the FX legs in dln_x (:2967) — production reads its own STATIONARY s_gap there,
// and AUSPAC's au_x_fx leg is already a faithful 1:1 port. Adding s_bar to it would be
// a defect. See DECISION_RULE_M6_SBAR.md §5 for the three-row scoping.
AU_S_BAR
// ======================================================================
// ⭑⭑⭑ M6 STAGE 7 STEP A — THE DOMESTIC RATE CHAIN. Pre-registered in
// DECISION_RULE_M6_S7A.md. au_pac.mod:2260 and :3199.
// ⭐ i_au = i_gap + ibar IS A PURE IDENTITY AND BOTH INPUTS WERE ALREADY HERE --
// AU_I_GAP from the policy block and AU_IBAR ported at M6 STAGE 5. financial.m's own
// report called AU_IBAR "INERT BY CONSTRUCTION (its reader i_au is blocked)"; that is
// what this equation unblocks, and the sentence is corrected there.
// ⛔⛔ i_lh DROPS PRODUCTION'S i_10y LEG, AND THE DROP IS LICENSED BY A MEASUREMENT AND A
// CLOSED RULING, NOT BY CONVENIENCE. Production writes
//     i_lh = rho_lh*i_lh(-1) + (1-rho_lh)*(omega_lh*i_au + (1-omega_lh)*i_10y + spread_lh)
// and omega_lh = 1 IN THE COMPILED MODEL, so (1-omega_lh)*i_10y is multiplied by EXACTLY
// ZERO. ⭑ §6 trap 11 says a structural zero is WRITTEN OUT AND ASSERTED -- but only when
// BOTH its objects exist, and production's i_10y LEVEL does not exist in AUSPAC and
// cannot: i_10y IS i_10y_eh exactly (chi_i10y_u = chi_i10y_pv = 0), and i_10y_eh is the
// CLOSED R-B3 RULING (§1.-89, KILLED at K6 §1.-101). So the leg is DROPPED and
// au_omega_lh == 1 is asserted live in financial.m -- if production ever moves it, the
// AUSPAC breaks loudly instead of silently mis-weighting the anchor.
// ⚠ CONTRAST, and it is the reason both idioms appear in this step: alpha_ph_y = 0 in the
// house-price equation IS written out and asserted, because AU_Y_GAP exists.
AU_I_AU
AU_I_LH
// ---- M6 STAGE 7 STEP F: production's cost-of-equity spread (au_pac.mod:2838).
AU_S_COE_GAP
// ---- M6 STAGE 7 STEP H (au_pac.mod:2819, :2842, :2851, :2941) ----
AU_TP_GAP
AU_LEV_NFC_GAP
AU_I_COE_GAP
AU_NFA_BAR
// ---- LADDER ROW 3.7 (2026-09-12; R32): production's NFA block, au_pac.mod:2934-2938 -- the trade-balance gap
// and foreign dividend outflow (PERCENT of GDP per quarter) and the NIIP/GDP gap accumulator (PERCENT of GDP).
AU_TB_GAP
AU_INC_OUT_GAP
AU_NFA_GDP
// ---- PHASE F (2026-09-22): production's two external REPORTING gaps, constructible since N2.1 built their inputs.
AU_CA_GAP
AU_GNI_GAP
AU_FEER_L   // ROW N4.2: the SMOOTHED fundamental the FEER leg reads (FRACTION; zero on history)
// ---- M6 STAGE 7 STEP I: the two corporate credit spreads (au_pac.mod:2845, :2848).
AU_S_LB_GAP
AU_S_BBB_GAP
// ---- LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md): production's rp_k (au_pac.mod:2777),
// the relative price of business capital goods, p_IB_level - pQ_level_nm, PERCENT, SS 0. A RESIDUAL-FREE
// identity (Check H reads it); the argument of the user cost's chi_rpk leg below and, later, of cg_k (row 2.4c).
AU_RP_K
// ---- LADDER ROW 2.4c: production's cg_k (au_pac.mod:2780), the SMOOTHED expected capital gain on business
// capital, PERCENT/q, SS 0. RESIDUAL-FREE (production has no eps on it); its history is generated by THIS law.
AU_CG_K
// ======================================================================
;

varexo
AU_PITAR_EFF   // ROW N3.4: the PERCEIVED target deviation (policy block), %/q -- IDENTICALLY ZERO in history and on every baseline
AU_I_GAP
AU_PIBAR
AU_PCOM_L
AU_PCOM_BAR
AU_PCOM_AUD_BAR
AU_PCOM_AUD_EQ
AU_WDR_DD   // ROW N4.2: the FEER's fundamental, supply.mod:577 (de-drifted world demand; FRACTION) -- a FOREIGN READ, hence varexo here
res_AU_I10Y
res_AU_S_GAP
res_AU_RKB_GAP
// ---- M6 STAGE 5 ----
// ⚠ AU_YHAT_US is AUSPAC's PERCENT copy of production's FRACTION yhat_us -- the belief
// core's own declaration says so (belief_core_decl.inc). Every coefficient that multiplies
// it below therefore carries a VISIBLE /100, and a leg without one is a 100x error.
AU_YHAT_US
AU_PI_GAP
res_AU_PIBAR_US
res_AU_IBAR
res_AU_IBAR_US
res_AU_USTP_GAP
res_AU_PI_US_GAP
res_AU_I_US
AU_WDR_DD_BAR   // ROW N4.2: the FEER's REFERENCE -- equal to AU_WDR_DD on history, held at launch on the projection (NOT res_: never zeroed)
AU_ELS_L      // ROW XC (R429a, register §1.-1161): domestic effective labour (supply.mod), a FOREIGN READ -- the FEER's relative-supply leg
AU_QM_TREND   // ROW XC (R429a): the deterministic capacity trend (exogenous), foreign read -- the leg reads AU_ELS_L - AU_QM_TREND, flat on the BGP
AU_ELSQ_BAR   // ROW XC (R429a): the leg's REFERENCE -- equal to AU_ELS_L - AU_QM_TREND on history, held at launch on the projection (the AU_WDR_DD_BAR idiom)
// ---- M6 STAGE 7 STEP A ---- (AU_I_AU is an IDENTITY and carries NO residual)
res_AU_I_LH
res_AU_S_COE   // M6 STAGE 7 STEP F -- production's eps_COE
// ---- M6 STAGE 7 STEP H ----
AU_Y_GAP
res_AU_TP
res_AU_LEV
// ---- M6 STAGE 7 STEP I -- production's eps_LB_firms / eps_BBB
res_AU_S_LB
res_AU_S_BBB
// ---- LADDER ROW 2.4b: three FOREIGN reads (trap 35/41 -- a block compiles against its OWN .mod, so a
// series another block owns is declared varexo here even though its owner cherrypicks it): the two
// price LEVELS prices.mod builds ([A2a] AU_P_QNM_L, the ruled DFD-IPD substitute on the launch base;
// AU_P_IB_L, production's p_IB_level on the ECM-zero-at-launch base) and fiscal.mod's CIT-rate gap.
// ⛔ THIS IS WHY THE BLOCK RUNS AT PILOT 7c-ii, AFTER PRICES: dyn_ols parses the .mod (trap 17).
AU_P_IB_L
AU_P_QNM_L
AU_P_STAR_L   // ROW PC0-prime (register 1.-564): AU_RP_K compares ACTUAL levels
AU_TAU_CIT_GAP
// ---- LADDER ROW 3.2b: AU_PV_I_UIP's eleven BELIEF slots read production's insulated belief states
// AU_BS_* (endogenous in the joint model, cherrypicked from consumption.mod) -- declared here as
// foreign reads only (trap 35/41), plus the two REALISED terms this block never read before.
// AU_BS_G_GAP is the b_g_gap slot: FROZEN at 0 (never fired; the AU_G_GAP freeze stands).
AU_BS_G_GAP
AU_BS_S_GAP
AU_BS_S_GAP_LAG
AU_BS_YHAT_NM
AU_BS_QM_GAP
AU_BS_YHAT_NMK_GAP
AU_BS_YHAT_DW_GAP
AU_BS_I_GAP
AU_BS_PI_GAP
AU_BS_U_GAP
AU_BS_YHAT_US
AU_PI_M
AU_DPCOM
// ---- LADDER ROW 3.7 / ROW N2.1: the NFA block's reads from the trade and supply blocks (foreign reads only, trap 35/41),
// and one residual per new law (production has none; calibrateresiduals needs them -- histories: ruling R36).
AU_X_GAP
AU_M_O
AU_M
AU_QM_GAP
AU_SHE_X               // ROW NL6-C1b: nominal export share of GDP -- varexo HERE only because financial.mod's
                       // OWN equations never define it (the AU_YEN precedent, fiscal.mod:204); identities/model.inc
                       // ALREADY carries AU_SHE_X=AU_EN_X/AU_YEN, so aggregate.m makes it ENDOGENOUS at the
                       // joint-model level regardless of this declaration. The FIRST such block-local read
                       // inside financial.mod itself (SPEC_NL6-C.md sec6.4/C-NL6-8)
AU_SHE_M               // ROW NL6-C1b: nominal import share of GDP -- ditto (identities/model.inc's own
                       // AU_SHE_M=AU_EN_M/AU_YEN)
res_AU_TB_GAP
res_AU_INC_OUT_GAP
res_AU_NFA_GDP
res_AU_NFA_BAR
;

parameters
au_s_rho
au_s_uip
au_s_mom      // ROW RX1 (R409): the RBA momentum coefficient on d(AU_S_GAP + AU_S_BAR)(-1)
au_s_tot
au_rkb_i10y
au_rkb_ar_L1
au_rkb_fisher
au_pi_ss
// ---- LADDER ROW 2.4b: the two non-credit user-cost coefficients, DERIVED in financial.m (see the
// AU_RKB_GAP comment block): au_rkb_rpk = (1 - au_rkb_ar_L1)*chi_rpk*uc_k_ss, au_rkb_cit = (1 - au_rkb_ar_L1)*alpha_CIT.
au_rkb_rpk
au_rkb_cit
// ROW 2.4b ADDENDUM A1: the re-centring constant of AU_RP_K (the family's two levels sit on DIFFERENT bases;
// SET from the data in financial.m and its algebra asserted there; the au_q_gap_launch / P57 idiom).
au_rpk_launch
// ---- LADDER ROW 2.4c: au_rho_cg = rho_cg, SET in financial.m (ROW UC1, R152: ECB-MC's class value 0.975; production's 0.85, au_pac.mod:1236);
// au_rkb_cgk = (1 - au_rkb_ar_L1)*(1 - delta_k), DERIVED in financial.m (dyn_ols refuses a product of two
// parameters in a fixed term, parse_ols_style_equation.m:267) -- ONE name, asserted at its LR gain.
au_rho_cg
au_rkb_cgk
// ---- M6 STAGE 5: production's foreign block + the alpha_s_pi leg. Placeholders only --
// financial.m overwrites every one from model_object.json and asserts each to 1e-12.
au_lam_pibarus
au_piss_us
au_lam_ibar_dom
au_iss_dom
au_lam_ibarus
au_iss_us
au_rho_ustp
au_lambda_pi_us
au_kappa_pi_us
au_alpha_i_us
au_beta_i_us
au_s_pi
// ---- M6 STEP `s_bar` ----
// ⭑ NAME CHECKED IN BOTH DIRECTIONS AGAINST ALL 529 COMPILED AUSPAC PARAMETERS BEFORE IT WAS
// CHOSEN (G18 / Check D): `au_theta_rer_com` neither contains nor is contained in any of
// them. dyn_ols resolves parameters by SUBSTRING (parse_ols_style_equation.m:322, strfind),
// so a containment either way hands an OLS equation a vector where it expects a scalar —
// and §1.-194 measured that the CRASH is the lucky case.
au_theta_rer_com
au_theta_feer au_rho_wdrcap   // ROW N4.2: theta DERIVED in financial.m (feer_theta.m); rho_wdrcap READ (ALSO declared in supply.mod -- the au_pcom_norm multi-block pattern)
// ---- M6 STAGE 7 STEP A: the domestic rate chain. All READ from model_object.json by
// financial.m and asserted to 1e-12. Names checked in BOTH directions against all
// compiled AUSPAC parameters AND against each other before they were chosen (G18/Check D).
au_rho_lh
au_spread_lh
au_omega_lh
// ---- M6 STAGE 7 STEP F. READ from model_object.json by financial.m, asserted to 1e-12.
au_rho_coe
au_s_coe_ss
// ---- M6 STAGE 7 STEP H. READ from model_object.json by financial.m, asserted to 1e-12.
// ⭑ au_i_ss and au_pcom_norm are ALSO declared in fiscal.mod — the multi-block pattern
// au_g_y already uses across three files. Both blocks set them from the SAME source
// (the compiled model / mean(AU_PCOM_L)), so they cannot silently diverge.
au_rho_tp au_beta1_tp au_beta2_tp au_rho_lev au_alpha_lev_y
au_theta_nfa au_chi_nfa_i au_phi_fo au_wqn_m au_omega_coe
au_i_ss au_tp_ss au_pcom_norm au_pcom_aud_norm
// ---- LADDER ROW 3.7. READ from model_object.json by financial.m, asserted to 1e-12; au_s_nfa = (1-rho_s)*alpha_s_nfa.
au_s_nfa au_nfa_reval au_w_x au_w_x_res   // ROW NL6-C1b: au_w_m REMOVED here -- no equation in this file
                                          // reads it any more (the old TB_GAP law, just replaced); supply.mod
                                          // keeps its own independent copy (CALIBRATED 0.23), untouched
// ---- M6 STAGE 7 STEP I. READ from model_object.json by financial.m, asserted to 1e-12.
au_rho_lb au_kappa_lev_lb au_rho_bbb au_kappa_lev_bbb
;

// M6 STAGE 7 STEP F placeholders -- financial.m overwrites both from the compiled model.
au_rho_coe = 0.92;
au_s_coe_ss = 0.8;

// M6 STAGE 7 STEP H placeholders — financial.m overwrites every one from the compiled model.
au_rho_tp = 0.8807; au_beta1_tp = 0.0; au_beta2_tp = 0.3;
au_rho_lev = 0.934; au_alpha_lev_y = 0.4971;
au_theta_nfa = 0.025; au_chi_nfa_i = 0.5; au_phi_fo = 0.7; au_wqn_m = 0.118;
au_omega_coe = 0.15; au_i_ss = 1.0491; au_tp_ss = 0.3; au_pcom_norm = 0.0; au_pcom_aud_norm = 0.0;
au_theta_feer = 0.0; au_rho_wdrcap = 0.90;   // ROW N4.2: cold-build placeholders, SET in financial.m
// LADDER ROW 3.7 placeholders -- financial.m overwrites every one from the compiled model.
au_s_nfa = 0.0001899; au_nfa_reval = 0.45; au_w_x = 0.25; au_w_x_res = 0.515788;   // ROW NL6-C1b: au_w_m
  // placeholder REMOVED here (declaration removed above)

// M6 STAGE 7 STEP I placeholders — financial.m overwrites all four from the compiled model.
au_rho_lb = 0.7997; au_kappa_lev_lb = 0.0115; au_rho_bbb = 0.7611; au_kappa_lev_bbb = 0.0191;

// IMPOSED, overwritten by financial.m with the expectations-hypothesis weights
// derived from the policy block's estimated AR(2). The values here are placeholders
// and are asserted against in the block report.
// ---- M6 STAGE 5 placeholders (financial.m overwrites and asserts every one) ----
au_lam_pibarus = 0.93;
au_piss_us        = 0.5;
au_lam_ibar_dom     = 0.985;
au_iss_dom            = 1.0491;
au_lam_ibarus  = 0.985;
au_iss_us         = 0.625;
au_rho_ustp        = 0.9;
au_lambda_pi_us    = 0.6529;
au_kappa_pi_us     = 0.0131;
au_alpha_i_us      = 1.5;   // ROW MC2 (register 1.-1222): IMPOSED, the Taylor principle (financial.m sets it); [superseded] the ported 0.5
au_beta_i_us       = 0.5;
au_s_pi            = 0.01;

// P65: PLACEHOLDERS — every FX coefficient is OVERWRITTEN by financial.m from
// model_object.json. The unit bridge is in ONE place and is visible: production's `s_gap`
// is FRACTION (a log deviation) and AUSPAC's AU_S_GAP is PERCENT (100*log), so every
// coefficient carries x100 on the s side; a regressor that is itself 100x production's
// (the commodity gap) carries a SECOND x100. Two-class doctrine, no implicit rescales.
au_s_rho     = 0.775;  // PORTED from rho_s
au_s_mom     = 0;      // ROW RX1: placeholder; ESTIMATED in financial.m with au_s_rho at the ruled 0.775 (R273)
au_s_uip     = 0.0185; // PORTED from alpha_s_uip (au_pac.mod:2878); the x100 class bridge is
                        // VISIBLE on the variable (100*AU_PV_I_UIP, A8/A9 below), not here.
                        // [superseded 2026-09-07, LADDER ROW 3.2 (SOLO): the 1.00 placeholder
                        // was overwritten by financial.m's P64 calibration to 0.3400358480 --
                        // both the placeholder and the calibration are RETIRED with this port.]
au_s_tot     = 3.00;   // PORTED from beta_s_tot x100 x100
au_rkb_i10y  = 0.50;
au_rkb_ar_L1 = 0.50;
// P67B: production's Fisher coefficient on pibar_au is EXACTLY 1 (read off au_pac.mod:2774,
// not fitted); au_pi_ss is READ from pi_ss_au by financial.m. Placeholders only.
au_rkb_fisher = 0.7722;   // placeholder; SET by financial.m as 1 - au_rkb_ar_L1 (P67D)
au_pi_ss      = 0.625;
// LADDER ROW 2.4b placeholders; SET by financial.m inside the OLS fixed point from chi_rpk, uc_k_ss, alpha_CIT (READ).
au_rkb_rpk    = 1.90;     // = (1 - au_rkb_ar_L1)*chi_rpk*uc_k_ss
au_rkb_cit    = 2.71;     // = (1 - au_rkb_ar_L1)*alpha_CIT
au_rpk_launch = 0.0;      // SET by financial.m: (AU_P_IB_L - AU_P_QNM_L) at the family's launch quarter (ADDENDUM A1)
au_rho_cg    = 0.85;      // placeholder; SET by financial.m to 0.975 (ROW UC1, R152: ECB-MC's class calibration; production's 0.85 kept for provenance)
au_rkb_cgk   = 0.78;      // placeholder; SET inside the OLS fixed point as (1 - ar)*(1 - delta_k)

model;

  // THE TERM STRUCTURE. Expectations hypothesis: the 10-year rate gap is the average
  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.
  // ⭐⭐⭐ ROW 7.6 (2026-09-12): `+ AU_TP_GAP`, PRODUCTION'S OWN TERM, PORTED.
  // ⛔ UNTIL THIS ROW `eps_tp` REACHED NOTHING. res_AU_TP fed AU_TP_GAP and NO EQUATION READ
  //    AU_TP_GAP -- row 5.1 refused the term-premium half of its ask on that exact ground
  //    ("res_AU_TP is structurally inert", ROW_5.1.md). So the arm was not unscored, it was
  //    UNSCOREABLE, and driver §1.1 needs twelve arms to score. This is Check J's own pattern
  //    one step further out: not a channel multiplied by zero, but a state READ BY NOBODY.
  // PRODUCTION, term for term (au_pac.mod:2833):
  //    i_10y_eh = pv_i + tp + cp_gap + eps_10y      with SS  i_10y_eh = i_ss + tp_ss (:3557)
  // so in DEVIATIONS every constant cancels and the EH long rate is <pv_i analogue> + tp gap.
  // AUSPAC's AU_I10Y_GAP was the pv_i analogue ALONE -- this file's own comment at the
  // AU_I_COE_GAP block says so ("the analogue of pv_i alone").
  // ⛔ `cp_gap` IS NOT ADDED. AUSPAC carries no sovereign-premium state, and minting one is a
  //    different row; its absence is a disclosed gap, not an oversight.
  // ⛔ NO BRIDGE, AND THAT IS A CLAIM ABOUT BOTH SIDES. AU_I10Y_GAP is PERCENT; AU_TP_GAP's LIVE
  //    drivers are AU_USTP_GAP (PERCENT, SS = 0 -- see the AU_TP_GAP block below) and res_AU_TP.
  //    Its third driver au_beta1_tp*AU_Y_GAP(-1) WOULD need one (AU_Y_GAP is FRACTION), and
  //    au_beta1_tp = 0 -- Check J's founding case, asserted still-zero in financial.m. A /100 or
  //    *100 on this line would be the error.
  // ⭑⭑⭑ LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): [superseded 2026-09-04, row 3.1] the two
  // lines just above this restated ("Expectations hypothesis: the 10-year rate gap is the average
  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.") described the
  // AR(2)-DERIVED EH approximation (the two now-RETIRED EH-weight parameters, financial.m's weights
  // off the policy block's own-lag persistence). AU_PV_I REPLACES that approximation with production's own belief-companion VAR-PV
  // LITERAL (au_pac.mod:2821-2825, PVMODE_i==0), kappa_10 = 0.97, PORT (bit-equal coefficients on
  // production's own Phi -- ROUTE T's class, consumption.mod:593-599, is the precedent that a recompute
  // over AUSPAC's own core reproduces this literal to 4.9e-13 rather than needing one; a recompute
  // here is a probe, not this stage). SS-EXACT DEVIATION FORM: AU_PV_I -> 0 at SS because every gap
  // state -> 0, AU_IBAR -> au_iss_dom (so (AU_IBAR(-1)-au_iss_dom) -> 0), AU_PI_M -> au_pi_ss (so its
  // leg -> 0), and AU_DPCOM -> 0.
  //
  // FIVE BRIDGES, VISIBLE ON THE VARIABLE (Check B's BRIDGE_CONST idiom, the AU_PV_YH precedent,
  // consumption.mod:611-615): AU_S_GAP, AU_S_GAP_LAG /100 (AUSPAC PERCENT, production FRACTION
  // b_s_gap/b_s_gap_lag); AU_U_GAP /100 (AUSPAC pp, production FRACTION b_u_gap); AU_YHAT_US /100 (AUSPAC
  // PERCENT copy, production FRACTION b_yhat_us, build_dbase.m:361); AU_DPCOM *100 (AUSPAC FRACTION,
  // production PERCENT dln_pcom, build_dbase.m:939). NO BRIDGE on the other nine, ASSERTED AS AN
  // ABSENCE (not implied by silence): AU_G_GAP, AU_YHAT_NM, AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP,
  // AU_I_GAP, AU_PI_GAP, AU_IBAR (deviation only, no scale), AU_PI_M (deviation only, no scale).
  //
  // piQ REFUSED: production's -0.000021340868*(piQ(-1)-pi_ss_au) leg (0.00028 % of Sigma|coef|, <=
  // 8.5e-6 pp ann on the leg) is a DATA blocker -- belief_core_decl.inc names it: AUSPAC's AU_PQ is
  // au_cpi, not a non-mining VA deflator. Dropped, not zeroed-and-hidden.
  //
  // THE LIVE-VS-BELIEF SUBSTITUTION IS INHERITED, NOT INTRODUCED -- exactly what AU_PV_YH already does
  // (consumption.mod:639-644): production's pv_i reads the insulated b_* shadows -- [superseded] 'AUSPAC carries none'; rows B1/B1b/B2 simulate them and ROW 8.2 reads them (AU_BS_*)
  // (Design II, Check C NC4), so AU_PV_I reads AUSPAC's LIVE states of the same name.
  //
  // NEW DISCLOSURE, the s_gap RESONANCE: production's insulation partly kills the i_gap -> pv -> s_gap
  // loop (build_pv_var.m:86); AUSPAC closes it at lag 1, gain au_s_uip*0.008339733193/100 (ROW BV2, register 1.-1240: the adopted core's
  // AU_PV_I loading on AU_BS_S_GAP; 1.54e-6 at au_s_uip 0.0185)
  // per quarter of policy gap -- stated with the number, tested by the PILOT/BGP walls, not tuned.
  //
  // ⭐ CORRECTED 2026-09-13 (row 8.2, after Check T failed this claim). [superseded] "STILL NOT
  // WIRED: AU_TP_GAP / AU_CP_GAP into AU_I10Y_GAP" -- HALF of that is now false: ROW 7.6 (2026-09-12)
  // wired AU_TP_GAP, and the law three lines below reads `AU_PV_I + AU_TP_GAP + res_AU_I10Y`, which is
  // production's own `i_10y = pv_i + tp + cp_gap` (au_pac.mod:1263) minus the foreign half.
  // ⛔⛔ STILL NOT WIRED: AU_CP_GAP -- and a FIRST correction of this line was ALSO WRONG and was
  // caught by Check T on the very next run. I wrote "which AUSPAC does not carry (foreign,
  // disclosed)". FALSE: AUSPAC DOES carry it -- `fiscal.mod:653-654`, its own AR law
  // `AU_CP_GAP = au_rho_cp*AU_CP_GAP(-1) + ...`, and it is in the joint model. What is true is only
  // that NOTHING WIRES IT INTO AU_I10Y_GAP. The original line's stated reason (it "would double-count
  // res_AU_I10Y, which inverts to exactly tp + cp_gap") is NOT re-adjudicated here -- row 7.6 wired
  // AU_TP_GAP against that same reasoning, so whether it still holds for cp_gap is an OPEN question
  // and is filed, not answered. The R-B3(a) forward branch stays OFF (build_joint_mce.m,
  // FIN_DEFAULT = false).
  [name='AU_PV_I']
  // ROW BV2 (programme OB, register 1.-1238): re-derived on the re-estimated belief core, set A (build/BV/probes/bv_pv.m; auspac/blocks/belief_literals.json)
  AU_PV_I = +0.221428039226*AU_BS_G_GAP(-1)
          + 0.008339733193*(AU_BS_S_GAP(-1)/100)
          - 0.035111415714*(AU_BS_S_GAP_LAG(-1)/100)
          + 1.588997594551*AU_BS_YHAT_NM(-1)
          + 0.048497762024*AU_BS_QM_GAP(-1)
          + 0.057233849249*AU_BS_YHAT_NMK_GAP(-1)
          + 0.097219283999*AU_BS_YHAT_DW_GAP(-1)
          + 0.190559647313*AU_BS_I_GAP(-1)
          + 0.027600663606*AU_BS_PI_GAP(-1)
          - 6.121115203410*(AU_BS_U_GAP(-1)/100)
          + 0.272849222121*(AU_BS_YHAT_US(-1)/100)
          + 1.000000000000*(AU_IBAR(-1) - au_iss_dom)
          + 0.000659332164*(AU_PI_M(-1) - au_pi_ss)
          + 0.000247448212*(100*AU_DPCOM(-1));

  [name='AU_I10Y_GAP']
  AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res_AU_I10Y;   // ROW 7.6's premium KEPT (au_pac.mod:1263)

  // THE EXCHANGE RATE. Persistent, and appreciating when the long rate rises — the
  // UIP leg, ESTIMATED. Sign: AU_S_GAP negative = appreciation, so a positive
  // au_s_uip is the economically expected sign and the fx_ok wall tests it on the
  // simulated IRF rather than on the coefficient (a wrong sign passed every
  // magnitude gate in production once already).
  // ⭑ P65 (R4 §3; rule DECISION_RULE_P65_P66.md): PRODUCTION'S OWN s_gap EQUATION
  // (au_pac.mod:2878), term for term. Until P65 this was a one-driver AR — the ledger's
  // C-1 "FX object ... one driver" — and §1.-154 measured it owning the eps_wdr/RER DEFECT.
  //   s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap - pi_us_gap)
  //         - beta_s_tot*pcom_gap - alpha_s_rlong*(real 10y AU - real long US) - ... nfa
  // THE MAP, every value READ from model_object.json by financial.m (never typed):
  //   rho_s         0.775    -> au_s_rho    1:1 (a persistence, unit-free)
  //   alpha_s_uip   0.0185   -> au_s_uip ⭐⭐⭐ PORTED, LADDER ROW 3.2 (2026-09-07, SOLO).
  //                                         [superseded 2026-09-07] the paragraph that stood here
  //                                         said "NOT PORTED (S-3)" because pv_i_uip was a
  //                                         belief-VAR PV literal AUSPAC did not carry. It now
  //                                         does: AU_PV_I_UIP (A9, below) is that exact literal
  //                                         over the INSULATED belief states AU_BS_* (row 3.2b), and au_s_uip is
  //                                         RE-PORTED to alpha_s_uip = 0.0185 with the x100 class
  //                                         bridge VISIBLE on the variable (A8): -au_s_uip*(100*
  //                                         AU_PV_I_UIP). AU_I10Y_GAP remains the DIFFERENT
  //                                         object alpha_s_rlong's AU half would read (row 3.3,
  //                                         not yet ported) -- no double-count either way.
  //   alpha_s_pi    0.01     -> ⛔ NOT PORTED (S-3). It multiplies (pi_au_gap - pi_us_gap), a
  //                                         DIFFERENTIAL; AUSPAC carries the AU half only, and a
  //                                         coefficient fitted on a difference applied to one side
  //                                         OVER-WEIGHTS it (rule P65 §5).
  //   beta_s_tot    0.0003   -> au_s_tot    x100 x100 on (AU_PCOM_L - AU_PCOM_BAR): the LHS
  //                                         bridge AND the regressor bridge, because the
  //                                         AUSPAC's commodity gap is FRACTION where
  //                                         production's pcom_gap is PERCENT       = 3.00
  //   alpha_s_rlong 0.02     -> ⛔ NOT PORTED (S-3). Same class: it multiplies the AU MINUS US
  //                                         real long rate. P65 pass 2 PRICED the error — imposing
  //                                         it on the AU half alone drove the free contemporaneous
  //                                         rate coefficient to -2.74 at t = -3.34, i.e. the data
  //                                         rejects the imposition (rule P65 §5). The register
  //                                         forbids imposing against a significant estimate.
  //   alpha_s_nfa   0.000844 -> [superseded] "S-3, NOT PORTED: AUSPAC carries no NFA stock". LADDER ROW 3.7:
  //                                         PORTED -- au_s_nfa = (1-rho_s)*alpha_s_nfa on (AU_NFA_GDP(-1) -
  //                                         AU_NFA_BAR(-1)), x100 S_BRIDGE; the stock is [H5] below
  // ⭑⭑⭑ M6 STAGE 5 FALSIFIED THE SENTENCE THAT STOOD HERE. [superseded] "ABSENT AND
  // DISCLOSED, all foreign: pi_us_gap, the US real-long leg (ibar_us, ustp_gap, pi_us) and
  // cp_gap/i_ss/tp_ss. AUSPAC's legs are the DOMESTIC halves of production's
  // differentials, which is the ledger's 'foreign rate absent (ex PD-8)' row, unchanged."
  // ⇒ SIX OF THOSE SEVEN NOW EXIST as production's own equations, declared and written
  // above: AU_PI_US_GAP, AU_IBAR_US, AU_USTP_GAP, AU_PI_US, AU_IBAR (i_ss) and AU_PIBAR_US.
  // ⛔ STILL ABSENT: cp_gap (the sovereign premium -- STAGE 7, it is driven by w_G/b_G) and
  // tp_ss (it belongs to the term-premium object tp, which is the CLOSED R-B3 ruling).
  // ⚠ SO THE alpha_s_pi LEG IS NO LONGER A DOMESTIC HALF: it is production's exact
  // differential. The alpha_s_rlong leg still is a half, for the reasons in financial.m.
  // SIGN: AU_S_GAP < 0 is an APPRECIATION, so a rise in the domestic rate must LOWER it —
  // the fx_ok wall tests that on the simulated IRF, never on the coefficient (§1.-60: a
  // wrong sign passed every magnitude gate in production once already).
  // ⭑⭑⭑ M6 STAGE 5: THE alpha_s_pi LEG IS LIVE, AND IT IS THE FIRST OF PRODUCTION'S FIVE
  // s_gap LEGS THE AUSPAC CARRIES AS AN EXACT DIFFERENTIAL. production writes
  // alpha_s_pi*(pi_au_gap - pi_us_gap) with alpha_s_pi = 0.01; pi_au_gap = pi_au - pibar_au
  // (au_pac.mod:2265) and AUSPAC's AU_PI_GAP is that shape term for term, while
  // AU_PI_US_GAP below is production's own pi_us_gap. ⇒ BOTH HALVES ARE PRODUCTION'S OBJECTS
  // AND THERE IS NO SUBSTITUTION ANYWHERE IN THIS LEG. Both PERCENT, so NO bridge.
  // ⭑ P65 §5's refusal does NOT bind here and the distinction matters: it priced imposing
  // a DIFFERENTIAL coefficient on the AU HALF ALONE (alpha_s_rlong, t = -3.34). This leg's
  // other half now exists, so it is a port, not an imposition on half an object.
  // ⛔ alpha_s_rlong IS STILL NOT PORTED, and M6 STAGE 5 did not change that: its AU half
  // needs i_10y_eh, which is a CLOSED RULING (R-B3 §1.-89, RB3A KILLED at K6 §1.-101 --
  // option (b), the perceived-AR sum, is the recorded PERMANENT stance), plus cp_gap
  // (STAGE 7) and pi_c (spine-blocked, §1.-193). See the block report.
  // ⭑⭑⭑ LADDER ROW 3.2 (SOLO, 2026-09-07; STAGE_SPEC_3_1_3_2_JOINT_v2.md § 1 A9, applied
  // standalone -- row 3.1's AU_PV_I is NOT built here): production's pv_i_uip (au_pac.mod:2864,
  // PVMODE_iuip==0), beta_uip = 0.92, flow selector e_{i_gap}, NO ANCHOR -> SS 0
  // (build_pv_var.m:42). Construction MINUS h_us = wt*e_us'((I-beta*Phi)^{-1}-I) (e_us(pi_us_gap)=
  // e_us(yhat_us)=0.5, build_pv_var.m:69-74), PLUS one contemporaneous REALISED term
  // -0.08*(i_us-ibar_us) (:75). Sixteen production terms; AUSPAC writes FIFTEEN (piQ dropped,
  // 0.00026 %% of Sigma|coef| = 11.133936).
  //
  // FIVE BRIDGES, VISIBLE ON THE VARIABLE (Check B's BRIDGE_CONST idiom, the AU_PV_YH precedent,
  // consumption.mod:611-615): AU_BS_S_GAP, AU_BS_S_GAP_LAG /100; AU_BS_U_GAP /100; AU_BS_YHAT_US /100;
  // AU_DPCOM *100. ASSERTED ABSENCE on the other ten: AU_BS_G_GAP (frozen at 0, contributes 0),
  // AU_BS_YHAT_NM, AU_BS_QM_GAP, AU_BS_YHAT_NMK_GAP, AU_BS_YHAT_DW_GAP, AU_BS_I_GAP, AU_BS_PI_GAP, AU_PI_M
  // (deviation only, no scale), and NAMED separately: NO bridge on AU_PI_US_GAP(-1) (both
  // PERCENT/q) or on (AU_I_US - AU_IBAR_US) (equal SS, SS-exact by construction, not a bridge).
  //
  // ROW 3.2b: THE SUBSTITUTION IS REMOVED, NOT DISCLOSED. production's pv_i_uip reads the INSULATED
  // b_* shadows (precisely to kill the i_gap -> pv -> s_gap resonance, build_pv_var.m:86); the eleven
  // belief slots below now read those states (AU_BS_*), so the resonance is cut the way production
  // cuts it, and the realised u_gap overshoot that carried 87 percent of 3.2's eps_g/RER flip (M11) is gone.
  //
  // AU_PV_I_UIP(Q1) = 0 on every AUSPAC shock: both foreign inputs (AU_I_US, AU_IBAR_US) move only
  // via lagged/contemporaneous states that are themselves 0 at Q1 by their own laws, so the price
  // leg (au_s_pi*(AU_PI_GAP-AU_PI_US_GAP)) is the ONLY Q1 term in AU_S_GAP once this leg lands.
  //
  // SOLO-BUILD NOTE: AU_I10Y_GAP is UNCHANGED here (row 3.1 not built) -- it still reads
  // au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y, and A8 (above) means AU_S_GAP no
  // longer reads it at all, so nothing about this literal depends on row 3.1 landing.
  [name='AU_PV_I_UIP']
  // ROW BV2 (programme OB, register 1.-1238): re-derived on the re-estimated belief core, set A (build/BV/probes/bv_pv.m; auspac/blocks/belief_literals.json)
  AU_PV_I_UIP = -0.080000000000*(AU_I_US - AU_IBAR_US)
              + 0.261035470952*AU_BS_G_GAP(-1)
              + 0.025790937262*(AU_BS_S_GAP(-1)/100)
              - 0.055237729706*(AU_BS_S_GAP_LAG(-1)/100)
              + 2.149714495658*AU_BS_YHAT_NM(-1)
              + 0.073995650980*AU_BS_QM_GAP(-1)
              + 0.089270401918*AU_BS_YHAT_NMK_GAP(-1)
              + 0.121823527131*AU_BS_YHAT_DW_GAP(-1)
              + 0.429876063682*AU_BS_I_GAP(-1)
              + 0.048956484835*AU_BS_PI_GAP(-1)
              - 8.879991022645*(AU_BS_U_GAP(-1)/100)
              - 0.058182156220*(AU_BS_YHAT_US(-1)/100)
              - 0.180501838070*AU_PI_US_GAP(-1)
              + 0.001093643179*(AU_PI_M(-1) - au_pi_ss)
              + 0.000397329511*(100*AU_DPCOM(-1));

  [name='AU_S_GAP']
  AU_S_GAP = au_s_rho*AU_S_GAP(-1)
  // ⭐⭐ ROW RX1 (R409, register §1.-1131; PREREG_RX1.md): THE RBA ERROR-CORRECTION FORM. With the gap's history the real TWI net of AU_S_BAR, this law is
  // the RBA ECM (Hambur et al. RDP 2015-12; Chapman et al. Bulletin 2018) term for term on the TOTAL real rate q = AU_S_GAP + AU_S_BAR:
  //     dq = -(1 - au_s_rho)*(q - AU_S_BAR)(-1) + d(AU_S_BAR) + au_s_mom*dq(-1) + short-run legs,
  // speed 1 - 0.775 = 0.225/q (the RBA's gamma -0.22; ruled R273), long run AU_S_BAR (theta 0.214, ruled), momentum = the RBA's alpha1*dRTWI(t-1), ESTIMATED.
  // Four additive regressors sharing one parameter, the au_s_pi idiom below (one bracketed difference is the shape dyn_ols's parser refuses).
  + au_s_mom*AU_S_GAP(-1)
  - au_s_mom*AU_S_GAP_LAG(-1)
  + au_s_mom*AU_S_BAR(-1)
  - au_s_mom*AU_S_BAR(-2)
  - au_s_uip*(100*AU_PV_I_UIP)
  - au_s_tot*(AU_PCOM_L - AU_PCOM_BAR)
  // ⛔⛔ TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER, NOT au_s_pi*(A - B), AND THAT IS THE
  // DOCUMENTED IDIOM RATHER THAN A PREFERENCE. Written as one bracketed difference, dyn_ols's
  // parser dies in evalNode: "Operands to the short-circuit AND (&&) ... must be convertible
  // to logical scalars" (parse_ols_style_equation:323, isnan(X)||isinf(X)). prices.mod:508
  // records the SAME class from the other direction -- "combining a unary-op term with another
  // term inside ONE regressor is the shape the abort was measured on. Two ADDITIVE regressors
  // sharing one parameter are algebraically identical and safe." Measured again here.
  // ⭑ The two forms are the same equation; only the parser can tell them apart.
  + au_s_pi*AU_PI_GAP
  - au_s_pi*AU_PI_US_GAP
  // ⭑⭑⭑ LADDER ROW 3.7 (R32): PRODUCTION'S FEER LEG, -(1-rho_s)*alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1))
  // (au_pac.mod:2878). au_s_nfa = (1-rho_s)*alpha_s_nfa is ONE constant set in financial.m; the x100 is the
  // S_BRIDGE (s_gap FRACTION -> AU_S_GAP PERCENT; nfa PERCENT of GDP both sides). NFA up -> appreciation.
  // On history the gap is ZERO (R36), so these two terms add exactly nothing to dyn_ols or to res_AU_S_GAP.
  - au_s_nfa*(100*AU_NFA_GDP(-1))
  + au_s_nfa*(100*AU_NFA_BAR(-1))
  + res_AU_S_GAP;

  // ⭑⭑⭑ M4 STEP C (B4) — THE FX LAG STATE'S LIVE LAW, AND IT IS AN IDENTITY.
  // ⛔ PRODUCTION HAS NO LIVE `s_gap_lag` VARIABLE AT ALL. Its expectation multiplies
  // **s_gap(-2)** directly, through h_pac_*_var_s_gap_lag_lag_1 (au_pac.mod:2127). So the
  // faithful AUSPAC object is exactly this identity: AU_S_GAP_LAG(-1) is then AU_S_GAP(-2),
  // which is production's object term for term. NO new data, NO new parameter, NO estimate.
  // ⛔ AND NO RESIDUAL. This is an identity, not a behavioural equation -- a residual would
  // let the "lag" drift away from the actual lag. policy.mod:168 makes the same choice for
  // the same object class, and it is copied rather than reinvented.
  // ⚠ The COMPANION keeps its own law in belief_core_eqns.inc and is NOT cherrypicked, so
  // the mint still sees production's belief form. That is the Zimic split, unchanged.
  [name='AU_S_GAP_LAG']
  AU_S_GAP_LAG = AU_S_GAP(-1);

  // ⭑⭑⭑ M6 STEP `s_bar` — au_pac.mod:2381, `s_bar = - theta_rer_com * pcom_bar`.
  // theta_rer_com = 0.214, READ from model_object.json by financial.m and asserted to
  // 1e-12, never typed. RESIDUAL-FREE: production carries no shock on this equation, so a
  // residual would let the trend drift away from the commodity trend that defines it. The
  // precedent is one equation up (AU_S_GAP_LAG) and at §1.-193 (piQ_phil_rep).
  // ⛔⛔ THE `100*` IS THE ONE BRIDGE AND IT IS VISIBLE ON PURPOSE. Production's pcom_bar is
  // PERCENT — proved by au_pac.mod:2623, which adds `100*(s_gap - s_gap(-1))` and
  // `(s_bar - s_bar(-1))` in the SAME sum, so s_bar shares e_level's percent class — while
  // AUSPAC's AU_PCOM_BAR is FRACTION, because build_dbase.m:153 sets AU_PCOM_L = log(pcom)
  // as a RAW log and :868 sets bar = level. ⭑ The same direction is already documented 40
  // lines up for au_s_tot ("x100 x100 … AUSPAC's commodity gap is FRACTION where
  // production's pcom_gap is PERCENT") — an INDEPENDENT confirmation, not a restatement.
  // A missing 100* here would be a 100x error on the reported RER.
  // ⭐⭐⭐ [THE DISCLOSED LEVEL WEDGE IS NOW CLOSED, 2026-09-01. The paragraph that stood here
  // PREDICTED this fix and named the condition that would force it; it is kept verbatim because
  // being right in advance is worth more than a tidy comment:]
  //     "⚠ DISCLOSED LEVEL WEDGE: production's pcom_bar is DE-DRIFTED with SS=0 (au_pac.mod:3566)
  //      and AUSPAC's AU_PCOM_BAR history is the RAW log index, so AU_S_BAR's LEVEL carries a
  //      constant offset. Its RESPONSE is exact — the map is linear — and every consumer added
  //      in this step reads a DEVIATION. ⛔ That invariance does NOT survive into a TARGET
  //      EQUATION, which is a second reason the export/import repoint is NOT done here."
  // ⛔ PHASE B's PPP ANCHOR IS EXACTLY THAT TARGET EQUATION: au_pac.mod:2626 reads s_bar as a
  // LEVEL inside -lambda_ppp*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1) - s_bar(-1)). Battery PHB1
  // hit it and aborted, measuring the offset at -72.686 pp at the launch date (register §1.-259).
  // ⭐ THE FIX IS NOT A NEW NORMALISATION — IT IS THIS REPO'S OWN, APPLIED TO THE ONE MEMBER OF
  // THE FAMILY THAT LACKED IT. au_pcom_norm is "THE ONE DECLARED NORMALISATION" (fiscal.m:67),
  // set from mean(AU_PCOM_L) by BOTH fiscal.m and financial.m, and already carried by
  // AU_REV_RES_GAP (fiscal.mod:590), AU_NFA_BAR (:555 below) and the property-tax leg
  // (fiscal.mod:795). AU_S_BAR was the ONLY place a raw commodity LOG LEVEL was multiplied by
  // 100 WITHOUT it. ⛔ AND THE CHANGE IS PROVABLY INERT TODAY: AU_S_BAR has ZERO consumers in
  // consumption_joint.mod (declared :186, its law :2000, read by nothing [superseded] -- TRUE when written, FALSE since PHASE B (2026-09-01)
  // gave AU_S_BAR its reader AU_E_L, and not corrected until the CLASS R guard found it on 2026-09-22, register 1.-520), the shift is a pure
  // CONSTANT (au_theta_rer_com*100*au_pcom_norm = +85.2784 pp), and a constant cancels in every
  // IRF, which is a deviation. It changes a LEVEL nothing yet reads, so that PHASE B can read it.
  // ⭐ ROW N4.2 (2026-09-22, register 1.-518; the principal's option (a) of 1.-516): THE FEER LEG. AU_S_BAR is the level AU_E_L error-corrects to
  // (the PPP leg), so it IS AUSPAC's equilibrium real exchange rate. It now reads the second fundamental a small open economy's equilibrium
  // rate must read: WORLD DEMAND FOR ITS EXPORTS RELATIVE TO TREND (AU_WDR_DD, stationary on history, FLAT on the no-shock projection, moved by
  // exactly one arm of the battery). au_theta_feer is Marshall-Lerner at internal balance, DERIVED from production's trade elasticities
  // (feer_theta.m: 0.59 % appreciation per +1 % of world demand). The fundamental is read against the EXOGENOUS REFERENCE AU_WDR_DD_BAR, equal to
  // AU_WDR_DD on history and held at its launch value on the projection, so the leg is IDENTICALLY ZERO on history (AU_S_BAR's history and every
  // history built from it are unchanged), ZERO on the no-shock path, and live only on an arm that moves world demand. ⚠ MEASURED WHY (same day):
  // AU_WDR_DD is a cumulant against the sample-mean drift and reads -0.163 at launch (the post-GFC world-trade slowdown); a launch-normalised
  // leg swung AU_S_BAR ~10 pp through the sample and prices.m's B-C5 refused it.
  // UNITS: AU_WDR_DD is FRACTION, AU_S_BAR is PERCENT -- the 100* bridge is VISIBLE. A negative S_BAR is an appreciation, as for the commodity leg.
  // ⚠ A DISCLOSED DEPARTURE FROM THE CLASS: ECB-MC has no exchange rate of its own and ECB-BASE's equilibrium real rate is a constant (1.-516).
  // WHY: a permanent demand-composition shift left a permanent output gap, u-gap and policy-rate gap in R0/HY (1.-516) because AUSPAC's
  // anchored price level, PPP leg and constant S_BAR each closed one route to the real appreciation the shock needs.
  [name='AU_S_BAR']
  AU_S_BAR = - au_theta_rer_com * 100 * (AU_PCOM_BAR - au_pcom_norm)
           - au_theta_feer * 100 * AU_FEER_L;
  // The fundamental reaches the equilibrium rate SMOOTHED at production's own world-demand speed rho_wdrcap (supply.mod smooths the trend AU_WDR_DD_BAR, not AU_WDR_DD; corrected 2026-11-30: AU_WDR_DD
  // the same way for the capacity leg). MEASURED WHY: an unsmoothed leg makes AU_E_L jump 0.59 % at Q1 and kills the short-run transmission
  // (GDP peak +0.098 -> +0.017 %, exports +0.48 -> +0.25, below the class band); smoothed, GDP +0.082 at Q4, exports +0.37, the SAME long run.
  // RESIDUAL-FREE; identically zero on history because its input is.
  [name='AU_FEER_L']
  // ⚖ ROW XC (R429a, register §1.-1161; PROVISIONAL): the fundamental is world demand RELATIVE TO domestic effective labour. A home-only
  // supply expansion now depreciates the equilibrium rate by the same theta (Marshall-Lerner at internal balance) a world-demand rise appreciates
  // it, and a global one (both) leaves it unchanged -- the closure R72's export leg (removed, R428) used to impose. Both references equal their
  // fundamentals on history and are held at launch on the projection, so the leg is ZERO on history and on every no-shock path. FRACTION.
  AU_FEER_L = au_rho_wdrcap*AU_FEER_L(-1) + (1 - au_rho_wdrcap)*((AU_WDR_DD - AU_WDR_DD_BAR) - (AU_ELS_L - AU_QM_TREND - AU_ELSQ_BAR));

  // ⭑⭑⭑ M6 STAGE 7 STEP A — au_pac.mod:2260, `i_au = i_gap + ibar`, VERBATIM.
  // A pure IDENTITY: no residual, no parameter, no bridge. AU_I_GAP and AU_IBAR are both
  // PERCENT per quarter (AU_IBAR was ported at STAGE 5 as production's i_ss = 1.0491 %/q),
  // and so is production's i_au. ⛔ A /100 or *100 anywhere on this line would be an error.
  [name='AU_I_AU']
  // ROW N3.1: the nominal LEVEL moves one-for-one with the target, AT ONCE. AU_IBAR stays the REAL-neutral carrier, so the long-rate
  // literal's (AU_IBAR(-1) - au_iss_dom) is untouched and no lag or new state is needed (ECB-BASE eq. 48's content, without its lag).
  // ROW N3.4: the nominal level follows the PERCEIVED target (ECB-MC's attractors are perceived states), not the announcement.
  AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_EFF;

  // ⭑⭑⭑ M6 STAGE 7 STEP A — au_pac.mod:3199, the household lending rate.
  // The i_10y leg is DROPPED, not written out -- see the declaration block above for why
  // (omega_lh = 1 makes it exactly zero, and production's i_10y LEVEL is a closed ruling
  // AUSPAC cannot carry). au_omega_lh is nonetheless PORTED and MULTIPLIED, not folded
  // away, so AUSPAC tracks production's own weight on i_au rather than assuming it.
  // ⛔ ALL PERCENT, NO BRIDGE: i_lh, i_au and spread_lh are all %/q in production and
  // AU_I_LH/AU_I_AU are the same class here.
  [name='AU_I_LH']
  AU_I_LH = au_rho_lh*AU_I_LH(-1)
          + (1 - au_rho_lh)*(au_omega_lh*AU_I_AU + au_spread_lh)
          + res_AU_I_LH;

  // THE BUSINESS USER COST, given a realized law at last. This equation is what makes
  // the investment rate channel live: `AU_RKB_GAP` is non-mining investment's kind-ll
  // component, and until now its only driver was its own residual. The block's
  // PERCEIVED law stays an AR(1) inside blocks/business_inv.mod and is NOT
  // cherrypicked — the same belief/realized split the policy block already makes for
  // AU_I_GAP, and a documented wedge rather than an oversight.
  // ⭑⭑⭑ P67B (PROBE_P67A §5): PRODUCTION'S FISHER TERM. Production's Jorgenson REAL user cost
  // (au_pac.mod:2772-2774) is
  //     uc_k = (wacc - pibar_au) + 100*delta_k - (1-delta_k)*cg_k + ...
  // and it DEDUCTS THE INFLATION ANCHOR ONE-FOR-ONE, so a +1pp anchor step cuts the real user
  // cost by 1pp and non-mining business investment booms (certified +5.122 % @Q13 on
  // eps_pibar_au). uc_k_gap = uc_k - uc_k_ss (:2783), so in GAP terms the contribution is
  // -(pibar_au - pi_ss_au). Both sides are %/q here, so the map is 1:1 WITH NO UNIT BRIDGE.
  // ⛔ P67B's line here read "rKB_hat = uc_k_gap/100 (:2149)" — that is [superseded] and FALSE.
  // :2153 is rKB_hat = rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100) with a_rKB_uc =
  // 100*(1-rho_rKB_aux)/uc_k_ss DERIVED (:4004), so the 100 CANCELS and rKB_hat = uc_k_gap/uc_k_ss.
  // P67C corrected the CES bridge in blocks/business_inv.mod (it was /100, understating both
  // user-cost loadings by 40.42x) — see DECISION_RULE_P67C.md.
  // ⭑ P67D: au_rkb_fisher is 1 - au_rkb_ar_L1, NOT 1. Production's uc_k is a STATIC identity, so
  // its coefficient of 1 IS the long-run gain; AU_RKB_GAP has an own-lag, so a coefficient of 1
  // here would give long-run gain 1/(1-ar) = 1.295. Set in financial.m AFTER the OLS.
  // ⚠ WHY THIS IS HERE AND NOT IN THE BELIEF BLOCK: §1.-149 attributed the eps_pibar_au cluster
  // to a belief state `b_pibar_au` that DOES NOT EXIST (grep count 0), and the anchor's only
  // belief entry is alpha_pc_belief = -0.0002 — negligible. The mechanism is this term, and it
  // is the financial block's. PROBE_P67A has the full derivation.
  // ======================================================================
  // ⭑⭑⭑ M6 STAGE 5 — PRODUCTION'S FOREIGN BLOCK, VERBATIM. Seven equations, every constant
  // READ from model_object.json by financial.m and asserted to 1e-12.
  //
  // ⛔⛔ THE ONE BRIDGE, AND IT IS THE ONLY PLACE A 100x COULD ENTER THIS BLOCK.
  // production's yhat_us is FRACTION; AUSPAC's AU_YHAT_US is its PERCENT copy
  // (belief_core_decl.inc, and AU_YHAT_NM's own law already carries the same /100). So both
  // legs that multiply it -- kappa_pi_us in AU_PI_US_GAP and beta_i_us in AU_I_US -- divide
  // by 100 VISIBLY. financial.m asserts the bridged loading on data before the model runs.
  // ⭑ Everything else here is PERCENT on both sides: pibar_us, ibar, ibar_us, ustp_gap,
  // pi_us_gap, pi_us and i_us are all %/q or pp in production, and so are these.

  // pibar_us (au_pac.mod:2338): the US inflation anchor, AR toward pi_ss_us.
  [name='AU_PIBAR_US']
  AU_PIBAR_US = au_lam_pibarus*AU_PIBAR_US(-1)
              + (1 - au_lam_pibarus)*au_piss_us + res_AU_PIBAR_US;

  // ibar (au_pac.mod:2329): the DOMESTIC neutral nominal rate, AR toward i_ss.
  // ⚠ Its only production readers are i_au (blocked -- the credit chain's external reader is
  // uc_k, STAGE 7) and the belief h-vectors. It is carried because the block is ported as a
  // BLOCK and production's own i_ss anchors the US differential's scale; its inertness in
  // AUSPAC is DISCLOSED here rather than discovered later.
  [name='AU_IBAR']
  AU_IBAR = au_lam_ibar_dom*AU_IBAR(-1) + (1 - au_lam_ibar_dom)*au_iss_dom + res_AU_IBAR;

  // ibar_us (au_pac.mod:3336): the US neutral nominal rate, AR toward i_ss_us.
  [name='AU_IBAR_US']
  AU_IBAR_US = au_lam_ibarus*AU_IBAR_US(-1)
             + (1 - au_lam_ibarus)*au_iss_us + res_AU_IBAR_US;

  // ustp_gap (au_pac.mod:3342): the US 10Y term-premium gap, SS = 0.
  [name='AU_USTP_GAP']
  AU_USTP_GAP = au_rho_ustp*AU_USTP_GAP(-1) + res_AU_USTP_GAP;

  // pi_us_gap (au_pac.mod:2326). ⛔ THE /100 IS THE FRACTION->PERCENT BRIDGE ON yhat_us.
  [name='AU_PI_US_GAP']
  AU_PI_US_GAP = au_lambda_pi_us*AU_PI_US_GAP(-1)
               + au_kappa_pi_us*AU_YHAT_US(-1) + res_AU_PI_US_GAP;   // ROW RV2.2 (RVQ2, §1.-1049+): percent gap -> %/q rate, NO bridge (the reference's /100 was a unit error)

  // pi_us (au_pac.mod:2271): an IDENTITY, no residual, exactly as production writes it.
  [name='AU_PI_US']
  AU_PI_US = AU_PI_US_GAP + AU_PIBAR_US;

  // i_us (au_pac.mod:3339): the US policy rate. ⛔ SAME /100 ON THE ACTIVITY LEG.
  // ⚠ Its only production reader is pv_i_uip, a belief-VAR PV literal AUSPAC does not
  // carry, so it is inert here and that is disclosed rather than implied by a row count.
  [name='AU_I_US']
  AU_I_US = AU_IBAR_US + au_alpha_i_us*AU_PI_US_GAP(-1)
          + au_beta_i_us*AU_YHAT_US(-1) + res_AU_I_US;   // ROW RV2.2: percent gap -> %/q rate, NO bridge
  // ======================================================================

  // ⭑⭑⭑ LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md) -- T14, PRODUCTION'S NON-CREDIT USER-COST TERMS.
  // Production's uc_k (au_pac.mod:2774) is a STATIC identity in %/q:
  //     uc_k = (wacc - pibar_au) + 100*delta_k - (1-delta_k)*cg_k + chi_rpk*(uc_k_ss/100)*rp_k + alpha_CIT*tau_CIT_gap
  // and uc_k_gap = uc_k - uc_k_ss (:2783) is what rKB_hat reads. AU_RKB_GAP is AUSPAC's uc_k_gap (the demeaned
  // real 10-y standing in for wacc - pibar, the CLOSED credit-chain ruling R-B3), so each term enters as the
  // DEVIATION of production's term from its own steady state: rp_k - 0 and tau_CIT_gap - 0 (both SS 0 in
  // production); 100*delta_k is a CONSTANT and drops in gap form; cg_k is NOT carried (row 2.4c, constructible
  // now that AU_RP_K exists). ⭑ THE P67D DOCTRINE, WHICH THIS EQUATION ALREADY CARRIES FOR THE FISHER TERM:
  // uc_k has no own-lag and AU_RKB_GAP does, so a static production coefficient c enters as (1 - au_rkb_ar_L1)*c
  // and its LONG-RUN gain is c exactly (impact deliberately (1 - ar) of production's, disclosed in financial.m).
  // ⛔ THE UNIT BRIDGE, VISIBLE: rp_k is PERCENT (two PERCENT levels), production multiplies it by (uc_k_ss/100);
  // dyn_ols refuses a product of two parameters in a fixed term (parse_ols_style_equation.m:267, "expecting
  // (param expr)*(var expr)"), so the /100 stays in the equation and uc_k_ss is folded into the DERIVED
  // coefficient: au_rkb_rpk = (1 - ar)*chi_rpk*uc_k_ss, asserted in financial.m (C1). AU_TAU_CIT_GAP is FRACTION
  // both sides (coverage_map_pin:394), alpha_CIT is %/q per unit: NO bridge, au_rkb_cit = (1 - ar)*alpha_CIT.
  // ⭐ The OLS on au_rkb_i10y / au_rkb_ar_L1 is CONDITIONAL on the three imposed terms and run to a fixed point
  // on ar in financial.m (each carries (1 - ar)); the pre-stage estimate is reproduced there as a control.
  [name='AU_RKB_GAP']
  AU_RKB_GAP = au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1)
  - au_rkb_fisher*(AU_PIBAR - au_pi_ss - AU_PITAR_EFF)   // ROW N3.1/N3.4: expected inflation against the PERCEIVED target
  + au_rkb_rpk*(AU_RP_K/100)
  - au_rkb_cgk*AU_CG_K
  + au_rkb_cit*AU_TAU_CIT_GAP
  + res_AU_RKB_GAP;

  // au_pac.mod:2777  rp_k = p_IB_level - pQ_level_nm. PORT; residual-free; both levels PERCENT.
  // ⛔ ADDENDUM A1 (2026-09-03; battery L25A aborted on control C3 -- the prereg's premise "both levels are 0 at
  // launch" was FALSE): AU_P_IB_L is on the ECM-ZERO-AT-LAUNCH base (§8.3, pibl(i0n) = pibstar(i0n) =
  // omega_pib*AU_P_QNM_L(i0n) + (1-omega_pib)*AU_P_M_L(i0n)) and AU_P_QNM_L on the launch-zero base one quarter
  // EARLIER (i0c = 1 vs i0n = 2), so the raw difference carries a BASE OFFSET of -(1-omega_pib)*(AU_P_QNM_L -
  // AU_P_M_L)(i0n) that production's rp_k (SS 0, both levels 0) does not. The object production's leg reads is
  // the DEVIATION from that steady state, so AUSPAC's AU_RP_K is the raw difference MINUS its launch value,
  // carried as the NAMED constant au_rpk_launch (a constant, no economics -- the AU_Q_GAP / au_q_gap_launch
  // P57 idiom; cg_k, which reads the CHANGE, is untouched). financial.m asserts the offset's algebra (C3).
  [name='AU_RP_K']
  // ROW PC0-prime (register 1.-564): (P_IB + S) - P_QNM, both ACTUAL
  AU_RP_K = AU_P_IB_L + AU_P_STAR_L - AU_P_QNM_L - au_rpk_launch;

  // ⭑⭑⭑ LADDER ROW 2.4c (2026-09-04, PREREG_2_4C_CG_K.md): au_pac.mod:2780, PORT, residual-free.
  // ⛔ NO UNIT BRIDGE AND THAT IS THE POINT: AU_RP_K is PERCENT, so its smoothed change is PERCENT/q
  // and AU_RKB_GAP is PERCENT/q -- production's own leg -(1-delta_k)*cg_k carries no /100 either (the
  // 2.4b /100 was production's (uc_k_ss/100), not a class bridge). ⭑ SIGN, VISIBLE: production
  // SUBTRACTS the expected capital gain from the user cost, so AUSPAC writes - au_rkb_cgk*AU_CG_K
  // with au_rkb_cgk > 0 (the au_rkb_fisher idiom) and the term's LONG-RUN gain on AU_CG_K is
  // -(1-delta_k) = -0.9866. NO LONG-RUN LEVEL EFFECT: cg_k -> 0 whenever rp_k settles, so this is a
  // transition/phase term, not a level term.
  [name='AU_CG_K']
  AU_CG_K = au_rho_cg*AU_CG_K(-1) + (1 - au_rho_cg)*(AU_RP_K - AU_RP_K(-1));


  // ⭑ M6 STAGE 7 STEP F: production's COST-OF-EQUITY SPREAD (au_pac.mod:2838), a pure AR(1)
  // toward a calibrated steady state:  s_COE = (1-rho_COE)*s_COE_ss + rho_COE*s_COE(-1) + eps_COE.
  // DEVIATION FORM, so the s_COE_ss anchor drops out of the law and lives in the parameter;
  // the history is therefore 0 throughout, its stated steady state. That is the AU_USTP_GAP /
  // pibar_us idiom from M6 STAGE 5: a channel only a shock can open must still be VISIBLE.
  // ⚠ INERT AND SAID SO: its ONLY production reader is i_COE (au_pac.mod:2850), which is
  // blocked at 85 % on the CLOSED R-B3 ruling (i_10y IS i_10y_eh). Porting it does NOT unblock
  // that chain and is not intended to -- it removes one more UNADJUDICATED row and makes the
  // remaining blocker exactly one object rather than two.
  [name='AU_S_COE_GAP']
  AU_S_COE_GAP = au_rho_coe*AU_S_COE_GAP(-1) + res_AU_S_COE;


  // ======================================================================
  // M6 STAGE 7 STEP H — four rows the one-hop closure returned as portable, three of them
  // reached only because STEP F ported s_COE. ⛔ ALL FOUR ARE SINKS (trap 25, checked BEFORE
  // building): nothing in AUSPAC reads them, so this step cannot move TOTALGAP either.
  // ⭑ nfa_bar's only production reader is s_gap's alpha_s_nfa leg -- [superseded] "which is NOT ported (S-3)";
  // LADDER ROW 3.7 ported it, so AU_NFA_BAR is no longer a sink (the "ALL FOUR ARE SINKS" line above is now three);
  // lev_nfc_gap's and i_COE's are the corporate credit chain, blocked on the CLOSED R-B3 ruling.

  // [H1] TERM PREMIUM (au_pac.mod:2819). DEVIATION FORM: (1-rho_tp)*tp_ss drops out.
  // ⛔⛔ beta1_tp = 0 IS CHECK J's FOUNDING CASE AND IT IS STILL ZERO — production's own
  // "built, then never estimated, shipped inert" example (CLAUDE.md's closed list). The
  // domestic-cycle leg is therefore a DEAD CHANNEL, WRITTEN OUT rather than dropped (§6 trap 11:
  // AU_Y_GAP exists) and ASSERTED still-zero in financial.m against the compiled model.
  // ⭑ NO BRIDGE on the US leg: production's ustp_gap and AUSPAC's AU_USTP_GAP are both
  // PERCENT with SS = 0 (AU_USTP_GAP was ported at M6 STAGE 5 on exactly that basis).
  [name='AU_TP_GAP']
  AU_TP_GAP = au_rho_tp*AU_TP_GAP(-1)
            + au_beta1_tp*AU_Y_GAP(-1)
            + au_beta2_tp*AU_USTP_GAP
            + res_AU_TP;

  // [H2] NON-FINANCIAL-CORPORATE LEVERAGE gap (au_pac.mod:2842). yhat_au is FRACTION and
  // AU_Y_GAP is FRACTION, so no bridge — STEP D's finding, reused rather than re-derived.
  [name='AU_LEV_NFC_GAP']
  AU_LEV_NFC_GAP = au_rho_lev*AU_LEV_NFC_GAP(-1) + au_alpha_lev_y*AU_Y_GAP(-1) + res_AU_LEV;

  // [H3] COST OF EQUITY (au_pac.mod:2851) — the blended cash+long anchor, an IDENTITY with no
  // residual. ⭐ IT IS REACHABLE ONLY BECAUSE STEP F PORTED s_COE: this equation reads i_au,
  // i_10y and s_COE, and s_COE was the one missing piece.
  // DEVIATION FORM: production's SS is omega_coe*i_ss + (1-omega_coe)*(i_ss+tp_ss) + s_COE_ss,
  // so every constant cancels and only the three deviations survive.
  // ⛔ PARTIAL, PERMANENTLY, AND THE SHARE IS MEASURED: (1-omega_coe) = 0.85 of this anchor is
  // the i_10y LEVEL, which AUSPAC approximates by AU_I10Y_GAP (the analogue of pv_i alone).
  // That is the CLOSED R-B3 ruling, not a data gap — do NOT open a search for i_10y. Landing
  // i_COE does not unblock wacc: i_LB_firms and i_BBB still need s_LB_firms and s_BBB.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_I_COE_GAP is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_I_COE_GAP']
  AU_I_COE_GAP = au_omega_coe*(AU_I_AU - au_i_ss - AU_PITAR_EFF)   // ROW N3.1/N3.4: a nominal level, NET of the PERCEIVED target
               + (1 - au_omega_coe)*AU_I10Y_GAP
               + AU_S_COE_GAP;

  // [H4] EQUILIBRIUM NFA/GDP TREND (au_pac.mod:2941) — the foreign-owned-mining trend.
  // ⛔⛔ TWO BRIDGES ON THE COMMODITY LEG, BOTH VISIBLE, AND THIS IS THE au_pcom_norm CLASS FOR
  // THE THIRD TIME: production's pcom_bar is PERCENT with SS = 0 (au_pac.mod:2374 / :3769) while
  // AUSPAC's AU_PCOM_BAR is a RAW log level — build_dbase.m:868 sets AU_PCOM_BAR = AU_PCOM_L
  // ("bar = level, gap zero"), so it carries the same non-zero mean as AU_PCOM_L. Reading it
  // directly would inject a constant of order 100*3.98 into the NFA trend. ⇒ x100 for the class
  // AND the au_pcom_norm DECLARED NORMALISATION for the level, exactly as STEP E's rev_res_gap.
  // ⭑ The (i_ss + tp_ss)/100 factor is PRODUCTION'S OWN visible bridge, ported unchanged.
  [name='AU_NFA_BAR']
  // ROW NF (register §1.-1163): the commodity leg -phi_fo*w_qn_m*100*(AU_PCOM_AUD_BAR - norm) is REMOVED -- AU_TB_GAP now carries the
  // receipts that pay the foreign owners, which cancel it exactly, so the equilibrium NFA no longer drifts with the A$ commodity price.
  AU_NFA_BAR = (1 - au_theta_nfa + au_chi_nfa_i*((au_i_ss + au_tp_ss)/100))*AU_NFA_BAR(-1)
  // ROW SP.L4 (register §1.-967, R314): the anchor's history is the HP trend of the data's net foreign assets; this residual carries it, zero in simulation
             + res_AU_NFA_BAR;

  // [H5] ⭑⭑⭑ LADDER ROW 3.7 (2026-09-12; rulings R32/R36) [superseded in part, ROW NL6-C1b (2026-09-26,
  // SPEC_NL6-C.md): AU_TB_GAP's bridge description two paragraphs down described the OLD LINEAR form
  // (-au_w_x*AU_X_GAP + au_w_m*(...)) + au_w_x_res*au_w_x*100*(AU_PCOM_L - AU_PCOM_BAR). See the new
  // paragraph below for the EXACT form that replaces it. AU_INC_OUT_GAP and AU_NFA_GDP two equations down
  // are UNCHANGED by this row and this header still describes them.]: PRODUCTION'S NFA BLOCK, au_pac.mod:2934-2938, the stock
  // the FEER leg of AU_S_GAP reads. Every bridge visible:
  //   x_gap, m_gap, q_m_gap FRACTION both sides. AU_X_GAP = AU_X_O - log(AU_X) is production's ln_x_eq - ln_x_level;
  //   AUSPAC's ONE import equation's gap AU_M_O - log(AU_M) stands for production's w_m_ne*m_ne_gap +
  //   w_m_e*m_e_gap (w_m_ne + w_m_e = 1, asserted in financial.m) -- an AGGREGATION, disclosed.
  //   pcom PERCENT in production, a raw log level here: x100 and the au_pcom_norm normalisation ([H4]'s class).
  //   s_gap FRACTION in production, AU_S_GAP PERCENT here: production's 100*(s_gap - s_gap(-1)) IS
  //   AU_S_GAP - AU_S_GAP(-1), so no bridge is left to write on the revaluation term.
  //   nfa_gdp_ss = 0 (asserted), so production's -theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) is -au_theta_nfa*AU_NFA_GDP(-1).
  // One residual per law (production has none): the histories are the gap-zero construction of ruling R36, so each
  // residual is solved by calibrateresiduals on history and is zero on every forward path.
  //
  // ⭐ ROW NL6-C1b (2026-09-26, SPEC_NL6-C.md): AU_TB_GAP moves onto the EXACT target-relative form built on
  // AU_SHE_X/AU_SHE_M, declared varexo below because financial.mod's OWN equations never define them (a BLOCK-
  // LOCAL fact only -- the AU_YEN precedent, fiscal.mod:204, but the FIRST such read INSIDE financial.mod: no
  // in-file precedent, SPEC_NL6-C.md sec6.4/C-NL6-8 names this and the cold-dbase pilot is the test). AT THE
  // JOINT-MODEL LEVEL both are ALREADY endogenous today via identities/model.inc (AU_SHE_X=AU_EN_X/AU_YEN,
  // AU_SHE_M=AU_EN_M/AU_YEN, AU_YEN its own identity there too) -- Dynare's aggregate.m promotes any name
  // that is an equation's LHS anywhere in the merged model to endogenous, overriding a block-local varexo of
  // the same name. So this row reads GENUINELY LIVE, model-determined objects, not static data. It linearises
  // to the OLD form above at zero gaps (SHE_X=au_w_x, SHE_M=au_w_m) and stays target-relative (SS 0), so NFA
  // stays bounded. DISCLOSED: (i) AU_SHE_X/AU_SHE_M at launch are 0.248496/0.228673 against au_w_x/au_w_m's
  // 0.25/0.23 -- a -0.6% share rescale, not an exact linearisation; (ii) AU_X_GAP at launch is 0.01816
  // (history is not gap-zero; ruling R36 zeroes AU_TB_GAP itself, by fiat), so the second-order launch
  // difference from the old law is ~0.004 pp; (iii) au_w_x_res = 0.515788 (a volume share) is disclosed
  // against the export deflator's 0.68 commodity weight (AU_P_X_STAR_L, prices.mod) -- UNCHANGED from the
  // old law. au_w_x (still read below, AU_GNI_GAP) and au_w_x_res (read in the new law) stay declared and
  // live here. au_w_m does NOT: its only equation in THIS file was the old law above, and it is REMOVED
  // (declaration and placeholder both, below) rather than left dead -- supply.mod carries its OWN
  // independently-declared au_w_m (CALIBRATED 0.23, identical to production's w_m and to financial's own
  // former cherrypicked value, so removing this copy changes nothing the joint model compiles to; the
  // au_pcom_norm multi-block declaration pattern, one name declared and valued separately in two blocks).
  // financial.m's C-37a (ROW 3.7) r37map is amended in the same edit to stop porting it.
  [name='AU_TB_GAP']
  AU_TB_GAP = 100*(AU_SHE_X*(1 - exp(AU_X_GAP)) - AU_SHE_M*(1 - exp(AU_M_O - log(AU_M))))   // ROW NL6-C1b: EXACT form
            + 100*au_w_x_res*AU_SHE_X*exp(AU_X_GAP)*(1 - exp(AU_PCOM_BAR - AU_PCOM_L))
            + au_phi_fo*au_wqn_m*100*(AU_PCOM_AUD_BAR - au_pcom_aud_norm)   // ROW NF (§1.-1163): the receipts that pay the foreign owners of mining
            // (AU_INC_OUT_GAP's equilibrium outflow, same weight and A$ price): residents spend their own share, so a permanent A$ commodity
            // price move -- US$ trend or real rate -- leaves the current account and NFA unchanged; the US$ cycle stays in the term above
            + res_AU_TB_GAP;

  [name='AU_INC_OUT_GAP']
  AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ - au_pcom_aud_norm) + 100*AU_QM_GAP)   // ROW SP.H5R: A$ at the EQUILIBRIUM real rate (the NFA integrates it)
                 - au_chi_nfa_i*((au_i_ss + au_tp_ss)/100)*AU_NFA_GDP(-1)
                 + res_AU_INC_OUT_GAP;

  [name='AU_NFA_GDP']
  AU_NFA_GDP = AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1)
             + AU_TB_GAP - AU_INC_OUT_GAP
             + au_nfa_reval*(AU_S_GAP - AU_S_GAP(-1) + AU_S_BAR - AU_S_BAR(-1))   // ROW NR (2026-11-22): the valuation leg reads the ACTUAL rate, gap plus equilibrium
 
             + res_AU_NFA_GDP;

  // ⭐ PHASE F (2026-09-22): production's ca_gap (au_pac.mod:2945) and gni_gap (:2948). SINKS -- read by nothing here or in production; residual-free.
  // UNITS: both are PERCENT of GDP. AU_Y_GAP is FRACTION, so the *100 bridge is VISIBLE; production's pcom_level is AUSPAC's 100*(AU_PCOM_L - au_pcom_norm),
  // the SAME object AU_INC_OUT_GAP reads two equations up.
  [name='AU_CA_GAP']
  AU_CA_GAP = AU_TB_GAP - AU_INC_OUT_GAP;

  [name='AU_GNI_GAP']
  AU_GNI_GAP = 100*AU_Y_GAP + au_w_x_res*au_w_x*100*(AU_PCOM_AUD_EQ - au_pcom_aud_norm) - AU_INC_OUT_GAP;   // ROW SP.H5R: A$ at the equilibrium real rate

  // ======================================================================
  // ⭐ M6 STAGE 7 STEP I — THE TWO CORPORATE CREDIT SPREADS (au_pac.mod:2845, :2848).
  // ⛔ BOTH ARE SINKS, CHECKED BEFORE BUILDING (trap 25), AND THAT IS THE WHOLE POINT OF
  // TAKING THEM NOW: nothing in AUSPAC reads either, so this step CANNOT move a single one
  // of the 136 equivalence legs. It buys COVERAGE at exactly zero IRF risk, and it buys the
  // NEXT step something specific -- s_LB_firms and s_BBB were TWO OF THE THREE remaining
  // blockers on production's corporate credit chain, so i_LB_firms and i_BBB become reachable.
  // ⛔ THE THIRD BLOCKER IS NOT REMOVED AND WILL NOT BE: i_LB_firms and i_BBB both read the
  // i_10y LEVEL, the CLOSED R-B3 ruling, so they will land PARTIAL when they land.
  //
  // ⭑ DEVIATION FORM, the AU_S_COE_GAP idiom eight equations up. Production writes
  //     s_X = (1 - rho_X)*s_X_ss + rho_X*s_X(-1) + kappa_lev_X*lev_nfc_gap(-1) + eps_X
  // and AUSPAC carries the GAP, so the (1 - rho_X)*s_X_ss anchor CANCELS EXACTLY and the
  // history is 0 throughout -- the AU_USTP_GAP / pibar_us idiom. financial.m asserts that
  // production's two steady states are still the CONSTANTS 0.25 and 0.05, because the moment
  // either stops being constant the anchor stops cancelling and AUSPAC is silently wrong.
  //
  // ⭑ NO BRIDGE ON THE LEVERAGE LEG, and this is READ rather than re-derived: AU_LEV_NFC_GAP
  // two equations up IS production's lev_nfc_gap (its pin line records "NO BRIDGE — production's
  // yhat_au and AUSPAC's AU_Y_GAP are both FRACTION"), so kappa_lev_* carries over verbatim.
  [name='AU_S_LB_GAP']
  AU_S_LB_GAP = au_rho_lb*AU_S_LB_GAP(-1) + au_kappa_lev_lb*AU_LEV_NFC_GAP(-1) + res_AU_S_LB;

  [name='AU_S_BBB_GAP']
  AU_S_BBB_GAP = au_rho_bbb*AU_S_BBB_GAP(-1) + au_kappa_lev_bbb*AU_LEV_NFC_GAP(-1) + res_AU_S_BBB;

end;

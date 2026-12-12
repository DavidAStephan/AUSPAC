// --+ options: stochastic,json=compute +--
// ⚠ NO transform_unary_ops, and that is deliberate rather than an omission. This block
// has no PAC host, and the CES equation below carries log() and exp() of ENDOGENOUS
// variables; with the option on, each becomes an AUX_UOP auxiliary that would have to
// be cherrypicked into the joint model for nothing (§1.-71 measured the same trap on
// the composite-target side). Every other block keeps the option because its PAC target
// needs it.
// AUSPAC STRUCTURAL supply side (register §1.-76). This block replaces the §1.-75
// filter-based stand-in — the one that block's own header said "a real supply block
// replaces these two series and nothing else".
//
// WHAT IS NOW STRUCTURAL, AND WHAT IS NOT. Say this before anything else, because the
// §1.-75 header's honesty about being a filter is exactly what made it replaceable:
//
//   POTENTIAL OUTPUT   STRUCTURAL. A CES production function over a perpetual-inventory
//                      capital stock and trend effective labour, at the substitution
//                      elasticity and capital share the compiled model itself writes
//                      into ln_QN_nm (au_pac.mod:2480). Capital ACCUMULATES THE AUSPAC'S
//                      OWN INVESTMENT, so potential output is an endogenous state that
//                      responds to the model's investment — which is production's own
//                      ruling that potential reads ACTUAL capital, not a smoothed path.
//   TREND PRODUCTIVITY STRUCTURAL. AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L, potential
//                      output per trend head. Its efficiency component is the wp1044
//                      Eq-7 BROKEN DETERMINISTIC TREND of the inverted-CES Solow
//                      residual — deterministic, so it cannot bend to the cycle.
//   THE NAIRU          ⚠⚠ NOT STRUCTURAL. AU_UBAR is still a trend of the unemployment
//                      rate. It is now production's OWN NAIRU proxy (full-history
//                      two-sided HP(1e5), ported verbatim from
//                      data/build_u_meas_rep_observable.m) rather than a one-sided
//                      40-quarter trailing mean, and that is a real fix — the trailing
//                      mean carried a MEASURED 0.68pp end-of-sample bias, a permanent
//                      phantom unemployment gap under every block that loads slack. But
//                      it is a trend, not a structural object, and it stays a NAMED
//                      DEBT. TWO structural constructions were built and both failed;
//                      the measurements are in data/supply_construction_report.txt and
//                      the short version is: the wage Phillips curve does not identify
//                      a NAIRU on AU data (ML piles up at signal/noise 1e-6 and returns
//                      a CONSTANT 6.28pp with a slack coefficient of -0.019), and an
//                      Okun-identified NAIRU is CIRCULAR because the NAIRU re-enters
//                      potential output through the labour-supply term at CES weight
//                      0.65 — the fixed point collapses onto u* = u.
//
// WHY THE CIRCULARITY MATTERS BEYOND THIS BLOCK: it is a general property of any
// supply side in this family. Potential output needs employment at the NAIRU; so a
// NAIRU identified FROM the output gap has no independent content. Production escapes
// it by making u_star_gap exogenous (au_pac.mod:2713, AR(0.97) on eps_ustar) and
// calibrating it. AUSPAC now does the same thing with the same object.
//
// THE OKUN RELATION IS STILL ESTIMATED, AND IT IS A GENUINE FREE ESTIMATE AGAIN.
// Under the rejected Okun-NAIRU design the coefficients would have been the
// identifying restriction and the regression a tautology. With the NAIRU built from
// the unemployment rate alone and the output gap from the production function alone,
// their agreement is evidence rather than construction.
//
// UNITS, unchanged and still the sharpest edge in AUSPAC. AU_Y_GAP is FRACTION class
// (0.01 = 1pp), matching production's yhat_nm_dem EXACTLY, so a_n_y ports with NO
// bridge. AU_U_GAP is PERCENT class (pp) while production's u_gap is FRACTION, so every
// consumer of it carries its own visible /100. AU_KB/AU_KH/AU_K are in $bn — and SO
// ARE THE INVESTMENT FLOWS SINCE §1.-94, so the /1000 that used to sit inside the two
// accumulation identities below is GONE. It was there because the stocks were $bn and
// the flows were $m; the scale-hygiene pass bridged every cvm flow ONCE at
// data/build_dbase.m, so a division here would now be the DOUBLE-BRIDGE 1000x (the
// §1.-84 ik_closure_probe was VOID on exactly that error, caught by its trend-OFF
// control). Why $bn at all is unchanged: dynatol.f is an ABSOLUTE residual tolerance
// (§1.-73) and a stock carried in $m at ~8e6 would floor its accumulation residual at
// ~1e-9, which is the gate's own wall. pilot_gate WALL 7 asserts the identity to
// machine zero and carries a negative control, so the removal is measured, not assumed.

var
AU_KB
AU_KH
AU_K
AU_NSTAR_L
AU_ELS_L
AU_YSTAR_L
AU_PROD_TR
AU_PROD_LAB   // ROW 11.26 (R63): production's labour-augmenting productivity trend (dln_lambdaN analogue), per head
AU_U_GAP
AU_U
AU_HD_GAP
AU_KB_NM
AU_KB_AG   // ROW M2(a) (ruling R418, register §1.-1146; review M2): the farm capital stock
AU_WDR_DD
AU_WDR_CAP
AU_QN_NM_L
// ---- M5 STEP B+C: the market DEMAND aggregate and the two quasi-industry gaps ----
AU_K_DW_G
AU_K_DW_USE
AU_X_RES_USE
AU_YHAT_AG_GAP
AU_X_AG_USE
AU_IAD
AU_IAD_E
AU_Q_NM_DEM_L
AU_QNM_ABS
AU_YHAT_NM_DEM
AU_YHAT_NMK_GAP
AU_YHAT_DW_GAP
// ---- M5 STEP D: the non-mining market gap yhat_nm and its expenditure chain ----
AU_IV_STOCK
AU_IV_GAP
AU_IV_M
AU_IV_L
AU_YHAT_DOM
AU_YHAT_NM
AU_EPS_Q
// ---- M6 STAGE 3: the labour block. u_gap is production's IDENTITY now (gate G4) ----
AU_N_LEVEL
AU_LFP_GAP
AU_H_GAP
AU_H_STAR_GAP
// ---- M6 STAGE 7 STEP I (au_pac.mod:3450, :2720) ----
AU_LFP_STAR_GAP
AU_DLN_H_STAR
// M6 STAGE 7 STEP L1 (au_pac.mod:2723)
AU_DLN_LFP_STAR
// M6 STAGE 7 STEP L2 (au_pac.mod:2366)
AU_DLN_KAGG
// M6 STAGE 8b TRANCHE 1 (au_pac.mod:2528, :2535, :3143, :3129)
AU_KDW_L
AU_DLN_YSTAR_DW_REP
AU_YHAT_NONFARM
AU_Q_DIV_L
// M6 STAGE 8b TRANCHE 2 (au_pac.mod:3183 + :3185, FUSED as the market sibling is)
AU_Q_NMK_DEM_L
AU_C_RENT_K   // ROW NL2-A3: rent consumption at a zero dwelling gap, $bn (OD output at the capital stock / au_od_rent)
// ---- M6 STAGE 7 STEP K (au_pac.mod:2714, :2726) ----
AU_USTAR_GAP
AU_UBAR_EFF
AU_NAIRU_REP
// ---- M6 STAGE 8 ITEM E: production's three DIVISION COMPOSITION TILTS (au_pac.mod:3159,
// :3161, :3163). Report-only in production's own declarations (:167-169). ----
AU_TILT_CST
AU_TILT_GDS
AU_TILT_SVC
// ---- T9 TRANCHE 1 (G13's reporting-only rows): the three DIVISIONAL REPORTING GAPS and
// their sum (au_pac.mod:3165, :3167, :3169, :3171). REPORTING-ONLY in production too. ----
AU_YHAT_CST_REP
AU_YHAT_GDS_REP
AU_YHAT_SVC_REP
AU_YHAT_SAT_SUM_REP
// ---- T9 TRANCHE 2: one accumulator over an object this block already carries ----
// ⛔ AU_DLN_K_NM IS NOT HERE, AND ITS ABSENCE IS A RULING, NOT AN OMISSION -- see [E10] below.
AU_D_IAD_E
// STAGES M3/M4 (register 1.-512): the three Leontief employment leaves and production's four-sector employment gap
AU_NMKS   // ROW IG6 (register 1.-555): non-market EFFICIENCY, the persistent carrier of the non-market shock
AU_NLEAF_M AU_NLEAF_NMK AU_NLEAF_AG   // ROW IG5 (register 1.-553): AU_N_LEVEL_AGG RETIRED -- the u-gap reads the exact sum
AU_DWS   // ROW IGDW (register 1.-552): the dwelling gap's SHOCK component, delivered as rent consumption in simulation/identities (AU_C_RDEV)
;

varexo
AU_Q_M AU_Q_NMK AU_Q_AG AU_Q_DW AU_KM_L   // STAGE M3: sector output levels (identities) and mining capital (mining block), foreign reads; ROW NL2-A3: AU_Q_DW, the rent base
AU_NADJ_M AU_NADJ_NMK AU_NADJ_AG   // STAGE M3: the leaves' launch-window centring constants (data/build_sector_layer.m)
AU_QM_TREND   // ROW N1.10c: the mining trend (exogenous), foreign read -- the use identity's labour leg de-trends against it
AU_WDR_DD_BAR   // ROW XC (R429b, register §1.-1161): world demand's REFERENCE (build_dbase.m; = AU_WDR_DD on history), foreign read
AU_BUF_M   // ROW IG3 (register 1.-545): the supply buffers (exports.mod), foreign reads
AU_IB_M
AU_IB_NM
AU_IB_AG   // ROW M2(a) (ruling R418, register §1.-1146; review M2): farm GFCF, exogenous, a foreign read
AU_IH
AU_NSUP_L
AU_LSUP_L
AU_EFF_L
AU_UBAR
AU_Y_GAP
AU_POP_L
AU_WDR_L
// ---- S1 (Stage 2, PREREG_S1_WDR_SEAM.md): the world-demand de-drift RATE, %/q. ONE
// constant cannot serve a 1.2994 history and a ~0.556 projection (§1.-224's lesson), so
// the rate is a SERIES: history ≡ build_dbase.m's derived sample mean (the SAME constant
// AU_WDR_DD's history is built with — the paired treatment, seam-asserted in supply.m);
// the projection carries the rate auspac_baseline gives AU_WDR_L itself (production's
// g_world = g_y restriction, au_pac.mod:1198/:2956 — dln_wdr − g_world = 0 absent shocks).
AU_G_WORLD
// ---- S2 (Stage 2, PREREG_S2_IAD_SEAM.md): the IAD de-drift rate, FRACTION/q (the 0.0075
// unit class — a DIFFERENT class from AU_G_WORLD's %/q; the declarations say so, trap 40).
// History ≡ m5.g_y/100 = 0.0075 (the same constant the IADv/IADE history recursion uses —
// paired, seam-asserted in supply.m); the projection carries g_y* under auspac_baseline's
// iad_dedrift_mode, with AU_IAD_E_L extended at the same rate (the paired half). SUPERSEDED at ROW MI6 (2026-09-22, register 1.-522):
// AU_IAD_E_L is an EQUATION in imports.mod from that row, so it is endogenous in the JOINT model and the projection no longer extends it;
// it stays varexo HERE because this block does not own it, which is the ordinary foreign-read convention.
AU_G_IAD
// ---- S10 (Stage 2, PREREG_S10_ONE_RATE.md, the principal's one-rate packet): the demand
// identity's ONE de-drift/READD rate, %/q (the 0.75 unit class — AU_G_WORLD's class, NOT
// AU_G_IAD's fraction class; every reader keeps its visible /100 bridge). Production's
// identity is homogeneous because ONE rate serves every leg and the READD (its g_qnm is
// DERIVED from the adding-up identity, §1.-220(2)); AUSPAC's hardcoded 0.75 set rode a
// ~0.556 projection and carried the whole +0.0386 VA wedge (§1.-229(2), desk-confirmed).
// History ≡ production's g_qnm = 0.75 (the same constant build_dbase's QDEM recursion
// uses — paired, seam-asserted in supply.m WITH the one-rate premise assert); the
// projection carries g_y* under auspac_baseline's qnm_dedrift_mode.
// ⭐⭐ ROW N1.0b / R69 (register §1.-465) BROADENED ITS ROLE, and the name is now narrower than
// the object. It is THE AUSPAC'S ONE GROWTH RATE for every de-drift whose HISTORY IS HAND-BUILT IN
// build_dbase.m AT PRODUCTION'S CONSTANT — since 2026-09-19 seven identities, not just the demand
// one, and the test for membership is exactly that (not "every de-drift"):
//   supply.mod   AU_K_DW_G   AU_YHAT_DOM   AU_HD_GAP   AU_Q_NM_DEM_L
//   exports.mod  AU_XDD
//   fiscal.mod   AU_K_G_G  AU_K_G_L  AU_QN_G_L  (and the B_F/B_G/B_H flow de-drifts, T4)
// ⛔ NOT AU_W_G_GAP / AU_W_G_RES, and the exclusion is MEASURED, not stylistic. Their history is
// built in fiscal.m FROM the parameter, so it follows au_g_y automatically — they never had the
// two-era problem. Put on this varexo, their erosion factor CHANGES VALUE AT THE LAUNCH DATE inside
// a forward-looking wealth accumulator and MCE's terminal seed stopped converging at T=200.
// ⛔ CONSEQUENCE WORTH KNOWING BEFORE YOU TOUCH `qnm_dedrift_mode`: that option now governs the
// dwelling accumulator and the public-capital chain as well as the demand identity. Its 'bgp'
// default is the ruled setting; anything else is a joint sensitivity across all of them.
// ⛔ WHY A VAREXO AND NOT au_g_*: ONE CONSTANT CANNOT SERVE A 0.75-HISTORY AND A ~0.556 PROJECTION
// (the S1/AU_G_WORLD class, stated for g_iad at :262). R69 moved au_g_* to AUSPAC's own BGP, so
// the constants stopped being able to do the history half — measured as nine residual-free
// identities breaking by exactly the 0.197382 %/q difference (§1.-465).
AU_G_QNM
res_AU_KB
res_AU_KH
res_AU_KB_NM
res_AU_KB_AG   // ROW M2(a) (ruling R418, register §1.-1146; review M2)
res_AU_U_GAP
res_AU_HD_GAP
// ---- M5 STEP B+C inputs (all dbase series; endogenous in the joint model) ----
// ⛔ M6 STAGE 7 STEP L2 REMOVED AU_HH_COR FROM THIS BLOCK'S DECLARATIONS, and the removal is a
// CONSEQUENCE worth naming: naming production's dln_c as AU_DLN_C left this block reading the
// GROWTH object and never the LEVEL, so Dynare's `not used in model block` check fired -- a
// declared-but-unread variable. The check is right and the declaration is gone rather than
// bypassed with `nostrict`. ⭐ Naming an object can ORPHAN ITS INPUT'S DECLARATION.  [superseded 2026-09-26, ROW NL2-A3]
AU_DLN_C   // M6 STAGE 7 STEP L2: production's dln_c, defined in consumption.mod
AU_HH_COR   // ROW NL2-A3: RE-DECLARED -- the non-market content sum reads the consumption LEVEL (the STEP L2 removal above is superseded)
AU_X_NR AU_X_RES   // ROW NL2-A3: the export split (exports.mod), foreign reads
AU_X_AG AU_IV_FARM   // ROW FS3 (R414, register §1.-1136): farm exports (exports.mod) and farm inventories (exogenous, ABS data), foreign reads
AU_IB
AU_G
AU_X
AU_M
AU_IG
AU_S_GAP
AU_QNM_CYC
AU_QM_GAP
AU_XDD
AU_IAD_L
AU_IAD_E_L
AU_YHAT_US
res_AU_YHAT_AG_GAP
res_AU_YHAT_NMK_GAP
res_AU_YHAT_DW_GAP
res_AU_DWS
res_AU_NMKS   // ROW SP.N1 (R352, register 1.-1043): keeps AU_NMKS = 0 on history when the non-market gap carries the measured cycle (the res_AU_DWS pattern); 0 in projection
res_AU_IV_STOCK
res_AU_EPS_Q          // M5 STEP D: production's eps_q, carried by AU_EPS_Q so ONE residual
// ---- M6 STAGE 3 ----
// ⭑ AU_N is the EMPLOYMENT block's PAC host. Block-local it is exogenous; in the joint
// model it resolves to that host, which is what makes u_gap an identity in employment
// exactly as production's is. AU_NSTAR_L is already declared above.
AU_N
res_AU_LFP_GAP        // production's eps_lfp (au_pac.mod:2731)
res_AU_H_GAP          // production's eps_h   (au_pac.mod:2736)
res_AU_H_STAR_GAP     // production's eps_hstar (au_pac.mod:3447)
res_AU_LFP_STAR       // M6 STAGE 7 STEP I -- production's eps_lfpstar (au_pac.mod:3450)
res_AU_USTAR          // M6 STAGE 7 STEP K -- production's eps_ustar (au_pac.mod:2714)
;

parameters
au_delta_k
au_delta_h
au_ces_sigma
au_ces_alpha
au_ces_gamma_l
au_ces_kl0_nm   // ROW 11.27: the sector CES's declared base-quarter capital share (build_dbase.m)
// ⛔⛔ au_u_rho AND au_okun ARE GONE WITH THE EQUATION THEY PARAMETERISED (gate G4).
// They were AUSPAC's only ESTIMATED slack relation and production has no counterpart
// for them at all; see the AU_U_GAP block below. [superseded]
// ---- M6 STAGE 3: production's labour constants, every one PORTED (supply.m reads them
// from model_object.json and asserts each to 1e-12; none is typed as a value here).
au_phi_lfp
au_rho_lfp
au_alpha_lfp_u
au_rho_h
au_alpha_h_y
au_lambda_h
au_rhoh_star
// ⛔⛔ M6 STAGE 7 STEP I -- THE NAME IS A CHECK D DECISION. Production's parameter is
// `rho_lfpstar`, and the natural AUSPAC spelling `au_rho_lfpstar` is SHADOWED by `au_rho_lfp`
// six lines up (AU_LFP_GAP's own persistence) -- Dynare's OLS parser resolves by strfind and
// THIS BLOCK CALLS dyn_ols three times. `au_rho_lfps` and `au_rho_lfpst` fail the same way.
// `au_lfpstar_rho` is clean against all 1015 compiled AUSPAC names in BOTH directions.
au_lfpstar_rho
// ---- M6 STAGE 7 STEP K. READ from model_object.json by supply.m, asserted to 1e-12.
au_rho_ustar au_u_star_ss
au_rho_hd
au_g_pop
au_kappa_xq
au_rho_wdrcap
au_chi_wdrcap
// [superseded] `au_g_world` was declared here until S1 (Stage 2, 2026-08-31): the de-drift
// rate is now the varexo AU_G_WORLD above, and the parameter is retired — its one reader
// was the AU_WDR_DD equation. The derived value still lives in supply_calib.mat (build_dbase
// derives it and supply.m seam-asserts the dbase series against it).
// ---- M5 STEP B+C. ALL READ from dynare/aux/model_object.json by supply.m and asserted
// equal to production's to 1e-12 in the block report. Placeholders below are never used.
// [superseded] `au_g_iad_s`/`au_g_iad_e` were in this list until S2 (Stage 2, 2026-08-31,
// PREREG_S2_IAD_SEAM.md): the IAD de-drift rate is now the varexo AU_G_IAD below — one
// constant cannot serve a 0.75-history and a ~0.556 projection (the S1/AU_G_WORLD class).
// [superseded] `au_g_qnm` was in this list until S10 (Stage 2, 2026-08-31,
// PREREG_S10_ONE_RATE.md): the demand identity's rate is now the varexo AU_G_QNM above —
// its one reader was AU_Q_NM_DEM_L's READD, which now shares the identity's ONE rate. The
// other g_j stay: their remaining readers are host anchors, fiscal relative pairings and
// accumulation/discount constants (the prereg's STAY rows), not the identity.
// ⭐ [superseded 2026-09-19, ROW N1.0b / R69, register §1.-465] The STAY set is SMALLER than that
// sentence says. Nine further identity de-drifts moved onto AU_G_QNM — the ones whose HISTORY is
// hand-built at production's constant (listed at the AU_G_QNM declaration above). What genuinely
// STAYS on these constants: the estimated PAC/ECM host anchors (every one carries a res_*), the
// relative pairings (au_g_g - au_g_y), and the identities whose history the block builders rebuild
// from pval and which therefore follow the parameter automatically. Those constants now carry the
// AUSPAC's OWN BGP, not production's 0.75.
au_g_y au_g_c au_g_ib au_g_ih au_g_g au_g_x au_g_m
// M6 STAGE 8b TRANCHE 1 -- READ from production's kappa_qh by supply.m
au_kappa_qh
// STAGES M3/M4 (register 1.-512): production's four-sector employment composite. All READ by supply.m; au_nsec is the VISIBLE SWITCH.
au_n_q_m au_n_q_nmk au_n_q_ag au_a3_nem   // ROW IG5: au_nmkt_share and au_nsec RETIRED; the sector shares moved to simulation/identities (ABS data, build_sector_layer.m)
// M6 STAGE 8b TRANCHE 2 -- the NON-MARKET domestic-content shares. All READ from
// production by supply.m and asserted to 1e-12.
// ⛔⛔ au_n_gi IS DECLARED HERE AND THAT COST A BLOCK CHECK. It is already live in the
// JOINT model at production's exact 0.019174845957, declared in fiscal.mod:167 -- and I
// checked existence against auspac_model_object.json, which IS the joint namespace, and
// concluded it needed no declaration. TRAP 35: a block compiles against its OWN .mod, and
// a joint-model artefact does not tell you what a block file declares. The preprocessor
// said `Unknown symbol: au_n_gi` and the abort counter was the only line of the block
// check that did not read green. supply.mod already re-declares au_w_gc / au_w_nm_g /
// au_w_gi for exactly this reason; au_n_gi simply had no prior reader in this block.
au_n_cnr au_n_crent au_n_ib au_phi_mcapex_nmk au_n_ih
au_n_xoth au_n_xres au_n_xag au_w_qn_nmk au_n_gi au_od_rent
au_chi_csup au_eta_xm au_b_xres au_chi_xsup au_chi_xdd au_mn_xres_c
au_xres_leff   // ROW N1.10c: 1 - kappa_qk_m, READ in supply.m. ⭐ ROW MI8 (2026-09-22) reuses it for AU_IV_M and AU_QNM_ABS: it is the SAME
               // economic object (the effective-labour leg of mining capacity) and the SAME number, so a fourth alias for 1 - kappa_qk_m
               // would be the defect the audit of 2026-09-22 already named (three names -- au_x_qm_leff, au_xres_leff, au_ypot_qk -- for it).
au_qm_els0     // ROW MI8: the launch value of AU_ELS_L - AU_QM_TREND, READ in supply.m; the SAME normalisation consumption.mod calls au_elsqmt_launch
au_rho_ag   // ROW FS3 (R414, register §1.-1136): au_eta_xag, au_chi_xagcap, au_chi_xag retired with AU_X_AG_CAP and AU_IV_AG
au_w_c au_m_cnr au_s_crent au_m_crent
au_w_ib au_m_ib au_w_ib_m au_phi_mcapex_dom
au_w_ih au_m_ih au_w_gc au_m_g au_w_gi au_m_gi
au_w_x au_m_xoth au_w_x_res au_m_xres au_w_x_ag_val au_m_xag
au_phi_msub au_w_m au_w_m_ne au_w_m_e
au_theta_dem au_w_qn_nm au_kappa_mqc au_rho_abs
au_rho_nmk au_beta_nmk_xed au_beta_nmk_c au_rho_dw au_beta_dw_c
au_yhat_nmdem_const
// ---- M5 STEP D. All READ from model_object.json by supply.m, asserted to 1e-12.
au_lambda_iv au_psi_iv au_chi_ivm au_chi_ivmcap
au_w_qn_ag au_w_qn_m au_w_nm_g au_rho_ynm
au_ldsh_c au_ldsh_ibt au_ldsh_ih au_ldsh_gc au_ldsh_gi au_ldsh_x au_ldsh_m au_ldsh_ibm   // ROW NL4-E3 (R101(d)/R114): LAUNCH real expenditure shares (accounting); DERIVED by
                                           // ydom_launch_shares.m, set in supply.m. `au_ldsh_ib` is
                                           // DELIBERATELY absent so `ibt`/`ibm` do not collide by
                                           // substring (dyn_ols resolves parameters by substring).
// ---- M6 STAGE 8 ITEM E: the three division composition tilts (au_pac.mod:3159/:3161/:3163) ----
au_theta_tilt
au_o_cst_c au_o_cst_ib au_o_cst_g au_o_cst_x au_s_div_cst
au_o_gds_c au_o_gds_ib au_o_gds_g au_o_gds_x au_s_div_gds
au_o_svc_c au_o_svc_ib au_o_svc_g au_o_svc_x au_s_div_svc
;

// Placeholders only. supply.m OVERWRITES all five calibrated values from
// data/supply_calib.mat, which build_dbase.m writes from the SAME constants it used to
// construct the series — so there is one source and a mismatch is impossible rather
// than merely unlikely. Hardcoded baselines have silently decoupled from their source
// three times in this repo; this file is not allowed to be the fourth.
au_delta_k     = 0.0134;
au_delta_h     = 0.00718;
au_ces_sigma   = 0.5366;
au_ces_alpha   = 0.35;
au_ces_gamma_l = 4.5;
au_ces_kl0_nm  = -0.7;   // ROW 11.27: placeholder; supply.m assigns it from supply_calib.mat
// Placeholders only — supply.m overwrites every one from the compiled production model.
au_phi_lfp     = 0.5;
au_rho_lfp     = 0.85;
au_alpha_lfp_u = -0.15;
au_rho_h       = 0.7;
au_alpha_h_y   = 0.5;
au_lambda_h    = 0.1;
au_rhoh_star   = 0.9;
au_lfpstar_rho = 0.97;   // M6 STAGE 7 STEP I placeholder -- supply.m READS it from the compiled model
au_rho_ustar = 0.97; au_u_star_ss = 4.5;   // M6 STAGE 7 STEP K placeholders -- supply.m READS both
// M5 STEP A placeholders. supply.m OVERWRITES all four from dynare/aux/model_object.json
// (the compiled production model) and ASSERTS equality to 1e-12 in the block report.
au_kappa_xq    = 0.24;
au_rho_wdrcap  = 0.90;
au_chi_wdrcap  = 1.00;
au_rho_hd      = 0.714;   // placeholder; supply.m overwrites from supply_calib.mat
au_g_pop       = 0.35;    // placeholder; supply.m overwrites from supply_calib.mat (production g_pop, ladder row 1.5)

// M5 STEP B+C placeholders — supply.m OVERWRITES every one from the compiled production
// model and ASSERTS equality to 1e-12. au_yhat_nmdem_const is the ONE exception: it is a
// DECLARED NORMALISATION estimated on history (see the equation), not a ported value.
au_g_y = 0.75; au_g_c = 0.75; au_g_ib = 0.75; au_g_ih = 0.75; au_g_g = 0.75;
au_kappa_qh = 1;   // ROW IG4 (register 1.-548): IMPOSED 1 by supply.m -- ownership of dwellings is pure capital
au_n_q_m = 0.2414; au_n_q_nmk = 0.2538; au_n_q_ag = 0.25; au_a3_nem = 0.1762;   // placeholders; supply.m READS and asserts every one
// TRANCHE 2 placeholders; supply.m READS production's n_cnr/n_crent/n_ib/phi_mcapex_nmk/
// n_ih/n_xoth/n_xres/n_xag/w_qn_nmk and overwrites every one. Never used as written.
au_n_cnr = 0.1; au_n_crent = 0.002; au_n_ib = 0.02; au_phi_mcapex_nmk = 0.02;
au_n_ih = 0.018; au_n_xoth = 0.075; au_n_xres = 0.007; au_n_xag = 0.007;
au_w_qn_nmk = 0.1849; au_n_gi = 0.019174845957;   // fiscal.mod:211's value; supply.m re-asserts it
au_od_rent = 0.81;   // ROW NL2-A3 placeholder; supply.m SETS dw_c/s_crent_val from the IO bridge; build_sector_layer asserts it equals the identities value
au_g_x = 0.75; au_g_m = 0.75;
au_chi_csup = 1; au_eta_xm = 1; au_b_xres = 0; au_chi_xsup = 1; au_chi_xdd = 1;
au_xres_leff = 0.49;   % ROW N1.10c placeholder -- supply.m SETS it to 1 - kappa_qk_m
au_qm_els0 = 0;        % ROW MI8 placeholder -- supply.m SETS it from the dbase
au_mn_xres_c = 0.735062; au_rho_ag = 0.6766;
au_w_c = 0.55; au_m_cnr = 0.583593099397; au_s_crent = 0.217552; au_m_crent = 0.143806528467;
au_w_ib = 0.13; au_m_ib = 0.625309159306; au_w_ib_m = 0.21; au_phi_mcapex_dom = 0.625309159306;
au_w_ih = 0.06; au_m_ih = 0.766969862411; au_w_gc = 0.20; au_m_g = 0.310886456482;
au_w_gi = 0.04; au_m_gi = 0.686627188928;
au_w_x = 0.25; au_m_xoth = 0.645614813588; au_w_x_res = 0.515788; au_m_xres = 0.176129566508;
au_w_x_ag_val = 0.040509; au_m_xag = 0.332606961056;
au_phi_msub = 1; au_w_m = 0.23; au_w_m_ne = 0.95; au_w_m_e = 0.05;
au_theta_dem = 0; au_w_qn_nm = 0.583; au_kappa_mqc = 0; au_rho_abs = 0.90;
au_rho_nmk = 0.2134; au_beta_nmk_xed = 0.08; au_beta_nmk_c = 0.12;
au_rho_dw = 0.945; au_beta_dw_c = 0.053;
au_yhat_nmdem_const = 0;

// M6 STAGE 8 ITEM E placeholders — supply.m overwrites every one from the compiled model via
// pprod and asserts to 1e-12 (CONTROL E-C1/C2/C3). Sixteen new names; every one was tested
// against all 668 compiled AUSPAC parameters BEFORE the equations were written, and none was
// already declared and none shadows an existing name (trap 15/16).
au_theta_tilt = 0.05;
au_o_cst_c = 0.017809337548; au_o_cst_ib = 0.225677161498;
au_o_cst_g = 0.023313814201; au_o_cst_x = 0.026296925979; au_s_div_cst = 0.129752;
au_o_gds_c = 0.061002559327; au_o_gds_ib = 0.074922083956;
au_o_gds_g = 0.029055167573; au_o_gds_x = 0.066187871437; au_s_div_gds = 0.138829;
au_o_svc_c = 0.409104754443; au_o_svc_ib = 0.324709913852;
au_o_svc_g = 0.258517474708; au_o_svc_x = 0.298295524453; au_s_div_svc = 0.731419;

// M5 STEP D placeholders — supply.m overwrites every one from the compiled model.
au_lambda_iv = 0.2553; au_psi_iv = 0.1978; au_chi_ivm = 1; au_chi_ivmcap = 1;
au_w_qn_ag = 0.0213; au_w_qn_m = 0.118; au_w_nm_g = 0.577098;
au_rho_ynm = 0.3;
au_ldsh_c = 0.55; au_ldsh_ibt = 0.13; au_ldsh_ih = 0.06; au_ldsh_gc = 0.2; au_ldsh_gi = 0.04; au_ldsh_x = 0.25; au_ldsh_m = 0.23; au_ldsh_ibm = 0.0273;   // ROW NL4-E3 placeholders; supply.m sets
                                                                          // the DERIVED launch shares

model;

  // ---- capital: two perpetual-inventory stocks, one identity each.
  // Production carries delta_k for business capital (au_pac.mod:1253) and delta_h for
  // dwellings (:1597), and a single rate cannot serve both: a one-stock PIM at delta_k
  // undershoots the ABS stock's measured growth by 23% against the two-stock's 10%.
  // The residuals exist so the identity can be INVERTED and walled, not because
  // anything is meant to drive them.
  [name='AU_KB']
  // ⭐ ROW RV2.3 (E8; R364, register §1.-1059): the SUM of the two stocks the model carries -- mining investment depreciates at au_delta_k_m inside
  // AU_KM_L's own PIM (mining.mod), not at au_delta_k. On history it is the SP.KS identity (build_dbase.m:689, AU_KM_L = log of the ABS stock).
  // [superseded] AU_KB = (1 - au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM) + res_AU_KB;
  // ROW M2(a) (ruling R418, register §1.-1146; review M2): + the farm stock, so AU_K (aggregate potential) keeps farm capital. [superseded 2026-11-07] AU_KB_NM + exp(AU_KM_L) + res_AU_KB
  AU_KB = AU_KB_NM + exp(AU_KM_L) + AU_KB_AG + res_AU_KB;

  [name='AU_KH']
  AU_KH = (1 - au_delta_h)*AU_KH(-1) + AU_IH + res_AU_KH;

  [name='AU_K']
  AU_K = AU_KB + AU_KH;

  // ---- THE DWELLINGS-PER-CAPITA SCARCITY GAP (register §1.-96; rule
  // research/dd_twin_ih_port_2026-08-22/DECISION_RULE.md). Production's own law,
  // au_pac.mod:2533:  hd_gap = rho_hd*hd_gap(-1) + (dln_pop_bar - dln_k_dw)
  // — it rises when population outgrows the dwelling stock, and the dwelling target
  // loads it at a_ih_hd = 0.301, as large as the income loading itself. This is the
  // REALIZED law and it lives HERE because AU_KH does; the dwelling block carries the
  // agents' PERCEIVED AR(1) for its companion and is deliberately not cherrypicked —
  // AUSPAC's established perceived/realized convention (§1.-72), the same one
  // AU_I_GAP already follows.
  //
  // ⚠ ONE diff() OF A DIFFERENCE, never two diff() terms combined with a minus: that
  // shape aborts dynare-preprocessor 7.0 on an unguarded std::optional (§1.-73/§1.-78).
  // It is also the clearer statement — hd_gap accumulates the growth of population PER
  // DWELLING. FRACTION class (accumulated log differences), like production's, so
  // a_ih_hd ports with NO /100 bridge; the block's other ll component AU_I_GAP is
  // PERCENT and carries its bridge at its own weight.
  //
  // au_rho_hd is PORTED, not estimated — a theory-side persistence (coefficient policy:
  // impose targets, estimate speeds, calibrate where unidentified and disclose).
  // The loop it closes is NEGATIVE feedback and is broken by TWO lags: more building ->
  // bigger AU_KH -> less scarcity -> lower AU_IH_TARGET(-1) -> less building, with the
  // host reading the target at a further lag. pilot_gate WALL 12 asserts this identity
  // inverts to machine zero against the bridge's own construction.
  [name='AU_HD_GAP']
  // ladder row 1.5 / T9 (2026-09-02): DEVIATIONS from the two drifts, so the SS is 0 as production's
  // hd_gap (au_pac.mod:2533) is; build_dbase.m builds the history identically (Check H is the wall).
  // ROW N1.0b / R69 (register §1.-465): the DWELLING leg de-drifts by the varexo AU_G_QNM, whose
  // history is production's rate — the same constant build_dbase.m:670 built this history with, so
  // WALL 12 inverts to machine zero at any value of au_g_*. ⛔ au_g_pop STAYS: trend population is
  // a different object with its own source (supply_calib), not one of R69's seven.
  AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1) + (diff(AU_POP_L) - au_g_pop/100) - (diff(log(AU_KH)) - AU_G_QNM/100) + res_AU_HD_GAP;

  // ---- trend labour input, WITH THE NAIRU CARRIED AS A LIVE FACTOR. AU_NSUP_L and
  // AU_LSUP_L are trend labour supply in heads and in hours EXCLUDING the (1 - u*/100)
  // margin; it is multiplied back in HERE rather than folded into the bridge series.
  // That is what makes AU_UBAR a MODEL STATE. Without this split a NAIRU shock — one of
  // the ten certified standard shocks — has literally no transmission in AUSPAC,
  // because the NAIRU would only ever have entered through data already built. It is
  // production's own wiring: dln_n_star_bar carries dln_emprate, which IS the NAIRU
  // margin (au_pac.mod:2711), into trend employment and hence into potential output.
  // ⚠ It does NOT make the NAIRU structural — see the header. It makes it LIVE.
  // ---- ⭐⭐⭐ M6 STAGE 7 STEP K: production's NAIRU GAP (au_pac.mod:2714), and the HALF OF D1
  // THAT IS ACTUALLY A GAP. shock_battery.m:169 records the debt as a convention mismatch --
  // "production's u_star_gap is AR(0.97) and STATIONARY; AUSPAC's AU_UBAR is an exogenous
  // LEVEL with no law at all". That is right, and it is only half the story.
  //
  // ⭐⭐ THE TRANSMISSION IS **NOT** THE GAP; THE PROCESS IS. Production's NAIRU reaches real
  // activity through exactly one channel, dln_emprate = -(u_star_gap - u_star_gap(-1))/(100 -
  // u_star_ss) (:2717), accumulated into ln_N_eff (:2468) and dln_n_star_bar (:2711). AUSPAC
  // writes log(1 - AU_UBAR/100) in the two counterpart equations. MEASURED: d log(1-u/100)/du at
  // u = u_star_ss = 4.5 is -0.0104712590 against production's -1/(100-u_star_ss) =
  // -0.0104712042, a relative difference of 5.2e-06. PRODUCTION LINEARISES THE LOG; THE AUSPAC
  // TAKES THE EXACT ONE. supply.m asserts this rather than trusting the comment.
  // ⇒ The obvious reading of D1 -- "replace the level form with production's growth form" --
  // would be WRONG TWICE: it would discard a measured data trend AND swap an exact log for a
  // linearisation. What AUSPAC actually lacked is the STATIONARY AR(0.97) STATE.
  //
  // ⭑ ADDITIVE, AND THE DATA TREND IS KEPT. AU_UBAR stays exactly what it is; the gap is ADDED,
  // is IDENTICALLY ZERO ON HISTORY (SS = 0, res_AU_USTAR unfired), and so changes NOTHING about
  // the baseline -- supply.m asserts AU_UBAR_EFF == AU_UBAR on history to 1e-12.
  // ⛔ THE CIRCULARITY HALF OF D1 IS UNTOUCHED AND CANNOT BE FIXED HERE: shock_battery.m calls it
  // "production's defect as much as AUSPAC's", potential being defined off a gap measured
  // against potential. This closes the CONVENTION half only.
  // ⛔⛔ AND THE SHOCK DEFINITION IS DELIBERATELY NOT CHANGED. shock_defs.m:34/37 still shock
  // AU_UBAR as a permanent level (ARM A) and its 0.97 decay (ARM B). ARM A's stated justification
  // -- "the only [convention] available without importing a production parameter" -- is now FALSE,
  // but changing the arms changes WHAT THE AUSPAC IS SCORED ON for 13 eps_ustar legs, and improving
  // a score by changing the test is the thing ruled against at P67D. Structure here; the
  // measurement and any change to the arms is a separate step with the principal sighted.
  [name='AU_USTAR_GAP']
  AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1) + res_AU_USTAR;

  // ⭑ ONE PLACE FOR THE CONCEPT. The NAIRU is read in FOUR equations below (ROW NL3-B1: AU_U_GAP); separate
  // `AU_UBAR + AU_USTAR_GAP` expressions would be three places for a future edit to diverge.
  [name='AU_UBAR_EFF']
  AU_UBAR_EFF = AU_UBAR + AU_USTAR_GAP;

  // production's nairu_rep (:2726), report-only: the time-varying NAIRU LEVEL in pp. ⚠ INERT by
  // construction -- production's own is report-only too, so an AUSPAC counterpart that nothing reads
  // REPRODUCES that rather than manufacturing it.
  // ⚠ RV2.6: REPORTING-ONLY. It adds the gap to the reference's CONSTANT au_u_star_ss (4.5), while the model runs on AU_UBAR_EFF = AU_USTAR_GAP +
  // AU_UBAR (a 40-quarter trailing mean): the two differ by AU_UBAR - 4.5. Read AU_UBAR_EFF for the NAIRU the model uses.
  [name='AU_NAIRU_REP']
  AU_NAIRU_REP = au_u_star_ss + AU_USTAR_GAP;

  [name='AU_NSTAR_L']
  AU_NSTAR_L = AU_NSUP_L + log(1 - AU_UBAR_EFF/100);

  [name='AU_ELS_L']
  AU_ELS_L = AU_EFF_L + AU_LSUP_L + log(1 - AU_UBAR_EFF/100);

  // ---- the production function. This is au_pac.mod:2480's algebraic form verbatim:
  //   ln_QN_nm = le + (sigma/(sigma-1))*log( alpha*exp(((sigma-1)/sigma)*(ln_K - le)) + (1-alpha) )
  // with le the log of effective labour. Written on the RATIO (log K - le) so every
  // term inside the exponential is O(1) whatever the level of the stock.
  // ⚠ M6 STAGE 7 STEP K CORRECTED THIS SENTENCE. It said "AU_ELS_L is exogenous: it is trend
  // efficiency x trend employment x trend hours, and all three are trends." That was TRUE until
  // STEP K and is now FALSE: AU_ELS_L reads AU_UBAR_EFF, which carries the ENDOGENOUS
  // AU_USTAR_GAP. ⭐ Check T caught it — the closure test is exactly what that guard is for.
  // ⭑ THE PRACTICAL CONSEQUENCE IS STILL NIL, AND THAT IS A DIFFERENT CLAIM FROM THE OLD ONE:
  // AU_USTAR_GAP is identically zero on history and no CERTIFIED shock fires res_AU_USTAR, so
  // AU_ELS_L still differences to zero across every experiment the parity harness runs today.
  // It is a channel only a NAIRU shock can open, and opening it was STEP K's whole point.
  // Capital is the OTHER non-trend input — that is where potential output became endogenous
  // first, and it is deliberate (memory project_capital_in_potential_output: potential reads
  // ACTUAL capital, a standing production ruling).
  [name='AU_YSTAR_L']
  AU_YSTAR_L = au_ces_gamma_l + AU_ELS_L
             + (au_ces_sigma/(au_ces_sigma - 1))
               * log( au_ces_alpha*exp(((au_ces_sigma - 1)/au_ces_sigma)*(log(AU_K) - AU_ELS_L))
                      + (1 - au_ces_alpha) );

  // ============================================================================
  // ⭑⭑⭑ M5 STEP A — THE NON-MINING-MARKET SECTOR POTENTIAL (DECISION_RULE_M5A.md).
  // ADDITIVE ONLY: nothing above changes, and NOTHING IN THE AUSPAC READS THESE FOUR YET. [superseded] NL7-F2 2026-09-27: all four (AU_KB_NM, AU_WDR_DD, AU_WDR_CAP, AU_QN_NM_L) are now read -- AU_QN_NM_L by AU_YHAT_NM_DEM (M5 STEP B+C), and AU_KB_NM/AU_WDR_DD/AU_WDR_CAP feed AU_QN_NM_L's own law.
  // They exist because production's yhat_nm_dem (:3156) needs ln_QN_nm, and both frozen
  // quasi-industries need yhat_nm_dem. FINDINGS_M5_SCOPING.md §3 is the measurement.
  // ⛔ AU_YSTAR_L ABOVE IS DELIBERATELY UNTOUCHED. It is the AGGREGATE potential and must
  // keep AGGREGATE capital; swapping its input for AU_KB_NM would be a category error
  // dressed as a fidelity gain.
  // ============================================================================

  // ---- non-mining-market capital, production's ln_K_nm (:2465-2466). This is the AU_KB
  // line with the MINING FLOW REMOVED — production's CES input excludes mining AND
  // dwellings, and AUSPAC's AU_K = AU_KB + AU_KH includes both. The residual is here for
  // the same reason AU_KB's and AU_KH's are: so the identity can be INVERTED and walled
  // against build_dbase.m's own accumulation, not because anything is meant to drive it.
  [name='AU_KB_NM']
  AU_KB_NM = (1 - au_delta_k)*AU_KB_NM(-1) + AU_IB_NM + res_AU_KB_NM;

  // ROW M2(a) (ruling R418, register §1.-1146; review M2): the farm capital stock, the AU_KB_NM law on the farm flow (history: build_dbase.m's SP.KS fourth stock on ABS T63; the
  // residual carries the depreciation wedge between benchmarks, zero in projection).
  [name='AU_KB_AG']
  AU_KB_AG = (1 - au_delta_k)*AU_KB_AG(-1) + AU_IB_AG + res_AU_KB_AG;

  // ---- de-drifted world demand, au_pac.mod:2470 verbatim in SHAPE:
  //        ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world),  SS = 0
  // with g_world generalised to the SERIES AU_G_WORLD (S1, Stage 2, PREREG_S1_WDR_SEAM.md).
  // Production's g_world serves both regimes because dln_wdr = g_world + eps_wdr (:2956)
  // makes the de-drift net to ZERO absent shocks. AUSPAC runs on REAL data: the history
  // demeaning constant (sample mean 1.2994 %/q, the declared normalisation — 28×-harm fence
  // in research/bgp_audit_2026-08-31/FINDINGS_BGP_TRENDS.md §3) cannot equal the projection
  // rate (~0.556 %/q), and the one-constant form shipped a −0.74 %/q ramp into AU_WDR_CAP
  // and −0.178 %/q into sector potential on the projection (bgp_sector_seam_probe, §1.-227).
  // AU_G_WORLD's history ≡ that same derived constant (DD history bit-identical); its
  // projection carries the rate AU_WDR_L itself grows at, so the de-drift nets to zero
  // absent shocks — production's own property, restored.
  // ⚠⚠ THE /100 IS THE VISIBLE BRIDGE AND IT IS LOAD-BEARING. AU_G_WORLD is %/q
  // (au_pac.mod:1198 -> :1194 units), while AU_WDR_L is a FRACTION log level —
  // build_dbase.m:310 builds it as ln_wdr_obs_x100/100, its own visible bridge. Taking the
  // deviation in FRACTION is what lets au_kappa_xq below port 1:1 with NO second bridge.
  // fiscal.mod:97 and exports.mod:162-168 carry the identical idiom on their 0.75.
  // ⚠ ONE diff() of a single argument — never two diff() terms combined with a minus, the
  // shape that aborts dynare-preprocessor 7.0 (§1.-73/§1.-78), as AU_HD_GAP above notes.
  // NO RESIDUAL: an identity in a series AUSPAC already carries.
  [name='AU_WDR_DD']
  AU_WDR_DD = AU_WDR_DD(-1) + (diff(AU_WDR_L) - AU_G_WORLD/100);

  // ---- gradual capacity absorption, au_pac.mod:2472 verbatim. SS = 0, long-run gain 1:
  // capacity follows a permanent world-demand shift with a build lag instead of jumping
  // with it. NO RESIDUAL, same reason.
  [name='AU_WDR_CAP']
  // ⚖ ROW XC (R429b, register §1.-1161; PROVISIONAL): the state smooths world demand's REFERENCE, which equals AU_WDR_DD on history (every
  // history unchanged) and is held at launch on the projection, so a world-demand SHOCK no longer raises domestic potential (au_kappa_xq 0.24,
  // the reference model's export-capacity channel). Measured why (§1.-1160, Tier D XB -> XC): with it a GLOBAL productivity rise (home + world
  // demand +1 %) took GDP to +1.06 and consumption to +1.12; without it every volume lands on +1.
  AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1) + (1 - au_rho_wdrcap)*AU_WDR_DD_BAR;

  // ---- and the sector potential itself: au_pac.mod:2482, term for term.
  //   ln_QN_nm = (ln_N_eff + ln_lambdaN)
  //            + (sigma/(sigma-1))*log( alpha*exp(((sigma-1)/sigma)*(ln_K_nm - le)) + (1-alpha) )
  //            + kappa_xq*((1 - chi_wdrcap)*ln_wdr_dd + chi_wdrcap*ln_wdr_cap)
  // ⭑ AU_ELS_L IS THE RIGHT LABOUR INPUT AND THAT IS PRODUCTION'S OWN CHOICE, not an AUSPAC
  // simplification: ln_N_eff (:2468) is pop x partrate x hours x (1-u*) and ln_lambdaN
  // (:2670) is labour-augmenting technology — BOTH AGGREGATE. Production uses aggregate
  // labour and SECTORAL CAPITAL here. Only the capital needed splitting.
  // ⭑ au_ces_sigma / au_ces_alpha are production's sigma_nm / alpha_nm exactly (supply.m
  // reads C.sigma_nm / C.alpha_nm), so this CES and AU_YSTAR_L's are the same function.
  // ⛔ NO NEW LEVEL CONSTANT: au_ces_gamma_l is REUSED, so AU_YSTAR_L - AU_QN_NM_L is
  // EXACTLY the capital narrowing plus the capacity term and nothing else. A second gamma
  // would be a normalisation CHOICE, and declining to make one is the minimal-choice
  // option — disclosed here rather than buried.
  // ⛔ au_chi_wdrcap = 1 in the compiled model, so the (1 - au_chi_wdrcap)*AU_WDR_DD leg is
  // MULTIPLIED BY ZERO. It is written anyway — present and weightless — so the port is
  // verbatim and Check J's class is VISIBLE here rather than silently dropped.
  [name='AU_QN_NM_L']
  AU_QN_NM_L = au_ces_gamma_l + AU_ELS_L
             + (au_ces_sigma/(au_ces_sigma - 1))
               * log( au_ces_alpha*exp(((au_ces_sigma - 1)/au_ces_sigma)*(log(AU_KB_NM) - AU_ELS_L - au_ces_kl0_nm))   // ROW 11.27: normalised
                      + (1 - au_ces_alpha) )
             + au_kappa_xq*((1 - au_chi_wdrcap)*AU_WDR_DD + au_chi_wdrcap*AU_WDR_CAP);

  // ---- trend labour productivity: potential output per TREND head. This is the object
  // the price block's target is a markup over (§1.-75), so it is the single most
  // consequential equation in the block. ⚠ M6 STAGE 7 STEP K CORRECTED THE NEXT SENTENCE: it
  // said "AU_NSTAR_L is exogenous", which was true until STEP K and is now FALSE — AU_NSTAR_L
  // reads AU_UBAR_EFF, which carries the ENDOGENOUS AU_USTAR_GAP. ⇒ trend productivity now has
  // TWO channels by which a shock can reach it: the capital stock (four orders of magnitude
  // below the certified inflation response, computed in data/supply_construction_report.txt
  // rather than asserted) and, NEW, a NAIRU shock through AU_USTAR_GAP. ⭑ The second is
  // identically zero across every experiment the parity harness runs today, because no
  // CERTIFIED shock fires res_AU_USTAR — a channel only a NAIRU shock can open.
  [name='AU_PROD_TR']
  AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L;

  // ⭐ ROW 11.26 (2026-09-15, principal ruling R63, §1.-443): production's dln_prod = dln_lambdaN (au_pac.mod:2676) is LABOUR-AUGMENTING
  // technology. AU_PROD_TR above adds CAPITAL DEEPENING through the CES; this object keeps efficiency x hours per head and nothing else,
  // and is what the wage block reads. Log levels, fraction class; at a BGP its growth equals AU_PROD_TR's (the CES term is constant).
  [name='AU_PROD_LAB']
  AU_PROD_LAB = AU_EFF_L + AU_LSUP_L - AU_NSUP_L;

  // ======================================================================
  // ⭑⭑⭑ M6 STAGE 3, GATE G4 — THE REDUCED-FORM OKUN IS RETIRED FOR PRODUCTION'S
  // LABOUR-MARKET ACCOUNTING IDENTITY. Pre-registered in
  // research/dd_twin_irf_replication_2026-08-24/DECISION_RULE_M6S3.md.
  //
  // ⛔ WHAT WAS HERE, AND WHY IT HAD TO GO. [superseded]
  //     AU_U_GAP = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP + res_AU_U_GAP;
  // with both coefficients ESTIMATED by dyn_ols in supply.m. It was AUSPAC's ONLY
  // reduced-form slack relation, and production has NO COUNTERPART FOR IT AT ALL — not a
  // different calibration, not a simplification, no equation. Production's live
  // unemployment gap (au_pac.mod:2684) is an ACCOUNTING IDENTITY:
  //       u_gap = -ln_n_level + phi_lfp*lfp_gap
  // and au_pac.mod:2608 (ln_N = ln_N_star + ln_n_level) makes ln_n_level the employment
  // gap by production's own algebra. AUSPAC has both halves already.
  //
  // ⚠⚠ THE BELIEF CORE'S AU_U_GAP IS A DIFFERENT EQUATION AND IS NOT TOUCHED.
  // belief_core_eqns.inc carries production's b_u_gap (au_pac.mod:2106), a contemporaneous
  // Okun combination over three SECTOR gaps. That is the perceived law; this is the
  // realized one. THE LIVE AND BELIEF LAWS DIFFERING IS THE ZIMIC SPLIT WORKING, exactly
  // as the income-ratio pair does since §1.-188 — and confusing the two cost §1.-173 two
  // reversals. The core is not cherrypicked; this equation is.
  //
  // ⛔ UNITS — TWO VISIBLE BRIDGES SINCE ROW NL3-B1: AU_UBAR_EFF/100 (percent -> fraction) and the outer 100x (fraction -> percent).
  // [superseded 2026-09-26: ONE VISIBLE 100x, AND IT IS THE ONLY BRIDGE IN THIS EQUATION.]
  // AU_N_LEVEL and AU_LFP_GAP are FRACTION, production's own class for ln_n_level and
  // lfp_gap. AU_U_GAP is PERCENT and MUST STAY SO: AU_UBAR is percent, and thirty-two
  // belief loadings in the joint model were minted against that convention
  // (check_belief_fidelity.py's BRIDGE_CONST carries `u_gap: x100`). Changing the class
  // here would be a 100x error across the whole belief layer at once.
  //
  // ⚠ THE AGGREGATION IS DISCLOSED, NOT HIDDEN. Production DETERMINES ln_n_level at
  // au_pac.mod:2196 as a four-sector VA-weighted composite (ln_n_level_nm, ln_N_nmk,
  // ln_N_m, ln_N_ag); three of the four are STAGE 8 quasi-industries. AUSPAC's single
  // aggregate employment host stands in for the composite. So au_pac.mod:2194 adjudicates
  // SUBST and au_pac.mod:2684 adjudicates PORT — the equation is reproduced term for term,
  // one of its inputs is a substituted object, and the two classes are what keep that
  // visible instead of counting one AUSPAC series twice.
  //
  // ⭑ res_AU_U_GAP IS KEPT AND IS ZERO BY CONSTRUCTION ON HISTORY. Production's identity
  // carries no shock; AUSPAC keeps the residual so the inversion container and every
  // harness line that blanks it are untouched, and build_dbase.m repoints the SERIES to
  // this identity so the residual inverts to ~0 rather than absorbing the 0.39 pp wedge.
  // That the repoint is load-bearing is not asserted — supply.m measures it as control C1.
  [name='AU_N_LEVEL']
  AU_N_LEVEL = log(AU_N) - AU_NSTAR_L;

  // ==== STAGES M3/M4 (2026-09-21, register 1.-512): SECTOR EMPLOYMENT. Production's employment gap is a FOUR-SECTOR composite
  // (au_pac.mod:2196): the market PAC clone at weight share_n_nm - share_n_nmk - share_n_ag + three Leontief leaves (:2446, :2501, :2516).
  // The leaves are written in LEVELS -- sector output against effective labour supply, so a productivity or population shock leaves them
  // at zero in the long run (production nets the same labour-supply trend, growth by growth) -- and centred on the launch window by
  // AU_NADJ_*. ⚠ THEY LIVE IN THIS BLOCK, NOT IN simulation/identities, FOR A MEASURED REASON: aggregate() carries into the joint model
  // only the parameters a CHERRYPICKED equation uses; from identities the build died on 'Unknown symbol: au_n_q_m'.
  [name='AU_NLEAF_M']
  AU_NLEAF_M = au_n_q_m*(log(AU_Q_M) - AU_ELS_L) + au_a3_nem*(log(AU_IB_M) - AU_KM_L) + AU_NADJ_M;
  // ROW IG6 (register 1.-555): sector EFFICIENCY enters where aggregate efficiency (AU_EFF_L inside AU_ELS_L) does -- a positive non-market shock means
  // fewer workers for the same G (PEER-A c1nehuc*deffhuc). AU_NMKS is 0 on history and on every no-shock path, so it carries no residual.
  // ⚠ The residual is recovered INLINE from the gap law's terms, as AU_DWS does (ROW IGDW), NOT read as AU_EPS_NMK: an equation whose every
  // term is ~0 on the no-shock path has no scale, and the PF harness's RELATIVE residual test then cannot converge (measured: MCE's drive-off
  // reference stalled at relres 9.96e-08, rung 75 of 200, with the AU_EPS_NMK form; §1.-529's near-zero-identity class).
  [name='AU_NMKS']
  // [superseded 2026-10-27, row SP.N1 (R352, register 1.-1043)] "AU_NMKS is 0 on history ... so it carries no residual": the non-market gap's history is now the measured cycle, so the bracket (= res_AU_YHAT_NMK_GAP) is non-zero
  // on history and AU_NMKS would accumulate it as measured 'efficiency'. res_AU_NMKS = - that bracket (calibrateresiduals) keeps AU_NMKS = 0 on history (the res_AU_DWS pattern, ROW IGDW); in projection it is 0, so a shock to
  // res_AU_YHAT_NMK_GAP still feeds efficiency exactly as ROW IG6 built it. The inline form is kept (the MCE scale reason above).
  AU_NMKS = au_rho_nmk*AU_NMKS(-1) + (AU_YHAT_NMK_GAP - au_rho_nmk*AU_YHAT_NMK_GAP(-1) - au_beta_nmk_xed*AU_YHAT_US/100 - au_beta_nmk_c*AU_YHAT_NM_DEM(-1)) + res_AU_NMKS;
  [name='AU_NLEAF_NMK']
  AU_NLEAF_NMK = au_n_q_nmk*(log(AU_Q_NMK) - AU_ELS_L - AU_NMKS) + AU_NADJ_NMK;
  [name='AU_NLEAF_AG']
  AU_NLEAF_AG = au_n_q_ag*(log(AU_Q_AG) - AU_ELS_L) + AU_NADJ_AG;

  [name='AU_U_GAP']
  // STAGE M4 (register 1.-512): the employment gap inside the unemployment gap is the host's alone (au_nsec = 0) or production's four-sector
  // composite (au_nsec = 1). At 0 this line is algebraically the old one.
  // ROW IG5 (register 1.-553): the EXACT u-gap -- AU_N is the sum of the industries' employment, so its gap needs no composite (the composite counted the
  // host's gap at 0.644 on top of target legs already scaled by 0.644, §1.-550 F1). Law = history: build_dbase builds this exact form.
  // ROW NL3-B1 (2026-09-26): the EXACT gap. u/100 = 1 - (1-u*/100)*N/(LF_trend) gives u - u* = 100(1-u*/100)(1 - exp(N_LEVEL - LFP_GAP));
  // phi_lfp stays inside the exponent. ROW UGID (R508, 2026-12-08): supply.m sets it to 1, the whole participation gap, so the identity is the
  // labour-force accounting 1 - N/LF [superseded] (production's half-weight on participation, a disclosed hybrid). First order = (1-u*/100) x the
  // retired form [superseded: AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP )]. Ported per-pp u-gap coefficients are not rescaled.
  AU_U_GAP = 100*(1 - AU_UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP)) + res_AU_U_GAP;

  // ---- production's lfp_gap (au_pac.mod:2731): the discouraged-worker feedback from the
  // LAGGED unemployment gap. ⛔ Production reads u_gap(-1) in FRACTION; AU_U_GAP is
  // PERCENT, so the /100 is written here — the same bridge every other consumer of this
  // state already carries.
  [name='AU_LFP_GAP']
  AU_LFP_GAP = au_rho_lfp*AU_LFP_GAP(-1) + au_alpha_lfp_u*AU_U_GAP(-1)/100 + res_AU_LFP_GAP;

  // ---- production's h_gap (au_pac.mod:2736): labour hoarding, error-correcting to trend
  // hours. ⚠ IT READS yhat_au — THE AGGREGATE OUTPUT GAP, i.e. AU_Y_GAP — and NOT the
  // object M5 STEP E repointed the employment and consumption targets to. Production
  // writes alpha_h_y*yhat_au(-1) and that is what is here.
  // ⭑ A LEAF IN PRODUCTION TOO: h_gap is read by ZERO production equations, so an AUSPAC
  // AU_H_GAP that nothing reads REPRODUCES that inertness rather than manufacturing it.
  [name='AU_H_GAP']
  // ⭐ ROW SP.C1 (R212, register §1.-805): LIVE since SP.C1 -- heads = market total hours / exp(trend hours + AU_H_GAP), so this is the
  // margin the hours host does not adjust. ESTIMATED in supply.m on the CONTEMPORANEOUS gap (was the reference's hand-calibrated
  // 0.70/0.50 on the lagged gap, rejected at t -8.8, §1.-803). The "leaf" text above is history.
  // ⭐ ROW HM (the principal, 2026-12-12: "do option (a), hours law on the market gap"; register §1.-1250/-1251): the gap is the MARKET
  // sector's own demand gap AU_YHAT_NM_DEM/au_w_qn_nm (the object the hiring target L_HAT reads since review row 3.1), not AU_Y_GAP. WHY:
  // a permanent commodity level leaves AU_Y_GAP open for good (mining and non-market output against the one-CES potential, §1.-1250), so
  // hours per worker parked, heads fell, the u-gap parked and the wage law (R423) turned it into a permanent wage-inflation gap: W3e FAIL
  // on AU_PQ_NM at MBPF1. Re-estimated in supply.m on the same SP.C1 construction (t 2.67 on the market gap against 1.93 on AU_Y_GAP).
  // Fraction class both sides (AU_YHAT_NM_DEM is a share-weighted fraction gap; /au_w_qn_nm returns it to the sector's own units).
  AU_H_GAP = au_rho_h*AU_H_GAP(-1) + au_alpha_h_y*AU_YHAT_NM_DEM/au_w_qn_nm
           - au_lambda_h*(AU_H_GAP(-1) - AU_H_STAR_GAP(-1)) + res_AU_H_GAP;

  // ---- production's h_star_gap (au_pac.mod:3447): the trend-hours target AU_H_GAP
  // corrects to. A pure AR(0.9) on eps_hstar with SS = 0 and no data behind it, so it is
  // ZERO on history and the error-correction leg above collapses to -au_lambda_h*lag —
  // which is what production's does too. Written out and carried rather than folded away,
  // because a channel only a shock can open must still be visible.
  [name='AU_H_STAR_GAP']
  AU_H_STAR_GAP = au_rhoh_star*AU_H_STAR_GAP(-1) + res_AU_H_STAR_GAP;

  // ---- ⭐ M6 STAGE 7 STEP I: two more of production's labour-supply trend rows.
  // ⛔ BOTH ARE INERT ON ARRIVAL AND BOTH ARE ZERO ON HISTORY, and both facts were measured
  // BEFORE building rather than discovered after (trap 25, and STEP H's AU_TP_GAP lesson).

  // [I1] production's lfp_star_gap (au_pac.mod:3450): the TREND participation-rate gap, a pure
  // AR(0.97) on its own shock with SS = 0. ⛔ NOT AU_LFP_GAP six equations up -- that is
  // production's CYCLICAL lfp_gap (:2731), a discouraged-worker feedback from the unemployment
  // gap. Two different objects whose names differ by one word (trap 27).
  // ⚠ INERT ON ARRIVAL AND SAID SO. ⭐ M6 STAGE 7 STEP L1 CORRECTS THE REST OF THIS SENTENCE,
  // which said its only production reader dln_lfp_star "is UNADJUDICATED and belongs to STAGE 8b".
  // STEP I itself unblocked it and STEP L1 landed it as [I3] below; a count in a standing comment
  // is a claim and decays like any other (trap 23). Carried then because the object is real and
  // cheap, and because its absence would be the silent kind.
  [name='AU_LFP_STAR_GAP']
  AU_LFP_STAR_GAP = au_lfpstar_rho*AU_LFP_STAR_GAP(-1) + res_AU_LFP_STAR;

  // [I2] production's dln_h_star (au_pac.mod:2720): trend average-hours GROWTH, the exact
  // first difference of the trend-hours target directly above. No parameter, no residual --
  // production writes h_star_gap - h_star_gap(-1) and so does this.
  // ⛔⛔ PORTED AS AN EQUATION AND DELIBERATELY NOT WIRED, AND THE DISTINCTION IS THE POINT.
  // Its production readers include ln_N_eff, whose AUSPAC counterpart AU_ELS_L EXISTS -- so the
  // reader test classes this row USEFUL, not inert. But AU_ELS_L = AU_EFF_L + AU_LSUP_L +
  // log(1 - AU_UBAR/100) and AU_LSUP_L IS ALREADY TREND LABOUR SUPPLY IN HOURS. Adding a
  // trend-hours growth term would DOUBLE-COUNT HOURS. The equation lands; the wiring does not.
  [name='AU_DLN_H_STAR']
  AU_DLN_H_STAR = AU_H_STAR_GAP - AU_H_STAR_GAP(-1);

  // [I3] ⭐ M6 STAGE 7 STEP L1: production's dln_lfp_star (au_pac.mod:2723), the exact first
  // difference of the trend-participation gap two equations up. No parameter, no residual --
  // production writes lfp_star_gap - lfp_star_gap(-1) and so does this.
  // ⛔⛔ PORTED AND DELIBERATELY NOT WIRED, FOR EXACTLY THE REASON [I2] GIVES ONE ROW UP. Its
  // production readers include ln_N_eff and dln_n_star_bar, whose AUSPAC counterparts AU_ELS_L and
  // AU_NSTAR_L both EXIST -- so the reader test classes this row USEFUL, not inert. But
  // AU_ELS_L = AU_EFF_L + AU_LSUP_L + log(1 - AU_UBAR_EFF/100) and AU_LSUP_L IS ALREADY TREND
  // LABOUR SUPPLY IN HOURS, which is participation x population x hours. Adding a trend-
  // participation growth term would DOUBLE-COUNT PARTICIPATION. Same verdict, same reason, one
  // row later. The equation lands; the wiring does not.
  [name='AU_DLN_LFP_STAR']
  AU_DLN_LFP_STAR = AU_LFP_STAR_GAP - AU_LFP_STAR_GAP(-1);

  // [I4] ⭐⭐⭐ M6 STAGE 7 STEP L2: production's dln_k (au_pac.mod:2366), the LOG-LINEARISED
  // perpetual-inventory recursion — ported with a MEASUREMENT beside it, because AUSPAC already
  // has an exact counterpart and THE TWO ARE NOT THE SAME SERIES.
  //     production   dln_k = (1 - delta_k - g_y/100)*dln_k(-1) + (delta_k + g_y/100)*(dln_ib - g_ib)
  //     AUSPAC         AU_KB = (1 - au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM) + res_AU_KB
  // ⛔⛔ MEASURED OVER 124 QUARTERS OF THE AUSPAC'S OWN HISTORY, AND THE GAP IS NOT A LINEARISATION
  // WEDGE: corr(prod recursion, 100*dlog(AU_KB)) = +0.6904, mean|diff| = 0.47168 %/q against an sd
  // of 0.36-0.41, and the two means differ IN SIGN (+0.380 vs -0.092 de-drifted). supply.m
  // RECOMPUTES this rather than trusting the comment, and asserts the correlation stays in a BAND.
  // ⭐ THE MECHANISM IS A BGP ASSUMPTION, NOT ROUNDING. Production fixes the investment weight at
  // the BGP ratio delta_k + g_y/100 = 0.020900; AUSPAC's ACTUAL I/KB runs 0.012527 to 0.029594,
  // +/-48 % around it, and AUSPAC's dln_ib averages +1.073 %/q against the imposed g_ib = 0.75.
  // ⇒ this row is NOT DDFORM: AUSPAC does not reproduce production's quantity.
  // ⛔ PORTED AND DELIBERATELY NOT WIRED, and here the "not wired" is load-bearing rather than
  // tidy. Production's ONLY reader of dln_k besides the ZERO-READER reporting object ln_K is
  // dln_k_nm = (dln_k - w_ib_m*dln_k_m)/(1 - w_ib_m) — non-mining capital obtained by SUBTRACTING
  // mining from an aggregate — and AUSPAC already carries that object accumulated DIRECTLY and
  // exactly, as AU_KB_NM, which is what feeds the sector CES AU_QN_NM_L.
  // ⚠⚠ NAMED HAZARD FOR STAGE 8b: the day 8b wires dln_k_nm it must CHOOSE between this recursion
  // and AU_KB_NM. It must not end with both live — that would be two disagreeing capital objects
  // in one model, which is the seam this programme keeps finding one step too late.
  // ⚠ UNIT CLASS: FRACTION, where production's dln_k is %/q. Both bridges are VISIBLE as the
  // convention requires; au_delta_k is already a per-quarter fraction. Same form as AU_K_DW_G
  // above, which has carried production's linearised PIM in this file since the dwelling port.
  // ⛔ NAME: `AU_DLN_K` was REJECTED before compiling — it is a SUBSTRING of AU_DLN_KM and its
  // fifteen lag states, the direction of the shadowing check that actually bites.
  [name='AU_DLN_KAGG']
  AU_DLN_KAGG = (1 - au_delta_k - au_g_y/100)*AU_DLN_KAGG(-1)
              + (au_delta_k + au_g_y/100)*(diff(log(AU_IB)) - au_g_ib/100);

  // ======================================================================
  // ⭐ M6 STAGE 8b TRANCHE 1 -- wave 0's PORTABLE rows. The scoping that chose these five out of
  // wave 0's thirteen is in PREREG_M6_S7L4_STAGE8B_WAVE0.md: the other eight need sector VA
  // objects AUSPAC does not have (the pin's own dln_y_star note -- "a two-way mining/non-mining
  // split and NO non-market, agriculture or dwellings-VA objects"), so 8b is largely a
  // MODEL-BUILDING job and only this part of it is genuinely a port. ⛔ ALL FIVE ARE UNWIRED [superseded 2026-09-26, ROW NL1-A1 (register 1.-621): AU_KDW_L is read by AU_Q_DW in the identities block]:
  // every production reader is itself unadjudicated and in a later wave.

  // production's ln_K_dw (au_pac.mod:2528) = ln_K_dw(-1) + dln_k_dw + g_y. AU_K_DW_G is AUSPAC's
  // already-PORTED dln_k_dw. FRACTION, /100 bridge visible.
  // ROW NL1-A1 (register 1.-621): the EXACT stock. The log-linear accumulator above (production's ln_K_dw, a first-order PIM at a fixed I/K, re-trended
  // at au_g_y) disagreed with the live exact AU_KH by 0.31 log pts over history while AU_Q_DW read it at kappa_qh = 1: two capital
  // objects for one stock. [superseded 2026-09-26: AU_KDW_L = AU_KDW_L(-1) + AU_K_DW_G + au_g_y/100]
  [name='AU_KDW_L']
  AU_KDW_L = log(AU_KH);

  // production's dln_y_star_dw_rep (au_pac.mod:2535) = kappa_qh*dln_k_dw(-1), the dwelling-services
  // potential growth. One parameter, READ. ⚠ production calls it `_rep` and it is REPORTING there
  // too, so an AUSPAC counterpart nothing reads REPRODUCES that rather than manufacturing a channel.
  [name='AU_DLN_YSTAR_DW_REP']
  AU_DLN_YSTAR_DW_REP = au_kappa_qh*AU_K_DW_G(-1);

  // production's yhat_nonfarm (au_pac.mod:3143) = yhat_au - w_qn_ag*yhat_ag_gap. au_w_qn_ag was
  // ALREADY live at production's 0.0213; supply.m re-asserts it because this row now depends on it.
  [name='AU_YHAT_NONFARM']
  AU_YHAT_NONFARM = AU_Y_GAP - au_w_qn_ag*AU_YHAT_AG_GAP;

  // ⭐⭐ production's ln_Q_div (au_pac.mod:3129), the DIVISIA expenditure measure of output.
  // ⛔⛔ IT IS **NOT** `AU_YHAT_DOM + drift`, AND THAT SHORTCUT IS THE WHOLE RISK OF THIS ROW.
  // The two sum the same seven expenditure growths and the same three inventory deltas, but
  // yhat_dom carries government consumption at (1 - w_nm_g)*w_gc -- THE MARKET-INPUT SLICE ONLY --
  // where ln_Q_div carries the FULL w_gc. That asymmetry is production's own economics and the
  // yhat_dom pin note already records it, so writing this as AU_YHAT_DOM + au_g_y/100 would drop
  // it silently, with no count and no gate moving. supply.m's control C3 asserts the government
  // term here is au_w_gc and NOT (1 - au_w_nm_g)*au_w_gc.
  [name='AU_Q_DIV_L']
  AU_Q_DIV_L = AU_Q_DIV_L(-1)
             + au_w_c*(AU_DLN_C - au_g_c/100)
             + au_w_ib*(diff(log(AU_IB)) - au_g_ib/100)
             + au_w_ih*(diff(log(AU_IH)) - au_g_ih/100)
             + au_w_gc*(diff(log(AU_G)) - au_g_g/100)
             + au_w_gi*(diff(log(AU_IG)) - au_g_g/100)
             + au_w_x*(diff(log(AU_X)) - au_g_x/100)
             - au_w_m*(diff(log(AU_M)) - au_g_m/100)
             + (AU_IV_GAP - AU_IV_GAP(-1))
             + (AU_IV_M   - AU_IV_M(-1))
             + au_g_y/100;

  // ⭐⭐⭐ M6 STAGE 8b TRANCHE 2 (ROW NL2-A3, 2026-09-26): AU_Q_NMK_DEM_L IS NOW AN EXACT LEVEL.
  // [superseded: the "FUSED accumulator" / "SIMULTANEOUS CYCLE" / "PARTIAL, NOT PORT" framing
  // below described production's growth-form dln_Q_nmk_dem (:3183) + ln_Q_nmk_dem (:3185),
  // ported as one residual-free accumulator. That object is RETIRED.]
  //
  // EXACT FORM (SPEC_NL2-A3.md §0): S, the non-market IO-content sum in $bn --
  //   S = n_cnr*(HH_COR - C_RK) + n_crent*C_RK*e^{chi*YDW} + n_ib*IB_NM + phi_mcapex_nmk*IB_M
  //     + n_ih*IH + w_nm_g*G + n_gi*IG + n_xoth*X_NR + n_xres*X_RES
  // AU_Q_NMK_DEM_L = w_qn_nmk*log(S). C_RK = AU_C_RENT_K is rent consumption at a zero dwelling
  // gap (below). No new estimated parameter; au_od_rent is DATA (dw_c/s_crent_val, the IO bridge).
  //
  // ⭐ THE §0 PROOF: at production's launch shares every g_j = g_y, so no de-drift term survives
  // the level form (the retired equation's trailing `+ au_w_qn_nmk*au_g_y/100` drift term has no
  // counterpart here -- a level needs none). n_ib == phi_mcapex_nmk (the mining-capex pair still
  // cancels exactly, BOTH legs still written, on the AU_Q_NM_DEM_L precedent). Consumption maps
  // exactly via AU_DLN_C = dlog(HH_COR) + chi_csup*s_crent*dYDW (consumption.mod:849): the level
  // form's C_RK growth reproduces the retired AU_K_DW_USE leg exactly, timing shifted to KH(-1).
  // Exports: X = X_NR + X_RES (joint:2730), so the X_RES leg is the actual series, not a proxy.
  //
  // ⚠ THE FARM-EXPORT LEG IS THE ROW'S ONE DISCLOSED APPROXIMATION: no farm-export level exists
  // (build_dbase.m:1209-1211), so it is folded into X_NR at n_xoth; the error is 0.0037 on log
  // Q_NMK per unit of farm-export log change (a 10% shock gives ~0.037% of Q_NMK).
  //
  // ⛔ theta_dem_nmk HAS NO LEG TO DROP HERE. The retired equation's `- theta_dem_nmk*
  // yhat_nmk_dem(-1)` was an error-correction TERM on a growth-form accumulator; a LEVEL carries
  // no increment for an EC term to attach to, so the row is not PARTIAL and there is nothing for
  // fiscal.m's CONTROL C-D4 to restore -- a non-zero theta_dem_nmk would need a partial-
  // adjustment RESPECIFICATION of AU_Q_NMK_L (fiscal.mod [D3]), not a restored leg here.
  //
  // ⭐ THE ONLY READER is fiscal.mod's AU_YHAT_NMK_DEM ([D2]); this file's own CONTROL 8b2-C2
  // (below, unchanged) still asserts nothing IN THIS FILE reads it.
  // ⚠ NO IMPORT TERM, and that is production's economics, not an omission: the non-market sector
  // carries zero import content in this model.
  [name='AU_C_RENT_K']
  AU_C_RENT_K = AU_Q_DW*exp(-AU_YHAT_DW_GAP)/au_od_rent;
  [name='AU_Q_NMK_DEM_L']
  AU_Q_NMK_DEM_L = au_w_qn_nmk*log( au_n_cnr*(AU_HH_COR - AU_C_RENT_K)
      + au_n_crent*AU_C_RENT_K*exp(au_chi_csup*AU_YHAT_DW_GAP)
      + au_n_ib*(AU_IB_NM + AU_IB_AG) + au_phi_mcapex_nmk*AU_IB_M + au_n_ih*AU_IH   // ROW M2(a) (ruling R418, register §1.-1146; review M2): farm GFCF at the non-mining content
      + au_w_nm_g*AU_G + au_n_gi*AU_IG
      + au_n_xoth*AU_X_NR + au_n_xres*AU_X_RES + au_n_xag*AU_X_AG );   // ROW FS3 (R414, register §1.-1136): the farm leg at the bridge n_xag (AU_X_NR is the xoth slice it was valued at)
  // ======================================================================
  // [E] ⭑⭑ M6 STAGE 8 ITEM E — PRODUCTION'S THREE DIVISION COMPOSITION TILTS.
  // au_pac.mod:3159 / :3161 / :3163. Construction, goods and services: AR(1-theta_tilt) =
  // AR(0.95) cumulants of o_*-weighted demand legs, NET of the division's own share of the
  // whole non-mining market demand block.
  //
  // ⛔ REPORT-ONLY, AND THAT IS PRODUCTION'S OWN WORD, NOT AN INFERENCE. au_pac.mod:167-169
  // declares each as "report-only: AR(0.95) cumulant of o_cst-weighted demand legs", and their
  // only readers -- yhat_cst_rep/yhat_gds_rep/yhat_svc_rep (:3165-3169) -- are report-only too.
  // So AUSPAC REPRODUCES production's inertness instead of manufacturing a weightless
  // channel: the AU_H_GAP / AU_PIQ_PHIL_REP adjudication.
  //
  // ⭐⭐ THE DEMAND BRACKET **IS** THIS FILE'S OWN ACCUMULATOR, EXACTLY.
  // Production subtracts  s_div*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1)),
  // and :3186 gives  dln_Q_nm_dem = X - theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm  for the
  // demand block X -- so the bracket is X itself. AU_Q_NM_DEM_L (:855 below) carries
  // X/100 - au_theta_dem*AU_YHAT_NM_DEM(-1) and NO g_qnm term at all, so
  //   diff(AU_Q_NM_DEM_L) + au_theta_dem*AU_YHAT_NM_DEM(-1)  ==  X/100
  // identically. ⛔ WRITTEN IN THAT TWO-LEG FORM DELIBERATELY. au_theta_dem is 0 today, so it
  // could be collapsed to diff(AU_Q_NM_DEM_L) alone -- and that would be correct today and
  // SILENTLY WRONG the day theta_dem moves. supply.m's CONTROL E-C4 asserts the two-leg form
  // structurally so it cannot be collapsed by a later tidy-up.
  //
  // ⭐ THE MINING-CAPEX PAIR CANCELS EXACTLY, FOR THE THIRD TIME IN THIS FILE.
  // phi_mcapex_dom == m_ib to every printed digit (0.625309159306, difference 0.000e+00), so
  // (o_div_ib/m_ib)*phi_mcapex_dom == o_div_ib and the add-back annihilates the subtraction:
  // dln_ib_m drops out of production's own equation. BOTH LEGS ARE WRITTEN ANYWAY, on the
  // AU_Q_NM_DEM_L / AU_Q_NMK_DEM_L precedent -- Check J's class stays VISIBLE, and if
  // production ever separates the two values these equations are already right.
  //
  // ⛔⛔ THE THREE DO **NOT** SUM TO ZERO, AND I CHECKED BECAUSE I EXPECTED THEM TO.
  // Each adds w_z*o_div_z*(dln_z-g_z) and subtracts s_div_div*X, and sum(s_div_*) = 1 EXACTLY,
  // so the sum telescopes to zero IF sum_div o_div_z == m_z for every leg z. Measured:
  //   z = ib   0.625309159306 vs m_ib   0.625309159306   |diff| 0.000e+00   HOLDS
  //   z = g    0.310886456482 vs m_g    0.310886456482   |diff| 5.551e-17   HOLDS
  //   z = c    0.487916651318 vs m_cnr  0.583593099397   |diff| 9.568e-02   FAILS
  //   z = x    0.390780321869 vs m_xoth 0.645614813588   |diff| 2.548e-01   FAILS
  // The two failures are STRUCTURAL, not a mis-port: dln_Q_nm_dem carries sub-legs the tilts do
  // not -- the dwelling-rent term s_crent*(m_crent-m_cnr)*dln_k_dw_use on consumption, and the
  // resource/agriculture export terms on x. supply.m's CONTROLS E-C1/E-C1b assert BOTH
  // directions, so if production ever completes the partition the control fires and this
  // paragraph has to be re-derived rather than quietly outliving its evidence.
  //
  // ⛔ UNITS: FRACTION throughout, no bridge anywhere. (dln_z - g_z) is FRACTION in production
  // for every z (the STEP G3/G4 finding: the drift cancels, and it is the AUSPAC that needs /100
  // on its own g constant), and production declares each tilt "fraction, SS=0" itself.
  // ⭑ o_div_ib is production's INVESTMENT share and it is deliberately reused on THREE legs --
  // business investment, housing and public investment. That is production's specification at
  // :3159, not a copy-paste: it has no separate o_div_ih or o_div_ig.

  // [E3] au_pac.mod:3159  tilt_cst. Construction.
  [name='AU_TILT_CST']
  AU_TILT_CST = (1 - au_theta_tilt)*AU_TILT_CST(-1)
    + au_w_c *au_o_cst_c *(AU_DLN_C - au_g_c/100)
    + au_w_ib*au_o_cst_ib*( (diff(log(AU_IB)) - au_g_ib/100) - au_w_ib_m*diff(log(AU_IB_M)) )
    + au_w_ib*(au_o_cst_ib/au_m_ib)*au_phi_mcapex_dom*au_w_ib_m*diff(log(AU_IB_M))
    + au_w_ih*au_o_cst_ib*(diff(log(AU_IH)) - au_g_ih/100)
    + au_w_gc*au_o_cst_g *(diff(log(AU_G))  - au_g_g/100)
    + au_w_gi*au_o_cst_ib*(diff(log(AU_IG)) - au_g_g/100)
    + au_w_x *au_o_cst_x *(diff(log(AU_X))  - au_g_x/100)
    - au_s_div_cst*( diff(AU_Q_NM_DEM_L) + au_theta_dem*AU_YHAT_NM_DEM(-1) );

  // [E4] au_pac.mod:3161  tilt_gds. Goods.
  [name='AU_TILT_GDS']
  AU_TILT_GDS = (1 - au_theta_tilt)*AU_TILT_GDS(-1)
    + au_w_c *au_o_gds_c *(AU_DLN_C - au_g_c/100)
    + au_w_ib*au_o_gds_ib*( (diff(log(AU_IB)) - au_g_ib/100) - au_w_ib_m*diff(log(AU_IB_M)) )
    + au_w_ib*(au_o_gds_ib/au_m_ib)*au_phi_mcapex_dom*au_w_ib_m*diff(log(AU_IB_M))
    + au_w_ih*au_o_gds_ib*(diff(log(AU_IH)) - au_g_ih/100)
    + au_w_gc*au_o_gds_g *(diff(log(AU_G))  - au_g_g/100)
    + au_w_gi*au_o_gds_ib*(diff(log(AU_IG)) - au_g_g/100)
    + au_w_x *au_o_gds_x *(diff(log(AU_X))  - au_g_x/100)
    - au_s_div_gds*( diff(AU_Q_NM_DEM_L) + au_theta_dem*AU_YHAT_NM_DEM(-1) );

  // [E5] au_pac.mod:3163  tilt_svc. Services -- the largest, s_div_svc = 0.731419.
  [name='AU_TILT_SVC']
  AU_TILT_SVC = (1 - au_theta_tilt)*AU_TILT_SVC(-1)
    + au_w_c *au_o_svc_c *(AU_DLN_C - au_g_c/100)
    + au_w_ib*au_o_svc_ib*( (diff(log(AU_IB)) - au_g_ib/100) - au_w_ib_m*diff(log(AU_IB_M)) )
    + au_w_ib*(au_o_svc_ib/au_m_ib)*au_phi_mcapex_dom*au_w_ib_m*diff(log(AU_IB_M))
    + au_w_ih*au_o_svc_ib*(diff(log(AU_IH)) - au_g_ih/100)
    + au_w_gc*au_o_svc_g *(diff(log(AU_G))  - au_g_g/100)
    + au_w_gi*au_o_svc_ib*(diff(log(AU_IG)) - au_g_g/100)
    + au_w_x *au_o_svc_x *(diff(log(AU_X))  - au_g_x/100)
    - au_s_div_svc*( diff(AU_Q_NM_DEM_L) + au_theta_dem*AU_YHAT_NM_DEM(-1) );

  // ---- T9 TRANCHE 1 (G13): the three DIVISIONAL REPORTING GAPS, and their sum ---------
  // ⛔ REPORTING-ONLY, and that is production's own classification, not an AUSPAC convenience:
  // au_pac.mod declares yhat_cst_rep/yhat_gds_rep/yhat_svc_rep/yhat_sat_sum_rep among its
  // reporting variables and nothing live reads them. They re-split the MARKET demand-side
  // output gap across production's three statistical divisions -- a proportional share
  // s_div_div of the aggregate gap, plus that division's composition tilt above.
  //
  // ⛔ UNITS: FRACTION throughout, NO BRIDGE ANYWHERE, and a /100 here would be the error.
  // The tilts are fraction/SS=0 (see [E]'s header) and AU_YHAT_NM_DEM is the fraction gap
  // the same tilts subtract at au_theta_dem*AU_YHAT_NM_DEM(-1) two lines up.
  //
  // ⭑ ALGEBRAIC, no own lag: unlike the tilts these need no seed and have no head artefact,
  // which is why supply.m builds their histories by direct evaluation rather than recursion
  // (the Check H class the tilts' i0-1 seed exists for does not arise here).

  // [E6] au_pac.mod:3165  yhat_cst_rep. Construction.
  [name='AU_YHAT_CST_REP']
  AU_YHAT_CST_REP = au_s_div_cst*AU_YHAT_NM_DEM + AU_TILT_CST;

  // [E7] au_pac.mod:3167  yhat_gds_rep. Goods.
  [name='AU_YHAT_GDS_REP']
  AU_YHAT_GDS_REP = au_s_div_gds*AU_YHAT_NM_DEM + AU_TILT_GDS;

  // [E8] au_pac.mod:3169  yhat_svc_rep. Services -- the largest, au_s_div_svc = 0.731419.
  [name='AU_YHAT_SVC_REP']
  AU_YHAT_SVC_REP = au_s_div_svc*AU_YHAT_NM_DEM + AU_TILT_SVC;

  // [E9] au_pac.mod:3171  yhat_sat_sum_rep. ⭐⭐ PRODUCTION CALLS THIS THE "adding-up trap:
  // == 0" AND IT IS **NOT** ZERO -- in production or here -- AND THIS BLOCK ALREADY MEASURED
  // WHY. Because au_s_div_cst + au_s_div_gds + au_s_div_svc = 1 EXACTLY, the definition
  // collapses algebraically to tilt_cst + tilt_gds + tilt_svc; and CONTROL E-C1/E-C1b above
  // establishes that the o_div partition holds on the ib and g legs and FAILS on c (9.568e-02)
  // and x (2.548e-01), because dln_Q_nm_dem carries sub-legs the tilts do not (the
  // dwelling-rent term on consumption, the resource/agriculture terms on exports).
  // ⇒ this row is the SIZE of that incompleteness, made visible. supply.m's CONTROL T9-C1
  // asserts the collapse to 1e-12 and T9-C2 asserts the row is not vacuously zero.
  [name='AU_YHAT_SAT_SUM_REP']
  AU_YHAT_SAT_SUM_REP = AU_YHAT_CST_REP + AU_YHAT_GDS_REP + AU_YHAT_SVC_REP - AU_YHAT_NM_DEM;

  // ---- T9 TRANCHE 2: two identities over objects already here -------------------------
  // Pre-registration: research/t9_2026-08-31/PREREG_T9_TRANCHE2_NOMINAL_AND_IDENTITIES.md
  // ⛔ PORTED UNWIRED, both of them, and that is said rather than discovered: nothing in the
  // AUSPAC reads either. Inertness is not a reason to refuse a port (§8); it IS a reason to
  // say so, and it is the tranche's own falsifiable prediction (P1).

  // [E10] ⛔⛔ au_pac.mod:2423  dln_k_nm = (dln_k - w_ib_m*dln_k_m)/(1 - w_ib_m) IS **NOT**
  // PORTED, AND THE REASON IS THIS BLOCK'S OWN RULING RATHER THAN A MISSING OBJECT.
  // It was written, and supply.m's CONTROL L2-C1 refused it on the block check before a single
  // battery was spent: that control asserts AU_DLN_KAGG is READ BY NOTHING here, because it is
  // "ported DELIBERATELY UNWIRED -- AUSPAC already reaches non-mining capital EXACTLY via
  // AU_KB_NM, and two disagreeing capital objects must not both go live. STAGE 8b must CHOOSE."
  // ⭐ THE GUARD WAS RIGHT AND IT WAS NOT SILENCED. Every read the row needs exists
  // (AU_DLN_KAGG PORT, AU_DLN_KM PORT, au_w_ib_m ported) -- so this is a row blocked by a
  // DESIGN DECISION AUSPAC has deliberately deferred, not by absence, and choosing between
  // the two capital objects is STAGE 8b's, not a reporting tranche's.
  // ⚠ Note the shape of the trap: AU_DLN_K_NM would itself have been UNWIRED, so nothing
  // economic would have gone wrong today -- but AU_DLN_KAGG's "unwired" claim in this file
  // would have become FALSE, and the next port would have extended from it.

  // [E11] au_pac.mod:3024  ln_d_iad_e = ln_d_iad_e(-1) + iad_e.
  // The cumulated ENERGY import-absorption gap -- a plain accumulator of AU_IAD_E, which this
  // block defines. ⚠ Its input is adjudicated PARTIAL (the q_iad_* caveat on the pin's iad_e
  // line), so the EQUATION is production's while the series it accumulates is production's
  // only in part; that is recorded on the pin line rather than hidden by the port.
  // ⛔ Unlike the tranche-1 rows this one HAS an own lag, so its history is a RECURSION and
  // its seed sits one index EARLY (supply.m) -- the Check H head class the three tilts are
  // seeded that way for.
  [name='AU_D_IAD_E']
  AU_D_IAD_E = AU_D_IAD_E(-1) + AU_IAD_E;
  // ======================================================================

  // ======================================================================
  // ======================================================================

  // ---- the unemployment RATE, reconstituted. Carried because it is what production's
  // certified battery reports (u_gap, u_meas_rep), so the parity harness can compare an
  // unemployment response instead of recording a registry gap.
  [name='AU_U']
  // ⭑ M6 STAGE 7 STEP K: reads AU_UBAR_EFF, so a NAIRU shock moves the REPORTED unemployment
  // rate as production's does (nairu_rep = u_star_ss + u_star_gap, :2726). Identical on history.
  AU_U = AU_UBAR_EFF + AU_U_GAP;

  // ======================================================================
  // M5 STEP B+C — THE MARKET DEMAND AGGREGATE `yhat_nm_dem`, AND THE TWO
  // QUASI-INDUSTRY GAPS THE MILESTONE IS FOR.
  // Pre-registered in research/dd_twin_irf_replication_2026-08-24/DECISION_RULE_M5BC.md.
  //
  // ⭑⭑⭑ WHY THIS IS ONE BLOCK AND NOT TWO. chi_csup = 1 makes dln_k_dw_use read
  // yhat_dw_gap (au_pac.mod:2527), which reads yhat_nm_dem, which reads ln_Q_nm_dem,
  // which reads dln_k_dw_use. A CLOSED LOOP — no smaller unit closes, so B and C are
  // pre-registered and land together.
  //
  // ⛔⛔ UNITS. EVERY OBJECT HERE IS THE AUSPAC'S **FRACTION** CLASS (0.01 = 1pp), which is
  // production's PERCENT class divided by 100. That is a BLOCK-WIDE common factor, not a
  // per-state choice, and it is why every ported coefficient below carries over 1:1 with
  // NO bridge: production's equations are linear and homogeneous of degree one in the
  // scaling, so dividing every variable by 100 leaves every coefficient unchanged.
  // ⭑ AUSPAC's existing gap objects are already on this convention and PROVE it:
  //   AU_Y_GAP    = log(AU_YER) - AU_YSTAR_L                       (build_dbase.m:559)
  //   AU_QM_GAP   = ... + au_psi_qm_wd*AU_YHAT_US(-1)/100          (exports.mod)
  //   AU_XDD      = au_xdd_c*(AU_DLN_C - au_g_c/100)   (exports.mod)   [M6 S7L2 named it]
  //   belief_core_eqns.inc:67-68 sums bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1) ALONGSIDE
  //   (bc_w_qn_nm + bc_w_qn_ag)*AU_Y_GAP(-1) — the same weighted average, so the two
  //   states are necessarily in the SAME unit as AU_Y_GAP. [stated]
  // ⇒ THE ONLY VISIBLE BRIDGES NEEDED ARE ON THE INPUTS THAT ARE **NOT** FRACTION:
  //   the g_* drifts (%/q, hence /100) and AU_YHAT_US / AU_S_GAP (PERCENT, hence /100).
  // ⚠⚠ AN EARLIER DRAFT OF THE DECISION RULE (§2.3) CLAIMED THESE TWO BELIEF CHANNELS
  // WERE ~100x TOO WEAK. THAT CLAIM IS WITHDRAWN. It read one state's scale per-state
  // and never checked that the CONSUMERS carry the same factor — they do. It is the
  // driver's §6 trap 6 exactly: a block-wide common factor looks like a per-state signal.

  // [A] dwelling capital accumulator (au_pac.mod:2525). Needs dln_ih ALONE.
  // ⭐⭐ ROW N1.0b / R69 (register §1.-465): the de-drift is the varexo AU_G_QNM, not au_g_*.
  // THIS EQUATION IS WHERE THE BASELINE'S NON-CLOSURE LIVED. Its AR coefficient and its loading
  // sum to 1, so its fixed point is `growth(AU_IH) - de-drift`, and a de-drift that disagrees with
  // what AU_IH actually grows at parks it off zero forever — that CONSTANT then enters the
  // accumulating AU_Q_NM_DEM_L every quarter, a linear drift by construction (N1.6, 94 % attributed).
  // ⛔ IT NEEDS BOTH ERAS AND A PARAMETER CANNOT GIVE THEM: build_dbase.m builds this history at
  // production's rate (0.75, what the data actually did) and the projection must de-drift at the
  // AUSPAC's own BGP (~0.553, what the trends are extended at). AU_G_QNM carries exactly that split.
  [name='AU_K_DW_G']
  // ROW IG1s (register 1.-533): the lagged state is re-expressed on the CURRENT de-drift rate. The added term is zero whenever AU_G_QNM is
  // constant (all history at 0.75, every projection quarter after the first), so history is unchanged; at the launch seam it keeps the
  // smoothed growth (state + rate) continuous instead of dropping it by 0.197 pp/q, which AU_KDW_L then accumulated into the stock level.
  AU_K_DW_G = (1 - au_delta_h - AU_G_QNM/100)*(AU_K_DW_G(-1) + AU_G_QNM(-1)/100 - AU_G_QNM/100)
            + (au_delta_h + AU_G_QNM/100)*(diff(log(AU_IH)) - AU_G_QNM/100);

  // [B] ...and its utilisation form (au_pac.mod:2527). ⭑ THE LOOP CLOSES HERE.
  [name='AU_K_DW_USE']
  AU_K_DW_USE = AU_K_DW_G + au_chi_csup*(AU_YHAT_DW_GAP - AU_YHAT_DW_GAP(-1));

  // [C] resource-export use (au_pac.mod:2979). b_xres = 0 collapses the capacity leg onto
  // diff(AU_QNM_CYC); the s_gap leg is WRITTEN and zero-weighted so Check J's class stays
  // visible, with its PERCENT->FRACTION /100 bridge shown rather than folded away.
  // ⚠ AU_XDD is itself a disclosed PARTIAL port of xdd_absm (exports.mod:155-157); this
  // leg inherits that and does not claim otherwise.
  [name='AU_X_RES_USE']
  // ROW N1.10c: + the effective-labour leg of mining capacity, so the USE side cumulates what ROW N1.2's TARGET leg delivers.
  AU_X_RES_USE = au_eta_xm*diff(AU_QNM_CYC) + au_eta_xm*au_xres_leff*(diff(AU_ELS_L) - diff(AU_QM_TREND)) + au_b_xres*AU_S_GAP/100
               + au_chi_xsup*au_eta_xm*diff(AU_QM_GAP)
               - au_chi_xdd*AU_XDD/(au_mn_xres_c*au_w_x*au_w_x_res);

  // [D] the farm gap (au_pac.mod:2510) — production's own comment: "GRAIN/weather gap
  // (rainfall-driven, ACYCLICAL)". A PURE AR(1) on its own shock: no cross-state loading
  // and NO DATA SERIES. SS = 0.
  [name='AU_YHAT_AG_GAP']
  AU_YHAT_AG_GAP = au_rho_ag*AU_YHAT_AG_GAP(-1) + res_AU_YHAT_AG_GAP;

  // [E] farm-export capacity (au_pac.mod:2982) = eta_xag*(dln_y_star_ag - g_y), and
  // dln_y_star_ag - g_y is the effective-labour-SUPPLY trend (:2506) — the identical sum
  // production accumulates into ln_Leff_cyc (:2491), which is what AU_ELS_L carries.
  // [retired 2026-11-05, ROW FS3 (R414, register §1.-1136)] AU_X_AG_CAP: farm exports have their own host (exports.mod)

  // [F] farm-export use (au_pac.mod:2984).
  [name='AU_X_AG_USE']
  AU_X_AG_USE = diff(log(AU_X_AG)) - AU_G_QNM/100;   // ROW FS3 (R414, register §1.-1136): the ACTUAL farm-export deviation growth (exports.mod's host), not production's capacity proxy

  // [G] the two import-content absorption indices in DEVIATION-GROWTH form. AU_IAD is
  // production's `iad` (:2993) and AU_IAD_E its energy counterpart `iad_e` (:2996); AUSPAC
  // carries both as log-level indices built in build_dbase.m from the SAME I-O primitives
  // (auspac/iad_weights.m), so their deviation growth is production's object.
  // ⭑⭑⭑ GATE 1, RULED: `iad_e` IS AN EQUATION, NOT A SERIES. The driver held a 1.1%
  // residue open as the one place a `DATA:` row might be earned, because no energy-import
  // VOLUME series exists in the repo. That is TRUE and IRRELEVANT — this equation reads no
  // volume, and neither does AU_IAD_L. With both indices present the import term below
  // collapses onto aggregate AU_M EXACTLY, and the residue is ZERO, not 1.1%.
  // ---- S2 (Stage 2, PREREG_S2_IAD_SEAM.md): the de-drift rate is the SERIES AU_G_IAD
  // (FRACTION/q — the 0.0075 unit class; NO /100 bridge here, deliberately: AU_IAD_L is a
  // fraction log level and production's g_j are already /100-bridged at this seam's AUSPAC,
  // trap 40). Production's iad de-drifts each component at its own g_j (all 0.75) and is 0
  // absent shocks; on AUSPAC's projection the components grow at g_y* ≈ 0.556, so the
  // 0.75 constants shipped AU_IAD ≡ −0.194 %/q and AU_IAD_E ≡ −0.75 %/q forever. History
  // keeps the constant (AU_G_IAD's history ≡ m5.g_y/100, the SAME number the IADv/IADE
  // history recursion uses — paired, seam-asserted); the projection carries g_y* and grows
  // AU_IAD_E_L at the same rate (auspac_baseline iad_dedrift_mode).
  [name='AU_IAD']
  AU_IAD = diff(AU_IAD_L) - AU_G_IAD;
  [name='AU_IAD_E']
  AU_IAD_E = diff(AU_IAD_E_L) - AU_G_IAD;

  // [H] ⭑⭑⭑ THE DEMAND AGGREGATE (au_pac.mod:3150 accumulated by :3152).
  // ⭑ THE MINING-CAPEX PAIR CANCELS EXACTLY. phi_mcapex_dom and m_ib are the same number
  // to every printed digit (0.625309159306, byte-equal in the compiled object), so the C4
  // domestic-content add-back exactly annihilates the subtraction it offsets and
  // dln_ib_m drops out. BOTH LEGS ARE WRITTEN ANYWAY, present and self-cancelling, so
  // Check J's class is VISIBLE rather than silently dropped (M5 STEP A's chi_wdrcap
  // precedent). If production ever separates the two values, this equation is already right.
  // ⭑ THE IMPORT TERM IS PRODUCTION'S OWN IDENTITY :2988 SUBSTITUTED IN, NOT AN
  // APPROXIMATION: with beta_m_ne = beta_m_e = 1,
  //   -phi_msub*w_m*( w_m_ne*(dln_m_ne - iad) + w_m_e*(dln_m_e - iad_e) )
  //   = -phi_msub*w_m*( (dln_m - g_m) - (w_m_ne*iad + w_m_e*iad_e) )
  // because dln_m = w_m_ne*dln_m_ne + w_m_e*dln_m_e + g_m is an exact accounting identity.
  // ⚠ theta_dem = 0 in the compiled model, so the -theta_dem*yhat_nm_dem(-1) self-reference
  // is inert; written and zero-weighted.
  // ---- S10 (Stage 2, PREREG_S10_ONE_RATE.md): every de-drift and the READD share the ONE
  // rate AU_G_QNM (%/q, /100 bridges visible) — production's homogeneity restored: with one
  // rate, legs growing at that rate contribute zero and the identity drifts at exactly
  // w_qn_nm·rate/100. History ≡ 0.75 (bit-identical to the retired constant form); the
  // projection carries g_y* (qnm_dedrift_mode='bgp'). The hardcoded-0.75 form carried
  // +0.0379 %/q of spurious VA growth on the projection: (0.75−g*)·(w_qn_nm−Σw·m)/100
  // with Σw·m = 0.4693 ≠ w_qn_nm = 0.5830 (§1.-229(2), desk-confirmed to 0.001).
  [name='AU_Q_NM_DEM_L']
  AU_Q_NM_DEM_L = AU_Q_NM_DEM_L(-1)
    + au_w_c*( au_m_cnr*(AU_DLN_C - AU_G_QNM/100)
             + au_s_crent*(au_m_crent - au_m_cnr)*AU_K_DW_USE )
    + au_w_ib*au_m_ib*( (diff(log(AU_IB)) - AU_G_QNM/100) - au_w_ib_m*diff(log(AU_IB_M)) )
    + au_w_ib*au_phi_mcapex_dom*au_w_ib_m*diff(log(AU_IB_M))
    + au_w_ih*au_m_ih*(diff(log(AU_IH)) - AU_G_QNM/100)
    + au_w_gc*au_m_g*(diff(log(AU_G)) - AU_G_QNM/100)
    + au_w_gi*au_m_gi*(diff(log(AU_IG)) - AU_G_QNM/100)
    + au_w_x*( au_m_xoth*(diff(log(AU_X)) - AU_G_QNM/100)
             + au_w_x_res*(au_m_xres - au_m_xoth)*AU_X_RES_USE
             + au_w_x_ag_val*(au_m_xag - au_m_xoth)*AU_X_AG_USE )
    - au_phi_msub*au_w_m*( (diff(log(AU_M)) - AU_G_QNM/100)
                         - (au_w_m_ne*AU_IAD + au_w_m_e*AU_IAD_E) )
    - au_theta_dem*AU_YHAT_NM_DEM(-1)
    + au_w_qn_nm*AU_G_QNM/100;

  // [I] smoothed mining capacity (au_pac.mod:3154). kappa_mqc = 0 downstream, so this is
  // inert today; written because the equation is production's and the zero is production's.
  [name='AU_QNM_ABS']
  // ⭐ ROW MI8 (2026-09-22, register 1.-522): production's qn_m_abs (au_pac.mod:3154) smooths ln_QN_m_cyc, which carries the EFFECTIVE-LABOUR
  // leg as well as the capital chain; AU_QNM_CYC is the capital chain alone, so the leg is added here at 1 - kappa_qk_m against its launch value.
  // ⚠ CORRECTNESS ONLY, AND SAID PLAINLY: this object's single reader (AU_YHAT_NM_DEM) multiplies it by au_kappa_mqc, and production's
  // kappa_mqc = 0 (supply.m asserts it). Nothing observable moves. It is written right so that it IS right if that switch is ever opened.
  AU_QNM_ABS = au_rho_abs*AU_QNM_ABS(-1) + (1 - au_rho_abs)*(AU_QNM_CYC + au_xres_leff*(AU_ELS_L - AU_QM_TREND - au_qm_els0));

  // [J] ⭑⭑⭑ THE MARKET DEMAND-SIDE OUTPUT GAP (au_pac.mod:3156).
  // ⚠ au_yhat_nmdem_const IS A DECLARED NORMALISATION, not a ported value, and it is the
  // only such number in this block. Production's ln_Q_nm_dem and ln_QN_nm are BOTH
  // deviation objects starting from 0, so their difference needs no constant. AUSPAC's
  // AU_QN_NM_L is a RAW CES log level (M5 STEP A reused au_ces_gamma_l rather than mint a
  // second level constant), so the difference carries that level. The DRIFTS still cancel
  // exactly — AU_Q_NM_DEM_L accumulates +w_qn_nm*g_qnm/100 and w_qn_nm*AU_QN_NM_L trends at
  // w_qn_nm*g_y/100, and g_qnm = g_y — so what is left is a CONSTANT, which supply.m fixes
  // by zero-meaning the gap on history. That is production's SS = 0, arrived at by
  // normalisation rather than by construction, and it is disclosed rather than absorbed.
  // ROW IG2 (register 1.-539): this equation is the demand gap's HISTORY LAW and is NO LONGER CHERRYPICKED. The joint model
  // derives the gap from market GVA, the exact demand residual, in simulation/identities/model.inc; on history the two agree exactly.
  [name='AU_YHAT_NM_DEM']
  // ⛔ M5 STEP D, D7 — THE `+ w_qn_nm*eps_q` TERM RESTORED. I DROPPED IT AT M5 STEP B+C
  // (committed 00289825) and found it while scoping STEP D; recorded against my own step
  // rather than buried. It is production's own shock and it is SHARED: yhat_nm (:2278)
  // carries `+ eps_q` and yhat_nm_dem (:3156) carries `+ w_qn_nm*eps_q` — ONE residual at a
  // FIXED relative loading. Giving AU_YHAT_NM an independent residual while this equation
  // had none would lose a correlation production imposes BY CONSTRUCTION, which is why the
  // two are one step.
  AU_YHAT_NM_DEM = au_yhat_nmdem_const + AU_Q_NM_DEM_L
                 - au_w_qn_nm*AU_QN_NM_L - au_kappa_mqc*AU_QNM_ABS
                 + au_w_qn_nm*AU_EPS_Q;

  // [K] ⭑⭑⭑ THE NON-MARKET UTILISATION GAP (au_pac.mod:2285) — FROZEN UNTIL NOW.
  // /100 on AU_YHAT_US is AUSPAC's standing bridge for this state (AU_YHAT_US is
  // PERCENT; exports.mod's AU_QM_GAP and belief_core_dbase.m both carry the same one).
  [name='AU_YHAT_NMK_GAP']
  AU_YHAT_NMK_GAP = au_rho_nmk*AU_YHAT_NMK_GAP(-1) + au_beta_nmk_xed*AU_YHAT_US/100
                  + au_beta_nmk_c*AU_YHAT_NM_DEM(-1) + res_AU_YHAT_NMK_GAP;

  // [L] ⭑⭑⭑ THE DWELLINGS UTILISATION GAP (au_pac.mod:2288) — FROZEN UNTIL NOW.
  // ⛔ THE psi_dw*ph_gap(-1) LEG IS OMITTED, NOT SILENTLY DROPPED. psi_dw = 0 in the
  // compiled model, so the leg is identically zero. Unlike the zero-weighted legs written
  // out above, its right-hand object HAS NO AUSPAC COUNTERPART, and writing a name for an
  // object that does not exist is what Check R exists to catch (driver §6 trap 7). The
  // house-price index AUSPAC DOES carry is not production's ph_gap and is not asserted
  // to be. Recorded here so the omission is a stated fact, not an inferred absence.
  [name='AU_YHAT_DW_GAP']
  AU_YHAT_DW_GAP = au_rho_dw*AU_YHAT_DW_GAP(-1)
                 + au_beta_dw_c*AU_YHAT_NM_DEM(-1) + res_AU_YHAT_DW_GAP;

  // ROW IGDW (register 1.-552): THE SHOCK COMPONENT of the gap above -- its own AR on its residual, the residual recovered from the law's terms
  // (calibrateresiduals allows one residual per equation). Its HISTORY is 0 (supply.m), so res_AU_DWS carries history and AU_DWS is
  // 0 on every projection in every regime; it moves only when res_AU_YHAT_DW_GAP is shocked. Ownership-of-dwellings output IS rent
  // consumption in the national accounts, so simulation/identities delivers this component to GDP(E) as rent (AU_C_RDEV).
  [name='AU_DWS']
  AU_DWS = au_rho_dw*AU_DWS(-1) + (AU_YHAT_DW_GAP - au_rho_dw*AU_YHAT_DW_GAP(-1) - au_beta_dw_c*AU_YHAT_NM_DEM(-1)) + res_AU_DWS;

  // ======================================================================
  // M5 STEP D — `yhat_nm`, THE NON-MINING MARKET GAP THAT EVERY h-VECTOR READS FIRST.
  // Pre-registered in DECISION_RULE_M5D.md. ⭑ Production's LIVE yhat_nm (:2278) fills the
  // h_pac_*_var_yhat_nm_lag_1 slot in pac_c (:2127), pac_pQ_nm (:2207) and pac_ib_m
  // (:2395) — 26.34 % of pQ_nm's |h|, 24.95 % of ih's, 14.92 % of n_nm's. AUSPAC fills
  // that slot with AU_Y_GAP, its AGGREGATE gap: the UP-yhat_nm substitution, disclosed at
  // belief_core_decl.inc:20-21 and never paid.
  // ⛔ THIS STEP BUILDS THE OBJECT AND DOES **NOT** REPOINT THE SLOT. AU_YHAT_NM is INERT
  // here: no equation reads it, and DECISION_RULE_M5D.md P2 is the positive test of that
  // (an additive one-directional block has a falsifiable IRF signature — none). The repoint
  // is STEP E, measured on its own, because it is the change that moves every IRF and
  // confounding it with a build would make neither testable (§1.-78). ⭑ Same build-then-read
  // split this milestone used across STEP A and STEP B+C.
  // ⛔ UNITS: FRACTION, AUSPAC's convention; every g_* carries its visible /100.

  // [D1] inventory stock (au_pac.mod:3113) — reads AUSPAC's LIVE AGGREGATE gap, which is
  // production's own object here (yhat_au), NOT the substitution this step is about.
  [name='AU_IV_STOCK']
  AU_IV_STOCK = (1 - au_lambda_iv)*AU_IV_STOCK(-1) + au_psi_iv*AU_Y_GAP(-1) + res_AU_IV_STOCK;

  // [D2] the ln_Q contribution: changes-in-inventories/GDP (au_pac.mod:3115).
  [name='AU_IV_GAP']
  AU_IV_GAP = AU_IV_STOCK - AU_IV_STOCK(-1);

  // [D3] farm inventories (au_pac.mod:3117). ⭑ AU_YHAT_AG_GAP is M5 STEP B+C's — this leg
  // is the reason STEP D could not have been done before it.
  // [retired 2026-11-05, ROW FS3 (R414, register §1.-1136)] AU_IV_AG: ABS farm inventories do not absorb farm output surprises (FS2: first-year stock share -0.008), and the
  // gap-share term fed AU_YHAT_NM but not GDP. Farm inventories are the exogenous AU_IV_FARM in AU_IV_L (ABS data on history, R412 decision 3).

  // [D4] mining inventories (au_pac.mod:3119). ⚠ chi_ivmcap = 1 IN THE COMPILED MODEL, and
  // production's own comment on that line calls 0 the "default" — READ THE VALUE, NOT THE
  // COMMENT (CLAUDE.md: model state is never established by prose). Both legs are live.
  [name='AU_IV_M']
  // ⭐ ROW MI8: the CAPACITY leg reads production's object -- ln_QN_m_cyc (au_pac.mod:3119 reads it), i.e. the capital chain PLUS the
  // effective-labour leg at 1 - kappa_qk_m, against its launch value (AU_QNM_CYC is a de-drifted cycle at SS 0; AU_ELS_L - AU_QM_TREND is
  // +8.899 at launch, so the normalisation is load-bearing, not decoration). LIVE: chi_ivmcap = 1 in both models.
  AU_IV_M = au_chi_ivm*(au_w_qn_m - au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*AU_QM_GAP
          + au_chi_ivmcap*(au_w_qn_m - au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*(AU_QNM_CYC + au_xres_leff*(AU_ELS_L - AU_QM_TREND - au_qm_els0));

  // [D4b] LADDER ROW 1.2b -- THE $bn INVENTORIES FLOW, so changes in inventories reach AU_YER.
  // ⭑ PRODUCTION'S GDP IDENTITY CARRIES iv_gap AND ONLY iv_gap (au_pac.mod:2552; :3747 "iv_gap
  //   is a DIRECT TERM in the GDP identity ln_Q"). iv_ag and iv_m are NOT in it, and that is
  //   deliberate: iv_ag is a netted transform of yhat_ag_gap, which ln_Q_ag ALREADY carries
  //   (:2511), and iv_m of q_m_gap, which ln_Q_m ALREADY carries (:2440) -- putting them in the
  //   identity would DOUBLE-COUNT the farm and mining cycles. Both stay where production puts
  //   them, in the expenditure-GROWTH object AU_YHAT_DOM below. [superseded 2026-11-06: ROW FS3 retired iv_ag; ROW IS3 took AU_IV_M out of
  //   AU_YHAT_DOM -- it is read only by the reporting AU_Q_DIV_L now]
  // ⛔ UNITS, VISIBLE (CLAUDE.md's two-class rule): AU_IV_GAP is a flow as a SHARE OF GDP
  //   (fraction class); AU_YSTAR_L is LOG POTENTIAL in AU_YER's own units (build_dbase.m:722
  //   defines AU_Y_GAP = log(AU_YER) - AU_YSTAR_L). exp(AU_YSTAR_L) is therefore the $bn scale.
  //   POTENTIAL and not AU_YER, so the identity stays NON-SIMULTANEOUS: the loop it closes runs
  //   AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_GAP -> AU_YER -> AU_Y_GAP, at a one-quarter lag.
  // ROW NL4-E4c (R121): the line above is SUPERSEDED -- the law reads AU_IV_STOCK at t and t-1, so the loop runs AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_L -> AU_YER at the same one-quarter lag; AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) is predetermined and exp(AU_YSTAR_L) at t was already read.
  // ROW IG3 (register 1.-545): the MINING and FARM buffers (exports.mod) are inventory investment -- output not taken by its IO content of actual
  // final demand. Long run the mining buffer is the resource-export ECM's lag only.
  [name='AU_IV_L']
  AU_IV_L = AU_IV_STOCK*exp(AU_YSTAR_L) - AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) + AU_BUF_M + AU_IV_FARM;   // ROW FS3 (R414, register §1.-1136): + the exogenous farm inventories   // ROW NL4-E4c (R121): the EXACT stock difference. The FARM buffer withdrawn (exports.mod says why)

  // [D5] the expenditure-side domestic gap (au_pac.mod:3110).
  // ⭑ GOVERNMENT ENTERS ASYMMETRICALLY AND IT IS PRODUCTION'S ECONOMICS, NOT A TYPO:
  // consumption at (1 - w_nm_g)*w_gc — the MARKET-INPUT slice only, because govt
  // consumption is mostly its own (non-market) wages — while govt INVESTMENT enters at the
  // full w_gi, because building a school is a purchase from the construction industry.
  // Same asymmetry SCOPING_M5_STEP_B.md §4.2 measured on m_g = 0.3109 vs m_gi = 0.6866.
  // ⭑ AU_IG is M5 STEP B+C's; before it this equation could not be written either.
  // ⭐⭐ ROW N1.0b / R69 (register §1.-465): every de-drift here is the varexo AU_G_QNM, not the
  // au_g_* constants. This is a GAP object and its zero point is the de-drift: measured over
  // 1994Q1-2026Q1 its history mean is -0.000453 at production's 0.75 and would be +0.001293 at the
  // AUSPAC's BGP — +0.175 pp of permanent bias in an object that is also a PAC regressor. The history
  // keeps production's rate (build_dbase.m:1139 builds it there) and the projection takes the BGP.
  [name='AU_YHAT_DOM']
  AU_YHAT_DOM = au_ldsh_c*(AU_DLN_C - AU_G_QNM/100)
              + au_ldsh_ibt*(diff(log(AU_IB)) - AU_G_QNM/100)
              + au_ldsh_ih*(diff(log(AU_IH)) - AU_G_QNM/100)
              + (1 - au_w_nm_g)*au_ldsh_gc*(diff(log(AU_G)) - AU_G_QNM/100)
              + au_ldsh_gi*(diff(log(AU_IG)) - AU_G_QNM/100)
              + au_ldsh_x*(diff(log(AU_X_NR)) - AU_G_QNM/100)
              - au_ldsh_m*(diff(log(AU_M)) - AU_G_QNM/100)
              + (AU_IV_GAP - AU_IV_GAP(-1));
  // ⭐ ROW IS3 (programme IS, register §1.-1139): the market-gap state's expenditure measure reads NON-RESOURCE NON-FARM exports (au_ldsh_x is now the
  // launch AU_X_NR/AU_YER share) and loses the mining-inventory gap-share change AU_IV_M - AU_IV_M(-1), which is not in GDP (mining inventories are
  // AU_BUF_M in AU_IV_L): resource and farm exports are mining and farm value added, netted here as mining capex already is in AU_YHAT_NM -- the
  // AU_IV_AG class ROW FS3 removed. [superseded 2026-11-06, ROW IS3] au_ldsh_x*(diff(log(AU_X)) - AU_G_QNM/100) + (AU_IV_M - AU_IV_M(-1)).
  // ROW NL4-E3 (R101(d)/R114): LAUNCH real expenditure shares (accounting); ydom_launch_shares.m

  // [D6] ⭑⭑⭑ THE DAMPED MARKET OUTPUT-GAP PROXY (au_pac.mod:2278). Production's own comment
  // calls it a "belief-seam reader only" object — and the seam is the h-vector's FIRST SLOT.
  // AU_EPS_Q is production's eps_q and is SHARED with AU_YHAT_NM_DEM above at au_w_qn_nm
  // (D7): ONE shock, TWO loadings, as production has it.
  [name='AU_YHAT_NM']
  AU_YHAT_NM = au_rho_ynm*AU_YHAT_NM(-1)
             + (AU_YHAT_DOM - au_ldsh_ibm*(diff(log(AU_IB_M)) - AU_G_QNM/100) + AU_EPS_Q);   // ROW NL4-E3; ROW MC6b (2026-11-29, review finding F10 item 3, register 1.-1222): the mining-capex leg nets the trend AU_G_QNM/100 (PERCENT to FRACTION) like every leg of AU_YHAT_DOM -- the reference netted DE-DRIFTED growth (archive/au_pac.mod:2278); [superseded] raw growth, which rested AU_YHAT_NM at -2.2e-4

  // [D8] ⛔⛔ THE SHOCK CARRIER, AND IT EXISTS BECAUSE THE CONTAINER REQUIRES IT.
  // Production's eps_q appears in TWO equations — yhat_nm (:2278) at 1 and yhat_nm_dem
  // (:3156) at w_qn_nm. AUSPAC's dd/PF container inverts identities on history through
  // `calibrateresiduals`, which enforces a strict ONE-RESIDUAL-PER-EQUATION map and ABORTS
  // on a residual used twice ("Each residual should appear in only one equation"). That is
  // a real constraint of the container, NOT a defect in the port: the first attempt at D7
  // wrote res_AU_YHAT_NM into both equations and the pilot aborted on exactly this line.
  // ⭑ The carrier expresses production's structure EXACTLY — one shock, two loadings —
  // without a second residual, and it is the AU_S_GAP_LAG / AU_I_GAP_LAG one-line-identity
  // idiom (§1.-181(4), policy.mod:167) applied to a shock rather than a lag.
  [name='AU_EPS_Q']
  AU_EPS_Q = res_AU_EPS_Q;

end;

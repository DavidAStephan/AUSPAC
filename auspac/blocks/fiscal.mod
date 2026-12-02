// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC fiscal (register §1.-75) — government consumption, the last block of the
// scoping document's §4 list.
//
// SMALL AND HONEST, which is what §4 asked for ("fiscal: small, calibrated, last
// before beliefs"). Government consumption is a policy instrument, not a behavioural
// block: production drives it from a fiscal rule and a reported trend. AUSPAC
// gives it the standard long-run closure — the government SHARE of output is stable,
// so the O-target is trend output at unit elasticity — and lets `res_AU_G` be the
// eps_g analogue. That is enough to open a THIRD parity exercise, because the pin
// file carries a full set of certified `1pp govt eps_g` legs (yhat_au, ln_C, ln_IB,
// ln_N, pi_au, piQ) that AUSPAC has never been compared against.
//
// WHAT THE DECOMPOSITION IS, and it is checkable rather than assumed — the arithmetic is
// COMPUTED in fiscal.m and printed to the block report, not asserted here.
// ⛔ THE "−0.16% remainder" TEXT THAT STOOD HERE UNTIL 2026-08-29 WAS WRONG AND ITS
// INFERENCE WAS BACKWARDS. It claimed public investment "already sits inside one of the
// investment series" because the remainder was "far too small to contain it". Measured
// (fiscal.m, 1993Q1-2025Q4, n=132, ABS 5206 SA chain-volume GFCF): the remainder IS
// AU_REST_DEM and it is +4.25% of GDP, AUSPAC's AU_IB_M+AU_IB_NM+AU_IH tracks PRIVATE
// GFCF (corr 0.9968) and AU_REST_DEM tracks PUBLIC GFCF. ⇒ public investment is IN THE
// REMAINDER. The block ships consumption plus (since M5 STEP B+C) public GFCF; the reason
// it ever shipped consumption alone was scope, never double-counting.
//
// THE PRECONDITION does not apply in its usual form: production's government block has
// no PAC target whose gap loadings could be read.
//
// ⭐⭐⭐ THE NAMED DEBT IS PAID (M6 STAGE 7 STEP E, 2026-08-29). This header used to end:
// "AUSPAC deliberately does not port [production's fiscal rule] — AUSPAC has no debt,
// no deficit and no tax block, so a rule reacting to any of them would be reacting to
// nothing. NAMED DEBT." ⇒ IT NOW HAS ALL THREE. The 27-row sector-account system is at
// the foot of the model block; read its header there for what it is and is not.

@#define pac_params = ["au_ecm_pac_g", "au_g_pac_L1"]
@#define pac_vals   = [0.98, 0.05, 0.20]

eparams_g = struct();
@#for i in 2:length(pac_params)
eparams_g.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_G
AU_G_O
AU_G_tmp
// ---- M5 STEP B+C, TIER B: public GFCF and the non-market supply chain ----
AU_IG
AU_QN_G_TARGET
AU_K_G_G
AU_K_G_L
AU_NMK_TREND
// ---- M6 STAGE 8 DEEP PUSH, TRANCHE B1: four INERT ports (nothing live reads them yet). [superseded] NL7-F2 2026-09-27: AU_NMK_RESID is now read by AU_QN_NMK_L; AU_POT_TREND/AU_DLN_G_REP/AU_G_DEM_GAP remain genuinely unread.
// au_pac.mod :2476 :2479 :2643 :2645. See the [B1] block at the foot of the model.
AU_POT_TREND
AU_NMK_RESID
AU_DLN_G_REP
AU_G_DEM_GAP
// ---- M6 STAGE 8 ITEM D: the non-market (nmk) VA chain. au_pac.mod :2493 :3189 :2497
// :2499 :3124, plus the eps_nmk carrier. See the [D] block at the foot of the model.
AU_EPS_NMK
AU_QN_NMK_L
AU_YHAT_NMK_DEM
AU_Q_NMK_L
AU_DLN_Q_NMK
AU_YSTAR_NMK_G
AU_QN_G_L
AU_QN_GC_TARGET
// ---- M6 STAGE 7 STEP E: THE FISCAL SECTOR ACCOUNTS (au_pac.mod:3212-3281, :2951/:2953,
// :3371, :3459). 27 rows. DEVIATION FORM: production carries tau_*, w_* and i_* as LEVELS
// with non-zero steady states, so AUSPAC carries their deviations. See the header note.
AU_I_F_GAP
AU_I_G_GAP
AU_I_H_GAP
AU_I_N_GAP
AU_TAU_F_GAP
AU_TAU_N_GAP
AU_TAU_G_GAP
AU_B_F
AU_B_G
AU_B_H
AU_B_N
AU_W_F_GAP
AU_W_G_GAP
AU_W_H_GAP
AU_W_N_GAP
AU_B_G_RES   // ROW NL5-D1: the resource auspac's own stock leg (was folded into AU_W_G_RES's law)
AU_W_G_RES
AU_TAU_G_RES
AU_TR_H_FISC
AU_B_ROW
AU_REV_RES_GAP
AU_GOV_DEBT_RES
AU_TAU_CIT_GAP
AU_CP_GAP
AU_YF_F
AU_YF_G
AU_YF_H
AU_YF_N
// ---- M6 STAGE 7 STEP F: THE HOUSEHOLD INCOME / WEALTH CHAIN (au_pac.mod:3354-:3443).
// 17 of production's 23-row chain; the other 6 sit in business_inv/dwelling/financial.
// They are HERE because production has them in ONE contiguous block with the sector
// accounts above, AND because they read tau_G/tau_G_res/tr_H_fisc, which this block
// creates at PILOT step 7f -- the last one. Build order, not preference.
AU_I_DEP_GAP
AU_DEP_INC_GAP
AU_BLR_HAT
AU_MAPI_HAT
AU_MAPU_HAT
AU_DY_BAR_GAP
AU_TO_GAP
AU_D2Y_GAP
AU_WT_H_REAL_GAP
AU_TR_H_REAL_GAP
AU_PROP_H_REAL_GAP
AU_S_H_GAP
AU_YH_INC_AGG
AU_YH_DIS_REP
AU_DSR_GAP
AU_FWSTOCK_GAP
AU_WEALTH_GAP
;

varexo
AU_PITAR_DEV   // ROW N3.1: the inflation target's deviation from au_pi_ss, %/q -- IDENTICALLY ZERO in history and on every baseline
AU_PITAR_EFF   // ROW N3.4: the PERCEIVED target deviation (policy block), %/q -- IDENTICALLY ZERO in history and on every baseline
AU_YSTAR_L
res_AU_G
res_AU_G_O
res_AU_IG
res_AU_NMK_TREND
res_AU_YSTAR_NMK_G
// ---- M6 STAGE 7 STEP E: cross-block reads (resolved by the joint model, exactly as
// AU_YSTAR_L above) and the ONE shock production carries in this system (eps_tau_CIT).
AU_Y_GAP
AU_I10Y_GAP
AU_I_COE_GAP   // ROW FWV: the cost of equity (financial block), read by the FW revaluation
AU_TAU_GST_GAP
AU_TAU_PAYG_GAP
AU_WB_L   // ROW IG7a (register 1.-568): real household labour income against trend (consumption.mod), foreign read
AU_PROP_HR   // ROW IG7c2 (register 1.-575): household property income at consumption prices (identities), and its trend -- foreign reads
AU_NSTAR_L
AU_EFF_L
AU_LSUP_L
AU_NSUP_L
// AU_PCOM_L varexo declaration REMOVED here -- ROW NL5-D3 (REVISION 1): no equation in this file reads
// AU_PCOM_L any more (AU_REV_RES_GAP moves to AU_GOS_M/AU_VN_M below). fiscal.m keeps reading the RAW
// dbase series directly (e7in/f7in, unaffected -- that is a data read, not a model-equation read).
AU_HH_COR
AU_DLN_C   // M6 STAGE 7 STEP L2: production's dln_c, defined in consumption.mod
AU_IB
AU_IH
// ---- T4 (overnight ladder, PREREG_T4_FISCAL_DEDRIFT.md, §1.-235): the demand identity's
// ONE rate (declared/built at S10 in supply/build_dbase — a cross-block read here, resolved
// by the joint model exactly as AU_YSTAR_L above). The B_F/B_G/B_H flow-gap de-drifts read
// it so the projection subtracts the rate the flows actually grow at (history ≡ 0.75
// bit-identically — the one-rate premise supply.m asserts; fiscal.m seam-asserts too).
// %/q, /100 bridges visible in the equations.
// ⭐ [amended 2026-09-19, ROW N1.0b / R69, register §1.-465] T4's sentence here — "the relative
// pairings (au_g_g − au_g_y), the exp(−(g_y+π)/100) discounting and every host anchor STAY on the
// constants" — STILL HOLDS, but the constants are no longer production's 0.75: R69 moved them to
// AUSPAC's own BGP. What DID move to AU_G_QNM is this block's three build_dbase-built identities
// AU_K_G_G, AU_K_G_L and AU_QN_G_L, whose HISTORY is hand-built at production's rate.
// ⛔ THE DISCOUNTING WAS TRIED ON AU_G_QNM AND IT WAS MEASURED WORSE, so it is back on au_g_y:
// AU_W_G_GAP/AU_W_G_RES have their history built in fiscal.m FROM the parameter, so they follow it
// automatically and never had the two-era problem. On the varexo the erosion factor CHANGES VALUE
// AT THE LAUNCH DATE inside a forward-looking wealth accumulator, and MCE's terminal-condition seed
// stopped converging at T=200 (~50 min, 1979 PF solves, no cache written). cum_B_G is already this
// model's fragile object (§1.-462's x42/x242), which is the standing reason to leave it alone.
// ⚠ fiscal.m ports au_g_y at `ero`, its FIRST reader — `ero` used to read it ~300 lines above
// b1map and so silently took fiscal.mod's literal 0.75.
AU_G_QNM
res_fisc_taucit
// ---- M6 STAGE 7 STEP F: cross-block reads + production's own shocks ----
AU_I_AU
AU_I_LH
AU_PH_GAP
AU_DLN_PH
AU_TAU_STAMP_GAP
AU_I_GAP
AU_U_GAP
// AU_IH -- declared above (with AU_IB); the duplicate declaration here was removed at RV1.7 (2026-10-27): a preprocessor warning
AU_IH_O
AU_HH_OCOR_L
res_AU_I_DEP
res_AU_DEP_INC
res_AU_BLR
res_AU_MAPI
res_AU_MAPU
res_AU_DY_BAR
res_AU_TO
res_AU_D2Y
res_AU_WT_H
res_AU_TR_H
res_AU_PROP_H
res_AU_DSR
res_AU_FW
res_AU_WEALTH
res_AU_TAU_G
res_AU_B_G
res_AU_W_G
res_AU_NMK_RESID       // M6 STAGE 8 B1 -- production's eps_y_nmk (au_pac.mod:2479)
// ---- M6 STAGE 8 ITEM D: cross-block reads, resolved by the joint model exactly as
// AU_YSTAR_L above. All five are built by blocks that run BEFORE fiscal in run_pilot.m
// (supply is step 4c, fiscal is step 7f), so every one has a history when this block runs.
AU_YHAT_NMK_GAP        // supply.mod:887, production's yhat_nmk_gap (au_pac.mod:2285)
AU_YHAT_US             // PERCENT class -- the /100 bridge is visible at the point of use
AU_YHAT_NM_DEM         // supply.mod:882
AU_YER                 // ROW NL5-D2v (R104): real GDP, foreign read -- built by data/build_dbase.m, already in dbase at fiscal.m time (unlike AU_YEN)
AU_YEN                 // ROW NL5-D1: nominal GDP, foreign read -- written by data/build_sector_layer.m's PRE-FISCAL layer pass (run_pilot.m
                       // step 6y), so it exists here even though that file itself always ran LAST until this row
AU_GOS_M               // ROW NL5-D3: mining GOS (data/build_sector_layer.m), foreign read -- same PRE-FISCAL layer pass
                       // precedent as AU_YEN above
AU_VN_M                // ROW NL5-D3: mining value added (data/build_sector_layer.m), foreign read -- ditto
AU_Q_NMK_DEM_L         // ROW NL2-A3: the EXACT level of the non-market IO-content sum (supply.mod); supersedes the ported ln_Q_nmk_dem framing
;

parameters
au_g_o_drift
au_g_o_ar_L1
au_fisc_tar_const
au_g_g
@#for el in pac_params
@{el}
@#endfor

au_g_share
// ---- M5 STEP B+C, TIER B. All READ from model_object.json by fiscal.m and asserted to
// 1e-12; au_ig_tar_const is the one DECLARED NORMALISATION (a level, like au_fisc_tar_const).
au_g_y au_rho_ig au_b_ig au_delta_k_g au_rho_nt au_kappa_qk_g au_chi_gnmk
au_w_gc au_w_nm_g au_w_gi au_n_gi au_ig_tar_const
// ---- M6 STAGE 8 ITEM D. All READ from model_object.json by fiscal.m via pprod and
// asserted to 1e-12 (CONTROL C-D3); au_yhat_nmkdem_const is the one DECLARED
// NORMALISATION, the au_yhat_nmdem_const idiom of supply.mod:880 applied to the
// non-market sibling.
au_rho_nmk au_beta_nmk_xed au_beta_nmk_c
au_w_qn_nmk au_yhat_nmkdem_const
// ---- M6 STAGE 7 STEP E. Every one READ from model_object.json by fiscal.m and asserted
// to 1e-12, never typed. [superseded ROW NL5-D3: au_pcom_norm is REMOVED from this file --
// see [S16], now superseded -- and is a fiscal.m LOCAL only, lockstepped against financial.mod's own copy.]
au_rho_i_asset au_w_F_ss au_w_G_ss au_w_N_ss
au_rho_stab_1 au_rho_stab_2 au_tau_G_ss au_tauG_ygap au_kappa_wG_stab au_alpha_bG_y
au_w_c au_w_bG_payg au_w_bG_cit au_w_ib au_g_ib au_w_ih au_g_ih au_g_c
au_rho_wealth_smooth au_pi_ss au_rho_tr au_alpha_tr_tauG
au_rho_tau_CIT au_cit_ygap
au_rho_cp au_phi_db au_phi_df
au_chi_cit_gos au_chi_roy_vn au_gosm_y0 au_vnm_y0   // ROW NL5-D3: exact resource-revenue coefficients
  // (chi' = production's chi/s_vn0, unit price pass-through DISCLOSED) and launch constants (GOS_M/VN_M
  // over AU_YEN at e7t1), set by fiscal.m; DERIVED, never typed. au_chi_cit_gdp, au_chi_roy_gdp and
  // au_pcom_norm are REMOVED (REVISION 1): no equation reads them after this row.
// ---- M6 STAGE 7 STEP F. All READ from model_object.json by fiscal.m, asserted to 1e-12.
// ⭑ FOUR names differ from production's on purpose, to avoid Check D substring shadowing
// (dyn_ols resolves parameters by SUBSTRING): rho_dep -> au_rho_idep (rho_dep is a substring
// of rho_dep_inc), alpha_tr_tau -> au_alpha_tr_payg (substring of alpha_tr_tauG),
// alpha_wtH_tau -> au_alpha_wth_payg, rho_w -> au_rho_wlth (substring of rho_wealth_smooth).
au_i_ss au_lh_anchor   // au_g_ih is declared above with the other g_* (duplicate removed, RV1.7)
au_tp_ss   // ROW NL5-D1: production's own term-premium steady state, PORTED via e7map (a cross-block duplicate at an
           // equal value has au_i_ss as precedent -- financial.mod may carry its own tp_ss)
au_rho_idep au_omega_dep au_spread_dep au_rho_dep_inc au_dep2y_ss
au_rho_blr au_rho_mapi au_rho_mapu au_rho_to au_a_to_ph au_a_to_stamp au_a_to_r
au_rho_d2y au_a_d2y_to au_alpha_wth_payg
au_dis_tax   // ROW TX1: the payable leg of AU_YH_DIS_REP reads the tax gap at sf_k - (w_l/sum w)*au_alpha_wth_payg = -0.396785 (DERIVED and asserted in fiscal.m)
au_alpha_tr_u au_alpha_tr_payg au_w_sav_l au_w_sav_t au_w_sav_p au_c_share_sav
au_rho_dsr au_d2y_ss au_kappa_dsr_d2y au_theta_fw au_s_fw au_alpha_fw_y au_alpha_fw_i
au_rho_wlth au_kappa_ph au_kappa_ihq au_kappa_debt au_kappa_fw au_kappa_nfa au_kappa_nwy au_fw_ve au_fw_vb
au_prop_launch
au_she_gx0 au_rs0   // ROW NL5-D2v (R104): declared normalisations for D2 built IN VOLUMES at launch relative prices, set by fiscal.m
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_g_o_drift      = 0.006;
au_g_o_ar_L1      = 0.30;
au_fisc_tar_const = 0.0;

// IMPOSED (coefficient policy): unit elasticity of desired government consumption to
// output — a STABLE GOVERNMENT SHARE in the long run, the standard fiscal closure.
// The EC speed below is estimated and is small, so this restriction binds only over
// long horizons and a spending shock is a genuine impulse rather than a target move.
au_g_share = 1.0;

// P66: production's own drift, READ by fiscal.m from model_object.json (placeholder here).
au_g_g = 0.75;

// M5 STEP B+C placeholders — fiscal.m overwrites every one from the compiled model.
au_g_y = 0.75; au_rho_ig = 0.85; au_b_ig = 0.05; au_delta_k_g = 0.01229;
au_rho_nt = 0.95; au_kappa_qk_g = 0.1079; au_chi_gnmk = 1.0;
au_w_gc = 0.20; au_w_nm_g = 0.577098; au_w_gi = 0.04; au_n_gi = 0.019174845957;
au_ig_tar_const = 0.0;

// M6 STAGE 8 ITEM D placeholders — fiscal.m overwrites every one from the compiled model.
au_rho_nmk = 0.2134;
au_beta_nmk_xed = 0.08;
au_beta_nmk_c = 0.12;
au_w_qn_nmk = 0.1849;
au_yhat_nmkdem_const = 0.0;   // DECLARED NORMALISATION, set by fiscal.m from the data. See [D2].

// M6 STAGE 7 STEP E placeholders — fiscal.m overwrites every one from the compiled model.
au_rho_i_asset = 0.983; au_w_F_ss = -7.0; au_w_G_ss = -0.9; au_w_N_ss = 0.0;
au_rho_stab_1 = 0.1; au_rho_stab_2 = 0.1; au_tau_G_ss = 0.065;
au_tauG_ygap = 0.05; au_kappa_wG_stab = 0.25; au_alpha_bG_y = 0;   // ROW AU2.F1 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): IMPOSED 0 (fiscal.m sets it); [superseded 2026-11-15, row AU2.F1] the ported alpha_bG_y 0.3
au_w_c = 0.55; au_w_bG_payg = 0.47; au_w_bG_cit = 0.2;
au_w_ib = 0.13; au_g_ib = 0.75; au_w_ih = 0.06; au_g_ih = 0.75; au_g_c = 0.75;
au_rho_wealth_smooth = 0.98; au_pi_ss = 0.625; au_rho_tr = 0.5; au_alpha_tr_tauG = 0.743037;   // ROW FC1: placeholder equal to the derived value (fiscal.m sets and asserts it); [superseded 2026-11-14] the archived 0.4
au_rho_tau_CIT = 0.94; au_cit_ygap = 0;   // ROW FC2: IMPOSED 0 (fiscal.m sets it); [superseded 2026-11-14] alpha_tau 0.05
au_chi_cit_gos = 0.0; au_chi_roy_vn = 0.0; au_gosm_y0 = 0.0; au_vnm_y0 = 0.0;   // ROW NL5-D3: DECLARED
  // NORMALISATION placeholders, set by fiscal.m; DERIVED, never typed.
au_rho_cp = 0.85; au_phi_db = 0.3; au_phi_df = 0.15;
// au_pcom_norm placeholder REMOVED here -- ROW NL5-D3 (REVISION 1): the parameter no longer exists in
// this file. fiscal.m keeps a LOCAL e7_norm (mean(AU_PCOM_L)) for the D3 launch-constant derivation
// only, lockstepped against financial.mod's OWN au_pcom_norm copy (see [S16], now superseded).

// M6 STAGE 7 STEP F placeholders — fiscal.m overwrites every one from the compiled model.
au_i_ss = 1.0491; au_lh_anchor = 0.0;   // au_g_ih is assigned above (duplicate removed, RV1.7)
au_tp_ss = 0.3;   // ROW NL5-D1: placeholder, fiscal.m overwrites from the compiled model (production's tp_ss)
au_rho_idep = 0.8; au_omega_dep = 0.7; au_spread_dep = -0.15;
au_rho_dep_inc = 0.2897; au_dep2y_ss = 3.1939;
au_rho_blr = 0.9; au_rho_mapi = 0.85; au_rho_mapu = 0.8;
au_rho_to = 0.75; au_a_to_ph = 0.5; au_a_to_stamp = 1.5; au_a_to_r = 0.5;
au_rho_d2y = 0.68; au_a_d2y_to = 0.1;
au_dis_tax = -0.396785;   // ROW TX1: placeholder equal to the derived value; fiscal.m sets and asserts it
au_alpha_wth_payg = -0.4;   // ROW IG7a (register 1.-568): rho_wtH, alpha_wtH_y, alpha_wtH_u RETIRED with the proxy
au_alpha_tr_u = 0.3; au_alpha_tr_payg = 0;   // ROW TX1: 0 (was -0.4, the reference's net-transfer-income loading; transfer history is gross benefits since SP.M1c); fiscal.m ports then overrides
au_w_sav_l = 0.896; au_w_sav_t = 0.154; au_w_sav_p = 0.132; au_c_share_sav = 0.826;
au_rho_dsr = 0.2897; au_d2y_ss = 5.9098; au_kappa_dsr_d2y = 0.05;
au_theta_fw = 0.05; au_s_fw = 0.0625; au_alpha_fw_y = 0.1; au_alpha_fw_i = -0.675;
au_rho_wlth = 0.9; au_kappa_ph = 1.0; au_kappa_ihq = 0.1; au_kappa_debt = 0.3;
au_kappa_fw = 0.5; au_kappa_nfa = 0.0; au_kappa_nwy = 0; au_fw_ve = 0; au_fw_vb = 0;   // ROW NW: the housing leg over income; 0 = the record law, set in fiscal.m
au_prop_launch = 0;   // ROW IG7c2 (register 1.-575): placeholder, set by fiscal.m to the launch value (re-centring). rho_prop, alpha_prop_y/ph/i/com RETIRED
au_she_gx0 = 0;   // ROW NL5-D2v (R104): DECLARED NORMALISATION placeholder (launch NOMINAL spending share (AU_EN_G+AU_EN_IG)/AU_YEN at e7t1), set by fiscal.m; DERIVED, never typed
au_rs0 = 0;   // ROW NL5-D2v (R104): DECLARED NORMALISATION placeholder (launch REAL volume share (AU_G+AU_IG)/AU_YER at e7t1), set by fiscal.m; DERIVED, never typed

// P66: the companion is KEPT for the inversion and WALL 1 (nothing reads it as a PAC
// expectation any more — production's govt equation is not a PAC block).
var_model(model_name = esat_g, eqtags = ['AU_G_O']);


model;

  [name='AU_G_O']
  diff(AU_G_O) = au_g_o_drift + au_g_o_ar_L1*diff(AU_G_O(-1)) + res_AU_G_O;

  // ⭑ P66 (R4 §3): PRODUCTION'S OWN GOVERNMENT-CONSUMPTION ECM (au_pac.mod:3098), term for
  // term. NOT a PAC host — production's equation carries no forward expectation and no
  // growth-neutrality correction (the P58/P64 class):
  //   dln_g = g_g + rho_g*(dln_g(-1) - g_g) + b0_g*(ln_QN_gc_target(-1) - ln_G(-1))
  //         + phi_g*yhat_au + eps_g          with phi_g = 0 (RETIRED 2026-08-18, §1.-60)
  // THE MAP, every value READ from model_object.json by fiscal.m (never typed):
  //   rho_g 0.85 -> au_g_pac_L1 on the DEVIATION (dlog G(-1) - g_g/100)   1:1 until ROW F1 (register 1.-587): IMPOSED 0 since (see fiscal.m)
  //   b0_g  0.05 -> au_ecm_pac_g on the log gap                           1:1
  //   g_g   0.75 -> au_g_g, the explicit drift (%/q, /100 in the fraction host)
  //   phi_g 0    -> NO output-gap leg. Asserted zero in fiscal.m rather than assumed.
  [name='AU_FISC_ECM']
  diff(log(AU_G)) = au_g_g/100
  + au_ecm_pac_g*(AU_G_O(-1) - log(AU_G(-1)))
  + au_g_pac_L1*(diff(log(AU_G(-1))) - au_g_g/100)
  + res_AU_G;

  [name='AU_FISC_TARGET', rename='AU_G_tmp->AU_G_O']
  // ⭑ P66: production's target CUMULATES POTENTIAL growth (ln_QN_gc_target, :3096, at
  // (g_g - g_y) = 0 so it grows exactly with potential), so its LEVEL is potential output up
  // to a constant. AUSPAC's prior target read LAGGED ACTUAL GDP — a share rule that made
  // government spending MOVE WITH the cycle, which is the ledger's C-2 "OPPOSITE SIGN BY
  // CONSTRUCTION" row. Reading AU_YSTAR_L instead is what pays it.
  // ⛔ M5 STEP B+C: reads AU_QN_GC_TARGET (production's ln_QN_gc_target, NON-MARKET
  // potential at chi_gnmk = 1) where it read the AGGREGATE AU_YSTAR_L. See [F8].
  // ⭐ LADDER ROW 1.1 / T3 (2026-09-02, research/ecb_ladder_2026-09-02/PREREG_1_1_AU_G_TARGET_LAG.md):
  // this read was AU_QN_GC_TARGET(-1). The host reads AU_G_O(-1), so AUSPAC saw the target TWO
  // quarters back where production's dln_g (au_pac.mod:3098) reads ln_QN_gc_target(-1) -- ONE.
  // AU_IG (below) already reads its target at (-1) directly. Contemporaneous here = one lag at the host.
  AU_G_tmp = au_fisc_tar_const + au_g_share*AU_QN_GC_TARGET + res_AU_G_O;

  // ======================================================================
  // M5 STEP B+C, TIER B — PUBLIC GFCF AND THE NON-MARKET SUPPLY CHAIN.
  // GATE 2, ruled by the principal: route 1 (the demand term, in supply.mod) PLUS the
  // cheap supply chain, and NOT the full non-market quasi-industry (ln_QN_nmk /
  // ln_Q_nmk / ln_N_nmk / yhat_nmk_dem, which production's own comment at :2497 marks
  // "NOT IRF-neutral" — they rewrite the GDP and employment identities).
  //
  // ⭑⭑⭑ PRODUCTION ROUTES PUBLIC GFCF THREE WAYS ON TWO AXES (SCOPING_M5_STEP_B.md §4.2):
  //   1 DEMAND, whose output is bought  : dln_ig -> dln_Q_nm_dem   w_gi*m_gi = 0.0275
  //   2 DEMAND, non-market slice        : dln_ig -> ln_QN_g        w_gi*n_gi = 0.00077
  //   3 SUPPLY, the capital it creates  : dln_ig -> dln_k_g -> ln_K_g -> non-market
  //                                       potential                kappa_qk_g = 0.1079
  // Route 1 is in supply.mod. Routes 2 and 3 are here. ⭑ The principal's own reading is
  // production's: as an expenditure FLOW public GFCF is mostly MARKET VA (m_gi = 0.6866 —
  // building a school is a purchase from construction), but as a CAPITAL STOCK it is the
  // driver of NON-MARKET potential. The link is real and it runs through the stock.
  // ⛔ UNITS: FRACTION, as everywhere in AUSPAC. g_* are %/q, hence the visible /100.

  // [F1] the govt-investment target (au_pac.mod:3094) — cumulates potential growth.
  [name='AU_QN_G_TARGET']
  AU_QN_G_TARGET = AU_QN_G_TARGET(-1) + diff(AU_YSTAR_L) + (au_g_g - au_g_y)/100;

  // [F2] ⭑ PUBLIC GFCF BECOMES BEHAVIOURAL (au_pac.mod:3102/:3104). AU_IG was a pure
  // dbase series until this step; production's dln_ig is an ECM to the target above, so
  // porting it faithfully makes the series endogenous. au_ig_tar_const is a DECLARED
  // NORMALISATION carrying the level (the au_fisc_tar_const idiom), not a ported value.
  [name='AU_IG']
  diff(log(AU_IG)) = au_g_g/100 + au_rho_ig*(diff(log(AU_IG(-1))) - au_g_g/100)
                   + au_b_ig*(au_ig_tar_const + AU_QN_G_TARGET(-1) - log(AU_IG(-1)))
                   + res_AU_IG;

  // [F3] public capital accumulator (au_pac.mod:2429), BGP I/K = g+delta loading.
  // ROW N1.0b / R69 (register §1.-465): the BGP loading and the de-drift are the varexo AU_G_QNM.
  // build_dbase.m:1186-1187 builds this history at production's rate; the projection needs the
  // AUSPAC's. Measured breach when a constant tried to do both: -1.3008e-04.
  [name='AU_K_G_G']
  // ROW IG1s (register 1.-533): the SAME seam fix as AU_K_DW_G in supply.mod -- the lagged state re-expressed on the current de-drift rate
  AU_K_G_G = (1 - au_delta_k_g - AU_G_QNM/100)*(AU_K_G_G(-1) + AU_G_QNM(-1)/100 - AU_G_QNM/100)
           + (au_delta_k_g + AU_G_QNM/100)*(diff(log(AU_IG)) - AU_G_QNM/100);

  // [F4] ...and its level (au_pac.mod:2431), trending I(1) at g_y.
  // ROW N1.0b / R69 (register §1.-465): trends at the varexo AU_G_QNM, paired with build_dbase.m
  // :1188. Measured breach when a constant tried to do both: +1.9738e-03, i.e. EXACTLY Δg/100.
  [name='AU_K_G_L']
  AU_K_G_L = AU_K_G_L(-1) + AU_K_G_G + AU_G_QNM/100;

  // [F5] the care-economy trend (au_pac.mod:2433), AR(1) on its own shock.
  [name='AU_NMK_TREND']
  AU_NMK_TREND = au_rho_nt*AU_NMK_TREND(-1) + res_AU_NMK_TREND;

  // [F6] ⭑⭑⭑ NON-MARKET POTENTIAL GROWTH (au_pac.mod:2427) — ROUTE 3, the object the
  // AUSPAC has never had. kappa_qk_g = 0.1079 of it is PUBLIC-CAPITAL growth.
  [name='AU_YSTAR_NMK_G']
  AU_YSTAR_NMK_G = au_g_y/100 + au_kappa_qk_g*AU_K_G_G(-1)
                 + (1 - au_kappa_qk_g)*(diff(AU_YSTAR_L(-1)) - au_g_y/100)
                 + AU_NMK_TREND + res_AU_YSTAR_NMK_G;

  // [F7] cumulated tax-financed government output (au_pac.mod:2435) — ROUTE 2, the
  // non-market slice of the same dollar at n_gi = 0.0192. ⚠ Reporting-only in AUSPAC
  // today: nothing reads it, exactly as production's feeds only the c_hat income base
  // AUSPAC does not carry. Built because the route is real and the equation is cheap;
  // its absence would be the silent kind.
  // ROW N1.0b / R69 (register §1.-465): both de-drifts are the varexo AU_G_QNM, paired with
  // build_dbase.m:1192-1193. Measured breach when a constant tried to do both: -2.2933e-04.
  [name='AU_QN_G_L']
  AU_QN_G_L = AU_QN_G_L(-1) + au_w_gc*au_w_nm_g*(diff(log(AU_G)) - AU_G_QNM/100)
            + au_w_gi*au_n_gi*(diff(log(AU_IG)) - AU_G_QNM/100);

  // [F8] ⛔⛔ THE FIDELITY REPAIR (au_pac.mod:3095). chi_gnmk = 1, so production's
  // government-consumption target cumulates NON-MARKET potential at FULL weight and the
  // (1-chi_gnmk)*dln_y_star leg is multiplied by zero. AUSPAC's target read
  // AU_YSTAR_L — the AGGREGATE potential — and P66's comment said only "potential
  // output": the non-market specificity was lost, UNDISCLOSED. SCOPING_M5_STEP_B.md §4.3
  // measured the stand-in as ~89% right, with the missing 11% being exactly the ln_K_g
  // channel [F3/F4/F6] that this step builds. Both legs written; the zero-weighted one
  // is visible rather than dropped.
  [name='AU_QN_GC_TARGET']
  AU_QN_GC_TARGET = AU_QN_GC_TARGET(-1)
                  + au_chi_gnmk*AU_YSTAR_NMK_G
                  + (1 - au_chi_gnmk)*diff(AU_YSTAR_L)
                  + (au_g_g - au_g_y)/100;

  // ======================================================================
  // M6 STAGE 7 STEP E — THE FISCAL SECTOR ACCOUNTS. 27 rows, au_pac.mod:3212-3281
  // plus :2951/:2953 (resource-fiscal), :3371 (CIT) and :3459 (sovereign premium).
  //
  // ⭐ THIS PAYS THE NAMED DEBT IN THIS FILE'S OWN HEADER: "AUSPAC has no debt, no
  // deficit and no tax block, so a rule reacting to any of them would be reacting to
  // nothing." It now has all three.
  //
  // ⛔⛔ WHAT THIS BLOCK IS, HONESTLY: A DYNAMIC SINK. It READS live AUSPAC objects and
  // is READ BY NOTHING. Production's four escape routes are all closed AUSPAC-side today:
  //   tr_H_fisc/tau_G -> tr_H_real_gap -> c_hat  : consumption.mod:19 — the beta_cl/ct/cp
  //                                                legs "read states AUSPAC lacks"
  //   tau_G           -> ph_eq                   : same, not wired
  //   cp_gap          -> i_10y_eh -> s_gap       : AU_I10Y_GAP reads AU_I_GAP only, and
  //                                                alpha_s_rlong is S-3 (financial.mod:252)
  //   tau_CIT_gap     -> uc_k                    : uc_k is spine-blocked (p_IB_level)
  // ⇒ It CANNOT move TOTALGAP in isolation, and the acceptance clause of
  // WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md §3.1 ("Expect TOTALGAP to move — this is the
  // biggest live block left") is WITHDRAWN for this step. It is the biggest block left;
  // it is not yet live. §3.2 plus a c_hat re-mint is what makes it live, and that is a
  // separate step with its own pre-registration.
  //
  // ⭐ UNITS — THE RULE, AND IT IS G20's DOCTRINE GENERALISED. Every regressor is bridged
  // into PRODUCTION's own class, then production's coefficient is applied VERBATIM. That
  // is unit-covariant: correct whatever class production's object turns out to be, which
  // is exactly what lets G20 stand un-adjudicated here.
  //   yhat_au        FRACTION -> AU_Y_GAP            FRACTION  : NO bridge (build_dbase.m:663)
  //   tau_GST/PAYG   (G20)    -> AU_TAU_*_GAP        same      : NO bridge, by construction
  //   dln_x - g_x    ⛔⛔⛔ REFUTED AT M6 STAGE 7 STEP G3 (2026-08-29). THIS LINE USED TO SAY:
  //       "PERCENT -> diff(log(AU_X))-g/100 FRACTION: x100 — MEASURED, not argued: production
  //        yhat_dom (:3110) is w_c*(dln_c-g_c)+... and AUSPAC's AU_YHAT_DOM is
  //        au_w_c*(diff(log(AU_HH_COR))-au_g_c/100)+... — SAME coefficient, regressor /100.
  //        So production's ln_*_level is 100*log and its dln_* are %/q. [stated]"
  //     ⭐ THE MEASUREMENT WAS RIGHT AND THE INFERENCE WAS BACKWARDS. Production says so in its
  //     own declaration comment, au_pac.mod:71:
  //        "dln_c // Consumption growth: de-drifted Delta ln_c_level plus the %/q drift g_y;
  //         live uses take (dln_c - g_c) into yhat_dom, import IAD, ln_Q_E."
  //     and in the definition, :2353: dln_c = (ln_c_level - ln_c_level(-1)) + g_y + ..., with
  //     g_c = g_y = 0.75. ⇒ (dln_c - g_c) = Delta ln_c_level EXACTLY: the drift production adds
  //     is the drift it subtracts, so the deviation never leaves the log scale and ONLY THE
  //     CONSTANT is %/q. Production needs no bridge; AUSPAC needs /100 on au_g_c because it
  //     substitutes diff(log(X)) for dln_c and must scale the CONSTANT down to meet it.
  //     ⇒ (dln_z - g_z) is FRACTION for every z, and production's ln_*_level are PLAIN LOGS.
  //     ⛔ The x100 is REMOVED from [H12] and [H17], which were LIVE and cost three TIER-1 walls.
  //     ⚠ SIX MORE INSTANCES OF THE SAME ERROR SURVIVE IN THIS FILE ([S7] AU_B_G x2,
  //       [S9] AU_B_H x2, [S8] AU_B_F, [H5] AU_MAPU_HAT). They are DYNAMIC SINKS; they are fixed
  //       at STEP G4, separately, so that the live repair stays a single-variable experiment.
  //   pcom_level     PERCENT  -> AU_PCOM_L           FRACTION  : x100 AND de-meaned, see [S16]
  //
  // ⛔⛔⛔ G21 IS WITHDRAWN AT M6 STAGE 7 STEP G3 (2026-08-29), BY THE REFUTATION ABOVE. This
  // paragraph used to raise b_H (:3251) as "A SECOND G20-CLASS 100x CANDIDATE ... yhat_au is
  // FRACTION and (dln_c - g_c) is PERCENT, SUBTRACTED INSIDE ONE BRACKET". (dln_c - g_c) IS
  // FRACTION -- it is Delta ln_c_level -- so production's bracket is fraction minus fraction and
  // THERE IS NO SEAM IN PRODUCTION. The seam was the AUSPAC's own [S9], introduced by the same
  // inference, and it is one of the six sinks fixed at STEP G4. ⭐ G21 was raised off an
  // inference, not a measurement; a gate row is not evidence.
  //
  // ⭐ DEVIATION FORM. Production carries tau_*, w_* and i_* as LEVELS with non-zero SS.
  // AUSPAC carries deviations, so tau_G_ss / w_G_ss / (i_ss+tp_ss) drop out of the laws
  // and survive only where production multiplies BY a level — see [S8]'s w_G(-1).

  // [S1]-[S4] ⭐ THE FOUR SECTOR BORROWING RATES ARE ONE LAW IN DEVIATION FORM.
  // au_pac.mod:3212/:3215/:3218/:3221. i_F_prem/i_H_prem/i_N_prem are PURE LEVEL SHIFTS
  // ((1-rho_i_asset)*prem against an SS of i_10y_ss+prem) and CANCEL. Written four times
  // because production has four objects and yf_*/b_* read them separately — but they are
  // identical, disclosed rather than four copies pretending to differ.
  // ⛔ PARTIAL, PERMANENTLY: production reads the i_10y LEVEL; AUSPAC has AU_I10Y_GAP,
  // documented (financial.mod:252) as the analogue of pv_i alone, where production's
  // i_10y_eh = pv_i + tp + cp_gap. The ground is the CLOSED R-B3 ruling, not data.
  [name='AU_I_F_GAP']
  AU_I_F_GAP = (1 - au_rho_i_asset)*AU_I10Y_GAP + au_rho_i_asset*AU_I_F_GAP(-1);

  [name='AU_I_G_GAP']
  AU_I_G_GAP = (1 - au_rho_i_asset)*AU_I10Y_GAP + au_rho_i_asset*AU_I_G_GAP(-1);

  [name='AU_I_H_GAP']
  AU_I_H_GAP = (1 - au_rho_i_asset)*AU_I10Y_GAP + au_rho_i_asset*AU_I_H_GAP(-1);

  [name='AU_I_N_GAP']
  AU_I_N_GAP = (1 - au_rho_i_asset)*AU_I10Y_GAP + au_rho_i_asset*AU_I_N_GAP(-1);

  // [S5]/[S6] ⛔⛔ STRUCTURAL ZEROS, PORTED VERBATIM AND ASSERTED. au_pac.mod:3236/:3239 are
  // tau_. = (1-rho_stab_1)*tau_.(-1) + rho_stab_1*tau_._ss — NO shock and NO driver. In
  // deviation form that is pure decay from zero, so tau_F and tau_N are identically zero in
  // every IRF, IN PRODUCTION TOO. They are inert channels, and so are the tau_F/tau_N legs
  // of b_F, yf_F, yf_H and yf_N. ⭑ Ported zero-weighted with a LIVE assertion in fiscal.m
  // that each is still zero — the uc_h_gap precedent — so a future production change fires
  // a gate instead of being carried silently. ⚠ trap 21: a zero here is EXPECTED and
  // ADJUDICATED; a zero on AU_B_G would be a failed port. The two are not the same event.
  [name='AU_TAU_F_GAP']
  AU_TAU_F_GAP = (1 - au_rho_stab_1)*AU_TAU_F_GAP(-1);

  [name='AU_TAU_N_GAP']
  AU_TAU_N_GAP = (1 - au_rho_stab_1)*AU_TAU_N_GAP(-1);

  // [S7] the government transfer rule (au_pac.mod:3242): output gap + flow feedback
  // (FR-BDF eq.125) + the target-form stock leg. This one IS live — it reads AU_Y_GAP.
  [name='AU_TAU_G_GAP']
  AU_TAU_G_GAP = (1 - au_rho_stab_1)*AU_TAU_G_GAP(-1)
               - au_tauG_ygap*AU_Y_GAP
               + au_rho_stab_2*AU_B_G
               + au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1)
  // ROW SP.M1b (register §1.-939, R295): discretionary transfers on history (the rule's residual); zero in simulation
               + res_AU_TAU_G;

  // [S8] ⭐⭐⭐ GOVERNMENT NET LENDING (au_pac.mod:3248) — the row the driver's §3.1 names as
  // "the one thing to get right", and the SCC partner of [S7] and [S12].
  // ⭐ G20 IS THE DEFAULT AND IS NOT ADJUDICATED HERE: w_c, w_bG_payg and w_bG_cit are
  // ported VERBATIM with NO bridge, so AU_B_G reproduces production's leg whatever
  // tau_GST_gap's unit class turns out to be (§1.-197(4), unit-covariant).
  // ⚠ A CORRECTION TO THE DRIVER, recorded rather than passed on: §3.1 says all THREE are
  // "TAX-BASE SHARES OF GDP — production says so in its own comments at :1243 and :1244".
  // Those two comments cover w_bG_payg and w_bG_cit ONLY. w_c is declared at :1487 among
  // the EXPENDITURE weights (beside w_ib, w_ih, w_g, w_gc) and carries no such comment —
  // it is the consumption expenditure share, which b_G REUSES as the GST base. The port is
  // unaffected; the justification is, and nobody should later lean on a comment that is
  // not there.
  // ⭐ THE PRODUCT IS WRITTEN OUT IN FULL: production's (i_G - (i_ss+tp_ss))/100 * w_G(-1)
  // multiplies a deviation by a LEVEL. Production solves at order=1 where the cross-term
  // vanishes; AUSPAC also runs a PERFECT-FORESIGHT leg where it does not. Writing
  // AU_I_G_GAP/100*(au_w_G_ss + AU_W_G_GAP(-1)) is exact in BOTH. [superseded ROW NL5-D1: the deviation x LEVEL
  // product above is now ALSO multiplied by the exact AU_YEN dilution AU_YEN(-1)/AU_YEN, replacing the SS-rate
  // erosion factor, and the rate itself is now ACTUAL (i_ss+tp_ss+PITAR_DEV+I_G_GAP), not i_ss+tp_ss+I_G_GAP
  // implicit in the deviation form -- see the law below.]
  // ⛔⛔⛔ M6 STAGE 7 STEP G4 (2026-08-29): THE TWO x100 THESE LEGS CARRIED ARE REMOVED. Same
  // refuted inference as [H12]/[H17] (see :382). production's (dln_g - g_g) IS Delta ln_g_level,
  // a plain log difference, because the g it adds is the g it subtracts. ⭐ AND AU_B_G WAS NOT A
  // SINK: it feeds AU_TAU_G_GAP (:2000) -> AU_TR_H_REAL_GAP -> the LIVE c_hat at beta_ct, a path
  // STEP G itself opened. At x100 a 1 % government-consumption growth deviation moved the
  // consumption target by -0.176 in LOG units; at the right scale, -0.00176.
  // ---- T4 (PREREG_T4_FISCAL_DEDRIFT.md, §1.-235): the three balance equations' flow
  // de-drifts read the ONE rate AU_G_QNM (S10's series) — the hardcoded 0.75s subtracted
  // a rate the g* projection never grows at (+1.2e-3/q on B_H's legs, removed ≥99 % by
  // this repair; C1b closes 1.79e-10). ⚠ SCORED HONESTLY: the PARKED fiscal LEVELS
  // (TAU_G +0.078 / TR_H_REAL_GAP +0.58 / W_G_GAP +0.42) are NOT this class — the P2
  // kill fired and the term-by-term attribution names parked BASELINE drivers flowing
  // through this (correctly ported) accounting: AU_Y_GAP +6.7 %, the AU_I_*_GAP complex
  // −0.103, AU_REV_RES_GAP +1.30 (the T4-successor lead; the G24 beta_ct landmine claim
  // transfers THERE). History ≡ 0.75 bit-identically; fiscal.m's history recursion uses
  // the same constants and seam-asserts them against the dbase series.
  [name='AU_B_G']
  // ROW NL5-D2v (R104, "D2 in VOLUMES at launch relative prices"): the two nominal-growth spending legs
  // above [superseded: - au_w_gc*(diff(log(AU_G)) - AU_G_QNM/100) - au_w_gi*(diff(log(AU_IG)) - AU_G_QNM/100)]
  // are replaced by the EXACT volume-share level, launch-zero at au_rs0. AU_G_QNM's spending-leg read is
  // dropped (it is still read below at [S9]/[S10] and by AU_QN_G_L -- Check X S2 stays 0). The NOMINAL
  // relative-price cost of government spending (the G-vs-IG deflator drifting from AU_YER's own deflator)
  // stays a DISCLOSED OMISSION (R104): au_she_gx0 fixes the launch SCALE at the nominal share, but the
  // running term tracks the REAL volume ratio only.
  AU_B_G = - au_she_gx0*((AU_G + AU_IG)/AU_YER/au_rs0 - 1)
           + au_alpha_bG_y*AU_Y_GAP   // ROW AU2.F1 (2026-11-15): au_alpha_bG_y is IMPOSED 0 (fiscal.m): the stabiliser is the exact spending-share leg above; the term stays as a zero loading
           - AU_TAU_G_GAP
           + (au_i_ss + au_tp_ss + AU_PITAR_DEV + AU_I_G_GAP)/100*(au_w_G_ss + AU_W_G_GAP(-1))*AU_YEN(-1)/AU_YEN   // ROW NL5-D1: exact dilution, ACTUAL rate
           - (au_i_ss + au_tp_ss + AU_PITAR_DEV)/100*au_w_G_ss*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)   // ROW NL5-D1: SS path subtracted (deviation form)
           + au_w_c*AU_TAU_GST_GAP
           + au_w_bG_payg*AU_TAU_PAYG_GAP
           + au_w_bG_cit*AU_TAU_CIT_GAP
           + AU_REV_RES_GAP/100
  // ROW SP.M1b (register §1.-939, R294): the net lending the legs above do not cover, on history; zero in simulation
           + res_AU_B_G;

  // [S9] households (au_pac.mod:3251). ⛔⛔⛔ STEP G4: this equation used to carry what STEP F
  // raised as G20's sibling -- "the SECOND G20-class 100x candidate, INSIDE b_H". ⭐ THE SEAM WAS
  // NEVER PRODUCTION'S. (dln_c - g_c) = Delta ln_c_level is FRACTION (au_pac.mod:71), so
  // production's w_c*(yhat_au - (dln_c - g_c)) is fraction minus fraction. The 100x was the
  // AUSPAC's, put here by the inference refuted at :382. G21 is WITHDRAWN, not deferred to M8.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_B_H is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_B_H']
  AU_B_H = au_w_c*(AU_Y_GAP - (AU_DLN_C - AU_G_QNM/100))
         - au_w_ih*(diff(log(AU_IH)) - AU_G_QNM/100)
         + AU_I_H_GAP/100*(-(au_w_F_ss + au_w_G_ss + au_w_N_ss));

  // [S10] firms (au_pac.mod:3245).
  // ⛔ STEP G4: x100 removed, same cause as [S7]/[S9].
  [name='AU_B_F']
  AU_B_F = - au_w_ib*(diff(log(AU_IB)) - AU_G_QNM/100)
           - AU_TAU_F_GAP
           + AU_I_F_GAP/100*au_w_F_ss;

  // [S11] ⛔⛔ A THIRD STRUCTURAL ZERO (au_pac.mod:3254). w_N_ss = 0, so b_N is IDENTICALLY
  // ZERO — and w_N_ss=0 is already an ADJUDICATED zero in production's own Check J ratchet
  // (dynare/aux/zero_loaded_pin.txt:96). What is new is the CONSEQUENCE: b_N, w_N and the
  // financial-sector leg of b_ROW are inert. Ported verbatim, asserted zero in fiscal.m.
  [name='AU_B_N']
  AU_B_N = AU_I_N_GAP/100*au_w_N_ss;

  // [S12]-[S15] SECTOR NET WORTH. w_F/w_H/w_N keep production's 0.98 smoothing law
  // (au_pac.mod:3257/:3275/:3278); w_G (:3264) instead carries the NOMINAL-GROWTH erosion
  // factor exp(-(g_y+pi_ss_au)/100) — production's own documented asymmetry, ported as
  // found rather than harmonised. In deviation form the (1-rho)*w_._ss terms drop out.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_W_F_GAP is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_W_F_GAP']
  AU_W_F_GAP = au_rho_wealth_smooth*AU_W_F_GAP(-1) + AU_B_F;

  [name='AU_W_G_GAP']
  // ROW NL5-D1: the SS-rate erosion factor above [superseded: exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)*AU_W_G_GAP(-1)
  // + AU_B_G] is replaced by the ACTUAL nominal-GDP dilution AU_YEN(-1)/AU_YEN, SS path subtracted (deviation form):
  // w_t = w_ss + W_t, W_t = (w_ss+W_{t-1})*D_t - w_ss*D_ss + B_G_t.
  AU_W_G_GAP = (au_w_G_ss + AU_W_G_GAP(-1))*AU_YEN(-1)/AU_YEN - au_w_G_ss*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100) + AU_B_G
  // ROW SP.M1b (register §1.-939, R294): revaluations and other flows (GFS stock-flow) on history; zero in simulation
               + res_AU_W_G;   // ROW NL5-D1: exact ratio, ACTUAL nominal-GDP dilution, SS path subtracted

  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_W_H_GAP is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_W_H_GAP']
  AU_W_H_GAP = au_rho_wealth_smooth*AU_W_H_GAP(-1) + AU_B_H;

  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_W_N_GAP is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_W_N_GAP']
  AU_W_N_GAP = au_rho_wealth_smooth*AU_W_N_GAP(-1) + AU_B_N;

  // [S16] RESOURCE-FISCAL FLOW (au_pac.mod:2951), pp of GDP. [superseded ROW NL5-D3: REV_RES reads
  // AU_GOS_M/AU_VN_M; au_pcom_norm is a fiscal.m local -- see below.]
  // ⛔⛔ [superseded ROW NL5-D3] THE ONE PLACE A NAME MATCH WOULD HAVE BEEN WRONG. Production's
  // pcom_level has SS = 0 (au_pac.mod:3770) — a de-drifted real price. AUSPAC's AU_PCOM_L is
  // log(pcom) RAW (build_dbase.m:153), a level whose mean is of order +4.5. [This drove the OLD
  // law below; au_pcom_norm no longer exists as a parameter of THIS file -- see fiscal.m.]
  // ROW NL5-D3 (R104 tail, exact resource revenue): CIT is on mining's PROFITS (AU_GOS_M, gross
  // operating surplus) and royalties are AD VALOREM on VALUE ADDED (AU_VN_M), both normalised by
  // nominal GDP (AU_YEN) rather than read off the raw commodity price. chi' = production's own
  // chi_cit_gdp/chi_roy_gdp divided by s_vn0 = VN_M(e7t1)/AU_YEN(e7t1) -- UNIT PRICE PASS-THROUGH,
  // DISCLOSED. au_gosm_y0/au_vnm_y0 are launch constants set so REV_new(e7t1) == REV_old(e7t1)
  // EXACTLY (CONTROL C4). x100 is the FRACTION->PERCENT bridge, visible, the same one the old law
  // and financial.mod's au_s_tot both carry.
  [name='AU_REV_RES_GAP']
  AU_REV_RES_GAP = au_chi_cit_gos*100*(AU_GOS_M/AU_YEN - au_gosm_y0)
                 + au_chi_roy_vn*100*(AU_VN_M(-1)/AU_YEN(-1) - au_vnm_y0);   // ROW NL5-D3: x100 FRACTION->PERCENT, visible

  // [S17] terminal accumulator (au_pac.mod:2953). Reporting in substance; production keeps
  // it un-tagged because the self-lag makes it dynamic, and so does AUSPAC.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_GOV_DEBT_RES is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_GOV_DEBT_RES']
  AU_GOV_DEBT_RES = AU_GOV_DEBT_RES(-1) - AU_REV_RES_GAP;

  // [S18]/[S19] THE RESOURCE-ONLY AUSPACS (au_pac.mod:3267/:3272). P2's linear-superposition
  // pair: they mirror [S12]/[S7] on the resource-driven component alone, so that
  // tr_H_fisc can net commodity windfalls out of tau_G EXACTLY (the closed
  // "windfalls stay non-recycled" ruling). w_G_res replaces the 0.98 smoothing with the
  // same erosion factor as w_G, which is what keeps the superposition exact.
  // ROW NL5-D1: AU_W_G_RES now reads the EXACT AU_YEN dilution via its own new stock leg AU_B_G_RES, mirroring
  // AU_W_G_GAP -- the P2 linear-superposition proof still holds because D_t is the SAME AU_YEN ratio in both twins.
  [name='AU_B_G_RES']
  AU_B_G_RES = AU_REV_RES_GAP/100 - AU_TAU_G_RES + (au_i_ss + au_tp_ss + AU_PITAR_DEV + AU_I_G_GAP)/100*AU_W_G_RES(-1)*AU_YEN(-1)/AU_YEN;

  [name='AU_W_G_RES']
  AU_W_G_RES = AU_W_G_RES(-1)*AU_YEN(-1)/AU_YEN + AU_B_G_RES;   // ROW NL5-D1, R101(a)

  [name='AU_TAU_G_RES']
  AU_TAU_G_RES = (1 - au_rho_stab_1)*AU_TAU_G_RES(-1)
               + au_rho_stab_2*AU_B_G_RES
               + au_rho_stab_1*au_kappa_wG_stab*AU_W_G_RES(-1);

  // [S20] FISCAL TRANSFERS TO HOUSEHOLDS (au_pac.mod:3269). /tau_G_ss is production's
  // log-income elasticity form; the (1-rho_tr) scaling makes the LEVEL converge to unit
  // elasticity. The -tau_G_res(-1) term nets the resource-driven component out exactly.
  // ⭑ In deviation form (tau_G(-1) - tau_G_ss - tau_G_res(-1)) is (AU_TAU_G_GAP(-1) -
  // AU_TAU_G_RES(-1)) — the SS cancels against the subtraction, nothing is dropped.
  // ⛔ THIS IS THE ROW THAT MAKES THE BLOCK LIVE LATER: production routes it into c_hat
  // via beta_ct. AUSPAC's consumption target does not carry that leg yet (§3.2 + re-mint).
  [name='AU_TR_H_FISC']
  AU_TR_H_FISC = au_rho_tr*AU_TR_H_FISC(-1)
               + (1 - au_rho_tr)*au_alpha_tr_tauG
                 *(AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss;

  // [S21] the rest of the world closes the four sector balances (au_pac.mod:3281).
  // ⚠ b_N is identically zero ([S11]), so this is -(b_F + b_G + b_H) in substance. Written
  // with all four terms because production has four; the inertness is asserted, not assumed.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_B_ROW is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_B_ROW']
  AU_B_ROW = -(AU_B_F + AU_B_G + AU_B_H + AU_B_N);

  // [S22] CIT rate gap (au_pac.mod:3371) — the automatic-stabiliser channel, distinct from
  // the commodity-windfall chi_cit_gdp route in [S16]. The ONE shock this system carries.
  // ⭑ alpha_tau is SHARED with tau_GST_gap's live law and needs NO bridge for the same
  // reason (production's yhat_au and AUSPAC's AU_Y_GAP are both FRACTION).
  [name='AU_TAU_CIT_GAP']
  AU_TAU_CIT_GAP = au_rho_tau_CIT*AU_TAU_CIT_GAP(-1)
                 + au_cit_ygap*AU_Y_GAP(-1)
                 + res_fisc_taucit;

  // [S23] SOVEREIGN / COUNTRY RISK PREMIUM (au_pac.mod:3459). w_G is net WORTH, so debt up
  // => (w_G - w_G_ss) < 0 => premium up. Both legs lagged.
  // ⛔ NAMED SO NOBODY RE-HOPES (driver §3.1): this is the AU half of alpha_s_rlong's
  // missing leg and landing it does NOT unblock that leg — i_10y_eh is the closed R-B3
  // ruling. ⭑ Nor is cp_gap wired into AU_I10Y_GAP here: production's i_10y_eh is
  // pv_i + tp + cp_gap and AUSPAC's AU_I10Y_GAP is documented as the analogue of pv_i
  // ALONE, so adding it would be a real fidelity gain AND a LIVE change with IRF
  // consequences (it feeds s_gap and AU_RKB_GAP). Scoped for the principal, not taken
  // silently inside a port step.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_CP_GAP is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_CP_GAP']
  AU_CP_GAP = au_rho_cp*AU_CP_GAP(-1)
            - au_phi_db*AU_W_G_GAP(-1)
            - au_phi_df*AU_B_G(-1);

  // [S24]-[S27] SECTOR NET INTEREST/TRANSFER FLOWS (au_pac.mod:3224-:3233). REPORTING-ONLY
  // in production and in AUSPAC. G13 says port these last and adjudicate rather than
  // assume — adjudicated here: nothing reads them on either side, and they are carried so
  // the sector-account system is complete rather than silently truncated.
  // ⚠ yf_G's only driver is AU_I_G_GAP; yf_N reduces to -AU_TAU_N_GAP because w_N_ss = 0,
  // and AU_TAU_N_GAP is itself identically zero ([S6]) — so AU_YF_N is a THIRD asserted
  // zero. Written in production's form, asserted in fiscal.m.
  // ROW RV15 (RDP review 2026-12-02, comment 41, D15): the percent rate gaps AU_I_*_GAP carry a VISIBLE /100 into these fraction-of-GDP flows, as AU_B_F/H/N
  // already do [superseded: no /100, a 100x unit seam in four reporting-only series]. No dynamic equation reads them (R367), so no response moves.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_YF_F is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_YF_F']
  AU_YF_F = AU_I_F_GAP/100*au_w_F_ss - AU_TAU_F_GAP;

  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_YF_G is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_YF_G']
  AU_YF_G = AU_I_G_GAP/100*au_w_G_ss;

  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_YF_H is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_YF_H']
  AU_YF_H = AU_I_H_GAP/100*(-(au_w_F_ss + au_w_G_ss + au_w_N_ss))
          + AU_TAU_F_GAP + AU_TAU_N_GAP + AU_TAU_G_GAP;

  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_YF_N is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_YF_N']
  AU_YF_N = AU_I_N_GAP/100*au_w_N_ss - AU_TAU_N_GAP;


  // ======================================================================
  // M6 STAGE 7 STEP F — THE HOUSEHOLD INCOME / WEALTH CHAIN (au_pac.mod:3354-:3443).
  //
  // ⛔⛔ LIKE THE SECTOR ACCOUNTS ABOVE, THIS IS STILL A DYNAMIC SINK. Production's one route
  // from this chain into the live model is ph_eq's beta_phy*(wt_H + tr_H + prop_H), and
  // beta_phy is EXACTLY ZERO (§1.-196; dwelling.mod:81 records it). ⇒ nothing in AUSPAC reads
  // these 17 states yet, so this step CANNOT move TOTALGAP either. ⭐ The c_hat RE-MINT is what
  // makes BOTH steps live -- production routes wt_H/tr_H/prop_H/yh_inc_agg/wealth_gap into the
  // consumption target at beta_cl 0.5135, beta_ct 0.2735, beta_cp 0.0937, a_c_w 0.1193.
  //
  // ⭐ UNITS: the STEP E rule, unchanged -- every regressor bridged into PRODUCTION's own class,
  // then production's coefficient VERBATIM.
  // ⛔⛔⛔ SUPERSEDED AT M6 STAGE 7 STEP G3 (2026-08-29). THIS PARAGRAPH WAS WRONG AND IT WAS A
  // LIVE 100x. It read:
  //     "Two seams are new and both are the AU_PCOM_L class:
  //        ln_c_level  -> 100*(log(AU_HH_COR) - AU_HH_OCOR_L)
  //        ln_ih_level -> 100*(log(AU_IH)     - AU_IH_O)
  //      Production's ln_*_level are STATIONARY, SS = 0, 100*log objects; ..."
  // ⭐ THEY ARE NOT THE AU_PCOM_L CLASS. pcom_level really is percent -- production divides it by
  // 100 itself (:3385) -- whereas production's ln_*_level are PLAIN LOGS. See the refutation at
  // :382 below and in [H12]. The x100 is REMOVED from both; the RIGHT half of the paragraph, that
  // AUSPAC must de-trend against the block's OWN O-target rather than read a raw $bn level,
  // STANDS and is what those two expressions still do. AUSPAC's AU_HH_COR and
  // AU_IH are RAW TRENDING $bn levels. Reading them directly would inject both a large constant
  // AND AN I(1) TREND INTO A GAP -- which production's own wealth_gap comment forbids in terms
  // ("the true ln_K_dw is I(1)/trending and must not enter a gap"). ⭐ The stationary counterpart
  // is the EC gap against the block's OWN O-target, a MODEL object rather than a normalisation
  // constant, which is why it is preferred to the au_pcom_norm device used for AU_PCOM_L.

  // [H1] DEPOSIT RATE (au_pac.mod:3443). DEVIATION FORM: production's SS is
  // i_dep_ss = omega_dep*i_ss + (1-omega_dep)*(i_ss+tp_ss) + spread_dep, so the constant legs
  // cancel exactly and only the two rate GAPS survive.
  // ⛔ PARTIAL, and unlike BLR/DSR below the degradation is REAL: (1-omega_dep) = 0.30 is a
  // GENUINELY non-zero loading on i_10y, which AUSPAC approximates by AU_I10Y_GAP. Contrast
  // i_lh, whose i_10y coefficient is EXACTLY zero (omega_lh = 1) -- see [H3].
  [name='AU_I_DEP_GAP']
  AU_I_DEP_GAP = au_rho_idep*AU_I_DEP_GAP(-1)
               + (1 - au_rho_idep)*(au_omega_dep*(AU_I_AU - au_i_ss - AU_PITAR_EFF)   // ROW N3.1/N3.4
                                  + (1 - au_omega_dep)*AU_I10Y_GAP)
               + res_AU_I_DEP;

  // [H2] deposit income gap (au_pac.mod:3368). Its (i_dep - anchor) bracket IS [H1] exactly.
  [name='AU_DEP_INC_GAP']
  AU_DEP_INC_GAP = au_rho_dep_inc*AU_DEP_INC_GAP(-1)
                 + (1 - au_rho_dep_inc)*au_dep2y_ss*AU_I_DEP_GAP
                 + res_AU_DEP_INC;

  // [H3] BANK LENDING RATE gap (au_pac.mod:3411). The bracket (i_lh - (i_ss + (1-omega_lh)*tp_ss
  // + spread_lh)) is i_lh MINUS ITS OWN STEADY STATE, and au_lh_anchor is that SS -- DERIVED by
  // dwelling.m from production's own expression, never typed.
  // ⭐ PORT, NOT PARTIAL, AND THE RULE IS WORTH STATING: PARTIAL propagates to a reader ONLY when
  // the upstream difference is NON-ZERO. AU_I_LH is adjudicated PARTIAL because production's
  // (1-omega_lh)*i_10y leg is dropped -- but omega_lh = 1 EXACTLY, so the dropped leg is worth
  // ZERO and AU_I_LH IS production's i_lh numerically. Its readers are therefore undegraded.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_BLR_HAT is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_BLR_HAT']
  AU_BLR_HAT = au_rho_blr*AU_BLR_HAT(-1)
             + (1 - au_rho_blr)*(AU_I_LH - au_lh_anchor - AU_PITAR_EFF)   // ROW N3.1/N3.4: au_omega_lh == 1 (asserted live, financial.m), so one-for-one
             + res_AU_BLR;

  // [H4] macroprudential INTENSITY (au_pac.mod:3414) -- reads the house-price gap directly.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_MAPI_HAT is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_MAPI_HAT']
  AU_MAPI_HAT = au_rho_mapi*AU_MAPI_HAT(-1) + (1 - au_rho_mapi)*AU_PH_GAP + res_AU_MAPI;

  // [H5] macroprudential USAGE (au_pac.mod:3417) -- reads dwelling-investment growth.
  // ⛔⛔ STEP G4: THIS COMMENT WAS WRONG AND IS CORRECTED. It said "x100: production's
  // (dln_ih - g_ih) is PERCENT, AUSPAC's log-diff is FRACTION". (dln_ih - g_ih) is
  // Delta ln_ih_level -- FRACTION -- so no bridge is needed. See :382.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_MAPU_HAT is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_MAPU_HAT']
  AU_MAPU_HAT = au_rho_mapu*AU_MAPU_HAT(-1)
              + (1 - au_rho_mapu)*(diff(log(AU_IH)) - au_g_ih/100)   // STEP G4: x100 removed
              + res_AU_MAPU;

  // [H6] the disposable-income trend gap (au_pac.mod:3421): a DRIFTLESS RANDOM WALK on its own
  // shock, SS = 0, so its history is 0 throughout. The AU_USTP_GAP idiom.
  // ⚠ R367 (register §1.-1059): REPORTING-ONLY -- AU_DY_BAR_GAP is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).
  [name='AU_DY_BAR_GAP']
  AU_DY_BAR_GAP = AU_DY_BAR_GAP(-1) + res_AU_DY_BAR;

  // [H7] HOUSING TURNOVER (au_pac.mod:3354). ⭑ a_to_stamp = 1.50 is a CLOSED register item --
  // ported, not re-litigated. ⛔ The /100 on the rate leg is PRODUCTION'S OWN.
  [name='AU_TO_GAP']
  AU_TO_GAP = au_rho_to*AU_TO_GAP(-1)
            + au_a_to_ph*AU_DLN_PH(-1)
            - au_a_to_stamp*AU_TAU_STAMP_GAP(-1)
            - au_a_to_r*(AU_I_GAP(-1)/100)
            + res_AU_TO;

  // [H8] household DEBT-TO-INCOME gap (au_pac.mod:3357).
  [name='AU_D2Y_GAP']
  AU_D2Y_GAP = au_rho_d2y*AU_D2Y_GAP(-1) + au_a_d2y_to*AU_TO_GAP(-1) + res_AU_D2Y;

  // [H9] WAGE+TRANSFER real-income gap (au_pac.mod:3375).
  // ROW IG7a (register 1.-568): the INCOME FLOW replaces production's AR proxy (rho_wtH on the lagged output gap). Real household labour income is
  // COE at consumption prices against trend employment + trend productivity (AU_WB_L, consumption.mod, launch-centred), after
  // payroll-type tax (the PAYG leg, kept at production's weight). A departure from production, disclosed in the coverage map.
  [name='AU_WT_H_REAL_GAP']
  AU_WT_H_REAL_GAP = AU_WB_L
                   + au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)
                   + res_AU_WT_H;

  // [H10] TRANSFER real-income gap (au_pac.mod:3380) -- ⭐ THE ROW THAT CONSUMES STEP E. Its
  // tau_G leg is what makes fiscal consolidation reach household income, and it reads
  // AU_TAU_G_GAP / AU_TAU_G_RES, both ported at STEP E. In deviation form production's
  // (tau_G(-1) - tau_G_ss - tau_G_res(-1)) is exactly (AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1)).
  [name='AU_TR_H_REAL_GAP']
  AU_TR_H_REAL_GAP = au_rho_tr*AU_TR_H_REAL_GAP(-1)
                   + au_alpha_tr_u*AU_U_GAP(-1)/100    // ⭐ ROW 11.23: the /100 WAS MISSING -- the leg ran 100x production (eps_i transfers +8.77 % vs +0.05 %)
                   + au_alpha_tr_payg*AU_TAU_PAYG_GAP(-1)
                   + (1 - au_rho_tr)*au_alpha_tr_tauG
                     *(AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss
                   + res_AU_TR_H;

  // [H11] PROPERTY income gap (au_pac.mod:3385). ⛔ TWO bridges on the commodity leg and both
  // are visible: production's own /100, and the x100 + au_pcom_norm that [S16] establishes for
  // AU_PCOM_L (raw log(pcom) against a production object whose SS is 0).
  // ROW IG7c2 (register 1.-575): the INCOME FLOW replaces production's AR proxy. Household property income is the distributed share of operating
  // surplus (identities AU_PROPN, the ABS series on history), at consumption prices, against trend employment + trend productivity,
  // re-centred at launch. The proxy's house-price and interest legs go: imputed rent is AU_VN_DW and deposit interest is the host's
  // own AU_DEP_INC_GAP leg. A departure from production, disclosed in the coverage map.
  [name='AU_PROP_H_REAL_GAP']
  AU_PROP_H_REAL_GAP = log(AU_PROP_HR) - AU_NSTAR_L - AU_EFF_L - AU_LSUP_L + AU_NSUP_L - au_prop_launch
                     + res_AU_PROP_H;

  // [H12] the SAVING gap (au_pac.mod:3399). ⭐ ln_c_level is production's STATIONARY consumption
  // level; AUSPAC's counterpart is log(AU_HH_COR) de-trended by its OWN O-target AU_HH_OCOR_L.
  // IDENTITY, no residual.
  // ⛔⛔⛔ M6 STAGE 7 STEP G3 (2026-08-29): THE `x100 for the percent class` THIS LINE USED TO
  // CARRY WAS A 100x ERROR, AND IT WAS LIVE. It came from the inference at :382 that
  // "production's ln_*_level is 100*log", which production REFUTES in its own declaration
  // comment (au_pac.mod:71): "dln_c // ... de-drifted Delta ln_c_level plus the %/q drift g_y;
  // live uses take (dln_c - g_c) ...". The g CANCELS -- (dln_c - g_c) = Delta ln_c_level, a plain
  // log difference -- so only the DRIFT CONSTANT is %/q and ln_c_level is FRACTION. AUSPAC's
  // /100 on au_g_c is a fact about AUSPAC's own g constant, not about production's level.
  // ⭐ IT COST THREE TIER-1 WALLS. STEP G routed this into the consumption target through
  // fwstock_gap (0.95 carry) and wealth_gap (a_c_w = 0.1193); at x100 the loop drove the host's
  // EFFECTIVE EC speed to b0_c x 7.16 = 1.436/quarter and every IRF peak in the battery moved to
  // Q19x. At the right scale the loop is worth 0.0616 and the speed is 0.213. Arithmetic in
  // research/dd_twin_m6_2026-08-29/PREREG_M6_S7G_CHAT_LIVE_TARGET.md §A3.
  // ⚠ THE AU_PCOM_L x100 BRIDGES ARE A DIFFERENT CASE AND STAY: pcom_level IS percent, and
  // production divides it by 100 itself (au_pac.mod:3385).
  [name='AU_S_H_GAP']
  AU_S_H_GAP = au_w_sav_l*AU_WT_H_REAL_GAP
             + au_w_sav_t*AU_TR_H_REAL_GAP
             + au_w_sav_p*AU_PROP_H_REAL_GAP
             + (au_w_sav_l + au_w_sav_t + au_w_sav_p)*au_dis_tax*AU_TAU_PAYG_GAP   // ROW AU2.A5 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): the income-tax payable leg that AU_YH_DIS_REP carries (row TX1's au_dis_tax); without it a tax rise RAISED household financial wealth (model +0.18 per unit of the tax gap, accounting -0.16)
             - au_c_share_sav*(log(AU_HH_COR) - AU_HH_OCOR_L);

  // [H13] AGGREGATE household income (au_pac.mod:3406) -- transfers enter NET of the fiscal
  // component (production's Ricardian netting). IDENTITY.
  // ROW NL4-E1: the EXACT log of the share-weighted levels sum; production's weighted average
  // is its first-order form. A common move passes 1:1 in both.
  [name='AU_YH_INC_AGG']
  AU_YH_INC_AGG = log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)
                     + au_w_sav_t*exp(AU_TR_H_REAL_GAP - AU_TR_H_FISC)
                     + au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/(au_w_sav_l + au_w_sav_t + au_w_sav_p));

  // [H14] the DISPOSABLE-income reporting bridge (au_pac.mod:3408) -- puts the fiscal transfer
  // component back in. REPORTING-ONLY on both sides. IDENTITY.
  // ⚠ R367 (register §1.-1059): [superseded by rows CT and NW] AU_YH_DIS_REP is read by the consumption target (AU_YH_RATIO, row CT, R404) and by the wealth law (row NW).
  [name='AU_YH_DIS_REP']
  AU_YH_DIS_REP = log(exp(AU_YH_INC_AGG) + au_w_sav_t*(exp(AU_TR_H_REAL_GAP) - exp(AU_TR_H_REAL_GAP - AU_TR_H_FISC))
                      /(au_w_sav_l + au_w_sav_t + au_w_sav_p))
                + au_dis_tax*AU_TAU_PAYG_GAP;   // ROW TX1: the payable leg at au_dis_tax = -0.396785 (was - AU_TAU_PAYG_GAP); the after-tax labour leg (au_alpha_wth_payg) and this leg together carry sf_k = -0.70

  // [H15] DEBT-SERVICE RATIO gap (au_pac.mod:3362). Same (i_lh - anchor) bracket as [H3], and
  // PORT on the same ground.
  [name='AU_DSR_GAP']
  AU_DSR_GAP = au_rho_dsr*AU_DSR_GAP(-1)
             + (1 - au_rho_dsr)*au_d2y_ss*(AU_I_LH - au_lh_anchor - AU_PITAR_EFF)   // ROW N3.1/N3.4
             + au_kappa_dsr_d2y*AU_D2Y_GAP
             + res_AU_DSR;

  // [H16] FINANCIAL WEALTH, a STOCK-FLOW accumulation (au_pac.mod:3388). (1-theta_fw) is the
  // accumulation carry and s_fw the structural flow-to-stock rate; alpha_fw_y/alpha_fw_i are
  // production's DISCLOSED revaluation proxies (it has no equity-price object either).
  [name='AU_FWSTOCK_GAP']
  AU_FWSTOCK_GAP = (1 - au_theta_fw)*AU_FWSTOCK_GAP(-1)
                 + au_s_fw*AU_S_H_GAP(-1)
                 + au_alpha_fw_y*AU_Y_GAP(-1)
                 + au_alpha_fw_i*(AU_I_GAP(-1)/100)
                 + au_fw_ve*(AU_I_COE_GAP - AU_I_COE_GAP(-1)) + au_fw_vb*(AU_I10Y_GAP - AU_I10Y_GAP(-1))   // ROW FWV: ECB-MC revaluation on yield changes, both in %/q over levels in %/q
                 + res_AU_FW;

  // [H17] ⭐ COMPOSITE WEALTH (au_pac.mod:3392) -- the deepest row of the chain, wave 4.
  // ⛔⛔ IT IS A STAGE-7 ROW, NOT STAGE 6, AND THAT IS A CORRECTION TO THE STANDING WORKFLOW.
  // M6_STAGES_6_TO_8.md §3.3 lists nfa_gdp as its blocker; kappa_nfa = 0 EXACTLY and is a CLOSED
  // register item, so the nfa_gdp leg is worth nothing and the row was never STAGE 6's.
  // ⛔ The zero-weighted nfa_gdp leg is DROPPED rather than written out -- trap 11's condition
  // FAILS here because nfa_gdp does not exist in AUSPAC and is STAGE 6's own object. That is
  // the i_lh treatment, and it is why this row is PARTIAL rather than PORT.
  // ⭐ ln_ih_level is the housing QUANTITY leg (production's XM-P4). Same de-trending as [H12],
  // and the SAME 100x correction at STEP G3 -- see [H12]'s note for the refutation. ⭐ The weights
  // are their own confirmation: production loads kappa_ph = 1 on ph_gap, which its own dln_ph
  // comment calls "fraction-class", against kappa_ihq = 0.1 here. At 100*log the QUANTITY leg
  // would outweigh the PRICE leg 10:1 inside a composite wealth gap whose price leg carries the
  // unit weight; at plain log it is 1:10, which is what a wealth gap dominated by revaluation
  // looks like.
  [name='AU_WEALTH_GAP']
  AU_WEALTH_GAP = au_rho_wlth*AU_WEALTH_GAP(-1)
                + (1 - au_rho_wlth)*(au_kappa_ph*AU_PH_GAP(-1)
                                   + au_kappa_ihq*(log(AU_IH(-1)) - AU_IH_O(-1))
                                   - au_kappa_nwy*AU_YH_DIS_REP(-1)   // ROW NW: gross housing wealth as a ratio to disposable income (ECB-BASE eq 59, homogeneous eq 5)
                                   - au_kappa_debt*AU_D2Y_GAP(-1)
                                   + au_kappa_fw*AU_FWSTOCK_GAP(-1))
  // ROW SP.M1a (register §1.-935): the residual that carries the household net-worth data gap on history; zero in simulation
                + res_AU_WEALTH;

  // ==================================================================================
  // [B1] ⭐ M6 STAGE 8 DEEP PUSH, TRANCHE B1 — FOUR INERT PORTS. Nothing live reads any [superseded] NL7-F2 2026-09-27: AU_NMK_RESID is now read by AU_QN_NMK_L; the other three remain unread.
  // of these four yet, which is exactly why they can share ONE falsifiable prediction:
  // 0 of 136 parity legs move while mod_sha1 and the counts line both change (trap 25).
  // Scoped with the FIXED coverage inventory — the old one called all four `CYCLE`.
  // ==================================================================================

  // [B1a] au_pac.mod:2476  ln_pot_trend = ln_pot_trend(-1) + g_y.
  // The deterministic potential-output trend. FRACTION class: production's g_y is %/q and
  // this file's own idiom divides it (au_g_g/100 at [AU_FISC_ECM], AU_QN_G_L, AU_B_G), so
  // /100 is AUSPAC's bridge and it is visible here.
  // ⚠ DISCLOSED: its ONLY production reader is ln_QN_nmk (:2482), which re-adds a trend to a
  // de-drifted cycle — and in AUSPAC's RAW-LEVELS world that composite is
  // AU_YSTAR_L(-1) + au_g_y/100 directly, so this object may never acquire a reader. Inertness
  // is not a reason to refuse a port (§8); it IS a reason to say so in the file.
  [name='AU_POT_TREND']
  AU_POT_TREND = AU_POT_TREND(-1) + au_g_y/100;

  // [B1b] au_pac.mod:2479  ln_nmk_resid = ln_nmk_resid(-1) + nmk_trend + eps_y_nmk.
  // The non-market (care-economy) VA residual level. NO UNIT CHOICE IS MADE HERE: the class is
  // INHERITED from AU_NMK_TREND, which is production's nmk_trend ported exactly at
  // au_rho_nt = rho_nt = 0.95, so no bridge appears and none is needed.
  [name='AU_NMK_RESID']
  AU_NMK_RESID = AU_NMK_RESID(-1) + AU_NMK_TREND + res_AU_NMK_RESID;

  // [B1c] au_pac.mod:2643  dln_G_rep = (dln_g - g_g) + g_g.
  // Production's report-only realised government growth. The two g_g legs CANCEL IDENTICALLY,
  // so the equation IS dln_g, and dln_g is PERCENT — hence the x100 on AUSPAC's
  // fraction-class diff(log(AU_G)). Exactly the AU_DLN_IB_L1/AU_DLN_IH_L1 treatment, whose pin
  // row carries the algebra: dln_g = 100*(dlog G - g_g/100) + g_g = 100*dlog G identically.
  [name='AU_DLN_G_REP']
  AU_DLN_G_REP = 100*diff(log(AU_G));

  // [B1d] au_pac.mod:2645  g_dem_gap = g_dem_gap(-1) + (dln_g - g_g).
  // The stationary cumulated government-demand gap (SS = 0). PERCENT, production's own class.
  // ⛔⛔ THIS IS A NEW OBJECT AND IT DELIBERATELY DOES NOT REPOINT THE FROZEN AU_G_GAP.
  // That 100x is a settled question BETWEEN TWO PRODUCTION OBJECTS — b_g_gap is FRACTION and
  // g_dem_gap is PERCENT, and the h-ratio test read 3.46 against 0.747 — so no choice of scale
  // for AU_G_GAP is faithful to both. Building g_dem_gap in its OWN class leaves that
  // adjudication where it is and gives the eventual repoint a correctly-scaled object to use.
  // fiscal.m's CONTROL B1-C2 asserts AU_G_GAP is still absent from this file.
  [name='AU_G_DEM_GAP']
  AU_G_DEM_GAP = AU_G_DEM_GAP(-1) + 100*(diff(log(AU_G)) - au_g_g/100);

  // ==================================================================================
  // [D] ⭐⭐⭐ M6 STAGE 8 ITEM D — THE NON-MARKET (nmk) VA CHAIN.
  // au_pac.mod :2493 (ln_QN_nmk), :3189 (yhat_nmk_dem), :2497 (ln_Q_nmk), :2499
  // (dln_Q_nmk) and :3124 (sup_rec_E), plus the eps_nmk carrier [D0].
  //
  // ⛔ THE CHAIN IS HERE AND NOT IN supply.mod, AND IT IS BUILD ORDER, NOT PREFERENCE.
  // [D1] reads AU_K_G_L, AU_NMK_RESID and AU_POT_TREND's algebra, all constructed in
  // fiscal.m, and AU_K_G_L descends from AU_IG which is THIS block's own behavioural
  // equation ([F2]). fiscal is run_pilot.m's LAST block (step 7f) and supply is step 4c,
  // so the chain can read supply's objects and supply can never read these.
  //
  // ⛔⛔ [superseded 2026-09-26, ROW NL2-A3] "AU_Q_NMK_DEM_L's DROPPED LEG STAYS DROPPED, AND
  // IT IS A DEFERRAL, NOT AN IMPOSSIBILITY" -- the whole paragraph described the retired
  // fused-accumulator's dropped `- theta_dem_nmk*yhat_nmk_dem(-1)` term. AU_Q_NMK_DEM_L is now
  // the EXACT LEVEL au_w_qn_nmk*log(S) (supply.mod), a level with no increment to carry an ECM
  // term at all -- moving AU_NMK_RESID into build_dbase.m would restore nothing.
  // A non-zero theta_dem_nmk would need a partial-adjustment respecification of AU_Q_NMK_L
  // (this block's [D3]), which fiscal.m's CONTROL C-D4 message now says explicitly.
  //
  // ⛔ UNITS: FRACTION throughout, AUSPAC's convention, with every g_* bridged by a
  // visible /100 and AU_YHAT_US (PERCENT) bridged where it is read. Production's whole
  // nmk family is PERCENT; AUSPAC's counterpart is production's / 100, and AU_Q_NMK_DEM_L
  // is now a raw $bn level times au_w_qn_nmk (supply.mod), not a growth-form deviation.
  // ⭑ NONE OF THE SIX IS READ BY ANYTHING LIVE. [superseded] NL7-F2 2026-09-27: AU_QN_NMK_L, AU_YHAT_NMK_DEM and AU_Q_NMK_L are now read (each other, and AU_Q_NMK); AU_EPS_NMK and AU_DLN_Q_NMK remain unread. That is the tranche's whole prediction.

  // [D0] ⭐⭐⭐ production's eps_nmk, AND IT NEEDS NO NEW RESIDUAL.
  // eps_nmk drives THREE of production's equations — yhat_nmk_gap (:2285) at 1,
  // yhat_nmk_dem (:3189) at w_qn_nmk and sup_rec_E (:3124) at phi_sup_rec*w_qn_nmk — and
  // AUSPAC's dd/PF container enforces ONE residual per equation. The obvious answer is a
  // carrier variable (the AU_EPS_Q pattern, supply.mod:976). It is not needed, and the
  // reason is mining.mod:415-434's, one level up: AU_YHAT_NMK_GAP (supply.mod:887) is
  // production's :2285 ported WHOLE, so inverting it recovers the shock EXACTLY —
  //   AU_EPS_NMK == res_AU_YHAT_NMK_GAP   at every date, identically.
  // ⭑ MEASURED on dbase_updated.mat BEFORE this equation was written: max |residual| =
  // 2.1684e-18. fiscal.m's CONTROL C-D1 re-measures it and carries the power test — every
  // single-parameter perturbation of the three coefficients is >= 1e15 x larger.
  // ⭐ Reading the inversion is STRICTLY BETTER than a carrier: supply.mod is not touched,
  // no live equation is edited, no second residual is created, and nothing can drift by hand.
  // ⛔ THE DEBT THIS CREATES IS GUARDED: CONTROL C-D1 asserts the identity to 1e-12, so if
  // AU_YHAT_NMK_GAP ever gains a driver this stops being production's eps_nmk and the
  // control fires instead of the error propagating.
  [name='AU_EPS_NMK']
  AU_EPS_NMK = AU_YHAT_NMK_GAP - au_rho_nmk*AU_YHAT_NMK_GAP(-1)
             - au_beta_nmk_xed*AU_YHAT_US/100 - au_beta_nmk_c*AU_YHAT_NM_DEM(-1);

  // [D1] au_pac.mod:2493  NON-MARKET POTENTIAL LEVEL
  //   ln_QN_nmk = kappa_qk_g*ln_K_g(-1) + ln_nmk_resid
  //             + (1-kappa_qk_g)*(ln_pot_trend + ln_QN_cyc(-1)) + kappa_qk_g*g_y.
  // ⭑ THE COMPOSITE COLLAPSES, EXACTLY. ln_pot_trend(t) = ln_pot_trend(t-1) + g_y and
  // ln_QN_cyc(t) = ln_QN_cyc(t-1) + (dln_y_star - g_y) (:2371), so their sum is the RAW
  // potential level and ln_pot_trend(t) + ln_QN_cyc(t-1) == ln_QN(t-1) + g_y identically.
  // AUSPAC works in raw levels, so that composite IS AU_YSTAR_L(-1) + au_g_y/100 and
  // AU_POT_TREND is not needed here — which is what [B1a]'s own comment predicted.
  // ⛔⛔ THIS ROW IS `SUBST`, NOT `PORT`, AND THE ALGEBRA ABOVE IS NOT WHY. The algebra is
  // exact; the OBJECT substituted into it is not production's. AU_YSTAR_L is AUSPAC's CES
  // potential and the pin already adjudicates it SUBST for ln_QN_cyc, so this row INHERITS
  // that verdict. An argued SUBST beats an unargued PORT (default 3.2).
  // ⭐ AU_K_G_L HAD ZERO READERS UNTIL THIS LINE. fiscal.m's CONTROL C-D2 is the structural
  // proof of that, measured before the edit: three comment-stripped occurrences, all of them
  // its own declaration, tag and law.
  [name='AU_QN_NMK_L']
  AU_QN_NMK_L = au_kappa_qk_g*AU_K_G_L(-1) + AU_NMK_RESID
              + (1 - au_kappa_qk_g)*(AU_YSTAR_L(-1) + au_g_y/100)
              + au_kappa_qk_g*au_g_y/100;

  // [D2] au_pac.mod:3189  REALIZED NON-MARKET GAP
  //   yhat_nmk_dem = ln_Q_nmk_dem - w_qn_nmk*ln_QN_nmk + w_qn_nmk*eps_nmk.
  // ⭑ au_yhat_nmkdem_const IS A DECLARED NORMALISATION, NOT A PORTED VALUE, and it is the
  // au_yhat_nmdem_const idiom of supply.mod:880 applied to the non-market sibling: AUSPAC's
  // ROW NL2-A3: AU_QN_NMK_L is a RAW log level (AU_YSTAR_L carries au_ces_gamma_l) and
  // AU_Q_NMK_DEM_L is now ALSO a raw log level (= au_w_qn_nmk*log(S)), so the difference of the
  // two carries log(Q_NMK/S) rather than a growth-form offset production does not have.
  // fiscal.m sets the constant by zero-meaning the gap on history. That is production's SS = 0,
  // arrived at by normalisation rather than by construction, and it is DISCLOSED rather than
  // absorbed.
  [name='AU_YHAT_NMK_DEM']
  AU_YHAT_NMK_DEM = au_yhat_nmkdem_const + AU_Q_NMK_DEM_L
                  - au_w_qn_nmk*AU_QN_NMK_L;   // ROW IG6 (register 1.-555): production's + w_qn_nmk*eps_nmk is GONE -- under P-4 non-market GVA is set by G and IG;
                  // the shock is a non-market EFFICIENCY shock now (AU_NMKS in supply.mod, read by the non-market employment leaf). DEPARTURE.

  // [D3] au_pac.mod:2497  ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem/w_qn_nmk.
  // Realised non-market VA level = its potential plus the gap, re-scaled out of the
  // VA-weighted gap into own-sector units. Production's division, verbatim.
  [name='AU_Q_NMK_L']
  AU_Q_NMK_L = AU_QN_NMK_L + AU_YHAT_NMK_DEM/au_w_qn_nmk;

  // [D4] au_pac.mod:2499  dln_Q_nmk = ln_Q_nmk - ln_Q_nmk(-1).
  // ⚠ Written as an explicit lag difference rather than diff(...) so it creates no auxiliary
  // variable, the mining [B1e] idiom. ⛔ Production's ONLY reader of this object is ln_N_nmk
  // (:2501), which is HELD BACK: it reads dln_lambdaN, a SUBST, and it is the one
  // IRF-moving row of the chain because it feeds ln_n_level at share_n_nmk. Inertness is
  // not a reason to refuse the port (§8); it IS a reason to say so here.
  [name='AU_DLN_Q_NMK']
  AU_DLN_Q_NMK = AU_Q_NMK_L - AU_Q_NMK_L(-1);

  // [D5] ⛔⛔⛔ au_pac.mod:3124 sup_rec_E — BUILT, MEASURED, AND REVERTED. NOT a refusal on
  // impossibility: the equation ported cleanly and every other check passed. It broke a WALL,
  // and the wall is what took the judgement out of my hands (default 3.6).
  //   AU_SUP_REC_E = au_phi_sup_rec*(au_w_qn_nm*AU_EPS_Q + au_w_qn_nmk*AU_EPS_NMK);
  // Battery NBT1: PILOT GATE ALL PASS, 0 of 136 legs moved, every ratchet at pin — and
  // pf_phase2_probe.m:259's LIVE SEED assertion, WHICH PASSED AT 1.012e-14 THE RUN BEFORE,
  // failed at CORRECTNESS relres = 2.600e-03 on AU_SUP_REC_E @Q187 against a wall of 1e-10.
  // The probe then stopped, taking LEG B, the terminal-condition table and LEG C with it —
  // 170 lines of evidence a later session needs.
  //
  // ⭐⭐⭐ THE CAUSE IS A MEASUREMENT ARTEFACT, AND IT IS THE MIRROR IMAGE OF THE ONE §1.-95
  // FIXED. pf_resid_auspac.m:19-21 scales each equation's residual by "the largest absolute
  // value, over t-1/t/t+1, of the endogenous variables that actually appear in it", and guards
  // the degenerate case with S(S == 0 | ~isfinite(S)) = 1. ⛔ THAT GUARD CATCHES ONLY
  // **EXACTLY** ZERO. This equation's three variables are all NEAR zero and none is exactly
  // zero, so the denominator sits around 1e-7 while the numerator sits at the solver's ordinary
  // absolute floor (1.746e-10 — the same order the probe reports as `ok = true` for the whole
  // system in the very same line). ⇒ THE SOLVE IS AS ACCURATE AS IT ALWAYS WAS; the RATIO is
  // not. §1.-95 replaced an ABSOLUTE wall because an absolute wall is meaningless on a
  // HUGE-scale equation. A RELATIVE wall is meaningless on a NEAR-ZERO-scale one, and this is
  // AUSPAC's first equation small enough to show it.
  //
  // ⚖ WHY REVERTED RATHER THAN DISCLOSED. Default 3.4 (disclose and keep) governs a RATCHET on
  // a port step; 3.6 governs a WALL, and the driver's own test settles which this is — "does a
  // script compute a pass/fail flag from it?" pf_phase2_probe.m:259 is an assert.
  // ⛔ A wall exists precisely so that "it failed for a benign reason" is not the porter's call.
  // The row is worth ONE coverage point and both its inputs are identically zero on history, so
  // nothing was bought with it; the probe's three lost legs are a real cost.
  // ⭑ WHAT WOULD LET IT LAND, for whoever owns STAGE 8d: widen pf_resid_auspac.m's degenerate
  // guard from S == 0 to a scale FLOOR, so an equation whose own variables sit at the solver's
  // noise level is judged ABSOLUTELY rather than relatively. That is a change to the PROBE, it
  // must be argued on its own evidence, and it must not be smuggled in under a port.
  // ⚠ AU_EPS_NMK [D0] STAYS, and that was CHECKED not assumed: it is read by [D2], [superseded] NL7-F2 2026-09-27, ROW IG6: [D2]'s + w_qn_nmk*eps_nmk leg was REMOVED (register 1.-555); AU_EPS_NMK now has NO reader in the joint model. and its own
  // equation carries AU_YHAT_US, which is PERCENT-class and O(1), so its scale is nowhere near
  // this wall. So are AU_QN_NMK_L, AU_YHAT_NMK_DEM and AU_Q_NMK_L (all O(5)) and AU_DLN_Q_NMK
  // (which carries AU_Q_NMK_L). AU_SUP_REC_E was the only new equation ALL of whose variables
  // sit at the noise floor, and it is the only one that tripped.

end;

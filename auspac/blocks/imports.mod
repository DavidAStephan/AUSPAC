// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC imports — PRODUCTION'S GROWTH-FORM ECM, term for term (rule P64 under RE-ORDER
// RULE R3; register §1.-146/-153). Built at §1.-74 as a kind=dd PAC host (scale driver and
// elasticity rebuilt at §1.-78); re-specified here.
//
// ⭑⭑⭑ WHY THIS BLOCK IS NOT A PAC HOST ANY MORE (the P58 wages class, R3 §5 amendment).
// Production's non-energy import equation (au_pac.mod:3016) is NOT a PAC block. It is a
// growth-form ECM with NO forward expectation and NO growth-neutrality term:
//   dln_m_ne = b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + iad + eps_m_ne
//   m_ne_gap = ln_m_ne_eq - ln_m_ne_level                                  (:3011)
//   ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_pne*((p_M_ne_level - pQ_level_nm)/100)
//              + chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm)                       (:3007)
// with dln_m = w_m_ne*dln_m_ne + w_m_e*dln_m_e + g_m folding the 5% energy sub-block
// (one AUSPAC series — the energy counterpart's b0_m_e/b1_m_e are NOT carried, disclosed).
// Under the §1.-136 FULL FIDELITY ruling the architecture kept is production's own.
//
// THE MAP, ported values READ from model_object.json by imports.m (never typed):
//   b0_m_ne 0.0480 -> au_ecm_pac_m (name kept: harness reads it)  1:1 on the log gap
//   b1_m_ne 0.0804 -> au_m_pac_L1  on (dlog M(-1) - g_m/100)      1:1
//   g_m     0.75   -> au_g_m       drift, %/q -> /100
//   iad            -> (diff(AU_IAD_L) - AU_G_IAD): the import-content-weighted absorption
//                     growth DEVIATION. AU_IAD_L is AUSPAC's port of ln_d_iad_ne
//                     (§1.-78); the de-drift rate is the varexo AU_G_IAD since S2 (its
//                     history = SUM_i w_iad_i*g_i/100, DERIVED and asserted by imports.m;
//                     the projection carries g_y*). Both sides FRACTION, no bridge.
//   ⚠ TIMING is production's (:3007): AU_IAD_L contemporaneous in the target (the old
//     AUSPAC target lagged it), AU_Y_GAP enters at (-1), the price leg contemporaneous.
//
// ⚠ THE LONG-RUN IMPORT ELASTICITY IS 1 — IMPOSED THEORY TARGET, principal ruling
// 2026-08-20 (register §5, do not re-litigate). Production's own beta_m_ne = 1.00 on the
// SAME OBJECT (the import-content-weighted index — which is what §1.-78 changed).
// imports.m still estimates it FREELY first and reports the number beside the imposed 1.
//
// THE INDEX AND ITS WEIGHTS ARE UNCHANGED FROM §1.-78: import-content-weighted expenditure
// shares summing to exactly 1 (CHECK B), production's own construction reproduced bit for
// bit from the ported primitives (CHECK A, in imports.m), guarded live by pilot_gate
// WALL 10 (the identity's residual inverts to machine zero on history).

var
AU_M
AU_M_O
AU_M_tmp
AU_IAD_L
AU_IAD_E_L   // ROW MI6: the ENERGY absorption index, an EQUATION here from 2026-09-22 (was a varexo held at launch)
// ⭐ ROW 3.5m: production's two RELATIVE IMPORT PRICES as named states (dyn_ols reads param*VARIABLE only).
AU_RPM_NE_GAP
AU_RPM_E_GAP
// ⭑⭑⭑ LADDER ROW 2.1 / PHASE C STEP 2 (2026-09-03): production's COMPOSITE import deflator,
// au_pac.mod:3056  pi_m = w_m_ne*pi_m_ne + w_m_e*pi_m_e. This block is its home because
// prices.mod includes belief_core_eqns.inc, which already carries the companion's AR stand-in
// under [name='AU_PI_M'] (§1.-265(2b)); AU_PIBAR has the identical dual role (stand-in in the
// core, live law in belief-core-free policy.mod:142) and is the precedent followed verbatim.
// ⛔ THE HISTORY IS NOT BUILT HERE. prices.m composes dbase.AU_PI_M immediately after STEP 1
// writes AU_PI_M_NE / AU_PI_M_E, because prices.m consumes AU_PI_M at three sites (AU_P_M_L /
// AU_PI_IB, AU_PI_C, res_AU_PQ_C) and this block runs at PILOT 7e, after all of them -- the
// §1.-265(4) ordering defect, whose fix §1.-266(1) proved (WALL 1 2.941e-01 -> 6.708e-09).
// imports.m ASSERTS the dbase series satisfies this equation at the block's live weights.
AU_PI_M
;

varexo
// ---- S2 (Stage 2, PREREG_S2_IAD_SEAM.md): the IAD de-drift rate, FRACTION/q. Replaces
// the parameter au_g_iad — one constant cannot serve a 0.75-history and a ~0.556
// projection (the S1/AU_G_WORLD class). History ≡ production's g_y/100 (= the retired
// constant's value, bit-identical; imports.m re-derives Σw_iad_i·g_i/100 and asserts the
// dbase series equals it); the projection carries g_y* (auspac_baseline iad_dedrift_mode).
AU_G_IAD
// ROW 3.5m: [superseded] AU_S_GAP (the target's cyclical proxy, its only reader). The price levels, prices.mod-owned:
AU_P_M_NE_L
AU_P_M_E_L
AU_P_QNM_L
AU_P_STAR_L   // ROW PC0-prime (register 1.-564): the relative import prices compare ACTUAL levels
// ⭑ M6 STAGE 1: AU_Y_GAP IS GONE FROM THIS BLOCK. Its last reader was the host's short-run gap
// leg, which now reads AU_YHAT_NM_DEM -- production's own object at that site. A declared-but-
// unread exogenous is a HARD Dynare ERROR, which is the free liveness check that proves the
// repoint reached every reader rather than most of them.
AU_YHAT_NM_DEM
AU_HH_COR
AU_IB_NM
AU_IB_AG   // ROW M2(a) (ruling R418, register §1.-1146; review M2): farm GFCF, a foreign read
AU_IB_M
AU_IH
AU_G
AU_X
AU_X_RES       // ROW IS8 (programme IS batch B, register §1.-1141; review M5): the export leg un-blended
AU_X_NR
AU_X_AG
AU_IG          // M5 STEP B+C: the un-folded ig leg of the iad index
// ⭑ LADDER ROW 2.1: the two import-price rates are FOREIGN READS (prices.mod owns and
// cherrypicks both, so aggregate() resolves them ENDOGENOUS in the joint model; trap 35/41).
AU_PI_M_NE
AU_PI_M_E
AU_M_SHIFT   // ROW OE1 (c), programme OB, register 1.-1238: the import target's level step, 0 before 2022Q1 and 1 from it (fraction class: multiplies a log difference)
res_AU_M
res_AU_M_O
res_AU_IAD_L
res_AU_IAD_E_L   // ROW MI6: zero on history BY CONSTRUCTION (build_dbase builds the series from the same iad_weights() call)
;

parameters
au_imp_tar_const
au_imp_tar_shift   // ROW OE1 (c), programme OB, register 1.-1238: the step, estimated with the constant (imports.m)
au_m_o_drift
au_m_o_ar_L1
au_m_abs
au_gamma_m_ne_w
au_gamma_m_e_w
chi_m_cyc_w
au_ecm_pac_m
au_m_pac_L1
au_g_m
// [superseded] `au_g_iad` was declared here until S2 — now the varexo AU_G_IAD above.
// ⭑ LADDER ROW 2.1: the composite's two weights, = w_m_ne / w_m_e, READ from model_object.json
// by imports.m (never typed) and asserted to 1e-12; their SUM is asserted to be 1 (C2-C2).
// Named au_wm_* (not w_m_*, production's names, which are Check D substrings of nothing here
// but are kept distinct so the aggregator never sees two assignments to one name).
au_wm_ne
au_wm_e

// --- the I-O import-content primitives, PORTED from au_pac.mod, and the six index
// weights DERIVED from them with production's own algebra (unchanged from §1.-78).
mu_iad_c mu_iad_ib chi_iad_ih mu_iad_ih mu_iad_g chi_iad_x mu_iad_x mu_iad_ig om_iad_ibm
// ROW MI6: the ENERGY set, au_pac.mod:1710/1721- (mu_iad_e_*), and its own normaliser.
mu_iad_e_c mu_iad_e_ib mu_iad_e_ih mu_iad_e_g mu_iad_e_x mu_iad_e_ig om_iad_e_ibm N_iad_e
w_iad_e_c w_iad_e_ibnm w_iad_e_ibm w_iad_e_ih w_iad_e_g w_iad_e_x w_iad_e_ig
iad_w_c iad_w_ib iad_w_ih iad_w_gc iad_w_x iad_w_gi iad_w_ib_m
N_iad_tw
w_iad_c w_iad_ibnm w_iad_ibm w_iad_ih w_iad_g w_iad_x w_iad_ig
mu_iad_xres mu_iad_xag iad_sx_res iad_sx_ag w_iad_xres w_iad_xnr w_iad_xag   // ROW IS8 (programme IS batch B, register §1.-1141; review M5)
;

au_imp_tar_const = 0.0;
au_imp_tar_shift = 0.0;   // ROW OE1 (c), programme OB, register 1.-1238: placeholder, OVERWRITTEN by dyn_ols in imports.m
au_m_o_drift     = 0.008;
au_m_o_ar_L1     = 0.30;

// ⚠ THE LONG-RUN IMPORT ELASTICITY IS 1 — IMPOSED THEORY TARGET (see header).
au_m_abs         = 1.00;

// Placeholders — OVERWRITTEN by imports.m from model_object.json (w_m_ne / w_m_e).
au_wm_ne         = 0.95;
au_wm_e          = 0.05;

// Placeholders — the host speeds are OVERWRITTEN by imports.m from model_object.json.
au_ecm_pac_m     = 0.0480;
au_m_pac_L1      = 0.0804;
au_g_m           = 0.75;

// ---------------------------------------------------------------------------
// THE IMPORT-CONTENT-WEIGHTED FINAL-DEMAND INDEX — production's construction,
// ported (§1.-78, unchanged at P64). mu_* are the io_bridge imp_* rows; w_* the
// steady-state expenditure shares. Every value READ from au_pac.mod at the cited line.
// ---------------------------------------------------------------------------
mu_iad_c   = 0.215480000000;             // au_pac.mod:1707  = io_bridge imp_c
mu_iad_ib  = 0.313865000000;             // au_pac.mod:1708  = io_bridge imp_ibx
chi_iad_ih = 1.132838509317;             // au_pac.mod:1709
mu_iad_ih  = 0.161 * chi_iad_ih;         // au_pac.mod:1710  = io_bridge imp_ih
mu_iad_g   = 0.095941000000;             // au_pac.mod:1711  = io_bridge imp_g
chi_iad_x  = 0.359863501484;             // au_pac.mod:1712
mu_iad_x   = 0.337 * chi_iad_x;          // au_pac.mod:1713  = io_bridge imp_x
mu_iad_ig  = 0.263295000000;             // au_pac.mod:1716  = io_bridge imp_gi
om_iad_ibm = 0.313865000000;             // au_pac.mod:1717  at chi_mcapex = 1

iad_w_c    = 0.55;   // w_c
iad_w_ib   = 0.13;   // w_ib     TOTAL business investment, mining included
iad_w_ih   = 0.06;   // w_ih
iad_w_gc   = 0.20;   // w_gc
iad_w_x    = 0.25;   // w_x
iad_w_gi   = 0.04;   // w_gi     general-government GFCF
iad_w_ib_m = 0.21;   // w_ib_m   mining share OF business investment

// production's N_iad_ne, au_pac.mod:1713. The ig leg is IN the normaliser: it is not
// dropped, it is folded into the non-mining investment weight below.
// ⭐ ROW MI6 (2026-09-22, register 1.-522): THE ENERGY WEIGHT SET. Values are production's own compiled primitives, the SAME ones
// auspac/iad_weights.m carries (its `e.*` fields), and this file must stay IN LOCKSTEP with it exactly as the non-energy set does --
// pilot_gate WALL 10 now inverts res_AU_IAD_E_L to machine zero beside res_AU_IAD_L and is the guard on BOTH duplications.
mu_iad_e_c  = 0.030144870466;        // au_pac.mod:1721  mu_iad_e_c
mu_iad_e_ib = 0.007960344203;        // au_pac.mod:1722  mu_iad_e_ib
mu_iad_e_ih = 0.001132838509317;     // mu_iad_e_ih
mu_iad_e_g  = 0.008145933962;        // mu_iad_e_g
mu_iad_e_x  = 0.005038089020776;     // mu_iad_e_x
mu_iad_e_ig = 0.006677766304;        // au_pac.mod:1710  mu_iad_e_ig
om_iad_e_ibm = 0.007960344203;       // om_iad_e_ibm ( == mu_iad_e_ib, as om_ibm == mu_ib )
N_iad_e = mu_iad_e_c*iad_w_c + mu_iad_e_ib*iad_w_ib*(1 - iad_w_ib_m)
        + om_iad_e_ibm*iad_w_ib*iad_w_ib_m
        + mu_iad_e_ih*iad_w_ih + mu_iad_e_g*iad_w_gc + mu_iad_e_x*iad_w_x
        + mu_iad_e_ig*iad_w_gi;
w_iad_e_c    =  mu_iad_e_c*iad_w_c / N_iad_e;
w_iad_e_ibnm =  mu_iad_e_ib*iad_w_ib*(1 - iad_w_ib_m) / N_iad_e;
w_iad_e_ibm  =  om_iad_e_ibm*iad_w_ib*iad_w_ib_m / N_iad_e;
w_iad_e_ih   =  mu_iad_e_ih*iad_w_ih / N_iad_e;
w_iad_e_g    =  mu_iad_e_g*iad_w_gc / N_iad_e;
w_iad_e_x    =  mu_iad_e_x*iad_w_x / N_iad_e;
w_iad_e_ig   =  mu_iad_e_ig*iad_w_gi / N_iad_e;

N_iad_tw = mu_iad_c*iad_w_c + mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m)
         + om_iad_ibm*iad_w_ib*iad_w_ib_m
         + mu_iad_ih*iad_w_ih + mu_iad_g*iad_w_gc + mu_iad_x*iad_w_x
         + mu_iad_ig*iad_w_gi;

// ⛔⛔ ig IS NO LONGER FOLDED — M5 STEP B+C (DECISION_RULE_M5BC.md §1.3). The fold's
// stated ground was "AU_IB_NM contains government-owned entities' capital formation —
// §1.-75" [superseded], which rests on the -0.16% demand-remainder claim that
// FINDINGS_M5_GOVT_INVESTMENT.md §2 refuted: the remainder is +4.25%, and AUSPAC's
// investment series are PRIVATE GFCF (-20.21 $bn against all sectors). This step builds
// AU_IG, so the leg gets its own series. ⛔ THIS FILE AND auspac/iad_weights.m MUST STAY
// IN LOCKSTEP — pilot_gate WALL 10 inverts res_AU_IAD_L to machine zero and is the guard.
w_iad_c    =  mu_iad_c*iad_w_c / N_iad_tw;
w_iad_ibnm =  mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m) / N_iad_tw;
w_iad_ibm  =  om_iad_ibm*iad_w_ib*iad_w_ib_m / N_iad_tw;
w_iad_ih   =  mu_iad_ih*iad_w_ih / N_iad_tw;
w_iad_g    =  mu_iad_g*iad_w_gc / N_iad_tw;
w_iad_x    =  mu_iad_x*iad_w_x / N_iad_tw;
w_iad_ig   =  mu_iad_ig*iad_w_gi / N_iad_tw;   // == production's w_iad_ne_ig = 0.045731149318288825
// ⭐ ROW IS8 (programme IS batch B, register §1.-1141; review M5): the export leg un-blended at the bridge's within-leg value shares and import contents (io_bridge s_xres_val,
// s_xag_val, imp_xres, imp_xag); the leg total w_iad_x is kept and the non-farm weight is the residual. LOCKSTEP with ../iad_weights.m (imports.m
// CHECK C asserts the three to 1e-14; pilot_gate WALL 10 inverts res_AU_IAD_L to machine zero).
mu_iad_xres = 0.076664;    // io_bridge imp_xres
mu_iad_xag  = 0.141590;    // io_bridge imp_xag
iad_sx_res  = 0.515788;    // io_bridge s_xres_val
iad_sx_ag   = 0.040509;    // io_bridge s_xag_val
w_iad_xres = w_iad_x*iad_sx_res*mu_iad_xres/mu_iad_x;
w_iad_xag  = w_iad_x*iad_sx_ag*mu_iad_xag/mu_iad_x;
w_iad_xnr  = w_iad_x - w_iad_xres - w_iad_xag;

// IMPOSED (disclosed): the relative-import-price weight, production's gamma_m_pne with
// the percent -> fraction bridge in one place; SIGN: a depreciation (s_gap > 0) LOWERS
// desired imports. And the output-gap loading at production's chi_m_cyc/w_qn_nm — both
// sides FRACTION class, no /100.
au_gamma_m_ne_w = -0.818425;   // ROW 3.5m: placeholder; imports.m DERIVES w_m_ne*gamma_m_pne from READ values
au_gamma_m_e_w  = -0.0095;     // ROW 3.5m: placeholder; imports.m DERIVES w_m_e*gamma_m_pe from READ values
chi_m_cyc_w = 0.857633;

model;

  // Perceived law of the trending import target — STANDALONE-ONLY (balances the
  // AU_M_tmp/rename pair; NOT cherrypicked: the joint model reads only the structural
  // target, with res_AU_M_O exogenous there, exactly as before P64).
  [name='AU_M_O']
  diff(AU_M_O) = au_m_o_drift + au_m_o_ar_L1*diff(AU_M_O(-1)) + res_AU_M_O;

  // THE IMPORT-CONTENT-WEIGHTED FINAL-DEMAND INDEX (§1.-78, unchanged). An IDENTITY
  // carrying a residual, and the residual is the guard: pilot_gate WALL 10 inverts
  // res_AU_IAD_L on history and requires machine zero.
  // ⭐ ROW 3.5m: production's relative import prices (p_M_ne_level - pQ_level_nm)/100 and (p_M_e_level - pQ_level_nm)/100. PERCENT price
  // levels -> FRACTION via the visible /100. No residual: an identity on prices.mod's own levels (imports.m asserts the history satisfies it).
  [name='AU_RPM_NE_GAP']
  // ROW PC0-prime (register 1.-564): (P_M_NE + S) - P_QNM, both ACTUAL
  AU_RPM_NE_GAP = (AU_P_M_NE_L + AU_P_STAR_L - AU_P_QNM_L)/100;
  [name='AU_RPM_E_GAP']
  AU_RPM_E_GAP = (AU_P_M_E_L + AU_P_STAR_L - AU_P_QNM_L)/100;

  [name='AU_IAD_L']
  AU_IAD_L = w_iad_c*log(AU_HH_COR) + w_iad_ibnm*log((AU_IB_NM + AU_IB_AG)) + w_iad_ibm*log(AU_IB_M)
           + w_iad_ih*log(AU_IH) + w_iad_g*log(AU_G)
           + w_iad_xres*log(AU_X_RES) + w_iad_xnr*log(AU_X_NR) + w_iad_xag*log(AU_X_AG)   // ROW IS8 (programme IS batch B, register §1.-1141; review M5)
           + w_iad_ig*log(AU_IG)
           + res_AU_IAD_L;

  // ⭐ ROW MI6: THE ENERGY COUNTERPART OF THE INDEX ABOVE -- production's `iad_e` (au_pac.mod:2996), the SAME seven legs on the energy weight
  // set. Until 2026-09-22 AU_IAD_E_L was a VAREXO held at launch, so AU_IAD_E = diff(AU_IAD_E_L) - AU_G_IAD (supply.mod) was INERT in
  // every IRF while production's moved -- 5 %% of the import-content add-back (au_w_m_e = 0.05), and the coverage note wrongly said
  // 'same construction'. It needed NO new data: `iad_e` is a weighted sum of FINAL-DEMAND levels, not an import volume, which is why
  // the missing energy-import volume series (DATA-BLOCKED) was never the blocker this row was held open behind.
  [name='AU_IAD_E_L']
  AU_IAD_E_L = w_iad_e_c*log(AU_HH_COR) + w_iad_e_ibnm*log((AU_IB_NM + AU_IB_AG)) + w_iad_e_ibm*log(AU_IB_M)
             + w_iad_e_ih*log(AU_IH) + w_iad_e_g*log(AU_G) + w_iad_e_x*log(AU_X)
             + w_iad_e_ig*log(AU_IG)
             + res_AU_IAD_E_L;

  // PRODUCTION'S IMPORT ECM (:3016), fraction/q, energy sub-block folded. Not a PAC
  // host: no pac_expectation, no growth-neutrality correction — production has neither.
  // ⭑⭑⭑ LADDER ROW 2.1 (2026-09-03): production's composite import deflator, au_pac.mod:3056,
  // RESIDUAL-FREE as production's is. Every term PERCENT, no bridge. The LHS is bare (§8.6).
  // Its history is composed in prices.m (see the var declaration above for why).
  [name='AU_PI_M']
  AU_PI_M = au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E;

  [name='AU_IMP_ECM']
  diff(log(AU_M)) = au_g_m/100
  + au_ecm_pac_m*(AU_M_O(-1) - log(AU_M(-1)))
  + au_m_pac_L1*(diff(log(AU_M(-1))) - au_g_m/100)
  + (diff(AU_IAD_L) - AU_G_IAD)
  + res_AU_M;

  // production's ln_m_ne_eq (:3007) in AUSPAC states, production's TIMING: the index
  // contemporaneous, the output gap at (-1). The relative import price rides the S_GAP
  // proxy at gamma_m_w (unchanged convention).
  // ⛔⛔ M5 STEP E: THE OUTPUT-GAP OBJECT IS NOT REPOINTED, AND THE REFUSAL IS MEASURED.
  // ⚠ AND THE DRIVER'S §2.3 CLAIM THAT "THE AUSPAC READS IT CONTEMPORANEOUSLY" IS FALSE -- the
  // (-1) below has been production's timing since this equation was written.
  // Production's :3008 reads chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm) and chi_m_cyc_w ALREADY
  // carries the /w_qn_nm fold (= 0.5/0.583 = 0.857633), so the coefficient is right and the
  // OBJECT is wrong -- exactly as the driver says. But AU_YHAT_NM_DEM cannot be spent: it
  // TRENDS -0.0828 %/q, -10.85 pp across the sample (sd 0.0341; sd 0.0133 DETRENDED; corr with
  // AU_Y_GAP only +0.095), because AU_Q_NM_DEM_L carries the ported drift au_w_qn_nm*au_g_qnm
  // (supply.mod:485) while AU_QN_NM_L trends at AUSPAC's own data rate. Production makes the
  // same difference stationary BY CONSTRUCTION (au_pac.mod:3728 vs :2486). Wiring it would put
  // a -10.85 pp drift straight into this LEVEL target. DECISION_RULE_M5E.md §2.
  [name='AU_IMP_TARGET', rename='AU_M_tmp->AU_M_O']
  // ⭐ ROW 3.5m (2026-09-15): production's RELATIVE IMPORT PRICES (:3008 ne, :3028 e) weighted by w_m_ne/w_m_e onto the one aggregate volume.
  // [superseded] + gamma_m_w*AU_S_GAP (the cyclical proxy, §1.-439).
  AU_M_tmp = au_imp_tar_const + au_imp_tar_shift*AU_M_SHIFT + au_m_abs*AU_IAD_L + au_gamma_m_ne_w*AU_RPM_NE_GAP + au_gamma_m_e_w*AU_RPM_E_GAP
           // ⭑⭑⭑ M6 STAGE 1: AU_YHAT_NM_DEM, production's own object at :3008
           // (chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm)); chi_m_cyc_w = 0.5/0.583 already folded.
           // The (-1) timing was ALREADY production's -- the M5E driver's claim that AUSPAC
           // read it contemporaneously was FALSE and is withdrawn. See DECISION_RULE_M6S1.md.
           + chi_m_cyc_w*AU_YHAT_NM_DEM(-1) + res_AU_M_O;

end;

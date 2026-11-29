// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC dwelling investment (register §1.-73 Step 4, second block).
//
// THE PER-BLOCK PRECONDITION (§1.-72 ruling), run first and reported here. Read off
// the COMPILED model, production's dwelling target is
//   ih_hat = rho_ih_aux*ih_hat(-1) + a_ih_y*ln_Leff_cyc(-1)
//          + (i_gap(-1)/100)*a_ih_i + (pi_au_gap(-1)/100)*a_ih_pi + u_gap(-1)*a_ih_u
//          + a_ih_uc*uc_h_gap(-1) + a_ih_hd*hd_gap(-1) + a_ih_ph*ph_gap(-1)
//          - a_ih_pnew*((p_IH_level(-1)-p_C_level(-1))/100) + eps_var_ih
// with (model_facts.py, 2026-08-20)
//   a_ih_i = 0        a_ih_pi = 0       a_ih_u = 0        <- DEAD, never declare
//   a_ih_uc = -0.4966 a_ih_hd = 0.301   a_ih_ph = 0.0434  a_ih_pnew = 0.1736  <- LIVE
// so the target genuinely carries stationary gap content and Design II is the
// faithful form. Note the shape of the reading: the three *rate/inflation/slack*
// legs a block like consumption loads are all zero here, and the live content is
// entirely HOUSING-SPECIFIC (user cost, dwellings-per-capita scarcity, the Tobin-Q
// price-to-cost pair). A composite target built by analogy with consumption would
// have declared exactly the wrong components. This is why the ruling makes the
// read mandatory per block rather than per family.
//
// WHICH LIVE LEG THE AUSPAC CAN CARRY, and the one substitution it needs. Of the four
// live legs, three (hd_gap, ph_gap, the new-dwelling relative price) need a housing
// stock, a house-price index and an IH deflator; the bridge has none of them, so
// they are DISCLOSED ABSENCES that close when the housing block migrates. The
// fourth, uc_h_gap, is
//   uc_h_gap = (i_lh - (i_ss + (1-omega_lh)*tp_ss + spread_lh))/100 - pi_au_gap/100
//              + tau_prop_gap - c_eg_h*dln_ph(-1)                (au_pac.mod:3426)
// i.e. a REAL HOUSING-LOAN RATE gap. AUSPAC carries AU_I_GAP, the NOMINAL (not real; RV1.7) cash-rate
// gap. That substitution is tighter here than the analogous one in the business
// block: Australian mortgages are predominantly variable-rate and priced off the
// cash rate, so the policy rate is the housing user cost's own driver rather than a
// distant relative. What is dropped with it is the property-tax lever and the
// capital-gains term.
//
// CONSEQUENCE WORTH RECORDING, AND ITS TAIL IS CORRECTED AT §1.-97. This made dwelling
// investment the FIRST AUSPAC block with a live policy-rate channel into investment: the
// §1.-72 parity leg found AUSPAC had none — mining's target is commodity-only
// (sigma_ibm = 0) and non-mining's user-cost gap AU_RKB_GAP WAS then driven by its own
// residual, so a policy innovation could not reach investment by ANY path.
// ⚠ The sentence that followed — *"business investment's channel still requires the 10y,
// which is still absent"* [superseded] — was true when written and FALSE from §1.-74,
// which built blocks/financial.mod: AU_RKB_GAP now reads AU_I10Y_GAP at an estimated
// au_rkb_i10y = 0.6811, and §1.-97 measured that channel at 13.6 % of non-mining
// investment's monetary peak (probes/rkb_channel_probe.m). Found by Check T.
//
// WHAT IS SUBSTITUTED IN THE TREND, DISCLOSED. Production's scale driver is
// ln_Leff_cyc (effective labour supply) at a_ih_y = 0.301 = 1 - rho_ih_aux EXACTLY,
// i.e. a UNIT long-run elasticity. ⚠ This paragraph said "AUSPAC has no supply block,
// so the O-target is an accelerator on OBSERVED GDP" [superseded] — true at §1.-73, false
// since §1.-75/-76 built the supply block and the driver moved to AU_ELS_L (see the
// O-target equation below, and the companion note at the var_model). What survives is the
// elasticity, still imposed at that same 1 — the
// identical substitution class the business-investment block already discloses
// (actual for potential), and it is read at a lag so the accelerator loop
// (investment -> GDP identity -> target) stays recursive.

@#define pac_params = ["au_beta_discount_ih", "au_ecm_pac_ih", "au_ih_pac_L1", "au_ih_dy"]
@#define pac_vals   = [0.98, 0.20, 0.10, 0.20]

eparams_h = struct();
@#for i in 2:length(pac_params)
eparams_h.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_IH
AU_IH_O
AU_IH_tmp
AU_IH_TARGET
AU_IH_TARGET_tmp
AU_HD_GAP
// The block's OWN target law, ported as an EQUATION (see below). 49.3 % of production's
// h_pac_ih_* weight sits on ih_hat, and the shared core cannot supply it.
AU_IH_HAT
// ======================================================================
// ⭑⭑⭑ M6 STAGE 7 STEP A — PRODUCTION'S HOUSE-PRICE / USER-COST CHAIN, SEVEN EQUATIONS.
// Pre-registered in DECISION_RULE_M6_S7A.md. au_pac.mod :3204 :3210 :3427 :3431 :3435 :3440
// and :3351.
// ⭐⭐⭐ THE UNIT IS THIS SMALL BECAUSE THREE COEFFICIENTS ARE ZERO, AND THAT WAS MEASURED,
// NOT ASSUMED. Production's ph_eq (:3435) is written
//     ph_eq = beta_phy*(wt_H_real_gap + tr_H_real_gap + prop_H_real_gap)
//           + beta_phuc*uc_h_gap(-1) + beta_rent_ph*p_Qdw_level(-1)
//           - theta_uc*uc_trend(-1) - theta_stamp*tau_stamp_gap(-1)
// and beta_phy = beta_phuc = beta_rent_ph = 0 IN THE COMPILED MODEL. ⇒ ph_eq reduces
// EXACTLY to the last two terms, and the house-price block's ENTIRE dependency on the
// fiscal sector accounts, on uc_h_gap and on p_Qdw_level VANISHES. A dependency scan that
// reads the equation TEXT calls this a five-row simultaneous block; reading the VALUES
// makes it a chain. (Production's own comment at :3204 says "ph_eq inert".)
// ⛔⛔ BUT a_ih_uc IS NOT ZERO, AND CLAUDE.md AND THE DRIVER BOTH SAY IT IS. Driver §3.1:
// "uc_h_gap was built and then multiplied by a_ih_uc = 0 (Check J's founding case): port it
// zero-weighted with a live assertion that it is still zero." ⭑ THAT ASSERTION WOULD FAIL.
// au_pac.mod:2027 reads `a_ih_uc = -0.4966;  // Composite housing user-cost loading in
// ih_hat (XM-H1, LIVE).` CLAUDE.md's sentence is a true record of Check J's FOUNDING CASE;
// the parameter was turned on afterwards. uc_h_gap is a LIVE channel and is ported as one. ⚪ [superseded 2026-10-27, RV2.6: since ROW SP.L2
// (R263-R266, §1.-880..-884) the live target is AU_IH_O + AU_IH_HAT and reads NO user-cost, house-price or new-dwelling-price leg; AU_UC_H_GAP is
// built and read by no equation of the joint model, and au_ih_uc / au_ih_ph / au_ih_pnew / a_ih_hd_w below are block-only reference values.]
// READ THE VALUE, NOT THE COMMENT -- and here the stale comment is in CLAUDE.md itself.
// ⚠ INERT IN THIS PASS BY DESIGN: nothing reads these seven until STEP B repoints the LIVE [superseded] NL7-F2 2026-09-27: STEP B landed -- all seven (AU_TAU_PROP_GAP, AU_TAU_STAMP_GAP, AU_UC_TREND, AU_PH_EQ, AU_DLN_PH, AU_PH_GAP, AU_UC_H_GAP) are now read, e.g. AU_IH_TARGET reads AU_UC_H_GAP and AU_PH_GAP.
// dwelling target. That inertness is the CONTROL -- it is what will make STEP B's IRF
// movement attributable to the repoint and to nothing else (the M5 STEP D->E pattern).
AU_TAU_STAMP_GAP
AU_UC_TREND
AU_PH_EQ
AU_DLN_PH
AU_PH_GAP
// ---- M6 STAGE 7 STEP F (au_pac.mod:2816, :2539, :2541) ----
AU_PI_Q_DW
AU_P_QDW_LEVEL
// ======================================================================
// ⚠ AU_I_GAP IS NO LONGER DECLARED HERE. The SHARED BELIEF CORE supplies it, with
// production's real b_i_gap law (au_pac.mod:2097) instead of the bare AR(1) this block
// used to carry. See the include below.
;

// ---- THE SHARED BELIEF CORE (register 1.-173): 88 % of the belief layer is the SAME 19
// states rebuilt six times, so it is built ONCE and included. GENERATED from the compiled
// production model by auspac/aux/make_belief_core.py -- never edited here.
@#include "belief_core_decl.inc"


varexo
// R367 (register §1.-1059): AU_PITAR_EFF and AU_I_LH are no longer declared here -- AU_UC_H_GAP was their only reader in this block (a declared, unused
// variable is a Dynare error).
AU_POP_L
// ⭑ M5 STEP E: AU_Y_GAP IS EXOGENOUS HERE AGAIN. It was varexo, became a companion member
// (a var_model member must be endogenous), and at M5 STEP E the member became AU_YHAT_NM --
// production's actual var_yhat_nm (aux_consumption.mod:143 lists it; `yhat_au` is an UNTAGGED
// identity there, :180, and is NOT a member). What still reads AU_Y_GAP in this block is LIVE
// and its production counterpart genuinely reads yhat_au, so exogenous-from-dbase is correct
// and cherrypick resolves it against identities/model.inc:8.
AU_Y_GAP
AU_YER
AU_ELS_L
res_AU_IH
res_AU_IH_O
res_AU_HD_GAP
res_b_ihhat
// ---- M6 STAGE 7 STEP A ----
// ⭑ AU_I_LH and AU_PI_GAP are read from the dbase: the financial block (pilot step 7c-ii since
// ladder row 2.4b; [superseded] 4b) runs BEFORE this one (step 7d since row 2.3b; [superseded] 7a),
// and aggregate() resolves both against their live owners
// in the joint model. AU_PH_EQ, AU_PH_GAP and AU_UC_H_GAP are IDENTITIES and carry NO
// residual -- a residual on any of them would let a defined object drift off its definition.
// ⛔ AU_PI_GAP IS **NOT** DECLARED HERE. It is already a `var` supplied by the shared belief
// core (belief_core_decl.inc), and re-declaring it varexo aborts the preprocessor with
// "Symbol AU_PI_GAP declared twice with different types". Measured, not guessed: that is
// exactly how this step's first compile failed.
res_AU_TAU_STAMP_GAP
res_AU_UC_TREND
res_AU_DLN_PH
// ---- M6 STAGE 7 STEP F ----
res_AU_PI_Q_DW
AU_PIW_GAP
AU_PQ_NM_CYC   // ROW R426 (ruling R426, register §1.-1157): prices' detrended market VA price level, a foreign read, for the dwelling price law's relative form
// ---- LADDER ROW 2.3b (2026-09-03) ----
// ⭑ AU_P_IH_L and AU_P_C_L are prices' (prices.mod [IH], row 2.3a), read from the dbase: this block
// now runs at PILOT 7d, AFTER prices (7c) — the ordering decision row 2.3b owns (PREREG_2_3B). A
// foreign read needs its varexo declaration here even though its owner cherrypicks it (trap 35/41);
// aggregate() resolves both against their live owner in the joint model.
// [superseded 2026-10-16, row SP.L2] AU_P_IH_L and AU_P_C_L were declared here for the new-dwelling relative-price leg; the leg left the live
// target, so the block no longer reads them (Dynare's strict check refuses an unused varexo). dwelling.m still reads them from the dbase.
;

parameters
au_ih_o_drift
au_ih_o_ar_L1
au_hd_gap_ar_L1
au_ih_hat_rho
au_ih_hat_y
au_ih_hat_i
au_ih_hat_pi
au_ih_hat_w
au_dwl_tar_const
@#for el in pac_params
@{el}
@#endfor

au_dwl_scale
// ⭑⭑⭑ M6 STAGE 7 STEP B: a_ih_uc_w IS RETIRED AND REPLACED BY au_ih_uc, AND THE RENAME IS
// THE SAFETY MECHANISM, NOT COSMETICS. a_ih_uc_w was a_ih_uc/100, and the /100 existed ONLY
// because it multiplied AU_I_GAP, which is PERCENT. It now multiplies AU_UC_H_GAP, which is
// FRACTION, so the correct loading is production's RAW a_ih_uc. ⛔ THE COEFFICIENT AND THE
// OBJECT CHANGE TOGETHER OR NEITHER DOES: a_ih_uc_w on AU_UC_H_GAP is 100x UNDER-weighted and
// a_ih_uc on AU_I_GAP is 100x OVER-weighted, and NOTHING in the guard set would catch either
// (sane magnitude, unchanged sign, not a belief object). Retiring the name makes the pairing
// impossible to get wrong by leaving one half of the edit undone.
au_ih_ceg
au_ih_ygap_sr
au_ih_pop
// ---- M6 STAGE 7 STEP A: the house-price / user-cost chain. All READ from
// model_object.json by dwelling.m and asserted to 1e-12 (au_lh_anchor is DERIVED from
// production's own SS expression at au_pac.mod:3614, not typed). Names checked in BOTH
// directions against every compiled AUSPAC parameter AND against each other (G18/Check D).
au_rho_tau_stamp
au_rho_uc_tr
au_theta_uc
au_theta_stamp
au_rho_ph
au_alpha_ph_y
au_alpha_ph_r
au_lambda_ph
au_alpha_ph_hd
au_lh_anchor
// ---- M6 STAGE 7 STEP F. READ from model_object.json by dwelling.m, asserted to 1e-12.
au_rho_pdw
au_phi_w_pdw
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_ih_hat_rho    = 0.699;   // = rho_ih_aux; SET by dwelling.m from the compiled model
au_ih_hat_y      = 0.301;   // = a_ih_y;     SET by dwelling.m
// ⭑ THE RATE / INFLATION PAIR OF production's var_ih. SET by dwelling.m FROM THE SATELLITE
// (psat), never from the compiled model -- see the equation comment below and psat.m.
au_ih_hat_i      = -0.004966;  // = aux_housing_inv.mod:110 a_ih_i
au_ih_hat_pi     =  0.003132;  // = aux_housing_inv.mod:110 a_ih_pi
// The ll component's target weight. It is 1 by construction — production's companion target
// IS ih_hat — but it is written as a NAMED parameter rather than a literal so that the pilot's
// WALL 6 (AUSPAC-side zero-loaded-channel guard) can read it, as it does for every other
// block's ll component. A literal 1 would make this channel invisible to that guard.
au_ih_hat_w      = 1.0;
au_ih_o_drift    = 0.005;
au_ih_o_ar_L1    = 0.30;
au_hd_gap_ar_L1  = 0.70;
au_dwl_tar_const = 0.0;

// IMPOSED target coefficients (coefficient policy), both disclosed:
//  * unit long-run elasticity of desired dwelling capital to the scale variable —
//    production imposes exactly this through a_ih_y == 1 - rho_ih_aux;
//  * the housing user-cost weight. Production loads a_ih_uc*uc_h_gap where uc_h_gap
//    is a FRACTION and a_ih_uc = -0.4966. AU_I_GAP reaches this equation in PERCENT
//    PER QUARTER, so the /100 bridge is carried here and is visible in exactly one
//    place: -0.4966/100.
au_dwl_scale = 1.0;
// P61 (R3) placeholders, set by dwelling.m from model_object.json:
au_ih_ygap_sr = 0.2179;   // b3_ih on diff(AU_Y_GAP)
au_ih_pop     = 1.0;      // kappa_ih_pop on diff(AU_POP_L)
// ⭐ R367 (register §1.-1059): au_ih_uc, au_ih_ph, au_ih_pnew and a_ih_hd_w are DELETED -- the live target (AU_IH_O + au_ih_hat_w*AU_IH_HAT,
// R263-R266) reads none of them, and no equation compiled them. [superseded] au_ih_uc = -0.4966; au_ih_ph = 0.0434; au_ih_pnew = 0.1736.
au_ih_ceg    =  0.5481;   // = production c_eg (au_pac.mod:2186), the host's capital-gains
                          // momentum leg. Placeholder; dwelling.m READS and asserts it.
                          // BOTH are overwritten by dwelling.m from model_object.json and
                          // asserted to 1e-12; these literals are placeholders, as elsewhere.

// ⚠⚠ THE SCARCITY WEIGHT, AND IT CARRIES **NO** BRIDGE — WHICH IS THE POINT (§1.-96;
// rule research/dd_twin_ih_port_2026-08-22/DECISION_RULE.md). Production loads
// a_ih_hd*hd_gap at a_ih_hd = 0.301 (au_pac.mod:2192), and hd_gap is FRACTION class:
// an accumulation of log differences. AUSPAC's AU_HD_GAP is the same construction on
// AUSPAC's own dwelling stock, so the loading ports at its face value. Contrast
// the RETIRED a_ih_uc_w, which DID carry a /100 because AU_I_GAP is PERCENT class.
// ⚠ [superseded 2026-08-28, M6 STAGE 7 STEP B] this said "a_ih_uc_w three lines up", present
// tense. a_ih_uc_w is GONE: the live target now multiplies the FRACTION-class AU_UC_H_GAP at
// production's RAW au_ih_uc, and au_ih_ph on AU_PH_GAP is fraction-on-fraction too.
// ⭐ SO THE TARGET IS NOW UNIFORMLY FRACTION AND CARRIES NO BRIDGE AT ALL -- which does not
// make the doctrine less relevant, it makes it the reason the STEP B edit had to move the
// coefficient and the object TOGETHER: this is precisely where the block could acquire a
// silent 100x, and retiring the name is what makes half an edit impossible.
//
// ⚠ RAW AND LAGGED, NOT PV-ANCHORED, and that is read from the compiled model rather
// than assumed: the live target carries `a_ih_hd*hd_gap(-1)` with no present-value
// operator, unlike consumption's `a_c_yh*pv_yh` (au_pac.mod:2140). Inventing a PV anchor
// here would be the exact MIRROR of §1.-90's error, which read a companion-space
// encoding where the live model has a PV. The compiled model is authoritative in both
// directions.
// [superseded, R367] a_ih_hd_w    = 0.301;

// The companion. TREND ENTRY: the O-target's GROWTH is the member and the component
// is kind dd (hVectors.m:60-64). The O-target's DRIVER is NOT a member — an O-target
// and its single trending driver are the same series up to an affine map, which is what
// made `sur` singular on the mining block (§1.-72). That driver is AU_ELS_L as of
// §1.-77 (it was observed GDP before); the exclusion argument is unchanged by the swap.
//
// AU_I_GAP is the agents' PERCEIVED rate law, an AR(1) exactly as in the consumption
// block, and it is deliberately NOT cherrypicked: the realized law is the policy
// block's AR(2) and the belief/realized wedge is structural, not an oversight
// (§1.-72, and see pval_block.m).
@#include "belief_core_vals.inc"

// The companion is now the SHARED CORE plus this block's own two states. Production's
// h_pac_ih_* spans 20 states -- 19 shared core + ih_hat -- against the 3 this block carried,
// which is why its REPRODUCED score was 1.1 % (Check B, register 1.-173(7)).
// ⭑⭑⭑ M4 STEP B: the core's new state. This block already carries the FX/anchor trio.
var_model(model_name = esat_ih, structural, eqtags = ['AU_IH_O', 'AU_HD_GAP', 'AU_IH_HAT', 'AU_YHAT_NM', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP', 'AU_QM_GAP', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_G_GAP', 'AU_YHAT_US', 'AU_DPCOM', 'AU_PIBAR', 'AU_PI_M']);

pac_model(auxiliary_model_name = esat_ih, discount = au_beta_discount_ih, model_name = pac_ih);

pac_target_info(pac_ih);
  target AU_IH_TARGET;
  auxname_target_nonstationary AU_IH_TARGET_ns;

  component AU_IH_O;
    auxname pe_ih_o;
    kind dd;
    growth diff(AU_IH_O(-1));

  // ⭑ THE BLOCK'S OWN TARGET LAW, as ONE ll component. It replaces the two loose legs that
  // stood here (pe_ih_igap on AU_I_GAP, pe_ih_hd on AU_HD_GAP), and the reason is MEASURED:
  // with the shared core in and this component absent, Check B put AU_Y_GAP's effective
  // loading at -0.001651 against production's +0.064574 — the WRONG SIGN — because the gap
  // reached the target only through the contractionary user-cost route. The identical failure
  // and the identical fix were measured on business investment (DECISION_RULE_M2.md §12.1/§13.1):
  // adding the right TERM in the wrong STRUCTURE is not a port; production's target PARTIALLY
  // ADJUSTS toward its forcing and that is what has to be ported.
  // ⚠ AU_I_GAP remains a COMPANION MEMBER — it predicts (h_pac_ih_component2_var_AU_I_GAP_lag_1
  // = -0.003563276), it just no longer decomposes the target. AU_HD_GAP is a member whose minted
  // loading is 0.0 in BOTH components (dwelling/parameter-values.inc:41,60) — the diagonal-
  // companion rule of :331-336; production's a_ih_hd lives in the TARGET law, a different object.
  component AU_IH_HAT;
    auxname pe_ih_hat;
    kind dl;   // ROW AU2.G1 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): was ll (the row DB1.4 defect, business_inv.mod:223, never extended to dwellings). The ll form loaded the hat's LEVEL into the expectation
               // with the sign of the error correction: own-state h +0.0074313 where dl gives -0.0425687 [superseded 2026-11-15, row AU2.G1]. dl mints the forecast of the hat's future CHANGES
               // (BDT A.74); the EC on the full target keeps its level pull (§1.-74).

end;

model;

  // Perceived law of the trending desired-dwelling-capital scale: AR(1) in growth,
  // so the companion member is the growth state and kind dd is the taxonomy-
  // consistent pairing.
  [name='AU_IH_O']
  diff(AU_IH_O) = au_ih_o_drift + au_ih_o_ar_L1*diff(AU_IH_O(-1)) + res_AU_IH_O;

  // ⛔ THE BARE AR(1) THAT STOOD HERE IS GONE. It was
  //       AU_I_GAP = au_i_gap_ar_L1*AU_I_GAP(-1) + res_AU_I_GAP;
  // -- a state whose law read NOTHING. A companion state carries weight only if it PREDICTS
  // the target's components, so a DIAGONAL companion mints cross-state h of exactly zero,
  // which is what 1.-97 measured and 1.-173(4) explains. The shared core replaces it with
  // production's own b_i_gap law.
  @#include "belief_core_eqns.inc"

  // Perceived law of the SCARCITY gap, an AR(1) — and, like AU_I_GAP above, this is the
  // PERCEIVED law and is deliberately NOT cherrypicked (§1.-96). The REALIZED law is
  // blocks/supply.mod's structural one, AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1) +
  // diff(AU_POP_L - log(AU_KH)) + res, which lives there because AU_KH does. The
  // belief/realized wedge is AUSPAC's established convention (§1.-72), not an
  // oversight: agents perceive a persistent scarcity process, the economy generates it
  // from its own building. The AR is ESTIMATED (a speed), while au_rho_hd in the
  // realized law is PORTED (a theory-side persistence) — the coefficient policy applied
  // to the two objects separately, and the gap between them is a measured, reported
  // number in the block report rather than an assumption.
  [name='AU_HD_GAP']
  AU_HD_GAP = au_hd_gap_ar_L1*AU_HD_GAP(-1) + res_AU_HD_GAP;

  // ⭑ production's var_ih (aux_housing_inv.mod:171), VERBATIM in AUSPAC's namespace:
  //     ih_hat = rho_ih_aux*ih_hat(-1)
  //            + a_ih_y*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1)
  //                      + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1))
  //            + a_ih_i*i_gap(-1) + a_ih_pi*pi_au_gap(-1) + a_ih_u*u_gap(-1)
  //
  // ⛔⛔ THE COMMENT THAT STOOD HERE WAS WRONG AND IS WITHDRAWN. It read: "with a_ih_i =
  // a_ih_pi = a_ih_u = 0 in the compiled model, so the rate/inflation/slack legs are DEAD BY
  // PRODUCTION'S OWN VALUES and are not written". That reads the LIVE model's values for a
  // BELIEF equation, and the register says it is the wrong reading
  // (dynare/aux/satellite_fidelity_pin.txt:57-58, Check N, adjudicated 2026-08-14):
  //   "Live a_ih_i is RETIRED to 0 (XM-H1) because the live housing target routes the rate
  //    through the composite uc_h_gap. The COMPANION does NOT carry uc_h_gap, so it reproduces
  //    the same channel through the legs the live model retired ... Divergent by construction."
  // In the SATELLITE those legs are LIVE: a_ih_i = -0.004966, a_ih_pi = +0.003132
  // (aux_housing_inv.mod:110). AUSPAC already carries the identical number by a second route --
  // au_ih_uc/100 = -0.004966 -- the same object twice. Omitting them was a PORT ERROR;
  // ⚠ [superseded 2026-08-28] this read "a_ih_uc_w = a_ih_uc/100"; a_ih_uc_w is RETIRED at
  // M6 STAGE 7 STEP B because the live target now multiplies the FRACTION-class AU_UC_H_GAP
  // and takes production's RAW a_ih_uc. The /100 moved into dwelling.m's cross-check assert,
  // which is where it belongs: the satellite's a_ih_i is genuinely the per-PERCENT object.
  // restoring them is a PORT, not a tune (PORT_SPEC_ih.md §B.2).
  // ⚠ a_ih_u = 0 EXACTLY in BOTH models, so the slack leg is genuinely not written.
  // ⚠ DISCLOSED: adding a_ih_pi does NOT improve the score against the frozen literal (it moves
  // AU_PI_GAP 0.36x -> 2.37x) and lands at 1.07x against the correctly-discounted comparator.
  // It is here because it is in production's equation. FIDELITY, NOT SCORE.
  //
  // rho_ih_aux + a_ih_y = 0.699 + 0.301 = 1 EXACTLY: a partial adjustment with UNIT long-run
  // weight on the gap, the same shape as var_ib. The four-sector VA-weighted combo maps onto
  // the aggregate AU_Y_GAP while nmk/dw are unbuilt — DISCLOSED, and M3 replaces it.
  // ⛔ THE WEIGHTED VARIANT a_ih_y*w_qn_nm WAS REFUSED (PORT_SPEC_ih.md §B.1): it scores best
  // (REPRODUCED 26.08 %) and it DISCARDS 40 % of production's income elasticity and breaks the
  // unit-LR restriction a_ih_y == 1 - rho_ih_aux that the assert below enforces. The only
  // argument for it was the score.
  [name='AU_IH_HAT']
  // ⭑⭑ M3 STAGE B AMENDMENT C7: the FOUR-SECTOR COMBINATION, restored HERE TOO.
  // production's var_ih loads a_ih_y on the SAME VA-weighted combo the core's AU_PI_GAP and
  // AU_U_GAP carry, not on yhat_nm alone. Until STAGE B built AU_YHAT_NMK_GAP and
  // AU_YHAT_DW_GAP AUSPAC had nowhere to put three of the four legs, so it loaded the whole
  // elasticity on AU_Y_GAP -- which is why AU_Y_GAP read 1.62x here while the three new states
  // minted at 0.02x. ⚠ Only `c` and `ih` have this combo in their target law; var_n, var_ib
  // and var_piQ_hat read yhat_nm ALONE (checked, all five satellites).
  // ⛔ THIS IS NOT THE VARIANT PORT_SPEC_ih.md §B.1 REFUSED. That one was a_ih_y*w_qn_nm on
  // AU_Y_GAP alone, which DISCARDS 40 % of production's income elasticity and breaks
  // a_ih_y = 1 - rho_ih_aux. This REDISTRIBUTES the same elasticity across the four states
  // production splits it over: the weights sum to EXACTLY 1.0, so the long-run restriction is
  // untouched and the assert in dwelling.m still holds. The refusal's premise -- that the other
  // three sectors did not exist -- is GONE.
  // ⛔ NO BRIDGE: all four gaps are FRACTION and the weights are dimensionless.
  AU_IH_HAT = au_ih_hat_rho*AU_IH_HAT(-1)
            // ⭑⭑⭑ M5 STEP E: the non-mining slot is AU_YHAT_NM, production's own yhat_nm
            // (aux_housing_inv.mod:171 writes w_qn_nm*yhat_nm(-1)). Worth 24.95 % of this
            // block's |h| -- the second-largest share in AUSPAC. NO weight changes: the
            // four still sum to EXACTLY 1.0, so a_ih_y is neither re-scaled nor redistributed.
            + au_ih_hat_y*( bc_w_qn_m*AU_QM_GAP(-1)
                          + (bc_w_qn_nm + bc_w_qn_ag)*AU_YHAT_NM(-1)
                          + bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)
                          + bc_w_qn_dw*AU_YHAT_DW_GAP(-1) )
            + au_ih_hat_i*AU_I_GAP(-1) + au_ih_hat_pi*AU_PI_GAP(-1) + res_b_ihhat;

  // The COMPOSITE target, BELIEF form — what the mint sees.
  [name='AU_IH_TARGET']
  AU_IH_TARGET = AU_IH_O + au_ih_hat_w*AU_IH_HAT;

  // ⛔ THE LIVE TARGET, unchanged from what this block has always shipped. Production's LIVE
  // ih_hat (au_pac.mod:2192) carries the housing user-cost and scarcity legs (a_ih_uc, a_ih_hd)
  // that its COMPANION does not, so belief and live differ BY DESIGN and the mint must see only
  // the belief form. Cherrypicked via the Zimic rename; P48 measured what happens when a belief
  // target leaks into the live one — consumption "exploded to +3.35 % @Q60 and PARITY 1/2/3
  // walls failed" (consumption.mod:283).
  [name='AU_IH_TARGET_LIVE', rename='AU_IH_TARGET_tmp->AU_IH_TARGET']
  // ⭑⭑⭑ M6 STAGE 7 STEP B — THE REPOINT. Until now this line SUBSTITUTED AU_I_GAP for
  // production's uc_h_gap and carried NO house-price leg at all. Production's live housing
  // expectation (au_pac.mod:2181) adds exactly the legs the COMPANION does not carry:
  //     a_ih_uc*uc_h_gap(-1) + a_ih_hd*hd_gap(-1) + a_ih_ph*ph_gap(-1)
  //                          - a_ih_pnew*((p_IH_level(-1) - p_C_level(-1))/100)
  // STEP A built uc_h_gap and ph_gap; this line stops substituting for the first and stops
  // omitting the second.
  // ⛔ NO BRIDGE ON EITHER NEW LEG, and that is the whole hazard: AU_UC_H_GAP and AU_PH_GAP
  // are both FRACTION, as are production's uc_h_gap and ph_gap, so au_ih_uc and au_ih_ph are
  // production's RAW loadings. The retired a_ih_uc_w carried a /100 ONLY for AU_I_GAP.
  // ⛔ a_ih_pnew STAYS ABSENT AND DISCLOSED: it needs the dwelling DEFLATOR
  // (p_IH_level - p_C_level), which is P69's own OPEN question and is NOT the house-price
  // index P69 cleared -- the M6 driver warns in as many words against conflating them.
  // [superseded 2026-09-03, ladder row 2.3a] "both p_IH_level and p_C_level are among the seven
  // production deflator LEVELS measured absent from AUSPAC (STAGE7_SCOPING.md §1)" -- TRUE until
  // row 2.3a: prices.mod [IH] now carries AU_P_IH_L and AU_P_C_L (and AU_PI_IH, AU_P_IH_STAR_L).
  // [superseded 2026-09-03, ladder row 2.3b] "The leg is STILL absent here for an ORDERING reason: this
  // block runs at PILOT 7a and those histories are built at 7c" — resolved by moving this block to 7d
  // (after prices) with the deflator history hoisted to 7a (dwelling_deflator.m); see PREREG_2_3B.
  // ⭑⭑⭑ LADDER ROW 2.3b — THE a_ih_pnew LEG (au_pac.mod:2192): production's live dwelling target
  // reads the NEW-DWELLING RELATIVE PRICE (p_IH_level - p_C_level)/100. Both levels are PERCENT
  // accumulators (prices.mod [IH], row 2.3a), so the /100 is the ONE visible bridge and the leg's
  // regressor is FRACTION, like AU_UC_H_GAP and AU_PH_GAP beside it; au_ih_pnew is production's RAW
  // a_ih_pnew (dwelling.m READS it, and its 2.3b-C4 guard asserts the regressor is fraction-scaled).
  // The mint does not see this leg (Design II is data-independent, §1.-267): it enters through the
  // ECM term and the target's law, exactly as au_ih_uc / au_ih_ph did at M6 STAGE 7 STEP B.
  // ⭐ LADDER ROW 1.9 (2026-09-03, T20, register §1.-301): the three M6-STEP-B legs read their
  // gaps at (-1). Production's ih_hat (au_pac.mod:2192) reads EVERY regressor at (-1) --
  // uc_h_gap(-1), hd_gap(-1), ph_gap(-1) beside the a_ih_pnew leg that row 2.3b already ported
  // at (-1); AU_IH_O reads AU_ELS_L(-1). TIMING ONLY: the static composite FORM stays (row 1.4,
  // T2), the belief form AU_IH_HAT is untouched, the dbase history stays the belief form (Zimic;
  // Check H's ZIMIC row on this target is OWNED by this row), and dwelling.m's CONTROL 2.3b-C3
  // evaluates the LAGGED live law so it still measures the law the joint model runs.
  // ⭐ ROW SP.L2 (R264/R265, register §1.-882): the live target IS the composite the PAC expectation forecasts -- the ECB-BASE structure
  // (WP 2315 eq. 14), as ROW SP.K4b did for business investment. The four legs above (user cost, dwellings per head, house price, new-dwelling
  // relative price) are no longer in the live law: on AU data (SP.L2 Tier 0) the composite fits as well (BIC -696.63 vs -696.70), uc/ph/pnew are
  // insignificant and dwellings per head is significant and WRONG-signed (-9.9, t -3.5; R265). The rate reaches dwellings through the belief's
  // rate and inflation gaps, house prices through the capital-gains leg au_ih_ceg. [superseded 2026-10-16, row SP.L2] the live line was
  //   AU_IH_O + au_ih_uc*AU_UC_H_GAP(-1) + a_ih_hd_w*AU_HD_GAP(-1) + au_ih_ph*AU_PH_GAP(-1) - au_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100)
  AU_IH_TARGET_tmp = AU_IH_O + au_ih_hat_w*AU_IH_HAT;

  // The PAC host. The b3_ih-analogue short-run demand leg is kept and ESTIMATED:
  // production carries b3_ih*(yhat_au - yhat_au(-1)) = 0.2179 on the change in the
  // output gap; AUSPAC's object is GDP GROWTH, a different object (no potential),
  // disclosed. ⚠ [superseded 2026-08-28, M6 STAGE 7 STEP C] this read "Production's c_eg*dln_ph
  // and kappa_ih_pop*dln_pop_bar legs need a house-price index and a population trend and are
  // NOT ported". ⭐ c_eg*dln_ph(-1) IS PORTED NOW, as au_ih_ceg on AU_DLN_PH: P69 cleared the
  // data and STEP A built the state. kappa_ih_pop is ported as au_ih_pop (on AU_POP_L growth,
  // an actual where production reads the trend — that difference is still disclosed).
  // P61 (R3): production's host (au_pac.mod:2186) — b0_ih/b1_ih (b2_ih = 0), b3_ih on the
  // aggregate gap CHANGE (replaces AUSPAC's GDP-growth leg au_ih_dy, retired at 0), and
  // kappa_ih_pop on population growth as a HOST regressor (production reads the TREND
  // dln_pop_bar; AUSPAC's AU_POP_L growth is actual — disclosed). ⚠ [superseded 2026-08-28]
  // this said "c_eg*dln_ph(-1) and b_ph_ih: dead". ⭐ c_eg IS LIVE (0.5481) AND NOW PORTED —
  // calling it "dead" confused "AUSPAC cannot build it" with "production does not use it",
  // and only b_ph_ih is actually zero in the compiled model. ⚠ [superseded 2026-08-27] this line also said "no house-price series (S-3)";
  // P69 CLEARED that data (SCOPING_P69_DATA.md: data/house_price_spliced_ext.csv, 267 obs,
  // 1959Q3-2026Q1, zero blanks). The house-price legs are UNPORTED, not UNAVAILABLE, and P69's
  // own open question is the dwelling DEFLATOR (p_IH_level - p_C_level), not the price index.
  [name='AU_DWL_PAC']
  diff(log(AU_IH)) = au_ecm_pac_ih*(AU_IH_TARGET(-1) - log(AU_IH(-1)))
  + au_ih_pac_L1*diff(log(AU_IH(-1)))
  + pac_expectation(pac_ih)
  // ⭑ M5 STEP E: THIS LEG CORRECTLY STAYS ON AU_Y_GAP. Production's :2186 is
  // b3_ih*(yhat_au - yhat_au(-1)) -- the AGGREGATE gap -- and au_ih_ygap_sr = b3_ih with NO
  // /w_qn_nm fold (dwelling.m:30). The absent fold is the signature: the four legs that DO
  // carry it read yhat_nm_dem, these two do not. A global rename would be a category error.
  + au_ih_ygap_sr*diff(AU_Y_GAP)
  + au_ih_pop*diff(AU_POP_L)
  + au_ih_dy*diff(log(AU_YER))
  // ⭑⭑⭑ M6 STAGE 7 STEP C — production's CAPITAL-GAINS MOMENTUM leg, c_eg*dln_ph(-1)
  // (au_pac.mod:2186). It was previously listed in this block as NOT PORTED alongside
  // kappa_ih_pop, on the ground that it "needs a house-price index"; P69 cleared that data on
  // 2026-08-27 and STAGE 7 STEP A built AU_DLN_PH, so the leg is UNPORTED-no-longer.
  // ⛔ NO BRIDGE: diff(log(AU_IH)) is FRACTION, production's dln_ph is FRACTION (its own
  // comment at :3204 says so) and AU_DLN_PH is the same object, so c_eg carries 1:1.
  // ⚠ IT IS THE SAME NUMBER AS c_eg_h (0.5481), which appears in uc_h_gap as the expected
  // capital gain — production carries the coefficient under TWO names for the two places the
  // same expectation enters. Both are READ separately from model_object.json, never shared,
  // so if production ever splits them AUSPAC follows without an edit.
  // ⛔ b_ph_ih's Tobin-Q leg is STILL NOT PORTED and is now the ONLY absent host leg: it is
  // ZERO in the compiled model (b_ph_ih = 0, zeroed when the relative-price channel moved to
  // the target) AND [superseded 2026-09-03, ladder row 2.3a: "one of its two objects, p_IH_level - p_C_level,
  // does not exist in AUSPAC" -- BOTH now exist as AU_P_IH_L and AU_P_C_L in prices.mod [IH]; what
  // remains true is that b_ph_ih = 0 in the compiled model, which alone licenses the drop].
  // §6 trap 11 licenses DROPPING rather than writing out precisely when both conditions hold.
  + au_ih_ceg*AU_DLN_PH(-1)
  + res_AU_IH;

  // The O-target's structural equation: desired dwelling capital scales with EFFECTIVE
  // TREND LABOUR SUPPLY at unit elasticity, read at a lag. §1.-77 — the header used to
  // say "matching production's ln_Leff_cyc(-1)" while the equation read observed GDP,
  // which is a comment claiming a port that had not been made. It is made now.
  // Production: ih_hat = rho*ih_hat(-1) + ln_Leff_cyc(-1)*a_ih_y + ... with
  // a_ih_y = 1 - rho_ih_aux = 0.3010 EXACTLY, i.e. a unit long-run elasticity
  // (au_pac.mod:2192), and its own comment is explicit about why it is the EXOGENOUS
  // labour trend and not capital-inclusive potential: "housing chased its own capital
  // -> +1.43 overshoot". AU_ELS_L is AUSPAC's ln_Leff_cyc analogue — trend efficiency
  // x trend employment x trend hours, with the NAIRU margin live inside it.
  [name='AU_DWL_TARGET', rename='AU_IH_tmp->AU_IH_O']
  AU_IH_tmp = au_dwl_tar_const + au_dwl_scale*AU_ELS_L(-1) + res_AU_IH_O;

  // ======================================================================
  // ⭑⭑⭑ M6 STAGE 7 STEP A — PRODUCTION'S HOUSE-PRICE / USER-COST CHAIN.
  // Every coefficient READ from model_object.json by dwelling.m. See the declaration block
  // for why this is seven equations and not twelve (beta_phy = beta_phuc = beta_rent_ph = 0)
  // and for the a_ih_uc correction to CLAUDE.md.

  // ⭐ R367 (register §1.-1059): AU_TAU_PROP_GAP (au_pac.mod:3432, the property/land-tax rate gap) is DELETED with AU_UC_H_GAP, its only reader.

  // au_pac.mod:3352 — stamp-duty rate gap. Exogenous AR(1), FRACTION (it enters ph_eq
  // against theta_stamp beside theta_uc*uc_trend, which is fraction by its own /100).
  [name='AU_TAU_STAMP_GAP']
  AU_TAU_STAMP_GAP = au_rho_tau_stamp*AU_TAU_STAMP_GAP(-1) + res_AU_TAU_STAMP_GAP;

  // au_pac.mod:3441 — trend real user cost: a slowly-reverting accumulator of the real-rate
  // gap. ⛔ THE /100 IS PRODUCTION'S OWN AND IS THE ONE BRIDGE HERE: AU_I_GAP and AU_PI_GAP
  // are PERCENT (%/q, build_dbase.m:76 and :286, matching production's i_gap and pi_au_gap)
  // and uc_trend is FRACTION. Dropping it would be a 100x error; adding a second would too.
  [name='AU_UC_TREND']
  AU_UC_TREND = au_rho_uc_tr*AU_UC_TREND(-1)
              + (1 - au_rho_uc_tr)*((AU_I_GAP(-1) - AU_PI_GAP(-1))/100)
              + res_AU_UC_TREND;

  // au_pac.mod:3436 — the house-price LEVEL fundamentals target. ⭐ THE THREE ZERO LEGS ARE
  // NOT WRITTEN, AND THAT IS THE ONE PLACE IN THIS STEP WHERE §6 TRAP 11 DOES NOT APPLY:
  // a structural zero is written out and asserted ONLY when BOTH its objects exist, and
  // beta_phy's three income gaps, beta_phuc's uc_h_gap-at-lag and beta_rent_ph's
  // p_Qdw_level are NOT ALL IN THE AUSPAC (wt_H_real_gap, tr_H_real_gap, prop_H_real_gap and
  // p_Qdw_level are unported STAGE-7 rows). dwelling.m asserts all three are zero in the
  // COMPILED PRODUCTION MODEL, so if production ever turns one on this block breaks loudly.
  // ⛔ IDENTITY, NO RESIDUAL: ph_eq is a definition, and a residual would let it drift off it.
  [name='AU_PH_EQ']
  AU_PH_EQ = - au_theta_uc*AU_UC_TREND(-1) - au_theta_stamp*AU_TAU_STAMP_GAP(-1);

  // au_pac.mod:3205 — REAL house-price growth. FRACTION class (production's own comment:
  // "alpha_ph_r is pp-on-pp; the real-rate gap is percent-class, dln_ph fraction-class"),
  // which is why the rate forcing carries an explicit /100 and the hd/EC legs do not.
  // ⭐ alpha_ph_y = 0 IS WRITTEN OUT AND ASSERTED, unlike ph_eq's three: AU_Y_GAP EXISTS in
  // this block, so §6 trap 11 applies in full and the leg is carried at its true weight.
  [name='AU_DLN_PH']
  AU_DLN_PH = au_rho_ph*AU_DLN_PH(-1)
            + au_alpha_ph_y*AU_Y_GAP(-1)
            + au_alpha_ph_r*((AU_I_GAP(-1) - AU_PI_GAP(-1))/100)
            - au_lambda_ph*(AU_PH_GAP(-1) - AU_PH_EQ(-1))
            + au_alpha_ph_hd*AU_HD_GAP(-1)
            + res_AU_DLN_PH;

  // au_pac.mod:3210 — a clean RW accumulator; the -lambda_ph term in AU_DLN_PH supplies the
  // reversion (effective root 1 - au_lambda_ph = 0.887 at the compiled au_lambda_ph 0.1129; [superseded, corrected 2026-11-29, register 1.-1222] "0.816", the reference's value).
  // ⛔ IDENTITY, NO RESIDUAL. This is what forces AUSPAC's constructed history to satisfy
  // the accumulation exactly, and it is the reason AU_DLN_PH's history is built as
  // diff(AU_PH_GAP) rather than the two being constructed independently (§6 trap 2).
  [name='AU_PH_GAP']
  AU_PH_GAP = AU_PH_GAP(-1) + AU_DLN_PH;

  // ⭐ R367 (register §1.-1059): AU_UC_H_GAP (au_pac.mod:3428, the composite housing user-cost gap) is DELETED: no equation of the joint model read it
  // since R263-R266 repointed the live target to AU_IH_O + au_ih_hat_w*AU_IH_HAT. [superseded] AU_UC_H_GAP = (AU_I_LH - au_lh_anchor - AU_PITAR_EFF)/100
  // - AU_PI_GAP/100 + AU_TAU_PROP_GAP - au_c_eg_h*AU_DLN_PH(-1).
  // ======================================================================


  // ⭐ R367 (register §1.-1059): AU_DLN_IH_L1 (au_pac.mod:2816, dln_ih_1) is DELETED: no equation read it. [superseded] AU_DLN_IH_L1 = 100*diff(log(AU_IH(-1)));

  // ⭑ M6 STAGE 7 STEP F (au_pac.mod:2539/:2541): the DWELLING-SERVICES deflator, re-sequenced
  // into STAGE 7 under trap 16 -- its nearest live reader is ph_eq, which landed in this block
  // at STEP A. rho_pdw and phi_w_pdw PORTED and asserted to 1e-12; no bridge, percent on percent.
  // ⚠ INERT AND SAID SO: ph_eq's beta_rent_ph is EXACTLY ZERO (§1.-196), so nothing in AUSPAC
  // reads these two today. They are carried because the object is real and cheap, and because an
  // absence here would be the silent kind -- the AU_S_BAR / piQ_phil_rep adjudication again.
  [name='AU_PI_Q_DW']
  // ⭐ ROW R426 (ruling R426, register §1.-1157): the law is written in the RELATIVE price, so the dwelling VA price follows the market VA price level one for one (row
  // WP3 made that level drift after every shock; Check RP read the dwelling price staying on its trend path). diff(AU_PQ_NM_CYC) is the
  // market's detrended inflation, the same detrending as AU_PI_Q_DW. rho ESTIMATED on the relative series (pdw_ols), phi IMPOSED 0 (R420).
  // [superseded 2026-11-08, R426] AU_PI_Q_DW = au_rho_pdw*AU_PI_Q_DW(-1) + au_phi_w_pdw*AU_PIW_GAP + res_AU_PI_Q_DW (anchored on the trend path).
  AU_PI_Q_DW = diff(AU_PQ_NM_CYC) + au_rho_pdw*(AU_PI_Q_DW(-1) - diff(AU_PQ_NM_CYC(-1))) + au_phi_w_pdw*AU_PIW_GAP + res_AU_PI_Q_DW;

  // ...and its cumulated LEVEL. A residual-free accumulator, ported verbatim.
  [name='AU_P_QDW_LEVEL']
  AU_P_QDW_LEVEL = AU_P_QDW_LEVEL(-1) + AU_PI_Q_DW;

end;

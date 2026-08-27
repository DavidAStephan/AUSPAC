// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin dwelling investment (register §1.-73 Step 4, second block).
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
// WHICH LIVE LEG THE TWIN CAN CARRY, and the one substitution it needs. Of the four
// live legs, three (hd_gap, ph_gap, the new-dwelling relative price) need a housing
// stock, a house-price index and an IH deflator; the bridge has none of them, so
// they are DISCLOSED ABSENCES that close when the housing block migrates. The
// fourth, uc_h_gap, is
//   uc_h_gap = (i_lh - (i_ss + (1-omega_lh)*tp_ss + spread_lh))/100 - pi_au_gap/100
//              + tau_prop_gap - c_eg_h*dln_ph(-1)                (au_pac.mod:3426)
// i.e. a REAL HOUSING-LOAN RATE gap. The twin carries AU_I_GAP, the real cash-rate
// gap. That substitution is tighter here than the analogous one in the business
// block: Australian mortgages are predominantly variable-rate and priced off the
// cash rate, so the policy rate is the housing user cost's own driver rather than a
// distant relative. What is dropped with it is the property-tax lever and the
// capital-gains term.
//
// CONSEQUENCE WORTH RECORDING, AND ITS TAIL IS CORRECTED AT §1.-97. This made dwelling
// investment the FIRST twin block with a live policy-rate channel into investment: the
// §1.-72 parity leg found the twin had none — mining's target is commodity-only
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
// i.e. a UNIT long-run elasticity. ⚠ This paragraph said "the twin has no supply block,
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
// ⚠ AU_I_GAP IS NO LONGER DECLARED HERE. The SHARED BELIEF CORE supplies it, with
// production's real b_i_gap law (au_pac.mod:2097) instead of the bare AR(1) this block
// used to carry. See the include below.
;

// ---- THE SHARED BELIEF CORE (register 1.-173): 88 % of the belief layer is the SAME 19
// states rebuilt six times, so it is built ONCE and included. GENERATED from the compiled
// production model by dd_twin/aux/make_belief_core.py -- never edited here.
@#include "belief_core_decl.inc"


varexo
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
a_ih_uc_w
a_ih_hd_w
au_ih_ygap_sr
au_ih_pop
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
// WALL 6 (the twin-side zero-loaded-channel guard) can read it, as it does for every other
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
a_ih_uc_w    = -0.004966;

// ⚠⚠ THE SCARCITY WEIGHT, AND IT CARRIES **NO** BRIDGE — WHICH IS THE POINT (§1.-96;
// rule research/dd_twin_ih_port_2026-08-22/DECISION_RULE.md). Production loads
// a_ih_hd*hd_gap at a_ih_hd = 0.301 (au_pac.mod:2192), and hd_gap is FRACTION class:
// an accumulation of log differences. The twin's AU_HD_GAP is the same construction on
// the twin's own dwelling stock, so the loading ports at its face value. Contrast
// a_ih_uc_w three lines up, which DOES carry a /100 because AU_I_GAP is PERCENT class.
// Two ll components, two unit classes, each bridge visible at its own weight — the
// two-unit-class doctrine, and precisely where this block could acquire a silent 100x.
//
// ⚠ RAW AND LAGGED, NOT PV-ANCHORED, and that is read from the compiled model rather
// than assumed: the live target carries `a_ih_hd*hd_gap(-1)` with no present-value
// operator, unlike consumption's `a_c_yh*pv_yh` (au_pac.mod:2140). Inventing a PV anchor
// here would be the exact MIRROR of §1.-90's error, which read a companion-space
// encoding where the live model has a PV. The compiled model is authoritative in both
// directions.
a_ih_hd_w    = 0.301;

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
  // ⚠ AU_I_GAP and AU_HD_GAP remain COMPANION MEMBERS — they predict, they just no longer
  // decompose the target.
  component AU_IH_HAT;
    auxname pe_ih_hat;
    kind ll;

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
  // belief/realized wedge is the twin's established convention (§1.-72), not an
  // oversight: agents perceive a persistent scarcity process, the economy generates it
  // from its own building. The AR is ESTIMATED (a speed), while au_rho_hd in the
  // realized law is PORTED (a theory-side persistence) — the coefficient policy applied
  // to the two objects separately, and the gap between them is a measured, reported
  // number in the block report rather than an assumption.
  [name='AU_HD_GAP']
  AU_HD_GAP = au_hd_gap_ar_L1*AU_HD_GAP(-1) + res_AU_HD_GAP;

  // ⭑ production's var_ih (aux_housing_inv.mod:171), VERBATIM in the twin's namespace:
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
  // (aux_housing_inv.mod:110). The twin already carries the identical number by a second route --
  // a_ih_uc_w = a_ih_uc/100 = -0.004966 -- the same object twice. Omitting them was a PORT ERROR;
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
  // AU_YHAT_DW_GAP the twin had nowhere to put three of the four legs, so it loaded the whole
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
            // block's |h| -- the second-largest share in the twin. NO weight changes: the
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
  AU_IH_TARGET_tmp = AU_IH_O + a_ih_uc_w*AU_I_GAP + a_ih_hd_w*AU_HD_GAP;

  // The PAC host. The b3_ih-analogue short-run demand leg is kept and ESTIMATED:
  // production carries b3_ih*(yhat_au - yhat_au(-1)) = 0.2179 on the change in the
  // output gap; the twin's object is GDP GROWTH, a different object (no potential),
  // disclosed. Production's c_eg*dln_ph and kappa_ih_pop*dln_pop_bar legs need a
  // house-price index and a population trend and are NOT ported.
  // P61 (R3): production's host (au_pac.mod:2186) — b0_ih/b1_ih (b2_ih = 0), b3_ih on the
  // aggregate gap CHANGE (replaces the twin's GDP-growth leg au_ih_dy, retired at 0), and
  // kappa_ih_pop on population growth as a HOST regressor (production reads the TREND
  // dln_pop_bar; the twin's AU_POP_L growth is actual — disclosed). c_eg*dln_ph(-1) and
  // b_ph_ih: dead. ⚠ [superseded 2026-08-27] this line also said "no house-price series (S-3)";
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
  + res_AU_IH;

  // The O-target's structural equation: desired dwelling capital scales with EFFECTIVE
  // TREND LABOUR SUPPLY at unit elasticity, read at a lag. §1.-77 — the header used to
  // say "matching production's ln_Leff_cyc(-1)" while the equation read observed GDP,
  // which is a comment claiming a port that had not been made. It is made now.
  // Production: ih_hat = rho*ih_hat(-1) + ln_Leff_cyc(-1)*a_ih_y + ... with
  // a_ih_y = 1 - rho_ih_aux = 0.3010 EXACTLY, i.e. a unit long-run elasticity
  // (au_pac.mod:2192), and its own comment is explicit about why it is the EXOGENOUS
  // labour trend and not capital-inclusive potential: "housing chased its own capital
  // -> +1.43 overshoot". AU_ELS_L is the twin's ln_Leff_cyc analogue — trend efficiency
  // x trend employment x trend hours, with the NAIRU margin live inside it.
  [name='AU_DWL_TARGET', rename='AU_IH_tmp->AU_IH_O']
  AU_IH_tmp = au_dwl_tar_const + au_dwl_scale*AU_ELS_L(-1) + res_AU_IH_O;

end;

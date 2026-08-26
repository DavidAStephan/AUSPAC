// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin non-mining business investment (register §1.-70 Step 4, first block).
//
// THIS ONE *IS* DESIGN II, AND THAT IS THE POINT OF THE PER-BLOCK RULING (§1.-72).
// Production's target is
//     ib_hat = rho_ib_aux*ib_hat(-1)
//            + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib
// with sigma_nm = 0.5366 (checked against the compiled model). Unlike mining's
// sigma_ibm = 0, this loading is LIVE, so the target genuinely carries stationary
// gap content and a composite target is the faithful form:
//   * kind-dd component — the trending scale of desired capital;
//   * kind-ll component — the user-cost gap, at the imposed sigma_nm weight.
// The precondition the §1.-72 ruling sets is exactly this check: read the
// target's gap loadings off the COMPILED model before choosing the form.
//
// WHAT IS SUBSTITUTED, DISCLOSED. Production's scale driver is ln_QN_nm_cyc — the
// de-drifted non-market POTENTIAL output, a production-function object. ⚠ THIS
// PARAGRAPH SAID "the twin has no supply block, so the O-target here is an accelerator
// on OBSERVED GDP" [superseded] — DOUBLY stale and corrected at §1.-99's follow-up:
// §1.-75/-76 built the supply block, and §1.-77 moved this very O-target off observed
// GDP onto AU_ELS_L (argued at length at the O-target equation below, which is where the
// two halves of this file stopped agreeing). What survives is the elasticity, IMPOSED at
// 1 (the CES/theory value production also imposes). Found by Check T CLASS C. That
// substitutes actual for potential output: the twin's investment target therefore
// inherits demand cycles that production's does not, and the difference closes when
// the supply side migrates. Production's rKB_hat is a real WACC (10y + corporate
// spreads + depreciation + the relative price of capital); AU_RKB_GAP is a real 10y
// gap. Both substitutions are pilot-only and neither is tuned.
//
// The scale driver is read at a LAG, and so is the accelerator leg. ⚠ THE SENTENCE
// THAT STOOD HERE — "the §1.-77 accelerator leg au_binv_ygap*AU_Y_GAP is
// CONTEMPORANEOUS, as production's b3_ib*yhat_au is" — WAS WRONG TWICE and is
// corrected rather than left to be quoted: the leg was LAGGED, not contemporaneous,
// and production's object is the CHANGE in the gap, not its level. Both errors are
// unpicked at the host equation below, where the second one turned out to matter a
// great deal.

@#define pac_params = ["au_beta_discount_binv", "au_ecm_pac_binv", "au_ib_nm_pac_L1", "au_binv_ygap"]
@#define pac_vals   = [0.98, 0.15, 0.10, 0.30]

eparams_b = struct();
@#for i in 2:length(pac_params)
eparams_b.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_IB_NM
AU_IB_NM_O
AU_IB_NM_tmp
AU_IB_NM_TARGET
AU_RKB_GAP
AU_DLN_IB1
AU_Q_GAP
;

varexo
AU_Y_GAP
// ⚠ AU_YER is GONE from this block as of §1.-77 and its absence is the point: the scale
// driver moved from observed GDP to effective trend labour supply, so nothing here reads
// realised output any more. Dynare enforces this — a declared-but-unread exogenous is a
// hard preprocessor ERROR ("AU_YER not used in model block"), a free liveness check.
AU_ELS_L
AU_KB
res_AU_IB_NM
res_AU_IB_NM_O
res_AU_RKB_GAP
;

parameters
au_ib_nm_o_drift
au_ib_nm_o_ar_L1
au_rkb_ar_L1
au_binv_tar_const
@#for el in pac_params
@{el}
@#endfor

au_binv_scale
sigma_nm_w
au_ib_nm_pac_L2
au_binv_kacc
au_theta_kq
au_uc_k_ss
au_q_gap_launch
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_ib_nm_o_drift = 0.005;
au_ib_nm_o_ar_L1 = 0.30;
au_rkb_ar_L1     = 0.90;
au_binv_tar_const = 0.0;

// IMPOSED target coefficients (coefficient policy), both disclosed:
//  * unit accelerator elasticity of desired capital to the scale variable — the
//    CES value production imposes on ln_QN_nm_cyc inside ib_hat;
//  * the user-cost weight. Production loads -sigma_nm*rKB_hat, and rKB_hat is a
//    FRACTION (au_pac.mod:287) whose law is
//        rKB_hat = rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100)   (:2153)
//    with a_rKB_uc = 100*(1 - rho_rKB_aux)/uc_k_ss DERIVED (:4004). The 100 in that
//    numerator CANCELS the visible /100, so the long-run object is
//        rKB_hat = uc_k_gap / uc_k_ss                (uc_k_ss = 2.4739 %/q)
//    i.e. a PROPORTIONAL user-cost gap, d ln(uc_k) — the only object a dimensionless
//    CES elasticity may multiply. AU_RKB_GAP reaches this equation in PERCENT PER
//    QUARTER (data/build_dbase.m:29,145), so it is the analogue of uc_k_gap and the
//    bridge is /uc_k_ss, NOT /100.
//    ⭑ P67C (2026-08-25, DECISION_RULE_P67C.md): this bridge WAS /100, which
//    understated every CES user-cost loading by 100/uc_k_ss = 40.42x and is the named
//    cause of the §1.-79 D2 weak-rate-channel debt. [superseded] -0.005366.
au_binv_scale = 1.0;
sigma_nm_w    = -0.216903781;   // = -sigma_nm/uc_k_ss; SET by business_inv.m from model_object.json
// P62 (R3) placeholders, set by business_inv.m from model_object.json:
au_ib_nm_pac_L2 = 0.11;     // b2_ib
au_binv_kacc    = 0.05;     // lambda_kacc
au_theta_kq     = 0.8255;   // theta_kq
au_uc_k_ss      = 2.4739;   // uc_k_ss — the CES bridge divisor (P67C); NEVER 100
au_q_gap_launch = 0;        // the q-gap's launch value (re-centring constant, P57 class)

// The companion. TREND ENTRY: the O-target's GROWTH is the member and the
// component is kind dd (hVectors.m:60-64). AU_YER is NOT a companion member — it is
// the O-target's only trending driver, and an O-target plus its single driver are
// the same series up to an affine map, which is what made `sur` singular on the
// mining block (§1.-72).
var_model(model_name = esat_binv, eqtags = ['AU_IB_NM_O', 'AU_RKB_GAP']);

pac_model(auxiliary_model_name = esat_binv, discount = au_beta_discount_binv, model_name = pac_binv);

pac_target_info(pac_binv);
  target AU_IB_NM_TARGET;
  auxname_target_nonstationary AU_IB_NM_TARGET_ns;

  component AU_IB_NM_O;
    auxname pe_ibnm_o;
    kind dd;
    growth diff(AU_IB_NM_O(-1));

  component AU_RKB_GAP;
    auxname pe_rkb;
    kind ll;

end;

model;

  // Perceived law of the trending scale target: AR(1) in growth, so the companion
  // member is the growth state and kind dd is the taxonomy-consistent pairing.
  [name='AU_IB_NM_O']
  diff(AU_IB_NM_O) = au_ib_nm_o_drift + au_ib_nm_o_ar_L1*diff(AU_IB_NM_O(-1)) + res_AU_IB_NM_O;

  // Perceived law of the user-cost gap.
  [name='AU_RKB_GAP']
  AU_RKB_GAP = au_rkb_ar_L1*AU_RKB_GAP(-1) + res_AU_RKB_GAP;

  // The COMPOSITE target: trending desired scale plus the user-cost gap.
  // Components only (the target equation admits nothing else).
  [name='AU_IB_NM_TARGET']
  AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP;

  // The PAC host.
  // ⚠ THE DEMAND ACCELERATOR LIVES IN THE HOST, NOT IN THE TARGET, AND §1.-77 PUTS IT
  // WHERE PRODUCTION PUTS IT. Production's host is
  //     dln_ib = b0_ib*(ib_hat(-1) - ln_ib_level(-1)) + b1_ib*d(-1) + b2_ib*d(-2)
  //              + pac_expectation(pac_ib_nm) + b3_ib*yhat_au + eps_ib
  // (au_pac.mod:2229ff) — the OUTPUT GAP enters as a SHORT-RUN host leg at b3_ib = 0.69,
  // while the TARGET carries only the trend and the user cost. The twin had no output
  // leg at all: its accelerator was smuggled into the O-target as observed GDP, which
  // §1.-72 recorded approvingly as "the twin's response DOES come through the
  // ACCELERATOR". Moving the target driver to the trend at §1.-77 therefore REMOVED that
  // channel and business investment's monetary response collapsed from -0.0176% to
  // -0.0010%. That is the regression this leg repairs, and it repairs it in the right
  // place: trend in the target, actual in the short-run leg — the §1.-76 rule, now
  // applied to a third block. The coefficient is ESTIMATED (a speed), with production's
  // CALIBRATED b3_ib = 0.69 printed beside it as a comparator.
  //
  // ⚠⚠⚠ §1.-78 CORRECTS §1.-77 ON THE FORM OF THIS LEG, AND IT IS A LEVEL-IN-A-GROWTH-
  // EQUATION DEFECT — THE CLASS PRODUCTION ITSELF RETIRED. §1.-77 shipped
  // `au_binv_ygap*AU_Y_GAP(-1)`, the LEVEL of the output gap, and disclosed one
  // deviation from production: the LAG. That was the wrong deviation to name.
  // Production's business-investment host reads
  //     + ((yhat_nm_dem(-1) - yhat_nm_dem(-2))/w_qn_nm)*b3_ib        au_pac.mod:2231
  // — the CHANGE in the gap, lagged. Its DWELLING host reads b3_ih*(yhat_au -
  // yhat_au(-1)) (:2185), contemporaneous but still a CHANGE. §1.-77 read the dwelling
  // host's timing and the wrong host's object, and shipped a level.
  //
  // au_pac.mod:2185 states the doctrine in production's own words, about the leg it
  // retired for exactly this reason: "in a growth equation a level gap implies a
  // long-run level effect OUTSIDE the target". Here that closes a POSITIVE FEEDBACK
  // LOOP — a persistently positive output gap gives permanently faster investment
  // growth, which raises GDP, which widens the gap — and the demand identity carries
  // it round.
  //
  // ⚠ THE PATH-B `std::optional` ABORT FIRES ON `(AU_Y_GAP(-1) - AU_Y_GAP(-2))` IN A
  // PAC HOST, AND IT HAS NOTHING TO DO WITH LOGS. §1.-73 recorded the trigger as "two
  // `diff(log(.))` terms combined with + or -"; that description is too narrow. AU_Y_GAP
  // is a plain level variable with no unary operator anywhere in the term, and the
  // preprocessor still aborts on the unguarded dereference
  // (`optional:1179 ... Assertion 'this->_M_is_engaged()' failed`). The `diff()`
  // OPERATOR form below is mathematically identical and compiles — the same shape of
  // workaround §1.-73 found for the log case, so the rule generalises to: WRITE THE
  // DIFFERENCE WITH `diff()`, NEVER AS AN EXPLICIT TWO-LAG SUBTRACTION, ANYWHERE IN A
  // PAC HOST.
  //
  // MEASURED, on the shipped model by parameter override alone, before the change
  // (T_valid = the last quarter the no-shock baseline keeps every demand share inside
  // [0.5x, 2x] of its launch value, tot_parking's own definition):
  //     import elasticity   accelerator   T_valid
  //     1.6407 (free)       LEVEL          132
  //     1.0    (imposed)    LEVEL           34
  //     1.6407 (free)       OFF            162
  //     1.0    (imposed)    OFF            163
  // Read the last two rows first: WITH THE LOOP CUT, THE IMPORT ELASTICITY BARELY
  // MATTERS (162 vs 163). The elasticity only looks decisive because it sets how much
  // demand LEAKS out of the loop — the over-unit elasticity was DAMPING an instability
  // that this leg creates, not causing one. §1.-77 named the estimated elasticity "the
  // single largest contributor" to the degenerate baseline; that attribution is
  // REFUTED by this table.
  //
  // The fix is a PORT, not a tuning: production's own object, at production's own lag.
  // P62 (R3): production's host (au_pac.mod:2231). The second lag is a DECLARED state
  // (the P60 lesson: the inversion harness cannot build a lag auxiliary deeper than two
  // quarters); the accelerator is b3_ib/w_qn_nm on the gap CHANGE the twin already reads;
  // the Tobin-q leg is lambda_kacc on AU_Q_GAP = effective labour - theta_kq*(user cost)
  // - log capital, RE-CENTRED at launch (a constant, no economics — P57's fix for the
  // level-cold-init class). AU_RKB_GAP/au_uc_k_ss <-> rKB_hat is this block's bridge
  // (P67C; it was /100 and that was a 40.42x understatement — see the sigma_nm_w note
  // above and DECISION_RULE_P67C.md §2). theta_kq is a dimensionless CES elasticity, so
  // what it multiplies MUST be a proportional user-cost gap.
  // ⚠ THE SAME BRIDGE IS BUILT TWICE — here and in business_inv.m's q_raw on the dbase.
  // They change together or the launch constant and au_binv_kacc decouple.
  // ⚠ AU_KB is TOTAL business capital; production's ln_K_nm is non-mining.
  [name='AU_DLN_IB1']
  AU_DLN_IB1 = diff(log(AU_IB_NM(-1)));
  [name='AU_Q_GAP']
  AU_Q_GAP = AU_ELS_L - au_theta_kq*AU_RKB_GAP/au_uc_k_ss - log(AU_KB) - au_q_gap_launch;

  [name='AU_BINV_PAC']
  diff(log(AU_IB_NM)) = au_ecm_pac_binv*(AU_IB_NM_TARGET(-1) - log(AU_IB_NM(-1)))
  + au_ib_nm_pac_L1*diff(log(AU_IB_NM(-1)))
  + au_ib_nm_pac_L2*AU_DLN_IB1(-1)
  + pac_expectation(pac_binv)
  + au_binv_ygap*diff(AU_Y_GAP(-1))
  + au_binv_kacc*AU_Q_GAP(-1)
  + res_AU_IB_NM;

  // The O-target's structural equation: desired capital scales with EFFECTIVE TREND
  // LABOUR SUPPLY at unit elasticity, read at a lag. §1.-77 — the driver was OBSERVED
  // GDP until then, which left the twin with NO channel by which a supply-side shift
  // could reach demand; that is what made its NAIRU-shock response wrong-signed on all
  // seven certified legs (§1.-76 cutover package).
  //
  // ⚠⚠ WHY AU_ELS_L AND NOT AU_YSTAR_L, WHICH IS WHAT PRODUCTION'S EQUATION USES.
  // Production's live target is
  //     ib_hat = rho*ib_hat(-1) + (1-rho)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1))
  // (au_pac.mod:2147), and ln_QN_nm_cyc is CAPITAL-INCLUSIVE potential output
  // (dln_y_star_nm carries alpha_nm*dln_k_nm, :2425). That form WAS TRIED HERE FIRST and
  // MEASURED TO DESTABILISE THE TWIN'S BASELINE: with AU_YSTAR_L as the driver, business
  // investment's share of GDP passes twice its launch value by Q128 and reaches 13x by
  // Q520, dragging imports with it (M/Y 0.238 -> 13.2). The reason is a missing
  // restriction, not a wrong driver — production ties the investment FLOW to the capital
  // STOCK through the BGP loading dln_k = (1-delta-g)dln_k(-1) + (delta+g)(dln_ib - g_ib)
  // (:2364), so its deepening loop has a fixed point. The twin's PAC host drives an
  // investment FLOW toward a LEVEL target with no I/K restriction anywhere, so the same
  // driver compounds instead of converging. Porting the driver without the closure is a
  // HALF-PORT, and the measurement is what showed it.
  //
  // So the twin uses the EXOGENOUS effective-labour trend — which is the form
  // production's OWN COMMENT describes as the FR-BDF fix: "ib_hat keys off THIS
  // (exogenous) instead of potential, so capital can't chase its own output contribution
  // -> the deepening loop is broken (k*->0)" (:2489), and which production DID apply to
  // ih_hat (:2192) and ib_m_hat (:2389). ⚠ That comment does NOT describe the ib_hat
  // equation as compiled; the discrepancy is a PRODUCTION READING flagged in register
  // §1.-77 and nothing in dynare/ was touched. The twin follows the documented design
  // intent here because the compiled alternative is measurably unusable without a
  // stock-flow closure the twin has not got — and that closure is a NAMED DEBT.
  [name='AU_BINV_TARGET', rename='AU_IB_NM_tmp->AU_IB_NM_O']
  AU_IB_NM_tmp = au_binv_tar_const + au_binv_scale*AU_ELS_L(-1) + res_AU_IB_NM_O;

end;

// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC non-mining business investment (register §1.-70 Step 4, first block).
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
// PARAGRAPH SAID "AUSPAC has no supply block, so the O-target here is an accelerator
// on OBSERVED GDP" [superseded] — DOUBLY stale and corrected at §1.-99's follow-up:
// §1.-75/-76 built the supply block, and §1.-77 moved this very O-target off observed
// GDP onto AU_ELS_L (argued at length at the O-target equation below, which is where the
// two halves of this file stopped agreeing). What survives is the elasticity, IMPOSED at
// 1 (the CES/theory value production also imposes). Found by Check T CLASS C. That
// substitutes actual for potential output: AUSPAC's investment target therefore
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

// ⭐ ROW SP.K4 (R242-R244, register §1.-857/-858): the native NLS frees au_binv_df (FR-BDF 2026's accelerator) in place of au_binv_ygap.
@#define pac_params = ["au_beta_discount_binv", "au_ecm_pac_binv", "au_ib_nm_pac_L1", "au_binv_df"]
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
AU_IB_NM_TARGET_tmp
AU_RKB_GAP
AU_DLN_IB1
AU_Q_GAP
// The block's OWN target law, ported as an EQUATION (production's var_ib,
// aux_business_inv_nm.mod:192). 75.8 % of this block's h-weight is the SHARED CORE and
// 18.4 % is this one equation -- which is why ib_nm is the block the core does most for,
// and why M2a/M2c failed: they hand-rolled a private five-state VAR instead of using it.
AU_IB_NM_HAT
// ---- M6 STAGE 7 STEP F (au_pac.mod:2806, :2809) ----
AU_DLN_IB_AGG_L1
AU_DLN_IB_STAR_BAR
// ---- M6 STAGE 7 STEP L1 (au_pac.mod:2593) ----
AU_IB_STAR_L
// ---- ROW SP.K4: final-demand growth ex-BI less the BGP rate (the accelerator's object)
AU_DF_G
;

// ---- THE SHARED BELIEF CORE (register §1.-173): 12 states, GENERATED from the compiled
// production model by auspac/aux/make_belief_core.py -- never edited here. ⭑ THIS REPLACES
// M2 AMENDMENT 3's HAND-ROLLED FIVE-STATE VAR and its ten hand-set coefficients; that
// duplication is the whole difference between this port and the killed one.
@#include "belief_core_decl.inc"

varexo
// ⭑ M6 STAGE 1: AU_Y_GAP IS GONE FROM THIS BLOCK. Its last reader was the host's short-run gap
// leg, which now reads AU_YHAT_NM_DEM -- production's own object at that site. A declared-but-
// unread exogenous is a HARD Dynare ERROR, which is the free liveness check that proves the
// repoint reached every reader rather than most of them.
// ROW SP.K4: AU_YHAT_NM_DEM's last reader (the host leg) is gone; the five final-demand components replace it.
AU_HH_COR
AU_IH
AU_G
AU_IG
AU_X
res_b_ibhat
// ⚠ AU_YER is GONE from this block as of §1.-77 and its absence is the point: the scale
// driver moved from observed GDP to effective trend labour supply, so nothing here reads
// realised output any more. Dynare enforces this — a declared-but-unread exogenous is a
// hard preprocessor ERROR ("AU_YER not used in model block"), a free liveness check.
AU_ELS_L
// ⭐ M6 STAGE 8 DEEP PUSH D1: AU_KB (TOTAL business capital) REPLACED BY AU_KB_NM
// (NON-MINING), which is production's ln_K_nm exactly. ⛔ THE OLD DECLARATION HAD TO GO,
// NOT JUST THE READ: AU_Q_GAP was AU_KB's ONLY code site in this block, so leaving it
// declared makes it a declared-but-unread exogenous and Dynare refuses to preprocess
// (trap 22 — the same free liveness check the AU_YER note above describes).
// ⚠ AU_KB stays LIVE in the joint model: AU_K = AU_KB + AU_KH still reads it.
AU_KB_NM
res_AU_IB_NM
res_AU_IB_NM_O
res_AU_RKB_GAP
// ---- M6 STAGE 7 STEP F: cross-block reads, resolved by the joint model ----
AU_IB
AU_Y_GAP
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
// ---- the belief-companion cross-link and the target law's own coefficients.
// ⛔ au_binv_tw_y IS NOT CARRIED FORWARD. M2 Amendment 3 already recorded it superseded
// ("kept declared, weight now inside var_ib"), and a declared-but-unread parameter is
// exactly what find_dead_names.py and Check N S3 exist to catch.
au_rkb_i_belief
rho_ib_aux_w
au_binv_hat_w
au_ib_nm_pac_L2
au_binv_kacc
au_theta_kq
au_uc_k_ss
au_q_gap_launch
// ---- M6 STAGE 7 STEP F. READ from model_object.json by business_inv.m, asserted to 1e-12.
au_hyst_lam
au_kappa_ib_y
// M6 STAGE 7 STEP L1 -- the BGP investment drift on the ln_IB_star accumulator (production g_ib,
// au_pac.mod:1196 = g_y). %/q here as in production; the accumulator is a plain log, so /100.
// ⚠ DECLARED HERE, not inherited: a block compiles against its OWN .mod (trap 35), and this
// parameter's other homes are exports.mod and supply.mod. business_inv.m READS it from production.
au_g_ib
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
au_binv_kacc    = 0;        // ROW SP.K4 (R242): the capital-gap pull OFF (AU data -0.035, t -2.35, wrong-signed)
au_theta_kq     = 0.8255;   // theta_kq
au_uc_k_ss      = 2.4739;   // uc_k_ss — the CES bridge divisor (P67C); NEVER 100
au_q_gap_launch = 0;        // the q-gap's launch value (re-centring constant, P57 class)

// Placeholders -- OVERWRITTEN by business_inv.m from the compiled production model and the
// READ-ONLY companion. Literals here are never load-bearing (the consumption.mod:159 pattern).
// au_rkb_i_belief = a_rKB_i * uc_k_ss. ⭑ IT IS *uc_k_ss, NEVER *100 -- the P67C bridge
// (§1.-163) in REVERSE. AU_RKB_GAP = uc_k_ss*rKB_hat, so a coefficient landing ON AU_RKB_GAP
// scales UP by uc_k_ss. Both i_gap and AU_I_GAP are PERCENT, so there is no /100 here.
au_rkb_i_belief = 0.598686;   // = a_rKB_i (0.242, aux_business_inv_nm.mod:77) * uc_k_ss
rho_ib_aux_w    = 0.694;      // = rho_ib_aux (au_pac.mod:4000)
// The ll component's target weight, 1 by construction, written as a NAMED parameter so the
// pilot's WALL 6 can read the channel -- as au_ih_hat_w and au_n_hat_w now do. Amendment 3
// wrote a bare `+ AU_IB_NM_HAT`, i.e. a LITERAL 1, which would make this channel INVISIBLE to
// AUSPAC's own zero-loaded-channel guard.
au_binv_hat_w   = 1.0;

@#include "belief_core_vals.inc"

// The companion. TREND ENTRY: the O-target's GROWTH is the member and the
// component is kind dd (hVectors.m:60-64). AU_YER is NOT a companion member — it is
// the O-target's only trending driver, and an O-target plus its single driver are
// the same series up to an affine map, which is what made `sur` singular on the
// mining block (§1.-72).
// ⭑ EXTENDED from 2 states to 15: the shared core plus AU_IB_NM_HAT. Production's
// h_pac_ib_nm_* puts 57.33 % of its weight on u_gap and 5.92 % on i_gap, NEITHER of which
// this companion carried, while the one state it did carry (rKB_hat) is 5.29 %.
// `structural` is REQUIRED: the core's laws are contemporaneously triangular.
// ⭑⭑⭑ M4 STEP B: the core's new state. This block already carries the FX/anchor trio.
var_model(model_name = esat_binv, structural, eqtags = ['AU_IB_NM_O', 'AU_RKB_GAP', 'AU_IB_NM_HAT', 'AU_YHAT_NM', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP', 'AU_QM_GAP', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_G_GAP', 'AU_YHAT_US', 'AU_DPCOM', 'AU_PIBAR', 'AU_PI_M']);

pac_model(auxiliary_model_name = esat_binv, discount = au_beta_discount_binv, model_name = pac_binv);

pac_target_info(pac_binv);
  target AU_IB_NM_TARGET;
  auxname_target_nonstationary AU_IB_NM_TARGET_ns;

  component AU_IB_NM_O;
    auxname pe_ibnm_o;
    kind dd;
    growth diff(AU_IB_NM_O(-1));

  // ⭑ ONE ll component carrying production's whole var_ib, replacing the loose AU_RKB_GAP leg.
  // M2 Amendment 2 MEASURED why a loose gap leg is not enough: its own loading came out
  // POSITIVE (+0.021554) but the undamped user-cost route contributed -0.034975, so the NET
  // stayed WRONG-SIGNED at -0.013421 against production's +0.013740. The missing piece is the
  // target's PARTIAL ADJUSTMENT -- production's target does not track its forcing
  // contemporaneously, it error-corrects toward it at (1-rho_ib_aux), which damps BOTH legs.
  // ⚠ AU_RKB_GAP remains a COMPANION MEMBER -- it still predicts, it just no longer
  // decomposes the target.
  component AU_IB_NM_HAT;
    auxname pe_ibhat;
    kind dl;   // ROW DB1.4 (R195, register §1.-753; first attempt §1.-739): was ll. A level member of this block's var_model; dl mints the
               // forecast of its future CHANGES (BDT A.74); the EC on the full target keeps its level pull (§1.-74). The ll form double-counted
               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).

end;

model;

  // Perceived law of the trending scale target: AR(1) in growth, so the companion
  // member is the growth state and kind dd is the taxonomy-consistent pairing.
  [name='AU_IB_NM_O']
  diff(AU_IB_NM_O) = au_ib_nm_o_drift + au_ib_nm_o_ar_L1*diff(AU_IB_NM_O(-1)) + res_AU_IB_NM_O;

  // Perceived law of the user-cost gap.
  // ⭑ THIS LAW WAS A BARE AR(1) READING NOTHING, and M2 pass 1 measured the consequence: a
  // companion state carries weight only if it PREDICTS the target's components, so every state
  // added to a DIAGONAL companion minted EXACTLY ZERO (§1.-97, §1.-173(4)). Production's belief
  // law (aux_business_inv_nm.mod:195) is
  //     rKB_hat = rho_rKB_aux*rKB_hat(-1) + a_rKB_i*i_gap(-1) + a_rKB_CIT*tau_CIT_gap(-1)
  // and the a_rKB_i leg is what makes the companion non-diagonal.
  // ⛔ THE a_rKB_CIT LEG IS A `DATA:` BLOCKER, NOT A SUBSTITUTION: no corporate-income-tax gap
  // series exists in AUSPAC's dbase. Worth 0.49 % of this block's |h|. The block does NOT
  // stop, because the blocked leg drives a state the block already carries rather than being
  // the state itself. Disclosed in the block report; only a new series pays it.
  [name='AU_RKB_GAP']
  AU_RKB_GAP = au_rkb_ar_L1*AU_RKB_GAP(-1) + au_rkb_i_belief*AU_I_GAP(-1) + res_AU_RKB_GAP;

  // ---- THE SHARED BELIEF CORE. ⛔ NO CORE EQUATION IS EVER CHERRYPICKED: the joint model
  // keeps its LIVE laws from policy/supply/prices/financial/fiscal/mining, and only the MINT
  // sees these. Confusing the two cost register §1.-173 two reversals.
  @#include "belief_core_eqns.inc"

  // ⭑ production's var_ib (aux_business_inv_nm.mod:192), VERBATIM under AUSPAC's bridge:
  //     ib_hat = rho_ib_aux*ib_hat(-1)
  //            + (1-rho_ib_aux)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1))
  // sigma_nm_w*AU_RKB_GAP IS -sigma_nm*rKB_hat under the P67C bridge (AU_RKB_GAP =
  // uc_k_ss*rKB_hat, sigma_nm_w = -sigma_nm/uc_k_ss), so the bracket below is production's
  // forcing term exactly. rho_ib_aux + (1-rho_ib_aux) = 1: a partial adjustment with UNIT
  // long-run weight, the same shape as var_ih and var_n, and the same CES unit elasticity
  // au_binv_scale already imposes. Asserted in business_inv.m.
  // ⭑⭑⭑ M5 STEP E: THE SUBSTITUTION IS PAID. This leg read AU_Y_GAP, AUSPAC's AGGREGATE
  // gap, where aux_business_inv_nm.mod:192 writes yhat_nm -- the NON-MINING MARKET gap. It was
  // disclosed here as an OBJECT difference no bridge could repair, worth 10.71 % of this
  // block's |h|, and it is now production's own object (au_pac.mod:2278, built at M5 STEP D).
  // ⛔ THE COEFFICIENT DOES NOT MOVE. var_ib carries NO w_qn_* split, so there is nothing to
  // re-weight: (1-rho_ib_aux) multiplies the gap raw in production and raw here.
  // ⚠ AND THE HOST LEG BELOW IS A DIFFERENT OBJECT AGAIN -- au_binv_ygap reads production's
  // yhat_nm_dem (:2231), not yhat_nm. See its own comment; it is NOT repointed at this step.
  // ⭑ THIS PAYS THE rho_ib_aux S-3 DEBT: ported at production's compiled value, not estimated.
  [name='AU_IB_NM_HAT']
  AU_IB_NM_HAT = rho_ib_aux_w*AU_IB_NM_HAT(-1)
               + (1 - rho_ib_aux_w)*(AU_YHAT_NM(-1) + sigma_nm_w*AU_RKB_GAP(-1)) + res_b_ibhat;

  // The COMPOSITE target, BELIEF form -- what the mint sees.
  [name='AU_IB_NM_TARGET']
  AU_IB_NM_TARGET = AU_IB_NM_O + au_binv_hat_w*AU_IB_NM_HAT;

  // ⭐ LADDER ROW 1.9 (2026-09-03, T20, register §1.-301): the user-cost leg reads AU_RKB_GAP(-1).
  // Production's ib_hat (au_pac.mod:2147) reads BOTH its regressors at (-1) -- ln_QN_nm_cyc(-1)
  // and rKB_hat(-1) -- and its host reads ib_hat(-1), so the user cost reaches the ECM term two
  // quarters late; here AU_IB_NM_O already reads AU_ELS_L(-1) and the host reads the target at
  // (-1), so only this leg was a quarter EARLY (row 1.7 disclosed it; this row pays it). TIMING
  // ONLY: the static composite FORM stays (row 1.4 measured that an AR-form conversion on a
  // static target double-counts the host's persistence, T2), the belief form AU_IB_NM_HAT above
  // is untouched (the mint may change only its run stamp, CONTROL C2), and the dbase history is
  // the belief form by design (Zimic; Check H's ZIMIC row on this target is OWNED by this row).
  // ⛔ THE LIVE TARGET, [superseded 2026-09-03, row 1.9: `unchanged from what this block has always
  // shipped` -- the user-cost leg's TIMING changed at row 1.9; the form did not]. The rename IS
  // NECESSARY here, not caution: production's LIVE ib_hat loads POTENTIAL (ln_QN_nm_cyc,
  // au_pac.mod:2147), NOT the gap -- only the BELIEF form loads gaps. AU_IB_NM_O already
  // supplies the live scale from AU_ELS_L, and the host already carries production's short-run
  // accelerator as au_binv_ygap*diff(AU_Y_GAP(-1)) = b3_ib, so putting the gap in the live
  // target too would DOUBLE-COUNT it. P48 measured that exact failure on consumption: it
  // "exploded to +3.35 % @Q60 and PARITY 1/2/3 walls failed" (consumption.mod:283).
  [name='AU_IB_NM_TARGET_LIVE', rename='AU_IB_NM_TARGET_tmp->AU_IB_NM_TARGET']
  // ⭐ ROW SP.K4b (R257, register §1.-873): the live target is the COMPOSITE the PAC expectation forecasts (trend + the belief component), the
  // ECB-BASE structure (WP 2315 eq. 14: the expectation is the PV of the SAME target's changes); it was O + sigma_nm_w*AU_RKB_GAP(-1), a
  // different object from the one the expectation forecasts (disclosure 34). The user cost reaches the target through AU_IB_NM_HAT.
  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + au_binv_hat_w*AU_IB_NM_HAT;

  // The PAC host.
  // ⚠ THE DEMAND ACCELERATOR LIVES IN THE HOST, NOT IN THE TARGET, AND §1.-77 PUTS IT
  // WHERE PRODUCTION PUTS IT. Production's host is
  //     dln_ib = b0_ib*(ib_hat(-1) - ln_ib_level(-1)) + b1_ib*d(-1) + b2_ib*d(-2)
  //              + pac_expectation(pac_ib_nm) + b3_ib*yhat_au + eps_ib
  // (au_pac.mod:2229ff) — the OUTPUT GAP enters as a SHORT-RUN host leg at b3_ib = 0.69,
  // while the TARGET carries only the trend and the user cost. AUSPAC had no output
  // leg at all: its accelerator was smuggled into the O-target as observed GDP, which
  // §1.-72 recorded approvingly as "AUSPAC's response DOES come through the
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
  // quarters); the accelerator is b3_ib/w_qn_nm on the gap CHANGE AUSPAC already reads;
  // the Tobin-q leg is lambda_kacc on AU_Q_GAP = effective labour - theta_kq*(user cost)
  // - log capital, RE-CENTRED at launch (a constant, no economics — P57's fix for the
  // level-cold-init class). AU_RKB_GAP/au_uc_k_ss <-> rKB_hat is this block's bridge
  // (P67C; it was /100 and that was a 40.42x understatement — see the sigma_nm_w note
  // above and DECISION_RULE_P67C.md §2). theta_kq is a dimensionless CES elasticity, so
  // what it multiplies MUST be a proportional user-cost gap.
  // ⚠ THE SAME BRIDGE IS BUILT TWICE — here and in business_inv.m's q_raw on the dbase.
  // They change together or the launch constant and au_binv_kacc decouple.
  // ⭐⭐ M6 STAGE 8 DEEP PUSH D1 — THE CAPITAL OBJECT IS NOW PRODUCTION'S.
  // This line read log(AU_KB), TOTAL business capital (mining + non-mining), where
  // production's accelerator (au_pac.mod:2231) measures the Tobin-q gap against
  // ln_K_nm, NON-MINING capital: lambda_kacc*((ln_N_eff(-1) + ln_lambdaN(-1))
  //                                            - theta_kq*rKB_hat(-1) - ln_K_nm(-1)).
  // AUSPAC has that object EXACTLY as AU_KB_NM (supply.mod:441), and mining capex is
  // both large and violently cyclical, so the difference is not cosmetic: the old form
  // injected the mining investment cycle into the NON-MINING accelerator.
  // ⭐ THIS IS THE CHOICE supply.m's STEP L2 CONTROL ASKED FOR IN WRITING — "AUSPAC
  // already reaches non-mining capital EXACTLY via AU_KB_NM, and two disagreeing capital
  // objects must not both go live. STAGE 8b must CHOOSE." It is now chosen.
  // ⛔ THE BRIDGE IS BUILT TWICE (see the note above) and business_inv.m's q_raw was
  // changed in the SAME edit. That is no longer a convention: CONTROL D1-C1 in
  // business_inv.m now READS THIS LINE and asserts the two name the same object.
  [name='AU_DLN_IB1']
  AU_DLN_IB1 = diff(log(AU_IB_NM(-1)));
  [name='AU_Q_GAP']
  AU_Q_GAP = AU_ELS_L - au_theta_kq*AU_RKB_GAP/au_uc_k_ss - log(AU_KB_NM) - au_q_gap_launch;

  // ⭐ ROW SP.K4 (R242-R244): the growth of final demand EXCLUDING business investment against the balanced-growth rate (FR-BDF 2026's
  // beta3 object). An identity: zero on the balanced-growth path; its history is built in business_inv.m from the same five components.
  [name='AU_DF_G']
  AU_DF_G = diff(log(AU_HH_COR + AU_IH + AU_G + AU_IG + AU_X)) - au_g_ib/100;

  [name='AU_BINV_PAC']
  diff(log(AU_IB_NM)) = au_ecm_pac_binv*(AU_IB_NM_TARGET(-1) - log(AU_IB_NM(-1)))
  + au_ib_nm_pac_L1*diff(log(AU_IB_NM(-1)))
  + au_ib_nm_pac_L2*AU_DLN_IB1(-1)
  + pac_expectation(pac_binv)
  // ⛔⛔ M5 STEP E: THIS LEG IS *NOT* REPOINTED, AND THE REFUSAL IS MEASURED. Production's
  // :2231 reads ((yhat_nm_dem(-1)-yhat_nm_dem(-2))/w_qn_nm)*b3_ib, and au_binv_ygap ALREADY
  // carries the /w_qn_nm fold (business_inv.m:144) -- so the coefficient is right and the
  // OBJECT is wrong. AUSPAC's AU_YHAT_NM_DEM cannot be spent: it TRENDS -0.0828 %/q,
  // -10.85 pp across the sample, because AU_Q_NM_DEM_L carries the ported drift
  // au_w_qn_nm*au_g_qnm (supply.mod:485, +0.4373 %/q, realising +0.366) while AU_QN_NM_L
  // trends at AUSPAC's own data rate (+0.770 %/q => +0.449 %/q share-scaled). Production
  // makes the same difference stationary BY CONSTRUCTION (:3728 vs :2486). Through diff()
  // the trend becomes a CONSTANT: wiring it would add a permanent -0.098 %/q bias to
  // non-mining business-investment growth. DECISION_RULE_M5E.md §2; FINDINGS_M5_STEP_E.md.
  // ⭑⭑⭑ M6 STAGE 1 (DECISION_RULE_M6S1.md): THE OBJECT IS AU_YHAT_NM_DEM, production's own
  // yhat_nm_dem. The coefficient ALREADY carried the /w_qn_nm fold, so only the object moved.
  // ⚠ §1.-188 REFUSED THIS LEG ON A TREND MEASUREMENT (AU_YHAT_NM_DEM walks -10.85 pp across the
  // sample), and that refusal stated its cost on the LEVEL PATH while the battery scores an IRF --
  // a DIFFERENCE of two runs from one launch point, in which a deterministic drift largely
  // cancels. The two were never connected. S1.0 lands the leg to MEASURE that, with both outcomes
  // pre-registered: if a gate wall breaks the refusal is vindicated and the trend repair (S1.2)
  // comes first. ⭑ A HISTORY STATISTIC DOES NOT BOUND AN IRF.
  // ⭑ THIS ONE READS A DIFFERENCE, so the trend enters as a CONSTANT (-0.000828/q), not a
  // drift: sd(diff) 0.008252 against AU_Y_GAP's 0.007489, a 1.10x change against 3.39x on the
  // three LEVEL legs. Production's :2231 is ((yhat_nm_dem(-1)-yhat_nm_dem(-2))/w_qn_nm)*b3_ib.
  // ⭐⭐ ROW SP.K4 (R242-R244, register §1.-857/-858): FR-BDF 2026's accelerator (WP 1044 eq. 46, beta3) -- the growth of final demand
  // EXCLUDING business investment (C + I_H + G + I_G + X, summed chain volumes; FR-BDF moved to it from value added for endogeneity),
  // contemporaneous, against the model's balanced-growth rate au_g_ib, so the leg is ZERO on the balanced-growth path. Replaces FR-BDF
  // 2019's au_binv_ygap*diff(AU_YHAT_NM_DEM(-1)), which Australian data reject (SP.K0: -0.09, t vs 1.18 -2.45). au_binv_df 0.7762 is the
  // full-sample estimate with the history's own demand trend (0.77 %/q; t 2.20) -- significant only with 2020-21 in (disclosed).
  // (Dynare's PAC host takes parameter x variable terms only, so the leg reads the identity AU_DF_G below.)
  + au_binv_df*AU_DF_G
  // ⛔ R2 LEVEL LEG (au_binv_ylev*AU_YHAT_NM_DEM(-1)) LANDED HERE 2026-08-31 AND WAS REVERTED
  // BY ITS OWN PRE-REGISTERED KILL CLAUSE THE SAME DAY (PREREG_R2_DEMAND_CLOSURE.md P4): at
  // the 30-80q-half-life calibration (0.05/w_qn_nm) it pushed eps_c/business_investment from
  // INSIDE the certificate band (+0.644 vs cert +0.615) to +0.735, regressing BOTH ratchets
  // from pin (TOTALGAP 99->100, INSIDE 12->11). Good moves recorded in the same battery (two
  // eps_s policy-rate legs flipped TOWARD the certificate; eps_tot_perm capex peak Q124->Q48).
  // A resize that saves the ratchet (~0.025) provably misses the half-life window — the
  // closure-speed-vs-band-fidelity trade is the PRINCIPAL'S, presented with the numbers.
  // Do not re-land without a ruling.
  // ⛔⛔ RE-LANDED 2026-08-31 under the principal's option-(a) ruling AND KILLED THE SAME
  // DAY BY THE HALF-LIFE CLAUSE THE DRIVER KEPT ALIVE (battery R2B2; the full scoring in
  // PREREG_R2_DEMAND_CLOSURE.md's RESULTS-R2B2 block): at 0.05/w_qn_nm the W3 park does
  // NOT decay (dev ratio Q190/Q50 = 1.186, was 1.265) and the coherence probe's sector-VA
  // wedge is UNMOVED (0.2714 vs 0.2717) — the no-shock demand gap is nearly driftless, so
  // a level leg cannot see the wedge. The c=0 vs c=0.05 battery pair MEASURES the slope:
  // reaching t½ 30-80q needs c ≈ 0.44 (band leg ≈ +1.4 vs cert +0.615), the VA wedge
  // needs c ≈ 45 — no defensible calibration, resize declined on measurement, the ONE
  // authorized re-pin NOT executed. The closure-design question returns to the principal
  // with the slope in hand. Do not re-land THIS DESIGN; option (c) (capital-anchor) and
  // the BGP3/M8 re-scope are the live alternatives.
  + au_binv_kacc*AU_Q_GAP(-1)
  + res_AU_IB_NM;

  // The O-target's structural equation: desired capital scales with EFFECTIVE TREND
  // LABOUR SUPPLY at unit elasticity, read at a lag. §1.-77 — the driver was OBSERVED
  // GDP until then, which left AUSPAC with NO channel by which a supply-side shift
  // could reach demand; that is what made its NAIRU-shock response wrong-signed on all
  // seven certified legs (§1.-76 cutover package).
  //
  // ⚠⚠ WHY AU_ELS_L AND NOT AU_YSTAR_L, WHICH IS WHAT PRODUCTION'S EQUATION USES.
  // Production's live target is
  //     ib_hat = rho*ib_hat(-1) + (1-rho)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1))
  // (au_pac.mod:2147), and ln_QN_nm_cyc is CAPITAL-INCLUSIVE potential output
  // (dln_y_star_nm carries alpha_nm*dln_k_nm, :2425). That form WAS TRIED HERE FIRST and
  // MEASURED TO DESTABILISE THE AUSPAC'S BASELINE: with AU_YSTAR_L as the driver, business
  // investment's share of GDP passes twice its launch value by Q128 and reaches 13x by
  // Q520, dragging imports with it (M/Y 0.238 -> 13.2). The reason is a missing
  // restriction, not a wrong driver — production ties the investment FLOW to the capital
  // STOCK through the BGP loading dln_k = (1-delta-g)dln_k(-1) + (delta+g)(dln_ib - g_ib)
  // (:2364), so its deepening loop has a fixed point. AUSPAC's PAC host drives an
  // investment FLOW toward a LEVEL target with no I/K restriction anywhere, so the same
  // driver compounds instead of converging. Porting the driver without the closure is a
  // HALF-PORT, and the measurement is what showed it.
  //
  // So AUSPAC uses the EXOGENOUS effective-labour trend — which is the form
  // production's OWN COMMENT describes as the FR-BDF fix: "ib_hat keys off THIS
  // (exogenous) instead of potential, so capital can't chase its own output contribution
  // -> the deepening loop is broken (k*->0)" (:2489), and which production DID apply to
  // ih_hat (:2192) and ib_m_hat (:2389). ⚠ That comment does NOT describe the ib_hat
  // equation as compiled; the discrepancy is a PRODUCTION READING flagged in register
  // §1.-77 and nothing in dynare/ was touched. AUSPAC follows the documented design
  // intent here because the compiled alternative is measurably unusable without a
  // stock-flow closure AUSPAC has not got — and that closure is a NAMED DEBT.
  [name='AU_BINV_TARGET', rename='AU_IB_NM_tmp->AU_IB_NM_O']
  AU_IB_NM_tmp = au_binv_tar_const + au_binv_scale*AU_ELS_L(-1) + res_AU_IB_NM_O;


  // ⭑ M6 STAGE 7 STEP F (au_pac.mod:2809): production's dln_ib_1 = dln_ib(-1), the AGGREGATE
  // business-investment growth lag.
  // ⛔⛔ NOT AU_DLN_IB1, WHICH IS A DIFFERENT OBJECT. This block already carries
  // AU_DLN_IB1 = diff(log(AU_IB_NM(-1))) -- the NON-MINING lag inside the PAC host. Production's
  // dln_ib_1 lags the AGGREGATE (ln_ib_level = w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc,
  // au_pac.mod:2143). A name match would have silently substituted one for the other.
  // ⭑ x100 AND NO DRIFT TERM, and that is exact rather than approximate: production's
  // dln_ib = (ln_ib_level - ln_ib_level(-1)) + g_ib with ln_ib_level a DE-DRIFTED 100*log, so
  // dln_ib = 100*(dlog IB - g_ib/100) + g_ib = 100*dlog IB identically. The g_ib legs cancel.
  [name='AU_DLN_IB_AGG_L1']
  AU_DLN_IB_AGG_L1 = 100*diff(log(AU_IB(-1)));

  // ⭑ M6 STAGE 7 STEP F (au_pac.mod:2806): dln_ib_star_bar = lambda_hyst*kappa_ib_y*yhat_au.
  // ⛔⛔ A STRUCTURAL ZERO: lambda_hyst = 0 is a CLOSED register item (§5), so this object is
  // IDENTICALLY ZERO in production too. WRITTEN OUT rather than dropped because §6 trap 11's
  // condition holds -- AU_Y_GAP exists in AUSPAC -- and business_inv.m ASSERTS lambda_hyst is
  // still zero against the compiled production model, so re-opening that ruling fires a gate.
  // ⚠ trap 21: this zero is EXPECTED and adjudicated, unlike a zero on a state that should solve.
  [name='AU_DLN_IB_STAR_BAR']
  AU_DLN_IB_STAR_BAR = au_hyst_lam*au_kappa_ib_y*AU_Y_GAP;

  // ⭐⭐ M6 STAGE 7 STEP L1 (au_pac.mod:2593): ln_IB_star = ln_IB_star(-1) + dln_ib_star_bar + g_ib.
  // ⭐⭐⭐ WHY THIS ROW IS WORTH TAKING AT ALL, AND IT IS A MEASUREMENT: until this equation
  // existed, AU_DLN_IB_STAR_BAR WAS READ BY NO EQUATION IN THE JOINT MODEL. It occurred three
  // times in consumption_joint.mod -- its var declaration, its own name tag, its own LHS -- and
  // ZERO times as a regressor. A live declared state, carrying production's own coefficients,
  // with no consumer: Check J's class one level up, inside AUSPAC, where neither production's
  // Check J nor AUSPAC's Check F looks. This gives it its production reader.
  // ⛔ PORTED AND DELIBERATELY NOT WIRED -- the AU_DLN_H_STAR precedent (supply.mod). Production's
  // only reader is ln_IB = ln_IB_star + ln_ib_level, and AUSPAC's AU_IB is pinned DDFORM:
  // AU_IB = AU_IB_M + AU_IB_NM, an identity over two investment components with no star/level
  // split to wire into. The equation lands; the wiring does not, and the distinction is the point.
  // ⚠ AN OPEN UNIT QUESTION, DISCLOSED RATHER THAN GUESSED -- the ln_pot_trend shape. This
  // accumulator is a PLAIN LOG (AUSPAC convention), so the drift is au_g_ib/100. The unit class of
  // AU_DLN_IB_STAR_BAR itself is UNDETERMINED, because au_hyst_lam = 0 makes it identically zero
  // and there is nothing to check a 100x choice against until lambda_hyst is re-opened.
  // business_inv.m's STEP F assertion on lambda_hyst == 0 is what makes that safe: re-opening the
  // ruling fires there, before this accumulator can carry a mis-scaled channel.
  [name='AU_IB_STAR_L']
  AU_IB_STAR_L = AU_IB_STAR_L(-1) + AU_DLN_IB_STAR_BAR + au_g_ib/100;

end;

// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC employment (register §1.-73 Step 4, third block) — production's n_nm.
//
// THE PER-BLOCK PRECONDITION (§1.-72 ruling), and this block is the case that shows
// the ruling has THREE outcomes rather than two. Read off the COMPILED model,
//   n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_n_y
//         + i_gap(-1)*a_n_i + pi_au_gap(-1)*a_n_pi + u_gap(-1)*a_n_u
//         + dln_pop_bar(-1)*a_n_pop + (ln_rw_level(-1)/100)*a_n_rw + eps_var_n
// with (model_facts.py, 2026-08-20)
//   a_n_i = 0    a_n_pi = 0    a_n_u = 0                <- DEAD, as in mining
//   a_n_y = 0.257 (= 1 - rho_n_aux exactly)             <- LIVE, on a stationary GAP
//   a_n_rw = -0.0159 on ln_rw_level/100  => 1.6e-4      <- live but immaterial
//   a_n_pop = 1 on dln_pop_bar                          <- live, a trend growth rate
//
// ⚠⚠⚠ THIS PARAGRAPH SAID "SIMPLE kind-dd target" FOR SEVERAL SESSIONS WHILE THE FILE
// BELOW DECLARED A COMPOSITE, and it is corrected at §1.-99. It read: "The one material
// stationary loading is on yhat_nm_dem ... an object AUSPAC CANNOT CONSTRUCT, because
// it is observed GDP minus potential and AUSPAC has no supply block. The verdict is
// therefore: SIMPLE kind-dd target, and the gap is a DISCLOSED MIGRATION DEBT, not a
// component" [superseded]. Correct at §1.-73; void from §1.-75, which built the supply
// block and paid that debt — see the note at the pac_target_info block, which has said so
// all along three screens below a header saying the opposite. THE LIVE VERDICT IS
// DESIGN II, with AU_Y_GAP declared at production's own a_n_y = 0.257.
//
// ⚠⚠ AND THE POPULATION LEG IS A MEASURED DEBT, NOT AN UNAVAILABLE ONE (§1.-99).
// a_n_pop = 1 on dln_pop_bar is the LARGEST coefficient in production's target and stood
// unported because "the bridge carries no population trend" [superseded] — false since
// §1.-96 built AU_POP_L. It WAS ported and the port was KILLED AT K7 and reverted: the
// perceived population-growth law estimates at rho = 0.9863, a near unit root in a
// kind-ll (stationary) slot, which halved this host's EC speed (0.0717 -> 0.0305) and
// slowed the PESTAR fixed-point contraction from 0.9097 to 0.9501 until the terminal
// condition stopped solving to its correctness wall. The attempt is archived in
// research/dd_twin_nnm_port_2026-08-22/killed_attempt/ and four options are with the
// principal. ⚠ The kind-ll persistence ceiling is now bracketed by measurement:
// 0.9775 (AU_I_GAP, shipped and fine) works, 0.9863 does not.
//
// a_n_rw = -0.0159 stays undeclared, and its inherited "immaterial at 1.6e-4" is a
// RAW-COEFFICIENT argument of the class §1.-98 withdrew for a_pQ_u — WALL 6 is a
// CONTRIBUTION test. Its SECOND reason is separate and survives: AUSPAC's real wage is
// entangled with employment itself (AU_W's host reads diff(log(AU_YER/AU_N))).
//
// THE SCALE ELASTICITY IS ESTIMATED, NOT IMPOSED, and that is a deliberate departure
// from every other AUSPAC block. Production's employment target is homogeneous in the
// output GAP; its trend employment comes from the supply block, so the level
// elasticity of employment to output never has to be written down. AUSPAC has no
// productivity trend to impose unit homogeneity against — log N = log Y - log(Y/N)
// and Y/N trends — so imposing 1 would make employment grow at GDP's rate. The
// cointegrating elasticity is therefore ESTIMATED by dyn_ols on the target equation
// and DISCLOSED here as standing in for the missing productivity trend. Coefficient
// policy allows exactly this: calibrate/estimate where the theory object is
// unidentified, and say so.
//
// NOT PORTED: the real-wage leg (a_n_rw) and the population leg (a_n_pop) — both
// re-adjudicated at §1.-99 and both now MEASURED rather than asserted; see the header.
//
// KIND. The companion member is the O-target's GROWTH, so dd is the taxonomy-
// consistent cell (hVectors.m:60-64) AND the value Dynare would infer. It is
// declared anyway: §1.-46 rules that the kind must never be left to inference, and
// the fact that inference happens to agree here is not a reason to rely on it.

@#define pac_params = ["au_beta_discount_l", "au_ecm_pac_l", "au_l_pac_L1", "au_l_dy"]
// P60 (R3): production's further host lags and its gap leg — PORTED, set by employment.m, not in pac_params
// (nls holds them fixed). au_l_dy was RETIRED at 0 on a parity ground until ROW L1 (register 1.-588): now estimated (employment.m).
@#define pac_vals   = [0.98, 0.20, 0.10, 0.20]

eparams_n = struct();
@#for i in 2:length(pac_params)
eparams_n.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
// ⭐ ROW SP.C1 (R212, register §1.-805, PREREG_SP_C1.md): FIRMS CHOOSE TOTAL HOURS -- the PAC host is MARKET TOTAL HOURS
// (AU_L_MKT); market heads are the residual AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP + AU_HMKT_REL_L) in simulation/identities (ROW SP.H4: + relative hours), and the cyclical hours per
// worker is supply.mod's AU_H_GAP. The whole family was the heads host (AU_N_MKT, pac_n, AU_N_HAT, ...), renamed N -> L.
AU_L_MKT   // ROW IG5 (register 1.-553): the PAC host is MARKET employment; AU_N is the identity sum (simulation/identities)
AU_L_O
AU_L_tmp
AU_L_TARGET
AU_DLN_L1
AU_DLN_L2
AU_DLN_L3   // M6 STAGE 7 STEP I -- production's dln_n_3 (au_pac.mod:2749)
// The block's OWN target law, ported as an EQUATION (production's var_n,
// aux_employment_nm.mod:199-200). n_hat carries 30.0 % and dln_pop_bar 54.7 % of
// production's h_pac_l_nm_* weight -- 84.7 % between them, and the shared core supplies
// NEITHER. That is the whole content of this block's 14.9 % REPRODUCED score.
AU_L_HAT
AU_DPOP_BAR
// ⚠ AU_Y_GAP IS NO LONGER DECLARED HERE. The SHARED BELIEF CORE supplies it, and the bare
// AR(1) that stood here is replaced by production's own laws. NOT cherrypicked, so the joint
// model keeps supply.mod's LIVE structural gap identity.
;

// ---- THE SHARED BELIEF CORE (register §1.-173). GENERATED from the compiled production
// model by auspac/aux/make_belief_core.py -- never edited here.
@#include "belief_core_decl.inc"

varexo
// ⭑ M6 STAGE 1: AU_Y_GAP IS GONE FROM THIS BLOCK. Its last reader was the host's short-run gap
// leg, which now reads AU_YHAT_NM_DEM -- production's own object at that site. A declared-but-
// unread exogenous is a HARD Dynare ERROR, which is the free liveness check that proves the
// repoint reached every reader rather than most of them.
AU_YHAT_NM_DEM
AU_LSTAR_MKT_L   // ROW IG5: labour-supply-consistent market employment (simulation/identities), the O-target driver
AU_Y_GAP   // ROW SP.C1 v3 (register §1.-811): the growth leg reads the CHANGE of the output gap (was market GVA growth, ROW DP5)
res_AU_L_MKT
res_AU_L_O
res_b_lhat
res_b_dpopbar
;

parameters
au_l_o_drift
au_l_o_ar_L1
au_hrs_tar_const
@#for el in pac_params
@{el}
@#endfor

au_hrs_scale
au_l_hat_rho
au_l_hat_y
au_l_hat_okun
au_l_hat_pop
au_l_hat_w
au_l_dpop_rho
au_l_pac_L2
au_l_pac_L3
au_l_ygap_sr
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_l_o_drift     = 0.002;
au_l_o_ar_L1     = 0.30;
au_hrs_tar_const = 0.0;
au_hrs_scale     = 1.0;   // starting value only; dyn_ols estimates it (see below)
// ⚠⚠ au_ygap_ar_L1 = 0.85 IS GONE with the bare AR(1) it drove. [superseded]
//
// ⭑⭑ THE COEFFICIENT ON THE GAP CHANGES 0.4408 -> 0.257, AND IT IS A CHANGE OF CONVENTION,
// NOT A CORRECTION OF AN ERROR. Both numbers are recorded because the block report must
// carry both (PORT_SPEC_n_nm.md §2 Term 2):
//   OLD  a_n_y_w = a_n_y/w_qn_nm = 0.257/0.583 = 0.4408. Correct while AUSPAC's AU_Y_GAP
//        stood in for production's LIVE form, which writes (yhat_nm_dem(-1)/w_qn_nm)*a_n_y
//        (au_pac.mod:2199) -- yhat_nm_dem is a VA-weighted CONTRIBUTION and the 1/w_qn_nm
//        converts it to the gap. That is a bridge BETWEEN TWO PRODUCTION OBJECTS.
//   NEW  au_l_hat_y = a_n_y = 0.257. The MINT SEES THE BELIEF FORM (var_n), which already
//        writes a_n_y*yhat_nm with the conversion done, and the shared core substitutes
//        b_yhat_nm -> AU_Y_GAP ONE-FOR-ONE (belief_core_decl.inc:19-21), as every core
//        equation does. Applying BOTH would be a double bridge worth 1/0.583 = 1.715x.
// ⇒ Read from model_object.json in employment.m; never typed.
au_l_hat_rho     = 0.743;    // = rho_n_aux
au_l_hat_y       = 0.257;    // = a_n_y   (NOT a_n_y/w_qn_nm -- see above)
au_l_hat_okun    = -0.87;    // ROW SP.DY1a (R335): PLACEHOLDER -- ESTIMATED in employment.m (set_param_value, asserted) before the hat history and the mint
au_l_hat_pop     = 1.0;      // = a_n_pop, EXACTLY 1
// ⛔ THE 100x TRAP, NAMED SO IT CANNOT HAPPEN: dln_pop_bar is FRACTION and so is AU_DPOP_BAR,
// so au_l_hat_pop takes NO BRIDGE and 'AU_DPOP_BAR' takes NO entry in Check B's BRIDGE_CONST.
// Three independent derivations agree (PORT_SPEC_n_nm.md §2 Term 3): the target's own
// arithmetic, production's own `stderr 0.0005 // -> fraction` (au_pac.mod:4215), and the
// dwelling host's already-gated au_ih_pop = kappa_ih_pop = 1.0 with no bridge. A *100 here
// would move the Check B ratio from ~1.0 to ~100 -> verdict `scale` -> REPRODUCED loses
// 54.7 PERCENTAGE POINTS while every wall stays green.
au_l_dpop_rho    = 0.5579;   // = rho_pop
// The ll component's target weight, 1 by construction, written as a NAMED parameter so the
// pilot's WALL 6 can read the channel. A literal 1 would make it invisible to that guard.
au_l_hat_w       = 1.0;
// P60 placeholders, set by employment.m (READ from model_object.json):
au_l_pac_L2  = -0.0048;   // b2_n
au_l_pac_L3  =  0.0201;   // b3_n
au_l_ygap_sr = -0.0396;   // b5_n / w_qn_nm

// The companion: the O-target's growth, and NOTHING ELSE. Log GDP is deliberately
// NOT a second member, even though the agents' forecast of desired employment is a
// forecast of output: the O-target is an EXACT AFFINE MAP of log GDP, so declaring
// both makes the cross-equation residual covariance singular and `sur` dies on chol
// (sur.m:161) — the trap the mining block measured and §1.-72 ruled on. Declare one,
// not both.
@#include "belief_core_vals.inc"

// The companion is now the SHARED CORE plus this block's own two states. `structural` is
// REQUIRED: the core's laws are contemporaneously triangular (production's own A0).
// ⭑⭑⭑ M4 STEP B: the core's new state. This block already carries the FX/anchor trio.
var_model(model_name = esat_l, structural, eqtags = ['AU_L_O', 'AU_L_HAT', 'AU_DPOP_BAR', 'AU_YHAT_NM', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP', 'AU_QM_GAP', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_G_GAP', 'AU_YHAT_US', 'AU_DPCOM', 'AU_PIBAR', 'AU_PI_M']);

// SIMPLE target, kind DECLARED (§1.-46). growth = the companion's growth member, so
// the growth-neutrality term is the one the dd form prescribes.
pac_model(auxiliary_model_name = esat_l, discount = au_beta_discount_l, model_name = pac_l);

// ⚠ THE §1.-73 DEBT IS DISCHARGED. That entry ruled this block a SIMPLE target because
// its one material loading — a_n_y = 0.257 on yhat_nm_dem — sat on an output gap the
// AUSPAC could not construct, and recorded it as LIVE-BUT-UNAVAILABLE. The supply block
// (§1.-75) constructs it, so the block becomes DESIGN II and the loading is imposed at
// production's own value. This is what "named debt" was for: a debt that can be paid.
pac_target_info(pac_l);
  target AU_L_TARGET;
  auxname_target_nonstationary AU_L_TARGET_ns;

  component AU_L_O;
    auxname pe_l_o;
    kind dd;
    growth diff(AU_L_O(-1));

  // ⭑ THE BLOCK'S OWN TARGET LAW, as ONE ll component, replacing the loose AU_Y_GAP leg.
  // AU_Y_GAP remains a COMPANION MEMBER -- it still predicts, it just no longer decomposes
  // the target. Same shape as dwelling's AU_IH_HAT and prices' AU_PQ_HAT.
  component AU_L_HAT;
    auxname pe_l_hat;
    kind dl;   // ROW DB1.4 (R195, register §1.-753; first attempt §1.-739): was ll. A level member of this block's var_model; dl mints the
               // forecast of its future CHANGES (BDT A.74); the EC on the full target keeps its level pull (§1.-74). The ll form double-counted
               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).

end;

model;

  // Perceived law of the trending desired-employment scale: AR(1) in growth.
  [name='AU_L_O']
  diff(AU_L_O) = au_l_o_drift + au_l_o_ar_L1*diff(AU_L_O(-1)) + res_AU_L_O;

  // ⛔ THE BARE AR(1) THAT STOOD HERE IS GONE. It was
  //       AU_Y_GAP = au_ygap_ar_L1*AU_Y_GAP(-1) + res_AU_Y_GAP;
  // -- a state whose law read NOTHING, so a DIAGONAL companion minted cross-state h of
  // exactly zero (§1.-97, §1.-173(4)). The shared core replaces it with production's own laws.
  // It is still NOT cherrypicked: the realized gap is the supply block's identity and the
  // belief/realized wedge is structural (§1.-72).
  @#include "belief_core_eqns.inc"

  // ⭑ production's var_n (aux_employment_nm.mod:199-200), VERBATIM in AUSPAC's namespace:
  //     n_hat = rho_n_aux*n_hat(-1) + a_n_y*yhat_nm(-1) + a_n_i*i_gap(-1)
  //           + a_n_pi*pi_au_gap(-1) + a_n_u*u_gap(-1) + a_n_pop*dln_pop_bar(-1)
  // ⛔ a_n_i = a_n_pi = a_n_u = 0 EXACTLY in BOTH the companion and the live model
  // (au_pac.mod:3968-3970; a_n_u is "tautological w/ u_gap = -ln_n"), so those three legs are
  // NOT WRITTEN -- a term multiplied by a compiled zero is decoration.
  // ⚠ THIS IS NOT THE dwelling CASE. There, a_ih_i/a_ih_pi are ZERO IN THE LIVE MODEL BUT
  // NONZERO IN THE SATELLITE, and Check N adjudicates the divergence deliberate. Here the
  // satellite and the live model AGREE at zero, so there is nothing to restore. The rule is
  // the same in both: read the SATELLITE, not the compiled model -- employment.m does.
  // rho_n_aux + a_n_y = 0.743 + 0.257 = 1 EXACTLY: a partial adjustment with UNIT long-run
  // weight on the gap, the same shape as var_ih and var_ib. Asserted in employment.m.
  [name='AU_L_HAT']
  // ⭑⭑⭑ M5 STEP E: the gap is AU_YHAT_NM. aux_employment_nm.mod:200 writes
  // a_n_y*yhat_nm(-1) RAW -- var_n carries no w_qn_* split -- so au_l_hat_y is untouched and
  // only the object moves. Worth 14.92 % of this block's |h|.
  // ⭐⭐ ROW 12.7 (2026-09-16, §1.-448) -- READ THIS BEFORE 'FIXING' THE PROXY BELOW.
  // production's n_hat (au_pac.mod:2199) reads (yhat_nm_dem/w_qn_nm)*a_n_y PLUS a real-wage leg
  // (ln_rw_level/100)*a_n_rw. Row 12.7 ported that form to R0/HY at the JOINT level and was
  // KILLED on battery L97B (D3: 5 signs lost, 4 of them on eps_pQ_nm, because the real-wage leg
  // opens a channel from the price shock to employment -- register §1.-450). MCE alone still
  // carries it (build_joint_mce.m). What stands from that row is the constraint below.
  // ⛔ WHY NOT HERE, MEASURED (run_pilot on a scratch clone, 2026-09-16): this equation is a member
  // of the belief VAR esat_l (the var_model above). A VAR equation's RHS may read only that VAR's
  // own members, and AU_YHAT_NM_DEM / AU_RW_L are not members, so the preprocessor REFUSES it:
  //   'in Equation AU_L_HAT. A VAR model may not have lagged or leaded exogenous variables'
  // That is correct behaviour, not an obstacle. The belief VAR is the EXPECTATION COMPANION --
  // minted, frozen (h_pac_* literals, Check F, Tier-3 Leg A), deliberately simplified. Its job is
  // to FORECAST this target, not to be it; changing its variable set would change what AUSPAC's
  // expectations ARE. aggregate() strips every var_model, which is why the live form is legal in
  // the joint model and not here.
  // ⭑⭑⭑ ROW SP.DY1a (R335, register §1.-1004; PREREG_SP_DY1a.md): THE FORCING IS AN ESTIMATED OKUN MAP ON THE MEMBER AU_U_GAP, not AU_YHAT_NM
  // [the M5 STEP E note above is superseded 2026-10-25]. The live hat law is forced by AU_Y_GAP(-1) (N1.13), which this VAR cannot read; on history
  // the reference's forcing AU_YHAT_NM explains 5 % of AU_Y_GAP (R2 0.053), AU_U_GAP 29 % (SP.DY1 Tier 0, §1.-1003), and with AU_YHAT_NM the
  // companion expected the hat target to RISE for the ten quarters a rate rise makes it fall (§1.-1001). au_l_hat_okun is the OLS projection of
  // AU_Y_GAP on AU_U_GAP/100 (employment.m); /100 is the visible pp -> fraction bridge (AU_U_GAP is percent class, the target fraction).
  AU_L_HAT = au_l_hat_rho*AU_L_HAT(-1) + au_l_hat_y*au_l_hat_okun*(AU_U_GAP(-1)/100)
           + au_l_hat_pop*AU_DPOP_BAR(-1) + res_b_lhat;

  // production's var_dln_pop_bar (aux_employment_nm.mod:196-197), which is IDENTICAL to the
  // LIVE law (au_pac.mod:3332-3333) -- same parameter, same shock, same shape. So belief ==
  // live and NO Zimic rename is needed. dln_pop_bar is exogenous-driven in production's live
  // model too; every other live reference consumes it.
  // ⭑ THIS LOADING IS A FUNCTION OF rho_pop AND NOTHING ELSE IN THE DATA: the satellite's own
  // header records that syncing rho_pop 0.95 -> 0.5579 moved exactly one minted coefficient,
  // h_pac_l_nm_var_dln_pop_bar_lag_1 from 0.694422 to 0.588090. Porting rho_pop rather than
  // estimating it is what buys the 54.7 % of this block's weight that sits here.
  [name='AU_DPOP_BAR']
  AU_DPOP_BAR = au_l_dpop_rho*AU_DPOP_BAR(-1) + res_b_dpopbar;

  // The COMPOSITE target. ⚠ Unlike dwelling, there is NO _LIVE AUSPAC: production's belief and
  // live employment targets agree on every leg this port carries, so a rename would be
  // decoration. (The live-only a_n_rw leg on ln_rw_level is M4 -- AUSPAC's real wage is
  // entangled with employment itself -- and it creates a rename obligation THEN, not now.)
  [name='AU_L_TARGET']
  AU_L_TARGET = AU_L_O + au_l_hat_w*AU_L_HAT;

  // The PAC host. The b5_n-analogue contemporaneous demand leg is kept and
  // ESTIMATED; production loads b5_n = -0.0231 on the output GAP, AUSPAC loads
  // GDP GROWTH — a different object, disclosed. Production's b2_n/b3_n/b4_n further
  // AR lags are not ported (b4_n is itself zero).
  // P60 (R3): production's host (au_pac.mod:2257) — speeds b0_n/b1_n, the further lags
  // b2_n/b3_n (b4_n = 0) as SEPARATE additive regressors (§1.-73), and its contemporaneous
  // gap leg b5_n on the non-mining gap = AU_Y_GAP/w_qn_nm. au_l_dy (GDP growth, AUSPAC's
  // own object) is RETIRED at 0 — production has no such leg.
  // ⚠⚠ THE DEEP LAGS ARE DECLARED STATES, NOT INLINE diff(log(AU_N(-k))) (P60, pass 1 killed
  // at calibrateresiduals): the inversion harness truncates the dbase to the window before
  // Dynare builds its lag auxiliaries, so any lag deeper than TWO quarters is NaN at the
  // window's first rows (AUX_DIFF_LAG_622/629, p60_nan_probe). AU_DLN_L1 = diff(log(AU_N(-1)))
  // needs t-2 (the business_inv precedent, fine); AU_DLN_L2 = AU_DLN_L1(-1) is a declared
  // state whose history employment.m puts on the dbase, so the host's b2_n/b3_n legs read
  // AU_DLN_L2 and AU_DLN_L2(-1) with no auxiliary deeper than the harness supports.
  [name='AU_DLN_L1']
  AU_DLN_L1 = diff(log(AU_L_MKT(-1)));
  [name='AU_DLN_L2']
  AU_DLN_L2 = AU_DLN_L1(-1);
  // ⭐ M6 STAGE 7 STEP I: production's dln_n_3 (au_pac.mod:2749), the third rung of the same
  // lag chain, written exactly as production writes it. ⛔ INERT ON ARRIVAL AND INERT IN
  // PRODUCTION TOO: dln_n_3 is read by ZERO production equations and is classed
  // REPORTING-ONLY in the coverage inventory, so an AUSPAC AU_DLN_L3 that nothing reads
  // REPRODUCES that inertness rather than manufacturing it -- the AU_H_GAP precedent nine
  // equations up in supply.mod. The host below deliberately still stops at AU_DLN_L2, which
  // is production's own au_l_pac_L2 structure.
  [name='AU_DLN_L3']
  AU_DLN_L3 = AU_DLN_L2(-1);

  [name='AU_HRS_PAC']
  // ROW IG5 (register 1.-553): the host is MARKET employment. Production's ported speeds are kept (its host is non-mining employment, 98 % of the
  // total; AUSPAC's market host is 65 %): DISCLOSED. The native NLS fit on the market series is reported beside the port.
  diff(log(AU_L_MKT)) = au_ecm_pac_l*(AU_L_TARGET(-1) - log(AU_L_MKT(-1)))
  + au_l_pac_L1*diff(log(AU_L_MKT(-1)))
  + au_l_pac_L2*AU_DLN_L2
  + au_l_pac_L3*AU_DLN_L2(-1)
  + pac_expectation(pac_l)
  // ⛔⛔ M5 STEP E: NOT REPOINTED, REFUSED ON A MEASUREMENT. Production's :2257 reads
  // (yhat_nm_dem/w_qn_nm)*b5_n and au_l_ygap_sr ALREADY carries the /w_qn_nm fold
  // (employment.m:41) -- the coefficient is right, the object is wrong. But AUSPAC's
  // AU_YHAT_NM_DEM TRENDS -10.85 pp across the sample (sd 0.0341, sd 0.0133 DETRENDED),
  // against production's, which is stationary BY CONSTRUCTION (:3728 cancels :2486). This is
  // a LEVEL leg, so it would inherit the whole trend. DECISION_RULE_M5E.md §2.
  // ⭑⭑⭑ M6 STAGE 1 (DECISION_RULE_M6S1.md): THE OBJECT IS AU_YHAT_NM_DEM, production's own
  // yhat_nm_dem. The coefficient ALREADY carried the /w_qn_nm fold, so only the object moved.
  // ⚠ §1.-188 REFUSED THIS LEG ON A TREND MEASUREMENT (AU_YHAT_NM_DEM walks -10.85 pp across the
  // sample), and that refusal stated its cost on the LEVEL PATH while the battery scores an IRF --
  // a DIFFERENCE of two runs from one launch point, in which a deterministic drift largely
  // cancels. The two were never connected. S1.0 lands the leg to MEASURE that, with both outcomes
  // pre-registered: if a gate wall breaks the refusal is vindicated and the trend repair (S1.2)
  // comes first. ⭑ A HISTORY STATISTIC DOES NOT BOUND AN IRF.
  // Production's :2257 is (yhat_nm_dem/w_qn_nm)*b5_n; au_l_ygap_sr = b5_n/w_qn_nm (employment.m:41).
  + au_l_ygap_sr*AU_YHAT_NM_DEM
  + au_l_dy*diff(AU_Y_GAP)   // ROW SP.C1 v3: supply-neutral (was diff(log(AU_Q_NM))) // ROW DP5 (R142, register 1.-683): market GVA growth, not total GDP -- the government's own production employs AU_N_NMK, not this host
  + res_AU_L_MKT;

  // The O-target's structural equation: desired employment scales with TREND EMPLOYMENT,
  // read at a lag so the block stays recursive against the demand identity. The
  // elasticity stays ESTIMATED — see below, and see the block report for why that is a
  // STRONGER result than imposing it.
  //
  // §1.-77, AND IT RETIRES A NAMED DEBT AND AN ESTIMATE TOGETHER. §1.-73 shipped this as
  // an accelerator on OBSERVED output with the elasticity ESTIMATED (0.6661) — "the ONLY
  // AUSPAC target elasticity that is estimated", disclosed there with its reason:
  // "production never writes a level elasticity of employment to output down (its target
  // is homogeneous in the output GAP, trend employment comes from the supply block), and
  // AUSPAC has no productivity trend to impose unit homogeneity against — imposing 1
  // would make employment grow at GDP's rate". THAT REASON IS NOW VOID. AUSPAC has a
  // supply block, and production's own decomposition is
  //     ln_N = ln_N_star + ln_n_level      (au_pac.mod:2607)
  // with ln_N_star carrying population x participation x (1 - u*), i.e. TREND EMPLOYMENT,
  // and the PAC block error-correcting only the GAP n_hat on top of it. AUSPAC's host
  // is on the LEVEL log(AU_N), so its O-target must carry that trend — AU_NSTAR_L — and
  // the gap content stays where Design II already puts it -- since M3 STAGE A that is
  // au_l_hat_w*AU_L_HAT, production's own var_n, not the retired a_n_y_w*AU_Y_GAP leg.
  // Against AU_NSTAR_L a unit elasticity means employment grows at TREND EMPLOYMENT's
  // rate, which is the restriction production imposes BY CONSTRUCTION; against observed
  // GDP it would have meant growing at GDP's rate, which is what §1.-73 correctly
  // refused. ⚠ THE ELASTICITY IS LEFT FREE AND IT COMES OUT AT ~1 ON ITS OWN — that is
  // the result, and imposing it would have destroyed the evidence. "Never impose a
  // stylised fact against a significant estimate" cuts both ways: here the estimate
  // AGREES with the restriction, and saying so is worth more than asserting it.
  // Actual output still reaches employment through the SHORT-RUN host leg au_l_dy —
  // trend in the target, actual in the short-run leg, the §1.-76 rule.
  [name='AU_HRS_TARGET', rename='AU_L_tmp->AU_L_O']
  AU_L_tmp = au_hrs_tar_const + au_hrs_scale*AU_LSTAR_MKT_L(-1) + res_AU_L_O;   // ROW IG5: labour-supply-consistent MARKET employment

end;

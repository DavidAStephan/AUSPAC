// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC consumption block — the FIDELITY-PORTED unit (register §1.-136, rule P48).
// Successor to the estimable composite-target pilot (§1.-70 Step 1 part 2): the
// perceived-law companion is now PRODUCTION'S BELIEF VAR, state-mapped, and the host
// speeds are PORTED from production (§1.-136 struck the never-toward-production bar
// for the fidelity-first phase; native estimates are archived in the block report).
//
// WHAT CHANGED AT P48 (2026-08-24), and what did not:
//   * companion: the diagonal AR(1) perceived laws are replaced by production's
//     belief-VAR laws (au_pac.mod b_* block :2075/:2097/:2106/:2103 + belief tau
//     AR), mapped onto AUSPAC states with VISIBLE unit bridges. Cross-state entries
//     are the point — §1.-97 measured every AUSPAC cross-state h at exactly zero.
//   * two NEW companion states: AU_I_GAP_LAG (production's AR(2) rate belief) and
//     AU_TAU_PAYG_GAP (ruled §1.-136: the 20.4 % consumption expectation share).
//   * target: gains production's direct cyclical-income leg (mapped onto AU_Y_GAP
//     via the BELIEF c_hat combo weights — NOT the live :2140 ln_QN_cyc object,
//     which is a de-drifted POTENTIAL level AUSPAC does not carry; the dd trend
//     AU_HH_OCOR_L is AUSPAC's carrier of that permanent-income content) and the
//     a_c_PAYG tau leg. Production's wealth/HtM target legs (a_c_w, beta_cl/ct/cp)
//     read states AUSPAC lacks — NOT ported, recorded for stage 5.
//     ⭐ SUPERSEDED AT M6 STAGE 7 STEP G (2026-08-29): those four legs ARE now ported, into the
//     LIVE target only. The states they read landed at STAGE 7 STEPS E and F. See STEP G below.
//   * host: EC speed and lag PORTED (b0_c, b1_c); b3_c*AU_Y_GAP short-run leg
//     ADDED; b2_c NOT added (0, CLOSED NEGATIVE 2026-08-18, principal-directed).
//   * every ported value is READ from dynare/aux/model_object.json by
//     consumption.m (never typed); the .mod carries placeholder defaults only.
//   * trend drift/AR and the target constant stay NATIVELY ESTIMATED — they are
//     dd-form objects with no production counterpart (the disclosed exception).
//
// MEASURED API CONSTRAINT (2026-08-20, unchanged): the target equation of a
// pac_target_info block may contain NOTHING but declared components, so the trend
// enters as the log-level variable AU_HH_OCOR_L and every gap leg carries a single
// combined coefficient (au_c_tw_*, assembled in consumption.m from the direct
// production leg plus the pv-anchor weight — two channels, one component).
//
// Coefficient policy under §1.-136: target loadings and companion laws IMPOSED at
// production's values (PORTED, tagged for Check V); speeds PORTED (natives
// archived); trend/constant estimated; nothing calibrated silently.
//
// WHAT CHANGED AT P52 (2026-08-24, driver PORT_ORDER §1 row 1; register §1.-141):
//   * the INCOME OBJECT of the O-target. Production's LIVE c_hat income leg
//     (au_pac.mod:2140) reads (ln_QN_cyc − ln_QN_g − phi_fo*w_qn_m*ln_QN_m_cyc)/norm_c_inc:
//     de-drifted POTENTIAL net of tax-financed government OUTPUT and the foreign-
//     owned mining slice, normalised to private-income units (a_c_y = 1). That is
//     the log-linearisation of PRIVATE DOMESTIC POTENTIAL INCOME; AUSPAC is a
//     levels model, so it carries the LEVEL: AU_HH_YPOT = exp(AU_YSTAR_L) − w_nm_g*AU_G
//     (w_nm_g READ from model_object.json = production's own-production share of G),
//     read LAGGED as production does. It replaces real labour income AU_HH_DIR =
//     COE/PQ, which §1.-140(3) found SIGN-relevant on eps_g (a G boom RAISED the
//     AUSPAC's target; production's falls).
//   * NOT ported, disclosed: the phi_fo*w_qn_m mining slice (0.0826 of the base —
//     needs a mining-capacity state, owed to port #2 mining) and the w_gi*n_gi
//     government-investment term (0.00077; AUSPAC carries no public GFCF).
//   * AU_HH_DIR stays in the joint as an identity (WALL 1 / probes read it); no
//     target reads it any more.
//
// WHAT CHANGED AT P53 (2026-08-24, P52's K3 fired — FINDINGS_P52.md §2): the HOST
//   gains production's wage-bill leg alpha_c_wb*((pi_w-pi_c)/100 + diff(ln_n))
//   (au_pac.mod:2134, 0.18 READ) — production's labour-income transmission into
//   consumption lives in the HOST, not the target (its target legs beta_cl/ct/cp
//   are composition terms; its belief companion holds wt_H_real_gap as a pure
//   sink). ⚠ THE HOST HALF OF THAT SENTENCE IS NOW MEASURED TO BE INERT (STEP G): production's
//   ln_c_level carries the same states again at b_HtM = b_HtM_tr = b_HtM_pr = alpha_c_w = 0,
//   all four EXACTLY. The composition states reach consumption through the TARGET alone.
//   AUSPAC object: diff(log(AU_HH_DIR(-1))) net of trend labour-income growth
//   diff(AU_YSTAR_L(-1)) — the P50 mean-zero construction; transfers dropped.
//
// WHAT CHANGED AT M3 STAGE C (2026-08-27, register §1.-178; DECISION_RULE_M3C.md):
//   * ⭑⭑⭑ THE COMPANION IS NOW THE SHARED BELIEF CORE. This block was the LAST of the six
//     still carrying its OWN duplicate laws for the five core states, which is why STAGE B's
//     four-sector un-collapse never reached it and `c` stayed the only LIVE block below 90 %
//     (FINDINGS_M3_STAGE_B.md §7.1). Members go 8 -> 14: the block's own three
//     (AU_HH_OCOR_L, AU_YH_RATIO, AU_TAU_PAYG_GAP) plus ELEVEN core states.
//   * ⛔ AU_S_GAP / AU_S_GAP_LAG / AU_PIBAR are the three core states DELIBERATELY LEFT OUT --
//     no reader exists for them in the core because their only production route is var_pi_m,
//     which the core does not emit (M4). See the var_model comment for the measurement.
//   * ⛔ NO NEW COMPONENT AND NO AU_C_HAT. Production's own frozen literal
//     h_pac_c_var_c_hat_lag_1 = 0.0000000000000000 (au_pac.mod:988) and rho_c_aux = 0, so
//     c_hat is a STATIC combination of the other states -- exactly the shape AU_HH_TARGET
//     already has. An AU_C_HAT state would be decoration. The five loose components stay.
//   * ⭑⭑ AMENDMENT C6: AU_YH_RATIO (production's var_yh) gains the SAME four-sector combination.
//     It is STAGE B's C7 one law removed, and it carries 61.8 % of this block's belief weight.
//     The retired w_qn_c_sum ALSO dropped agriculture, so AU_Y_GAP was over-loaded 1.6195x there
//     on top of the core's own collapse. Measured separately from C1-C5, as C7 was.
//   * the ten companion-law parameters this block owned are RETIRED (the core's bc_* literals
//     replace them, verified equal to 0.00e+00 by auspac/aux/nc_m3c_control.py before the
//     edit); the pv chain in consumption.m keeps them as LOCALS and asserts the equality.

// WHAT CHANGED AT M6 STAGE 7 STEP G (2026-08-29, register §1.-201;
// research/dd_twin_m6_2026-08-29/PREREG_M6_S7G_CHAT_LIVE_TARGET.md):
//   * ⭑⭑⭑ THE LIVE TARGET GAINS PRODUCTION'S FOUR INCOME-COMPOSITION TILTS (au_pac.mod:2140):
//     beta_cl on wt_H_real_gap, beta_ct on (tr_H_real_gap - tr_H_fisc), beta_cp on
//     prop_H_real_gap and a_c_w on wealth_gap, each NET of yh_inc_agg. Every state landed at
//     STAGE 7 STEPS E and F; six new varexo, four new parameters, ONE equation touched.
//   * ⭐ THE FOUR PROPENSITIES SUM TO EXACTLY 1.0 (1 - sum = 0.0, bit-exact), so the block is a
//     pure COMPOSITION TILT and the aggregate loading on yh_inc_agg is EXACTLY -1. The driver
//     that scoped this step said -0.9800; that is corrected here and in the register.
//   * ⛔⛔ THE BELIEF COMPANION IS UNTOUCHED AND MUST STAY SO -- production's own Zimic split.
//   * ⛔⛔ `a_c_w` IS RENAMED `au_c_w` FOR CHECK D: it is a SUBSTRING of this block's own
//     `alpha_c_wb`, and this file calls dyn_ols, whose parser resolves parameters by strfind.
//   * ⚠ G22 answered by measurement, not by ruling: NO second consumption pass is needed. The
//     six states get no dbase history (this block loads the COLD dbase.mat by construction) and
//     enter only an equation that is neither estimated nor evaluated here.
//   * ⚠ G23 RAISED: this equation's PRE-EXISTING gap legs are contemporaneous where production
//     lags every c_hat regressor. NOT fixed inside a port step; STEP G's own legs are at (-1).

@#define pac_params = ["au_beta_discount_consumption", "au_ecm_pac_consumption", "au_hh_cor_pac_L1"]
@#define pac_vals   = [0.98, 0.20, 0.10]

eparams_c = struct();
@#for i in 2:length(pac_params)
eparams_c.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_HH_YPOT
AU_WB_L
AU_HH_OCOR_L
AU_HH_COR
// ⭐ M6 STAGE 7 STEP L2: production's dln_c (au_pac.mod:2353), named rather than inline.
AU_DLN_C
AU_HH_COR_tmp
AU_TAU_PAYG_tmp
AU_HH_TARGET_tmp
AU_HH_TARGET
AU_YH_RATIO_tmp
// ⭐⭐⭐ T16 / STAGE 8a: production's pv_yh (au_pac.mod:2753), the 15-leg belief-VAR PV literal.
// It has NO companion counterpart -- production's var_c carries a_c_yh*yh_ratio_hat(-1) and no
// PV term -- so this state is LIVE-ONLY: it is absent from esat_consumption's eqtags and from
// pac_target_info, and it is cherrypicked into the joint model on its own name.
AU_PV_YH
// ⚠ AU_I_GAP, AU_I_GAP_LAG, AU_PI_GAP, AU_Y_GAP and AU_U_GAP ARE NO LONGER DECLARED HERE.
// M3 STAGE C moves them to the SHARED BELIEF CORE, whose laws are production's own b_* block
// with the FOUR-SECTOR VA distribution intact. This block's hand-rolled duplicates COLLAPSED
// that distribution onto AU_Y_GAP, which is why AU_Y_GAP read 2.06x here while ih and pQ_nm --
// already on the core -- read in-band after STAGE B.
AU_YH_RATIO
AU_TAU_PAYG_GAP
;

// ---- THE SHARED BELIEF CORE (register §1.-173/-177). 88 % of the belief layer is the SAME
// states rebuilt six times, so it is built ONCE and included. GENERATED from the compiled
// production model by auspac/aux/make_belief_core.py -- never edited here. `consumption` was
// the LAST of the six blocks still carrying its own copy (DECISION_RULE_M3B.md §6.0), and that
// is the whole content of M3 STAGE C.
@#include "belief_core_decl.inc"

// ---- ⭐⭐⭐ ROW B1 (register §1.-390): production's 12 INSULATED BELIEF laws as PREFIXED states AU_BS_*,
// generated by the same make_belief_core.py. Unlike the core above they ARE cherrypicked (consumption.m),
// so the JOINT model carries belief states a PV literal can read. At B1 nothing reads them. [superseded] NL7-F2 2026-09-27: ROW B2 wired the eleven b_* slots to read AU_BS_* (consumption.m); 11 of 12 AU_BS_* states are now read by AU_PV_YH/AU_PV_I/AU_PV_I_UIP.
@#include "belief_state_decl.inc"


varexo
// ⭑ M5 STEP E: AU_Y_GAP IS EXOGENOUS HERE AGAIN. It was a companion member; at M5 STEP E the
// member became AU_YHAT_NM -- production's actual var_yhat_nm (aux_consumption.mod:143 lists
// it, while `yhat_au` is an UNTAGGED identity there, :180, and is NOT a member). What still
// reads AU_Y_GAP in this block is LIVE and its production counterpart genuinely reads yhat_au
// (:2134 b3_c, :2137 yh_ratio_hat, :3348 tau_PAYG_gap), so exogenous-from-dbase is correct and
// cherrypick resolves it against identities/model.inc:8.
AU_Y_GAP
AU_YSTAR_L
AU_NSTAR_L    // ROW IG7a (register 1.-568): the wage-bill level's trend, trend employment + trend productivity, foreign reads
AU_EFF_L
AU_LSUP_L
AU_NSUP_L
AU_QNM_CYC
AU_ELS_L      // ROW N1.10: effective labour supply (supply.mod), foreign read
AU_QM_TREND   // ROW N1.10: the mining trend (exogenous), foreign read
AU_HH_DIR
res_AU_HH_OCOR
res_AU_HH_COR
// ⚠ res_AU_I_GAP / res_c_pigap / res_c_ygap / res_c_ugap ARE RETIRED WITH THEIR EQUATIONS.
// The core declares res_bc_* for the same five states (belief_core_decl.inc). A declared-but-
// unread name is what Check N S3 exists to catch, so they go with the laws that owned them.
res_AU_YH_RATIO
res_c_taupayg
// ⭑⭑⭑ M6 STAGE 7 STEP G: the FOUR income-composition legs of production's LIVE c_hat
// (au_pac.mod:2140) need six household states. All six are ENDOGENOUS in the joint model --
// fiscal.mod builds them ([H9] [H10] [H11] [H13] [H17]) and tr_H_fisc at :542 -- and are
// declared varexo HERE, the established cross-block idiom: fiscal.mod itself declares
// AU_HH_COR / AU_HH_OCOR_L / AU_IH / AU_PH_GAP varexo while they are endogenous elsewhere,
// and this file already reads a LAGGED varexo (AU_Y_GAP(-1), AU_TAU_PAYG_LIVE).
// ⛔⛔ NO dbase HISTORY IS BUILT FOR THEM, AND THAT IS THE DESIGN, NOT AN OVERSIGHT.
// consumption.m loads dbase.mat -- the COLD data bridge -- where every other block loads
// dbase_updated.mat, so this block can NEVER see a later block's series (warm run or cold).
// The six states enter ONLY AU_HH_TARGET_LIVE, which is neither dyn_ols-estimated (:253,
// AU_HH_OCOR_TARGET alone) nor equation.evaluate'd (:318, the BELIEF target). If that is
// wrong the block aborts here and G22's option (C) -- a second consumption pass after fiscal
// -- is required; that is the step's P1/K1 and it is the reason this comment is falsifiable.
AU_TR_H_REAL_GAP
AU_WEALTH_GAP   // ROW SP.E: AU_WT_H_REAL_GAP, AU_PROP_H_REAL_GAP, AU_TR_H_FISC left with their legs (an unused varexo is a strict-preprocessing error)
AU_WT_H_REAL_GAP   // ROW SP.F v3: back -- read by the host's after-tax wage-bill leg
// ---- ⭐ M6 STAGE 7 STEP G2: the two cash-flow states of production's LIVE HOST
// (au_pac.mod:2134, alpha_DSR / alpha_dep). Both are ENDOGENOUS in the joint model --
// fiscal.mod builds them ([H13] AU_DSR_GAP, [H-dep] AU_DEP_INC_GAP) -- and varexo HERE,
// the same cross-block idiom as the six STEP G states above.
// ⛔⛔ AND THE PREMISE ABOVE IS WEAKER FOR THESE TWO, DELIBERATELY SO. STEP G's six enter
// AU_HH_TARGET_LIVE ONLY, which is neither dyn_ols-estimated nor equation.evaluate'd.
// THESE TWO ENTER THE PAC HOST, which pac.initialize / pac.update.expectation do touch, and
// neither is in the COLD dbase.mat this block loads (measured 2026-08-29: absent from
// dbase.mat, present in dbase_updated.mat). If the host cannot carry a history-less varexo
// the block ABORTS HERE -- that is STEP G2's KQ5, and it is why this comment is falsifiable.
AU_DSR_GAP
AU_DEP_INC_GAP
;

parameters
au_hh_ocor_drift
au_hh_ocor_ar_L1
au_consumption_tar_const
@#for el in pac_params
@{el}
@#endfor

au_hh_ypot
// ---- PORTED companion coefficients (production belief VAR; set by consumption.m) ----
// ⚠ M3 STAGE C: lambda_q / sigma_q / a1_i / a2_i / alpha_i_belief / beta_u_belief /
// lambda_pi_belief / kappa_pi_belief / rho_u_gap / au_okun_map ARE RETIRED. The five laws they
// parameterised are now the shared core's, at the core's OWN bc_* literals -- which
// auspac/aux/nc_m3c_control.py verified equal to these ten, to 0.00e+00, BEFORE the migration.
// consumption.m keeps them as a LOCAL `bel` struct for the pv chain only (see the comment on
// au_c_tw_*_live below), and ASSERTS each equals its bc_* AUSPAC, so the two cannot drift.
rho_tau_PAYG
alpha_tau
rho_yh_aux
a_yh_y
a_yh_u
// ⚠ M3 STAGE C C6: w_qn_c_sum IS RETIRED. AU_YH_RATIO now carries production's four-sector
// split at the core's own bc_w_qn_* weights, so the collapsed sum has no reader here. It
// survives as a LOCAL in consumption.m for the seven-state pv chain alone.
phi_fo_w_qn_m
au_ypot_qk          // ROW N1.10: kappa_qk_m, the capital share of mining capacity (READ in consumption.m)
au_elsqmt_launch    // ROW N1.10: launch value of AU_ELS_L - AU_QM_TREND (READ from the dbase; the au_wb_l_launch idiom)
// ---- PORTED host coefficients ----
b3_c
alpha_c_wb
// ---- P57 (R3): the launch value of the wage-bill LEVEL object — a CONSTANT, no economics ----
au_wb_l_launch
// ---- combined target-leg weights (direct production leg + pv-anchor share; consumption.m) ----
// ⭑ M2: the BELIEF weights (au_c_tw_*) and the LIVE weights (au_c_tw_*_live) are now SEPARATE
// parameters. They were SHARED, which forced the mint to see the LIVE/PV weight on the state
// carrying 61.8 % of this block's belief weight -- an 11.6x under-load. See AU_HH_TARGET below.
// au_c_tw_y and au_c_tw_u are GONE: production's COMPANION has a_c_y = a_c_u = 0 exactly.
au_c_tw_i
au_c_tw_pi
au_c_tw_yh
au_c_tw_tau
au_c_pvtax   // ROW SP.F: the PAYG gap's live-target loading = au_c_tw_tau x its PV weight (DERIVED in consumption.m)
// ⭐⭐⭐ T16 / STAGE 8a RETIRED au_c_tw_yh_live / au_c_tw_u_live / au_c_tw_y_live. They were
// the three PV shares of the SEVEN-STATE reduced form in consumption.m, and AU_PV_YH replaces
// the whole collapse with production's own literal at unit weight (a_c_yh = a_c_pv = 1 makes
// production's income block EXACTLY pv_yh(-1)). A declared-but-unread name is what Check N S3
// exists to catch, so they go with the chain that owned them -- the res_AU_I_GAP precedent above.
// ⭑ The two survivors now hold the DIRECT c_hat legs alone (a_c_i/100, a_c_pi/100), which makes
// them EQUAL to their belief twins -- production's live c_hat and companion var_c load a_c_i and
// a_c_pi identically. consumption.m asserts that equality (CONTROL C-T16d).
au_c_tw_i_live
au_c_tw_pi_live
// ---- M6 STAGE 7 STEP G: production's income-composition tilts (au_pac.mod:2140) ----
// ⭐ THESE FOUR SUM TO EXACTLY 1.0 (measured: 1 - sum = 0.0, bit-exact). That is an
// ADDING-UP RESTRICTION, not a coincidence: the P1/F3 recomposition is a pure TILT of the
// COMPOSITION of household income, and the aggregate loading on yh_inc_agg is exactly -1.
// consumption.m asserts it. ⛔ The driver said -0.9800; it is -1.0.
beta_cl
beta_ct
beta_cp
// ⛔⛔ CHECK D RENAME, AND IT WOULD HAVE CRASHED THE PILOT. Production's name is `a_c_w`,
// which is a SUBSTRING of this block's own `alpha_c_wb`. Dynare's OLS parser resolves a
// parameter node with strfind (parse_ols_style_equation.m:322 -- Check D's founding defect),
// and THIS file calls dyn_ols, so the production name would have handed a 2-vector to a
// scalar test. `au_c_w` is collision-free against all 632 compiled AUSPAC parameters, as are
// the three beta_c* above. consumption.m asserts au_c_w == production's a_c_w.
au_c_w
// ---- ⭐ M6 STAGE 7 STEP G2: production's LIVE HOST cash-flow coefficients (au_pac.mod:2134).
// ⛔⛔⛔ THESE ARE FOLDED, AND THE FOLD IS FORCED BY DYNARE'S PAC GRAMMAR, NOT CHOSEN.
// Writing production's own expressions -- alpha_DSR*(AU_DSR_GAP - AU_DSR_GAP(-1))/100 and
// alpha_c_wb*au_wsav_tl*(...) -- was tried FIRST and the preprocessor rejected the whole block
// with "Unsupported expression in PAC equation" (measured: run S7I1, 2026-08-29). The PAC
// additive-part parser accepts each non-EC term ONLY as `<one parameter> * <one variable>`:
// no parameter PRODUCTS, no division by 100, no parenthesised (A - B). That is exactly why
// the standing rule says WRITE A DIFFERENCE AS TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER.
// So each production coefficient is folded ONCE, in consumption.m, READ and never typed:
//     au_c_dsr  = alpha_DSR  / 100          (production -0.1006, PERCENT -> fraction)
//     au_c_dep  = alpha_dep  / 100          (production +0.05,   PERCENT -> fraction)
//     au_c_trwb = alpha_c_wb * w_sav_T/w_sav_L   (0.18 x 0.171875; tr_H_real_gap is FRACTION,
//                                                 so it takes NO /100 -- see the host note)
// ⭑ The /100 has NOT disappeared; it moved from the equation into a read fold, and the block
// report prints both production inputs beside each folded value so the bridge stays visible.
// ⭑ Names checked against all 636 compiled AUSPAC parameters in BOTH directions -- `au_w_sav_tl`,
// the natural spelling for the third, is SHADOWED by fiscal.mod's `au_w_sav_t` (Check D's
// founding defect) and was rejected for that reason.
au_c_dsr
au_c_dep
au_c_trwb
// ⭐ M6 STAGE 8 ITEM B — the rent leg of production's dln_c. Both are PORTED and both already
// exist in the joint model (supply.mod:231/233), so duplicating the declaration here adds NO
// parameter to the joint count: trap 35's remedy, since a block compiles against its OWN .mod.
// ⭑ Names checked against all 663 compiled AUSPAC parameters in BOTH directions before the first
// compile — neither contains, nor is contained by, any other (this block runs dyn_ols, which
// resolves by substring, so short-inside-long would have been the dangerous direction).
au_chi_csup
au_s_crent
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

// ⭐ ITEM B: values are supply.mod:285/288's literals VERBATIM. consumption.m's control B-C4
// asserts both against production's own chi_csup / s_crent, so the inline rent leg that
// data/build_dbase.m must recompute (it runs before every block and cannot read dbase.AU_DLN_C)
// cannot silently diverge from the parameterised one here.
au_chi_csup = 1;
au_s_crent = 0.217552;

au_hh_ocor_drift = 0.005;
au_hh_ocor_ar_L1 = 0.30;
au_consumption_tar_const = 0.0;
au_hh_ypot = 1;

// Placeholders — every one of these is OVERWRITTEN by consumption.m from
// dynare/aux/model_object.json before anything is minted or evaluated.
// ⚠ M3 STAGE C: the ten core-law placeholders are gone with their parameters; the core's own
// literals arrive through belief_core_vals.inc below.
rho_tau_PAYG = 0.92;  alpha_tau = 0.05;
rho_yh_aux = 0.78;  a_yh_y = 0.12;  a_yh_u = -0.07;
b3_c = 0.03;
phi_fo_w_qn_m = 0.0826;   % P63: phi_fo*w_qn_m, the foreign-owned mining slice of the income base (READ)
alpha_c_wb = 0.18;
au_ypot_qk = 0.51;  au_elsqmt_launch = 0;   % ROW N1.10 placeholders -- consumption.m SETS both
au_wb_l_launch = 0;   % placeholder — set by consumption.m to the dbase launch value of the wage-bill level (ROW IG7a (register 1.-568))
// Placeholders only -- consumption.m SETS every one from the compiled model.
au_c_tw_i = -0.01;  au_c_tw_pi = 0.01;  au_c_tw_yh = 1.0;  au_c_tw_tau = -0.10;  au_c_pvtax = -0.10;   // ROW SP.F v2: both set in consumption.m
au_c_tw_i_live = -0.01; au_c_tw_pi_live = 0.01;
// STEP G placeholders -- consumption.m SETS all four from model_object.json.
beta_cl = 0.51; beta_ct = 0.27; beta_cp = 0.09; au_c_w = 0.12;
// STEP G2 placeholders -- consumption.m SETS both from model_object.json.
au_c_dsr = -0.001006; au_c_dep = 0.0005; au_c_trwb = 0.030938;

@#include "belief_core_vals.inc"

// The companion: production's belief VAR, state-mapped. AU_I_GAP_LAG is a member
// (production's AR(2) rate belief) but NOT a target component — a2_i = 0 in the
// compiled model, so its pv weight is provably zero and consumption.m asserts it.
// `structural`: production's belief VAR is triangular-A0 (contemporaneous slack
// in the rate law, contemporaneous Okun in the u law) — the design2 units' idiom, and it is
// REQUIRED once the core is in: the core's own laws carry the same triangular A0.
//
// ⭑⭑ M3 STAGE C: the companion is now the SHARED CORE plus this block's own THREE states.
// The three new sector gaps (AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP) MUST be members,
// because the core's AU_PI_GAP and AU_U_GAP now READ them (production's four-sector VA
// combination, au_pac.mod:2103/:2106) instead of collapsing the combination onto AU_Y_GAP.
// A state the target's components depend on that is NOT a member cannot carry h weight --
// the §1.-97 / §1.-173(4) mechanism.
//
// ⛔ THREE CORE STATES ARE DELIBERATELY OMITTED, and this DEPARTS from the dwelling/business_inv/
// employment template, on the blocks/prices.mod:341-345 precedent and for a MEASURED reason:
// no equation IN THE SHARED BELIEF CORE reads AU_S_GAP, AU_S_GAP_LAG or AU_PIBAR, because their
// ONLY route to any target in production runs through `var_pi_m`
// (aux_consumption.mod:216, b_pm_s_belief*(s_gap(-1) - s_gap_lag(-1))) and thence into
// pi_au_gap via beta_pc_m*(pi_m(-1) - pibar_au(-1)) (:192) -- and pi_m is NOT EMITTED by the
// core, named M4 in belief_core_decl.inc:11.
// ⚠ THAT IS A STATEMENT ABOUT THE BELIEF CORE'S EQUATIONS, NOT ABOUT THE JOINT MODEL. All three
// states carry LIVE laws there (prices.mod's AU_PIBAR on AU_PQ, financial.mod's AU_S_GAP on
// AU_I10Y_GAP and the commodity pair) and they move. Belief and live are different objects --
// confusing them is the §1.-173 class, and Check T resolves drivers in the JOINT model, so the
// scope has to be written into the sentence rather than left to the reader.
// Measured consequence, not a prediction: those
// three states mint EXACTLY 0.000000 in all three blocks that carry them today (Check B,
// ib_nm / ih / n_nm). Including them here would ship three more wired-and-weightless channels
// -- STAGE B's own KILL-4. Their production weight (s_gap 0.15 %, s_gap_lag 0.27 %,
// pibar_au 0.02 %) is recorded as MISSING against the milestone M4, which is the honest
// verdict; INERT would read as a defect AUSPAC created.
// ⭑⭑⭑ [superseded 2026-08-27] M4 STEP B PAID IT. The exclusion above named its own ending
// condition -- "the core does not emit pi_m" -- and belief_core_eqns.inc now does, so the three
// states have a reader and join the tags with AU_PI_M. The paragraph is kept, not deleted:
// it is the record of a correctly-reasoned temporary omission, which is a different thing from
// a licence. See DECISION_RULE_M4B.md.
// ⭑⭑⭑ M4 STEP B: DECISION_RULE_M3C.md §2 excluded AU_S_GAP/AU_S_GAP_LAG/AU_PIBAR because they
//     minted EXACTLY ZERO -- their only route to any target runs through var_pi_m, which the
//     core did not emit. M4 STEP B emits it, so the condition for exclusion is GONE and all
//     four join. Production loads them at s_gap 0.15 %, s_gap_lag 0.27 %, pibar_au 0.02 %,
//     pi_m 0.01 % of |h| -- 0.45 pp for this block.
var_model(model_name = esat_consumption, structural, eqtags = [
    'AU_HH_OCOR_L', 'AU_YH_RATIO', 'AU_TAU_PAYG_GAP',
    'AU_YHAT_NM', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP',
    'AU_QM_GAP', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP',
    'AU_G_GAP', 'AU_YHAT_US', 'AU_DPCOM', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_PIBAR', 'AU_PI_M']);

pac_model(auxiliary_model_name = esat_consumption, discount = au_beta_discount_consumption, model_name = pac_consumption);

pac_target_info(pac_consumption);
  target AU_HH_TARGET;
  auxname_target_nonstationary AU_HH_TARGET_ns;

  component AU_HH_OCOR_L;
    auxname pe_ocor;
    kind dd;
    growth diff(AU_HH_OCOR_L(-1));

  component AU_I_GAP;
    auxname pe_i_gap;
    kind dl;   // ROW DB1.4 (R195, register §1.-753; first attempt §1.-739): was ll. A level member of this block's var_model; dl mints the
               // forecast of its future CHANGES (BDT A.74); the EC on the full target keeps its level pull (§1.-74). The ll form double-counted
               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).

  component AU_PI_GAP;
    auxname pe_pi_gap;
    kind dl;   // ROW DB1.4 (R195, register §1.-753; first attempt §1.-739): was ll. A level member of this block's var_model; dl mints the
               // forecast of its future CHANGES (BDT A.74); the EC on the full target keeps its level pull (§1.-74). The ll form double-counted
               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).

  component AU_YH_RATIO;
    auxname pe_yh;
    kind dl;   // ROW DB1.4 (R195, register §1.-753; first attempt §1.-739): was ll. A level member of this block's var_model; dl mints the
               // forecast of its future CHANGES (BDT A.74); the EC on the full target keeps its level pull (§1.-74). The ll form double-counted
               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).

  // ⛔ THE AU_Y_GAP (pe_c_ygap) AND AU_U_GAP (pe_c_ugap) COMPONENTS ARE GONE, and their absence
  // is the point. A `component` must appear in the equation defining the target -- Dynare's
  // preprocessor enforces it, and enforced it here -- so they had to go with the belief target's
  // y and u legs. Those legs are DEAD at production's own COMPANION values:
  // a_c_y = 0 and a_c_u = 0 (aux_consumption.mod:96,98), against the LIVE a_c_y = 1.
  // ⚠ a_c_y = 0 is LOAD-BEARING and must NOT be synced to the live value -- the companion file
  // argues it at :72-83 and register 1.-55 rules it.
  // ⭑ Both states REMAIN in the joint model with their live laws, and the LIVE target still
  // carries them (au_c_tw_y_live / au_c_tw_u_live). Only the MINT stops decomposing the target
  // along them, which is what production's companion does.

  component AU_TAU_PAYG_GAP;
    auxname pe_c_tau;
    kind dl;   // ROW DB1.4 (R195, register §1.-753; first attempt §1.-739): was ll. A level member of this block's var_model; dl mints the
               // forecast of its future CHANGES (BDT A.74); the EC on the full target keeps its level pull (§1.-74). The ll form double-counted
               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).

end;

model;

  // I(1) permanent-income trend in logs — UNCHANGED from the pilot: an AR(1) in
  // the growth rate (natively estimated; the dd form's own object).
  [name='AU_HH_OCOR_L']
  diff(AU_HH_OCOR_L) = au_hh_ocor_drift + au_hh_ocor_ar_L1*diff(AU_HH_OCOR_L(-1)) + res_AU_HH_OCOR;

  // ---- THE SHARED BELIEF CORE: production's PERCEIVED laws, not its realized ones, and the
  // two DIFFER BY DESIGN (au_pac.mod:2072 'INSULATED BELIEF VAR'). GENERATED from the compiled
  // model by auspac/aux/make_belief_core.py. ⛔ NONE of these may be cherrypicked -- the joint
  // model must keep its LIVE laws (supply's AU_Y_GAP, policy's AU_I_GAP, prices' AU_PI_GAP and
  // AU_U_GAP) and the mint must see these. That is the Zimic split this block already makes for
  // AU_TAU_PAYG_GAP, one file down.
  //
  // ⭑⭑⭑ M3 STAGE C REPLACED FIVE HAND-ROLLED DUPLICATES HERE, and the five differ from the core
  // in exactly the ways the core's header discloses. The two forms are ALGEBRAICALLY IDENTICAL
  // when the sector gaps are equal and the dropped legs are zero -- checked, MATLAB-free and
  // BEFORE this edit, by auspac/aux/nc_m3c_control.py (worst |core - block| 3.6e-15 over 200
  // draws; its negative control, a 1e-6 perturbation of bc_w_qn_nmk, visibly FAILS). So this is
  // a DISTRIBUTION change, not a re-parameterisation. What the core adds, each disclosed by the
  // duplicate it replaces:
  //   * AU_PI_GAP / AU_U_GAP: production's FOUR-SECTOR and THREE-SECTOR VA-weighted gap
  //     combinations (au_pac.mod:2103/:2106) in place of the full-weight collapse onto
  //     AU_Y_GAP. ⭑ THAT COLLAPSE IS THE DEFECT: it gave AU_Y_GAP a COMPONENT's law
  //     (b_yhat_nm, :2075) together with an AGGREGATE's weight -- the pairing production never
  //     has -- and it is the mechanical reason AU_Y_GAP read 2.06x in this block. STAGE B fixed
  //     it for the four blocks that already included the core; this block was the last holdout.
  //   * AU_Y_GAP: the bc_delta*AU_YHAT_US and bc_phi_g_belief*AU_G_GAP legs the duplicate
  //     dropped (production h shares 0.6 % / 0.4 %).
  //   * AU_PI_GAP: the bc_gamma_oil_belief*AU_DPCOM leg the duplicate dropped. Its
  //     alpha_pc/beta_pc_m siblings are still NOT ported -- they read piQ (DATA) and pi_m (M4).
  //   * AU_I_GAP / AU_I_GAP_LAG: IDENTICAL. The core additionally SHOCKS the pure-lag copy
  //     (res_bc_i_gap_lag), which the duplicate did not.
  // ⛔ NO BRIDGE CHANGES. The five w_qn_* sum to EXACTLY 1 and the three w_okun_* to EXACTLY 1,
  // so kappa_pi_belief and bc_okun_map's *100 are untouched. A /100 or *100 anywhere in the
  // un-collapsed legs would be an error, and NC-M3C's L1 leg is what proves it.
  @#include "belief_core_eqns.inc"

  // ⭐⭐⭐ ROW B1: the AU_BS_* laws. The Zimic split, the other way round: the core's laws above must
  // NEVER be cherrypicked (the joint keeps its live laws under those names); these twelve MUST be, under
  // their own names, and each reads AUSPAC's LIVE AU_DPCOM / AU_PI_M / AU_PIBAR where production reads
  // a realised input. None is in esat_consumption's eqtags -- they are joint-model states, not mint states.
  @#include "belief_state_eqns.inc"

  // ⭑⭑⭑ production's var_yh (aux_consumption.mod:227-228), VERBATIM in AUSPAC's namespace:
  //     yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1)
  //                  + a_yh_y*( w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1)
  //                           + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1) )
  //                  + a_yh_u*u_gap(-1)
  //
  // ⭑⭑ M3 STAGE C AMENDMENT C6 — THE FOUR-SECTOR COMBINATION, RESTORED HERE TOO. This is the
  // SAME amendment STAGE B made for `ih` (C7, dwelling.mod's AU_IH_HAT), one law removed: the
  // collapse existed a SECOND time, inside the state that carries 61.8 % of THIS block's belief
  // weight. Until STAGE B built AU_YHAT_NMK_GAP and AU_YHAT_DW_GAP AUSPAC had nowhere to put
  // three of the four legs.
  // ⛔ THE LINE THIS REPLACES HAD **THREE** DEFECTS, all measured before the edit:
  //   1. it collapsed the four sector gaps onto AU_Y_GAP -- the C7 class;
  //   2. it used `w_qn_c_sum = w_qn_m + w_qn_nm + w_qn_nmk + w_qn_dw = 0.9787`, which DROPS
  //      AGRICULTURE. Production's satellite writes w_qn_nm = 0.6043 (aux_consumption.mod:135),
  //      which is the compiled w_qn_nm + w_qn_ag = 0.5830 + 0.0213 EXACTLY -- the satellites fold
  //      agriculture into non-mining, exactly as production's own b_pi_au_gap does;
  //   3. so AU_Y_GAP was loaded at 0.12*0.9787 = 0.117444 where production loads
  //      0.12*0.6043 = 0.072516 -- an over-load of 1.6195x, and most of the 2.06x Check B read.
  // ⛔ NO BRIDGE ON THE FOUR GAP LEGS: all four are FRACTION and the weights are dimensionless.
  // The /100 on AU_U_GAP STAYS -- AU_U_GAP is PERCENT against production's FRACTION u_gap.
  // A bridge on a gap leg, or a missing one on the u leg, is an error.
  // ⭑ THE FIVE WEIGHTS SUM TO EXACTLY 1 (auspac/aux/nc_m3c_control.py L1, |diff| 0.0), so this
  // REDISTRIBUTES a_yh_y rather than re-scaling it -- the distinction that separates STAGE B's C7
  // from the variant PORT_SPEC_ih.md §B.1 refused.
  // ⚠ w_qn_c_sum IS RETIRED, not re-valued. consumption.m keeps the collapsed number as a LOCAL
  // for the SEVEN-STATE pv chain ONLY, which must not move (it sets the LIVE target weights).
  [name='AU_YH_RATIO']
  // ⭑⭑⭑ M5 STEP E: the non-mining slot is AU_YHAT_NM, production's own yhat_nm
  // (aux_consumption.mod:228 writes w_qn_nm*yhat_nm(-1)). NO weight moves -- the five still
  // sum to EXACTLY 1.0 -- so a_yh_y is neither re-scaled nor redistributed, only re-pointed.
  AU_YH_RATIO = rho_yh_aux*AU_YH_RATIO(-1)
              + a_yh_y*( bc_w_qn_m*AU_QM_GAP(-1)
                       + (bc_w_qn_nm + bc_w_qn_ag)*AU_YHAT_NM(-1)
                       + bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)
                       + bc_w_qn_dw*AU_YHAT_DW_GAP(-1) )
              + a_yh_u*(AU_U_GAP(-1)/100) + res_AU_YH_RATIO;

  // ⭑⭑⭑ THE LIVE LAW — production's OWN, au_pac.mod:2137, and it is a DIFFERENT EQUATION from
  // the belief one above. That is not an approximation in AUSPAC; it is production's shape:
  //     yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1) + yhat_au(-1)*a_yh_y + u_gap(-1)*a_yh_u
  // The LIVE law loads **yhat_au** — ONE AGGREGATE VARIABLE — while the COMPANION (var_yh,
  // aux_consumption.mod:227-228) writes the four-sector combination out by hand, because the
  // belief VAR has no yhat_au state. `def_yhat_au` (aux_consumption.mod:180) is exactly that
  // combination, so the two forms are the SAME OBJECT written twice. AUSPAC's AU_Y_GAP IS the
  // AGGREGATE gap (belief_core_decl.inc:19-21 discloses the substitution in the other direction:
  // production's b_yhat_nm is the NON-MINING gap), so `a_yh_y*AU_Y_GAP(-1)` at FULL weight is
  // production's live leg ported EXACTLY.
  //
  // ⛔⛔ THIS SPLIT WAS ADDED AFTER C6 WAS MEASURED AND IT REPAIRS A DEFECT C6 INTRODUCED.
  // AU_YH_RATIO is CHERRYPICKED (its companion law used to be its only law), so C6's four-sector
  // BELIEF form went into the JOINT MODEL as the live law too — where AU_YHAT_NMK_GAP and
  // AU_YHAT_DW_GAP are **EXOGENOUS** and do not move under a shock. That routed
  // w_qn_nmk + w_qn_dw = 0.2777 of the live income channel through FROZEN states and cut the
  // moving part to 0.7223. That is Check J's class -- a coefficient multiplying a state that never
  // moves -- created by a change made to fix Check J's class in the belief layer.
  // ⛔⛔ A CAUSAL CLAIM THAT STOOD HERE IS WITHDRAWN. It read: "Measured consequence:
  // eps_s/consumption_pct went from -0.660 @Q10 to +0.580 @Q31 -- a TIER-1 SIGN INVERSION."
  // The inversion is REAL, but THIS SPLIT DOES NOT FIX IT: with the frozen states removed the leg
  // is +0.615 @Q32, still wrong-signed. The routing was a real defect and NOT the cause. See
  // FINDINGS_M3_STAGE_C.md 7.1a. ⭑ A mechanism that explains a number's DIRECTION is not its
  // CAUSE, and the only way to tell is to remove the mechanism and look.
  // ⭑ THE FIX IS A PORT, NOT A TUNE, AND ITS CASE DOES NOT REST ON THAT LEG: AUSPAC now
  // carries BOTH of production's forms, each where
  // production puts it, which is the same Zimic split this block already makes for
  // AU_TAU_PAYG_GAP and AU_HH_TARGET. The mint sees the four-sector belief law; the joint model
  // runs the aggregate live law.
  // ⭑ AND IT IS STRICTLY MORE FAITHFUL THAN WHAT STOOD BEFORE C6: the pre-C6 live weight was
  // w_qn_c_sum = 0.9787, which DROPPED AGRICULTURE. Production's live leg is a_yh_y*yhat_au at
  // weight 1.0 exactly. The 2.13 % under-load is paid here.
  // ⛔ NO BRIDGE on the income leg (both FRACTION); the /100 on AU_U_GAP stays.
  [name='AU_YH_RATIO_LIVE', rename='AU_YH_RATIO_tmp->AU_YH_RATIO']
  // ⭑ M5 STEP E: THIS ONE CORRECTLY STAYS ON AU_Y_GAP -- production's LIVE :2137 reads
  // yhat_au(-1), and the BELIEF law above now reads yhat_nm. The two laws pointing at two
  // different objects IS the Zimic split; making them agree would destroy it.
  AU_YH_RATIO_tmp = rho_yh_aux*AU_YH_RATIO_tmp(-1) + a_yh_y*AU_Y_GAP(-1)
                  + a_yh_u*(AU_U_GAP(-1)/100) + res_AU_YH_RATIO;

  // Belief tau_PAYG law (aux_consumption.mod var_tau_PAYG_gap): plain AR — the
  // companion member, exactly production's belief/live split: the h is minted
  // off THIS form.
  [name='AU_TAU_PAYG_GAP']
  AU_TAU_PAYG_GAP = rho_tau_PAYG*AU_TAU_PAYG_GAP(-1) + res_c_taupayg;

  // The LIVE production law (au_pac.mod:3348) with the alpha_tau automatic-
  // stabiliser leg — written on a dummy and renamed at cherrypick (the Zimic
  // idiom, as AU_HH_OCOR_TARGET), so the JOINT model runs the live law while
  // the companion mint sees the belief AR above.
  [name='AU_TAU_PAYG_LIVE', rename='AU_TAU_PAYG_tmp->AU_TAU_PAYG_GAP']
  // ⭑ M5 STEP E: STAYS. Production's :3348 reads alpha_tau*yhat_au(-1) -- the AGGREGATE gap.
  AU_TAU_PAYG_tmp = rho_tau_PAYG*AU_TAU_PAYG_tmp(-1) + alpha_tau*AU_Y_GAP(-1) + res_c_taupayg;

  // The COMPOSITE target. Each gap leg carries ONE combined coefficient au_c_tw_*
  // = (direct production c_hat leg) + (a_c_yh x pv-anchor weight on that state),
  // assembled in consumption.m: i/pi from a_c_i, a_c_pi (equation space) plus the
  // pv chain; y from the BELIEF c_hat combo weight a_c_y*((1-phi_fo)*w_qn_m +
  // w_qn_nm + w_qn_nmk + w_qn_dw) plus the pv chain; u purely pv (a_c_u = 0);
  // tau purely direct (a_c_PAYG — no pv path into yh, asserted).
  // ⭑⭑⭑ M2: production's var_c (aux_consumption.mod:231) VERBATIM, at production's own
  // COMPANION values -- which are NOT its live ones, and that difference is the whole port.
  //     c_hat = rho_c_aux*c_hat(-1) + a_c_y*(...) + a_c_i*i_gap(-1) + a_c_pi*pi_au_gap(-1)
  //           + a_c_u*u_gap(-1) + a_c_yh*yh_ratio_hat(-1) + a_c_PAYG*tau_PAYG_gap(-1)
  // ⛔ THREE LEGS ARE DEAD AT PRODUCTION'S OWN COMPANION VALUES AND ARE NOT WRITTEN:
  // rho_c_aux = 0, a_c_y = 0, a_c_u = 0 (aux_consumption.mod:96,98). Writing them is decoration.
  // ⚠ a_c_y = 0 is LOAD-BEARING and must NOT be "synced" to the live 1.0 -- the companion file
  // says so in its own comment (:72-83) and register 1.-55 rules it.
  // ⭑ THE DEFECT THIS FIXES: au_c_tw_yh used to be a_c_yh*wpv(iYH) = 0.0862, the LIVE/PV weight,
  // where the COMPANION loads yh_ratio_hat at a_c_yh = 1.0 -- so the MINT saw the state carrying
  // 61.8 % of this block's belief weight at 1/11.6 of its true loading. Belief-vs-live confusion,
  // the class register 1.-173 names, in the one place it costs the most.
  [name='AU_HH_TARGET']
  AU_HH_TARGET = AU_HH_OCOR_L + au_c_tw_i*AU_I_GAP + au_c_tw_pi*AU_PI_GAP
               + au_c_tw_yh*AU_YH_RATIO + au_c_tw_tau*AU_TAU_PAYG_GAP;

  // ⛔ P49: the LIVE target. Production's LIVE c_hat (au_pac.mod:2140) reads a
  // de-drifted POTENTIAL level for its income leg, NOT the output gap — only the
  // BELIEF form (above, which the mint sees) loads gaps with a_c_y. Putting the
  // belief y-weight in the live target creates a demand feedback production does
  // not have: measured at P48's first parity pass, consumption fell then exploded
  // to +3.35 % @Q60 and PARITY 1/2/3 walls failed. The live y leg is the pv chain
  // only (au_c_tw_y_live = a_c_yh*wpv(Y)); the live potential-level income leg is
  // stage-5 named work. Every other leg is identical in production's live and
  // belief c_hat. Cherrypicked via the Zimic rename idiom; the mint never sees it.
  // ⭐⭐⭐ T16 / STAGE 8a — PRODUCTION'S pv_yh (au_pac.mod:2753), PORTED.
  // ⭑ WHAT THIS OBJECT IS, DERIVED NOT ASSUMED. pv_yh is the discounted present value of the
  // household income-ratio gap under production's INSULATED BELIEF VAR:
  //     pv_yh_t = (1 - beta_c) * sum_k beta_c^k E_(t-1)[ yh_ratio_hat_(t+k) ]
  //             = w' x_(t-1) ,  w' = (1 - beta_c) e_yh' (I - beta_c F)^-1 F
  // with F the companion's reduced form. research/t16_2026-09-01/ reconstructs production's
  // fifteen coefficients from that formula to max |diff| = 4.9e-13 (CONTROL P1), and the closed
  // form on the dominant leg is exact by hand: (1-beta)*rho_yh_aux/(1-beta*rho_yh_aux)
  // = 0.153374953520 against the literal's 0.153374953520.
  //
  // ⭐⭐ THE DESIGN FORK THE DRIVER NAMED IS NOT A FORK, AND THAT IS A MEASUREMENT.
  // (a) copy production's literal vs (b) re-derive from AUSPAC's own belief core: ROUTE T runs
  // (b) over belief_core_eqns.inc's fifteen states + AU_YH_RATIO's companion law and returns
  // (a)'s numbers to 4.9e-13 on every leg AUSPAC can carry. §1.-136 FULL FIDELITY FIRST and
  // internal consistency AGREE here, so the literal is written and the choice costs nothing.
  // The reason is structural: AUSPAC's core IS production's belief VAR, and Check B is what
  // has been holding it there.
  //
  // ⛔⛔ WHAT IT REPLACES, AND WHY THAT IS NOT A SMALL THING. consumption.m built a HAND-MADE
  // SEVEN-STATE reduced form ([YH Y U I ILAG PI TAU], a P48-era object that is NOT the belief
  // core) and collapsed the PV into three parameters. Measured against production in its OWN
  // convention and with Check B's own unit bridges: b_yhat_nm +46.4 %, b_i_gap +41.1 %,
  // b_pi_au_gap +41.1 %, b_u_gap -37.3 %, and ELEVEN states it cannot see at all = 13.8 % of the
  // PV weight mass (b_yhat_dw_gap alone 6.6 %). Separately it used wpv = (1-b)e'(I-bF)^-1 with
  // NO trailing F -- the t-dated PV where production's is (t-1)-dated; on the own-AR leg the two
  // differ by exactly 1/rho_yh_aux = 1.2759984688, verified to ten digits, which is what
  // identifies that gap as a CONVENTION and not an error.
  //
  // ⚠⚠ UNITS (trap 40). Every cross-class bridge below is VISIBLE, and each is Check B's own
  // adjudicated BRIDGE_CONST entry, not a fresh guess: u_gap / s_gap / s_gap_lag / yhat_us are
  // PERCENT in AUSPAC against production's FRACTION (=> /100); AU_DPCOM is FRACTION against
  // production's PERCENT dln_pcom (=> *100). pi_au_gap, i_gap, yhat_nm, q_m_gap, yhat_nmk_gap,
  // yhat_dw_gap and yh_ratio_hat need NO bridge -- same class both sides.
  //
  // ⛔⛔ THREE OF PRODUCTION'S FIFTEEN LEGS ARE REFUSED, EACH CITING AN UPHELD RULING.
  //   b_g_gap (1.620 % of sum|coef|) -- frozen_states_pin.txt:17 rules the bridge question
  //     INCOMMENSURABLE BETWEEN TWO PRODUCTION OBJECTS (g_dem_gap PERCENT vs b_g_gap FRACTION)
  //     and says reopening it "needs a RULING ABOUT PRODUCTION, which is READ-ONLY". So the leg
  //     is written against the FROZEN varexo AU_G_GAP, which IS the b_g_gap slot in production's
  //     own units and therefore needs NO bridge choice. It contributes EXACTLY 0.000e+00 to any
  //     IRF (Check F's measured founding fact) but keeps production's shape and comes alive by
  //     itself if the slot is ever unfrozen -- trap 11's idiom, both objects exist.
  //   pi_m (0.002 %) -- NOT written. [superseded 2026-09-03, ladder row 2.1] the ground that stood
  //     here read: "The joint model's AU_PI_M is a varexo whose zero is NOT pi_ss_au, so the
  //     literal's DEVIATION form (pi_m(-1) - pi_ss_au) has no faithful joint reading: writing it
  //     injects a CONSTANT -2.95e-06 into an equation whose steady state must be 0 (au_pac.mod:3531
  //     "pv_yh = 0 at SS (gap model)")." TRUE until row 2.1; AU_PI_M is now ENDOGENOUS (imports.mod,
  //     the composite au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E) with a STRUCTURAL rest point of
  //     pi_ss_au (prices.m CONTROL C2-C3'), so the deviation form IS readable. The leg stays
  //     UNWRITTEN at row 2.1 so the stage's attribution is the composite's alone; writing it is a
  //     separate, priced candidate (0.002 % of mass, the smallest term in the vector).
  //   piQ (0.0001 %) -- NOT written. DATA blocker, belief_core_decl.inc names it: AUSPAC's
  //     AU_PQ is au_cpi, not a non-mining VA deflator.
  // => coefficient mass WRITTEN 99.998 % ; mass that can MOVE 98.378 %. Both are reported,
  // because Check F's F2 exists to keep exactly that distinction visible.
  //
  // [superseded 2026-09-11, ROW B2 §1.-392] "THE STATES READ ARE LIVE, NOT BELIEF -- INHERITED, NOT
  // INTRODUCED": true from T16 until row B1 (§1.-390) put production's insulated belief VAR into the
  // joint model as AU_BS_*. ⭐⭐⭐ ROW B2: the eleven BELIEF slots now read those states, slot for slot,
  // every coefficient and bridge byte-identical; the three REALISED terms production itself reads
  // (yh_ratio_hat -> AU_YH_RATIO, dln_pcom -> AU_DPCOM; pi_m unwritten as above) stay live. The
  // realised-for-belief substitution row BS1 (§1.-389) found here is REMOVED, not worked around.
  [name='AU_PV_YH']
  AU_PV_YH = +0.153374953520*AU_YH_RATIO(-1)
           + 0.047939909352*AU_BS_YHAT_NM(-1)
           - 0.033395127595*(AU_BS_U_GAP(-1)/100)
           + 0.022209168407*AU_BS_YHAT_DW_GAP(-1)
           + 0.007222000817*AU_BS_QM_GAP(-1)
           + 0.006295684247*(AU_BS_YHAT_US(-1)/100)
           + 0.005754057174*AU_BS_YHAT_NMK_GAP(-1)
           + 0.004584151597*AU_BS_G_GAP(-1)
           - 0.001728858060*AU_BS_I_GAP(-1)
           + 0.000202790341*AU_BS_PI_GAP(-1)
           - 0.000246045400*(AU_BS_S_GAP_LAG(-1)/100)
           + 0.000046643678*(AU_BS_S_GAP(-1)/100)
           + 0.000001455582*(100*AU_DPCOM(-1));

  [name='AU_HH_TARGET_LIVE', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']
  // ⚠ THIS EQUATION's COEFFICIENTS ARE UNCHANGED IN VALUE: only the parameter NAMES move, and
  // consumption.m sets each *_live to exactly what the shared parameter held before.
  // ⛔⛔ BUT DO NOT READ THAT AS "THE LIVE MODEL IS UNCHANGED" -- IT IS NOT, AND THE FIRST DRAFT
  // OF THIS COMMENT SAID SO WRONGLY. The PAC host decomposes its expectation as the sum of the
  // TARGET's component weights times each component's forecast, so the host equation carries
  // `au_c_tw_i*pe_i_gap + au_c_tw_pi*pe_pi_gap + au_c_tw_yh*pe_yh + au_c_tw_tau*pe_c_tau` -- the
  // BELIEF weights -- while its EC term reads AU_HH_TARGET(-1), the LIVE target. That IS the
  // Zimic split working as designed, and it means correcting a belief weight CHANGES THE MODEL'S
  // DYNAMICS, which is the entire point of the port. Two components also left the host with
  // their target legs (pe_c_ygap, pe_c_ugap), taking the joint model 153 -> 151 endogenous.
  // ⇒ Expect IRFs to move. TOTALGAP is NOT measured by the block check and is unknown until the
  // full battery runs (workflow §5 predicts it worsens; that is recorded, not gating).
  // ⭐⭐⭐ T16 / STAGE 8a REWROTE THE INCOME LEG OF THIS EQUATION, AND IT IS A SIMPLIFICATION.
  // Production's LIVE c_hat (au_pac.mod:2140) carries
  //     + yh_ratio_hat(-1)*a_c_yh + a_c_yh*a_c_pv*(pv_yh(-1) - yh_ratio_hat(-1))
  // and BOTH parameters are 1 in the compiled model, so that block collapses ALGEBRAICALLY to
  // EXACTLY pv_yh(-1) at unit weight. consumption.m asserts a_c_yh == a_c_pv == 1 against the
  // compiled model (CONTROL C-T16a) and aborts if either moves, because the whole port rests
  // on that identity.
  // ⇒ THREE parameters retire (au_c_tw_yh_live / au_c_tw_y_live / au_c_tw_u_live -- the PV
  // shares of the seven-state chain) and ONE state at unit weight replaces them. The M5 STEP E
  // judgement call recorded here -- which series au_c_tw_y_live should multiply -- is RESOLVED
  // rather than re-argued: production's literal names its own states, so the question of which
  // AUSPAC series carries a collapsed pv weight no longer arises.
  // ⭑ THE TWO SURVIVORS NOW HOLD THE DIRECT c_hat LEGS ALONE, a_c_i/100 and a_c_pi/100, which
  // makes them EQUAL to their belief twins au_c_tw_i / au_c_tw_pi -- production's live c_hat and
  // its companion var_c load a_c_i and a_c_pi identically (aux_consumption.mod:96-97).
  // consumption.m asserts that equality (CONTROL C-T16d); it fires if production's two loadings
  // ever diverge.
  // ⚠ ONE LAG IS RECOVERED, NOT TWO. Production's EC reads c_hat(-1), c_hat reads pv_yh(-1) and
  // pv_yh reads its states at (-1) => x_(t-3). Before this step AUSPAC's target read its states
  // CONTEMPORANEOUSLY, so its EC saw x_(t-1); it now sees x_(t-2). The remaining one-lag seam is
  // G23, which is this equation's pre-existing contemporaneous-regressor shape and is NOT this
  // step's to close.
  AU_HH_TARGET_tmp = AU_HH_OCOR_L + au_c_tw_i_live*AU_I_GAP + au_c_tw_pi_live*AU_PI_GAP
               + AU_PV_YH
  // ⭐ ROW SP.F (R229, register §1.-832): the PAYG (personal income tax) gap enters through the PRESENT VALUE of after-tax income, the
  // FR-BDF way: au_c_pvtax = au_c_tw_tau (-0.70, the after-tax scale) x the gap's PV weight under its belief law (consumption.m derives
  // and asserts it). It replaces the separate contemporaneous au_c_tw_tau*AU_TAU_PAYG_GAP term.
  // ⭐ R373 (register §1.-1066, the principal): income tax is a FLOW, read in the CURRENT period, as the belief target reads it -- G23's PAYG seam
  // closed; the PV loading is the present value from tau_t (consumption.m). Wealth stays at t-1, a stock measured at the end of the period.
  // superseded: + au_c_pvtax*AU_TAU_PAYG_GAP(-1), the PV from tau_(t-1), read lagged as AU_PV_YH's legs are (R229).
               + au_c_pvtax*AU_TAU_PAYG_GAP
  // ⭑⭑⭑ M6 STAGE 7 STEP G — PRODUCTION'S FOUR INCOME-COMPOSITION TILTS (au_pac.mod:2140):
  //     + a_c_w  *(wealth_gap(-1)      - yh_inc_agg(-1))
  //     + beta_cl*(wt_H_real_gap(-1)   - yh_inc_agg(-1))
  //     + beta_ct*(tr_H_real_gap(-1)   - tr_H_fisc(-1) - yh_inc_agg(-1))
  //     + beta_cp*(prop_H_real_gap(-1) - yh_inc_agg(-1))
  // RUN-RULE 12: written as ADDITIVE REGRESSORS SHARING ONE PARAMETER, never p*(A - B). The four
  // AU_YH_INC_AGG terms are deliberately NOT folded into one coefficient -- each production leg
  // stays visible one-to-one, and Dynare sums them to exactly -1.0*AU_YH_INC_AGG(-1).
  // ⭐ THE ADDING-UP RESTRICTION IS THE POINT. beta_cl+beta_ct+beta_cp+au_c_w = 1.0 EXACTLY, so
  // this block is a pure COMPOSITION TILT: move all four income gaps and yh_inc_agg together by x
  // and it contributes ZERO. Net tilts against the normalised w_sav shares are wt -0.244553,
  // (tr - tr_fisc) +0.143188, prop -0.017967, wealth +0.119332 -- the labour MPC sits BELOW the
  // labour income share, so a wage-led income mix tilts the target DOWN. consumption.m asserts
  // all of it (controls C1 and C3).
  // ⛔⛔ LIVE TARGET ONLY -- THE BELIEF TARGET ABOVE MUST NOT GAIN THESE. It is production's own
  // Zimic split, not a simplification: yh_inc_agg is HOST-ONLY, aux_consumption.mod carries
  // wt_H_real_gap as a pure SINK (:108-118), the frozen literal
  // h_pac_c_var_wt_H_real_gap_lag_1 = 0 EXACTLY, and dynare/aux/zero_loaded_verdicts.txt records
  // the seam as EXPECTED. Re-minting the companion with these states would DIVERGE from
  // production, and Check B would only say so after the fact.
  // ⚠ TIMING: (-1), production-verbatim, matching this equation's ANCHOR leg (AU_HH_OCOR_L
  // carries log(AU_HH_YPOT(-1)), au_pac.mod:2140's own ln_QN_cyc(-1) timing). The PRE-EXISTING
  // gap legs above are CONTEMPORANEOUS where production's c_hat lags every regressor -- an
  // API-forced shape on the BELIEF target (a `component` appears bare) that the live target
  // inherited by mirroring. That one-lag seam is REAL, is NOT this step's, and is raised as G23.
  // ⭐ ROW SP.E (R226/R227, register §1.-827/-828): the three income-composition tilts (beta_cl, beta_ct, beta_cp) are REMOVED; the
  // WEALTH term stays (R227: it is the house-price -> consumption channel; ECB-BASE keeps wealth, eta_D 0.078). Australian data are
  // indifferent (SP.E T0: the aggregate target fits as well, BIC -1169.30 vs -1169.13; FR-BDF fn 45). The three parameters stay declared
  // below as reference values; the joint no longer carries them.
  // ⭐ ROW SP.G (R233, register §1.-840): wealth as a LEVEL term, the ECB-BASE form (eta_D). The -au_c_w*AU_YH_INC_AGG(-1) piece is gone: with
  // the income tilts dropped (SP.E) it made a FALL in household income RAISE the target. Taken on theory against the dynamic fit (SP.G Tier 0:
  // the relative form fits the host 4 BIC better; disclosed).
               + au_c_w *AU_WEALTH_GAP(-1);

  // The PAC host. EC on the FULL composite target (§1.-74, unchanged); speeds
  // PORTED (b0_c, b1_c — §1.-136); b3_c*AU_Y_GAP is production's contemporaneous
  // short-run output leg (au_pac.mod:2134 yhat_au*b3_c). b2_c NOT here: 0, CLOSED
  // NEGATIVE 2026-08-18.
  // P53: the real wage-bill LEVEL relative to trend labour income — log(COE/PQ) less
  // log potential (trend productivity + trend employment under AUSPAC's own
  // definitions). Its first difference is production's alpha_c_wb object net of trend.
  // A DECLARED variable, not an inline log-ratio: (i) two diff() terms in a PAC host
  // crash the preprocessor (§1.-73, pac_host_probe — reproduced at P53), and (ii) an
  // inline diff(log(X(-1)/exp(Y(-1)))) spawns a unary-op auxiliary the PF seed cannot
  // initialise (relres Inf on it, pf_phase2 — P53's second encoding). The
  // business_inv host's diff(AU_Y_GAP(-1)) is the working precedent.
  // P57 (REORDER_RULE_R3, register §1.-146): RE-CENTRED to its launch value. P53's K1 was the
  // PF cold path zero-initialising this level's lag auxiliary at a value of about -5.7, so
  // diff(AU_WB_L(-1)) read +5.7 in the first period and the host was kicked by 0.18 x 5.7
  // (the §1.-88 class; FINDINGS_P53.md §2). Subtracting the launch-quarter value — a constant,
  // no economics; diff() of it is identical — puts the level near zero where a zero cold init
  // is consistent. The mean-zero K6 assertion in consumption.m is unchanged (a constant does
  // not move a first difference).
  [name='AU_WB_L']
  // ROW IG7a (register 1.-568): real labour income (COE at consumption prices) against trend employment + trend productivity, AU_NSTAR_L + AU_PROD_LAB,
  // written through AU_PROD_LAB's own identity (AU_EFF_L + AU_LSUP_L - AU_NSUP_L) -- P53's stated trend, for which AU_YSTAR_L stood in.
  AU_WB_L = log(AU_HH_DIR) - AU_NSTAR_L - AU_EFF_L - AU_LSUP_L + AU_NSUP_L - au_wb_l_launch;

  // P53: + alpha_c_wb x real wage-bill growth, LAGGED and net of trend labour-income growth.
  // ⭐⭐⭐ M6 STAGE 7 STEP G2 CORRECTS THIS DISCLOSURE, WHICH WAS TOO BROAD. Production's
  // :2134 puts ONE alpha_c_wb on a THREE-ELEMENT BRACKET:
  //     alpha_c_wb*( (pi_w(-1)-pi_c(-1))/100 + diff(ln_n_level(-1))
  //                  + (w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1)) )
  // -- real wage growth, employment growth, transfers. `diff(AU_WB_L(-1))` substitutes for the
  // FIRST TWO ONLY; the third is restored below at production's own weight. So the standing
  // claim "the transfers term is dropped" is now FALSE and is replaced by the narrower and
  // true one: the substitution is (elements 1+2) <- diff(AU_WB_L(-1)).
  // ⛔ NOT A DOUBLE-COUNT, and this was checked rather than assumed (trap 27): AU_WB_L =
  // log(AU_HH_DIR) less its trend, and AU_HH_DIR is COE at consumption prices (ROW IG7a (register 1.-568); simulation/identities/model.inc) --
  // COMPENSATION OF EMPLOYEES, which contains no transfers.
  [name='AU_CONSUMPTION_PAC']
  diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1) - log(AU_HH_COR(-1)))
  + au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))
  // ⭑ M5 STEP E: STAYS. :2134 is yhat_au*b3_c, and b3_c carries NO /w_qn_nm fold
  // (consumption.m:91) -- the signature that separates the yhat_au legs from the yhat_nm_dem ones.
  + b3_c*AU_Y_GAP
  // ⭐ ROW SP.F v3 (R231, register §1.-836): the wage-bill leg reads AFTER-tax labour income AU_WT_H_REAL_GAP (= AU_WB_L + au_alpha_wth_payg*
  // AU_TAU_PAYG_GAP(-1) + res), the current-income channel FR-BDF / ECB-BASE carry (ECB-BASE: hand-to-mouth on disposable labour income).
  + alpha_c_wb*diff(AU_WT_H_REAL_GAP(-1))
  // ---- ⭐⭐⭐ M6 STAGE 7 STEP G2: production's THREE LIVE HOST CASH-FLOW LEGS (au_pac.mod:2134).
  // Until now AUSPAC had NO consumption cash-flow channel at all, while the register's own
  // b2_c->0 adjudication justified that zero by saying "the cash-flow channel remains explicit
  // in alpha_DSR/alpha_dep". It did not. AU_DSR_GAP and AU_DEP_INC_GAP were live states with
  // real production coefficients read by NOTHING -- Check J's class one level up, on a LIVE
  // HOST LEG, where neither Check J nor AUSPAC's Check F looks.
  //
  // ⭑ EXPLICIT DIFFERENCES, NEVER diff(). Production writes the first two this way itself, and
  // §1.-73's pac_host_probe records diff() calls in a PAC host as a preprocessor crash class.
  // ⚠ The standing note said "this host already carries two". Measured: it carries THREE --
  // the LHS diff(log(AU_HH_COR)) is one and was not being counted. Three compile, so two is
  // not a proven ceiling; the legs are longhand because PRODUCTION writes them longhand.
  //
  // ⭑ UNITS, and there is no new bridge. Production divides DSR_gap and dep_inc_gap by 100, so
  // both are PERCENT; AUSPAC's laws are (AU_I_LH - au_lh_anchor)*au_d2y_ss and
  // AU_I_DEP_GAP*au_dep2y_ss on the same percent rate gaps, with au_d2y_ss / au_dep2y_ss /
  // au_rho_dsr / au_rho_dep_inc / au_kappa_dsr_d2y ALL BIT-EQUAL to production's. So the /100
  // carries over VERBATIM. tr_H_real_gap is FRACTION on BOTH sides (production's law loads
  // u_gap and a tau_G ratio; AUSPAC's loads AU_U_GAP and the same ratio) and production
  // divides it by nothing -- so it gets no /100 either. G20's class, read rather than inferred.
  //
  // ⭑ EACH DIFFERENCE IS TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER, and that is a HARD
  // REQUIREMENT of Dynare's PAC additive-part parser, measured at run S7I1: `p*(A - B)`,
  // `p*A/100` and `p1*p2*A` are ALL rejected as "Unsupported expression in PAC equation".
  // STEP G's AU_HH_TARGET_LIVE already writes its beta_c* legs in exactly this shape.
  + au_c_dsr *AU_DSR_GAP           - au_c_dsr *AU_DSR_GAP(-1)
  + au_c_dep *AU_DEP_INC_GAP       - au_c_dep *AU_DEP_INC_GAP(-1)
  + au_c_trwb*AU_TR_H_REAL_GAP(-1) - au_c_trwb*AU_TR_H_REAL_GAP(-2)
  + pac_expectation(pac_consumption)
  + res_AU_HH_COR;

  // ⭐⭐ M6 STAGE 7 STEP L2: production's dln_c (au_pac.mod:2353), which AUSPAC computed INLINE
  // at four separate sites and never named. Production writes
  //     dln_c = (ln_c_level - ln_c_level(-1)) + g_y + chi_csup*s_crent*(yhat_dw_gap - yhat_dw_gap(-1))
  // and ALL FIVE of its consumers read `(dln_c - g_c)`, with g_c = g_y = 0.75. Naming the object
  // changes NO arithmetic: the four AUSPAC consumers now read (AU_DLN_C - au_g_c/100) where they
  // read (diff(log(AU_HH_COR)) - au_g_c/100), the identical expression.
  // ⚠ UNIT CLASS: FRACTION (a plain log difference), where production's dln_c is %/q. The /100 on
  // au_g_c at each consumer is the visible bridge, and it is the one that was already there.
  // ⭐⭐⭐ WHAT NAMING IT EXPOSES, AND IT IS THE REASON THIS ROW IS WORTH MORE THAN ITS COVERAGE
  // POINT: production's dln_c carries a RENT LEG, chi_csup*s_crent*(yhat_dw_gap - yhat_dw_gap(-1)),
  // and BOTH coefficients are LIVE AND MATERIAL -- chi_csup = 1, s_crent = 0.217552, neither zero.
  // This equation carries no such term. AU_YHAT_DW_GAP is a live AUSPAC state and au_chi_csup /
  // au_s_crent are live AUSPAC parameters USED ELSEWHERE (supply.mod's AU_Q_NM_DEM_L), so the leg is
  // PORTABLE and simply absent. It was invisible while the object had no name.
  // ⇒ ⭐ M6 STAGE 8 ITEM B: THE LEG IS NOW HERE. It was recorded above for its own step and this
  // is that step. Ported term-for-term, UNBRIDGED: supply.mod:783 already carries the identical
  // bracket au_chi_csup*(AU_YHAT_DW_GAP - AU_YHAT_DW_GAP(-1)) into AU_K_DW_USE, whose AU_K_DW_G is
  // unambiguously FRACTION, and check_belief_fidelity.py's BRIDGE dict has no entry for
  // yhat_dw_gap (missing = same class, measured state ratio exactly 1.00). NO /100.
  // ⛔ THE COST IS NOT IN THIS FILE. AU_DLN_C is read by SIX RESIDUAL-FREE IDENTITIES whose
  // histories are hand-built in THREE other files -- data/build_dbase.m (twice), blocks/fiscal.m,
  // blocks/supply.m (twice) -- and a residual-free identity has NOTHING to absorb a history that
  // disagrees with its equation. A first attempt (D3) added this one term without them and died on
  // WALL 1 with 46 of 58 series degrading at once. Those six, and the FIVE second-round identities
  // that read them, are verified by auspac/aux/check_identity_histories.py (CHECK H).
  [name='AU_DLN_C']
  AU_DLN_C = diff(log(AU_HH_COR)) + au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP - AU_YHAT_DW_GAP(-1));

  // P52: PRIVATE DOMESTIC POTENTIAL INCOME — the level whose log-linearisation is
  // production's live c_hat income base (ln_QN_cyc − ln_QN_g)/norm_c_inc. Aggregate
  // potential (the CES, supply block) [superseded ROW SP.D1: no longer less government OWN-PRODUCTION output,
  // w_nm_g removed]. Units: $bn, as AU_G.
  [name='AU_HH_YPOT']
  // P63 (R3): the phi_fo*w_qn_m mining slice (P52's disclosed absence) — production nets
  // phi_fo*w_qn_m*ln_QN_m_cyc from the log base; on the level base that is a factor
  // (1 - phi_fo*w_qn_m*AU_QNM_CYC), zero at launch (AU_QNM_CYC is de-drifted, SS 0).
  // [superseded ROW NL4-E2d 2026-09-27]: the factor below is now the EXACT
  // (1 - phi_fo*w_qn_m*(exp(q) - 1)), q the launch-netted mining gap AU_QNM_CYC -
  // au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch), first-order identical at the
  // same launch-zero expansion point (production's own q = 0).
  // ROW N1.10: the slice reads mining capacity RELATIVE to economy-wide effective labour. AU_QNM_CYC is mining CAPITAL against a fixed
  // exogenous trend, so after a PERMANENT economy-wide expansion it sits +kappa_qk_m % above trend for ever and the bare term reads a
  // mining boom that is not one. The subtracted term is 0 at launch (au_elsqmt_launch READ from the dbase) and constant on the bgp baseline.
  // ⭐ ROW SP.D1 (R217, register §1.-816): government spending is NO LONGER netted from permanent income. P52 subtracted w_nm_g*AU_G
  // (production's own-production share of G), so a TEMPORARY G shock entered as a PERMANENT income loss and carried ~80 % of fiscal
  // crowding-out of consumption (SP.D, §1.-814/-815; AU data, exploratory: households do not net it; FR-BDF and ECB-BASE do not).
  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*(exp(AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch)) - 1));   // ROW NL4-E2d; ROW SP.D1

  // The O-target's structural equation (income elasticity IMPOSED at 1 — production's
  // a_c_y = 1 on the normalised base). Reads the base LAGGED, as au_pac.mod:2140
  // reads ln_QN_cyc(-1). The Zimic rename idiom, unchanged.
  [name='AU_HH_OCOR_TARGET', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
  AU_HH_COR_tmp = au_consumption_tar_const
  + au_hh_ypot * log(AU_HH_YPOT(-1))
  + res_AU_HH_OCOR;

end;

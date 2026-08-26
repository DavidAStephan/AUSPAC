// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin consumption block — the FIDELITY-PORTED unit (register §1.-136, rule P48).
// Successor to the estimable composite-target pilot (§1.-70 Step 1 part 2): the
// perceived-law companion is now PRODUCTION'S BELIEF VAR, state-mapped, and the host
// speeds are PORTED from production (§1.-136 struck the never-toward-production bar
// for the fidelity-first phase; native estimates are archived in the block report).
//
// WHAT CHANGED AT P48 (2026-08-24), and what did not:
//   * companion: the diagonal AR(1) perceived laws are replaced by production's
//     belief-VAR laws (au_pac.mod b_* block :2075/:2097/:2106/:2103 + belief tau
//     AR), mapped onto twin states with VISIBLE unit bridges. Cross-state entries
//     are the point — §1.-97 measured every twin cross-state h at exactly zero.
//   * two NEW companion states: AU_I_GAP_LAG (production's AR(2) rate belief) and
//     AU_TAU_PAYG_GAP (ruled §1.-136: the 20.4 % consumption expectation share).
//   * target: gains production's direct cyclical-income leg (mapped onto AU_Y_GAP
//     via the BELIEF c_hat combo weights — NOT the live :2140 ln_QN_cyc object,
//     which is a de-drifted POTENTIAL level the twin does not carry; the dd trend
//     AU_HH_OCOR_L is the twin's carrier of that permanent-income content) and the
//     a_c_PAYG tau leg. Production's wealth/HtM target legs (a_c_w, beta_cl/ct/cp)
//     read states the twin lacks — NOT ported, recorded for stage 5.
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
//     the log-linearisation of PRIVATE DOMESTIC POTENTIAL INCOME; the twin is a
//     levels model, so it carries the LEVEL: AU_HH_YPOT = exp(AU_YSTAR_L) − w_nm_g*AU_G
//     (w_nm_g READ from model_object.json = production's own-production share of G),
//     read LAGGED as production does. It replaces real labour income AU_HH_DIR =
//     COE/PQ, which §1.-140(3) found SIGN-relevant on eps_g (a G boom RAISED the
//     twin's target; production's falls).
//   * NOT ported, disclosed: the phi_fo*w_qn_m mining slice (0.0826 of the base —
//     needs a mining-capacity state, owed to port #2 mining) and the w_gi*n_gi
//     government-investment term (0.00077; the twin carries no public GFCF).
//   * AU_HH_DIR stays in the joint as an identity (WALL 1 / probes read it); no
//     target reads it any more.
//
// WHAT CHANGED AT P53 (2026-08-24, P52's K3 fired — FINDINGS_P52.md §2): the HOST
//   gains production's wage-bill leg alpha_c_wb*((pi_w-pi_c)/100 + diff(ln_n))
//   (au_pac.mod:2134, 0.18 READ) — production's labour-income transmission into
//   consumption lives in the HOST, not the target (its target legs beta_cl/ct/cp
//   are composition terms; its belief companion holds wt_H_real_gap as a pure
//   sink). Twin object: diff(log(AU_HH_DIR(-1))) net of trend labour-income growth
//   diff(AU_YSTAR_L(-1)) — the P50 mean-zero construction; transfers dropped.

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
AU_HH_COR_tmp
AU_TAU_PAYG_tmp
AU_HH_TARGET_tmp
AU_HH_TARGET
AU_I_GAP
AU_I_GAP_LAG
AU_PI_GAP
AU_YH_RATIO
AU_Y_GAP
AU_U_GAP
AU_TAU_PAYG_GAP
;

varexo
AU_YSTAR_L
AU_G
AU_QNM_CYC
AU_HH_DIR
res_AU_HH_OCOR
res_AU_HH_COR
res_AU_I_GAP
res_c_pigap
res_AU_YH_RATIO
res_c_ygap
res_c_ugap
res_c_taupayg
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
lambda_q
sigma_q
a1_i
a2_i
alpha_i_belief
beta_u_belief
lambda_pi_belief
kappa_pi_belief
rho_u_gap
au_okun_map
rho_tau_PAYG
alpha_tau
rho_yh_aux
a_yh_y
a_yh_u
w_qn_c_sum
w_nm_g
phi_fo_w_qn_m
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
au_c_tw_i_live
au_c_tw_pi_live
au_c_tw_yh_live
au_c_tw_u_live
au_c_tw_y_live
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_hh_ocor_drift = 0.005;
au_hh_ocor_ar_L1 = 0.30;
au_consumption_tar_const = 0.0;
au_hh_ypot = 1;

// Placeholders — every one of these is OVERWRITTEN by consumption.m from
// dynare/aux/model_object.json before anything is minted or evaluated.
lambda_q = 0.68;   sigma_q = 0.004;  a1_i = 0.93;  a2_i = 0.0;
alpha_i_belief = 0.03;  beta_u_belief = 0.05;
lambda_pi_belief = 0.26;  kappa_pi_belief = 5.1;
rho_u_gap = 0.83;  au_okun_map = -11.4;  rho_tau_PAYG = 0.92;  alpha_tau = 0.05;
rho_yh_aux = 0.78;  a_yh_y = 0.12;  a_yh_u = -0.07;  w_qn_c_sum = 0.98;
b3_c = 0.03;
w_nm_g = 0.58;
phi_fo_w_qn_m = 0.0826;   % P63: phi_fo*w_qn_m, the foreign-owned mining slice of the income base (READ)
alpha_c_wb = 0.18;
au_wb_l_launch = 0;   % placeholder — set by consumption.m to the dbase launch value of log(AU_HH_DIR) - AU_YSTAR_L
// Placeholders only -- consumption.m SETS every one from the compiled model.
au_c_tw_i = -0.01;  au_c_tw_pi = 0.01;  au_c_tw_yh = 1.0;  au_c_tw_tau = -0.24;
au_c_tw_i_live = -0.01; au_c_tw_pi_live = 0.01; au_c_tw_yh_live = 0.09;
au_c_tw_u_live = -0.0005; au_c_tw_y_live = 0.03;

// The companion: production's belief VAR, state-mapped. AU_I_GAP_LAG is a member
// (production's AR(2) rate belief) but NOT a target component — a2_i = 0 in the
// compiled model, so its pv weight is provably zero and consumption.m asserts it.
// `structural`: production's belief VAR is triangular-A0 (contemporaneous slack
// in the rate law, contemporaneous Okun in the u law) — the design2 units' idiom.
var_model(model_name = esat_consumption, structural, eqtags = ['AU_HH_OCOR_L', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_YH_RATIO', 'AU_Y_GAP', 'AU_U_GAP', 'AU_TAU_PAYG_GAP']);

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
    kind ll;

  component AU_PI_GAP;
    auxname pe_pi_gap;
    kind ll;

  component AU_YH_RATIO;
    auxname pe_yh;
    kind ll;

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
    kind ll;

end;

model;

  // I(1) permanent-income trend in logs — UNCHANGED from the pilot: an AR(1) in
  // the growth rate (natively estimated; the dd form's own object).
  [name='AU_HH_OCOR_L']
  diff(AU_HH_OCOR_L) = au_hh_ocor_drift + au_hh_ocor_ar_L1*diff(AU_HH_OCOR_L(-1)) + res_AU_HH_OCOR;

  // ---- PORTED perceived laws: production's belief VAR, state-mapped ----------
  // UNITS: AU_I_GAP, AU_PI_GAP, AU_U_GAP percent; AU_Y_GAP, AU_YH_RATIO,
  // AU_TAU_PAYG_GAP fraction. Every cross-class coupling carries a VISIBLE bridge.

  // b_i_gap (au_pac.mod:2097): AR(2) + inflation + CONTEMPORANEOUS slack.
  // Production writes -beta_u_belief*(100*b_u_gap) with b_u_gap in FRACTION; twin
  // AU_U_GAP is already PERCENT, so the mapped leg is -beta_u_belief*AU_U_GAP with
  // no bridge — the 100 lives in the state's units. consumption.m asserts this.
  [name='AU_I_GAP']
  AU_I_GAP = a1_i*AU_I_GAP(-1) + a2_i*AU_I_GAP_LAG(-1) + alpha_i_belief*AU_PI_GAP(-1)
           - beta_u_belief*AU_U_GAP + res_AU_I_GAP;

  [name='AU_I_GAP_LAG']
  AU_I_GAP_LAG = AU_I_GAP(-1);

  // b_pi_au_gap (:2103): the four-sector VA-weighted gap combo equals the
  // aggregate gap by def_yhat_au, so the mapped leg is kappa_pi_belief*AU_Y_GAP —
  // exact in the aggregate, industry distribution lost (disclosed). The
  // alpha_pc/beta_pc_m/gamma_oil legs read piQ/pi_m/pcom states this companion
  // does not carry — DROPPED, disclosed (their h_pac_c shares are < 0.01 %).
  [name='AU_PI_GAP']
  AU_PI_GAP = lambda_pi_belief*AU_PI_GAP(-1) + kappa_pi_belief*AU_Y_GAP(-1) + res_c_pigap;

  // b_u_gap (:2106): CONTEMPORANEOUS Okun combination. au_okun_map =
  // okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk)*100 — the *100 is the visible
  // fraction->percent bridge (AU_U_GAP percent, AU_Y_GAP fraction).
  [name='AU_U_GAP']
  AU_U_GAP = rho_u_gap*AU_U_GAP(-1) + au_okun_map*AU_Y_GAP + res_c_ugap;

  // b_yhat_nm (:2075) mapped onto the aggregate gap: lambda_q own-lag and the
  // -sigma_q real-rate leg (both states percent, sigma_q is per-percent — no
  // bridge). The delta*b_yhat_us and phi_g_belief*b_g_gap legs are DROPPED,
  // disclosed (production h shares 0.6 % / 0.4 %).
  [name='AU_Y_GAP']
  AU_Y_GAP = lambda_q*AU_Y_GAP(-1) - sigma_q*(AU_I_GAP(-1) - AU_PI_GAP(-1)) + res_c_ygap;

  // The belief income-ratio law — production's own (§1.-51), UNCHANGED. UNITS:
  // AU_Y_GAP fraction (no bridge); AU_U_GAP percent vs production's fraction
  // u_gap -> VISIBLE /100.
  [name='AU_YH_RATIO']
  AU_YH_RATIO = rho_yh_aux*AU_YH_RATIO(-1) + a_yh_y*w_qn_c_sum*AU_Y_GAP(-1)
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
  AU_HH_TARGET_tmp = AU_HH_OCOR_L + au_c_tw_i_live*AU_I_GAP + au_c_tw_pi_live*AU_PI_GAP
               + au_c_tw_yh_live*AU_YH_RATIO + au_c_tw_y_live*AU_Y_GAP + au_c_tw_u_live*AU_U_GAP
               + au_c_tw_tau*AU_TAU_PAYG_GAP;

  // The PAC host. EC on the FULL composite target (§1.-74, unchanged); speeds
  // PORTED (b0_c, b1_c — §1.-136); b3_c*AU_Y_GAP is production's contemporaneous
  // short-run output leg (au_pac.mod:2134 yhat_au*b3_c). b2_c NOT here: 0, CLOSED
  // NEGATIVE 2026-08-18.
  // P53: the real wage-bill LEVEL relative to trend labour income — log(COE/PQ) less
  // log potential (trend productivity + trend employment under the twin's own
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
  AU_WB_L = log(AU_HH_DIR) - AU_YSTAR_L - au_wb_l_launch;

  // P53: + alpha_c_wb x real wage-bill growth, LAGGED and net of trend labour-income
  // growth (production :2134; the transfers term is dropped, disclosed).
  [name='AU_CONSUMPTION_PAC']
  diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1) - log(AU_HH_COR(-1)))
  + au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))
  + b3_c*AU_Y_GAP
  + alpha_c_wb*diff(AU_WB_L(-1))
  + pac_expectation(pac_consumption)
  + res_AU_HH_COR;

  // P52: PRIVATE DOMESTIC POTENTIAL INCOME — the level whose log-linearisation is
  // production's live c_hat income base (ln_QN_cyc − ln_QN_g)/norm_c_inc. Aggregate
  // potential (the CES, supply block) less government OWN-PRODUCTION output
  // (w_nm_g = production's non-market VA content of G). Units: $bn, as AU_G.
  [name='AU_HH_YPOT']
  // P63 (R3): the phi_fo*w_qn_m mining slice (P52's disclosed absence) — production nets
  // phi_fo*w_qn_m*ln_QN_m_cyc from the log base; on the level base that is a factor
  // (1 - phi_fo*w_qn_m*AU_QNM_CYC), zero at launch (AU_QNM_CYC is de-drifted, SS 0).
  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*AU_QNM_CYC) - w_nm_g*AU_G;

  // The O-target's structural equation (income elasticity IMPOSED at 1 — production's
  // a_c_y = 1 on the normalised base). Reads the base LAGGED, as au_pac.mod:2140
  // reads ln_QN_cyc(-1). The Zimic rename idiom, unchanged.
  [name='AU_HH_OCOR_TARGET', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
  AU_HH_COR_tmp = au_consumption_tar_const
  + au_hh_ypot * log(AU_HH_YPOT(-1))
  + res_AU_HH_OCOR;

end;

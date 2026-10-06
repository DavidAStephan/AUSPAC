// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin wages — PRODUCTION'S PHILLIPS CURVE, TERM FOR TERM (rule P58 under RE-ORDER RULE R3,
// register §1.-146/-147). Built at §1.-74 as a kind=dd PAC host; re-specified here.
//
// ⭑⭑⭑ WHY THIS BLOCK IS NOT A PAC HOST ANY MORE, and why that is MORE faithful, not less.
// Production's wage equation (au_pac.mod:2707) is NOT a PAC block. It is a backward
// Phillips curve:
//   pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap
//        + (1-lambda_w-gamma_w)*pibar_au + (1-lambda_w)*dln_prod
//        + kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m))
//        - lambda_rw*rw_gap(-1) - lambda_rw_lvl*ln_rw_level(-1) + eps_w
// with rw_gap = pi_w - piQ_dom - dln_prod (:3192) and ln_rw_level = ln_rw_level(-1) + rw_gap
// (:3195), gamma_w = 0, kappa_spill*share_n_m ~ 0. The twin carried it as a dd-PAC host with a
// FORWARD expectation term (pac_expectation + a growth-neutrality correction) that production
// does not have. Under the §1.-136 FULL FIDELITY ruling and the principal's brief — "the only
// thing changing between the two is model ARCHITECTURE, not the economics" — the architecture
// this block should keep is production's. Measured reasons, both on file:
//   * §1.-143 (P55): lambda_w = 0.4979 ported INTO the PAC host diverges the PF PHASE-2 seed;
//     the ceiling is in (0.10, 0.25]. The forward PE + GN on top of a 0.4979 lag is a loop
//     production does not run.
//   * §1.-145 (P56): the price host's -gamma_ulc*pibar netting is the complement of THIS
//     block's (1-lambda_w)*pibar indexation; without it a +1pp target step LOWERS twin inflation.
//
// THE MAP, every value READ from model_object.json by wages.m (never typed):
//   lambda_w      0.4979   -> au_w_pac_L1   (name kept: tot_parking/probes read it)  1:1
//   (1-lambda_w)  0.5021   -> au_w_anchor   on AU_PIBAR/100   (%/q -> fraction, visible bridge)
//   (1-lambda_w)  0.5021   -> au_w_prod_sr  on diff(AU_PROD_TR) — production's dln_prod IS the
//                             labour-augmenting TREND (dln_lambdaN, :2676), not measured
//                             productivity; §1.-76's fix already said so.
//   kappa_w       289.8781 -> au_w_slack    = -kappa_w * pv_coef(b_u_gap) * 1e-4 on AU_U_GAP(-1)
//                             (P55's derivation; own-state PV coefficient only — the other
//                             eleven belief loadings are the belief-architecture row)
//   lambda_rw     0.03     -> au_w_rw_gap   on diff(AU_RW_L(-1))   1:1 (S-3(e) at P55, now paid)
//   lambda_rw_lvl 0.055    -> au_ecm_pac_w  on AU_RW_L(-1)         1:1 (name kept)
//   gamma_w       0        -> no leg (DEAD in production)
//   kappa_spill*share_n_m 0.007816 -> au_wage_mspill  on (diff(log(AU_IB_M)) - au_g_y/100
//                             - AU_DLN_KM)   1:1, no net bridge
// ⭑⭑ M6 STAGE 8 D2 (2026-08-30) PORTED THE MINING-INVESTMENT WAGE SPILLOVER, and the line
// above replaces one that read "NOT PORTED: no mining capital stock in the twin (S-3(d))".
// That sentence was WRONG, and mining.m:139 had already said so in as many words: mining.mod
// carries AU_DLN_KM (:329, production's dln_k_m PIM :2409 verbatim), AU_DLN_KM_L1..L15, and
// AU_KM_L (:408). kappa_spill = 0.3908 and share_n_m = 0.02 are BOTH compiled and NEITHER is
// zero, so the omission was §6.1's inverse error class -- a non-zero production coefficient
// proving a twin leg missing -- and coverage_map_pin.txt:105 already named it as one of the
// two reasons pi_w is PARTIAL. (The other, the -kappa_w*pv_u_gap substitution, STANDS: this
// port does NOT lift pi_w to PORT and COVERAGE does not move.)
//   TWO THINGS THE TERM DEPENDS ON, both asserted by wages.m rather than assumed:
//   * NO NET UNIT BRIDGE. Production's pi_w is PERCENT and its leg carries an explicit *100 on
//     a fraction bracket; this LHS is diff(log(AU_W)), i.e. pi_w/100. The two cancel EXACTLY,
//     so the coefficient is kappa_spill*share_n_m UNRESCALED. A /100 here would be 100x wrong.
//   * THE DE-DRIFT IS REQUIRED. production's dln_ib_m has SS 0 (:2401 puts the drift in the
//     level); the twin's diff(log(AU_IB_M)) has SS au_g_y/100. mining.mod:329 de-drifts it in
//     exactly this way inside the PIM, and that is the form reused here. Without it the leg
//     would add a CONSTANT to steady-state wage inflation.
// AU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_TR - au_wage_tar_const is production's   [RESTATED 2026-09-02, ladder row 0.4: read log(AU_PQ) before the §1.-256 split; the equation below deflates by AU_PQ_NM]
// ln_rw_level in LOG units (the real product wage net of trend productivity, as a deviation
// from its estimated mean). Its constant is the OLS markup the twin has always estimated for
// the wage norm; nothing else in this block is estimated.
//
// AU_N / AU_YER are NOT read: production indexes wages to dln_prod = the labour-augmenting
// TREND (:2676), so measured productivity Y/N has no leg here (it had one as an ESTIMATED
// short-run leg in the PAC encoding; that was the twin's, not production's).
// AU_W_O (the wage norm = price level x trend productivity, unit elasticities imposed) and its
// AR law are KEPT: pilot_gate WALL 1 replicates AU_W_O, the baseline inversion carries it, and
// STEP 5 reads the companion. No equation of the wage block reads AU_W_O any more — the level
// error correction reads AU_RW_L, which is the SAME object at contemporaneous timing
// (AU_W_O(-1) - log(AU_W(-1)) = -AU_RW_L(-1) up to the one-quarter lag the old target carried
// in AU_PQ and AU_PROD_TR; production's ln_rw_level(-1) has no such lag, so this is the exact
// timing).
//
// ⚠ NOMINAL LEVEL: still a unit root (D3), disclosed and unchanged — production's is the
// same class (pibar_au is an AR with indexation). No wall may be written as if it were paid.

var
AU_W
AU_W_O
AU_W_tmp
AU_RW_L
;

varexo
// ⭑ PQ1: the wage block now reads the VA deflator, not the CPI. AU_PQ is no longer
// referenced by any equation here, so it is no longer declared.
AU_PQ_NM
AU_U_GAP
AU_PROD_TR
AU_PIBAR
AU_IB_M
AU_DLN_KM
res_AU_W
res_AU_W_O
;

parameters
au_w_o_drift
au_w_o_ar_L1
au_wage_tar_const
au_ecm_pac_w
au_w_pac_L1
au_w_prod_sr
au_w_slack
au_w_anchor
au_w_rw_gap
au_w_hom
au_w_prod_tr
au_wage_mspill
// BGP2 (2026-08-31): the mspill de-drift moves in LOCKSTEP with mining.mod's DLN_KM chain —
// same constant (au_g_km, the twin's mining-capital BGP rate) in both blocks, or the
// projection cancellation (dln IB_M − g − DLN_KM → 0) breaks and wages inherit a drag.
au_g_km
;

// Placeholders — every ported value is OVERWRITTEN by wages.m from model_object.json.
au_ecm_pac_w = 0.055;
au_w_pac_L1  = 0.4979;
au_w_prod_sr = 0.5021;
au_w_slack   = -0.0018;
au_w_anchor  = 0.5021;
au_w_rw_gap  = 0.03;

au_w_o_drift      = 0.008;
au_w_o_ar_L1      = 0.30;
au_wage_tar_const = 0.0;

au_w_hom     = 1.0;
au_w_prod_tr = 1.0;

au_wage_mspill  = 0.007816;   // kappa_spill*share_n_m, OVERWRITTEN by wages.m
au_g_km      = 0.556;      // BGP2 placeholder; wages.m DERIVES 0.175 (RBA) + 100*mean(diff(AU_LSUP_L)) — mining.mod:329's idiom, same constant

// The companion of the wage norm (kept for STEP 5 / the inversion; no PAC reads it now).
var_model(model_name = esat_w, eqtags = ['AU_W_O']);

model;

  // Perceived law of the trending wage norm: AR(1) in growth.
  [name='AU_W_O']
  diff(AU_W_O) = au_w_o_drift + au_w_o_ar_L1*diff(AU_W_O(-1)) + res_AU_W_O;

  // production's ln_rw_level (:3195), in logs, as a deviation from the estimated norm.
  // ⭑⭑⭑ PQ1 -- THE DEFLATOR IS AU_PQ_NM. Production's rw_gap (au_pac.mod:3192) is
  //   rw_gap = pi_w - piQ_dom - dln_prod
  // i.e. the real PRODUCT wage, deflated by the VALUE-ADDED price, not by the CPI. AU_RW_L is
  // its level (production's ln_rw_level, :3195), so it takes the same deflator. Until PQ1 the
  // twin had no VA deflator and used AU_PQ, a CPI -- the substitution this stage exists to end.
  // ⚠⚠ AND THE COST IS MEASURED AND PRE-REGISTERED, NOT DISCOVERED AFTERWARDS. Over
  // 1993Q1-2025Q4 the proxy log(W) - log(P) - log(Y/N) drifts +0.090 pp/yr on the CPI and
  // +0.424 pp/yr on dfd_ipd -- a total swing of +2.94 pp against +13.87 pp, and this is a LEVEL
  // leg (au_ecm_pac_w*AU_RW_L(-1), loading 0.055). That is verbatim the §1.-188 refusal
  // criterion. It is landed anyway because M6 STAGE 1 overturned that refusal on the ground that
  // A HISTORY STATISTIC DOES NOT BOUND AN IRF, and landed the leg to measure it. If a wall
  // breaks, PREREG fallback PQ1b reverts THIS half alone -- once AU_PQ_NM has a law, leaving the
  // wage block on AU_PQ is a coherent (if substituted) model, which is what makes the fallback
  // available at all. See PREREG §M4/M5.
  [name='AU_RW_L']
  AU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_TR - au_wage_tar_const;

  // PRODUCTION'S WAGE PHILLIPS CURVE (au_pac.mod:2707), fraction/q. Not a PAC host: no
  // pac_expectation, no growth-neutrality correction — production has neither.
  [name='AU_WAGE_PC']
  diff(log(AU_W)) = au_w_pac_L1*diff(log(AU_W(-1)))
  + au_w_anchor*AU_PIBAR/100
  + au_w_prod_sr*diff(AU_PROD_TR)
  + au_w_slack*AU_U_GAP(-1)
  - au_w_rw_gap*diff(AU_RW_L(-1))
  - au_ecm_pac_w*AU_RW_L(-1)
  + au_wage_mspill*(diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM)
  + res_AU_W;

  // The O-target's structural equation (kept): the wage norm is the price level times
  // TREND labour productivity, both at imposed unit elasticity. Its constant is the
  // markup AU_RW_L is centred on.
  // ⭑ PQ1 -- AU_W_O moves WITH AU_RW_L and for the same reason. au_w_hom = au_w_prod_tr = 1
  // exactly, so AU_W_O IS the wage-target level whose deviation AU_RW_L measures, lagged; the two
  // must share a deflator or the reported norm and the live gap describe different economies.
  // ⭑ It is READ BY NO EQUATION (DESIGN §1.1: the var declaration, its residual, its name tag and
  // its own equation are its only occurrences), so this half cannot move a solve -- it makes a
  // REPORTED wage target coherent. Stated so the leg is not credited with an IRF effect it
  // cannot have.
  [name='AU_WAGE_TARGET', rename='AU_W_tmp->AU_W_O']
  AU_W_tmp = au_wage_tar_const + au_w_hom*log(AU_PQ_NM(-1)) + au_w_prod_tr*AU_PROD_TR(-1) + res_AU_W_O;

end;

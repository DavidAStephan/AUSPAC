// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC mining block — mining business investment, the one production PAC that
// is ALREADY in dl form (register §1.-70 Step 3; the block's ruling is §1.-46).
//
// ⚠ READ §1.-46 BEFORE TOUCHING THIS: 'dl' can NEVER be inferred. Dynare infers
// 'dd' for any nonstationary target over a var_model auxiliary
// (+pac/+update/parameters.m:145-152), so the kind MUST be declared explicitly.
// pac-tools/hVectors.m:60-64 gives the taxonomy the h formulas implement:
//   ll  the target is stationary (level-level)
//   dd  the target appears in FIRST DIFFERENCE as a dependent variable in the
//       auxiliary model
//   dl  the target appears in LEVEL as a dependent variable in the auxiliary model
// The O-target below is a LEVEL member of the companion, so it is dl — the same
// classification production's ib_m block carries.
//
// WHY THIS BLOCK IS *NOT* DESIGN II, AND THAT IS THE POINT. Production's target is
//     ib_m_hat = theta_ibm_cf*(cf_ibm_gap/100) - sigma_ibm*(i_gap/100) + ln_Leff_cyc
// and sigma_ibm = 0 (checked against the compiled model, 2026-08-20). The rate leg
// is dead, so mining's target carries NO stationary gap content — declaring a
// kind-ll component here would wire a channel that is multiplied by zero, which is
// exactly the Check J failure mode the production battery exists to catch. Design
// II is for blocks whose target genuinely carries gap content; consumption's does
// (a_c_i, a_c_pi, a_c_yh, a_c_PAYG are all nonzero), mining's does not. A SIMPLE
// dl target is the faithful port. This is a finding for the migration plan: the
// belief-layer design is per-block, not a blanket.
//
// WHAT STAYS OUTSIDE THE TARGET, DISCLOSED. Production's third target driver is
// ln_Leff_cyc (desired mining capital scales with effective labour supply, so
// capital deepens with population / NAIRU / participation / hours). AUSPAC has no
// supply block, so it is absent. Per the F1b note in au_pac.mod the error-correction
// term is what pins the drivers the companion does not carry, so AUSPAC's mining
// EC pins the commodity trend alone. This closes when the supply side migrates.

// ⭐ REVIEW ROW 1.5 (R434 delegation, register §1.-1169; first review A3): au_ib_m_kgap, the loading of investment growth on the CAPITAL-STOCK gap
// AU_KM_TGAP (below), estimated with the host's other three by the NLS.
@#define pac_params = ["au_beta_discount_mining", "au_ecm_pac_mining", "au_ib_m_pac_L1", "au_ib_m_pcom_sr", "au_ib_m_kgap"]
@#define pac_vals   = [0.98, 0.1269, 0.0742, 0.0986, 0.05]

eparams_m = struct();
@#for i in 2:length(pac_params)
eparams_m.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_IB_M
AU_IB_M_O
AU_IB_M_tmp
AU_PCOM_L
// ⭐ M6 STAGE 7 STEP L1: production's cf_ibm_gap (au_pac.mod:2387), the QUASI-RENT cash flow.
AU_CF_IBM_GAP
// M6 STAGE 8b (au_pac.mod:2410): the mining capital LEVEL
AU_KM_L
AU_KM_TGAP   // REVIEW ROW 1.5: the capital-stock gap (FRACTION, a log difference)
AU_PCOM_BAR
AU_DPCOM
// ---- M6 STAGE 7 STEP J: production's China IP-yoy gap leaf (au_pac.mod:3088) ----
AU_CN_GAP
// M2 (PORT_SPEC_ib_m.md §7.2): production's transitory commodity gap, pcom_gap.
// BELIEF form below; the LIVE identity arrives via the Zimic rename on AU_PCOM_GAP_tmp.
AU_PCOM_GAP
AU_S_GAP   // R369 (register §1.-1059): a BELIEF member of esat_mining only (its law below is not cherrypicked; the joint keeps financial's)
AU_PCOM_GAP_tmp
AU_DLN_KM
AU_DLN_KM_L1
AU_DLN_KM_L2
AU_DLN_KM_L3
AU_DLN_KM_L4
AU_DLN_KM_L5
AU_DLN_KM_L6
AU_DLN_KM_L7
AU_DLN_KM_L8
AU_DLN_KM_L9
AU_DLN_KM_L10
AU_DLN_KM_L11
AU_DLN_KM_L12
AU_DLN_KM_L13
AU_DLN_KM_L14
AU_DLN_KM_L15
AU_QNM_CYC
AU_YHAT_US
// ---- M6 STAGE 8 DEEP PUSH, TRANCHE B1: three INERT price-LEVEL ports, au_pac.mod
// :2620 :2651 :2657. PERCENT class -- see the [B1] block at the foot of the model.
AU_PCM_F_L
AU_P_OIL_USD_L
AU_P_FUEL_USD_L
;

varexo
AU_PCOM_AUD_L
AU_ELS_L
res_AU_YHAT_US
res_AU_IB_M
res_AU_IB_M_O
res_bm_s_gap   // R369: the belief exchange-rate member's innovation (block-local)
res_AU_PCOM
res_AU_PCOM_STEP   // REVIEW ROW 1.0 (2026-11-10, register §1.-1168): a step of the OBSERVED price level; zero on history, fired with res_AU_PCOM_BAR for a REALISED permanent rise
res_AU_PCOM_BAR
res_AU_CN              // M6 STAGE 7 STEP J -- production's eps_cn
// ---- M6 STAGE 8 B1. AU_PIBAR_US is ENDOGENOUS in financial.mod and an INPUT here, so
// it is varexo IN THIS BLOCK -- the same pattern as AU_ELS_L above and as AU_PCOM_BAR in
// financial.mod/exports.mod. trap 35: a block compiles against its OWN .mod.
AU_PIBAR_US
res_AU_PCM_F_L         // production's eps_pcm_f  (au_pac.mod:2620)
res_AU_P_FUEL_USD_L    // production's eps_pfuel  (au_pac.mod:2657)
res_AU_P_OIL_USD_L
res_AU_DLN_KM          // ROW SP.DN3 (R349, register 1.-1038): the mining-capital growth law's residual -- data minus the linear PIM law on the ABS stock history; zero in projection
;

parameters
// au_ib_m_o_drift IS GONE: production's var_ib_m is a STATIC map with no own-lag and no
// drift, and AUSPAC's `drift + AU_IB_M_O(-1)` is exactly what cancelled the -b0 slot.
au_rho_pcomgap
au_bm_s_rho
au_bm_theta_rer
au_bm_pcom_norm
au_mining_tar_const
au_km_tgap_c   // REVIEW ROW 1.5: the sample mean of the raw capital-stock gap (SET by mining.m), so the gap has mean zero on the estimation range
@#for el in pac_params
@{el}
@#endfor

theta_ibm
au_ibm_leff
// M6 STAGE 7 STEP L1 -- production's two named factors behind theta_ibm, READ by mining.m
au_s_rent_m
au_ibm_cf_load
// P63 (R3): production's commodity bar/gap split and time-to-build mining capacity — READ by mining.m
au_lambda_q_us
au_lambda_pcom
au_rho_pcom
au_b_us_pcom
// ---- M6 STAGE 7 STEP J. READ from model_object.json by mining.m, asserted to 1e-12.
au_rho_cn
au_b_cn_pcom
au_delta_k_m
au_g_y
// BGP2 (2026-08-31, PREREG_BGP2_ONE_RATE.md): the mining-capital BGP rate — the rate mining
// capex grows at on AUSPAC's OWN balanced path (RBA 0.175 + derived g_LSUP), replacing
// production's au_g_y = 0.75 in the DLN_KM/KM_L chain. DERIVED in mining.m, never typed;
// the literal below is a placeholder. au_g_y itself stays for any production-relative use.
au_g_km
au_kappa_qk_m
au_w_ttb4
au_w_ttb5
au_w_ttb6
au_w_ttb7
au_w_ttb8
au_w_ttb9
au_w_ttb10
au_w_ttb11
au_w_ttb12
au_w_ttb13
au_w_ttb14
au_w_ttb15
au_w_ttb16
// ---- M6 STAGE 8 B1. All READ from model_object.json by mining.m, asserted to 1e-12.
// au_piss_us is production's pi_ss_us, already carried under that name in financial.mod;
// declaring it here too is the normal cross-block duplication Check D adjudicates.
au_beta_fp
au_beta_pcmf_us
au_beta_pcmf_com
au_piss_us
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

// au_rho_pcomgap IS NOT pprod('rho_pcomgap'). The compiled rho_pcomgap = 0.745 is DEAD
// AND DIVERGENT (Check N S1's own example); the load-bearing value is 1 - lambda_pcom.
// Placeholder only -- mining.m SETS it from the compiled model.
au_rho_pcomgap      = 0.90;
au_bm_s_rho = 0.775; au_bm_theta_rer = 0.214; au_bm_pcom_norm = 0;   // R369: placeholders, set by mining.m (rho_s, theta_rer_com, the AU_PCOM_BAR mean)
au_mining_tar_const = 0.0;
au_km_tgap_c = 0.0;

// IMPOSED (coefficient policy: impose targets, estimate speeds, disclose
// calibrations). Production's effective long-run elasticity of mining investment
// to the commodity price LEVEL is theta_ibm_cf*(1-s_rent_m)/100 per PERCENT of
// pcom_level = 1.9898*0.5/100 = 0.0099490 per percent, and pcom_level is
// percent-class (a log-deviation x100), so the elasticity with respect to
// log(pcom) is 100x that. The unit bridge is visible here and nowhere else.
theta_ibm = 0.994900;
// ---- ⭐ M6 STAGE 7 STEP L1: theta_ibm UNFOLDED into production's own two factors.
// Production does not have a `theta_ibm`. It has cf_ibm_gap = (1 - s_rent_m)*pcom_level
// (au_pac.mod:2387) and then ib_m_hat = theta_ibm_cf*(cf_ibm_gap/100) + ... (:2389). AUSPAC
// carried only the PRODUCT, so the resource-rent share -- the economics of the row, that half
// of mining gross operating surplus accrues to the FIXED factor and cannot fund capex -- was
// invisible in this file. These two names make it visible and are READ from the compiled model.
// ⭐ THE UNFOLD IS BIT-EXACT, not equal-to-tolerance: (1 - au_s_rent_m) is 0.5, halving is exact
// in IEEE-754, and nearest(1.9898)/2 == nearest(0.9949) because the rounding grid on [1,2) is
// exactly twice that on [0.5,1). mining.m asserts it with `==`, not a tolerance.
// ⛔ theta_ibm IS NOT RETIRED. It is still the BELIEF law's coefficient (AU_IB_M_O below, an
// esat_mining eqtags MEMBER = production's var_ib_m). That equation is a different equation from
// the live target and is deliberately untouched.
au_s_rent_m    = 0.50;
au_ibm_cf_load = 1.9898;
// IMPOSED at 1: production's ln_Leff_cyc enters ib_m_hat with coefficient EXACTLY 1
// (au_pac.mod:2389). Desired mining capital scales one-for-one with the effective
// labour-supply input, which is what makes capital deepen with population, the NAIRU,
// participation and hours. §1.-77 pays the §1.-72 named debt.
au_ibm_leff = 1.0;
// P63 placeholders (set by mining.m from model_object.json):
au_lambda_q_us = 0.8057; au_lambda_pcom = 0.1; au_rho_pcom = 0.3839; au_b_us_pcom = 0.2895; au_delta_k_m = 0.0154; au_g_y = 0.75; au_kappa_qk_m = 0.51;
au_g_km = 0.556;   // BGP2 placeholder — mining.m DERIVES 0.175 (RBA) + 100*mean(diff(AU_LSUP_L)) and overwrites
// M6 STAGE 7 STEP J placeholders -- mining.m overwrites both from the compiled model.
au_rho_cn = 0.365; au_b_cn_pcom = 1.0014;
// M6 STAGE 8 B1 placeholders -- mining.m overwrites all four from the compiled model.
au_beta_fp = 0.9253;
au_beta_pcmf_us = 1.0;
au_beta_pcmf_com = 0.1;
au_piss_us = 0.5;
au_w_ttb4 = 0.05; au_w_ttb5 = 0.05; au_w_ttb6 = 0.05; au_w_ttb7 = 0.05; au_w_ttb8 = 0.05; au_w_ttb9 = 0.05; au_w_ttb10 = 0.05; au_w_ttb11 = 0.05; au_w_ttb12 = 0.05; au_w_ttb13 = 0.05; au_w_ttb14 = 0.05; au_w_ttb15 = 0.05; au_w_ttb16 = 0.05;

// The companion: the O-target in LEVELS (so the kind below is dl), and NOTHING
// ELSE. The commodity price stays a model variable but is NOT a companion member.
//
// MEASURED 2026-08-20, and it is a modelling fact rather than a tooling one: with
// both AU_IB_M_O and AU_PCOM_L declared members, `sur` dies on
//   Error using chol / Matrix must be positive definite   (sur.m:161)
// because the O-target is an EXACT AFFINE MAP of its only driver
// (AU_IB_M_O = const + theta_ibm*AU_PCOM_L), so the two equations' residuals are
// perfectly collinear and the cross-equation covariance is singular. Production
// does not hit this because its mining target has three drivers and its companion
// carries the commodity price split into pcom_bar and pcom_gap. RULE FOR THE
// REMAINING BLOCKS: an O-target and a single driver that is itself a companion
// member are the same series twice — declare one of them, not both.
//
// CONSEQUENCE, DISCLOSED: agents here forecast the target as a random walk with
// drift, so the dl h vector is ~zero and the whole trend content sits in the
// growth-neutrality term (the same structure trend-entry variant D measured). That
// is the correct expectation for an RW target, but it IS a reduction relative to
// production, whose companion carries pcom_bar/pcom_gap and so has live forward
// content. It closes when the commodity trend/gap split migrates.
// M2: 1 companion state -> 4. Production's h_pac_ib_m_* is EXACTLY ZERO on all nineteen
// shared-core states and nonzero on only these: ib_m_hat -0.1269000000, pcom_bar
// +0.0012625281, pcom_gap +0.0008119812, dln_pcom +0.0010388440. The SHARED CORE buys
// this block ~nothing (0.80 pp); its OWN TARGET LAW is 97.6 %. Measured, not assumed.
var_model(model_name = esat_mining, structural,
          eqtags = ['AU_IB_M_O', 'AU_PCOM_GAP', 'AU_PCOM_BAR', 'AU_DPCOM', 'AU_S_GAP_BM']);   // R369: + the belief exchange rate

// kind = dl is DECLARED, never inferred (§1.-46).
// ROW AU2.G2 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): the growth-neutrality term multiplies the TREND part of the target only. It was diff(AU_IB_M_O(-1)), the whole target, whose changes are mostly A$ commodity-price
// and exchange-rate moves the minted expectation already forecasts: after a step x in the target R0 added 0.2437*x next quarter [superseded 2026-11-15, row AU2.G2] against MCE's 0.03*x.
// AU_ELS_L is the target's trend part (the target reads au_ibm_leff*AU_ELS_L, au_ibm_leff = 1 IMPOSED above and asserted in mining.m); it is varexo in THIS block and endogenous in the joint.
// The form is diff(<one variable>(-1)) so build_joint_mce.m (row 4b-M5) still reads the host's trend half off the generated term; there it pins the terminal expectation to AU_ELS_L's drift.
pac_model(auxiliary_model_name = esat_mining, discount = au_beta_discount_mining,
          model_name = pac_mining, kind = dl, growth = diff(AU_ELS_L(-1)));

model;

  // ⭑⭑⭑ production's var_ib_m (aux_business_inv_m.mod:189), VERBATIM in AUSPAC's namespace:
  //     ib_m_hat = (theta_ibm_cf*(1-s_rent_m)/100)*(pcom_gap(-1) + pcom_bar(-1)) + eps_var_ibm
  // theta_ibm = 100*(theta_ibm_cf*(1-s_rent_m)/100) already carries the percent->fraction bridge
  // and is UNCHANGED by this port.
  //
  // ⛔⛔ WHY THE OLD LAW MINTED EXACTLY ZERO, and this is the whole 97.6 %. Under kind='dl' the
  // target's own h slot IS -b0 -- au_pac.mod:2395's own comment: "under kind='dl' this loading is
  // EXACTLY -b0_ibm ... the -b0 slot exists to cancel the +b0*ib_m_hat(-1) in the EC term" -- and
  // production's literal is -0.1269000000000000 = -b0_ibm to sixteen digits. The law that stood
  // here was `AU_IB_M_O = drift + AU_IB_M_O(-1)`: own-lag coefficient ONE. The target predicted
  // itself one-for-one, the forward sum contributed +b0 on that same slot, and the two CANCELLED.
  // Production's law has NO own-lag term, so the cancellation cannot occur.
  // ⛔ NO rho_ibm_aux term: 0.694 compiled and DEAD in both files -- writing it would restore
  // register 1.-43's wrong-signed object AND re-destroy the -b0 slot this port exists to create.
  // ⭐ R369 (register §1.-1059, RVQ7): the companion forecasts the A$ COMMODITY COMPONENT the target reads since SP.H5 (and at the TOTAL real rate since
  // R368): the US$ price plus the exchange rate, AU_S_BAR's commodity leg written out (-theta_rer*(AU_PCOM_BAR - norm), percent/100) and
  // AU_S_GAP a belief member. [superseded] AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1)) + res_AU_IB_M_O; (production's var_ib_m, US$)
  [name='AU_IB_M_O']
  AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1) - au_bm_theta_rer*(AU_PCOM_BAR(-1) - au_bm_pcom_norm) + AU_S_GAP(-1)/100) + res_AU_IB_M_O;

  // ⭐ R369: the BELIEF exchange-rate gap, an AR(1) at the live law's ported persistence rho_s (its commodity, UIP and NFA legs omitted: the
  // companion carries no rate or NFA state). Not cherrypicked -- AU_S_GAP's live law stays financial.mod's.
  [name='AU_S_GAP_BM']
  AU_S_GAP = au_bm_s_rho*AU_S_GAP(-1) + res_bm_s_gap;

  // production's var_pcom_gap (aux_business_inv_m.mod:176), the BELIEF law the mint must see.
  // res_AU_PCOM_BAR maps production's -eps_tot_perm: a permanent trend innovation OPENS a
  // negative gap, so the observed level is unchanged on impact and rises as the gap decays.
  [name='AU_PCOM_GAP']
  AU_PCOM_GAP = au_rho_pcomgap*AU_PCOM_GAP(-1) + AU_DPCOM(-1) - res_AU_PCOM_BAR;

  // ⛔ THE LIVE IDENTITY (au_pac.mod:2378), cherrypicked via the Zimic rename so the joint model
  // keeps `gap = level - trend` while the MINT sees the belief AR above. The two differ BY
  // DESIGN, and P48/P49 measured what a belief target leaking into the live one costs.
  [name='AU_PCOM_GAP_LIVE', rename='AU_PCOM_GAP_tmp->AU_PCOM_GAP']
  AU_PCOM_GAP_tmp = AU_PCOM_L - AU_PCOM_BAR;

  // The commodity price level: a DRIFTLESS random walk — production's own form
  // (au_pac.mod:2374, `pcom_bar = pcom_bar(-1) + eps_tot_perm`, its comment reading
  // "driftless RW; SS=0"). Endogenous so a PERMANENT innovation stays permanent —
  // the parity exercise for this block is ToT parking.
  //
  // ⚠⚠⚠ THE DRIFT IS IMPOSED AT ZERO, AND HERE IS THE ARGUMENT (§1.-82) — do not
  // re-estimate it without meeting the argument and the standing rule "never impose a
  // stylised fact against a significant estimate" (2026-06-14).
  // ON THE CURRENT SERIES THE DRIFT IS NOT SIGNIFICANT (RDP review 2026-12-02, read E6,
  // research/audits_reviews/rdp_feedback_2026-12-02/evidence/EMPIRICAL.md and emp/emp_reads.txt):
  // AU_PCOM_L is the REAL US$ price since row SP.H5 (AU_PCOM_BAR = AU_PCOM_L on history), and
  // this form, AU_PCOM_BAR = AU_PCOM_BAR(-1) + drift, gives +0.00333/q, t 0.59 (NW4 t 0.41),
  // 1995Q1 on, n 126; +0.00333 (t 0.62) from 1993Q2, +0.00709 (t 0.95) from 2003Q1; the real
  // A$ price +0.0028..+0.0042/q (NW4 t 0.41..0.48). So zero is NOT imposed against a
  // significant estimate on this series; the theory argument below stands on its own.
  // [superseded: the drift figures below, +0.010012/q and §1.-81's +0.9961 %/q, measured the
  // NOMINAL A$ series of §1.-81/-82, before row SP.H5.] Estimated by dyn_ols the drift was
  // +0.010012/q and SIGNIFICANT: Australia's terms of trade genuinely rose
  // over 1993-2011, and the claim is NOT that the in-sample drift is zero. The claim
  // is that a RELATIVE PRICE cannot grow without bound on a balanced growth path —
  // a THEORY TARGET, and the coefficient policy is impose theory targets, estimate
  // speeds. With the drift live, the REAL commodity price rose 1%/q FOREVER in every
  // no-shock projection: §1.-81 measured the mining target's drift at +0.9961%/q,
  // constant to 0.00 across four disjoint windows, = theta_ibm x au_pcom_drift to
  // SEVEN significant figures — 100% of mining's target drift was this one object —
  // and mining's GDP share left [0.5x, 2x] of launch at Q32, reaching 1.11 OF GDP by
  // Q400. Production imposes exactly this restriction on exactly this object.
  // The historical rise is carried where production carries it: as PERMANENT SHOCKS
  // to a driftless trend (eps_tot_perm there, res_AU_PCOM here), which the residual
  // inversion already recovers on history — not as a deterministic growth rate.
  // P63 (R3): production's commodity price (au_pac.mod:2374-2378): a driftless RW TREND
  // (pcom_bar, driven by the permanent ToT shock) and an observed LEVEL that error-corrects
  // to it at lambda_pcom, driven by an AR growth law with the US gap (b_cn_pcom's China gap is
  // absent in AUSPAC — S-3). HISTORY convention (mining.m): AU_PCOM_BAR = AU_PCOM_L on the
  // panel (gap zero in history), so the launch gap is zero and res_AU_PCOM absorbs the
  // observed growth. The permanent ToT shock is res_AU_PCOM_BAR from P63 on (shock_defs,
  // tot_parking, cutover_package, pf_gates_auspac all read that name).
  // P63: production's US output gap law (au_pac.mod:2323, AR lambda_q_us). AUSPAC held the
  // exogenous US gap FLAT at its last observation (+0.98 %) in the projection, which through
  // AU_DPCOM's b_us_pcom leg would be a permanent commodity drift — the §1.-82 class. A
  // realized law makes it decay as production's does; res_AU_YHAT_US inverts on history.
  [name='AU_YHAT_US']
  AU_YHAT_US = au_lambda_q_us*AU_YHAT_US(-1) + res_AU_YHAT_US;

  [name='AU_PCOM_BAR']
  AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR;
  // ---- ⭐⭐⭐ M6 STAGE 7 STEP J: production's CHINA IP GAP (au_pac.mod:3088), and the `DATA
  // blocker` that was not one. coverage_map_pin.txt adjudicated dln_pcom PARTIAL because
  // "production's b_cn_pcom China-IP leg is absent (no cn_gap series) — a DATA blocker".
  // ⛔ THAT REASON IS REFUTED BY PRODUCTION'S OWN EQUATION: cn_gap is `rho_cn*cn_gap(-1) +
  // eps_cn` with SS = 0 (au_pac.mod:3088, :3598) -- a PURE AR(1) LEAF ON ITS OWN SHOCK with
  // EXACTLY TWO drivers, its lag and eps_cn. It needs NO DATA AT ALL. That is the
  // AU_H_STAR_GAP / AU_USTP_GAP / AU_LFP_STAR_GAP idiom this file's neighbours already carry
  // four times over: a channel only a shock can open, which must still be VISIBLE.
  // ⭐ Same misclassification class as b_yhat_nmk_gap's WITHDRAWN BLOCKED row -- a verdict
  // reasoned from what the object's NAME suggests it needs, not from the equation the model
  // writes. Classify from the equation the instrument reads.
  [name='AU_CN_GAP']
  AU_CN_GAP = au_rho_cn*AU_CN_GAP(-1) + res_AU_CN;

  // ⛔⛔ THE /100 ON THE US LEG IS CORRECT AND IS NOT A 100x SEAM, AND THE CHECK IS WORTH
  // LEAVING HERE BECAUSE THE NEXT READER WILL REACH FOR THE SAME CONCLUSION I DID. Production
  // writes b_us_pcom*(100*yhat_us) and this writes au_b_us_pcom*AU_YHAT_US/100 at the SAME
  // coefficient 0.2895 -- a x100 against a /100, which LOOKS like a seam. It is not:
  // build_dbase.m:869 sets AU_DPCOM = diff(AU_PCOM_L), a PLAIN LOG DIFFERENCE (FRACTION),
  // where production's dln_pcom is %/q, and belief_core_eqns.inc:77 confirms it independently
  // by writing 100*AU_DPCOM(-1) to reach production's class. Composing the two bridges:
  // b_us*(100*yhat_us)/100 = b_us*yhat_us = b_us*(AU_YHAT_US/100). Exactly this line.
  // ⇒ THE CHINA LEG TAKES THE SAME /100, for the LHS class alone: cn_gap is PERCENT (pp) on
  // both sides, so it needs no bridge of its own.
  [name='AU_DPCOM']
  AU_DPCOM = au_rho_pcom*AU_DPCOM(-1) + au_b_us_pcom*AU_YHAT_US/100
           + au_b_cn_pcom*AU_CN_GAP(-1)/100 + res_AU_PCOM;
  [name='AU_PCOM_L']
  AU_PCOM_L = AU_PCOM_L(-1) + AU_DPCOM - au_lambda_pcom*(AU_PCOM_L(-1) - AU_PCOM_BAR(-1)) + res_AU_PCOM_STEP;   // REVIEW ROW 1.0: the level step

  // P63: production's mining capital and time-to-build capacity (:2409, :2416, :2464), in
  // de-drifted growth rates: dln_k_m = (1-d-g)dln_k_m(-1) + (d+g)(dln_ib_m - g). The 4..16
  // quarter lags are DECLARED STATES with observed history (the P60 lesson: no inline lag
  // deeper than two). AU_QNM_CYC cumulates the de-drifted capacity growth (SS = 0).
  [name='AU_DLN_KM']
  // BGP2: all three au_g_y slots (decay, weight, de-drift) move to au_g_km TOGETHER — the PI
  // approximation is linearised around the rate capex actually grows at on AUSPAC's BGP.
  // ROW SP.DN3 (R349, register 1.-1038): the history is the ABS 5204 mining capital stock (data/build_dbase.m), which the linear PIM law cannot reproduce (residual sd ~0.0011/q), so the law now carries a
  // residual: res_AU_DLN_KM = data minus the law, calibrated on history and ZERO in projection. [superseded 2026-10-27] this equation was residual-free and its history the recursion below.
  AU_DLN_KM = (1 - au_delta_k_m - au_g_km/100)*AU_DLN_KM(-1) + (au_delta_k_m + au_g_km/100)*(diff(log(AU_IB_M)) - au_g_km/100) + res_AU_DLN_KM;
  [name='AU_DLN_KM_L1']
  AU_DLN_KM_L1 = AU_DLN_KM(-1);
  [name='AU_DLN_KM_L2']
  AU_DLN_KM_L2 = AU_DLN_KM_L1(-1);
  [name='AU_DLN_KM_L3']
  AU_DLN_KM_L3 = AU_DLN_KM_L2(-1);
  [name='AU_DLN_KM_L4']
  AU_DLN_KM_L4 = AU_DLN_KM_L3(-1);
  [name='AU_DLN_KM_L5']
  AU_DLN_KM_L5 = AU_DLN_KM_L4(-1);
  [name='AU_DLN_KM_L6']
  AU_DLN_KM_L6 = AU_DLN_KM_L5(-1);
  [name='AU_DLN_KM_L7']
  AU_DLN_KM_L7 = AU_DLN_KM_L6(-1);
  [name='AU_DLN_KM_L8']
  AU_DLN_KM_L8 = AU_DLN_KM_L7(-1);
  [name='AU_DLN_KM_L9']
  AU_DLN_KM_L9 = AU_DLN_KM_L8(-1);
  [name='AU_DLN_KM_L10']
  AU_DLN_KM_L10 = AU_DLN_KM_L9(-1);
  [name='AU_DLN_KM_L11']
  AU_DLN_KM_L11 = AU_DLN_KM_L10(-1);
  [name='AU_DLN_KM_L12']
  AU_DLN_KM_L12 = AU_DLN_KM_L11(-1);
  [name='AU_DLN_KM_L13']
  AU_DLN_KM_L13 = AU_DLN_KM_L12(-1);
  [name='AU_DLN_KM_L14']
  AU_DLN_KM_L14 = AU_DLN_KM_L13(-1);
  [name='AU_DLN_KM_L15']
  AU_DLN_KM_L15 = AU_DLN_KM_L14(-1);
  [name='AU_QNM_CYC']
  AU_QNM_CYC = AU_QNM_CYC(-1) + au_kappa_qk_m*(au_w_ttb4*AU_DLN_KM_L3(-1) + au_w_ttb5*AU_DLN_KM_L4(-1) + au_w_ttb6*AU_DLN_KM_L5(-1) + au_w_ttb7*AU_DLN_KM_L6(-1) + au_w_ttb8*AU_DLN_KM_L7(-1) + au_w_ttb9*AU_DLN_KM_L8(-1) + au_w_ttb10*AU_DLN_KM_L9(-1) + au_w_ttb11*AU_DLN_KM_L10(-1) + au_w_ttb12*AU_DLN_KM_L11(-1) + au_w_ttb13*AU_DLN_KM_L12(-1) + au_w_ttb14*AU_DLN_KM_L13(-1) + au_w_ttb15*AU_DLN_KM_L14(-1) + au_w_ttb16*AU_DLN_KM_L15(-1));

  // The PAC host. b3-analogue short-run commodity-growth leg kept (production
  // b3_ibm = 0.0986 on dln_pcom/100; diff(AU_PCOM_L) is already a log difference,
  // so the coefficient carries over directly with no bridge).
  [name='AU_MINING_PAC']
  diff(log(AU_IB_M)) = au_ecm_pac_mining*(AU_IB_M_O(-1) - log(AU_IB_M(-1)))
  + au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))
  + pac_expectation(pac_mining)
  + au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L)   // ROW SP.H5: the A$ price (an appreciation lowers it on impact)
  + au_ib_m_kgap*AU_KM_TGAP(-1)            // REVIEW ROW 1.5: stock adjustment -- investment grows while capital is below the level its target implies
  + res_AU_IB_M;

  // The O-target's structural equation: mining investment's desired level is the
  // commodity price level at the imposed elasticity PLUS effective trend labour supply
  // at unit elasticity. Written on the dummy and renamed at cherrypick time.
  // §1.-77 PAYS THE §1.-72 NAMED DEBT. That entry disclosed: "OUTSIDE the target,
  // disclosed: ln_Leff_cyc (no supply block), so AUSPAC's mining EC pins the commodity
  // trend alone." The supply block exists now. Production's target is
  //     ib_m_hat = theta_ibm_cf*(cf_ibm_gap/100) - sigma_ibm*(i_gap/100) + ln_Leff_cyc
  // (au_pac.mod:2389), coefficient EXACTLY 1 — "desired mining capital scales with the
  // effective labour-supply input, so capital DEEPENS with pop/NAIRU/participation/hours".
  // Contemporaneous, as production writes it, not lagged like the other two.
  [name='AU_MINING_TARGET', rename='AU_IB_M_tmp->AU_IB_M_O']
  AU_IB_M_tmp = au_mining_tar_const + au_ibm_cf_load*AU_CF_IBM_GAP + au_ibm_leff*AU_ELS_L + res_AU_IB_M_O;

  // ⭐ M6 STAGE 7 STEP L1 -- production's cf_ibm_gap (au_pac.mod:2387) VERBATIM, in AUSPAC units:
  //     cf_ibm_gap = (1 - s_rent_m) * pcom_level
  // the cash flow to REPRODUCIBLE mining capital, net of the resource rent accruing to the fixed
  // factor. ⚠ UNIT CLASS, and it is the SAME disclosure theta_ibm already carried above, not a new
  // bridge: production's pcom_level is PERCENT and is divided by 100 where it is used, while the
  // AUSPAC's AU_PCOM_L is a PLAIN LOG (fraction). So AU_CF_IBM_GAP is a FRACTION and au_ibm_cf_load
  // is production's theta_ibm_cf UNCHANGED, with no /100 anywhere.
  // ⛔⛔ IT MUST NOT BECOME AN esat_mining EQTAGS MEMBER. mining.mod does not include the belief
  // core, so "the belief law is untouched" is not the safety argument here; the argument is that
  // the companion matrix spans only MEMBER states, so a non-member regressor contributes nothing
  // to the minted h-vector. mining.m control L1-C2 asserts the membership, on code lines only.
  [name='AU_CF_IBM_GAP']
  AU_CF_IBM_GAP = (1 - au_s_rent_m)*AU_PCOM_AUD_L;   // ROW SP.H5: mining cash flow in REAL A$

  // ⭐ M6 STAGE 8b TRANCHE 1: production's ln_K_m (au_pac.mod:2410),
  //     ln_K_m = ln_K_m(-1) + dln_k_m + g_y
  // the mining capital LEVEL, accumulated from the growth rate AUSPAC already ports as
  // AU_DLN_KM. ⚠ UNIT CLASS FRACTION with the /100 bridge visible (production's g_y is %/q).
  // ⛔ PORTED UNWIRED: production's reader is ln_QN_m (:2462), which is still UNADJUDICATED and [superseded] NL7-F2 2026-09-27: AU_KM_L IS now read in the joint model, cross-block, by AU_NLEAF_M (supply.mod:694) -- ln_QN_m itself remains unadjudicated, so
  // sits in a later 8b wave together with ln_pot_trend, whose UNIT CLASS cannot be settled until
  // exactly those readers exist. The equation lands; the wiring waits for the wave that needs it.
  // ⭐ REVIEW ROW 1.5 (register §1.-1169; first review A3): THE CAPITAL-STOCK GAP. The flow target AU_IB_M_O says what investment a commodity price
  // sustains; on a balanced path investment is a fixed multiple of capital, so AU_IB_M_O less a constant is also the capital stock that price
  // sustains, and AU_KM_TGAP is how far the ABS-anchored stock AU_KM_L is below it. With it in the host a permanent price rise gives an investment
  // boom while the stock is built and a fall back as it arrives (the 2003-13 shape), where the flow target alone gave a step. FRACTION class (logs);
  // au_km_tgap_c is the sample mean. Residual-free.
  [name='AU_KM_TGAP']
  AU_KM_TGAP = AU_IB_M_O - AU_KM_L - au_km_tgap_c;

  [name='AU_KM_L']
  AU_KM_L = AU_KM_L(-1) + AU_DLN_KM + au_g_km/100;   // BGP2: re-trend matches the de-drift, so KM_L stays the true capital level

  // ==================================================================================
  // [B1] ⭐ M6 STAGE 8 DEEP PUSH, TRANCHE B1 — THE THREE FOREIGN PRICE LEVELS.
  // au_pac.mod :2620, :2651, :2657. All three are members of production's
  //   var(log_deflator = LT_RW) pcm_f_level e_level pcm_aud_level p_oil_usd_level ... (:1992)
  // family. ⭑ UNIT CLASS PERCENT, and the choice is NOT free: AUSPAC's only existing member
  // of that family is AU_P_QDW_LEVEL, whose input AU_PI_Q_DW is pinned "no bridge, percent on
  // percent". So these follow their own sibling, and the x100 bridges below sit on AUSPAC's
  // FRACTION-class commodity objects (AU_DPCOM, AU_PCOM_BAR), visibly, at the point of use.
  // ⛔ NONE OF THE THREE IS READ BY ANYTHING LIVE. That is the tranche's whole prediction.
  //
  // ⭐⭐⭐ THE SHARED SHOCK NEEDS NO CARRIER, AND THAT IS EXACT RATHER THAN CONVENIENT.
  // p_oil_usd_level and p_fuel_usd_level BOTH read production's eps_tot_perm, and AUSPAC's
  // container forbids one residual in two equations. The obvious answer is a carrier variable
  // (the AU_EPS_Q pattern from M5 STEP D). It is not needed: the pin already records
  //   pcom_bar | AU_PCOM_BAR | PORT | driftless RW; the eps_tot_perm carrier
  // and the law above is AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR, so
  //   eps_tot_perm  ==  AU_PCOM_BAR - AU_PCOM_BAR(-1)     IDENTICALLY, at every date.
  // Reading the difference is STRICTLY BETTER than a carrier: a carrier is a new residual that
  // must then be tied to res_AU_PCOM_BAR by hand and can drift; this cannot. It also preserves
  // production's structure — ONE permanent ToT innovation driving pcom_bar, oil and fuel together.
  // ⚠ Written as an explicit lag difference rather than diff(...) so it creates no auxiliary
  // variable and the identity is legible where it is used.
  // ⛔ THE DEBT THIS CREATES IS GUARDED: mining.m CONTROL B1-C1 asserts AU_PCOM_BAR is still a
  // driftless RW with no second driver. The day it gains one, these two equations silently stop
  // reading production's eps_tot_perm — and the control fires instead of the error propagating.

  // [B1e] au_pac.mod:2651  p_oil_usd_level = p_oil_usd_level(-1) + dln_pcom + eps_tot_perm.
  // NOTE (2026-11-29, review finding F09, register 1.-1222): AU_P_OIL_USD_L reaches only AU_P_FOOD_STAR_L, at au_food_omega = 0, so this loading of 1 on the export commodity index moves nothing; the live
  // fuel link is au_beta_fp (an estimate, re-measured 1.05, t 6.6: evidence/F09_probe.out).
  [name='AU_P_OIL_USD_L']
  AU_P_OIL_USD_L = AU_P_OIL_USD_L(-1)
  // REVIEW ROW 1.1 (2026-11-10, research/audits_reviews/dynamics_review_2026-11-10, finding A1): the OBSERVED price level change. [superseded] 100*AU_DPCOM + 100*dAU_PCOM_BAR,
  // which never followed AU_PCOM_L back to trend (a +10 % one-quarter rise left the level up for ever).
                 + 100*(AU_PCOM_L - AU_PCOM_L(-1))
  // ROW SP.H5F (register §1.-931): the residual that carries real Brent on history; zero in simulation
                 + res_AU_P_OIL_USD_L;

  // [B1f] au_pac.mod:2657
  //   p_fuel_usd_level = p_fuel_usd_level(-1) + beta_fp*(dln_pcom + eps_tot_perm) + eps_pfuel.
  [name='AU_P_FUEL_USD_L']
  AU_P_FUEL_USD_L = AU_P_FUEL_USD_L(-1)
                  + au_beta_fp*(100*(AU_PCOM_L - AU_PCOM_L(-1)))   // REVIEW ROW 1.1
                  + res_AU_P_FUEL_USD_L;

  // [B1g] au_pac.mod:2620
  //   pcm_f_level = pcm_f_level(-1) + beta_pcmf_us*(pibar_us(-1) - pi_ss_us)/100
  //               + beta_pcmf_com*dln_pcom(-1) + eps_pcm_f.
  // ⚠ PRODUCTION'S OWN /100 IS REPRODUCED VERBATIM AND IS NOT MINE TO ADJUDICATE. pibar_us is
  // percent and pi_ss_us = 0.5 is percent, so beta_pcmf_us*(pibar_us(-1) - pi_ss_us)/100 is a
  // FRACTION-scaled term added to a PERCENT-class level, while the neighbouring commodity leg
  // beta_pcmf_com*dln_pcom(-1) is percent — i.e. on a units reading the US-inflation leg is 100x
  // smaller than the commodity leg's scale. That may be deliberate damping or a latent 100x in
  // production; either way dynare/ is READ-ONLY and an AUSPAC that "fixed" it would no longer be
  // reproducing production. Ported as written, and recorded so the question stays visible.
  [name='AU_PCM_F_L']
  AU_PCM_F_L = AU_PCM_F_L(-1)
             + au_beta_pcmf_us*(AU_PIBAR_US(-1) - au_piss_us)   // ROW RV2.2 (RVQ2): %/q into a percent level, NO bridge (the reference's /100 was a unit error)
             + au_beta_pcmf_com*100*(AU_PCOM_L(-1) - AU_PCOM_L(-2))   // REVIEW ROW 1.0: the observed level change. [superseded] 100*AU_DPCOM(-1), the same series on history
             + res_AU_PCM_F_L;

end;

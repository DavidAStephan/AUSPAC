// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin mining block — mining business investment, the one production PAC that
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
// capital deepens with population / NAIRU / participation / hours). The twin has no
// supply block, so it is absent. Per the F1b note in au_pac.mod the error-correction
// term is what pins the drivers the companion does not carry, so the twin's mining
// EC pins the commodity trend alone. This closes when the supply side migrates.

@#define pac_params = ["au_beta_discount_mining", "au_ecm_pac_mining", "au_ib_m_pac_L1", "au_ib_m_pcom_sr"]
@#define pac_vals   = [0.98, 0.1269, 0.0742, 0.0986]

eparams_m = struct();
@#for i in 2:length(pac_params)
eparams_m.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_IB_M
AU_IB_M_O
AU_IB_M_tmp
AU_PCOM_L
;

varexo
AU_ELS_L
res_AU_IB_M
res_AU_IB_M_O
res_AU_PCOM
;

parameters
au_ib_m_o_drift
au_mining_tar_const
@#for el in pac_params
@{el}
@#endfor

theta_ibm
au_ibm_leff
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_ib_m_o_drift     = 0.01;
au_mining_tar_const = 0.0;

// IMPOSED (coefficient policy: impose targets, estimate speeds, disclose
// calibrations). Production's effective long-run elasticity of mining investment
// to the commodity price LEVEL is theta_ibm_cf*(1-s_rent_m)/100 per PERCENT of
// pcom_level = 1.9898*0.5/100 = 0.0099490 per percent, and pcom_level is
// percent-class (a log-deviation x100), so the elasticity with respect to
// log(pcom) is 100x that. The unit bridge is visible here and nowhere else.
theta_ibm = 0.994900;
// IMPOSED at 1: production's ln_Leff_cyc enters ib_m_hat with coefficient EXACTLY 1
// (au_pac.mod:2389). Desired mining capital scales one-for-one with the effective
// labour-supply input, which is what makes capital deepen with population, the NAIRU,
// participation and hours. §1.-77 pays the §1.-72 named debt.
au_ibm_leff = 1.0;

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
var_model(model_name = esat_mining, eqtags = ['AU_IB_M_O']);

// kind = dl is DECLARED, never inferred (§1.-46).
pac_model(auxiliary_model_name = esat_mining, discount = au_beta_discount_mining,
          model_name = pac_mining, kind = dl, growth = diff(AU_IB_M_O(-1)));

model;

  // The O-target's perceived law: an I(1) level member of the companion.
  [name='AU_IB_M_O']
  AU_IB_M_O = au_ib_m_o_drift + AU_IB_M_O(-1) + res_AU_IB_M_O;

  // The commodity price level: a DRIFTLESS random walk — production's own form
  // (au_pac.mod:2374, `pcom_bar = pcom_bar(-1) + eps_tot_perm`, its comment reading
  // "driftless RW; SS=0"). Endogenous so a PERMANENT innovation stays permanent —
  // the parity exercise for this block is ToT parking.
  //
  // ⚠⚠⚠ THE DRIFT IS IMPOSED AT ZERO OVER A SIGNIFICANT ESTIMATE, AND HERE IS THE
  // ARGUMENT (§1.-82) — do not re-estimate it without meeting the argument, and the
  // standing rule "never impose a stylised fact against a significant estimate"
  // (2026-06-14) is exactly why it has to be made properly. Estimated by dyn_ols the
  // drift is +0.010012/q and SIGNIFICANT: Australia's terms of trade genuinely rose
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
  [name='AU_PCOM_L']
  AU_PCOM_L = AU_PCOM_L(-1) + res_AU_PCOM;

  // The PAC host. b3-analogue short-run commodity-growth leg kept (production
  // b3_ibm = 0.0986 on dln_pcom/100; diff(AU_PCOM_L) is already a log difference,
  // so the coefficient carries over directly with no bridge).
  [name='AU_MINING_PAC']
  diff(log(AU_IB_M)) = au_ecm_pac_mining*(AU_IB_M_O(-1) - log(AU_IB_M(-1)))
  + au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))
  + pac_expectation(pac_mining)
  + au_ib_m_pcom_sr*diff(AU_PCOM_L)
  + res_AU_IB_M;

  // The O-target's structural equation: mining investment's desired level is the
  // commodity price level at the imposed elasticity PLUS effective trend labour supply
  // at unit elasticity. Written on the dummy and renamed at cherrypick time.
  // §1.-77 PAYS THE §1.-72 NAMED DEBT. That entry disclosed: "OUTSIDE the target,
  // disclosed: ln_Leff_cyc (no supply block), so the twin's mining EC pins the commodity
  // trend alone." The supply block exists now. Production's target is
  //     ib_m_hat = theta_ibm_cf*(cf_ibm_gap/100) - sigma_ibm*(i_gap/100) + ln_Leff_cyc
  // (au_pac.mod:2389), coefficient EXACTLY 1 — "desired mining capital scales with the
  // effective labour-supply input, so capital DEEPENS with pop/NAIRU/participation/hours".
  // Contemporaneous, as production writes it, not lagged like the other two.
  [name='AU_MINING_TARGET', rename='AU_IB_M_tmp->AU_IB_M_O']
  AU_IB_M_tmp = au_mining_tar_const + theta_ibm*AU_PCOM_L + au_ibm_leff*AU_ELS_L + res_AU_IB_M_O;

end;

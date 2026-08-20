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
// de-drifted non-market POTENTIAL output, a production-function object. The twin
// has no supply block, so the O-target here is an accelerator on OBSERVED GDP with
// the elasticity IMPOSED at 1 (the CES/theory value production also imposes). That
// substitutes actual for potential output: the twin's investment target therefore
// inherits demand cycles that production's does not, and the difference closes when
// the supply side migrates. Production's rKB_hat is a real WACC (10y + corporate
// spreads + depreciation + the relative price of capital); AU_RKB_GAP is a real 10y
// gap. Both substitutions are pilot-only and neither is tuned.
//
// The scale driver is read at a LAG, matching production's ln_QN_nm_cyc(-1). That
// also keeps the accelerator loop (investment -> GDP identity -> target) recursive
// rather than simultaneous.

@#define pac_params = ["au_beta_discount_binv", "au_ecm_pac_binv", "au_ib_nm_pac_L1"]
@#define pac_vals   = [0.98, 0.15, 0.10]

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
;

varexo
AU_YER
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
//  * the user-cost weight. Production loads -sigma_nm*rKB_hat where rKB_hat is a
//    FRACTION (uc_k_gap/100) and sigma_nm = 0.5366. AU_RKB_GAP reaches this
//    equation in PERCENT PER QUARTER, so the /100 bridge is carried here and is
//    visible in exactly one place: -0.5366/100.
au_binv_scale = 1.0;
sigma_nm_w    = -0.005366;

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
  [name='AU_BINV_PAC']
  diff(log(AU_IB_NM)) = au_ecm_pac_binv*(pac_target_nonstationary(pac_binv) - log(AU_IB_NM(-1)))
  + au_ib_nm_pac_L1*diff(log(AU_IB_NM(-1)))
  + pac_expectation(pac_binv)
  + res_AU_IB_NM;

  // The O-target's structural equation: an accelerator on the observed scale
  // variable at unit elasticity. Read at a lag, matching production.
  [name='AU_BINV_TARGET', rename='AU_IB_NM_tmp->AU_IB_NM_O']
  AU_IB_NM_tmp = au_binv_tar_const + au_binv_scale*log(AU_YER(-1)) + res_AU_IB_NM_O;

end;

// --+ options: stochastic,transform_unary_ops,json=compute +--
// CONTROL for the minimal reproducer (register §1.-73): a PAC host regressor that combines TWO
// diff(log(.)) terms with + or - aborts dynare-preprocessor 7.0-arm64 with
//   /opt/homebrew/Cellar/gcc/15.2.0_1/include/c++/15/optional:1179:
//   constexpr const _Tp& std::optional<_Tp>::operator*() const & [with _Tp = int]:
//   Assertion 'this->_M_is_engaged()' failed.
// an unguarded std::optional dereference — a hard abort, not a diagnostic. This is
// the historical Path-B `std::optional` signature that §1.-69's Phase-0 re-probe
// recorded as never reproducing on Dynare 7; it reproduces.
//
// The file is a ONE-LINE DELTA from dd_twin/blocks/dwelling.mod, which compiles,
// estimates and simulates: the host's short-run leg
//     au_ih_dy*diff(log(AU_YER))
// becomes
//     au_ih_dy*(diff(log(AU_COE)) - diff(log(AU_YER)))
// with AU_COE added as a second exogenous. Run it with probes/run_pac_host_probe.m,
// which also compiles the SINGLE-unary-op form diff(log(AU_COE/AU_YER)) as the
// control: mathematically identical, and it compiles. Not filed upstream from here —
// flagged for the principal.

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
AU_I_GAP
;

varexo
AU_YER
AU_COE
res_AU_IH
res_AU_IH_O
res_AU_I_GAP
;

parameters
au_ih_o_drift
au_ih_o_ar_L1
au_i_gap_ar_L1
au_dwl_tar_const
@#for el in pac_params
@{el}
@#endfor

au_dwl_scale
a_ih_uc_w
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_ih_o_drift    = 0.005;
au_ih_o_ar_L1    = 0.30;
au_i_gap_ar_L1   = 0.90;
au_dwl_tar_const = 0.0;

// IMPOSED target coefficients (coefficient policy), both disclosed:
//  * unit long-run elasticity of desired dwelling capital to the scale variable —
//    production imposes exactly this through a_ih_y == 1 - rho_ih_aux;
//  * the housing user-cost weight. Production loads a_ih_uc*uc_h_gap where uc_h_gap
//    is a FRACTION and a_ih_uc = -0.4966. AU_I_GAP reaches this equation in PERCENT
//    PER QUARTER, so the /100 bridge is carried here and is visible in exactly one
//    place: -0.4966/100.
au_dwl_scale = 1.0;
a_ih_uc_w    = -0.004966;

// The companion. TREND ENTRY: the O-target's GROWTH is the member and the component
// is kind dd (hVectors.m:60-64). AU_YER is NOT a member — an O-target and its single
// trending driver are the same series up to an affine map, which is what made `sur`
// singular on the mining block (§1.-72).
//
// AU_I_GAP is the agents' PERCEIVED rate law, an AR(1) exactly as in the consumption
// block, and it is deliberately NOT cherrypicked: the realized law is the policy
// block's AR(2) and the belief/realized wedge is structural, not an oversight
// (§1.-72, and see pval_block.m).
var_model(model_name = esat_ih, eqtags = ['AU_IH_O', 'AU_I_GAP']);

pac_model(auxiliary_model_name = esat_ih, discount = au_beta_discount_ih, model_name = pac_ih);

pac_target_info(pac_ih);
  target AU_IH_TARGET;
  auxname_target_nonstationary AU_IH_TARGET_ns;

  component AU_IH_O;
    auxname pe_ih_o;
    kind dd;
    growth diff(AU_IH_O(-1));

  component AU_I_GAP;
    auxname pe_ih_igap;
    kind ll;

end;

model;

  // Perceived law of the trending desired-dwelling-capital scale: AR(1) in growth,
  // so the companion member is the growth state and kind dd is the taxonomy-
  // consistent pairing.
  [name='AU_IH_O']
  diff(AU_IH_O) = au_ih_o_drift + au_ih_o_ar_L1*diff(AU_IH_O(-1)) + res_AU_IH_O;

  // Perceived law of the real rate gap (the housing user cost's driver).
  [name='AU_I_GAP']
  AU_I_GAP = au_i_gap_ar_L1*AU_I_GAP(-1) + res_AU_I_GAP;

  // The COMPOSITE target: trending desired scale plus the housing user-cost gap.
  // Components only (the target equation admits nothing else).
  [name='AU_IH_TARGET']
  AU_IH_TARGET = AU_IH_O + a_ih_uc_w*AU_I_GAP;

  // The PAC host. The b3_ih-analogue short-run demand leg is kept and ESTIMATED:
  // production carries b3_ih*(yhat_au - yhat_au(-1)) = 0.2179 on the change in the
  // output gap; the twin's object is GDP GROWTH, a different object (no potential),
  // disclosed. Production's c_eg*dln_ph and kappa_ih_pop*dln_pop_bar legs need a
  // house-price index and a population trend and are NOT ported.
  [name='AU_DWL_PAC']
  diff(log(AU_IH)) = au_ecm_pac_ih*(pac_target_nonstationary(pac_ih) - log(AU_IH(-1)))
  + au_ih_pac_L1*diff(log(AU_IH(-1)))
  + pac_expectation(pac_ih)
  + au_ih_dy*diff(log(AU_COE/AU_YER))
  + res_AU_IH;

  // The O-target's structural equation: desired dwelling capital scales with the
  // observed scale variable at unit elasticity, read at a lag (matching production's
  // ln_Leff_cyc(-1)). Written on the dummy and renamed at cherrypick time.
  [name='AU_DWL_TARGET', rename='AU_IH_tmp->AU_IH_O']
  AU_IH_tmp = au_dwl_tar_const + au_dwl_scale*log(AU_YER(-1)) + res_AU_IH_O;

end;

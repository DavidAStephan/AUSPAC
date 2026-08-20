// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin exports (register §1.-74 Phase C).
//
// THE DATA WAS NEVER MISSING. The Step-4 prompt listed trade as
// "exports/imports/ln_wdr — not located — [assumed-absent] — find it first". Found:
// ABS 5206 chain-volume exports (A2304114F) and imports (A2304115J) are already on
// data/model_data_quarterly.csv with 267 observations to 2026Q1, and world demand is
// the certified `data/wdr_observable_q.csv` observable built for the P3 cross-model
// work (142 quarters, 1991Q1-2026Q1). The [assumed-absent] mark did its job — it was
// checked rather than trusted.
//
// AND THE PHASE-5 BLOCKER DOES NOT ARISE HERE. `project_levels_phase5_trade` paused
// the ll-model trade migration because a trending `ln_wdr` drove the target to I(2).
// In dd form there is nothing to route around: world demand enters the O-target as an
// I(1) LOG LEVEL, exactly as observed GDP does for investment, and the host takes the
// first difference. The native answer the scoping doc proposed (a trend_component_model
// on the wdr trend) is not needed at this level of the block.
//
// THE PER-BLOCK PRECONDITION (§1.-72/§1.-73). Production's export target is
//   ln_x_eq = (1-w_x_res-w_x_ag)*beta_x*ln_wdr + w_x_res*ln_QN_m + w_x_ag*ln_Q_ag
//           + gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100)          (au_pac.mod:2960)
// with beta_x = 1, gamma_x = 0.3928 LIVE, w_x_res = 0.5158, w_x_ag = 0.1.
// The competitiveness leg is live and CONSTRUCTIBLE in the twin — the exchange rate
// arrived in Phase A — so this is a Design II composite: kind-dd world demand plus a
// kind-ll competitiveness gap. First time in this migration that a live loading has
// been constructible because an EARLIER PHASE supplied the state; every previous one
// was either already on the bridge or a named debt.
//
// WHAT IS SUBSTITUTED, DISCLOSED. Production splits exports into resource, agriculture
// and other legs, and the first two scale on their own CAPACITY (ln_QN_m, ln_Q_ag)
// rather than on world demand — together 61.6% of the weight. The twin has one
// aggregate export series and no sectoral capacity, so ALL of it scales on world
// demand at production's beta_x = 1. That overstates the world-demand elasticity of
// Australian exports and understates their supply-side determination; it closes when
// the mining and agriculture output blocks migrate. Production's competitiveness term
// is a foreign-price-in-AUD versus domestic-VA-price ratio; the twin uses its nominal
// TWI gap, which is the same economic object one deflator short.

@#define pac_params = ["au_beta_discount_x", "au_ecm_pac_x", "au_x_pac_L1", "au_x_us"]
@#define pac_vals   = [0.98, 0.30, 0.10, 0.02]

eparams_x = struct();
@#for i in 2:length(pac_params)
eparams_x.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_X
AU_X_O
AU_X_tmp
AU_X_TARGET
AU_S_GAP
;

varexo
AU_WDR_L
AU_YHAT_US
res_AU_X
res_AU_X_O
res_AU_S_GAP
;

parameters
au_x_o_drift
au_x_o_ar_L1
au_s_gap_ar_L1
au_exp_tar_const
@#for el in pac_params
@{el}
@#endfor

au_x_wdr
gamma_x_w
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_x_o_drift     = 0.008;
au_x_o_ar_L1     = 0.30;
au_s_gap_ar_L1   = 0.90;
au_exp_tar_const = 0.0;

// IMPOSED target coefficients (coefficient policy), both disclosed:
//  * unit elasticity of desired exports to world demand — production's beta_x = 1;
//  * the competitiveness weight. Production loads gamma_x on a FRACTION, so the
//    percent -> fraction bridge is carried here and nowhere else: 0.3928/100. SIGN:
//    AU_S_GAP is NEGATIVE for an appreciation, so a POSITIVE weight means a
//    depreciation raises desired exports, which is production's sign too.
au_x_wdr  = 1.0;
gamma_x_w = 0.003928;

var_model(model_name = esat_x, eqtags = ['AU_X_O', 'AU_S_GAP']);

pac_model(auxiliary_model_name = esat_x, discount = au_beta_discount_x, model_name = pac_x);

pac_target_info(pac_x);
  target AU_X_TARGET;
  auxname_target_nonstationary AU_X_TARGET_ns;

  component AU_X_O;
    auxname pe_x_o;
    kind dd;
    growth diff(AU_X_O(-1));

  component AU_S_GAP;
    auxname pe_x_s;
    kind ll;

end;

model;

  [name='AU_X_O']
  diff(AU_X_O) = au_x_o_drift + au_x_o_ar_L1*diff(AU_X_O(-1)) + res_AU_X_O;

  // The agents' PERCEIVED exchange-rate law. NOT cherrypicked — the realized law is
  // the financial block's, and the belief/realized wedge is structural (§1.-72).
  [name='AU_S_GAP']
  AU_S_GAP = au_s_gap_ar_L1*AU_S_GAP(-1) + res_AU_S_GAP;

  [name='AU_X_TARGET']
  AU_X_TARGET = AU_X_O + gamma_x_w*AU_S_GAP;

  // The host error-corrects to the FULL composite target (§1.-74). The US-demand leg
  // is production's b2_x = 0.022 analogue and is ESTIMATED — the manual panel carries
  // us_ygap, so unlike most of production's foreign block this one IS constructible.
  [name='AU_EXP_PAC']
  diff(log(AU_X)) = au_ecm_pac_x*(AU_X_TARGET(-1) - log(AU_X(-1)))
  + au_x_pac_L1*diff(log(AU_X(-1)))
  + pac_expectation(pac_x)
  + au_x_us*AU_YHAT_US
  + res_AU_X;

  [name='AU_EXP_TARGET', rename='AU_X_tmp->AU_X_O']
  AU_X_tmp = au_exp_tar_const + au_x_wdr*AU_WDR_L(-1) + res_AU_X_O;

end;

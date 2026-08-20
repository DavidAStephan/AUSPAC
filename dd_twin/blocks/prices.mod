// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin prices (register §1.-73 Step 4, fourth block) — production's pQ_nm, and
// the twin's FIRST THREE-COMPONENT composite target.
//
// THE PER-BLOCK PRECONDITION (§1.-72 ruling). Read off the COMPILED model,
//   piQ_hat = rho_pQ_aux*piQ_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_pQ_y
//           + i_gap(-1)*a_pQ_i + pi_au_gap(-1)*a_pQ_pi + u_gap(-1)*a_pQ_u
//           + pi_w_gap(-1)*a_pQ_w + tau_GST_gap(-1)*a_pQ_GST + eps_var_pQ
// with (model_facts.py, 2026-08-20)
//   a_pQ_w = 0.4367   <- LIVE and DOMINANT     a_pQ_i  = -0.021  <- LIVE
//   a_pQ_u = -0.021   a_pQ_pi = 0.007          a_pQ_y  = 0.043   a_pQ_GST = 0.05
// EVERY loading is live. This is the strongest Design II reading of the four Step-4
// blocks, and unlike consumption's it is dominated by a COST leg rather than a rate
// leg — so the composite declares the wage-inflation gap FIRST and the rate gap
// second, in that order of economic weight.
//
// TWO kind-ll COMPONENTS, which is new. Consumption, dwellings and business
// investment each carry one. Nothing in the API restricted the count, and the
// question of whether a multi-gap composite mints per-component h-vectors correctly
// had not been tested in this repo before this block — it is a Design II scaling
// test as much as a price block.
//
// THE TREND, and the one genuine theory restriction imposed here. Production's price
// target has NO trend driver at all: piQ_hat is a PERCENT-CLASS target for the
// DE-TRENDED VA price level (au_pac.mod:1875), so its trend lives elsewhere in the
// ll model. In dd form the trend must be carried explicitly, and the family answer
// is the standard one: the desired price level is a markup over NOMINAL UNIT LABOUR
// COST, homogeneous of degree one in the long run. So
//   AU_PQ_O = markup + 1.0*(log(AU_COE(-1)) - log(AU_YER(-1)))
// with the unit elasticity IMPOSED (long-run homogeneity is a theory target, not an
// estimate) and the markup ESTIMATED. Production's own short-run cost legs
// gamma_ulc_nm*(dln_ulc - pibar_au) and gamma_uck_nm*dln_uc_k are the analogue of
// the estimated au_pq_ulc_sr leg in the host below.
//
// OBJECT MISMATCH, DISCLOSED AND MATERIAL. Production's pQ_nm is the NON-MINING
// MARKET VA DEFLATOR. The manual panel carries no VA deflator, so the twin's price
// host is the CPI. They are different objects — the CPI includes imported goods,
// indirect taxes and housing costs, and excludes mining VA prices — so the twin's
// price block is compared against production's CONSUMER price line pi_au, with piQ
// printed beside it as a comparator only. This is a data gap, not a design choice.
//
// WHAT IS DELIBERATELY *NOT* WIRED, and why it is worth writing down. With a price
// level now endogenous, the bridge's real labour income AU_HH_DIR = au_coe/au_cpi
// could be made an identity AU_COE/AU_PQ and consumption would inherit a real-income
// channel from prices. It is NOT wired, deliberately: the twin has no wage block, so
// nominal COE would stay fixed while prices moved, and a monetary tightening would
// then RAISE real income and consumption — reversing the sign of the one parity leg
// that currently passes. A one-sided real-income channel is worse than an absent
// one. This closes when wages migrate; until then AU_HH_DIR stays exogenous. Marked
// [inferred] — the sign argument is arithmetic, the magnitude has not been measured.

@#define pac_params = ["au_beta_discount_pq", "au_ecm_pac_pq", "au_pq_pac_L1", "au_pq_ulc_sr"]
@#define pac_vals   = [0.98, 0.10, 0.30, 0.10]

eparams_p = struct();
@#for i in 2:length(pac_params)
eparams_p.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_PQ
AU_PQ_O
AU_PQ_tmp
AU_PQ_TARGET
AU_PIW_GAP
AU_I_GAP
;

varexo
AU_YER
AU_COE
res_AU_PQ
res_AU_PQ_O
res_AU_PIW_GAP
res_AU_I_GAP
;

parameters
au_pq_o_drift
au_pq_o_ar_L1
au_piw_ar_L1
au_i_gap_ar_L1
au_price_tar_const
@#for el in pac_params
@{el}
@#endfor

au_pq_ulc
a_pQ_w_w
a_pQ_i_w
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_pq_o_drift      = 0.005;
au_pq_o_ar_L1      = 0.30;
au_piw_ar_L1       = 0.30;
au_i_gap_ar_L1     = 0.90;
au_price_tar_const = 0.0;

// IMPOSED target coefficients (coefficient policy), all three disclosed:
//  * long-run homogeneity of the desired price level in nominal unit labour cost;
//  * the wage-inflation weight. Production loads a_pQ_w*pi_w_gap where piQ_hat is
//    PERCENT-CLASS and pi_w_gap is percent/q, so 0.4367 is percent-of-price-level
//    per percent/q. The twin's target is a LOG level (fraction class), so the
//    percent -> fraction bridge is carried here and nowhere else: 0.4367/100;
//  * the rate-gap weight, same bridge: -0.021/100.
au_pq_ulc = 1.0;
a_pQ_w_w  =  0.004367;
a_pQ_i_w  = -0.000210;

// The companion. TREND ENTRY: the O-target's GROWTH is the member and the component
// is kind dd. Neither AU_COE nor AU_YER is a member — the O-target is an exact
// affine map of their log ratio, and an O-target plus its own driver as members is
// the singular-`sur` trap (§1.-72).
var_model(model_name = esat_pq, eqtags = ['AU_PQ_O', 'AU_PIW_GAP', 'AU_I_GAP']);

pac_model(auxiliary_model_name = esat_pq, discount = au_beta_discount_pq, model_name = pac_pq);

pac_target_info(pac_pq);
  target AU_PQ_TARGET;
  auxname_target_nonstationary AU_PQ_TARGET_ns;

  component AU_PQ_O;
    auxname pe_pq_o;
    kind dd;
    growth diff(AU_PQ_O(-1));

  component AU_PIW_GAP;
    auxname pe_pq_piw;
    kind ll;

  component AU_I_GAP;
    auxname pe_pq_igap;
    kind ll;

end;

model;

  // Perceived law of the trending desired price level: AR(1) in growth.
  [name='AU_PQ_O']
  diff(AU_PQ_O) = au_pq_o_drift + au_pq_o_ar_L1*diff(AU_PQ_O(-1)) + res_AU_PQ_O;

  // Perceived law of the wage-inflation gap — the dominant cost leg.
  [name='AU_PIW_GAP']
  AU_PIW_GAP = au_piw_ar_L1*AU_PIW_GAP(-1) + res_AU_PIW_GAP;

  // Perceived law of the real rate gap.
  [name='AU_I_GAP']
  AU_I_GAP = au_i_gap_ar_L1*AU_I_GAP(-1) + res_AU_I_GAP;

  // The COMPOSITE target: trending desired price level, the wage-inflation gap and
  // the rate gap. Components only.
  [name='AU_PQ_TARGET']
  AU_PQ_TARGET = AU_PQ_O + a_pQ_w_w*AU_PIW_GAP + a_pQ_i_w*AU_I_GAP;

  // The PAC host. The short-run unit-labour-cost leg is production's gamma_ulc_nm
  // analogue and is ESTIMATED.
  //
  // ⚠ WRITTEN AS ONE log OF A RATIO, NEVER AS A DIFFERENCE OF TWO LOGS, and that is
  // not a style preference — it is the workaround for a preprocessor CRASH measured
  // here on 2026-08-20 and reproduced minimally in
  // probes/pac_host_two_difflog.mod. In a PAC host equation, a regressor that
  // combines TWO diff(log(.)) terms with + or - aborts dynare-preprocessor with
  //   .../c++/15/optional:1179: ... optional<int>::operator*() ...
  //   Assertion 'this->_M_is_engaged()' failed.
  // i.e. an unguarded std::optional dereference — a hard abort, not a diagnostic.
  // This IS the historical Path-B `std::optional` signature that §1.-69's Phase-0
  // probe recorded as never reproducing; it reproduces on 7.0-arm64/R2026a. The
  // mathematically identical single-unary-op forms diff(log(X/Y)) and log(X(-1)/Y(-1))
  // compile and are used below.
  [name='AU_PRICE_PAC']
  diff(log(AU_PQ)) = au_ecm_pac_pq*(AU_PQ_TARGET(-1) - log(AU_PQ(-1)))
  + au_pq_pac_L1*diff(log(AU_PQ(-1)))
  + pac_expectation(pac_pq)
  + au_pq_ulc_sr*diff(log(AU_COE/AU_YER))
  + res_AU_PQ;

  // The O-target's structural equation: a markup over nominal unit labour cost, at
  // imposed unit elasticity, read at a lag. Written on the dummy and renamed at
  // cherrypick time. Same single-unary-op rule as the host above.
  [name='AU_PRICE_TARGET', rename='AU_PQ_tmp->AU_PQ_O']
  AU_PQ_tmp = au_price_tar_const + au_pq_ulc*log(AU_COE(-1)/AU_YER(-1)) + res_AU_PQ_O;

end;

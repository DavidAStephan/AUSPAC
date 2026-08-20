// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin consumption block — the ESTIMABLE composite-target pilot (register
// §1.-70 Step 1, part 2). Upgraded from the part-1 gap-blind trend_component_model
// target to the DESIGN II shape: a `var_model` companion carrying an I(1) trend
// AND a stationary gap, with `pac_target_info` decomposing the PAC target into a
// kind-dd trend component and a kind-ll gap component.
//
// WHY THIS FILE AND consumption_design2.mod BOTH EXIST. They answer different
// questions and neither substitutes for the other:
//   * consumption_design2.mod runs the composite target on the REAL production
//     23-state belief companion (parameters verbatim). Those gap states are
//     model-internal — the insulated belief VAR — so they are NOT observable and
//     no NLS host estimation or baseline replication is possible against them
//     until the blocks that produce them migrate. It is a MINT unit.
//   * this file runs the composite target on states the twin's data bridge
//     actually carries, so the whole workflow — dyn_ols / sur / pac.estimate.nls /
//     cherrypick / aggregate / inversion / backward simulation — is exercised on
//     a composite target end to end. It is the ESTIMABLE unit.
//
// MEASURED API CONSTRAINT (2026-08-20, this block): the equation defining the
// `target` of a `pac_target_info` block may contain NOTHING but declared
// components. With `transform_unary_ops` a `log(X)` term becomes an AUX_UOP
// auxiliary variable, which is not the component `X`, and the preprocessor
// refuses:  "the model equation defining the 'target' of 'pac_target_info(...)'
// contains a variable (AUX_UOP_15) that is not declared as a 'component'".
// So a composite-target block must carry its trend as a LOG-LEVEL VARIABLE
// (AU_HH_OCOR_L below) rather than taking the log inside the target equation.
// The host and the O-target's own structural equation are unaffected — the
// restriction is on the target equation only.
//
// Coefficient policy: target elasticity on income IMPOSED at 1 and the target's
// gap weight IMPOSED at production's a_c_i (both are target coefficients);
// constants and speeds ESTIMATED; nothing calibrated silently.

@#define pac_params = ["au_beta_discount_consumption", "au_ecm_pac_consumption", "au_hh_cor_pac_L1"]
@#define pac_vals   = [0.98, 0.20, 0.10]

eparams_c = struct();
@#for i in 2:length(pac_params)
eparams_c.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_HH_OCOR_L
AU_HH_COR
AU_HH_COR_tmp
AU_HH_TARGET
AU_I_GAP
;

varexo
AU_HH_DIR
res_AU_HH_OCOR
res_AU_HH_COR
res_AU_I_GAP
;

parameters
au_hh_ocor_drift
au_hh_ocor_ar_L1
au_i_gap_ar_L1
au_consumption_tar_const
@#for el in pac_params
@{el}
@#endfor

au_hh_dir
a_c_i
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_hh_ocor_drift = 0.005;
au_hh_ocor_ar_L1 = 0.30;
au_i_gap_ar_L1   = 0.90;
au_consumption_tar_const = 0.0;
au_hh_dir = 1;

// IMPOSED, verbatim from dynare/aux/aux_consumption.mod (A2 STAGE 2): the weight
// the production belief target c_hat puts on the policy-rate gap. Units: a_c_i is
// per PERCENT-PER-QUARTER of rate gap and delivers a log-deviation of the target,
// so it is itself the /100-class bridge between the two unit classes — which is
// why AU_I_GAP must reach this equation in percent/quarter (see build_dbase.m).
a_c_i = -0.011455847255369929;

// The companion. TREND ENTRY: the O-target's GROWTH is the companion member and
// the component is declared kind dd — the pairing pac-tools/hVectors.m:60-64
// prescribes ("dd = the target appears in FIRST DIFFERENCE as a dependent
// variable in the auxiliary model"). Putting the trend in the companion in LEVELS
// and still calling it dd is the wrong cell of that table and was measured here:
// it mints an h that multiplies a log-LEVEL (~11.5) inside an equation whose LHS
// is a quarterly growth rate (~0.005), and the host NLS degenerates
// (au_hh_cor_pac_L1 = 1.0406, R^2 = -1.10). See dd_twin/probes/ variants C and D.
var_model(model_name = esat_consumption, eqtags = ['AU_HH_OCOR_L', 'AU_I_GAP']);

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

end;

model;

  // I(1) permanent-income trend in logs, written so the COMPANION MEMBER is its
  // growth: an AR(1) in the growth rate, i.e. the trend is I(1) with forecastable
  // momentum. (A driftless random walk is the degenerate case of this — E[dtrend]
  // is then 0, the dd h vector is identically zero, and the whole trend content
  // moves into the growth-neutrality term. Measured; see probes/ variant B.)
  [name='AU_HH_OCOR_L']
  diff(AU_HH_OCOR_L) = au_hh_ocor_drift + au_hh_ocor_ar_L1*diff(AU_HH_OCOR_L(-1)) + res_AU_HH_OCOR;

  // Stationary policy-rate gap — production's var_i_gap reduced to the states the
  // twin observes (its inflation and unemployment legs arrive with those blocks).
  [name='AU_I_GAP']
  AU_I_GAP = au_i_gap_ar_L1*AU_I_GAP(-1) + res_AU_I_GAP;

  // The COMPOSITE target: trend level + gap. This is the object the host
  // error-corrects onto and forms expectations of. Components ONLY (see the
  // measured API constraint at the top of this file).
  [name='AU_HH_TARGET']
  AU_HH_TARGET = AU_HH_OCOR_L + a_c_i*AU_I_GAP;

  // ⚠ THE HOST ERROR-CORRECTS TO THE *FULL* COMPOSITE TARGET, and the convention
  // recorded at §1.-71 — "the host EC term must be pac_target_nonstationary(...)" —
  // is WRONG on this point. Measured at §1.-74:
  //   ec*(AU_HH_TARGET(-1) - log(y(-1)))                   compiles      <- shipped
  //   ec*(pac_target_nonstationary(...) - log(y(-1)))      compiles      <- what §1.-71 recorded
  //   ec*(pac_target_nonstationary(...) + w*gap(-1) - ...) "Error finding EC part"
  //   ... + ec*w*gap(-1)          (as a separate term)     "Unsupported expression"
  // It matters economically, not stylistically. `pac_target_nonstationary` resolves
  // to the O-target ALONE, so under the §1.-71 form the host error-corrects to the
  // TREND and the kind-ll components reach it through the forward expectation and
  // NOWHERE ELSE. Production error-corrects to the full target, gap content included
  // (`b0_c*(c_hat(-1) - ln_C(-1))`, and c_hat carries a_c_i*i_gap). Design II already
  // reproduced production's FORWARD channel bit for bit (pilot gate WALL 5); this is
  // what restores its ERROR-CORRECTION channel, and it needs no reconstruction — the
  // composite target is already a model variable, so the host simply reads it.
  //
  // The PAC host. The composite-target form requires the error-correction term to
  // be pac_target_nonstationary(...), which resolves to AU_HH_OCOR_L — the same
  // EC term the part-1 pilot carried, now in explicit log-variable form.
  [name='AU_CONSUMPTION_PAC']
  diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1) - log(AU_HH_COR(-1)))
  + au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))
  + pac_expectation(pac_consumption)
  + res_AU_HH_COR;

  // The O-target's structural equation (income elasticity imposed at 1). Written
  // on the dummy AU_HH_COR_tmp and renamed at cherrypick time — the Zimic idiom
  // that lets the agents' perceived law and the structural target coexist. Both
  // sides are LOGS here, so AU_HH_COR_tmp carries log(AU_HH_COR) in the database
  // and the fitted value needs no exp() transform.
  [name='AU_HH_OCOR_TARGET', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
  AU_HH_COR_tmp = au_consumption_tar_const
  + au_hh_dir * log(AU_HH_DIR)
  + res_AU_HH_OCOR;

end;

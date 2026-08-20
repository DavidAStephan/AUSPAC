// --+ options: stochastic,json=compute +--
// dd-twin policy block — the REALIZED policy-rate process (register §1.-70 Step 2).
//
// MINIMAL BY DESIGN. Step 2 needs a monetary experiment, not a monetary block: the
// twin has no output gap, no inflation and no unemployment yet, so there is nothing
// for a Taylor rule to respond to. This block therefore supplies a reduced-form
// AR(1) law for the real cash-rate gap so that a 100bp innovation PROPAGATES with
// an estimated persistence instead of being a one-quarter blip. It is a DISCLOSED
// PLACEHOLDER and it is replaced — not extended — when the nominal block migrates
// (production's live rule is a Taylor rule on the unemployment gap, register B1).
//
// PARITY CONSEQUENCE, stated up front so the miss is not mistaken for a defect:
// production's monetary IRF has the policy rule REACTING to the downturn it causes,
// which damps the response. The twin's rate path is a pure exogenous AR. That is a
// missing-block difference, not a form-change difference.
//
// WHY THIS IS A SEPARATE EQUATION FROM THE COMPANION'S. consumption.mod's var_model
// declares its OWN law for AU_I_GAP — the agents' PERCEIVED law, which is what the
// PAC expectation is minted from. This file declares the REALIZED law that the
// simulation model actually runs. Production makes the same split (belief a1_i vs
// the live rule) and it is exactly the insulation property: the var_model
// declaration is a separate declared block, not the realized live dynamics. Both
// are estimated on the same data with the same form here, so they coincide
// numerically in the pilot; they are distinct parameters and need not.

// SHAPE: the AR(2) pair, mirroring production's var_i_gap / var_i_gap_lag (Fix-C —
// AU_I_GAP_LAG carries AU_I_GAP(-2), giving a damped oscillation rather than a pure
// geometric decay). Two reasons, one structural and one mechanical:
//   * production's policy-rate state IS an AR(2) pair, so this is the faithful port;
//   * MEASURED 2026-08-20: `dyn_ols` CANNOT READ A SINGLE-EQUATION MODEL. get_ast.m
//     does `ast = tmp.abstract_syntax_tree` from the JSON and `loadjson_` collapses a
//     one-element array to a struct, so getEquationsByTags rejects it with "the first
//     argument must be a cell array of structs". Any twin block that would otherwise
//     hold exactly one estimated equation needs a second one — a real one.
var AU_I_GAP AU_I_GAP_LAG;

varexo res_AU_I_GAP;

parameters au_i_gap_rule_L1 au_i_gap_rule_L2;

au_i_gap_rule_L1 = 0.90;
au_i_gap_rule_L2 = 0.00;

model;

  [name='AU_I_GAP_RULE']
  AU_I_GAP = au_i_gap_rule_L1*AU_I_GAP(-1) + au_i_gap_rule_L2*AU_I_GAP_LAG(-1) + res_AU_I_GAP;

  [name='AU_I_GAP_LAG']
  AU_I_GAP_LAG = AU_I_GAP(-1);

end;

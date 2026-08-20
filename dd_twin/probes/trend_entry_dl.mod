// --+ options: stochastic,json=compute +--
// trend-entry probe, VARIANT D — the I(1) trend as a LEVEL var_model member,
// declared kind **dl** rather than dd. pac-tools/hVectors.m:60-64 gives the
// FRB/US taxonomy the h formulas implement:
//   ll  the target is stationary (level-level)
//   dd  the target appears in FIRST DIFFERENCE as a dependent variable in the
//       auxiliary model
//   dl  the target appears in LEVEL as a dependent variable in the auxiliary model
// Variant C put the trend in the companion in LEVELS and declared it dd, which is
// the wrong cell of that table; this variant is the same companion with the kind
// the taxonomy actually prescribes. Identical to target_info_probe.mod otherwise.
// (AUSPAC already carries one kind='dl' PAC — mining, register §1.-46, where the
// ruling is that 'dl' can NEVER be inferred and must be read off the block.)
var c_lev c_tar c_star y_gap;

varexo eps_c eps_cstar eps_ygap;

parameters b0_p b1_p beta_p rho_y lam_gap;

b0_p = 0.2; b1_p = 0.1; beta_p = 0.98; rho_y = 0.8; lam_gap = 0.5;

var_model(model_name=esat_probe, eqtags=['eq_cstar','eq_ygap']);

pac_model(auxiliary_model_name=esat_probe, discount=beta_p, model_name=pac_probe);

pac_target_info(pac_probe);
  target c_tar;
  auxname_target_nonstationary c_tar_ns;

  component c_star;
    auxname pe_cstar;
    kind dl;
    growth diff(c_star(-1));

  component y_gap;
    auxname pe_ygap;
    kind ll;

end;

model;

  [name='eq_cstar']
  c_star = c_star(-1) + eps_cstar;

  [name='eq_ygap']
  y_gap = rho_y*y_gap(-1) + eps_ygap;

  [name='eq_ctar']
  c_tar = c_star + lam_gap*y_gap;

  [name='zpac']
  diff(c_lev) = b0_p*(pac_target_nonstationary(pac_probe) - c_lev(-1))
              + b1_p*diff(c_lev(-1))
              + pac_expectation(pac_probe)
              + eps_c;

end;

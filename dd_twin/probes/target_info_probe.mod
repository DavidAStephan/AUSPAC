// --+ options: stochastic,transform_unary_ops,json=compute +--
// pac_target_info feasibility probe (register §1.-69 §5, Design II informer).
// FIRST compile of a composite PAC target in this repo: target = I(1) trend
// component (kind dd, with growth) + stationary gap component (kind ll) over a
// var_model companion carrying both. This is the structural shape the twin's
// belief layer needs to keep gap-loaded expectations in dd form.

var c_lev c_tar c_star y_gap;

varexo eps_c eps_cstar eps_ygap;

parameters b0_p b1_p beta_p rho_dc rho_y lam_gap;

b0_p = 0.2; b1_p = 0.1; beta_p = 0.98; rho_dc = 0.3; rho_y = 0.8; lam_gap = 0.5;

var_model(model_name=esat_probe, eqtags=['eq_cstar','eq_ygap']);

pac_model(auxiliary_model_name=esat_probe, discount=beta_p, model_name=pac_probe);

pac_target_info(pac_probe);
  target c_tar;
  auxname_target_nonstationary c_tar_ns;

  component c_star;
    auxname pe_cstar;
    kind dd;
    growth diff(c_star(-1));

  component y_gap;
    auxname pe_ygap;
    kind ll;

end;

model;

  [name='eq_cstar']
  diff(c_star) = rho_dc*diff(c_star(-1)) + eps_cstar;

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

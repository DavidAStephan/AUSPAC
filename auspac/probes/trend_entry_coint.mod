// --+ options: stochastic,json=compute +--
// trend-entry probe, VARIANT B — the {c_star, c_bel} COINTEGRATED PAIR inside a
// var_model composite-target companion (scoping doc §5, open issue (iii)).
// The pair idiom is what aux_consumption_dd.mod uses, but there it lives in a
// trend_component_model; Design II requires a var_model auxiliary, and this probe
// asks whether the pair survives the move. Identical to target_info_probe.mod
// except for the trend block.
var c_lev c_tar c_star c_bel y_gap;

varexo eps_c eps_cstar eps_cbel eps_ygap;

parameters b0_p b1_p beta_p rho_y lam_gap a_bel;

b0_p = 0.2; b1_p = 0.1; beta_p = 0.98; rho_y = 0.8; lam_gap = 0.5; a_bel = 1.0;

var_model(model_name=esat_probe, eqtags=['eq_cstar','eq_cbel','eq_ygap']);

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
  diff(c_star) = eps_cstar;

  [name='eq_cbel']
  diff(c_bel) = -a_bel*c_bel(-1) + a_bel*c_star(-1) + eps_cbel;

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

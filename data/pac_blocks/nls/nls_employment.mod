// --+ options: json=compute +--
// nls_employment.mod -- Dynare pac.estimate cast of estimate_pac_employment.m (wp1044 Eq 30, depth 3)
//
// Host: diff(zn) = b0_n*(xn(-1)-zn(-1)) + b1_n..b3_n on diff(zn(-1..-3))
//       + [coef-1 PV(n_hat gap), calibrated exo] + b4_n*dq + 2 COVID dummies + pac_expectation + e_zn
// zn = 100*log(employment), xn = 100*HP-trend of log employment (so xn - zn = hand's (n*-n)).
//
// Deviations from the hand estimator:
//  - PV(gap) over n_hat_S is precomputed at the hand-converged chi (=0.3968) and enters as a
//    calibrated coef-1 exogenous regressor (pac.estimate.iterative_ols does not support the
//    composite pac_target_info target that would put the gap inside the machinery).
//  - The hand omega-terms (omega*Dn_bar(-1) + (1-sum b-omega)*Dn_bar(-1), with Dn_bar =
//    HP-trend of growth) are replaced by Dynare's derived growth-neutrality correction on
//    diff(xn(-1)) (= growth of the HP trend), with the target-growth AR(1) as auxiliary model.

var zn xn;

varexo e_zn e_xn pvgap dq d20q2 d20q3 cst;

parameters b0_n b1_n b2_n b3_n b4_n g2_n g3_n c0_n cpv_n rho_xn cc_xn beta_pac;

b0_n = 0.5034; b1_n = 0.2391; b2_n = 0.0025; b3_n = 0.0234; b4_n = -0.0236;
g2_n = -4.4373; g3_n = 1.8749; c0_n = 0.0052;
cpv_n = 1.0;                     // structural coef 1 on PV(n_hat gap) -- calibrated, not estimated
rho_xn = 0.0; cc_xn = 0.0;       // target-growth AR(1); overwritten from prep_employment.mat before pac.initialize
beta_pac = 0.98;

var_model(model_name=aux_n, eqtags=['eq_xn']);

pac_model(auxiliary_model_name=aux_n, discount=beta_pac, growth=diff(xn(-1)), model_name=pac_n);

model;

[name='eq_xn']
diff(xn) = cc_xn + rho_xn*diff(xn(-1)) + e_xn;

[name='eq_pac_n']
diff(zn) = b0_n*(xn(-1) - zn(-1)) + b1_n*diff(zn(-1)) + b2_n*diff(zn(-2)) + b3_n*diff(zn(-3))
         + cpv_n*pvgap + b4_n*dq + g2_n*d20q2 + g3_n*d20q3 + c0_n*cst
         + pac_expectation(pac_n) + e_zn;

end;

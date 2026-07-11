// --+ options: json=compute +--
// nls_consumption.mod -- Dynare pac.estimate cast of estimate_pac_consumption.m (wp1044 Eq 35)
//
// Host: diff(zc) = b0_c*(xc(-1)-zc(-1)) + b1_c*diff(zc(-1)) + [coef-1 PV^2(yH-ybar), calibrated exo]
//       + a1_c*PV(r_LH gap) + bpac_c*ytilde(-1) + b2_c*HtM + b3_c*impact-rate + 4 COVID dummies
//       + pac_expectation + e_zc
// zc = 100*log(ABS HH FCE), xc = c_star (Eq-33 reconstruction on the ABS trend).
//
// Deviations from the hand estimator (unavoidable within pac machinery, see RESULTS_NLS_COMPARISON.md):
//  - PV^2(yH-ybar) and PV(r_LH gap) are precomputed at the hand-converged chi (=0.01) and enter
//    as exogenous data (coef 1 calibrated / a1_c estimated); Dynare cannot form PV^2 objects and
//    pac.estimate.iterative_ols does not support composite (pac_target_info) targets.
//  - Dynare requires a pac_expectation over the ECM target xc (absent as such in the hand spec,
//    where omega_c=0 and trend-growth neutrality is proxied by the free bpac_c*ytilde(-1) leg);
//    the target-growth auxiliary AR(1) is estimated on diff(c_star) and the derived
//    growth-neutrality correction rides on diff(xc(-1)).

var zc xc;

varexo e_zc e_xc pv2yh pvrlh dybar htm imp d20q1 d20q2 d20q3 d20q4 cst;

parameters b0_c b1_c a1_c bpac_c b2_c b3_c g1_c g2_c g3_c g4_c c0_c cpv2_c rho_xc cc_xc beta_pac;

b0_c = 0.2006; b1_c = -0.1197; a1_c = -110.06; bpac_c = 1.0124; b2_c = 0.0037; b3_c = -0.0033;
g1_c = -0.9727; g2_c = -13.1138; g3_c = 1.71; g4_c = 2.5784; c0_c = 0.1558;
cpv2_c = 1.0;                    // structural coef 1 on PV^2(y_H - y_bar) -- calibrated, not estimated.
                                  // AUDIT NOTE (C1, 2026-07-11): this is exactly the +1 PV-coefficient
                                  // restriction Table 3.3 claims was "tested" for this block. Dynare's
                                  // pac.estimate cannot free this coefficient (see file header), so the
                                  // free-coefficient test lives in the hand estimator instead: see
                                  // data/pac_helpers/pv_restriction_test.m, invoked from
                                  // estimate_pac_consumption.m under AUSPAC_PV_DUMP, consolidated in
                                  // data/pac_blocks/results_pv_restriction_test.txt /
                                  // dynare/pv_restriction_test_report.txt. Left pinned at 1.0 here
                                  // regardless of that test's outcome -- unpinning is a separate,
                                  // user-gated decision, not made by this change.
rho_xc = 0.0; cc_xc = 0.0;       // target-growth AR(1); overwritten from prep_consumption.mat before pac.initialize
beta_pac = 0.98;                 // same discount as production au_pac.mod

var_model(model_name=aux_c, eqtags=['eq_xc']);

pac_model(auxiliary_model_name=aux_c, discount=beta_pac, growth=diff(xc(-1)), model_name=pac_c);

model;

[name='eq_xc']
diff(xc) = cc_xc + rho_xc*diff(xc(-1)) + e_xc;

[name='eq_pac_c']
diff(zc) = b0_c*(xc(-1) - zc(-1)) + b1_c*diff(zc(-1))
         + cpv2_c*pv2yh + a1_c*pvrlh + bpac_c*dybar + b2_c*htm + b3_c*imp
         + g1_c*d20q1 + g2_c*d20q2 + g3_c*d20q3 + g4_c*d20q4 + c0_c*cst
         + pac_expectation(pac_c) + e_zc;

end;

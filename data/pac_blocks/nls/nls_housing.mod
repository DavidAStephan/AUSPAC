// --+ options: json=compute +--
// nls_housing.mod -- Dynare pac.estimate cast of estimate_pac_housing_inv.m (wp1044 Eq 37 partial)
//
// Host: diff(zih) = b0_ih*(xih(-1)-zih(-1)) + b1_ih*diff(zih(-1))
//       + [PV(IH gap) - PV(IH trend), calibrated coef 1] + b2_ih*(dy - ytilde) + b3_ih*price_spread
//       + 4 COVID dummies + pac_expectation + e_zih
// zih = 100*log(ABS 5206 dwellings GFCF), xih = 100*HP-trend of log dwellings GFCF.
//
// Deviations from the hand estimator:
//  - PV(IH gap) (coef +1) and PV(IH trend) (coef -1) are precomputed at the hand-converged
//    chi (=0.0578) and enter combined as one calibrated coef-1 exogenous regressor.
//  - The hand derived term (1-b1-omega)*Dlog_IH_bar_t (contemporaneous) is replaced by Dynare's
//    derived growth-neutrality correction on diff(xih) (contemporaneous trend growth).

var zih xih;

varexo e_zih e_xih pvcal dyg spread d20q1 d20q2 d20q3 d21q2 cst;

parameters b0_ih b1_ih b2_ih b3_ih g1_ih g2_ih g3_ih g4_ih c0_ih cpv_ih rho_xh cc_xh beta_pac;

b0_ih = 0.2974; b1_ih = 0.0609; b2_ih = 0.6066; b3_ih = 16.9043;
g1_ih = -1.7611; g2_ih = -4.3378; g3_ih = -3.3108; g4_ih = -0.1398; c0_ih = -0.0282;
cpv_ih = 1.0;                    // structural coef 1 on [PV(IH gap) - PV(IH trend)] -- calibrated
rho_xh = 0.0; cc_xh = 0.0;       // target-growth AR(1); overwritten from prep_housing.mat before pac.initialize
beta_pac = 0.98;

var_model(model_name=aux_ih, eqtags=['eq_xih']);

pac_model(auxiliary_model_name=aux_ih, discount=beta_pac, growth=diff(xih), model_name=pac_ih);

model;

[name='eq_xih']
diff(xih) = cc_xh + rho_xh*diff(xih(-1)) + e_xih;

[name='eq_pac_ih']
diff(zih) = b0_ih*(xih(-1) - zih(-1)) + b1_ih*diff(zih(-1))
          + cpv_ih*pvcal + b2_ih*dyg + b3_ih*spread
          + g1_ih*d20q1 + g2_ih*d20q2 + g3_ih*d20q3 + g4_ih*d21q2 + c0_ih*cst
          + pac_expectation(pac_ih) + e_zih;

end;

// mint_consumption.mod — OFFLINE MINT of the consumption dd PAC growth-neutrality coef + h-vector.
// This is a THROWAWAY model: it runs the FULL native trend_component_model + pac_model(growth=g_y)
// with a DRIFTLESS RW target (Fix-B), so Dynare MINTS the genuine dd literals:
//   - pac_consumption_pac_growth_neutrality_correction  (finite -> kind=dd, NOT the ll NaN)
//   - h_pac_c_var_oc_star_lag_1 , h_pac_c_var_oc_star_lag_2 , (belief-EC loadings)
// Paste those frozen literals into the live au_pac.mod host (Fix-C accumulator) — the offline-paste idiom.
//
// Recipe (PILOT_FINDINGS.md): the trend TARGET is the desired total-resources level (ln_oc_star);
// the non-target eqtag is the belief error-correction eq (diff-form, SEPARATE additive lagged levels);
// the PAC HOST (carrying pac_expectation) is NOT in eqtags and carries >=1 AR lag.

var oc_star oc_bel ln_c_level pv_yh yhat;
varexo eps_ocstar eps_ocbel eps_c eps_mp eps_y;
parameters g_y b0_c b1_c a_bel beta_pac beta_yh rho_y phi_yh;
g_y=0.0065; b0_c=0.10; b1_c=0.20; a_bel=0.25; beta_pac=0.98;
beta_yh=0.98; rho_y=0.7; phi_yh=0.05;

trend_component_model(model_name = aux_cons, eqtags = ['eq_ocstar','eq_ocbel'], targets = ['eq_ocstar']);
pac_model(auxiliary_model_name = aux_cons, discount = beta_pac, model_name = pac_consumption, growth = g_y);

model;
    [name='eq_ocstar']
    oc_star = oc_star(-1) + eps_ocstar;                          // DRIFTLESS RW (deviation-from-trend target)
    [name='eq_ocbel']
    diff(oc_bel) = -a_bel*oc_bel(-1) + a_bel*oc_star(-1) + eps_ocbel;   // belief EC, separate additive levels
    [name='eq_c']
    diff(ln_c_level) = b0_c*(oc_star(-1)-ln_c_level(-1)) + b1_c*diff(ln_c_level(-1))
                     + pac_expectation(pac_consumption) + eps_c;   // HOST (not in eqtags), >=1 AR lag
    [name='eq_yhat']
    yhat = rho_y*yhat(-1) + phi_yh*diff(ln_c_level) + eps_y;
    [name='eq_pv']
    pv_yh = (1-beta_yh)*yhat + beta_yh*pv_yh(+1) + eps_mp;
end;

pac.initialize('pac_consumption');
pac.update.expectation('pac_consumption');
pac.print('pac_consumption','eq_c');

initval; oc_star=0; oc_bel=0; ln_c_level=0; pv_yh=0; yhat=0; end;
shocks; var eps_ocstar=0.01; var eps_ocbel=0.01; var eps_c=0.01; var eps_mp=1; var eps_y=1; end;
stoch_simul(order=1, irf=0, nograph);

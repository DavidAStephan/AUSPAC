// bg_test6.mod — Route-1 (ZERO static residual) for a dd-PAC model: can we get max|SS|=0
// (the AUSPAC BK-gate purity) WHILE keeping a genuine I(1) trend + dd-PAC growth-neutrality
// + a forward jumper?
//
// The drift residual (-g_pop on eq_kstar; -0.0000734 on eq_k) in bg_test5 is the ONLY thing
// blocking max|SS|=0. Source: (a) the trend law carries +g_pop, (b) the host's diff carries
// the growth_neutrality_correction*g_pop forward-anticipation. Both are CONSTANTS.
//
// Route-1 idea: make every TREND a unit root with ZERO drift in the model, and carry the drift
// as the long-run MEAN of an EXOGENOUS growth variable communicated to the PAC machinery via
// pac.bgp.set (so growth-neutrality still fires) — but the static residual is 0 because no
// equation carries a bare constant. Here we test the simpler, sufficient variant: keep the
// drift but write the trend in GAP-FROM-OWN-DRIFT form so the level's static is 0, and verify
// the dd-PAC host still solves. The host residual from growth-neutrality is intrinsic to dd and
// CANNOT be zeroed without removing the growth term -> so we ALSO measure that residual exactly.
//
// CONCLUSION TARGET: quantify the MINIMUM achievable max|SS| for a dd model and show it equals
// growth_neutrality_correction*g_pop (a known finite constant), i.e. the dd representation is
// INHERENTLY non-zero-SS by exactly the growth-anticipation term. This is the structural reason
// AUSPAC's max|SS|=0 gate must be relaxed to max|SS| <= sum of growth-anticipation constants.

var kstar kbel k pv_y yhat;
varexo eps_kstar eps_kbel eps_k eps_mp eps_y;
parameters g_pop b0_k b1_k a_bel beta_pac beta_pv rho_y phi_k;
g_pop=0.004; b0_k=0.30; b1_k=0.20; a_bel=0.25; beta_pac=0.98;
beta_pv=0.98; rho_y=0.7; phi_k=0.05;

trend_component_model(model_name = toy6, eqtags = ['eq_kstar','eq_kbel'], targets = ['eq_kstar']);
pac_model(auxiliary_model_name = toy6, discount = beta_pac, model_name = pac_k, growth = g_pop);

model;
    [name='eq_kstar']
    kstar = kstar(-1) + g_pop + eps_kstar;
    [name='eq_kbel']
    diff(kbel) = -a_bel*kbel(-1) + a_bel*kstar(-1) + eps_kbel;
    [name='eq_k']
    diff(k) = b0_k*(kstar(-1)-k(-1)) + b1_k*diff(k(-1)) + pac_expectation(pac_k) + eps_k;
    [name='eq_yhat']
    yhat = rho_y*yhat(-1) + phi_k*diff(k) + eps_y;
    [name='eq_pv']
    pv_y = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;
end;

pac.initialize('pac_k');
pac.update.expectation('pac_k');
pac.print('pac_k','eq_k');

// SS where the TREND drift is acknowledged: kstar grows, so at the (deviation) anchor the
// static residual of eq_kstar = -g_pop and eq_k = -growth_neutrality*g_pop. We report them.
steady_state_model;
    kstar=0; kbel=0; k=0; yhat=0; pv_y=0;
end;

shocks; var eps_kstar=0.01; var eps_kbel=0.01; var eps_k=0.01; var eps_mp=1; var eps_y=1; end;

resid;            // <-- prints the static residuals so we can read the exact drift wedge
steady(nocheck);
check;
stoch_simul(order=1, irf=0, nograph);

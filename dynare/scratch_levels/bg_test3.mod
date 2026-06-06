// bg_test3.mod — SYNTHETIC: the FULL ECB-MC dd machinery (trend_component_model +
// pac_model(growth=) generating growth_neutrality_correction) COEXISTING with a forward
// MCE jumper (the AUSPAC pv_* recursion). The pilot proved the dd PAC host alone; this
// adds the jumper to answer the crux: do the dd PAC host + a BK jumper coexist?

var
    kstar       // I(1) RW-with-drift desired-stock TREND (PAC target / cointegrating level)
    kbel        // belief error-correction var cointegrated with kstar
    k           // PAC host (error-corrects to kstar) — carries pac_expectation
    pv_y        // forward MCE jumper (+1 lead) — the AUSPAC-style PV recursion
    yhat        // a stationary gap the jumper discounts
    ;
varexo eps_kstar eps_kbel eps_k eps_mp eps_y;
parameters g_pop b0_k b1_k a_bel beta_pac beta_pv rho_y phi_k;
g_pop=0.004; b0_k=0.30; b1_k=0.20; a_bel=0.25; beta_pac=0.98;
beta_pv=0.98; rho_y=0.7; phi_k=0.05;

trend_component_model(model_name = toy3, eqtags = ['eq_kstar','eq_kbel'], targets = ['eq_kstar']);
pac_model(auxiliary_model_name = toy3, discount = beta_pac, model_name = pac_k, growth = g_pop);

model;
    [name='eq_kstar']
    kstar = kstar(-1) + g_pop + eps_kstar;

    [name='eq_kbel']
    diff(kbel) = -a_bel*kbel(-1) + a_bel*kstar(-1) + eps_kbel;

    [name='eq_k']
    diff(k) = b0_k*(kstar(-1)-k(-1)) + b1_k*diff(k(-1)) + pac_expectation(pac_k) + eps_k;

    // forward MCE jumper, discounts the host's growth gap (couples jumper <-> dd PAC)
    [name='eq_yhat']
    yhat = rho_y*yhat(-1) + phi_k*diff(k) + eps_y;

    [name='eq_pv']
    pv_y = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;
end;

pac.initialize('pac_k');
pac.update.expectation('pac_k');
pac.print('pac_k','eq_k');

shocks; var eps_kstar=0.01; var eps_kbel=0.01; var eps_k=0.01; var eps_mp=1; var eps_y=1; end;

stoch_simul(order=1, irf=0, nograph);

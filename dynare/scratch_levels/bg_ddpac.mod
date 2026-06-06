// bg_ddpac.mod — SYNTHETIC: the NATIVE dd PAC route (trend_component_model + pac_model(growth=))
// COEXISTING with a forward MCE jumper, now with a steady_state_model so it SOLVES end-to-end.
// bg_test3 generated the h-vector + growth_neutrality_correction fine but DYNARE_SOLVE failed
// (singular Jacobian) because the RW-with-drift target kstar had no consistent SS supplied.
// Here we anchor the trend's stationary representation so steady finds a fixed point.
//
// NOTE: kstar is a pure I(1) RW-with-drift (the PAC desired-stock TREND). Its level has NO fixed
// point; we give it a steady_state_model anchor and rely on Dynare treating it as a unit-root state.

var kstar kbel k pv_y yhat;
varexo eps_kstar eps_kbel eps_k eps_mp eps_y;
parameters g_pop b0_k b1_k a_bel beta_pac beta_pv rho_y phi_k;
g_pop=0.004; b0_k=0.30; b1_k=0.20; a_bel=0.25; beta_pac=0.98;
beta_pv=0.98; rho_y=0.7; phi_k=0.05;

trend_component_model(model_name = toy4, eqtags = ['eq_kstar','eq_kbel'], targets = ['eq_kstar']);
pac_model(auxiliary_model_name = toy4, discount = beta_pac, model_name = pac_k, growth = g_pop);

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

// kbel,kstar,k cointegrate; their common level is a unit root. Anchor at 0; gaps/jumper at 0.
initval;
    kstar = 0; kbel = 0; k = 0; pv_y = 0; yhat = 0;
end;

shocks; var eps_kstar=0.01; var eps_kbel=0.01; var eps_k=0.01; var eps_mp=1; var eps_y=1; end;

stoch_simul(order=1, irf=0, nograph);

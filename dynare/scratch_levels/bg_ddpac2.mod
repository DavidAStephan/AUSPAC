// bg_ddpac2.mod — the FIX: native dd PAC machinery that ALSO solves steady/check/stoch_simul.
// The obstacle (bg_ddpac/bg_test3): a RW-with-drift PAC target kstar=kstar(-1)+g_pop has a
// NON-ZERO static residual -> no fixed point -> singular Jacobian.
// FIX: make the trend target a DRIFTLESS random walk in DEVIATION-from-trend (kstar=kstar(-1)+eta),
// so steady finds kstar=const. The growth-neutrality forward-anticipation drift is supplied
// SEPARATELY by the growth_neutrality_correction*g_pop term (g_pop a parameter, not a level law).
// This is the deviation-anchored dd: the dd PAC h-vector + GN term generate AND the model solves,
// AND a forward MCE jumper coexists.

var kstar kbel k pv_y yhat;
varexo eps_kstar eps_kbel eps_k eps_mp eps_y;
parameters g_pop b0_k b1_k a_bel beta_pac beta_pv rho_y phi_k;
g_pop=0.004; b0_k=0.30; b1_k=0.20; a_bel=0.25; beta_pac=0.98;
beta_pv=0.98; rho_y=0.7; phi_k=0.05;

trend_component_model(model_name = toy5, eqtags = ['eq_kstar','eq_kbel'], targets = ['eq_kstar']);
pac_model(auxiliary_model_name = toy5, discount = beta_pac, model_name = pac_k, growth = g_pop);

model;
    [name='eq_kstar']
    kstar = kstar(-1) + eps_kstar;                  // DRIFTLESS RW (deviation-from-trend target)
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

initval; kstar=0; kbel=0; k=0; pv_y=0; yhat=0; end;

shocks; var eps_kstar=0.01; var eps_kbel=0.01; var eps_k=0.01; var eps_mp=1; var eps_y=1; end;

stoch_simul(order=1, irf=0, nograph);

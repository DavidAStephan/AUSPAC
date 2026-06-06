// bg_test7 — THE production-shaped dd-PAC: growth = a STATIONARY VARIABLE (0 at SS), the
// AUSPAC idiom. Goal: keep the generated growth_neutrality_correction (dd) AND get max|SS|=0
// AND coexist with a forward jumper. The trend stays a genuine I(1) but its increment is the
// stationary growth variable (=0 at SS), so the static residual is 0 (Route-1), matching the
// live AUSPAC accumulator pattern (ln_QN = ln_QN(-1) + dln_y_star, dln_y_star a gap).

var kstar kbel k pv_y yhat
    g_k         // STATIONARY trend-growth variable, 0 at SS (the AUSPAC dln_*_bar analogue)
    ;
varexo eps_kstar eps_kbel eps_k eps_mp eps_y eps_g;
parameters b0_k b1_k a_bel beta_pac beta_pv rho_y phi_k rho_g;
b0_k=0.30; b1_k=0.20; a_bel=0.25; beta_pac=0.98;
beta_pv=0.98; rho_y=0.7; phi_k=0.05; rho_g=0.85;

trend_component_model(model_name = toy7, eqtags = ['eq_kstar','eq_kbel'], targets = ['eq_kstar']);
// growth = g_k : a stationary endogenous variable (mean 0). Dynare still infers dd from the
// trend_component_model and generates growth_neutrality_correction * g_k.
pac_model(auxiliary_model_name = toy7, discount = beta_pac, model_name = pac_k, growth = g_k);

model;
    [name='eq_g']
    g_k = rho_g*g_k(-1) + eps_g;             // stationary growth deviation, 0 at SS

    [name='eq_kstar']
    kstar = kstar(-1) + g_k + eps_kstar;     // I(1) trend; increment is the stationary g_k -> static residual 0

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

steady_state_model;
    g_k=0; kstar=0; kbel=0; k=0; yhat=0; pv_y=0;
end;

shocks; var eps_kstar=0.01; var eps_kbel=0.01; var eps_k=0.01; var eps_mp=1; var eps_y=1; var eps_g=0.001; end;

resid;
steady;            // plain steady — should now PASS because all static residuals are 0
check;
stoch_simul(order=1, irf=0, nograph);

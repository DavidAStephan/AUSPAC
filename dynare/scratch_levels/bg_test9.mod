var kstar kbel k pv_y yhat;
varexo eps_kstar eps_kbel eps_k eps_mp eps_y;
parameters g_pop b0_k b1_k a_bel beta_pac beta_pv rho_y phi_k;
g_pop=0.004; b0_k=0.30; b1_k=0.20; a_bel=0.25; beta_pac=0.98;
beta_pv=0.98; rho_y=0.7; phi_k=0.05;
var_model(model_name = toy9, eqtags = ['eq_kstar','eq_kbel']);
pac_model(auxiliary_model_name = toy9, discount = beta_pac, model_name = pac_k, growth = g_pop);
model;
    [name='eq_kstar']
    kstar = kstar(-1) + g_pop + eps_kstar;
    [name='eq_kbel']
    kbel = 0.5*kbel(-1) + 0.4*kstar(-1) - 0.4*kbel(-1) + eps_kbel;
    [name='eq_k']
    diff(k) = b0_k*(kstar(-1)-k(-1)) + b1_k*diff(k(-1)) + pac_expectation(pac_k) + eps_k;
    [name='eq_yhat']
    yhat = rho_y*yhat(-1) + phi_k*diff(k) + eps_y;
    [name='eq_pv']
    pv_y = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;
end;
pac.initialize('pac_k'); pac.update.expectation('pac_k'); pac.print('pac_k','eq_k');
steady_state_model; kstar=0; kbel=0; k=0; yhat=0; pv_y=0; end;
shocks; var eps_kstar=0.01; var eps_kbel=0.01; var eps_k=0.01; var eps_mp=1; var eps_y=1; end;
resid; steady(nocheck); check; stoch_simul(order=1, irf=0, nograph);

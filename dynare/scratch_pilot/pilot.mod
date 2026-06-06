// pilot.mod — SYNTHETIC throwaway: minimal Dynare 7.0 trend_component_model + pac_model(growth=).
// VECM forecasting model = {kstar (I(1) trend / PAC target), kbel (belief EC cointegrated w/ kstar)}.
// The PAC HOST (eq_k, with pac_expectation) is SEPARATE from the trend_component_model eqtags.
// Goal: verify the lrcp growth-neutrality coef generates + h-vector sane (dl-migration §3.1).

var kstar kbel k;
varexo eps_kstar eps_kbel eps_k;
parameters g_pop b0_k b1_k a_bel beta_pac;

g_pop    = 0.004;
b0_k     = 0.30;
b1_k     = 0.20;
a_bel    = 0.25;
beta_pac = 0.98;

trend_component_model(model_name = toy, eqtags = ['eq_kstar','eq_kbel'], targets = ['eq_kstar']);

pac_model(auxiliary_model_name = toy, discount = beta_pac, model_name = pac_k, growth = g_pop);

model;
    [name = 'eq_kstar']
    kstar = kstar(-1) + g_pop + eps_kstar;

    [name = 'eq_kbel']
    diff(kbel) = -a_bel*kbel(-1) + a_bel*kstar(-1) + eps_kbel;

    [name = 'eq_k']
    diff(k) = b0_k*(kstar(-1) - k(-1)) + b1_k*diff(k(-1)) + pac_expectation(pac_k) + eps_k;
end;

pac.initialize('pac_k');
pac.update.expectation('pac_k');
pac.print('pac_k', 'eq_k');

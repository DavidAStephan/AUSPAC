// mint_deflators_live.mod — RE-MINT of the VA-price GN against the LIVE host AR structure.
// Phase-4 re-mint: the prototype mint_deflators.mod used PLACEHOLDER AR coeffs (b0=0.10, b1=0.20);
// the LIVE host (au_pac.mod:3057-3058) has b0_pQ=0.2580, b1_pQ=0.3039. The GN scalar turns on the
// host AR lags + discount, so the prototype's 0.0918 is invalid. This re-mint substitutes the live
// AR coeffs and reads the genuine pac_vaprice_pac_growth_neutrality_correction + its SIGN
// (the demote-to-ll fork: housing's analogous mint came out wrong-signed -0.0054 at b0_ih=0.4956).

var pq_star pq_bel pq_level pi_w_gap u_gap pv_u_gap;
varexo eps_pqstar eps_pqbel eps_pq eps_w eps_u eps_mp;
parameters g_pq b0_pq b1_pq a_bel beta_pac beta_w lambda_w gamma_w kappa_w
           rho_u a_pq_w;
g_pq=0.00625;           // = pi_ss_au (decimal here; GN scalar is independent of g level)
b0_pq=0.2580;           // LIVE VA-price EC speed (au_pac.mod:3057)
b1_pq=0.3039;           // LIVE host AR(1) lag (au_pac.mod:3058)
a_bel=0.25;             // belief EC speed
beta_pac=0.98;          // PAC discount (au_pac.mod:1508)
beta_w=0.98;
lambda_w=0.5; gamma_w=0.2; kappa_w=0.05;
rho_u=0.5; a_pq_w=0.0535;   // live h_pac_pQ_var_pi_w_gap_lag_1=0.0535

trend_component_model(model_name = aux_vaprice, eqtags = ['eq_pqstar','eq_pqbel'], targets = ['eq_pqstar']);
pac_model(auxiliary_model_name = aux_vaprice, discount = beta_pac, model_name = pac_vaprice, growth = g_pq);

model;
    [name='eq_pqstar']
    pq_star = pq_star(-1) + eps_pqstar;
    [name='eq_pqbel']
    diff(pq_bel) = -a_bel*pq_bel(-1) + a_bel*pq_star(-1) + a_pq_w*pi_w_gap(-1) + eps_pqbel;
    [name='eq_pq']
    diff(pq_level) = b0_pq*(pq_star(-1)-pq_level(-1)) + b1_pq*diff(pq_level(-1))
                   + pac_expectation(pac_vaprice) + eps_pq;
    [name='eq_uw']
    u_gap = rho_u*u_gap(-1) - 0.1*diff(pq_level) + eps_u;
    [name='eq_pvu']
    pv_u_gap = (1-beta_w)*u_gap + beta_w*pv_u_gap(+1) + eps_mp;
    [name='eq_piw']
    pi_w_gap = lambda_w*pi_w_gap(-1) + gamma_w*diff(pq_level) - kappa_w*pv_u_gap + eps_w;
end;

pac.initialize('pac_vaprice');
pac.update.expectation('pac_vaprice');
pac.print('pac_vaprice','eq_pq');

initval; pq_star=0; pq_bel=0; pq_level=0; pi_w_gap=0; u_gap=0; pv_u_gap=0; end;
shocks; var eps_pqstar=0.01; var eps_pqbel=0.01; var eps_pq=0.01; var eps_w=0.01; var eps_u=0.01; var eps_mp=1; end;
stoch_simul(order=1, irf=0, nograph);

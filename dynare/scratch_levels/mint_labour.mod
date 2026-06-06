// mint_labour.mod — OFFLINE MINT of the trend-employment dd PAC growth-neutrality coef + h-vector.
// THROWAWAY model: runs the FULL native trend_component_model + pac_model(growth=g_pop) with a DRIFTLESS
// RW target (Fix-B), so Dynare MINTS the genuine dd literals:
//   - pac_labour_pac_growth_neutrality_correction  (finite -> kind=dd, NOT the ll NaN)
//   - h_pac_n_var_olnn_star_lag_* , h_pac_n_var_olnn_bel_lag_*  (belief-EC loadings)
// Paste those frozen literals into the live au_pac.mod employment host (Fix-C accumulator).
//
// Recipe (PILOT_FINDINGS.md): the trend TARGET is the desired-employment / labour-FOC level (olnn_star,
// the dd analogue of ECB DE_OLNN); the non-target eqtag is the trend-employment belief EC (olnn_bel,
// diff-form, SEPARATE additive lagged levels); the HOST (employment, carrying pac_expectation) is NOT in
// eqtags and carries >=1 AR lag. GN driver growth = g_pop (ECB DE_Q_TAU population growth, eq :495).

var olnn_star olnn_bel ln_n pv_u_gap u_gap;
varexo eps_olnnstar eps_olnnbel eps_n eps_mp eps_u;
parameters g_pop b0_n b1_n a_bel beta_pac beta_w rho_u phi_u;
g_pop=0.0040; b0_n=0.0578; b1_n=0.3118; a_bel=0.25; beta_pac=0.98;
beta_w=0.98; rho_u=0.7; phi_u=0.05;

trend_component_model(model_name = aux_lab, eqtags = ['eq_olnnstar','eq_olnnbel'], targets = ['eq_olnnstar']);
pac_model(auxiliary_model_name = aux_lab, discount = beta_pac, model_name = pac_labour, growth = g_pop);

model;
    [name='eq_olnnstar']
    olnn_star = olnn_star(-1) + eps_olnnstar;                          // DRIFTLESS RW (deviation-from-trend FOC target)
    [name='eq_olnnbel']
    diff(olnn_bel) = -a_bel*olnn_bel(-1) + a_bel*olnn_star(-1) + eps_olnnbel;   // trend-employment belief EC
    [name='eq_n']
    diff(ln_n) = b0_n*(olnn_star(-1)-ln_n(-1)) + b1_n*diff(ln_n(-1))
               + pac_expectation(pac_labour) + eps_n;                  // HOST (not in eqtags), >=1 AR lag
    [name='eq_u']
    u_gap = rho_u*u_gap(-1) - phi_u*diff(ln_n) + eps_u;
    [name='eq_pv']
    pv_u_gap = (1-beta_w)*u_gap + beta_w*pv_u_gap(+1) + eps_mp;
end;

pac.initialize('pac_labour');
pac.update.expectation('pac_labour');
pac.print('pac_labour','eq_n');

initval; olnn_star=0; olnn_bel=0; ln_n=0; pv_u_gap=0; u_gap=0; end;
shocks; var eps_olnnstar=0.01; var eps_olnnbel=0.01; var eps_n=0.01; var eps_mp=1; var eps_u=1; end;
stoch_simul(order=1, irf=0, nograph);

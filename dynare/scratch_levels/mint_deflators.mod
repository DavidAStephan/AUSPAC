// mint_deflators.mod — OFFLINE MINT of the VA-price (pQ_level) dd PAC growth-neutrality coef + h-vector.
// =====================================================================================================
// THROWAWAY model (the offline-paste idiom, PILOT_FINDINGS.md). Runs the FULL native
// trend_component_model + pac_model(growth=g_pq) with a DRIFTLESS RW target (Fix-B), so Dynare MINTS
// the genuine dd literals to PASTE into the live au_pac.mod pQ_level / pQ_level_nm host:
//   - pac_vaprice_pac_growth_neutrality_correction   (finite -> kind=dd, NOT the ll NaN)
//   - h_pac_pQ_var_pqstar_lag_1 / _lag_2 + belief-EC loadings
//
// The VA-price target is the TRENDING MARKUP-OVER-UNIT-COST level pq_star (cost-share weighted ULC + UCK,
// ECB-MC :637 log(DE_BU_OITD)=de_oitd_c+TTREND*de_oitd_ttrend+(1-de_s_i_wer)*log(DE_YED)+de_s_i_wer*log(DE_MTD)).
// Its balanced-growth drift is g_pq = pi_ss_au (VA deflator inflates at the nominal anchor; real VA price flat).
// The belief eqtag (pq_bel) is the diff-form EC; the PAC HOST (pq_level, carrying pac_expectation) is NOT in
// eqtags and carries >=1 AR lag. The wage-channel state pi_w_gap is carried as a belief-VAR regressor (it loads
// the live h_pac_pQ_var_pi_w_gap_lag_1 = 0.0535) — included here so the minted h-vector keeps that loading.

var pq_star pq_bel pq_level pi_w_gap u_gap pv_u_gap;
varexo eps_pqstar eps_pqbel eps_pq eps_w eps_u eps_mp;
parameters g_pq b0_pq b1_pq a_bel beta_pac beta_w lambda_w gamma_w kappa_w
           rho_u a_pq_w;
g_pq=0.00625;           // = pi_ss_au (0.625%/q): VA deflator BGP drift = nominal anchor
b0_pq=0.10;             // VA-price EC speed to the cost-share target (live b0_pQ region)
b1_pq=0.20;             // host AR(1) lag (PILOT requires >=1)
a_bel=0.25;             // belief EC speed
beta_pac=0.98;          // PAC discount
beta_w=0.98;            // wage-PV jumper discount (the pv_u_gap analogue)
lambda_w=0.5; gamma_w=0.2; kappa_w=0.05;
rho_u=0.5; a_pq_w=0.0535;   // wage-gap loading into the belief (live h_pac_pQ_var_pi_w_gap_lag_1)

trend_component_model(model_name = aux_vaprice, eqtags = ['eq_pqstar','eq_pqbel'], targets = ['eq_pqstar']);
pac_model(auxiliary_model_name = aux_vaprice, discount = beta_pac, model_name = pac_vaprice, growth = g_pq);

model;
    [name='eq_pqstar']
    pq_star = pq_star(-1) + eps_pqstar;                              // DRIFTLESS RW (deviation-from-trend cost target)
    [name='eq_pqbel']
    diff(pq_bel) = -a_bel*pq_bel(-1) + a_bel*pq_star(-1) + a_pq_w*pi_w_gap(-1) + eps_pqbel;  // belief EC, separate additive levels
    [name='eq_pq']
    diff(pq_level) = b0_pq*(pq_star(-1)-pq_level(-1)) + b1_pq*diff(pq_level(-1))
                   + pac_expectation(pac_vaprice) + eps_pq;          // HOST (not in eqtags), >=1 AR lag
    // --- wage block feeding the belief regressor + the forward PV jumper (the pi_w / pv_u_gap analogue) ---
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

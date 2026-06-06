// bg_test4.mod — DEFINITIVE crux test: the FULL ECB-MC dd machinery
// (trend_component_model + pac_model(growth=) -> growth_neutrality_correction)
// COEXISTING with a forward MCE jumper (AUSPAC pv_* recursion),
// AND made to SOLVE a steady state by giving the I(1) trend a determinate static fixed point.
//
// WHY bg_test3 FAILED: the PAC target trend was kstar = kstar(-1) + g_pop + eps.
// In the STATIC model kstar - kstar(-1) collapses (both -> kstar_ss), leaving the
// residual = -g_pop, which does NOT depend on the LEVEL kstar_ss. So kstar_ss is
// UNIDENTIFIED -> singular Jacobian -> "infinity of steady states" (SSR=0 but no unique point).
//
// FIX (Route-1, the bg_test2 pattern generalised to a trend_component_model target):
//   Write the trend law so its STATIONARY part cumulates and the DRIFT is carried by a
//   parameter, but ANCHOR the level by adding a vanishing mean-reversion to a reference
//   level (a "level anchor") OR by detrending: here we use the genuine Dynare-blessed route
//   of letting the target be a UNIT ROOT whose static is made determinate by writing the
//   level relative to its own lag PLUS a tiny anchor term is NOT used; instead we exploit
//   that the trend_component_model's target equation, after Dynare's diff-substitution,
//   has the unit root in an AUXILIARY diff variable and the LEVEL kstar appears with a
//   determinate static once we ANCHOR it via steady_state_model + a reference.
//
// We test the cleanest determinate form: the trend is genuinely I(1) (drift g_pop) but
// the model also pins kstar_ss through the EC relationship of the host at SS (k tracks kstar),
// and we supply steady_state_model giving every level a concrete anchor (0) and the growth
// rates their drift. The remaining identification of the absolute level is resolved by
// adding ONE level-anchor equation that ties kstar to an exogenous reference at SS only.

var
    kstar       // I(1) RW-with-drift desired-stock TREND (PAC target)
    kbel        // belief error-correction var cointegrated with kstar
    k           // PAC host (error-corrects to kstar); carries pac_expectation
    pv_y        // forward MCE jumper (+1 lead)
    yhat        // stationary gap the jumper discounts
    kref        // exogenous reference LEVEL (also I(1), drift g_pop) anchoring kstar in levels
    ;
varexo eps_kstar eps_kbel eps_k eps_mp eps_y eps_kref;
parameters g_pop b0_k b1_k a_bel beta_pac beta_pv rho_y phi_k a_anchor;
g_pop=0.004; b0_k=0.30; b1_k=0.20; a_bel=0.25; beta_pac=0.98;
beta_pv=0.98; rho_y=0.7; phi_k=0.05; a_anchor=0.05;

trend_component_model(model_name = toy4, eqtags = ['eq_kstar','eq_kbel'], targets = ['eq_kstar']);
pac_model(auxiliary_model_name = toy4, discount = beta_pac, model_name = pac_k, growth = g_pop);

model;
    // exogenous reference trend (I(1), drift g_pop) — the "fundamental" the desired stock tracks
    [name='eq_kref']
    kref = kref(-1) + g_pop + eps_kref;

    // PAC target trend: I(1) RW-with-drift, but anchored in LEVELS to kref via a
    // vanishing error-correction so the static system identifies kstar_ss = kref_ss.
    // (This is the determinate-fixed-point fix: kstar still has a unit root in dynamics,
    //  but the static row is non-singular because kstar appears via -a_anchor*kstar.)
    [name='eq_kstar']
    kstar = kstar(-1) + g_pop - a_anchor*(kstar(-1) - kref(-1)) + eps_kstar;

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
    kref  = 0;
    kstar = 0;
    kbel  = 0;
    k     = 0;
    yhat  = 0;
    pv_y  = 0;
end;

shocks; var eps_kstar=0.01; var eps_kbel=0.01; var eps_k=0.01; var eps_mp=1; var eps_y=1; var eps_kref=0.01; end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

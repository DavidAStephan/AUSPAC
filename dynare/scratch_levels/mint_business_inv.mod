// mint_business_inv.mod — OFFLINE GN/h-vector MINT for the dd business-investment block.
// Layer-2 of the two-layer SS contract: run the FULL native trend_component_model +
// pac_model(growth=) with a DRIFTLESS RW target (Fix-B) so Dynare MINTS the finite
// pac_ib_pac_growth_neutrality_correction + h_pac_ib_var_* literals to paste into the
// live monolith. The live accumulator is then written Fix-C (zero-residual) — see lev_business_inv.mod.
//
// Target economics (already done by dl-migration): CES inverted-MPK desired capital/investment.
// Here the cointegrating target ln_IB_STAR is the desired (log) business-investment LEVEL whose
// belief-EC partner ib_bel tracks it. Driftless RW per Fix-B; the g_y forward-anticipation drift is
// injected ONLY through growth_neutrality_correction*g_y in the host (NOT a level law).

var ln_IB_STAR ib_bel ln_ib_level pv_y yhat;
varexo eps_ibstar eps_ibbel eps_ib eps_mp eps_y;
parameters g_y b0_ib b1_ib b2_ib a_bel beta_pac beta_pv rho_y phi_ib;

g_y      = 0.006;    // quarterly Harrod-neutral balanced growth (g_tfp/(1-alpha_k)+g_pop)
b0_ib    = 0.096;    // wp1044 stable EC speed (the live override, :3205)
b1_ib    = 0.33;
b2_ib    = 0.11;
a_bel    = 0.25;
beta_pac = 0.98;
beta_pv  = 0.98;
rho_y    = 0.7;
phi_ib   = 0.05;

trend_component_model(model_name = aux_ib, eqtags = ['eq_ibstar','eq_ibbel'], targets = ['eq_ibstar']);
pac_model(auxiliary_model_name = aux_ib, discount = beta_pac, model_name = pac_ib, growth = g_y);

model;
    [name='eq_ibstar']
    ln_IB_STAR = ln_IB_STAR(-1) + eps_ibstar;                       // DRIFTLESS RW (deviation-from-trend target)
    [name='eq_ibbel']
    diff(ib_bel) = -a_bel*ib_bel(-1) + a_bel*ln_IB_STAR(-1) + eps_ibbel;
    [name='eq_ib']
    diff(ln_ib_level) = b0_ib*(ln_IB_STAR(-1) - ln_ib_level(-1))    // EC to TRENDING target (separate additive lagged levels)
                      + b1_ib*diff(ln_ib_level(-1))                 // >=1 AR lag (required)
                      + b2_ib*diff(ln_ib_level(-2))
                      + pac_expectation(pac_ib) + eps_ib;
    [name='eq_yhat']
    yhat = rho_y*yhat(-1) + phi_ib*diff(ln_ib_level) + eps_y;       // gap couples to investment growth
    [name='eq_pv']
    pv_y = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;            // FORWARD MCE jumper (BK saddle leg)
end;

pac.initialize('pac_ib');
pac.update.expectation('pac_ib');
pac.print('pac_ib','eq_ib');

initval; ln_IB_STAR=0; ib_bel=0; ln_ib_level=0; pv_y=0; yhat=0; end;
shocks; var eps_ibstar=0.01; var eps_ibbel=0.01; var eps_ib=0.01; var eps_mp=1; var eps_y=1; end;
stoch_simul(order=1, irf=0, nograph);

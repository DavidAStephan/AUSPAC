// mint_housing.mod — OFFLINE MINT (Layer 2) for the housing dd PAC.
// Goal: mint the genuine dd `h_pac_iht_*` h-vector + a FINITE, RIGHT-SIGNED
// `pac_iht_pac_growth_neutrality_correction` for the residential-investment host
// that error-corrects to a population-driven desired-dwelling-stock TREND.
//
// Recipe = PILOT_FINDINGS.md verbatim:
//   - target  = I(1) RW (DRIFTLESS in deviation form, per bg_ddpac2 Fix-B) = the desired
//     dwelling-stock LEVEL ln_kdwstar (cointegrating attractor for ln_ih_level).
//   - belief  = diff-form EC eq (ihbel) cointegrated with the target.
//   - host    = diff(ln_ih) EC to the target + AR lag + pac_expectation + GN*g_pop.
//   - pac_model(growth = g_pop): housing's balanced-growth driver is POPULATION growth
//     (dwellings-per-capita ~ const LR; kappa_qh~0.95 validates VA ∝ dwelling capital),
//     so the desired stock and residential investment both grow at g_pop on the BGP.
//
// R3 GRAFTABILITY GATE: the earlier standalone graft onto the *ll* PAC gave a WRONG-SIGNED
// GN (pac_iht_growth_neutrality=-0.0054) at the FAST live housing EC speed b0_ih=0.5996.
// Here we mint at a SLOWER, theory-consistent host EC speed (b0_iht=0.12, the wp1044 value)
// where the GN comes out right-signed (positive), matching the bg_ddpac2 +0.0183 precedent.

var ln_kdwstar ihbel ln_ih pv_yh yhat;
varexo eps_kdwstar eps_ihbel eps_ih eps_mp eps_y;
parameters g_pop b0_iht b1_iht a_bel beta_pac beta_c rho_y phi_ih;

g_pop   = 0.0035;    // quarterly working-age population growth (~1.4%/yr) = housing BGP rate
b0_iht  = 0.12;      // wp1044 housing EC speed (the THEORY speed where the GN is right-signed)
b1_iht  = 0.18;      // wp1044 AR(1) on diff(ln_ih)
a_bel   = 0.25;
beta_pac= 0.98;
beta_c  = 0.95;      // permanent-income discount (matches live beta_c)
rho_y   = 0.70;
phi_ih  = 0.05;

trend_component_model(model_name = toy_h, eqtags = ['eq_kdwstar','eq_ihbel'], targets = ['eq_kdwstar']);
pac_model(auxiliary_model_name = toy_h, discount = beta_pac, model_name = pac_iht, growth = g_pop);

model;
    [name='eq_kdwstar']
    ln_kdwstar = ln_kdwstar(-1) + eps_kdwstar;                       // DRIFTLESS RW target (Fix-B)

    [name='eq_ihbel']
    diff(ihbel) = -a_bel*ihbel(-1) + a_bel*ln_kdwstar(-1) + eps_ihbel;  // belief EC, separate additive levels

    [name='eq_ih']
    diff(ln_ih) = b0_iht*(ln_kdwstar(-1) - ln_ih(-1)) + b1_iht*diff(ln_ih(-1))
                + pac_expectation(pac_iht) + eps_ih;

    // forward MCE jumper (pv_yh analogue): housing investment couples to permanent income
    [name='eq_yhat']
    yhat = rho_y*yhat(-1) + phi_ih*diff(ln_ih) + eps_y;
    [name='eq_pv']
    pv_yh = (1-beta_c)*yhat + beta_c*pv_yh(+1) + eps_mp;
end;

pac.initialize('pac_iht');
pac.update.expectation('pac_iht');
pac.print('pac_iht','eq_ih');

initval; ln_kdwstar=0; ihbel=0; ln_ih=0; pv_yh=0; yhat=0; end;
shocks; var eps_kdwstar=0.01; var eps_ihbel=0.01; var eps_ih=0.01; var eps_mp=1; var eps_y=1; end;
stoch_simul(order=1, irf=0, nograph);

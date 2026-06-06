// mint_exports.mod — OFFLINE MINT (Layer 2) for the EXPORTS dd PAC.
// Goal: mint the genuine dd `h_pac_xt_*` h-vector + a FINITE, RIGHT-SIGNED
// `pac_xt_pac_growth_neutrality_correction` for the export-VOLUME host that
// error-corrects to a TRENDING trading-partner-demand LEVEL (ln_wdr = world demand,
// proxied live by US real GDP FRED GDPC1) carrying the unit foreign-demand elasticity
// (ECB-MC DE_OXTR: log(DE_OXTR)=log(DE_WDR)+...+DE_TTREND*de_oxtr_trend), plus the
// engineered export-capacity / mining-supply trend (DE_TREND_XTR_AUX).
//
// Recipe = PILOT_FINDINGS.md verbatim:
//   - target  = I(1) RW (DRIFTLESS in deviation form, Fix-B per bg_ddpac2) = the desired
//     export-volume LEVEL ln_xstar (cointegrating attractor for ln_x_level). On the BGP it
//     grows at g_world (trading-partner demand) + delta_x (the export-capacity penetration trend).
//   - belief  = diff-form EC eq (xbel) cointegrated with the target (separate additive levels).
//   - host    = diff(ln_x) EC to the target + AR lag + pac_expectation + GN*g_world.
//   - pac_model(growth = g_x): exports' balanced-growth driver is WORLD-DEMAND growth + the
//     export-capacity trend. beta_x=1.0 (unit elasticity, DATA-CONFIRMED via FRED GDPC1,
//     EC term z(-1) t=-2.02). The slow GENUINE LR speed b0_x=0.051 (resid AR 0.93) is NOT used
//     in the host (it couples to a near-unit-root and flips the monetary IRF wrong-signed);
//     the host EC speed is the stable SA-cyclical b0_x=0.363. The slow LR cointegration lives
//     in the AUX stochastic-trend device (dln_xaux) — the dl-migration's confirmed pattern.
//
// R3 GRAFTABILITY GATE: assert the minted GN is FINITE (kind=dd, not the ll NaN) and
// RIGHT-SIGNED (positive, matching the bg_ddpac2 +0.0183 / housing +0.0797 precedent) for
// the host EC speed b0_xt before pasting. The host EC speed here is the STABLE cyclical speed.

var ln_xstar xbel ln_x pv_yh yhat;
varexo eps_xstar eps_xbel eps_x eps_mp eps_y;
parameters g_x b0_xt b1_xt a_bel beta_pac beta_c rho_y phi_x;

g_x      = 0.0061;   // exports BGP rate = g_world (trading-partner GDP ~0.61%/q) + capacity trend.
                     //   matches the documented export-capacity deterministic trend delta_x=0.61%/q.
b0_xt    = 0.363;    // STABLE SA-cyclical EC speed (live b0_x, t=-4.4). NOT the slow LR speed 0.051.
b1_xt    = 0.0923;   // live b1_x (dln_x AR(1), SA OLS)
a_bel    = 0.25;
beta_pac = 0.98;
beta_c   = 0.95;     // permanent-income discount (matches live beta_c)
rho_y    = 0.70;
phi_x    = 0.05;

trend_component_model(model_name = toy_x, eqtags = ['eq_xstar','eq_xbel'], targets = ['eq_xstar']);
pac_model(auxiliary_model_name = toy_x, discount = beta_pac, model_name = pac_xt, growth = g_x);

model;
    [name='eq_xstar']
    ln_xstar = ln_xstar(-1) + eps_xstar;                                // DRIFTLESS RW target (Fix-B)

    [name='eq_xbel']
    diff(xbel) = -a_bel*xbel(-1) + a_bel*ln_xstar(-1) + eps_xbel;       // belief EC, separate additive levels

    [name='eq_x']
    diff(ln_x) = b0_xt*(ln_xstar(-1) - ln_x(-1)) + b1_xt*diff(ln_x(-1))
               + pac_expectation(pac_xt) + eps_x;

    // forward MCE jumper (pv_yh analogue): the export host sits inside a discounted info set.
    // This is the §6 "trend-driven dd-PAC host inside a forward jumper's stream" keystone seam.
    [name='eq_yhat']
    yhat = rho_y*yhat(-1) + phi_x*diff(ln_x) + eps_y;
    [name='eq_pv']
    pv_yh = (1-beta_c)*yhat + beta_c*pv_yh(+1) + eps_mp;
end;

pac.initialize('pac_xt');
pac.update.expectation('pac_xt');
pac.print('pac_xt','eq_x');

initval; ln_xstar=0; xbel=0; ln_x=0; pv_yh=0; yhat=0; end;
shocks; var eps_xstar=0.01; var eps_xbel=0.01; var eps_x=0.01; var eps_mp=1; var eps_y=1; end;
stoch_simul(order=1, irf=0, nograph);

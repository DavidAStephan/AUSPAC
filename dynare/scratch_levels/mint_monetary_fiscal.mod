// mint_monetary_fiscal.mod — OFFLINE MINT for the monetary/fiscal block's dd-PAC host.
// Per the architecture's two-layer SS contract (Layer 2): run the FULL native trend_component_model +
// pac_model(growth=) with a DRIFTLESS RW target (Fix-B) so Dynare mints the genuine dd
//   h_pac_cstar_var_* vector AND the finite pac_cstar_pac_growth_neutrality_correction.
// These literals get pasted into the live host (Layer 1) alongside the Fix-C accumulator. This proves
// the offline-mint route works for THIS block (the consumption-like host that sits inside pv_yh's
// discounted stream). Recipe: PILOT_FINDINGS.md (host NOT in eqtags; targets = driftless RW; non-target
// eqtags = diff-form EC with SEPARATE additive lagged levels; host carries >=1 AR lag).
//
// Economic content: the desired (permanent-income) consumption LEVEL c_star is the I(1) trend the host
// error-corrects toward; the belief-EC c_bel cointegrates real wealth/income with c_star. growth = g_y
// is the real BGP drift -> the minted growth_neutrality_correction is the forward-anticipation of that
// drift that the live host pastes as gn_c * g_y.

var c_star c_bel ln_c pv_yh yhat;
varexo eps_cstar eps_cbel eps_c eps_pv eps_y;
parameters g_y b0_c b1_c a_bel beta_pac beta_c rho_y phi_c;

g_y      = 0.0065;     // real BGP (matches lev_monetary_fiscal)
b0_c     = 0.10;       // EC speed (stable cyclical, kept off the slow LR per the dl-migration lesson)
b1_c     = 0.20;       // >=1 AR lag (pilot rule 5)
a_bel    = 0.25;       // belief-EC speed
beta_pac = 0.95;       // PAC discount (= beta_c, live :1043)
beta_c   = 0.95;       // jumper discount
rho_y    = 0.7;
phi_c    = 0.05;

trend_component_model(model_name = mfc, eqtags = ['eq_cstar','eq_cbel'], targets = ['eq_cstar']);
pac_model(auxiliary_model_name = mfc, discount = beta_pac, model_name = pac_cstar, growth = g_y);

model;
    [name='eq_cstar']
    c_star = c_star(-1) + eps_cstar;                        // DRIFTLESS RW (deviation-from-trend target)
    [name='eq_cbel']
    diff(c_bel) = -a_bel*c_bel(-1) + a_bel*c_star(-1) + eps_cbel;   // belief-EC, separate additive levels
    [name='eq_c']
    diff(ln_c) = b0_c*(c_star(-1)-ln_c(-1)) + b1_c*diff(ln_c(-1)) + pac_expectation(pac_cstar) + eps_c;
    [name='eq_pv']
    pv_yh = (1-beta_c)*yhat + beta_c*pv_yh(+1) + eps_pv;    // the MCE jumper that the live host couples to
    [name='eq_yhat']
    yhat = rho_y*yhat(-1) + phi_c*diff(ln_c) + eps_y;
end;

pac.initialize('pac_cstar');
pac.update.expectation('pac_cstar');
pac.print('pac_cstar','eq_c');

initval; c_star=0; c_bel=0; ln_c=0; pv_yh=0; yhat=0; end;

shocks; var eps_cstar=0.01; var eps_cbel=0.01; var eps_c=0.01; var eps_pv=1; var eps_y=1; end;

stoch_simul(order=1, irf=0, nograph);

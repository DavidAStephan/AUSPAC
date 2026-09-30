// ⚠ FROZEN PROTOTYPE — DO NOT use for live regen (BC4 audit 2026-06-21). This is an OFFLINE one-shot
// generator that does NOT feed the live model and carries historical values; regen_hpac.m does not run it.
// NOT deleted because it is the cited Path-B trending-dl feasibility prototype (research/PATH_B_TRENDING_DL_SCOPING,
// MODEL_HISTORY_AND_FINDINGS quotes its pac_iht_growth_neutrality=-0.0054). Preserve for that provenance.
// aux_housing_trend.mod — OFFLINE generator for the §3.1 Route-A housing forward-anticipation term.
// Builds a dd trend_component_model with the LIVE housing PAC AR structure (b0_ih/b1_ih/b2_ih, discount
// beta_pac) and a TRENDING desired-dwelling-stock target, to extract the growth-neutrality coefficient
// (pac_iht_pac_growth_neutrality_correction). That coefficient is the theoretically-grounded loading the
// forward-looking host puts on the desired-stock TREND GROWTH; pasted live as kappa_ih_growth*dln_pop_bar
// (population-driven desired-stock growth) — the forward dwelling-stock anticipation the gap form mutes.
// The coefficient depends only on the discount + AR structure (NOT the growth LEVEL g), so g is a placeholder.

var kstar_dw kbel_dw ihl;
varexo eps_kstar_dw eps_kbel_dw eps_iht;
parameters g_dw a_bel_dw b0_ih b1_ih b2_ih beta_pac;

g_dw     = 0.004;     // placeholder SS desired-stock growth (does NOT affect the coefficient)
a_bel_dw = 0.30;      // belief EC speed
b0_ih    = 0.4956;    // LIVE housing PAC EC speed (au_pac.mod aux_housing_inv.mod:74)
b1_ih    = 0.2934;    // LIVE housing PAC AR(1)
b2_ih    = 0.0;       // LIVE housing PAC AR(2)
beta_pac = 0.98;      // LIVE PAC discount

trend_component_model(model_name = htrend, eqtags = ['eq_kstar_dw','eq_kbel_dw'], targets = ['eq_kstar_dw']);

pac_model(auxiliary_model_name = htrend, discount = beta_pac, model_name = pac_iht, growth = g_dw);

model;
    [name = 'eq_kstar_dw']
    kstar_dw = kstar_dw(-1) + g_dw + eps_kstar_dw;

    [name = 'eq_kbel_dw']
    diff(kbel_dw) = -a_bel_dw*kbel_dw(-1) + a_bel_dw*kstar_dw(-1) + eps_kbel_dw;

    [name = 'eq_iht']
    diff(ihl) = b0_ih*(kstar_dw(-1) - ihl(-1)) + b1_ih*diff(ihl(-1)) + b2_ih*diff(ihl(-2)) + pac_expectation(pac_iht) + eps_iht;
end;

pac.initialize('pac_iht');
pac.update.expectation('pac_iht');
pac.print('pac_iht', 'eq_iht');

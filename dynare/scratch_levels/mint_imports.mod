// mint_imports.mod — OFFLINE MINT of the imports (non-energy) dd PAC growth-neutrality coef + h-vector.
// THROWAWAY: runs the FULL native trend_component_model + pac_model(growth=g_m) with a DRIFTLESS RW target
// (Fix-B), so Dynare MINTS the genuine dd literals for the imports host:
//   - pac_imports_pac_growth_neutrality_correction  (finite -> kind=dd, NOT the ll NaN)
//   - h_pac_m_ne_var_om_star_lag_1 / _lag_2          (forward-expectation loadings on the trend target)
// Paste those frozen literals into the live au_pac.mod host (Fix-C accumulator) — the offline-paste idiom.
//
// Recipe (PILOT_FINDINGS.md):
//   * the trend TARGET (om_star) = the desired non-energy import LEVEL = unit-elast domestic absorption
//     (ln_d_iad_ne, the AUSPAC DE_WER analogue) + the import-PENETRATION deterministic trend (delta_pen)
//     + the calibrated RER (gamma_m_ne*s_gap) term — here a DRIFTLESS RW (deviation-from-trend) for the mint;
//   * the non-target eqtag = the belief error-correction eq (diff-form, SEPARATE additive lagged levels);
//   * the PAC HOST (eq_m_ne, carrying pac_expectation) is NOT in eqtags and carries >=1 AR lag.
// NOTE the growth driver here is g_m = g_y + delta_pen (imports grow FASTER than absorption by the
// penetration drift) — this is what makes the GN coef the IMPORTS-specific one, not the generic g_y.

var om_star om_bel ln_m_ne_level pv_i_uip s_gap;
varexo eps_omstar eps_ombel eps_m eps_uip eps_s;
parameters g_m b0_m_ne b1_m_ne a_bel beta_pac beta_uip rho_s alpha_s;

g_m       = 0.0169;   // imports balanced-growth drift = g_y(0.0065) + delta_pen(0.0104) = 1.69%/q
b0_m_ne   = 0.0618;   // host EC speed (live dl 2-step EG, t=-2.24)
b1_m_ne   = 0.2320;   // host AR lag (live)
a_bel     = 0.25;
beta_pac  = 0.98;
beta_uip  = 0.98;     // pv_i_uip discount
rho_s     = 0.70;     // s_gap (RER) persistence
alpha_s   = 0.10;

trend_component_model(model_name = aux_imp, eqtags = ['eq_omstar','eq_ombel'], targets = ['eq_omstar']);
pac_model(auxiliary_model_name = aux_imp, discount = beta_pac, model_name = pac_imports, growth = g_m);

model;
    [name='eq_omstar']
    om_star = om_star(-1) + eps_omstar;                                  // DRIFTLESS RW (deviation-from-trend target)
    [name='eq_ombel']
    diff(om_bel) = -a_bel*om_bel(-1) + a_bel*om_star(-1) + eps_ombel;    // belief EC, separate additive levels
    [name='eq_m_ne']
    diff(ln_m_ne_level) = b0_m_ne*(om_star(-1) - ln_m_ne_level(-1)) + b1_m_ne*diff(ln_m_ne_level(-1))
                        + pac_expectation(pac_imports) + eps_m;          // HOST (not in eqtags), >=1 AR lag
    [name='eq_pv_uip']
    pv_i_uip = (1-beta_uip)*s_gap + beta_uip*pv_i_uip(+1) + eps_uip;     // the live UIP jumper
    [name='eq_s_gap']
    s_gap = rho_s*s_gap(-1) - alpha_s*pv_i_uip + eps_s;                  // RER gap couples to pv_i_uip (live :2283)
end;

pac.initialize('pac_imports');
pac.update.expectation('pac_imports');
pac.print('pac_imports','eq_m_ne');

initval; om_star=0; om_bel=0; ln_m_ne_level=0; pv_i_uip=0; s_gap=0; end;
shocks; var eps_omstar=0.01; var eps_ombel=0.01; var eps_m=0.01; var eps_uip=1; var eps_s=0.01; end;
stoch_simul(order=1, irf=0, nograph);

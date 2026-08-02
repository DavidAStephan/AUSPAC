// aux_consumption_dd.mod — OFFLINE dd MINT of the CONSUMPTION PAC (host pac_c).
// --+ options: stochastic,json=compute +--
// =========================================================================
// PURPOSE: mirror aux_pQ_nm_dd.mod for consumption. Convert the consumption
// belief from `var_model` (stationary c_hat target -> GN = NaN, frozen 18-state
// ll h-vector) to `trend_component_model` (TRENDING I(1) target c_star, driftless
// RW, Fix-B) so Dynare mints the genuine dd growth-neutrality correction
// (pac_c_..._growth_neutrality_correction, finite, kind='dd' auto-inferred) +
// the native forward-expectation h-vector on the 2-state cointegrated companion.
//
// Per the aux_pQ_nm_dd ARCHITECTURAL FINDING: the 18 stationary E-SAT gap states
// CANNOT be trend_component_model members (a VECM needs every companion var I(1)).
// So the dd companion is necessarily the cointegrated subset {c_star (trend),
// c_bel (I(1) belief-EC)} — exactly the established AUSPAC mint idiom. This file
// is that closest-working structure for consumption; it mints the genuine dd GN.
//
// Param values VERBATIM from aux_consumption.mod / au_pac.mod production.
// =========================================================================

var
    c_bel           // I(1) consumption belief error-correction state (cointegrates w/ c_star)
    c_star          // TRENDING I(1) PAC target (permanent-income trend; driftless RW, Fix-B)
    ln_c_level      // consumption LEVEL — the dd PAC HOST (carries pac_expectation)
;

varexo
    eps_var_c       eps_c           eps_cstar
;

parameters
    rho_c_aux
    b0_c            b1_c
    beta_pac
    g_c
;

// ----- VERBATIM from aux_consumption.mod / au_pac.mod -----
rho_c_aux       =  0.0;          // A2 STAGE 2 2026-08-01: c_hat aux persistence -> belief-EC speed a_bel = (1-rho_c_aux) = 1.0
                                  // (was 0.581; production c_hat became a pure cointegrating combination — see au_pac.mod A2 note)
b0_c            =  0.2006;       // re-synced 2026-07-11 (C5 verification-chain audit) to au_pac.mod's CURRENT
                                  // b0_c pin (re-transcribed 2026-07-03, deep-review C2, ABS 5206 HH FCE A2304081W;
                                  // this file had been left at the pre-2026-07-03 value 0.2307 -- exactly the
                                  // drift AUDIT_FINDINGS.md Finding 5 flagged). See kappa_c_gn regen note below.
b1_c            =  0.0100;       // LIVE host AR(1) lag (au_pac.mod)
beta_pac        =  0.98;         // PAC discount

// dd MINT: consumption-target trend drift = BGP g_y (PERCENT/q). The GN SCALAR is
// INDEPENDENT of this value (depends only on companion + unit-root structure);
// g_c only scales the reported GN*g_c host constant.
g_c             =  0.75;         // g_y BGP (au_pac.mod)

// -----------------------------------------------------------------------
// trend_component_model: targets = the I(1) trend; the other eqtag is the diff()-
// form belief error-correction (cointegrating) equation. The PAC HOST (eq_dln_c_pac)
// is NOT in eqtags. eqtag ORDER is load-bearing (companion-matrix row/col ordering).
// -----------------------------------------------------------------------
trend_component_model(model_name = esat_c,
    eqtags  = [ 'eq_cbel', 'eq_cstar' ],
    targets = [ 'eq_cstar' ]);

pac_model(auxiliary_model_name = esat_c, discount = beta_pac, model_name = pac_c, growth = g_c);

model;

    // dd MINT: TRENDING I(1) target (driftless RW, Fix-B).
    [name = 'eq_cstar']
    c_star = c_star(-1) + eps_cstar;

    // consumption belief error-correction (cointegrates with c_star). Separate
    // additive lagged levels (NOT factored a_bel*(star-bel)). EC speed a_bel =
    // (1-rho_c_aux); the companion is the cointegrated {c_bel, c_star} pair.
    [name = 'eq_cbel']
    diff(c_bel) = -(1-rho_c_aux)*c_bel(-1) + (1-rho_c_aux)*c_star(-1) + eps_var_c;

    // consumption PAC HOST — what pac.print expands. dd MINT: EC term re-pointed
    // from the (stationary) c_hat(-1) to the trending c_star(-1). Carries >=1 AR lag.
    [name = 'eq_dln_c_pac']
    diff(ln_c_level) = b0_c*(c_star(-1) - ln_c_level(-1))
                     + b1_c*diff(ln_c_level(-1))
                     + pac_expectation(pac_c)
                     + eps_c;

end;

shocks;
    var eps_var_c;      stderr 0.01;
    var eps_c;          stderr 1.81;
    var eps_cstar;      stderr 0.01;
end;

pac.initialize('pac_c');
pac.update.expectation('pac_c');
pac.print('pac_c', 'eq_dln_c_pac');

initval; c_bel = 0; c_star = 0; ln_c_level = 0; end;
stoch_simul(order = 1, irf = 0, nograph);

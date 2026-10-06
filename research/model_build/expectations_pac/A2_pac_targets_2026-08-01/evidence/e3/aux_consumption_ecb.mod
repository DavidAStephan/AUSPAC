// --+ options: stochastic,json=compute +--
// =========================================================================
// aux_consumption_ecb.mod — E3 experiment, variant (i): ECB-MC-configuration
// consumption mint. Companion = var_model over STATIONARY gap states PLUS the
// PAC target's first difference (kind dd), growth = a univariate trend-growth
// carrier (g_c_bar, the DE_H_Q_YER400 analogue).
//
// PROBE: does Dynare mint an h-vector AND a growth_neutrality_correction on a
// MIXED (stationary + I(1)-in-diff) var_model companion, evading the all-I(1)
// trend_component rule that forced AUSPAC's 2-state dd surrogate
// (aux_consumption_dd.mod)?
//
// Param values verbatim from aux_consumption.mod / au_pac.mod production:
//   a1_i=0.85 alpha_i=0.0441 (belief rate law), lambda_pi=0.2531,
//   a_c_i=-0.0048 / a_c_pi=+0.0048 reused as the dc loads,
//   b0_c=0.2006 b1_c=0.0100 beta_pac=0.98 (host), g_y=0.75 %/q BGP.
// =========================================================================

var
    i_gap           // stationary gap state (belief policy-rate law, AR leg only)
    pi_au_gap       // stationary gap state (belief inflation law, AR leg only)
    c_star          // NONSTATIONARY PAC target — enters the companion as diff(c_star)
    g_c_bar         // univariate trend-growth carrier (ECB-MC DE_H_Q_YER400 analogue)
    ln_c_level      // consumption level — the PAC HOST (not a companion member)
;

varexo
    eps_i eps_pi eps_dc eps_gc eps_c
;

parameters
    a1_i alpha_i lambda_pi
    rho_dc a_dc_i a_dc_pi
    b0_c b1_c beta_pac
    rho_gc g_c_ss
;

a1_i      = 0.85;       // aux_consumption.mod (Fix-C monotone AR(1) belief rate)
alpha_i   = 0.0441;     // aux_consumption.mod belief-row inflation leg
lambda_pi = 0.2531;     // aux_consumption.mod ESAT-BVAR
rho_dc    = 0.30;       // own-diff persistence of the dd member (nontrivial, VAR(2) companion)
a_dc_i    = -0.0048;    // = a_c_i (rate load, aux_consumption.mod)
a_dc_pi   = 0.0048;     // = a_c_pi
b0_c      = 0.2006;     // live host EC speed (au_pac.mod)
b1_c      = 0.0100;     // live host AR(1) lag
beta_pac  = 0.98;       // PAC discount
rho_gc    = 0.93;       // carrier persistence (lambda_pibar-class smoothing)
g_c_ss    = 0.75;       // g_y BGP %/q (au_pac.mod)

// MIXED companion: two stationary gap states + the target's first difference.
var_model(model_name = esat_c_ecb,
    eqtags = [ 'var_i_gap', 'var_pi_au_gap', 'var_dc' ]);

pac_model(auxiliary_model_name = esat_c_ecb, discount = beta_pac,
          model_name = pac_c, growth = g_c_bar(-1));

model;

    [name = 'var_i_gap']
    i_gap = a1_i*i_gap(-1) + alpha_i*pi_au_gap(-1) + eps_i;

    [name = 'var_pi_au_gap']
    pi_au_gap = lambda_pi*pi_au_gap(-1) + eps_pi;

    // dd member: target growth beliefs fed by the gap states (ECB-MC kind-dd form)
    [name = 'var_dc']
    diff(c_star) = rho_dc*diff(c_star(-1)) + a_dc_i*i_gap(-1) + a_dc_pi*pi_au_gap(-1) + eps_dc;

    // univariate trend-growth carrier — NOT a companion member
    [name = 'eq_gc']
    g_c_bar = (1-rho_gc)*g_c_ss + rho_gc*g_c_bar(-1) + eps_gc;

    // PAC HOST
    [name = 'eq_dln_c_pac']
    diff(ln_c_level) = b0_c*(c_star(-1) - ln_c_level(-1))
                     + b1_c*diff(ln_c_level(-1))
                     + pac_expectation(pac_c)
                     + eps_c;

end;

shocks;
    var eps_i;   stderr 0.110;
    var eps_pi;  stderr 0.590;
    var eps_dc;  stderr 0.01;
    var eps_gc;  stderr 0.001;
    var eps_c;   stderr 1.81;
end;

pac.initialize('pac_c');
pac.update.expectation('pac_c');
pac.print('pac_c', 'eq_dln_c_pac');

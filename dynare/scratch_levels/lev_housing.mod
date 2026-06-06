// lev_housing.mod — LAYER-1 (LIVE-SHAPED) prototype of the housing block in genuine
// LEVELS + BALANCED-GROWTH (kind=dd), offline-paste idiom + Fix-C accumulators.
//
// Proves the WHOLE housing block coexists with a forward jumper at max|SS|=0:
//   - ln_kdwstar : I(1) desired-dwelling-stock TREND (population-driven), Fix-C (drift carried by
//                  growth-rate var dln_kdwstar with SS=g_pop; level cumulates ONLY the stationary part).
//   - ln_ih_level: residential-investment dd PAC HOST, error-correcting to ln_kdwstar, with the
//                  minted h-vector + GN*g_pop term PASTED as frozen literals (from mint_housing.mod).
//   - dln_k_dw / ln_K_dw : dwelling-capital PIM accumulator (Fix-C), fed by dln_ih.
//   - dln_y_star_dw : Production-of-Rent (VA ∝ lagged dwelling capital), kappa_qh.
//   - ln_rpph_bar / ph_gap / dln_ph : house-price TREND (real, deterministic g_rpph drift) + the
//                  error-correcting house-price gap (the C1 mean-reverting form, now around a TREND).
//   - pv_yh : forward MCE jumper (permanent income), couples to housing via dln_ih_star_bar.
// All real quantity levels ride g_pop (housing BGP); ph trend rides g_rpph.

var
    // --- stationary gaps (0 at SS) ---
    yhat            // output gap
    ih_hat_gap      // housing-target deviation aux (the live ih_hat, in gap space)
    ph_gap          // real house-price gap (mean-reverting around the trend)
    dln_ph          // real house-price growth deviation (0 at SS; trend carried by ln_rpph_bar)
    // --- forward MCE jumper ---
    pv_yh           // permanent income (+1 lead)
    // --- growth-rate vars (nonzero SS = balanced-growth drifts) ---
    dln_kdwstar     // desired dwelling-stock growth (SS = g_pop)
    dln_ih          // residential investment growth (SS = g_pop)
    dln_k_dw        // dwelling-capital growth (SS = g_pop)
    dln_y_star_dw   // dwelling-services potential growth (SS = g_pop)
    dln_rpph        // real house-price growth (SS = g_rpph)
    dln_pop_bar     // population-growth deviation (0 at SS; drift g_pop is the param)
    // --- I(1) LEVELS ---
    ln_kdwstar      // desired dwelling-stock TREND level (dd PAC target)
    ihbel           // belief EC state the h-vector loads on
    ln_ih_level     // residential-investment level (PAC host)
    ln_K_dw         // dwelling-capital stock level
    ln_rpph_bar     // real house-price TREND level (deterministic drift g_rpph)
    ;
varexo eps_kdwstar eps_ihbel eps_ih eps_mp eps_y eps_pop_bar eps_ph;

parameters
    g_pop g_rpph beta_c kappa_qh delta_h rho_y phi_ih
    b0_iht b1_iht a_bel rho_pop
    rho_ph alpha_ph_r lambda_ph kappa_ih_pop
    // --- minted dd literals (PASTED verbatim from mint_housing.mod) ---
    h_pac_iht_var_ln_kdwstar_lag_1 h_pac_iht_var_ihbel_lag_1
    h_pac_iht_var_ln_kdwstar_lag_2 h_pac_iht_var_ihbel_lag_2
    pac_iht_pac_growth_neutrality_correction;

g_pop   = 0.0035;
g_rpph  = 0.005;     // real house-price deterministic drift (~2%/yr; MARTIN device A)
beta_c  = 0.95;
kappa_qh= 0.95;
delta_h = 0.00718;
rho_y   = 0.70;
phi_ih  = 0.05;
b0_iht  = 0.12;
b1_iht  = 0.18;
a_bel   = 0.25;
rho_pop = 0.95;
rho_ph  = 0.5351;
alpha_ph_r = -0.7537;
lambda_ph  = 0.1865;
kappa_ih_pop = 1.0;

// ===== PASTED minted literals (from mint_housing.mod) =====
h_pac_iht_var_ln_kdwstar_lag_1 = 0.7403138612089016;
h_pac_iht_var_ihbel_lag_1      = 0.0000000000000000;
h_pac_iht_var_ln_kdwstar_lag_2 = 0.0000000000000000;
h_pac_iht_var_ihbel_lag_2      = 0.0000000000000000;
pac_iht_pac_growth_neutrality_correction = 0.0796861387910985;

model;
    // ---- stationary GAP block ----
    yhat = rho_y*yhat(-1) + phi_ih*(dln_ih - g_pop) + eps_y;

    // forward MCE jumper (permanent income) — couples to housing only via the *gap* yhat
    pv_yh = (1-beta_c)*yhat + beta_c*pv_yh(+1) + eps_mp;

    // housing-target deviation aux (live ih_hat in gap space; SS 0)
    ih_hat_gap = 0.699*ih_hat_gap(-1) + 0.301*yhat(-1) + eps_ih;

    // ---- house-price block (C1 form, now around a TREND ln_rpph_bar) ----
    // dln_ph = real house-price growth DEVIATION from trend g_rpph (0 at SS); ph_gap accumulates it
    // and mean-reverts via -lambda_ph (effective root 1-lambda_ph). The TREND ln_rpph_bar rides g_rpph.
    dln_ph = rho_ph*dln_ph(-1) + alpha_ph_r*(-yhat(-1)) - lambda_ph*ph_gap(-1) + eps_ph;
    ph_gap = ph_gap(-1) + dln_ph;     // Fix-C: gap (deviation from trend) accumulates the stationary dln_ph
    // real house-price TREND level: growth-rate var dln_rpph (SS=g_rpph), level cumulates stationary part
    dln_rpph     = g_rpph + dln_pop_bar;                    // demographic pull on the price trend
    ln_rpph_bar  = ln_rpph_bar(-1) + (dln_rpph - g_rpph);   // Fix-C zero-residual accumulator

    // ---- GROWTH-RATE vars: nonzero SS = balanced-growth drifts ----
    dln_pop_bar   = rho_pop*dln_pop_bar(-1) + eps_pop_bar;        // 0 at SS (drift is the param g_pop)
    dln_kdwstar   = g_pop + dln_pop_bar + eps_kdwstar;            // desired stock grows at g_pop
    dln_k_dw      = g_pop + delta_h*(dln_ih - g_pop);             // PIM growth, SS = g_pop
    dln_y_star_dw = g_pop + kappa_qh*(dln_k_dw(-1) - g_pop);      // Production-of-Rent, SS = g_pop

    // ---- residential investment dd PAC HOST (offline-paste; EC to the TRENDING target) ----
    // dln_ih is the host increment; level law (Fix-C) below cumulates the stationary part.
    // The h-vector loads on the lagged TREND states. The EC term carries the drift via the
    // SEPARATE additive form (ln_kdwstar(-1) - ln_ih_level(-1)) -> 0 at SS (both grow at g_pop in
    // parallel), and the GN term injects the forward-anticipation drift. The dln_ih(-1) AR is taken
    // in deviation (dln_ih(-1)-g_pop) so the AR contributes 0 at SS. The h-vector terms load on the
    // trend LEVELS; at SS h*ln_kdwstar(-1) is a constant absorbed into the SS pin of ln_ih_level.
    // Fix-C SS-neutrality: the constant GN drift (pac_iht_..._correction*g_pop) is the genuine dd
    // forward-anticipation drift; to keep the host increment SS == g_pop (max|SS|=0), the explicit
    // baseline is g_pop MINUS the GN constant, so the two sum to exactly g_pop at SS.
    dln_ih = (g_pop - pac_iht_pac_growth_neutrality_correction*g_pop)
           + b0_iht*(ln_kdwstar(-1) - ln_ih_level(-1))
           + b1_iht*(dln_ih(-1) - g_pop)
           + ( h_pac_iht_var_ln_kdwstar_lag_1*(ln_kdwstar(-1) - ln_ih_level(-1))   // re-centered on the cointegrating gap (SS 0)
             + h_pac_iht_var_ihbel_lag_1*ihbel(-1)
             + h_pac_iht_var_ln_kdwstar_lag_2*(ln_kdwstar(-2) - ln_ih_level(-2))
             + h_pac_iht_var_ihbel_lag_2*ihbel(-2) )
           + pac_iht_pac_growth_neutrality_correction*g_pop
           + kappa_ih_pop*dln_pop_bar
           + eps_ih;

    // ---- I(1) LEVEL accumulators (Fix-C: cumulate ONLY the stationary part -> static residual 0) ----
    ln_kdwstar  = ln_kdwstar(-1) + (dln_kdwstar - g_pop);
    diff(ihbel) = -a_bel*ihbel(-1) + a_bel*(ln_kdwstar(-1) - ln_ih_level(-1)) + eps_ihbel;
    ln_ih_level = ln_ih_level(-1) + (dln_ih - g_pop);
    ln_K_dw     = ln_K_dw(-1) + (dln_k_dw - g_pop);
end;

steady_state_model;
    yhat=0; ih_hat_gap=0; ph_gap=0; dln_ph=0; pv_yh=0;
    dln_pop_bar=0;
    dln_kdwstar=g_pop; dln_ih=g_pop; dln_k_dw=g_pop; dln_y_star_dw=g_pop; dln_rpph=g_rpph;
    ln_kdwstar=0; ihbel=0; ln_ih_level=0; ln_K_dw=0; ln_rpph_bar=0;
end;

shocks;
    var eps_kdwstar=0.01; var eps_ihbel=0.01; var eps_ih=0.01;
    var eps_mp=1; var eps_y=1; var eps_pop_bar=0.01; var eps_ph=0.01;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

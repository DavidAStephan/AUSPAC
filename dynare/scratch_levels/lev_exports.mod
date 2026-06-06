// lev_exports.mod — LAYER-1 (LIVE-SHAPED) prototype of the EXPORTS block in genuine
// LEVELS + BALANCED-GROWTH (kind=dd), offline-paste idiom + Fix-C accumulators.
//
// Proves the WHOLE exports block coexists with a forward jumper at max|SS|=0:
//   - ln_wdr      : I(1) trading-partner-demand TREND (world demand; live = US real GDP, FRED GDPC1).
//                   Fix-C: drift carried by growth-rate var dln_wdr (SS=g_world); level cumulates the
//                   STATIONARY part only -> unit-root eigenvalue =1, static residual =0.
//   - ln_xcap_aux : engineered EXPORT-CAPACITY / penetration trend (MARTIN device A+B). Deterministic
//                   delta_x drift + a stochastic AUX leg (dln_xaux) that PARKS the slow genuine LR
//                   cointegration speed away from the stable cyclical host speed (the dl-migration fix).
//   - ln_xstar    : the cointegrating dd PAC TARGET LEVEL = beta_x*ln_wdr + ln_xcap_aux + gamma_x*s_gap
//                   (unit foreign-demand elasticity beta_x=1.0, DATA-CONFIRMED via FRED GDPC1).
//   - ln_x_level  : export-VOLUME dd PAC HOST, error-correcting to ln_xstar, with the minted h-vector
//                   + GN*g_x term PASTED as frozen literals (from mint_exports.mod).
//   - x_gap       : the export gap re-expressed as (target level - host level): x_gap = ln_xstar - ln_x_level.
//   - dln_x_res / dln_Q_m : the mining-capacity SUPPLY leg (resource exports track trending mining VA).
//   - pv_yh, pv_i_uip : forward MCE jumpers. pv_yh couples to exports only via the *gap* yhat; s_gap
//                   couples to pv_i_uip (not the e_level trend). BK preservation = §6 invariants.
// All real export quantity levels ride g_x = g_world + delta_x (the exports BGP); mining VA rides g_y.

var
    // --- stationary gaps (0 at SS) ---
    yhat            // output gap (the channel the jumper sees)
    s_gap           // real exchange-rate gap (mean-reverting; couples to pv_i_uip)
    pcom_gap        // commodity-price gap (stationary; drives s_gap + mining)
    // --- forward MCE jumpers ---
    pv_yh           // permanent income (+1 lead) — the keystone discounted info set
    pv_i_uip        // UIP present value (+1 lead) — feeds s_gap
    // --- growth-rate vars (nonzero SS = balanced-growth drifts) ---
    dln_wdr         // trading-partner-demand growth (SS = g_world)
    dln_xaux        // export-capacity AUX growth deviation (0 at SS; parks the slow LR speed)
    dln_x           // export-volume growth (SS = g_x = g_world + delta_x)
    dln_x_res       // resource-export growth (SS = g_y; tracks mining VA)
    dln_x_nonres    // non-resource export growth (residual decomposition)
    dln_Q_m         // mining VA growth (SS = g_y)
    // --- I(1) LEVELS ---
    ln_wdr          // trading-partner-demand TREND level (dd PAC target leg 1)
    ln_xcap_aux     // export-capacity / penetration TREND level (deterministic + stochastic AUX)
    ln_xstar        // cointegrating dd PAC TARGET level (= beta_x*ln_wdr + ln_xcap_aux + gamma_x*s_gap)
    xbel            // belief EC state the h-vector loads on
    ln_x_level      // export-volume level (PAC HOST)
    x_gap           // export gap (target - host); reporting / GDP identity feed
    ln_QN_m         // mining capacity / VA level (supply trend the resource leg tracks)
    ;
varexo eps_wdr eps_xaux eps_x eps_mp eps_y eps_s eps_pcom eps_qm eps_xbel;

parameters
    g_world delta_x g_x g_y beta_x gamma_x eta_xm w_x_res b_xres
    b0_xt b1_xt b2_x b3_x a_bel
    beta_c beta_uip rho_y phi_x rho_s alpha_s beta_s_tot rho_pcom delta_x_aux rho_xaux
    // --- minted dd literals (PASTED verbatim from mint_exports.mod) ---
    h_pac_xt_var_ln_xstar_lag_1 h_pac_xt_var_xbel_lag_1
    h_pac_xt_var_ln_xstar_lag_2 h_pac_xt_var_xbel_lag_2
    pac_xt_pac_growth_neutrality_correction;

g_world  = 0.0061;   // trading-partner real-GDP growth (US FRED GDPC1 BGP, ~2.5%/yr)
delta_x  = 0.0;      // net export-capacity/penetration trend ON TOP of world demand (calibrated 0 here:
                     //   AU exports ~unit-elastic to world demand on the BGP; the mining capacity ramp is a
                     //   FINITE-horizon device, SS slope 0). Set >0 to add a permanent penetration drift.
g_x      = 0.0061;   // exports BGP rate = g_world + delta_x
g_y      = 0.0055;   // aggregate / mining BGP rate (g_tfp/(1-alpha_k)+g_pop)
beta_x   = 1.0;      // dl: THEORY unit foreign-demand elasticity (DATA-CONFIRMED via FRED GDPC1)
gamma_x  = 0.4;      // calibrated RER elasticity (AU can't identify it; US-GDP-coint OLS wrong-signed)
eta_xm   = 1.0;      // resource-export VOLUME / mining-VA VOLUME growth elasticity (near-full export)
w_x_res  = 0.513;    // resource (mining) share of total exports by gross value
b_xres   = 0.0;      // RER elasticity of resource exports (calibrated 0)
b0_xt    = 0.363;    // STABLE SA-cyclical host EC speed (live b0_x). NOT the slow LR speed 0.051.
b1_xt    = 0.0923;   // live b1_x (dln_x AR(1))
b2_x     = 0.0220;   // yhat (foreign-demand contemp) — re-pointed to the stationary world-demand gap
b3_x     = 0.0;      // s_gap contemp in the host increment (calibrated 0; RER lives in the target leg)
a_bel    = 0.25;
beta_c   = 0.95;     // permanent-income discount (live beta_c)
beta_uip = 0.98;     // UIP present-value discount
rho_y    = 0.70;
phi_x    = 0.05;     // export feed into the output gap (the jumper's info set)
rho_s    = 0.85;     // RER gap persistence
alpha_s  = 0.10;     // UIP loading in the RER gap
beta_s_tot = 0.05;   // commodity-currency term (AUD appreciates with world commodity prices)
rho_pcom = 0.80;     // commodity-price gap persistence
delta_x_aux = 0.0;   // AUX deterministic drift (0 at baseline; the slow-LR parking leg is stochastic)
rho_xaux = 0.93;     // AUX persistence = the slow LR residual-AR (0.93) PARKED in the trend, OFF the host

// ===== PASTED minted literals (from mint_exports.mod) =====
h_pac_xt_var_ln_xstar_lag_1 = 0.8847139306907277;
h_pac_xt_var_xbel_lag_1     = 0.0000000000000000;
h_pac_xt_var_ln_xstar_lag_2 = 0.0000000000000000;
h_pac_xt_var_xbel_lag_2     = 0.0000000000000000;
pac_xt_pac_growth_neutrality_correction = 0.0229860693092723;

model;
    // ---- stationary GAP block ----
    yhat = rho_y*yhat(-1) + phi_x*(dln_x - g_x) + eps_y;

    // ---- forward MCE jumpers (BK saddle legs) ----
    // pv_yh couples to exports only via the *gap* yhat -> no trend in its (+1) recursion (§6 invariant 1)
    pv_yh    = (1-beta_c)*yhat + beta_c*pv_yh(+1) + eps_mp;
    // pv_i_uip discounts a stationary UIP gap; s_gap couples to it (NOT the trend) (§6 invariant 1)
    pv_i_uip = (1-beta_uip)*(-yhat) + beta_uip*pv_i_uip(+1);

    // ---- RER / commodity gap block (stationary; the RER leg the export target loads on) ----
    pcom_gap = rho_pcom*pcom_gap(-1) + eps_pcom;
    s_gap    = rho_s*s_gap(-1) - alpha_s*pv_i_uip - beta_s_tot*pcom_gap + eps_s;

    // ---- GROWTH-RATE vars: nonzero SS = balanced-growth drifts ----
    dln_wdr  = g_world + eps_wdr;                       // trading-partner demand grows at g_world
    dln_xaux = rho_xaux*dln_xaux(-1) + eps_xaux;        // AUX growth deviation (0 at SS); PARKS slow LR
    dln_Q_m  = g_y + eps_qm;                            // mining VA grows at g_y
    // export-volume growth: SS = g_x (= g_world + delta_x). The host increment dln_x is DEFINED by the
    // PAC host equation below; here dln_x is the LHS of the host. (Single definition; see eq_x below.)

    // ---- export-capacity / penetration TREND (MARTIN device A deterministic + B stochastic AUX) ----
    // ln_xcap_aux rides a deterministic delta_x drift PLUS a stochastic AUX leg whose persistence (0.93)
    // equals the slow LR residual-AR. This PARKS the slow LR cointegration in the trend so the stable
    // cyclical host speed (0.363) survives -> the monetary IRF stays right-signed (the dl-migration fix).
    ln_xcap_aux = ln_xcap_aux(-1) + (delta_x + dln_xaux - delta_x_aux);   // Fix-C: cumulate stationary part

    // ---- trading-partner-demand TREND (Fix-C: cumulate ONLY the stationary part) ----
    ln_wdr   = ln_wdr(-1) + (dln_wdr - g_world);

    // ---- cointegrating dd PAC TARGET level (separate additive lagged levels — the bg_test7 rule) ----
    // unit foreign-demand elasticity beta_x on ln_wdr + the capacity trend + the (stationary) RER leg.
    ln_xstar = beta_x*ln_wdr + ln_xcap_aux + gamma_x*s_gap;

    // ---- export-volume dd PAC HOST (offline-paste; EC to the TRENDING target ln_xstar) ----
    // dln_x is the host increment; the level law (Fix-C) below cumulates the stationary part.
    // The EC term + the h-vector are written on the cointegrating gap (ln_xstar(-1)-ln_x_level(-1)) so
    // they are 0 at SS (both levels grow at g_x in parallel). The AR is taken in deviation (dln_x(-1)-g_x).
    // GN SS-neutrality (the bg_full/lev_housing trick): the explicit baseline drift is
    // (g_x - GN*g_x); adding the GN term (GN*g_x) makes the host increment SS == g_x exactly (max|SS|=0).
    [name='eq_x']
    dln_x = (g_x - pac_xt_pac_growth_neutrality_correction*g_x)
          + b0_xt*(ln_xstar(-1) - ln_x_level(-1))
          + b1_xt*(dln_x(-1) - g_x)
          + b2_x*(dln_wdr - g_world)                                          // foreign-demand contemp (gap)
          + b3_x*s_gap
          + ( h_pac_xt_var_ln_xstar_lag_1*(ln_xstar(-1) - ln_x_level(-1))     // re-centered on the coint gap (SS 0)
            + h_pac_xt_var_xbel_lag_1*xbel(-1)
            + h_pac_xt_var_ln_xstar_lag_2*(ln_xstar(-2) - ln_x_level(-2))
            + h_pac_xt_var_xbel_lag_2*xbel(-2) )
          + pac_xt_pac_growth_neutrality_correction*g_x
          + eps_x;

    // ---- resource / non-resource SUPPLY-side decomposition (mining-capacity leg) ----
    dln_x_res    = g_y + eta_xm*(dln_Q_m - g_y) + b_xres*s_gap;               // tracks trending mining VA (SS=g_y)
    dln_x_nonres = (dln_x - w_x_res*dln_x_res) / (1 - w_x_res);              // residual decomposition

    // ---- I(1) LEVEL accumulators (Fix-C: cumulate ONLY the stationary part -> static residual 0) ----
    diff(xbel)  = -a_bel*xbel(-1) + a_bel*(ln_xstar(-1) - ln_x_level(-1)) + eps_xbel;
    ln_x_level  = ln_x_level(-1) + (dln_x - g_x);
    ln_QN_m     = ln_QN_m(-1) + (dln_Q_m - g_y);

    // ---- the export gap re-expressed as (target level - host level) ----
    x_gap = ln_xstar - ln_x_level;
end;

steady_state_model;
    yhat=0; s_gap=0; pcom_gap=0; pv_yh=0; pv_i_uip=0;
    dln_wdr=g_world; dln_xaux=0; dln_x=g_x; dln_x_res=g_y;
    dln_x_nonres=(g_x - w_x_res*g_y)/(1 - w_x_res);
    dln_Q_m=g_y;
    ln_wdr=0; ln_xcap_aux=0; ln_xstar=0; xbel=0; ln_x_level=0; x_gap=0; ln_QN_m=0;
end;

shocks;
    var eps_wdr=0.01; var eps_xaux=0.01; var eps_x=0.01;
    var eps_mp=1; var eps_y=1; var eps_s=0.01; var eps_pcom=0.01; var eps_qm=0.01;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

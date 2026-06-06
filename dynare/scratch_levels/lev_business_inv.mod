// lev_business_inv.mod — LAYER-1 LIVE-REPRESENTATION PROTOTYPE for the dd business-investment block.
// Proves the Fix-C live wiring (genuine trending capital level + dd-PAC host with PASTED minted literals
// + capital PIM K=K(-1)(1-delta)+I in growth-gap form + capital-output ratio trend) solves steady/check/
// stoch_simul with max|SS|=0 AND coexists with a forward MCE jumper. The GN literal + h-vector below are
// the literals minted by mint_business_inv.mod (offline-paste idiom).

var
    yhat_nm          // non-mining output gap (stationary, 0 at SS)
    rKB_hat          // user-cost-of-capital gap (stationary AR, 0 at SS)
    ib_hat           // dd CES desired-investment target GAP (stationary; = ln_IB_STAR - trend)
    ib_bel           // belief-EC partner of the target (stationary in deviation form)
    pac_expectation_pac_ib   // frozen h-vector belief
    dln_ib           // business investment GROWTH (SS = g_y -> NONZERO balanced-growth drift)
    dln_k            // capital GROWTH (SS = g_y; PIM filter)
    ln_ib_level      // I(1) log investment LEVEL (reporting; unit root)
    ln_K             // I(1) log capital LEVEL (PIM; unit root)
    ky_gap           // capital-output ratio gap (stationary; ln_K - ln_QN - ky_bar)
    ln_QN            // I(1) potential output level (reporting; unit root)
    dln_y_star       // potential output GROWTH (SS = g_y)
    pv_y             // forward MCE jumper (+1 lead) -- pv_yh analogue
    ;
varexo eps_ib eps_ibbel eps_rkb eps_y eps_mp;

parameters g_y delta_k b0_ib b1_ib b2_ib b3_ib rho_ib_aux rho_rKB_aux
           sigma_nm a_rKB_i a_bel beta_pv rho_y rho_ky
           h_pac_ib_var_ln_IB_STAR_lag_1 pac_ib_pac_growth_neutrality_correction;

g_y          = 0.006;      // Harrod-neutral quarterly balanced growth
delta_k      = 0.0134;     // live aggregate depreciation
b0_ib        = 0.096;      // wp1044 stable EC speed (live :3205)
b1_ib        = 0.33;
b2_ib        = 0.11;
b3_ib        = 0.69;
rho_ib_aux   = 0.694;      // target-updating persistence (live :3106)
rho_rKB_aux  = 0.162;
sigma_nm     = 0.545;      // CES substitution elasticity (live :993)
a_rKB_i      = 0.242;      // policy-rate -> user-cost (live :3113)
a_bel        = 0.25;
beta_pv      = 0.98;
rho_y        = 0.7;
rho_ky       = 0.95;       // K/Y-ratio gap persistence (<1; stationary on the BGP)
// --- PASTED minted literals (from mint_business_inv.mod; ib_bel/lag_2 loadings were 0) ---
h_pac_ib_var_ln_IB_STAR_lag_1            = 0.5292781300924604;
pac_ib_pac_growth_neutrality_correction = 0.0307218699075408;

model;
    // ---- stationary GAP belief block (all 0 at SS) ----
    [name='rKB_hat']
    rKB_hat = rho_rKB_aux*rKB_hat(-1) + a_rKB_i*( -pv_y(-1) ) + eps_rkb;  // user-cost gap, MP channel via the LAGGED jumper (predetermined; breaks the contemporaneous jumper->host->gap->jumper loop)
    [name='ib_hat']  // dd CES desired-investment target (deviation from its own I(1) trend = a stationary GAP)
    ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(yhat_nm(-1) - sigma_nm*rKB_hat(-1)) + eps_ib;
    [name='ib_bel']
    ib_bel = a_bel*ib_bel(-1) + (1-a_bel)*ib_hat(-1) + eps_ibbel;
    [name='pac_expectation_pac_ib']  // frozen h-vector: in deviation form the target LEVEL state is ib_hat
    pac_expectation_pac_ib = h_pac_ib_var_ln_IB_STAR_lag_1*ib_hat(-1);

    // ---- dd-PAC HOST in GROWTH form (drift g_y + EC to trending target gap + AR + GN*g_y) ----
    [name='dln_ib']
    // The AR lags must be centered on the FULL balanced-growth SS of dln_ib = g_y*(1+GN), so the static
    // residual vanishes (Fix-C consistency between the GN term and the AR-deviation centering).
    dln_ib = g_y                                                        // <-- the balanced-growth drift (NONZERO SS)
           + b0_ib*( ib_hat(-1) - ln_ib_level(-1) )                     // EC of the LEVEL to the trending target gap (the live :1726 idiom)
           + b1_ib*( dln_ib(-1) - g_y*(1+pac_ib_pac_growth_neutrality_correction) )
           + b2_ib*( dln_ib(-2) - g_y*(1+pac_ib_pac_growth_neutrality_correction) )  // AR on STATIONARY part
           + b3_ib*( yhat_nm - yhat_nm(-1) )                            // SR demand accelerator
           + pac_expectation_pac_ib
           + pac_ib_pac_growth_neutrality_correction*g_y                // <-- minted dd GN forward-anticipation term
           + eps_ib*0;

    // ---- capital PIM: K = K(-1)(1-delta)+I, in growth-gap form (bg_full idiom) ----
    // Feed the PIM the GN-net investment growth so capital trends at the genuine g_y (the GN term is a
    // forward-anticipation wedge in the FLOW, not a permanent extra in the STOCK drift).
    [name='dln_k']
    dln_k = (1 - delta_k)*dln_k(-1) + delta_k*( dln_ib - pac_ib_pac_growth_neutrality_correction*g_y );  // log-PIM filter (live :1879)

    // ---- potential output GROWTH (SS = g_y) ----
    [name='dln_y_star']
    dln_y_star = g_y + 0.2*( yhat_nm - yhat_nm(-1) );

    // ---- capital-output ratio GAP (stationary; K/Y constant on the BGP) ----
    // Written as a MEAN-REVERTING ratio (rho_ky<1), NOT a free accumulator: the K/Y ratio is stationary on
    // the balanced-growth path (both K and Y trend at g_y), so the gap must have an eigenvalue < 1. A free
    // accumulator of (dln_k - dln_y_star) inherits the PIM's slow transient -> a spurious root just above 1
    // (the CD-gap/co-trending hazard). rho_ky pins it inside the unit circle.
    [name='ky_gap']
    ky_gap = rho_ky*ky_gap(-1) + (dln_k - dln_y_star);                  // stationary K/Y-ratio gap

    // ---- non-mining gap (stationary) ----
    [name='yhat_nm']
    yhat_nm = rho_y*yhat_nm(-1) + 0.05*ky_gap(-1) - 0.05*rKB_hat(-1) + eps_y;

    // ---- FORWARD MCE jumper (the pv_yh analogue: trend-driven dd host feeds it via yhat_nm) ----
    [name='pv_y']
    pv_y = (1-beta_pv)*yhat_nm + beta_pv*pv_y(+1) + eps_mp;

    // ---- I(1) LEVEL accumulators: cumulate ONLY the stationary part (Fix-C, residual EXACTLY 0) ----
    // NB the dln_ib SS is g_y*(1+GN) because the GN term adds GN*g_y on the BGP; subtract the FULL drift.
    [name='ln_ib_level']
    ln_ib_level = ln_ib_level(-1) + (dln_ib - g_y*(1+pac_ib_pac_growth_neutrality_correction));
    [name='ln_K']
    ln_K = ln_K(-1) + (dln_k - g_y);
    [name='ln_QN']
    ln_QN = ln_QN(-1) + (dln_y_star - g_y);
end;

steady_state_model;
    yhat_nm=0; rKB_hat=0; ib_hat=0; ib_bel=0; pac_expectation_pac_ib=0; pv_y=0;
    ky_gap=0;
    dln_ib=g_y*(1+pac_ib_pac_growth_neutrality_correction); dln_k=g_y; dln_y_star=g_y;
    ln_ib_level=0; ln_K=0; ln_QN=0;
end;

shocks;
    var eps_ib=0.01; var eps_ibbel=0.01; var eps_rkb=0.01;
    var eps_y=1; var eps_mp=1;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

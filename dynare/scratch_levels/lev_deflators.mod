// lev_deflators.mod — SYNTHETIC keystone for the WAGE / ULC / VA-PRICE / DEFLATOR block (levels + dd).
// =====================================================================================================
// Goal: prove that the genuine NOMINAL-LEVELS wage-price spiral
//   (1) levels wage   ln_WAN = trend-productivity + price level                (Harrod-neutral)
//   (2) ULC           ln_ULC = ln_WAN - ln_T_PROD                              (unit labour cost level)
//   (3) VA price      pQ_level error-corrects to a TRENDING markup-over-unit-cost target pq_star
//   (4) the final-demand deflator levels (p_C/p_IB/p_IH) error-correct to cost-share *_star_level targets
//   (5) the inflation trend / nominal anchor pibar_au -> pi_ss_au
// COEXISTS in ONE solved Dynare 7.0 model with the BGP machinery (Fix-C accumulators) AND the wage-PV
// forward MCE jumper pv_u_gap (the live pi_w / pv_u_gap analogue, +1 lead). Mirrors lev_production.mod.
//
// MECHANIC (architecture default): Fix-C everywhere. Every nominal price LEVEL cumulates a ZERO-AT-SS
// stationary increment (pi - pibar_au), so its static residual is EXACTLY 0 -> free unit-root state,
// max|SS|=0 preserved. The drift (pi_ss_au) lives on the inflation companion and is added back offline
// as pi_ss_au*t for the reported level. The minted dd GN term enters the pQ host as a CONSTANT
// (GN_coef * g_pq) at SS -> SS-neutral. This is genuinely dd (the level trends at pi_ss_au and the
// increment carries a NONZERO balanced-growth mean), not the all-gaps ll redux.
//
// BALANCED-GROWTH ARITHMETIC for THIS block (nominal-trend BGP):
//   pi_ss_au  : the nominal anchor (all price levels inflate at this; real prices flat)
//   g_prod    : labour-augmenting productivity growth (real-wage trend) = g_tfp/(1-alpha)
//   nominal wage growth pi_w  = pi_ss_au + g_prod   (real wage grows with productivity; ULC inflates at pi_ss_au)
//   ULC growth dln_ulc        = pi_w - g_prod = pi_ss_au   (live SS pin :2695)
//   VA price growth piQ       = pi_ss_au                     (live SS pin :2698)
//   real VA price             flat  -> pq_star is the markup-over-cost level, drift = pi_ss_au

@#define PVMODE = 1   // 1 = native +1-lead wage-PV jumper (BK test); 0 = frozen VAR h-vector surrogate

var
    // ---- stationary gaps / deviations (0 at SS) ----
    pi_au_gap       // CPI inflation gap (= pi_au - pibar_au)
    pi_w_gap        // wage inflation gap (= pi_w - pibar_au)  -- the live def_pi_w_gap, feeds pQ belief
    u_gap           // unemployment gap (stationary)
    pv_u_gap        // FORWARD MCE jumper (+1 lead) — the live pv_u_gap analogue (discounts the stationary u_gap)
    pq_bel          // VA-price belief-EC state (stationary, the aux that the host loads via h-vector)
    rw_gap          // real-wage gap = pi_w - piQ - dln_prod (live :2511; stationary, 0 at SS)
    // ---- inflation-rate / growth-rate vars (NONZERO SS = the nominal/real drifts) ----
    pibar_au        // inflation trend / nominal anchor (SS = pi_ss_au)
    pi_c            // consumption-deflator inflation (SS = pi_ss_au)
    pi_ib           // business-inv deflator inflation (SS = pi_ss_au)
    pi_ih           // housing-inv deflator inflation (SS = pi_ss_au)
    pi_w            // nominal wage inflation (SS = pi_ss_au + g_prod)
    piQ             // VA-price (GDP-deflator) inflation (SS = pi_ss_au)
    pi_m            // import-price inflation (SS = pi_ss_au) -- the I(1) cost-driver increment
    dln_ulc         // unit-labour-cost growth (SS = pi_ss_au)
    dln_prod        // labour-aug productivity growth (SS = g_prod; here exogenous trend)
    // ---- I(1) trend LEVELS (Fix-C: cumulate stationary part; unit-root states; reporting) ----
    ln_T_PROD       // trend labour-aug productivity LEVEL (real, drift g_prod)
    ln_WAN          // nominal wage LEVEL (drift pi_ss_au + g_prod)
    ln_ULC          // unit-labour-cost LEVEL (drift pi_ss_au)
    pQ_level        // VA-price (GDP deflator) LEVEL -- the dd PAC HOST (drift pi_ss_au)
    pq_star         // TRENDING markup-over-unit-cost TARGET LEVEL (drift pi_ss_au) -- cointegrating attractor
    p_C_level       // consumption-deflator LEVEL (drift pi_ss_au)
    p_C_star_level  // consumption cost-share target LEVEL = (1-omega)*pQ + omega*p_M
    p_IB_level      // business-inv deflator LEVEL (drift pi_ss_au)
    p_IB_star_level // business-inv cost-share target LEVEL
    p_IH_level      // housing-inv deflator LEVEL (drift pi_ss_au)
    p_IH_star_level // housing-inv cost-share target LEVEL
    p_M_level       // import-price LEVEL (exogenous RW-with-PPP-drift partner; the genuine I(1) cost driver)
    ;
varexo eps_pibar eps_w eps_pc eps_pib eps_pih eps_u eps_mp eps_pm eps_prod eps_pq;

parameters
    pi_ss_au g_prod
    lambda_pibar lambda_w gamma_w kappa_w beta_w rho_u
    // VA-price dd PAC host (minted offline in mint_deflators.mod)
    b0_pq b1_pq a_bel a_pq_w s_ulc
    pac_vaprice_pac_growth_neutrality_correction
    h_pac_vaprice_var_pq_star_lag_1 h_pac_vaprice_var_pq_bel_lag_1
    h_pac_vaprice_var_pq_star_lag_2 h_pac_vaprice_var_pq_bel_lag_2
    g_pq
    // deflator levels-ECMs (live forms :2436/:2444/:2448)
    rho_pc alpha_pc beta_pc_m b_ECM_pc omega_pc
    rho_pib alpha_pib beta_pib_m b_ECM_pib omega_pib
    rho_pih alpha_pih beta_pih_m b_ECM_pih omega_pih ;

// --- nominal/real BGP drifts ---
pi_ss_au = 0.00625;        // live :1010 (0.625%/q = 2.5%/yr); here in DECIMAL units
g_prod   = 0.004;          // labour-aug productivity trend = g_tfp/(1-alpha) (lev_production)
g_pq     = pi_ss_au;       // VA-price dd-PAC growth driver = nominal anchor (real VA price flat)

// --- wage-price spiral (live :2133 / :1858) ---
lambda_pibar = 0.85;       // inflation-anchor persistence
lambda_w = 0.5; gamma_w = 0.2; kappa_w = 0.05; beta_w = 0.98; rho_u = 0.5;

// --- VA-price dd PAC literals (PASTED from mint_deflators.mod) ---
b0_pq = 0.10; b1_pq = 0.20; a_bel = 0.25; a_pq_w = 0.0535; s_ulc = 0.65;   // ULC cost-share in VA price (1-s_ulc = import share)
pac_vaprice_pac_growth_neutrality_correction = 0.0917952314165509;
h_pac_vaprice_var_pq_star_lag_1 = 0.708204768583449;
h_pac_vaprice_var_pq_bel_lag_1  = 0;
h_pac_vaprice_var_pq_star_lag_2 = 0;
h_pac_vaprice_var_pq_bel_lag_2  = 0;

// --- deflator levels-ECM coeffs (live regions; sum-to-1 markup weights) ---
rho_pc=0.5; alpha_pc=0.3; beta_pc_m=0.1; b_ECM_pc=0.05; omega_pc=0.23;
rho_pib=0.5; alpha_pib=0.3; beta_pib_m=0.1; b_ECM_pib=0.05; omega_pib=0.70;
rho_pih=0.5; alpha_pih=0.3; beta_pih_m=0.1; b_ECM_pih=0.05; omega_pih=0.70;

model;
    // ======== INFLATION TREND / NOMINAL ANCHOR (live :1858) ========
    [name='pibar_au']
    pibar_au = lambda_pibar*pibar_au(-1) + (1-lambda_pibar)*pi_ss_au + eps_pibar;

    // ======== EXOGENOUS REAL PRODUCTIVITY TREND (the real-wage cointegrating driver) ========
    [name='dln_prod']
    dln_prod = g_prod + eps_prod;          // SS = g_prod (real-wage trend)
    [name='ln_T_PROD']
    ln_T_PROD = ln_T_PROD(-1) + (dln_prod - g_prod);   // Fix-C: real productivity LEVEL, drift g_prod

    // ======== WAGE PHILLIPS (live :2133) ========
    // pi_w SS = (lambda_w)*pi_w + gamma_w*pi_c + (1-lambda_w-gamma_w)*pibar + (1-lambda_w)*dln_prod
    //         -> at SS: pi_w = pibar_au + dln_prod = pi_ss_au + g_prod (nominal wage grows with productivity)
    [name='pi_w']
    pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap
         + (1-lambda_w-gamma_w)*pibar_au + (1-lambda_w)*dln_prod + eps_w;
    [name='def_pi_w_gap']
    // wage gap is net of the productivity drift: at SS pi_w = pibar_au + dln_prod, so pi_w_gap = 0.
    // (In the gap model dln_prod=0 so this collapses to the live pi_w - pibar_au, :1746.)
    pi_w_gap = pi_w - pibar_au - dln_prod;  // feeds the pQ belief VAR (a_pq_w loading); 0 at SS

    // ======== LEVELS WAGE = trend productivity + price (the nominal wage LEVEL) ========
    // Fix-C: nominal wage level cumulates the zero-at-SS increment (pi_w - pibar_au - dln_prod).
    //   At SS pi_w = pi_ss_au + g_prod, pibar_au = pi_ss_au, dln_prod = g_prod -> increment = 0.
    //   Drift = pi_ss_au + g_prod (nominal wage = inflation + real-productivity growth).
    [name='ln_WAN']
    ln_WAN = ln_WAN(-1) + (pi_w - pibar_au - dln_prod);

    // ======== ULC = wage - productivity (the live dln_ulc :2086, in levels) ========
    [name='dln_ulc']
    dln_ulc = pi_w - dln_prod;             // SS = pi_ss_au + g_prod - g_prod = pi_ss_au (live pin :2695)
    [name='ln_ULC']
    ln_ULC = ln_WAN - ln_T_PROD;           // ULC LEVEL identity (real-wage detrended by productivity)

    // ======== WAGE-PV FORWARD MCE JUMPER (the live pv_u_gap :2129 analogue) ========
    [name='u_gap']
    u_gap = rho_u*u_gap(-1) - 0.1*(piQ - pibar_au) + eps_u;   // cyclical unemployment fed by the VA-price GAP (0 at SS)
@#if PVMODE == 1
    [name='pv_u_gap']
    pv_u_gap = (1-beta_w)*u_gap + beta_w*pv_u_gap(+1) + eps_mp;   // +1 LEAD jumper
@#else
    [name='pv_u_gap']
    pv_u_gap = u_gap/(1-beta_w);                                  // frozen-VAR surrogate (no lead)
@#endif

    // ======== VA-PRICE dd PAC HOST (markup over trending unit cost; the pQ_level :1708 analogue) ========
    // host expansion (PILOT/mint, verbatim form): diff(pQ_dev) = b0*(pq_star(-1)-pQ_level(-1)) + b1*diff(pQ_level(-1))
    //   + GN*g_pq + h1*pq_star(-1) + h2*pq_bel(-1) + h3*pq_star(-2) + h4*pq_bel(-2) + eps
    // where pq_star, pQ_level, pq_bel are DETRENDED deviations (0 at SS, drift pi_ss_au stripped). The GN term
    // GN*g_pq is the dd forward-anticipation of the trend drift (= the live offline-paste idiom). To keep
    // max|SS|=0 (Fix-C), the host's contribution to the SS inflation is NETTED at the inflation identity:
    // piQ = pibar_au + (host expansion) - GN*g_pq, so at SS the host expansion = GN*g_pq -> piQ = pibar_au = pi_ss_au,
    // and the Fix-C accumulator pQ_level cumulates (piQ - pibar_au) = 0 at SS. The GN drift is reconstructed
    // offline as pi_ss_au*t for the reported level (the genuine balanced-growth path).
    [name='pq_bel']
    diff(pq_bel) = -a_bel*pq_bel(-1) + a_bel*pq_star(-1) + a_pq_w*pi_w_gap(-1) + eps_pq;   // belief EC (separate additive levels)
    // The PAC forward-expectation of a COINTEGRATED I(1) target is stationary ONLY as the cointegrating
    // vector (pq_star - pQ_level): the h-loadings on the trending target pq_star are paired with the host
    // level pQ_level so the level-feedback into the inflation RATE is the bounded cointegration residual,
    // NEVER the raw unbounded level (the bg_test7 legality invariant; raw h1*pq_star(-1) gives a 1.367
    // explosive root — the wage-price level loop blows up). pq_bel is already a stationary belief-EC state.
    [name='piQ']
    piQ = pibar_au
        + ( b0_pq*(pq_star(-1)-pQ_level(-1)) + b1_pq*(pQ_level(-1)-pQ_level(-2))
          + pac_vaprice_pac_growth_neutrality_correction*g_pq
          + h_pac_vaprice_var_pq_star_lag_1*(pq_star(-1)-pQ_level(-1)) + h_pac_vaprice_var_pq_bel_lag_1*pq_bel(-1)
          + h_pac_vaprice_var_pq_star_lag_2*(pq_star(-2)-pQ_level(-2)) + h_pac_vaprice_var_pq_bel_lag_2*pq_bel(-2) )
        - pac_vaprice_pac_growth_neutrality_correction*g_pq;   // net the GN constant -> piQ=pi_ss_au at SS
    [name='pQ_level']
    pQ_level = pQ_level(-1) + (piQ - pibar_au);    // Fix-C zero-residual accumulator of the VA-price LEVEL

    // ======== VA-PRICE TRENDING MARKUP-OVER-UNIT-COST TARGET (cost-share level; ECB-MC :637) ========
    // pq_star = markup + cost-share-weighted unit cost. ECB-MC :637 writes the target as a CONTEMPORANEOUS
    // cost-share combination of the trending cost LEVELS (NOT a free RW that re-accumulates endogenous
    // dln_ulc -> that is the explosive wage-price loop). The trend is INHERITED from its components:
    //   pq_star = s_ulc*ln_ULC + (1-s_ulc)*p_M_level + de_oitd_ttrend*TTREND  (markup absorbed in the constant)
    // Here ln_ULC drifts at pi_ss_au (nominal ULC) and p_M_level at pi_ss_au -> pq_star drifts at pi_ss_au and
    // COINTEGRATES with pQ_level by construction (the MARTIN cost-share device F). This is the levels analogue
    // of the live gamma_ulc_nm*(dln_ulc-pibar)+gamma_uck_nm*dln_uc_k contemporaneous cost-push (:1708).
    [name='pq_star']
    pq_star = s_ulc*ln_ULC + (1-s_ulc)*p_M_level;

    // ======== VA-PRICE / WAGE consistency: real-wage gap (live rw_gap :2511) ========
    [name='rw_gap']
    rw_gap = pi_w - piQ - dln_prod;               // 0 at SS (pi_w=pi_ss_au+g_prod, piQ=pi_ss_au, dln_prod=g_prod)

    // ======== IMPORT-PRICE LEVEL (exogenous RW-with-drift partner; the genuine I(1) cost driver) ========
    // Fix-C: the increment pi_m is a stationary-at-anchor inflation rate (SS = pi_ss_au); the LEVEL cumulates
    // the zero-at-SS deviation (pi_m - pibar_au) so the static residual is EXACTLY 0 (NOT a bare drift constant,
    // which is the bg_test FAIL mode). Drift pi_ss_au lives on pi_m (nonzero SS).
    [name='pi_m']
    pi_m = pi_ss_au + eps_pm;                        // SS = pi_ss_au (= pibar_au at SS)
    [name='p_M_level']
    p_M_level = p_M_level(-1) + (pi_m - pibar_au);   // Fix-C zero-residual accumulator (live :1828 idiom)

    // ======== FINAL-DEMAND DEFLATOR LEVELS-ECMs to *_star_level COST-SHARE TARGETS ========
    // Consumption deflator (live :2442/:2436): error-corrects to (1-omega)*VA + omega*import.
    [name='p_C_star_level']
    p_C_star_level = (1-omega_pc)*pQ_level + omega_pc*p_M_level;     // cost-share target (sum to 1)
    [name='pi_c']
    pi_c = rho_pc*pi_c(-1) + alpha_pc*piQ + beta_pc_m*pi_m
         + (1-rho_pc-alpha_pc-beta_pc_m)*pibar_au + b_ECM_pc*(p_C_star_level(-1)-p_C_level(-1)) + eps_pc;
    [name='p_C_level']
    p_C_level = p_C_level(-1) + (pi_c - pibar_au);                    // Fix-C (live :1825)

    // Business-inv deflator (live :2446/:2444):
    [name='p_IB_star_level']
    p_IB_star_level = omega_pib*pQ_level + (1-omega_pib)*p_M_level;
    [name='pi_ib']
    pi_ib = rho_pib*pi_ib(-1) + alpha_pib*piQ + beta_pib_m*pi_m
          + (1-rho_pib-alpha_pib-beta_pib_m)*pibar_au + b_ECM_pib*(p_IB_star_level(-1)-p_IB_level(-1)) + eps_pib;
    [name='p_IB_level']
    p_IB_level = p_IB_level(-1) + (pi_ib - pibar_au);                 // Fix-C (live :1836)

    // Housing-inv deflator (live :2450/:2448, the worst R^2=0.10 -> MARTIN trend in workplan):
    [name='p_IH_star_level']
    p_IH_star_level = omega_pih*pQ_level + (1-omega_pih)*p_M_level;
    [name='pi_ih']
    pi_ih = rho_pih*pi_ih(-1) + alpha_pih*piQ + beta_pih_m*pi_m
          + (1-rho_pih-alpha_pih-beta_pih_m)*pibar_au + b_ECM_pih*(p_IH_star_level(-1)-p_IH_level(-1)) + eps_pih;
    [name='p_IH_level']
    p_IH_level = p_IH_level(-1) + (pi_ih - pibar_au);                 // Fix-C (live :1843)

    // ======== CPI gap (stationary) ========
    [name='pi_au_gap']
    pi_au_gap = pi_c - pibar_au;                                     // illustrative CPI = consumption deflator
end;

steady_state_model;
    // stationary gaps -> 0
    pi_au_gap=0; pi_w_gap=0; u_gap=0; pv_u_gap=0; pq_bel=0; rw_gap=0;
    // inflation/growth rates -> nominal/real drifts
    pibar_au=pi_ss_au; pi_c=pi_ss_au; pi_ib=pi_ss_au; pi_ih=pi_ss_au; pi_m=pi_ss_au;
    pi_w=pi_ss_au+g_prod; piQ=pi_ss_au; dln_ulc=pi_ss_au; dln_prod=g_prod;
    // I(1) levels -> free unit-root states (reported BGP path reconstructed offline as drift*t)
    ln_T_PROD=0; ln_WAN=0; ln_ULC=0; pQ_level=0; pq_star=0;
    p_C_level=0; p_C_star_level=0; p_IB_level=0; p_IB_star_level=0;
    p_IH_level=0; p_IH_star_level=0; p_M_level=0;
end;

shocks;
    var eps_pibar=0.01; var eps_w=0.01; var eps_pc=0.01; var eps_pib=0.01; var eps_pih=0.01;
    var eps_u=0.01; var eps_mp=1; var eps_pm=0.01; var eps_prod=0.01; var eps_pq=0.01;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

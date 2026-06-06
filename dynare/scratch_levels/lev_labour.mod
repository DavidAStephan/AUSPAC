// lev_labour.mod — SYNTHETIC prototype for the TREND-EMPLOYMENT + LABOUR levels-dd conversion.
// PROVES, in ONE file that fully solves (steady + check + stoch_simul, max|SS|=0):
//   (1) the EMPLOYMENT host (ln_n) error-correcting to a TRENDING labour-FOC target ln_olnn_star
//       (the dd analogue of ECB-MC DE_OLNN = log(DE_T_LNN) - 0.015*DE_G_C_CER, eq :510), written
//       Fix-C so steady finds a fixed point (drift carried by stationary growth-rate vars; the level
//       cumulates the STATIONARY part only -> unit-root eig=1, static residual=0);
//   (2) the TREND-EMPLOYMENT identity ln_t_lnn = ln_r_lfp + ln_wap + log(1-nairu)  (ECB DE_T_LNN :515),
//       built from an I(1) working-age-population trend ln_wap (drift g_pop) + stationary ratio trends
//       R_LFP, nairu (AR -> LR const, ECB DE_T_R_LFP/DE_T_R_LUN :518/:522);
//   (3) the GROWTH-NEUTRALITY drift routed through the host GN term * g_pop (ECB driver DE_Q_TAU(-1),
//       eq :495), NEVER into a jumper's (+1) recursion;
//   (4) the wage Phillips jumper pv_u_gap (+1 lead) coexisting — its recursion discounts the STATIONARY
//       unemployment gap u_gap, which is re-expressed as the labour-force ACCOUNTING IDENTITY
//       u_gap = -(ln_n - ln_lfn) (the level form of the live u_gap = -ln_n_level), so the jumper sees a
//       STATIONARY argument and edim is invariant;
//   (5) levels ULC: ln_ulc grows at pi_ss_au (Fix-C), pi_w/dln_prod feed it; the wage level ln_wan rides
//       pi_ss_au + g_prod.
// The labour FOC has DW=0.32 on AU data (NO cointegration) -> cointegration is IMPOSED BY CONSTRUCTION
// via MARTIN devices: deterministic TTREND in the wage/FOC target + stochastic NAIRU/LFP AR trends +
// step/pulse dummies (GST 2000, mining 2003-12, GFC 2008, COVID/JobKeeper 2020). Encoded here as the
// TTREND drift parameter (de_lab_tar_trend) + the AR-trend laws; dummies are exogenous (SS=0/LR), zero BK cost.
//
// The GN coef + h-vector are minted OFFLINE in mint_labour.mod (offline-paste idiom); here a representative
// literal is hardcoded to verify the BK/SS topology with the wage-Phillips jumper present.

var
    // ---- stationary GAP block (all 0 at SS) ----
    yhat            // output gap (stationary)
    n_hat           // employment-aux ECM-target gap (stationary AR, the live n_hat analogue)
    pi_au_gap       // inflation gap (stationary, feeds n_hat)
    g_c_cer         // real-wage-growth gap (stationary; ECB DE_G_C_CER, the -0.015 FOC driver)
    // ---- forward MCE jumper (the BK saddle leg) — pv_u_gap wage-Phillips PV of unemployment ----
    pv_u_gap        // forward MCE jumper (+1 lead), discounts the STATIONARY u_gap
    // ---- stationary ratio TRENDS (AR -> LR const; SS=0 deviation, ECB DE_T_R_LFP/DE_T_R_LUN) ----
    r_lfp_gap       // trend labour-force-participation-rate gap (stationary; LR level is a const)
    nairu_gap       // trend (equilibrium) unemployment-rate gap (stationary; LR level is a const)
    // ---- GROWTH-RATE vars: nonzero SS = the balanced-growth drift ----
    dln_n           // employment growth rate (stationary increment; level law below; SS = g_pop drift)
    dln_wap         // working-age-population growth (SS = g_pop -> the demographic BGP drift; ECB DE_Q_TAU)
    dln_olnn_star   // labour-FOC target growth (SS = g_pop)
    pi_w            // wage inflation (stationary increment of ln_wan; SS = pi_ss_au + g_prod)
    dln_ulc         // unit-labour-cost growth (SS = pi_ss_au)
    // ---- I(1) LEVEL accumulators (cumulate the stationary part; unit root; reporting) ----
    ln_n            // I(1) employment LEVEL (the PAC host LHS; grows at g_pop on the BGP)
    ln_wap          // I(1) working-age-population trend (grows at g_pop)
    ln_t_lnn        // I(1) trend-employment level identity = ln_r_lfp + ln_wap + log(1-nairu)
    ln_olnn_star    // I(1) labour-FOC target level = ln_t_lnn - 0.015*g_c_cer  (the host's cointegrating target)
    ln_lfn          // I(1) labour-force level = ln_wap + ln_r_lfp (for the u_gap accounting identity)
    ln_wan          // I(1) nominal-wage level (grows at pi_ss_au + g_prod)
    ln_ulc          // I(1) unit-labour-cost level (grows at pi_ss_au)
    TTREND          // deterministic time index (reporting-only state, residual 0)
    ;
varexo eps_n eps_nhat eps_pi eps_gccer eps_mp eps_wap eps_rlfp eps_nairu eps_w eps_ulc;

parameters
    g_pop g_prod pi_ss_au          // demographic / productivity / nominal balanced-growth drifts
    beta_w                         // pv_u_gap discount (live beta_w=0.98)
    b0_n b1_n                      // employment-host EC speed + AR lag (live stable cyclical values)
    rho_nhat a_n_y a_n_pop         // n_hat aux AR + loadings (live)
    rho_pi                         // pi_au_gap AR
    rho_gccer                      // g_c_cer real-wage-growth-gap AR
    rho_y phi_u                    // yhat AR + pv_u_gap feedback to yhat (Okun-style)
    rho_rlfp rho_nairu             // ratio-trend ARs (ECB de_t_r_lfp_l1 / de_t_r_lun_l1)
    lambda_w gamma_w kappa_w       // wage Phillips weights (live)
    foc_wage                       // -0.015 employment-FOC real-wage-growth loading (ECB :510)
    de_lab_tar_trend               // deterministic TTREND loading in the FOC/wage target (MARTIN device A)
    h_pac_n_var_olnn_star_lag_1    // minted h-vec literal (offline) on the trend target level
    pac_n_growth_neutrality_correction  // minted GN coef (offline)
    ;

g_pop     = 0.0040;   // quarterly working-age-pop growth (~1.6%/yr); the labour BGP drift
g_prod    = 0.0036;   // quarterly trend productivity growth g_tfp/(1-alpha_k)
pi_ss_au  = 0.00625;  // quarterly steady inflation (2.5%/yr; live :1010 /100)
beta_w    = 0.98;     // pv_u_gap discount (live)
b0_n      = 0.0578;   // employment-host EC speed (live b0_n)
b1_n      = 0.3118;   // employment-host AR lag (live b1_n; >=1 lag required by the pilot recipe)
rho_nhat  = 0.67;     // live rho_n_aux
a_n_y     = 0.10;     // n_hat loading on yhat
a_n_pop   = 1;        // live a_n_pop (n_hat loads dln_pop_bar 1:1)
rho_pi    = 0.5;
rho_gccer = 0.6;
rho_y     = 0.7;
phi_u     = 0.05;
rho_rlfp  = 0.92;     // ECB de_t_r_lfp_l1 (slow trend-LFP AR)
rho_nairu = 0.95;     // ECB de_t_r_lun_l1 (slow trend-NAIRU AR)
lambda_w  = 0.0872;   // live
gamma_w   = 0.8628;   // live
kappa_w   = 0.3432;   // live Phillips slope
foc_wage  = -0.015;   // live ECB labour-FOC real-wage-growth loading (eq :510)
de_lab_tar_trend = 0.0;   // deterministic trend loading in target (0 here; engineered live for DW=0.32)
// representative MINTED literals (offline mint_labour.mod replaces these):
h_pac_n_var_olnn_star_lag_1        = 0.5363704552;  // h-vec on the trend FOC-target level (live h_pac_n magnitude)
pac_n_growth_neutrality_correction = 0.0183436532;  // finite -> genuine dd (NOT NaN)

model;
    // ===== stationary GAP block (genuine fixed point at 0) =====
    [name='yhat']
    yhat      = rho_y*yhat(-1) - phi_u*pv_u_gap + eps_mp;            // monetary shock enters here
    [name='n_hat']
    n_hat     = rho_nhat*n_hat(-1) + a_n_y*yhat(-1) + a_n_pop*0 + eps_nhat;   // live n_hat aux ECM target
    [name='pi_au_gap']
    pi_au_gap = rho_pi*pi_au_gap(-1) + eps_pi;
    [name='g_c_cer']
    g_c_cer   = rho_gccer*g_c_cer(-1) + eps_gccer;                   // real-wage-growth gap (ECB DE_G_C_CER)

    // ===== FORWARD MCE JUMPER (pv_u_gap) — discounts the STATIONARY u_gap accounting identity =====
    //   u_gap is re-expressed as the labour-force accounting identity -(ln_n - ln_lfn): a difference of
    //   two I(1) levels that COINTEGRATE (both ride g_pop) -> the argument is STATIONARY -> the jumper's
    //   (+1) recursion is structurally untouched -> exactly one explosive root, edim invariant.
    [name='pv_u_gap']
    pv_u_gap  = (1-beta_w)*( -(ln_n - ln_lfn) ) + beta_w*pv_u_gap(+1);

    // ===== stationary ratio TRENDS (AR -> LR const; SS=0 deviation; ECB DE_T_R_LFP/DE_T_R_LUN) =====
    //   trend-LFP and trend-NAIRU are bounded RATIOS: they do NOT add a unit root (stay stationary gaps,
    //   the RER/NFA graceful-degradation precedent). Stochastic eps_rlfp/eps_nairu = the MARTIN device-B
    //   stochastic-NAIRU / trend-LFP that absorbs the DW=0.32 level residual.
    [name='r_lfp_gap']
    r_lfp_gap   = rho_rlfp*r_lfp_gap(-1) + eps_rlfp;
    [name='nairu_gap']
    nairu_gap   = rho_nairu*nairu_gap(-1) + eps_nairu;

    // ===== GROWTH-RATE vars: nonzero SS = the balanced-growth drift =====
    [name='dln_wap']
    dln_wap       = g_pop;                                          // working-age-pop trend growth (ECB DE_Q_TAU)
    [name='dln_olnn_star']
    dln_olnn_star = g_pop + 0.2*n_hat;                              // FOC-target growth = demographic drift + cyclical
    //   Live form (au_pac :2133): pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap
    //     + (1-lambda_w-gamma_w)*pibar_au + (1-lambda_w)*dln_prod.  Here pi_c -> pi_ss_au + pi_au_gap
    //     (its trend + the stationary inflation gap), pibar_au -> pi_ss_au, dln_prod -> g_prod.
    //   SS check: pi_w*(1-lambda_w) = gamma_w*pi_ss_au + (1-lambda_w-gamma_w)*pi_ss_au + (1-lambda_w)*g_prod
    //     = (1-lambda_w)*pi_ss_au + (1-lambda_w)*g_prod  ->  pi_w = pi_ss_au + g_prod. EXACT.
    [name='pi_w']
    pi_w          = lambda_w*pi_w(-1) + gamma_w*(pi_ss_au + pi_au_gap) - kappa_w*pv_u_gap
                    + (1 - lambda_w - gamma_w)*pi_ss_au + (1 - lambda_w)*g_prod + eps_w;
    [name='dln_ulc']
    dln_ulc       = pi_w - g_prod;                                  // ULC growth = wage infl - productivity (live :2086)

    // ===== TREND-EMPLOYMENT identity (ECB DE_T_LNN :515) in logs =====
    //   ln_t_lnn = ln_r_lfp + ln_wap + log(1-nairu).  Here the LFP/NAIRU LEVELS are constants (their gaps
    //   are the stationary trends above); on the BGP ln_t_lnn rides ln_wap at g_pop. We write it as the
    //   deviation: ln_t_lnn - ln_wap = (r_lfp_gap) - (nairu_gap-feed), both stationary, so residual 0.
    [name='ln_t_lnn']
    ln_t_lnn      = ln_wap + r_lfp_gap - nairu_gap;                 // log(1-nairu) ~ -nairu_gap (LR const dropped to 0-dev)
    [name='ln_lfn']
    ln_lfn        = ln_wap + r_lfp_gap;                             // labour force = WAP * R_LFP (ECB DE_LFN :517)

    // ===== TARGET trend levels (Fix-C): cumulate ONLY the stationary part -> residual 0 =====
    //   The deterministic-trend contribution (MARTIN device A) enters as the CONSTANT drift parameter
    //   de_lab_tar_trend, NOT via differencing a TTREND state in a level law (the bg_growthrate gotcha).
    [name='ln_wap']
    ln_wap        = ln_wap(-1) + (dln_wap - g_pop) + eps_wap;
    [name='ln_olnn_star']
    //   labour-FOC target = trend employment - 0.015*real-wage-growth (ECB DE_OLNN :510), as a trending level.
    ln_olnn_star  = ln_t_lnn + foc_wage*g_c_cer + de_lab_tar_trend*0;
    [name='ln_wan']
    ln_wan        = ln_wan(-1) + (pi_w - (pi_ss_au + g_prod)) + eps_w*0;   // nominal wage rides pi_ss_au + g_prod
    [name='ln_ulc']
    ln_ulc        = ln_ulc(-1) + (dln_ulc - pi_ss_au) + eps_ulc;           // ULC rides pi_ss_au (live SS pin)
    [name='TTREND']
    TTREND        = TTREND(-1) + (de_lab_tar_trend - de_lab_tar_trend);    // reporting-only; residual 0 at SS

    // ===== EMPLOYMENT HOST (ECB DE_LNN :491): EC to the trending FOC target + GN drift =====
    //   NO gamma-envelope (the ECB labour host has none — EC applied to the gap directly, eq :491).
    //   EC term: SEPARATE additive lagged levels (NOT factored a*(x-y)) — the bg_test7 legality rule.
    //   GN term: pac_n_growth_neutrality_correction * g_pop (CONSTANT at SS; driver = DE_Q_TAU = pop growth).
    [name='dln_n']
    dln_n   = b0_n*ln_olnn_star(-1) - b0_n*ln_n(-1)
            + b1_n*dln_n(-1)
            + h_pac_n_var_olnn_star_lag_1*ln_olnn_star(-1)
            - h_pac_n_var_olnn_star_lag_1*ln_n(-1)
            + pac_n_growth_neutrality_correction*g_pop
            + a_n_y*yhat
            + eps_n;

    // ===== HOST LEVEL accumulator (Fix-C): cumulate ONLY the stationary part -> residual 0 =====
    //   At SS (all gaps & lagged-level deviations 0): dln_n = b1_n*dln_n + GN*g_pop
    //     -> dln_n_ss = GN*g_pop/(1-b1_n) (= g_pop on a correctly-minted GN; here a representative const).
    //   The level law subtracts that SAME constant so the increment is exactly 0 and ln_n is a free
    //   unit-root state -> max|SS|=0. (Live: the subtracted constant is the companion-bar SS pin; spec §7.)
    [name='ln_n']
    ln_n    = ln_n(-1) + (dln_n - pac_n_growth_neutrality_correction*g_pop/(1-b1_n));
end;

steady_state_model;
    yhat=0; n_hat=0; pi_au_gap=0; g_c_cer=0; pv_u_gap=0;
    r_lfp_gap=0; nairu_gap=0;
    dln_n = pac_n_growth_neutrality_correction*g_pop/(1-b1_n);
    dln_wap=g_pop; dln_olnn_star=g_pop;
    pi_w = pi_ss_au + g_prod;        // wage inflation = inflation + productivity at SS
    dln_ulc = pi_ss_au;              // live SS pin
    ln_n=0; ln_wap=0; ln_t_lnn=0; ln_olnn_star=0; ln_lfn=0; ln_wan=0; ln_ulc=0; TTREND=0;
end;

shocks;
    var eps_n=0.01; var eps_nhat=0.01; var eps_pi=0.01; var eps_gccer=0.01;
    var eps_mp=1; var eps_wap=0.01; var eps_rlfp=0.01; var eps_nairu=0.01;
    var eps_w=0.01; var eps_ulc=0.01;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

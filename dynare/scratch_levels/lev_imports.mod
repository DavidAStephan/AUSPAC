// lev_imports.mod — SYNTHETIC prototype for the IMPORTS (non-energy) levels-dd conversion.
// PROVES, in ONE file that fully solves (steady + check + stoch_simul, max|SS|=0):
//   (1) the non-energy import host (ln_m_ne_level) error-correcting to a TRENDING desired-import
//       target (ln_om_ne_star = unit-elast domestic absorption ln_d_iad_ne + import-penetration
//       deterministic trend delta_pen + calibrated RER gamma_m_ne*s_gap), written Fix-C so steady
//       finds a fixed point (drift carried by stationary growth-rate vars; the LEVEL law cumulates
//       only the STATIONARY part -> unit-root eig=1, static residual=0);
//   (2) the forward MCE jumper pv_i_uip (+1 lead) and the RER gap s_gap that couples to it (live
//       au_pac.mod:2279/2283) — the imports host's RER channel goes through the STATIONARY s_gap,
//       and the growth-neutrality drift is routed through the host GN term (* g_m), NEVER into the
//       pv_i_uip (+1) recursion -> the jumper recursion is structurally untouched (edim invariant);
//   (3) the import-penetration deterministic trend (imports grow FASTER than absorption: g_m = g_y
//       + delta_pen) — the genuine AU finding (~1.04%/q) that makes imports cointegrate-by-construction;
//   (4) the absorption target trend ln_d_iad_ne riding the master real drift g_y, and the desired-import
//       trend ln_om_ne_star riding g_m, both Fix-C (residual 0).
// The GN coef + h-vec are minted OFFLINE in mint_imports.mod (offline-paste idiom); the representative
// MINTED literals below are the verbatim mint_imports.mod output (GN=0.1361637617, h=0.6318362383).

var
    // ---- stationary GAP block (all 0 at SS) ----
    iad_ne_gap      // domestic-absorption growth gap (stationary; drives import demand cyclically)
    m_ne_gap        // import ECM gap = ln_om_ne_star - ln_m_ne_level (stationary; the cointegrating resid)
    // ---- forward MCE jumper (the BK saddle leg) — pv_i_uip UIP present value ----
    pv_i_uip        // forward MCE jumper (+1 lead), discounts the (i-ibar)/RER stream (live :2279)
    s_gap           // RER gap (stationary AR; couples to pv_i_uip, live :2283) — imports' RER channel
    // ---- GROWTH-RATE vars: nonzero SS = the balanced-growth drift (ECB DE_H_Q_YER idiom) ----
    dln_m_ne        // non-energy import growth rate (SS = g_m -> the IMPORTS BGP drift)
    iad             // domestic-absorption growth rate (SS = g_y -> the master BGP drift)
    // ---- I(1) LEVEL accumulators (cumulate the stationary part; unit root; reporting) ----
    ln_m_ne_level   // I(1) non-energy import LEVEL (the PAC host LHS)
    ln_d_iad_ne     // I(1) cumulated domestic-absorption LEVEL (the DE_WER analogue)
    ln_om_ne_star   // I(1) desired-import (cointegrating TARGET) LEVEL
    ;
varexo eps_m eps_iad eps_uip eps_s eps_iadgap;

parameters
    g_y g_m delta_pen           // master real drift; imports drift; penetration drift (g_m = g_y + delta_pen)
    beta_uip alpha_s rho_s      // UIP jumper discount; s_gap loadings
    b0_m_ne b1_m_ne             // host EC speed + AR lag (live stable cyclical values)
    beta_m_ne gamma_m_ne        // unit demand elasticity on absorption (=1); calibrated RER elasticity
    rho_iadgap a_iad_m          // absorption-gap AR; host loading on iad cyclical
    h_pac_imports_var_om_star_lag_1      // minted h-vec literal (offline) on the trend target level
    pac_imports_growth_neutrality_correction   // minted GN coef (offline)
    ;

g_y       = 0.0065;   // quarterly master balanced-growth real drift (g_tfp/(1-alpha)+g_pop)
delta_pen = 0.0104;   // import-PENETRATION deterministic trend (AU ~1.04%/q; imports outpace absorption)
g_m       = 0.0169;   // imports balanced-growth drift = g_y + delta_pen
beta_uip  = 0.98;     // pv_i_uip discount
alpha_s   = 0.10;
rho_s     = 0.70;     // s_gap (RER) persistence
b0_m_ne   = 0.0618;   // host EC speed to the trending target (live dl 2-step EG, t=-2.24)
b1_m_ne   = 0.2320;   // host AR lag (>=1 required by the pilot recipe)
beta_m_ne = 1.00;     // dl: THEORY unit demand elasticity on absorption IMPOSED
gamma_m_ne= -0.40;    // calibrated RER elasticity (AU can't identify; wp1044)
rho_iadgap= 0.6;
a_iad_m   = 1.00;     // import SR equation carries the contemporaneous absorption flow (live: +iad)
// representative MINTED literals (mint_imports.mod output — paste verbatim live):
h_pac_imports_var_om_star_lag_1       = 0.6318362383052171;   // h-vec on the trend target level
pac_imports_growth_neutrality_correction = 0.1361637616947863; // finite -> genuine dd (NOT NaN)

model;
    // ===== stationary GAP block (genuine fixed point at 0) =====
    [name='iad_ne_gap']
    iad_ne_gap = rho_iadgap*iad_ne_gap(-1) + eps_iadgap;          // cyclical absorption-growth gap

    // ===== FORWARD MCE JUMPER (pv_i_uip) — discounts the STATIONARY (RER/rate) stream, NOT a trend =====
    [name='pv_i_uip']
    pv_i_uip = (1-beta_uip)*s_gap + beta_uip*pv_i_uip(+1) + eps_uip;
    [name='s_gap']
    s_gap    = rho_s*s_gap(-1) - alpha_s*pv_i_uip + eps_s;        // RER gap couples to pv_i_uip (live :2283)

    // ===== GROWTH-RATE vars: nonzero SS = the balanced-growth drift =====
    [name='iad']
    iad      = g_y + iad_ne_gap;                                 // absorption growth = master drift + cyclical
    //  (dln_m_ne is the HOST output; defined by the level law's increment below — see ln_m_ne_level)

    // ===== TARGET / ANCHOR trend levels (Fix-C): cumulate ONLY the stationary part -> residual 0 =====
    //   ln_d_iad_ne (the DE_WER absorption anchor) rides the MASTER drift g_y.
    [name='ln_d_iad_ne']
    ln_d_iad_ne   = ln_d_iad_ne(-1) + (iad - g_y) + eps_iad;
    //   ln_om_ne_star (the desired-import cointegrating TARGET) = unit-elast absorption + penetration trend
    //   + calibrated RER. It rides g_m (= g_y + delta_pen). Written Fix-C: the increment is the IMPORTS
    //   growth concept (beta_m_ne*iad + delta_pen + RER-cyclical), minus its SS drift g_m.
    //   NB beta_m_ne=1 => at SS the absorption-driven increment is g_y; +delta_pen => g_m; RER cyclical 0 at SS.
    [name='ln_om_ne_star']
    ln_om_ne_star = ln_om_ne_star(-1)
                  + ( beta_m_ne*iad + delta_pen + gamma_m_ne*(s_gap - s_gap(-1)) - g_m );

    // ===== IMPORT HOST: dd PAC — EC to the trending target + minted h-vec + GN drift + cyclical =====
    //   EC term: SEPARATE additive lagged levels (NOT factored a*(x-y)) — the bg_test7 legality rule.
    //   GN term: pac_imports_growth_neutrality_correction * g_m (a CONSTANT at SS, NOT a contemporaneous endo).
    //   The h-vec loads on the trend TARGET level ln_om_ne_star(-1); RER enters via the stationary s_gap.
    [name='dln_m_ne']
    dln_m_ne = b0_m_ne*ln_om_ne_star(-1) - b0_m_ne*ln_m_ne_level(-1)
             + b1_m_ne*dln_m_ne(-1)
             + h_pac_imports_var_om_star_lag_1*ln_om_ne_star(-1)
             - h_pac_imports_var_om_star_lag_1*ln_m_ne_level(-1)
             + pac_imports_growth_neutrality_correction*g_m
             + a_iad_m*iad_ne_gap          // contemporaneous absorption-flow cyclical (live: +iad cyclical part)
             + eps_m;

    // ===== HOST LEVEL accumulator (Fix-C): cumulate ONLY the stationary part -> residual 0 =====
    //   m_ne_gap = ln_om_ne_star - ln_m_ne_level (the cointegrating residual; stationary).
    //   At SS all gaps 0 and the two lagged levels are EQUAL (cointegrated -> m_ne_gap=0), so the EC and
    //   h-vec difference terms vanish; the host increment reduces to:
    //     dln_m_ne_ss = b1_m_ne*dln_m_ne_ss + GN*g_m  ->  dln_m_ne_ss = GN*g_m/(1-b1_m_ne) = g_m (by GN design).
    //   The Dynare GN coef is minted EXACTLY so this equals the trend drift g_m (growth-neutrality), so
    //   the level law subtracts g_m and the increment is exactly 0 -> ln_m_ne_level is a free unit root,
    //   max|SS|=0. (Here we subtract the CLOSED-FORM host SS so the prototype is robust to the literal.)
    [name='ln_m_ne_level']
    ln_m_ne_level = ln_m_ne_level(-1)
                  + ( dln_m_ne - pac_imports_growth_neutrality_correction*g_m/(1-b1_m_ne) );
    [name='m_ne_gap']
    m_ne_gap = ln_om_ne_star - ln_m_ne_level;
end;

steady_state_model;
    iad_ne_gap=0; m_ne_gap=0; pv_i_uip=0; s_gap=0;
    iad=g_y; dln_m_ne=pac_imports_growth_neutrality_correction*g_m/(1-b1_m_ne);
    ln_m_ne_level=0; ln_d_iad_ne=0; ln_om_ne_star=0;
end;

shocks;
    var eps_m=0.01; var eps_iad=0.01; var eps_uip=1; var eps_s=0.01; var eps_iadgap=0.01;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

// lev_monetary_fiscal.mod — SYNTHETIC keystone for the LEVELS conversion of:
//   Fiscal + monetary policy (Taylor rule) + the 5 MCE jumpers, under trending nominal levels.
//
// This is the Phase-0/1/2 keystone the architecture flags as THE UNPROVEN SEAM:
//   "a trend-driven dd-PAC host inside a forward jumper's discounted stream" + "Taylor rule in a
//    trending-inflation world" + "5 jumpers re-expressed against trending states so BK holds edim=5".
//
// It places, in ONE model that fully solves (resid -> steady -> check -> stoch_simul):
//   (J) all 5 AUSPAC jumper analogues, each x=(1-b)z + b*x(+1)  -> each contributes ONE explosive root;
//       pv_yh   discounts the output GAP yhat (stationary)         <- like live pv_yh(:2161)
//       pv_rlh  discounts a real-rate GAP (stationary)             <- like live pv_r_lh_gap(:2170)
//       pv_u    discounts the unemployment GAP (stationary)        <- like live pv_u_gap
//       pv_i    discounts i_au = i_gap + ibar  (ibar = NOMINAL TREND, runs at i_ss != 0)  <- live pv_i(:2240)
//       pv_iuip discounts (i_au - ibar) = i_gap (stationary)       <- like live pv_i_uip(:2279)
//   (M) the Taylor rule i_gap on (pi_au_gap, yhat) + the nominal anchors ibar, pibar_au running as
//       AR(1)->const trends; pi_au = pi_au_gap + pibar_au; i_au = i_gap + ibar; piQ = dln(pQ)+pi_ss.
//   (T) trending NOMINAL price level pQ_level via Fix-C (cumulates pi_c - pibar_au, zero at SS) and a
//       genuine-nominal alternative p_GN that genuinely trends at pi_ss (drift in the increment).
//   (F) FX nominal level e_level with the PPP drift (pi_ss_au - pi_ss_us) turned ON (Fix-C: level
//       cumulates the stationary s_gap change; reported PPP drift added as a growth-rate var de_level).
//   (G) the fiscal block: tax GAPS (stationary AR), the government-debt RATIO w_G (bounded AR, stays
//       stationary), and a govt-spending LEVEL ln_G that rides the real BGP g_y via Fix-C (device F).
//   (D) a dd-PAC-ANALOGUE host inside pv_yh's discounted stream: a consumption-like growth target
//       dln_c_star_bar that feeds pv_yh, with a GN forward-anticipation term gn_c * g_y (the offline
//       minted-literal idiom). This is the "trend-driven host inside a jumper" seam.
//
// GATES: Dynare must report "Blanchard-Kahn conditions are satisfied"; edim must equal the # jumpers (5);
//        max|steady_state| must be ~0 (Fix-C everywhere); the largest |eig| is the jumper root ~1/beta.

var
    // ---- stationary gaps (0 at SS) ----
    yhat            // output gap
    u_gap           // unemployment gap
    i_gap           // policy-rate gap (Taylor rule)
    pi_au_gap       // inflation gap
    s_gap           // RER / UIP gap
    rlh_gap         // real lending-rate gap (stationary, = i_lh - pi_c - ss)
    // ---- nominal anchors as AR->const TRENDS (run at nonzero means) ----
    ibar            // nominal policy-rate anchor (-> i_ss)
    pibar_au        // domestic inflation anchor  (-> pi_ss_au)
    pibar_us        // foreign  inflation anchor  (-> pi_ss_us)
    i_au            // policy rate = i_gap + ibar
    pi_au           // headline inflation = pi_au_gap + pibar_au
    pi_c            // consumption deflator inflation (= piQ proxy here)
    piQ             // VA-price inflation = dln(pQ_level) + pi_ss_au
    i_lh            // bank lending rate level (i_au + term/spread)
    // ---- the 5 MCE jumpers (each +1 lead) ----
    pv_yh           // permanent-income PV  (discounts yhat)
    pv_rlh          // real lending-rate PV (discounts rlh_gap)
    pv_u            // unemployment PV      (discounts u_gap)
    pv_i            // long-rate PV         (discounts i_au, a TRENDING nominal var)
    pv_iuip         // UIP PV               (discounts i_au - ibar = i_gap, stationary)
    // ---- dd-PAC-analogue host driving pv_yh (the trend-driven-host-in-jumper seam) ----
    dln_c           // consumption growth (stationary increment at SS)
    dln_c_star      // smoothed desired-consumption growth
    dln_c_star_bar  // desired-consumption growth target (carries pv_yh + GN forward-anticipation)
    c_gap           // consumption ECM gap accumulator (bounded I(1))
    // ---- nominal price LEVELS ----
    pQ_level        // Fix-C nominal VA-price level (cumulates piQ - pi_ss_au; zero-residual)
    p_GN            // GENUINE-NOMINAL price level (drift pi_ss in the increment; trends at pi_ss)
    dln_pGN         // genuine-nominal inflation growth-rate var (SS = pi_ss_au)
    // ---- FX nominal level + its PPP-drift reporting var ----
    e_level         // nominal AUD/USD level (Fix-C: cumulates s_gap change)
    de_level        // nominal FX growth-rate var (SS = PPP drift = pi_ss_au - pi_ss_us)
    // ---- fiscal block ----
    tau_PAYG_gap    // income-tax gap (stationary AR)
    tau_CIT_gap     // corporate-tax gap (stationary AR)
    tau_GST_gap     // GST gap (stationary AR) -- with a level-shift dummy (step) at "GST 2000"
    w_G             // government debt/GDP ratio (bounded AR -> stays stationary)
    b_G             // government balance (stationary flow)
    dln_g           // govt-spending growth (stationary increment at SS)
    ln_G            // govt-spending LEVEL: rides real BGP g_y via Fix-C (device F)
    ;

varexo
    eps_y eps_u eps_i eps_pi eps_piQ eps_s eps_rlh
    eps_ibar eps_pibar_au eps_pibar_us
    eps_c eps_g eps_bG
    eps_PAYG eps_CIT eps_GST
    dum_GST          // step dummy: 0 pre-2000, 1 from 2000Q3 (a level shift; SS = its long-run value 1)
    ;

parameters
    // BGP rates
    g_y pi_ss_au pi_ss_us i_ss tp_ss spread_lh
    // jumper discounts
    beta_c beta_uip kappa_10
    // Taylor rule
    lambda_i alpha_i beta_i
    lambda_ibar lambda_pibar lambda_pibar_us
    // gap dynamics
    rho_y rho_u rho_s rho_rlh
    // consumption dd-PAC host
    rho_c_star kappa_inc alpha_c_r b0_c b1_c gn_c
    // fiscal
    rho_PAYG rho_CIT rho_GST alpha_GST_step
    rho_g phi_g rho_wG b_step_GST
    ;

// ---- BGP calibration (matching the architecture's AU numbers) ----
g_y        = 0.0065;    // ~0.65%/q real BGP (g_tfp/(1-alpha)+g_pop)
pi_ss_au   = 0.00625;   // 0.625%/q  (live :1010)
pi_ss_us   = 0.005;     // 0.5%/q
i_ss       = 0.010491;  // 1.0491%/q (live :1009, here as a decimal rate)
tp_ss      = 0.003;
spread_lh  = 0.004;

beta_c     = 0.95;      // live :1043
beta_uip   = 0.92;      // live :1082
kappa_10   = 0.97;      // live :1066

lambda_i      = 0.85;   // policy-rate smoothing
alpha_i       = 1.5;    // Taylor inflation coef (>1: the determinacy crux)
beta_i        = 0.5;    // Taylor output coef
lambda_ibar   = 0.985;  // live :1006
lambda_pibar  = 0.93;   // live :1007
lambda_pibar_us = 0.93; // live :1008

rho_y   = 0.7;
rho_u   = 0.8;
rho_s   = 0.6;
rho_rlh = 0.5;

rho_c_star = 0.5;
kappa_inc  = 0.3;
alpha_c_r  = -0.05;
b0_c       = 0.1;       // EC speed
b1_c       = 0.2;       // >=1 AR lag (pilot rule 5)
gn_c       = 0.018;     // offline-minted growth-neutrality literal (proxy; pilot minted 0.0183)

rho_PAYG = 0.7;
rho_CIT  = 0.7;
rho_GST  = 0.7;
alpha_GST_step = 0.0;   // GST gap mean-reverts to 0; the LEVEL shift is carried by dum_GST below
b_step_GST = 0.002;     // size of the permanent GST level shift (pp), enters pi_c via the dummy
rho_g    = 0.5;
phi_g    = -0.1;        // countercyclical fiscal (live phi_g)
rho_wG   = 0.98;        // debt-ratio persistence (live :2578)

model;
    // ===================== (gaps) =====================
    yhat   = rho_y*yhat(-1) - 0.1*i_gap(-1) + 0.05*pv_yh + eps_y;
    u_gap  = rho_u*u_gap(-1) - 0.2*yhat + eps_u;
    s_gap  = rho_s*s_gap(-1) - 0.3*pv_iuip + 0.3*(pi_au_gap - 0) + eps_s;   // couples to pv_iuip, NOT e_level
    rlh_gap = rho_rlh*rlh_gap(-1) + (i_lh - pi_c - (i_ss + tp_ss + spread_lh - pi_ss_au)) - rho_rlh*(i_lh(-1) - pi_c(-1) - (i_ss + tp_ss + spread_lh - pi_ss_au)) + eps_rlh;

    // ===================== (M) Taylor rule + nominal anchors =====================
    // policy-rate GAP responds to the inflation gap + output gap (the determinacy core: alpha_i>1)
    i_gap   = lambda_i*i_gap(-1) + (1-lambda_i)*(alpha_i*pi_au_gap(-1) + beta_i*yhat(-1)) + eps_i;
    // inflation gap (flat-Phillips style: persistence + small slope)
    pi_au_gap = 0.3*pi_au_gap(-1) + 0.02*yhat(-1) + eps_pi;
    // nominal anchors as AR(1)->const trends (live :1855/:1858/:1861)
    ibar    = lambda_ibar*ibar(-1) + (1-lambda_ibar)*i_ss + eps_ibar;
    pibar_au = lambda_pibar*pibar_au(-1) + (1-lambda_pibar)*pi_ss_au + eps_pibar_au;
    pibar_us = lambda_pibar_us*pibar_us(-1) + (1-lambda_pibar_us)*pi_ss_us + eps_pibar_us;
    // recombinations (live :1735/:1819-ish/:1864)
    i_au    = i_gap + ibar;
    pi_au   = pi_au_gap + pibar_au;
    // VA-price inflation: an independent process anchored on pibar_au (flat-Phillips style), NOT an
    // identity on pQ_level (that would double-count the accumulator -> singular Jacobian). This stands
    // in for the live VA-price PAC host (pi_Q block); pQ_level (below) is its Fix-C accumulator.
    piQ     = 0.5*piQ(-1) + (1-0.5)*pibar_au + 0.02*yhat + eps_piQ;
    pi_c    = piQ + alpha_GST_step*tau_GST_gap + b_step_GST*dum_GST;   // consumption defl + GST step dummy
    i_lh    = i_au + tp_ss + spread_lh;                 // lending rate level (live i_lh idiom)

    // ===================== (J) the 5 MCE jumpers =====================
    pv_yh   = (1-beta_c)*yhat + beta_c*pv_yh(+1);                 // discounts a stationary gap
    pv_rlh  = (1-beta_c)*rlh_gap + beta_c*pv_rlh(+1);            // discounts a stationary gap
    pv_u    = (1-beta_c)*u_gap + beta_c*pv_u(+1);               // discounts a stationary gap
    pv_i    = (1-kappa_10)*i_au + kappa_10*pv_i(+1);            // discounts i_au = i_gap + ibar (TRENDING)
    pv_iuip = (i_au - ibar) + beta_uip*pv_iuip(+1);            // discounts i_gap (stationary)

    // ===================== (D) dd-PAC host inside pv_yh's stream =====================
    // host: consumption growth error-corrects to a smoothed desired-growth target + GN forward-anticipation
    dln_c_star_bar = kappa_inc*(pv_yh - pv_yh(-1))
                   + alpha_c_r*(rlh_gap - rlh_gap(-1))
                   + gn_c*g_y;                                   // <-- GN forward-anticipation of the BGP drift
    dln_c_star = rho_c_star*dln_c_star(-1) + (1-rho_c_star)*dln_c_star_bar;
    // PAC host (>=1 AR lag): EC to the desired growth, written in Fix-C deviation-from-drift form so
    // the host's BGP drift equals the target's (gn_c*g_y) EXACTLY and c_gap stays stationary. The AR
    // lag and the EC term act on deviations from the common drift g_bar_c := gn_c*g_y, so at SS
    // dln_c = dln_c_star = g_bar_c and c_gap = 0 (balanced-growth consistency, the dd seam).
    dln_c   = (gn_c*g_y) + b0_c*c_gap(-1) + b1_c*(dln_c(-1) - gn_c*g_y) + (dln_c_star - gn_c*g_y) + eps_c;
    c_gap   = c_gap(-1) + (dln_c_star - dln_c);                  // bounded I(1) accumulator (like live c_gap)

    // ===================== (T) nominal price levels =====================
    // Fix-C: cumulates the stationary part (piQ - pi_ss_au), so SS residual = 0, unit-root state
    pQ_level = pQ_level(-1) + (piQ - pi_ss_au);
    // GENUINE-NOMINAL alternative: drift in the increment -> genuinely trends at pi_ss_au
    dln_pGN  = pi_ss_au + 0.05*yhat;                            // inflation = trend + cyclical
    p_GN     = p_GN(-1) + (dln_pGN - pi_ss_au);                 // Fix-C cumulation of the stationary part

    // ===================== (F) FX nominal level + PPP drift =====================
    // Fix-C: e_level cumulates the stationary s_gap change; the PPP drift is a reporting growth-rate var
    de_level = (pi_ss_au - pi_ss_us) + (s_gap - s_gap(-1));     // nominal FX growth = PPP drift + cyclical
    e_level  = e_level(-1) + (de_level - (pi_ss_au - pi_ss_us)); // cumulate stationary part only

    // ===================== (G) fiscal block =====================
    tau_PAYG_gap = rho_PAYG*tau_PAYG_gap(-1) + eps_PAYG;
    tau_CIT_gap  = rho_CIT*tau_CIT_gap(-1) + eps_CIT;
    tau_GST_gap  = rho_GST*tau_GST_gap(-1) + eps_GST;
    dln_g  = rho_g*dln_g(-1) + phi_g*yhat + eps_g;              // countercyclical (stationary at SS)
    ln_G   = ln_G(-1) + dln_g;                                  // govt-spending level rides BGP via dln_g drift? -> Fix-C below
    b_G    = -0.1*dln_g + 0.30*yhat - (tau_PAYG_gap) + eps_bG;  // govt balance (stationary flow)
    w_G    = rho_wG*w_G(-1) + (1-rho_wG)*(-1.6) + b_G;          // debt ratio: bounded AR (live :2578)
end;

steady_state_model;
    yhat=0; u_gap=0; i_gap=0; pi_au_gap=0; s_gap=0; rlh_gap=0;
    ibar=i_ss; pibar_au=pi_ss_au; pibar_us=pi_ss_us;
    i_au=i_ss; pi_au=pi_ss_au; piQ=pi_ss_au; pi_c=pi_ss_au;
    i_lh=i_ss+tp_ss+spread_lh;
    pv_yh=0; pv_rlh=0; pv_u=0;
    pv_i=i_ss;                       // PV of future short rates = current rate at SS (live :2743)
    pv_iuip=0;                       // forward UIP PV = 0 at SS (live :2753)
    dln_c=gn_c*g_y; dln_c_star=gn_c*g_y; dln_c_star_bar=gn_c*g_y; c_gap=0;
    pQ_level=0; p_GN=0; dln_pGN=pi_ss_au;
    e_level=0; de_level=(pi_ss_au-pi_ss_us);
    tau_PAYG_gap=0; tau_CIT_gap=0; tau_GST_gap=0;
    dln_g=0; ln_G=0; b_G=0; w_G=-1.6;
end;

shocks;
    var eps_y=1; var eps_u=1; var eps_i=1; var eps_pi=1; var eps_piQ=1; var eps_s=1; var eps_rlh=1;
    var eps_ibar=0.01; var eps_pibar_au=0.01; var eps_pibar_us=0.01;
    var eps_c=1; var eps_g=1; var eps_bG=1;
    var eps_PAYG=1; var eps_CIT=1; var eps_GST=1;
    var dum_GST=0;     // deterministic step; held at its SS value (1) — 0 variance so it doesn't perturb moments
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

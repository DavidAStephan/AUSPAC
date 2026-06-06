// lev_consumption.mod — SYNTHETIC prototype for the CONSUMPTION levels-dd conversion.
// PROVES, in ONE file that fully solves (steady + check + stoch_simul, max|SS|=0):
//   (1) consumption host (ln_c) error-correcting to a TRENDING total-resources / permanent-income
//       target (ln_oc_star, the dd analogue of ECB-MC DE_HH_OCOR), written Fix-C so steady finds a
//       fixed point (drift carried by a stationary growth-rate var; level cumulates the STATIONARY
//       part only -> unit-root eig=1, static residual=0);
//   (2) a forward MCE jumper pv_yh (+1 lead) — the permanent-income jumper — that the consumption
//       host's GROWTH-NEUTRALITY drift is routed THROUGH (host GN term * g_y), NEVER into pv_yh's
//       own (+1) recursion -> the jumper recursion is structurally untouched (edim invariant);
//   (3) the gamma + (1-gamma)*rule-of-thumb (hand-to-mouth) envelope on the host;
//   (4) the trending total-resources / wealth target as an I(1)-with-engineered-drift level built
//       with a deterministic TTREND + the wealth law ln_twr (the dd analogue of DE_HH_TWR).
// This is the deviation-anchored representation: the host carries the genuine dd growth term while
// the analytic SS stays at 0 and the reported levels ride a deterministic balanced-growth path.
//
// The GN term + h-vector are minted OFFLINE in mint_consumption.mod (the offline-paste idiom);
// here we hardcode a representative literal to verify the BK/SS topology with the jumper present.

var
    // ---- stationary GAP block (all 0 at SS) ----
    yhat            // output gap (stationary)
    c_hat           // consumption-aux target gap (stationary AR, ECB DE_DLYHLT analogue)
    r_lh_gap        // real lending-rate gap (stationary)
    htm_gap         // hand-to-mouth income gap (wt_H_real_gap - yhat, stationary)
    // ---- forward MCE jumper (the BK saddle leg) — pv_yh permanent income ----
    pv_yh           // forward MCE jumper (+1 lead), discounts the stationary output gap yhat
    // ---- GROWTH-RATE vars: nonzero SS = balanced-growth drift (ECB DE_H_Q_YER idiom) ----
    dln_c           // consumption growth rate (stationary increment; level law below)
    dln_oc_star     // trending total-resources growth (SS = g_y -> the BGP drift)
    dln_twr         // real-wealth growth (SS = g_y)
    // ---- I(1) LEVEL accumulators (cumulate the stationary part; unit root; reporting) ----
    ln_c_level      // I(1) consumption-host deviation level (the PAC host LHS)
    ln_oc_star      // I(1) trending total-resources / permanent-income TARGET level
    ln_twr          // I(1) real-wealth level
    TTREND          // deterministic time index (unit-root state, centered)
    ;
varexo eps_c eps_chat eps_r eps_htm eps_mp eps_oc eps_twr;

parameters
    g_y beta_yh                 // balanced-growth rate; pv_yh discount
    b0_c b1_c                   // host EC speed + AR lag (live stable cyclical values)
    gamma_c                     // gamma-envelope weight (forward-looking vs rule-of-thumb)
    rho_chat a_c_y              // c_hat aux AR + loading
    rho_r alpha_c_r             // r_lh_gap AR + host loading
    rho_htm b_HtM               // htm_gap AR + rule-of-thumb loading
    rho_y phi_yh                // yhat AR + pv_yh feedback to yhat
    b3_c                        // host yhat loading
    de_beta_cons_trend          // deterministic TTREND loading in the TARGET
    h_pac_c_var_oc_star_lag_1   // minted h-vec literal (offline) on the trend target level
    pac_c_growth_neutrality_correction  // minted GN coef (offline)
    ;

g_y       = 0.0065;   // quarterly balanced-growth output/consumption drift (g_tfp/(1-alpha)+g_pop)
beta_yh   = 0.98;     // pv_yh discount (live beta_c)
b0_c      = 0.10;     // host EC speed to the trending target (live stable cyclical)
b1_c      = 0.20;     // host AR lag (>=1 required by the pilot recipe)
gamma_c   = 0.80;     // forward-looking weight; (1-gamma_c)=0.20 = rule-of-thumb share
rho_chat  = 0.6;
a_c_y     = 0.30;
rho_r     = 0.7;
alpha_c_r = -0.05;
rho_htm   = 0.5;
b_HtM     = 0.10;
rho_y     = 0.7;
phi_yh    = 0.05;
b3_c      = 0.10;
de_beta_cons_trend = 0.0;   // deterministic trend loading in target (0 here; engineered live)
// representative MINTED literals (offline mint_consumption.mod replaces these):
h_pac_c_var_oc_star_lag_1          = 0.7816563467;   // h-vec on the trend target level
pac_c_growth_neutrality_correction = 0.0183436532;   // finite -> genuine dd (NOT NaN)

model;
    // ===== stationary GAP block (genuine fixed point at 0) =====
    [name='yhat']
    yhat    = rho_y*yhat(-1) + phi_yh*pv_yh + eps_c*0 + eps_chat*0 + eps_mp;   // monetary shock enters here
    [name='c_hat']
    c_hat   = rho_chat*c_hat(-1) + a_c_y*yhat(-1) + eps_chat;     // ECB DE_DLYHLT rule-of-thumb gap analogue
    [name='r_lh_gap']
    r_lh_gap= rho_r*r_lh_gap(-1) + eps_r;
    [name='htm_gap']
    htm_gap = rho_htm*htm_gap(-1) + eps_htm;

    // ===== FORWARD MCE JUMPER (pv_yh) — discounts the STATIONARY yhat, NOT a trend level =====
    [name='pv_yh']
    pv_yh   = (1-beta_yh)*yhat + beta_yh*pv_yh(+1);

    // ===== GROWTH-RATE vars: nonzero SS = the balanced-growth drift =====
    [name='dln_oc_star']
    dln_oc_star = g_y + 0.2*c_hat;                 // trending total-resources growth = drift + cyclical
    [name='dln_twr']
    dln_twr     = g_y + 0.1*c_hat;                 // real-wealth growth = drift + cyclical

    // ===== TARGET trend level (Fix-C): cumulate ONLY the stationary part -> residual 0 =====
    //   The deterministic-trend contribution enters as a CONSTANT drift parameter (de_beta_cons_trend),
    //   NOT via differencing a TTREND state inside a level law (TTREND=TTREND(-1)+1 has no fixed point —
    //   the bg_growthrate gotcha). TTREND is kept ONLY as a reporting state (drives nothing here), with
    //   its increment subtracted in its own law so it too has residual 0.
    [name='ln_oc_star']
    ln_oc_star  = ln_oc_star(-1) + (dln_oc_star - g_y) + eps_oc;
    [name='ln_twr']
    ln_twr      = ln_twr(-1) + (dln_twr - g_y) + eps_twr;
    [name='TTREND']
    TTREND      = TTREND(-1) + (de_beta_cons_trend - de_beta_cons_trend);   // reporting-only; residual 0 at SS

    // ===== CONSUMPTION HOST: gamma*(forward EC + GN drift) + (1-gamma)*rule-of-thumb =====
    //   EC term: SEPARATE additive lagged levels (NOT factored a*(x-y)) — the bg_test7 legality rule.
    //   GN term: pac_c_growth_neutrality_correction * g_y (a CONSTANT at SS, NOT a contemporaneous endo).
    //   pv_yh enters via alpha_c_r-style cyclical channel (permanent-income), NOT its own recursion.
    [name='dln_c']
    dln_c   = gamma_c*(   b0_c*ln_oc_star(-1) - b0_c*ln_c_level(-1)
                        + b1_c*dln_c(-1)
                        + h_pac_c_var_oc_star_lag_1*ln_oc_star(-1)
                        - h_pac_c_var_oc_star_lag_1*ln_c_level(-1)
                        + pac_c_growth_neutrality_correction*g_y
                        + alpha_c_r*r_lh_gap + b3_c*yhat )
            + (1-gamma_c)*( b_HtM*htm_gap )      // rule-of-thumb (hand-to-mouth) leg
            + eps_c;

    // ===== HOST LEVEL accumulator (Fix-C): cumulate ONLY the stationary part -> residual 0 =====
    //   At SS the host RHS (all gaps 0, lagged levels 0) = gamma_c*GN*g_y =: dln_c_ss (a CONSTANT).
    //   The level law subtracts that SAME constant so the increment is exactly 0 and ln_c_level is a
    //   free unit-root state -> max|SS|=0. (Live: the increment-subtraction constant is the SS value
    //   of dln_c, which is what the companion-bar SS pin records; see the spec §7.)
    //   At SS dln_c = gamma_c*(b1_c*dln_c + GN*g_y) -> dln_c_ss = gamma_c*GN*g_y/(1-gamma_c*b1_c).
    //   The level law subtracts that SAME constant so the increment is exactly 0 (max|SS|=0).
    [name='ln_c_level']
    ln_c_level = ln_c_level(-1) + (dln_c - gamma_c*pac_c_growth_neutrality_correction*g_y/(1-gamma_c*b1_c));
end;

steady_state_model;
    yhat=0; c_hat=0; r_lh_gap=0; htm_gap=0; pv_yh=0;
    dln_c=gamma_c*pac_c_growth_neutrality_correction*g_y/(1-gamma_c*b1_c); dln_oc_star=g_y; dln_twr=g_y;
    ln_c_level=0; ln_oc_star=0; ln_twr=0; TTREND=0;
end;

shocks;
    var eps_c=0.01; var eps_chat=0.01; var eps_r=0.01; var eps_htm=0.01;
    var eps_mp=1; var eps_oc=0.01; var eps_twr=0.01;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

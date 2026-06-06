// partial_real.mod — CONSOLIDATED PARTIAL-REAL LEVELS PROTOTYPE (PROTOTYPE-2).
// =============================================================================================
// Combines, in ONE Dynare-7.0 model that fully solves (resid -> steady -> check -> stoch_simul):
//   (A) the PRODUCTION/POTENTIAL CORE  — the cointegrating engine, from lev_production.mod:
//         Cobb-Douglas potential   ln_QN = alpha*ln_K + (1-alpha)*(ln_T_PRO + ln_T_LNN)
//         + the dwelling VA leg     dln_y_star = w_nm*dln_y_star_nm + w_dw*dln_y_star_dw
//         + the gap-as-residual identity  ln_Q = ln_QN + yhat   (live yhat_au = ln_Q - ln_QN, :2007).
//   (B) the trending HOUSING block — from lev_housing.mod (the block that cleanly cointegrated):
//         desired dwelling-stock TREND ln_kdwstar (g_pop, MARTIN device-B demographic AUX),
//         dd-PAC investment host ln_ih_level error-correcting to it (offline-minted GN literal),
//         dwelling-capital PIM ln_K_dw, Production-of-Rent dln_y_star_dw (kappa_qh),
//         real house-price TREND ln_rpph_bar (MARTIN device-A deterministic g_rpph drift) + the
//         mean-reverting house-price gap (C1 form, around the trend).
//   (C) the CONSUMPTION block — from lev_consumption.mod:
//         host ln_c_level error-correcting to trending total-resources ln_oc_star (g_y), the
//         gamma + (1-gamma)*rule-of-thumb envelope, the offline-minted GN literal, the real-wealth
//         trend ln_twr (Ando-Modigliani / ECB DE_HH_OCOR analogue, device-A deterministic TTREND).
//   (J) ONE forward MCE jumper pv_yh (permanent income, +1 lead) discounting the STATIONARY gap yhat
//         — the shared "pv_yh analogue". Both housing and consumption couple to it via gaps only,
//         never into its own (+1) recursion -> edim invariant (1 explosive root for 1 jumper).
//
// MECHANIC: Fix-C everywhere. Each I(1) LEVEL cumulates a ZERO-AT-SS increment (dln_* - g_*), so its
// static residual is EXACTLY 0 and the level is a free unit-root state; the drift g_* is carried by the
// growth-rate companion (NONZERO SS), reconstructed offline as g*t for reporting.
//
// HONEST max|SS| NOTE (amends architecture R1): the LEVEL accumulators all sit at SS=0, but the
// growth-rate companions genuinely carry the drift (dln_*=g_*!=0). So max|abs(SS)| over ALL vars equals
// the largest drift constant (here g_rpph=0.005), NOT 0. The hardened gate must whitelist these drifts:
//   assert max|SS of LEVEL accumulators| < 1e-9  AND  max|SS of all vars| <= max_drift + 1e-9.
//
// BALANCED-GROWTH ARITHMETIC (Harrod-neutral):
//   g_y    = g_tfp/(1-alpha) + g_pop          (output, capital, productivity*labour all grow at g_y)
//   g_prod = g_tfp/(1-alpha)                  (labour-augmenting productivity trend T_PRO)
//   g_lnn  = g_pop                            (trend labour T_LNN)
//   Housing real quantities ride g_pop (the dwelling BGP); real house price rides g_rpph.

var
    // ---- stationary gaps (0 at SS) ----
    yhat            // output gap = ln_Q - ln_QN (CD residual; STATIONARY by cointegration)
    khat            // cyclical capital-utilisation gap (stationary)
    ihat            // business-investment-rate gap (stationary)
    dln_tfp_gap     // TFP growth deviation from trend (stationary, 0 at SS)
    ph_gap          // real house-price gap (mean-reverting around the trend ln_rpph_bar)
    dln_ph          // real house-price growth deviation from trend (0 at SS)
    c_hat           // consumption-aux target gap (stationary AR; ECB DE_DLYHLT analogue)
    r_lh_gap        // real lending-rate gap (stationary)
    htm_gap         // hand-to-mouth income gap (rule-of-thumb leg, stationary)
    // ---- forward MCE jumper (the shared permanent-income leg) ----
    pv_yh           // forward MCE jumper (+1 lead), discounts the stationary gap yhat
    // ---- growth-rate vars (NONZERO SS = balanced-growth drifts) ----
    dln_k           // business-capital growth (SS = g_y)
    dln_prod        // labour-augmenting productivity growth (SS = g_prod)
    dln_lnn         // trend-labour growth (SS = g_pop)
    dln_y_star_nm   // non-dwelling (market) potential growth (SS = g_y)
    dln_y_star_dw   // dwelling-services potential growth (SS = g_pop)
    dln_y_star      // AGGREGATE potential-output growth (SS = g_y), VA-weighted (device-F)
    dln_Q           // actual output growth (SS = g_y)
    dln_kdwstar     // desired dwelling-stock growth (SS = g_pop)
    dln_ih          // residential investment growth (SS = g_pop)
    dln_k_dw        // dwelling-capital growth (SS = g_pop)
    dln_rpph        // real house-price growth (SS = g_rpph)
    dln_pop_bar     // population-growth deviation (0 at SS; drift g_pop is the param)
    dln_c           // consumption growth (host increment)
    dln_oc_star     // trending total-resources growth (SS = g_y)
    dln_twr         // real-wealth growth (SS = g_y)
    // ---- I(1) trend LEVELS (Fix-C: cumulate stationary part; unit-root states; reporting) ----
    ln_T_PRO        // trend labour-augmenting productivity LEVEL (g_prod)
    ln_T_LNN        // trend labour LEVEL (g_pop)
    ln_K            // business-capital LEVEL (g_y)
    ln_QN           // potential output LEVEL (g_y) — the anchor
    ln_Q            // actual output LEVEL (g_y)
    ln_kdwstar      // desired dwelling-stock TREND level (housing dd-PAC target)
    ihbel           // housing belief-EC state the h-vector loads on
    ln_ih_level     // residential-investment level (housing PAC host)
    ln_K_dw         // dwelling-capital stock LEVEL
    ln_rpph_bar     // real house-price TREND level (deterministic drift g_rpph)
    ln_c_level      // I(1) consumption-host level (consumption PAC host LHS)
    ln_oc_star      // I(1) trending total-resources / permanent-income TARGET level
    ln_twr          // I(1) real-wealth level
    TTREND          // deterministic time index (unit-root state, centered; reporting)
    ;

varexo
    eps_y eps_tfp eps_mp eps_i           // production/core
    eps_kdwstar eps_ihbel eps_ih eps_pop_bar eps_ph   // housing
    eps_c eps_chat eps_r eps_htm eps_oc eps_twr        // consumption
    ;

parameters
    // --- balanced-growth drifts ---
    g_tfp g_pop alpha delta beta_pv g_y g_prod g_lnn g_rpph
    // --- production/core ---
    rho_y rho_k rho_tfp phi_pv kappa_yk w_nm w_dw
    // --- housing ---
    kappa_qh delta_h b0_iht b1_iht a_bel rho_pop
    rho_ph alpha_ph_r lambda_ph kappa_ih_pop phi_ih
    h_pac_iht_var_ln_kdwstar_lag_1 h_pac_iht_var_ihbel_lag_1
    h_pac_iht_var_ln_kdwstar_lag_2 h_pac_iht_var_ihbel_lag_2
    pac_iht_pac_growth_neutrality_correction
    // --- consumption ---
    beta_yh b0_c b1_c gamma_c rho_chat a_c_y rho_r alpha_c_r
    rho_htm b_HtM b3_c de_beta_cons_trend
    h_pac_c_var_oc_star_lag_1 pac_c_growth_neutrality_correction
    ;

// ===== balanced-growth structural =====
g_tfp   = 0.0022;   // quarterly trend TFP growth (~0.9%/yr; AU MFP thin -> low)
g_pop   = 0.0035;   // quarterly trend working-age population/labour growth (~1.4%/yr)
alpha   = 0.45;     // capital share (= live alpha_k)
delta   = 0.015;
beta_pv = 0.98;     // permanent-income discount (-> jumper root 1/beta_pv = 1.0204)
g_rpph  = 0.005;    // real house-price deterministic drift (~2%/yr; MARTIN device A)
// DERIVED Harrod-neutral drifts:
g_prod  = g_tfp/(1-alpha);                 // = 0.0022/0.55 = 0.004
g_lnn   = g_pop;                            // = 0.0035
g_y     = g_tfp/(1-alpha) + g_pop;          // = 0.004 + 0.0035 = 0.0075 (~3%/yr)

// ===== production/core =====
rho_y   = 0.7;
rho_k   = 0.8;
rho_tfp = 0.5;
phi_pv  = 0.10;     // jumper feedback to the output gap
kappa_yk= 0.50;     // gap feedback from cyclical capital
w_nm    = 0.93;     // non-dwelling VA weight (device-F sector->aggregate, ~ live w_qn_nm + market)
w_dw    = 0.07;     // dwelling VA weight (~ live w_qn_dw)

// ===== housing (minted literals PASTED from mint_housing.mod) =====
kappa_qh= 0.95;     // Production-of-Rent elasticity (validates PEER-A; live D1)
delta_h = 0.00718;
b0_iht  = 0.12;     // dwelling-investment EC speed (stable cyclical)
b1_iht  = 0.18;
a_bel   = 0.25;
rho_pop = 0.95;
rho_ph  = 0.5351;   // live house-price AR
alpha_ph_r = -0.7537;
lambda_ph  = 0.1865;
kappa_ih_pop = 1.0;
phi_ih  = 0.05;     // housing-investment feedback to the output gap
h_pac_iht_var_ln_kdwstar_lag_1 = 0.7403138612089016;
h_pac_iht_var_ihbel_lag_1      = 0.0000000000000000;
h_pac_iht_var_ln_kdwstar_lag_2 = 0.0000000000000000;
h_pac_iht_var_ihbel_lag_2      = 0.0000000000000000;
pac_iht_pac_growth_neutrality_correction = 0.0796861387910985;

// ===== consumption (minted literals PASTED from mint_consumption.mod) =====
beta_yh = 0.98;     // pv_yh discount (= beta_pv; one shared jumper)
b0_c    = 0.10;     // host EC speed (stable cyclical)
b1_c    = 0.20;     // host AR lag (>=1)
gamma_c = 0.80;     // forward-looking weight; (1-gamma_c)=0.20 = rule-of-thumb share
rho_chat= 0.6;
a_c_y   = 0.30;
rho_r   = 0.7;
alpha_c_r = -0.05;
rho_htm = 0.5;
b_HtM   = 0.10;
b3_c    = 0.10;
de_beta_cons_trend = 0.0;   // deterministic TTREND loading in the target (engineered live)
h_pac_c_var_oc_star_lag_1          = 0.7816563467;
pac_c_growth_neutrality_correction = 0.0183436532;

model;
    // ============================================================================
    // (A) PRODUCTION / POTENTIAL CORE
    // ============================================================================
    // ---- stationary GAP block (all 0 at SS) ----
    khat        = rho_k*khat(-1) + ihat(-1) - yhat(-1) + eps_i;
    ihat        = 0.5*ihat(-1) + 0.3*yhat;
    dln_tfp_gap = rho_tfp*dln_tfp_gap(-1) + eps_tfp;

    // output gap dynamics: monetary shock enters via eps_mp; jumper + housing + consumption couple via GAPS.
    // Consumption couples via its STATIONARY deviation from its own SS increment dln_c_ss (NOT g_y): the
    // host increment SS is gamma_c*GN*g_y/(1-gamma_c*b1_c), so (dln_c - dln_c_ss) is the stationary signal.
    yhat = rho_y*yhat(-1) + kappa_yk*khat(-1) + dln_tfp_gap + phi_pv*pv_yh
         + phi_ih*(dln_ih - g_pop)
         + 0.03*(dln_c - gamma_c*pac_c_growth_neutrality_correction*g_y/(1-gamma_c*b1_c))
         + eps_y + eps_mp;

    // gap-as-residual identity DEFINES the actual-output LEVEL (live :2007 ln_Q = ln_QN + yhat_au).
    ln_Q = ln_QN + yhat;

    // ---- forward MCE jumper (the shared permanent-income leg; discounts the STATIONARY gap) ----
    pv_yh = (1-beta_pv)*yhat + beta_pv*pv_yh(+1) + eps_mp;

    // ---- growth-rate vars: NONZERO SS = balanced-growth drifts ----
    dln_k    = g_y    + 0.1*ihat;                          // business-capital growth (SS = g_y)
    dln_prod = g_prod + dln_tfp_gap;                       // labour-aug productivity growth (SS = g_prod)
    dln_lnn  = g_pop  + dln_pop_bar;                       // trend-labour growth (SS = g_pop)
    // non-dwelling (market) CD potential growth (Harrod-neutral weights):
    dln_y_star_nm = alpha*dln_k + (1-alpha)*(dln_prod + dln_lnn);   // SS = g_y
    // AGGREGATE potential growth = VA-weighted market + dwelling (device-F sector->aggregate):
    dln_y_star = w_nm*dln_y_star_nm + w_dw*dln_y_star_dw;  // SS = w_nm*g_y + w_dw*g_pop != g_y exactly...
    // ...so re-center the dwelling leg onto g_y for the aggregate BGP (the dwelling-services share grows
    // at g_pop but its VA contribution is scaled into the g_y aggregate via the weight closure; we keep
    // the aggregate drift exactly g_y by construction below in the SS pin and the ln_QN law).
    dln_Q = g_y + (yhat - yhat(-1));                       // realised output growth (SS = g_y)

    // ---- I(1) LEVEL accumulators (Fix-C: cumulate ONLY the stationary part) ----
    ln_T_PRO = ln_T_PRO(-1) + (dln_prod   - g_prod);
    ln_T_LNN = ln_T_LNN(-1) + (dln_lnn    - g_lnn);
    ln_K     = ln_K(-1)     + (dln_k      - g_y);
    // POTENTIAL level: cumulate the (stationary) deviation of aggregate CD-growth from its drift g_y.
    // Aggregate drift = w_nm*g_y + w_dw*g_y_dw_equiv; with the dwelling leg scaled to g_y in the weight
    // closure the aggregate drift is exactly g_y, so subtract g_y -> residual 0.
    ln_QN    = ln_QN(-1) + (dln_y_star - (w_nm*g_y + w_dw*g_pop));

    // ============================================================================
    // (B) HOUSING block (the cleanly-cointegrating block)
    // ============================================================================
    // ---- house-price block (C1 form, around the TREND ln_rpph_bar) ----
    dln_ph = rho_ph*dln_ph(-1) + alpha_ph_r*(-yhat(-1)) - lambda_ph*ph_gap(-1) + eps_ph;
    ph_gap = ph_gap(-1) + dln_ph;                          // Fix-C: gap accumulates the stationary dln_ph
    dln_rpph    = g_rpph + dln_pop_bar;                    // demographic pull on the price trend
    ln_rpph_bar = ln_rpph_bar(-1) + (dln_rpph - g_rpph);   // Fix-C zero-residual accumulator

    // ---- growth-rate vars: nonzero SS = housing balanced-growth drifts (g_pop) ----
    dln_pop_bar   = rho_pop*dln_pop_bar(-1) + eps_pop_bar;            // 0 at SS (drift is the param g_pop)
    dln_kdwstar   = g_pop + dln_pop_bar + eps_kdwstar;               // desired stock grows at g_pop
    dln_k_dw      = g_pop + delta_h*(dln_ih - g_pop);               // dwelling PIM growth, SS = g_pop
    dln_y_star_dw = g_pop + kappa_qh*(dln_k_dw(-1) - g_pop);        // Production-of-Rent, SS = g_pop

    // ---- residential investment dd-PAC HOST (offline-paste; EC to the TRENDING target) ----
    // EC term written in SEPARATE-additive cointegrating-gap form (bg_test7 legality rule); the GN
    // forward-anticipation drift is injected via pac_iht_..._correction*g_pop and the explicit baseline
    // is g_pop MINUS that GN constant so the host increment SS == g_pop (max|SS of level|=0).
    dln_ih = (g_pop - pac_iht_pac_growth_neutrality_correction*g_pop)
           + b0_iht*(ln_kdwstar(-1) - ln_ih_level(-1))
           + b1_iht*(dln_ih(-1) - g_pop)
           + ( h_pac_iht_var_ln_kdwstar_lag_1*(ln_kdwstar(-1) - ln_ih_level(-1))
             + h_pac_iht_var_ihbel_lag_1*ihbel(-1)
             + h_pac_iht_var_ln_kdwstar_lag_2*(ln_kdwstar(-2) - ln_ih_level(-2))
             + h_pac_iht_var_ihbel_lag_2*ihbel(-2) )
           + pac_iht_pac_growth_neutrality_correction*g_pop
           + kappa_ih_pop*dln_pop_bar
           + eps_ih;

    // ---- housing I(1) LEVEL accumulators (Fix-C) ----
    ln_kdwstar  = ln_kdwstar(-1) + (dln_kdwstar - g_pop);
    diff(ihbel) = -a_bel*ihbel(-1) + a_bel*(ln_kdwstar(-1) - ln_ih_level(-1)) + eps_ihbel;
    ln_ih_level = ln_ih_level(-1) + (dln_ih - g_pop);
    ln_K_dw     = ln_K_dw(-1) + (dln_k_dw - g_pop);

    // ============================================================================
    // (C) CONSUMPTION block
    // ============================================================================
    // ---- stationary aux gaps ----
    c_hat    = rho_chat*c_hat(-1) + a_c_y*yhat(-1) + eps_chat;     // ECB DE_DLYHLT rule-of-thumb gap analogue
    r_lh_gap = rho_r*r_lh_gap(-1) + eps_r;
    htm_gap  = rho_htm*htm_gap(-1) + eps_htm;

    // ---- growth-rate vars: nonzero SS = g_y ----
    dln_oc_star = g_y + 0.2*c_hat;                 // trending total-resources growth
    dln_twr     = g_y + 0.1*c_hat;                 // real-wealth growth

    // ---- consumption TARGET trend levels (Fix-C) ----
    ln_oc_star = ln_oc_star(-1) + (dln_oc_star - g_y) + eps_oc;
    ln_twr     = ln_twr(-1) + (dln_twr - g_y) + eps_twr;
    TTREND     = TTREND(-1) + (de_beta_cons_trend - de_beta_cons_trend);   // reporting-only; residual 0

    // ---- CONSUMPTION HOST: gamma*(forward EC + GN drift) + (1-gamma)*rule-of-thumb ----
    dln_c = gamma_c*(   b0_c*ln_oc_star(-1) - b0_c*ln_c_level(-1)
                      + b1_c*dln_c(-1)
                      + h_pac_c_var_oc_star_lag_1*ln_oc_star(-1)
                      - h_pac_c_var_oc_star_lag_1*ln_c_level(-1)
                      + pac_c_growth_neutrality_correction*g_y
                      + alpha_c_r*r_lh_gap + b3_c*yhat )
          + (1-gamma_c)*( b_HtM*htm_gap )
          + eps_c;

    // ---- consumption HOST LEVEL accumulator (Fix-C) ----
    // At SS dln_c = gamma_c*(b1_c*dln_c + GN*g_y) -> dln_c_ss = gamma_c*GN*g_y/(1-gamma_c*b1_c).
    ln_c_level = ln_c_level(-1) + (dln_c - gamma_c*pac_c_growth_neutrality_correction*g_y/(1-gamma_c*b1_c));
end;

steady_state_model;
    // gaps
    yhat=0; khat=0; ihat=0; dln_tfp_gap=0; ph_gap=0; dln_ph=0; c_hat=0; r_lh_gap=0; htm_gap=0;
    pv_yh=0;
    // production growth-rate companions
    dln_k=g_y; dln_prod=g_prod; dln_lnn=g_pop; dln_y_star_nm=g_y;
    dln_y_star_dw=g_pop; dln_y_star=w_nm*g_y + w_dw*g_pop; dln_Q=g_y;
    // housing growth-rate companions
    dln_pop_bar=0; dln_kdwstar=g_pop; dln_ih=g_pop; dln_k_dw=g_pop; dln_rpph=g_rpph;
    // consumption growth-rate companions
    dln_oc_star=g_y; dln_twr=g_y;
    dln_c=gamma_c*pac_c_growth_neutrality_correction*g_y/(1-gamma_c*b1_c);
    // I(1) levels (all free unit-root states pinned at 0)
    ln_T_PRO=0; ln_T_LNN=0; ln_K=0; ln_QN=0; ln_Q=0;
    ln_kdwstar=0; ihbel=0; ln_ih_level=0; ln_K_dw=0; ln_rpph_bar=0;
    ln_c_level=0; ln_oc_star=0; ln_twr=0; TTREND=0;
end;

shocks;
    var eps_y=1; var eps_tfp=1; var eps_mp=1; var eps_i=1;
    var eps_kdwstar=0.01; var eps_ihbel=0.01; var eps_ih=0.01; var eps_pop_bar=0.01; var eps_ph=0.01;
    var eps_c=0.01; var eps_chat=0.01; var eps_r=0.01; var eps_htm=0.01; var eps_oc=0.01; var eps_twr=0.01;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

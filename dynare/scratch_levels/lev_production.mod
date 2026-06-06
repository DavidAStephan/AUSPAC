// lev_production.mod — SYNTHETIC keystone for PHASE 8: Potential output + production function (levels).
// =====================================================================================================
// Goal: prove that a GENUINE balanced-growth LEVELS Cobb-Douglas potential
//        ln_QN = alpha*ln_K + (1-alpha)*(ln_T_PRO + ln_T_LNN)
// (capital + trend productivity + trend labour), anchoring the whole BGP, COEXISTS in ONE solved
// Dynare 7.0 model with:
//   (a) the I(1) trend levels that drive it (ln_T_PRO @ g_prod, ln_T_LNN @ g_pop, ln_K @ g_y);
//   (b) the CD GAP-AS-RESIDUAL identity yhat = ln_Q - ln_QN (the live yhat_au=ln_Q-ln_QN inverse,
//       ECB-MC :103 DE_G_YER=100*(log(DE_YER)-log(DE_T_YER))) — STATIONARY iff the trends EXACTLY cointegrate;
//   (c) a forward MCE jumper pv_y (+1 lead) whose discounted stream references the STATIONARY gap yhat
//       (the pv_yh analogue) — proving edim is invariant.
//
// MECHANIC: Fix-C everywhere (architecture default). Each trend LEVEL cumulates a ZERO-AT-SS stationary
// increment (dln_* - g_*), so the level law's static residual is EXACTLY 0 -> the level is a free unit-root
// state, max|SS|=0 preserved. The drift g_* lives on the growth-rate companion (nonzero SS) and is added
// back offline as g*t for reporting. The CD potential is written in DEVIATION-FROM-OWN-TREND so its static
// residual is 0 too: ln_QN cumulates dln_y_star (=alpha*dln_k+(1-alpha)*(dln_prod+dln_lnn), nonzero SS=g_y)
// minus g_y. The LEVELS CD identity itself (ln_QN_lev = alpha*ln_K+...) holds as a REPORTING identity on the
// reconstructed levels (also residual 0 because all pieces share the same drift by Harrod-neutral construction).
//
// BALANCED-GROWTH ARITHMETIC (Harrod-neutral, the master rate):
//   g_y   = g_tfp/(1-alpha) + g_pop          (output, capital, T_PRO*labour-units all grow at g_y)
//   g_prod= g_tfp/(1-alpha)                  (labour-augmenting productivity trend T_PRO)
//   g_lnn = g_pop                            (trend labour T_LNN)
//   capital K grows at g_y (constant K/Y) under PIM with I/K = delta+g_y.
//   Check: alpha*g_y + (1-alpha)*(g_prod+g_lnn) = alpha*g_y + (1-alpha)*(g_tfp/(1-alpha)+g_pop)
//                                              = alpha*g_y + g_tfp + (1-alpha)*g_pop
//                                              = alpha*g_y + (1-alpha)*g_y  [since g_tfp+(1-alpha)g_pop=(1-alpha)g_y]
//                                              = g_y.  QED -> the CD level grows at exactly g_y.

var
    // ---- stationary gaps (0 at SS) ----
    yhat            // output gap = ln_Q - ln_QN (CD residual; STATIONARY by cointegration)
    khat            // capital-utilisation / cyclical capital gap (stationary)
    ihat            // investment-rate gap (stationary)
    dln_tfp_gap     // TFP growth deviation from trend (stationary, 0 at SS)
    pv_y            // forward MCE jumper (+1 lead) — the pv_yh analogue, discounts the stationary gap yhat
    // ---- growth-rate vars (NONZERO SS = the balanced-growth drifts) ----
    dln_k           // capital growth (SS = g_y)
    dln_prod        // labour-augmenting productivity growth (SS = g_prod)
    dln_lnn         // trend-labour growth (SS = g_pop)
    dln_y_star      // potential-output growth (SS = g_y) = CD-weighted sum of the three
    dln_Q           // actual output growth (SS = g_y)
    // ---- I(1) trend LEVELS (Fix-C: cumulate stationary part; unit-root states; reporting) ----
    ln_T_PRO        // trend labour-augmenting productivity LEVEL (g_prod)
    ln_T_LNN        // trend labour LEVEL (g_pop)
    ln_K            // capital LEVEL (g_y)
    ln_QN           // potential output LEVEL (g_y) — the anchor
    ln_Q            // actual output LEVEL (g_y)
    ;
varexo eps_y eps_tfp eps_mp eps_i eps_pop;
parameters g_tfp g_pop alpha delta beta_pv rho_y rho_k rho_tfp phi_pv kappa_yk
           g_y g_prod g_lnn ;

// --- structural ---
g_tfp   = 0.0022;          // quarterly trend TFP growth (~0.9%/yr; AU MFP thin -> low)
g_pop   = 0.0035;          // quarterly trend (working-age) population/labour growth (~1.4%/yr)
alpha   = 0.45;            // capital share (= live alpha_k)
delta   = 0.015;
beta_pv = 0.98;
rho_y   = 0.7;
rho_k   = 0.8;
rho_tfp = 0.5;
phi_pv  = 0.10;
kappa_yk= 0.50;            // gap feedback from cyclical capital

// --- DERIVED balanced-growth drifts (Harrod-neutral) ---
g_prod  = g_tfp/(1-alpha);                 // = 0.0022/0.55 = 0.004
g_lnn   = g_pop;                            // = 0.0035
g_y     = g_tfp/(1-alpha) + g_pop;          // = 0.004 + 0.0035 = 0.0075  (~3%/yr)

model;
    // ======== STATIONARY GAP block (all 0 at SS) ========
    // cyclical capital gap
    khat       = rho_k*khat(-1) + ihat(-1) - yhat(-1) + eps_i;
    ihat       = 0.5*ihat(-1) + 0.3*yhat;
    dln_tfp_gap= rho_tfp*dln_tfp_gap(-1) + eps_tfp;

    // ======== output gap dynamics + CD GAP-AS-RESIDUAL identity (live yhat_au=ln_Q-ln_QN) ========
    // (1) the STATIONARY cyclical gap law (demand side; monetary shock enters via pv_y):
    yhat       = rho_y*yhat(-1) + kappa_yk*khat(-1) + dln_tfp_gap + phi_pv*pv_y + eps_y;
    // (2) the gap-as-residual identity DEFINES the actual-output LEVEL as potential + the gap
    //     (the inverse of ECB-MC :103 DE_G_YER=100*(log(DE_YER)-log(DE_T_YER)); live :2007 ln_Q=ln_QN+yhat_au).
    //     ln_Q is STATIONARY-around-trend only because ln_QN carries the SAME drift g_y -> the two cointegrate.
    //     This is the Phase-8 hazard: if engineered trends do NOT cointegrate, yhat inherits a unit root.
    ln_Q       = ln_QN + yhat;

    // ======== FORWARD MCE jumper (the pv_yh analogue: discounts the STATIONARY gap) ========
    pv_y       = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;

    // ======== GROWTH-RATE vars: NONZERO SS = balanced-growth drifts ========
    dln_k      = g_y    + 0.1*ihat;                         // capital growth = trend + investment cyclical
    dln_prod   = g_prod + dln_tfp_gap;                      // productivity growth = trend + cyclical TFP
    dln_lnn    = g_pop  + eps_pop;                          // trend-labour growth = pop trend + shock
    // CD potential growth = capital + labour-aug-prod + trend-labour (Harrod-neutral weights)
    dln_y_star = alpha*dln_k + (1-alpha)*(dln_prod + dln_lnn);
    dln_Q      = g_y + (yhat - yhat(-1));                   // realised output growth = trend + gap change (SS=g_y)

    // ======== I(1) LEVEL accumulators (Fix-C: cumulate ONLY the stationary part) ========
    ln_T_PRO   = ln_T_PRO(-1) + (dln_prod   - g_prod);
    ln_T_LNN   = ln_T_LNN(-1) + (dln_lnn    - g_lnn);
    ln_K       = ln_K(-1)     + (dln_k      - g_y);
    // POTENTIAL level: cumulate the (stationary) deviation of CD-growth from its drift g_y -> residual 0.
    ln_QN      = ln_QN(-1)    + (dln_y_star - g_y);
end;

steady_state_model;
    yhat=0; khat=0; ihat=0; dln_tfp_gap=0; pv_y=0;
    dln_k=g_y; dln_prod=g_prod; dln_lnn=g_pop; dln_y_star=g_y; dln_Q=g_y;
    ln_T_PRO=0; ln_T_LNN=0; ln_K=0; ln_QN=0; ln_Q=0;
end;

shocks; var eps_y=1; var eps_tfp=1; var eps_mp=1; var eps_i=1; var eps_pop=1; end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

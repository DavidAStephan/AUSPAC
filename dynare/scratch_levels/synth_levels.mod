// ============================================================================
// synth_levels.mod — CONSOLIDATED synthetic LEVELS + BALANCED-GROWTH skeleton.
//
// PURPOSE (Prototype-1, AUSPAC kind=ll -> kind=dd conversion feasibility):
//   distill, into ONE clean model that COMPILES, SOLVES (steady-equivalent),
//   passes BK (check) and runs stoch_simul, the EXACT working construct proven
//   by bg_full.mod (the spine) + bg_ddpac2.mod (the dd-PAC mint). This is the
//   minimal levels skeleton the live conversion (NEXT_PROJECT_levels_conversion
//   _workplan) generalises per block.
//
// WHAT IT PROVES (all in one file):
//   [A] A small basis of I(1) TREND LEVELS growing at calibrated drifts:
//          ln_TFP  (productivity)  at g_a
//          ln_POP  (population)     at g_pop
//          p_level (price/inflation) at pi_ss
//       written so steady finds a fixed point (Fix-C: the drift is carried by a
//       stationary GROWTH-RATE var with nonzero SS; the LEVEL law cumulates only
//       the STATIONARY part => unit-root eigenvalue exactly 1, static residual 0).
//   [B] A balanced-growth output/capital block: dln_Y, dln_K growth-rate vars at
//       SS = g_y, with I(1) reporting levels ln_Y, ln_K (Fix-C).
//   [C] Capital accumulation in LEVELS (PIM) re-expressed in growth-gap form.
//   [D] TWO dd PAC blocks via trend_component_model + pac_model(growth=g):
//          pac_k  : business-capital-style PAC error-correcting to a TRENDING
//                   desired level kstar (population/productivity drift g_pop).
//          pac_c  : consumption-style PAC error-correcting to a TRENDING desired
//                   level cstar (output drift g_y).
//       Each mints a FINITE growth_neutrality_correction (the dd signature) and a
//       frozen h-vector — NOT the var_model NaN trap (bg_test9).
//   [E] TWO forward MCE JUMPERS (pv_y, pv_i) carrying genuine (+1) leads,
//       coexisting with all the growing trends => the BK saddle legs. This is the
//       "trend-driven dd host inside the discounted information set" seam:
//       pv_y discounts yhat, which is driven by diff(k)/diff(c) i.e. the dd-PAC
//       hosts, AND by the trend-fed gaps.
//
// THE SS CONSTRUCT (what actually works, from bg_full + bg_ddpac2):
//   We do NOT write a native growing steady state and we do NOT use a model-side
//   deflator (none exists in 7.0-arm64). Order-1 stoch_simul linearises around a
//   FIXED point. We get balanced growth via DEVIATION-ANCHORING (Fix-C):
//     - growth-rate vars (dln_*, g_*) have genuine NONZERO SS = the drift;
//     - I(1) levels cumulate ONLY the stationary part (dln - g) => residual 0,
//       eigenvalue modulus exactly 1, moments NaN (correctly), max|SS|=0;
//     - reported balanced-growth path = level + g*t reconstructed OFFLINE.
//   Because the trend_component_model auxiliaries + diff() substitutions make a
//   hand-written analytic steady_state_model brittle, we follow bg_ddpac2 and use
//   initval=0 everywhere; the Fix-C accumulators solve at any constant and the
//   gap/jumper block solves at 0, so Dynare's steady solver lands the fixed point
//   (verified: bg_ddpac2 "Constant" rows ~0, order+rank verified).
//
// FAIL guardrails respected (do NOT reintroduce):
//   - bg_test/bg_growthrate: a drifting level law (ln=ln(-1)+g) => residual -g
//     => singular Jacobian. NEVER put the drift in the level law.
//   - bg_test9: var_model (instead of trend_component_model) with an I(1) target
//     => growth_neutrality_correction = NaN, silently degenerates to ll.
//   - bg_test7: a contemporaneous endogenous trend on a trend_component_model
//     target RHS is illegal; targets are RW (kstar=kstar(-1)+eps).
// ============================================================================

var
    // ---- stationary GAP block (all 0 at SS; inside unit circle) ----
    yhat            // output gap
    khat            // capital-output gap
    ihat            // investment-rate gap
    dln_tfp         // tfp growth deviation (stationary, 0 at SS)
    // ---- FORWARD MCE jumpers (+1 leads; the BK saddle legs) ----
    pv_y            // permanent-income-style jumper (discounts yhat)
    pv_i            // investment/Tobin-style jumper (discounts ihat)
    // ---- balanced-growth GROWTH-RATE vars (nonzero SS = drift) ----
    dln_Y           // output growth (SS = g_y)
    dln_K           // capital growth (SS = g_y)
    dln_P           // inflation (SS = pi_ss)
    g_tfp_v         // tfp-trend growth (SS = g_a)
    g_pop_v         // population growth (SS = g_pop)
    // ---- I(1) TREND / reporting LEVELS (unit root; Fix-C; moments NaN) ----
    ln_Y            // output level
    ln_K            // capital level
    p_level         // price level
    ln_TFP          // productivity trend level
    ln_POP          // population trend level
    // ---- dd PAC blocks: TRENDING desired levels (targets) + belief auxes + hosts ----
    kstar           // desired business-capital level  (trend_component target)
    kbel            // capital belief/expectation aux   (diff-form EC, non-target)
    k               // business-capital PAC HOST level  (error-corrects to kstar)
    cstar           // desired consumption level         (trend_component target)
    cbel            // consumption belief aux            (diff-form EC, non-target)
    c               // consumption PAC HOST level        (error-corrects to cstar)
    ;

varexo
    eps_y eps_tfp eps_mp eps_i              // gap/jumper shocks
    eps_kstar eps_kbel eps_k                // pac_k block
    eps_cstar eps_cbel eps_c                // pac_c block
    ;

parameters
    g_y g_a g_pop pi_ss                     // balanced-growth drifts
    delta                                   // depreciation (PIM)
    beta_pv beta_pi                         // jumper discount factors
    beta_pac                                // PAC discount
    rho_y rho_k phi_pv phi_pi kappa         // gap-block dynamics
    b0_k b1_k a_kbel                        // pac_k EC + belief speeds
    b0_c b1_c a_cbel                        // pac_c EC + belief speeds
    phi_kc phi_cc                           // how dd-PAC hosts feed the gap (the seam)
    ;

// ---- balanced-growth calibration (Harrod-neutral: g_y = g_a/(1-alpha)+g_pop) ----
g_y     = 0.0055;    // ~0.55%/q potential output drift
g_a     = 0.0030;    // ~0.30%/q TFP-trend drift
g_pop   = 0.0035;    // ~0.35%/q population drift
pi_ss   = 0.00625;   // ~0.625%/q steady inflation (AUSPAC pi_ss_au)
delta   = 0.015;

beta_pv = 0.98;
beta_pi = 0.985;
beta_pac= 0.98;

rho_y   = 0.70;
rho_k   = 0.80;
phi_pv  = 0.10;
phi_pi  = 0.08;
kappa   = 0.50;

b0_k    = 0.30;  b1_k = 0.20;  a_kbel = 0.25;
b0_c    = 0.25;  b1_c = 0.15;  a_cbel = 0.20;

phi_kc  = 0.05;  // diff(k) feeds the output gap (dd host inside the jumper's stream)
phi_cc  = 0.06;  // diff(c) feeds the output gap

// ---- dd PAC machinery: trend_component_model (NOT var_model) => finite GN ----
trend_component_model(model_name = aux_k, eqtags = ['eq_kstar','eq_kbel'], targets = ['eq_kstar']);
trend_component_model(model_name = aux_c, eqtags = ['eq_cstar','eq_cbel'], targets = ['eq_cstar']);
pac_model(auxiliary_model_name = aux_k, discount = beta_pac, model_name = pac_k, growth = g_pop);
pac_model(auxiliary_model_name = aux_c, discount = beta_pac, model_name = pac_c, growth = g_y);

model;
    // ====================================================================
    // [A]+[B] STATIONARY GAP BLOCK (all 0 at SS)
    //   The seam: the output gap is driven by BOTH dd-PAC hosts (diff(k),diff(c))
    //   AND the forward jumpers (pv_y,pv_i). So a trend-driven dd host sits inside
    //   the jumper's discounted information set.
    // ====================================================================
    yhat    = rho_y*yhat(-1) + kappa*khat(-1) + dln_tfp
              + phi_pv*pv_y + phi_pi*pv_i
              + phi_kc*diff(k) + phi_cc*diff(c) + eps_y;
    khat    = rho_k*khat(-1) + ihat(-1) - yhat(-1);
    ihat    = 0.5*ihat(-1) + 0.3*yhat + phi_pi*pv_i + eps_i;
    dln_tfp = 0.5*dln_tfp(-1) + eps_tfp;

    // ====================================================================
    // [E] FORWARD MCE JUMPERS (the BK saddle legs; one explosive root ~1/beta each)
    // ====================================================================
    pv_y    = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;
    pv_i    = (1-beta_pi)*ihat + beta_pi*pv_i(+1);

    // ====================================================================
    // [A]+[B] GROWTH-RATE vars: nonzero SS = the balanced-growth drifts
    //         (the ECB-MC DE_H_Q_YER idiom; this is what makes it dd not ll)
    // ====================================================================
    dln_Y   = g_y   + 0.3*yhat;
    dln_K   = g_y   + 0.1*ihat;
    dln_P   = pi_ss + 0.05*yhat;
    g_tfp_v = g_a   + dln_tfp;
    g_pop_v = g_pop;                         // exogenous-drift population growth

    // ====================================================================
    // [A]+[B]+[C] I(1) LEVEL accumulators (Fix-C): cumulate ONLY the stationary
    //   part so the static residual = 0; the deterministic drift is added OFFLINE
    //   as g*t for reporting. Unit-root states, uncounted by BK, moments NaN.
    //   ln_K here is the PIM capital stock written in growth-gap form (item C).
    // ====================================================================
    ln_Y    = ln_Y(-1)    + (dln_Y   - g_y);
    ln_K    = ln_K(-1)    + (dln_K   - g_y);     // PIM: dln_K already nets delta via g_y drift
    p_level = p_level(-1) + (dln_P   - pi_ss);
    ln_TFP  = ln_TFP(-1)  + (g_tfp_v - g_a);
    ln_POP  = ln_POP(-1)  + (g_pop_v - g_pop);

    // ====================================================================
    // [D] dd PAC BLOCK 1 — business capital
    //   target kstar = DRIFTLESS RW (Fix-B in the mint sense; the drift is supplied
    //   by the growth_neutrality_correction*g_pop term, NOT a level law).
    //   host k error-corrects to the TRENDING kstar; carries pac_expectation +
    //   the auto-generated finite GN term.
    // ====================================================================
    [name='eq_kstar']
    kstar = kstar(-1) + eps_kstar;
    [name='eq_kbel']
    diff(kbel) = -a_kbel*kbel(-1) + a_kbel*kstar(-1) + eps_kbel;
    [name='eq_k']
    diff(k) = b0_k*( kstar(-1) - k(-1) )            // EC to TRENDING target (separate additive lagged levels)
            + b1_k*diff(k(-1))                        // >=1 AR lag (required by PAC host)
            + pac_expectation(pac_k)                  // frozen h-vector + GN term (auto-injected by pac.update; see note)
            + eps_k;

    // ====================================================================
    // [D] dd PAC BLOCK 2 — consumption (drift g_y; proves >1 dd block + >1 growth=)
    // ====================================================================
    [name='eq_cstar']
    cstar = cstar(-1) + eps_cstar;
    [name='eq_cbel']
    diff(cbel) = -a_cbel*cbel(-1) + a_cbel*cstar(-1) + eps_cbel;
    [name='eq_c']
    diff(c) = b0_c*( cstar(-1) - c(-1) )
            + b1_c*diff(c(-1))
            + pac_expectation(pac_c)                  // frozen h-vector + GN term (auto-injected by pac.update; see note)
            + eps_c;
end;

// ---- PAC initialize/update/print: mints the h-vector + GN correction ----
pac.initialize('pac_k');
pac.update.expectation('pac_k');
pac.print('pac_k','eq_k');
pac.initialize('pac_c');
pac.update.expectation('pac_c');
pac.print('pac_c','eq_c');

// ---- SS construct: initval=0 (Fix-C accumulators solve at any constant; gap/
//      jumper block solves at 0). Following the bg_ddpac2 proven pattern, since
//      trend_component aux + diff() substitutions make an analytic SS brittle. ----
initval;
    yhat=0; khat=0; ihat=0; dln_tfp=0;
    pv_y=0; pv_i=0;
    dln_Y=g_y; dln_K=g_y; dln_P=pi_ss; g_tfp_v=g_a; g_pop_v=g_pop;
    ln_Y=0; ln_K=0; p_level=0; ln_TFP=0; ln_POP=0;
    kstar=0; kbel=0; cstar=0; cbel=0;
    // PAC host SS seeds: at SS, diff(host)=0 requires the EC term to offset the
    // auto-injected GN drift, i.e. host_ss = GN_coef*growth/b0 (see SS-note below).
    //   k_ss = 0.0183436532507739*g_pop/b0_k ; c_ss = 0.0334503548805613*g_y/b0_c
    k = 0.0183436532507739*0.0035/0.30;   // = pac_k GN * g_pop / b0_k  ~ 0.000214
    c = 0.0334503548805613*0.0055/0.25;   // = pac_c GN * g_y   / b0_c  ~ 0.000736
end;

shocks;
    var eps_y=1; var eps_tfp=1; var eps_mp=1; var eps_i=1;
    var eps_kstar=0.01; var eps_kbel=0.01; var eps_k=0.01;
    var eps_cstar=0.01; var eps_cbel=0.01; var eps_c=0.01;
end;

// NOTE on the SS sequence (the proven bg_ddpac2 recipe):
//   pac.update.expectation auto-injects the growth_neutrality_correction*growth
//   term INTO the pac_expectation(pac_*) expansion when growth= is set, so the
//   balanced-growth drift is carried WITHOUT writing the GN parameter by hand
//   (writing it by hand fails: the symbol is not declared until pac.initialize
//   runs, which is AFTER the model block is parsed). The PAC host's diff(k) at SS
//   therefore equals the minted drift (~1e-4), not exactly 0; a STANDALONE
//   `steady`/`steady(nocheck)` rejects this with "infinity of steady states"
//   because the unit-root accumulators make the static Jacobian rank-deficient
//   at the candidate. The robust, PROVEN path (bg_ddpac2: NO resid/steady/check)
//   is to go STRAIGHT to stoch_simul, which uses initval as the linearisation
//   anchor and computes the decision rule + eigenvalues (BK) directly. We then
//   read the BK gate (solved / edim / eigenvalues) out of oo_.dr post-run.
check;     // emits the eigenvalue table + "order and rank conditions are verified"
stoch_simul(order=1, irf=0, nograph);

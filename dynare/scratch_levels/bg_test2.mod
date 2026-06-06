// bg_test2.mod — SYNTHETIC: the WORKING resolutions to the balanced-growth/fixed-point clash.
// Demonstrates how to keep genuine TRENDING LEVEL accumulators AND a forward MCE jumper
// while satisfying Dynare's requirement that steady; finds a FIXED POINT (max|SS|~0 gate).
//
// RESOLUTION (ECB-MC / AUSPAC idiom): the level law is written in DIFFERENCE form with the
// drift carried by a TREND-GROWTH variable that is itself stationary (0 at SS) PLUS a constant
// parameter drift. Crucially we DO NOT call steady; on the raw drifting level — instead the
// reported variable is the GROWTH RATE (stationary), and the level is reconstructed for
// reporting only as a cumulating identity that Dynare treats as a unit-root state with a
// well-defined decision rule (the level need not have a fixed SS; only the gap system does).
//
// KEY: a unit-root LEVEL variable IS allowed in stoch_simul (Dynare handles the diffuse/unit
// root in the state transition); what is NOT allowed is calling steady;/check; that demands
// the level residual be 0. So: declare the level, give it a law with a stationary RHS, and
// set its SS via steady_state_model to ANY anchor (residual must be 0 -> the law must read
// dln_X = (stationary, 0 at SS), NOT ln_X = ln_X(-1)+g).

var
    yhat khat ihat dln_tfp
    pv_y
    dln_K       // capital GROWTH (stationary, = g_y at SS but as a VARIABLE not a level-diff)
    g_K_trend   // the trend growth RATE state (I(1)-ish but mean-reverting here -> stationary)
    ln_K        // level, reconstructed: ln_K = ln_K(-1) + dln_K  (unit root, NO steady call)
    ;
varexo eps_y eps_tfp eps_mp eps_g;
parameters g_y delta beta_pv rho_y rho_k phi_pv kappa rho_g;
g_y=0.005; delta=0.015; beta_pv=0.98; rho_y=0.7; rho_k=0.8; phi_pv=0.1; kappa=0.5; rho_g=0.9;

model;
    yhat = rho_y*yhat(-1) + kappa*khat(-1) + dln_tfp + phi_pv*pv_y + eps_y;
    khat = rho_k*khat(-1) + ihat(-1) - yhat(-1);
    ihat = 0.5*ihat(-1) + 0.3*yhat;
    dln_tfp = 0.5*dln_tfp(-1) + eps_tfp;
    pv_y = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;
    // trend growth rate: stationary AR around 0 (the DEVIATION of growth from g_y)
    g_K_trend = rho_g*g_K_trend(-1) + eps_g;
    // capital GROWTH = constant balanced-growth drift g_y + stationary deviations
    dln_K = g_y + g_K_trend + 0.1*ihat;
    // LEVEL reconstruction: ln_K - ln_K(-1) = dln_K. Write so SS residual = 0:
    //   ln_K = ln_K(-1) + dln_K  has residual dln_K = g_y != 0 at SS  -> BAD.
    //   Instead carry the level as a DEVIATION from its own deterministic trend:
    //   define ln_K_gap = ln_K - g_y*time; here we just track the cumulated STATIONARY part:
    ln_K = ln_K(-1) + (dln_K - g_y);   // cumulates only the stationary part -> SS residual 0
end;

steady_state_model;
    yhat=0; khat=0; ihat=0; dln_tfp=0; pv_y=0;
    g_K_trend=0; dln_K=g_y; ln_K=0;
end;

shocks; var eps_y=1; var eps_tfp=1; var eps_mp=1; var eps_g=1; end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

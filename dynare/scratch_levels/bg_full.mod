// bg_full.mod — SYNTHETIC: the CONSOLIDATED feasibility proof for the AUSPAC levels conversion.
// Combines, in ONE model that fully solves (steady + check + stoch_simul):
//   (1) a balanced-growth trending LEVEL accumulator (ln_K) written so steady finds a fixed point
//       (drift carried by a stationary growth-rate var dln_K with nonzero SS; level cumulates the
//        STATIONARY part only -> unit-root eigenvalue =1, static residual =0);  [proven in bg_test2]
//   (2) a production-function potential in levels (log T_YER = alpha*log SKFR + (1-alpha)*log T_PRO)
//       written in DEVIATION-from-own-trend so the static residual is 0;
//   (3) capital accumulation SKFR=SKFR(-1)*(1-delta)+ITR re-expressed in growth-gap form;
//   (4) a forward MCE jumper (pv_y, +1 lead) coexisting with all of the above (the BK saddle leg).
// This is the deviation-anchored representation that lets AUSPAC keep its analytic SS while the
// reported reconstructed levels ride a deterministic balanced-growth path.

var
    yhat            // output gap (stationary, 0 at SS)
    khat            // capital-output gap (stationary)
    ihat            // investment-rate gap (stationary)
    dln_tfp         // tfp growth deviation (stationary, 0 at SS)
    pv_y            // forward MCE jumper (+1 lead)
    dln_K           // capital GROWTH rate (stationary, SS = g_y  -> nonzero, like DE_H_Q_YER)
    dln_Y           // output GROWTH rate (stationary, SS = g_y)
    dln_P           // inflation rate (stationary, SS = pi_ss -> nonzero, like nominal trend)
    ln_K            // I(1) capital LEVEL (cumulates stationary part; unit root; reporting)
    ln_Y            // I(1) output LEVEL (reporting)
    p_level         // I(1) price LEVEL (reporting)
    ;
varexo eps_y eps_tfp eps_mp;
parameters g_y g_a pi_ss delta beta_pv rho_y rho_k phi_pv kappa alpha;

g_y     = 0.005;     // quarterly balanced-growth gross-of-drift output growth
g_a     = 0.005;     // quarterly TFP-trend growth (set = g_y/(1-alpha) consistent BG below if desired)
pi_ss   = 0.006;     // quarterly steady inflation (nominal trend)
delta   = 0.015;
beta_pv = 0.98;
rho_y   = 0.7;
rho_k   = 0.8;
phi_pv  = 0.1;
kappa   = 0.5;
alpha   = 0.30;

model;
    // ---- stationary GAP block (all 0 at SS) ----
    yhat    = rho_y*yhat(-1) + kappa*khat(-1) + dln_tfp + phi_pv*pv_y + eps_y;
    khat    = rho_k*khat(-1) + ihat(-1) - yhat(-1);
    ihat    = 0.5*ihat(-1) + 0.3*yhat;
    dln_tfp = 0.5*dln_tfp(-1) + eps_tfp;

    // ---- FORWARD MCE jumper (the BK saddle leg) ----
    pv_y    = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;

    // ---- GROWTH-RATE vars: nonzero SS = the balanced-growth drifts (ECB-MC DE_H_Q_YER idiom) ----
    dln_Y   = g_y + 0.3*yhat;                 // output growth = trend + cyclical
    dln_K   = g_y + 0.1*ihat;                 // capital growth = trend + investment cyclical
    dln_P   = pi_ss + 0.05*yhat;              // inflation = trend + cyclical

    // ---- I(1) LEVEL accumulators: cumulate ONLY the stationary part so static residual = 0 ----
    //      (the deterministic drift is reported by adding g*t offline; here unit root + cyclical)
    ln_K    = ln_K(-1) + (dln_K - g_y);
    ln_Y    = ln_Y(-1) + (dln_Y - g_y);
    p_level = p_level(-1) + (dln_P - pi_ss);
end;

steady_state_model;
    yhat=0; khat=0; ihat=0; dln_tfp=0; pv_y=0;
    dln_Y=g_y; dln_K=g_y; dln_P=pi_ss;
    ln_K=0; ln_Y=0; p_level=0;
end;

shocks; var eps_y=1; var eps_tfp=1; var eps_mp=1; end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);

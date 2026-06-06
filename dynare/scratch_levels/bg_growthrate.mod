// bg_growthrate.mod — SYNTHETIC: the CORRECT balanced-growth representation.
// bg_test.mod FAILED: a drifting I(1) level (ln_K = ln_K(-1)+g_y) has a NON-ZERO
// static residual (steady requires f(y,y,y)=0, but ln_K-ln_K(-1)=g_y != 0).
// A drifting level is NOT a fixed point.
//
// RESOLUTION (Dynare way): keep the trending variable as a UNIT-ROOT level by
// writing its law of motion with the diff() operator so the unit root is explicit,
// AND the level enters only via diff()/lags so any constant solves the static eq.
// The DRIFT lives in a stationary GROWTH-RATE variable with a real SS (= g).
//
// Design D-B: balanced growth via (i) stationary growth-rate vars at SS=g,
// (ii) I(1) levels via diff form, (iii) a forward MCE jumper coexisting.

var
    yhat khat ihat dln_tfp pv_y
    g_k         // capital GROWTH rate (stationary, SS = g_y)  <- carries the drift
    ln_K ln_A p_level   // I(1) levels; enter only via diff/lag
    ;
varexo eps_y eps_tfp eps_mp;
parameters g_y g_a pi_ss beta_pv rho_y rho_k phi_pv kappa;

g_y=0.005; g_a=0.004; pi_ss=0.006; beta_pv=0.98;
rho_y=0.7; rho_k=0.8; phi_pv=0.1; kappa=0.5;

model;
    yhat = rho_y*yhat(-1) + kappa*khat(-1) + dln_tfp + phi_pv*pv_y + eps_y;
    khat = rho_k*khat(-1) + ihat(-1) - yhat(-1);
    ihat = 0.5*ihat(-1) + 0.3*yhat;
    dln_tfp = 0.5*dln_tfp(-1) + eps_tfp;
    pv_y = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;     // MCE jumper
    g_k = g_y + 0.1*ihat;                                    // stationary growth, SS=g_y
    diff(ln_K) = g_k;                                        // unit-root level via diff()
    diff(ln_A) = g_a + dln_tfp;
    diff(p_level) = pi_ss + 0.05*yhat;
end;

steady_state_model;
    yhat=0; khat=0; ihat=0; dln_tfp=0; pv_y=0;
    g_k=g_y;          // growth rate has genuine non-zero SS
    ln_K=0; ln_A=0; p_level=0;   // levels enter via diff -> any value solves static
end;

shocks; var eps_y=1; var eps_tfp=1; var eps_mp=1; end;
check;
stoch_simul(order=1, irf=0, nograph);

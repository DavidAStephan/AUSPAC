// bg_test.mod — SYNTHETIC: does Dynare 7.0 solve a GROWING (balanced-growth) SS
// with (a) I(1) trending LEVEL accumulators (capital, productivity, price level)
// AND (b) a forward MCE jumper (present-value recursion, +1 lead) coexisting?
//
// STRATEGY = the ECB-MC / RBA-MARTIN approach the user mandates: do NOT detrend.
// Write genuine trending levels; achieve a FIXED POINT by writing the model in
// STATIONARISED RATIO/GAP objects where Dynare needs a fixed SS, while letting the
// raw level accumulators run on a deterministic balanced-growth path supplied via
// steady_state_model. Test 3 designs:
//   D-A: pure detrended/ratio form (everything stationary) + 1 jumper  -> expect PASS
//   (this file). If PASS, balanced growth is representable & jumper coexists.

var
    yhat        // output gap (stationary)
    khat        // capital-output ratio gap (stationary)
    ihat        // investment-rate gap (stationary)
    dln_tfp     // tfp growth deviation (stationary, 0 at SS)
    pv_y        // forward PV jumper (MCE, +1 lead): expected discounted output gap
    ln_K        // capital LEVEL accumulator (I(1), grows at g at SS)
    ln_A        // TFP LEVEL accumulator (I(1), grows at g_a at SS)
    p_level     // price LEVEL accumulator (I(1), grows at pi at SS)
    ;
varexo eps_y eps_tfp eps_mp;
parameters g_y g_a pi_ss delta beta_pv rho_y rho_k phi_pv kappa;

g_y     = 0.005;     // quarterly trend output growth (balanced growth drift)
g_a     = 0.004;     // quarterly trend TFP growth
pi_ss   = 0.006;     // quarterly steady inflation
delta   = 0.015;     // quarterly depreciation
beta_pv = 0.98;      // PV discount
rho_y   = 0.7;
rho_k   = 0.8;
phi_pv  = 0.1;
kappa   = 0.5;

model;
    // (1) stationary output-gap law (backward) — driven by capital gap + tfp + the jumper
    yhat = rho_y*yhat(-1) + kappa*khat(-1) + dln_tfp + phi_pv*pv_y + eps_y;

    // (2) capital-output ratio gap (stationary error-correction)
    khat = rho_k*khat(-1) + ihat(-1) - yhat(-1);

    // (3) investment-rate gap
    ihat = 0.5*ihat(-1) + 0.3*yhat;

    // (4) tfp growth deviation (stationary AR, mean 0)
    dln_tfp = 0.5*dln_tfp(-1) + eps_tfp;

    // (5) FORWARD MCE JUMPER: present value of output gap (contraction map, +1 lead)
    pv_y = (1-beta_pv)*yhat + beta_pv*pv_y(+1) + eps_mp;

    // (6) capital LEVEL accumulator: grows at g_y at SS (balanced growth path)
    //     ln_K - ln_K(-1) = g_y + (investment-rate gap channel)
    ln_K = ln_K(-1) + g_y + 0.1*ihat;

    // (7) TFP LEVEL accumulator: grows at g_a at SS
    ln_A = ln_A(-1) + g_a + dln_tfp;

    // (8) price LEVEL accumulator: grows at pi_ss at SS
    p_level = p_level(-1) + pi_ss + 0.05*yhat;
end;

steady_state_model;
    yhat    = 0;
    khat    = 0;
    ihat    = 0;
    dln_tfp = 0;
    pv_y    = 0;
    ln_K    = 0;   // anchor the LEVEL at 0 in period 0; it then drifts at g_y
    ln_A    = 0;
    p_level = 0;
end;

shocks;
    var eps_y    = 1;
    var eps_tfp  = 1;
    var eps_mp   = 1;
end;


resid;
steady;
stoch_simul(order=1, irf=0, nograph);

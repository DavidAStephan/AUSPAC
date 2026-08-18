// aux_business_inv_m.mod — Route B1 (2026-06-25): regeneration aux for the MINING-investment PAC (pac_ib_m).
// Clone of aux_business_inv_nm.mod, retargeted to the mining-investment target ib_m_hat, which error-corrects to
// the COMMODITY quasi-rent cash flow (cf_ibm_gap = (1-s_rent_m)*pcom_gap). Adds pcom_gap as a belief-VAR state
// (B1, the commodity-price gap accumulator) so the h-vector discounts the mean-reverting commodity cycle correctly
// (the analytical growth-neutral form used by pac_ib_nm would mis-forecast a mean-reverting driver). Generates
// h_pac_ib_m_* for au_pac.mod. ib_hat/rKB_hat/CIT (nm-specific) dropped.
// --+ options: stochastic,json=compute +--

var
    yhat_au         yhat_nm         q_m_gap
    yhat_nmk_gap    yhat_dw_gap
    pi_au_gap       i_gap           i_gap_lag       u_gap
    yhat_us         pi_us_gap
    ibar            pibar_au        pibar_us
    piQ             pi_m            dln_pcom
    pcom_gap        pcom_bar
    ib_m_hat
    ln_ib_m_level
;

varexo
    eps_q           eps_i           eps_pi          eps_q_us
    eps_pi_us       eps_ibar        eps_pibar_au    eps_pibar_us
    eps_u_gap       eps_piQ         eps_pi_m        eps_pcom
    eps_var_ibm     eps_ib_m
    eps_q_m
    eps_q_nmk       eps_q_dw        eps_tot_perm
;

parameters
    delta           lambda_q        sigma_q
    lambda_i        alpha_i         beta_i
    a1_i            a2_i            beta_i_belief   beta_u_belief
    lambda_pi       kappa_pi
    lambda_q_us     lambda_pi_us    kappa_pi_us
    lambda_ibar     lambda_pibar    lambda_pibar_us
    rho_u_gap       okun_coeff      w_okun_nm       w_okun_nmk      w_okun_m
    alpha_pc        beta_pc_m       gamma_oil
    i_ss            pi_ss_au        pi_ss_us
    rho_piQ         rho_pm          rho_pcom
    beta_pac
    w_qn_m          rho_qm          psi_qm          psi_qm_wd
    w_qn_nm         w_qn_nmk        w_qn_dw
    rho_nmk         beta_nmk_xed    beta_nmk_c      rho_dw
    rho_pcomgap     rho_ibm_aux     theta_ibm_cf    s_rent_m
    b0_ibm          b1_ibm          b3_ibm
;

// E-SAT structural (synced to aux_business_inv_nm.mod / production belief vintage)
lambda_q        = 0.6769;       sigma_q         = 0.0042;       delta           = 0.0033;   // ESAT-BVAR 2026-07-03 final (sigma_q calibrated live-consistent)
lambda_i        = 0.1;
alpha_i         = 0.0294;       beta_i          = 0.0837;   // alpha_i = belief-row inflation leg; ESAT-BVAR conditional re-fit at a1_i=0.93, 2026-08-18 (mirrors alpha_i_belief; see au_pac.mod)
a1_i            = 0.93;          a2_i            = 0.0;          beta_i_belief   = 0.10;        beta_u_belief   = 4.80;   // ESAT-BVAR conditional re-fit at a1_i=0.93, 2026-08-18 (see au_pac.mod beta_u_belief)
lambda_q_us     = 0.8954;       lambda_pi_us    = 0.6529;       kappa_pi_us     = 0.0131;
lambda_ibar     = 0.985;        lambda_pibar    = 0.93;         lambda_pibar_us = 0.93;
i_ss            = 1.0491;       pi_ss_au        = 0.625;        pi_ss_us        = 0.5;
gamma_oil       =  0.0048;   // ESAT-BVAR REFIT 2026-08-10 (prior widened to >= OLS se; was 0.0239 at 5% contraction, data say ~0)
lambda_pi       =   0.2578;   // ESAT-BVAR REFIT 2026-08-10 (SUR spillover from the widened row; was 0.2531)
kappa_pi        =         5.1182;   // ESAT-BVAR REFIT 2026-08-10: the flat-AU-Phillips reading was a COVID artefact (was 5.1182 at 1% contraction)
alpha_pc        =   -0.0002;   // ESAT-BVAR REFIT 2026-08-10 (SUR spillover; still ~0 at the LAGGED timing a companion must use)
beta_pc_m       =  0.0193;    // ESAT-BVAR REFIT 2026-08-10 (prior widened; was a wrong-signed prior at exactly 0 -- the gate the FX belief state died at)
rho_u_gap       =   0.8261;   // ESAT-BVAR REFIT 2026-08-10 (repaired L2 layer + persistence prior widened to >= OLS se; was 0.9123 prior-dominated)
okun_coeff      = -0.1143;   // ESAT-BVAR 2026-07-03
w_okun_nm       = 0.885216;    w_okun_nmk      = 0.108147;   w_okun_m        = 0.006637;   // F2 (2026-07-04 industry-PAC audit): EMPLOYMENT-relevance Okun weights, share_n x LR emp-elasticity,
                                                                          // normalized over belief states: nm 0.644x1.0, nmk 0.31x0.2538, m 0.02x0.2414; dwellings 0 (no employment leg),
                                                                          // agriculture excluded (no belief state -- weather-blind by design). Sum = 1 -> okun_coeff keeps its aggregate scale.
rho_piQ         = 0.85;         rho_pm          = 0.2230;       rho_pcom        = 0.3839;
beta_pac        = 0.98;
w_qn_m = 0.1180; rho_qm = 0.6301; psi_qm = 0.0; psi_qm_wd = 0.0467;
w_qn_nm = 0.6043; w_qn_nmk = 0.1849; w_qn_dw = 0.0928;
rho_nmk = 0.2134; beta_nmk_xed = 0.08; beta_nmk_c = 0.12; rho_dw = 0.945;

// MINING-investment block (synced to au_pac.mod)
rho_pcomgap  = 0.90;     // commodity-cycle persistence = (1-lambda_pcom) (P3, matches production at lambda_pcom=0.10; half-life ~6.6q)
rho_ibm_aux  = 0.694;    // DEAD as of F1b (2026-08-14) -- Dynare lists it unused on every build of this file.
                         // It was the AR persistence of the OLD wrong-signed target (register 1.-43); the target is
                         // now the static faithful map of the live one and carries no smoothing. It is ALSO dead in
                         // au_pac.mod. Left declared so this change moves the parameter count by exactly +1 (the new
                         // h-vector loading) and nothing else; retiring the two dead copies is its own small job.
theta_ibm_cf = 1.9898;   // target loading on the quasi-rent cash-flow gap
s_rent_m     = 0.50;     // resource-rent share to the fixed factor
b0_ibm       = 0.1269;   // mining-inv ECM speed
b1_ibm       = 0.0742;   // mining-inv growth persistence
b3_ibm       = 0.0986;   // mining-inv SR response to dln_pcom

var g_gap;                              // E4 fiscal belief state
varexo eps_g;                           // shared with the live fiscal shock
parameters rho_g_belief phi_g_belief;   // E4
rho_g_belief = 0.7399; phi_g_belief = 0.0284;   // E4. rho_g_belief: ESAT-BVAR REFIT 2026-08-10 (was 0.8823 prior-dominated at 4% contraction; free OLS 0.5969 t=8.19). phi_g_belief unchanged (data-informed, 51%).
var s_gap;                              // F5 FX belief state (2026-07-04; E4 pattern)
var s_gap_lag;                          // F5: lag state (i_gap_lag pattern) for the Delta-s ERPT leg
varexo eps_s;                           // shared with the live FX shock
parameters rho_s_belief b_pm_s_belief;
rho_s_belief = 0.775;                   // = live rho_s (UIP gap persistence)
b_pm_s_belief = 54.9;                   // Delta-s ERPT into import-price beliefs = live at-the-dock b_sr_pm (0.5494) x100 fraction->percent

var_model(model_name = esat_business_inv_m, structural,
    eqtags = [
        'var_g_gap', 'var_s_gap', 'var_s_gap_lag', 'var_yhat_nm', 'var_q_m_gap', 'var_yhat_nmk_gap', 'var_yhat_dw_gap', 'var_i_gap', 'var_i_gap_lag', 'var_pi_au_gap', 'var_u_gap',
        'var_yhat_us', 'var_pi_us_gap',
        'var_ibar', 'var_pibar_au', 'var_pibar_us',
        'var_piQ', 'var_pi_m', 'var_dln_pcom',
        'var_pcom_gap', 'var_pcom_bar',
        'var_ib_m'
    ]);

pac_model(auxiliary_model_name = esat_business_inv_m, discount = beta_pac, model_name = pac_ib_m);

model;

    [name = 'var_yhat_nm']
    yhat_nm = lambda_q*yhat_nm(-1) - sigma_q*(i_gap(-1) - pi_au_gap(-1)) + delta*yhat_us(-1) + phi_g_belief*g_gap(-1) + eps_q;

    [name = 'var_g_gap']
    g_gap = rho_g_belief*g_gap(-1) + eps_g;

    [name = 'var_s_gap']
    s_gap = rho_s_belief*s_gap(-1) + eps_s;   // F5: FX persistence visible to PAC expectations (shared live shock)

    [name = 'var_s_gap_lag']
    s_gap_lag = s_gap(-1);

    [name = 'var_q_m_gap']
    q_m_gap = rho_qm*q_m_gap(-1) + psi_qm*dln_pcom(-1) + psi_qm_wd*yhat_us(-1) + eps_q_m;

    [name = 'var_yhat_nmk_gap']
    yhat_nmk_gap = rho_nmk*yhat_nmk_gap(-1) + beta_nmk_xed*yhat_us(-1) + beta_nmk_c*yhat_nm(-1) + eps_q_nmk;

    [name = 'var_yhat_dw_gap']
    yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + eps_q_dw;

    [name = 'def_yhat_au']
    yhat_au = w_qn_m*q_m_gap + w_qn_nm*yhat_nm + w_qn_nmk*yhat_nmk_gap + w_qn_dw*yhat_dw_gap;

    [name = 'var_i_gap']
    i_gap = a1_i*i_gap(-1) + a2_i*i_gap_lag(-1) + alpha_i*pi_au_gap(-1) - beta_u_belief*u_gap + eps_i;   // ESAT-BVAR: contemp u (triangular A0)

    [name = 'var_i_gap_lag']
    i_gap_lag = i_gap(-1);

    [name = 'var_pi_au_gap']
    pi_au_gap = lambda_pi*pi_au_gap(-1) + kappa_pi*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1))
              + alpha_pc*(piQ(-1) - pibar_au(-1)) + beta_pc_m*(pi_m(-1) - pibar_au(-1))
              + gamma_oil*dln_pcom(-1) + eps_pi;

    [name = 'var_u_gap']
    u_gap = rho_u_gap*u_gap(-1) + okun_coeff*(w_okun_m*q_m_gap + w_okun_nm*yhat_nm + w_okun_nmk*yhat_nmk_gap) + eps_u_gap;   // ESAT-BVAR: contemp combination (triangular A0)

    [name = 'var_yhat_us']
    yhat_us = lambda_q_us*yhat_us(-1) + eps_q_us;

    [name = 'var_pi_us_gap']
    pi_us_gap = lambda_pi_us*pi_us_gap(-1) + kappa_pi_us*yhat_us(-1) + eps_pi_us;

    [name = 'var_ibar']
    ibar = lambda_ibar*ibar(-1) + (1-lambda_ibar)*i_ss + eps_ibar;

    [name = 'var_pibar_au']
    pibar_au = lambda_pibar*pibar_au(-1) + (1-lambda_pibar)*pi_ss_au + eps_pibar_au;

    [name = 'var_pibar_us']
    pibar_us = lambda_pibar_us*pibar_us(-1) + (1-lambda_pibar_us)*pi_ss_us + eps_pibar_us;

    [name = 'var_piQ']
    piQ = rho_piQ*piQ(-1) + (1-rho_piQ)*pi_ss_au + eps_piQ;

    [name = 'var_pi_m']
    pi_m = rho_pm*pi_m(-1) + (1-rho_pm)*pi_ss_au + b_pm_s_belief*(s_gap(-1) - s_gap_lag(-1)) + eps_pi_m;   // F5: Delta-s ERPT leg -- gives the FX state a transmission channel (impact-matched to live b_sr_pm)

    [name = 'var_dln_pcom']
    dln_pcom = rho_pcom*dln_pcom(-1) + eps_pcom;

    [name = 'var_pcom_gap']
    // commodity-price gap accumulator (B1 new belief state). Lagged dln_pcom -> clean VAR(1) (one-period timing
    // seam vs the contemporaneous structural pcom_gap; immaterial for the multi-period PAC forecast).
    pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom(-1) - eps_tot_perm;   // F1b: a permanent trend innovation raises pcom_bar and so OPENS a negative gap, exactly as live

    [name = 'var_pcom_bar']
    // F1b (2026-08-14): the commodity TREND level, a driftless random walk -- the live pcom_bar.
    // Without it the companion cannot tell a permanent shock from a transitory one: it sees only
    // pcom_gap, which FALLS when the trend rises, so it forecast the target DOWN after a permanent
    // terms-of-trade GAIN. An information limitation, not a parameterisation one.
    pcom_bar = pcom_bar(-1) + eps_tot_perm;

    [name = 'var_ib_m']
    // F1b: the faithful map of the live target's commodity component, ib_m_hat = theta*(1-s_rent)*pcom_level/100,
    // with pcom_level == pcom_gap + pcom_bar. The old AR(rho_ibm_aux) smoothing toward +A*pcom_gap is GONE: it was
    // the wrong-signed object (register 1.-43).
    ib_m_hat = (theta_ibm_cf*(1-s_rent_m)/100)*(pcom_gap(-1) + pcom_bar(-1)) + eps_var_ibm;

    [name = 'eq_dln_ib_m_pac']
    diff(ln_ib_m_level) = b0_ibm*(ib_m_hat(-1) - ln_ib_m_level(-1))
                        + b1_ibm*diff(ln_ib_m_level(-1))
                        + pac_expectation(pac_ib_m)
                        + b3_ibm*(dln_pcom/100)
                        + eps_ib_m;

end;

shocks;
    var eps_g;          stderr 0.0030;   // E4, live-shared fiscal shock
    var eps_s;          stderr 0.03;     // F5, live-shared FX shock
    var eps_q;          stderr 0.527;
    var eps_i;          stderr 0.110;
    var eps_pi;         stderr 0.590;
    var eps_q_us;       stderr 1.138;
    var eps_pi_us;      stderr 0.319;
    var eps_ibar;       stderr 0.01;
    var eps_pibar_au;   stderr 0.01;
    var eps_pibar_us;   stderr 0.01;
    var eps_u_gap;      stderr 0.05;
    var eps_piQ;        stderr 0.571;
    var eps_pi_m;       stderr 0.5;
    var eps_pcom;       stderr 3.0;
    var eps_var_ibm;    stderr 0.01;
    var eps_ib_m;       stderr 2.78;
    var eps_q_m;        stderr 0.03;
    var eps_q_nmk;      stderr 0.03;
    var eps_q_dw;       stderr 0.03;
    var eps_tot_perm;   stderr 0.05;   // F1b, live-shared permanent commodity-trend shock
end;

pac.initialize('pac_ib_m');

// ============================================================================
// F1b (2026-08-14): FORCE kind='dl'. THIS LINE IS LOAD-BEARING -- see register 1.-43.
// ============================================================================
// Dynare's hVectors.m implements three PAC conventions from Brayton, Davis & Tulip (2000):
//   'll' (A.84) stationary target;  'dl' (A.74) NON-stationary target, in LEVELS in the aux model;
//   'dd' (A.79) target enters the aux model in FIRST DIFFERENCES.
// +pac/+update/parameters.m:144-160 INFERS the kind, and can only ever infer 'll' or 'dd' --
// never 'dl'. It is settable only through the documented user override at line 171.
//
// The live target ib_m_hat = theta*(1-s_rent)*pcom_level/100 + ln_Leff_cyc is I(1) (pcom_level
// error-corrects to the random walk pcom_bar), and it enters this companion in LEVELS. That is
// the textbook 'dl' case. Dynare would infer 'll'.
//
// WHY IT MATTERS -- this is what sank the first fix (87f993ed, reverted c5dab9c3). Under 'll' the
// expectation is a discounted sum of expected future target LEVELS, which is only coherent when the
// target mean-reverts to zero. Give 'll' a unit-root state and the expectation term never dies: the
// long-run error correction b0*(target-x) + pac_exp = 0 with pac_exp -> b0*target yields x -> 2*target.
// Dynare mints h on the trend state as EXACTLY b0_ibm*A, and the long run DOUBLES. Verified: the
// 'll' vector reproduces the reverted commit's numbers to every digit, ratio 2.0000.
// Under 'dl' that same slot carries -b0 on the target's own lag, the doubling cancels, and the
// long-run ratio is 1.0000 by construction.
//
// 'll' is ALSO why pac_model(..., growth=) returned NaN: hVectors.m:66-67 returns lrcp = NaN for
// 'll' by design. That NaN was not a bug, it was Dynare declining to define growth neutrality for a
// target it had classified as stationary.
M_.pac.pac_ib_m.kind = 'dl';

pac.update.expectation('pac_ib_m');
pac.print('pac_ib_m', 'eq_dln_ib_m_pac');

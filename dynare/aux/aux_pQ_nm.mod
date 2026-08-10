// P3.4 CLONE: structurally identical to aux_pQ.mod (shared belief yhat_b + target);
// generates h_pac_pQ_nm_* == aggregate in P3.4. P3.6 rewrites the belief here.
// --+ options: stochastic,json=compute +--
// =========================================================================
// aux_pQ.mod — Phase L2.A regeneration aux file for VA-price PAC equation
//
// PURPOSE (estimation only, never simulated directly): use Dynare's
// var_model + pac_model infrastructure to compute the closed-form
// expectation formula for pac_expectation(pac_pQ_nm). The h-coefficients
// are then patched into the simulation au_pac.mod.
//
// Reconstructed 2026-05-28 from the pre-cleanup template (commit 7995ce7^)
// with parameter values resynced to the post-L2-OLS / Phase L2.A
// production calibration in au_pac.mod.
// =========================================================================

var
    yhat_au         yhat_nm         q_m_gap
    yhat_nmk_gap    yhat_dw_gap
    pi_au_gap       i_gap           i_gap_lag       u_gap
    yhat_us         pi_us_gap
    ibar            pibar_au        pibar_us
    piQ             pi_m            dln_pcom
    pi_w_gap
    tau_GST_gap
    piQ_hat
    pQ_level
;

varexo
    eps_q           eps_i           eps_pi          eps_q_us
    eps_pi_us       eps_ibar        eps_pibar_au    eps_pibar_us
    eps_u_gap       eps_piQ         eps_pi_m        eps_pcom
    eps_pi_w        eps_tau_GST     eps_var_pQ      eps_pQ
    eps_q_m
    eps_q_nmk       eps_q_dw
;

parameters
    lambda_q        sigma_q         delta
    lambda_i        alpha_i         beta_i
    a1_i            a2_i            beta_i_belief   beta_u_belief
    lambda_pi       kappa_pi
    lambda_q_us     lambda_pi_us    kappa_pi_us
    lambda_ibar     lambda_pibar    lambda_pibar_us
    rho_u_gap       okun_coeff      w_okun_nm       w_okun_nmk      w_okun_m
    alpha_pc        beta_pc_m       gamma_oil
    i_ss            pi_ss_au        pi_ss_us
    rho_pQ_aux      a_pQ_y          a_pQ_i          a_pQ_pi         a_pQ_u          a_pQ_w
    rho_piQ
    rho_pm          rho_pcom
    rho_pi_w_gap    a_w_pi          a_w_u
    rho_tau_GST     a_pQ_GST
    b0_pQ           b1_pQ           b2_pQ
    beta_pac
    w_qn_m          rho_qm          psi_qm          psi_qm_wd
    w_qn_nm         w_qn_nmk        w_qn_dw
    rho_nmk         beta_nmk_xed    beta_nmk_c         rho_dw
;

// -----------------------------------------------------------------------
// Calibration — synced to production au_pac.mod (post-L2 OLS + Phase L2.A).
// E-SAT structural calibrations that survived L2 OLS (lambda_q, sigma_q,
// lambda_i, alpha_i, beta_i, lambda_q_us, lambda_pi_us, kappa_pi_us,
// trend persistences, i_ss, pi_ss_*).
// -----------------------------------------------------------------------
lambda_q        = 0.6769;       sigma_q         = 0.0042;       delta           = 0.0033;   // ESAT-BVAR 2026-07-03 final (sigma_q calibrated live-consistent)
lambda_i        = 0.1;          // BELIEF vintage = lambda_i_belief in au_pac.mod (FULL P0 tamed rate belief; LIVE rule 0.9576).
                                // The frozen h_pac vectors are generated UNDER THIS VALUE (verified 2026-06-10: 0.9576 does NOT reproduce them).
alpha_i         = 0.0441;       beta_i          = 0.0837;   // alpha_i = the belief-row inflation leg (ESAT-BVAR 2026-07-03; aux-local, mirrors alpha_i_belief)
// Fix-C (2026-06-23) GE/peer-persistence belief rate: MONOTONE AR(1) at rho=0.85 (a1_i; a2_i=0, the i_gap_lag
// state is retained but INERT -- kept for optional future AR(2)/cyclical re-activation). PEER-CONSISTENT
// (MARTIN 0.7 / FR-BDF 0.93 range), RETIRING the lambda_i=0.1 detune. The rate-PV is bounded by the (1-beta_uip)
// NORMALIZED pv_i_uip weight (build_pv_var), not by detuning. pv_i 0.003->0.136 -> term structure RESPONDS.
a1_i            = 0.85;          a2_i            = 0.0;        beta_i_belief   = 0.10;        beta_u_belief   = 9.90;   // B1 full-swap: impact-matched Okun-equiv (0.10/|okun_coeff|0.13). u_gap response replaces output aggregate.
lambda_q_us     = 0.8954;       lambda_pi_us    = 0.6529;       kappa_pi_us     = 0.0131;
lambda_ibar     = 0.985;        lambda_pibar    = 0.93;         lambda_pibar_us = 0.93;
i_ss            = 1.0491;       pi_ss_au        = 0.625;        pi_ss_us        = 0.5;

// L2 OLS overrides (au_pac.mod lines 723-724, 1922-1929) — AU point estimates
lambda_pi       =   0.2578;   // ESAT-BVAR REFIT 2026-08-10 (SUR spillover from the widened row; was 0.2531)
kappa_pi        =         5.1182;   // ESAT-BVAR REFIT 2026-08-10: the flat-AU-Phillips reading was a COVID artefact (was 5.1182 at 1% contraction)
alpha_pc        =   -0.0002;   // ESAT-BVAR REFIT 2026-08-10 (SUR spillover; still ~0 at the LAGGED timing a companion must use)
beta_pc_m       =  0.0193;    // ESAT-BVAR REFIT 2026-08-10 (prior widened; was a wrong-signed prior at exactly 0 -- the gate the FX belief state died at)
gamma_oil       =   0.0048;   // ESAT-BVAR REFIT 2026-08-10 (prior widened to >= OLS se; was 0.0239 at 5% contraction, data say ~0)
rho_u_gap       =   0.8261;   // ESAT-BVAR REFIT 2026-08-10 (repaired L2 layer + persistence prior widened to >= OLS se; was 0.9123 prior-dominated)
okun_coeff      = -0.1143;   // ESAT-BVAR 2026-07-03
w_okun_nm       = 0.885216;    w_okun_nmk      = 0.108147;   w_okun_m        = 0.006637;   // F2 (2026-07-04 industry-PAC audit): EMPLOYMENT-relevance Okun weights, share_n x LR emp-elasticity,
                                                                          // normalized over belief states: nm 0.644x1.0, nmk 0.31x0.2538, m 0.02x0.2414; dwellings 0 (no employment leg),
                                                                          // agriculture excluded (no belief state -- weather-blind by design). Sum = 1 -> okun_coeff keeps its aggregate scale.

// Auxiliary regression for piQ_hat (Phase W posteriors, locked in production)
rho_pQ_aux      =  0.334;
a_pQ_y          =  0.043;
a_pQ_i          = -0.021;
a_pQ_pi         =  0.007;
a_pQ_u          = -0.021;
a_pQ_w          =  0.4367;      // wage→piQ_hat (AU OLS Phase U)

// AR(1) reduced forms for VAR companion matrix purposes (agents' beliefs;
// the structural dynamics of these variables live in au_pac.mod)
rho_piQ         =  0.85;        // piQ AR(1) — agents' belief (no production override)
rho_pm          =  0.2230;      // AU OLS (was 0.28)
rho_pcom        =  0.3839;        // unchanged

// Wage Phillips reduced form (agents' belief — no production override)
rho_pi_w_gap    =  0.21;        a_w_pi          = 0.35;         a_w_u           = -0.05;

// GST tax-gap process (Round 6 calibration)
rho_tau_GST     =  0.90;        a_pQ_GST        = 0.05;

// VA-price PAC short-run coefficients (L2 OLS post-Phase L2)
b0_pQ           =  0.2577;   // re-transcribed 2026-07-03 (current data chain);      // ECM speed (L2 OLS; was 0.0294)
b1_pQ           =  0.3037;      // re-transcribed 2026-07-03 (current data chain); piQ lag (L2 OLS)
b2_pQ           = -0.0760;      // yhat_au contemp (L2 OLS, wrong-signed insig; was 0.0022)

beta_pac        =  0.98;
w_qn_m = 0.1180; rho_qm = 0.6301; psi_qm = 0.0; psi_qm_wd = 0.0467;   // synced to production (zeroed 2026-06-09)
w_qn_nm = 0.6043; w_qn_nmk = 0.1849; w_qn_dw = 0.0928;
rho_nmk = 0.2134; beta_nmk_xed = 0.08; beta_nmk_c = 0.12; rho_dw = 0.945;   // P4.2 real AR(1) belief persistences

// -----------------------------------------------------------------------
// var_model declaration: equation order defines the companion-matrix Φ
// row/column ordering. Must match the state order assumed by
// au_pac.mod's pac_expectation_pac_pQ definition.
// -----------------------------------------------------------------------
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

var_model(model_name = esat_pQ, structural,
    eqtags = [
        'var_g_gap', 'var_s_gap', 'var_s_gap_lag', 'var_yhat_nm', 'var_q_m_gap', 'var_yhat_nmk_gap', 'var_yhat_dw_gap', 'var_i_gap', 'var_i_gap_lag', 'var_pi_au_gap', 'var_u_gap',
        'var_yhat_us', 'var_pi_us_gap',
        'var_ibar', 'var_pibar_au', 'var_pibar_us',
        'var_piQ', 'var_pi_m', 'var_dln_pcom',
        'var_pi_w_gap',
        'var_tau_GST_gap',
        'var_piQ_hat'
    ]);

pac_model(auxiliary_model_name = esat_pQ, discount = beta_pac, model_name = pac_pQ_nm);

model;

    // ---------------------------------------------------------------
    // E-SAT core equations (pure-VAR form, lagged-only RHS)
    // ---------------------------------------------------------------
    // P3.1 (overlap demote/alias): the belief-VAR state is yhat_b (a clean AR
    // following yhat_au's law); the structural aggregate yhat_au is DEMOTED to a
    // non-var_model variable (identity below) so it can appear contemporaneously
    // in the PAC host without being a var_model self-reference. Bit-identical now;
    // in P3.6 only yhat_b's law is rewritten (to carry yhat_nm + q_m_gap beliefs).
    // P3.6: belief carries yhat_nm (non-mining gap) + q_m_gap (mining gap, real AR); yhat_au = combination alias.
    [name = 'var_yhat_nm']
    yhat_nm = lambda_q*yhat_nm(-1) - sigma_q*(i_gap(-1) - pi_au_gap(-1)) + delta*yhat_us(-1) + phi_g_belief*g_gap(-1) + eps_q;

    [name = 'var_g_gap']
    g_gap = rho_g_belief*g_gap(-1) + eps_g;

    [name = 'var_s_gap']
    s_gap = rho_s_belief*s_gap(-1) + eps_s;   // F5: FX persistence visible to PAC expectations (shared live shock)

    [name = 'var_s_gap_lag']
    s_gap_lag = s_gap(-1);

    [name = 'var_q_m_gap']
    q_m_gap = rho_qm*q_m_gap(-1) + psi_qm*dln_pcom(-1) + psi_qm_wd*yhat_us(-1) + eps_q_m;   // T2.2: world-demand leg (synced)

    // P4.2 REAL belief laws (was P4.1 4-state-COLLAPSED clones of yhat_nm's law):
    // pure AR(1). ph_gap & G-routing are realized-side free drivers, NOT in the
    // belief, so the nmk/dw belief laws are pure AR(1). beta_nmk=0 (near-acyclical).
    [name = 'var_yhat_nmk_gap']
    yhat_nmk_gap = rho_nmk*yhat_nmk_gap(-1) + beta_nmk_xed*yhat_us(-1) + beta_nmk_c*yhat_nm(-1) + eps_q_nmk;   // DEMAND-DRIVEN belief (2026-06-24 Q4): companion synced to the realized demand-determined non-market (intl-edu yhat_us + market-demand yhat_nm). Was acyclical rho_nmk*lag.

    [name = 'var_yhat_dw_gap']
    yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + eps_q_dw;

    [name = 'def_yhat_au']
    yhat_au = w_qn_m*q_m_gap + w_qn_nm*yhat_nm + w_qn_nmk*yhat_nmk_gap + w_qn_dw*yhat_dw_gap;

    [name = 'var_i_gap']
    // Fix-C: AR(2) cyclical policy-rate belief + ungated Taylor; i_gap_lag carries i_gap(-2).
    i_gap = a1_i*i_gap(-1) + a2_i*i_gap_lag(-1) + alpha_i*pi_au_gap(-1) - beta_u_belief*u_gap + eps_i;   // ESAT-BVAR: contemp u (triangular A0)

    [name = 'var_i_gap_lag']
    i_gap_lag = i_gap(-1);

    [name = 'var_pi_au_gap']
    pi_au_gap = lambda_pi*pi_au_gap(-1) + kappa_pi*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + alpha_pc*(piQ(-1) - pibar_au(-1)) + beta_pc_m*(pi_m(-1) - pibar_au(-1)) + gamma_oil*dln_pcom(-1) + eps_pi;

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

    // Structural states reduced to AR(1) for var_model purposes
    [name = 'var_piQ']
    piQ = rho_piQ*piQ(-1) + (1-rho_piQ)*pi_ss_au + eps_piQ;

    [name = 'var_pi_m']
    pi_m = rho_pm*pi_m(-1) + (1-rho_pm)*pi_ss_au + b_pm_s_belief*(s_gap(-1) - s_gap_lag(-1)) + eps_pi_m;   // F5: Delta-s ERPT leg -- gives the FX state a transmission channel (impact-matched to live b_sr_pm)

    [name = 'var_dln_pcom']
    dln_pcom = rho_pcom*dln_pcom(-1) + eps_pcom;

    // Wage inflation gap reduced form (agents' belief)
    [name = 'var_pi_w_gap']
    pi_w_gap = rho_pi_w_gap*pi_w_gap(-1) + a_w_pi*pi_au_gap(-1) + a_w_u*u_gap(-1) + eps_pi_w;

    // GST tax-gap reduced form
    [name = 'var_tau_GST_gap']
    tau_GST_gap = rho_tau_GST*tau_GST_gap(-1) + eps_tau_GST;

    // piQ_hat auxiliary projection (the trend_component target for the PAC)
    [name = 'var_piQ_hat']
    piQ_hat = rho_pQ_aux*piQ_hat(-1) + a_pQ_y*yhat_nm(-1) + a_pQ_i*i_gap(-1) + a_pQ_pi*pi_au_gap(-1) + a_pQ_u*u_gap(-1) + a_pQ_w*pi_w_gap(-1) + a_pQ_GST*tau_GST_gap(-1) + eps_var_pQ;

    // VA-price PAC equation — this is what pac.print expands
    [name = 'eq_piQ_pac']
    diff(pQ_level) = b0_pQ*(piQ_hat(-1) - pQ_level(-1))
                   + b1_pQ*diff(pQ_level(-1))
                   + pac_expectation(pac_pQ_nm)
                   + b2_pQ*yhat_au
                   + eps_pQ;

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
    var eps_pi_w;       stderr 0.1407;
    var eps_tau_GST;    stderr 0.10;
    var eps_var_pQ;     stderr 0.01;
    var eps_pQ;         stderr 0.571;
    var eps_q_m;        stderr 0.03;
    var eps_q_nmk;      stderr 0.03;
    var eps_q_dw;       stderr 0.03;
end;

pac.initialize('pac_pQ_nm');
pac.update.expectation('pac_pQ_nm');
pac.print('pac_pQ_nm', 'eq_piQ_pac');

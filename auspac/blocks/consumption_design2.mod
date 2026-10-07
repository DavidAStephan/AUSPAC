// --+ options: stochastic,json=compute +--
// =========================================================================
// consumption_design2.mod — DESIGN II on the REAL companion (register §1.-70
// Step 1, the checkpoint-1 evidence package).
//
// WHAT THIS IS. A verbatim port of the production consumption belief companion
// `dynare/aux/aux_consumption.mod` (the 23-equation gap-space `var_model`
// esat_consumption, EVERY parameter value copied unchanged), with exactly three
// additions:
//   (1) an I(1) target trend `c_star` entering the SAME `var_model` companion as a
//       direct LEVEL member (trend-entry idiom C, selected by measurement — see the
//       note at `rho_dcstar` below and probes/trend_entry_probe_report.txt);
//   (2) the composite target `c_tar = c_star + c_hat` — a kind-dd trend component
//       plus the production kind-ll gap component;
//   (3) `pac_target_info(pac_c)` declaring that decomposition, and the host's
//       error-correction term re-pointed to `pac_target_nonstationary(pac_c)`.
//
// WHAT IT IS FOR. It is a MINT unit, not an estimation unit: it answers
// "does the composite machinery work on the real 23-state companion, and does the
// kind-ll component reproduce the frozen h_pac_c_* gap loadings?". It is NOT
// estimated and NOT cherrypicked — the gap states are model-internal (the
// insulated belief VAR), so they are not observable and no NLS host estimation is
// possible on them until the blocks that produce them migrate. The ESTIMABLE
// pilot with a composite target on observable states is `consumption.mod`.
//
// CONSTRAINTS honoured (re-verified against the shipped 7.0 sources 2026-08-20):
// composite targets need a `var_model` auxiliary (NOT trend_component_model —
// +pac/+update/parameters.m:82 errors); every component must be a companion
// member; `growth` is forbidden on a kind-ll component; at least one component
// must be nonstationary; the host EC term must be `pac_target_nonstationary(...)`;
// `pac_model` takes no `auxname` and no `growth` when components are declared.
//
// NAMING. Production economic names are kept verbatim (gap states, `pac_c`,
// `esat_consumption`) — this file is evidence for the checkpoint-2 naming hybrid:
// ECB *workflow grammar* with AUSPAC *economic names* for AU-specific states.
// =========================================================================

var
    yhat_au         yhat_nm         q_m_gap         yhat_nmk_gap    yhat_dw_gap
    pi_au_gap       i_gap           i_gap_lag       u_gap
    yhat_us         pi_us_gap
    ibar            pibar_au        pibar_us
    piQ             pi_m            dln_pcom
    tau_PAYG_gap
    wt_H_real_gap
    yh_ratio_hat    c_hat
    ln_c_level
    c_star          c_tar
;

varexo
    eps_q           eps_i           eps_pi          eps_q_us
    eps_pi_us       eps_ibar        eps_pibar_au    eps_pibar_us
    eps_u_gap       eps_piQ         eps_pi_m        eps_pcom
    eps_tau_PAYG    eps_wtH
    eps_var_yh      eps_var_c       eps_c
    eps_q_m         eps_q_nmk       eps_q_dw
    eps_cstar
;

parameters
    delta           lambda_q        sigma_q
    lambda_i        alpha_i         beta_i
    a1_i            a2_i            beta_i_belief   beta_u_belief
    lambda_pi       kappa_pi
    lambda_q_us     lambda_pi_us    kappa_pi_us
    lambda_ibar     lambda_pibar    lambda_pibar_us
    rho_u_gap       okun_coeff      phi_fo      w_okun_nm       w_okun_nmk      w_okun_m
    alpha_pc        beta_pc_m       gamma_oil
    i_ss            pi_ss_au        pi_ss_us
    rho_piQ         rho_pm          rho_pcom
    rho_tau_PAYG    a_c_PAYG
    rho_wtH         alpha_wtH_y     alpha_wtH_u     alpha_wtH_tau
    rho_yh_aux      a_yh_y          a_yh_u
    rho_c_aux       a_c_y           a_c_i           a_c_pi          a_c_u           a_c_yh
    b0_c            b1_c            b2_c            b3_c
    beta_pac
    w_qn_m          w_qn_nm         w_qn_nmk        w_qn_dw         rho_nmk         beta_nmk_xed    beta_nmk_c         rho_dw          rho_qm          psi_qm          psi_qm_wd
;

// ----- VERBATIM from dynare/aux/aux_consumption.mod (production companion) -----
// E-SAT structural
lambda_q        = 0.6769;       sigma_q         = 0.0042;       delta           = 0.0033;
lambda_i        = 0.1;
alpha_i         = 0.0294;       beta_i          = 0.0837;
a1_i            = 0.93;         a2_i            = 0.0;          beta_i_belief   = 0.10;        beta_u_belief   = 4.80;
lambda_q_us     = 0.8954;       lambda_pi_us    = 0.6529;       kappa_pi_us     = 0.0131;
lambda_ibar     = 0.985;        lambda_pibar    = 0.93;         lambda_pibar_us = 0.93;
i_ss            = 1.0491;       pi_ss_au        = 0.625;        pi_ss_us        = 0.5;
gamma_oil       = 0.0048;

lambda_pi       = 0.2578;
kappa_pi        = 5.1182;
alpha_pc        = -0.0002;
beta_pc_m       = 0.0193;
rho_u_gap       = 0.8261;
okun_coeff      = -0.1143;
phi_fo          = 0.70;
w_okun_nm       = 0.885216;    w_okun_nmk      = 0.108147;     w_okun_m        = 0.006637;

rho_yh_aux      = 0.7837;      a_yh_y          = 0.12;         a_yh_u          = -0.07;
rho_c_aux       = 0.0;         a_c_y           = 0.0;          a_c_i           = -0.011455847255369929;
a_c_pi          = 0.011455847255369929;
a_c_u           = 0.0;         a_c_yh          = 1.0;

rho_piQ         = 0.85;        rho_pm          = 0.2230;       rho_pcom        = 0.3839;

rho_tau_PAYG    = 0.92;        a_c_PAYG        = -0.23866348448687355;
rho_wtH         = 0.766;       alpha_wtH_y     = 0.50;
alpha_wtH_u     = 0.0;         alpha_wtH_tau   = -0.40;

b0_c            = 0.2006;
b1_c            = 0.0100;
b2_c            = -0.0137;
b3_c            = -0.0005;

beta_pac        = 0.98;
w_qn_m = 0.1180; w_qn_nm = 0.6043; w_qn_nmk = 0.1849; w_qn_dw = 0.0928; rho_nmk = 0.2134; beta_nmk_xed = 0.08; beta_nmk_c = 0.12; rho_dw = 0.945; rho_qm = 0.6301; psi_qm = 0.0; psi_qm_wd = 0.0467;

// ----- ADDITION 1: the I(1) target trend as a companion member -----
// TREND-ENTRY IDIOM: the trend is a DIRECT LEVEL member of the var_model
// companion, declared kind dd. auspac/probes/run_trend_entry_probe.m measured all
// four candidate idioms on one toy (evidence: probes/trend_entry_probe_report.txt):
//
//   variant  companion member          kind   dd h vector                     GN
//   A        diff(c_star), AR(0.3)     dd     0.0783 on the GROWTH state      0.05534
//   B        {c_star, c_bel} pair      dd     identically zero                0.05534
//   C        c_star level, RW          dd     0.8447 on the LEVEL c_star(-1)  0.05534
//   D        c_star level, RW          dl     identically zero                0.05534
//
// Three readings, all measured:
//  1. The scoping doc §5(iii) named B (the aux_consumption_dd pair) as the
//     candidate answer. The measurement REFUTES it: the pair is a
//     trend_component_model idiom, and moved into a var_model the trend reaches
//     the companion only through its white-noise difference, so E[dc_star] = 0 and
//     the dd component carries no forward content at all. The pair adds nothing a
//     bare differenced state does not already give.
//  2. The growth-neutrality scalar is IDENTICAL across all four — it is a function
//     of {ec speed, ar lag, discount} alone (pac-tools/hVectors.m:73-76), not of
//     the companion. That is why every AUSPAC dd mint of this block, however the
//     trend is written, returns the same number.
//  3. ⚠ C and D are the same companion under two different declared kinds, and
//     hVectors.m:60-64 says D is the right cell: dd means "the target appears in
//     FIRST DIFFERENCE as a dependent variable in the auxiliary model", dl means
//     "in LEVEL". C is shipped HERE, deliberately, because this file's job is
//     RECONCILIATION and C is the idiom that reproduces the existing
//     aux_consumption_dd.mod mint exactly — 0.9181 on c_star(-1), register §1.-69
//     probe 2 leg B. It is safe here because this is a MINT unit that is never
//     cherrypicked into a simulation model. It is NOT safe in an estimable block:
//     C mints an h that multiplies a log LEVEL inside an equation whose LHS is a
//     quarterly growth rate, and consumption.mod's host NLS degenerates on it
//     (au_hh_cor_pac_L1 = 1.0406, R^2 = -1.10, measured). The estimable pilot
//     therefore ships idiom A. Nothing in production consumes leg B's h vector —
//     production's consumption expectation is the frozen ll vector and its GN
//     enters as kappa_c_gn — so this is an AUSPAC design finding, not a production
//     defect; it is flagged for the principal in the Step 1 memo.

var g_gap;                              // E4 fiscal belief state
varexo eps_g;
parameters rho_g_belief phi_g_belief;
rho_g_belief = 0.7399; phi_g_belief = 0.0284;
var s_gap;                              // F5 FX belief state
var s_gap_lag;
varexo eps_s;
parameters rho_s_belief b_pm_s_belief;
rho_s_belief = 0.775;
b_pm_s_belief = 54.9;

// The companion: the production 23 equations VERBATIM plus 'var_c_star'.
var_model(model_name = esat_consumption, structural,
    eqtags = [
        'var_g_gap', 'var_s_gap', 'var_s_gap_lag', 'var_yhat_nm', 'var_q_m_gap', 'var_yhat_nmk_gap', 'var_yhat_dw_gap', 'var_i_gap', 'var_i_gap_lag', 'var_pi_au_gap', 'var_u_gap',
        'var_yhat_us', 'var_pi_us_gap',
        'var_ibar', 'var_pibar_au', 'var_pibar_us',
        'var_piQ', 'var_pi_m', 'var_dln_pcom',
        'var_tau_PAYG_gap',
        'var_wt_H_real_gap',
        'var_yh', 'var_c',
        'var_c_star'
    ]);

pac_model(auxiliary_model_name = esat_consumption, discount = beta_pac, model_name = pac_c);

// ----- ADDITION 3: the Design II decomposition -----
// component1 = the I(1) trend (kind dd, carries the growth-neutrality correction);
// component2 = the production stationary gap target c_hat (kind ll, carries the
// forward monetary/income transmission the pure-dd form drops).
pac_target_info(pac_c);
  target c_tar;
  auxname_target_nonstationary c_tar_ns;

  component c_star;
    auxname pe_c_star;
    kind dd;
    growth diff(c_star(-1));

  component c_hat;
    auxname pe_c_hat;
    kind ll;

end;

model;

    [name = 'var_yhat_nm']
    yhat_nm = lambda_q*yhat_nm(-1) - sigma_q*(i_gap(-1) - pi_au_gap(-1)) + delta*yhat_us(-1) + phi_g_belief*g_gap(-1) + eps_q;

    [name = 'var_g_gap']
    g_gap = rho_g_belief*g_gap(-1) + eps_g;

    [name = 'var_s_gap']
    s_gap = rho_s_belief*s_gap(-1) + eps_s;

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
    i_gap = a1_i*i_gap(-1) + a2_i*i_gap_lag(-1) + alpha_i*pi_au_gap(-1) - beta_u_belief*u_gap + eps_i;

    [name = 'var_i_gap_lag']
    i_gap_lag = i_gap(-1);

    [name = 'var_pi_au_gap']
    pi_au_gap = lambda_pi*pi_au_gap(-1) + kappa_pi*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1))
              + alpha_pc*(piQ(-1) - pibar_au(-1)) + beta_pc_m*(pi_m(-1) - pibar_au(-1))
              + gamma_oil*dln_pcom(-1) + eps_pi;

    [name = 'var_u_gap']
    u_gap = rho_u_gap*u_gap(-1) + okun_coeff*(w_okun_m*q_m_gap + w_okun_nm*yhat_nm + w_okun_nmk*yhat_nmk_gap) + eps_u_gap;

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
    pi_m = rho_pm*pi_m(-1) + (1-rho_pm)*pi_ss_au + b_pm_s_belief*(s_gap(-1) - s_gap_lag(-1)) + eps_pi_m;

    [name = 'var_dln_pcom']
    dln_pcom = rho_pcom*dln_pcom(-1) + eps_pcom;

    [name = 'var_tau_PAYG_gap']
    tau_PAYG_gap = rho_tau_PAYG*tau_PAYG_gap(-1) + eps_tau_PAYG;

    [name = 'var_wt_H_real_gap']
    wt_H_real_gap = rho_wtH*wt_H_real_gap(-1) + alpha_wtH_y*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + alpha_wtH_u*u_gap(-1) + alpha_wtH_tau*tau_PAYG_gap(-1) + eps_wtH;

    [name = 'var_yh']
    yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1) + a_yh_y*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + a_yh_u*u_gap(-1) + eps_var_yh;

    [name = 'var_c']
    c_hat = rho_c_aux*c_hat(-1) + a_c_y*((1-phi_fo)*w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + a_c_i*i_gap(-1) + a_c_pi*pi_au_gap(-1) + a_c_u*u_gap(-1) + a_c_yh*yh_ratio_hat(-1) + a_c_PAYG*tau_PAYG_gap(-1) + eps_var_c;

    // ADDITION 1 — the I(1) permanent-income trend as a DIRECT LEVEL member of the
    // var_model companion (trend-entry idiom C; see the selection note above).
    // Driftless random walk, Fix-B, verbatim from aux_consumption_dd.mod eq_cstar.
    [name = 'var_c_star']
    c_star = c_star(-1) + eps_cstar;

    // ADDITION 2 — the composite target: trend level + the production gap target.
    // Unit note (two-unit-classes doctrine): c_star is a log level and c_hat is a
    // log-deviation, the same unit class, so the sum needs no bridge. It is the
    // SAME pairing production makes implicitly when it error-corrects the log level
    // ln_c_level onto the gap c_hat.
    [name = 'def_c_tar']
    c_tar = c_star + c_hat;

    // The host, VERBATIM apart from the EC term, which the composite-target form
    // requires to be pac_target_nonstationary(...) — it resolves to c_star.
    [name = 'eq_dln_c_pac']
    diff(ln_c_level) = b0_c*(pac_target_nonstationary(pac_c) - ln_c_level(-1))
                     + b1_c*diff(ln_c_level(-1))
                     + pac_expectation(pac_c)
                     + b2_c*i_gap(-1)
                     + b3_c*yhat_au
                     + eps_c;

end;

shocks;
    var eps_g;          stderr 0.0030;
    var eps_s;          stderr 0.03;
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
    var eps_tau_PAYG;   stderr 0.20;
    var eps_wtH;        stderr 0.012;
    var eps_var_yh;     stderr 0.01;
    var eps_var_c;      stderr 0.01;
    var eps_c;          stderr 1.81;
    var eps_q_m;        stderr 0.03;
    var eps_q_nmk;      stderr 0.03;
    var eps_q_dw;       stderr 0.03;
    var eps_cstar;      stderr 0.01;
end;

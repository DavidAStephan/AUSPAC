// --+ options: stochastic,json=compute +--
// =========================================================================
// aux_consumption.mod — Phase L2.A regeneration aux file for consumption PAC
// Reconstructed 2026-05-28 from commit 7995ce7^; parameter values resynced
// to post-L2-OLS / Phase L2.A production calibration in au_pac.mod.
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
;

varexo
    eps_q           eps_i           eps_pi          eps_q_us
    eps_pi_us       eps_ibar        eps_pibar_au    eps_pibar_us
    eps_u_gap       eps_piQ         eps_pi_m        eps_pcom
    eps_tau_PAYG    eps_wtH
    eps_var_yh      eps_var_c       eps_c
    eps_q_m         eps_q_nmk       eps_q_dw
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

// E-SAT structural (unchanged)
lambda_q        = 0.6769;       sigma_q         = 0.0042;       delta           = 0.0033;   // ESAT-BVAR 2026-07-03 final (sigma_q calibrated live-consistent)
lambda_i        = 0.1;          // BELIEF vintage = lambda_i_belief in au_pac.mod (FULL P0 tamed rate belief; LIVE rule 0.9576).
alpha_i         = 0.0294;       beta_i          = 0.0837;   // alpha_i = belief-row inflation leg; ESAT-BVAR conditional re-fit at a1_i=0.93, 2026-08-18 (mirrors alpha_i_belief; see au_pac.mod)
a1_i            = 0.93;          a2_i            = 0.0;        beta_i_belief   = 0.10;        beta_u_belief   = 4.80;   // B1 full-swap u_gap leg; ESAT-BVAR conditional re-fit at a1_i=0.93, 2026-08-18: posterior 0.0480 x100 (see au_pac.mod beta_u_belief).
lambda_q_us     = 0.8954;       lambda_pi_us    = 0.6529;       kappa_pi_us     = 0.0131;
lambda_ibar     = 0.985;        lambda_pibar    = 0.93;         lambda_pibar_us = 0.93;
i_ss            = 1.0491;       pi_ss_au        = 0.625;        pi_ss_us        = 0.5;
gamma_oil       =  0.0048;   // ESAT-BVAR REFIT 2026-08-10 (prior widened to >= OLS se; was 0.0239 at 5% contraction, data say ~0)

// L2 OLS production values (au_pac.mod lines 723-724, 1922-1929)
lambda_pi       =   0.2578;   // ESAT-BVAR REFIT 2026-08-10 (SUR spillover from the widened row; was 0.2531)
kappa_pi        =         5.1182;   // ESAT-BVAR REFIT 2026-08-10: the flat-AU-Phillips reading was a COVID artefact (was 5.1182 at 1% contraction)
alpha_pc        =   -0.0002;   // ESAT-BVAR REFIT 2026-08-10 (SUR spillover; still ~0 at the LAGGED timing a companion must use)
beta_pc_m       =  0.0193;    // ESAT-BVAR REFIT 2026-08-10 (prior widened; was a wrong-signed prior at exactly 0 -- the gate the FX belief state died at)
rho_u_gap       =   0.8261;   // ESAT-BVAR REFIT 2026-08-10 (repaired L2 layer + persistence prior widened to >= OLS se; was 0.9123 prior-dominated)
okun_coeff      = -0.1143;   // ESAT-BVAR 2026-07-03
phi_fo          = 0.70;        // foreign-ownership share of mining (F9; must match au_pac.mod)
w_okun_nm       = 0.885216;    w_okun_nmk      = 0.108147;   w_okun_m        = 0.006637;   // F2 (2026-07-04 industry-PAC audit): EMPLOYMENT-relevance Okun weights, share_n x LR emp-elasticity,
                                                                          // normalized over belief states: nm 0.644x1.0, nmk 0.31x0.2538, m 0.02x0.2414; dwellings 0 (no employment leg),
                                                                          // agriculture excluded (no belief state -- weather-blind by design). Sum = 1 -> okun_coeff keeps its aggregate scale.

rho_yh_aux      =  0.7837;      a_yh_y          = 0.12;         a_yh_u          = -0.07;   % 1.-51 2026-08-14: rho re-estimated on the correct de-drifted object (was 0.93, stale pre-repair provenance); cyclical loadings kept calibrated-disclosed
// a_c_y = 0 IS CORRECT AND MUST STAY 0 -- do NOT "sync" it to the live 1.0. Adjudicated
// 2026-08-18 (register 1.-55) after §1.-54 flagged the 0.0-vs-1.0 gap as a possible
// wired-but-weightless defect of the §1.-53 shape. It is not one: the two sides are
// DIFFERENT OBJECTS. Live's income base (au_pac.mod c_hat) is
//     (ln_QN_cyc - ln_QN_g - phi_fo*w_qn_m*ln_QN_m_cyc)/norm_c_inc
// and ln_QN_cyc accumulates (dln_y_star - g_y) -- de-drifted POTENTIAL output, a
// production-function object (capital, population, TFP, participation, hours). The
// aggregation THIS file writes at eq 'var_c' below is a VA-weighted sum of output GAPS.
// MEASURED (results_c_base_object_R0.txt): the live base does not revert (+47.7 and still
// rising at Q60 on eps_pop_bar) while the gap aggregation decays to ~0; the two paths are
// NEGATIVELY correlated -- -0.684 under eps_i, -0.408 under eps_pop_bar; peak ratios 2.4x
// and 11.7x. Activating a_c_y would therefore not restore the live channel, it would wire a
// mean-reverting demand gap in place of a permanent supply-side income level -- and it is
// not small: it moves 16 of 24 h_pac_c coefficients, 6.1x on h_pac_c_var_yhat_nm_lag_1
// (results_hvec_counterfactuals.txt CF-C). The companion cannot carry the live base at all:
// this is a gap-space belief VAR with no potential-output state, the same structural class
// as the pinned MISSING-OK c_hat:pv_yh (a forward object) and ib_m_hat:ln_Leff_cyc. Income
// still reaches c_hat here through yh_ratio_hat, which carries 54.6% of the expectation
// (results_hvec_decomp_R0.txt) against ~4% for yhat_nm.
// The ORIGINAL 2026-06-06 rationale (commit 1c966689, stripped by the 2026-08-12 narrative
// lift) was "drop current income; PIH tracks permanent -- HtM current-income is in the host
// b_HtM". BOTH of its legs have since lapsed -- b_HtM was retired to 0 on 2026-08-09
// (04886fea) and the "unit elasticity breaks BK edim 5->7" constraint was refuted on
// 2026-06-23 -- so the zero now stands on the object argument above, not on that note.
rho_c_aux       =  0.0;         a_c_y           = 0.0;          a_c_i           = -0.011455847255369929;     % A2 STAGE 2 2026-08-01: mirrors live effective loading a_c_i/100 = -1.1456/100 (rho_c_aux->0, LR content preserved; was -0.0048 at rho=0.581)
a_c_pi          =  0.011455847255369929;     % A2 STAGE 2: pair of a_c_i
a_c_u           = 0.0;          a_c_yh          =  1.0;   // A2 STAGE 2 2026-08-01: synced to realized au_pac.mod (=1-rho_c_aux at rho=0; was 0.419) so the h_pac_c forward forecast is consistent. P1 F3 2026-08-08: the 0.7613 residual-derivation variant was tried and REJECTED (trend-absorption; see au_pac.mod F3 block) — stays 1.0

// AR(1) reduced forms for VAR (agents' beliefs)
rho_piQ         = 0.85;         rho_pm          = 0.2230;       rho_pcom        = 0.3839;

// Rounds 4-8: PAYG tax + hand-to-mouth income channels
rho_tau_PAYG    = 0.92;         a_c_PAYG        = -0.23866348448687355;   % A2 STAGE 2: -0.10 x 2.3866 (mirrors live)
// SYNCED to au_pac.mod 2026-08-18 (register 1.-55). The B9 promotion (commit 50651067,
// 2026-07-24) changed only au_pac.mod + the gate reports, so this companion kept the
// PRE-B9 calibration for 25 days: rho_wtH 0.50 (live re-estimated 0.766, t_NW = +13.98)
// and alpha_wtH_u +0.30 -- the value live ZEROED as economically wrong-signed (higher
// unemployment cannot raise the real wage bill). h_pac_c is BIT-IDENTICAL before and after
// this edit (all 24 coefficients; measured, research/pac_companions_2026-08-18/
// results_hvec_counterfactuals.txt CF-A) because wt_H_real_gap is a pure SINK here -- no
// companion equation reads it, so it carries zero predictive weight on future c_hat and
// Tier-3 Leg A is unaffected. Synced anyway: the divergence was latent, not benign, and it
// is the b0_ih class -- if wt_H_real_gap is ever wired into this companion's c_hat, the
// vector would otherwise be minted off a wrong-signed u_gap channel. Live c_hat DOES load
// it (beta_cl = 0.5135) but as beta_cl*(wt_H_real_gap - yh_inc_agg), and yh_inc_agg is
// host-only -- the P1/F3 seam Check J records as EXPECTED in zero_loaded_verdicts.txt.
rho_wtH         = 0.766;        alpha_wtH_y     = 0.50;
alpha_wtH_u     = 0.0;          alpha_wtH_tau   = -0.40;

// Consumption PAC short-run (L2 OLS — au_pac.mod lines 1890-1893)
b0_c            =  0.2006;   // re-transcribed 2026-07-03 (current data chain, deep-review C2);      // DATA-AUDIT 2026-06-22 (GDP-F3): re-estimated on ABS 5206 HH FCE A2304081W (t=2.56), per ABS-for-AU-data sourcing policy (was 0.2307 off the FRED proxy NAEXKP02; c_star re-anchored to the ABS trend). h_pac_c regenerated from this.
b1_c            =  0.0100;      // clamp retained (current raw -0.1197); was 0.0375
b2_c            = -0.0137;      // was -0.333
b3_c            = -0.0005;      // was 0.022

beta_pac        = 0.98;
w_qn_m = 0.1180; w_qn_nm = 0.6043; w_qn_nmk = 0.1849; w_qn_dw = 0.0928; rho_nmk = 0.2134; beta_nmk_xed = 0.08; beta_nmk_c = 0.12; rho_dw = 0.945; rho_qm = 0.6301; psi_qm = 0.0; psi_qm_wd = 0.0467;   // synced to production (zeroed 2026-06-09)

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

var_model(model_name = esat_consumption, structural,
    eqtags = [
        'var_g_gap', 'var_s_gap', 'var_s_gap_lag', 'var_yhat_nm', 'var_q_m_gap', 'var_yhat_nmk_gap', 'var_yhat_dw_gap', 'var_i_gap', 'var_i_gap_lag', 'var_pi_au_gap', 'var_u_gap',
        'var_yhat_us', 'var_pi_us_gap',
        'var_ibar', 'var_pibar_au', 'var_pibar_us',
        'var_piQ', 'var_pi_m', 'var_dln_pcom',
        'var_tau_PAYG_gap',
        'var_wt_H_real_gap',
        'var_yh', 'var_c'
    ]);

pac_model(auxiliary_model_name = esat_consumption, discount = beta_pac, model_name = pac_c);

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
    q_m_gap = rho_qm*q_m_gap(-1) + psi_qm*dln_pcom(-1) + psi_qm_wd*yhat_us(-1) + eps_q_m;   // T2.2: world-demand leg (synced)

    // P4.2 real estimated belief laws (replaced the P4.1 collapsed clones, which proved the machinery to 1e-16):
    // nmk near-acyclical AR(1) (rho_nmk=0.2134, beta_nmk=0 acyclical); dwelling slow AR(1) (rho_dw=0.945). ph_gap and
    // the G-routing are FREE DRIVERS in the realized au_pac.mod laws ONLY (not belief states) — keeps the companion small.
    [name = 'var_yhat_nmk_gap']
    yhat_nmk_gap = rho_nmk*yhat_nmk_gap(-1) + beta_nmk_xed*yhat_us(-1) + beta_nmk_c*yhat_nm(-1) + eps_q_nmk;   // DEMAND-DRIVEN belief (2026-06-24 Q4): companion synced to the realized demand-determined non-market (intl-edu yhat_us + market-demand yhat_nm). Was acyclical rho_nmk*lag.
    [name = 'var_yhat_dw_gap']
    yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + eps_q_dw;

    [name = 'def_yhat_au']
    yhat_au = w_qn_m*q_m_gap + w_qn_nm*yhat_nm + w_qn_nmk*yhat_nmk_gap + w_qn_dw*yhat_dw_gap;

    // Fix-C: AR(2) cyclical policy-rate belief + ungated Taylor. i_gap_lag carries i_gap(-2) -> damped oscillation.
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

    [name = 'var_tau_PAYG_gap']
    tau_PAYG_gap = rho_tau_PAYG*tau_PAYG_gap(-1) + eps_tau_PAYG;

    [name = 'var_wt_H_real_gap']
    wt_H_real_gap = rho_wtH*wt_H_real_gap(-1) + alpha_wtH_y*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + alpha_wtH_u*u_gap(-1) + alpha_wtH_tau*tau_PAYG_gap(-1) + eps_wtH;

    [name = 'var_yh']
    yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1) + a_yh_y*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + a_yh_u*u_gap(-1) + eps_var_yh;

    [name = 'var_c']
    c_hat = rho_c_aux*c_hat(-1) + a_c_y*((1-phi_fo)*w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1) + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1)) + a_c_i*i_gap(-1) + a_c_pi*pi_au_gap(-1) + a_c_u*u_gap(-1) + a_c_yh*yh_ratio_hat(-1) + a_c_PAYG*tau_PAYG_gap(-1) + eps_var_c;

    [name = 'eq_dln_c_pac']
    diff(ln_c_level) = b0_c*(c_hat(-1) - ln_c_level(-1))
                     + b1_c*diff(ln_c_level(-1))
                     + pac_expectation(pac_c)
                     + b2_c*i_gap(-1)
                     + b3_c*yhat_au
                     + eps_c;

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
    var eps_tau_PAYG;   stderr 0.20;
    var eps_wtH;        stderr 0.012;
    var eps_var_yh;     stderr 0.01;
    var eps_var_c;      stderr 0.01;
    var eps_c;          stderr 1.81;
    var eps_q_m;        stderr 0.03;
    var eps_q_nmk;      stderr 0.03;
    var eps_q_dw;       stderr 0.03;
end;

pac.initialize('pac_c');
pac.update.expectation('pac_c');
pac.print('pac_c', 'eq_dln_c_pac');

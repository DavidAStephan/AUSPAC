// P3.4 CLONE: structurally identical to aux_employment.mod (shared belief yhat_b + target);
// generates h_pac_n_nm_* == aggregate in P3.4. P3.6 rewrites the belief here.
// --+ options: stochastic,json=compute +--
// =========================================================================
// aux_employment.mod — Phase L2.A regeneration aux file for employment PAC
// Reconstructed 2026-05-28 from commit 7995ce7^; parameter values resynced
// to post-L2-OLS / Phase L2.A production calibration in au_pac.mod.
// =========================================================================

var
    yhat_au         yhat_nm         q_m_gap         yhat_nmk_gap    yhat_dw_gap
    pi_au_gap       i_gap           i_gap_lag       u_gap
    yhat_us         pi_us_gap
    ibar            pibar_au        pibar_us
    piQ             pi_m            dln_pcom
    dln_pop_bar
    n_hat
    ln_n_level
;

varexo
    eps_q           eps_i           eps_pi          eps_q_us
    eps_pi_us       eps_ibar        eps_pibar_au    eps_pibar_us
    eps_u_gap       eps_piQ         eps_pi_m        eps_pcom
    eps_pop_bar
    eps_var_n       eps_n
    eps_q_m         eps_q_nmk       eps_q_dw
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
    rho_pop         a_n_pop
    rho_n_aux       a_n_y           a_n_i           a_n_pi          a_n_u
    b0_n            b1_n            b2_n            b3_n            b4_n            b5_n
    beta_pac
    w_qn_m          w_qn_nm         w_qn_nmk        w_qn_dw         rho_qm          psi_qm          psi_qm_wd
    rho_nmk         beta_nmk_xed    beta_nmk_c         rho_dw
;

lambda_q        = 0.6769;       sigma_q         = 0.0042;       delta           = 0.0033;   // ESAT-BVAR 2026-07-03 final (sigma_q calibrated live-consistent)
lambda_i        = 0.1;          // BELIEF vintage = lambda_i_belief in au_pac.mod (FULL P0 tamed rate belief; LIVE rule 0.9576).
alpha_i         = 0.0294;       beta_i          = 0.0837;   // alpha_i = belief-row inflation leg; ESAT-BVAR conditional re-fit at a1_i=0.93, 2026-08-18 (mirrors alpha_i_belief; see au_pac.mod)
a1_i            = 0.93;          a2_i            = 0.0;        beta_i_belief   = 0.10;        beta_u_belief   = 4.80;   // B1 full-swap u_gap leg; ESAT-BVAR conditional re-fit at a1_i=0.93, 2026-08-18: posterior 0.0480 x100 (see au_pac.mod beta_u_belief).
lambda_q_us     = 0.8954;       lambda_pi_us    = 0.6529;       kappa_pi_us     = 0.0131;
lambda_ibar     = 0.985;        lambda_pibar    = 0.93;         lambda_pibar_us = 0.93;
i_ss            = 1.0491;       pi_ss_au        = 0.625;        pi_ss_us        = 0.5;
gamma_oil       =  0.0048;   // ESAT-BVAR REFIT 2026-08-10 (prior widened to >= OLS se; was 0.0239 at 5% contraction, data say ~0)

// L2 OLS production values
lambda_pi       =   0.2578;   // ESAT-BVAR REFIT 2026-08-10 (SUR spillover from the widened row; was 0.2531)
kappa_pi        =         5.1182;   // ESAT-BVAR REFIT 2026-08-10: the flat-AU-Phillips reading was a COVID artefact (was 5.1182 at 1% contraction)
alpha_pc        =   -0.0002;   // ESAT-BVAR REFIT 2026-08-10 (SUR spillover; still ~0 at the LAGGED timing a companion must use)
beta_pc_m       =  0.0193;    // ESAT-BVAR REFIT 2026-08-10 (prior widened; was a wrong-signed prior at exactly 0 -- the gate the FX belief state died at)
rho_u_gap       =   0.8261;   // ESAT-BVAR REFIT 2026-08-10 (repaired L2 layer + persistence prior widened to >= OLS se; was 0.9123 prior-dominated)
okun_coeff      = -0.1143;   // ESAT-BVAR 2026-07-03
w_okun_nm       = 0.885216;    w_okun_nmk      = 0.108147;   w_okun_m        = 0.006637;   // F2 (2026-07-04 industry-PAC audit): EMPLOYMENT-relevance Okun weights, share_n x LR emp-elasticity,
                                                                          // normalized over belief states: nm 0.644x1.0, nmk 0.31x0.2538, m 0.02x0.2414; dwellings 0 (no employment leg),
                                                                          // agriculture excluded (no belief state -- weather-blind by design). Sum = 1 -> okun_coeff keeps its aggregate scale.

rho_n_aux       = 0.743;        a_n_y           = 0.257;        a_n_i           = 0.0;
a_n_pi          = 0.0;          a_n_u           = 0.0;

// AR(1) reduced forms
rho_piQ         = 0.85;         rho_pm          = 0.2230;       rho_pcom        = 0.3839;

// Round 5: demographic trend
// SYNCED to au_pac.mod 2026-08-18 (register 1.-55): rho_pop 0.95 -> 0.5579. Unambiguous
// staleness against the 2026-07-23 fix-fleet promotion -- IDENTICAL equation on both sides
// (dln_pop_bar = rho_pop*dln_pop_bar(-1) + eps_pop_bar; live au_pac.mod:3236, here :~181),
// same unit loading a_n_pop = 1.0, no units bridge and no _belief twin, so the companion was
// simply propagating population shocks at 0.95 while the model it forecasts runs 0.5579.
// NOTE it is NOT the cause of the 2.1x/7-quarter monetary expectation gap that surfaced it:
// eps_i never moves dln_pop_bar, so this state contributes EXACTLY 0 to the monetary IRF
// (measured 0.000000 over 60 quarters) despite carrying the largest loading in h_pac_n_nm.
// It bites on the POPULATION shock, where the sync is a measured improvement against
// REGIME=1's exact forward solution (+11.135 @Q2): the expectation goes 17.657 -> 15.021,
// cutting the error 6.522 -> 3.886 (-40%), and ln_n_level_nm falls 51.47 -> 48.75 (-5.3%).
// Live AU shock class -- the 2022-24 migration surge, the same channel 1.-53 found driving
// house prices. Re-mint moves exactly ONE of 22 coefficients:
//   h_pac_n_nm_var_dln_pop_bar_lag_1  0.694422 -> 0.588090
// Evidence: research/pac_companions_2026-08-18/ (results_pop_shock_R{0,1}.txt,
// results_hvec_counterfactuals.txt CF-B).
rho_pop         = 0.5579;       a_n_pop         = 1.0;

// Employment PAC short-run (L2 OLS — au_pac.mod lines 665-672, 1906-1908)
b0_n            =  0.5034;      // re-transcribed 2026-07-03 (current data chain, deep-review C2; was 0.4798)
b1_n            =  0.2391;      // re-transcribed 2026-07-03 (current data chain; was 0.2506)
b2_n            = -0.0048;      // PRODUCTION sync 2026-06-10 (was stale -0.0278)
b3_n            =  0.0201;      // PRODUCTION sync 2026-06-10 (was stale 0.0261)
b4_n            =  0;           // wp1044 depth-3 — stays zero
b5_n            = -0.0257;      // L2 OLS, was -0.0007

beta_pac        = 0.98;
w_qn_m = 0.1180; w_qn_nm = 0.6043; w_qn_nmk = 0.1849; w_qn_dw = 0.0928; rho_qm = 0.6301; psi_qm = 0.0; psi_qm_wd = 0.0467;   // synced to production (zeroed 2026-06-09)
rho_nmk = 0.2134; beta_nmk_xed = 0.08; beta_nmk_c = 0.12; rho_dw = 0.945;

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

var_model(model_name = esat_employment, structural,
    eqtags = [
        'var_g_gap', 'var_s_gap', 'var_s_gap_lag', 'var_yhat_nm', 'var_q_m_gap', 'var_yhat_nmk_gap', 'var_yhat_dw_gap', 'var_i_gap', 'var_i_gap_lag', 'var_pi_au_gap', 'var_u_gap',
        'var_yhat_us', 'var_pi_us_gap',
        'var_ibar', 'var_pibar_au', 'var_pibar_us',
        'var_piQ', 'var_pi_m', 'var_dln_pcom',
        'var_dln_pop_bar',
        'var_n'
    ]);

pac_model(auxiliary_model_name = esat_employment, discount = beta_pac, model_name = pac_n_nm);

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

    // P4.2 belief flip: yhat_nmk_gap & yhat_dw_gap now carry their REAL estimated AR(1) laws
    // (was P4.1 COLLAPSED to yhat_nm's law). ph_gap & G-routing are realized-side free drivers,
    // NOT in the belief — so the belief laws are pure AR(1). rho_nmk near-acyclical (beta_nmk=0).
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

    [name = 'var_dln_pop_bar']
    dln_pop_bar = rho_pop*dln_pop_bar(-1) + eps_pop_bar;

    [name = 'var_n']
    n_hat = rho_n_aux*n_hat(-1) + a_n_y*yhat_nm(-1) + a_n_i*i_gap(-1) + a_n_pi*pi_au_gap(-1) + a_n_u*u_gap(-1) + a_n_pop*dln_pop_bar(-1) + eps_var_n;

    [name = 'eq_dln_n_pac']
    diff(ln_n_level) = b0_n*(n_hat(-1) - ln_n_level(-1))
                     + b1_n*diff(ln_n_level(-1))
                     + b2_n*diff(ln_n_level(-2))
                     + b3_n*diff(ln_n_level(-3))
                     + b4_n*diff(ln_n_level(-4))
                     + pac_expectation(pac_n_nm)
                     + b5_n*yhat_au
                     + eps_n;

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
    var eps_pop_bar;    stderr 0.05;
    var eps_var_n;      stderr 0.01;
    var eps_n;          stderr 0.39;
    var eps_q_m;        stderr 0.03;
    var eps_q_nmk;      stderr 0.03;
    var eps_q_dw;       stderr 0.03;
end;

pac.initialize('pac_n_nm');
pac.update.expectation('pac_n_nm');
pac.print('pac_n_nm', 'eq_dln_n_pac');

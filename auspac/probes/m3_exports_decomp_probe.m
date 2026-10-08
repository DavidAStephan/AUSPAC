% m3_exports_decomp_probe -- LADDER ROW M3 PART (a): PRODUCTION ONLY. MEASUREMENT: the eps_g
% EXPORTS/RER transmission, term by term. NO MODEL CHANGE, NO PIN, NO BATTERY, NO RULING.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M3_EXPORTS_DECOMP.md
% PREREG   research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_M3_EXPORTS_DECOMP.md
%
% TWO-SESSION SPLIT -- THE SAME-SESSION HYPOTHESIS IS FALSIFIED, KEPT ANYWAY (costs nothing,
% is the battery's own shape). Run 1 (single script, production then AUSPAC in ONE session) and
% run 2 (two sessions, AUSPAC in a FRESH session matching run_shock_battery.m's shape) BOTH threw
% the identical "starting value results in complex values" Newton failure at the trial run,
% followed by Dynare 7.0's own bug in its failure diagnostic (calls a non-existent
% dynamic_backward_model_for_simulation) -- so compiling production first was NOT the cause.
% THE ACTUAL CAUSE, diagnosed after run 2: a mis-templated normalisation. shock_battery.m calls
% shock_defs() WITHOUT 'equivalence' mode and never runs eps_g at all; the eps_g leg of record
% is produced by auspac/parity/equivalence_battery.m:110-155, whose pass-1 probe STEPS DOWN
% from 1.0 (never fires a fixed +1.0 trial) because production's own government ECM (rho_g=0.85
% against b0_g=0.05 EC) compounds a unit res_AU_G past what a single-pass Newton start can
% solve. PART (b) below now transcribes equivalence_battery.m's own step-down-then-iterate
% procedure instead of shock_battery.m's fixed two-pass. The two-session STRUCTURE is kept
% regardless: it is exactly run_shock_battery.m's own session shape and costs nothing to keep,
% even though it did not turn out to explain the failure. This file is PART (a) ONLY
% (production); AUSPAC half is
% PART (b), a SEPARATE script (m3_exports_decomp_probe_b.m) run in a SEPARATE MATLAB session
% via its own runner (run_m3_exports_decomp_probe_b.m), matching run_shock_battery.m's session
% shape exactly. PART (a) SAVES the production summary values PART (b) needs to
% auspac/probes/m3_prod_stage.mat (gitignored by the repo's global *.mat rule) and APPENDS
% nothing -- it WRITES m3_exports_decomp_report.txt fresh; PART (b) APPENDS to it.
%
% WHAT THIS MEASURES. The certified eps_g/exports_pct path (csv/eps_g.csv R0) against the
% AUSPAC's leg (equivalence_legs.csv / biphasic_legs.csv), decomposed into the terms EACH
% SIDE'S OWN EQUATION writes -- production's dln_x (au_pac.mod:2967, P1-P8) and AUSPAC's
% diff(log(AU_X)) (consumption_joint.mod:2437/2440/2443/2452, T1-T8, in PART (b)). Two views:
% (A) the CONTEMPORANEOUS FLOW (each term's value in the growth-rate equation at a quarter) and
% (B) the ACCUMULATED LEVEL, built by PER-SOURCE CLOSED-LOOP PROPAGATION (m3_propagate_filter.m,
% a shared FUNCTION FILE -- necessary now that production and AUSPAC run in separate sessions):
% each exogenous source is fed ALONE through the equation's own filter with zero initial
% conditions; the b0 pull-back, b1 momentum and the own-dln_x loading are the FILTER (folded
% into the recursion's own denominator), never a column, never ranked as a source.
%
% ⚠ DEVIATION-FORM NOTE (load-bearing for the whole production side). REGIME=0 is a LINEAR
% IRF: production's dr.ghu/dr.ghx recursion is a linearisation AROUND the steady state, so
% every row of Y is already a pure DEVIATION and every steady-state constant (g_x, g_c, g_ib,
% g_ih, g_g, ...) has ALREADY CANCELLED. Re-subtracting g_x from Y(dln_x,:) would be a
% DOUBLE-SUBTRACTION bug. This probe reads every production term straight off Y with NO
% g_*-type adjustment anywhere -- m2_r8_channel_probe.m's own construction does the same (its
% P.pi_au_gap, P.pcom_gap, ... are used with no offset), which is the control that this is the
% right convention, not a probe-specific guess.
%
% ⚠ THE OWN-dln_x LOADING (xdd's self-reference) IS NOT ZERO -- DERIVED AND VERIFIED BY A
% FALLIBLE CONTROL (C8), not asserted. From au_pac.mod:2967/:2979/:3121: P7x = factorP*c*
% (dln_x - w_x_res*dln_x_res_use - w_x_ag_val*dln_x_ag_use), c = chi_xddx*mn_iad_xoth*w_x, and
% dln_x_res_use = dln_x_res_cap + chi_xsup*eta_xm*Delta(q_m_gap) - chi_xdd*xdd_absm/(mn_xres_c*
% w_x*w_x_res), xdd_absm = P7/factorP. Substituting xdd_absm and collecting the dln_x_res_use
% term (which reads the WHOLE P7, including P7x itself) gives P7x*(1-k) = factorP*c*dln_x +
% factorP*c*(-w_x_res*dln_x_res_cap - w_x_res*chi_xsup*eta_xm*Delta(q_m_gap) - w_x_ag_val*
% dln_x_ag_use) + k*P7rest, with P7rest = P7c+P7ib+P7ih+P7gc+P7gi and k = chi_xdd*chi_xddx*
% mn_iad_xoth/mn_xres_c = c*chi_xdd/(mn_xres_c*w_x). Since factorP*c = -k, the coefficient on
% dln_x is factorP*c/(1-k) = -k/(1-k) -- the production own-dln_x loading, NOT zero, ~-0.0884.
% AUSPAC's is -au_x_xdd*au_xdd_x ~-0.0812 (its own T7x has no such w_x_res/w_x_ag_val
% cross-terms, so it is genuinely a plain self-term with no separate exogenous residue).
% CONTROL C8 (fallible): P7x is split P7x_own = k_own*dln_x_p (FILTER) and P7x_exo = P7x -
% P7x_own (SOURCE, view B's "xdd_x" column), then P7x_exo is INDEPENDENTLY recomputed from the
% primitive exogenous pieces (dln_x_res_cap, Delta(q_m_gap), dln_x_ag_use, P7rest) via the
% closed form above; the two must agree to 1e-10 over Q1..Q40 -- this FAILS if k_own is wrong,
% which the plain P1..P8 sum-to-dln_x identity cannot (it is satisfied by construction from the
% solved paths regardless of how P7x is internally split). VIEW (B) uses this split: P7x_own is
% folded into the per-source closed-loop filter's own (1-k_own) denominator (never a column);
% P7x_exo is propagated as an ordinary SOURCE, exactly like every other term.
%
% ⚠ C2 (certificate reproduction) MOVED HERE from the old single-file PART (b): it reads ONLY
% production's own Y-derived paths against csv/eps_g.csv and has NO AUSPAC dependency at all, so
% it belongs in the session that actually holds those paths rather than needing them saved to
% the stage file as extra full-length vectors.
%
% NO MODEL FILE IS EDITED. This compile is read-only (gitignored build artefacts only).
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m3_exports_decomp_probe.m')"

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
repo = fileparts(root);                                % repo root
dynareDir = fullfile(repo, 'archive');
addpath(fileparts(fileparts(mfilename('fullpath')))); dynareMatlab = auspac_paths('dynare');   % ROW DB1.4 (§1.-754): the DB7.1 purge left the placeholder '<dynare>' here (apply_DB7_1.py); routed through auspac_paths
reportPath = fullfile(root, 'probes', 'm3_exports_decomp_report.txt');
matPath = fullfile(root, 'probes', 'm3_prod_stage.mat');
m3fid = fopen(reportPath, 'w');
m3frep = @(varargin) fprintf(m3fid, varargin{:}) + fprintf(varargin{:});

stampA = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
m3frep('AUSPAC M3 MEASUREMENT -- ladder row M3, eps_g EXPORTS/RER TRANSMISSION, TERM BY TERM\n');
m3frep('STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M3_EXPORTS_DECOMP.md\n');
m3frep('PART (a): PRODUCTION ONLY (two-session split; see header) -- PART (b) is m3_exports_decomp_probe_b.m\n');
m3frep('run stamp: %s\n\n', stampA);

global M_ oo_ %#ok<TLEV>
allctrl = true; failNote = '';
entryDir0 = pwd;
QS = [1 2 3 4 6 8 10 12 15 17 19 20 26 33 40];
HP = 40;    % production decomposition horizon (C1: Q1..Q40)

addpath(root);                                   % pval.m
addpath(fullfile(root, 'probes'));               % m3_propagate_filter.m

prod_par = struct();
prodOK = false;

% ============================================================================================
% PART (a) -- PRODUCTION. make_shock_csvs.m's OWN arithmetic (:81-96/:102), REGIME=0.
% ============================================================================================
try
    cd(dynareDir);
    addpath(dynareMatlab);
    run(fullfile(dynareDir, 'startup.m'));
    dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'm3_exports_decomp_probe(prod R0)');

    modTxt = fileread('au_pac.mod');
    hasPPPANCHOR1 = ~isempty(regexp(modTxt, '@#define PPPANCHOR\s*=\s*1', 'once'));
    c0chi_xdd  = abs(pval('chi_xdd')  - 1) < 1e-12;
    c0chi_xddx = abs(pval('chi_xddx') - 1) < 1e-12;
    c0chi_xsup = abs(pval('chi_xsup') - 1) < 1e-12;
    c0okProd = hasPPPANCHOR1 && c0chi_xdd && c0chi_xddx && c0chi_xsup;
    if ~c0okProd
        allctrl = false; failNote = [failNote, 'C0 production flags mismatch; '];
    end
    m3frep('--- C0 (production): compile clean; PPPANCHOR==1 %d ; chi_xdd==1(M_.params) %d ; chi_xddx==1 %d ; chi_xsup==1 %d ---\n\n', ...
        hasPPPANCHOR1, c0chi_xdd, c0chi_xddx, c0chi_xsup);

    dr = oo_.dr; iv = dr.order_var;
    if isfield(dr, 'nstatic'), ns = dr.nstatic; np = dr.npred; nb = dr.nboth;
    else,                      ns = M_.nstatic; np = M_.npred; nb = M_.nboth; end
    sidx = iv(ns + (1:(np + nb)));
    endoN = cellstr(M_.endo_names); exoN = cellstr(M_.exo_names);
    gi = @(n) find(strcmp(endoN, n), 1);
    jshock = find(strcmp(exoN, 'eps_g'), 1);
    if isempty(jshock), error('m3_exports_decomp_probe: eps_g not found in M_.exo_names'); end

    Tsim = 45;
    Y = zeros(M_.endo_nbr, Tsim); u = zeros(M_.exo_nbr, 1); u(jshock) = 1.0;
    Y(iv, 1) = dr.ghu * u;
    for t = 2:Tsim, Y(iv, t) = dr.ghx * Y(sidx, t-1); end

    w_gc_v = pval('w_gc');
    [~, qn] = max(abs(Y(gi('ln_G'), 1:40)));
    base = 100 * Y(gi('ln_G'), qn) * w_gc_v;
    if abs(base) < 1e-12
        allctrl = false; failNote = [failNote, 'production normalisation base ~0; '];
        sc = 0;
    else
        sc = 1.00 / base;
    end
    Y = Y * sc;
    m3frep('PART (a) normalisation (make_shock_csvs.m:102 own arithmetic): argmax Q%d, w_gc=%.6g, base=%+.6e, sc=%+.6f\n\n', ...
        qn, w_gc_v, base, sc);

    gp = @(n) Y(gi(n), 1:HP)';           % column vector length HP, deviation form
    lag_ = @(v) [0; v(1:end-1)];

    % ---- compiled coefficients, via pval, never typed ----
    b0_x = pval('b0_x'); b1_x = pval('b1_x'); b2_x = pval('b2_x'); b3_x = pval('b3_x');
    chi_xsup_v = pval('chi_xsup'); w_x_res = pval('w_x_res'); eta_xm = pval('eta_xm');
    w_x_ag_val = pval('w_x_ag_val'); chi_xdd_v = pval('chi_xdd'); mn_xres_c = pval('mn_xres_c');
    w_x = pval('w_x'); beta_x = pval('beta_x'); w_x_ag = pval('w_x_ag'); gamma_x = pval('gamma_x');
    lambda_ppp = pval('lambda_ppp'); w_c = pval('w_c'); mn_iad_cnr = pval('mn_iad_cnr'); s_crent = pval('s_crent');
    w_ib = pval('w_ib'); mn_iad_ib = pval('mn_iad_ib'); w_ih = pval('w_ih'); mn_iad_ih = pval('mn_iad_ih');
    w_gc_p = pval('w_gc'); mn_iad_g = pval('mn_iad_g'); w_gi = pval('w_gi'); mn_iad_ig = pval('mn_iad_ig');
    chi_xddx_v = pval('chi_xddx'); mn_iad_xoth = pval('mn_iad_xoth');
    rho_s_v = pval('rho_s'); alpha_s_uip = pval('alpha_s_uip'); alpha_s_pi = pval('alpha_s_pi');
    beta_s_tot = pval('beta_s_tot'); alpha_s_rlong = pval('alpha_s_rlong'); alpha_s_nfa = pval('alpha_s_nfa');

    ln_x_level_p = gp('ln_x_level'); dln_x_p = gp('dln_x'); x_gap_p = gp('x_gap');
    ln_x_eq_p = gp('ln_x_eq'); xdd_absm_p = gp('xdd_absm'); dln_x_res_use_p = gp('dln_x_res_use');
    dln_x_res_cap_p = gp('dln_x_res_cap');
    dln_x_ag_use_p = gp('dln_x_ag_use'); s_gap_p = gp('s_gap'); yhat_us_p = gp('yhat_us');
    q_m_gap_p = gp('q_m_gap'); pcm_aud_level_p = gp('pcm_aud_level'); pQ_level_nm_cyc_p = gp('pQ_level_nm_cyc');
    pcm_f_level_p = gp('pcm_f_level'); e_level_p = gp('e_level'); ln_wdr_p = gp('ln_wdr');
    ln_QN_m_p = gp('ln_QN_m'); ln_Q_ag_p = gp('ln_Q_ag'); s_bar_p = gp('s_bar');
    dln_g_p = gp('dln_g'); dln_c_p = gp('dln_c'); dln_ib_p = gp('dln_ib'); dln_ih_p = gp('dln_ih');
    dln_ig_p = gp('dln_ig'); dln_k_dw_use_p = gp('dln_k_dw_use'); ln_G_p = gp('ln_G'); ln_Q_p = gp('ln_Q');
    pv_i_uip_p = gp('pv_i_uip'); pi_au_gap_p = gp('pi_au_gap'); pi_us_gap_p = gp('pi_us_gap');
    pcom_gap_p = gp('pcom_gap'); i_10y_eh_p = gp('i_10y_eh'); cp_gap_p = gp('cp_gap'); pi_c_p = gp('pi_c');
    ibar_us_p = gp('ibar_us'); ustp_gap_p = gp('ustp_gap'); pi_us_p = gp('pi_us');
    nfa_gdp_p = gp('nfa_gdp'); nfa_bar_p = gp('nfa_bar');

    % ---- C6 (production zero-assertions) ----
    z_sbar = max(abs(s_bar_p)); z_yhatus = max(abs(yhat_us_p)); z_lnwdr = max(abs(ln_wdr_p));
    ZFLOOR = 1e-10;   % production-side wall, matching C1's own tolerance (never a typed 1e-8)
    c6prod_ok = (z_sbar < ZFLOOR) && (z_yhatus < ZFLOOR) && (z_lnwdr < ZFLOOR);
    if ~c6prod_ok
        allctrl = false; failNote = [failNote, 'C6 production zero-assert exceeded floor; '];
    end
    m3frep('C6 (production zero-assertions, max|.| Q1..Q%d): s_bar=%.3e  yhat_us=%.3e  ln_wdr=%.3e  eps_x=0 (varexo, not shocked, by construction) -- PASS=%d\n\n', ...
        HP, z_sbar, z_yhatus, z_lnwdr, c6prod_ok);

    % ---- P1..P8 (VIEW A, contemporaneous flow; deviation-form, no g_* offsets -- see header) ----
    P1a = -b0_x * lag_(ln_x_level_p);                                   % FILTER: b0 pull-back
    P1b_wdr  = b0_x * (1 - w_x_res - w_x_ag) * beta_x * lag_(ln_wdr_p);
    P1b_qnm  = b0_x * w_x_res * lag_(ln_QN_m_p);
    P1b_qag  = b0_x * w_x_ag  * lag_(ln_Q_ag_p);
    comp_p   = gamma_x * ((pcm_aud_level_p - pQ_level_nm_cyc_p) / 100);
    P1b_comp = b0_x * lag_(comp_p);
    P1b = P1b_wdr + P1b_qnm + P1b_qag + P1b_comp;
    P1  = P1a + P1b;
    resid_p1 = max(abs(b0_x * lag_(x_gap_p) - P1));

    P2 = b1_x * lag_(dln_x_p);                                          % FILTER: b1 momentum
    P3 = b2_x * yhat_us_p;                                              % SOURCE, predicted ~0
    P4 = b3_x * s_gap_p;                                                % SOURCE
    P5 = chi_xsup_v * w_x_res * eta_xm * (q_m_gap_p - lag_(q_m_gap_p)); % SOURCE, may be ~0
    P6 = w_x_ag_val * dln_x_ag_use_p;                                   % SOURCE, may be ~0

    factorP = -chi_xdd_v / (mn_xres_c * w_x);
    P7c  = factorP * w_c  * mn_iad_cnr * (dln_c_p - s_crent * dln_k_dw_use_p);
    P7ib = factorP * w_ib * mn_iad_ib  * dln_ib_p;
    P7ih = factorP * w_ih * mn_iad_ih  * dln_ih_p;
    P7gc = factorP * w_gc_p * mn_iad_g * dln_g_p;
    P7gi = factorP * w_gi * mn_iad_ig  * dln_ig_p;
    P7x  = factorP * chi_xddx_v * mn_iad_xoth * w_x * (dln_x_p - w_x_res * dln_x_res_use_p - w_x_ag_val * dln_x_ag_use_p);
    P7 = P7c + P7ib + P7ih + P7gc + P7gi + P7x;
    resid_xdd = max(abs(xdd_absm_p - (P7c + P7ib + P7ih + P7gc + P7gi + P7x) / factorP));

    P8 = zeros(HP, 1);                                                  % eps_x, not shocked, ASSERT

    resid_lneq = max(abs(ln_x_eq_p - ((1-w_x_res-w_x_ag)*beta_x*ln_wdr_p + w_x_res*ln_QN_m_p + w_x_ag*ln_Q_ag_p + comp_p)));
    resid_comp = max(abs(pcm_aud_level_p - (pcm_f_level_p + e_level_p)));

    recon_p = P1 + P2 + P3 + P4 + P5 + P6 + P7 + P8;
    c1resid = max(abs(recon_p - dln_x_p));
    c1ok_flow = c1resid < 1e-10;

    % e_level's own two accumulation parts, at every printed quarter
    de_fx     = 100 * (s_gap_p - lag_(s_gap_p)) + (s_bar_p - lag_(s_bar_p));
    de_anchor = -lambda_ppp * (lag_(pcm_aud_level_p) - lag_(pQ_level_nm_cyc_p) - lag_(s_bar_p));
    resid_elevel = max(abs(e_level_p - (lag_(e_level_p) + de_fx + de_anchor)));

    % ---- C8 (production own-dln_x loading, DERIVED, FALSIFIABLE -- see header derivation) ----
    kfac = chi_xddx_v * mn_iad_xoth * chi_xdd_v / mn_xres_c;
    k_own_prod = -kfac / (1 - kfac);
    P7x_own = k_own_prod * dln_x_p;                                     % FILTER: folded into the recursion's own denom
    P7x_exo = P7x - P7x_own;                                            % SOURCE: view B's "xdd_x" column
    P7rest  = P7c + P7ib + P7ih + P7gc + P7gi;
    c_coef  = chi_xddx_v * mn_iad_xoth * w_x;
    dq_m_gap_p = q_m_gap_p - lag_(q_m_gap_p);
    P7x_exo_check = (factorP * c_coef * (-w_x_res*dln_x_res_cap_p - w_x_res*chi_xsup_v*eta_xm*dq_m_gap_p - w_x_ag_val*dln_x_ag_use_p) + kfac*P7rest) / (1 - kfac);
    c8p_resid = max(abs(P7x_exo - P7x_exo_check));
    c8p_ok = c8p_resid < 1e-10;
    if ~c8p_ok
        allctrl = false; failNote = [failNote, sprintf('C8 production own-loading control FAILED max|resid|=%.3e; ', c8p_resid)];
    end
    m3frep('C8 (own-dln_x loading, production, DERIVED, FALSIFIABLE): k=chi_xdd*chi_xddx*mn_iad_xoth/mn_xres_c=%.6f ; k_own=-k/(1-k)=%+.6f ; cross-check max|P7x_exo-P7x_exo_check|=%.3e -- PASS=%d\n\n', ...
        kfac, k_own_prod, c8p_resid, c8p_ok);

    % ---- VIEW (B): per-source CLOSED-LOOP PROPAGATION (NOT a cumsum). P1a (b0 pull-back), P2
    % (b1 momentum) and P7x_own (the own-dln_x loading) are the FILTER -- folded into the
    % recursion's own (1-k_own) denominator via propagate_filter (defined at file end), never a
    % column -- exactly the spec's Sec0 "Two views" prohibition. ----
    denomP = 1 - k_own_prod;
    srcListP = {P1b_wdr, P1b_qnm, P1b_qag, P1b_comp, P3, P4, P5, P6, P7c, P7ib, P7ih, P7gc, P7gi, P7x_exo};
    srcNamesB_p = {'wdr','qnm','qag','comp','P3','P4','P5','P6','xdd_c','xdd_ib','xdd_ih','xdd_gc','xdd_gi','xdd_x'};
    yCols_p = zeros(HP, numel(srcListP));
    for jcol = 1:numel(srcListP)
        yCols_p(:, jcol) = m3_propagate_filter(srcListP{jcol}, b0_x, b1_x, denomP);
    end
    levelViewB_p = sum(yCols_p, 2);
    c1resid_viewB = max(abs(levelViewB_p - ln_x_level_p));

    c1ok = c1ok_flow && (c1resid_viewB < 1e-10) && (resid_p1 < 1e-10) && (resid_xdd < 1e-10) && ...
           (resid_lneq < 1e-10) && (resid_comp < 1e-10) && (resid_elevel < 1e-10);
    if ~c1ok
        allctrl = false;
        failNote = [failNote, sprintf('C1 production identity FAIL: flow=%.3e viewB=%.3e P1=%.3e xdd=%.3e lneq=%.3e comp=%.3e elevel=%.3e; ', ...
            c1resid, c1resid_viewB, resid_p1, resid_xdd, resid_lneq, resid_comp, resid_elevel)];
    end
    m3frep('C1 (production identity, Q1..Q%d): flow max|resid|=%.3e ; viewB(closed-loop propagation, not cumsum) max|resid|=%.3e ; sub-identities (P1,xdd_absm,ln_x_eq,pcm_aud_level,e_level) max|resid|=%.3e/%.3e/%.3e/%.3e/%.3e -- PASS=%d\n\n', ...
        HP, c1resid, c1resid_viewB, resid_p1, resid_xdd, resid_lneq, resid_comp, resid_elevel, c1ok);

    % ---- C5 SELF-TEST (production): drop w_gc*mn_iad_g component ----
    reconNoGc = recon_p - P7gc;
    c5p_q3  = abs((reconNoGc(3)  - dln_x_p(3))  - (-P7gc(3)))  < 1e-10;
    c5p_q19 = abs((reconNoGc(19) - dln_x_p(19)) - (-P7gc(19))) < 1e-10;
    c5prod_ok = c5p_q3 && c5p_q19;
    if ~c5prod_ok
        allctrl = false; failNote = [failNote, 'C5 production self-test FAILED; '];
    end
    m3frep('C5 SELF-TEST (production, drop w_gc*mn_iad_g @Q3/Q19): breaks by exactly that component -- PASS=%d\n\n', c5prod_ok);

    % ---- P1 prediction (Q1, informational) ----
    m3frep('P1 CHECK (informational): govt xdd component @Q1 = %+.6f %% ; certified -0.012037; ratio %.3f\n\n', ...
        P7gc(1), P7gc(1) / -0.012037);

    % ---- printed table, production, VIEW A ----
    m3frep('--- PRODUCTION VIEW (A), dln_x (%%/q, deviation form) -- P1a(filter) P1b(src,4-way) P2(filter) P3 P4 P5 P6 P7(6-way, x=own(filter)+exo(source)) P8 ---\n');
    for qi = 1:numel(QS)
        q = QS(qi); if q > HP, continue; end
        m3frep('  Q%-2d  dln_x %+.6e | P1a(filt) %+.3e | P1b[wdr %+.3e qnm %+.3e qag %+.3e comp %+.3e] | P2(filt) %+.3e | P3 %+.3e | P4 %+.3e | P5 %+.3e | P6 %+.3e | P7[c %+.3e ib %+.3e ih %+.3e gc %+.3e gi %+.3e x(own %+.3e + exo %+.3e)]\n', ...
            q, dln_x_p(q), P1a(q), P1b_wdr(q), P1b_qnm(q), P1b_qag(q), P1b_comp(q), P2(q), P3(q), P4(q), P5(q), P6(q), ...
            P7c(q), P7ib(q), P7ih(q), P7gc(q), P7gi(q), P7x_own(q), P7x_exo(q));
    end
    m3frep('\n--- PRODUCTION VIEW (B), 100*ln_x_level, PER-SOURCE CLOSED-LOOP PROPAGATION: d_t=(-b0*y(t-1)+b1*d(t-1)+f_t)/(1-k_own), zero ICs, summed over sources -- NOT a cumsum ---\n');
    for qi = 1:numel(QS)
        q = QS(qi); if q > HP, continue; end
        m3frep('  Q%-2d  level %+.6e | SRC[wdr %+.3e qnm %+.3e qag %+.3e comp %+.3e P3 %+.3e P4 %+.3e P5 %+.3e P6 %+.3e xdd(c/ib/ih/gc/gi/x) %+.3e/%+.3e/%+.3e/%+.3e/%+.3e/%+.3e]\n', ...
            q, 100*ln_x_level_p(q), 100*yCols_p(q,1), 100*yCols_p(q,2), 100*yCols_p(q,3), 100*yCols_p(q,4), ...
            100*yCols_p(q,5), 100*yCols_p(q,6), 100*yCols_p(q,7), 100*yCols_p(q,8), ...
            100*yCols_p(q,9), 100*yCols_p(q,10), 100*yCols_p(q,11), 100*yCols_p(q,12), 100*yCols_p(q,13), 100*yCols_p(q,14));
    end

    % ---- Q19 dominant term (view B, per-source propagated level, SOURCE columns only) ----
    srcVals19 = 100*yCols_p(19, :);
    [~, ixmax19] = max(abs(srcVals19));
    prodQ19dom = srcNamesB_p{ixmax19}; prodQ19domShare = 100*srcVals19(ixmax19)/(100*ln_x_level_p(19));
    m3frep('\nPRODUCTION Q19 level = %+.6f %% ; dominant SOURCE column = %s (%+.6f %%, %.1f %% share)\n\n', ...
        100*ln_x_level_p(19), prodQ19dom, srcVals19(ixmax19), prodQ19domShare);

    % ---- PART (d): production s_gap 6-leg decomposition (m2_r8_channel_probe.m:167-183 idiom) ----
    lagS = zeros(HP,1); for h = 2:HP, lagS(h) = rho_s_v * s_gap_p(h-1); end
    uip_d = -alpha_s_uip * pv_i_uip_p;
    pi_d  =  alpha_s_pi  * (pi_au_gap_p - pi_us_gap_p);
    tot_d = -beta_s_tot  * pcom_gap_p;
    bracket_d = zeros(HP,1);
    for h = 2:HP
        bracket_d(h) = (i_10y_eh_p(h-1) - cp_gap_p(h-1) - pi_c_p(h-1)) - (ibar_us_p(h-1) + ustp_gap_p(h-1) - pi_us_p(h-1));
    end
    rlong_d = -alpha_s_rlong * bracket_d;
    nfaBr_d = zeros(HP,1); for h = 2:HP, nfaBr_d(h) = nfa_gdp_p(h-1) - nfa_bar_p(h-1); end
    nfa_d = -(1 - rho_s_v) * alpha_s_nfa * nfaBr_d;
    recon_sgap = lagS + uip_d + pi_d + tot_d + rlong_d + nfa_d;
    c1d_resid = max(abs(recon_sgap - s_gap_p));
    rer_p = 100*s_gap_p + s_bar_p;
    [~, rerArgmaxP] = max(abs(rer_p));
    m3frep('\nPART (d) PRODUCTION s_gap 6-leg decomposition (on eps_g): identity max|resid| Q1..Q%d = %.3e\n', HP, c1d_resid);
    for qq = [17, rerArgmaxP]
        m3frep('  Q%-2d  s_gap %+.6e | rer(100*s_gap+s_bar) %+.6e | lag %+.3e uip %+.3e pi %+.3e tot %+.3e rlong %+.3e nfa %+.3e\n', ...
            qq, s_gap_p(qq), rer_p(qq), lagS(qq), uip_d(qq), pi_d(qq), tot_d(qq), rlong_d(qq), nfa_d(qq));
    end
    m3frep('  s_bar on eps_g, max|.| Q1..Q%d = %.3e (ASSERT ~0)\n\n', HP, max(abs(s_bar_p)));
    if c1d_resid > 1e-10
        allctrl = false; failNote = [failNote, 'PART (d) production s_gap decomposition identity exceeded 1e-10; '];
    end

    % ---- C2: certificate reproduction (production side, csv/eps_g.csv regime 0) ----
    csvPath = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'eps_g.csv');
    Ccert = readtable(csvPath);
    Ccert = Ccert(Ccert.regime == 0, :);
    c2diffs = [max(abs(100*ln_x_level_p - Ccert.exports_pct(1:HP))), ...
               max(abs((100*s_gap_p + s_bar_p) - Ccert.real_exchange_rate_pct(1:HP))), ...
               max(abs(100*ln_G_p - Ccert.govt_consumption_pct(1:HP))), ...
               max(abs(100*ln_Q_p - Ccert.gdp_pct(1:HP)))];
    c2ok = all(c2diffs <= 1e-6);
    if ~c2ok
        allctrl = false; failNote = [failNote, sprintf('C2 certificate reproduction FAIL max|diff|=%s; ', mat2str(c2diffs))];
    end
    m3frep('C2 (certificate reproduction vs csv/eps_g.csv R0, Q1..Q%d): exports=%.3e rer=%.3e govt=%.3e gdp=%.3e -- PASS=%d\n\n', ...
        HP, c2diffs(1), c2diffs(2), c2diffs(3), c2diffs(4), c2ok);

    % ---- capture for cross-model comparisons AFTER AUSPAC compile wipes M_ ----
    prod_par = struct('gamma_x', gamma_x, 'b0_x', b0_x, 'b1_x', b1_x, 'b3_x', b3_x, ...
        'chi_xdd', chi_xdd_v, 'mn_xres_c', mn_xres_c, 'w_x', w_x, 'w_gc', w_gc_p, 'mn_iad_g', mn_iad_g, ...
        'w_c', w_c, 'mn_iad_cnr', mn_iad_cnr, 'w_ib', w_ib, 'mn_iad_ib', mn_iad_ib, ...
        'w_ih', w_ih, 'mn_iad_ih', mn_iad_ih, 'chi_xddx', chi_xddx_v, 'mn_iad_xoth', mn_iad_xoth, ...
        'own_load_prod', k_own_prod, 'kfac', kfac);
    prod_gain_raw   = (gamma_x/100 + b3_x/b0_x);
    prod_gain_perpp = prod_gain_raw / 100;

    prodOK = true;
catch ME
    prodOK = false;
    allctrl = false;
    m3frep('PART (a) PRODUCTION -- ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir0);

ln_x_level_p_Q19 = NaN;
if prodOK
    ln_x_level_p_Q19 = ln_x_level_p(19); %#ok<NASGU>
    save(matPath, 'prod_par', 'prod_gain_raw', 'prod_gain_perpp', 'c1resid', 'c1resid_viewB', ...
        'ln_x_level_p_Q19', 'prodQ19dom', 'prodQ19domShare', 'allctrl', 'failNote', 'stampA');
    m3frep('PART (a) COMPLETE -- stage file written: %s, %s\n', matPath, stampA);
else
    m3frep('M3: FAIL -- %s\n', failNote);
end
fclose(m3fid);
fprintf('m3_exports_decomp_probe (PART a): report written to %s\n', reportPath);
type(reportPath);

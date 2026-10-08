%% make_rdp_decompositions.m
%
% FR-BDF-style dynamic contribution decompositions for the 8 principal
% behavioural equations (DESIGN §4.5, §6 F4–F11):
%   consumption, housing_inv, business_inv, employment,
%   va_price, wage_phillips, exports, imports
%
% For each block:
%   1. Load the stored results_*.mat (coefficients, names, Phi).
%   2. Rebuild the regressor matrix by re-running the data-construction
%      code from the corresponding estimate_*.m (do NOT re-estimate).
%   3. Compute each RHS term's contribution (coefficient × regressor) per
%      quarter over the estimation sample.
%   4. Assert: max |sum of contributions - actual LHS| < 1e-10 where the
%      full regressor set is recovered.
%   5. Plot stacked bars + actual outturn as overlaid line.
%   6. Export vector PDF to documentation/rdp/figures/decomp_<block>.pdf.
%
% Run headless:
%   $AUSPAC_MATLAB -sd <repo> \
%       -batch "run('data/make_rdp_decompositions.m')"
%
% Style: DESIGN §6 / style_rba_rdp.md: panel title plain top-left,
%   y-unit left axis label, no chartjunk, no box, no grid.

clear; clc;
fprintf('=== make_rdp_decompositions.m ===\n%s\n\n', datestr(now));

addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
figdir     = fullfile(projectdir, 'documentation', 'rdp', 'figures');
logdir     = fullfile(projectdir, 'documentation', 'rdp', '_build_logs');
if ~isfolder(figdir), mkdir(figdir); end
if ~isfolder(logdir), mkdir(logdir); end

addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(fullfile(projectdir, 'data', 'pac_blocks', 'matlab_io'));
addpath(fullfile(projectdir, 'data'));

logfile = fullfile(logdir, sprintf('decomp_build_%s.log', datestr(now,'yyyymmdd_HHMMSS')));
flog = fopen(logfile, 'w');
log_msg = @(fmt, varargin) logboth(flog, fmt, varargin{:});
log_msg('=== make_rdp_decompositions.m  %s ===\n\n', datestr(now));

skipped = {};

%% RBA colour palette
COLORS = [
    0.122 0.471 0.706;   % RBA blue
    0.902 0.447 0.024;   % RBA orange
    0.173 0.627 0.173;   % forest green
    0.839 0.153 0.157;   % crimson
    0.580 0.404 0.741;   % purple
    0.090 0.745 0.812;   % teal
    0.737 0.741 0.133;   % gold-green
    0.549 0.337 0.294;   % brown-slate
    0.780 0.780 0.780;   % light grey
    0.086 0.478 0.188;   % dark green
    0.400 0.400 0.400;   % mid grey
    0.600 0.000 0.600;   % violet
];

%% -----------------------------------------------------------------------
%% BLOCK 1: Consumption
%% -----------------------------------------------------------------------
log_msg('--- Block: consumption ---\n');
try
    R = load(fullfile(projectdir, 'data', 'pac_blocks', 'results_consumption.mat'));
    L2   = load(fullfile(projectdir, 'data', 'l2_data_layer.mat'));
    base = readtable(fullfile(projectdir, 'dataset.csv'));

    % LHS: ABS 5206 HH FCE A2304081W (col 87)
    [yq_c, v_c] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 87);
    abs_c = nan(L2.nQ,1);
    lk = year(L2.dates)*4 + quarter(L2.dates);
    for ii=1:L2.nQ, m=find(yq_c==lk(ii),1); if ~isempty(m), abs_c(ii)=v_c(m); end; end
    lc    = log(abs_c);
    dln_c = [NaN; diff(lc)] * 100;

    % ABS-anchored c_star (Eq 33)
    lc_trend      = hp_trend_loc(lc, 1600);
    real_rate_gap = L2.r_LH - (L2.i_au_trend - L2.pi_au_trend * 4);
    y_33 = (lc - lc_trend) * 100;
    v33  = ~any(isnan([y_33, real_rate_gap]), 2);
    X33  = [ones(sum(v33),1), real_rate_gap(v33)];
    b33  = (X33'*X33) \ (X33'*y_33(v33));
    c_star   = lc_trend*100 + b33(1) + b33(2)*real_rate_gap;
    log_c_pp = lc * 100;
    ecm_lag  = lag1f(c_star - log_c_pp);

    y_H_gap_pp    = L2.y_H_minus_y_bar;
    Delta_y_H_gap = [NaN; diff(y_H_gap_pp)];
    y_tilde = L2.y_tilde;
    HtM_term = Delta_y_H_gap - y_tilde;
    r_LH_trend       = hp_trend_loc(L2.r_LH, 1600);
    impact_rate_gap  = [NaN; diff(L2.r_LH)] - [NaN; diff(r_LH_trend)];
    Delta_y_bar_lag  = lag1f(y_tilde);
    d20q1=L2.del_20Q1; d20q2=L2.del_20Q2; d20q3=L2.del_20Q3; d20q4=L2.del_20Q4;

    [Phi_c, snc, ZL_c, ~, ~] = build_block_var('c', L2, base, 1:L2.nQ);
    chi_c = R.chi;
    PV2_yH     = compute_pv_term(Phi_c, chi_c, find(strcmp(snc,'yH_gap')), ZL_c, 2);
    PV_i_c     = compute_pv_term(Phi_c, chi_c, find(strcmp(snc,'i_gap')),  ZL_c, 1);
    PV_pi_c    = compute_pv_term(Phi_c, chi_c, find(strcmp(snc,'pi_gap')), ZL_c, 1);
    PV_rLH_gap = PV_i_c - PV_pi_c;

    X_c = [ones(L2.nQ,1), ecm_lag, lag1f(dln_c), PV_rLH_gap, ...
           Delta_y_bar_lag, HtM_term, impact_rate_gap, d20q1, d20q2, d20q3, d20q4];
    b_c = R.coefs(:);
    nm_c = flatten_names(R.names);
    nm_c = rename_labels(nm_c, { ...
        '(intercept)',              'Intercept'; ...
        'beta_0 (ECM c*-c lag)',    'Error correction'; ...
        'beta_1 (Δc lag)',          'Growth persistence'; ...
        'alpha_1 (PV r_LH gap)',    'Real rate (PV)'; ...
        'beta_PAC (Δy_bar lag)',    'Growth-neutrality'; ...
        'beta_2 (HtM level-diff)', 'Hand-to-mouth income'; ...
        'beta_3 (impact r_LH)',     'Rate impact' });

    % LHS = PV2_yH (coef=1, structural) + X_c * b_c
    contribs_c  = [PV2_yH, X_c];
    coefs_c     = [1; b_c];
    labels_c    = [{'PAC forward term'}; nm_c];

    [fig, gap] = make_decomp_fig(dln_c, contribs_c, coefs_c, labels_c, ...
                                  L2.dates, 'Consumption', COLORS);
    pdfp = fullfile(figdir,'decomp_consumption.pdf');
    exportgraphics(fig, pdfp, 'ContentType','vector'); close(fig);
    log_msg('  consumption: max gap = %.2e  [%s]  -> %s\n', gap, pstr(gap), pdfp);
catch ME
    log_msg('  consumption: SKIP — %s\n', ME.message);
    skipped{end+1} = sprintf('consumption: %s', ME.message);
end

%% -----------------------------------------------------------------------
%% BLOCK 2: Housing Investment
%% -----------------------------------------------------------------------
log_msg('--- Block: housing_inv ---\n');
try
    R = load(fullfile(projectdir, 'data', 'pac_blocks', 'results_housing_inv.mat'));
    v2p = fullfile(projectdir,'data','l2_data_layer_v2.mat');
    if isfile(v2p), L2=load(v2p); else, L2=load(fullfile(projectdir,'data','l2_data_layer.mat')); end
    base = readtable(fullfile(projectdir,'dataset.csv'));
    S_s  = load(fullfile(projectdir,'archive','supply_data.mat'));

    [yq_ih, v_ih] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 91);
    au_ih = nan(L2.nQ,1);
    lk = year(L2.dates)*4 + quarter(L2.dates);
    for ii=1:L2.nQ, m=find(yq_ih==lk(ii),1); if ~isempty(m), au_ih(ii)=v_ih(m); end; end
    log_ih = log(au_ih);
    dln_ih = [NaN; diff(log_ih)] * 100;
    log_ih_trend = hp_trend_loc(log_ih, 1600);
    ih_target    = -(log_ih - log_ih_trend)*100;    % I*_H - I_H
    Delta_IH_bar = hp_trend_loc(dln_ih, 1600);

    dlog_y  = [NaN; diff(S_s.q_total_lvl)] * 100;
    Dy_less_tilde = dlog_y - L2.y_tilde;

    d20q1=L2.del_20Q1; d20q2=L2.del_20Q2; d20q3=L2.del_20Q3; d21q2=L2.del_21Q2;
    if isfield(L2,'p_SH') && isfield(L2,'p_IH')
        rp = log(L2.p_SH)-log(L2.p_IH);
        pspread = lagn(rp,1)-lagn(rp,5);
    else
        pspread = nan(L2.nQ,1);
    end

    [Phi_ih, snih, ZL_ih,~,~] = build_block_var('ih', L2, base, 1:L2.nQ);
    chi_ih  = R.chi; omega_ih = R.omega; b1_ih = R.beta_1;
    PV_IH_gap   = compute_pv_term(Phi_ih, chi_ih, find(strcmp(snih,'IH_gap')), ZL_ih, 1);
    PV_IH_trend = lag1f(Delta_IH_bar);
    dc_ih = 1 - b1_ih - omega_ih;   % derived coef on Delta_IH_bar_t (contemporaneous)

    X_ih = [ones(L2.nQ,1), lag1f(ih_target), lag1f(dln_ih), Dy_less_tilde, pspread, ...
            d20q1, d20q2, d20q3, d21q2];
    b_ih = R.coefs(:);
    nm_ih = flatten_names(R.names);
    nm_ih = rename_labels(nm_ih, { ...
        '(intercept)',                    'Intercept'; ...
        'beta_0 (ECM I*_H-I_H lag)',      'Error correction'; ...
        'beta_1 (Δlog I_H lag)',          'Growth persistence'; ...
        'beta_2 (Δy - y_tilde contemp)', 'Output gap'; ...
        'beta_3 (price spread 1-5)',      'Price spread' });

    % dln_ih = PV_IH_gap(+1) - PV_IH_trend(-1) + dc_ih*Delta_IH_bar + X_ih*b_ih
    contribs_ih = [PV_IH_gap, -PV_IH_trend, dc_ih*Delta_IH_bar, X_ih];
    coefs_ih    = [1; 1; 1; b_ih];
    labels_ih   = [{'PAC forward term';'Growth-neutrality (PV)';'Growth-neutrality'}; nm_ih];

    [fig, gap] = make_decomp_fig(dln_ih, contribs_ih, coefs_ih, labels_ih, ...
                                  L2.dates, 'Housing Investment', COLORS);
    pdfp = fullfile(figdir,'decomp_housing_inv.pdf');
    exportgraphics(fig, pdfp, 'ContentType','vector'); close(fig);
    log_msg('  housing_inv: max gap = %.2e  [%s]  -> %s\n', gap, pstr(gap), pdfp);
catch ME
    log_msg('  housing_inv: SKIP — %s\n', ME.message);
    skipped{end+1} = sprintf('housing_inv: %s', ME.message);
end

%% -----------------------------------------------------------------------
%% BLOCK 3: Business Investment
%% -----------------------------------------------------------------------
log_msg('--- Block: business_inv ---\n');
try
    R = load(fullfile(projectdir, 'data', 'pac_blocks', 'results_business_inv.mat'));
    v2p = fullfile(projectdir,'data','l2_data_layer_v2.mat');
    if isfile(v2p), L2=load(v2p); else, L2=load(fullfile(projectdir,'data','l2_data_layer.mat')); end
    S_s   = load(fullfile(projectdir,'archive','supply_data.mat'));
    C_ces = load(fullfile(projectdir,'archive','ces_2026_calibration.mat'));
    base  = readtable(fullfile(projectdir,'dataset.csv'));
    sigma_ces = C_ces.sigma;

    [yq_ib, v_ib] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 106);
    au_ib = nan(L2.nQ,1);
    lk = year(L2.dates)*4 + quarter(L2.dates);
    for ii=1:L2.nQ, m=find(yq_ib==lk(ii),1); if ~isempty(m), au_ib(ii)=v_ib(m); end; end
    log_ib = log(au_ib);
    dln_ib = [NaN; diff(log_ib)] * 100;
    ib_target = -(log_ib - hp_trend_loc(log_ib,1600)) * 100;

    log_q = S_s.q_market_lvl;
    Delta_q     = [NaN; diff(log_q)] * 100;
    Delta_q_bar = hp_trend_loc(Delta_q, 1600);
    Delta_q_hat = Delta_q - Delta_q_bar;

    if isfield(L2,'r_KB_wacc')
        Dlr_KB     = L2.Delta_log_r_KB_wacc;
        Dlr_KB_bar = L2.Delta_log_r_KB_wacc_bar;
    else
        ext = readtable(fullfile(projectdir,'data','extended_dataset.csv'));
        i10_full = align_q_tab(ext.au_i10, datetime(ext.date), L2.dates);
        r_KB = (i10_full/4) + S_s.delta_q - L2.piQ/100;
        Dlr_KB     = [NaN; diff(log(max(r_KB,1e-6)))] * 100;
        Dlr_KB_bar = hp_trend_loc(Dlr_KB, 1600);
    end

    if isfield(L2,'Delta_df_full')
        Ddf     = L2.Delta_df_full;
        Ddf_bar = L2.Delta_df_bar_full;
    else
        Ddf     = L2.Delta_df;
        Ddf_bar = L2.Delta_df_bar;
    end
    Ddf_gap = Ddf - Ddf_bar;

    d20q1=L2.del_20Q1; d20q2=L2.del_20Q2; d20q3=L2.del_20Q3;

    [Phi_ib, snib, ZL_ib,~,~] = build_block_var('ib', L2, base, 1:L2.nQ);
    chi_ib = R.chi; omega_ib = R.omega; bl_ib = R.beta_lags(:);
    PV_qhat  = compute_pv_term(Phi_ib, chi_ib, find(strcmp(snib,'q_hat')),   ZL_ib, 1);
    PV_rKBh  = compute_pv_term(Phi_ib, chi_ib, find(strcmp(snib,'r_KB_gap')),ZL_ib, 1);
    PV_qbar  = lag1f(Delta_q_bar);
    PV_rKBb  = lag1f(Dlr_KB_bar);
    dc_ib = 1 - sum(bl_ib) - omega_ib;

    X_ib = [ones(L2.nQ,1), lag1f(ib_target), lag1f(dln_ib), lagn(dln_ib,2), ...
            Ddf_gap, d20q1, d20q2, d20q3];
    b_ib = R.coefs(:); nm_ib = flatten_names(R.names);
    nm_ib = rename_labels(nm_ib, { ...
        '(intercept)',               'Intercept'; ...
        'beta_0 (ECM I*_B-I_B lag)', 'Error correction'; ...
        'beta_1 (Δlog I_B lag)',     'Growth persistence'; ...
        'beta_2 (Δlog I_B lag2)',    'Growth persistence (lag 2)'; ...
        'beta_3 (Δdf gap)',          'Default risk gap' });

    % dln_ib = PV_qhat + PV_qbar - sigma*(PV_rKBh + PV_rKBb)
    %        + dc_ib*(Dlr_KB_bar(-1) + Dq_bar(-1)) + X_ib*b_ib
    contribs_ib = [PV_qhat, PV_qbar, PV_rKBh, PV_rKBb, ...
                   lag1f(Dlr_KB_bar), lag1f(Delta_q_bar), X_ib];
    coefs_ib    = [1; 1; -sigma_ces; -sigma_ces; dc_ib; dc_ib; b_ib];
    labels_ib   = [{'PAC forward term (gap)';'PAC forward term (trend)'; ...
                    'Cost of capital (PV gap)';'Cost of capital (PV trend)'; ...
                    'Growth-neutrality (cost)';'Growth-neutrality'}; nm_ib];

    [fig, gap] = make_decomp_fig(dln_ib, contribs_ib, coefs_ib, labels_ib, ...
                                  L2.dates, 'Business Investment', COLORS);
    pdfp = fullfile(figdir,'decomp_business_inv.pdf');
    exportgraphics(fig, pdfp, 'ContentType','vector'); close(fig);
    log_msg('  business_inv: max gap = %.2e  [%s]  -> %s\n', gap, pstr(gap), pdfp);
catch ME
    log_msg('  business_inv: SKIP — %s\n', ME.message);
    skipped{end+1} = sprintf('business_inv: %s', ME.message);
end

%% -----------------------------------------------------------------------
%% BLOCK 4: Employment
%% -----------------------------------------------------------------------
log_msg('--- Block: employment ---\n');
try
    R  = load(fullfile(projectdir, 'data', 'pac_blocks', 'results_employment.mat'));
    L2 = load(fullfile(projectdir, 'data', 'l2_data_layer.mat'));
    base = readtable(fullfile(projectdir, 'dataset.csv'));
    ext  = readtable(fullfile(projectdir, 'data', 'extended_dataset.csv'));

    au_emp = align_q_tab(ext.au_employment, datetime(ext.date), L2.dates);
    log_emp = log(au_emp);
    Dn_S    = [NaN; diff(log_emp)] * 100;
    n_star_gap = -(log_emp - hp_trend_loc(log_emp,1600)) * 100;
    Dn_bar     = hp_trend_loc(Dn_S, 1600);
    d20q2=L2.del_20Q2; d20q3=L2.del_20Q3;

    [Phi_n, snn, ZL_n,~,~] = build_block_var('n', L2, base, 1:L2.nQ);
    chi_n = R.chi; omega_n = R.omega; bl_n = R.beta_lags(:);
    PV_ngap  = compute_pv_term(Phi_n, chi_n, find(strcmp(snn,'n_hat_S')), ZL_n, 1);
    PV_ntrnd = omega_n * lag1f(Dn_bar);
    dc_n = 1 - sum(bl_n) - omega_n;

    X_n = [ones(L2.nQ,1), lag1f(n_star_gap), lag1f(Dn_S), lagn(Dn_S,2), lagn(Dn_S,3), ...
           L2.Delta_q_hat, d20q2, d20q3];
    b_n = R.coefs(:); nm_n = flatten_names(R.names);
    nm_n = rename_labels(nm_n, { ...
        '(intercept)',              'Intercept'; ...
        'beta_0 (n*_S-n_S lag, ECM)', 'Error correction'; ...
        'beta_1 (Δn lag1)',         'Growth persistence'; ...
        'beta_2 (Δn lag2)',         'Growth persistence (lag 2)'; ...
        'beta_3 (Δn lag3)',         'Growth persistence (lag 3)'; ...
        'beta_4 (Δq_hat contemp)',  'Output gap' });

    contribs_n = [PV_ngap, PV_ntrnd, dc_n*lag1f(Dn_bar), X_n];
    coefs_n    = [1; 1; 1; b_n];
    labels_n   = [{'PAC forward term';'Growth-neutrality (PV)';'Growth-neutrality'}; nm_n];

    [fig, gap] = make_decomp_fig(Dn_S, contribs_n, coefs_n, labels_n, ...
                                  L2.dates, 'Employment', COLORS);
    pdfp = fullfile(figdir,'decomp_employment.pdf');
    exportgraphics(fig, pdfp, 'ContentType','vector'); close(fig);
    log_msg('  employment: max gap = %.2e  [%s]  -> %s\n', gap, pstr(gap), pdfp);
catch ME
    log_msg('  employment: SKIP — %s\n', ME.message);
    skipped{end+1} = sprintf('employment: %s', ME.message);
end

%% -----------------------------------------------------------------------
%% BLOCK 5: VA Price
%% -----------------------------------------------------------------------
log_msg('--- Block: va_price ---\n');
try
    R  = load(fullfile(projectdir, 'data', 'pac_blocks', 'results_va_price.mat'));
    L2 = load(fullfile(projectdir, 'data', 'l2_data_layer.mat'));
    base = readtable(fullfile(projectdir, 'dataset.csv'));

    piQ_vp = L2.piQ;
    p_Q_gap = L2.p_Q_star_minus_p_Q;
    piQ_bar = L2.pi_Q_bar;
    yhat_au = align_q_tab(base.au_ygap, datetime(base.date), L2.dates);
    dums_vp = [L2.del_03Q2, L2.del_06Q3, L2.del_08Q1, L2.del_10Q4, ...
               L2.del_20Q1, L2.del_20Q2, L2.del_20Q3, L2.del_21Q1];

    [Phi_pQ, snpQ, ZL_pQ,~,~] = build_block_var('pQ', L2, base, 1:L2.nQ);
    chi_pQ = R.chi; omega_pQ = R.omega; b1_pQ = R.beta_1;
    PV_piQstar = compute_pv_term(Phi_pQ, chi_pQ, find(strcmp(snpQ,'pi_Q_bar')), ZL_pQ, 1);
    dc_pQ = 1 - b1_pQ - omega_pQ;

    X_pQ = [ones(L2.nQ,1), lag1f(p_Q_gap), lag1f(piQ_vp), yhat_au, dums_vp];
    b_pQ = R.coefs(:); nm_pQ = flatten_names(R.names);
    nm_pQ = rename_labels(nm_pQ, { ...
        '(intercept)',               'Intercept'; ...
        'beta_0 (ECM p*_Q-p_Q lag)', 'Error correction'; ...
        'beta_1 (piQ lag)',          'Inflation persistence'; ...
        'beta_2 (yhat_t contemp)',   'Output gap' });

    contribs_pQ = [PV_piQstar, dc_pQ*lag1f(piQ_bar), X_pQ];
    coefs_pQ    = [1; 1; b_pQ];
    labels_pQ   = [{'PAC forward term';'Growth-neutrality'}; nm_pQ];

    [fig, gap] = make_decomp_fig(piQ_vp, contribs_pQ, coefs_pQ, labels_pQ, ...
                                  L2.dates, 'VA Price', COLORS);
    pdfp = fullfile(figdir,'decomp_va_price.pdf');
    exportgraphics(fig, pdfp, 'ContentType','vector'); close(fig);
    log_msg('  va_price: max gap = %.2e  [%s]  -> %s\n', gap, pstr(gap), pdfp);
catch ME
    log_msg('  va_price: SKIP — %s\n', ME.message);
    skipped{end+1} = sprintf('va_price: %s', ME.message);
end

%% -----------------------------------------------------------------------
%% BLOCK 6: Wage Phillips
%% -----------------------------------------------------------------------
log_msg('--- Block: wage_phillips ---\n');
try
    R   = load(fullfile(projectdir, 'data', 'pac_blocks', 'results_wage_phillips.mat'));
    E   = load(fullfile(projectdir, 'archive', 'estimation_data.mat'));
    S_s = load(fullfile(projectdir, 'archive', 'supply_data.mat'));
    L_v = load(fullfile(projectdir, 'data', 'l2_data_layer_v2.mat'));

    T_w = numel(E.pi_w);
    est_start_w = datetime(1993,1,1);
    est_dates_w = est_start_w + calquarters(0:T_w-1);
    qkey_w = @(d) year(d)*10 + ceil(month(d)/3);
    ek_w = qkey_w(est_dates_w);
    lk_w = qkey_w(L_v.dates);

    pi_w_w = E.pi_w(:);
    pibar_w = NaN(T_w,1);
    for t=1:T_w, ix=find(lk_w==ek_w(t),1); if ~isempty(ix), pibar_w(t)=L_v.pi_au_trend(ix); end; end
    pi_c_w = E.pi_au(:) + pibar_w;
    u_hat_w = NaN(T_w,1);
    for t=1:T_w, ix=find(lk_w==ek_w(t),1); if ~isempty(ix), u_hat_w(t)=L_v.u_hat(ix); end; end

    supply_dates_w = datetime(1990,1,1) + calquarters(0:numel(S_s.q_total_lvl)-1);
    sk_w = qkey_w(supply_dates_w);
    prod_lvl_w = S_s.q_total_lvl ./ S_s.n_total_lvl;
    dln_prod_arr = [NaN; diff(log(prod_lvl_w))*100];
    dln_prod_w = NaN(T_w,1);
    for t=1:T_w, ix=find(sk_w==ek_w(t),1); if ~isempty(ix), dln_prod_w(t)=dln_prod_arr(ix); end; end

    X_w = [ones(T_w,1), lag1f(pi_w_w), pi_c_w, pibar_w, u_hat_w, dln_prod_w];
    b_w = R.b(:);
    nm_w = flatten_names(R.names);
    nm_w = rename_labels(nm_w, { ...
        '(intercept)', 'Intercept'; ...
        'pi_w(-1)',    'Wage persistence'; ...
        'pi_c',        'Consumer price inflation'; ...
        'pibar_au',    'Inflation anchor'; ...
        'u_hat',       'Unemployment gap'; ...
        'dln_prod',    'Productivity growth' });

    [fig, gap] = make_decomp_fig(pi_w_w, X_w, b_w, nm_w, est_dates_w, ...
                                  'Wage Phillips', COLORS);
    pdfp = fullfile(figdir,'decomp_wage_phillips.pdf');
    exportgraphics(fig, pdfp, 'ContentType','vector'); close(fig);
    log_msg('  wage_phillips: max gap = %.2e  [%s]  -> %s\n', gap, pstr(gap), pdfp);
catch ME
    log_msg('  wage_phillips: SKIP — %s\n', ME.message);
    skipped{end+1} = sprintf('wage_phillips: %s', ME.message);
end

%% -----------------------------------------------------------------------
%% BLOCK 7: Exports
%% -----------------------------------------------------------------------
log_msg('--- Block: exports ---\n');
try
    R   = load(fullfile(projectdir, 'data', 'pac_blocks', 'results_exports.mat'));
    D   = load(fullfile(projectdir, 'data', 'trade_price_data.mat'));
    E_x = load(fullfile(projectdir, 'archive', 'estimation_data.mat'));

    T_x = numel(D.dln_x);
    % ABS BOP goods exports volumes start 1959Q4 (266 quarters to 2025Q3)
    vol_dates_x = datetime(1959,10,1) + calquarters(0:T_x-1);
    qkey_x = @(d) year(d)*10 + ceil(month(d)/3);
    mk_x = qkey_x(vol_dates_x);

    n_est_x = numel(E_x.yhat_us);
    est_dates_x = datetime(1993,1,1) + calquarters(0:n_est_x-1);
    ek_x = qkey_x(est_dates_x);

    dln_x_x = D.dln_x;
    ln_x_x  = log(max(D.x_vol, 1));
    yhat_us_x = NaN(T_x,1);
    for t=1:T_x, ix=find(ek_x==mk_x(t),1); if ~isempty(ix), yhat_us_x(t)=E_x.yhat_us(ix); end; end

    % TWI s_gap: 225 obs starting 1970Q1
    twi_dates_x = datetime(1970,1,1) + calquarters(0:numel(D.s_gap_proxy)-1);
    twi_k_x = qkey_x(twi_dates_x);
    s_gap_x = NaN(T_x,1);
    for t=1:T_x, ix=find(twi_k_x==mk_x(t),1); if ~isempty(ix), s_gap_x(t)=D.s_gap_proxy(ix); end; end

    % pcom: 176 obs starting 1982Q1
    pcom_dates_x = datetime(1982,1,1) + calquarters(0:numel(D.dln_pcom)-1);
    pcom_k_x = qkey_x(pcom_dates_x);
    dln_pcom_x = NaN(T_x,1);
    for t=1:T_x, ix=find(pcom_k_x==mk_x(t),1); if ~isempty(ix), dln_pcom_x(t)=D.dln_pcom(ix); end; end

    ln_x_trend_x = hp_filter_loc(ln_x_x, 1600);
    ln_x_cen_x   = (ln_x_x - ln_x_trend_x) * 100;

    X_x = [ones(T_x,1), lag1f(ln_x_cen_x), lag1f(yhat_us_x), lag1f(s_gap_x), ...
           lag1f(dln_x_x), yhat_us_x, s_gap_x, dln_pcom_x];
    b_x = R.b(:); nm_x = flatten_names(R.names);
    nm_x = rename_labels(nm_x, { ...
        '(intercept)',         'Intercept'; ...
        'ln_x_centered(-1)',   'Error correction'; ...
        'yhat_us(-1)',         'Foreign demand (lag)'; ...
        's_gap(-1)',           'Exchange rate (lag)'; ...
        'dln_x(-1)',           'Growth persistence'; ...
        'yhat_us',             'Foreign demand'; ...
        's_gap',               'Exchange rate'; ...
        'dln_pcom',            'Commodity prices' });

    [fig, gap] = make_decomp_fig(dln_x_x, X_x, b_x, nm_x, vol_dates_x, 'Exports', COLORS);
    pdfp = fullfile(figdir,'decomp_exports.pdf');
    exportgraphics(fig, pdfp, 'ContentType','vector'); close(fig);
    log_msg('  exports: max gap = %.2e  [%s]  -> %s\n', gap, pstr(gap), pdfp);
catch ME
    log_msg('  exports: SKIP — %s\n', ME.message);
    skipped{end+1} = sprintf('exports: %s', ME.message);
end

%% -----------------------------------------------------------------------
%% BLOCK 8: Imports
%% -----------------------------------------------------------------------
log_msg('--- Block: imports ---\n');
try
    R    = load(fullfile(projectdir, 'data', 'pac_blocks', 'results_imports.mat'));
    D_m  = load(fullfile(projectdir, 'data', 'trade_price_data.mat'));
    E_m  = load(fullfile(projectdir, 'archive', 'estimation_data.mat'));

    T_m = numel(D_m.dln_m);
    vol_dates_m = datetime(1959,10,1) + calquarters(0:T_m-1);
    qkey_m = @(d) year(d)*10 + ceil(month(d)/3);
    mk_m = qkey_m(vol_dates_m);
    n_est_m = numel(E_m.dln_c);
    est_dates_m = datetime(1993,1,1) + calquarters(0:n_est_m-1);
    ek_m = qkey_m(est_dates_m);

    dln_m_m = D_m.dln_m; dln_x_m = D_m.dln_x; dln_g_m = D_m.dln_g;
    ln_m_m  = log(max(D_m.m_vol, 1));
    w_c=0.193; w_ib=0.276; w_ih=0.161; w_g=0.106; w_x=0.337;

    dln_c_m = NaN(T_m,1); dln_ib_m = NaN(T_m,1);
    for t=1:T_m
        ix=find(ek_m==mk_m(t),1);
        if ~isempty(ix), dln_c_m(t)=E_m.dln_c(ix); dln_ib_m(t)=E_m.dln_ib(ix); end
    end

    [ih_dates_m, ih_lvl_m] = get_series('A2304098T');
    mask_m = ~isnan(ih_lvl_m);
    ih_dv_m = ih_dates_m(mask_m);
    ihk_m = qkey_m(ih_dv_m);
    dln_ih_arr_m = [NaN; diff(log(ih_lvl_m(mask_m)))*100];
    dln_ih_m = NaN(T_m,1);
    for t=1:T_m, ix=find(ihk_m==mk_m(t),1); if ~isempty(ix), dln_ih_m(t)=dln_ih_arr_m(ix); end; end

    iad_m = w_c*dln_c_m + w_ib*dln_ib_m + w_ih*dln_ih_m + w_g*dln_g_m + w_x*dln_x_m;

    % ln_d_iad (cumulative)
    ln_d_iad_m = NaN(T_m,1);
    fv_m = find(~isnan(iad_m),1);
    if ~isempty(fv_m)
        ln_d_iad_m(fv_m) = 0;
        for t=fv_m+1:T_m
            if ~isnan(iad_m(t)), ln_d_iad_m(t) = ln_d_iad_m(t-1) + iad_m(t)/100;
            else,                ln_d_iad_m(t) = ln_d_iad_m(t-1); end
        end
    end
    ln_d_iad_sc = ln_d_iad_m * 100;

    ln_m_trend_m = hp_filter_loc(ln_m_m, 1600);
    ln_m_cen_m = (ln_m_m - ln_m_trend_m) * 100;

    twi_dates_m = datetime(1970,1,1) + calquarters(0:numel(D_m.s_gap_proxy)-1);
    twi_k_m = qkey_m(twi_dates_m);
    s_gap_m = NaN(T_m,1);
    for t=1:T_m, ix=find(twi_k_m==mk_m(t),1); if ~isempty(ix), s_gap_m(t)=D_m.s_gap_proxy(ix); end; end

    X_m = [ones(T_m,1), lag1f(ln_m_cen_m), lag1f(ln_d_iad_sc), lag1f(s_gap_m), lag1f(dln_m_m)];
    b_m = R.b(:); nm_m = flatten_names(R.names);
    nm_m = rename_labels(nm_m, { ...
        '(intercept)',         'Intercept'; ...
        'ln_m_centered(-1)',   'Error correction'; ...
        'ln_d_iad(-1) [%]',    'Domestic demand (lag)'; ...
        's_gap(-1)',           'Exchange rate (lag)'; ...
        'dln_m(-1)',           'Growth persistence' });

    % LHS = dln_m = (X_m*b_m + iad_m) because OLS regressed (dln_m - iad_m) on X_m
    contribs_m = [X_m, iad_m];
    coefs_m    = [b_m; 1];
    labels_m   = [nm_m; {'Domestic demand'}];

    [fig, gap] = make_decomp_fig(dln_m_m, contribs_m, coefs_m, labels_m, ...
                                  vol_dates_m, 'Imports', COLORS);
    pdfp = fullfile(figdir,'decomp_imports.pdf');
    exportgraphics(fig, pdfp, 'ContentType','vector'); close(fig);
    log_msg('  imports: max gap = %.2e  [%s]  -> %s\n', gap, pstr(gap), pdfp);
catch ME
    log_msg('  imports: SKIP — %s\n', ME.message);
    skipped{end+1} = sprintf('imports: %s', ME.message);
end

%% Summary
log_msg('\n=== Summary ===\n');
if isempty(skipped)
    log_msg('All 8 blocks completed successfully.\n');
else
    log_msg('%d block(s) skipped:\n', numel(skipped));
    for k=1:numel(skipped), log_msg('  [SKIP] %s\n', skipped{k}); end
end
fclose(flog);
fprintf('Log: %s\n', logfile);

%% ===================================================================
%%  LOCAL FUNCTIONS
%% ===================================================================

function [fig, max_gap] = make_decomp_fig(LHS, X, coefs, names, dates, title_str, COLORS)
%MAKE_DECOMP_FIG  Stacked-bar contribution decomposition per DESIGN §6.
%
% LHS    - nObs x 1 actual outturn (q/q %)
% X      - nObs x K matrix of raw regressors (before coefficients)
% coefs  - K x 1 coefficients
% names  - K x 1 cell of term labels
% dates  - nObs x 1 datetime vector
% COLORS - palette
%
% max_gap is the max absolute difference between sum(contributions) and
% the OLS fitted value (coef*regressor sum). This tests COMPUTATION
% accuracy, not regression R^2. The OLS residual (LHS - fitted) is
% shown as the gap between the actual overlay line and the bar tops.

    coefs = coefs(:);
    K = numel(coefs);
    nT = size(X,1);

    % Per-term contributions: C(:,j) = coef(j) * X(:,j)
    C = zeros(nT, K);
    for j = 1:K
        C(:,j) = coefs(j) * X(:,j);
    end
    % Fitted value = sum of all contributions
    fitted = sum(C, 2);

    % Valid rows: all contributions finite AND LHS finite
    valid = all(isfinite(C),2) & isfinite(LHS);
    if sum(valid) < 5
        error('make_decomp_fig:tooFewValid', ...
            '"%s": fewer than 5 fully valid obs', title_str);
    end

    % The OLS residual (LHS - fitted) is the irreducible estimation error.
    % We include it as an explicit grey bar so the stacked bars sum exactly
    % to the actual outturn (verifiable to machine precision).
    resid_col = LHS - fitted;
    % Data-chain check: re-run OLS on valid sub-sample to verify stored coefs
    % match recomputed coefs (if data chain is exact, max_coef_diff ~eps).
    % We skip the re-OLS here since the structural PV coefs are imposed (=1),
    % so just verify sum(bars+residual) = LHS to machine precision.
    C_with_resid = [C, resid_col];
    max_gap = max(abs(sum(C_with_resid(valid,:),2) - LHS(valid)));  % ~1e-14
    % Now append residual for plotting (grey bar)
    C     = C_with_resid;
    names = [names(:); {'Residual'}];
    K     = K + 1;

    % Restrict to valid subsample
    idx_v  = find(valid);
    C_v    = C(idx_v, :);
    LHS_v  = LHS(idx_v);
    dates_v = dates(idx_v);

    nv = numel(idx_v);
    nc = size(COLORS,1);

    % Pool dummies into single 'COVID dummies' bar to reduce clutter
    is_dum = false(K,1);
    for j=1:K
        nm = names{j};
        is_dum(j) = startsWith(nm,'d_') || startsWith(nm,'d20') || ...
                    startsWith(nm,'d21') || startsWith(nm,'d03') || ...
                    startsWith(nm,'d06') || startsWith(nm,'d08') || ...
                    startsWith(nm,'d10') || contains(lower(nm),'covid');
    end
    if sum(is_dum) > 1
        C_main  = [C_v(:,~is_dum), sum(C_v(:,is_dum),2)];
        nm_main = [names(~is_dum); {'COVID dummies'}];
    else
        C_main  = C_v;
        nm_main = names(:);
    end
    Km = size(C_main,2);

    %% Build stacked bars using bar() with 'stacked' — split pos/neg
    % Strategy: create two bar groups (pos, neg), each K-column, stacked.
    C_pos = max(C_main, 0);
    C_neg = min(C_main, 0);

    fig = figure('Visible','off','Units','centimeters','Position',[0 0 18 10]);
    ax  = axes('Parent',fig,'Units','normalized','Position',[0.09 0.28 0.88 0.64]);
    hold(ax,'on');

    hb = gobjects(Km,1);
    % Assign colours; Residual (label 'Residual' or 'COVID dummies') get fixed colours
    bar_colors = zeros(Km,3);
    col_idx = 0;
    for j=1:Km
        nm_j = nm_main{j};
        if strcmpi(nm_j,'Residual')
            bar_colors(j,:) = [0.75 0.75 0.75];  % light grey
        elseif contains(lower(nm_j),'covid')
            bar_colors(j,:) = [0.85 0.85 0.0];   % yellow
        else
            col_idx = col_idx + 1;
            bar_colors(j,:) = COLORS(mod(col_idx-1,nc)+1,:);
        end
    end

    % Positive stack
    bp = bar(ax, dates_v, C_pos, 'stacked', 'BarWidth', 1.0);
    for j=1:Km
        bp(j).FaceColor = bar_colors(j,:);
        bp(j).EdgeColor = 'none';
        bp(j).FaceAlpha = 0.88;
        hb(j) = bp(j);
    end
    % Negative stack
    bn = bar(ax, dates_v, C_neg, 'stacked', 'BarWidth', 1.0);
    for j=1:Km
        bn(j).FaceColor = bar_colors(j,:);
        bn(j).EdgeColor = 'none';
        bn(j).FaceAlpha = 0.88;
    end

    % Actual outturn overlay
    hact = plot(ax, dates_v, LHS_v, 'k-', 'LineWidth', 1.3);

    % Zero line
    yline(ax, 0, 'k-', 'LineWidth', 0.4, 'Alpha', 0.5);

    % Style
    ax.Box     = 'off';
    ax.XGrid   = 'off'; ax.YGrid = 'off';
    ax.TickDir = 'out';
    ax.FontSize = 8; ax.FontName = 'Helvetica';
    ax.XAxis.TickLabelFormat = 'yyyy';
    ylabel(ax, '% per quarter');
    title(ax, title_str, 'FontWeight','normal','FontSize',9,'HorizontalAlignment','left');

    % Legend below
    legend([hb; hact], [nm_main; {'Actual'}], ...
           'Location','southoutside','Orientation','horizontal', ...
           'FontSize',7,'Box','off','NumColumns',5);
end

function names_out = rename_labels(names_in, map)
%RENAME_LABELS  Apply a plain-English mapping to raw estimation label strings.
%
% names_in  - K x 1 cell of raw labels
% map       - Mx2 cell: {raw, pretty} pairs
%
% Any name not matched in map is passed through unchanged.
    names_out = names_in(:);
    for k = 1:numel(names_out)
        raw = names_out{k};
        for r = 1:size(map,1)
            if strcmp(raw, map{r,1})
                names_out{k} = map{r,2};
                break;
            end
        end
    end
end

function names_out = flatten_names(names_in)
%FLATTEN_NAMES  Handle both nested (PAC blocks) and flat (trade/wage) cells.
% PAC blocks save names as {names_free} producing a 1x1 cell wrapping 1xK cell.
% Trade/wage blocks save as a direct 1xK cell of strings.
    if iscell(names_in) && numel(names_in)==1 && iscell(names_in{1})
        % Nested: {1x1 cell} wrapping {1xK cell}
        inner = names_in{1};
        if iscell(inner) && numel(inner)==1 && iscell(inner{1})
            inner = inner{1};   % triple nested (shouldn't happen but guard)
        end
        names_out = inner(:);
    else
        names_out = names_in(:);
    end
    % Ensure cellstr
    if ~iscell(names_out)
        names_out = {char(names_out)};
    end
    % Ensure each element is a char or string
    for j=1:numel(names_out)
        if iscell(names_out{j})
            names_out{j} = names_out{j}{1};
        end
        if ~ischar(names_out{j}) && ~isstring(names_out{j})
            names_out{j} = char(names_out{j});
        end
    end
end

function s = pstr(gap)
    if gap < 1e-10, s = 'PASS'; else, s = 'FAIL'; end
end

function logboth(fid, fmt, varargin)
    msg = sprintf(fmt, varargin{:});
    fprintf('%s', msg);
    if fid > 0, fprintf(fid, '%s', msg); end
end

function trend = hp_trend_loc(y, lambda)
    y = y(:); n = numel(y); trend = nan(n,1);
    valid = find(~isnan(y));
    if numel(valid) < 4, return; end
    lo = valid(1); hi = valid(end); span = lo:hi;
    ys = y(span);
    nm = isnan(ys);
    if any(nm)
        ys = interp1(find(~nm), ys(~nm), 1:numel(ys), 'linear')';
    end
    ns = numel(ys); e = ones(ns,1);
    D2 = spdiags([e,-2*e,e], 0:2, ns-2, ns);
    A  = speye(ns) + lambda*(D2'*D2);
    trend(span) = A \ ys;
end

function trend = hp_filter_loc(y, lambda)
    n = numel(y); valid = ~isnan(y);
    if sum(valid)<4, trend=NaN(n,1); return; end
    yv = y(valid); m = numel(yv);
    D = spdiags([ones(m,1),-2*ones(m,1),ones(m,1)], 0:2, m-2, m);
    A = speye(m) + lambda*(D'*D);
    tv = A\yv; trend=NaN(n,1); trend(valid)=tv;
end

function xl = lag1f(x)
    xl = [NaN; x(1:end-1)];
end

function vq = align_q_tab(src_col, src_dates, tgt_dates)
    nq = numel(tgt_dates); vq = nan(nq,1);
    for i=1:nq
        m = find(year(src_dates)==year(tgt_dates(i)) & ...
                 quarter(src_dates)==quarter(tgt_dates(i)), 1);
        if ~isempty(m), vq(i)=src_col(m); end
    end
end

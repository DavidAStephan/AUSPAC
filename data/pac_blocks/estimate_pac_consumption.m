%% estimate_pac_consumption.m  --  wp1044 §3.5.1 Eq 35 faithful rebuild
%
% Phase L2-C3: Consumption PAC equation with full wp1044 functional form.
%
% wp1044 Eq 35:
%   Delta c_t = beta_0 (c*_{t-1} - c_{t-1})                    ECM on c level gap
%             + beta_1 Delta c_{t-1}                            lag
%             + PV^2(y_H - y_bar)_{t|t-1}                       coef=1, structural
%             + alpha_1 [PV(r_LH) - (PV(i_bar) - PV(pi_bar))]   real-rate PV
%             + beta_PAC Delta y_bar_{t-1}                      growth-neutrality
%             + beta_2 [Delta log(W_H + TG_H) - p^VAT_C - y_tilde]  HtM (level-diff)
%             + beta_3 (Delta r_LH - (Delta i_bar - Delta pi_bar))  impact rate
%             + beta_4..beta_7 d_COVID                          4 dummies
%             + epsilon
%
% wp1044 Table 3.5.2: beta_0=0.29, beta_1=0.17, beta_2=0.32, beta_3=-1.07,
% alpha_1=-1.15 (from LR Eq 33), R^2 = 0.95.
%
% AU adaptations:
%   - c* from l2_data_layer (Eq 33 OLS: alpha_0=0.59, alpha_1=-0.16)
%   - PV^2(y_H - y_bar): proxy uses au_wt_H_real_gap (scaled to pp)
%   - PV(r_LH gap): r_LH proxy = i_10y - pi_au*4, gap vs trend
%   - HtM level-differential: Delta(au_wt_H_real_gap)_t - y_tilde
%     (this is approximate: au_wt_H_real_gap is already a gap, not a
%     level, so its diff is the inverse-cumulated form)
%   - Impact rate: Delta r_LH minus its HP-trend Delta r_LH_bar
%   - 4 COVID dummies: d_20Q1, d_20Q2, d_20Q3, d_20Q4
%
% Outputs: data/pac_blocks/results_consumption.{mat,txt}

clear; clc;
fprintf('=== Phase L2-C3: Consumption PAC (wp1044 Eq 35) iterative OLS ===\n\n');

projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

%% Load
L2 = load(fullfile(projectdir, 'data', 'l2_data_layer.mat'));
l2_time_integrity(L2);   % refuse a scrambled/displaced L2 vintage (data/pac_helpers/l2_time_integrity.m; 2026-08-11)
base = readtable(fullfile(projectdir, 'dataset.csv'));
ext = readtable(fullfile(projectdir, 'data', 'extended_dataset.csv'));

% LHS
% ✓ DATA-AUDIT 2026-06-22 (GDP-F3): SWITCHED TO ABS. Sourcing policy = ABS for all AU data, FRED only for EXTERNAL
%   (foreign) series. AU household consumption now reads ABS 5206 HH FCE A2304081W (abs_5206_vol.csv col 87, SA-guarded),
%   replacing the FRED proxy NAEXKP02AUQ189S (stale at 2023Q3). The two are the same concept (growth corr 0.9963), so the
%   GROWTH/dynamics that identify the coefficients are ~unchanged; the gain is the authoritative AU source + a few fresher
%   quarters. The L2 c_star ECM target is anchored to the FRED consumption trend (prepare_l2_data.m:296-312), so it is
%   RECONSTRUCTED below on the ABS trend (same Eq-33 form, alpha's re-fit on the ABS cyclical deviation) — keeping the ECM
%   (c_star - log_c) level-consistent on the ABS path, with NO FRED residue. Changing b0_c -> aux_consumption.mod synced +
%   h_pac_c regenerated + BK re-verified.
addpath(fullfile(projectdir, 'data', 'pac_blocks', 'matlab_io'));
[yq_c, v_c] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 87);   % A2304081W HH FCE, asserts SA
abs_c = nan(numel(L2.dates),1);
lk = year(L2.dates)*4 + quarter(L2.dates);
for ii=1:numel(L2.dates), m=find(yq_c==lk(ii),1); if ~isempty(m), abs_c(ii)=v_c(m); end; end
lc          = log(abs_c);
dln_c       = [NaN; diff(lc)] * 100;                % AU consumption growth from ABS (pp)
log_c_pp    = lc * 100;                             % consumption level (pp)
ext_c       = abs_c;                                % retained for any downstream reference

% c_star (Eq 33 LR target) RECONSTRUCTED ON THE ABS TREND so the ECM (c_star - log_c) is level-consistent on the ABS
% path (the prepare_l2_data L2.c_star is anchored to the FRED consumption trend — mixing it with ABS log_c would inject
% a spurious cumulative FRED-vs-ABS level drift into the ECM). Mirrors prepare_l2_data.m:296-312 exactly, but on ABS:
%   c* = HP-trend(log c)·100 + alpha_0 + alpha_1·real_rate_gap , with (alpha_0,alpha_1) re-fit on the ABS cyclical dev.
lc_trend      = hp_trend_local(lc, 1600);
real_rate_gap = L2.r_LH - (L2.i_au_trend - L2.pi_au_trend * 4);   % = (i10y-4pi) - (ibar-4pibar), per prepare_l2_data:303
y_33          = (lc - lc_trend) * 100;                            % ABS cyclical deviation (pp)
v33           = ~any(isnan([y_33, real_rate_gap]), 2);
X33           = [ones(sum(v33),1), real_rate_gap(v33)];
b33           = (X33' * X33) \ (X33' * y_33(v33));
c_star        = lc_trend * 100 + b33(1) + b33(2) * real_rate_gap; % ABS-anchored LR target
fprintf('Eq33 on ABS: alpha_0=%.4f alpha_1=%.4f (prepare_l2_data FRED: %.4f, %.4f)\n', b33(1), b33(2), L2.alpha_0_eq33, L2.alpha_1_eq33);

% ECM term: c*_{t-1} - c_{t-1}
ecm_lag = lag1(c_star - log_c_pp);

% Real long rate r_LH = i_10y - pi_au*4 (already in L2)
r_LH = L2.r_LH;
% Trend rates
i_bar = L2.i_au_trend;
pi_bar = L2.pi_au_trend * 4;

% HtM channel: wp1044 has Delta log(W_H + TG_H)/p_C^VAT - y_tilde.
% AU proxy: change in au_wt_H_real_gap (pp scale) minus y_tilde.
y_H_gap_pp = L2.y_H_minus_y_bar;          % already pp
Delta_y_H_gap = [NaN; diff(y_H_gap_pp)];
y_tilde = L2.y_tilde;
HtM_term = Delta_y_H_gap - y_tilde;

% Impact rate: Delta r_LH minus its HP trend
r_LH_trend = hp_trend_local(r_LH, 1600);
Delta_r_LH = [NaN; diff(r_LH)];
Delta_r_LH_trend = [NaN; diff(r_LH_trend)];
impact_rate_gap = Delta_r_LH - Delta_r_LH_trend;

% y_bar growth (Delta y_bar) -- HP trend GDP growth
dy_bar_full = align_q(base.au_ygap, datetime(base.date), L2.dates);   % won't use; use L2.y_tilde
% Actually use Delta y_bar = HP-trend of GDP growth = y_tilde (per wp1044
% notation, ỹ is the HP-trend of OUTPUT GROWTH and Δȳ is also growth-trend-related)
% Both ỹ and Δȳ are essentially the same HP-trend-of-growth object.
Delta_y_bar_lag = lag1(y_tilde);

% Dummies
d20q1 = L2.del_20Q1; d20q2 = L2.del_20Q2; d20q3 = L2.del_20Q3; d20q4 = L2.del_20Q4;

%% Auxiliary VAR
sample_full = 1:L2.nQ;
[Phi, state_names, ZL_full, state_data_c, n_var] = build_block_var('c', L2, base, sample_full);
idx_yH = find(strcmp(state_names, 'yH_gap'));
idx_pi = find(strcmp(state_names, 'pi_gap'));
idx_i  = find(strcmp(state_names, 'i_gap'));
fprintf('Aux VAR: %d obs, state [%s], Phi rho=%.4f\n\n', ...
    n_var, strjoin(state_names, ', '), max(abs(eig(Phi))));

%% Iterative OLS
omega_c = 0.00;
beta_0 = 0.29;     beta_1 = 0.17;
alpha_1 = -1.15;   beta_PAC = 0.85;
beta_2 = 0.32;     beta_3 = -1.07;

max_iter = 50;
tol = 1e-4;
history = [];
depth = 1;
damping = 0.5;       % avg new + old beta to prevent oscillation (wp736 recipe)
chi_max = 0.85;      % safety clamp to keep I - chi*Phi well-conditioned

% Stash the loop's INITIAL values (audit C3 bootstrap dump reads these back
% so pac_boot_iterate_consumption.m starts from the identical seed).
beta_0_init0 = beta_0; beta_1_init0 = beta_1; alpha_1_init0 = alpha_1;
beta_PAC_init0 = beta_PAC; beta_2_init0 = beta_2; beta_3_init0 = beta_3;

for iter = 1:max_iter
    chi = solve_pac_chi_exact([beta_1], omega_c, depth);
    chi = min(chi, chi_max);
    chi = max(chi, 0);

    PV2_yH = compute_pv_term(Phi, chi, idx_yH, ZL_full, 2);
    % PV(real long rate gap) = PV(i_10y) - PV(pi_au) -- approximation using
    % state's pi_gap and i_gap.  In wp1044: PV(r_LH) - PV(ibar) + PV(pibar)
    PV_i = compute_pv_term(Phi, chi, idx_i, ZL_full, 1);
    PV_pi = compute_pv_term(Phi, chi, idx_pi, ZL_full, 1);
    PV_rLH_gap = PV_i - PV_pi;

    % LHS - PV^2(y_H - y_bar)  (coef=1 structural)
    LHS = dln_c - PV2_yH;

    X = [ones(L2.nQ, 1), ecm_lag, lag1(dln_c), PV_rLH_gap, ...
         Delta_y_bar_lag, HtM_term, impact_rate_gap, ...
         d20q1, d20q2, d20q3, d20q4];
    names_free = {'(intercept)', 'beta_0 (ECM c*-c lag)', 'beta_1 (Δc lag)', ...
                  'alpha_1 (PV r_LH gap)', 'beta_PAC (Δy_bar lag)', ...
                  'beta_2 (HtM level-diff)', 'beta_3 (impact r_LH)', ...
                  'd_20Q1', 'd_20Q2', 'd_20Q3', 'd_20Q4'};

    [b, se, tstat, R2, ~, n_ols] = ols_with_se(X, LHS);
    % Damped updates + clamps to keep iteration stable.
    % beta_1 must be in [0, 1) for chi to be in [0, 1) when omega = 0.
    b1_proposed = damping * b(3) + (1 - damping) * beta_1;
    beta_1_new = max(0.01, min(0.50, b1_proposed));     % stable range
    beta_0_new = max(0.01, min(0.80, damping * b(2) + (1 - damping) * beta_0));
    alpha_1_new = damping * b(4) + (1 - damping) * alpha_1;
    beta_PAC_new = damping * b(5) + (1 - damping) * beta_PAC;
    beta_2_new = damping * b(6) + (1 - damping) * beta_2;
    beta_3_new = damping * b(7) + (1 - damping) * beta_3;

    delta = norm([beta_0_new-beta_0, beta_1_new-beta_1, alpha_1_new-alpha_1, ...
                  beta_PAC_new-beta_PAC, beta_2_new-beta_2, beta_3_new-beta_3]);
    history(iter, :) = [iter, beta_0_new, beta_1_new, alpha_1_new, ...
                        beta_PAC_new, beta_2_new, beta_3_new, chi, R2, delta];
    fprintf('iter %2d: b0=%.4f b1=%.4f a1=%.4f bPAC=%.4f b2=%.4f b3=%.4f chi=%.4f R^2=%.3f ||d||=%.4f\n', ...
        iter, beta_0_new, beta_1_new, alpha_1_new, beta_PAC_new, beta_2_new, beta_3_new, ...
        chi, R2, delta);
    beta_0 = beta_0_new; beta_1 = beta_1_new; alpha_1 = alpha_1_new;
    beta_PAC = beta_PAC_new; beta_2 = beta_2_new; beta_3 = beta_3_new;
    if delta < tol, fprintf('Converged at iter %d.\n\n', iter); break; end
end

%% Final
fprintf('--- Consumption block final estimates ---\n');
for j = 1:length(names_free)
    fprintf('%-30s %12.4f %12.4f %8.2f\n', names_free{j}, b(j), se(j), tstat(j));
end
fprintf('chi = %.4f, omega = %.2f, R^2 = %.4f, N = %d, iters = %d\n', chi, omega_c, R2, n_ols, iter);

fprintf('\n--- vs wp1044 Table 3.5.2 ---\n');
fprintf('%-12s %12s %12s\n', 'Param', 'AU L2', 'wp1044 FR');
fprintf('%-12s %12.4f %12s\n', 'beta_0',   beta_0, '0.29');
fprintf('%-12s %12.4f %12s\n', 'beta_1',   beta_1, '0.17');
fprintf('%-12s %12.4f %12s\n', 'alpha_1',  alpha_1, '-1.15');
fprintf('%-12s %12.4f %12s\n', 'beta_PAC', beta_PAC, '?');
fprintf('%-12s %12.4f %12s\n', 'beta_2',   beta_2, '0.32');
fprintf('%-12s %12.4f %12s\n', 'beta_3',   beta_3, '-1.07');
fprintf('%-12s %12.4f %12s\n', 'R^2',      R2,     '0.95');

%% Save
out.block = 'Consumption (wp1044 Eq 35)';
out.beta_0 = beta_0; out.beta_1 = beta_1; out.alpha_1 = alpha_1;
out.beta_PAC = beta_PAC; out.beta_2 = beta_2; out.beta_3 = beta_3;
out.omega_c = omega_c; out.chi = chi;
out.coefs = b; out.se = se; out.tstat = tstat; out.names = {names_free};
out.R2 = R2; out.N = n_ols; out.n_iter = iter; out.history = history;
out.state_names = {state_names}; out.Phi = Phi;
out.converged = (delta < tol);
save(fullfile(projectdir, 'data', 'pac_blocks', 'results_consumption.mat'), '-struct', 'out');

fid = fopen(fullfile(projectdir, 'data', 'pac_blocks', 'results_consumption.txt'), 'w');
fprintf(fid, 'Consumption PAC iterative OLS (wp1044 Eq 35)\n');
fprintf(fid, 'Generated %s\n\n', datestr(now));
fprintf(fid, 'Aux VAR state: [%s], rho=%.4f\n\n', strjoin(state_names, ', '), max(abs(eig(Phi))));
for j = 1:length(names_free)
    fprintf(fid, '%-30s %12.4f %12.4f %8.2f\n', names_free{j}, b(j), se(j), tstat(j));
end
fprintf(fid, 'chi=%.4f, omega=%.2f, R^2=%.4f, N=%d, iters=%d\n', chi, omega_c, R2, n_ols, iter);
fprintf(fid, '\nwp1044 FR Table 3.5.2: b0=0.29, b1=0.17, b2=0.32, b3=-1.07, R^2=0.95\n');
fprintf(fid, 'wp1044 alpha_1 (from LR Eq 33): -1.15\n');
fclose(fid);

% HAC dump (deep-review M7.5): when AUSPAC_HAC_DUMP is set, save the FINAL
% design matrix + LHS so report_hac_tstats.m can re-run the inference with
% Newey-West SEs. Estimated VALUES are untouched; default output identical.
if ~isempty(getenv('AUSPAC_HAC_DUMP'))
    hacd = struct('X', X, 'y', LHS, 'names', {names_free}, ...
                  'block', 'Consumption PAC (final-iteration OLS)');
    save(fullfile(projectdir, 'data', 'pac_blocks', 'hac_dump_consumption.mat'), '-struct', 'hacd');
    fprintf('[HAC] dumped final X/y to hac_dump_consumption.mat\n');
end

% +1 PV-restriction test (audit C1, 2026-07-11): gated dump of the final
% restricted design (X, LHS) + the structural PV term whose coefficient is
% imposed at +1 (PV2_yH, subtracted from the LHS above). Consumed by
% report_pv_restriction_tests.m, which frees that coefficient and runs a
% Wald/LR test of H0: coef=1. Estimated VALUES above are untouched; default
% (AUSPAC_PV_DUMP unset) output is identical to before this change.
if ~isempty(getenv('AUSPAC_PV_DUMP'))
    pvd = struct('X', X, 'LHS_restricted', LHS, 'PV_term', PV2_yH, ...
                 'pv_name', 'PV^2(yH - ybar)', 'block', 'Consumption (pac_c)');
    save(fullfile(projectdir, 'data', 'pac_blocks', 'pv_dump_consumption.mat'), '-struct', 'pvd');
    fprintf('[PVTEST] dumped restricted X/LHS/PV term to pv_dump_consumption.mat\n');
end

% Bootstrap dump (audit C3, 2026-07-11): gated dump of every OBSERVED
% (non-generated) object the iterative outer loop uses, plus the first-stage
% VAR's fitted Phi and the RAW state_data it was estimated on, plus the
% loop's initial parameter values/tolerances. Consumed by
% report_bootstrap_ses.m together with pac_boot_iterate_consumption.m, which
% replicate this script's outer loop EXACTLY but with Phi/ZL_full swapped
% for a bootstrap-redrawn first-stage VAR, holding dln_c and every other
% column below fixed at these OBSERVED values -- i.e. only the
% generated-regressor (PV-term) channel is re-drawn, per audit finding 3.
% Estimated VALUES above are untouched; default (AUSPAC_BOOT_DUMP unset)
% output is identical to before this change.
if ~isempty(getenv('AUSPAC_BOOT_DUMP'))
    bootd = struct('dln_c', dln_c, 'ecm_lag', ecm_lag, 'Delta_y_bar_lag', Delta_y_bar_lag, ...
                   'HtM_term', HtM_term, 'impact_rate_gap', impact_rate_gap, ...
                   'd20q1', d20q1, 'd20q2', d20q2, 'd20q3', d20q3, 'd20q4', d20q4, ...
                   'nQ', L2.nQ, 'Phi', Phi, 'ZL_full', ZL_full, 'state_data', state_data_c, ...
                   'idx_yH', idx_yH, 'idx_i', idx_i, 'idx_pi', idx_pi, ...
                   'omega_c', omega_c, 'depth', depth, 'damping', damping, 'chi_max', chi_max, ...
                   'max_iter', max_iter, 'tol', tol, ...
                   'beta_0_init', beta_0_init0, 'beta_1_init', beta_1_init0, ...
                   'alpha_1_init', alpha_1_init0, 'beta_PAC_init', beta_PAC_init0, ...
                   'beta_2_init', beta_2_init0, 'beta_3_init', beta_3_init0, ...
                   'names_free', {names_free}, 'block', 'Consumption (pac_c)');
    save(fullfile(projectdir, 'data', 'pac_blocks', 'boot_dump_consumption.mat'), '-struct', 'bootd');
    fprintf('[BOOT] dumped first-stage VAR + fixed regressors to boot_dump_consumption.mat\n');
end

fprintf('\n=== Phase L2-C3 complete ===\n');

%% Helpers
function vq = align_q(src_col, src_dates, target_dates)
    nq = length(target_dates);
    vq = nan(nq, 1);
    for i = 1:nq
        m = find(year(src_dates) == year(target_dates(i)) & quarter(src_dates) == quarter(target_dates(i)), 1);
        if ~isempty(m), vq(i) = src_col(m); end
    end
end
function trend = hp_trend_local(y, lambda)
    y = y(:); n = length(y); trend = nan(n, 1);
    valid = find(~isnan(y)); if length(valid) < 4, return; end
    lo = valid(1); hi = valid(end); span = lo:hi; y_span = y(span);
    nm = isnan(y_span);
    if any(nm), idx = find(~nm); y_span = interp1(idx, y_span(idx), 1:length(y_span), 'linear')'; end
    n_span = length(y_span); e = ones(n_span, 1);
    D2 = spdiags([e, -2*e, e], 0:2, n_span-2, n_span);
    A = speye(n_span) + lambda * (D2' * D2);
    trend(span) = A \ y_span;
end

%% estimate_pac_business_inv_nm.m  --  audit fix #3 (2026-06-02)
%
% Re-estimate the BUSINESS-INVESTMENT PAC (wp1044 Eq 46) on the NON-MINING-MARKET
% non-dwelling business GFCF series the P3.6 composite leg `ln_ib_level_nm` is
% supposed to represent — NOT the TOTAL (mining-inclusive) au_gfcf_nondwelling the
% aggregate estimate_pac_business_inv.m was tested on (see INDUSTRY_SPLIT_AUDIT_2026-06-02.md #3).
%
% This is the SAME iterative-OLS PAC procedure as estimate_pac_business_inv.m with
% ONLY the LHS swapped to data/nonmining_investment_quarterly_cvm.csv (built from ABS
% 5204 T64 industry GFCF + 5625 disaggregation). It answers: does the non-mining series
% cointegrate / admit a valid chi root, or — like the aggregate — does it REJECT the PAC
% restriction (so the wp1044 Option-1 calibration is the right fallback for the clone too)?
%
% Run: cd data/pac_blocks; matlab -batch "run('estimate_pac_business_inv_nm.m')"

clear; clc;
fprintf('=== Audit #3: NON-MINING business-inv PAC (wp1044 Eq 46, ex-mining LHS) ===\n\n');

projectdir = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

%% Load
v2_path = fullfile(projectdir, 'data', 'l2_data_layer_v2.mat');
if isfile(v2_path)
    L2 = load(v2_path);
    fprintf('Using l2_data_layer_v2.mat (with exports, wacc r_KB)\n');
else
    L2 = load(fullfile(projectdir, 'data', 'l2_data_layer.mat'));
end
S = load(fullfile(projectdir, 'dynare', 'supply_data.mat'));
% ces_2026_calibration.mat NO LONGER EXISTS in the repo (staleness find 2026-08-02) -- hardcode the value the
% committed runs used: sigma = 0.5366 (estimate_pac_business_inv.m:51 comment 'AU = 0.5366'; model_facts sigma_nm).
C_ces = struct('sigma', 0.5366);
base = readtable(fullfile(projectdir, 'dataset.csv'));
ext  = readtable(fullfile(projectdir, 'data', 'extended_dataset.csv'));

sigma_ces = C_ces.sigma;
fprintf('sigma_ces: %.4f\n', sigma_ces);

%% LHS -- NON-MINING-MARKET non-dwelling business GFCF (audit #3 series)
NM = readtable(fullfile(projectdir, 'data', 'nonmining_investment_quarterly_cvm.csv'));
nm_dates = datetime(NM.date);
au_ib = align_q(NM.nm_gfcf_cvm_q, nm_dates, L2.dates);
fprintf('LHS = non-mining-market GFCF (5204 T64 + 5625 disaggregation): %d aligned obs\n', sum(~isnan(au_ib)));
log_ib = log(au_ib);
dln_ib = [NaN; diff(log_ib)] * 100;

%% I*_B target
log_ib_trend = hp_trend_local(log_ib, 1600);
ib_log_gap = (log_ib - log_ib_trend) * 100;
ib_target_minus_actual = -ib_log_gap;

%% q_hat / q_bar (market VA gap), r_KB user cost, Delta df gap -- identical to aggregate spec
log_q = S.q_market_lvl;
log_q_trend = hp_trend_local(log_q, 1600);
Delta_q = [NaN; diff(log_q)] * 100;
Delta_q_bar = hp_trend_local(Delta_q, 1600);

if isfield(L2, 'r_KB_wacc')
    Delta_log_r_KB     = L2.Delta_log_r_KB_wacc;
    Delta_log_r_KB_bar = L2.Delta_log_r_KB_wacc_bar;
    fprintf('Using r_KB_wacc\n');
else
    delta_q = S.delta_q;
    ext_dates = datetime(ext.date);
    i_10y_full = align_q(ext.au_i10, ext_dates, L2.dates);
    piQ = L2.piQ;
    r_KB = (i_10y_full / 4) + delta_q - piQ / 100;
    Delta_log_r_KB = [NaN; diff(log(max(r_KB, 1e-6)))] * 100;
    Delta_log_r_KB_bar = hp_trend_local(Delta_log_r_KB, 1600);
end

if isfield(L2, 'Delta_df_full')
    Delta_df = L2.Delta_df_full; Delta_df_bar = L2.Delta_df_bar_full;
else
    Delta_df = L2.Delta_df;      Delta_df_bar = L2.Delta_df_bar;
end
Delta_df_gap = Delta_df - Delta_df_bar;
% EVIDENCE RUN 2026-08-02 (register 1.-4 sub-item): the model now applies b3_ib to the REALIZED
% identity LEVEL gap (yhat_nm_resid/w_qn_nm), whose data counterpart is the measured market VA
% level gap. Swap the SR regressor from the Ddf GROWTH gap to this LEVEL gap.
q_level_gap = (log_q - log_q_trend) * 100;
d20q1 = L2.del_20Q1; d20q2 = L2.del_20Q2; d20q3 = L2.del_20Q3;

%% Aux VAR (belief) -- identical
[Phi, state_names, ZL_full, ~, n_var] = build_block_var('ib', L2, base, 1:L2.nQ);
idx_rKB  = find(strcmp(state_names, 'r_KB_gap'));
idx_qhat = find(strcmp(state_names, 'q_hat'));
fprintf('Aux VAR: %d obs, state [%s], Phi rho=%.4f\n\n', n_var, strjoin(state_names, ', '), max(abs(eig(Phi))));

%% Iterative OLS (identical procedure)
omega = 0.35; beta_0 = 0.096; beta_lags = [0.33; 0.11]; beta_3 = 0.69; sigma = sigma_ces;
max_iter = 50; tol = 1e-4; history = []; depth = 2; damping = 0.5; chi_max = 0.85;
for iter = 1:max_iter
    chi = solve_pac_chi_exact(beta_lags, omega, depth);
    chi = max(0, min(chi_max, chi));
    PV_q_hat   = compute_pv_term(Phi, chi, idx_qhat, ZL_full, 1);
    PV_rKB_hat = compute_pv_term(Phi, chi, idx_rKB, ZL_full, 1);
    sum_b = sum(beta_lags); derived_coef = 1 - sum_b - omega;
    LHS = dln_ib - PV_q_hat - lag1(Delta_q_bar) ...
                 + sigma * PV_rKB_hat + sigma * lag1(Delta_log_r_KB_bar) ...
                 - derived_coef * lag1(Delta_log_r_KB_bar) ...
                 - derived_coef * lag1(Delta_q_bar);
    X = [ones(L2.nQ, 1), lag1(ib_target_minus_actual), ...
         lag1(dln_ib), lagn(dln_ib, 2), q_level_gap, d20q1, d20q2, d20q3];
    names_free = {'(intercept)', 'beta_0 (ECM I*_B-I_B lag)', 'beta_1 (Dlog I_B lag)', ...
                  'beta_2 (Dlog I_B lag2)', 'beta_3 (q LEVEL gap)', 'd_20Q1', 'd_20Q2', 'd_20Q3'};
    [b, se, tstat, R2, ~, n_ols] = ols_with_se(X, LHS);
    beta_0_new = max(0.005, min(0.80, damping * b(2) + (1-damping) * beta_0));
    beta_lags_new = [max(0.01, min(0.60, damping * b(3) + (1-damping) * beta_lags(1)));
                     max(-0.20, min(0.50, damping * b(4) + (1-damping) * beta_lags(2)))];
    beta_3_new = damping * b(5) + (1-damping) * beta_3;
    delta = norm([beta_0_new - beta_0; beta_lags_new - beta_lags; beta_3_new - beta_3]);
    history(iter, :) = [iter, beta_0_new, beta_lags_new', beta_3_new, chi, R2, delta];
    fprintf('iter %2d: b0=%.4f, b1=%.4f, b2=%.4f, b3=%.4f, chi=%.4f, R^2=%.3f, ||d||=%.5f\n', ...
        iter, beta_0_new, beta_lags_new(1), beta_lags_new(2), beta_3_new, chi, R2, delta);
    beta_0 = beta_0_new; beta_lags = beta_lags_new; beta_3 = beta_3_new;
    if delta < tol, fprintf('Converged at iter %d.\n\n', iter); break; end
end

%% Report
fprintf('--- NON-MINING business inv block final ---\n');
for j = 1:length(names_free)
    fprintf('%-30s %12.4f %12.4f %8.2f\n', names_free{j}, b(j), se(j), tstat(j));
end
fprintf('chi = %.4f, omega = %.2f, R^2 = %.4f, N = %d, sigma = %.3f\n', chi, omega, R2, n_ols, sigma);
fprintf('\nvs aggregate (estimate_pac_business_inv.m): R^2~0.09, beta_3 insig, no valid chi root -> wp1044 Option-1.\n');
valid_chi = (chi > 0) && (chi < chi_max);
beta3_sig = abs(tstat(5)) > 1.96;
if R2 < 0.30 || ~beta3_sig
    fprintf('VERDICT: non-mining REJECTS the PAC restriction (R^2=%.3f, beta_3 t=%.2f) -> wp1044 Option-1\n', R2, tstat(5));
    fprintf('  calibration is the correct fallback for the _nm clone too; provenance now tested on the\n');
    fprintf('  RIGHT (ex-mining) series. .mod coefficients UNCHANGED.\n');
else
    fprintf('VERDICT: non-mining ADMITS a valid PAC fit (R^2=%.3f, beta_3 t=%.2f, chi=%.4f) -> candidate\n', R2, tstat(5), chi);
    fprintf('  sector-specific writeback; this would require regenerating h_pac_ib_nm (HIGH RISK) — GATE first.\n');
end

%% Save
out.block = 'NON-MINING business inv (wp1044 Eq 46, ex-mining LHS, audit #3)';
out.beta_0 = beta_0; out.beta_lags = beta_lags; out.beta_3 = beta_3;
out.omega = omega; out.chi = chi; out.sigma = sigma;
out.coefs = b; out.se = se; out.tstat = tstat; out.names = {names_free};
out.R2 = R2; out.N = n_ols; out.n_iter = iter; out.history = history;
out.state_names = {state_names}; out.Phi = Phi; out.converged = (delta < tol);
out.lhs_source = 'data/nonmining_investment_quarterly_cvm.csv (ABS 5204 T64 non-mining-market + 5625 disagg)';
save(fullfile('/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/477db416-5e95-4227-a260-1e4ab371f049/scratchpad/b3ib_est','b3ib_levelgap_results.mat'), '-struct', 'out');

fid = fopen(fullfile('/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/477db416-5e95-4227-a260-1e4ab371f049/scratchpad/b3ib_est','b3ib_levelgap_results.txt'), 'w');
fprintf(fid, 'NON-MINING business inv PAC iterative OLS (wp1044 Eq 46; audit #3 ex-mining LHS)\n');
fprintf(fid, 'LHS: non-mining-market non-dwelling GFCF (5204 T64 + 5625 disaggregation)\n');
fprintf(fid, 'Generated %s\n\n', datestr(now));
for j = 1:length(names_free)
    fprintf(fid, '%-30s %12.4f %12.4f %8.2f\n', names_free{j}, b(j), se(j), tstat(j));
end
fprintf(fid, 'chi=%.4f, R^2=%.4f, N=%d, sigma=%.4f\n', chi, R2, n_ols, sigma);
fprintf(fid, '\nAggregate (total GFCF): R^2~0.09, beta_3 insig, no valid chi root.\n');
if R2 < 0.30 || ~beta3_sig
    fprintf(fid, 'VERDICT: non-mining REJECTS too -> wp1044 Option-1 calibration is the correct fallback\n');
    fprintf(fid, '  for the _nm clone (now validated on the ex-mining series). .mod coefficients UNCHANGED.\n');
else
    fprintf(fid, 'VERDICT: non-mining admits a valid fit -> candidate sector writeback (GATE h_pac regen first).\n');
end
fclose(fid);

% +1 PV-restriction test (audit C1, 2026-07-11): gated dump of the final
% restricted design (X, LHS) + the structural demand PV term whose
% coefficient is imposed at +1 (PV_q_hat, subtracted from the LHS above; the
% separately-calibrated -sigma user-cost leg PV_rKB_hat is untouched/still
% imposed -- it is not the +1 restriction under test). Consumed by
% report_pv_restriction_tests.m. Estimated VALUES above are untouched;
% default (AUSPAC_PV_DUMP unset) output is identical to before this change.
if ~isempty(getenv('AUSPAC_PV_DUMP'))
    pvd = struct('X', X, 'LHS_restricted', LHS, 'PV_term', PV_q_hat, ...
                 'pv_name', 'PV(q_hat)', 'block', 'Business investment, non-mining (pac_ib_nm)');
    save(fullfile('/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/477db416-5e95-4227-a260-1e4ab371f049/scratchpad/b3ib_est', 'pv_dump.mat'), '-struct', 'pvd');
    fprintf('[PVTEST] dumped restricted X/LHS/PV term to pv_dump_business_inv_nm.mat\n');
end

fprintf('\nWrote b3ib_levelgap_results.{mat,txt}\n=== done ===\n');

%% Helpers (identical to estimate_pac_business_inv.m)
function vq = align_q(src_col, src_dates, target_dates)
    nq = length(target_dates); vq = nan(nq, 1);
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

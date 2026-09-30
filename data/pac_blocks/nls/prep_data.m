%% prep_data.m -- Data prep for pac.estimate.nls robustness exercise.
%
% Replicates (verbatim logic, no `clear`) the data construction AND the
% hand-rolled iterative-OLS loops of the three core PAC estimators
%   data/pac_blocks/estimate_pac_consumption.m
%   data/pac_blocks/estimate_pac_employment.m
%   data/pac_blocks/estimate_pac_housing_inv.m
% then dumps, per block, everything the Dynare pac.estimate harness needs:
%   z (host level, pp), x (ECM target level, pp), the PV regressors evaluated
%   at the hand-converged chi, the extra regressors, dummies, the valid-sample
%   range, AR(1) coefficients for the target-growth auxiliary equation, and
%   the hand-OLS reference estimates (harness-validation anchor).
%
% Outputs: prep_consumption.mat, prep_employment.mat, prep_housing.mat
% (in this directory). Read-only wrt the rest of the repo.

projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..', '..');
outdir     = fileparts(mfilename('fullpath'));
addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(fullfile(projectdir, 'data', 'pac_blocks', 'matlab_io'));

L2   = load(fullfile(projectdir, 'data', 'l2_data_layer.mat'));
l2_time_integrity(L2);   % refuse a scrambled/displaced L2 vintage (data/pac_helpers/l2_time_integrity.m; 2026-08-11)
base = readtable(fullfile(projectdir, 'dataset.csv'));
ext  = readtable(fullfile(projectdir, 'data', 'extended_dataset.csv'));

fprintf('=== NLS robustness prep: replicating hand estimators ===\n\n');

%% ================= CONSUMPTION (estimate_pac_consumption.m) =================
fprintf('--- Consumption ---\n');
[yq_c, v_c] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 87);
abs_c = nan(numel(L2.dates),1);
lk = year(L2.dates)*4 + quarter(L2.dates);
for ii=1:numel(L2.dates), m=find(yq_c==lk(ii),1); if ~isempty(m), abs_c(ii)=v_c(m); end; end
lc       = log(abs_c);
dln_c    = [NaN; diff(lc)] * 100;
log_c_pp = lc * 100;

lc_trend      = hp_trend_local(lc, 1600);
real_rate_gap = L2.r_LH - (L2.i_au_trend - L2.pi_au_trend * 4);
y_33          = (lc - lc_trend) * 100;
v33           = ~any(isnan([y_33, real_rate_gap]), 2);
X33           = [ones(sum(v33),1), real_rate_gap(v33)];
b33           = (X33' * X33) \ (X33' * y_33(v33));
c_star        = lc_trend * 100 + b33(1) + b33(2) * real_rate_gap;

ecm_lag = lag1(c_star - log_c_pp);
r_LH  = L2.r_LH;
y_H_gap_pp    = L2.y_H_minus_y_bar;
Delta_y_H_gap = [NaN; diff(y_H_gap_pp)];
y_tilde  = L2.y_tilde;
HtM_term = Delta_y_H_gap - y_tilde;
r_LH_trend       = hp_trend_local(r_LH, 1600);
Delta_r_LH       = [NaN; diff(r_LH)];
Delta_r_LH_trend = [NaN; diff(r_LH_trend)];
impact_rate_gap  = Delta_r_LH - Delta_r_LH_trend;
Delta_y_bar_lag  = lag1(y_tilde);
d20q1 = L2.del_20Q1; d20q2 = L2.del_20Q2; d20q3 = L2.del_20Q3; d20q4 = L2.del_20Q4;

[Phi, state_names, ZL_full, ~, ~] = build_block_var('c', L2, base, 1:L2.nQ);
idx_yH = find(strcmp(state_names, 'yH_gap'));
idx_pi = find(strcmp(state_names, 'pi_gap'));
idx_i  = find(strcmp(state_names, 'i_gap'));

% --- hand iterative OLS loop (verbatim) ---
omega_c = 0.00;
beta_0 = 0.29;   beta_1 = 0.17;
alpha_1 = -1.15; beta_PAC = 0.85;
beta_2 = 0.32;   beta_3 = -1.07;
max_iter = 50; tol = 1e-4; depth = 1; damping = 0.5; chi_max = 0.85;
for iter = 1:max_iter
    chi = solve_pac_chi_exact([beta_1], omega_c, depth);
    chi = min(chi, chi_max); chi = max(chi, 0);
    PV2_yH  = compute_pv_term(Phi, chi, idx_yH, ZL_full, 2);
    PV_i    = compute_pv_term(Phi, chi, idx_i,  ZL_full, 1);
    PV_pi   = compute_pv_term(Phi, chi, idx_pi, ZL_full, 1);
    PV_rLH_gap = PV_i - PV_pi;
    LHS = dln_c - PV2_yH;
    X = [ones(L2.nQ, 1), ecm_lag, lag1(dln_c), PV_rLH_gap, ...
         Delta_y_bar_lag, HtM_term, impact_rate_gap, ...
         d20q1, d20q2, d20q3, d20q4];
    [b, se, tstat, R2, ~, n_ols] = ols_with_se(X, LHS);
    b1_proposed  = damping * b(3) + (1 - damping) * beta_1;
    beta_1_new   = max(0.01, min(0.50, b1_proposed));
    beta_0_new   = max(0.01, min(0.80, damping * b(2) + (1 - damping) * beta_0));
    alpha_1_new  = damping * b(4) + (1 - damping) * alpha_1;
    beta_PAC_new = damping * b(5) + (1 - damping) * beta_PAC;
    beta_2_new   = damping * b(6) + (1 - damping) * beta_2;
    beta_3_new   = damping * b(7) + (1 - damping) * beta_3;
    delta = norm([beta_0_new-beta_0, beta_1_new-beta_1, alpha_1_new-alpha_1, ...
                  beta_PAC_new-beta_PAC, beta_2_new-beta_2, beta_3_new-beta_3]);
    beta_0 = beta_0_new; beta_1 = beta_1_new; alpha_1 = alpha_1_new;
    beta_PAC = beta_PAC_new; beta_2 = beta_2_new; beta_3 = beta_3_new;
    if delta < tol, break; end
end
fprintf('hand loop: %d iters, chi=%.4f, b0=%.4f, b1(raw OLS)=%.4f, R2=%.4f, N=%d\n', ...
    iter, chi, b(2), b(3), R2, n_ols);
assert(abs(b(2)-0.2006) < 5e-3, 'consumption b0 drifted from reference 0.2006');
assert(abs(b(3)-(-0.1197)) < 5e-3, 'consumption b1 raw drifted from reference -0.1197');

valid = ~any(isnan([X, LHS]), 2);
[rs, re, ncontig] = contiguous_range(valid, L2.dates);
fprintf('valid N=%d, contiguous %s..%s (N=%d)\n', sum(valid), rs, re, ncontig);

% AR(1) for target growth (aux VAR equation of the Dynare cast)
[c_x, rho_x] = fit_ar1(c_star);
fprintf('target growth AR(1): const=%.4f rho=%.4f\n\n', c_x, rho_x);

C = struct();
C.dates0 = '1990Q1'; C.nQ = L2.nQ;
C.z = log_c_pp; C.x = c_star;
C.pv2yh = PV2_yH; C.pvrlh = PV_rLH_gap;
C.dybar = Delta_y_bar_lag; C.htm = HtM_term; C.imp = impact_rate_gap;
C.d20q1 = d20q1; C.d20q2 = d20q2; C.d20q3 = d20q3; C.d20q4 = d20q4;
C.range_start = rs; C.range_end = re;
C.c_x = c_x; C.rho_x = rho_x; C.chi_hand = chi;
C.hand_b = b; C.hand_se = se; C.hand_R2 = R2; C.hand_N = n_ols;
C.hand_names = {'(intercept)','beta_0','beta_1','alpha_1','beta_PAC','beta_2','beta_3','d_20Q1','d_20Q2','d_20Q3','d_20Q4'};
save(fullfile(outdir, 'prep_consumption.mat'), '-struct', 'C');

%% ================= EMPLOYMENT (estimate_pac_employment.m) =================
fprintf('--- Employment ---\n');
ext_dates   = datetime(ext.date);
au_emp_full = align_q(ext.au_employment, ext_dates, L2.dates);
log_emp     = log(au_emp_full);
dlog_emp    = [NaN; diff(log_emp)] * 100;
Delta_n_S   = dlog_emp;
emp_trend        = hp_trend_local(log_emp, 1600);
n_S_minus_target = (log_emp - emp_trend) * 100;
n_S_target_gap   = -n_S_minus_target;
Delta_n_bar = hp_trend_local(Delta_n_S, 1600);
Delta_q_hat = L2.Delta_q_hat;
d_20Q2 = L2.del_20Q2; d_20Q3 = L2.del_20Q3;

[Phi_n, state_names_n, ZL_full_n, ~, ~] = build_block_var('n', L2, base, 1:L2.nQ);
idx_n_hat = find(strcmp(state_names_n, 'n_hat_S'));

omega = 0.34;
beta_0 = 0.07;
beta_lags = [0.44; 0.12; 0.12];
beta_4 = 0.13;
max_iter = 50; tol = 1e-4; depth = 3;
for iter = 1:max_iter
    chi_n = solve_pac_chi_exact(beta_lags, omega, depth);
    PV_gap   = compute_pv_term(Phi_n, chi_n, idx_n_hat, ZL_full_n, 1);
    PV_trend = omega * lag1(Delta_n_bar);
    sum_b = sum(beta_lags);
    derived_coef = 1 - sum_b - omega;
    LHS = Delta_n_S - PV_gap - PV_trend - derived_coef * lag1(Delta_n_bar);
    X = [ones(L2.nQ, 1), lag1(n_S_target_gap), ...
         lag1(Delta_n_S), lagn(Delta_n_S, 2), lagn(Delta_n_S, 3), ...
         Delta_q_hat, d_20Q2, d_20Q3];
    [b, se, tstat, R2, ~, n_ols] = ols_with_se(X, LHS);
    beta_0_new = b(2); beta_lags_new = b(3:5); beta_4_new = b(6);
    delta = norm([beta_0_new - beta_0; beta_lags_new - beta_lags; beta_4_new - beta_4]);
    beta_0 = beta_0_new; beta_lags = beta_lags_new; beta_4 = beta_4_new;
    if delta < tol, break; end
end
fprintf('hand loop: %d iters, chi=%.4f, b0=%.4f, b1=%.4f, R2=%.4f, N=%d\n', ...
    iter, chi_n, b(2), b(3), R2, n_ols);
assert(abs(b(2)-0.5034) < 5e-3, 'employment b0 drifted from reference 0.5034');
assert(abs(b(3)-0.2391) < 5e-3, 'employment b1 drifted from reference 0.2391');

valid = ~any(isnan([X, LHS]), 2);
[rs, re, ncontig] = contiguous_range(valid, L2.dates);
fprintf('valid N=%d, contiguous %s..%s (N=%d)\n', sum(valid), rs, re, ncontig);

x_n = emp_trend * 100;   % ECM target level (pp): x - z = n_S_target_gap
[c_xn, rho_xn] = fit_ar1(x_n);
fprintf('target growth AR(1): const=%.4f rho=%.4f\n\n', c_xn, rho_xn);

E = struct();
E.dates0 = '1990Q1'; E.nQ = L2.nQ;
E.z = log_emp * 100; E.x = x_n;
E.pvgap = PV_gap;                      % calibrated coef-1 regressor (at hand chi)
E.dq = Delta_q_hat;
E.d20q2 = d_20Q2; E.d20q3 = d_20Q3;
E.range_start = rs; E.range_end = re;
E.c_x = c_xn; E.rho_x = rho_xn; E.chi_hand = chi_n; E.omega = omega;
E.hand_b = b; E.hand_se = se; E.hand_R2 = R2; E.hand_N = n_ols;
E.hand_names = {'(intercept)','beta_0','beta_1','beta_2','beta_3','beta_4','d_20Q2','d_20Q3'};
save(fullfile(outdir, 'prep_employment.mat'), '-struct', 'E');

%% ================= HOUSING INV (estimate_pac_housing_inv.m) =================
fprintf('--- Housing investment ---\n');
v2_path = fullfile(projectdir, 'data', 'l2_data_layer_v2.mat');
if isfile(v2_path), L2h = load(v2_path); else, L2h = load(fullfile(projectdir, 'data', 'l2_data_layer.mat')); end

[yq_ih, v_ih] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 91);
au_ih = nan(numel(L2h.dates),1);
lk = year(L2h.dates)*4 + quarter(L2h.dates);
for ii=1:numel(L2h.dates), m=find(yq_ih==lk(ii),1); if ~isempty(m), au_ih(ii)=v_ih(m); end; end
log_ih = log(au_ih);
dln_ih = [NaN; diff(log_ih)] * 100;
log_ih_trend = hp_trend_local(log_ih, 1600);
ih_log_gap = (log_ih - log_ih_trend) * 100;
ih_target_minus_actual = -ih_log_gap;
Delta_log_IH_bar = hp_trend_local(dln_ih, 1600);
S = load(fullfile(projectdir, 'archive', 'supply_data.mat'));
dlog_y = [NaN; diff(S.q_total_lvl)] * 100;
y_tilde_h = L2h.y_tilde;
Delta_y_minus_tilde = dlog_y - y_tilde_h;
d20q1 = L2h.del_20Q1; d20q2 = L2h.del_20Q2; d20q3 = L2h.del_20Q3; d21q2 = L2h.del_21Q2;
if isfield(L2h, 'p_SH') && isfield(L2h, 'p_IH')
    rel_price = log(L2h.p_SH) - log(L2h.p_IH);
    price_spread = lagn(rel_price, 1) - lagn(rel_price, 5);
else
    price_spread = nan(L2h.nQ, 1);
end

[Phi_h, state_names_h, ZL_full_h, ~, ~] = build_block_var('ih', L2h, base, 1:L2h.nQ);
idx_IH = find(strcmp(state_names_h, 'IH_gap'));

omega_h = 0.05;
beta_0 = 0.12; beta_1 = 0.18; beta_2 = 0.50;
max_iter = 50; tol = 1e-4; depth = 1; damping = 0.5; chi_max = 0.85;
for iter = 1:max_iter
    chi_h = solve_pac_chi_exact([beta_1], omega_h, depth);
    chi_h = max(0, min(chi_max, chi_h));
    PV_IH_gap   = compute_pv_term(Phi_h, chi_h, idx_IH, ZL_full_h, 1);
    PV_IH_trend = lag1(Delta_log_IH_bar);
    derived_coef = 1 - beta_1 - omega_h;
    LHS = dln_ih - PV_IH_gap + PV_IH_trend - derived_coef * Delta_log_IH_bar;
    X = [ones(L2h.nQ, 1), lag1(ih_target_minus_actual), lag1(dln_ih), ...
         Delta_y_minus_tilde, price_spread, ...
         d20q1, d20q2, d20q3, d21q2];
    [b, se, tstat, R2, ~, n_ols] = ols_with_se(X, LHS);
    beta_0_new = max(0.01, min(0.80, damping * b(2) + (1-damping) * beta_0));
    beta_1_new = max(0.01, min(0.50, damping * b(3) + (1-damping) * beta_1));
    beta_2_new = damping * b(4) + (1-damping) * beta_2;
    if iter == 1, beta_3 = 0.05; end
    beta_3_new = damping * b(5) + (1-damping) * beta_3;
    delta = norm([beta_0_new - beta_0, beta_1_new - beta_1, beta_2_new - beta_2, beta_3_new - beta_3]);
    beta_0 = beta_0_new; beta_1 = beta_1_new; beta_2 = beta_2_new; beta_3 = beta_3_new;
    if delta < tol, break; end
end
fprintf('hand loop: %d iters, chi=%.4f, b0=%.4f, b1=%.4f, R2=%.4f, N=%d\n', ...
    iter, chi_h, b(2), b(3), R2, n_ols);
assert(abs(b(2)-0.2974) < 5e-3, 'housing b0 drifted from reference 0.2974');
assert(abs(b(3)-0.0609) < 5e-3, 'housing b1 drifted from reference 0.0609');

valid = ~any(isnan([X, LHS]), 2);
[rs, re, ncontig] = contiguous_range(valid, L2h.dates);
fprintf('valid N=%d, contiguous %s..%s (N=%d)\n', sum(valid), rs, re, ncontig);

x_h = log_ih_trend * 100;
[c_xh, rho_xh] = fit_ar1(x_h);
fprintf('target growth AR(1): const=%.4f rho=%.4f\n\n', c_xh, rho_xh);

H = struct();
H.dates0 = '1990Q1'; H.nQ = L2h.nQ;
H.z = log_ih * 100; H.x = x_h;
H.pvcal = PV_IH_gap - PV_IH_trend;     % calibrated coef-1 regressor (wp1044: +PV_gap - PV_trend), at hand chi
H.dyg = Delta_y_minus_tilde; H.spread = price_spread;
H.d20q1 = d20q1; H.d20q2 = d20q2; H.d20q3 = d20q3; H.d21q2 = d21q2;
H.range_start = rs; H.range_end = re;
H.c_x = c_xh; H.rho_x = rho_xh; H.chi_hand = chi_h; H.omega = omega_h;
H.hand_b = b; H.hand_se = se; H.hand_R2 = R2; H.hand_N = n_ols;
H.hand_names = {'(intercept)','beta_0','beta_1','beta_2','beta_3_spread','d_20Q1','d_20Q2','d_20Q3','d_21Q2'};
save(fullfile(outdir, 'prep_housing.mat'), '-struct', 'H');

fprintf('=== prep complete: 3 mats written to %s ===\n', outdir);

%% Helpers
function [rs, re, n] = contiguous_range(valid, dts)
    % longest contiguous run of valid rows -> date strings 'YYYYQn'
    v = valid(:)'; d = [0, v, 0];
    starts = find(diff(d) == 1); ends = find(diff(d) == -1) - 1;
    [n, k] = max(ends - starts + 1);
    i0 = starts(k); i1 = ends(k);
    rs = sprintf('%dQ%d', year(dts(i0)), quarter(dts(i0)));
    re = sprintf('%dQ%d', year(dts(i1)), quarter(dts(i1)));
end

function [c0, rho] = fit_ar1(xlev)
    dx = [NaN; diff(xlev(:))];
    y = dx(2:end); xl = dx(1:end-1);
    ok = ~isnan(y) & ~isnan(xl);
    bb = [ones(sum(ok),1), xl(ok)] \ y(ok);
    c0 = bb(1); rho = bb(2);
end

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

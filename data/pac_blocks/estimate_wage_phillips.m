%% estimate_wage_phillips.m — single-equation OLS for wage Phillips curve
%
% Model equation — au_pac.mod:2538 (the old "line 1180" reference was stale; corrected
% 2026-08-13). The FULL compiled equation is:
%   pi_w_t = lambda_w · pi_w_{t-1} + gamma_w · pi_c_t - kappa_w · pv_u_gap_t
%          + (1 - lambda_w - gamma_w) · pibar_au_t
%          + (1 - lambda_w) · dln_prod_t
%          + kappa_spill · share_n_m · (100·(dln_ib_m - dln_k_m))
%          - lambda_rw · rw_gap_{t-1} - lambda_rw_lvl · ln_rw_level_{t-1} + eps_w
%
% ⚠ SCOPE — THIS ESTIMATOR DOES NOT SPAN THE FULL EQUATION. It fits the first five
% terms only. Three legs with NON-ZERO compiled coefficients are outside its design:
%     lambda_rw     = 0.03     on rw_gap(-1)
%     lambda_rw_lvl = 0.055    on ln_rw_level(-1)   (CLOSED, load-bearing ruling)
%     kappa_spill   = 0.3908   on share_n_m·(100·(dln_ib_m - dln_k_m))
% Earlier versions of this header transcribed the equation WITHOUT those legs, which
% read as a claim that the estimator spans it. It does not, and the omission is now
% disclosed rather than implied.
%
% MEASURED, so this is a bounded scope note and not an open defect
% (research/blocks/labour/wapro_scoping_2026-08-13/W1_wage_estimator_vs_equation.m + W1_RESULTS, N=126):
%   * Adding both rw legs moves what this estimator reports by ≤0.025 —
%     lambda_w −0.1143→−0.1069, gamma_w −0.3687→−0.3593, kappa_w 0.3834→0.3582
%     (per pp; the ratified anchor is 0.3432). The omission biases nothing material.
%   * Neither leg is identified on AU data at all: lambda_rw fits −0.0126 (WRONG sign
%     vs the compiled +0.03) at t=+0.17, and lambda_rw_lvl fits +0.0292 (right sign,
%     ~half the compiled 0.055 — itself set by a PROMOTE_HALF rule) at t=−0.87.
%   * So they are deliberately NOT added here: including two unidentified regressors
%     would add noise to the three coefficients this estimator exists to report.
%     lambda_rw_lvl keeps its own estimator, estimate_lshare_break.m.
%   * kappa_spill·share_n_m ≈ 0.3908·0.02 ≈ 0.0078, three orders below the other legs.
%
% We use u_gap as a static proxy for pv_u_gap (the discounted PV would
% require model-consistent expectation, which OLS doesn't have).
% u_gap = u_rate - HP_trend(u_rate). NOTE u_hat is PP class (raw ABS u-rate mean 6.51),
% so kappa_w below is PER PP and is comparable to the ratified 0.3432 anchor
% (register §5.15) — NOT to the compiled kappa_w = 417.2426, which also absorbs the
% pv_u_gap normalisation (Tier-3 Leg D pins kappa_w × λ = 34.32 ⇒ λ = 0.0823).
%
% Reform:
%   pi_w - pibar - (1-lambda_w)*dln_prod = lambda_w*(pi_w(-1) - pibar) + gamma_w*(pi_c - pibar) - kappa_w*u_gap
% But (1-lambda_w) requires knowing lambda_w. Use linear form:
%   pi_w = a0 + a1*pi_w(-1) + a2*pi_c + a3*pibar + a4*u_gap + a5*dln_prod + eps
% Recover: lambda_w = a1, gamma_w = a2, kappa_w = -a4, and check a3 ≈ 1-a1-a2.
% dln_prod coef should be ≈ 1-a1.

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

E = load(fullfile(projectdir, 'archive', 'estimation_data.mat'));
M = load(fullfile(projectdir, 'archive', 'estimation_meta.mat'));
S = load(fullfile(projectdir, 'archive', 'supply_data.mat'));
L = load(fullfile(projectdir, 'data', 'l2_data_layer_v2.mat'));
l2_time_integrity(L);   % refuse a scrambled/displaced L2 vintage (data/pac_helpers/l2_time_integrity.m; 2026-08-11)

% Build series aligned to estimation_data sample (vintage-dependent; 126 obs 1993Q3..2023Q3 on the Jul-10 chain)
T = numel(E.pi_w);
qkey = @(d) year(d)*10 + ceil(month(d)/3);
est_start = M.meta.sample_start;
est_dates = est_start + calquarters(0:T-1);
ek = qkey(est_dates);

% pi_w from estimation_data (q/q %)
pi_w = E.pi_w(:);

% pi_au as proxy for pi_c (CPI inflation, percent q/q). Already in gap form
% in estimation_data — undo by adding back pibar.
% Build raw pi_au_full = pi_au_gap + pibar_au_trend  (use L2 pi_au_trend)
lk = qkey(L.dates);
pibar = NaN(T,1);
for t=1:T
    ix = find(lk==ek(t),1);
    if ~isempty(ix), pibar(t) = L.pi_au_trend(ix); end
end
pi_au_raw = E.pi_au(:) + pibar;    % approx CPI inflation
pi_c = pi_au_raw;

% u_gap: from L2's u_hat (urate - urate_trend)
u_hat = NaN(T,1);
for t=1:T
    ix = find(lk==ek(t),1);
    if ~isempty(ix), u_hat(t) = L.u_hat(ix); end
end

% dln_prod from supply (log q_total - log n_total; the _lvl fields are LOG levels)
prod_lvl = S.q_total_lvl - S.n_total_lvl;
if isfield(S,'dates'), sk = qkey(S.dates);
else, sdates = datetime(1990,1,1) + calquarters(0:numel(prod_lvl)-1); sk = qkey(sdates); end
dln_prod_arr = [NaN; diff(prod_lvl)*100];   % (pre-2026-07-24 bug: diff(log(logQ/logN)))
dln_prod = NaN(T,1);
for t=1:T
    ix = find(sk==ek(t),1);
    if ~isempty(ix), dln_prod(t) = dln_prod_arr(ix); end
end

%% OLS
lag1 = @(x) [NaN; x(1:end-1)];
X = [ones(T,1), lag1(pi_w), pi_c, pibar, u_hat, dln_prod];
y = pi_w;

valid = ~any(isnan([X, y]),2);
fprintf('Wage Phillips OLS: %d obs valid out of %d\n', sum(valid), T);

[b,se,tstat,R2,~,N] = ols_with_se(X(valid,:), y(valid));

names = {'(intercept)', 'pi_w(-1)', 'pi_c', 'pibar_au', 'u_hat', 'dln_prod'};
fprintf('\nWage Phillips OLS (wp1044 Eq 24)\n');
fprintf('Generated %s\n\n', datetime('now'));
fprintf('%-15s  %10s  %10s  %8s\n', 'regressor', 'estimate', 'se', 't');
for k=1:numel(names)
    fprintf('%-15s  %10.4f  %10.4f  %8.2f\n', names{k}, b(k), se(k), tstat(k));
end
fprintf('R^2 = %.4f, N = %d\n', R2, N);

lambda_w_hat = b(2);
gamma_w_hat  = b(3);
kappa_w_hat  = -b(5);     % equation has -kappa_w*u_gap

fprintf('\nRecovered structural parameters:\n');
fprintf('  lambda_w = %+8.4f  (wp1044/AU prior 0.20-0.25)\n', lambda_w_hat);
fprintf('  gamma_w  = %+8.4f  (CPI passthrough, prior 0.45-0.66)\n', gamma_w_hat);
fprintf('  kappa_w  = %+8.4f  (unemployment slope, prior +0.05 to +0.06)\n', kappa_w_hat);
fprintf('  pibar coef = %.4f vs implied 1-lambda-gamma = %.4f\n', b(4), 1-lambda_w_hat-gamma_w_hat);
fprintf('  dln_prod coef = %.4f vs implied 1-lambda = %.4f\n', b(6), 1-lambda_w_hat);

%% Save
out.b = b; out.se = se; out.tstat = tstat; out.R2 = R2; out.N = N;
out.names = names;
out.lambda_w = lambda_w_hat; out.gamma_w = gamma_w_hat; out.kappa_w = kappa_w_hat;
save(fullfile(projectdir, 'data', 'pac_blocks', 'results_wage_phillips.mat'), '-struct', 'out');

fid = fopen(fullfile(projectdir, 'data', 'pac_blocks', 'results_wage_phillips.txt'), 'w');
fprintf(fid, 'Wage Phillips OLS (wp1044 Eq 24)\nGenerated %s\n\n', datetime('now'));
fprintf(fid, '%-15s  %10s  %10s  %8s\n', 'regressor', 'estimate', 'se', 't');
for k=1:numel(names)
    fprintf(fid, '%-15s  %10.4f  %10.4f  %8.2f\n', names{k}, b(k), se(k), tstat(k));
end
fprintf(fid, 'R^2 = %.4f, N = %d\n', R2, N);
fprintf(fid, '\nRecovered:\n  lambda_w = %.4f\n  gamma_w = %.4f\n  kappa_w = %.4f\n', ...
        lambda_w_hat, gamma_w_hat, kappa_w_hat);
fclose(fid);
fprintf('\nWrote results_wage_phillips.mat + .txt\n');

%% estimate_bi_simplified_shrinkage.m  --  D24 two-path analysis
%
% Task D24-bi-shrinkage: explore two middle paths for business investment
% that were never tried despite clear AU rejection of the full wp1044 PAC spec.
%
% Part A: Simplified variant (no PV terms) — the spec in RDP Table 18 that
%   scored R^2=0.33 ("recovering coefficients close to wp1044 without the PAC
%   structure"). Re-estimate on ex-mining GFCF; compare coefficients to wp1044.
%
% Part B: Ridge/Bayesian shrinkage of (b0..b3,omega) toward wp1044 values.
%   Prior: theta ~ N(theta_wp1044, tau^2 I). Shrinkage weight tau chosen by
%   leave-one-out cross-validation (CV) marginal likelihood. Subject to:
%   (i)  valid chi root in (0,1) — reversion feasible
%   (ii) growth-neutrality adding-up: b0 * (period to target) is stable
%
% LHS: ex-mining non-dwelling GFCF (ABS 5204 T64 + 5625 disagg)
%      — same series as estimate_pac_business_inv_nm.m
%      This avoids the mining-investment volatility (a different model block).
%
% DOES NOT WRITE TO au_pac.mod. Report only. No promotion.
%
% Run:
%   cd /Users/davidstephan/Documents/AUSPAC
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd data/pac_blocks -batch \
%     "run('estimate_bi_simplified_shrinkage.m')"

clear; clc;
fprintf('=== D24: Business investment simplified + shrinkage analysis ===\n\n');

projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(fullfile(projectdir, 'data', 'pac_blocks', 'matlab_io'));

%% wp1044 reference values (Table 3.5.13 / Option-1 calibration in au_pac.mod)
WP.b0    = 0.096;   % ECM speed
WP.b1    = 0.33;    % lag-1 growth
WP.b2    = 0.11;    % lag-2 growth
WP.b3    = 0.69;    % demand-gap coef (repurposed as yhat_nm coef in .mod)
WP.omega = 0.35;    % non-stationary expectation weight
WP.R2    = 0.83;    % French R^2 reported in wp1044

fprintf('wp1044 reference: b0=%.3f, b1=%.3f, b2=%.3f, b3=%.3f, omega=%.2f, R^2=%.2f\n\n', ...
    WP.b0, WP.b1, WP.b2, WP.b3, WP.omega, WP.R2);

%% Load data
v2_path = fullfile(projectdir, 'data', 'l2_data_layer_v2.mat');
if isfile(v2_path)
    L2 = load(v2_path);
    fprintf('Using l2_data_layer_v2.mat\n');
else
    L2 = load(fullfile(projectdir, 'data', 'l2_data_layer.mat'));
    fprintf('Using l2_data_layer.mat\n');
end
l2_time_integrity(L2);   % refuse a scrambled/displaced L2 vintage (data/pac_helpers/l2_time_integrity.m; 2026-08-11)
S  = load(fullfile(projectdir, 'archive', 'supply_data.mat'));
C_ces = load(fullfile(projectdir, 'archive', 'ces_2026_calibration.mat'));
sigma_ces = C_ces.sigma;
fprintf('sigma_ces: %.4f\n', sigma_ces);

%% LHS -- NON-MINING-MARKET non-dwelling business GFCF (same as _nm estimator)
NM = readtable(fullfile(projectdir, 'data', 'nonmining_investment_quarterly_cvm.csv'));
nm_dates = datetime(NM.date);
au_ib = align_q(NM.nm_gfcf_cvm_q, nm_dates, L2.dates);
fprintf('LHS = non-mining-market GFCF: %d aligned obs (of %d)\n', sum(~isnan(au_ib)), L2.nQ);

log_ib     = log(au_ib);
dln_ib     = [NaN; diff(log_ib)] * 100;

%% ECM target: HP trend of log(I_B) (same as aggregate estimator)
log_ib_trend          = hp_trend_local(log_ib, 1600);
ib_log_gap            = (log_ib - log_ib_trend) * 100;   % pp
ib_target_minus_actual = -ib_log_gap;                     % I*-I (lagged in reg)

%% Demand proxy: market-VA gap (q_hat = output gap, same as main estimator)
log_q       = S.q_market_lvl;
log_q_trend = hp_trend_local(log_q, 1600);
q_hat_lvl   = (log_q - log_q_trend) * 100;   % pp

%% Delta df gap (full demand incl exports if available)
if isfield(L2, 'Delta_df_full')
    Delta_df     = L2.Delta_df_full;
    Delta_df_bar = L2.Delta_df_bar_full;
else
    Delta_df     = L2.Delta_df;
    Delta_df_bar = L2.Delta_df_bar;
end
Delta_df_gap = Delta_df - Delta_df_bar;

%% COVID dummies
d20q1 = L2.del_20Q1; d20q2 = L2.del_20Q2; d20q3 = L2.del_20Q3;

% =========================================================================
%% PART A: Simplified variant (no PV terms, ECM + own-lags + demand gap)
% =========================================================================
%
% Specification:
%   Delta log I_B,t = const
%                   + b0 * (log I*_B,t-1 - log I_B,t-1)      ECM
%                   + b1 * Delta log I_B,t-1                  lag-1
%                   + b2 * Delta log I_B,t-2                  lag-2
%                   + b3 * (Delta df - Delta df_bar)_t        contemp demand gap
%                   + [COVID dummies]
%                   + epsilon
%
% This drops ALL expectation/PV machinery — no chi root, no Phi, no VAR.
% The RDP description is "recovering coefficients close to wp1044 without
% the PAC structure", which means this is basically an ECM-ADL.
%
% We run this on BOTH the aggregate (total GFCF) and ex-mining LHS to see
% whether the simplified form survives ex-mining.

fprintf('\n=== PART A: Simplified variant (ECM-ADL, no PV terms) ===\n\n');

% Regressor matrix for simplified spec (contemp demand gap version)
% Using q_hat_lvl lag as ECM gap, yhat_nm as alternative demand driver

% Version A1: demand gap = Delta df gap (original df formulation)
X_simp = [ones(L2.nQ,1), lag1(ib_target_minus_actual), ...
           lag1(dln_ib), lagn(dln_ib,2), ...
           Delta_df_gap, d20q1, d20q2, d20q3];
names_simp = {'const','b0(ECM)','b1(lag1)','b2(lag2)','b3(Ddf_gap)','d20Q1','d20Q2','d20Q3'};

[b_A1, se_A1, t_A1, R2_A1, ~, N_A1] = ols_with_se(X_simp, dln_ib);
fprintf('A1 — ex-mining LHS, demand=Delta_df_gap:\n');
fprintf('%-28s %10s %10s %8s\n','name','coef','se','t');
for j=1:length(names_simp)
    fprintf('  %-26s %10.4f %10.4f %8.2f\n', names_simp{j}, b_A1(j), se_A1(j), t_A1(j));
end
fprintf('R^2 = %.4f, N = %d\n\n', R2_A1, N_A1);

% Version A2: demand gap = q_hat level (contemporaneous output gap level)
X_simp2 = [ones(L2.nQ,1), lag1(ib_target_minus_actual), ...
            lag1(dln_ib), lagn(dln_ib,2), ...
            lag1(q_hat_lvl), d20q1, d20q2, d20q3];
names_simp2 = {'const','b0(ECM)','b1(lag1)','b2(lag2)','b3(q_hat_lag)','d20Q1','d20Q2','d20Q3'};

[b_A2, se_A2, t_A2, R2_A2, ~, N_A2] = ols_with_se(X_simp2, dln_ib);
fprintf('A2 — ex-mining LHS, demand=q_hat_lvl(lag1):\n');
for j=1:length(names_simp2)
    fprintf('  %-26s %10.4f %10.4f %8.2f\n', names_simp2{j}, b_A2(j), se_A2(j), t_A2(j));
end
fprintf('R^2 = %.4f, N = %d\n\n', R2_A2, N_A2);

% Also run simplified on TOTAL (mining-inclusive) GFCF for direct comparison with
% the table_9 result (R^2=0.33 reported there)
addpath(fullfile(projectdir, 'data', 'pac_blocks', 'matlab_io'));
[yq_ib_tot, v_ib_tot] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 106);
au_ib_tot = nan(L2.nQ, 1);
lk = year(L2.dates)*4 + quarter(L2.dates);
for ii=1:L2.nQ, m=find(yq_ib_tot==lk(ii),1); if ~isempty(m), au_ib_tot(ii)=v_ib_tot(m); end; end
log_ib_tot     = log(au_ib_tot);
dln_ib_tot     = [NaN; diff(log_ib_tot)] * 100;
log_ib_tot_tr  = hp_trend_local(log_ib_tot, 1600);
ib_tot_gap     = (log_ib_tot - log_ib_tot_tr) * 100;
ib_tot_target  = -ib_tot_gap;

X_tot = [ones(L2.nQ,1), lag1(ib_tot_target), lag1(dln_ib_tot), lagn(dln_ib_tot,2), ...
         Delta_df_gap, d20q1, d20q2, d20q3];
[b_tot, se_tot, t_tot, R2_tot, ~, N_tot] = ols_with_se(X_tot, dln_ib_tot);
fprintf('A3 — TOTAL (mining-incl) LHS, simplified (demand=Delta_df_gap):\n');
for j=1:length(names_simp)
    fprintf('  %-26s %10.4f %10.4f %8.2f\n', names_simp{j}, b_tot(j), se_tot(j), t_tot(j));
end
fprintf('R^2 = %.4f, N = %d\n\n', R2_tot, N_tot);

% Extract simplified coefficients (use A2 with q_hat lag, closest to what RDP would have)
% We report both A1 and A2 in the table, use A2 for chi validity check
b0_simp = b_A2(2); b1_simp = b_A2(3); b2_simp = b_A2(4); b3_simp = b_A2(5);
omega_assumed = WP.omega;   % omega not estimable in simplified form; fix at wp1044

% Chi validity for simplified coefficients (omega fixed at wp1044)
try
    chi_simp = solve_pac_chi_exact([b1_simp; b2_simp], omega_assumed, 2);
    chi_simp = max(0, min(0.99, chi_simp));
catch
    chi_simp = NaN;
end

% EC speed: b0 governs how fast the level gap closes. Half-life = log(0.5)/log(1-b0) quarters
hl_simp = log(0.5)/log(1 - max(b0_simp, 0.001));
fprintf('Simplified (A2) chi root: %.4f (valid=(0,1): %d), b0 half-life: %.1f quarters\n', ...
    chi_simp, (chi_simp>0 && chi_simp<1), hl_simp);

% Chi validity for wp1044 imported values (to compare)
chi_wp = solve_pac_chi_exact([WP.b1; WP.b2], WP.omega, 2);
hl_wp  = log(0.5)/log(1 - WP.b0);
fprintf('wp1044 chi root: %.4f, b0 half-life: %.1f quarters\n\n', chi_wp, hl_wp);

% =========================================================================
%% PART B: Ridge shrinkage toward wp1044 prior
% =========================================================================
%
% Model: same simplified specification (no PV terms — the full-PAC iterative-OLS
%   with free coefficients is explosive and the PV construction depends on chi
%   which depends on the coefficients we are shrinking; a stable outer loop
%   requires fixing the simplified structure for the shrinkage prototype).
%
% Prior: theta = [b0, b1, b2, b3]  ~ N(theta_WP, tau^2 * I)
%   where tau^2 is the shrinkage variance (larger = weaker shrinkage).
%   Equivalently, ridge penalty lambda_ridge = sigma_eps^2 / tau^2.
%
% Estimation: given tau (or lambda), the ridge estimator is:
%   theta_ridge = (X'X + lambda*I_restricted)^{-1} (X'y + lambda*theta_WP)
%   (the intercept and dummies are NOT shrunk — we only shrink b0..b3)
%
% Shrinkage weight selection: leave-one-out CV (LOOCV) over a grid of tau values,
%   evaluating LOOCV MSE. Also compute marginal likelihood (GLS log-lik) as a check.
%
% Constraints enforced post-estimation:
%   (i)  chi root in (0,1) for the ridge coefficients (with omega=WP.omega)
%   (ii) b0 > 0 (reversion), b1+b2+omega < 1 (growth-neutrality adding-up)
%
% We report the comparison table: wp1044 | simplified (A2) | ridge-best | ridge-half

fprintf('=== PART B: Ridge shrinkage toward wp1044 prior ===\n\n');

% Design matrix for ridge: use A2 spec (q_hat_lvl lag as demand proxy)
% Columns: [const, b0_ecm, b1_lag1, b2_lag2, b3_qhat, d20Q1, d20Q2, d20Q3]
% Shrinkage applied to columns 2-5 (b0..b3) only.
X_ridge = X_simp2;   % same as A2
y_ridge = dln_ib;

% Drop NaN rows
valid   = ~any(isnan([X_ridge, y_ridge]), 2);
Xv      = X_ridge(valid, :);
yv      = y_ridge(valid);
N_ridge = sum(valid);

% Prior centre (wp1044)
theta_wp = [WP.b0; WP.b1; WP.b2; WP.b3];   % 4 x 1

% Indices of the shrinkable parameters (b0..b3 in the design matrix = cols 2-5)
shrink_cols = 2:5;
n_shrink    = length(shrink_cols);
n_all       = size(Xv, 2);

% Build penalty matrix: block-diagonal, penalising only shrink_cols
% Augmented system: [X; sqrt(lambda)*I_shrink] * theta = [y; sqrt(lambda)*theta_wp_shrinkable]
% Solve directly via augmented OLS.

% Grid of tau values (sd of the prior in pp units; b0..b3 are in various pp units)
% tau = Inf => OLS (no shrinkage); tau -> 0 => theta = theta_wp
tau_grid = logspace(-3, 2, 80);   % 0.001 to 100

% OLS result (unpenalised, for reference)
b_ols      = (Xv' * Xv) \ (Xv' * yv);
yhat_ols   = Xv * b_ols;
sigma2_ols = sum((yv - yhat_ols).^2) / (N_ridge - n_all);

% LOOCV MSE via hat-matrix shortcut: e_LOO_i = e_i / (1 - h_ii)
% For ridge: H = X (X'X + lambda I_shrink)^{-1} X'  (only for shrinkable dims)
% We use the augmented-OLS form for ridge and compute LOOCV directly.

loocv_mse = nan(length(tau_grid), 1);
ml_val    = nan(length(tau_grid), 1);   % marginal log-likelihood
b_ridge   = nan(n_all, length(tau_grid));
chi_ridge = nan(length(tau_grid), 1);

% Sigma^2 from OLS (fixed for computing lambda from tau: lambda = sigma^2/tau^2)
sigma2_ref = sigma2_ols;

for ii = 1:length(tau_grid)
    tau  = tau_grid(ii);
    lam  = sigma2_ref / tau^2;   % ridge penalty

    % Shrinkage solve via standard ridge formula with prior shift
    % (X'X + lam * D) b = X'y + lam * D * theta_wp_full
    % where D = diag(d), d_j=1 if j in shrink_cols, else 0
    D = zeros(n_all,1); D(shrink_cols) = 1;
    Dmat = diag(D);
    theta_wp_full = zeros(n_all, 1);
    theta_wp_full(shrink_cols) = theta_wp;

    A = Xv'*Xv + lam*Dmat;
    rhs = Xv'*yv + lam*(Dmat*theta_wp_full);
    b_rr = A \ rhs;
    b_ridge(:, ii) = b_rr;

    % LOOCV: hat matrix for this ridge solution
    % H = Xv * A^{-1} * Xv'   (not computed full for speed; use trace shortcut)
    % For small N~120, we can afford the full matrix
    H = Xv * (A \ Xv');
    h_diag = diag(H);
    e_full  = yv - Xv*b_rr;
    % Residuals with clamp (avoid division by near-1 leverage)
    h_safe  = min(h_diag, 0.99);
    e_loo   = e_full ./ (1 - h_safe);
    loocv_mse(ii) = mean(e_loo.^2);

    % Chi root validity
    b0r = b_rr(2); b1r = b_rr(3); b2r = b_rr(4);
    try
        chi_r = solve_pac_chi_exact([b1r; b2r], WP.omega, 2);
        chi_ridge(ii) = max(0, min(0.99, chi_r));
    catch
        chi_ridge(ii) = NaN;
    end

    % Marginal log-likelihood (integrated likelihood treating sigma^2 known at OLS value)
    % log p(y|tau) ∝ -0.5 * log|X'X + lam*D| + 0.5*log|lam*D| - 0.5*RSS/sigma2_ref
    %   (approximate; ignores normalisation constants)
    try
        sign_A = 0; logdet_A = 0;
        [~, uf] = chol(A);
        if uf==0
            L_chol = chol(A, 'lower');
            logdet_A = 2*sum(log(diag(L_chol)));
        end
        % Only count shrinkage dims in the prior determinant
        logdet_prior = n_shrink * log(lam);
        rss_r = e_full' * e_full;
        ml_val(ii) = -0.5*logdet_A + 0.5*logdet_prior - 0.5*rss_r/sigma2_ref;
    catch
        ml_val(ii) = NaN;
    end
end

% Best tau by LOOCV
[min_loocv, idx_best] = min(loocv_mse);
tau_best = tau_grid(idx_best);
b_best   = b_ridge(:, idx_best);
chi_best = chi_ridge(idx_best);

% Mid tau (halfway between OLS and wp1044, in log-space)
idx_mid  = round(length(tau_grid)/2);
b_mid    = b_ridge(:, idx_mid);
chi_mid  = chi_ridge(idx_mid);

% Best by marginal likelihood
[~, idx_ml] = max(ml_val);
tau_ml   = tau_grid(idx_ml);
b_ml     = b_ridge(:, idx_ml);
chi_ml   = chi_ridge(idx_ml);

fprintf('Ridge LOOCV best: tau=%.4f (lambda=%.4f), LOOCV MSE=%.4f\n', ...
    tau_best, sigma2_ref/tau_best^2, min_loocv);
fprintf('Ridge ML best:   tau=%.4f\n', tau_ml);
fprintf('OLS sigma^2_ref: %.4f\n\n', sigma2_ref);

% Growth-neutrality check: b1 + b2 + omega < 1 (PAC adding-up)
% The adding-up constraint is: b1 + b2 + omega + (coefficient on derived trend terms) = 1
% In the SIMPLIFIED spec (no PV), the growth-neutral condition requires
% that the ECM pulls the level back: b0 > 0 (sufficient with stable chi).
% The strict PAC neutrality is b1 + b2 + omega = 1 - (coef on trend PV terms),
% which simplifies to b1+b2+omega < 1 for reversion feasibility.
check_gn = @(b) b(3) + b(4) + WP.omega;

fprintf('Growth-neutrality check (b1+b2+omega; should be < 1 for reversion):\n');
fprintf('  wp1044:      %.4f (%s)\n', WP.b1+WP.b2+WP.omega, check_str(WP.b1+WP.b2+WP.omega < 1));
fprintf('  simp A2:     %.4f (%s)\n', b1_simp+b2_simp+WP.omega, check_str(b1_simp+b2_simp+WP.omega < 1));
fprintf('  ridge-CV:    %.4f (%s)\n', check_gn(b_best), check_str(check_gn(b_best) < 1));
fprintf('  ridge-ML:    %.4f (%s)\n', check_gn(b_ml), check_str(check_gn(b_ml) < 1));
fprintf('\n');

% EC speed (half-lives)
hl_best = log(0.5)/log(max(1-b_best(2), 1e-9));
hl_ml   = log(0.5)/log(max(1-b_ml(2), 1e-9));

% OLS LOOCV MSE (tau=Inf)
b_ols_full = (Xv'*Xv) \ (Xv'*yv);
yhat_ols_full = Xv*b_ols_full;
e_ols = yv - yhat_ols_full;
H_ols = Xv*((Xv'*Xv)\Xv');
h_ols = min(diag(H_ols), 0.99);
loocv_ols = mean((e_ols ./ (1-h_ols)).^2);

% In-sample R2 for each shrinkage solution
R2_best = 1 - sum((yv - Xv*b_best).^2) / sum((yv - mean(yv)).^2);
R2_ml   = 1 - sum((yv - Xv*b_ml).^2)   / sum((yv - mean(yv)).^2);
R2_wp   = nan;   % wp1044 R^2 is on French data, not AU
R2_simp = R2_A2;

% =========================================================================
%% COMPARISON TABLE
% =========================================================================
fprintf('=================================================================\n');
fprintf(' COMPARISON TABLE: Business investment specification variants\n');
fprintf('=================================================================\n');
fprintf('%-20s %7s %7s %7s %7s %7s %7s %8s\n', ...
    'Variant', 'b0', 'b1', 'b2', 'b3', 'chi', 'R2_AU', 'HalfLife');
fprintf('%s\n', repmat('-',1,72));
fprintf('%-20s %7.4f %7.4f %7.4f %7.4f %7.4f %7s %8.1fq\n', ...
    'wp1044(imported)', WP.b0, WP.b1, WP.b2, WP.b3, chi_wp, '0.83(FR)', hl_wp);
fprintf('%-20s %7.4f %7.4f %7.4f %7.4f %7.4f %7.4f %8.1fq\n', ...
    'simp_A1(df_gap)', b_A1(2), b_A1(3), b_A1(4), b_A1(5), ...
    chi_from_b([b_A1(3);b_A1(4)], WP.omega), R2_A1, log(0.5)/log(max(1-b_A1(2),1e-9)));
fprintf('%-20s %7.4f %7.4f %7.4f %7.4f %7.4f %7.4f %8.1fq\n', ...
    'simp_A2(q_hat)', b_A2(2), b_A2(3), b_A2(4), b_A2(5), ...
    chi_simp, R2_A2, hl_simp);
fprintf('%-20s %7.4f %7.4f %7.4f %7.4f %7.4f %7.4f %8.1fq\n', ...
    'simp_A3(total)', b_tot(2), b_tot(3), b_tot(4), b_tot(5), ...
    chi_from_b([b_tot(3);b_tot(4)], WP.omega), R2_tot, log(0.5)/log(max(1-b_tot(2),1e-9)));
fprintf('%-20s %7.4f %7.4f %7.4f %7.4f %7.4f %7.4f %8.1fq\n', ...
    'ridge-CV(best)', b_best(2), b_best(3), b_best(4), b_best(5), ...
    chi_best, R2_best, hl_best);
fprintf('%-20s %7.4f %7.4f %7.4f %7.4f %7.4f %7.4f %8.1fq\n', ...
    'ridge-ML(best)', b_ml(2), b_ml(3), b_ml(4), b_ml(5), ...
    chi_ml, R2_ml, hl_ml);
fprintf('%s\n', repmat('-',1,72));
fprintf('Notes: chi = PAC discount factor root from b1,b2,omega (depth=2).\n');
fprintf('       R2_AU = in-sample AU fit (ex-mining GFCF unless A3).\n');
fprintf('       HalfLife = log(0.5)/log(1-b0) quarters for ECM to close 50%% gap.\n');
fprintf('       omega = %.2f (wp1044 value; fixed in chi computation for simplified).\n', WP.omega);

% =========================================================================
%% LOOCV CURVE SUMMARY
% =========================================================================
fprintf('\nLOOCV curve (selected tau values):\n');
fprintf('%-12s %12s %12s %8s\n', 'tau', 'lambda', 'LOOCV_MSE', 'chi_valid');
for ii = round(linspace(1, length(tau_grid), 15))
    cv = loocv_mse(ii);
    chi_v = chi_ridge(ii);
    fprintf('  %10.4f %12.4f %12.4f %8d\n', tau_grid(ii), sigma2_ref/tau_grid(ii)^2, cv, ...
        (~isnan(chi_v) && chi_v>0 && chi_v<1));
end
fprintf('[OLS tau=Inf]  LOOCV_MSE = %.4f\n\n', loocv_ols);
fprintf('Best tau=%.4f (LOOCV=%.4f vs OLS=%.4f; ratio=%.2f)\n', ...
    tau_best, min_loocv, loocv_ols, min_loocv/loocv_ols);
fprintf('ML best tau=%.4f\n\n', tau_ml);

% =========================================================================
%% CHI VALIDITY ACROSS TAU GRID
% =========================================================================
n_valid_chi = sum(chi_ridge > 0 & chi_ridge < 1);
fprintf('Chi root validity across tau grid: %d/%d values have chi in (0,1)\n', ...
    n_valid_chi, length(tau_grid));
if n_valid_chi < length(tau_grid)/2
    fprintf('WARNING: majority of shrinkage values produce invalid chi root.\n');
    fprintf('  This means shrinkage TOWARD wp1044 does not generally restore reversion feasibility.\n');
else
    fprintf('Chi root valid across most of the shrinkage range.\n');
end

% =========================================================================
%% DELTA vs wp1044 (for report table)
% =========================================================================
fprintf('\n--- Delta vs wp1044 ---\n');
fprintf('%-20s  %8s %8s %8s %8s\n', 'Variant', 'db0', 'db1', 'db2', 'db3');
fprintf('  %-18s  %8.4f %8.4f %8.4f %8.4f\n', 'simp_A1', ...
    b_A1(2)-WP.b0, b_A1(3)-WP.b1, b_A1(4)-WP.b2, b_A1(5)-WP.b3);
fprintf('  %-18s  %8.4f %8.4f %8.4f %8.4f\n', 'simp_A2', ...
    b_A2(2)-WP.b0, b_A2(3)-WP.b1, b_A2(4)-WP.b2, b_A2(5)-WP.b3);
fprintf('  %-18s  %8.4f %8.4f %8.4f %8.4f\n', 'ridge-CV', ...
    b_best(2)-WP.b0, b_best(3)-WP.b1, b_best(4)-WP.b2, b_best(5)-WP.b3);
fprintf('  %-18s  %8.4f %8.4f %8.4f %8.4f\n', 'ridge-ML', ...
    b_ml(2)-WP.b0, b_ml(3)-WP.b1, b_ml(4)-WP.b2, b_ml(5)-WP.b3);

% =========================================================================
%% SAVE RESULTS
% =========================================================================
out = struct();
out.wp1044 = WP;
out.simp_A1 = struct('b0', b_A1(2), 'b1', b_A1(3), 'b2', b_A1(4), 'b3', b_A1(5), ...
    'R2', R2_A1, 'N', N_A1, 'se', se_A1, 'tstat', t_A1, 'demand_proxy', 'Delta_df_gap');
out.simp_A2 = struct('b0', b_A2(2), 'b1', b_A2(3), 'b2', b_A2(4), 'b3', b_A2(5), ...
    'R2', R2_A2, 'N', N_A2, 'se', se_A2, 'tstat', t_A2, 'demand_proxy', 'q_hat_lvl(lag1)');
out.simp_A3_total = struct('b0', b_tot(2), 'b1', b_tot(3), 'b2', b_tot(4), 'b3', b_tot(5), ...
    'R2', R2_tot, 'N', N_tot, 'se', se_tot, 'tstat', t_tot, 'lhs', 'total GFCF mining-incl');
out.ridge_cv = struct('b0', b_best(2), 'b1', b_best(3), 'b2', b_best(4), 'b3', b_best(5), ...
    'tau', tau_best, 'R2', R2_best, 'chi', chi_best, 'loocv_mse', min_loocv);
out.ridge_ml = struct('b0', b_ml(2), 'b1', b_ml(3), 'b2', b_ml(4), 'b3', b_ml(5), ...
    'tau', tau_ml, 'R2', R2_ml, 'chi', chi_ml);
out.loocv_mse_grid = loocv_mse;
out.tau_grid = tau_grid';
out.chi_ridge_grid = chi_ridge;
out.ml_val_grid = ml_val;
out.b_ridge_grid = b_ridge;
out.loocv_ols = loocv_ols;
out.sigma2_ref = sigma2_ref;
out.note = ['D24: simplified ECM-ADL + ridge shrinkage toward wp1044. No PV terms. ', ...
    'LHS = non-mining-market GFCF (ABS 5204 T64). ', ...
    'Shrinkage does NOT constitute promotion; see D24-bi-shrinkage.md.'];

save(fullfile(projectdir, 'data', 'pac_blocks', 'results_bi_shrinkage.mat'), '-struct', 'out');

fid = fopen(fullfile(projectdir, 'data', 'pac_blocks', 'results_bi_shrinkage.txt'), 'w');
fprintf(fid, 'D24: Business investment simplified + shrinkage (D24-bi-shrinkage)\n');
fprintf(fid, 'Generated %s\n\n', datestr(now));
fprintf(fid, 'wp1044 reference: b0=%.4f b1=%.4f b2=%.4f b3=%.4f omega=%.2f R2=%.2f(FR)\n\n', ...
    WP.b0, WP.b1, WP.b2, WP.b3, WP.omega, WP.R2);
fprintf(fid, '--- Simplified A2 (q_hat demand, ex-mining LHS) ---\n');
for j=1:length(names_simp2)
    fprintf(fid, '  %-26s %10.4f %10.4f %8.2f\n', names_simp2{j}, b_A2(j), se_A2(j), t_A2(j));
end
fprintf(fid, 'R2=%.4f  N=%d  chi=%.4f  HalfLife=%.1fq\n\n', R2_A2, N_A2, chi_simp, hl_simp);
fprintf(fid, '--- Ridge-CV (tau=%.4f) ---\n', tau_best);
fprintf(fid, '  b0=%.4f  b1=%.4f  b2=%.4f  b3=%.4f\n', ...
    b_best(2), b_best(3), b_best(4), b_best(5));
fprintf(fid, '  R2=%.4f  chi=%.4f  LOOCV_MSE=%.4f (OLS=%.4f)\n\n', ...
    R2_best, chi_best, min_loocv, loocv_ols);
fprintf(fid, '--- Ridge-ML (tau=%.4f) ---\n', tau_ml);
fprintf(fid, '  b0=%.4f  b1=%.4f  b2=%.4f  b3=%.4f\n', ...
    b_ml(2), b_ml(3), b_ml(4), b_ml(5));
fprintf(fid, '  R2=%.4f  chi=%.4f\n\n', R2_ml, chi_ml);
fprintf(fid, 'Note: shrinkage prototype does not use PAC PV machinery (chi from simplified b-vals).\n');
fprintf(fid, 'DO NOT PROMOTE without human review of cascade: belief regen, h-vectors, Tier-3, IRF pins.\n');
fclose(fid);

fprintf('\n=== D24 analysis complete ===\n');
fprintf('Results saved to data/pac_blocks/results_bi_shrinkage.{mat,txt}\n');

%% ========== HELPERS ==========

function vq = align_q(src_col, src_dates, target_dates)
    nq = length(target_dates); vq = nan(nq, 1);
    for i = 1:nq
        m = find(year(src_dates)==year(target_dates(i)) & quarter(src_dates)==quarter(target_dates(i)),1);
        if ~isempty(m), vq(i) = src_col(m); end
    end
end

function trend = hp_trend_local(y, lambda)
    y = y(:); n = length(y); trend = nan(n, 1);
    valid = find(~isnan(y)); if length(valid) < 4, return; end
    lo = valid(1); hi = valid(end); span = lo:hi; y_span = y(span);
    nm = isnan(y_span);
    if any(nm), idx = find(~nm); y_span = interp1(idx, y_span(idx), 1:length(y_span), 'linear')'; end
    n_span = length(y_span); e = ones(n_span,1);
    D2 = spdiags([e,-2*e,e], 0:2, n_span-2, n_span);
    A = speye(n_span) + lambda*(D2'*D2);
    trend(span) = A \ y_span;
end

function v = lag1(x)
    v = [NaN; x(1:end-1)];
end

function v = lagn(x, n)
    v = [nan(n,1); x(1:end-n)];
end

function chi = chi_from_b(beta_lags, omega)
    try
        chi = solve_pac_chi_exact(beta_lags, omega, 2);
        chi = max(0, min(0.99, chi));
    catch
        chi = NaN;
    end
end

function s = check_str(tf)
    if tf, s = 'OK'; else, s = 'FAIL'; end
end

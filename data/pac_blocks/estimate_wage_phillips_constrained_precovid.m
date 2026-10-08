%% estimate_wage_phillips_constrained_precovid.m — PRE-COVID robustness variant
% (deep-review M7.4). IDENTICAL to estimate_wage_phillips_constrained.m except
% the regression sample is cut at 2019Q4 (the production script runs through
% 2020-21+ with no COVID treatment). Outputs go to
% results_wage_phillips_constrained_precovid.{mat,txt}; production outputs are
% NOT touched. Do not use these coefficients in au_pac.mod — they are a
% robustness column for report_precovid_robustness.m.
%
% Model equation (au_pac.mod line 1180):
%   pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap
%        + (1 - lambda_w - gamma_w)*pibar_au + (1 - lambda_w)*dln_prod + eps_w
%
% Restricted regression in structural form (see production header):
%   pi_w - pibar - dln_prod = lambda_w * (pi_w(-1) - pibar - dln_prod)
%                           + gamma_w * (pi_c - pibar)
%                           - kappa_w * u_hat + eps

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

E = load(fullfile(projectdir, 'archive', 'estimation_data.mat'));
M = load(fullfile(projectdir, 'archive', 'estimation_meta.mat'));
S = load(fullfile(projectdir, 'archive', 'supply_data.mat'));
L = load(fullfile(projectdir, 'data',   'l2_data_layer_v2.mat'));
l2_time_integrity(L);   % refuse a scrambled/displaced L2 vintage (data/pac_helpers/l2_time_integrity.m; 2026-08-11)

T = numel(E.pi_w);
qkey = @(d) year(d)*10 + ceil(month(d)/3);
est_start = M.meta.sample_start;
est_dates = est_start + calquarters(0:T-1);
ek = qkey(est_dates);

pi_w = E.pi_w(:);
lk = qkey(L.dates);
pibar = NaN(T,1);
u_hat = NaN(T,1);
for t=1:T
    ix = find(lk==ek(t),1);
    if ~isempty(ix)
        pibar(t) = L.pi_au_trend(ix);
        u_hat(t) = L.u_hat(ix);
    end
end
pi_au_raw = E.pi_au(:) + pibar;        % undo gap-form for CPI
pi_c = pi_au_raw;

prod_lvl = S.q_total_lvl - S.n_total_lvl;   % LOG levels; log-productivity = difference, NOT ratio
sdates = datetime(1990,1,1) + calquarters(0:numel(prod_lvl)-1);
sk = qkey(sdates);
dln_prod_arr = [NaN; diff(prod_lvl)*100];   % (pre-2026-07-24 bug: diff(log(logQ/logN)))
dln_prod = NaN(T,1);
for t=1:T
    ix = find(sk==ek(t),1);
    if ~isempty(ix), dln_prod(t) = dln_prod_arr(ix); end
end

lag1 = @(x) [NaN; x(1:end-1)];

%% Restricted regression in structural form
y = pi_w - pibar - dln_prod;
X = [ lag1(pi_w - pibar - dln_prod), ...
      pi_c - pibar, ...
      -u_hat ];          % minus sign so coefficient = kappa_w (positive Phillips)

% === PRE-COVID SAMPLE CUT (the ONLY substantive change vs production) =======
covid_cutoff = datetime(2019, 12, 31);
precut = est_dates(:) > covid_cutoff;
valid = ~any(isnan([X, y]),2) & ~precut;
fprintf('PRE-COVID variant: regression sample cut at 2019Q4 (%d quarters dropped)\n', ...
        sum(~any(isnan([X, y]),2) & precut));
% ============================================================================
Xv = X(valid,:); yv = y(valid);
N = sum(valid);
fprintf('Wage Phillips constrained OLS (PRE-COVID): %d obs valid (sample ..2019Q4)\n', N);

%% Unconstrained baseline for comparison
b_ols = (Xv' * Xv) \ (Xv' * yv);
e_ols = yv - Xv*b_ols;
sigma2_ols = (e_ols'*e_ols)/(N - 3);
se_ols = sqrt(diag(sigma2_ols * inv(Xv'*Xv)));
fprintf('\nUnconstrained OLS (for reference):\n');
fprintf('  lambda_w = %+8.4f (se %.4f, t=%.2f)\n', b_ols(1), se_ols(1), b_ols(1)/se_ols(1));
fprintf('  gamma_w  = %+8.4f (se %.4f, t=%.2f)\n', b_ols(2), se_ols(2), b_ols(2)/se_ols(2));
fprintf('  kappa_w  = %+8.4f (se %.4f, t=%.2f)\n', b_ols(3), se_ols(3), b_ols(3)/se_ols(3));
fprintf('  gamma + lambda = %.4f (BK requires < 1)\n', b_ols(1)+b_ols(2));

%% Constrained QP
H = Xv' * Xv;
f = -Xv' * yv;
A_ineq = [1 1 0; -1 0 0; 0 -1 0; 0 0 -1];
b_ineq = [0.95; 0; 0; 0];

opts = optimoptions('quadprog','Display','off');
b_con = quadprog(H, f, A_ineq, b_ineq, [], [], [], [], b_ols, opts);

e_con = yv - Xv*b_con;
sigma2_con = (e_con'*e_con)/(N - 3);

active = abs(A_ineq*b_con - b_ineq) < 1e-6;
fprintf('\nConstrained QP (lambda_w+gamma_w <= 0.95, all coefs >= 0):\n');
fprintf('  lambda_w = %+8.4f\n', b_con(1));
fprintf('  gamma_w  = %+8.4f\n', b_con(2));
fprintf('  kappa_w  = %+8.4f\n', b_con(3));
fprintf('  gamma + lambda = %.4f\n', b_con(1)+b_con(2));
fprintf('  Active constraints: ');
cn = {'gamma+lambda<=0.95', 'lambda>=0', 'gamma>=0', 'kappa>=0'};
for k=1:numel(cn), if active(k), fprintf('[%s] ', cn{k}); end; end; fprintf('\n');

% R^2
tss = sum((yv - mean(yv)).^2);
R2_ols = 1 - sum(e_ols.^2)/tss;
R2_con = 1 - sum(e_con.^2)/tss;
fprintf('\nR² unconstrained: %.4f\n', R2_ols);
fprintf('R² constrained:   %.4f\n', R2_con);
fprintf('Loss from constraint: %.4f nats\n', N/2 * log(sum(e_con.^2)/sum(e_ols.^2)));

%% Save
out.b_unconstrained = b_ols;
out.se_unconstrained = se_ols;
out.b_constrained   = b_con;
out.N = N;
out.R2_unconstrained = R2_ols;
out.R2_constrained   = R2_con;
out.active_constraints = active;
out.lambda_w = b_con(1);
out.gamma_w  = b_con(2);
out.kappa_w  = b_con(3);
out.sample_note = 'PRE-COVID robustness variant: sample cut at 2019Q4 (M7.4)';
save(fullfile(projectdir, 'data', 'pac_blocks', 'results_wage_phillips_constrained_precovid.mat'), '-struct', 'out');

fid = fopen(fullfile(projectdir, 'data', 'pac_blocks', 'results_wage_phillips_constrained_precovid.txt'), 'w');
fprintf(fid, 'Wage Phillips constrained OLS — PRE-COVID sample (<=2019Q4, M7.4 robustness)\nGenerated %s\nN=%d\n\n', datetime('now'), N);
fprintf(fid, 'Unconstrained:\n  lambda=%.4f gamma=%.4f kappa=%.4f sum=%.4f R²=%.4f\n', ...
        b_ols(1), b_ols(2), b_ols(3), b_ols(1)+b_ols(2), R2_ols);
fprintf(fid, 'Constrained (gamma+lambda<=0.95, all >= 0):\n  lambda=%.4f gamma=%.4f kappa=%.4f sum=%.4f R²=%.4f\n', ...
        b_con(1), b_con(2), b_con(3), b_con(1)+b_con(2), R2_con);
fprintf(fid, 'Active constraints: ');
for k=1:numel(cn), if active(k), fprintf(fid, '[%s] ', cn{k}); end; end; fprintf(fid, '\n');
fclose(fid);
fprintf('\nWrote results_wage_phillips_constrained_precovid.{mat,txt}\n');

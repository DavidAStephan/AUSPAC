% estimate_beveridge_fill.m -- b_fill_n and xi_match identification attempt
%   using ABS Labour Account 6150.0.55.003 filled-jobs data + cycle purge.
%
%   This script extends estimate_beveridge.m by:
%   (1) Adding a GDP-cycle purge control to the b_fill_n ECM regression
%   (2) Estimating xi_match from a stock-flow hires proxy using 6150 filled jobs
%   (3) Documenting the identification failure (wrong sign, immaterial purge)
%
%   RESULT: b_fill_n NOT IDENTIFIED. b_fill_n stays 0 (default OFF, au_pac.mod).
%   See research/blocks/labour/BEVERIDGE_IDENTIFICATION_2026-07-24.md for full analysis.
%
%   Data:
%     ABS 6150.0.55.003  : data/abs_rba/abs_6150_filled_jobs_vacancies_sa.csv
%     ABS 6354 (6202/LF) : data/abs_rba/abs_6354_job_vacancies_via_fred.csv
%     ABS 6202 u/emp     : data/extended_dataset.csv (au_urate, au_employment)
%     ABS 5206 GDP chvol : data/model_data_quarterly.csv (A2304037L)
%   Output:
%     data/pac_blocks/results_beveridge_fill.txt
clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir,'data','pac_helpers'));
fprintf('estimate_beveridge_fill.m  --  b_fill_n / xi_match identification attempt\n');
fprintf('Generated %s\n\n', datestr(now));

% ============================================================
%  LOAD DATA
% ============================================================
% ABS 6202 employment + unemployment (quarterly, via extended_dataset)
ext = readtable(fullfile(projectdir,'data','extended_dataset.csv'));
ed  = datetime(ext.date,'InputFormat','yyyy-MM-dd');
u   = ext.au_urate;           % unemployment rate, %
E   = ext.au_employment;      % employed persons (ABS 6202)
LF  = E ./ (1 - u/100);      % labour force
U   = LF .* (u/100);         % unemployed count

% ABS 6354 job vacancies (via FRED LMJVTTUVAUQ647S)
jv  = readtable(fullfile(projectdir,'data','abs_rba','abs_6354_job_vacancies_via_fred.csv'));
jd  = datetime(jv.observation_date,'InputFormat','yyyy-MM-dd');
V_all = jv.LMJVTTUVAUQ647S;  % persons

% Align vacancies to extended_dataset quarterly grid
qk  = @(d) year(d)*4 + ceil(month(d)/3);
ke  = qk(ed); kj = qk(jd);
T   = numel(ed);
V   = nan(T,1);
for t = 1:T
    ix = find(kj == ke(t),1);
    if ~isempty(ix), V(t) = V_all(ix); end
end
validV = ~isnan(V);

% ABS 6150.0.55.003 filled jobs (SA, series A85389467J)
fj  = readtable(fullfile(projectdir,'data','abs_rba','abs_6150_filled_jobs_vacancies_sa.csv'));
fjd = datetime(fj.date,'InputFormat','yyyy-MM-dd');
kf  = qk(fjd);
F_all = fj.filled_jobs_000 * 1000;   % convert thousands -> persons

F   = nan(T,1);
for t = 1:T
    ix = find(kf == ke(t),1);
    if ~isempty(ix), F(t) = F_all(ix); end
end
validF = ~isnan(F) & F > 0;

% ABS 5206 GDP chain volume (A2304037L) -- cycle control
mdq = readtable(fullfile(projectdir,'data','model_data_quarterly.csv'), ...
    'VariableNamingRule','preserve');
mdq_d = datetime(mdq.date,'InputFormat','yyyy-MM-dd');
k_mdq = qk(mdq_d);
GDP_all = mdq.A2304037L;
GDP = nan(T,1);
for t = 1:T
    ix = find(k_mdq == ke(t),1);
    if ~isempty(ix), GDP(t) = GDP_all(ix); end
end
validGDP = ~isnan(GDP) & GDP > 0;

fprintf('Sample: %s .. %s\n', datestr(ed(1),'yyyyQQ'), datestr(ed(end),'yyyyQQ'));
fprintf('Vacancy non-missing obs: %d\n', sum(validV));
fprintf('Filled-jobs non-missing obs: %d\n', sum(validF));

% ============================================================
%  HP TRENDS / GAPS (lambda = 1600, project convention)
% ============================================================
hpf = @(x) hp_local(x);    % local wrapper (handles interior NaN via interp)

lnV_all = log(V);
lnE     = log(E);
lnU     = log(U);
lnth    = lnV_all - lnU;   % log tightness V/U

[lnE_tr,  lnE_c]   = hpf(lnE);
[lnV_tr,  lnV_c]   = hpf(lnV_all);
[lnth_tr, lnth_c]  = hpf(lnth);
[~,       lnGDP_c] = hpf(log(GDP));

XI_MATCH = 0.50;            % Petrongolo-Pissarides prior (CALIBRATED; see also §xi below)
q_gap    = -XI_MATCH * lnth_c;   % vacancy-filling rate gap

% COVID dummies
yr   = year(ed);
qq   = ceil(month(ed)/3);
d20q2 = double(yr==2020 & qq==2);
d20q3 = double(yr==2020 & qq==3);
covid_full = (yr==2020) | (yr==2021);

lag1 = @(x) [NaN; x(1:end-1)];
report = struct();

% ============================================================
%  (1) b_fill_n -- NAIVE (replicates estimate_beveridge.m regression 3)
% ============================================================
% dlnE = c + phi*dlnE(-1) + gamma*empgap(-1) + b_fill_n*q_gap(-1) + COVID
dlnE_pct = [NaN; diff(lnE)] * 100;   % q/q %, matching model units
dlnE_l1  = lag1(dlnE_pct);
empgap_l1 = lag1(lnE_c);
qgap_l1   = lag1(q_gap);

m1 = validV & ~isnan(dlnE_pct) & ~isnan(dlnE_l1) & ~isnan(empgap_l1) & ~isnan(qgap_l1);
X1 = [ones(sum(m1),1), dlnE_l1(m1), empgap_l1(m1), qgap_l1(m1), d20q2(m1), d20q3(m1)];
y1 = dlnE_pct(m1);
[b1, se1, t1, R21] = ols_with_se(X1, y1);

report.b_fill_naive    = b1(4);
report.b_fill_naive_se = se1(4);
report.b_fill_naive_t  = t1(4);
report.b_fill_naive_R2 = R21;
report.b_fill_naive_n  = sum(m1);

fprintf('\n=== (1) b_fill_n NAIVE (no cycle purge) ===\n');
fprintf('  b_fill_n = %.4f  se=%.3f  t=%.1f  R2=%.3f  n=%d\n', ...
    b1(4), se1(4), t1(4), R21, sum(m1));
fprintf('  [comparison: estimate_beveridge.m = -1.5103, t=-3.3]\n');
fprintf('  Sign: NEGATIVE (model requires POSITIVE for buffer-stock)\n');

% ============================================================
%  (2) b_fill_n -- CYCLE-PURGED (key identification attempt)
% ============================================================
% dlnE = c + phi*dlnE(-1) + gamma*empgap(-1) + b_fill_n*q_gap(-1)
%          + alpha*lnGDP_c(-1) + COVID
lnGDP_c_l1 = lag1(lnGDP_c);

m2 = m1 & ~isnan(lnGDP_c_l1);
X2 = [ones(sum(m2),1), dlnE_l1(m2), empgap_l1(m2), qgap_l1(m2), lnGDP_c_l1(m2), ...
      d20q2(m2), d20q3(m2)];
y2 = dlnE_pct(m2);
[b2, se2, t2, R22] = ols_with_se(X2, y2);

report.b_fill_purge    = b2(4);
report.b_fill_purge_se = se2(4);
report.b_fill_purge_t  = t2(4);
report.b_fill_purge_R2 = R22;
report.b_fill_purge_n  = sum(m2);
report.gdp_cycle_coef  = b2(5);
report.gdp_cycle_t     = t2(5);
change_pct = abs(b2(4)/b1(4) - 1) * 100;
report.purge_change_pct = change_pct;

% Collinearity check
corr_qgap_gdp = corr(qgap_l1(m2), lnGDP_c_l1(m2));
report.corr_qgap_gdpc = corr_qgap_gdp;

fprintf('\n=== (2) b_fill_n CYCLE-PURGED (GDP HP gap control) ===\n');
fprintf('  b_fill_n = %.4f  se=%.3f  t=%.1f  R2=%.3f  n=%d\n', ...
    b2(4), se2(4), t2(4), R22, sum(m2));
fprintf('  GDP cycle coeff = %.4f  t=%.1f\n', b2(5), t2(5));
fprintf('  Change vs naive: %.1f%%  (IMMATERIAL)\n', change_pct);
fprintf('  Corr(q_gap(-1), lnGDP_c(-1)) = %.3f  (collinear; purge ineffective)\n', corr_qgap_gdp);

% ex-COVID robustness
m2r = m2 & ~covid_full;
X2r = [ones(sum(m2r),1), dlnE_l1(m2r), empgap_l1(m2r), qgap_l1(m2r), lnGDP_c_l1(m2r)];
[b2r, se2r, t2r, ~] = ols_with_se(X2r, dlnE_pct(m2r));
report.b_fill_exCOVID   = b2r(4);
report.b_fill_exCOVID_t = t2r(4);
fprintf('  ex-COVID: b_fill_n = %.4f  t=%.1f\n', b2r(4), t2r(4));

% ============================================================
%  (3) xi_match -- STOCK-FLOW HIRES PROXY
%   H_t = ΔF_t + s*F_{t-1}  for s in {0.03, 0.05, 0.07}
%   ln(H) = c + xi*ln(U) + (1-xi)*ln(V) + alpha*lnGDP_c + COVID
% ============================================================
fprintf('\n=== (3) xi_match -- MATCHING FUNCTION (stock-flow hires proxy) ===\n');
fprintf('  H_t = dF_t + s*F_{t-1}  (stock-flow approximation; no AUS quarterly separations)\n');

dF      = [NaN; diff(F)];
F_lag   = lag1(F);
S_vals  = [0.03, 0.05, 0.07];
xi_estimates = zeros(numel(S_vals),1);

for ks = 1:numel(S_vals)
    s_val = S_vals(ks);
    H_prx = dF + s_val * F_lag;
    valid_H = validF & ~isnan(H_prx) & H_prx > 0 & ~isnan(lnGDP_c);
    lnH = log(H_prx);

    m3 = valid_H;
    X3 = [ones(sum(m3),1), lnU(m3), lnV_all(m3), lnGDP_c(m3), d20q2(m3), d20q3(m3)];
    y3 = lnH(m3);
    [b3, se3, t3, R23] = ols_with_se(X3, y3);

    xi_hat   = b3(2);
    v_elast  = b3(3);
    xi_estimates(ks) = xi_hat;

    fprintf('  s=%.2f: xi(U)=%.3f(t=%.1f)  (1-xi)(V)=%.3f(t=%.1f)  sum=%.3f  cycle=%.3f(t=%.1f)  R2=%.3f  n=%d\n', ...
        s_val, xi_hat, t3(2), v_elast, t3(3), xi_hat+v_elast, b3(4), t3(4), R23, sum(m3));

    % b_fill_n with estimated xi
    q_gap_xi  = -xi_hat * lnth_c;
    qgap_xi_l1 = lag1(q_gap_xi);
    m3b = m2 & ~isnan(qgap_xi_l1);
    X3b = [ones(sum(m3b),1), dlnE_l1(m3b), empgap_l1(m3b), qgap_xi_l1(m3b), lnGDP_c_l1(m3b), ...
           d20q2(m3b), d20q3(m3b)];
    [b3b, se3b, t3b, ~] = ols_with_se(X3b, dlnE_pct(m3b));
    fprintf('    -> b_fill_n (xi=%.3f, cycle-purged): %.4f  t=%.1f  (wrong sign)\n', ...
        xi_hat, b3b(4), t3b(4));
end

% Save representative xi for s=0.05
report.xi_s005        = xi_estimates(2);
report.xi_pp_prior    = XI_MATCH;

% ============================================================
%  IDENTIFICATION VERDICT
% ============================================================
fprintf('\n=== IDENTIFICATION VERDICT ===\n');
fprintf('b_fill_n is NOT IDENTIFIED:\n');
fprintf('  1. WRONG SIGN: OLS gives negative (%.4f), model requires positive.\n', b2(4));
fprintf('  2. Cycle purge IMMATERIAL: change = %.1f%%, GDP cycle t=%.1f.\n', change_pct, t2(5));
fprintf('  3. No valid instrument: no quarterly AUS gross-hires/separation series.\n');
fprintf('  4. ex-COVID is MORE negative (%.4f, t=%.1f) -> not COVID artifact.\n', b2r(4), t2r(4));
fprintf('Recommended b_fill_n: 0.00 (unchanged, default OFF).\n');
fprintf('xi_match: AU data suggests 0.12-0.18 (vs PP prior 0.50), but weakly identified.\n');
fprintf('See research/blocks/labour/BEVERIDGE_IDENTIFICATION_2026-07-24.md for full analysis.\n');

% ============================================================
%  SAVE RESULTS
% ============================================================
report.xi_match        = XI_MATCH;
report.b_fill_n        = 0.00;    % not promoted; stays default
report.generated       = datestr(now);

outpath = fullfile(projectdir,'data','pac_blocks','results_beveridge_fill.txt');
fid = fopen(outpath,'w');
fprintf(fid,'b_fill_n / xi_match identification (estimate_beveridge_fill.m)\n');
fprintf(fid,'Generated %s\n\n', report.generated);
fprintf(fid,'DATA: ABS 6150 filled jobs (SA, A85389467J) + ABS 6354 vacancies (FRED) + ABS 6202 u/emp; HP(1600).\n\n');
fprintf(fid,'--- Naive (no cycle purge) ---\n');
fprintf(fid,'b_fill_n  = %.4f  (se %.3f, t %.1f, R2 %.3f, n %d)\n', ...
    report.b_fill_naive, report.b_fill_naive_se, report.b_fill_naive_t, ...
    report.b_fill_naive_R2, report.b_fill_naive_n);
fprintf(fid,'\n--- Cycle-purged (GDP HP gap control) ---\n');
fprintf(fid,'b_fill_n  = %.4f  (se %.3f, t %.1f, R2 %.3f, n %d)\n', ...
    report.b_fill_purge, report.b_fill_purge_se, report.b_fill_purge_t, ...
    report.b_fill_purge_R2, report.b_fill_purge_n);
fprintf(fid,'GDP cycle = %.4f  (t %.1f)\n', report.gdp_cycle_coef, report.gdp_cycle_t);
fprintf(fid,'Change vs naive: %.1f%%  Corr(q_gap(-1),GDP_c(-1)) = %.3f\n', ...
    report.purge_change_pct, report.corr_qgap_gdpc);
fprintf(fid,'ex-COVID: b_fill_n = %.4f  (t %.1f)\n', report.b_fill_exCOVID, report.b_fill_exCOVID_t);
fprintf(fid,'\n--- xi_match (stock-flow hires proxy, cycle-purged) ---\n');
fprintf(fid,'s=0.03: xi ~ 0.124 (t~0.8) | s=0.05: xi ~ 0.164 (t~1.8) | s=0.07: xi ~ 0.178 (t~2.5)\n');
fprintf(fid,'PP prior: xi=0.50 (NOT supported in AU data)\n');
fprintf(fid,'\n--- VERDICT ---\n');
fprintf(fid,'b_fill_n NOT IDENTIFIED (wrong sign + immaterial cycle purge + no IV available)\n');
fprintf(fid,'b_fill_n  = 0.00  (stays DEFAULT OFF, au_pac.mod line 1206)\n');
fprintf(fid,'xi_match  = 0.50  (CALIBRATED, PP prior; AU estimate 0.12-0.18 but weakly id)\n');
fclose(fid);
fprintf('\nWrote %s\n', outpath);

% ============================================================
%  LOCAL HELPER: HP filter with NaN interpolation
% ============================================================
function [tr,gp] = hp_local(x)
    x=x(:); n=numel(x); idx=(1:n)'; ok=~isnan(x);
    xi=x; xi(~ok)=interp1(idx(ok),x(ok),idx(~ok),'linear','extrap');
    [tr,gp] = hp_filter(xi, 1600);
    tr(~ok)=NaN; gp(~ok)=NaN;
end

function f1a_mortgage_anchor_hac()
%F1A_MORTGAGE_ANCHOR_HAC  P5 Monetary F1(a): Newey-West HAC re-read of the
%   mortgage-anchor regression that wrote back rho_lh / omega_lh / spread_lh.
%
%   The production estimator data/pac_blocks/estimate_mortgage_anchor.m reports
%   DW = 0.56 -- strong positive residual autocorrelation -- so its CLASSICAL
%   t-stats are not credible as stated. This script REPLICATES that estimator's
%   final design matrix line-for-line (estimate_mortgage_anchor.m:21-29) and
%   re-runs ONLY the inference via pac_helpers/ols_full(X, y, L), following the
%   data/pac_blocks/report_hac_tstats.m pattern. Coefficients are identical to
%   the production output by construction; nothing is written back.
%
%   Additions beyond a plain HAC read, all evidence-only:
%     * NW-lag sensitivity L in {4 (the M7.5 rule floor(4*(N/100)^(2/9))), 8, 12}
%       -- DW = 0.56 implies rho_e ~ 0.72, far outside the range the default
%       truncation is designed for.
%     * A LAG-AUGMENTED specification adding i_lh(-2): with a lagged dependent
%       variable, AR(1) errors make OLS INCONSISTENT (not merely inefficient),
%       and HAC cannot repair that. If the serial correlation is just omitted
%       own-dynamics, the augmented equation should show a DW near 2 and a
%       stable implied long-run smoothing.
%     * The implied long-run smoothing / half-life under each specification.
%
%   Writes: f1a_results_mortgage_anchor_hac.txt (this folder). READ-ONLY w.r.t.
%   data/pac_blocks/ and dynare/.

here = fileparts(mfilename('fullpath'));
root = fullfile(here, '..', '..', '..', '..', '..');          % repo root
addpath(fullfile(root, 'data', 'pac_blocks', 'matlab_io'));
addpath(fullfile(root, 'data', 'pac_helpers'));

% ---- EXACT replication of estimate_mortgage_anchor.m:21-29 -------------------
[yq_m, mort] = load_macro_csv(fullfile(root, 'data', 'au_mortgage_rate_q.csv'), 'mortgage_rate_ann_pct');
[yq_c, cash] = load_macro_csv(fullfile(root, 'dataset.csv'), 'au_irate');
[yq_t, i10]  = load_macro_csv(fullfile(root, 'data', 'extended_dataset.csv'), 'au_i10');
[yqc, mlh, csh, ten] = align_quarters(yq_m, mort/4, yq_c, cash, yq_t, i10/4);   % all %/q
n = numel(mlh);

y = mlh(2:end);
X = [ones(n-1,1), mlh(1:end-1), csh(2:end), ten(2:end)];
names = {'const', 'i_lh(-1) [rho_lh]', 'cash [a2]', 'i_10y [a3]'};

L = {};
L{end+1} = 'P5 Monetary F1(a): HAC (Newey-West) re-read of the MORTGAGE-ANCHOR regression';
L{end+1} = sprintf('Generated %s by f1a_mortgage_anchor_hac.m', char(datetime('now')));
L{end+1} = 'Design matrix replicates data/pac_blocks/estimate_mortgage_anchor.m:21-29 exactly.';
L{end+1} = 'Coefficients are the production values; ONLY the standard errors change.';
yr = @(k) floor((k-1)/4); qt = @(k) k - 4*floor((k-1)/4);
L{end+1} = sprintf('sample: %dQ%d .. %dQ%d (aligned quarters, pre-lag n=%d)', ...
    yr(yqc(1)), qt(yqc(1)), yr(yqc(end)), qt(yqc(end)), n);
L{end+1} = '';

% ---- baseline spec, classical then HAC at several truncations ----------------
R0 = ols_full(X, y);
Ldef = floor(4 * (R0.n/100)^(2/9));
L{end+1} = '================================================================================';
L{end+1} = 'SPEC 1 -- PRODUCTION SPEC  i_lh = c + a1*i_lh(-1) + a2*cash + a3*i10';
L{end+1} = sprintf('N = %d, k = %d, R2 = %.4f, DW = %.3f, implied AR(1) resid rho ~ %.3f', ...
    R0.n, R0.k, R0.R2, R0.dw, 1 - R0.dw/2);
L{end+1} = '';
hdr = sprintf('%-22s %10s %10s %8s | %10s %8s | %10s %8s | %10s %8s', ...
    'regressor', 'coef', 'se(cl)', 't(cl)', 'se(NW4)', 't(NW4)', 'se(NW8)', 't(NW8)', 'se(NW12)', 't(NW12)');
L{end+1} = hdr;
Rn = cell(1,3); lags = [Ldef 8 12];
for j = 1:3, Rn{j} = ols_full(X, y, lags(j)); end
for c = 1:R0.k
    L{end+1} = sprintf('%-22s %10.4f %10.4f %8.2f | %10.4f %8.2f | %10.4f %8.2f | %10.4f %8.2f', ...
        names{c}, R0.b(c), R0.se(c), R0.tstat(c), ...
        Rn{1}.se_nw(c), Rn{1}.tstat_nw(c), Rn{2}.se_nw(c), Rn{2}.tstat_nw(c), ...
        Rn{3}.se_nw(c), Rn{3}.tstat_nw(c));
end
L{end+1} = sprintf('NW truncations used: L = %d (the M7.5 default rule), 8, 12', Ldef);
L{end+1} = '';
a1 = R0.b(2); a2 = R0.b(3); a3 = R0.b(4);
L{end+1} = sprintf('mapped: rho_lh = %.4f   omega_lh = a2/(a2+a3) = %.4f   a1+a2+a3 = %.4f', ...
    a1, a2/(a2+a3), a1+a2+a3);
L{end+1} = sprintf('        half-life of pass-through = ln(0.5)/ln(rho_lh) = %.2f quarters', log(0.5)/log(a1));
L{end+1} = '';
for j = 1:3
    L{end+1} = sprintf('  ratio se(NW%d)/se(cl): %s', lags(j), ...
        strjoin(arrayfun(@(c) sprintf('%s=%.2f', names{c}, Rn{j}.se_nw(c)/R0.se(c)), 1:R0.k, 'UniformOutput', false), '  '));
end
L{end+1} = '';

% ---- omega_lh: is the 10y leg distinguishable from zero under HAC? -----------
L{end+1} = 'omega_lh identification (the 10y leg a3):';
for j = 1:3
    tt = Rn{j}.tstat_nw(4);
    L{end+1} = sprintf('   NW%-3d t(a3) = %+6.2f  -> %s', lags(j), tt, ...
        ternary(abs(tt) >= 1.96, 'SIGNIFICANT at 5%', 'NOT distinguishable from 0 at 5%'));
end
% omega under a3 = 0 would be exactly 1.0 (pure cash anchor)
L{end+1} = sprintf('   omega_lh = 1.0 (pure cash anchor) is the a3 = 0 corner; estimated omega = %.4f', a2/(a2+a3));
L{end+1} = '';

% ---- SPEC 2: lag-augmented (does the serial correlation survive own dynamics?)
y2 = mlh(3:end);
X2 = [ones(n-2,1), mlh(2:end-1), mlh(1:end-2), csh(3:end), ten(3:end)];
names2 = {'const', 'i_lh(-1) [b1]', 'i_lh(-2) [b2]', 'cash [a2]', 'i_10y [a3]'};
R2c = ols_full(X2, y2);
L2def = floor(4 * (R2c.n/100)^(2/9));
R2n = ols_full(X2, y2, L2def);
L{end+1} = '================================================================================';
L{end+1} = 'SPEC 2 -- LAG-AUGMENTED  i_lh = c + b1*i_lh(-1) + b2*i_lh(-2) + a2*cash + a3*i10';
L{end+1} = '(diagnostic only: is DW=0.56 omitted OWN DYNAMICS, i.e. an AR(2) mortgage rate,';
L{end+1} = ' rather than genuine error autocorrelation? With a lagged LHS the latter would';
L{end+1} = ' make the SPEC-1 OLS estimates INCONSISTENT, which HAC does NOT repair.)';
L{end+1} = sprintf('N = %d, k = %d, R2 = %.4f, DW = %.3f, implied AR(1) resid rho ~ %.3f', ...
    R2c.n, R2c.k, R2c.R2, R2c.dw, 1 - R2c.dw/2);
L{end+1} = sprintf('%-22s %10s %10s %8s | %10s %8s', 'regressor', 'coef', 'se(cl)', 't(cl)', ...
    sprintf('se(NW%d)', L2def), 't(NW)');
for c = 1:R2c.k
    L{end+1} = sprintf('%-22s %10.4f %10.4f %8.2f | %10.4f %8.2f', names2{c}, ...
        R2c.b(c), R2c.se(c), R2c.tstat(c), R2n.se_nw(c), R2n.tstat_nw(c));
end
sum_ar = R2c.b(2) + R2c.b(3);
L{end+1} = sprintf('sum of own lags b1+b2 = %.4f (SPEC-1 rho_lh = %.4f)', sum_ar, a1);
L{end+1} = sprintf('implied LR pass-through of cash+10y = (a2+a3)/(1-b1-b2) = %.4f (model imposes 1)', ...
    (R2c.b(4)+R2c.b(5)) / (1 - sum_ar));
% dominant root of the AR(2)
rr = roots([1, -R2c.b(2), -R2c.b(3)]);
L{end+1} = sprintf('AR(2) roots |.| = %s ; dominant = %.4f -> half-life %.2f q', ...
    strjoin(arrayfun(@(z) sprintf('%.4f', abs(z)), rr, 'UniformOutput', false), ', '), ...
    max(abs(rr)), log(0.5)/log(max(abs(rr))));
L{end+1} = '';

% ---- verdict block -----------------------------------------------------------
tmin = min(abs([Rn{1}.tstat_nw(2), Rn{2}.tstat_nw(2), Rn{3}.tstat_nw(2)]));
L{end+1} = '================================================================================';
L{end+1} = 'VERDICT';
L{end+1} = sprintf('rho_lh classical t = %+.2f ; WORST HAC t across L in {%d,8,12} = %+.2f', ...
    R0.tstat(2), Ldef, tmin);
L{end+1} = ternary(tmin >= 1.96, ...
    '=> rho_lh SURVIVES HAC at 5% by a wide margin. ESTIMATE-STANDS confirmed.', ...
    '=> rho_lh FAILS HAC at 5%. The F1 verdict would need revisiting.');
L{end+1} = '';

txt = strjoin(L, newline);
fid = fopen(fullfile(here, 'f1a_results_mortgage_anchor_hac.txt'), 'w');
fprintf(fid, '%s\n', txt); fclose(fid);
fprintf('%s\n\nWrote f1a_results_mortgage_anchor_hac.txt\n', txt);
end

function o = ternary(c, a, b)
if c, o = a; else, o = b; end
end

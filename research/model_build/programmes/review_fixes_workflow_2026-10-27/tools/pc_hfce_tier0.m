function pc_hfce_tier0(out)
% pc_hfce_tier0 -- Tier 0 for R381 (principal 2026-10-30: "Build true HFCE deflator"). AU_PI_C's history IS the ABS HFCE IPD (row SP.H2c), which
% contains fuel and food; its law (prices.mod) carries neither, so res_AU_PI_C absorbs them. On the data-launched history (auspac_baseline init),
% regress res_AU_PI_C on the CPI energy and food inflation gaps (AU_PI_AU_EN - AU_PIBAR, AU_PI_AU_FOOD - AU_PIBAR), contemporaneous and with one
% lag, full sample and ex-2020Q1-2021Q4. Prior: the legs ~ the HFCE expenditure shares of fuel/energy (~0.04-0.05) and food (~0.10).
% CONTROL C0: res_AU_PI_C recomputed as data - law (equation.evaluate on the AU_PI_C equation) equals the dumped residual to 1e-9.
% Token 'PC HFCE TIER0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('PC HFCE TIER0 | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
evalc('[init, ~, ~, last] = auspac_baseline(40);');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)];
g = @(nm) init.(nm).data;
r = g('res_AU_PI_C'); pv = @(nm) M_.params(strcmp(M_.param_names, nm)); om = pv('au_pc_omega'); rh = pv('au_pc_rho');
law = rh*L(g('AU_PI_C'),1) + (1-rh)*((1-om)*(pv('au_pc_w_nm')*100*[nan; diff(log(g('AU_PQ_NM')))] + pv('au_pc_w_nmk')*g('AU_PI_G')) + om*g('AU_PI_M')) ...
    + pv('au_pc_gst')*g('AU_TAU_GST_GAP') + pv('au_b_ecm_pc')*((1-om)*L(g('AU_P_QNM_L'),1) + om*L(g('AU_P_M_L'),1) - L(g('AU_P_C_L'),1) - (1-om)*L(g('AU_P_STAR_L'),1) - pv('au_pc_lvl0'));
r2 = g('AU_PI_C') - law;   % the law without its residual (prices.mod AU_PI_C)
okc = isfinite(r) & isfinite(r2); c0 = max(abs(r(okc) - r2(okc))) < 1e-9;
p('C0 res_AU_PI_C vs data - law: max|diff| %.2e -> %d (%d q)\n', max(abs(r(okc) - r2(okc))), c0, sum(okc));
en = g('AU_PI_AU_EN') - g('AU_PIBAR'); fo = g('AU_PI_AU_FOOD') - g('AU_PIBAR'); pic = g('AU_PI_C');
ok0 = isfinite(r) & isfinite(en) & isfinite(fo) & isfinite(L(en,1)) & isfinite(L(fo,1));
p('sample %s..%s (%d q) | sd res %.4f, sd en gap %.4f, sd food gap %.4f (%%/q) | corr(res, en) %.3f, corr(res, food) %.3f\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, sum(ok0), ...
  std(r(ok0)), std(en(ok0)), std(fo(ok0)), corr(r(ok0), en(ok0)), corr(r(ok0), fo(ok0)));
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
for xc = [false true]
    D = zeros(n, 0); if xc, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, end
    one = ones(n,1);
    [b, se] = ols(r(ok0), [en(ok0) fo(ok0) one(ok0) D(ok0,:)]);
    p('ex-covid %d, contemporaneous: energy %+.4f (se %.4f, t %+5.2f) | food %+.4f (se %.4f, t %+5.2f) | const %+.4f\n', xc, b(1), se(1), b(1)/se(1), b(2), se(2), b(2)/se(2), b(3));
    X = [en fo L(en,1) L(fo,1) one D]; [b, se] = ols(r(ok0), X(ok0,:));
    p('ex-covid %d, + one lag   : energy %+.4f (t %+5.2f), lag %+.4f (t %+5.2f) | food %+.4f (t %+5.2f), lag %+.4f (t %+5.2f) | sum en %+.4f, sum food %+.4f\n', xc, ...
      b(1), b(1)/se(1), b(3), b(3)/se(3), b(2), b(2)/se(2), b(4), b(4)/se(4), b(1)+b(3), b(2)+b(4));
end
% R381 FORM: the legs quasi-differenced at the law's own rho, a*(x_t - rho*x_{t-1}), so P_C inflation takes a*x once and the LEVEL moves a*x level
for xc = [false true]
    D = zeros(n, 0); if xc, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, end
    one = ones(n,1); qe = en - rh*L(en,1); qf = fo - rh*L(fo,1);
    X = [qe qf one D]; [b, se] = ols(r(ok0), X(ok0,:));
    p('R381 form ex-covid %d: energy a_en %+.4f (se %.4f, t %+5.2f) | food a_food %+.4f (se %.4f, t %+5.2f)\n', xc, b(1), se(1), b(1)/se(1), b(2), se(2), b(2)/se(2));
end
p('memo: CPI weights energy %.3f, food %.3f; the law''s import weight omega %.4f x energy import weight %.2f\n', M_.params(strcmp(M_.param_names,'au_cpi_w_en')), ...
  M_.params(strcmp(M_.param_names,'au_cpi_w_food')), M_.params(strcmp(M_.param_names,'au_pc_omega')), M_.params(strcmp(M_.param_names,'au_wm_e')));
p('PC HFCE TIER0: %s\n', ternary(c0, 'DONE', 'CONTROL FAILED'));
end
function [b, se] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*inv(X'*X)));
end
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end

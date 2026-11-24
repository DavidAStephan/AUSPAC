% tr3_ols_t0 -- TIER 0 for the trend screen's second tier (2026-11-22, review item 3): the two laws their blocks fit by OLS, as the blocks fit them,
% with target trends added as regressors that stay OUT of the law (batch TR2's method).
%   (A) public consumption, auspac/blocks/fiscal.m:1146-1159 (the native comparator fit; the model carries the reference's speed)
%   (B) house prices, auspac/blocks/dwelling.m REVIEW ROW 4.3 (:296-312)
% A read: no wall, no verdict. ENV: DI_DB (dbase_updated.mat), DI_OBJ (auspac_model_object.json), DI_OUT.
db = dseries(getenv('DI_DB')); fid = fopen(getenv('DI_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
P = jsondecode(fileread(getenv('DI_OBJ'))); pn = arrayfun(@(p) string(p.name), P.param); pvv = arrayfun(@(p) p.value, P.param); pv = @(nm) pvv(pn == nm);
g = @(n) db{n}.data; L = @(x) [NaN; x(1:end-1)]; n = db.nobs; one = ones(n,1); tr = (1:n)'; qi = @(s) find(db.dates == dates(s), 1);
cv = false(n,1); cv(qi('2020Q1'):qi('2021Q4')) = true; in95 = tr >= qi('1995Q1');
fprintf(fid, 'TREND SCREEN SECOND TIER, OLS LAWS | %s | data to %s | stamp %s\n', getenv('DI_DB'), char(db.dates(end)), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ---------------------------------------------------------------- (A) public consumption
lg = log(g('AU_G')); gap = L(g('AU_G_O')) - L(lg);
fprintf(fid, '\n=== (A) public consumption | model: au_ecm_pac_g %.4f, au_g_pac_L1 %.4f, au_g_g %.4f %% a quarter\n', pv('au_ecm_pac_g'), pv('au_g_pac_L1'), pv('au_g_g'));
fprintf(fid, 'dlog G - g = rho (dlog G(-1) - g) + b gap(-1) [+ c + g1 t + g2 kink]; plain OLS t; target trend = 400 g/b %% a year\n');
for gq = [0.75, pv('au_g_g')]
    gG = gq/100; y = [NaN; diff(lg)] - gG; yl = L([NaN; diff(lg)]) - gG; lab0 = sprintf('g %.4f', gq);
    ols(fid, [lab0 ' | as the block (no constant)'], y, [gap, yl], in95, 1, 0);
    ols(fid, [lab0 ' | constant'], y, [gap, yl, one], in95, 1, 0);
    ols(fid, [lab0 ' | constant, own lag imposed 0 (the model)'], y, [gap, one], in95, 1, 0);
    ols(fid, [lab0 ' | constant + linear trend'], y, [gap, yl, one, L(tr)], in95, 1, 4);
    for kd = {'2008Q3', '2011Q3', '2013Q3', '2015Q3'}
        ols(fid, [lab0 ' | linear + kink ' kd{1}], y, [gap, yl, one, L(tr), L(min(tr, qi(kd{1})))], in95, 1, 4);
    end
    ols(fid, [lab0 ' | linear + kink 2011Q3, ex 2020-21'], y, [gap, yl, one, L(tr), L(min(tr, qi('2011Q3')))], in95 & ~cv, 1, 4);
    ols(fid, [lab0 ' | linear + kink 2011Q3, to 2019Q4'], y, [gap, yl, one, L(tr), L(min(tr, qi('2011Q3')))], in95 & tr <= qi('2019Q4'), 1, 4);
    ols(fid, [lab0 ' | linear + kink 2011Q3, own lag 0'], y, [gap, one, L(tr), L(min(tr, qi('2011Q3')))], in95, 1, 3);
    ols(fid, [lab0 ' | kinked trend alone 2011Q3'], y, [gap, yl, one, L(min(tr, qi('2011Q3')))], in95, 1, 4);
end
k = in95 & isfinite(gap); Z = [one(k), tr(k)]; bz = Z\gap(k); fprintf(fid, 'the gap on the sample: mean %+.4f, OLS trend %+.3f %% a year\n', mean(gap(k)), 400*bz(2));

% ---------------------------------------------------------------- (B) house prices
dl = g('AU_DLN_PH'); rr = (g('AU_I_GAP') - g('AU_PI_GAP'))/100; gp = -(L(g('AU_PH_GAP')) - L(g('AU_PH_EQ'))); hd = L(g('AU_HD_GAP'));
fprintf(fid, '\n=== (B) house prices | model: au_rho_ph %.4f, au_lambda_ph %.4f, au_alpha_ph_r %.4f, au_alpha_ph_hd %.4f\n', pv('au_rho_ph'), pv('au_lambda_ph'), pv('au_alpha_ph_r'), pv('au_alpha_ph_hd'));
fprintf(fid, 'dln PH = rho dln PH(-1) + r real rate(-1) + lam (-(gap - eq)(-1)) + hd housing demand(-1) [+ c + g1 t + g2 kink]; the speed lam is printed first\n');
X0 = [gp, L(dl), L(rr), hd];
ols(fid, 'as the block (ex 2020-21, no constant)', dl, X0, in95 & ~cv, 1, 0);
ols(fid, 'constant, ex 2020-21', dl, [X0, one], in95 & ~cv, 1, 0);
ols(fid, 'constant + linear trend, ex 2020-21', dl, [X0, one, L(tr)], in95 & ~cv, 1, 6);
for kd = {'2003Q4', '2008Q3', '2011Q3', '2017Q3'}
    ols(fid, ['linear + kink ' kd{1} ', ex 2020-21'], dl, [X0, one, L(tr), L(min(tr, qi(kd{1})))], in95 & ~cv, 1, 6);
end
ols(fid, 'linear + kink 2008Q3, full sample', dl, [X0, one, L(tr), L(min(tr, qi('2008Q3')))], in95, 1, 6);
ols(fid, 'linear + kink 2008Q3, to 2019Q4', dl, [X0, one, L(tr), L(min(tr, qi('2008Q3')))], in95 & tr <= qi('2019Q4'), 1, 6);
ols(fid, 'kinked trend alone 2008Q3, ex 2020-21', dl, [X0, one, L(min(tr, qi('2008Q3')))], in95 & ~cv, 1, 6);
ols(fid, 'no constant, full sample', dl, X0, in95, 1, 0);
k = in95 & isfinite(gp); Z = [one(k), tr(k)]; bz = Z\gp(k); fprintf(fid, 'the gap (target less price) on the sample: mean %+.4f, OLS trend %+.3f %% a year; sd %.4f\n', mean(gp(k)), 400*bz(2), std(gp(k)));
fprintf(fid, 'TR3 OLS TIER 0: DONE\n'); disp('TR3 OLS TIER 0: DONE');

function ols(fid, lab, y, X, k, jb, jt)
% jb = the column of the speed; jt = the column of the first trend term (0 = none)
k = k & isfinite(y) & all(isfinite(X), 2); X = X(k, :); y = y(k); b = X\y; e = y - X*b; T = numel(y);
se = sqrt(diag((e'*e)/(T - size(X,2))*inv(X'*X))); t = b./se; %#ok<MINV>
fprintf(fid, '%-52s T %3d | speed %+.4f [%+.2f] | others', lab, T, b(jb), t(jb));
for j = setdiff(1:numel(b), jb), fprintf(fid, ' %+.4f[%+.1f]', b(j), t(j)); end
if jt > 0, fprintf(fid, ' | target trend %+.2f %% a year (first trend term)', 400*b(jt)/b(jb)); end
fprintf(fid, ' | sd %.5f\n', std(e));
end

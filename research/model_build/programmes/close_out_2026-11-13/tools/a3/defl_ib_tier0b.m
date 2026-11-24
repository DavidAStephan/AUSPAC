% defl_ib_tier0b -- TIER 0 for ROW IBD (2026-11-21; the principal's "Yes" to re-estimating the business-investment deflator in FR-BDF's form):
% the law exactly as auspac/blocks/prices.m (3b) fits it (df_ols's sample and Newey-West; the gap from the data base's own levels), with
% FR-BDF's two target trends (2026 update eq. 55: a linear trend and a trend that stops at a kink date) added as regressors that stay OUT of the
% law, like the constant. How robust is the speed to the kink date, to the sample and to COVID dummies? A read. ENV: DI_DB, DI_OUT.
db = dseries(getenv('DI_DB')); fid = fopen(getenv('DI_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
g = @(n) db{n}.data; L = @(x) [NaN; x(1:end-1)]; n = db.nobs; one = ones(n,1); tr = (1:n)';
T = 0.625 + da0(g('AU_PITAR_DEV')); dq = [NaN; 100*diff(log(g('AU_PQ_NM')))]; pim = g('AU_PI_M'); y = g('AU_PI_IB'); wq = 0.678;
gap = L(g('AU_P_IB_STAR_L') - wq*g('AU_P_STAR_L') - g('AU_P_IB_L'));
i94 = find(db.dates == dates('1994Q1'), 1); t = (max(i94, 3):n)';
B = [L(y) - T, dq - T, pim - T, gap];
fprintf(fid, 'ROW IBD TIER 0 | the business-investment deflator law as prices.m (3b) fits it, with target trends | %s to %s | stamp %s\n', char(db.dates(t(1))), char(db.dates(end)), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'y - T = rho (y(-1) - T) + alpha (piQ - T) + beta (piM - T) + b gap(-1) [+ g1 t + g2 kink] + c; weight on the market VA price %.3f (ported); NW(4) t in brackets\n\n', wq);
pr = @(lab, st) fprintf(fid, '%-34s n %3d | rho %+.3f [%+.1f] alpha %+.3f [%+.1f] beta %+.3f [%+.1f] | b %+.4f [%+.2f] | sd %.4f | SSR %.3f\n', lab, st.n, st.b(1), st.t(1), st.b(2), st.t(2), st.b(3), st.t(3), st.b(4), st.t(4), st.sd, st.sd^2*(st.n-1));
st0 = df_ols(y - T, [B, one], {'rho','alpha','beta','b','c'}, t); pr('no trend (the model of record)', st0);
st1 = df_ols(y - T, [B, L(tr), one], {'rho','alpha','beta','b','g1','c'}, t); pr('linear trend', st1);
fprintf(fid, '\nlinear trend + a trend that stops at the kink date (FR-BDF''s form), by kink date:\n');
best = inf; kb = NaN;
for yq = 2000:2019
    for q = [1 3]
        kq = find(db.dates == dates(sprintf('%dQ%d', yq, q)), 1); kk = min(tr, kq);
        st = df_ols(y - T, [B, L(tr), L(kk), one], {'rho','alpha','beta','b','g1','g2','c'}, t);
        ssr = st.sd^2*(st.n-1); if ssr < best, best = ssr; kb = kq; end
        fprintf(fid, '  kink %dQ%d | b %+.4f [%+.2f] | rho %+.3f alpha %+.3f beta %+.3f | target trend before %+.2f, after %+.2f %% a year | SSR %.3f\n', yq, q, st.b(4), st.t(4), st.b(1), st.b(2), st.b(3), ...
            -4*(st.b(5) + st.b(6))/st.b(4), -4*st.b(5)/st.b(4), ssr);
    end
end
fprintf(fid, 'best-fitting kink: %s\n\n', char(db.dates(kb)));
kk = min(tr, kb); kq3 = find(db.dates == dates('2008Q3'), 1); k08 = min(tr, kq3);
X = [B, L(tr), L(kk), one]; nm = {'rho','alpha','beta','b','g1','g2','c'};
pr(sprintf('kink %s, full sample', char(db.dates(kb))), df_ols(y - T, X, nm, t));
pr('kink 2008Q3, full sample', df_ols(y - T, [B, L(tr), L(k08), one], nm, t));
i19 = find(db.dates == dates('2019Q4'), 1);
pr(sprintf('kink %s, to 2019Q4', char(db.dates(kb))), df_ols(y - T, X, nm, t(t <= i19)));
pr('kink 2008Q3, to 2019Q4', df_ols(y - T, [B, L(tr), L(k08), one], nm, t(t <= i19)));
pr('no trend, to 2019Q4', df_ols(y - T, [B, one], {'rho','alpha','beta','b','c'}, t(t <= i19)));
dm = zeros(n, 3); cq = {'2020Q1','2020Q2','2020Q4'}; for j = 1:3, dm(db.dates == dates(cq{j}), j) = 1; end
pr(sprintf('kink %s + 3 COVID dummies', char(db.dates(kb))), df_ols(y - T, [B, L(tr), L(kk), dm, one], [nm(1:6), {'d1','d2','d3','c'}], t));
pr('kink 2008Q3 + 3 COVID dummies', df_ols(y - T, [B, L(tr), L(k08), dm, one], [nm(1:6), {'d1','d2','d3','c'}], t));
i00 = find(db.dates == dates('2000Q1'), 1);
pr('kink 2008Q3, from 2000Q1 (FR-BDF)', df_ols(y - T, [B, L(tr), L(k08), one], nm, t(t >= i00)));
% the gap itself: is it stationary around the trends? an ADF-type regression of the detrended gap (no lags, 4 lags)
gt = gap(t); for spec = 1:3
    switch spec, case 1, Z = one(t); lab = 'a constant'; case 2, Z = [one(t), tr(t)]; lab = 'a linear trend'; case 3, Z = [one(t), tr(t), k08(t)]; lab = 'linear + kink 2008Q3'; end
    u = gt - Z*(Z\gt); du = diff(u); ul = u(1:end-1); r0 = ul\du; e = du - ul*r0; se = sqrt((e'*e)/(numel(du)-1)/(ul'*ul));
    fprintf(fid, 'the level gap less %-22s: sd %.2f log points; Dickey-Fuller coefficient %+.3f (t %+.2f; first-order autocorrelation %.3f)\n', lab, std(u), r0, r0/se, (u(2:end)'*u(1:end-1))/(u(1:end-1)'*u(1:end-1)));
end
fprintf(fid, 'ROW IBD TIER 0: DONE\n'); disp('ROW IBD TIER 0: DONE');
function x = da0(x), x(~isfinite(x)) = 0; end

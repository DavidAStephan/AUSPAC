% tr_ols_t0 -- TIER 0 for BATCH TR2 (2026-11-22; the principal's "1,2 and 3 all together" after the all-ECM trend screen, evidence/a3/pg/
% ecm_trend_screen.txt): the two laws of the batch that their blocks fit by OLS, EXACTLY as the blocks fit them, with target trends added as
% regressors that stay OUT of the law (like the constant; the baseline re-bases both laws at the launch, auspac_baseline.m 'H' mode and ROW SP.LD2a).
%   (A) non-energy import prices, auspac/blocks/prices.m (1a): df_ols from 1994Q1, Newey-West(4); a linear trend and one that stops at a kink date
%   (B) public investment, auspac/blocks/fiscal.m ROW IGE: OLS over the block's range, plain standard errors, the real-and-stable-roots assert
% How robust is each speed to the trend's form, the kink date, the sample end and COVID dummies? A read: no wall, no verdict. ENV: DI_DB, DI_OUT.
db = dseries(getenv('DI_DB')); fid = fopen(getenv('DI_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
g = @(n) db{n}.data; L = @(x) [NaN; x(1:end-1)]; n = db.nobs; one = ones(n,1); tr = (1:n)';
qi = @(s) find(db.dates == dates(s), 1); kink = @(s) min(tr, qi(s));
fprintf(fid, 'BATCH TR2 TIER 0 (OLS laws) | %s | data to %s | stamp %s\n', getenv('DI_DB'), char(db.dates(end)), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ---------------------------------------------------------------- (A) non-energy import prices
T = 0.625 + da0(g('AU_PITAR_DEV')); dq = [NaN; 100*diff(log(g('AU_PQ_NM')))]; y = g('AU_PI_M_NE'); pcm = g('AU_PCM_AUD_L');
gap = L(g('AU_P_M_NE_STAR_L') - g('AU_P_STAR_L') - g('AU_P_M_NE_L')); t = (max(qi('1994Q1'), 3):n)';
B = [L(y) - T, dq - T, [NaN; diff(pcm)], gap]; nm0 = {'rho','alpha','sr','b'};
fprintf(fid, '\n=== (A) non-energy import prices, as prices.m (1a) fits the law | %s to %s\n', char(db.dates(t(1))), char(db.dates(end)));
fprintf(fid, 'y - T = rho (y(-1) - T) + alpha (piQ - T) + sr d(A$ foreign price) + b gap(-1) [+ g1 t + g2 kink] + c; NW(4) t in brackets; target trend = 4 g/b %% a year\n');
pr = @(lab, st) fprintf(fid, '%-36s n %3d | rho %+.3f [%+.1f] alpha %+.3f [%+.1f] sr %+.3f [%+.1f] | b %+.4f [%+.2f] | sd %.4f | SSR %.3f\n', lab, st.n, st.b(1), st.t(1), st.b(2), st.t(2), st.b(3), st.t(3), st.b(4), st.t(4), st.sd, st.sd^2*(st.n-1));
st0 = df_ols(y - T, [B, one], [nm0, {'c'}], t); pr('no trend (the model of record)', st0);
st1 = df_ols(y - T, [B, L(tr), one], [nm0, {'g1','c'}], t); pr('linear trend', st1);
fprintf(fid, '   linear trend: g1 %+.5f [%+.2f]; target trend %+.2f %% a year\n', st1.b(5), st1.t(5), 4*st1.b(5)/st1.b(4));
best = inf; kb = NaN;
for yq = 2000:2019
    for q = [1 3]
        kq = qi(sprintf('%dQ%d', yq, q)); st = df_ols(y - T, [B, L(tr), L(min(tr, kq)), one], [nm0, {'g1','g2','c'}], t);
        ssr = st.sd^2*(st.n-1); if ssr < best, best = ssr; kb = kq; end
        fprintf(fid, '  kink %dQ%d | b %+.4f [%+.2f] | rho %+.3f alpha %+.3f sr %+.3f | g1 [%+.1f] g2 [%+.1f] | target trend before %+.2f, after %+.2f %% a year | SSR %.3f\n', yq, q, st.b(4), st.t(4), ...
            st.b(1), st.b(2), st.b(3), st.t(5), st.t(6), 4*(st.b(5) + st.b(6))/st.b(4), 4*st.b(5)/st.b(4), ssr);
    end
end
fprintf(fid, 'best-fitting kink: %s\n', char(db.dates(kb)));
nm = [nm0, {'g1','g2','c'}]; i19 = qi('2019Q4'); i00 = qi('2000Q1');
dm = zeros(n, 3); cq = {'2020Q1','2020Q2','2020Q4'}; for j = 1:3, dm(qi(cq{j}), j) = 1; end
for kd = {'2011Q3', '2008Q3'}
    K = kink(kd{1}); X = [B, L(tr), L(K), one];
    pr(sprintf('kink %s, full sample', kd{1}), df_ols(y - T, X, nm, t));
    pr(sprintf('kink %s, to 2019Q4', kd{1}), df_ols(y - T, X, nm, t(t <= i19)));
    pr(sprintf('kink %s, from 2000Q1', kd{1}), df_ols(y - T, X, nm, t(t >= i00)));
    pr(sprintf('kink %s + 3 COVID dummies', kd{1}), df_ols(y - T, [B, L(tr), L(K), dm, one], [nm(1:6), {'d1','d2','d3','c'}], t));
    stk = df_ols(y - T, [B, L(K), one], [nm0, {'g2','c'}], t); pr(sprintf('kinked trend ALONE, %s', kd{1}), stk);
    fprintf(fid, '   kinked trend alone: g2 %+.5f [%+.2f]; target trend before %+.2f %% a year, none after\n', stk.b(5), stk.t(5), 4*stk.b(5)/stk.b(4));
end
pr('no trend, to 2019Q4', df_ols(y - T, [B, one], [nm0, {'c'}], t(t <= i19)));
gt = gap(t); for spec = 1:4
    switch spec, case 1, Z = one(t); lab = 'a constant'; case 2, Z = [one(t), tr(t)]; lab = 'a linear trend';
        case 3, Z = [one(t), tr(t), min(tr(t), qi('2008Q3'))]; lab = 'linear + kink 2008Q3'; case 4, Z = [one(t), tr(t), min(tr(t), qi('2011Q3'))]; lab = 'linear + kink 2011Q3'; end
    dfline(fid, gt, Z, lab, 'log points x 100');
end

% ---------------------------------------------------------------- (B) public investment
P = jsondecode(fileread(getenv('DI_OBJ'))); pn = arrayfun(@(p) string(p.name), P.param); pvv = arrayfun(@(p) p.value, P.param); pv = @(nm) pvv(pn == nm);
gg = pv('au_g_g')/100; l = log(g('AU_IG')); tg = g('AU_QN_G_TARGET');
yb = [NaN; diff(l)] - gg; lag = L([NaN; diff(l)]) - gg; gp = L(tg) - L(l); tb = (qi('1995Q1'):n)'; tb = tb(isfinite(yb(tb)) & isfinite(lag(tb)) & isfinite(gp(tb)));
fprintf(fid, '\n=== (B) public investment, as fiscal.m ROW IGE fits the law | %s to %s (T %d) | model of record: au_rho_ig %+.4f, au_b_ig %+.4f\n', char(db.dates(tb(1))), char(db.dates(tb(end))), numel(tb), pv('au_rho_ig'), pv('au_b_ig'));
fprintf(fid, 'dlog IG - g = c + rho (dlog IG(-1) - g) + b (target(-1) - log IG(-1)) [+ g1 t + g2 kink]; plain OLS t in brackets (the block''s); target trend = 400 g/b %% a year\n');
specs = {'no trend (the model of record)', zeros(n,0); 'linear trend', L(tr); 'linear + kink 2008Q3', [L(tr), L(kink('2008Q3'))]; 'linear + kink 2011Q3', [L(tr), L(kink('2011Q3'))]; ...
         'linear + kink 2013Q3', [L(tr), L(kink('2013Q3'))]; 'linear trend + 3 COVID dummies', [L(tr), dm]};
for s = 1:size(specs, 1)
    for smp = 1:2
        tt = tb; lab = specs{s,1}; if smp == 2, tt = tb(tb <= i19); lab = [lab ', to 2019Q4']; if s == 6, continue, end, end %#ok<AGROW>
        X = [one(tt), lag(tt), gp(tt), specs{s,2}(tt,:)]; b = X\yb(tt); e = yb(tt) - X*b; se = sqrt(diag(((e'*e)/(numel(tt) - size(X,2)))*inv(X'*X))); %#ok<MINV>
        r = roots([1, -(1 + b(2) - b(3)), b(2)]); rs = sprintf('roots %+.3f, %+.3f', real(r(1)), real(r(2))); if any(abs(imag(r)) > 1e-12), rs = sprintf('COMPLEX roots %.3f +/- %.3fi (modulus %.3f)', real(r(1)), abs(imag(r(1))), abs(r(1))); end
        fprintf(fid, '%-40s T %3d | rho %+.4f [%+.2f] | b %+.4f [%+.2f] | %s | sd %.5f | SSR %.6f', lab, numel(tt), b(2), b(2)/se(2), b(3), b(3)/se(3), rs, std(e), e'*e);
        if size(specs{s,2}, 2) >= 1 && s ~= 6, fprintf(fid, ' | g1 [%+.2f] target trend %+.2f %% a year', b(4)/se(4), 400*b(4)/b(3)); end
        if size(specs{s,2}, 2) == 2 && s ~= 6, fprintf(fid, ' after, %+.2f before; g2 [%+.2f]', 400*(b(4) + b(5))/b(3), b(5)/se(5)); end
        fprintf(fid, '\n');
    end
end
gt = gp(tb); dfline(fid, gt, one(tb), 'a constant', 'log points'); dfline(fid, gt, [one(tb), tr(tb)], 'a linear trend', 'log points');
fprintf(fid, 'BATCH TR2 TIER 0 OLS: DONE\n'); disp('BATCH TR2 TIER 0 OLS: DONE');

function dfline(fid, gt, Z, lab, unit)
% the level gap less its deterministic part: sd, and a Dickey-Fuller regression with no lags
bz = Z\gt; u = gt - Z*bz; du = diff(u); ul = u(1:end-1); r0 = ul\du; e = du - ul*r0; se = sqrt((e'*e)/(numel(du)-1)/(ul'*ul));
fprintf(fid, 'the level gap less %-22s: sd %.3f %s; Dickey-Fuller coefficient %+.3f (t %+.2f)\n', lab, std(u), unit, r0, r0/se);
end
function x = da0(x), x(~isfinite(x)) = 0; end

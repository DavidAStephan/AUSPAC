% pht_kink_t0 -- TIER 0 for row PHT (2026-11-22, review item 3): the house-price law of dwelling.m REVIEW ROW 4.3 with a linear trend and a trend that
% stops at a kink date, on a half-yearly grid of kink dates: the speed, its t against zero and against the reference's 0.184, the other three
% coefficients and the residual sum of squares, so the kink date is chosen by fit and its sensitivity is on the record. A read. ENV: DI_DB, DI_OUT.
db = dseries(getenv('DI_DB')); fid = fopen(getenv('DI_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
g = @(n) db{n}.data; L = @(x) [NaN; x(1:end-1)]; n = db.nobs; one = ones(n,1); tr = (1:n)'; qi = @(s) find(db.dates == dates(s), 1);
cv = false(n,1); cv(qi('2020Q1'):qi('2021Q4')) = true; in95 = tr >= qi('1995Q1'); ref = 0.184;
dl = g('AU_DLN_PH'); rr = (g('AU_I_GAP') - g('AU_PI_GAP'))/100; gp = -(L(g('AU_PH_GAP')) - L(g('AU_PH_EQ'))); hd = L(g('AU_HD_GAP')); X0 = [gp, L(dl), L(rr), hd];
fprintf(fid, 'HOUSE-PRICE LAW, KINK GRID | %s | stamp %s\n', getenv('DI_DB'), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'columns: speed [t; t against the reference 0.184] | persistence [t] | real rate [t] | housing demand [t] | trend t, kink t | SSR\n');
for smp = 1:2
    k0 = in95 & ~cv; lab = 'ex 2020-21'; if smp == 2, k0 = in95; lab = 'full sample'; end
    best = inf; bq = '';
    for yq = 1999:2019, for q = [1 3]
        s = sprintf('%dQ%d', yq, q); X = [X0, one, L(tr), L(min(tr, qi(s)))]; k = k0 & isfinite(dl) & all(isfinite(X), 2);
        b = X(k,:)\dl(k); e = dl(k) - X(k,:)*b; se = sqrt(diag((e'*e)/(sum(k) - size(X,2))*inv(X(k,:)'*X(k,:)))); t = b./se; ssr = e'*e; %#ok<MINV>
        if ssr < best, best = ssr; bq = s; end
        fprintf(fid, '%s kink %s | %+.4f [%+.2f; %+.2f] | %+.4f [%+.1f] | %+.4f [%+.1f] | %+.4f [%+.1f] | %+.1f, %+.1f | %.6f\n', lab, s, b(1), t(1), (b(1) - ref)/se(1), b(2), t(2), b(3), t(3), b(4), t(4), t(6), t(7), ssr);
    end, end
    fprintf(fid, '%s: best-fitting kink %s (T %d)\n\n', lab, bq, sum(k));
end
fprintf(fid, 'PHT KINK TIER 0: DONE\n'); disp('PHT KINK TIER 0: DONE');

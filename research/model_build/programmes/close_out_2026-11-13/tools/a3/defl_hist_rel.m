% defl_hist_rel -- the deflator audit (2026-11-21), the history leg, second read. The balanced path holds every relative price flat. Which
% relative prices TRENDED on history? (1) the mean of every inflation rate the data base carries, less the mean market value-added price
% inflation (100 x dlog AU_PQ_NM), over the whole history and over the last 40 quarters, with a Newey-West t (4 lags) on the differential;
% (2) for each law's residual: its time trend a quarter (a law with an error-correction term carries its level constant in the residual, so the
% MEAN is not a drift; a TREND in the residual is a level the law's long-run target is losing). A read. ENV: DH_OUT, DH_DB.
db = dseries(getenv('DH_DB')); nm = db.name;
fid = fopen(getenv('DH_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'DEFLATOR HISTORY, RELATIVE INFLATION | %s to %s | stamp %s\n', char(db.dates(1)), char(db.dates(end)), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
pq = db{'AU_PQ_NM'}.data; ref = [NaN; 100*diff(log(pq))];
w = db{'AU_W'}.data; dw = [NaN; 100*diff(log(w))]; pl = db{'AU_PROD_LAB'}.data; dpl = [NaN; 100*diff(pl)];
list = nm(~cellfun(@isempty, regexp(nm, '^AU_PI_(AU|AU_CORE|AU_EN|AU_FOOD|AU_RENT|AU_TRAD|AU_NONTRAD|C|G|IB|IH|M|M_E|M_NE|XAG|XNR|XRES|W_M|W_NMK)$', 'once')));
fprintf(fid, '\n(1) mean inflation less mean market VA price inflation (AU_PQ_NM), per cent a quarter (x4 for a year)\n');
fprintf(fid, '%-28s %5s %10s %10s %8s | %10s %10s\n', 'series', 'n', 'own mean', 'less PQ_NM', 'NW t', 'last40 own', 'less PQ_NM');
rows = [list(:); {'AU_PI_Q_DW (already relative)'; 'AU_PI_Q_M (already relative)'; 'wage: 100 dlog AU_W'; 'wage less productivity'}];
for k = 1:numel(rows)
    switch rows{k}
        case 'AU_PI_Q_DW (already relative)', x = db{'AU_PI_Q_DW'}.data; d = x; 
        case 'AU_PI_Q_M (already relative)',  x = db{'AU_PI_Q_M'}.data; d = x;
        case 'wage: 100 dlog AU_W',           x = dw; d = x - ref;
        case 'wage less productivity',        x = dw - dpl; d = x - ref;
        otherwise,                            x = db{rows{k}}.data; d = x - ref;
    end
    ok = isfinite(d) & isfinite(x); xx = x(ok); dd = d(ok); n = numel(dd); if n < 12, continue, end
    fprintf(fid, '%-28s %5d %+10.4f %+10.4f %+8.2f | %+10.4f %+10.4f\n', rows{k}, n, mean(xx), mean(dd), dh_nwt(dd), mean(xx(max(1,n-39):n)), mean(dd(max(1,n-39):n)));
end
fprintf(fid, 'market VA price inflation itself: mean %+.4f over %d quarters; last 40 %+.4f\n', mean(ref(isfinite(ref))), nnz(isfinite(ref)), mean(ref(end-39:end)));
rn = nm(~cellfun(@isempty, regexp(nm, '^res_AU_PI_(AU_CORE|AU_EN|AU_FOOD|AU_RENT|C|G|IB|IH|M_E|M_NE|XAG|XNR|XRES|W_NMK|Q_DW|Q_M)$', 'once')));
fprintf(fid, '\n(2) each law''s residual: mean, and its time trend a quarter (OLS on a constant and a trend; Newey-West t, 4 lags), first and last 40-quarter means\n');
fprintf(fid, '%-22s %5s %11s %12s %8s | %12s %12s\n', 'residual', 'n', 'mean', 'trend a q', 'NW t', 'mean first40', 'mean last40');
for k = 1:numel(rn)
    r = db{rn{k}}.data; r = r(isfinite(r)); n = numel(r); if n < 24, continue, end
    X = [ones(n,1), (1:n)' - (n+1)/2]; b = X\r; e = r - X*b; xt = X(:,2); g = xt.*e; v = g'*g;
    for L = 1:4, v = v + 2*(1 - L/5)*(g(1+L:end)'*g(1:end-L)); end
    se = sqrt(v)/(xt'*xt);
    fprintf(fid, '%-22s %5d %+11.5f %+12.6f %+8.2f | %+12.5f %+12.5f\n', rn{k}, n, mean(r), b(2), b(2)/se, mean(r(1:40)), mean(r(n-39:n)));
end
fprintf(fid, 'DEFLATOR HISTORY REL: DONE\n'); disp('DEFLATOR HISTORY REL: DONE');

function t = dh_nwt(d)
n = numel(d); e = d - mean(d); v = e'*e/n; for L = 1:4, v = v + 2*(1 - L/5)*(e(1+L:end)'*e(1:end-L))/n; end
t = mean(d)/sqrt(max(v, eps)/n);
end

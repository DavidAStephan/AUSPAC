% defl_hist_resid -- the deflator audit (2026-11-21), the history leg: the residual each price and wage law leaves on history, read from the
% data base the baseline launches from (auspac/data/dbase_updated.mat). A law the data outrun shows a mean residual away from zero, as the
% public deflator's does since row PG. n, mean, naive t (no serial-correlation correction), a t with a Newey-West variance (4 lags), the mean
% over the last 40 and the last 8 quarters. A read: no wall, no verdict. ENV: DH_OUT, DH_DB.
db = dseries(getenv('DH_DB')); nm = db.name;
kk = ~cellfun(@isempty, regexp(nm, '^res_(AU_P.*|AU_W.*|AU_E_L|AU_DLN_PH|AU_RW.*|b_pqhat|pq_.*)$', 'once')) & cellfun(@isempty, regexp(nm, '^res_(AU_PV_.*|AU_PROD.*|AU_PROP.*|AU_POT.*|AU_W_[A-Z]_.*)$', 'once'));
nm = nm(kk); S = nan(numel(nm), 7);
for k = 1:numel(nm)
    r = db{nm{k}}.data; r = r(isfinite(r)); n = numel(r); if n < 12, S(k,1) = n; continue, end
    m = mean(r); e = r - m; v = e'*e/n;
    for L = 1:4, w = 1 - L/5; v = v + 2*w*(e(1+L:end)'*e(1:end-L))/n; end
    S(k, :) = [n, m, std(r), m/(std(r)/sqrt(n)), m/sqrt(max(v, eps)/n), mean(r(max(1,n-39):n)), mean(r(max(1,n-7):n))];
end
[~, o] = sort(-abs(S(:,5)));
fid = fopen(getenv('DH_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'DEFLATOR HISTORY RESIDUALS | %s | %s to %s | stamp %s\n', getenv('DH_DB'), char(db.dates(1)), char(db.dates(end)), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, '%-26s %5s %11s %10s %8s %8s %12s %12s\n', 'residual', 'n', 'mean', 'sd', 'naive t', 'NW t', 'mean last40', 'mean last8');
for k = o', fprintf(fid, '%-26s %5d %+11.5f %10.5f %+8.2f %+8.2f %+12.5f %+12.5f\n', nm{k}, S(k,1), S(k,2), S(k,3), S(k,4), S(k,5), S(k,6), S(k,7)); end
fprintf(fid, 'DEFLATOR HISTORY RESIDUALS: DONE\n'); disp('DEFLATOR HISTORY RESIDUALS: DONE');

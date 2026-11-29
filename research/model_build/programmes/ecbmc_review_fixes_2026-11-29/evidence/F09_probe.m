% review 2026-11-29 F09: the loading of the oil / fuel US$ price levels on the export commodity index, on the block panel (read-only)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
db = dseries('/Users/davidstephan/Documents/AUSPAC/auspac/data/dbase_updated.mat');
g = @(n) db.(n).data; d = @(x) [NaN; diff(x)];
pc = 100*d(g('AU_PCOM_L')); oil = d(g('AU_P_OIL_USD_L')); fu = d(g('AU_P_FUEL_USD_L')); dts = db.dates;
fprintf('panel %s..%s, n=%d\n', char(dts(1)), char(dts(end)), numel(pc));
samp = {'full', true(size(pc)); 'from 2004Q1', (1:numel(pc))' >= find(dts == dates('2004Q1')); 'to 2019Q4', (1:numel(pc))' <= find(dts == dates('2019Q4'))};
ys = {'oil (real Brent, US$)', oil; 'fuel (6457 SITC-3 import price, real US$)', fu};
for a = 1:2, for s = 1:3
  y = ys{a,2}; k = isfinite(y) & isfinite(pc) & samp{s,2} & [false(2,1); true(numel(pc)-2,1)];
  for lagspec = 0:1
    X = [ones(sum(k),1), pc(k)]; if lagspec, pl = [NaN; pc(1:end-1)]; X = [X, pl(k)]; end
    b = X\y(k); e = y(k) - X*b; V = (e'*e)/(sum(k)-size(X,2))*inv(X'*X); t = b./sqrt(diag(V));
    if ~lagspec, fprintf('%-42s %-12s n=%3d  slope %+.4f (t %.2f; t against 1: %.2f)  R2 %.3f  resid sd %.2f\n', ys{a,1}, samp{s,1}, sum(k), b(2), t(2), (b(2)-1)/sqrt(V(2,2)), 1-var(e)/var(y(k)), std(e));
    else, fprintf('%-42s %-12s        with a lag: %+.4f (t %.2f) + %+.4f (t %.2f), sum %+.4f\n', '', samp{s,1}, b(2), t(2), b(3), t(3), b(2)+b(3)); end
  end
end, end
fprintf('sd of 100*dPCOM_L %.2f, d oil %.2f, d fuel %.2f; corr(oil,fuel) %.3f\n', std(pc(3:end),'omitnan'), std(oil(3:end),'omitnan'), std(fu(3:end),'omitnan'), corr(oil(3:end), fu(3:end), 'rows','complete'));
fprintf('F09 PROBE: DONE\n');

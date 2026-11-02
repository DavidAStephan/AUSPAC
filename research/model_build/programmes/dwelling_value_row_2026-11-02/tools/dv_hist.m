% dv_hist -- row DV (PREREG.md bar 2): every series of the two estimation databases compared. ENV DV_A, DV_B (dbase_updated.mat paths). Run after addpath Dynare; dynare_config.
a = dseries(getenv('DV_A')); b = dseries(getenv('DV_B')); assert(a.nobs == b.nobs, 'dv_hist: lengths differ');
na = a.name; nb = b.name; fprintf('DV HIST: %d and %d series; only in A: %s; only in B: %s\n', numel(na), numel(nb), strjoin(setdiff(na,nb),' '), strjoin(setdiff(nb,na),' '));
com = intersect(na, nb); n = 0;
for i = 1:numel(com)
    x = a.(com{i}).data; y = b.(com{i}).data; f = isfinite(x) & isfinite(y); nanmiss = sum(isfinite(x) ~= isfinite(y));
    d = max(abs(x(f)-y(f))./max(1, abs(x(f)))); if isempty(d), d = 0; end
    if d > 1e-10 || nanmiss > 0, n = n + 1; fprintf('DV HIST DIFF %-24s max rel %.3e  NaN mismatches %d\n', com{i}, d, nanmiss); end
end
fprintf('DV HIST: %d series differ above 1e-10 of %d\nDV HIST: DONE\n', n, numel(com));

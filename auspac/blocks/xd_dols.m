function st = xd_dols(y, X, names, t, L)
% xd_dols -- PROGRAMME XD (row XD1, register §1.-1166; research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md §3): one export price's
% LONG-RUN weights by dynamic OLS. y is the price relative to the market VA price, X's columns its drivers relative to the same price (full-length,
% 100 log); the regression is y on X, a constant, and leads and lags -L..L of every driver's change; t is the candidate sample (indices), cut here
% to the quarters where every column is finite. Newey-West(4) standard errors (df_ols's). Also returns the Engle-Granger ADF t of the long-run
% residual y - X*b - c (no constant, lag order by AIC up to 4), for the report; the 5 % MacKinnon (2010) values are printed by the caller.
n = numel(y); k = size(X, 2); t = t(:);
dX = [nan(1, k); diff(X)];
Z = [X, ones(n, 1)];
for j = -L:L
    Z = [Z, circshift(dX, -j)]; %#ok<AGROW>
end
Z([1:L+1, n-L+1:n], :) = NaN;   % the shifted ends are not data
t = t(isfinite(y(t)) & all(isfinite(Z(t, :)), 2));
assert(numel(t) >= auspac_min_obs(80), 'xd_dols: only %d quarters', numel(t));
yy = y(t); ZZ = Z(t, :);
b = ZZ \ yy; e = yy - ZZ*b;
XtXi = inv(ZZ'*ZZ); S = (ZZ.*e)'*(ZZ.*e);
for l = 1:4
    G = (ZZ(l+1:end, :).*e(l+1:end))'*(ZZ(1:end-l, :).*e(1:end-l)); S = S + (1 - l/5)*(G + G');
end
se = sqrt(diag(XtXi*S*XtXi));
u = yy - X(t, :)*b(1:k) - b(k+1);   % the long-run residual on the sample
best = [Inf, NaN, NaN];
for p = 0:4
    du = diff(u); yv = du(p+1:end); R = u(p+1:end-1);
    for j = 1:p, R = [R, du(p+1-j:end-j)]; end %#ok<AGROW>
    c = R \ yv; r = yv - R*c; m = numel(yv); s2 = (r'*r)/(m - size(R, 2));
    tadf = c(1)/sqrt(s2*(inv(R'*R)*[1; zeros(size(R, 2) - 1, 1)])'*[1; zeros(size(R, 2) - 1, 1)]);
    aic = m*log((r'*r)/m) + 2*size(R, 2);
    if aic < best(1), best = [aic, tadf, p]; end
end
st = struct('b', b(1:k), 'se', se(1:k), 't', b(1:k)./se(1:k), 'const', b(k+1), 'names', {names}, 'n', numel(t), 'first', t(1), 'last', t(end), ...
            'sd', std(e), 'adf', best(2), 'adf_lag', best(3));
end

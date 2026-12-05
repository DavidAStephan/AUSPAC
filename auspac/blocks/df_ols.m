function st = df_ols(y, X, names, t)
% df_ols -- PROGRAMME DF (ruling R427, register §1.-1158): one deflator law's short run, estimated on the dd history in FR-BDF's form
% (wp736 §4.7). y and X are full-length columns (X's last column is the constant, which is NOT a law parameter: it carries the relative-price
% drift the projection must not, the pdw_ols convention); t is the candidate sample (indices), cut here to the quarters where y and every X
% column are finite. OLS, Newey-West(4) standard errors (pdw_ols's). Returns b, se, t, the names, n, the first and last index and the residual sd.
t = t(:); t = t(isfinite(y(t)) & all(isfinite(X(t, :)), 2));
assert(numel(t) >= auspac_min_obs(80), 'df_ols: only %d quarters', numel(t));
yy = y(t); XX = X(t, :);
b = XX \ yy; e = yy - XX*b;
XtXi = inv(XX'*XX); S = (XX.*e)'*(XX.*e);
for L = 1:4
    G = (XX(L+1:end, :).*e(L+1:end))'*(XX(1:end-L, :).*e(1:end-L)); S = S + (1 - L/5)*(G + G');
end
se = sqrt(diag(XtXi*S*XtXi));
st = struct('b', b, 'se', se, 't', b./se, 'names', {names}, 'n', numel(t), 'first', t(1), 'last', t(end), 'sd', std(e));
end

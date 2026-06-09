function R = ols_full(X, y)
%OLS_FULL  Plain OLS with classical Gaussian SEs — superset of ols_with_se.
%   R = ols_full(X, y) returns a struct with fields:
%     b   - coefficients (k x 1)            se  - classical SEs (k x 1)
%     tstat - b./se                         R2  - centred R-squared
%     rss - residual sum of squares         n   - obs after dropping NaN rows
%     k   - #regressors                     dw  - Durbin-Watson
%     sd  - residual std with ddof=k  ==  numpy np.std(e, ddof=k)
%     e   - residuals
%   Arg order is (X, y), matching pac_helpers/ols_with_se.m. The caller includes
%   an intercept column in X if desired. NaN rows in [X y] are dropped (as the
%   Python ols() does via the upstream masks). Math is byte-identical to the
%   numpy ols() in the estimate_*.py scripts (np.linalg.lstsq + classical SE).
valid = ~any(isnan([X, y]), 2);
X = X(valid, :); y = y(valid);
n = numel(y); k = size(X, 2);
XtX = X' * X;
b   = XtX \ (X' * y);
e   = y - X * b;
rss = e' * e;
s2  = rss / (n - k);
se  = sqrt(diag(s2 * inv(XtX)));            %#ok<MINV> classical, matches numpy inv()
tstat = b ./ se;
ybar = mean(y); tss = (y - ybar)' * (y - ybar);
R2  = 1 - rss / tss;
dw  = sum(diff(e).^2) / rss;
sd  = sqrt(sum((e - mean(e)).^2) / (n - k));  % == np.std(e, ddof=k)
R = struct('b', b, 'se', se, 'tstat', tstat, 'R2', R2, 'rss', rss, ...
           'n', n, 'k', k, 'dw', dw, 'sd', sd, 'e', e);
end

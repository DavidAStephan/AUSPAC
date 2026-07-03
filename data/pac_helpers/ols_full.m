function R = ols_full(X, y, nw_lags)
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
%
%   R = ols_full(X, y, nw_lags) ADDITIONALLY computes Newey-West (1987) HAC
%   standard errors with a Bartlett kernel truncated at nw_lags, appended as
%   fields (deep-review M7.5; the classical fields above are UNCHANGED):
%     se_nw    - HAC SEs (k x 1)            tstat_nw - b./se_nw
%     nw_lags  - the lag truncation used
%   V_nw = n/(n-k) * (X'X)^-1 [ G0 + sum_l w_l (G_l + G_l') ] (X'X)^-1,
%   w_l = 1 - l/(L+1), G_l = sum_t (x_t e_t)(x_{t-l} e_{t-l})', including the
%   same small-sample n/(n-k) factor as the classical SEs. The usual default
%   truncation is floor(4*(n/100)^(2/9)). NOTE: rows are assumed CONTIGUOUS in
%   time after the NaN drop (true for the pac_blocks regressions, whose NaNs
%   are sample-edge lags/diffs only). Default nw_lags=[] leaves the returned
%   struct BIT-IDENTICAL to the two-argument call (no extra fields).
if nargin < 3, nw_lags = []; end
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
if ~isempty(nw_lags)
    L  = round(nw_lags);
    assert(L >= 0 && L < n, 'ols_full: nw_lags must be in [0, n)');
    Xe = X .* e;                       % n x k score contributions x_t * e_t
    S  = Xe' * Xe;                     % Gamma_0
    for l = 1:L
        w = 1 - l / (L + 1);           % Bartlett kernel weight
        G = Xe(l+1:end, :)' * Xe(1:end-l, :);   % Gamma_l
        S = S + w * (G + G');
    end
    XtXi       = inv(XtX);             %#ok<MINV> matches the classical branch
    V_nw       = (n / (n - k)) * (XtXi * S * XtXi);
    R.se_nw    = sqrt(diag(V_nw));
    R.tstat_nw = b ./ R.se_nw;
    R.nw_lags  = L;
end
end

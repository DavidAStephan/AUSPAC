function [b, se, tstat, R2, N, se_cl] = nw_se(X, y, L)
%NW_SE  OLS with Newey-West HAC standard errors (Bartlett kernel).
%
% Matches the house convention of data/pac_helpers/ols_with_se.m: the caller
% supplies the intercept column if it wants one, and NaN rows are dropped.
% L = truncation lag (the register's HAC battery uses 4 for quarterly data).
%
% Returns HAC se/t by default; se_cl gives the classical (homoskedastic) se
% so both can be reported side by side.
if nargin < 3 || isempty(L), L = 4; end
valid = ~any(isnan([X, y]), 2);
X = X(valid, :); y = y(valid);
N = numel(y); k = size(X, 2);
XtX = X' * X;
b = XtX \ (X' * y);
e = y - X * b;
rss = e' * e;
sigma2 = rss / (N - k);
se_cl = sqrt(diag(sigma2 * inv(XtX))); %#ok<MINV>

u = X .* e;                       % (N x k) score contributions
S = (u' * u);
for j = 1:L
    w = 1 - j/(L+1);
    G = u(j+1:end, :)' * u(1:end-j, :);
    S = S + w * (G + G');
end
S = S * N / (N - k);              % small-sample correction
V = XtX \ S / XtX;
se = sqrt(diag(V));
tstat = b ./ se;
ybar = mean(y);
R2 = 1 - rss / ((y - ybar)' * (y - ybar));
end

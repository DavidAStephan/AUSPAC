function [trend, gap] = hp_filter(y, lam)
%HP_FILTER  Two-sided Hodrick-Prescott filter (the project convention).
%   [trend, gap] = hp_filter(y, lam)
%     trend = (I + lam*(D'*D)) \ y,  with D the (n-2)-by-n second-difference
%             matrix (rows [1 -2 1]); gap = y - trend.
%   lam defaults to 1600. Byte-identical to the numpy hp_gap() in the
%   estimate_*.py scripts and to hp_trend() in estimate_rer_commodity.m.
%   DO NOT substitute the Econometrics Toolbox hpfilter() — it handles the
%   boundary differently and would break the committed results_*.txt targets.
if nargin < 2, lam = 1600; end
y = y(:); n = numel(y);
I = speye(n); e = ones(n, 1);
D = spdiags([e -2*e e], 0:2, n-2, n);
trend = (I + lam * (D' * D)) \ y;
gap = y - trend;
end

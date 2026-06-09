function t_eg = eg_adf(resid, p)
%EG_ADF  Engle-Granger ADF t-statistic on a cointegrating-regression residual.
%   t_eg = eg_adf(resid, p) regresses Dresid on resid(-1) and p lags of Dresid
%   with NO constant and NO trend (the EG residual-based test), and returns the
%   t-stat on the resid(-1) coefficient. p defaults to 4. Cointegrated if
%   t_eg < ~ -3.4 (a comment, not a gate).
%
%   Verbatim port of estimate_consumption_deflator_ecm.m lines 38-40. DO NOT use
%   adftest/egcitest — their lag selection, deterministic terms and critical-value
%   tables differ and would not reproduce the committed t_eg.
if nargin < 2, p = 4; end
resid = resid(:);
dres = diff(resid);
rlag = resid(1:end-1);
Z = rlag;
for k = 1:p
    Z = [Z, [nan(k,1); dres(1:end-k)]]; %#ok<AGROW>
end
yy = dres;
g  = all(isfinite([yy, Z]), 2);
ba = Z(g,:) \ yy(g);
ea = yy(g) - Z(g,:) * ba;
s2 = (ea' * ea) / (sum(g) - size(Z,2));
Va = s2 * inv(Z(g,:)' * Z(g,:)); %#ok<MINV>
t_eg = ba(1) / sqrt(Va(1,1));
end

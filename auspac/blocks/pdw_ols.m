function [rho, phi, st] = pdw_ols(pq, pw, d0, d1, mode)
% pdw_ols -- ROW DW-E (ruling R419, register §1.-1148): the dwellings VA price law AU_PI_Q_DW = rho*AU_PI_Q_DW(-1) + phi*AU_PIW_GAP + res,
% its persistence and wage loading ESTIMATED on the dd history (pq = AU_PI_Q_DW on data, the h2b overlay's output; pw = AU_PIW_GAP).
% OLS with a CONSTANT: the history carries the dwelling relative price's drift (+1.7 %/yr, PREREG_ISB Addendum L), which a no-constant fit would
% load onto rho; the constant is NOT a law parameter (the projection keeps balanced growth) and is returned in st only. Newey-West(4) standard
% errors, as Addendum L. The sample is every quarter after the law's first (its lag is the zero seed) with the three series finite.
% mode 'phi0' -- RULING R420 (register §1.-1149): phi IMPOSED at 0 (owner-occupied dwellings use almost no labour; the unrestricted estimate was
% -0.076, NW t -2.01, the wrong sign at the 5 % edge) and rho re-estimated with it fixed; the unrestricted fit is kept in st.u for the record.
t = (max(d0, 2) + 1:d1)';
t = t(isfinite(pq(t)) & isfinite(pq(t - 1)) & isfinite(pw(t)));
y = pq(t); assert(numel(y) >= auspac_min_obs(80), 'pdw_ols: only %d quarters', numel(y));
u = nw_ols(y, [ones(numel(t), 1), pq(t - 1), pw(t)]);
if nargin > 4 && strcmp(mode, 'phi0')
    r = nw_ols(y, [ones(numel(t), 1), pq(t - 1)]);
    rho = r.b(2); phi = 0;
    st = struct('b', [r.b; 0], 'se', [r.se; NaN], 't', [r.t; NaN], 'n', numel(y), 'first', t(1), 'last', t(end), 'sd', r.sd, 'u', u, 'imposed', true);
else
    rho = u.b(2); phi = u.b(3);
    st = struct('b', u.b, 'se', u.se, 't', u.t, 'n', numel(y), 'first', t(1), 'last', t(end), 'sd', u.sd, 'u', u, 'imposed', false);
end
end

function r = nw_ols(y, X)
b = X \ y; e = y - X*b;
XtXi = inv(X'*X); S = (X.*e)'*(X.*e);
for L = 1:4
    G = (X(L+1:end, :).*e(L+1:end))'*(X(1:end-L, :).*e(1:end-L)); S = S + (1 - L/5)*(G + G');
end
se = sqrt(diag(XtXi*S*XtXi));
r = struct('b', b, 'se', se, 't', b./se, 'sd', std(e));
end

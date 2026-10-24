function E = h2b2_mining_scale(y, x0, x1, dc, fy, keep, rho, a0p, a1p)
% h2b2_mining_scale -- ROW SP.H2b2 (RULING R290, register §1.-927, PREREG_SP_H2b2.md): the mining VA price law's commodity elasticity ESTIMATED on
% the ANNUAL data. y = the mining VA deflator's inflation relative to the trend (%/q, data); x0, x1 = the law's commodity regressors at t and t-1; dc =
% the input-cost leg's dAU_PQ_NM_CYC; fy = the financial year of each quarter; keep = the estimation mask (from 1995Q1, finite, not extrapolated).
% FY OLS of sum(y) on sum(x0) with a constant over complete FYs; then the factor s on the ported (alpha0, alpha1), rho kept, such that the law simulated
% on history with a zero residual has the data's FY slope (bisection; the slope rises in s). Returns E.slope/se/T, E.s, E.ported_slope, E.fit_slope.
fys = unique(fy(keep)); ya = []; xa = []; ids = {};
for f = fys(:)'
    i = find(keep & fy == f);
    if numel(i) == 4, ya(end+1, 1) = sum(y(i)); xa(end+1, 1) = sum(x0(i)); ids{end+1} = i; end %#ok<AGROW>
end
E.T = numel(ya); fe1_fy = max(10, 20 - floor((100 - auspac_min_obs(100))/4));   % SP.FE1: 20 on the record; shifted by the years a cut removes, floor 10
assert(E.T >= fe1_fy, 'h2b2_mining_scale: only %d complete financial years (need %d)', E.T, fe1_fy);
X = [xa, ones(E.T, 1)]; b = X \ ya; e = ya - X*b; V = (e'*e)/(E.T - 2) * inv(X'*X); %#ok<MINV>
E.slope = b(1); E.se = sqrt(V(1, 1));
slope_of = @(s) fyslope(simlaw(rho, s*a0p, s*a1p, x0, x1, dc), ids, xa);
E.ported_slope = slope_of(1);
lo = 0.01; hi = 2;
assert(slope_of(lo) < E.slope && slope_of(hi) > E.slope, 'h2b2_mining_scale: the data slope %.3f is outside the law''s reach on s in [%g, %g]', E.slope, lo, hi);
for it = 1:80
    s = (lo + hi)/2;
    if slope_of(s) < E.slope, lo = s; else, hi = s; end
end
E.s = (lo + hi)/2; E.fit_slope = slope_of(E.s);
end

function p = simlaw(rho, a0, a1, x0, x1, dc)
p = zeros(size(x0));
for t = 3:numel(x0)
    v = rho*p(t-1) + a0*x0(t) + a1*x1(t) - (a0 + a1 - 1 + rho)*dc(t);
    if isfinite(v), p(t) = v; else, p(t) = p(t-1); end
end
end

function b1 = fyslope(p, ids, xa)
pa = cellfun(@(i) sum(p(i)), ids)'; b = [xa, ones(numel(xa), 1)] \ pa; b1 = b(1);
end

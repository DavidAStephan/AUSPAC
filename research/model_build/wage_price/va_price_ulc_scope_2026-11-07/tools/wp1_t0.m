function wp1_t0(repo, out)
% wp1_t0 -- WP1 (ruling R421/R422, register §1.-1151/-1152; SCOPE.md §4): Tier 0 on the record's data, NO model change.
% (a) the market VA price against the new target z = log W - AU_PROD_LAB - 1/(s-1)*log[(1-a) + a*exp(r*(log KB_NM - ELS - kl0))]: ADF on the
%     gap with the unit vector IMPOSED (constant, 4 lags; 5 % critical -2.88), and the Engle-Granger regression with it FREE (crit about -3.37);
% (b) the price ECM, single equation, OLS with Newey-West(4): d log PQ_NM on the lagged gap, its own lag, target growth and the output gap (the
%     PAC's present-value term is NOT reproduced here: the block's NLS does that in WP3);
% (c) the wage equation with the real-wage level correction FREE, in the model's own form under dynamic homogeneity (wages.m E1-w), and
% (d) the same with the real wage measured against the NEW target (the K/E term netted), and with the price-side gap added as a regressor.
% Sample 1995Q1..2026Q2 without 2020Q1..2021Q4 (the wage block's own sample, T 118). Token 'WP1 T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
d = dseries(fullfile(repo, 'auspac', 'data', 'dbase_updated.mat'));
J = jsondecode(fileread(fullfile(repo, 'auspac', 'aux', 'auspac_model_object.json')));
pv = @(n) local_param(J, n);
s = pv('au_ces_sigma'); a = pv('au_ces_alpha'); kl0 = pv('au_ces_kl0_nm'); r = (s - 1)/s; piss = pv('au_piss_au');
g = @(n) d.(n).data;
lw = log(g('AU_W')); lp = log(g('AU_PQ_NM')); prod = g('AU_PROD_LAB'); ke = -1/(s - 1)*log((1 - a) + a*exp(r*(log(g('AU_KB_NM')) - g('AU_ELS_L') - kl0)));
z = lw - prod + ke; gap = z - lp;                                   % target minus price (log, fraction)
dates = d.dates; n = numel(lp); yr = zeros(n, 1); qq = zeros(n, 1);
for t = 1:n, c = sscanf(char(dates(t)), '%dQ%d'); yr(t) = c(1); qq(t) = c(2); end
smp = (yr*4 + qq >= 1995*4 + 1) & ~(yr == 2020 | yr == 2021);
fid = fopen(out, 'w'); P = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
P('WP1 T0 | record dbase %s..%s | sigma %.4f alpha %.3f kl0 %.4f | sample 1995Q1.. ex-2020-21\n', char(dates(1)), char(dates(end)), s, a, kl0);
P('  the K/E term: mean %+.4f sd %.4f (min %+.4f max %+.4f) on the sample\n', mean(ke(smp), 'omitnan'), std(ke(smp), 'omitnan'), min(ke(smp)), max(ke(smp)));
% (a)
gs = gap; gs(~smp) = NaN; c0 = mean(gs, 'omitnan');
[tadf, nadf] = local_adf(gap - c0, smp, 4);
P('(a) imposed unit vector: c0 %+.4f; gap sd %.4f; ADF t %.2f (n %d; 5 %% crit -2.88) -> %s\n', c0, std(gs, 'omitnan'), tadf, nadf, ternary(tadf < -2.88, 'STATIONARY', 'unit root NOT rejected'));
X = [ones(n, 1), lw - prod + ke]; ok = smp & all(isfinite([lp X]), 2); bEG = X(ok, :)\lp(ok); eEG = nan(n, 1); eEG(ok) = lp(ok) - X(ok, :)*bEG;
[teg, neg] = local_adf(eEG, ok, 4);
P('    free vector (Engle-Granger): slope on the target %.4f; ADF t on the residual %.2f (n %d; 5 %% crit about -3.37) -> %s\n', bEG(2), teg, neg, ternary(teg < -3.37, 'COINTEGRATED', 'not rejected'));
% the same with ACTUAL productivity's absence checked: the plain trend-ULC gap without the K/E term
gap0 = lw - prod - lp; g0 = gap0; g0(~smp) = NaN; [t0, ~] = local_adf(gap0 - mean(g0, 'omitnan'), smp, 4);
P('    control, no K/E term (pure markup over trend ULC): ADF t %.2f\n', t0);
% (b) price ECM
dp = [NaN; diff(lp)]; dz = [NaN; diff(z)]; yg = g('AU_YHAT_NM_DEM'); lag = @(x) [NaN; x(1:end-1)];
Y = dp; X = [ones(n, 1), lag(gap - c0), lag(dp), dz, yg];
[b, se, nb] = local_nw(Y, X, smp, 4);
P('(b) price ECM (OLS, NW4; n %d): const %+.5f | EC on gap(-1) %+.4f (t %.2f) | own lag %+.4f (t %.2f) | target growth %+.4f (t %.2f) | output gap %+.4f (t %.2f)\n', nb, b(1), b(2), b(2)/se(2), b(3), b(3)/se(3), b(4), b(4)/se(4), b(5), b(5)/se(5));
X2 = [ones(n, 1), lag(gap - c0), lag(dp), dz]; [b2, se2, nb2] = local_nw(Y, X2, smp, 4);
P('    without the output gap (n %d): EC %+.4f (t %.2f) | own lag %+.4f | target growth %+.4f (t %.2f)\n', nb2, b2(2), b2(2)/se2(2), b2(3), b2(4), b2(4)/se2(4));
% (c) wage, E1-w form, level correction FREE
dw = 100*[NaN; diff(lw)]; dpr = 100*[NaN; diff(prod)]; pic = g('AU_PI_AU'); ug = g('AU_U_GAP'); rw = g('AU_RW_L');
Yw = dw - piss - dpr; Xw = [ones(n, 1), lag(dw - piss - dpr), lag(pic) - piss, lag(ug), lag(rw)];
[bw, sw, nw] = local_nw(Yw, Xw, smp, 4);
P('(c) wage, homogeneity imposed, level correction FREE (n %d): const %+.4f | lag %+.4f (t %.2f) | CPI index %+.4f (t %.2f) | u gap(-1) %+.4f (t %.2f) | RW_L(-1) %+.4f (t %.2f)  [the model holds -0.055 on fraction units, i.e. %.2f here]\n', ...
  nw, bw(1), bw(2), bw(2)/sw(2), bw(3), bw(3)/sw(3), bw(4), bw(4)/sw(4), bw(5), bw(5)/sw(5), -0.055*100);
% (d) the real wage against the NEW target (K/E netted) and with the price-side gap alongside
rwn = lw - lp - prod + ke; rwn = rwn - mean(rwn(smp), 'omitnan');
Xd = [ones(n, 1), lag(dw - piss - dpr), lag(pic) - piss, lag(ug), lag(rwn)];
[bd, sd, nd] = local_nw(Yw, Xd, smp, 4);
P('(d) wage, the real wage against the new target (n %d): RW*(-1) %+.4f (t %.2f) | lag %+.4f | CPI %+.4f | u gap %+.4f (t %.2f)\n', nd, bd(5), bd(5)/sd(5), bd(2), bd(3), bd(4), bd(4)/sd(4));
P('WP1 T0: DONE\n'); fclose(fid);
end

function v = local_param(J, n)
P = J.param; if iscell(P), P = [P{:}]; end   % auspac_model_object.json: param = [{i, name, value}, ...]
i = find(strcmp({P.name}, n), 1); assert(~isempty(i), 'wp1_t0: parameter %s not found in the model object', n); v = P(i).value;
end
function [t, nn] = local_adf(x, smp, p)
dx = [NaN; diff(x)]; L = @(v, k) [nan(k, 1); v(1:end-k)];
X = [ones(numel(x), 1), L(x, 1)]; for k = 1:p, X = [X, L(dx, k)]; end %#ok<AGROW>
ok = smp & all(isfinite([dx X]), 2); b = X(ok, :)\dx(ok); e = dx(ok) - X(ok, :)*b; nn = nnz(ok);
s2 = (e'*e)/(nn - size(X, 2)); V = s2*inv(X(ok, :)'*X(ok, :)); t = b(2)/sqrt(V(2, 2));
end
function [b, se, nn] = local_nw(y, X, smp, L)
ok = smp & all(isfinite([y X]), 2); y = y(ok); X = X(ok, :); nn = numel(y);
b = X\y; e = y - X*b; XtXi = inv(X'*X); S = (X.*e)'*(X.*e);
for l = 1:L, G = (X(l+1:end, :).*e(l+1:end))'*(X(1:end-l, :).*e(1:end-l)); S = S + (1 - l/(L + 1))*(G + G'); end
se = sqrt(diag(XtXi*S*XtXi));
end
function o = ternary(c, a, b), if c, o = a; else, o = b; end, end

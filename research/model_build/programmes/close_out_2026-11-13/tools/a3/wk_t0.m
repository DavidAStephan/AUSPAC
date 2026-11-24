% wk_t0 -- TIER 0 for the wage Phillips slope (2026-11-22, review item 2): review row 3.5's regression (wages.m:524-546) reproduced on the data base,
% then the same slope under a constant, the full sample, Newey-West errors, free dynamics and split samples. A read: no wall, no verdict.
% ENV: WK_DB (dbase_updated.mat), WK_OBJ (auspac_model_object.json), WK_OUT.
db = dseries(getenv('WK_DB')); fid = fopen(getenv('WK_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
P = jsondecode(fileread(getenv('WK_OBJ'))); pn = arrayfun(@(p) string(p.name), P.param); pvv = arrayfun(@(p) p.value, P.param); pv = @(nm) pvv(pn == nm);
g = @(n) db{n}.data; L = @(x) [NaN; x(1:end-1)]; n = db.nobs; qi = @(s) find(db.dates == dates(s), 1);
bw = 0.98; piss = 0.625; dlw = [NaN; diff(log(g('AU_W')))]; dpq = L([NaN; diff(log(g('AU_PQ')))]); dpr = [NaN; diff(g('AU_PROD_LAB'))];
tar = (piss + g('AU_PITAR_DEV'))/100; msp = [NaN; diff(log(g('AU_IB_M')))] - pv('au_g_km')/100 - g('AU_DLN_KM');
x = -(1 - bw)*L(g('AU_U_GAP'))/100/100;
y = dlw - pv('au_w_pac_L1')*L(dlw) - pv('au_w_anchor')*tar - pv('au_w_index')*dpq - pv('au_w_prod_sr')*dpr - pv('au_wage_mspill')*msp;
ok = isfinite(g('AU_W')) & isfinite(g('AU_PQ_NM')) & isfinite(g('AU_U_GAP')) & isfinite(g('AU_PROD_LAB')) & isfinite(g('AU_PIBAR'));
t0 = max(find(ok, 1), qi('1995Q1')); t1 = find(ok, 1, 'last'); r = false(n, 1); r(t0:t1) = true; cv = false(n, 1); cv(qi('2020Q1'):qi('2021Q4')) = true;
fprintf(fid, 'WAGE PHILLIPS SLOPE TIER 0 | %s | %s to %s | model au_w_kappa %.4f = %.4f %%/q per pp | stamp %s\n', getenv('WK_DB'), char(db.dates(t0)), char(db.dates(t1)), pv('au_w_kappa'), pv('au_w_kappa')*(1-bw)/100, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'slope = kappa*(1-0.98)/100, %% a quarter of wage growth per percentage point of unemployment gap; t plain [Newey-West(4)]; t against the model''s kappa\n');
k0 = pv('au_w_kappa');
ln1(fid, 'A row 3.5 as the block runs it (no constant, ex 2020-21)', y, x, [], r & ~cv, k0, bw);
ln1(fid, 'B with a constant, ex 2020-21', y, x, ones(n,1), r & ~cv, k0, bw);
ln1(fid, 'C no constant, full sample', y, x, [], r, k0, bw);
ln1(fid, 'D constant, full sample', y, x, ones(n,1), r, k0, bw);
ln1(fid, 'E no constant, ex 2020-21, to 2019Q4', y, x, [], r & ~cv & (1:n)' <= qi('2019Q4'), k0, bw);
ln1(fid, 'F no constant, ex 2020-21, to 2007Q4', y, x, [], r & ~cv & (1:n)' <= qi('2007Q4'), k0, bw);
ln1(fid, 'G no constant, ex 2020-21, from 2008Q1', y, x, [], r & ~cv & (1:n)' >= qi('2008Q1'), k0, bw);
% free dynamics, homogeneity kept: (dlw - tar) on (dlw(-1) - tar), (dpq - tar), productivity growth, the slack term
yf = dlw - tar - pv('au_wage_mspill')*msp; Z = [L(dlw) - tar, dpq - tar, dpr];
ln1(fid, 'H free lag, indexation, productivity (homogeneous), ex 2020-21', yf, x, Z, r & ~cv, k0, bw);
ln1(fid, 'I the same with a constant', yf, x, [Z, ones(n,1)], r & ~cv, k0, bw);
ln1(fid, 'J the same, full sample', yf, x, Z, r, k0, bw);
% the contemporaneous gap and a two-quarter average instead of the first lag
x0 = -(1 - bw)*g('AU_U_GAP')/100/100; x2 = (x + L(x))/2;
ln1(fid, 'K as A on the contemporaneous gap', y, x0, [], r & ~cv, k0, bw);
ln1(fid, 'L as A on the average of lags 1 and 2', y, x2, [], r & ~cv, k0, bw);
u = g('AU_U_GAP'); fprintf(fid, 'unemployment gap on the sample: sd %.3f pp, min %.2f, max %.2f; wage growth sd %.3f %% a quarter\n', std(u(r)), min(u(r)), max(u(r)), 100*std(dlw(r)));
fprintf(fid, 'WAGE SLOPE TIER 0: DONE\n'); disp('WAGE SLOPE TIER 0: DONE');

function ln1(fid, lab, y, x, Z, k, k0, bw)
k = k & isfinite(y) & isfinite(x); if ~isempty(Z), k = k & all(isfinite(Z), 2); end
if isempty(Z), X = x(k); else, X = [x(k), Z(k, :)]; end
yy = y(k); b = X\yy; e = yy - X*b; T = numel(yy); p = size(X, 2); V = (e'*e)/(T - p)*inv(X'*X); %#ok<MINV>
S = zeros(p); for l = 0:4, w = 1 - l/5; G = (X(l+1:end,:).*e(l+1:end))'*(X(1:end-l,:).*e(1:end-l)); if l == 0, S = S + G; else, S = S + w*(G + G'); end, end
Vn = inv(X'*X)*S*inv(X'*X); se = sqrt(V(1,1)); sen = sqrt(Vn(1,1)); %#ok<MINV>
fprintf(fid, '%-62s T %3d | kappa %9.2f | slope %.4f | t %+.2f [NW %+.2f] | t against the model %+.2f [NW %+.2f] | sd %.5f', lab, T, b(1), b(1)*(1-bw)/100, b(1)/se, b(1)/sen, (b(1)-k0)/se, (b(1)-k0)/sen, std(e));
if p > 1, fprintf(fid, ' | others'); fprintf(fid, ' %+.3f', b(2:end)); end
fprintf(fid, '\n');
end

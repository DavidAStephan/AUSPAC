#!/usr/bin/env python3
"""farm_supply_t0.py -- AUS-M idea: a farm SUPPLY RESPONSE (programme ausm_ideas_2026-12-01). MATLAB-free, read-only.
Reads auspac/data/dbase_updated.mat (the dseries' DATA__/NAMES__ arrays, via scipy) and estimates
 (a) the farm output gap on its own lag plus the lagged real farm price (lags 2-8; AUS-M uses 5);
 (b) the live farm export host plus the real exchange rate / world demand / farm prices.
OLS with Newey-West(4) t-statistics (Bartlett kernel, hand-coded: statsmodels is not installed).
Run from the repo root:  python3 research/model_build/programmes/ausm_ideas_2026-12-01/tools/farm_supply_t0.py
"""
import os, sys, numpy as np, scipy.io as sio, warnings
warnings.filterwarnings('ignore')
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..'))
m = sio.loadmat(os.path.join(ROOT, 'auspac/data/dbase_updated.mat'), squeeze_me=True, struct_as_record=False)
N = [str(x) for x in m['NAMES__']]; D = m['DATA__']; T = D.shape[0]
assert str(m['INIT__']) == '1993Q1', m['INIT__']
def g(n): return D[:, N.index(n)].astype(float)
def qlab(i): return '%dQ%d' % (1993 + i // 4, i % 4 + 1)
def L(x, k):
    y = np.full_like(x, np.nan); 
    if k == 0: return x.copy()
    y[k:] = x[:-k]; return y
def d(x, k=1): return x - L(x, k)
def detr(x):
    t = np.arange(len(x)); ok = ~np.isnan(x); b = np.polyfit(t[ok], x[ok], 1); return x - np.polyval(b, t)
def hp(y, lam=1600.0):
    n = len(y); K = np.zeros((n - 2, n))
    for i in range(n - 2): K[i, i:i + 3] = [1, -2, 1]
    return y - np.linalg.solve(np.eye(n) + lam * K.T @ K, y)
def ols(y, X, names, i0=8, i1=None, nw=4, label=''):
    i1 = T if i1 is None else i1
    idx = np.arange(i0, i1); Z = np.column_stack(X)[idx]; yy = y[idx]
    ok = ~np.isnan(yy) & ~np.isnan(Z).any(axis=1); Z = Z[ok]; yy = yy[ok]; idx = idx[ok]
    n, k = Z.shape; XtXi = np.linalg.inv(Z.T @ Z); b = XtXi @ Z.T @ yy; e = yy - Z @ b
    S = (Z * e[:, None]).T @ (Z * e[:, None])
    for l in range(1, nw + 1):
        w = 1 - l / (nw + 1); G = (Z[l:] * e[l:, None]).T @ (Z[:-l] * e[:-l, None]); S += w * (G + G.T)
    V = XtXi @ S @ XtXi * n / (n - k); se = np.sqrt(np.diag(V))
    r2 = 1 - e @ e / ((yy - yy.mean()) @ (yy - yy.mean())); sd = np.sqrt(e @ e / (n - k))
    s = '%-34s %s..%s n=%3d R2 %.3f sd %.4f |' % (label, qlab(idx[0]), qlab(idx[-1]), n, r2, sd)
    for nm, bb, ss in zip(names, b, se): s += ' %s %+.4f (t %+.2f)' % (nm, bb, bb / ss)
    print(s); return b, se, V, e
one = np.ones(T)
gap = g('AU_YHAT_AG_GAP'); lq = np.log(g('AU_Q_AG')); lx = np.log(g('AU_X_AG'))
pq = g('AU_P_QNM_L'); pxag = g('AU_P_XAG_L') + g('AU_P_STAR_L')
rpx = (pxag - pq) / 100                                             # farm export deflator / market VA price (log, fraction)
rpv = np.log(g('AU_VN_AG') / g('AU_Q_AG')) - pq / 100               # farm VA price (ABS IPD on history) / market VA price
rpw = (g('AU_P_FARM_XD_L') - pq) / 100                              # world farm price in A$ / market VA price
rer = (g('AU_S_GAP') + g('AU_S_BAR')) / 100                         # real exchange rate level, + = depreciation
wdr = g('AU_WDR_L')
print('# farm_supply_t0.py  dbase_updated.mat  %s..%s (%d obs)' % (qlab(0), qlab(T - 1), T))
print('# units: sd gap %.4f | sd dlogQ_AG %.4f | sd dlogX_AG %.4f | sd rpx (detrended) %.4f | sd rpv %.4f | sd d(rer) %.4f | sd d(wdr) %.5f | corr(rpx,rpv) %.2f'
      % (np.nanstd(gap), np.nanstd(d(lq)), np.nanstd(d(lx)), np.nanstd(detr(rpx)), np.nanstd(detr(rpv)), np.nanstd(d(rer)), np.nanstd(d(wdr)), np.corrcoef(detr(rpx), detr(rpv))[0, 1]))
print('# check: max |AU_YHAT_AG_GAP - HP1600 cycle of log AU_Q_AG| = %.2e (not identical: the dbase gap is the HP cycle built by build_dbase row SP.N1 on its own sample; both are TWO-SIDED filter cycles)' % np.nanmax(np.abs((gap - gap.mean()) - (hp(lq) - hp(lq).mean()))))
ltgap = detr(lq)                                                     # log-linear-trend gap: no two-sided smoothing through droughts

print('\n=== (a) FARM OUTPUT GAP: own lag + lagged real farm price; common sample from 1995Q2 (i0=9) ===')
print('--- (a0) the live law, AR(1) [compiled au_rho_ag 0.6766]')
ols(gap, [one, L(gap, 1)], ['c', 'rho'], 9, label='HP gap AR(1)')
ols(gap, [L(gap, 1)], ['rho'], 9, label='HP gap AR(1), no const')
ols(gap, [one, L(gap, 1), L(gap, 2)], ['c', 'rho1', 'rho2'], 9, label='HP gap AR(2)')
ols(ltgap, [one, L(ltgap, 1)], ['c', 'rho'], 9, label='lin-trend gap AR(1)')
for (pname, p) in [('rpx: export deflator/VA price', rpx), ('rpv: farm VA price/VA price', rpv), ('rpw: world A$ farm price/VA price', rpw)]:
    for (fname, f) in [('level, detrended', detr(p)), ('HP cycle', hp(p)), ('4q change', d(p, 4))]:
        print('--- (a1) gap = c + rho*gap(-1) + b*P(-k);  P = %s, %s' % (pname, fname))
        for k in range(2, 9):
            ols(gap, [one, L(gap, 1), L(f, k)], ['c', 'rho', 'b'], 9, label=' k=%d' % k)
        ma = np.nanmean(np.column_stack([L(f, k) for k in range(4, 9)]), axis=1); ma[:8] = np.nan
        ols(gap, [one, L(gap, 1), ma], ['c', 'rho', 'b'], 9, label=' mean of lags 4-8')
print('--- (a2) robustness: linear-trend gap (no two-sided filter), P = rpx and rpv level detrended')
for (pname, p) in [('rpx', detr(rpx)), ('rpv', detr(rpv))]:
    for k in range(2, 9):
        ols(ltgap, [one, L(ltgap, 1), L(p, k)], ['c', 'rho', 'b'], 9, label=' %s k=%d' % (pname, k))
print('--- (a3) AUS-M form: dlogQ = c + (1-a1)*dlogQ(-1) - a0*[gap(-1) - c1*P(-5)], estimated free as dlogQ on dlogQ(-1), gap(-1), P(-5)')
for (pname, p) in [('rpx', detr(rpx)), ('rpv', detr(rpv))]:
    ols(d(lq), [one, L(d(lq), 1), L(ltgap, 1), L(p, 5)], ['c', 'dq(-1)', 'gap(-1)', 'P(-5)'], 9, label=' %s' % pname)
print('--- (a4) reverse causation check: does the farm gap move the farm price? P = c + r*P(-1) + h*gap(0..-1)')
for (pname, p) in [('rpx', detr(rpx)), ('rpv', detr(rpv))]:
    ols(p, [one, L(p, 1), gap, L(gap, 1)], ['c', 'r', 'gap', 'gap(-1)'], 9, label=' %s' % pname)
print('--- (a5) annual (financial-year averages; a harvest is an annual decision): gapA = c + rho*gapA(-1) + b*PA(-1), and PA(-2)')
def fy(x):  # FY = Q3..Q2; 1993Q3 is index 2
    return np.array([np.mean(x[i:i + 4]) for i in range(2, T - 3, 4)])
ga = fy(gap); TA = len(ga)
def ols_a(y, X, names, label):
    global T; T0 = T; T = len(y)
    try: return ols(y, X, names, 3, nw=1, label=label)
    finally: T = T0
_q = qlab; qlab = lambda i: 'FY%d' % (1994 + i)
for (pname, p) in [('rpx', fy(detr(rpx))), ('rpv', fy(detr(rpv)))]:
    for k in (1, 2):
        ols_a(ga, [np.ones(TA), L(ga, 1), L(p, k)], ['c', 'rho', 'b'], ' annual %s lag %d' % (pname, k))
qlab = _q

print('\n=== (b) FARM EXPORTS: the live host plus exchange rate / world demand ===')
xc = -0.7367086310604588                                             # au_xag_const (compiled)
O = lq + xc; gp = O - lx; y = d(lx) - L(d(O), 1); a_x = d(O) - L(d(O), 1)
print('--- (b0) the live host: dlogX - dO(-1) = a*(dO - dO(-1)) + ecm*GAP(-1)  [compiled a 0.3751, ecm 0.1018; 1995Q3 on = i0 10]')
ols(y, [a_x, L(gp, 1)], ['a', 'ecm'], 10, label='live host')
ols(y, [one, a_x, L(gp, 1)], ['c', 'a', 'ecm'], 10, label='live host + const')
ex = [('d(rer)', d(rer)), ('d(rer)(-1)', L(d(rer), 1)), ('rer 4q chg (-1)', L(d(rer, 4), 1)), ('rer level detr (-1)', L(detr(rer), 1)),
      ('RER_PQ_GAP(-1)', L(g('AU_RER_PQ_GAP'), 1)), ('d(wdr)', d(wdr)), ('d(wdr)(-1)', L(d(wdr), 1)), ('wdr 4q chg (-1)', L(d(wdr, 4), 1)),
      ('WDR_DD(-1)', L(g('AU_WDR_DD'), 1)), ('rpx detr (-1)', L(detr(rpx), 1)), ('rpx 4q chg (-1)', L(d(rpx, 4), 1)),
      ('d(world farm US$ price)', d(g('AU_P_FARM_USD_L')) / 100), ('world A$ farm px 4q chg (-1)', L(d(rpw, 4), 1))]
print('--- (b1) one added regressor at a time (with constant)')
for nm, v in ex:
    ols(y, [one, a_x, L(gp, 1), v], ['c', 'a', 'ecm', 'b'], 10, label=' + ' + nm)
print('--- (b2) joint: rer 4q change(-1) + wdr 4q change(-1)')
ols(y, [one, a_x, L(gp, 1), L(d(rer, 4), 1), L(d(wdr, 4), 1)], ['c', 'a', 'ecm', 'rer', 'wdr'], 10, label=' joint')
print('--- (b3) AUS-M-style target: does the export/output ratio (GAP) load on the exchange rate or world demand? -GAP = c + b1*rer + b2*(wdr detr) [levels; t are NW(4), NOT a cointegration test]')
ols(-gp, [one, detr(rer)], ['c', 'rer'], 10, label=' ratio on rer')
ols(-gp, [one, detr(rer), detr(wdr)], ['c', 'rer', 'wdr'], 10, label=' ratio on rer, wdr')
print('\n=== (c) the drought shock size: res_AU_YHAT_AG_GAP on history ===')
r = gap - 0.6766 * L(gap, 1)   # the law's residual at the compiled au_rho_ag (the dbase carries no res_AU_YHAT_AG_GAP column)
print('sd %.4f  min %.4f at %s  | largest negative gaps: %s' % (np.nanstd(r[9:]), np.nanmin(r[9:]), qlab(9 + int(np.nanargmin(r[9:]))),
      ', '.join('%s %.3f' % (qlab(i), gap[i]) for i in np.argsort(gap)[:6])))
for (nm, i0, i1) in [('2002-03 drought', 36, 44), ('2006-07 drought', 52, 60), ('2018-19 drought', 100, 110)]:
    print(' %s: gap %s' % (nm, ' '.join('%+.3f' % v for v in gap[i0:i1])), '| res', ' '.join('%+.3f' % v for v in r[i0:i1]))

#!/usr/bin/env python3
"""WP5 (the principal, 2026-11-07: "investigate the estimated speed coef. Seems tiny, maybe we need some trends/dummies?"): the market VA price's
error-correction speed on the pure trend-ULC markup (R424's target), single-equation OLS with Newey-West(4) standard errors, as WP1(b), with:
a markup TREND, a markup LEVEL BREAK (the best single date, sup-F), GST (2000Q3) and COVID (2020Q1-2021Q4) dummies, and later sample starts.
The block's own estimator adds the PAC expectation term (the clone run's NLS: 0.0216, se 0.0099); this is the shape of the answer, not the number."""
import csv, math, sys
import numpy as np
R = list(csv.DictReader(open(sys.argv[1])))
date = [r['date'] for r in R]; f = lambda k: np.array([float(r[k]) if r[k] not in ('', 'NaN') else np.nan for r in R])
lp = np.log(f('AU_PQ_NM')); z = np.log(f('AU_W')) - f('AU_PROD_LAB'); yg = f('AU_YHAT_NM_DEM'); gst = f('AU_TAU_GST_GAP')
n = len(R); L = lambda x, k=1: np.r_[np.full(k, np.nan), x[:-k]]
yr = np.array([int(d[:4]) for d in date]); q = np.array([int(d[-1]) for d in date]); t = np.arange(n, dtype=float)
m = lp - L(z)                                   # the markup (log P - log ULC(-1))
dp = np.r_[np.nan, np.diff(lp)]; dz = np.r_[np.nan, np.diff(z)]
def nw(y, X, ok, lags=4):
    ok = ok & np.all(np.isfinite(np.c_[y, X]), axis=1); y, X = y[ok], X[ok]
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b; XtXi = np.linalg.inv(X.T @ X); S = (X*e[:, None]).T @ (X*e[:, None])
    for l in range(1, lags + 1):
        G = (X[l:]*e[l:, None]).T @ (X[:-l]*e[:-l, None]); S += (1 - l/(lags + 1))*(G + G.T)
    se = np.sqrt(np.diag(XtXi @ S @ XtXi)); return b, se, ok.sum(), e
def adf(x, ok, p=4, trend=False):
    dx = np.r_[np.nan, np.diff(x)]; cols = [np.ones(n), L(x)] + ([t] if trend else []) + [L(dx, k) for k in range(1, p + 1)]
    X = np.c_[tuple(cols)]; o = ok & np.all(np.isfinite(np.c_[dx, X]), axis=1); b = np.linalg.lstsq(X[o], dx[o], rcond=None)[0]; e = dx[o] - X[o] @ b
    s2 = e @ e/(o.sum() - X.shape[1]); V = s2*np.linalg.inv(X[o].T @ X[o]); return b[1]/math.sqrt(V[1, 1])
covid = ((yr == 2020) | (yr == 2021)).astype(float)
base = (yr*4 + q >= 1995*4 + 1)
def ecm(label, smp, extra=(), gapdef=None, ex_covid=True):
    g = (-(m) if gapdef is None else gapdef)          # target minus price = -(markup), demeaned by the constant
    s = smp & (~covid.astype(bool) if ex_covid else True)
    X = np.c_[(np.ones(n), L(g), L(dp), dz, yg) + tuple(extra)]
    b, se, nn, e = nw(dp, X, s); print(f'  {label:58s} EC {b[1]:+.4f} (t {b[1]/se[1]:5.2f}) | lag {b[2]:+.3f} | dz {b[3]:+.3f} | ygap {b[4]:+.3f} | n {nn} | sd {100*e.std():.3f} %/q')
    return b
print('WP5 -- the markup m = log P_Q,NM - (log W(-1) - prod(-1)); 1995Q1.. unless stated')
ok = base & np.isfinite(m)
mm = m[ok]; tt = t[ok]; sl = np.polyfit(tt, mm, 1)[0]
print(f'  the markup: mean {mm.mean():+.4f} sd {mm.std():.4f}; linear trend {400*sl:+.3f} %/yr; ADF {adf(m - mm.mean(), ok):.2f} (5 % -2.88), with a trend {adf(m, ok, trend=True):.2f} (5 % -3.45)')
for y0 in (1995, 2000, 2005, 2010, 2015, 2020, 2024):
    s = ok & (yr >= y0) & (yr < y0 + 5); print(f'    FY-ish mean {y0}-{y0+4}: {m[s].mean():+.4f}') if s.any() else None
# best single level break in the markup (sup-F on m = a + d*1[t>=T])
best = None
for T in range(int(np.argmax(ok)) + 12, n - 12):
    D = (t >= T).astype(float); X = np.c_[np.ones(n), D]; o = ok
    b = np.linalg.lstsq(X[o], m[o], rcond=None)[0]; e = m[o] - X[o] @ b; ssr = e @ e
    if best is None or ssr < best[1]: best = (T, ssr, b[1])
TB = best[0]; print(f'  best single markup level break: {date[TB]} (shift {best[2]:+.4f})')
print('ECM, Delta log P on the lagged target gap, own lag, target growth, output gap (OLS, NW4):')
ecm('A baseline (= WP1(b) on the pure markup)', ok)
ecm('B + markup trend (t(-1))', ok, extra=(L(t),))
Dk = (t >= TB).astype(float); ecm(f'C + markup level break at {date[TB]}', ok, extra=(L(Dk),))
g0 = (yr == 2000) & (q == 3); ecm('D + GST impulse 2000Q3', ok, extra=(g0.astype(float),))
ecm('E + GST impulse + break', ok, extra=(g0.astype(float), L(Dk)))
ecm('F COVID quarters IN the sample (no dummies)', ok, ex_covid=False)
ecm('G sample 2000Q1..', ok & (yr >= 2000))
ecm('H sample 2000Q1.. + trend', ok & (yr >= 2000), extra=(L(t),))
print(f'  ADF on the markup net of the break: {adf(m - best[2]*Dk, ok):.2f}; net of break and trend: {adf(m - best[2]*Dk, ok, trend=True):.2f}')
print('WP5: DONE')

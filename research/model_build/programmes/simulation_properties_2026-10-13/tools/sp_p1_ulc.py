#!/usr/bin/env python3
"""sp_p1_ulc.py -- ROW SP.P1 (PREREG_SP_P1.md): is there an Australian ULC price frontier? MATLAB-free; numpy only (no statsmodels in this
environment): ADF / Engle-Granger t-statistics with lag length by AIC (0..4) against fixed 5 % critical values (MacKinnon 1991/2010, T ~ 100:
ADF const -2.89, ADF const+trend -3.45; EG two variables const -3.34, const+trend -3.78), DOLS with Newey-West (4 lags) standard errors.
Token 'SP_P1 ULC: DONE'."""
import pathlib, numpy as np, scipy.io as sio, csv
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_p' / 'sp_p1_ulc.txt'
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat')
names = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; y0 = int(str(d['INIT__'][0])[:4])
g = lambda n: D[:, names.index(n)].astype(float)
n = D.shape[0]; q = [f'{y0 + (i // 4)}Q{i % 4 + 1}' for i in range(n)]
defl = {}
for r in csv.DictReader(open(REPO / 'data' / 'au_domestic_deflators_q.csv')):
    y, m = int(r['date'][:4]), int(r['date'][5:7]); defl[f'{y}Q{(m - 1) // 3 + 1}'] = r
dd = lambda c: np.array([float(defl[k][c]) if k in defl and defl[k][c] else np.nan for k in q])
P = {'P1 AU_PQ_NM (= DFD IPD)': np.log(g('AU_PQ_NM')), 'P2 GDP IPD': np.log(dd('gdp_ipd')), 'P3 GNE IPD': np.log(dd('gne_ipd'))}
ind = {r['date']: r for r in csv.DictReader(open(REPO / 'data' / 'au_industry_deflators_q.csv'))}
ic = lambda c: np.array([float(ind[k][c]) if k in ind else np.nan for k in q])
P['P4 MARKET GVA deflator (SP.P1d)'] = np.log(ic('defl_market')); P['P5 total GVA deflator (SP.P1d)'] = np.log(ic('defl_total'))
U = {'U1 ln W - PROD_LAB (FR-BDF concept)': np.log(g('AU_W')) - g('AU_PROD_LAB'), 'U2 ln COE - ln YER (actual, economy)': np.log(g('AU_COE')) - np.log(g('AU_YER')),
     'U3 ln(COE-COE_M) - ln Q_NM (actual, non-mining)': np.log(g('AU_COE') - g('AU_COE_M')) - np.log(g('AU_Q_NM')),
     'U4 ln COE_MKT - ln market GVA volume (matched)': np.log(g('AU_COE_MKT')) - np.log(ic('vol_market'))}
L = []; p = lambda s='': L.append(s)

def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; k = X.shape[1]; s2 = e @ e / (len(y) - k)
    return b, np.sqrt(np.diag(s2 * np.linalg.pinv(X.T @ X))), e

def adf(x, trend=False, maxlag=4):
    best = None
    for k in range(maxlag + 1):
        dx = np.diff(x); T = len(dx) - k
        cols = [x[k:-1], np.ones(T)] + ([np.arange(T)] if trend else []) + [dx[k - j - 1:len(dx) - j - 1] for j in range(k)]
        X = np.column_stack(cols); yv = dx[k:]
        b, se, e = ols(yv, X); aic = np.log(e @ e / T) + 2 * X.shape[1] / T
        if best is None or aic < best[0]: best = (aic, b[0] / se[0], k)
    return best[1], best[2]

def nw(y, X, lags=4):
    b, _, e = ols(y, X); T = len(y); Xe = X * e[:, None]; S = Xe.T @ Xe
    for l in range(1, lags + 1):
        w = 1 - l / (lags + 1); G = Xe[l:].T @ Xe[:-l]; S += w * (G + G.T)
    XX = np.linalg.pinv(X.T @ X); return b, np.sqrt(np.diag(XX @ S @ XX))

p('SP_P1 ULC | dbase_updated.mat + au_domestic_deflators_q.csv | 5 % critical values: ADF c -2.89, ADF c+t -3.45, EG c -3.34, EG c+t -3.78')
for pn, pv in P.items():
    for un, uv in U.items():
        if pn[:2] in ('P4', 'P5') and un[:2] not in ('U1', 'U4'): continue
        if un[:2] == 'U4' and pn[:2] not in ('P4', 'P5'): continue
        ok = np.isfinite(pv) & np.isfinite(uv); idx = np.where(ok)[0]; pp, uu = pv[ok], uv[ok]; T = len(pp); t = np.arange(T)
        m = pp - uu; bt, set_, _ = ols(m, np.column_stack([np.ones(T), t]))
        p(f'\n### {pn}  vs  {un}  | {q[idx[0]]}..{q[idx[-1]]} (T {T})')
        a1, k1 = adf(m); a2, k2 = adf(m, True)
        p(f'  (a) markup P-U: drift {100 * bt[1]:+.4f} pp/q (t {bt[1] / set_[1]:+.1f}); ADF c {a1:+.2f} (lags {k1}) -> {"STATIONARY" if a1 < -2.89 else "unit root not rejected"}; ADF c+t {a2:+.2f} -> {"trend-stationary" if a2 < -3.45 else "not rejected"}')
        for lab, mask in [('2000Q3 (GST) step', np.array([q[i] >= '2000Q3' for i in idx])), ('2004Q1-2012Q4 (mining boom)', np.array(['2004Q1' <= q[i] <= '2012Q4' for i in idx])), ('2020Q1 step', np.array([q[i] >= '2020Q1' for i in idx]))]:
            b, se = nw(m, np.column_stack([np.ones(T), mask.astype(float)]))
            p(f'      mean shift {lab}: {100 * b[1]:+.2f} pp (NW t {b[1] / se[1]:+.2f})')
        for tr in [False, True]:
            X = np.column_stack([np.ones(T), uu] + ([t] if tr else [])); b, se, e = ols(pp, X); ae, ke = adf(e)
            du = np.diff(uu); rows = range(3, T - 2)
            Xd = np.array([[1.0, uu[i]] + ([float(i)] if tr else []) + [du[i - 1 + j] for j in range(-2, 3)] for i in rows]); bd, sd = nw(pp[3:T - 2], Xd)
            cv = -3.78 if tr else -3.34
            p(f'  ({"d" if tr else "b"}) EG{" with trend" if tr else ""}: OLS elasticity {b[1]:+.3f}; residual ADF {ae:+.2f} (cv {cv}) -> {"COINTEGRATED" if ae < cv else "not cointegrated"} | DOLS elasticity {bd[1]:+.3f} (NW se {sd[1]:.3f}; t vs 1 {(bd[1] - 1) / sd[1]:+.2f})')
p('\nSP_P1 ULC: DONE'); OUT.write_text('\n'.join(L) + '\n'); print('\n'.join(L))

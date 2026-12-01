#!/usr/bin/env python3
"""inv1_estimate.py -- programme AUS-M ideas (2026-12-01), idea INV1: inventories as a stock-to-sales error correction (AUS-M A14C/D/E).
Tier 0 estimation only; no model change. Run from the repo root:  python3 research/model_build/programmes/ausm_ideas_2026-12-01/tools/inv1_estimate.py
Reads (read-only) data/abs_rba/abs_5206_vol.csv (ABS 5206 chain volumes, SA) and data/farm_series_q.csv (row FS1's non-farm SA inventories).
Writes evidence/inv1_estimate.txt beside this folder.

Construction. The live law's parameters were estimated by data/pac_blocks/estimate_inventories_stock_ec.m on
    s_t = 100*HPcycle(cumsum(changes in inventories)/GDP), yg_t = 100*HPcycle(log GDP), OLS of s_t on s_(t-1), yg_(t-1).
This script keeps that stock object (so the dependent variable is the live law's own) and asks whether the AUS-M form fits it better:
    d s_t = c - a0*(s_(t-1) - kappa*fg_(t-1)) + a1*d s_(t-1) + a2*d fg_t + a3*d fg_(t-1) + e,
with fg = 100*HPcycle(log SALES), SALES one of: final sales (GDP - changes in inventories), domestic final demand, total final expenditure
(domestic final demand + exports). kappa = the marginal desired stock per unit of sales, in quarters of GDP. The live law is the nested case
fg = the output gap, a1 = a2 = a3 = 0 (a0 = 0.2553, a0*kappa = 0.1978). There is no chain-volume inventory STOCK LEVEL in the repo (only the
flow), so AUS-M's log(stock/sales) cannot be formed without an assumed initial stock; the gap form above does not need it.
Standard errors: Newey-West, 4 lags. No statsmodels on this machine: numpy only."""
import csv, os, sys
import numpy as np
np.seterr(all='ignore')
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'evidence', 'inv1_estimate.txt')
LAM, PSI = 0.2553, 0.1978     # the live values (model_facts.py au_lambda_iv / au_psi_iv, 2026-12-01); used only for the 'live law imposed' row

def ols(y, X, nw=4):
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b; n, k = X.shape
    XtXi = np.linalg.inv(X.T @ X); S = (X*e[:, None]).T @ (X*e[:, None])
    for L in range(1, nw + 1):
        w = 1 - L/(nw + 1); G = (X[L:]*e[L:, None]).T @ (X[:-L]*e[:-L, None]); S += w*(G + G.T)
    se = np.sqrt(np.diag(XtXi @ S @ XtXi)*n/(n - k)); r2 = 1 - (e @ e)/((y - y.mean()) @ (y - y.mean()))
    return b, se, r2, 1 - (1 - r2)*(n - 1)/(n - k), np.sqrt(e @ e/(n - k)), e
def hp(y, lam=1600):
    n = len(y); D = np.diff(np.eye(n), 2, axis=0); return y - np.linalg.solve(np.eye(n) + lam*D.T @ D, y)
def lag(x, k=1): return np.concatenate([np.full(k, np.nan), x[:-k]])
def d(x): return x - lag(x)

rows = list(csv.reader(open('data/abs_rba/abs_5206_vol.csv', encoding='latin-1')))
COL = {'dfd': 117, 'cii': 118, 'x': 120, 'm': 121, 'gdp': 123}
assert rows[0][117].strip().startswith('Domestic final demand') and rows[0][118].strip().startswith('Changes in inventories')
assert rows[0][120].strip().startswith('Exports') and rows[0][123].strip().startswith('GROSS DOMESTIC PRODUCT') and rows[2][118] == 'Seasonally Adjusted'
kk = []; D = {k: [] for k in COL}
for r in rows[10:]:
    if r[0].strip() and all(r[c].strip() for c in COL.values()):
        dd, m, yy = r[0].strip().split('/'); kk.append('%s-Q%d' % (yy, {3: 1, 6: 2, 9: 3, 12: 4}[int(m)]))
        for k, c in COL.items(): D[k].append(float(r[c]))
D = {k: np.array(v) for k, v in D.items()}
F = {r['TIME_PERIOD']: r for r in csv.DictReader(l for l in open('data/farm_series_q.csv') if not l.startswith('#'))}
assert all(F.get(k, {}).get('iv_nonfarm_sa') for k in kk), 'non-farm SA inventories do not cover the 5206 sample'
nf = np.array([float(F[k]['iv_nonfarm_sa']) for k in kk]); gdp = D['gdp']

L = ['INV1 Tier 0: stock-to-sales error correction for the general (non-farm) inventory stock. ABS 5206 chain volumes SA, %s..%s (%d quarters).' % (kk[0], kk[-1], len(kk)),
     'Dependent variable throughout: d s_t, s = 100*HPcycle(cumsum(flow)/GDP) (pp of GDP), the live estimator\'s stock object. Newey-West(4) t in brackets.',
     'Sales gaps fg = 100*HPcycle(log .): FS = GDP - changes in inventories; DFD = domestic final demand; TFE = DFD + exports; YG = GDP (the live law\'s).', '']
gaps = {'YG': 100*hp(np.log(gdp)), 'FS': 100*hp(np.log(gdp - D['cii'])), 'DFD': 100*hp(np.log(D['dfd'])), 'TFE': 100*hp(np.log(D['dfd'] + D['x']))}

def run(tag, flow, lo, hi):
    s = 100*hp(np.cumsum(flow)/gdp); ds = d(s)
    idx = np.array([(lo <= k <= hi) for k in kk]); idx[:3] = False
    y = ds[idx]; n = idx.sum(); one = np.ones(n)
    L.append('=== stock = %s; sample %s..%s, %d obs; sd(d s) %.4f pp, sd(s) %.4f pp ===' % (tag, [k for k, i in zip(kk, idx) if i][0], [k for k, i in zip(kk, idx) if i][-1], n, y.std(), s[idx].std()))
    e0 = y - (-LAM*lag(s)[idx] + PSI*lag(gaps['YG'])[idx]); e0 = e0 - e0.mean()
    L.append('  live law IMPOSED (lambda %.4f, psi %.4f on YG(-1)), constant free: R2 %.3f, s.e. %.4f' % (LAM, PSI, 1 - (e0 @ e0)/((y - y.mean()) @ (y - y.mean())), np.sqrt(e0 @ e0/(n - 1))))
    L.append('  %-22s %-16s %-16s %-16s %-16s %-16s %-8s %-7s %-7s %-7s' % ('spec', 's(-1)', 'fg(-1)', 'd s(-1)', 'd fg', 'd fg(-1)', 'kappa', 'R2', 'adjR2', 's.e.'))
    res = {}
    for g in ['YG', 'FS', 'DFD', 'TFE']:
        fg = gaps[g]
        for spec, cols in [('EC', [lag(s), lag(fg)]), ('EC+ds1', [lag(s), lag(fg), lag(ds)]), ('EC+ds1+dfg', [lag(s), lag(fg), lag(ds), d(fg)]),
                           ('EC+ds1+dfg+dfg1', [lag(s), lag(fg), lag(ds), d(fg), lag(d(fg))]), ('EC+ds1+dfg1 (recursive)', [lag(s), lag(fg), lag(ds), None, lag(d(fg))])]:
            use = [c for c in cols if c is not None]
            b, se, r2, ar2, ser, _ = ols(y, np.column_stack([one] + [c[idx] for c in use]))
            cell = []; j = 1
            for c in cols + [None]*(5 - len(cols)):
                if c is None: cell.append('%-16s' % '.')
                else: cell.append('%-16s' % ('%+.4f [%+.2f]' % (b[j], b[j]/se[j]))); j += 1
            L.append('  %-22s %s %-8s %-7.3f %-7.3f %-7.4f' % (g + ' ' + spec.replace('EC+ds1+dfg1 (recursive)', 'EC+ds1+dfg1'), ' '.join(cell), '%+.3f' % (-b[2]/b[1]), r2, ar2, ser))
            res[(g, spec)] = (b, se, r2, ar2, ser)
        L.append('')
    # encompassing: the output gap and the final-sales gap together (which one does the stock correct towards?)
    b, se, r2, ar2, ser, _ = ols(y, np.column_stack([one, lag(s)[idx], lag(gaps['YG'])[idx], lag(gaps['FS'])[idx]]))
    L.append('  encompassing, EC only: s(-1) %+.4f [%+.2f], YG(-1) %+.4f [%+.2f], FS(-1) %+.4f [%+.2f]; R2 %.3f' % (b[1], b[1]/se[1], b[2], b[2]/se[2], b[3], b[3]/se[3], r2))
    b, se, r2, ar2, ser, _ = ols(y, np.column_stack([one, lag(s)[idx], lag(gaps['YG'])[idx], lag(ds)[idx]]))
    L.append('  live law + d s(-1) only: s(-1) %+.4f [%+.2f], YG(-1) %+.4f [%+.2f], d s(-1) %+.4f [%+.2f]; R2 %.3f, adjR2 %.3f, s.e. %.4f' % (b[1], b[1]/se[1], b[2], b[2]/se[2], b[3], b[3]/se[3], r2, ar2, ser))
    # robustness: the raw flow share as the dependent variable (no two-sided filter on the left-hand side)
    yr = (100*flow/gdp)[idx]
    for g in ['YG', 'FS']:
        b, se, r2, ar2, ser, _ = ols(yr, np.column_stack([one, lag(s)[idx], lag(gaps[g])[idx], lag(100*flow/gdp)[idx]]))
        L.append('  robustness, dependent = 100*flow/GDP (unfiltered): s(-1) %+.4f [%+.2f], %s(-1) %+.4f [%+.2f], own lag %+.4f [%+.2f]; R2 %.3f' % (b[1], b[1]/se[1], g, b[2], b[2]/se[2], b[3], b[3]/se[3], r2))
    L.append('')
    return res

R = {}
for tag, flow in [('NON-FARM SA (farm_series_q.csv iv_nonfarm_sa)', nf), ('TOTAL SA (5206 A2304112A, the anchor estimator\'s series)', D['cii'])]:
    for lo, hi in [('1974-Q3', '2026-Q2'), ('1993-Q1', '2026-Q2'), ('1993-Q1', '2019-Q4')]:
        R[(tag[:5], lo, hi)] = run(tag, flow, lo, hi)
open(OUT, 'w').write('\n'.join(L) + '\n'); print('\n'.join(L))

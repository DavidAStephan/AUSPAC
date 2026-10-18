#!/usr/bin/env python3
"""sp_w1_t0.py -- ROW SP.W1 Tier 0 (PREREG_SP_W1.md): the wage law's CPI-indexation leg by OLS in wages.m's frame (dynamic homogeneity; the
level EC, slack, rw-gap and spill legs held at their compiled values), lambda held at 0.14 (R276); (lambda, gamma) jointly as a comparator.
Token 'SP_W1 T0: DONE'."""
import pathlib, subprocess, re, numpy as np, scipy.io as sio
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_w' / 'sp_w1_t0.txt'
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat'); names = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
y0 = int(str(d['INIT__'][0])[:4]); n = D.shape[0]; q = [f'{y0 + i // 4}Q{i % 4 + 1}' for i in range(n)]
g = lambda nm: D[:, names.index(nm)].astype(float)
mod = (REPO / 'auspac' / 'model' / 'consumption_joint.mod').read_text()
pv = lambda nm: float(re.search(r'(?m)^' + nm + r' = ([^;]+);', mod).group(1))
L = lambda x, k=1: np.concatenate([np.full(k, np.nan), x[:-k]])
lw = np.log(g('AU_W')); dlw = lw - L(lw); prod = g('AU_PROD_LAB'); pib = g('AU_PIBAR')
nom = pib / 100 + (prod - L(prod)); rw = g('AU_RW_L')
imp = (-pv('au_w_kappa') * g('AU_PV_U') / 100 - pv('au_w_rw_gap') * (L(rw) - L(rw, 2)) - pv('au_ecm_pac_w') * L(rw)
       + pv('au_wage_mspill') * (np.log(g('AU_IB_M')) - L(np.log(g('AU_IB_M'))) - pv('au_g_km') / 100 - g('AU_DLN_KM')))
pcpi = 100 * (np.log(g('AU_PQ')) - L(np.log(g('AU_PQ'))))
xi = (L(pcpi) - pib) / 100                       # the indexation regressor (pi_CPI(-1) - pibar)/100
cov = np.array([k in {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'} for k in q])
rng = np.array([k >= '1995Q1' for k in q])
out = []; p = out.append
p(f'SP_W1 T0 | dbase_updated.mat + consumption_joint.mod (au_w_pac_L1 live {pv("au_w_pac_L1"):.4f}) | indexation regressor sd {np.nanstd(xi):.5f}')
def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; T, k = X.shape
    return b, np.sqrt(np.diag((e @ e / (T - k)) * np.linalg.pinv(X.T @ X))), T
for lab, keep in [('ex-2020Q1-2021Q4 (PRIMARY)', rng & ~cov), ('full sample', rng)]:
    lam = 0.14
    y = dlw - nom - imp - lam * (L(dlw) - nom)
    ok = keep & np.isfinite(y) & np.isfinite(xi)
    b, se, T = ols(y[ok], xi[ok][:, None])
    p(f'\n=== {lab} | {q[np.where(ok)[0][0]]}..{q[np.where(ok)[0][-1]]} (T {T})')
    p(f'  lambda held 0.14: gamma {b[0]:+.4f} (se {se[0]:.4f}; t {b[0]/se[0]:+.2f}; 95 % {b[0]-1.96*se[0]:+.3f}..{b[0]+1.96*se[0]:+.3f}) | t vs ECB-BASE 0.14 {(b[0]-0.14)/se[0]:+.2f}, vs FR-BDF 0.25 {(b[0]-0.25)/se[0]:+.2f}')
    y2 = dlw - nom - imp; X2 = np.column_stack([L(dlw) - nom, xi]); ok2 = keep & np.all(np.isfinite(np.column_stack([y2, X2])), axis=1)
    b2, se2, T2 = ols(y2[ok2], X2[ok2])
    p(f'  jointly: lambda {b2[0]:+.4f} (t {b2[0]/se2[0]:+.2f}), gamma {b2[1]:+.4f} (t {b2[1]/se2[1]:+.2f})')
p('\nSP_W1 T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))

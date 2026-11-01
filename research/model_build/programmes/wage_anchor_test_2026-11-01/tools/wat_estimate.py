#!/usr/bin/env python3
"""wat_estimate.py -- the anchor test in the block's frame (PREREG.md). Reads evidence/wage_frame.csv (the block's own regressors, injected export in a clone) and the RBA's G3 table. theta = a if the anchor is A, 0 if the anchor is the target."""
import csv, os, numpy as np
E = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'evidence')
F = list(csv.DictReader(open(os.path.join(E, 'wage_frame.csv'))))
g = lambda k: np.array([float(r[k]) for r in F])
yr, q = g('year').astype(int), g('sub').astype(int); lam, gam, a, T = 0.14, 0.14, 0.72, 0.625
cov = g('covid') > 0
dlw, dlw1, dp, imp, pi1, B = g('dlw'), g('dlw1'), g('dprod'), g('impW'), g('picpi1'), g('pibar')
nom = B/100 + dp
yI = dlw - nom - imp - lam*(dlw1 - nom); xI = (pi1 - B)/100; k = np.isfinite(yI) & np.isfinite(xI) & ~cov
gI = (xI[k] @ yI[k])/(xI[k] @ xI[k]); e = yI[k]-xI[k]*gI; tI = gI/np.sqrt((e @ e)/(k.sum()-1)/(xI[k] @ xI[k]))
print(f'CONTROL block gamma OLS: replica {gI:+.4f} t {tI:.2f} (block printed +0.1814, t 1.48; export {g("gI")[0]:+.4f} {g("tI")[0]:.2f}) T {k.sum()}')
LHS = dlw - lam*dlw1 - gam*pi1/100 - (1-lam)*dp - imp - a*T/100
R = list(csv.reader(open(os.path.join(E, 'rba_g3_inflation_expectations.csv'), encoding='utf-8-sig'))); t = R[1]; ids = next(r for r in R if r and r[0] == 'Series ID')
def fl(x):
    try: return float(x)
    except ValueError: return np.nan
S = {}
for r in R:
    if r and r[0][:1].isdigit():
        d, m, y = r[0].split('/'); S[(int(y), (int(m)+2)//3)] = r
def series(j): return np.array([fl(S[(y, s)][j]) if (y, s) in S and j < len(S[(y, s)]) and S[(y, s)][j] else np.nan for y, s in zip(yr, q)])
def fit(x, keep, lab):
    k = np.isfinite(LHS) & np.isfinite(x) & keep
    if k.sum() < 25: print(f'  {lab:44s} T {k.sum()} too few'); return
    X = x[k]/100; b = (X @ LHS[k])/(X @ X); e = LHS[k]-X*b; se = np.sqrt((e @ e)/(k.sum()-1)/(X @ X))
    X2 = np.c_[X, np.ones(k.sum())]; b2 = np.linalg.solve(X2.T @ X2, X2.T @ LHS[k]); e2 = LHS[k]-X2 @ b2; se2 = np.sqrt(np.diag((e2 @ e2)/(k.sum()-2)*np.linalg.inv(X2.T @ X2)))
    print(f'  {lab:44s} T {k.sum():3d} sd(x) {np.std(x[k]):.3f} theta {b:+.3f} se {se:.3f} t0 {b/se:+.2f} t(.72) {(b-a)/se:+.2f} | with const {b2[0]:+.3f} se {se2[0]:.3f} t0 {b2[0]/se2[0]:+.2f} | rmse {np.sqrt(np.mean(e**2))*100:.4f} target rmse {np.sqrt(np.mean(LHS[k]**2))*100:.4f}')
for name, keep in (('MAIN: ex 2020Q1-2021Q4', ~cov), ('1995-2019', yr < 2020), ('full', np.ones(len(yr), bool))):
    print(name)
    fit(B - T, keep, 'AU_PIBAR')
    for j in range(1, len(t)):
        fit(series(j)/4 - T, keep, f'{ids[j]} {t[j][:30]}')

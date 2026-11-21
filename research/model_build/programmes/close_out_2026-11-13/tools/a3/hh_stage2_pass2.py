#!/usr/bin/env python3
"""hh_stage2_pass2.py <stage2 folder> -- STAGE 2, second pass (2026-11-19): the first pass (hh_stage2.py) found NO error correction in any
form (consumption growth is LOWER when income exceeds consumption: the saving ratio's long swings). This pass adds an expected-income-growth
term, a perfect-foresight proxy for log(permanent/current) income: the mean of log real non-property income per head over the next k quarters
less today's, lagged one quarter (so it is endogenous and an upper bound on what households could know). Reads hh_stage2_data.csv; OLS with
Newey-West(4); long-run coefficients by the delta method. Sums are einsum (numpy 2.0's matmul prints spurious warnings on this machine)."""
import csv, math, os, sys, site
sys.path.append(site.getusersitepackages())
import numpy as np

F = sys.argv[1]; R = list(csv.DictReader(open(os.path.join(F, 'hh_stage2_data.csv'))))
f = lambda r, k: float(r[k]) if r[k] not in ('', None) else None
Q = [r['quarter'] for r in R]; N = len(Q); col = lambda k: [f(r, k) for r in R]
c, yt, ynp, nla, ifa, ha, dc, dur, dy, lnw = (col(k) for k in ('c', 'y_tot', 'y_np', 'L_nla', 'L_ifa', 'L_ha', 'dc', 'dur', 'dy_lt', 'L_lnw'))
lag = lambda x, k=1: [None] * k + x[:-k]
rr = lag(col('rr'))
fwd = lambda y, k: [(sum(y[i + 1:i + 1 + k]) / k - y[i]) if i + k < N and all(v is not None for v in y[i:i + 1 + k]) else None for i in range(N)]
bwd = lambda y, k: [4 * (y[i] - y[i - k]) / k if i >= k else None for i in range(N)]
out = open(os.path.join(F, 'HH_STAGE2_PASS2_REPORT.txt'), 'w', encoding='utf-8')
LR = ('NLA', 'IFA', 'HA', 'lnW', 'yperm12', 'gtrend', 'NW')


def P(s=''):
    print(s); out.write(s + '\n')


def reg(names, cols, s0, s1, L=4):
    idx = [i for i, q in enumerate(Q) if s0 <= q <= s1 and all(x[i] is not None for x in cols) and dc[i] is not None]
    dq = [q for q in ['%dQ%d' % (y, k) for y in (2020, 2021) for k in (1, 2, 3, 4)] if Q[idx[0]] <= q <= Q[idx[-1]]]
    X = np.array([[1.0] + [x[i] for x in cols] + [1.0 if Q[i] == d else 0.0 for d in dq] for i in idx]); y = np.array([dc[i] for i in idx]); n, k = X.shape
    XtXi = np.linalg.inv(np.einsum('ij,ik->jk', X, X)); b = np.einsum('jk,k->j', XtXi, np.einsum('ij,i->j', X, y)); e = y - np.einsum('ij,j->i', X, b)
    Xe = X * e[:, None]; S = np.einsum('ij,ik->jk', Xe, Xe)
    for l in range(1, L + 1):
        G = np.einsum('ij,ik->jk', Xe[l:], Xe[:-l]); S += (1 - l / (L + 1)) * (G + G.T)
    V = np.einsum('ij,jk,kl->il', XtXi, S, XtXi) * n / (n - k); se = np.sqrt(np.diag(V))
    keep = np.array([Q[i] not in dq for i in idx]); sig = 100 * math.sqrt(float(np.einsum('i,i->', e[keep], e[keep])) / (keep.sum() - (k - len(dq))))
    s = 'n %d sigma %.3f | ' % (n, sig) + ' | '.join('%s %+.4f (t %.2f)' % (nm, b[j + 1], b[j + 1] / se[j + 1]) for j, nm in enumerate(names))
    lam = b[1]; lr = []
    for j, nm in enumerate(names[1:], start=2):
        if nm in LR and abs(lam) > 1e-6:
            g = np.zeros(k); g[j] = 1 / lam; g[1] = -b[j] / lam ** 2; lr.append('%s %+.3f (s.e. %.3f)' % (nm, b[j] / lam, math.sqrt(float(g @ V @ g))))
    return s + ('\n        long run: ' + ' | '.join(lr) if lr else '')


Lnp = lag([a - b for a, b in zip(ynp, c)]); Lyt = lag([a - b for a, b in zip(yt, c)])
yp12 = lag(fwd(ynp, 12)); yp12t = lag(fwd(yt, 12)); gb = lag(bwd(ynp, 20))
nw = [(a + b + h) if None not in (a, b, h) else None for a, b, h in zip(nla, ifa, ha)]
P('STAGE 2, SECOND PASS -- an expected-income-growth term (perfect-foresight proxy, 12 quarters ahead, lagged one quarter). Dependent: change in log real consumption per head.')
P('speed = the coefficient on lagged (log non-property income - log consumption); NLA / IFA / HA = the three balance-sheet parts over annual non-property income, lagged.')
for s0, s1 in [('1990Q1', '2019Q4'), ('1990Q1', '2007Q4'), ('2000Q1', '2019Q4')]:
    P('--- sample %s..%s' % (s0, s1))
    P('  M0 income only          : ' + reg(['speed'], [Lnp], s0, s1))
    P('  M1 + expected growth    : ' + reg(['speed', 'yperm12'], [Lnp, yp12], s0, s1))
    P('  M2 + three wealth parts : ' + reg(['speed', 'yperm12', 'NLA', 'IFA', 'HA'], [Lnp, yp12, nla, ifa, ha], s0, s1))
    P('  M3 M2 + short run       : ' + reg(['speed', 'yperm12', 'NLA', 'IFA', 'HA', 'd income', 'd unemp', 'real rate'], [Lnp, yp12, nla, ifa, ha, dy, dur, rr], max(s0, '1993Q3'), s1))
    P('  M4 one wealth (the sum) : ' + reg(['speed', 'yperm12', 'NW'], [Lnp, yp12, nw], s0, s1))
    P('  P1 present form (total income, expected growth, log net worth): ' + reg(['speed', 'yperm12', 'lnW'], [Lyt, yp12t, lnw], s0, s1))
P('--- backward-looking alternative (20-quarter trailing income growth, annualised), 1994Q1..2019Q4')
P('  B1 : ' + reg(['speed', 'gtrend', 'NLA', 'IFA', 'HA'], [Lnp, gb, nla, ifa, ha], '1994Q1', '2019Q4'))
P('HH STAGE 2 PASS 2: DONE'); out.close()

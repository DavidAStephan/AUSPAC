#!/usr/bin/env python3
"""hh_stage2_pass3.py <stage2 folder> -- STAGE 2, third pass (2026-11-19, item 1 of the principal's order): the expected-income term of pass 2
was a perfect-foresight proxy (realised income over the next 12 quarters). Here it is replaced by a FORECAST from information dated t
(trailing income growth, income against its five-year average, the unemployment rate and its change, the real cash rate), fitted on the
sample excluding 2020-21. Question: does the pass-2 result (the term is significant and restores error correction) survive a term
households could have formed? OLS, Newey-West; einsum sums. Writes HH_STAGE2_PASS3_REPORT.txt."""
import csv, math, os, sys, site
sys.path.append(site.getusersitepackages())
import numpy as np

F = sys.argv[1]; R = list(csv.DictReader(open(os.path.join(F, 'hh_stage2_data.csv')))); f = lambda r, k: float(r[k]) if r[k] not in ('', None) else None
Q = [r['quarter'] for r in R]; N = len(Q); col = lambda k: [f(r, k) for r in R]
c, ynp, nla, ifa, ha, dc, dur, ur, rr = (col(k) for k in ('c', 'y_np', 'L_nla', 'L_ifa', 'L_ha', 'dc', 'dur', 'ur', 'rr'))
lag = lambda x, k=1: [None] * k + x[:-k]
fwd = lambda y, k: [(sum(y[i + 1:i + 1 + k]) / k - y[i]) if i + k < N and all(v is not None for v in y[i:i + 1 + k]) else None for i in range(N)]
out = open(os.path.join(F, 'HH_STAGE2_PASS3_REPORT.txt'), 'w', encoding='utf-8')


def P(s=''):
    print(s); out.write(s + '\n')


def ols(y, X, L=4):
    n, k = X.shape; XtXi = np.linalg.inv(np.einsum('ij,ik->jk', X, X)); b = np.einsum('jk,k->j', XtXi, np.einsum('ij,i->j', X, y)); e = y - np.einsum('ij,j->i', X, b)
    Xe = X * e[:, None]; S = np.einsum('ij,ik->jk', Xe, Xe)
    for l in range(1, L + 1):
        G = np.einsum('ij,ik->jk', Xe[l:], Xe[:-l]); S += (1 - l / (L + 1)) * (G + G.T)
    V = np.einsum('ij,jk,kl->il', XtXi, S, XtXi) * n / (n - k); return b, np.sqrt(np.diag(V)), e, V


yp = fwd(ynp, 12)
g4 = [ynp[i] - ynp[i - 4] if i >= 4 else None for i in range(N)]; g12 = [(ynp[i] - ynp[i - 12]) / 3 if i >= 12 else None for i in range(N)]
dev = [ynp[i] - sum(ynp[i - 20:i]) / 20 if i >= 20 else None for i in range(N)]
du4 = [ur[i] - ur[i - 4] if i >= 4 and ur[i] is not None and ur[i - 4] is not None else None for i in range(N)]
Z = [g4, g12, dev, ur, du4, rr]; zn = ['income growth 4q', 'income growth 12q (annual rate)', 'income over its 5-year average', 'unemployment rate', 'unemployment change 4q', 'real cash rate']
idx = [i for i in range(N) if yp[i] is not None and all(z[i] is not None for z in Z) and not ('2020Q1' <= Q[i] <= '2021Q4')]
X = np.array([[1.0] + [z[i] for z in Z] for i in idx]); y = np.array([yp[i] for i in idx]); b, se, e, V = ols(y, X, L=12)
P('STAGE 2, THIRD PASS. FORECASTING EQUATION for the 12-quarter income term, %s..%s, n %d, R2 %.2f (Newey-West 12):' % (Q[idx[0]], Q[idx[-1]], len(idx), 1 - float(e @ e) / float(((y - y.mean()) ** 2).sum())))
for j, nm in enumerate(zn): P('   %-34s %+.4f (t %.2f)' % (nm, b[j + 1], b[j + 1] / se[j + 1]))
ypf = [float(b[0] + sum(b[j + 1] * Z[j][i] for j in range(len(Z)))) if all(z[i] is not None for z in Z) else None for i in range(N)]
Lnp = lag([a - b_ for a, b_ in zip(ynp, c)]); ypfL = lag(ypf)


def reg(names, cols, s0, s1):
    ix = [i for i, q in enumerate(Q) if s0 <= q <= s1 and all(x[i] is not None for x in cols) and dc[i] is not None]
    dq = [q for q in ['%dQ%d' % (yy, k) for yy in (2020, 2021) for k in (1, 2, 3, 4)] if Q[ix[0]] <= q <= Q[ix[-1]]]
    X = np.array([[1.0] + [x[i] for x in cols] + [1.0 if Q[i] == d else 0.0 for d in dq] for i in ix]); y = np.array([dc[i] for i in ix]); b, se, e, V = ols(y, X); n, k = X.shape
    keep = np.array([Q[i] not in dq for i in ix]); sig = 100 * math.sqrt(float(e[keep] @ e[keep]) / (keep.sum() - (k - len(dq))))
    s = 'n %d sigma %.3f | ' % (n, sig) + ' | '.join('%s %+.4f (t %.2f)' % (nm, b[j + 1], b[j + 1] / se[j + 1]) for j, nm in enumerate(names)); lam = b[1]; lr = []
    for j, nm in enumerate(names[1:], start=2):
        if nm in ('NLA', 'IFA', 'HA', 'E[income]') and abs(lam) > 1e-6:
            g = np.zeros(k); g[j] = 1 / lam; g[1] = -b[j] / lam ** 2; lr.append('%s %+.3f (s.e. %.3f)' % (nm, b[j] / lam, math.sqrt(float(g @ V @ g))))
    return s + ('\n          long run: ' + ' | '.join(lr) if lr else '')


P()
for s0, s1 in [('1994Q1', '2019Q4'), ('1994Q1', '2025Q3'), ('1994Q1', '2007Q4'), ('2003Q1', '2019Q4')]:
    P('--- %s..%s' % (s0, s1))
    P('  F1 forecast term            : ' + reg(['speed', 'E[income]'], [Lnp, ypfL], s0, s1))
    P('  F2 + three wealth parts     : ' + reg(['speed', 'E[income]', 'NLA', 'IFA', 'HA'], [Lnp, ypfL, nla, ifa, ha], s0, s1))
    P('  F3 F2 + unemployment change : ' + reg(['speed', 'E[income]', 'NLA', 'IFA', 'HA', 'dU'], [Lnp, ypfL, nla, ifa, ha, dur], s0, s1))
P('HH STAGE 2 PASS 3: DONE'); out.close()

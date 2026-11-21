#!/usr/bin/env python3
"""hh_stage2_pass4.py <stage2 folder> -- STAGE 2, fourth pass (2026-11-19, item 1): a shift in saving behaviour. MARTIN's long-run
consumption equation carries a LEVEL SHIFT in 2007Q1 ("an observed shift in the household saving rate"); the Muellbauer form carries a
credit-conditions index. Here the simplest versions: a step dummy (2007Q1; 2008Q4 as the alternative) in the error-correction term, with
and without the three balance-sheet parts, on the sample from 1990 (no interest-rate term, which no pass found significant, so the sample
is not cut at 1993). Question: with the shift allowed for, is there error correction and are the wealth propensities identified?
Also a smooth version: the step replaced by a logistic transition centred on 2008Q3 with a two-year width. OLS, Newey-West(4), einsum sums."""
import csv, math, os, sys, site
sys.path.append(site.getusersitepackages())
import numpy as np

F = sys.argv[1]; R = list(csv.DictReader(open(os.path.join(F, 'hh_stage2_data.csv')))); f = lambda r, k: float(r[k]) if r[k] not in ('', None) else None
Q = [r['quarter'] for r in R]; N = len(Q); col = lambda k: [f(r, k) for r in R]
c, ynp, yt, nla, ifa, ha, dc, dur, lnw = (col(k) for k in ('c', 'y_np', 'y_tot', 'L_nla', 'L_ifa', 'L_ha', 'dc', 'dur', 'L_lnw'))
lag = lambda x, k=1: [None] * k + x[:-k]
out = open(os.path.join(F, 'HH_STAGE2_PASS4_REPORT.txt'), 'w', encoding='utf-8')
ANCH = {'NLA': 0.15, 'IFA': 0.035, 'HA': 0.024}      # the values proposed in specs/a3/HH_STAGE3.md section 3


def P(s=''):
    print(s); out.write(s + '\n')


def reg(names, cols, s0, s1, L=4):
    ix = [i for i, q in enumerate(Q) if s0 <= q <= s1 and all(x[i] is not None for x in cols) and dc[i] is not None]
    dq = [q for q in ['%dQ%d' % (yy, k) for yy in (2020, 2021) for k in (1, 2, 3, 4)] if Q[ix[0]] <= q <= Q[ix[-1]]]
    X = np.array([[1.0] + [x[i] for x in cols] + [1.0 if Q[i] == d else 0.0 for d in dq] for i in ix]); y = np.array([dc[i] for i in ix]); n, k = X.shape
    XtXi = np.linalg.inv(np.einsum('ij,ik->jk', X, X)); b = np.einsum('jk,k->j', XtXi, np.einsum('ij,i->j', X, y)); e = y - np.einsum('ij,j->i', X, b)
    Xe = X * e[:, None]; S = np.einsum('ij,ik->jk', Xe, Xe)
    for l in range(1, L + 1):
        G = np.einsum('ij,ik->jk', Xe[l:], Xe[:-l]); S += (1 - l / (L + 1)) * (G + G.T)
    V = np.einsum('ij,jk,kl->il', XtXi, S, XtXi) * n / (n - k); se = np.sqrt(np.diag(V))
    keep = np.array([Q[i] not in dq for i in ix]); sig = 100 * math.sqrt(float(e[keep] @ e[keep]) / (keep.sum() - (k - len(dq))))
    s = 'n %d sigma %.3f | ' % (n, sig) + ' | '.join('%s %+.4f (t %.2f)' % (nm, b[j + 1], b[j + 1] / se[j + 1]) for j, nm in enumerate(names)); lam = b[1]; lr = []
    for j, nm in enumerate(names[1:], start=2):
        if nm in ('NLA', 'IFA', 'HA', 'shift', 'lnW') and abs(lam) > 1e-6:
            g = np.zeros(k); g[j] = 1 / lam; g[1] = -b[j] / lam ** 2; sd = math.sqrt(float(g @ V @ g)); v = b[j] / lam
            lr.append('%s %+.3f (s.e. %.3f%s)' % (nm, v, sd, '; against %.3g: t %.2f' % (ANCH[nm], (v - ANCH[nm]) / sd) if nm in ANCH else ''))
    return s + ('\n          long run: ' + ' | '.join(lr) if lr else '')


Lnp = lag([a - b for a, b in zip(ynp, c)]); Lyt = lag([a - b for a, b in zip(yt, c)])
step = lambda q0: [1.0 if q >= q0 else 0.0 for q in Q]
t0 = Q.index('2008Q3'); smooth = [1 / (1 + math.exp(-(i - t0) / 2.0)) for i in range(N)]      # logistic, about two years from 12 % to 88 %
P('STAGE 2, FOURTH PASS -- a shift in saving behaviour allowed for. Dependent: change in log real consumption per head. speed = the coefficient on lagged')
P('(log non-property income - log consumption); a NEGATIVE long-run shift = households consume less of a given income and wealth after the date.')
for s0, s1 in [('1990Q1', '2019Q4'), ('1990Q1', '2025Q3')]:
    P('--- sample %s..%s' % (s0, s1))
    for lab, sh in [('step 2007Q1 (MARTIN)', step('2007Q1')), ('step 2008Q4', step('2008Q4')), ('smooth, centred 2008Q3', smooth)]:
        P('  %-24s income only      : ' % lab + reg(['speed', 'shift'], [Lnp, sh], s0, s1))
        P('  %-24s + three parts    : ' % lab + reg(['speed', 'shift', 'NLA', 'IFA', 'HA'], [Lnp, sh, nla, ifa, ha], s0, s1))
        P('  %-24s + parts + dU     : ' % lab + reg(['speed', 'shift', 'NLA', 'IFA', 'HA', 'dU'], [Lnp, sh, nla, ifa, ha, dur], s0, s1))
    P('  present form (total income, log net worth) with the 2007Q1 step: ' + reg(['speed', 'shift', 'lnW'], [Lyt, step('2007Q1'), lnw], s0, s1))
P('HH STAGE 2 PASS 4: DONE'); out.close()

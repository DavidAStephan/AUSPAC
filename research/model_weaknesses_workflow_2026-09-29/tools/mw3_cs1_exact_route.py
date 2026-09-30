#!/usr/bin/env python3
"""mw3_cs1_exact_route.py -- step 2 of the CS1 EXACT ROUTE (R154, register §1.-708). Usage: mw3_cs1_exact_route.py <residual.csv>
y_t = theta0*x_t + res_t holds by definition in the model (every ported term held, the rate pair tied at theta0 = the compiled value),
so theta = theta0 + OLS(res on [1, x]). res is the MODEL's own residual (step 1, tools/mw3_save_model_residual.m); x is built by
mw3_cs1_rate_estimate.py's code (pe components evaluated from the compiled h-literals). Reports theta with t against ZERO and against
FR-BDF's ANCHOR (production a_c_i/100), full sample and excl. 2020-21, and the CS1_THETA_FULL line the consumption block asserts."""
import sys, os, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'mw3_cs1_rate_estimate.py')).read().split("res_rec = y - th0 * x")[0]
g = {'__file__': os.path.join(HERE, 'mw3_cs1_rate_estimate.py')}; exec(compile(src, 'mw3_cs1_rate_estimate', 'exec'), g)
dates, x, th0 = g['dates'], g['x'], g['th0']
ANCHOR = -0.011455847255369929   # production a_c_i/100 (dynare/au_pac.mod:3985, display -1.1455847255369929)
lab = ['%dQ%d' % d for d in dates]; idx = {l: i for i, l in enumerate(lab)}
rm = np.full(len(x), np.nan)
for line in open(sys.argv[1]):
    d, v = line.strip().split(',')
    if d in idx: rm[idx[d]] = float(v)
covid = np.array([2020 <= yy <= 2021 for yy, qq in dates])
print('compiled theta0 %+.12f | anchor %+.12f' % (th0, ANCHOR))
for excl in (False, True):
    ok = np.isfinite(rm) & np.isfinite(x)
    if excl: ok &= ~covid
    X = np.column_stack([np.ones(ok.sum()), x[ok]]); Y = rm[ok]
    b, *_ = np.linalg.lstsq(X, Y, rcond=None); e = Y - X @ b; n = len(Y)
    se = np.sqrt(np.diag((e @ e / (n - 2)) * np.linalg.inv(X.T @ X)))[1]; th = th0 + b[1]
    print('%-14s n %3d | theta %+.12f (s.e. %.6f) | t vs 0 %+.2f | t vs anchor %+.2f | ratio to anchor %.2f'
          % ('excl. 2020-21' if excl else 'full', n, th, se, th / se, (th - ANCHOR) / se, th / ANCHOR))
    if not excl: print('CS1_THETA_FULL %.12f' % th)

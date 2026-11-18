#!/usr/bin/env python3
"""tr_us_rule_t0.py -- programme A3, group TRADE, side finding X1 (specs/a3/TRADE.md X1.1, "Related"): the US policy rule's coefficients on the
series the model carries. DATA TIER 0, no model change, no MATLAB (reads auspac/data/dbase_updated.mat directly).

The live law (joint, name AU_I_US):  AU_I_US = AU_IBAR_US + au_alpha_i_us*AU_PI_US_GAP(-1) + au_beta_i_us*AU_YHAT_US(-1) + res
with AU_I_US the federal funds rate over four (%/q), AU_PI_US_GAP US CPI inflation less its anchor (%/q) and AU_YHAT_US the US output gap in
PERCENT. Both coefficients are the reference's 0.5; in the reference the gap was a FRACTION, so since row RV2.2 the rule's response to the gap
is 100 times the reference's: 0.5 %/q per 1 % of gap = 2 pp a year, where Taylor (1993) moves the annual rate by 0.5 per 1 % of gap (0.125 in
these units) and by 1.5 per point of annual inflation (1.5 per point of quarterly inflation in these units: both sides quarterly).

Forms (OLS, Newey-West(4); the law has no constant, the forms print with and without):
  S  static, the law's own form:      i - ibar = a*pigap(-1) + b*yhat(-1)
  D  partial adjustment (the usual estimated rule): i - ibar = rho*(i(-1) - ibar(-1)) + (1-rho)*(a*pigap(-1) + b*yhat(-1)); a, b long-run, delta method
Samples: 1995Q1 on; 1995Q1-2008Q4 (before the lower bound); ex 2009Q1-2015Q4 and 2020Q2-2021Q4 (the lower-bound quarters dropped).
RULE (written before the run): the gap coefficient is re-set only if the static form on the full sample REJECTS the live 0.5 (|t against 0.5| >= 1.96)
and the estimate is positive; the value shipped is then the estimate if it is significant against zero, else Taylor's 0.125 as a disclosed calibration.
The inflation coefficient is reported, and re-set by the same rule against its live 0.5.
Usage: python3 tr_us_rule_t0.py > evidence/a3/tr_us_rule_t0.txt     Last line: TR US RULE T0: DONE"""
import os, sys, subprocess, numpy as np, scipy.io as sio
here = os.path.dirname(os.path.abspath(__file__)); repo = os.path.abspath(os.path.join(here, *['..'] * 6))
m = sio.loadmat(os.path.join(repo, 'auspac', 'data', 'dbase_updated.mat'), squeeze_me=True)
names = [str(x) for x in m['NAMES__']]; D = m['DATA__']; init = str(m['INIT__']); y0, q0 = int(init[:4]), int(init[-1])
kq = y0 * 4 + q0 - 1 + np.arange(D.shape[0]); g = lambda n: D[:, names.index(n)].astype(float)
print(subprocess.run(['python3', os.path.join(repo, 'auspac', 'aux', 'model_facts.py'), '--stamp'], capture_output=True, text=True).stdout.strip())
print('tr_us_rule_t0 | dbase %s, %d quarters | live au_alpha_i_us 0.5, au_beta_i_us 0.5 (model_facts)' % (init, D.shape[0]))
i, ib, pg, yh = g('AU_I_US'), g('AU_IBAR_US'), g('AU_PI_US_GAP'), g('AU_YHAT_US')
lag = lambda x: np.r_[np.nan, x[:-1]]
print('units check: sd AU_I_US %.3f %%/q, sd AU_PI_US_GAP %.3f %%/q, sd AU_YHAT_US %.3f (percent), sd (i - ibar) %.3f' % tuple(np.nanstd(v) for v in (i, pg, yh, i - ib)))

def nw(y, X, L=4):
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b; Q = np.linalg.inv(X.T @ X); Xe = X * e[:, None]; S = Xe.T @ Xe
    for l in range(1, L + 1):
        G = Xe[l:].T @ Xe[:-l]; S += (1 - l / (L + 1)) * (G + G.T)
    V = Q @ S @ Q; return b, np.sqrt(np.diag(V)), V, e

zlb = ((kq >= 2009 * 4) & (kq <= 2015 * 4 + 3)) | ((kq >= 2020 * 4 + 1) & (kq <= 2021 * 4 + 3))
SM = [('1995Q1 on', kq >= 1995 * 4), ('1995Q1-2008Q4', (kq >= 1995 * 4) & (kq <= 2008 * 4 + 3)), ('ex lower-bound quarters', (kq >= 1995 * 4) & ~zlb)]
y = i - ib; res = {}
for const in (False, True):
    print('\n=== %s' % ('with a constant' if const else 'the law''s form (no constant)'))
    for nm, s in SM:
        ok = s & np.isfinite(y) & np.isfinite(lag(pg)) & np.isfinite(lag(yh)) & np.isfinite(lag(y))
        X = np.c_[lag(pg)[ok], lag(yh)[ok]] ; X = np.c_[X, np.ones(ok.sum())] if const else X
        b, se, V, e = nw(y[ok], X)
        print('  S %-24s n %3d | pi gap %+.4f (t %+.2f; t vs 0.5 %+.2f) | output gap %+.4f (t %+.2f; t vs 0.5 %+.2f; t vs 0.125 %+.2f) | sd %.3f'
              % (nm, ok.sum(), b[0], b[0] / se[0], (b[0] - .5) / se[0], b[1], b[1] / se[1], (b[1] - .5) / se[1], (b[1] - .125) / se[1], e.std()))
        if not const and nm == '1995Q1 on': res['S'] = (b, se)
        X = np.c_[lag(y)[ok], lag(pg)[ok], lag(yh)[ok]]; X = np.c_[X, np.ones(ok.sum())] if const else X
        b, se, V, e = nw(y[ok], X); rho = b[0]; out = []
        for j in (1, 2):
            lr = b[j] / (1 - rho); gr = np.zeros(len(b)); gr[0] = b[j] / (1 - rho) ** 2; gr[j] = 1 / (1 - rho); out += [lr, np.sqrt(gr @ V @ gr)]
        print('  D %-24s n %3d | rho %.3f (t %.1f) | long-run pi gap %+.4f (se %.4f) | long-run output gap %+.4f (se %.4f; t vs 0.5 %+.2f; t vs 0.125 %+.2f) | sd %.3f'
              % (nm, ok.sum(), rho, rho / se[0], out[0], out[1], out[2], out[3], (out[2] - .5) / out[3], (out[2] - .125) / out[3], e.std()))
b, se = res['S']
print('\nVERDICT (rule in the header; static form, no constant, 1995Q1 on):')
for j, (nm, live) in enumerate((('au_alpha_i_us (inflation gap)', 0.5), ('au_beta_i_us (output gap)', 0.5))):
    t5 = (b[j] - live) / se[j]; t0 = b[j] / se[j]
    if abs(t5) >= 1.96 and b[j] > 0: v = 'the live %.2f is REJECTED (t %+.2f): re-set to %s' % (live, t5, ('the estimate %.4f (t %.2f)' % (b[j], t0)) if abs(t0) >= 1.96 else 'a disclosed calibration')
    elif abs(t5) >= 1.96: v = 'the live %.2f is REJECTED (t %+.2f) and the estimate is not positive (%.4f): a calibration, disclosed' % (live, t5, b[j])
    else: v = 'the live %.2f is NOT rejected (estimate %.4f, t against it %+.2f): KEEP' % (live, b[j], t5)
    print('  %s: %s' % (nm, v))
print('TR US RULE T0: DONE')

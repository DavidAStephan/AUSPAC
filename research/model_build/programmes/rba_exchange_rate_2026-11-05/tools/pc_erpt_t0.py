#!/usr/bin/env python3
"""pc_erpt_t0.py -- programme RX follow-up (2026-11-05), diagnosis only: the consumption-deflator law's IMPORT WEIGHT and the consumer-stage exchange-rate
pass-through on the dd model's own history (dbase_updated.mat), against the PORTED au_pc_omega 0.2162 / au_pc_rho 0.6609 (register §4 4.8: the archived
reference's post-1993 consumer ERPT -0.0119, se 0.0348). All %/q; Newey-West(4) standard errors. Usage: pc_erpt_t0.py <dbase_updated.mat>"""
import sys, numpy as np, scipy.io as sio
m = sio.loadmat(sys.argv[1]); N = [str(x[0]) for x in m['NAMES__'].ravel()]; D = m['DATA__']
g = lambda n: D[:, N.index(n)].astype(float)
q = ['%dQ%d' % (1993 + i // 4, i % 4 + 1) for i in range(D.shape[0])]
L = lambda x, k=1: np.r_[np.full(k, np.nan), x[:-k]]
pic, pim, pibar, gst = g('AU_PI_C'), g('AU_PI_M'), g('AU_PIBAR'), g('AU_TAU_GST_GAP')
en, fo = g('AU_PI_AU_EN') - pibar, g('AU_PI_AU_FOOD') - pibar
pq = g('AU_PQ_NM'); pva = np.r_[np.nan, 100 * np.diff(np.log(pq))]
E = g('AU_E_L'); dE = np.r_[np.nan, np.diff(E)]
def ols(y, cols, names, lbl, mask=None):
    X = np.column_stack(cols); k = np.all(np.isfinite(np.column_stack([y, X])), axis=1)
    if mask is not None: k &= mask
    Xk, yk = X[k], y[k]; b = np.linalg.lstsq(Xk, yk, rcond=None)[0]; e = yk - Xk @ b
    Xe = Xk * e[:, None]; S = Xe.T @ Xe
    for l in range(1, 5): G = Xe[l:].T @ Xe[:-l]; S += (1 - l / 5) * (G + G.T)
    Vi = np.linalg.inv(Xk.T @ Xk); V = Vi @ S @ Vi; se = np.sqrt(np.diag(V)); idx = np.where(k)[0]
    print('\n%s  %s..%s N %d  R2 %.3f' % (lbl, q[idx[0]], q[idx[-1]], k.sum(), 1 - e @ e / np.sum((yk - yk.mean()) ** 2)))
    for nm, bb, ss in zip(names, b, se): print('   %-30s %+8.4f (NW se %.4f, t %+6.2f)' % (nm, bb, ss, bb / ss))
    return b, V
one = np.ones(len(pic)); exc = np.array([not (q[i].startswith('2020') or q[i].startswith('2021')) for i in range(len(q))])
gstq = np.array([q[i] in ('2000Q3',) for i in range(len(q))]).astype(float)
for mask, tag in [(None, 'full sample'), (exc, 'ex-2020-21')]:
    # (1) the model's form, rho free, import and VA inflation as separate regressors (+ the law's energy/food legs, GST, a 2000Q3 dummy)
    b, V = ols(pic, [L(pic), pva, pim, L(pim), en, fo, gst, gstq, one], ['rho (PI_C(-1); port 0.661)', 'VA inflation', 'import inflation', 'import inflation (-1)', 'energy dev', 'food dev', 'GST gap', '2000Q3', 'const'],
               '(1) consumption-deflator law, ' + tag, mask)
    s = b[2] + b[3]; tot = b[1] + s; w = s / tot
    gr = np.zeros(len(b)); gr[1] = -s / tot ** 2; gr[2] = gr[3] = b[1] / tot ** 2; sw = np.sqrt(gr @ V @ gr)
    print('   => implied import weight omega = %.4f (delta se %.4f); t vs the ported 0.2162: %+.2f; LR import pass-through %.4f (model 0.2162 x LR)' % (w, sw, (w - 0.2162) / sw, s / (1 - b[0])))
    # (2) reduced form: consumer-stage ERPT on the nominal exchange rate (E_L + = depreciation), 0..4 lags, VA inflation held
    cols = [L(pic), pva] + [L(dE, k) if k else dE for k in range(5)] + [en, fo, gst, gstq, one]
    b, V = ols(pic, cols, ['rho', 'VA inflation'] + ['dE_L(-%d)' % k for k in range(5)] + ['energy dev', 'food dev', 'GST gap', '2000Q3', 'const'], '(2) reduced-form consumer ERPT, ' + tag, mask)
    s = b[2:7].sum(); gr = np.zeros(len(b)); gr[2:7] = 1 / (1 - b[0]); gr[0] = s / (1 - b[0]) ** 2; se = np.sqrt(gr @ V @ gr)
    print('   => LR consumer ERPT on E_L = %.4f (delta se %.4f) per unit [RBA ~0.1 over 3 years; the model: CPI level -1.9 %% by Q5, -2.6 %% by Q9 per 10 %%]' % (s / (1 - b[0]), se))

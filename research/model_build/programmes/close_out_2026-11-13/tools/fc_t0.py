#!/usr/bin/env python3
"""fc_t0.py -- Tier 0 estimates for the FC rows (programme CO follow-up, 2026-11-14): the cyclical loadings of the GST and company-tax
rate gaps, and the pass-through of the stabiliser to household transfers, on the history the model uses (fc_export_history.m's csv).
OLS with Newey-West (4 lags) t-statistics. Reads argv[1]; prints; writes nothing."""
import csv, sys, numpy as np
R = list(csv.DictReader(open(sys.argv[1]))); D = {k: np.array([float(r[k]) if r[k] not in ('', 'NaN') else np.nan for r in R]) for k in R[0] if k != 'date'}
dates = [r['date'] for r in R]
def ols(y, X, names, lab, L=4):
    ok = np.isfinite(y) & np.all(np.isfinite(X), axis=1); y, X = y[ok], X[ok]; n, k = X.shape
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b; XXi = np.linalg.inv(X.T @ X); Sm = (X*e[:, None]).T @ (X*e[:, None])
    for l in range(1, L+1):
        G = (X[l:]*e[l:, None]).T @ (X[:-l]*e[:-l, None]); Sm += (1 - l/(L+1))*(G + G.T)
    V = XXi @ Sm @ XXi; se = np.sqrt(np.diag(V)); r2 = 1 - e @ e/((y - y.mean()) @ (y - y.mean()))
    print('%-58s n %3d R2 %.3f | ' % (lab, n, r2) + '  '.join('%s %+.4f (t %+.2f)' % (nm, bb, bb/s) for nm, bb, s in zip(names, b, se)))
    return b, se
lag = lambda x: np.concatenate([[np.nan], x[:-1]])
one = np.ones(len(dates)); y1 = lag(D['AU_Y_GAP']); i00 = dates.index('2000Q4'); iend = dates.index('2026Q1') + 1
def win(v, a, b): w = np.full(len(v), np.nan); w[a:b] = v[a:b]; return w
print('--- the tax-rate gap laws: gap_t = c + rho*gap_{t-1} + a*Y_GAP_{t-1}   (the model: a = 0.05 for all three; rho GST 0.9, CIT 0.94, PAYG 0.776)')
for nm in ('AU_TAU_GST_GAP', 'AU_TAU_CIT_GAP', 'AU_TAU_PAYG_GAP'):
    g = D[nm]
    for lab, a, b in (('full sample to 2026Q1', 1, iend), ('2000Q4 to 2026Q1', i00, iend), ('2000Q4 to 2019Q4', i00, dates.index('2019Q4') + 1)):
        bb, se = ols(win(g, a, b), np.column_stack([one, lag(g), y1]), ['c', 'rho', 'a_y'], '%s, %s' % (nm[3:], lab))
        print('     long-run loading a/(1-rho) = %+.3f; t of a_y against the model 0.05: %+.2f' % (bb[2]/(1 - bb[1]), (bb[2] - 0.05)/se[2]))
print('--- the transfers law: TR_t = rho*TR_{t-1} + b*(TAU_G - TAU_G_RES)_{t-1}/0.065 + a_u*U_GAP_{t-1}/100   (the model: rho 0.5, b = (1-rho)*0.4 = 0.2, a_u 0.3)')
tr = D['AU_TR_H_REAL_GAP']; z = lag((D['AU_TAU_G_GAP'] - D['AU_TAU_G_RES'])/0.065); u = lag(D['AU_U_GAP'])/100
for lab, a, b in (('full sample to 2026Q1', 1, iend), ('2000Q4 to 2019Q4', i00, dates.index('2019Q4') + 1)):
    bb, se = ols(win(tr, a, b), np.column_stack([one, lag(tr), z, u]), ['c', 'rho', 'b', 'a_u'], 'TR_H_REAL_GAP, %s' % lab)
    print('     implied pass-through alpha = b/(1-rho) = %+.3f' % (bb[2]/(1 - bb[1])))
    bb, se = ols(win(tr, a, b), np.column_stack([one, (D['AU_TAU_G_GAP'] - D['AU_TAU_G_RES'])/0.065, D['AU_Y_GAP']]), ['c', 'alpha', 'y'], '  static: TR_t on (TAU_G - RES)_t/0.065 and Y_GAP_t, %s' % lab)
ok = np.isfinite(tr) & np.isfinite(D['AU_TAU_G_GAP']); print('corr(TR, TAU_G/0.065) = %.3f; sd TR %.4f, sd TAU_G/0.065 %.4f' % (np.corrcoef(tr[ok], D['AU_TAU_G_GAP'][ok])[0, 1], tr[ok].std(), (D['AU_TAU_G_GAP'][ok]/0.065).std()))

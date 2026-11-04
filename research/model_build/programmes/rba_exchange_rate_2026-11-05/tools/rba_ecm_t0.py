"""Scratch Tier 0 for programme RX: the RBA error-correction model on the option-(i) gap, AU_S_BAR imposed (theta 0.214, the ruling), with the
model's ported fixed legs subtracted from the left-hand side exactly as dyn_ols would see them. PERCENT, S positive = depreciation."""
import sys, numpy as np, scipy.io as sio
m = sio.loadmat(sys.argv[1]); names = [str(x[0]) for x in m['NAMES__'].ravel()]; D = m['DATA__']
g = lambda n: D[:, names.index(n)].astype(float) if n in names else None
q = ['%dQ%d' % (1993 + i // 4, i % 4 + 1) for i in range(D.shape[0])]
uip, pi_s = 0.0185, 0.2
sq, sb, pv, pg, pug = g('AU_S_GAP'), g('AU_S_BAR'), g('AU_PV_I_UIP'), g('AU_PI_GAP'), g('AU_PI_US_GAP')
for nm, v in [('AU_PV_I_UIP', pv), ('AU_PI_GAP', pg), ('AU_PI_US_GAP', pug)]: print(nm, 'present' if v is not None else 'MISSING', '' if v is None else 'finite %d' % np.isfinite(v).sum())
gap = sq - sb                      # option (i): the gap net of the equilibrium
tot = sq                           # the whole real rate (= gap + bar)
fixed = -uip * 100 * pv + pi_s * pg - pi_s * pug   # the ported/calibrated legs; the commodity-gap and NFA legs are zero on history
def fit(lbl, y, cols, cn, k):
    X = np.column_stack([np.ones(len(k))] + [c[k] for c in cols]); yy = y[k]
    b, *_ = np.linalg.lstsq(X, yy, rcond=None); e = yy - X @ b; s2 = e @ e / (len(yy) - X.shape[1]); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / np.sum((yy - yy.mean()) ** 2)
    print('\n%s  %s..%s N %d  R2 %.3f  resid sd %.3f  resid AR1 %.3f' % (lbl, q[k[0]], q[k[-1]], len(k), r2, e.std(), np.corrcoef(e[1:], e[:-1])[0, 1]))
    for n, bb, ss in zip(['const'] + cn, b, se): print('   %-34s %+8.4f  (se %.4f, t %+6.2f)' % (n, bb, ss, bb / ss))
    return b
L = lambda x, j=1: np.r_[np.full(j, np.nan), x[:-j]]
d = lambda x: x - L(x)
# (A) the gap form the model would carry: gap_t - fixed_t = rho*gap_{t-1} + mom*d(tot)_{t-1} + imp*d(bar)_t + e
y = gap - fixed
cols = [L(gap), L(d(tot)), d(sb)]; k = np.where(np.all(np.isfinite(np.column_stack([y] + cols)), axis=1))[0]
bA = fit('(A) gap law, fixed legs off the LHS', y, cols, ['rho = 1+gamma (gap t-1)', 'mom (d total real, t-1)', 'imp = alpha2-1 (d S_BAR, t)'], k)
print('   => RBA form: speed gamma %+.3f /q (half-life %.1f q), impact of an equilibrium move on the total rate alpha2 = %.3f' % (bA[1] - 1, np.log(.5) / np.log(bA[1]), 1 + bA[3]))
# (B) the same without the momentum term
cols = [L(gap), d(sb)]; k = np.where(np.all(np.isfinite(np.column_stack([y] + cols)), axis=1))[0]
bB = fit('(B) no momentum', y, cols, ['rho', 'imp'], k)
# (C) the record law's object for comparison: whole real rate on its own lag (what au_s_rho 0.775 is ported against; native 0.98)
yc = tot - fixed; cols = [L(tot)]; k = np.where(np.all(np.isfinite(np.column_stack([yc] + cols)), axis=1))[0]
fit('(C) RECORD object: whole real rate, AR(1)', yc, cols, ['rho (record ports 0.775)'], k)
# (D) pre-COVID, form A
k = np.array([i for i in np.where(np.all(np.isfinite(np.column_stack([y, L(gap), L(d(tot)), d(sb)])), axis=1))[0] if i < (2020 - 1993) * 4])
fit('(D) form A, pre-2020', y, [L(gap), L(d(tot)), d(sb)], ['rho', 'mom', 'imp'], k)
# (E) rho IMPOSED at the ruled 0.775 (R273): estimate only the short-run terms, no constant (the law has none)
def fitnc(lbl, y, cols, cn, k):
    X = np.column_stack([c[k] for c in cols]); yy = y[k]; b, *_ = np.linalg.lstsq(X, yy, rcond=None); e = yy - X @ b
    s2 = e @ e / (len(yy) - X.shape[1]); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    # Newey-West (4 lags) t as the robust read, since the imposed rho leaves an autocorrelated residual
    Xe = X * e[:, None]; S = Xe.T @ Xe
    for l in range(1, 5): w = 1 - l / 5; G = Xe[l:].T @ Xe[:-l]; S += w * (G + G.T)
    XXi = np.linalg.inv(X.T @ X); senw = np.sqrt(np.diag(XXi @ S @ XXi))
    print('\n%s  %s..%s N %d  resid sd %.3f  resid AR1 %.3f' % (lbl, q[k[0]], q[k[-1]], len(k), e.std(), np.corrcoef(e[1:], e[:-1])[0, 1]))
    for n, bb, ss, sn in zip(cn, b, se, senw): print('   %-34s %+8.4f  (se %.4f t %+6.2f | NW4 se %.4f t %+6.2f)' % (n, bb, ss, bb / ss, sn, bb / sn))
    return b
yE = gap - fixed - 0.775 * L(gap)
for cols, cn in [([L(d(tot)), d(sb)], ['mom', 'imp']), ([d(sb)], ['imp']), ([L(d(tot))], ['mom'])]:
    k = np.where(np.all(np.isfinite(np.column_stack([yE] + cols)), axis=1))[0]
    fitnc('(E) rho = 0.775 imposed', yE, cols, cn, k)

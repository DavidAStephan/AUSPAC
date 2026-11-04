"""Scratch: option (i) on history -- is the real TWI minus AU_S_BAR stationary, and what BEER does our own data give?"""
import sys, numpy as np, scipy.io as sio
m = sio.loadmat(sys.argv[1]); names = [str(x[0]) for x in m['NAMES__'].ravel()]; D = m['DATA__']
g = lambda n: D[:, names.index(n)].astype(float)
y0 = 1993
q = ['%dQ%d' % (y0 + (i // 4), i % 4 + 1) for i in range(D.shape[0])]

def adf(x, lags=1):
    x = np.asarray(x); dx = np.diff(x); T = len(dx)
    cols = [np.ones(T - lags), x[lags:-1]] + [dx[lags - k:T - k] for k in range(1, lags + 1)]
    X = np.column_stack(cols); yv = dx[lags:]
    b, *_ = np.linalg.lstsq(X, yv, rcond=None); e = yv - X @ b
    s2 = e @ e / (len(yv) - X.shape[1]); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    return b[1] / se[1], 1 + b[1]

def ols(yv, cols):
    X = np.column_stack([np.ones(len(yv))] + cols); b, *_ = np.linalg.lstsq(X, yv, rcond=None); e = yv - X @ b
    s2 = e @ e / (len(yv) - X.shape[1]); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    return b, se, e

def rep(lbl, x, k):
    t0, r0 = adf(x, 0); t1, r1 = adf(x, 1)
    print('%-44s %s..%s N %3d sd %6.2f  AR %.3f  ADF t (0 lag) %+.2f (1 lag) %+.2f  first/last 8q %+6.2f / %+6.2f'
          % (lbl, q[k[0]], q[k[-1]], len(x), np.std(x), r0, t0, t1, np.mean(x[:8]), np.mean(x[-8:])))

sg, sb, pc = g('AU_S_GAP'), g('AU_S_BAR'), g('AU_PCOM_L')
iau, ius, piau, pius = g('AU_I_AU'), g('AU_I_US'), g('AU_PI_AU'), g('AU_PI_US')
print('units check: AU_I_AU mean %.2f  AU_PI_AU mean %.2f  AU_I_US mean %.2f  AU_PI_US mean %.2f  PCOM_L range %.2f..%.2f'
      % (tuple(np.nanmean(v) for v in (iau, piau, ius, pius)) + (np.nanmin(pc), np.nanmax(pc))))
k = np.where(np.isfinite(sg) & np.isfinite(sb) & np.isfinite(pc))[0]
print('\n-- the model\'s own objects (percent; S positive = depreciation) --')
rep('AU_S_GAP history (= whole real TWI)', sg[k], k)
rep('AU_S_BAR history (-21.4 x real US$ pcom)', sb[k], k)
rep('OPTION (i) gap: AU_S_GAP - AU_S_BAR', sg[k] - sb[k], k)
print('\n-- a BEER on our own data: real TWI (appreciation +) on 100 x log real US$ commodity price --')
qtwi = -sg
b, se, e = ols(qtwi[k], [100 * pc[k]])
print('theta (commodity) %.3f (se %.3f)   [model: 0.214]' % (b[1], se[1])); rep('  residual (Engle-Granger 5%% crit about -3.34)', e, k)
# 4-quarter-average annualised inflation for ex-post real policy rates
ann = lambda p: 4 * np.convolve(p, np.ones(4) / 4, mode='full')[:len(p)]
rird = (4*iau - ann(piau)) - (4*ius - ann(pius))   # both quarterly %%/q -> annual pp
k2 = np.array([i for i in k if i >= 3 and np.isfinite(rird[i])])
b, se, e = ols(qtwi[k2], [100 * pc[k2], rird[k2]])
print('with real policy-rate differential: theta %.3f (se %.3f)  rird %.3f (se %.3f)' % (b[1], se[1], b[2], se[2]))
rep('  residual (Engle-Granger 5%% crit about -3.74)', e, k2)
# implied speed: AR(1) of the option-(i) gap vs the model's au_s_rho
x = sg[k] - sb[k]; X = np.column_stack([np.ones(len(x) - 1), x[:-1]]); bb, *_ = np.linalg.lstsq(X, x[1:], rcond=None)
print('\nAR(1) of the option-(i) gap %.3f  [model au_s_rho 0.775; RBA ECM speed 0.22/q -> 0.78]' % bb[1])

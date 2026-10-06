#!/usr/bin/env python3
"""mw21_rho_cg_profile.py -- ROW MW2.1 (register §1.-701, R152): is the capital-gains smoothing speed rho_cg identified in the AU
data through non-mining business investment? (The user-cost equation cannot identify it: its dependent history AU_RKB_GAP is the
demeaned real 10-year rate, prices.m:2133, with the capital-gains term imposed.)

Reduced-form profile on the pilot's own history (dd_twin/data/dbase_updated.mat):
    dlog IB_NM_t = c + a1 dlog IB_NM_{t-1} + a2 dlog IB_NM_{t-2} + e (IB_NM_TARGET - log IB_NM)_{t-1} + g dYHAT_NM_DEM_{t-1}
                   + k Q_GAP_{t-1} + r RP_K_{t-1} + beta * CG(rho)_{t-1} + u
    CG(rho)_t = rho CG(rho)_{t-1} + (1 - rho) dRP_K_t          (the record's law; rho = 0.85 reproduces AU_CG_K's history)
The host's own legs are controls; beta is free (theory sign: a capital gain lowers the user cost, so beta > 0). Profile the Gaussian
log-likelihood over rho; report beta and t(beta) at every rho, the maximising rho, the LR set {rho : 2(lmax - l(rho)) < 3.84}, and the
LR test of beta = 0 at the maximum (a sup-LR: rho is not identified under beta = 0, so the chi2(1) p-value is a LOWER bound on the
true one). Samples: full, and excluding 2020Q1-2021Q4. Prints to stdout.
LIMITS (stated): a reduced form, not the PAC host's own NLS; the host's speeds in the model are PORTED, so this asks only whether the
data see a capital-gains effect in investment and at what smoothing, not what the host would estimate.
"""
import os
import numpy as np
import scipy.io as sio

HERE = os.path.dirname(os.path.abspath(__file__))
DB = os.path.join(HERE, '..', '..', '..', '..', '..', 'dd_twin', 'data', 'dbase_updated.mat')
m = sio.loadmat(DB, squeeze_me=True)
N = list(m['NAMES__']); D = m['DATA__']
y0 = int(str(m['INIT__'])[:4]); q0 = int(str(m['INIT__'])[-1])
s = lambda k: D[:, N.index(k)].astype(float)
dates = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(D.shape[0])]
lib = np.log(s('AU_IB_NM')); dlib = np.r_[np.nan, np.diff(lib)]
rp = s('AU_RP_K'); drp = np.r_[np.nan, np.diff(rp)]
ecm = s('AU_IB_NM_TARGET') - lib
dyd = np.r_[np.nan, np.diff(s('AU_YHAT_NM_DEM'))]
qg = s('AU_Q_GAP')
lag = lambda x, k=1: np.r_[np.full(k, np.nan), x[:-k]]


def cg(rho):
    out = np.full_like(rp, np.nan); prev = 0.0
    for t in range(len(rp)):
        if np.isfinite(drp[t]):
            prev = rho * prev + (1 - rho) * drp[t]; out[t] = prev
    return out


# control: rho 0.85 reproduces the stored AU_CG_K history
stored = s('AU_CG_K'); c85 = cg(0.85); f = np.isfinite(stored) & np.isfinite(c85)
print('control: max |CG(0.85) - stored AU_CG_K| = %.2e over %d quarters' % (np.max(np.abs(c85[f] - stored[f])), f.sum()))


def fit(rho, excl):
    X = np.column_stack([np.ones_like(dlib), lag(dlib), lag(dlib, 2), lag(ecm), lag(dyd), lag(qg), lag(rp)]
                        + ([lag(cg(rho))] if rho is not None else []))
    ok = np.isfinite(dlib) & np.all(np.isfinite(X), axis=1)
    if excl:
        ok &= np.array([not (2020 <= y <= 2021) for y, q in dates])
    Y, Xo = dlib[ok], X[ok]
    b, *_ = np.linalg.lstsq(Xo, Y, rcond=None); e = Y - Xo @ b; n, k = Xo.shape
    s2 = e @ e / (n - k); se = np.sqrt(np.diag(s2 * np.linalg.inv(Xo.T @ Xo)))
    ll = -0.5 * n * (np.log(2 * np.pi * (e @ e) / n) + 1)
    return ll, b, se, n


GRID = [0.0, 0.3, 0.5, 0.6, 0.7, 0.8, 0.85, 0.9, 0.925, 0.95, 0.975, 0.99]
for excl in (False, True):
    print('\n=== sample: %s ===' % ('excluding 2020Q1-2021Q4' if excl else 'full'))
    ll0, b0, se0, n0 = fit(None, excl)
    print('no CG term: n %d, loglik %.3f' % (n0, ll0))
    rows = []
    for r in GRID:
        ll, b, se, n = fit(r, excl); rows.append((r, ll, b[-1], se[-1]))
        print('  rho %.3f: loglik %.3f  beta %+.5f (s.e. %.5f, t %+.2f)' % (r, ll, b[-1], se[-1], b[-1] / se[-1]))
    lmax = max(x[1] for x in rows); rbest = [x for x in rows if x[1] == lmax][0]
    lrset = [x[0] for x in rows if 2 * (lmax - x[1]) < 3.84]
    lr0 = 2 * (lmax - ll0)
    print('  max at rho %.3f (beta %+.5f, t %+.2f); LR set (grid) %s; sup-LR(beta=0) %.2f [chi2(1) 5%% = 3.84; a lower bound on p]'
          % (rbest[0], rbest[2], rbest[2] / rbest[3], lrset, lr0))

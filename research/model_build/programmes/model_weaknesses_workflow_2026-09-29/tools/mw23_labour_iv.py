#!/usr/bin/env python3
"""mw23_labour_iv.py -- ROW MW2.3 part B (register §1.-701). MEASUREMENT on the pilot's history (dd_twin/data/dbase_updated.mat). Prints.

(1) The market employment host's short-run leg au_n_dy on CONTEMPORANEOUS market GVA growth (R142: 0.482, t 4.56, conditional NLS).
    Reduced form, conditional on the host's fixed EC speed (au_ecm_pac_n 0.5034, moved to the left as employment.m does):
      dlog N_MKT_t - 0.5034*(N_TARGET - log N_MKT)_{t-1} = c + b1 dlog N_MKT_{t-1} + b2 DLN_N2_t + g YHAT_NM_DEM_t + dy dlog Q_NM_t + u
    OLS first (the control: does the reduced form land near the block's 0.48?), then 2SLS with dlog Q_NM_t instrumented by variables
    that move market GVA and plausibly not market employment's own shock this quarter: dlog Q_NM_{t-1..2}, dlog AU_WDR_L_{t,t-1}
    (world demand), dlog AU_G_t (government consumption), dlog AU_PCOM_L_{t,t-1} (commodity prices). First-stage F on the excluded
    instruments reported. LIMITS: the PAC expectation terms (pe_n_o, pe_n_hat) are not on the dbase and are omitted; the exclusion
    restrictions are assumptions, stated, not tested beyond an over-identification (Sargan) statistic.
(2) The participation response. The model: LFP_GAP_t = 0.85 LFP_GAP_{t-1} - 0.15 U_GAP_{t-1}/100 (supply block, carried values).
    The U_GAP history is BUILT FROM LFP_GAP (build_dbase.m:565), so participation is regressed on the EMPLOYMENT gap N_LEVEL (log N minus
    its trend), which does not contain LFP by construction:
      LFP_GAP_t = c + r LFP_GAP_{t-1} + k0 N_LEVEL_t + k1 N_LEVEL_{t-1} + e     (OLS, and 2SLS with N_LEVEL_t instrumented as in (1))
    k0 > 0 is a contemporaneous discouraged-worker response, which the model's law (lag only) cannot carry.
Samples: full and excluding 2020Q1-2021Q4.
"""
import os
import numpy as np
import scipy.io as sio

HERE = os.path.dirname(os.path.abspath(__file__))
m = sio.loadmat(os.path.join(HERE, '..', '..', '..', '..', '..', 'dd_twin', 'data', 'dbase_updated.mat'), squeeze_me=True)
N = list(m['NAMES__']); D = m['DATA__']
y0 = int(str(m['INIT__'])[:4]); q0 = int(str(m['INIT__'])[-1])
dates = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(D.shape[0])]
s = lambda k: D[:, N.index(k)].astype(float)
lag = lambda x, k=1: np.r_[np.full(k, np.nan), x[:-k]]
dl = lambda x: np.r_[np.nan, np.diff(np.log(x))]
covid = np.array([2020 <= y <= 2021 for y, q in dates])


def ols(Y, X):
    b, *_ = np.linalg.lstsq(X, Y, rcond=None); e = Y - X @ b; n, k = X.shape
    V = (e @ e / (n - k)) * np.linalg.inv(X.T @ X); return b, np.sqrt(np.diag(V)), e


def tsls(Y, X, Z, endo_col):
    """2SLS: X has the endogenous column endo_col; Z = exogenous X columns + excluded instruments."""
    Pz = Z @ np.linalg.pinv(Z)
    Xh = Pz @ X
    b = np.linalg.lstsq(Xh, Y, rcond=None)[0]; e = Y - X @ b; n, k = X.shape
    V = (e @ e / (n - k)) * np.linalg.inv(Xh.T @ Xh)
    # first stage F on the excluded instruments
    xe = X[:, endo_col]; exo = np.delete(X, endo_col, axis=1)
    b1, _, e1 = ols(xe, Z); br, _, er = ols(xe, exo)
    q = Z.shape[1] - exo.shape[1]; F = ((er @ er - e1 @ e1) / q) / (e1 @ e1 / (n - Z.shape[1]))
    # Sargan over-identification (n R^2 of IV residuals on Z), df = q - 1
    bz, _, ez = ols(e, Z); R2 = 1 - (ez @ ez) / ((e - e.mean()) @ (e - e.mean())); sargan = n * R2
    return b, np.sqrt(np.diag(V)), F, q, sargan


ecm = 0.5034
nm = s('AU_N_MKT'); ytar = s('AU_N_TARGET'); qnm = s('AU_Q_NM')
Y1 = dl(nm) - ecm * (lag(ytar) - lag(np.log(nm)))
dq = dl(qnm)
X1 = np.column_stack([np.ones_like(Y1), lag(dl(nm)), s('AU_DLN_N2'), s('AU_YHAT_NM_DEM'), dq])
Z1x = np.column_stack([lag(dq), lag(dq, 2), dl(s('AU_WDR_L') if np.nanmin(s('AU_WDR_L')) > 0 else np.exp(s('AU_WDR_L'))),
                       lag(dl(s('AU_WDR_L') if np.nanmin(s('AU_WDR_L')) > 0 else np.exp(s('AU_WDR_L')))),
                       dl(s('AU_G')), np.r_[np.nan, np.diff(s('AU_PCOM_L'))], lag(np.r_[np.nan, np.diff(s('AU_PCOM_L'))])])
print('(1) au_n_dy -- market employment on contemporaneous market GVA growth (block estimate R142: 0.482, t 4.56)')
for excl in (False, True):
    ok = np.isfinite(Y1) & np.all(np.isfinite(X1), axis=1) & np.all(np.isfinite(Z1x), axis=1)
    if excl: ok &= ~covid
    Y, X, Z = Y1[ok], X1[ok], np.column_stack([X1[ok][:, :4], Z1x[ok]])
    b, se, _ = ols(Y, X)
    bi, sei, F, q, sar = tsls(Y, X, Z, 4)
    tag = 'excl. 2020-21' if excl else 'full'
    print('  %-13s n %3d | OLS dy %+.3f (t %+.2f) | 2SLS dy %+.3f (t %+.2f) | first-stage F %.1f on %d instruments | Sargan %.2f (chi2 df %d)'
          % (tag, len(Y), b[4], b[4] / se[4], bi[4], bi[4] / sei[4], F, q, sar, q - 1))

print('\n(2) participation response to the employment gap (model: lag only, -0.15 on U_GAP/100, rho 0.85)')
lfp = s('AU_LFP_GAP'); nl = s('AU_N_LEVEL')
X2 = np.column_stack([np.ones_like(lfp), lag(lfp), nl, lag(nl)])
Z2x = np.column_stack([lag(nl, 2), lag(dq), dl(s('AU_WDR_L') if np.nanmin(s('AU_WDR_L')) > 0 else np.exp(s('AU_WDR_L'))), dl(s('AU_G'))])
for excl in (False, True):
    ok = np.isfinite(lfp) & np.all(np.isfinite(X2), axis=1) & np.all(np.isfinite(Z2x), axis=1)
    if excl: ok &= ~covid
    Y, X = lfp[ok], X2[ok]
    b, se, _ = ols(Y, X)
    Z = np.column_stack([X[:, [0, 1, 3]], Z2x[ok]])
    bi, sei, F, q, sar = tsls(Y, X, Z, 2)
    tag = 'excl. 2020-21' if excl else 'full'
    print('  %-13s n %3d | OLS rho %.3f k0 %+.3f (t %+.2f) k1 %+.3f (t %+.2f) | 2SLS k0 %+.3f (t %+.2f) k1 %+.3f, first-stage F %.1f, Sargan %.2f (df %d)'
          % (tag, len(Y), b[1], b[2], b[2] / se[2], b[3], b[3] / se[3], bi[2], bi[2] / sei[2], bi[3], F, sar, q - 1))
print('  reading: in the model, participation moves only a quarter AFTER unemployment. A significant k0 > 0 is a same-quarter')
print('  discouraged-worker response. Mapping: u ~ -(N_LEVEL - phi LFP_GAP), so a same-quarter k0 lowers the impact u response by')
print('  phi*k0 per unit of the employment gap (phi = 0.5).')

#!/usr/bin/env python3
"""sp_m7_p1.py -- ROW SP.M7 (PREREG_SP_M7.md) P1 and control C0, independent of financial.m.
Usage: sp_m7_p1.py <dbase_updated.mat> <consumption_joint.mod> <repo> [--c0]
  the joint model's AU_I_US, AU_PI_US_GAP, AU_PI_US, AU_USTP_GAP, AU_TP_GAP equations (compiled values) + residuals (absent = 0) hold to 1e-12;
  without --c0 also: AU_I_US = ff/4, AU_PI_US = us_pi, AU_USTP_GAP = acm_tp10/4 demeaned over the window, to 1e-10 over >= 120 q; REPORTED residuals."""
import sys, re, numpy as np, pandas as pd, scipy.io as sio
mat, modf, repo = sys.argv[1:4]; C0 = '--c0' in sys.argv
mod = open(modf, encoding='utf-8').read()
P = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(au_[A-Za-z0-9_]+)\s*=\s*([-+0-9.eE]+)\s*;', mod, re.M)}; p = lambda k: P[k]
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q')
g = lambda v: D[:, n.index(v)].astype(float)
r = lambda v: g(v) if v in n else np.zeros(len(dates))
L = lambda x: np.r_[np.nan, x[:-1]]
ius, pig, pius, ustp, tp = g('AU_I_US'), g('AU_PI_US_GAP'), g('AU_PI_US'), g('AU_USTP_GAP'), g('AU_TP_GAP')
eqs = [('AU_I_US', ius - (g('AU_IBAR_US') + L(pig) * p('au_alpha_i_us') + L(g('AU_YHAT_US')) / 100 * p('au_beta_i_us') + r('res_AU_I_US'))),
       ('AU_PI_US_GAP', pig - (L(pig) * p('au_lambda_pi_us') + p('au_kappa_pi_us') * L(g('AU_YHAT_US')) / 100 + r('res_AU_PI_US_GAP'))),
       ('AU_PI_US', pius - (pig + g('AU_PIBAR_US'))),
       ('AU_USTP_GAP', ustp - (p('au_rho_ustp') * L(ustp) + r('res_AU_USTP_GAP'))),
       ('AU_TP_GAP', tp - (p('au_rho_tp') * L(tp) + p('au_beta1_tp') * L(g('AU_Y_GAP')) + ustp * p('au_beta2_tp') + r('res_AU_TP')))]
ok = True; tag = 'C0' if C0 else 'P1'
for k, e in eqs:
    m = np.isfinite(e); i = np.where(m)[0]; mx = np.max(np.abs(e[m]))
    print('%s %-13s eq + residual: max|err| %.2e over %d q (%s..%s)' % (tag, k, mx, m.sum(), dates[i[0]], dates[i[-1]])); ok &= mx < 1e-12 and m.sum() >= 120
if not C0:
    U = pd.read_csv(repo + '/data/us_rates_q.csv'); U.index = pd.PeriodIndex(U['date'], freq='Q')
    T = pd.read_csv(repo + '/data/manual_data_quarterly.csv'); T.index = pd.to_datetime(T['date']).dt.to_period('Q')
    tpd = (U['acm_tp10'] / 4).reindex(dates).values; tpd = tpd - np.nanmean(tpd)
    for k, mdl, dat in [('AU_I_US', ius, U['ff'].reindex(dates).values / 4), ('AU_PI_US', pius, T['us_pi'].reindex(dates).values), ('AU_USTP_GAP', ustp, tpd)]:
        e = np.abs(mdl - dat); mm = np.isfinite(e)
        print('P1 %-13s = data: max |diff| %.2e over %d q' % (k, np.max(e[mm]), mm.sum())); ok &= np.max(e[mm]) < 1e-10 and mm.sum() >= 120
    mt = np.isfinite(tp); print('P1 AU_TP_GAP held at 0 on history (R303): max |tp| %.2e over %d q' % (np.abs(tp[mt]).max(), mt.sum())); ok &= np.abs(tp[mt]).max() < 1e-12
    for v in ['res_AU_I_US', 'res_AU_PI_US_GAP', 'res_AU_USTP_GAP', 'res_AU_TP']:
        x = g(v); m = np.isfinite(x) & (x != 0); print('REPORTED %-17s mean %+.4f sd %.4f (n %d)' % (v, x[m].mean(), x[m].std(), m.sum()))
    print('REPORTED AU_TP_GAP sd %.4f, launch %+.4f; launch %s I_US %.4f PI_US_GAP %+.4f USTP %+.4f' % (np.nanstd(tp), tp[-1], dates[-1], ius[-1], pig[-1], ustp[-1]))
print(tag + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)

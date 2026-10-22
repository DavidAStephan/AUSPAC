#!/usr/bin/env python3
"""sp_m1d_p1.py -- ROW SP.M1d (PREREG_SP_M1d.md) P1 and control C0, independent of fiscal.m.
Usage: sp_m1d_p1.py <dbase_updated.mat> <consumption_joint.mod> <repo> [--c0]
  the joint model's AU_I_DEP_GAP and AU_DEP_INC_GAP equations (compiled values) + residuals must hold to 1e-12; without --c0 also the histories = data
  (td3m/4 - i_ss; dep_inc_gap) to 1e-10 over >= 120 q, and REPORTED residual means/sds and launch values."""
import sys, re, numpy as np, pandas as pd, scipy.io as sio
mat, modf, repo = sys.argv[1:4]; C0 = '--c0' in sys.argv
mod = open(modf, encoding='utf-8').read()
P = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(au_[A-Za-z0-9_]+)\s*=\s*([-+0-9.eE]+)\s*;', mod, re.M)}; p = lambda k: P[k]
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q'); g = lambda v: D[:, n.index(v)].astype(float)
L = lambda x: np.r_[np.nan, x[:-1]]
pe = g('AU_PITAR_EFF') if 'AU_PITAR_EFF' in n else np.zeros(len(dates)); pe[~np.isfinite(pe)] = 0
idep, depi = g('AU_I_DEP_GAP'), g('AU_DEP_INC_GAP')
e1 = idep - (p('au_rho_idep') * L(idep) + (1 - p('au_rho_idep')) * (p('au_omega_dep') * (g('AU_I_AU') - p('au_i_ss') - pe) + g('AU_I10Y_GAP') * (1 - p('au_omega_dep'))) + g('res_AU_I_DEP'))
e2 = depi - (p('au_rho_dep_inc') * L(depi) + idep * (1 - p('au_rho_dep_inc')) * p('au_dep2y_ss') + g('res_AU_DEP_INC'))
ok = True; tag = 'C0' if C0 else 'P1'
for k, e in [('AU_I_DEP_GAP', e1), ('AU_DEP_INC_GAP', e2)]:
    m = np.isfinite(e); i = np.where(m)[0]; mx = np.max(np.abs(e[m]))
    print('%s %-15s eq + residual: max|err| %.2e over %d q (%s..%s)' % (tag, k, mx, m.sum(), dates[i[0]], dates[i[-1]])); ok &= mx < 1e-12 and m.sum() >= 120
if not C0:
    dq = pd.read_csv(repo + '/data/deposits_q.csv'); dq.index = pd.PeriodIndex(dq['date'], freq='Q')
    for k, mdl, dat in [('AU_I_DEP_GAP', idep, dq['td3m'].reindex(dates).values / 4 - p('au_i_ss')), ('AU_DEP_INC_GAP', depi, dq['dep_inc_gap'].reindex(dates).values)]:
        e = np.abs(mdl - dat); mm = np.isfinite(e)
        print('P1 %-15s = data: max |diff| %.2e over %d q' % (k, np.max(e[mm]), mm.sum())); ok &= np.max(e[mm]) < 1e-10 and mm.sum() >= 120
    for v in ['res_AU_I_DEP', 'res_AU_DEP_INC']:
        x = g(v); m = np.isfinite(x) & (x != 0); print('REPORTED %-15s mean %+.4f sd %.4f (n %d)' % (v, x[m].mean(), x[m].std(), m.sum()))
    print('REPORTED launch %s: I_DEP_GAP %+.4f  DEP_INC_GAP %+.4f' % (dates[-1], idep[-1], depi[-1]))
print(tag + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)

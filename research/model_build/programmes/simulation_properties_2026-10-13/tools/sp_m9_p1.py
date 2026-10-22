#!/usr/bin/env python3
"""sp_m9_p1.py -- ROW SP.M9 (PREREG_SP_M9.md) P1 and control C0, independent of build_dbase.m / supply.m.
Usage: sp_m9_p1.py <dbase_updated.mat> <consumption_joint.mod> [--c0]
  the joint model's AU_U_GAP identity + res_AU_U_GAP (absent = 0) and AU_U = AU_UBAR_EFF + AU_U_GAP hold to 1e-10;
  without --c0 also: AU_U = AU_U_OBS (the ABS rate) to 1e-12 over >= 120 q; REPORTED the residual and the launch values."""
import sys, re, numpy as np, pandas as pd, scipy.io as sio
mat, modf = sys.argv[1:3]; C0 = '--c0' in sys.argv
mod = open(modf, encoding='utf-8').read()
P = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(au_[A-Za-z0-9_]+)\s*=\s*([-+0-9.eE]+)\s*;', mod, re.M)}
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q'); g = lambda v: D[:, n.index(v)].astype(float)
r = lambda v: g(v) if v in n else np.zeros(len(dates))
ub = g('AU_UBAR_EFF') if 'AU_UBAR_EFF' in n else g('AU_UBAR')
ug, u = g('AU_U_GAP'), g('AU_U')
e1 = ug - (100 * (1 - ub / 100) * (1 - np.exp(g('AU_N_LEVEL') - P['au_phi_lfp'] * g('AU_LFP_GAP'))) + r('res_AU_U_GAP'))
e2 = u - (ub + ug)
ok = True; tag = 'C0' if C0 else 'P1'
for k, e in [('AU_U_GAP identity', e1), ('AU_U', e2)]:
    m = np.isfinite(e); i = np.where(m)[0]
    print('%s %-18s + residual: max|err| %.2e over %d q (%s..%s)' % (tag, k, np.abs(e[m]).max(), m.sum(), dates[i[0]], dates[i[-1]])); ok &= np.abs(e[m]).max() < 1e-10 and m.sum() >= 120
if not C0:
    e = np.abs(u - g('AU_U_OBS')); m = np.isfinite(e)
    print('P1 AU_U = AU_U_OBS (the ABS rate): max |diff| %.2e over %d q' % (e[m].max(), m.sum())); ok &= e[m].max() < 1e-12 and m.sum() >= 120
    x = g('res_AU_U_GAP'); mm = np.isfinite(x) & (x != 0)
    print('REPORTED res_AU_U_GAP mean %+.4f sd %.4f max|.| %.4f pp (n %d); launch %s AU_U %.4f AU_U_GAP %+.4f' % (x[mm].mean(), x[mm].std(), np.abs(x[mm]).max(), mm.sum(), dates[-1], u[-1], ug[-1]))
print(tag + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)

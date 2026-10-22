#!/usr/bin/env python3
"""sp_m2_p1.py -- ROW SP.M2 (PREREG_SP_M2.md) P1 and control C0, independent of the blocks.
Usage: sp_m2_p1.py <dbase_updated.mat> <consumption_joint.mod> <repo> [--c0]
  the joint model's AU_TAU_GST_GAP, AU_TAU_CIT_GAP, AU_TAU_PROP_GAP, AU_TAU_STAMP_GAP laws (compiled values) + residuals (absent = 0) hold to 1e-12;
  without --c0 also: each history = its data construction (data/tax_rates_q.csv; prop /4; prop and stamp carried flat) to 1e-10 over >= 120 q; REPORTED."""
import sys, re, numpy as np, pandas as pd, scipy.io as sio
mat, modf, repo = sys.argv[1:4]; C0 = '--c0' in sys.argv
mod = open(modf, encoding='utf-8').read()
P = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(au_[A-Za-z0-9_]+)\s*=\s*([-+0-9.eE]+)\s*;', mod, re.M)}; p = lambda k: P[k]
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q')
g = lambda v: D[:, n.index(v)].astype(float); r = lambda v: g(v) if v in n else np.zeros(len(dates)); L = lambda x: np.r_[np.nan, x[:-1]]
gst, cit, prop, stamp, y = g('AU_TAU_GST_GAP'), g('AU_TAU_CIT_GAP'), g('AU_TAU_PROP_GAP'), g('AU_TAU_STAMP_GAP'), g('AU_Y_GAP')
eqs = [('AU_TAU_GST_GAP', gst - (r('res_pq_taugst') + p('au_tau_gst_rho') * L(gst) + p('au_tau_gst_y') * L(y))),
       ('AU_TAU_CIT_GAP', cit - (p('au_rho_tau_CIT') * L(cit) + p('au_cit_ygap') * L(y) + r('res_fisc_taucit'))),
       ('AU_TAU_PROP_GAP', prop - (p('au_rho_tau_prop') * L(prop) + r('res_AU_TAU_PROP_GAP'))),
       ('AU_TAU_STAMP_GAP', stamp - (p('au_rho_tau_stamp') * L(stamp) + r('res_AU_TAU_STAMP_GAP')))]
ok = True; tag = 'C0' if C0 else 'P1'
for k, e in eqs:
    m = np.isfinite(e); i = np.where(m)[0]; mx = np.max(np.abs(e[m]))
    print('%s %-16s eq + residual: max|err| %.2e over %d q (%s..%s)' % (tag, k, mx, m.sum(), dates[i[0]], dates[i[-1]])); ok &= mx < 1e-12 and m.sum() >= 120
if not C0:
    T = pd.read_csv(repo + '/data/tax_rates_q.csv'); T.index = pd.PeriodIndex(T['date'], freq='Q'); T = T.reindex(dates)
    flat = lambda x: pd.Series(x).ffill().values
    for k, mdl, dat in [('AU_TAU_GST_GAP', gst, T['gst_gap'].values), ('AU_TAU_CIT_GAP', cit, T['cit_gap'].values),
                        ('AU_TAU_PROP_GAP', prop, flat(T['prop_gap'].values / 4)), ('AU_TAU_STAMP_GAP', stamp, flat(T['stamp_gap'].values))]:
        e = np.abs(mdl - dat); mm = np.isfinite(e)
        print('P1 %-16s = data: max |diff| %.2e over %d q' % (k, np.max(e[mm]), mm.sum())); ok &= np.max(e[mm]) < 1e-10 and mm.sum() >= 120
    for v in ['res_pq_taugst', 'res_fisc_taucit', 'res_AU_TAU_PROP_GAP', 'res_AU_TAU_STAMP_GAP']:
        x = g(v); m = np.isfinite(x) & (x != 0); print('REPORTED %-21s mean %+.6f sd %.6f (n %d)' % (v, x[m].mean(), x[m].std(), m.sum()))
    print('REPORTED launch %s: GST %+.5f CIT %+.5f PROP %+.6f STAMP %+.6f' % (dates[-1], gst[-1], cit[-1], prop[-1], stamp[-1]))
print(tag + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)

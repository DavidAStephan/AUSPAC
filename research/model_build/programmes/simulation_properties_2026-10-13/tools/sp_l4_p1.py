#!/usr/bin/env python3
"""sp_l4_p1.py -- ROW SP.L4 (PREREG_SP_L4.md) P1 and control C0, independent of financial.m.
Usage: sp_l4_p1.py <dbase_updated.mat> <consumption_joint.mod> <repo> [--c0]
  C0 (the record, R36): AU_NFA_GDP = AU_NFA_BAR and AU_TB_GAP = AU_INC_OUT_GAP = 0 on history.
  P1: the four histories = data/bop_nfa_q.csv's nfa_lev / nfa_bar / tb_gap / io_gap on AU_NFA_BAR's window (carried flat beyond the data) to 1e-10 over >= 120 q;
      AU_CA_GAP = TB - INC_OUT (1e-12); AU_NFA_BAR's law + res_AU_NFA_BAR holds (1e-10); REPORTED the cyclical gap, launch values."""
import sys, re, numpy as np, pandas as pd, scipy.io as sio
mat, modf, repo = sys.argv[1:4]; C0 = '--c0' in sys.argv
mod = open(modf, encoding='utf-8').read(); P = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(au_[A-Za-z0-9_]+)\s*=\s*([-+0-9.eE]+)\s*;', mod, re.M)}; p = lambda k: P[k]
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q'); g = lambda v: D[:, n.index(v)].astype(float); L = lambda x: np.r_[np.nan, x[:-1]]
nfa, bar, tb, io, ca = g('AU_NFA_GDP'), g('AU_NFA_BAR'), g('AU_TB_GAP'), g('AU_INC_OUT_GAP'), g('AU_CA_GAP'); fin = np.isfinite(bar)
ok = True
if C0:
    e = max(np.nanmax(np.abs(nfa - bar)), np.nanmax(np.abs(tb)), np.nanmax(np.abs(io)))
    print('C0 R36 on the record: max |NFA - BAR|, |TB|, |INC_OUT| = %.2e over %d q' % (e, fin.sum())); ok = e == 0 and fin.sum() >= 120
else:
    B = pd.read_csv(repo + '/data/bop_nfa_q.csv'); B.index = pd.PeriodIndex(B['date'], freq='Q'); B = B.reindex(dates)
    def flat(col):
        x = B[col].values.astype(float).copy(); f2 = np.where(np.isfinite(x) & fin)[0][-1]; x[f2 + 1:] = x[f2]; x[~fin] = np.nan; return x
    for k, mdl, col in [('AU_NFA_GDP', nfa, 'nfa_lev'), ('AU_NFA_BAR', bar, 'nfa_bar'), ('AU_TB_GAP', tb, 'tb_gap'), ('AU_INC_OUT_GAP', io, 'io_gap')]:
        e = np.abs(mdl - flat(col)); m = np.isfinite(e); print('P1 %-15s = data %s: max |diff| %.2e over %d q' % (k, col, e[m].max(), m.sum())); ok &= e[m].max() < 1e-10 and m.sum() >= 120
    e = np.abs(ca - (tb - io)); m = np.isfinite(e); print('P1 AU_CA_GAP = TB - INC_OUT: max |diff| %.2e' % e[m].max()); ok &= e[m].max() < 1e-12
    rho = 1 - p('au_theta_nfa') + p('au_chi_nfa_i') * ((p('au_i_ss') + p('au_tp_ss')) / 100)
    e = np.abs(bar - (rho * L(bar) - p('au_phi_fo') * p('au_wqn_m') * 100 * (g('AU_PCOM_AUD_BAR') - p('au_pcom_aud_norm')) + g('res_AU_NFA_BAR'))); m = np.isfinite(e)
    print('P1 AU_NFA_BAR law + res_AU_NFA_BAR: max |err| %.2e over %d q' % (e[m].max(), m.sum())); ok &= e[m].max() < 1e-10
    gap = nfa - bar; last = np.where(fin)[0][-1]
    print('REPORTED cyclical NFA gap sd %.2f, launch %+.2f; launch NFA %+.1f BAR %+.1f; TB gap %+.3f INC_OUT gap %+.3f (%% of quarterly GDP)' % (np.nanstd(gap), gap[last], nfa[last], bar[last], tb[last], io[last]))
print(('C0' if C0 else 'P1') + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)

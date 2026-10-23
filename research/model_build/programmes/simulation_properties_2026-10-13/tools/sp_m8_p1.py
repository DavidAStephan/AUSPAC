#!/usr/bin/env python3
"""sp_m8_p1.py -- ROW SP.M8 (PREREG_SP_M8.md) P1 and control C0, independent of build_dbase.m.
Usage: sp_m8_p1.py <dbase_updated.mat> <consumption_joint.mod> <repo> [--c0] [--ref <record dbase>]
  the three accumulation identities K(t) = (1-delta)K(t-1) + I(t) hold with the compiled deltas to 1e-10 (relative), from the first finite quarter;
  without --c0: the 2025Q2 levels equal the ABS 2025 sector stocks / 1000 to 1e-9; with --ref the first finite quarter is unchanged; REPORTED."""
import sys, re, numpy as np, pandas as pd, scipy.io as sio
mat, modf, repo = sys.argv[1:4]; C0 = '--c0' in sys.argv
mod = open(modf, encoding='utf-8').read(); P = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(au_[A-Za-z0-9_]+)\s*=\s*([-+0-9.eE]+)\s*;', mod, re.M)}
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q'); g = lambda v: D[:, n.index(v)].astype(float); L = lambda x: np.r_[np.nan, x[:-1]]
ok = True; tag = 'C0' if C0 else 'P1'
spec = [('AU_KB', g('AU_IB_M') + g('AU_IB_NM'), P['au_delta_k'], 'k_market'), ('AU_KH', g('AU_IH'), P['au_delta_h'], 'k_dwellings'),
        ('AU_KB_NM', g('AU_IB_NM'), P['au_delta_k'], 'k_nonmining_market')]
for k, I, dl, col in spec:
    K = g(k); e = np.abs(K - ((1 - dl) * L(K) + I)) / np.abs(K); m = np.isfinite(e)
    print('%s %-8s identity: max rel err %.2e over %d q (%s..%s)' % (tag, k, e[m].max(), m.sum(), dates[np.where(m)[0][0]], dates[np.where(m)[0][-1]])); ok &= e[m].max() < 1e-10 and m.sum() >= 120
if not C0:
    C = pd.read_csv(repo + '/data/market_sector_capital.csv').set_index('year'); qa = list(dates).index(pd.Period('2025Q2'))
    for k, I, dl, col in spec:
        e = abs(g(k)[qa] - C.loc[2025, col] / 1000); print('P1 %-8s 2025Q2 = ABS %s: |diff| %.2e' % (k, col, e)); ok &= e < 1e-9
    if '--ref' in sys.argv:
        r = sio.loadmat(sys.argv[sys.argv.index('--ref') + 1]); rn = [str(x[0]) for x in r['NAMES__'].ravel()]
        for k, *_ in spec:
            a = np.where(np.isfinite(g(k)))[0][0]; b = np.where(np.isfinite(r['DATA__'][:, rn.index(k)].astype(float)))[0][0]
            print('P1 %-8s first finite quarter %s (record %s)' % (k, dates[a], dates[b])); ok &= a == b
            print('REPORTED %-8s launch %.1f (record %.1f) $bn; first quarter %.1f (record %.1f)' % (k, g(k)[-1], r['DATA__'][-1, rn.index(k)], g(k)[a], r['DATA__'][a, rn.index(k)]))
print(tag + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)

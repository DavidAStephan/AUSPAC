# isb2_read.py -- programme IS batch B (IS6 + IS8) Tier 0 bars (PREREG_ISB.md Addendum C), record vs clone R0 dumps from isb_t0.m plus the clone's dbase.
# Usage: python3 isb2_read.py <record.csv> <clone.csv> <clone tree> <record tree>. Token 'ISB2 T0 BARS: PASS|KILL'.
import csv, collections, sys
import numpy as np, scipy.io as sio
def load(f):
    D = collections.defaultdict(dict)
    for r in csv.DictReader(open(f)): D[r['arm']][int(r['q'])] = {k: float(v) for k, v in r.items() if k not in ('arm', 'q')}
    return D
R, C = load(sys.argv[1]), load(sys.argv[2]); ct, rt = sys.argv[3], sys.argv[4]; L = []; ok = True
pc = lambda a, b: 100*(a/b - 1)
dd = lambda D, arm, v, q: D[arm][q][v] - D['base'][q][v]
def db(t):
    m = sio.loadmat(t + '/auspac/data/dbase_updated.mat', squeeze_me=True, struct_as_record=False); return dict(zip(list(m['NAMES__']), m['DATA__'].T))
A, B = db(rt), db(ct)
# P1 THE DATA WALL: every DATA series is unchanged on history (finite span and values to 1e-9)
DATA = ['AU_YER', 'AU_HH_COR', 'AU_X', 'AU_X_RES', 'AU_X_NR', 'AU_X_AG', 'AU_M', 'AU_IB_NM', 'AU_IB_M', 'AU_IH', 'AU_G', 'AU_IG', 'AU_TLS', 'AU_SD', 'AU_IV_L', 'AU_PQ', 'AU_N']
bad = []
for k in DATA:
    x, y = A[k], B[k]
    if (np.isfinite(x) != np.isfinite(y)).any(): bad.append('%s (span)' % k); continue
    f = np.isfinite(x)
    if f.any() and np.max(np.abs(y[f] - x[f]) / np.maximum(np.abs(x[f]), 1e-9)) > 1e-9: bad.append(k)
ok &= not bad
L.append('P1 DATA WALL: %d data series unchanged on history to 1e-9%s: %s' % (len(DATA), (' -- MOVED ' + ', '.join(bad)) if bad else '', 'KILL' if bad else 'PASS'))
moved = []
for k in sorted(set(A) & set(B)):
    x, y = A[k], B[k]; f = np.isfinite(x) & np.isfinite(y)
    if (np.isfinite(x) != np.isfinite(y)).any(): moved.append('%s span' % k); continue
    if f.any():
        d = np.max(np.abs(y[f] - x[f]) / np.maximum(np.abs(x[f]), 1e-6))
        if d > 1e-9: moved.append('%s %.1e' % (k, d))
L.append('P1 histories that moved (printed): %s' % (', '.join(moved) or 'none'))
# P2 IS8's purpose: the index responds more to non-resource exports and less to resource exports
for arm in ('eps_s', 'eps_i', 'eps_g'):
    r4, c4 = dd(R, arm, 'AU_IAD_L', 4), dd(C, arm, 'AU_IAD_L', 4)
    L.append('P2 %s Q4 AU_IAD_L record %+.6f clone %+.6f (ratio %.3f) | imports %% record %+.4f clone %+.4f | X_NR %% record %+.4f clone %+.4f | X_RES %% record %+.4f clone %+.4f' % (
        arm, r4, c4, c4/r4 if r4 else float('nan'), pc(R[arm][4]['AU_M'], R['base'][4]['AU_M']), pc(C[arm][4]['AU_M'], C['base'][4]['AU_M']),
        pc(R[arm][4]['AU_X_NR'], R['base'][4]['AU_X_NR']), pc(C[arm][4]['AU_X_NR'], C['base'][4]['AU_X_NR']),
        pc(R[arm][4]['AU_X_RES'], R['base'][4]['AU_X_RES']), pc(C[arm][4]['AU_X_RES'], C['base'][4]['AU_X_RES'])))
r4, c4 = dd(R, 'eps_s', 'AU_IAD_L', 4), dd(C, 'eps_s', 'AU_IAD_L', 4)
L.append('P2 eps_s Q4 |AU_IAD_L| clone > record (the non-resource leg weighs 1.41x): %s' % ('PASS' if abs(c4) > abs(r4) else 'DISCLOSE'))
# P4 the launch seam
for v, bar, kill in (('AU_YER', 0.05, 0.10), ('AU_M', 0.5, None), ('AU_HH_COR', None, None)):
    m = max(abs(pc(C['base'][q][v], R['base'][q][v])) for q in range(1, 41))
    vd = 'printed' if bar is None else ('PASS' if m < bar else ('KILL' if kill and m > kill else 'DISCLOSE'))
    ok &= vd != 'KILL'; L.append('P4 no-shock %-10s max |clone/record - 1| Q1-40 %.4f %%: %s' % (v, m, vd))
L.append('ISB2 T0 BARS: %s' % ('PASS' if ok else 'KILL'))
print('\n'.join(L))

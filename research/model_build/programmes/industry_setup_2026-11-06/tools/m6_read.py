# m6_read.py -- row M6 Tier 0 bars (PREREG_ISB.md Addendum G), record vs clone R0 dumps from isb_t0.m plus the clone's dbase.
# Usage: python3 m6_read.py <record.csv> <clone.csv> <clone tree> <record tree>. Token 'M6 T0 BARS: PASS|KILL'.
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
L.append('G0 DATA WALL: %d data series unchanged on history to 1e-9%s: %s' % (len(DATA), (' -- MOVED ' + ', '.join(bad)) if bad else '', 'KILL' if bad else 'PASS'))
moved = []
for k in sorted(set(A) & set(B)):
    x, y = A[k], B[k]; f = np.isfinite(x) & np.isfinite(y)
    if (np.isfinite(x) != np.isfinite(y)).any(): moved.append('%s span' % k); continue
    if f.any():
        d = np.max(np.abs(y[f] - x[f]) / np.maximum(np.abs(x[f]), 1e-6))
        if d > 1e-9: moved.append('%s %.1e' % (k, d))
L.append('G0 histories that moved (printed): %s' % (', '.join(moved) or 'none'))
# G1 M6's purpose, read from each tree's own data CSV: the market deflator's q/q commodity correlation (record -0.220, Tier 0 +0.162; FY +0.202)
import openpyxl, datetime
def rd(f): return {x['date']: x for x in csv.DictReader(open(f))}
Ar, Bc = rd(rt + '/data/au_industry_deflators_q.csv'), rd(ct + '/data/au_industry_deflators_q.csv'); ks = [k for k in Ar if k in Bc]
ws = openpyxl.load_workbook(rt + '/data/abs_rba/rba_i02_commodity.xlsx', read_only=True, data_only=True)['Data']
rows = list(ws.iter_rows(values_only=True)); sid = [r_ for r_ in rows if r_ and r_[0] == 'Series ID'][0]; jj = sid.index('GRCPAIAD'); acc = {}
for r_ in rows:
    if r_ and isinstance(r_[0], datetime.datetime) and r_[jj] not in (None, ''): acc.setdefault('%dQ%d' % (r_[0].year, (r_[0].month - 1)//3 + 1), []).append(float(r_[jj]))
ca = np.array([np.mean(acc[k]) for k in ks]); ext = np.array([int(Ar[k]['extrapolated']) for k in ks]); cr = {}
for lab, D in (('record', Ar), ('clone', Bc)):
    d = np.array([float(D[k]['defl_market']) for k in ks]); dq, dc = np.diff(np.log(d)), np.diff(np.log(ca)); f = ext[1:] == 0
    cr[lab] = np.corrcoef(dq[f], dc[f])[0, 1]
g1 = abs(cr['clone'] - 0.202) < abs(cr['record'] - 0.202); ok &= g1
L.append('G1 market deflator q/q corr with A$ commodities record %+.3f clone %+.3f (FY +0.202): %s' % (cr['record'], cr['clone'], 'PASS' if g1 else 'KILL'))
for arm in ('eps_s', 'eps_i', 'eps_g'):
    L.append('G2 %s CPI level %% Q4/Q8 record %+.4f / %+.4f clone %+.4f / %+.4f | market price %% Q4 record %+.4f clone %+.4f | GDP %% Q4 record %+.4f clone %+.4f' % (
        arm, pc(R[arm][4]['AU_PQ'], R['base'][4]['AU_PQ']), pc(R[arm][8]['AU_PQ'], R['base'][8]['AU_PQ']), pc(C[arm][4]['AU_PQ'], C['base'][4]['AU_PQ']), pc(C[arm][8]['AU_PQ'], C['base'][8]['AU_PQ']),
        pc(R[arm][4]['AU_PQ_NM'], R['base'][4]['AU_PQ_NM']), pc(C[arm][4]['AU_PQ_NM'], C['base'][4]['AU_PQ_NM']), pc(R[arm][4]['AU_YER'], R['base'][4]['AU_YER']), pc(C[arm][4]['AU_YER'], C['base'][4]['AU_YER'])))
# P4 the launch seam
for v, bar, kill in (('AU_YER', 0.05, 0.10), ('AU_PQ', None, None), ('AU_PQ_NM', None, None), ('AU_HH_COR', None, None)):
    m = max(abs(pc(C['base'][q][v], R['base'][q][v])) for q in range(1, 41))
    vd = 'printed' if bar is None else ('PASS' if m < bar else ('KILL' if kill and m > kill else 'DISCLOSE'))
    ok &= vd != 'KILL'; L.append('G3 no-shock %-10s max |clone/record - 1| Q1-40 %.4f %%: %s' % (v, m, vd))
L.append('M6 T0 BARS: %s' % ('PASS' if ok else 'KILL'))
print('\n'.join(L))

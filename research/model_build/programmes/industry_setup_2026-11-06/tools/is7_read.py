# is7_read.py -- row IS7 Tier 0 bars (PREREG_ISB.md §2 as amended by Addendum F, ruling R416), record vs clone R0 dumps from isb_t0.m, plus P0 (the bridge CSV) and P1
# (the dbase histories) on the clone tree. Usage: python3 isb1_read.py <record.csv> <clone.csv> <clone tree> <record tree>. Token 'ISB1 T0 BARS: PASS|KILL'.
import csv, collections, sys
import numpy as np, scipy.io as sio
def load(f):
    D = collections.defaultdict(dict)
    for r in csv.DictReader(open(f)): D[r['arm']][int(r['q'])] = {k: float(v) for k, v in r.items() if k not in ('arm', 'q')}
    return D
R, C = load(sys.argv[1]), load(sys.argv[2]); ct, rt = sys.argv[3], sys.argv[4]; L = []; ok = True
pc = lambda a, b: 100*(a/b - 1)
dd = lambda D, arm, v, q: D[arm][q][v] - D['base'][q][v]
# P0: the bridge CSV -- exactly two added rows, every other byte-identical; the two values in their bands
rows = lambda t: open(t + '/data/io_bridge_coefficients.csv').read().splitlines()
a, b = rows(rt), rows(ct); added = [x for x in b if x not in a]; lost = [x for x in a if x not in b]
vals = {x.split(',')[0]: float(x.split(',')[1]) for x in b if x.split(',')[0] in ('tlsp_cnr', 'tlsp_crent', 'tlsp_c')}
p0 = len(lost) == 0 and sorted(x.split(',')[0] for x in added) == ['tlsp_cnr', 'tlsp_crent']; ok &= p0
L.append('P0 bridge CSV: %d row(s) added (%s), %d existing row(s) changed or lost: %s' % (len(added), ', '.join(x.split(',')[0] for x in added), len(lost), 'PASS' if p0 else 'KILL'))
if 'tlsp_cnr' in vals:
    inb = abs(vals['tlsp_cnr'] - 0.096) <= 0.004 and abs(vals['tlsp_crent'] - 0.019) <= 0.004
    L.append('P0 tlsp_cnr %.6f (0.096 +- 0.004) tlsp_crent %.6f (0.019 +- 0.004) blend tlsp_c %.6f: %s' % (vals['tlsp_cnr'], vals['tlsp_crent'], vals['tlsp_c'], 'PASS' if inb else 'DISCLOSE'))
# P1: the dbase histories that moved (clone vs record), max |rel diff| over finite quarters
def db(t):
    m = sio.loadmat(t + '/auspac/data/dbase_updated.mat', squeeze_me=True, struct_as_record=False); return dict(zip(list(m['NAMES__']), m['DATA__'].T))
A, B = db(rt), db(ct); moved = []
for k in sorted(set(A) & set(B)):
    x, y = A[k], B[k]; f = np.isfinite(x) & np.isfinite(y)
    if (np.isfinite(x) != np.isfinite(y)).any(): moved.append((k, float('inf'))); continue
    if f.any():
        d = np.max(np.abs(y[f] - x[f]) / np.maximum(np.abs(x[f]), 1e-6))
        if d > 1e-9: moved.append((k, d))
allowed = {'AU_XR_TLS', 'AU_TLS_N', 'AU_SD_N', 'AU_SDN_S', 'AU_GDPI_N'}   # Addendum F (R416): AU_GDPI_N admitted; AU_QN_G_L out (IS6 landed)
extra = [k for k, d in moved if k not in allowed and 'NMK' not in k]   # the non-market demand chain moves with IS7's basis factor (PREREG_ISB §2 P1, amended before any run)
L.append('P1 dbase histories moved (rel > 1e-9): %s' % (', '.join('%s %.2e' % (k, d) for k, d in moved) or 'none'))
p1 = not extra; ok &= p1
L.append('P1 only the allowed set moved (%s, and *NMK* names): %s%s' % (', '.join(sorted(allowed)), 'PASS' if p1 else 'KILL -- also ', '' if p1 else ', '.join(extra)))
# P2: IS7's purpose on eps_c, Q1: the tax response per $ of consumption, clone/record
r2 = dd(R, 'eps_c', 'AU_TLS', 1)/dd(R, 'eps_c', 'AU_HH_COR', 1); c2 = dd(C, 'eps_c', 'AU_TLS', 1)/dd(C, 'eps_c', 'AU_HH_COR', 1)
pred = vals.get('tlsp_cnr', np.nan)/vals.get('tlsp_c', np.nan)
L.append('P2 eps_c Q1 dTLS/dC record %.5f clone %.5f ratio %.4f (predicted %.4f +- 0.03): %s' % (r2, c2, c2/r2, pred, 'PASS' if abs(c2/r2 - pred) <= 0.03 else 'DISCLOSE'))
L.append('   eps_c Q1 dQ_NM/dC record %.5f clone %.5f; dC_RENT_K/dC record %.5f clone %.5f' % (dd(R, 'eps_c', 'AU_Q_NM', 1)/dd(R, 'eps_c', 'AU_HH_COR', 1), dd(C, 'eps_c', 'AU_Q_NM', 1)/dd(C, 'eps_c', 'AU_HH_COR', 1),
         dd(R, 'eps_c', 'AU_C_RENT_K', 1)/dd(R, 'eps_c', 'AU_HH_COR', 1), dd(C, 'eps_c', 'AU_C_RENT_K', 1)/dd(C, 'eps_c', 'AU_HH_COR', 1)))
# P3: the no-shock launch path
for v, bar, kill in (('AU_YER', 0.05, 0.10), ('AU_Q_NM', 0.25, None), ('AU_TLS', None, None), ('AU_HH_COR', None, None)):
    m = max(abs(pc(C['base'][q][v], R['base'][q][v])) for q in range(1, 41))
    vd = 'printed' if bar is None else ('PASS' if m < bar else ('KILL' if kill and m > kill else 'DISCLOSE'))
    ok &= vd != 'KILL'; L.append('P3 no-shock %-10s max |clone/record - 1| Q1-40 %.4f %%: %s' % (v, m, vd))
L.append('IS7 T0 BARS: %s' % ('PASS' if ok else 'KILL'))
print('\n'.join(L))

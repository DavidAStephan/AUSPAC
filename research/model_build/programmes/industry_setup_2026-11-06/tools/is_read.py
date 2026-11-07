# is_read.py -- programme IS Tier 0 bars (PREREG_IS.md §2), record vs clone R0 dumps from is_t0.m, plus the IS1 nominal-level wall on the clone's history.
# Usage: python3 is_read.py <record.csv> <clone.csv> <clone tree>. Prints one line per bar and a final token 'IS T0 BARS: PASS|KILL'.
import csv, collections, sys
import numpy as np, scipy.io as sio
def load(f):
    D = collections.defaultdict(dict)
    for r in csv.DictReader(open(f)): D[r['arm']][int(r['q'])] = {k: float(v) for k, v in r.items() if k not in ('arm', 'q')}
    return D
R, C = load(sys.argv[1]), load(sys.argv[2]); tree = sys.argv[3]; L = []; ok = True
pc = lambda a, b: 100*(a/b - 1)
dv = lambda D, arm, v, q: pc(D[arm][q][v], D['base'][q][v])
dd = lambda D, arm, v, q: D[arm][q][v] - D['base'][q][v]
# P5 the no-shock launch path, clone vs record, Q1-Q40 (a kill above 2x the GDP bar; the rest disclosed)
for v, bar, kill in (('AU_YER', 0.10, True), ('AU_HH_COR', 0.10, False), ('AU_Q_NMK', 0.25, False), ('AU_X', 0.5, False)):
    m = max(abs(pc(C['base'][q][v], R['base'][q][v])) for q in range(1, 41))
    verdict = 'PASS' if m < bar else ('DISCLOSE' if (m < 2*bar or not kill) else 'KILL')
    ok &= verdict != 'KILL'
    L.append('P5 no-shock %-10s max |clone/record - 1| Q1-40 %.4f %% (bar %.2f%s): %s' % (v, m, bar, ', kill %.2f' % (2*bar) if kill else '', verdict))
m = max(abs(C['base'][q]['AU_S_GAP'] - R['base'][q]['AU_S_GAP']) for q in range(1, 41))
L.append('P5 no-shock AU_S_GAP max |clone - record| Q1-40 %.4f pp (disclosed)' % m)
L.append('P5 launch AU_SHE_X record %.4f clone %.4f (IS1 predicts a fall toward ~0.227); AU_YEN record %.2f clone %.2f $bn' % (R['base'][1]['AU_SHE_X'], C['base'][1]['AU_SHE_X'], R['base'][1]['AU_YEN'], C['base'][1]['AU_YEN']))
# P2 (IS2) non-market VA on the government and consumption arms, peak |response| over Q1-12, clone/record
for arm, lo, hi in (('eps_g', 1.00, 1.25), ('eps_c', 0.75, 1.00)):
    r = max((dv(R, arm, 'AU_Q_NMK', q) for q in range(1, 13)), key=abs); c = max((dv(C, arm, 'AU_Q_NMK', q) for q in range(1, 13)), key=abs)
    rt = c/r if r else float('nan')
    L.append('P2 %s non-market VA peak %% record %+.5f clone %+.5f ratio %.3f (predicted %.2f..%.2f): %s' % (arm, r, c, rt, lo, hi, 'PASS' if lo <= rt <= hi else 'DISCLOSE'))
# P3 (IS3) the market-gap state against the output gap
for arm in ('eps_i', 'eps_s'):
    for q in (4, 8, 12):
        L.append('P3 %s Q%-2d AU_YHAT_NM record %+.5f clone %+.5f | AU_Y_GAP record %+.5f clone %+.5f' % (arm, q, dd(R, arm, 'AU_YHAT_NM', q), dd(C, arm, 'AU_YHAT_NM', q), dd(R, arm, 'AU_Y_GAP', q), dd(C, arm, 'AU_Y_GAP', q)))
r8, c8 = dd(R, 'eps_s', 'AU_YHAT_NM', 8), dd(C, 'eps_s', 'AU_YHAT_NM', 8)
L.append('P3 eps_s Q8 AU_YHAT_NM clone %+.5f < record %+.5f (the resource-export leg removed): %s' % (c8, r8, 'PASS' if c8 < r8 else 'DISCLOSE'))
s12 = sum(1 for q in (4, 8, 12) if dd(C, 'eps_i', 'AU_YHAT_NM', q)*dd(C, 'eps_i', 'AU_Y_GAP', q) > 0)
L.append('P3 eps_i AU_YHAT_NM agrees in sign with AU_Y_GAP at %d of Q4/Q8/Q12 (record %d): disclosed' % (s12, sum(1 for q in (4, 8, 12) if dd(R, 'eps_i', 'AU_YHAT_NM', q)*dd(R, 'eps_i', 'AU_Y_GAP', q) > 0)))
for v in ('AU_YER', 'AU_HH_COR', 'AU_X'):
    L.append('   eps_i %-10s Q4/Q8 record %+.4f/%+.4f clone %+.4f/%+.4f' % (v, dv(R, 'eps_i', v, 4), dv(R, 'eps_i', v, 8), dv(C, 'eps_i', v, 4), dv(C, 'eps_i', v, 8)))
    L.append('   eps_s %-10s Q4/Q8 record %+.4f/%+.4f clone %+.4f/%+.4f' % (v, dv(R, 'eps_s', v, 4), dv(R, 'eps_s', v, 8), dv(C, 'eps_s', v, 4), dv(C, 'eps_s', v, 8)))
# P1 (IS1) WALL: the clone's nominal VA by sector equals ABS current-price VA (data/au_industry_deflators_q.csv, 5204-benchmarked) on history
m = sio.loadmat(tree + '/auspac/data/dbase_updated.mat', squeeze_me=True, struct_as_record=False)
N = list(m['NAMES__']); X = m['DATA__']; y0, q0 = int(str(m['INIT__'])[:4]), int(str(m['INIT__'])[-1])
qs = []; y, q = y0, q0
for i in range(X.shape[0]): qs.append('%dQ%d' % (y, q)); q += 1; y, q = (y + 1, 1) if q == 5 else (y, q)
A = {r['date']: r for r in csv.DictReader(open(tree + '/data/au_industry_deflators_q.csv'))}
worst = 0.0
for vn, col in (('AU_VN_M', 'mining'), ('AU_VN_AG', 'agriculture'), ('AU_VN_NMK', 'nonmarket'), ('AU_VN_DW', 'dwellings'), ('AU_VN_NM', 'market')):
    x = X[:, N.index(vn)]; rr = []
    for i, k in enumerate(qs):
        if k >= '1995Q1' and k in A and A[k]['extrapolated'] == '0' and np.isfinite(x[i]): rr.append(x[i]/(float(A[k]['nom_' + col])/1000) - 1)
    w = max(abs(v) for v in rr); worst = max(worst, w)
    L.append('P1 %-9s nominal VA / ABS nominal - 1: max |.| %.2e over %d q (mean %+.2e)' % (vn, w, len(rr), np.mean(rr)))
p1 = 'PASS' if worst < 1e-3 else ('DISCLOSE' if worst < 1e-2 else 'KILL'); ok &= p1 != 'KILL'
L.append('P1 WALL nominal VA = ABS nominal on history (bar 1e-3, kill 1e-2): %s' % p1)
L.append('IS T0 BARS: %s' % ('PASS' if ok else 'KILL'))
print('\n'.join(L))

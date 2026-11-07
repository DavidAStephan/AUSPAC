# fs3_read.py -- FS3 Tier 0 bars (PREREG_FS3.md P4 launch seam, P5 farm arm, P6 FX arm), record vs clone R0 dumps from fs3_t0.m.
import csv, collections, math, sys
def load(f):
    D = collections.defaultdict(dict)
    for r in csv.DictReader(open(f)): D[r['arm']][int(r['q'])] = {k: float(v) for k, v in r.items() if k not in ('arm', 'q')}
    return D
R, C = load(sys.argv[1]), load(sys.argv[2]); L = []; ok = True
pc = lambda a, b: 100*(a/b - 1)
# P4: the no-shock launch path, clone vs record, Q1-Q40
for v, bar in (('AU_YER', 0.10), ('AU_X', 0.5), ('AU_HH_COR', 0.10)):
    m = max(abs(pc(C['base'][q][v], R['base'][q][v])) for q in range(1, 41))
    verdict = 'PASS' if m < bar else ('DISCLOSE' if m < 2*bar else 'KILL')
    if verdict == 'KILL': ok = False
    L.append('P4 no-shock %-10s max |clone/record - 1| Q1-40 %.4f %% (bar %.2f, kill %.2f): %s' % (v, m, bar, 2*bar, verdict))
dv = lambda D, arm, v, q: pc(D[arm][q][v], D['base'][q][v])
# P5: the farm supply arm
xag = [dv(C, 'farm', 'AU_X_AG', q) for q in (1, 2, 3, 4)]
p5 = all(x > 0 for x in xag); ok &= p5
L.append('P5 farm arm: farm exports %% Q1-Q4 %s: %s' % (' '.join('%+.3f' % x for x in xag), 'PASS' if p5 else 'KILL'))
for D, lab in ((R, 'record'), (C, 'clone')):
    dq = [D['farm'][q]['AU_Q_AG'] - D['base'][q]['AU_Q_AG'] for q in range(1, 5)]; dy = [D['farm'][q]['AU_YER'] - D['base'][q]['AU_YER'] for q in range(1, 5)]
    L.append('   %-6s GDP delivery of farm VA ($bn GDP / $bn farm VA): Q1 %.3f  Q4 %.3f  cum Q1-4 %.3f; market VA Q1 %+.4f $bn; yhat_nm Q1 %+.5f' % (
        lab, dy[0]/dq[0], dy[3]/dq[3], sum(dy)/sum(dq), D['farm'][1]['AU_Q_NM'] - D['base'][1]['AU_Q_NM'], D['farm'][1]['AU_YHAT_NM'] - D['base'][1]['AU_YHAT_NM']))
# P6: the FX arm, exports
for q in (4, 8, 12):
    r, c = dv(R, 'eps_s', 'AU_X', q), dv(C, 'eps_s', 'AU_X', q)
    L.append('P6 eps_s exports %% Q%-2d record %+.4f clone %+.4f ratio %.4f (prediction: 1 - ~0.041 farm share, disclosed)' % (q, r, c, c/r if r else float('nan')))
for v in ('AU_YER', 'AU_X', 'AU_HH_COR'):
    L.append('   eps_i %-10s Q4/Q8 record %+.4f/%+.4f clone %+.4f/%+.4f' % (v, dv(R, 'eps_i', v, 4), dv(R, 'eps_i', v, 8), dv(C, 'eps_i', v, 4), dv(C, 'eps_i', v, 8)))
L.append('FS3 T0 BARS: %s' % ('PASS' if ok else 'KILL'))
print('\n'.join(L))

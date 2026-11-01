#!/usr/bin/env python3
"""t0f_read.py -- scores the Tier 0: control V0 against the committed report's R0 rows, every variant's R0 LR rows against V0, headline paths from dump.csv."""
import csv, math, os, re, sys
H = os.path.dirname(os.path.abspath(__file__)); EV = os.path.join(H, '..', 'evidence'); R = os.path.abspath(os.path.join(H, '..', '..', '..', '..', '..'))
def rows(f):
    d = {}
    for l in open(f, encoding='utf-8'):
        if 'LRROW' not in l or l.strip().startswith('row format'): continue
        p = [x.strip() for x in l.split('|')]
        if len(p) < 12 or p[3] != 'R0' and p[3] != 'R0': continue
        d[(p[1], p[2], p[4])] = dict(tol=p[7], half=p[8], t40=p[9], T=p[10], v=p[11])
    return d
c = rows(os.path.join(R, 'auspac', 'probes', 'lr_neutrality_report.txt')); v0 = rows(os.path.join(EV, 'lr_V0.txt'))
bad = [k for k in v0 if k not in c or any(v0[k][x] != c[k][x] for x in ('half', 't40', 'T', 'v'))]
print('CONTROL 1: %d R0 rows in V0, %d in the committed report, %d differ' % (len(v0), len(c), len(bad)))
for k in bad[:8]: print('   ', k, v0[k], c.get(k))
for tag in ('V1', 'V2', 'V3', 'V4', 'S_M_E', 'S_IB', 'S_IH', 'S_X', 'S_G'):
    r = rows(os.path.join(EV, 'lr_%s.txt' % tag))
    print('\n== %s: %d rows' % (tag, len(r)))
    for k in r:
        a, b = r[k], v0[k]
        if a['v'].split()[0:1] != b['v'].split()[0:1] and (a['v'][:4] != b['v'][:4]): print('   VERDICT', k, 'tol', a['tol'], '| V0 dev@T', b['T'], b['v'], '| now dev@T', a['T'], 'T-40', a['t40'], a['v'])
    mv = sorted(((abs(float(r[k]['T']) - float(v0[k]['T'])) / max(float(r[k]['tol'] or 1), 1e-9), k) for k in r if k[0] != 'x' and re.match(r'^[-+\d.]+$', r[k]['T']) and re.match(r'^[-+\d.]+$', r[k]['tol'] or '') and float(r[k]['tol'] or 0) > 0), reverse=True)[:4]
    for m, k in mv: print('   largest dev@T move/tol %.2f' % m, k, 'V0', v0[k]['T'], 'now', r[k]['T'], 'tol', r[k]['tol'], r[k]['v'])
D = {}; H2 = None
for x in csv.reader(open(os.path.join(EV, 'dump.csv'))):
    if x[0] == 'tag': H2 = x[3:]; continue
    D.setdefault((x[0], x[1]), {})[int(x[2])] = dict(zip(H2, map(float, x[3:])))
B = D[('all', 'base')]
pc = lambda t, a, k, q: 100*(D[(t, a)][q][k]/B[q][k] - 1)
dv = lambda t, a, k, q: D[(t, a)][q][k] - B[q][k]
lvl = lambda t, a, k, q: dv(t, a, k, q) + dv(t, a, 'AU_P_STAR_L', q)
pk = lambda f: (lambda v: v[max(range(len(v)), key=lambda i: abs(v[i]))])([f(q) for q in range(1, 201)])
for arm, Q in (('eps_pibar_au', (8, 20, 40, 80, 200)), ('eps_pibar_perm', (8, 20, 40, 80, 200))):
    print('\n#### %s: peak of |dev| over 200 q, then dev at Q%s' % (arm, Q))
    tags = ['V0', 'V1', 'V2', 'V3', 'V4'] + (['S_M_E', 'S_IB', 'S_IH', 'S_X', 'S_G'])
    print('%-7s' % 'tag', ' '.join('%8s' % x for x in ('GDP', 'cons', 'IB_NM', 'M', 'X', 'Ugap', 'RPMne%', 'RPMe%')))
    for t in tags:
        print('%-7s' % t, ' '.join('%8.3f' % pk(f) for f in [lambda q: pc(t, arm, 'AU_YER', q), lambda q: pc(t, arm, 'AU_HH_COR', q), lambda q: pc(t, arm, 'AU_IB_NM', q), lambda q: pc(t, arm, 'AU_M', q), lambda q: pc(t, arm, 'AU_X', q), lambda q: dv(t, arm, 'AU_U_GAP', q), lambda q: 100*dv(t, arm, 'AU_RPM_NE_GAP', q), lambda q: 100*dv(t, arm, 'AU_RPM_E_GAP', q)]))
    for t in ('V0', 'V3'):
        print(' ', t, 'at Q', Q)
        for n, f in (('GDP %', lambda q: pc(t, arm, 'AU_YER', q)), ('imports %', lambda q: pc(t, arm, 'AU_M', q)), ('CPI level %', lambda q: pc(t, arm, 'AU_PQ', q)), ('VA price', lambda q: dv(t, arm, 'AU_P_QNM_L', q)), ('import price', lambda q: lvl(t, arm, 'AU_P_M_NE_L', q)), ('IB price', lambda q: lvl(t, arm, 'AU_P_IB_L', q)), ('export price', lambda q: lvl(t, arm, 'AU_P_X_L', q)), ('govt price', lambda q: lvl(t, arm, 'AU_P_QG_L', q)), ('cons price', lambda q: lvl(t, arm, 'AU_P_C_L', q)), ('real wage', lambda q: dv(t, arm, 'AU_RW_L', q)), ('rate gap', lambda q: dv(t, arm, 'AU_I_GAP', q)), ('Ugap', lambda q: dv(t, arm, 'AU_U_GAP', q))):
            print('    %-13s' % n, ' '.join('%8.3f' % f(q) for q in Q))
print('\nCONTROL 2: V1 GDP peak on eps_pibar_au %.3f (cfA +0.280, bar 0.005)' % pk(lambda q: pc('V1', 'eps_pibar_au', 'AU_YER', q)))
print('other arms, V3 against V0, largest |dev| difference over Q1-200, GDP %, CPI level %, imports %')
for a in sorted({k[1] for k in D if k[0] == 'V3'}):
    print('  %-16s %8.4f %8.4f %8.4f' % (a, *[max(abs(pc('V3', a, k, q) - pc('V0', a, k, q)) for q in range(1, 201)) for k in ('AU_YER', 'AU_PQ', 'AU_M')]))

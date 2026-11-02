#!/usr/bin/env python3
"""dv_read.py -- row DV bars 3 and 4: clone (row as an equation, deviations from its own base) against the strip in consumer_target_test_2026-11-02/evidence/cp_t0.csv."""
import csv, math, sys
strip_f, clone_f = sys.argv[1], sys.argv[2]
def load(f, keyc):
    out = {}
    for r in csv.DictReader(l for l in open(f) if not l.startswith('#')):
        out.setdefault(keyc(r), {})[int(r['q'])] = r
    return out
S = load(strip_f, lambda r: (r['arm'], r['case'])); C = load(clone_f, lambda r: r['arm'])
G = lambda t, n: [float(t[q][n]) for q in range(1, 81)]
dev = lambda a, b, n: [x - y for x, y in zip(G(a, n), G(b, n))]
rms = lambda v: math.sqrt(sum(x*x for x in v[:40])/40)
print('margin RMS Q1-40 | Q80 deviation from own base')
for arm, tag in (('eps_pibar', 'belief'), ('eps_pibar_perm', 'target'), ('eps_i', 'monetary'), ('eps_c', 'consumption'), ('eps_s', 'fx'), ('eps_tot', 'tot'), ('eps_pQ', 'cost')):
    a0 = dev(S[(arm, 'cf0')], S[('base', 'cf0')], 'AU_MARGIN_NM'); aD = dev(S[(arm, 'cfD')], S[('base', 'cfD')], 'AU_MARGIN_NM'); ac = dev(C[arm], C['base'], 'AU_MARGIN_NM')
    print(f'  {tag:12s} record {rms(a0):.3f} | {a0[79]:+.3f}   strip cfD {rms(aD):.3f} | {aD[79]:+.3f}   clone {rms(ac):.3f} | {ac[79]:+.3f}')
print('other arms, clone vs record cf0, max |difference in deviation| Q1-80')
for arm in ('eps_i', 'eps_c', 'eps_s', 'eps_tot', 'eps_pQ', 'eps_pibar', 'eps_pibar_perm'):
    row = []
    for n, sc in (('AU_YER', 'log'), ('AU_U_GAP', 'lvl'), ('AU_PI_AU', 'lvl'), ('AU_I_GAP', 'lvl')):
        if sc == 'log':
            a = [100*math.log(x/y) for x, y in zip(G(C[arm], n), G(C['base'], n))]; b = [100*math.log(x/y) for x, y in zip(G(S[(arm, 'cf0')], n), G(S[('base', 'cf0')], n))]
        else:
            a = dev(C[arm], C['base'], n); b = dev(S[(arm, 'cf0')], S[('base', 'cf0')], n)
        row.append(f'{n[3:]} {max(abs(x-y) for x, y in zip(a, b)):.4f}')
    print(f'  {arm:15s} ' + '  '.join(row))
for lab, n in (('no-shock dwelling VA, % vs record', 'AU_VN_DW'), ('no-shock market VA, % vs record', 'AU_VN_NM'), ('no-shock nominal GDP, % vs record', 'AU_YEN'), ('no-shock real GDP, % vs record', 'AU_YER'), ('no-shock consumption, % vs record', 'AU_HH_COR')):
    v = [100*math.log(x/y) for x, y in zip(G(C['base'], n), G(S[('base', 'cf0')], n))]
    print(f'{lab}: Q1 {v[0]:+.4f} Q20 {v[19]:+.4f} Q40 {v[39]:+.4f} Q80 {v[79]:+.4f}')
v = dev(C['base'], S[('base', 'cf0')], 'AU_MARGIN_NM'); print(f'no-shock margin, pp vs record: max |.| {max(map(abs, v)):.5f}')
print('DV READ: DONE')

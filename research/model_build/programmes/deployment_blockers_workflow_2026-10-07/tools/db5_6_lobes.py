#!/usr/bin/env python3
"""db5_6_lobes.py -- R198a's statistic, computed exactly as named: on an ir_probe R0 dump (s1 - s0), dU = AU_U deviation in pp by h (the
dump's own h column); first positive peak = max dU over h1..h40 (must be > 0); opposed lobe = min dU over h1..h40 (must be < 0); ratio =
|min| / max. Also prints R0 peaks (largest |dev| in h1..h40) of the named variables. Usage: db5_6_lobes.py <tag> [<tag> ...]"""
import csv, os, sys
EV = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'evidence', 'probe')
def load(tag, arm):
    d = os.path.join(EV, tag, 'dump'); f1 = os.path.join(d, f'{arm}_R0_s1.csv'); f0 = os.path.join(d, f'{arm}_R0_s0.csv')
    if not (os.path.isfile(f1) and os.path.isfile(f0)): return None
    r1 = list(csv.DictReader(open(f1))); r0 = list(csv.DictReader(open(f0)))
    return [(int(float(a['h'])), a, b) for a, b in zip(r1, r0)]
for tag in sys.argv[1:]:
    arm = tag.split('_', 1)[1] if '_' in tag else 'eps_s'
    for a in ('eps_s', 'eps_pQ_nm', 'eps_g', 'eps_i'):
        if a in tag: arm = a
    R = load(tag, arm)
    if R is None: print(f'{tag}: no dump'); continue
    dU = {h: float(a['AU_U']) - float(b['AU_U']) for h, a, b in R if 1 <= h <= 40}
    hs = sorted(dU); vals = [dU[h] for h in hs]
    hmax = max(hs, key=lambda h: dU[h]); hmin = min(hs, key=lambda h: dU[h])
    ratio = abs(dU[hmin]) / dU[hmax] if dU[hmax] > 0 and dU[hmin] < 0 else float('nan')
    print(f'{tag} [{arm}] dU pp h1..h20: ' + ' '.join(f'{dU[h]:+.2f}' for h in hs[:20]))
    print(f'   first positive peak {dU[hmax]:+.3f} @h{hmax}; opposed lobe {dU[hmin]:+.3f} @h{hmin}; R198a ratio |min|/max = {ratio:.3f} (bar 0.50; control 0.73)')
    for v, lab in (('AU_YER', 'GDP %'), ('AU_HH_COR', 'consumption %'), ('AU_IB_NM', 'business inv %'), ('AU_IH', 'dwellings %'), ('AU_PQ_NM', 'VA price %'), ('AU_RW_L', 'real wage (x100)'), ('AU_N_MKT', 'market employment %')):
        import math
        dev = {h: (100 * (math.log(float(a[v])) - math.log(float(b[v]))) if v != 'AU_RW_L' else 100 * (float(a[v]) - float(b[v]))) for h, a, b in R if 1 <= h <= 40 and v in a}
        if not dev: continue
        hp = max(dev, key=lambda h: abs(dev[h])); print(f'   {lab:22} peak {dev[hp]:+.4f} @h{hp}   h4 {dev.get(4, float("nan")):+.4f}  h8 {dev.get(8, float("nan")):+.4f}  h16 {dev.get(16, float("nan")):+.4f}')

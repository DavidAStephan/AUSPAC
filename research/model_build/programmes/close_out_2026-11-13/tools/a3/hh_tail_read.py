#!/usr/bin/env python3
"""hh_tail_read.py <a3_reads csv> -- the household review's tail trace: for each variant, arm and variable, the tail decay of the deviation
(log-linear fit of |dev| over quarters 200-399, as a quarterly ratio and a half-life), its size at Q200 and Q399 as a share of the peak, and the
sign changes in the tail. A READ."""
import csv, sys, math, collections
D = collections.defaultdict(dict)
for r in csv.DictReader(open(sys.argv[1])):
    try: D[(r['variant'], r['cert'], r['var'])][int(float(r['q']))] = float(r['dev'])
    except (ValueError, KeyError): pass
VO = []; [VO.append(k[0]) for k in D if k[0] not in VO]
for cert in sorted({k[1] for k in D}):
    print('\n== %s   (rho = quarterly tail ratio over Q200-399; hl = half-life in quarters; Q200/Q399 as a share of the peak)' % cert)
    for var in sorted({k[2] for k in D if k[1] == cert}):
        cells = []
        for v in VO:
            x = D.get((v, cert, var))
            if not x: continue
            qs = sorted(x); pk = max(abs(x[q]) for q in qs) or 1e-30
            tail = [(q, x[q]) for q in qs if 200 <= q <= 399 and abs(x[q]) > 1e-14]
            sc = sum(1 for a, b in zip(tail, tail[1:]) if a[1] * b[1] < 0)
            if len(tail) > 20:
                n = len(tail); mx = sum(q for q, _ in tail) / n; my = sum(math.log(abs(y)) for _, y in tail) / n
                b = sum((q - mx) * (math.log(abs(y)) - my) for q, y in tail) / sum((q - mx) ** 2 for q, _ in tail); rho = math.exp(b)
                hl = math.log(0.5) / b if b < 0 else float('inf')
            else: rho, hl = float('nan'), float('nan')
            cells.append('%s %.4f hl %4.0f %5.3f/%5.3f%s' % (v[:10], rho, min(hl, 9999), abs(x.get(200, 0)) / pk, abs(x.get(max(qs), 0)) / pk, ' s%d' % sc if sc else ''))
        print('  %-13s ' % var + ' | '.join(cells))

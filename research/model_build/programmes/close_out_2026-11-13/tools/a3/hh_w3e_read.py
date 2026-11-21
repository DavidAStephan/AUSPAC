#!/usr/bin/env python3
"""hh_w3e_read.py <a3_reads csv> -- the household review's wall trace: W3E-R's rule (auspac/gates/pf_gates_auspac.m) applied to a3_reads paths.
For each regime, variant and variable: g = the quarterly change of the deviation (shock minus no-shock), E(M), E(L1), E(L2) = max|g| from Q96,
Q146, Q196 to Q205; rho1 = (E(L1)/E(M))^(1/50), rho2 = (E(L2)/E(L1))^(1/50); the wall's bar 0.99288. For a class arm, not the wall's own shock
(the wall plants +10 % on the commodity trend residual at T* 320; the class arm eps_tot_perm is the same kind at the class table's size). A READ."""
import csv, sys, collections
D = collections.defaultdict(dict)
for r in csv.DictReader(open(sys.argv[1])):
    try: D[(r['regime'], r['variant'], r['var'])][int(float(r['q']))] = float(r['dev'])
    except (ValueError, KeyError): pass
VO = []; [VO.append(k[1]) for k in D if k[1] not in VO]
for reg in ('R0', 'MCE'):
    print('\n== %s  (rho1 / rho2 of the quarterly change of the deviation; * = above the bar 0.99288; E(L2) in brackets)' % reg)
    for var in sorted({k[2] for k in D if k[0] == reg}):
        cells = []
        for v in VO:
            x = D.get((reg, v, var))
            if not x or max(x) < 205: continue
            g = {q: x[q] - x.get(q - 1, 0.0) for q in x}
            E = [max(abs(g[q]) for q in range(a, 206)) for a in (96, 146, 196)]
            if E[0] <= 0 or E[1] <= 0: cells.append('%s dust' % v[:10]); continue
            r1, r2 = (E[1] / E[0]) ** 0.02, (E[2] / E[1]) ** 0.02
            cells.append('%s %.5f%s/%.5f%s (%.1e)' % (v[:10], r1, '*' if r1 > 0.99288 else ' ', r2, '*' if r2 > 0.99288 else ' ', E[2]))
        print('  %-13s ' % var + ' | '.join(cells))

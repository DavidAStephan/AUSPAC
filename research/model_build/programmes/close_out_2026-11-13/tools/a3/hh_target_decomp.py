#!/usr/bin/env python3
"""hh_target_decomp.py <a3_reads csv> [regime] [variant] -- the household review's wall trace: the consumption target's deviation after a shock
split into its stock terms (propensity x the lagged stock, the prototype's target line) and the rest (income and the rate term), in level and in
quarterly change over the wall's three windows. An accounting split of one solved path: no new solve. Propensities are the prototype's defaults."""
import csv, sys, collections
f = sys.argv[1]; reg = sys.argv[2] if len(sys.argv) > 2 else 'MCE'; var = sys.argv[3] if len(sys.argv) > 3 else 'full'
G = {'AU_HH_NLA': 0.035, 'AU_HH_IFA': 0.035, 'AU_HH_HA': 0.024}
D = collections.defaultdict(dict)
for r in csv.DictReader(open(f)):
    if r['regime'] == reg and r['variant'] == var:
        try: D[r['var']][int(float(r['q']))] = float(r['dev'])
        except ValueError: pass
T = D['AU_HH_TARGET']; qs = sorted(T)
parts = {k: {q: g * D[k].get(q - 1, 0.0) for q in qs} for k, g in G.items()}
parts['rest (income, rate)'] = {q: T[q] - sum(parts[k][q] for k in G) for q in qs}
parts['TARGET'] = T
print('%s, variant %s. Level of each term at a quarter, then its mean quarterly change in the wall windows (x 1e-6)' % (reg, var))
print('%-22s' % '' + ''.join(' %10s' % ('Q%d' % q) for q in (50, 100, 150, 200, 259)) + ' | %10s %10s %10s' % ('Q96-105', 'Q146-155', 'Q196-205'))
for k, x in parts.items():
    ch = lambda a, b: 1e6 * (x[b] - x[a - 1]) / (b - a + 1)
    print('%-22s' % k + ''.join(' %+10.2e' % x[q] for q in (50, 100, 150, 200, 259)) + ' | %+10.2f %+10.2f %+10.2f' % (ch(96, 105), ch(146, 155), ch(196, 205)))

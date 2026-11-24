#!/usr/bin/env python3
"""lr_diff.py <record LR report> <new LR report> [regime=R0] -- the long-run rows of two reports side by side, on the arms the new one ran:
rows whose verdict's first word changes, and the count of rows not passing in each. A read of two reports; no verdict."""
import sys
def rows(f, rg):
    d = {}
    for l in open(f, encoding='utf-8'):
        if l.strip().startswith('LRROW'):
            p = [x.strip() for x in l.split('|')]
            if p[3] == rg: d[(p[2], p[4])] = (p[-1], p[10], p[7])
    return d
rg = sys.argv[3] if len(sys.argv) > 3 else 'R0'
a, b = rows(sys.argv[1], rg), rows(sys.argv[2], rg); arms = set(k[0] for k in b); a = {k: v for k, v in a.items() if k[0] in arms}
bad = lambda v: not v[0].startswith(('PASS', 'REPORT', 'ABSENT'))
print('%s, %d arms: not passing %d (record) -> %d (new)' % (rg, len(arms), sum(bad(v) for v in a.values()), sum(bad(v) for v in b.values())))
for k in sorted(b):
    x, y = a.get(k), b[k]
    if x and (bad(x) != bad(y) or (bad(y) and x[0].split()[0] != y[0].split()[0])): print('  %-14s %-16s tol %s | %s %s -> %s %s' % (k[0], k[1], y[2], x[0], x[1], y[0], y[1]))

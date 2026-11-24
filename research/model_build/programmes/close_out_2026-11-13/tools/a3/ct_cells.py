#!/usr/bin/env python3
"""ct_cells.py <record class table> <new class table> [arm,arm,...] -- the class table's peak cells (value @quarter, R0 / MCE / HY) for the
named arms, record against new, one line per leg. A read of two reports; no verdict."""
import re, sys
def cells(f):
    d, arm = {}, None
    for l in open(f, encoding='utf-8'):
        m = re.match(r'-- (\S+) ', l)
        if m: arm = m.group(1); continue
        m = re.match(r'  (\w+)\s', l)
        if arm and m and not l.startswith('      '):
            v = re.findall(r'([+-]\d+\.\d+) @Q(\d+)', l)
            if len(v) >= 3: d[(arm, m.group(1))] = v[:3]
    return d
a, b = cells(sys.argv[1]), cells(sys.argv[2]); arms = sys.argv[3].split(',') if len(sys.argv) > 3 else None
for k in b:
    if arms and k[0] not in arms: continue
    x = a.get(k); f = lambda v: ' / '.join('%s@%s' % c for c in v) if v else 'absent'
    print('%-13s %-28s %s  <-  %s' % (k[0], k[1], f(b[k]), f(x)))

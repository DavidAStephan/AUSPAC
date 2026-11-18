#!/usr/bin/env python3
"""ct3_diff.py <record class table> <new class table> [--all] -- programme A3 (2026-11-19): the class table cell by cell in ALL THREE regimes, new
against record. SIGN = the peak changed sign (both |values| > 1e-4); MOVE = |new - record| > 10 % of max(|record|, 1e-3); VERDICT = the band verdict
changed. A read, not a wall (D2 and D3 are the scoreboard's)."""
import re, sys
def rd(p):
    d, arm = {}, None
    for l in open(p, encoding='utf-8', errors='replace'):
        m = re.match(r'^-- (\S+) \(', l)
        if m: arm = m.group(1); continue
        m = re.match(r'^  (\w+)\s+(\(no band\)|\S+)\s+(.*)$', l)
        if arm and m and '@Q' in l and not l.lstrip().startswith('LEAD'):
            v = re.findall(r'([+-]\d+\.\d+) @Q(\d+)', m.group(3)); w = re.findall(r'\b(INSIDE|OUTSIDE|NA|AGREE|DISAGREE)\b', m.group(3))
            if len(v) >= 3: d[(arm, m.group(1))] = (m.group(2), [(float(a), int(q)) for a, q in v[:3]], w[:3])
    return d
a, b = rd(sys.argv[1]), rd(sys.argv[2]); R = ['R0', 'MCE', 'HY']; ns = nm = nv = n = 0; out = []
for k in sorted(b):
    if k not in a: out.append('NEW CELL %s/%s' % k); continue
    for i in range(3):
        x, y = a[k][1][i][0], b[k][1][i][0]; n += 1; tags = []
        if x * y < 0 and abs(x) > 1e-4 and abs(y) > 1e-4: tags.append('SIGN'); ns += 1
        if abs(y - x) > 0.1 * max(abs(x), 1e-3): tags.append('MOVE'); nm += 1
        if i < len(a[k][2]) and i < len(b[k][2]) and a[k][2][i] != b[k][2][i]: tags.append('VERDICT %s->%s' % (a[k][2][i], b[k][2][i])); nv += 1
        if tags and ('--all' in sys.argv or 'SIGN' in tags or any(t.startswith('VERDICT') for t in tags)):
            out.append('%-16s %-28s %-3s band %-14s record %+8.4f @Q%-3d new %+8.4f @Q%-3d %s' % (k[0], k[1], R[i], a[k][0], x, a[k][1][i][1], y, b[k][1][i][1], ', '.join(tags)))
print('\n'.join(out)); print('CT3 DIFF: %d sign, %d verdict, %d move | %d (cell, regime) values' % (ns, nv, nm, n))

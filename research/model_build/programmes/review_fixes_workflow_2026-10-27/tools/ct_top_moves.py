#!/usr/bin/env python3
"""ct_top_moves.py <record class_table_report.txt> <live class_table_report.txt> [N]: the N cells (arm, leg, regime) whose peak value moved
most between two class tables, ranked by |live - record|; R0, MCE (the 'PF' column) and HY. A REPORT for the morning summary, not a gate."""
import re, sys
NUM = r'[+-]?(?:\d+\.\d*|\.\d+|\d+)(?:[eE][+-]?\d+)?'
def cells(p):
    out, arm = {}, None
    for l in open(p, encoding='utf-8', errors='replace'):
        m = re.match(r'^-- (\S+) \(', l)
        if m: arm = m.group(1); continue
        m = re.match(r'^  (\w+)\s+(?:\(no band\)|\S+)\s+(%s) @Q(\d+)\S*\s+\S+\s+(%s) @Q(\d+)\s+\S+\s+(%s) @Q(\d+)' % (NUM, NUM, NUM), l)
        if m and arm:
            for k, reg in enumerate(('R0', 'MCE', 'HY')):
                out[(arm, m.group(1), reg)] = (float(m.group(2 + 2*k)), int(m.group(3 + 2*k)))
    return out
a, b = cells(sys.argv[1]), cells(sys.argv[2]); n = int(sys.argv[3]) if len(sys.argv) > 3 else 10
rows = sorted(((abs(b[k][0] - a[k][0]), k) for k in a if k in b), reverse=True)
print('%d common cells (record %d, live %d)' % (len(rows), len(a), len(b)))
print('%-16s %-30s %-4s %10s %10s %10s %8s' % ('shock', 'leg', 'reg', 'record', 'live', 'change', 'rel'))
for d, k in rows[:n]:
    r, l = a[k], b[k]
    print('%-16s %-30s %-4s %+10.4f %+10.4f %+10.4f %7.1f%%  @Q%d->Q%d' % (k[0], k[1], k[2], r[0], l[0], l[0] - r[0], 100*(l[0]-r[0])/max(abs(r[0]), 1e-6), r[1], l[1]))

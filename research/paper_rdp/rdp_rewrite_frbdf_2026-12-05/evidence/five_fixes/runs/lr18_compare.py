#!/usr/bin/env python3
"""lr18_compare.py <Tier D .out> -- the R0 long-run FAIL rows of an 18-arm Tier D long-run read against the record's own R0 FAIL rows
(auspac/probes/lr_neutrality_report.txt, the full probe on f6c35d675e6f; the Tier D null mini reproduces its R0 values for the arms it runs)."""
import re, sys
rec = set()
for ln in open('/Users/davidstephan/Documents/AUSPAC/auspac/probes/lr_neutrality_report.txt'):
    if ln.startswith('  LRROW') and '| R0 |' in ln and 'FAIL' in ln:
        t = [x.strip() for x in ln.split('|')]; rec.add((t[2], t[4]))
V = {}
for ln in open(sys.argv[1]):
    m = re.match(r'\s+R0\s+(\S+)\s+(\S+)\s+req\s+(\S+)\s+tol\s+(\S+)\s+Q\(T\)\s+(\S+)\s+FAIL', ln)
    if m: V[(m.group(1), m.group(2))] = (float(m.group(3)), float(m.group(4)), float(m.group(5)))
new = sorted(k for k in V if k not in rec)
print('record R0 FAIL rows: %d | variant R0 FAIL rows: %d | new: %d | healed: %d' % (len(rec), len(V), len(new), len([k for k in rec if k not in V])))
by = {}
for k in new: by.setdefault(k[0], []).append('%s %+.4f (req %+.2f, tol %.2f)' % (k[1], V[k][2], V[k][0], V[k][1]))
for a in sorted(by): print('  %-14s %s' % (a, '; '.join(by[a])))

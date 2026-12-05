#!/usr/bin/env python3
"""lr_rows.py <report> [arm obj regime ...] -- print LRROW lines of an lr_probe report (programme RW, register 1.-1244). --fail: every FAIL row."""
import sys
rep = sys.argv[1]
R = []
for l in open(rep, encoding='utf-8'):
    if l.strip().startswith('LRROW'):
        p = [x.strip() for x in l.strip().split('|')]
        R.append(p)
if '--fail' in sys.argv:
    for p in R:
        if p[-1].startswith('FAIL'): print(' | '.join(p[1:]))
    sys.exit()
args = sys.argv[2:]
for p in R:
    if (not args or p[2] in args) and (len(sys.argv) < 4 or any(a == p[4] for a in args)):
        print(' | '.join(p[1:]))

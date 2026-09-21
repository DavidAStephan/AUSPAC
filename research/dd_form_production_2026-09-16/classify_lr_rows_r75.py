#!/usr/bin/env python3
"""HAND ADJUDICATION AID for R75 (STANDING_CLAUSES v11, register 1.-495) -- NOT the instrument (ledger row W0.5 is).
Reads an lr_neutrality report and sorts every FAIL row: CONVERGING under R75's operational definition
(|d200| < |d160| < |d100|, same sign, |d200| <= 0.5*|d100|, d = value - required), else the wall stands.
usage: classify_lr_rows_r75.py <report> [--list]"""
import sys, collections, statistics as st
rep = sys.argv[1]; rows = []
for l in open(rep):
    if 'LRROW' not in l or 'FAIL' not in l: continue
    f = [x.strip() for x in l.split('|')]
    req, tol = float(f[6]), float(f[7]); d = [float(f[k]) - req for k in (8, 9, 10)]
    conv = abs(d[2]) < abs(d[1]) < abs(d[0]) and d[2]*d[0] > 0 and abs(d[2]) <= 0.5*abs(d[0]) and abs(d[2]) > tol
    rows.append(dict(wall=f[1], arm=f[2], reg=f[3], obj=f[4], tol=tol, d=d, conv=conv))
cv = [r for r in rows if r['conv']]; st_ = [r for r in rows if not r['conv']]
print(f"report {rep}\nFAIL rows {len(rows)} | CONVERGING (R75, accepted+disclosed) {len(cv)} | WALL STANDS {len(st_)}")
for reg in ('R0', 'HY', 'MCE'):
    print(f"  {reg:4s} converging {sum(r['reg']==reg for r in cv):3d}   wall stands {sum(r['reg']==reg for r in st_):3d}")
if cv:
    ratio = sorted(abs(r['d'][2])/r['tol'] for r in cv)
    print(f"accepted residuals |d200|/tol: median {st.median(ratio):.1f}, 75th pct {ratio[int(.75*len(ratio))]:.1f}, max {ratio[-1]:.1f}"
          f" | <=2x {sum(x<=2 for x in ratio)}, 2-5x {sum(2<x<=5 for x in ratio)}, >5x {sum(x>5 for x in ratio)}")
print("wall stands, by object:", dict(collections.Counter(r['obj'] for r in st_).most_common()))
if '--list' in sys.argv:
    for name, grp in (('WALL STANDS', st_), ('CONVERGING, largest first', sorted(cv, key=lambda r: -abs(r['d'][2])/r['tol']))):
        print(f"\n{name}:")
        for r in grp: print("  %-4s %-15s %-4s %-14s tol %.3f  d100 %+9.4f d160 %+9.4f d200 %+9.4f" % (r['wall'], r['arm'], r['reg'], r['obj'], r['tol'], *r['d']))

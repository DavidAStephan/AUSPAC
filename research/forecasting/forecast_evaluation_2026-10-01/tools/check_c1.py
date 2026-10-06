#!/usr/bin/env python3
"""check_c1.py -- CONTROL C1 / C2 of the dd forecast evaluation (PREREG §9).
  python3 check_c1.py <run dir> [<clone AUSPAC dir>]
C1: the run's paths.csv (origin 2026Q2) equals dd_twin/scenario/out/EXAMPLE_policy_rate/baseline.csv (the forecast of record) in every shared
column and quarter to |diff| <= 1e-9*max(1,|x|); with a clone dir, the clone's consumption_joint.mod is byte-identical to the record's and
the re-fitted YUP/NADD/MUP equal the record's rebase_calibration.txt.
"""
import csv, filecmp, os, re, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
run = sys.argv[1]; clone = sys.argv[2] if len(sys.argv) > 2 else None
ok = True
rec = list(csv.DictReader(open(os.path.join(REPO, 'dd_twin/scenario/out/EXAMPLE_policy_rate/baseline.csv'))))
P = {r['quarter']: r for r in csv.DictReader(open(os.path.join(run, 'paths.csv')))}
cols = [c for c in rec[0] if c != 'Row' and c in next(iter(P.values()))]
worst = (0.0, '', '')
for r in rec:
    q = r['Row']
    for c in cols:
        a, b = float(r[c]), float(P[q][c]); d = abs(a - b) / max(1.0, abs(a))
        if d > worst[0]: worst = (d, q, c)
c1 = worst[0] <= 1e-9 and len(rec) == 40
print(f'C1 paths: {len(cols)} shared columns ({", ".join(cols)}) x {len(rec)} quarters; max rel diff {worst[0]:.3e} at {worst[1]} {worst[2]} : {"PASS" if c1 else "FAIL"}')
ok &= c1
if clone:
    same = filecmp.cmp(os.path.join(REPO, 'dd_twin/model/consumption_joint.mod'), os.path.join(clone, 'dd_twin/model/consumption_joint.mod'), shallow=False)
    print(f'C1 consumption_joint.mod byte-identical to the record: {"PASS" if same else "FAIL"}'); ok &= same
    g = lambda f, k: re.search(r'(?m)^' + k + r'=([-+0-9.eE]+)', open(f).read()).group(1)
    for k in ('YUP', 'NADD', 'MUP', 'YUP_REF', 'NADD_REF', 'MUP_REF'):
        a, b = g(os.path.join(REPO, 'dd_twin/parity/rebase_calibration.txt'), k), g(os.path.join(clone, 'dd_twin/parity/rebase_calibration.txt'), k)
        print(f'C1 {k:9s} record {a:>22s} re-fit {b:>22s} : {"PASS" if a == b else "FAIL"}'); ok &= a == b
print('C1:', 'PASS' if ok else 'FAIL')

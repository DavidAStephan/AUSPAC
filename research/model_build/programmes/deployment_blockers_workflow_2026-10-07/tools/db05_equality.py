#!/usr/bin/env python3
"""db05_equality.py -- row DB0.5's equality test: the deviation tables of the six landing examples must be byte-identical before
(the RN2-era reports snapshotted in evidence/db0/db05_before/) and after the band removal (bands never enter the deviations). Also
prints, per example, whether the new report reads WALLS PASS and whether a bands.csv remains (it must not, for the landing set)."""
import pathlib, sys, hashlib
R = pathlib.Path(__file__).resolve().parents[5]
BEFORE = R/'research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db0/db05_before'
OUT = R/'auspac/scenario/out'
ok = True
for d in sorted(BEFORE.iterdir()):
    n = d.name; a = d/'deviations.csv'; b = OUT/n/'deviations.csv'
    same = a.exists() and b.exists() and a.read_bytes() == b.read_bytes()
    rep = (OUT/n/'report.txt').read_text(errors='replace').splitlines()[0] if (OUT/n/'report.txt').exists() else 'NO REPORT'
    bands = (OUT/n/'bands.csv').exists()
    print(f'{n:32s} deviations {"IDENTICAL" if same else "DIFFER"} | {rep} | bands.csv {"present" if bands else "absent"}')
    ok &= same and rep.endswith('WALLS PASS') and not bands
print('DB0.5 EQUALITY:', 'PASS' if ok else 'FAIL'); sys.exit(0 if ok else 1)

#!/usr/bin/env python3
"""cl_csv_exact.py -- programme A3 group CL (spec specs/a3/CL.md). The exact-control read that dev_panel_diff.py cannot give: dev_panel_diff flags a
cell only past 10 % and 0.005, so 'unchanged' there is not 'exactly unchanged'. This prints, per regime and arm, the largest |variant - record| over
every leg of two dev_panel CSVs (the same settings), and the peak quarter changes. Usage:
    python3 cl_csv_exact.py <record.csv> <variant.csv> [cert,cert,...]      (default certs: every arm in both files)
The record CSV is run_dev.sh's cache ($AUSPAC_DEV_WS/devcache/record_<joint12>_R200_M100_R0MCE_<certs>.csv); the variant is the run's
$AUSPAC_DEV_WS/auspac/ledger/logs/DEV_<label>_<stamp>_v1.csv."""
import csv, sys
def load(p):
    return {(r['regime'], r['cert'] + ('/' + r['arm'] if r['arm'] else ''), r['leg']): r for r in csv.DictReader(open(p)) if r['status'] == 'ok'}
R, V = load(sys.argv[1]), load(sys.argv[2])
sel = set(sys.argv[3].split(',')) if len(sys.argv) > 3 else None
rows = {}
for k in sorted(set(R) & set(V)):
    if sel and k[1].split('/')[0] not in sel: continue
    d = abs(float(V[k]['val']) - float(R[k]['val'])); dq = int(V[k]['q']) - int(R[k]['q'])
    m = rows.setdefault(k[:2], [0.0, '', 0, 0]); m[2] += 1
    if d > m[0]: m[0], m[1] = d, k[2]
    if dq: m[3] += 1
print('%-4s %-18s %6s %12s  %-28s %s' % ('reg', 'arm', 'legs', 'max|diff|', 'at leg', 'peak-q moved'))
for (reg, arm), (d, leg, nl, nq) in sorted(rows.items()):
    print('%-4s %-18s %6d %12.3e  %-28s %d%s' % (reg, arm, nl, d, leg, nq, '' if d <= 1e-5 else '   <-- moved beyond the CSV print precision (1e-5)'))
miss = sorted(set(R) ^ set(V))
if miss: print('one-sided cells: %d (e.g. %s)' % (len(miss), miss[0]))

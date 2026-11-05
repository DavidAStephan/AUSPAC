#!/usr/bin/env python3
"""dev_panel_diff.py -- TIER D, Phase 2 (2026-11-05): two dev_panel.m CSVs (record, variant; the SAME settings) cell by cell. A REPORT, never a wall.
Flags a cell SIGN (the peak changed sign), MOVE (|variant - record| > 10 % of |record| and > 0.005), Q (the peak quarter moved by > 4), and a cell that
solved on one side only. Usage: dev_panel_diff.py record.csv variant.csv"""
import csv, sys
def load(p):
    D = {}
    for r in csv.DictReader(open(p)):
        D[(r['regime'], r['cert'] + (('/' + r['arm']) if r['arm'] else ''), r['leg'])] = r
    return D
R, V = load(sys.argv[1]), load(sys.argv[2])
cnt = {'SIGN': 0, 'MOVE': 0, 'Q': 0, 'ONE-SIDED': 0}; n = 0; lines = []
for k in sorted(set(R) | set(V)):
    r, v = R.get(k), V.get(k)
    ro, vo = r is not None and r['status'] == 'ok', v is not None and v['status'] == 'ok'
    if not ro and not vo: continue
    if ro != vo:
        cnt['ONE-SIDED'] += 1; lines.append('  %-4s %-16s %-28s %s' % (k[0], k[1], k[2], 'record ' + (r['status'] if r else 'absent') + ' | variant ' + (v['status'] if v else 'absent'))); continue
    n += 1; a, b = float(r['val']), float(v['val']); qa, qb = int(r['q']), int(v['q']); fl = []
    if a * b < 0 and max(abs(a), abs(b)) > 0.005: fl.append('SIGN')
    if abs(b - a) > max(0.10 * abs(a), 0.005): fl.append('MOVE')
    if abs(qb - qa) > 4: fl.append('Q')
    for x in fl: cnt[x] += 1
    if fl: lines.append('  %-4s %-16s %-28s record %+9.4f @Q%-3d variant %+9.4f @Q%-3d %s' % (k[0], k[1], k[2], a, qa, b, qb, ', '.join(fl)))
print('DEV PANEL DIFF (variant vs record, the same dev_panel settings; a REPORT, not a wall):')
print('\n'.join(lines) if lines else '  no cell changed sign, moved by more than 10 %, or shifted its peak by more than 4 quarters')
regs = sorted({k[0] for k in V})
print('DEV PANEL DIFF: %d sign, %d move, %d peak-quarter, %d one-sided | %d cells (%s)' % (cnt['SIGN'], cnt['MOVE'], cnt['Q'], cnt['ONE-SIDED'], n, '+'.join(regs)))

#!/usr/bin/env python3
"""fu_p3_panel_flags.py -- which R0 class-panel cells fu_p3_probe flagged (peak moved > 10 % or sign change)? V0's paths are the record's R0
class-table paths (auspac/probes/class_table_paths.csv, Q1..Q80; same baseline, impulses and T as fu_p3_probe's V0); the variant = V0 + the
probe's saved difference (fu_p3_panel_diffs.csv). Peaks over Q1..Q80 (the CSV's span). Read-only."""
import csv
REPO = '/Users/davidstephan/Documents/AUSPAC'
rec = {}
for r in csv.reader(open(f'{REPO}/auspac/probes/class_table_paths.csv')):
    if r[0].startswith('#') or r[0] == 'arm' or r[2] != 'R0': continue
    rec[(r[0], r[1])] = [float(x) for x in r[3:83]]
def pk(x):
    k = max(range(len(x)), key=lambda i: abs(x[i])); return x[k], k + 1
for r in csv.reader(open('fu_p3_panel_diffs.csv')):
    if r[0] == 'variant': continue
    tag, arm, leg = r[0], r[1].rstrip('_'), r[2]
    if (arm, leg) not in rec: continue
    d = [float(x) for x in r[3:83]]; v0 = rec[(arm, leg)]; v1 = [a + b for a, b in zip(v0, d)]
    p0, q0 = pk(v0); p1, q1 = pk(v1)
    rel = abs(p1 - p0) / max(abs(p0), 1e-12)
    if rel > 0.10 or (p0 * p1 < 0 and abs(p0) > 1e-6):
        print(f'{tag:4s} {arm:14s} {leg:28s} peak V0 {p0:+.6f} @Q{q0}  variant {p1:+.6f} @Q{q1}  rel {100*rel:.1f}%  max|d| {max(abs(x) for x in d):.2e}')

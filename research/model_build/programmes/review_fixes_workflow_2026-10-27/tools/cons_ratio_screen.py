#!/usr/bin/env python3
"""cons_ratio_screen.py -- the consumption (and GDP) peak of AUSPAC's R0 arm over each Glance paper's, from a comparator-arms CSV.
Usage: cons_ratio_screen.py <auspac_ddform_*.csv> [label] ... (several CSVs -> one column each). Paper paths from glance_irfs.json.
CONTROL: run on the live CSV it reproduces the Glance page's own AUSPAC peaks (glance_irfs.json auspac paths) to 1e-4."""
import sys, csv, json
G = json.load(open('research/comparators/comparator_overlays_2026-09-29/glance_irfs.json'))
def ext(pts, h):
    xs = [(t, v) for t, v in pts if t <= h]; return max(xs, key=lambda z: abs(z[1])) if xs else (None, None)
def load(f):
    R = {}
    for r in csv.DictReader(open(f)):
        if r['variant'] != 'R0': continue
        R.setdefault((r['source_ref'], r['variable']), []).append((float(r['horizon_q']) - 1, float(r['value'])))
    return R
csvs = sys.argv[1:]; runs = [load(f) for f in csvs]
print('%-12s %-14s %-11s %s' % ('paper', 'shock', 'var', ''.join('%14s' % f.split('/')[-1][14:28] for f in csvs)))
ctrl = 0.0
for f in G['figures']:
    h = f['hmax']; P = {p['var']: p for p in f['panels']}
    for v in ('consumption', 'gdp'):
        if v not in P or not P[v].get('auspac'): continue
        pt, pv = ext(list(P[v]['paper'].values())[0], h); gt, gv = ext(P[v]['auspac'], h)
        cells = []
        for R in runs:
            a = R.get((f['arm'], v))
            if not a: cells.append('%14s' % 'n/a'); continue
            at, av = ext(a, h); cells.append('%8.2f(%+.2f)' % (av/pv, av))
        if runs[0].get((f['arm'], v)): ctrl = max(ctrl, abs(ext(runs[0][(f['arm'], v)], h)[1] - gv))
        print('%-12s %-14s %-11s %s   paper %+.3f' % (f['model'], f['shock'][:14], v, ''.join(cells), pv))
print('CONTROL first CSV vs glance_irfs.json auspac peaks: max|diff| %.1e (meaningful only when the first CSV is the live run)' % ctrl)

#!/usr/bin/env python3
"""summarise_overlays.py -- per paper figure, the peak (max |.| over the paper's horizon, capped at 40 q) of a few headline variables:
the paper's variants beside the twin's regimes, from the same CSVs the overlays are drawn from. Prints a Markdown table."""
import csv, os, sys
from collections import defaultdict
HERE = os.path.dirname(os.path.abspath(__file__))
paper = list(csv.DictReader(open(os.path.join(HERE, '..', 'comparator_irfs_2026-09-26', 'all_models.csv'), encoding='utf-8')))
twin = list(csv.DictReader(open(os.path.join(HERE, 'auspac_ddform.csv'), encoding='utf-8')))
amap = list(csv.DictReader(open(os.path.join(HERE, 'twin_arm_map.csv'), encoding='utf-8')))
HEAD = [('gdp', 'pct_dev_level'), ('inflation_cpi', 'pct_yoy_pp'), ('inflation_cpi', 'pp_ann'), ('consumption', 'pct_dev_level'),
        ('policy_rate', 'pp_ann'), ('long_rate_10y', 'pp_ann'), ('exchange_rate', 'pct_dev_level'), ('unemployment_rate', 'pp'), ('employment', 'pct_dev_level')]
def peak(pts, hmax=40):
    pts = [(h, v) for h, v in pts if h <= hmax]
    if not pts: return None
    h, v = max(pts, key=lambda p: abs(p[1])); return '%+.2f@%d' % (v, h)
tw = defaultdict(list)
for r in twin: tw[(r['source_ref'], r['variant'], r['variable'], r['unit'])].append((float(r['h']), float(r['value'])))
arm_shock = {r['source_ref']: r['shock'] for r in twin}
print('| paper figure | shock | variable | paper variants: peak@h | twin R0 | twin HY | twin MCE |')
print('|---|---|---|---|---|---|---|')
for m in amap:
    if m['arm_id'] not in arm_shock: continue
    shock = (m.get('paper_shock') or '').strip() or arm_shock[m['arm_id']]
    prow = [r for r in paper if r['model'] == m['model'] and r['source_ref'].startswith(m['source_ref_prefix']) and r['shock'] == shock and r['variant'] in m['paper_variants'].split(';')]
    if not prow: continue
    for var, unit in HEAD:
        pv = defaultdict(list)
        for r in prow:
            if r['variable'] == var and r['unit'] == unit: pv[r['variant']].append((float(r['h']), float(r['value'])))
        if not pv: continue
        ptxt = '; '.join('%s %s' % (v[:28], peak(p)) for v, p in pv.items())
        cells = []
        for reg in ('R0', 'HY', 'MCE'):
            cells.append(peak(tw.get((m['arm_id'], reg, var, unit), [])) or ('' if reg not in m['twin_regimes'].split(';') else 'n/a'))
        print('| %s %s | %s (%s) | %s [%s] | %s | %s | %s | %s |' % (m['model'], m['source_ref_prefix'], shock, m['arm_id'], var, unit, ptxt, *cells))

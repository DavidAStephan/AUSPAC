#!/usr/bin/env python3
"""summarise_overlays.py -- per paper figure, the LEAD LOBE, the TROUGH and the PEAK (over the paper's horizon, capped at 40 q) of a few
headline variables: the paper's variants beside the auspac's regimes, from the same CSVs the overlays are drawn from. Prints a Markdown
table. Usage: summarise_overlays.py [--auspac <csv in this folder>] (default auspac_ddform.csv).

[superseded 2026-09-29, row MW1.1, register §1.-701] The first version printed only max |.|, the larger lobe of a two-lobed path, so
an oscillating response was summarised by whichever lobe happened to be larger (costpush_1pct_ruleoff: "+0.17" in R0/HY, "-0.14" in
MCE, although every regime falls first and overshoots). Each cell now reads `lead <v>@h | min <v>@h | max <v>@h`: the lead lobe is the
first run of same-signed values that starts where |v| first reaches 10 % of the path's max |v| (the R58b/R77 lead-lobe convention),
reported at its own extremum; min and max are the window's extremes. h is quarters since impact (0 = impact).
ROW MW1.2 (R149): where twin_arm_map.csv names a `neer_arm` with rows, the auspac columns read that NOMINAL-held arm and the `auspac FX`
column says `nominal`; otherwise `real` (AU_S_GAP held) or `endo`. The paper's own convention is `fx_held` in the map.
IR1/R164 (2026-10-06): where the map names a `neerw_arm` with rows, the auspac columns read that WINDOW-held arm (nominal rate held over
the paper's window only, then released; R161 option (a), made the convention by R164); `auspac FX` then reads `nominal (window)`.
FR-BDF's "GDP deflator" is matched to the auspac's `inflation_va` (AUSPACVAR, as in overlay_irfs.py)."""
import csv, os, sys
from collections import defaultdict
HERE = os.path.dirname(os.path.abspath(__file__))
paper = list(csv.DictReader(open(os.path.join(HERE, '..', '..', 'comparators/comparator_irfs_2026-09-26', 'all_models.csv'), encoding='utf-8')))
AUSPAC = sys.argv[sys.argv.index('--auspac') + 1] if '--auspac' in sys.argv else 'auspac_ddform.csv'
auspac = list(csv.DictReader(open(os.path.join(HERE, AUSPAC), encoding='utf-8')))
amap = list(csv.DictReader(open(os.path.join(HERE, 'twin_arm_map.csv'), encoding='utf-8')))
HEAD = [('gdp', 'pct_dev_level'), ('inflation_cpi', 'pct_yoy_pp'), ('inflation_cpi', 'pp_ann'), ('consumption', 'pct_dev_level'),
        ('policy_rate', 'pp_ann'), ('long_rate_10y', 'pp_ann'), ('exchange_rate', 'pct_dev_level'), ('unemployment_rate', 'pp'), ('employment', 'pct_dev_level')]
def lobes(pts, hmax=40):
    pts = sorted((h, v) for h, v in pts if h <= hmax)
    if not pts: return None
    big = max(abs(v) for _, v in pts)
    if big == 0: return 'flat 0'
    i0 = next(i for i, (_, v) in enumerate(pts) if abs(v) >= 0.1 * big)
    sg = 1 if pts[i0][1] > 0 else -1
    run = []
    for h, v in pts[i0:]:
        if v * sg <= 0: break
        run.append((h, v))
    hl, vl = max(run, key=lambda p: sg * p[1])
    hn, vn = min(pts, key=lambda p: p[1]); hx, vx = max(pts, key=lambda p: p[1])
    return 'lead %+.2f@%d \\| min %+.2f@%d \\| max %+.2f@%d' % (vl, hl, vn, hn, vx, hx)
tw = defaultdict(list)
for r in auspac: tw[(r['source_ref'], r['variant'], r['variable'], r['unit'])].append((float(r['h']), float(r['value'])))
arm_shock = {r['source_ref']: r['shock'] for r in auspac}
arm_def = {r['source_ref']: r['shock_definition'] for r in auspac}
AUSPACVAR = {('FR-BDF-2019', 'inflation_gdp_deflator'): 'inflation_va', ('FR-BDF-2026', 'inflation_gdp_deflator'): 'inflation_va'}
print('| paper figure | shock | variable | paper FX | auspac FX | paper variants: lead / min / max | auspac R0 | auspac HY | auspac MCE |')
print('|---|---|---|---|---|---|---|---|---|')
auspac_arms = {k[0] for k in tw}
for m in amap:
    if m['arm_id'] not in arm_shock: continue
    arm = m['neer_arm'] if m.get('neer_arm') and m['neer_arm'] in auspac_arms else m['arm_id']
    if m.get('neerw_arm') and m['neerw_arm'] in auspac_arms: arm = m['neerw_arm']   # R164: the window-held arm is the nominal-held line
    adef = arm_def.get(arm, '').lower()
    tfx = 'nominal (window)' if arm.endswith('_neerw') else 'nominal' if arm.endswith('_neer') else ('real' if ('exchange rate held fixed' in adef or 'exogenised' in adef or 'exchange rate exogen' in adef) else 'endo')
    pfx = (m.get('fx_held') or '').split(' [')[0]
    shock = (m.get('paper_shock') or '').strip() or arm_shock[m['arm_id']]
    prow = [r for r in paper if r['model'] == m['model'] and r['source_ref'].startswith(m['source_ref_prefix']) and r['shock'] == shock and r['variant'] in m['paper_variants'].split(';')]
    if not prow: continue
    for var, unit in HEAD:
        pv = defaultdict(list)
        for r in prow:
            if r['variable'] == var and r['unit'] == unit: pv[r['variant']].append((float(r['h']), float(r['value'])))
        if not pv: continue
        ptxt = '; '.join('%s %s' % (v[:28], lobes(p)) for v, p in pv.items())
        cells = []
        tvar = AUSPACVAR.get((m['model'], var), var)
        warm = m.get('neerw_arm', '') if m.get('neerw_arm', '') in auspac_arms else ''
        for a_ in (arm,):
            for reg in ('R0', 'HY', 'MCE'):
                if not a_: cells.append(''); continue
                cells.append(lobes(tw.get((a_, reg, tvar, unit), [])) or ('' if reg not in m['auspac_regimes'].split(';') else 'n/a'))
        print('| %s %s | %s (%s) | %s [%s] | %s | %s | %s | %s | %s | %s |' % (m['model'], m['source_ref_prefix'], shock, arm, var, unit, pfx, tfx, ptxt, *cells))

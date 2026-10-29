#!/usr/bin/env python3
"""glance_irfs.py -- the standard-shock IRF data for the "AUSPAC at a Glance" page (make_model_glance.py): for each curated paper figure
(ECB-BASE, FR-BDF 2019, FR-BDF 2026), the paper's own digitised lines and the dd-form AUSPAC's matched arm in regime R0 (belief-VAR
expectations), one panel per variable both carry, in the paper's unit. The pairing is overlay_irfs.py's, applied the same way:
twin_arm_map.csv names the arm; where it names a window-held nominal-FX arm (`neerw_arm`) that arm is the main line (R164); the paper
variants are the map row's own; FR-BDF's GDP-deflator panels are matched to `inflation_va` (IR1.4). Nothing is rescaled.
Inputs: ../comparator_irfs_2026-09-26/all_models.csv, auspac_ddform.csv (the last full comparator re-run), twin_arm_map.csv,
comparator_arms_report.txt (the model stamp). Output: glance_irfs.json beside this script.
Usage: python3 glance_irfs.py [--out out.json] [--auspac csv] [--report txt]"""
import csv, json, os, re, sys
from collections import OrderedDict

HERE = os.path.dirname(os.path.abspath(__file__))
PAPER = os.path.join(HERE, '..', 'comparator_irfs_2026-09-26', 'all_models.csv')
AUSPAC = os.path.join(HERE, 'auspac_ddform.csv')
MAP = os.path.join(HERE, 'twin_arm_map.csv')
REPORT = os.path.join(HERE, 'comparator_arms_report.txt')
def _arg(k, d):
    return sys.argv[sys.argv.index(k) + 1] if k in sys.argv else d
# --auspac / --report: an R0-only re-run for the page (glance_r0/, never merged into the phase-close set); defaults = the last full re-run
AUSPAC = _arg('--auspac', AUSPAC); REPORT = _arg('--report', REPORT)
OUT = _arg('--out', os.path.join(HERE, 'glance_irfs.json'))
AUSPACVAR = {('FR-BDF-2019', 'inflation_gdp_deflator'): 'inflation_va', ('FR-BDF-2026', 'inflation_gdp_deflator'): 'inflation_va'}
# (shock group, model, figure prefix, arm) -- the standard shocks, in reading order; the arm picks the map row when a figure has several
CURATED = [
    ('Monetary policy', 'ECB-BASE', 'Fig D.3', None), ('Monetary policy', 'FR-BDF-2019', 'Fig 5.2.1', None),
    ('Monetary policy', 'FR-BDF-2026', 'Fig 4.1.1', None),
    ('Term premium', 'ECB-BASE', 'Fig D.7', None), ('Term premium', 'FR-BDF-2019', 'Fig 5.2.2', None),
    ('Term premium', 'FR-BDF-2026', 'Fig 4.2.1', 'tp_100bp_rho091_ruleoff'),
    ('Foreign demand', 'ECB-BASE', 'Fig D.8', None), ('Foreign demand', 'FR-BDF-2019', 'Fig 5.2.3', None),
    ('Foreign demand', 'FR-BDF-2026', 'Fig 4.6.1', None),
    ('Government spending', 'FR-BDF-2019', 'Fig 5.2.4', None), ('Government spending', 'FR-BDF-2026', 'Fig 4.4.1', None),
    ('Exchange rate', 'FR-BDF-2026', 'Fig 4.3.1', None),
    ('Oil price', 'FR-BDF-2019', 'Fig 5.2.5', None), ('Oil price', 'FR-BDF-2026', 'Fig 4.7.1', None),
    ('Cost push', 'ECB-BASE', 'Fig D.9', None), ('Cost push', 'FR-BDF-2019', 'Fig 5.2.6', None),
    ('Productivity', 'FR-BDF-2019', 'Fig 5.2.7', None),
]
VLAB = {'gdp': 'GDP', 'consumption': 'Consumption', 'investment': 'Investment', 'business_investment': 'Business investment',
        'housing_investment': 'Dwelling investment', 'exports': 'Exports', 'imports': 'Imports', 'employment': 'Employment',
        'unemployment_rate': 'Unemployment rate', 'inflation_cpi': 'CPI inflation', 'inflation_hicp': 'HICP inflation',
        'inflation_gdp_deflator': 'Value-added price inflation', 'policy_rate': 'Policy rate', 'long_rate_10y': '10-year rate',
        'exchange_rate': 'Exchange rate', 'real_exchange_rate': 'Real exchange rate', 'wages': 'Wages', 'real_wage': 'Real wage',
        'potential_output': 'Potential output', 'output_gap': 'Output gap', 'inflation_core': 'Core inflation'}
ULAB = {'pct_dev_level': '% deviation', 'pct_yoy_pp': 'pp, year-ended', 'pp_ann': 'pp, annualised', 'pp': 'pp', 'pct_qoq_ann_pp': 'pp, q/q annualised'}


def main():
    paper = list(csv.DictReader(open(PAPER, encoding='utf-8')))
    auspac = list(csv.DictReader(open(AUSPAC, encoding='utf-8')))
    amap = list(csv.DictReader(open(MAP, encoding='utf-8')))
    stamp = re.search(r'model sha1 ([0-9a-f]{12})[0-9a-f]* \| T', open(REPORT, encoding='utf-8').read())
    by_arm = {}
    for r in auspac: by_arm.setdefault(r['source_ref'], []).append(r)
    figs = []
    for grp, model, prefix, want in CURATED:
        rows = [m for m in amap if m['model'] == model and m['source_ref_prefix'].startswith(prefix + ' ') and 'R0' in m['auspac_regimes'].split(';')
                and (want is None or m['arm_id'] == want)]
        if len(rows) != 1:
            raise SystemExit('glance_irfs: %s %s matched %d map rows (want 1)' % (model, prefix, len(rows)))
        m = rows[0]; arm = m['arm_id']; held = False
        if m.get('neerw_arm') and m['neerw_arm'] in by_arm: arm = m['neerw_arm']; held = True
        elif m.get('neer_arm') and m['neer_arm'] in by_arm: arm = m['neer_arm']; held = True
        assert arm in by_arm, 'glance_irfs: no auspac rows for %s' % arm
        shock = (m.get('paper_shock') or '').strip() or by_arm[arm][0]['shock']
        variants = [v for v in m['paper_variants'].split(';') if v]
        prow = [r for r in paper if r['model'] == model and r['source_ref'].startswith(m['source_ref_prefix']) and r['shock'] == shock
                and r['variant'] in variants]
        assert prow, 'glance_irfs: no paper rows for %s %s %s' % (model, prefix, shock)
        hmax = min(40.0, max(float(r['h']) for r in prow))
        trows = [r for r in by_arm[arm] if r['variant'] == 'R0']
        thave = {(r['variable'], r['unit']) for r in trows}
        panels = []
        for r in prow:
            k = (r['variable'], r['unit'])
            if k in [p[:2] for p in panels]: continue
            tv = AUSPACVAR.get((model, k[0]), k[0])
            if (tv, k[1]) in thave: panels.append((k[0], k[1], tv))
        out_p = []
        for var, unit, tv in panels:
            pl = OrderedDict()
            for v in variants:
                pts = sorted((float(r['h']), round(float(r['value']), 4)) for r in prow if r['variable'] == var and r['unit'] == unit
                             and r['variant'] == v and float(r['h']) <= hmax)
                if pts: pl[v] = pts
            ap = sorted((float(r['h']), round(float(r['value']), 4)) for r in trows if r['variable'] == tv and r['unit'] == unit and float(r['h']) <= hmax)
            out_p.append(dict(var=var, label=VLAB.get(var, var.replace('_', ' ').capitalize()) + (' (AUSPAC: non-mining VA price)' if tv != var else ''),
                              unit=ULAB.get(unit, unit), paper=pl, auspac=ap))
        figs.append(dict(group=grp, model=model, fig=m['source_ref_prefix'], shock=shock,
                         paper_def=sorted({r['shock_definition'] for r in prow})[0], auspac_def=by_arm[arm][0]['shock_definition'],
                         arm=arm, fx_held=held, fx_note=m.get('fx_held', ''), hmax=hmax, panels=out_p))
    json.dump(dict(model=stamp.group(1) if stamp else '', source='research/comparators/comparator_overlays_2026-09-29 (%s)' % os.path.relpath(AUSPAC, HERE),
                   figures=figs), open(OUT, 'w', encoding='utf-8'), separators=(',', ':'))
    print('glance_irfs: %d figures, %d panels, model %s -> %s' % (len(figs), sum(len(f['panels']) for f in figs), stamp.group(1) if stamp else '?', OUT))


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""reverify_papers_ir0.py -- IR0.4, paper side: re-derive the PAPER numbers FINDINGS.md quotes, from the digitised paper CSV
research/comparators/comparator_irfs_2026-09-26/all_models.csv (h = 0 at impact, its own `h` column). Prints every variant's value, so a range
claim ("-0.19..-0.21") is checked against the variants it summarises.

  python3 reverify_papers_ir0.py > ../evidence/ir0/reverify_papers.md
"""
import csv, collections, os

HERE = os.path.dirname(os.path.abspath(__file__))
F = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', 'comparators/comparator_irfs_2026-09-26', 'all_models.csv'))
P = collections.defaultdict(dict)   # (model, fig, variant, var, unit) -> {h: value}
for r in csv.DictReader(open(F)):
    P[(r['model'], r['source_ref'], r['variant'], r['variable'], r['unit'])][int(r['h'])] = float(r['value'])


def series(model, fig, var, unit=None):
    out = []
    for (m, f, v, va, u), s in P.items():
        if m == model and f.startswith(fig) and va == var and (unit is None or u == unit):
            out.append((v, u, s))
    return sorted(out)


ROWS = []


def show(fid, claim, model, fig, var, unit=None, hs=None, stat=None, hrange=None):
    S = series(model, fig, var, unit)
    if not S:
        ROWS.append((fid, claim, f'{model} {fig} {var}', 'NOT IN PAPER CSV')); return
    parts = []
    for v, u, s in S:
        hh = sorted(s)
        if hrange: hh = [h for h in hh if hrange[0] <= h <= hrange[1]]
        if stat == 'min':
            h = min(hh, key=lambda k: s[k]); parts.append(f'{v} [{u}] min {s[h]:+.3f}@{h}')
        elif stat == 'max':
            h = max(hh, key=lambda k: s[k]); parts.append(f'{v} [{u}] max {s[h]:+.3f}@{h}')
        else:
            parts.append(f'{v} [{u}] ' + ' '.join(f'{h}:{s[h]:+.3f}' for h in (hs or []) if h in s))
    ROWS.append((fid, claim, f'{model} {fig} {var}', '<br>'.join(parts)))


show('M1', 'REBASE Fig 8 CPI -0.19..-0.21 at Q5-7', 'ECB-REBASE', 'Fig 8 p.40', 'inflation_cpi', hs=[4, 5, 6, 7, 8])
show('M1', 'REBASE Fig 8 GDP-deflator -0.2..-0.37', 'ECB-REBASE', 'Fig 8 p.40', 'inflation_gdp_deflator', stat='min')
show('M1', 'REBASE Fig 8 policy cut -0.25..-0.29', 'ECB-REBASE', 'Fig 8 p.40', 'policy_rate', stat='min')
show('M1', 'FR-BDF 2019 5.2.7 CPI -0.07@11', 'FR-BDF-2019', 'Fig 5.2.7', 'inflation_cpi', hs=[10, 11, 12])
for m, f in [('ECB-REBASE', 'Fig 1 p.21'), ('ECB-REBASE', 'Fig 2 p.34'), ('ECB-REBASE', 'Fig 3 p.35'), ('ECB-BASE', 'Fig D.3'),
             ('FR-BDF-2026', 'Fig 4.1.1'), ('FR-BDF-2026', 'Fig 5.1.1'), ('FR-BDF-2019', 'Fig 5.2.1')]:
    show('M2', 'monetary CPI overshoot: largest +0.07 at Q31-39; ECB-BASE none; FR-BDF 2026 +0.01..+0.04', m, f, 'inflation_cpi', stat='max', hrange=(8, 40))
show('M3', 'REBASE UIP-MCE FX jump +2.45 at impact', 'ECB-REBASE', 'Fig 2 p.34', 'exchange_rate', hs=[0, 1, 4])
show('M3', 'REBASE Fig 3 FX at impact', 'ECB-REBASE', 'Fig 3 p.35', 'exchange_rate', hs=[0, 1, 4])
show('M3', 'FR-BDF 2026 MCE and Hybrid +1.48 at impact', 'FR-BDF-2026', 'Fig 5.1.1', 'exchange_rate', hs=[0, 1, 4])
show('M3', 'FR-BDF 2019 6.2.5 hybrid -3.08 at impact', 'FR-BDF-2019', 'Fig 6.2.5', 'exchange_rate', hs=[0, 1, 4])
show('M3', 'FR-BDF 2019 6.2.5 hybrid trough (for the ~5.5x peak ratio)', 'FR-BDF-2019', 'Fig 6.2.5', 'exchange_rate', stat='min')
show('M4', 'ECB-BASE D.7 FX +4.0 on impact', 'ECB-BASE', 'Fig D.7', 'exchange_rate', hs=[0, 1, 4])
show('M4', 'ECB-BASE D.7 exports -0.8', 'ECB-BASE', 'Fig D.7', 'exports', stat='min')
show('M4', 'ECB-BASE D.7 imports +0.13', 'ECB-BASE', 'Fig D.7', 'imports', stat='max')
show('M4', 'ECB-BASE D.7 GDP -0.27', 'ECB-BASE', 'Fig D.7', 'gdp', stat='min')
show('M4', 'ECB-BASE D.7 "business investment" -0.6 (the paper carries TOTAL investment)', 'ECB-BASE', 'Fig D.7', 'total_investment', stat='min')
show('M5', 'REBASE Fig 10 consumption -0.17..-0.26 long run', 'ECB-REBASE', 'Fig 10 p.42', 'consumption', hs=[20, 39])
show('M6', 'REBASE Fig 12 Hybrid GDP @39 +0.59', 'ECB-REBASE', 'Fig 12 p.44', 'gdp', hs=[0, 20, 39])
show('M8', 'FR-BDF exports +0.11..+0.26 at impact', 'FR-BDF-2019', 'Fig 5.2.3', 'exports', hs=[0, 1, 4])
show('M8', 'FR-BDF 2026 exports at impact', 'FR-BDF-2026', 'Fig 4.6.1', 'exports', hs=[0, 1, 4])
show('M8', 'REBASE "+1.06 at h=0" (Fig 14 carries no exports panel)', 'ECB-REBASE', 'Fig 14 p.46', 'gdp', hs=[0, 1, 4])
show('M10', 'REBASE Fig 5 investment -0.4..-0.65 before the Q20 move', 'ECB-REBASE', 'Fig 5 p.37', 'business_investment', stat='min', hrange=(0, 18))
show('M12/C3', 'FR-BDF 2019 5.2.6 GDP-deflator 1.0 at impact, peak 1.6', 'FR-BDF-2019', 'Fig 5.2.6', 'inflation_gdp_deflator', hs=[0, 1, 2, 3, 4])
show('M12/C3', 'FR-BDF 2019 5.2.6 GDP-deflator peak', 'FR-BDF-2019', 'Fig 5.2.6', 'inflation_gdp_deflator', stat='max')
show('C3', 'ECB-BASE D.9 GDP-deflator +1.05 pp ann. at h0', 'ECB-BASE', 'Fig D.9', 'inflation_gdp_deflator', hs=[0, 1, 2, 4])
show('C3', 'FR-BDF 2019 5.2.2 long rate 0.33 at h=5 (decay ~0.80/q)', 'FR-BDF-2019', 'Fig 5.2.2', 'long_rate_10y', hs=[0, 1, 2, 3, 4, 5, 6, 8])

print(f'# IR0.4 re-verification, paper side (generated by tools/reverify_papers_ir0.py)\n\nSource `{F}`; h = 0 at impact.\n')
print('| finding | claim | paper series | paper values (every variant) |\n|---|---|---|---|')
for r in ROWS:
    print('| ' + ' | '.join(r) + ' |')

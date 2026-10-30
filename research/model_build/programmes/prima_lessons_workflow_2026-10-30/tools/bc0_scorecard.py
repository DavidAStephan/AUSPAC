#!/usr/bin/env python3
"""bc0_scorecard.py -- Programme BC row BC0.5: AUSPAC's Prima arms (comparator_arms_probe dumps) against the digitised Prima lines
(research/comparators/comparator_irfs_2026-09-26/boc_prima.csv). R391: no band -- a cell beyond x2 of Prima either way is a WARNING.
Usage: bc0_scorecard.py <dump dir> <out.md> [--tag TEXT]. Reads every <arm>_<REG>_s1/_s0.csv present; an absent arm x regime is ABSENT (C3).
Controls C0 (class-table eps_i), C1 (GDP at Q1 = +1 % on the gdp_q1 arms), C2 (population +1 % throughout) are printed with verdicts."""
import csv, os, re, sys
import numpy as np
REPO = '/Users/davidstephan/Documents/AUSPAC'
dump, out = sys.argv[1], sys.argv[2]
tag = sys.argv[sys.argv.index('--tag') + 1] if '--tag' in sys.argv else ''
REGS = ['R0', 'MCE', 'HY']; H = 20

def load(arm, reg):
    f1, f0 = [os.path.join(dump, f'{arm}_{reg}_{w}.csv') for w in ('s1', 's0')]
    if not (os.path.isfile(f1) and os.path.isfile(f0)): return None
    def rd(f):
        with open(f) as fh:
            hd = fh.readline().strip().split(','); X = np.loadtxt(fh, delimiter=',')
        h = X[:, 0]; i0 = int(np.where(h == 0)[0][0])
        return {n: X[i0:, j] for j, n in enumerate(hd) if j > 0}, {n: X[i0 - 1, j] for j, n in enumerate(hd) if j > 0}
    s1, p1 = rd(f1); s0, p0 = rd(f0)
    par = dict(r for r in csv.reader(open(os.path.join(dump, f'{arm}_{reg}_params.csv'))) if r[0] != 'name')
    return s1, s0, p1, p0, par

def yy4(q): return np.array([q[max(0, t - 3):t + 1].sum() for t in range(len(q))])

def lines(arm, reg):
    L = load(arm, reg)
    if L is None: return None
    s1, s0, p1, p0, par = L
    d = lambda v: s1[v] - s0[v]
    dl = lambda v: 100 * (np.log(s1[v]) - np.log(s0[v]))
    dpi = np.diff(np.concatenate([[0.0], dl('AU_PQ')]))
    wen = float(par['au_cpi_w_en'])
    pop = 100 * d('AU_POP_L')
    return {
        'gdp': dl('AU_YER'), 'pop': pop,
        'inflation_cpi': yy4(dpi),
        'other_inflation_cpi_energy': yy4(d('AU_PI_AU_EN')),
        'other_inflation_cpi_ex_energy': yy4((d('AU_PI_AU') - wen * d('AU_PI_AU_EN')) / (1 - wen)),
        'other_rent_inflation': yy4(d('AU_PI_AU_RENT')),
        'consumption': dl('AU_HH_COR') - pop,                       # per person; AUSPAC consumption INCLUDES rent
        'house_prices': 100 * d('AU_PH_GAP'),
        'other_housing_stock_per_person': dl('AU_KH') - pop,
        'other_housing_investment_per_person': dl('AU_IH') - pop,
        'policy_rate': 4 * d('AU_I_GAP'),
    }

prima = {}
for r in csv.DictReader(open(f'{REPO}/research/comparators/comparator_irfs_2026-09-26/boc_prima.csv')):
    prima.setdefault((r['shock'], r['variant'], r['variable']), []).append((int(r['horizon_q']), float(r['value'])))
MAP = [  # arm, (prima shock, variant, variable), AUSPAC line, caveat
 ('mon_100bp', ('monetary', 'baseline', 'inflation_cpi'), 'inflation_cpi', ''),
 ('mon_100bp', ('monetary', 'baseline', 'consumption'), 'consumption', 'Prima excludes shelter; AUSPAC includes rent'),
 ('prima_dem_cons_1gdp', ('consumption', 'baseline', 'inflation_cpi'), 'inflation_cpi', 'per 1 % realised Q1 GDP'),
 ('prima_dem_hous_1gdp', ('other_housing_demand', 'baseline', 'inflation_cpi'), 'inflation_cpi', 'per 1 % realised Q1 GDP'),
 ('prima_dem_exp_1gdp', ('foreign_demand', 'baseline', 'inflation_cpi'), 'inflation_cpi', 'per 1 % realised Q1 GDP'),
 ('prima_en_2q', ('oil_price', '2q', 'inflation_cpi'), 'inflation_cpi', 'AUSPAC: imported fuel price'),
 ('prima_en_2q', ('oil_price', '2q', 'other_inflation_cpi_energy'), 'other_inflation_cpi_energy', ''),
 ('prima_en_2q', ('oil_price', '2q', 'other_inflation_cpi_ex_energy'), 'other_inflation_cpi_ex_energy', ''),
 ('prima_en_8q', ('oil_price', '8q', 'inflation_cpi'), 'inflation_cpi', 'AUSPAC: imported fuel price'),
 ('prima_en_8q', ('oil_price', '8q', 'other_inflation_cpi_energy'), 'other_inflation_cpi_energy', ''),
 ('prima_en_8q', ('oil_price', '8q', 'other_inflation_cpi_ex_energy'), 'other_inflation_cpi_ex_energy', ''),
 ('prima_pop_1pct', ('other_population', 'rental', 'other_rent_inflation'), 'other_rent_inflation', 'AUSPAC: the one CPI rent component'),
 ('prima_pop_1pct', ('other_population', 'baseline', 'house_prices'), 'house_prices', 'AUSPAC: real house-price gap'),
 ('prima_pop_1pct', ('other_population', 'rental', 'other_housing_stock_per_person'), 'other_housing_stock_per_person', 'AUSPAC: the TOTAL stock'),
 ('prima_pop_1pct', ('other_population', 'rental', 'other_housing_investment_per_person'), 'other_housing_investment_per_person', 'AUSPAC: TOTAL dwelling investment'),
 ('prima_pop_1pct', ('other_population', 'baseline', 'inflation_cpi'), 'inflation_cpi', ''),
]
CACHE = {}
def get(arm, reg):
    if (arm, reg) not in CACHE: CACHE[(arm, reg)] = lines(arm, reg)
    return CACHE[(arm, reg)]

o = [f'# BC0 scorecard — AUSPAC against Prima (SAP 2026-47) {tag}', '',
     'Prima lines: eye-read (boc_prima_NOTES.md). AUSPAC: comparator_arms_probe dumps. R391: no band; |ratio| > 2 or < 0.5, or a sign',
     'difference at Prima\'s peak quarter, is flagged WARNING. Ratios are AUSPAC ÷ Prima at Prima\'s peak quarter. Demand arms in MCE/HY are',
     'rescaled per 1 % of their own realised Q1 GDP (they carry R0\'s scale; a linear rescale, stated).', '']
# controls
o.append('## Controls')
ct = open(f'{REPO}/auspac/probes/class_table_report.txt').read(); seg = ct[ct.index('-- eps_i '):]
def cell(leg):
    m = re.search(leg + r'\s+\S+\s+([-+]\d+\.\d+) @Q\d+\(cert-q,auspac-q\d+\)\s+\S+\s+([-+]\d+\.\d+) @Q\d+\s.*?([-+]\d+\.\d+) @Q\d+', seg)
    return [float(m.group(i)) for i in (1, 2, 3)]
for leg, ln, src in [('consumption_pct', 'consumption_raw', 'AU_HH_COR'), ('cpi_inflation_yy_pp', 'inflation_cpi', None)]:
    cc = cell(leg)
    for k, reg in enumerate(REGS):
        L = get('mon_100bp', reg)
        if L is None: o.append(f'- C0 {leg} {reg}: ABSENT'); continue
        x = (L['consumption'] + L['pop']) if src else L[ln]
        v = x[:120][np.argmax(np.abs(x[:120]))]
        o.append(f'- C0 {leg} {reg}: dump {v:+.4f} vs class table {cc[k]:+.4f} -> {"PASS" if abs(v - cc[k]) < 2e-3 else "FAIL"}')
for arm in ('prima_dem_cons_1gdp', 'prima_dem_hous_1gdp', 'prima_dem_exp_1gdp'):
    for reg in REGS:
        L = get(arm, reg)
        if L is None: o.append(f'- C1 {arm} {reg}: ABSENT'); continue
        g = L['gdp'][0]; o.append(f'- C1 {arm} {reg}: GDP Q1 {g:+.4f} %' + (f' -> {"PASS" if abs(g - 1) < 0.005 else "FAIL"}' if reg == 'R0' else ' (reported; rescaled below)'))
for reg in REGS:
    L = get('prima_pop_1pct', reg)
    if L is None: o.append(f'- C2 {reg}: ABSENT'); continue
    e = np.max(np.abs(L['pop'][:200] - 1.0)); o.append(f'- C2 prima_pop_1pct {reg}: max|pop - 1| {e:.1e} -> {"PASS" if e < 1e-3 else "FAIL"}')
o += ['', '## Exhibits', '', '| AUSPAC arm | Prima line | regime | Prima peak | AUSPAC at that q | ratio | AUSPAC peak (Q1-20) | AUSPAC Q20 | flag | caveat |',
      '|---|---|---|---|---|---|---|---|---|---|']
nwarn = 0
for arm, key, ln, cav in MAP:
    pts = sorted(prima.get(key, []))
    if not pts: continue
    qp, vp = max(pts, key=lambda t: abs(t[1]))
    for reg in REGS:
        L = get(arm, reg)
        if L is None: o.append(f'| {arm} | {key[2]} ({key[1]}) | {reg} | {vp:+.3f} @Q{qp} | ABSENT | | | | | |'); continue
        x = L[ln].copy()
        if arm.startswith('prima_dem_'): x = x / L['gdp'][0]
        va = x[qp - 1]; r = va / vp if vp else np.nan
        ia = int(np.argmax(np.abs(x[:H]))); flag = ''
        if not np.isfinite(r) or r < 0: flag = 'WARNING sign'
        elif r > 2 or r < 0.5: flag = 'WARNING x%.1f' % r
        nwarn += bool(flag)
        o.append(f'| {arm} | {key[2]} ({key[1]}) | {reg} | {vp:+.3f} @Q{qp} | {va:+.3f} | {r:+.2f} | {x[ia]:+.3f} @Q{ia+1} | {x[H-1]:+.3f} | {flag} | {cav} |')
o += ['', f'{nwarn} WARNING cell(s).', '', '## AUSPAC paths, Q1..Q20 (the two named outputs and the rest)', '']
for arm in ('mon_100bp', 'prima_pop_1pct', 'prima_en_2q', 'prima_en_8q', 'prima_dem_cons_1gdp', 'prima_dem_hous_1gdp', 'prima_dem_exp_1gdp'):
    for reg in REGS:
        L = get(arm, reg)
        if L is None: continue
        o.append(f'**{arm} {reg}**' + ('' if not arm.startswith('prima_dem_') else ' (per 1 % realised Q1 GDP for inflation lines)'))
        sc = L['gdp'][0] if arm.startswith('prima_dem_') else 1.0
        for ln in ('inflation_cpi', 'other_rent_inflation', 'other_inflation_cpi_energy', 'other_inflation_cpi_ex_energy', 'consumption', 'house_prices',
                   'other_housing_stock_per_person', 'other_housing_investment_per_person', 'gdp', 'policy_rate'):
            x = L[ln][:H] / (sc if ln not in ('gdp',) else 1.0)
            o.append(f'    {ln:38s} ' + ' '.join(f'{v:+.3f}' for v in x[[0, 1, 3, 5, 7, 9, 11, 15, 19]]) + '   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)')
        o.append('')
open(out, 'w').write('\n'.join(o) + '\n'); print(f'BC0 SCORECARD: written {out}; {nwarn} WARNING cell(s)')

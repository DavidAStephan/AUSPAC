#!/usr/bin/env python3
"""pt_cp_decomp.py -- programme RX follow-up (2026-11-05): read the exchange-rate arm's CPI pass-through and the cost-push arms' channels on the RX1
record from comparator dumps (COMPARM_DUMP, R0 levels, shocked s1 and no-shock s0). Diagnosis only; nothing is pinned.
Usage: pt_cp_decomp.py <dumpdir>"""
import csv, sys, math
D = sys.argv[1]
def load(arm):
    out = {}
    for tag in ('s1', 's0'):
        rows = list(csv.DictReader(open(f'{D}/{arm}_R0_{tag}.csv')))
        out[tag] = {k: [float(r[k]) for r in rows] for k in rows[0]}
    return out
def dv(A, v): return [a - b for a, b in zip(A['s1'][v], A['s0'][v])]
def dl(A, v): return [100 * (math.log(a) - math.log(b)) for a, b in zip(A['s1'][v], A['s0'][v])]
def yy(x): return [sum(x[max(0, i - 3):i + 1]) for i in range(len(x))]   # year-ended sum of quarterly %/q deviations
H = [0, 1, 2, 3, 4, 6, 8, 12, 16, 20]
def row(lbl, x, f='%+8.3f'): print('  %-44s' % lbl + ''.join(f % x[h] for h in H))
def hdr(t): print('\n== ' + t + '\n  %-44s' % 'quarter (h = 0 is the shock quarter)' + ''.join('%8s' % ('h%d' % h) for h in H))

A = load('fx_10pct_8q_ruleoff_neerw')
hdr('EXCHANGE-RATE ARM (FR-BDF 2026 4.3.1: 10 % appreciation held 8q, rule off), R0 deviations')
row('nominal E_L (- = appreciation)', dv(A, 'AU_E_L'))
row('import price level P_M (%)', dv(A, 'AU_P_M_L')) if 'AU_P_M_L' in A['s1'] else None
row('non-energy import inflation PI_M_NE (%/q)', dv(A, 'AU_PI_M_NE'))
row('import inflation PI_M (%/q)', dv(A, 'AU_PI_M'))
row('consumption deflator inflation PI_C (%/q)', dv(A, 'AU_PI_C'))
row('VA price inflation 100 dlog PQ_NM (%/q)', [100 * (math.log(A['s1']['AU_PQ_NM'][i] / A['s1']['AU_PQ_NM'][i - 1]) - math.log(A['s0']['AU_PQ_NM'][i] / A['s0']['AU_PQ_NM'][i - 1])) if i else 0 for i in range(len(A['s1']['AU_PQ_NM']))])
w = {'food': 0.17, 'en': 0.07, 'rent': 0.065}; wc = 1 - sum(w.values())
cpi = dv(A, 'AU_PI_AU'); fo = dv(A, 'AU_PI_AU_FOOD'); en = dv(A, 'AU_PI_AU_EN'); re = dv(A, 'AU_PI_AU_RENT'); co = dv(A, 'AU_PI_AU_CORE')
row('CPI inflation PI_AU (%/q)', cpi)
row('  core x 0.695', [wc * x for x in co]); row('  food x 0.17', [0.17 * x for x in fo]); row('  energy x 0.07', [0.07 * x for x in en]); row('  rent x 0.065', [0.065 * x for x in re])
row('  identity check (sum - CPI)', [wc * a + 0.17 * b + 0.07 * c + 0.065 * d - e for a, b, c, d, e in zip(co, fo, en, re, cpi)], '%+8.0e')
row('CPI year-ended (pp)', yy(cpi))
row('  of which core', yy([wc * x for x in co])); row('  of which food', yy([0.17 * x for x in fo])); row('  of which energy', yy([0.07 * x for x in en]))
lvl = [sum(cpi[:i + 1]) for i in range(len(cpi))]
row('CPI LEVEL (%) (RBA: about -1 % over up to 3 years)', lvl)
pc = dv(A, 'AU_PI_C'); pm = dv(A, 'AU_PI_M')
row('PI_C share from imports: 0.34*0.216*PI_M (%/q)', [0.3391 * 0.2162 * x for x in pm])
for v, l in [('AU_YER', 'GDP %'), ('AU_X', 'exports %'), ('AU_M', 'imports %'), ('AU_HH_COR', 'consumption %')]:
    row(l, dl(A, v))
row('unemployment gap (pp)', dv(A, 'AU_U_GAP')) if 'AU_U_GAP' in A['s1'] else None
row('wage inflation PIW gap (%/q)', dv(A, 'AU_PIW_GAP')) if 'AU_PIW_GAP' in A['s1'] else None

for arm, t in [('costpush_gdpd1pp_fiscfix', 'COST PUSH, ECB-BASE D.9 arm (GDP deflator +1 pp, rule ON, FX endogenous)'),
               ('costpush_1pct_ruleoff_neerw', 'COST PUSH, FR-BDF 2019 5.2.6 arm (rule off, NEER pinned)')]:
    A = load(arm); hdr(t)
    for v, l in [('AU_YER', 'GDP %'), ('AU_HH_COR', 'consumption %'), ('AU_IB_NM', 'non-mining business investment %'), ('AU_IH', 'dwelling investment %'),
                 ('AU_X', 'exports %'), ('AU_M', 'imports %')]:
        row(l, dl(A, v))
    for v, l in [('AU_I_GAP', 'policy rate gap (%/q)'), ('AU_I10Y_GAP', '10y gap (%/q)'), ('AU_E_L', 'nominal E_L (+ = depreciation)'),
                 ('AU_RER_PQ_GAP', 'PPP real rate x100 (+ = depreciation)'), ('AU_S_GAP', 'S_GAP'), ('AU_PI_AU', 'CPI inflation (%/q)'),
                 ('AU_PI_C', 'consumption deflator inflation'), ('AU_U_GAP', 'unemployment gap (pp)'), ('AU_PIW_GAP', 'wage inflation gap')]:
        if v in A['s1']:
            x = dv(A, v); row(l, [100 * y for y in x] if v == 'AU_RER_PQ_GAP' else x)
    for v, l in [('AU_YH_DIS_REP', 'real disposable income (rep) %'), ('AU_RW_L', 'real wage level'), ('AU_WT_H_REAL_GAP', 'real after-tax wage gap')]:
        if v in A['s1']:
            try: row(l, dl(A, v))
            except ValueError: row(l + ' (diff)', dv(A, v))

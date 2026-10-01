#!/usr/bin/env python3
"""decomp.py -- P3 shock decomposition statistics (PREREG §13), MATLAB-free, from hist_decomp.m's decomp_vS.csv.
v(S) = the outcome with the residual groups in S switched on. One-at-a-time: v({g}) - v({}). Shapley: phi_g = sum over S not containing g of
|S|!(n-|S|-1)!/n! [v(S+g) - v(S)]. Total = v(all) - v({}) = data - the no-residual path. Interaction remainder = total - sum one-at-a-time.
Shapley sums to the total exactly (efficiency); the report checks it."""
import csv, math, os, sys
GR = ['demand', 'supply', 'foreign', 'commodity', 'policy', 'fiscal', 'beliefs']
d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'results', 'decomp')
rows = list(csv.reader(open(os.path.join(d, 'decomp_vS.csv'))))
mean_base = 'base mode (switched-off residuals): mean' in open(os.path.join(d, 'decomp_walls.txt')).read()
BL = 'base path (residuals at pre-window means)' if mean_base else 'no-residual path'
qs = rows[0][2:]; V = {}; DATA = {}
for r in rows[1:]:
    vals = [float(x) for x in r[2:]]
    if r[0] == 'data': DATA[r[1]] = vals
    else: V[(int(r[0]), r[1])] = vals
n = 7; full = 127
w = {s: math.factorial(s) * math.factorial(n - s - 1) / math.factorial(n) for s in range(n)}
L = [('# POST-HOC SENSITIVITY (NOT pre-registered): switched-off residuals held at their pre-window means\n' if mean_base else '') + '# Historical shock decomposition, 2019Q1–2026Q2 (PREREG §13; R0, record launch)\n',
     'Written by `tools/decomp.py` from `decomp_vS.csv` (`tools/hist_decomp.m`); nothing typed. Contributions are in the variable\'s units '
     '(pp of year-ended growth/inflation; pp of the unemployment rate) and are deviations from the NO-RESIDUAL path (initial conditions at 2018Q4 '
     'and every non-residual exogenous driver at its data path). Groups: `P3_GROUPS.txt`.\n']
out = [['var', 'quarter', 'data', 'base_no_residuals'] + [f'shapley_{g}' for g in GR] + [f'oaat_{g}' for g in GR] + ['interaction_remainder']]
for var in ('CPI_YE', 'GDP_YE', 'U'):
    base, top = V[(0, var)], V[(full, var)]
    sh = {g: [0.0] * len(qs) for g in GR}; oa = {}
    for gi, g in enumerate(GR):
        b = 1 << gi
        oa[g] = [V[(b, var)][t] - base[t] for t in range(len(qs))]
        for S in range(128):
            if S & b: continue
            k = bin(S).count('1')
            for t in range(len(qs)): sh[g][t] += w[k] * (V[(S | b, var)][t] - V[(S, var)][t])
    tot = [top[t] - base[t] for t in range(len(qs))]
    eff = max(abs(sum(sh[g][t] for g in GR) - tot[t]) for t in range(len(qs)))
    rem = [tot[t] - sum(oa[g][t] for g in GR) for t in range(len(qs))]
    dfit = max(abs(top[t] - DATA[var][t]) for t in range(len(qs)))
    for t, q in enumerate(qs):
        out.append([var, q, DATA[var][t], base[t]] + [sh[g][t] for g in GR] + [oa[g][t] for g in GR] + [rem[t]])
    L.append(f'\n## {var}\n\nAll-on reproduces the data to {dfit:.1e}; Shapley efficiency error {eff:.1e}; max |interaction remainder| '
             f'{max(abs(x) for x in rem):.3f}.\n')
    per = [('2019', '2019Q1', '2019Q4'), ('2020–21', '2020Q1', '2021Q4'), ('2022–23', '2022Q1', '2023Q4'), ('2024–26Q2', '2024Q1', qs[-1])]
    L.append(f'| period | data | {BL} | ' + ' | '.join(GR) + ' | remainder (1-at-a-time) |')
    L.append('|---' * (len(GR) + 4) + '|')
    for nm, a, b in per:
        ix = [t for t, q in enumerate(qs) if a <= q <= b]
        m = lambda xs: sum(xs[t] for t in ix) / len(ix)
        L.append(f'| {nm} | {m(DATA[var]):+.2f} | {m(base):+.2f} | ' + ' | '.join(f'{m(sh[g]):+.2f}' for g in GR) + f' | {m(rem):+.2f} |')
    L.append('\nShapley contributions, period means. One-at-a-time contributions are in `decomp_contributions.csv`.')
with open(os.path.join(d, 'decomp_contributions.csv'), 'w', newline='') as f: csv.writer(f).writerows(out)
open(os.path.join(d, 'DECOMP.md'), 'w').write('\n'.join(L) + '\n'); print('\n'.join(L))

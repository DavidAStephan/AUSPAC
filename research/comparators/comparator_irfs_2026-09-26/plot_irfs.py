#!/usr/bin/env python3
"""plot_irfs.py -- one chart per shock: a panel per variable, one line per model x variant, from all_models.csv.

Usage:
  python3 research/comparators/comparator_irfs_2026-09-26/plot_irfs.py monetary gdp inflation_cpi policy_rate
  python3 research/comparators/comparator_irfs_2026-09-26/plot_irfs.py gov_spending gdp consumption --models ECB-BASE,ECB-REBASE,ECB-MC,FR-BDF-2019,FR-BDF-2026
  a variable may carry a unit: inflation_cpi:pct_yoy_pp (papers publish y/y and q/q-annualised inflation -- different measures)
  options: --models A,B   --variants baseline,MCE   --out file.png   --horizon 40
Writes <shock>.png beside this script unless --out is given. Digitised lines are drawn dashed-free but marked (d) in the legend;
lines with different units on one panel are refused (they are not comparable), and so is a panel mixing shock sizes silently --
the legend carries each line's shock_definition so the normalisation is always visible.
"""
import argparse, csv, os, sys
from collections import defaultdict
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('shock'); ap.add_argument('variables', nargs='+')
    ap.add_argument('--models'); ap.add_argument('--variants'); ap.add_argument('--out'); ap.add_argument('--horizon', type=float, default=40)
    a = ap.parse_args()
    rows = list(csv.DictReader(open(os.path.join(HERE, 'all_models.csv'), encoding='utf-8')))
    keepm = set(a.models.split(',')) if a.models else None
    keepv = set(a.variants.split(',')) if a.variants else None
    rows = [r for r in rows if r['shock'] == a.shock and (keepm is None or r['model'] in keepm)
            and (keepv is None or r['variant'] in keepv) and float(r['h']) <= a.horizon]
    if not rows: sys.exit('no rows for shock %r with those filters' % a.shock)
    fig, axes = plt.subplots(1, len(a.variables), figsize=(4.6 * len(a.variables), 3.8), squeeze=False)
    keys = sorted({(r['model'], r['variant']) for r in rows})   # one colour per model x variant, the SAME on every panel
    cmap = plt.get_cmap('tab20' if len(keys) > 10 else 'tab10')
    colour = {k: cmap(i % cmap.N) for i, k in enumerate(keys)}
    for ax, var in zip(axes[0], a.variables):
        var, _, want_unit = var.partition(':')   # `variable:unit` picks one unit where papers publish different measures
        lines = defaultdict(list)
        for r in rows:
            if r['variable'] == var and (not want_unit or r['unit'] == want_unit):
                lines[(r['model'], r['variant'], r['unit'], r['method'] == 'digitised', r['shock_definition'][:40])].append(
                    (float(r['h']), float(r['value'])))
        units = {k[2] for k in lines}
        if len(units) > 1:
            ax.set_title('%s: MIXED UNITS %s -- not drawn' % (var, sorted(units)), fontsize=8); continue
        for (m, v, u, dig, sd), pts in sorted(lines.items()):
            pts.sort(); lab = '%s%s%s' % (m, '' if v in ('', 'baseline') else ' [%s]' % v, ' (d)' if dig else '')
            ax.plot([p[0] for p in pts], [p[1] for p in pts], marker='.', ms=3, lw=1.3, label=lab, color=colour[(m, v)])
        ax.axhline(0, color='k', lw=0.6); ax.set_title(var + (' [%s]' % want_unit if want_unit else '')); ax.set_xlabel('quarters since impact (0 = impact)')
        ax.set_ylabel(next(iter(units)) if units else ''); ax.legend(fontsize=6)
    fig.suptitle('%s shock -- comparator models ((d) = digitised from the paper\'s chart)' % a.shock, fontsize=10)
    fig.tight_layout()
    out = a.out or os.path.join(HERE, '%s.png' % a.shock)
    fig.savefig(out, dpi=130); print('wrote', out)


if __name__ == '__main__':
    main()

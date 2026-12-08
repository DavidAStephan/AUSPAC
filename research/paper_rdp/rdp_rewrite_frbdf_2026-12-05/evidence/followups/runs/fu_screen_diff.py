#!/usr/bin/env python3
"""fu_screen_diff.py <null r0_screen.txt> <variant r0_screen.txt>: max |difference| of the R0 screen's peak values (and their second value) cell by
cell, with the five largest, for the Tier D panels (class_table_probe.m CT_REGIMES=R0 dump lines 'R0SCREEN | arm | leg | val | q | val2 | q2')."""
import sys, re
def rd(p):
    d = {}
    for ln in open(p):
        if ln.startswith('R0SCREEN'):
            f = [x.strip() for x in ln.split('|')]
            d[(f[1], f[2])] = (float(f[3]), int(f[4]), float(f[5]), int(f[6]))
    return d
a, b = rd(sys.argv[1]), rd(sys.argv[2]); rows = []
for k in a:
    if k in b: rows.append((abs(b[k][0] - a[k][0]), k, a[k], b[k]))
rows.sort(reverse=True)
print(f'{len(rows)} cells; max |peak difference| {rows[0][0]:.3e}')
for d, k, x, y in rows[:6]: print(f'  {k[0]:14s} {k[1]:28s} null {x[0]:+.6f} @{x[1]}  variant {y[0]:+.6f} @{y[1]}  |d| {d:.2e}')
same = [r for r in rows if r[1] != ('eps_wdr', 'dwelling_investment_pct')]
print(f'excluding the eps_wdr dwelling lobe swap: max |peak difference| {same[0][0]:.3e} ({same[0][1][0]} {same[0][1][1]})')

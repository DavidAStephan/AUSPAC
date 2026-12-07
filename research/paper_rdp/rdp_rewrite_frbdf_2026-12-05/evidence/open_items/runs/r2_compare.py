#!/usr/bin/env python3
"""r2_compare.py -- open item R2: the clone's Tier D R0 screen (logs/OIR2_CLONE_r0_screen.txt) against the record's class table
(auspac/probes/class_table_report.txt, R0 column, 4 decimals) on the paper's headline cells, and across all 208 R0 screen cells."""
import re
rec = open('/Users/davidstephan/Documents/AUSPAC/auspac/probes/class_table_report.txt').read()
scr = {}
for ln in open('logs/OIR2_CLONE_r0_screen.txt'):
    if ln.startswith('R0SCREEN |'):
        f = [x.strip() for x in ln.split('|')]; scr[(f[1], f[2])] = (float(f[3]), int(f[4]))
blocks = re.split(r'(?m)^-- (eps_\w+(?: [AB])?) \(', rec)
R = {}
for i in range(1, len(blocks), 2):
    cert = blocks[i].split()[0]
    for ln in blocks[i+1].splitlines():
        m = re.match(r'\s+(\w+_(?:pct|pp))\s+\S.*?\s([-+]\d+\.\d+) @Q(\d+)', ln)
        if m and (cert, m.group(1)) not in R: R[(cert, m.group(1))] = (float(m.group(2)), int(m.group(3)))
print('| shock | leg | record R0 (class_table_report) | clone R0 (Tier D screen) | abs diff |'); print('|---|---|---|---|---|')
mx = 0; n = 0
for (c, l), (v, q) in sorted(R.items()):
    if (c, l) in scr:
        d = abs(scr[(c, l)][0] - v); n += 1; mx = max(mx, d)
        if c in ('eps_i', 'eps_s', 'eps_tot_perm') and l in ('gdp_pct', 'unemployment_rate_pp', 'cpi_inflation_yy_pp', 'real_exchange_rate_pct'):
            print(f'| {c} | {l} | {v:+.4f} @Q{q} | {scr[(c,l)][0]:+.6f} @Q{scr[(c,l)][1]} | {d:.1e} |')
print(f'\nmatched cells {n}; max |clone - record| = {mx:.2e} (the record prints 4 decimals, so <= 5e-5 is equality to print precision)')

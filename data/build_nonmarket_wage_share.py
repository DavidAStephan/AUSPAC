#!/usr/bin/env python3
"""build_nonmarket_wage_share.py -- programme DF item 2 (ruling R427, register §1.-1158): the non-market wage share, compensation of employees over
current-price gross value added for the model's non-market group (ABS industries O + P + Q, build_industry_deflators_q.py's partition), by financial
year, from RAW ABS 5204 (data/abs_rba/abs_5204_compensation.xlsx, abs_5204_gva_by_industry.xlsx). prices.m reads it for au_alpha_pg, the wage
elasticity of the non-market VA deflator (FR-BDF eq 92 calibrates that elasticity to the public wage share; FR-BDF's 0.54 is France's share of
government SPENDING, AU_P_QG_L is a VALUE-ADDED price). Columns found by exact descriptor, one hit required. Writes data/au_nonmarket_wage_share_fy.csv
(fy = the June year). Token 'NONMARKET WAGE SHARE: DONE'."""
import csv, datetime, pathlib, sys
import openpyxl
HERE = pathlib.Path(__file__).resolve().parent; RAW = HERE / 'abs_rba'; OUT = HERE / 'au_nonmarket_wage_share_fy.csv'
IND = [('Public administration and safety', 'O'), ('Education and training', 'P'), ('Health care and social assistance', 'Q')]
def cols(f, want):
    rows = list(openpyxl.load_workbook(RAW / f, read_only=True, data_only=True)['Data1'].iter_rows(values_only=True))
    t = rows[0]; body = [r for r in rows if r and isinstance(r[0], datetime.datetime)]
    out = []
    for w in want:
        j = [j for j in range(1, len(t)) if t[j] and str(t[j]).strip() == w]
        if len(j) != 1: sys.exit(f'build_nonmarket_wage_share: {len(j)} columns match {w!r} in {f} (need exactly 1)')
        out.append({r[0].year: float(r[j[0]]) for r in body if r[j[0]] not in (None, '')})
    return out
C = cols('abs_5204_compensation.xlsx', ['Compensation of employees ;  %s ;' % i for i, _ in IND])
G = cols('abs_5204_gva_by_industry.xlsx', ['%s (%s) ;  Current prices ;' % (i, c) for i, c in IND])
yrs = sorted(set.intersection(*[set(d) for d in C + G]))
with open(OUT, 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['fy', 'coe_opq', 'gva_opq', 'share'])
    for y in yrs:
        c, g = sum(d[y] for d in C), sum(d[y] for d in G); w.writerow([y, '%.1f' % c, '%.1f' % g, '%.6f' % (c/g)])
print('NONMARKET WAGE SHARE: DONE -- FY%d..FY%d, %d years -> %s' % (yrs[0], yrs[-1], len(yrs), OUT.name))

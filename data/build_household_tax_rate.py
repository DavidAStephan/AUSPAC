#!/usr/bin/env python3
"""build_household_tax_rate.py -- ROW SP.F (R229): the household income-tax rate from the ABS 5206 household income account (seasonally adjusted):
income tax payable A2302931V, compensation of employees A2302915V, gross disposable income A2302939L (abs_rba/abs_5206_household_income.xlsx).
Writes au_household_tax_rate_q.csv: quarter, tax, coe, gdi, tau_coe = tax/COE (the PAYG gap's base), tau_all = tax/(GDI + tax).
Usage: python3 data/build_household_tax_rate.py (from the repo root or data/)."""
import csv, pathlib, openpyxl
D = pathlib.Path(__file__).resolve().parent
ws = openpyxl.load_workbook(D / 'abs_rba' / 'abs_5206_household_income.xlsx', read_only=True, data_only=True)['Data1']
rows = list(ws.iter_rows(values_only=True)); ids = rows[9]
def col(i):
    j = ids.index(i); return {r[0]: r[j] for r in rows[10:] if r[j] is not None}
tax, coe, gdi = col('A2302931V'), col('A2302915V'), col('A2302939L')
ks = sorted(k for k in tax if k in coe and k in gdi)
with open(D / 'au_household_tax_rate_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['quarter', 'tax', 'coe', 'gdi', 'tau_coe', 'tau_all'])
    for k in ks:
        w.writerow(['%dQ%d' % (k.year, (k.month - 1) // 3 + 1), tax[k], coe[k], gdi[k], tax[k] / coe[k], tax[k] / (gdi[k] + tax[k])])
print('build_household_tax_rate: %d quarters %s..%s -> %s' % (len(ks), ks[0].date(), ks[-1].date(), D / 'au_household_tax_rate_q.csv'))

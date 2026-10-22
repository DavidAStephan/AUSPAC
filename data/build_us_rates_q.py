#!/usr/bin/env python3
"""build_us_rates_q.py -- ROW SP.M7 data (R291 queue item 9; RULING R302, register §1.-946). From RAW files (downloaded 2026-10-22):
  data/abs_rba/fed_h15_ff_daily.csv   Federal Reserve H.15, effective federal funds rate (RIFSPFF_N.D), daily, % p.a. (federalreserve.gov data download)
  data/abs_rba/nyfed_acm_monthly.csv  NY Fed ACM term structure, the 'ACM Monthly' sheet of ACMTermPremium.xls saved as CSV (all columns, unchanged);
                                      ACMTP10 = the 10-year term premium, % p.a.
Output data/us_rates_q.csv: ff and acm_tp10, quarterly means (% p.a.). US inflation is the panel's us_pi (data/manual_data_quarterly.csv), read in
financial.m. The %/q bridges (/4) and the demeaning are applied in auspac/blocks/financial.m. Token 'US RATES: DONE'. Run from the repo root."""
import csv, pathlib, datetime
H = pathlib.Path(__file__).resolve().parent; A = H / 'abs_rba'
def qkey(d): return (d.year, (d.month - 1) // 3 + 1)
ff = {}; fl = {}   # fl: the last month observed in each quarter -- a quarter counts only if it reaches its third month
rows = list(csv.reader(open(A / 'fed_h15_ff_daily.csv', encoding='utf-8-sig')))
assert any('RIFSPFF_N.D' in ','.join(r) for r in rows[:8]), 'build_us_rates_q: not the H.15 effective federal funds file'
for r in rows:
    if len(r) >= 2 and len(r[0]) == 10 and r[0][4] == '-':
        try: v = float(r[1])
        except ValueError: continue   # 'ND' (no data) days
        d = datetime.date.fromisoformat(r[0]); ff.setdefault(qkey(d), []).append(v); fl[qkey(d)] = max(fl.get(qkey(d), 0), d.month)
tp = {}
for r in csv.DictReader(open(A / 'nyfed_acm_monthly.csv', encoding='utf-8-sig')):
    if r.get('ACMTP10'):
        tp.setdefault(qkey(datetime.datetime.strptime(r['DATE'], '%d-%b-%Y')), []).append(float(r['ACMTP10']))
m = lambda d: {k: sum(v) / len(v) for k, v in d.items()}
ffq, tpq = m(ff), m(tp)
ffq = {k: v for k, v in ffq.items() if fl[k] == 3 * k[1]}   # complete quarters only
keys = sorted(set(ffq) | set(tpq))
with open(H / 'us_rates_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'ff', 'acm_tp10'])
    for k in keys: w.writerow(['%dQ%d' % k, '%.6f' % ffq[k] if k in ffq else '', '%.6f' % tpq[k] if k in tpq else ''])
fk, tk = sorted(ffq), sorted(tpq)
print('US RATES: ff %dQ%d..%dQ%d (%d q); ACM TP10 %dQ%d..%dQ%d (%d q)' % (fk[0] + fk[-1] + (len(fk),) + tk[0] + tk[-1] + (len(tk),)))
print('wrote data/us_rates_q.csv'); print('US RATES: DONE')

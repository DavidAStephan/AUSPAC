#!/usr/bin/env python3
"""build_real_commodity_q.py -- ROW SP.H5 (R279, register §1.-916): the REAL world commodity price the model's AU_PCOM_L stands for.

us_cpi_q   = quarterly mean of FRED CPIAUCSL (US CPI-U all items, SA, monthly; data/fred_CPIAUCSL.csv). BLS published no October-2025 index (the 2025
             federal shutdown), so 2025Q4 is the mean of November and December -- flagged in the column us_cpi_months (disclosed).
pcom_usd   = the RBA index of commodity prices in US$ (GRCPAIUSD, data/model_data_quarterly.csv), pcom_aud = in A$ (GRCPAIAD), both as the model panel
             carries them (quarterly averages).
pcom_usd_real = log(pcom_usd / us_cpi_q): the real US$ commodity price, the history of AU_PCOM_L under R279.
CONTROL C-U: every quarter after 1993Q1 has 3 CPI months except 2025Q4 (2), and the series is gap-free.
Output: data/real_commodity_prices_q.csv. Run from the repo root.
"""
import csv, math, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'data', 'real_commodity_prices_q.csv')


def main():
    cpi = {}
    for r in csv.DictReader(open(os.path.join(ROOT, 'data', 'fred_CPIAUCSL.csv'))):
        if not r['CPIAUCSL']: continue
        y, m = int(r['observation_date'][:4]), int(r['observation_date'][5:7])
        cpi.setdefault((y, (m - 1) // 3 + 1), []).append(float(r['CPIAUCSL']))
    md = {}
    for r in csv.DictReader(open(os.path.join(ROOT, 'data', 'model_data_quarterly.csv'))):
        y, m = int(r['date'][:4]), int(r['date'][5:7]); md[(y, (m - 1) // 3 + 1)] = r
    keys = sorted(k for k in md if k >= (1990, 1) and k in cpi and md[k]['GRCPAIUSD'] not in ('', 'NA', 'nan'))
    short = [k for k in keys if k >= (1993, 1) and len(cpi[k]) < 3]
    print(f'C-U: quarters with fewer than 3 CPI months since 1993Q1: {short}')
    assert short in ([(2025, 4)], []), 'C-U FAILED: an unexpected short quarter'
    assert all((b[0] * 4 + b[1]) - (a[0] * 4 + a[1]) == 1 for a, b in zip(keys, keys[1:])), 'C-U FAILED: gaps'
    with open(OUT, 'w', newline='') as f:
        w = csv.writer(f); w.writerow(['date', 'us_cpi_q', 'us_cpi_months', 'pcom_usd', 'pcom_aud', 'pcom_usd_real'])
        for k in keys:
            c = sum(cpi[k]) / len(cpi[k]); u = float(md[k]['GRCPAIUSD']); a = md[k]['GRCPAIAD']
            w.writerow(['%dQ%d' % k, '%.6f' % c, len(cpi[k]), repr(u), a, '%.10f' % math.log(u / c)])
    print(f'wrote {os.path.relpath(OUT, ROOT)}: {keys[0][0]}Q{keys[0][1]}..{keys[-1][0]}Q{keys[-1][1]} ({len(keys)} quarters)')
    return 0


if __name__ == '__main__':
    sys.exit(main())

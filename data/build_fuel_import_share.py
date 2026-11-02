#!/usr/bin/env python3
"""build_fuel_import_share.py -- fuels and lubricants as a share of goods and services imports, quarterly, current prices (row FW, register §1.-1117).
ABS Data API BOP_GOODS (Balance of Payments: Goods), item 2950 Fuel and lubricants, IMP, original: chain volume (measure 2) x implicit price index (measure 3) / 100.
Denominator: 5302 goods and services debits A3533703K (data/abs_rba/abs_5302_bop_summary.xlsx). Writes data/fuel_import_share_q.csv (quarter, fuel, gs, share; $m).
Read by auspac/auspac_fuel_weight.m. Run: python3 data/build_fuel_import_share.py [--refresh]; without --refresh it rebuilds from the cached data/abs_bop_goods_fuel_imports.csv."""
import csv, os, sys, urllib.request, openpyxl
H = os.path.dirname(os.path.abspath(__file__)); RAW = os.path.join(H, 'abs_bop_goods_fuel_imports.csv')
URL = 'https://data.api.abs.gov.au/rest/data/ABS,BOP_GOODS,1.0.0/.2950...?format=csvfile&startPeriod=1990'
if '--refresh' in sys.argv or not os.path.exists(RAW):
    req = urllib.request.Request(URL, headers={'User-Agent': 'auspac'}); open(RAW, 'wb').write(urllib.request.urlopen(req, timeout=120).read())
v = {}
for r in csv.DictReader(open(RAW)):
    if r['EXP_IMP'] == 'IMP' and r['TSEST'] == '10' and r['FREQ'] == 'Q' and r['DATA_ITEM'] == '2950' and r['OBS_VALUE']:
        v[(r['MEASURE'], r['TIME_PERIOD'])] = abs(float(r['OBS_VALUE']))
ws = openpyxl.load_workbook(os.path.join(H, 'abs_rba', 'abs_5302_bop_summary.xlsx'), read_only=True, data_only=True)['Data1']; gs = {}
for r in ws.iter_rows(min_row=11, values_only=True):
    if r and len(r) > 4 and r[0] is not None and r[4] is not None:
        gs[f'{r[0].year}-Q{(r[0].month-1)//3+1}'] = abs(float(r[4]))
qs = sorted(q for m, q in v if m == '2' and ('3', q) in v and q in gs); assert len(qs) > 120, 'build_fuel_import_share: too few quarters'
with open(os.path.join(H, 'fuel_import_share_q.csv'), 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['quarter', 'fuel_aud_m', 'gs_imports_aud_m', 'share'])
    for q in qs:
        fuel = v[('2', q)]*v[('3', q)]/100; w.writerow([q, f'{fuel:.1f}', f'{gs[q]:.1f}', f'{fuel/gs[q]:.6f}'])
s = [v[('2', q)]*v[('3', q)]/100/gs[q] for q in qs if q >= '1993-Q2']
print(f'fuel_import_share_q.csv: {qs[0]}..{qs[-1]}; mean from 1993-Q2 {sum(s)/len(s):.4f} over {len(s)} quarters')

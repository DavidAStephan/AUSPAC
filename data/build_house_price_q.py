#!/usr/bin/env python3
"""build_house_price_q.py -- ROW SP.M10 data (R291 queue item 7; RULINGS R298/R299, register §1.-942). The house-price level the dwelling block reads:
  from 2003Q3: data/house_price_spliced_ext.csv VERBATIM (ABS 6416 RPPI, weighted average of eight capital cities, A83728455L, to 2021Q4; chain-linked
               after on ABS 6432 mean dwelling price growth, A83728647F -- data/build_house_price_spliced.m + data/build_house_price_extended.m);
  before 2003Q3: back-chained on the quarterly growth of the BIS residential property price index for Australia (Q:AU:N:628, nominal, 1970Q1-;
               raw file data/abs_rba/bis_spp_au_q.csv, BIS statistics API, fetched 2026-10-22) -- R298, an explicit exception to "ABS for Australian
               series", replacing data/house_price_history_long.csv (source undocumented) inside the model's window. Nothing before 1970Q1.
The gap (CPI-deflated, linearly detrended over the window, R299) is formed in auspac/blocks/dwelling.m. Output data/house_price_q.csv (date ISO, ph_spliced;
the column name kept so the reader is unchanged). Token 'HOUSE PRICE: DONE'. Run from the repo root."""
import csv, pathlib, datetime
H = pathlib.Path(__file__).resolve().parent
bis = {}
for r in csv.DictReader(open(H / 'abs_rba' / 'bis_spp_au_q.csv', encoding='utf-8-sig')):
    if r['REF_AREA'] == 'AU' and r['VALUE'] == 'N' and r['UNIT_MEASURE'] == '628' and r['OBS_VALUE']:
        y, q = r['TIME_PERIOD'].split('-Q'); bis[(int(y), int(q))] = float(r['OBS_VALUE'])
ext = {}
for r in csv.DictReader(open(H / 'house_price_spliced_ext.csv', encoding='utf-8-sig')):
    d = datetime.date.fromisoformat(r['date']); ext[(d.year, (d.month - 1) // 3 + 1)] = float(r['ph_spliced'])
S = (2003, 3); assert S in ext and S in bis, 'build_house_price_q: no RPPI / BIS observation at 2003Q3'
prev = lambda k: (k[0] - 1, 4) if k[1] == 1 else (k[0], k[1] - 1)
out = {k: v for k, v in ext.items() if k >= S}
k = S
while prev(k) in bis:
    out[prev(k)] = out[k] * bis[prev(k)] / bis[k]; k = prev(k)
# the BIS index against the ABS level where both exist -- reported, the growth correlation is the splice's quality statistic
ov = sorted(x for x in out if x > S and x in bis and prev(x) in out and prev(x) in bis and x <= (2021, 4))
import math
ga = [math.log(out[x] / out[prev(x)]) for x in ov]; gb = [math.log(bis[x] / bis[prev(x)]) for x in ov]
ma, mb = sum(ga) / len(ga), sum(gb) / len(gb)
corr = sum((a - ma) * (b - mb) for a, b in zip(ga, gb)) / math.sqrt(sum((a - ma) ** 2 for a in ga) * sum((b - mb) ** 2 for b in gb))
with open(H / 'house_price_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'ph_spliced'])
    for k in sorted(out): w.writerow(['%d-%02d-01' % (k[0], 3 * k[1]), '%.10g' % out[k]])
ks = sorted(out)
print('HOUSE PRICE: %dQ%d..%dQ%d (%d q); BIS back-chain %dQ%d..2003Q2; overlap growth corr (ABS vs BIS, 2003Q4..2021Q4) %.4f over %d q' % (ks[0] + ks[-1] + (len(ks),) + ks[0] + (corr, len(ov))))
print('wrote data/house_price_q.csv'); print('HOUSE PRICE: DONE')

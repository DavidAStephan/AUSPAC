#!/usr/bin/env python3
"""build_foreign_prices_q.py -- ROW SP.H5-rest data (R291 queue item 3; SCOPING_SP_H5rest_foreign_prices.md): quarterly histories for the model's oil,
fuel and foreign-competitor price levels and its nominal exchange rate, from RAW files (FRED only for foreign series):
  oil_usd_real  = 100*log(Brent / US CPI)                      FRED POILBREUSDM (data/fred_POILBREUSDM.csv), CPIAUCSL (data/fred_CPIAUCSL.csv); quarterly means
  usd_per_aud   = GRCPAIUSD / GRCPAIAD                         the RBA commodity index in US$ and A$ (data/model_data_quarterly.csv) -- the RBA's own conversion
  fuel_usd_real = 100*log(fuel MPI (A$) * usd_per_aud / US CPI) ABS 6457 SITC-3 mineral fuels import price (mpi_fuel, data/abs_expenditure_deflators_q.csv)
  twi_nom       = 100*log(nominal TWI)                         RBA F11 spliced (FXRTWI_full, data/model_data_quarterly.csv)
  pf_tp         = 100*log(TWI_nom * CPI_AU / real TWI)         the trading-partner price level the RBA real TWI (F15 FRERTWI, quarterly mean of
                                                               data/abs_rba/rba_f15_real_exchange.csv) is built on; CPI_AU = data/abs_cpi_components_q.csv 'cpi'
US CPI 2025Q4 has two months (BLS skipped October 2025; as data/build_real_commodity_q.py). Levels are log points x100 (the model's PERCENT class); each
model object takes its own constant. CONTROLS: C1 usd_per_aud's q/q change vs F11 A$/US$ (data/abs_rba/rba_f11_exchange.csv, quarterly mean of daily, from
2023) -- reported corr; C2 the identity twi_nom + cpi - pf_tp = 100*log real TWI holds to 1e-10 (by construction, asserted); C3 coverage reported.
Output data/foreign_prices_q.csv; token 'FOREIGN PRICES: DONE'. Run from the repo root."""
import csv, math, re, collections, datetime, pathlib
H = pathlib.Path(__file__).resolve().parent
def mq(path, col, date='observation_date', need=3):
    a = collections.defaultdict(list)
    for r in csv.DictReader(open(path)):
        v = r.get(col, '')
        if v in ('', '.'): continue
        y, m = int(r[date][:4]), int(r[date][5:7]); a[(y, (m - 1) // 3 + 1)].append(float(v))
    return {k: sum(v) / len(v) for k, v in a.items() if len(v) >= need or k == (2025, 4)}
brent = mq(H / 'fred_POILBREUSDM.csv', 'POILBREUSDM'); uscpi = mq(H / 'fred_CPIAUCSL.csv', 'CPIAUCSL', need=2)
md = {}
for r in csv.DictReader(open(H / 'model_data_quarterly.csv')):
    y, m = int(r['date'][:4]), int(r['date'][5:7]); md[(y, (m - 1) // 3 + 1)] = r
fl = lambda r, c: float(r[c]) if r.get(c) not in (None, '', 'NaN', 'nan') else float('nan')
ex = {(int(r['date'][:4]), int(r['date'][-1])): r for r in csv.DictReader(open(H / 'abs_expenditure_deflators_q.csv'))}
cpi = {(int(r['date'][:4]), int(r['date'][-1])): float(r['cpi']) for r in csv.DictReader(open(H / 'abs_cpi_components_q.csv'))}
f15 = collections.defaultdict(list)
for row in csv.reader(open(H / 'abs_rba' / 'rba_f15_real_exchange.csv', encoding='utf-8-sig')):
    if row and re.match(r'\d{2}/\d{2}/\d{4}$', row[0]) and row[1]:
        d = datetime.datetime.strptime(row[0], '%d/%m/%Y'); f15[(d.year, (d.month - 1) // 3 + 1)].append(float(row[1]))
rtwi = {k: sum(v) / len(v) for k, v in f15.items()}
keys = sorted(k for k in md if k >= (1992, 1)); out = []; c2 = 0.0
for k in keys:
    r = md[k]; upa = fl(r, 'GRCPAIUSD') / fl(r, 'GRCPAIAD') if fl(r, 'GRCPAIAD') else float('nan')
    oil = 100 * math.log(brent[k] / uscpi[k]) if k in brent and k in uscpi else float('nan')
    fuel = (100 * math.log(float(ex[k]['mpi_fuel']) * upa / uscpi[k]) if k in ex and ex[k]['mpi_fuel'] and k in uscpi and upa == upa else float('nan'))
    twi = 100 * math.log(fl(r, 'FXRTWI_full')) if fl(r, 'FXRTWI_full') == fl(r, 'FXRTWI_full') else float('nan')
    pf = twi + 100 * math.log(cpi[k]) - 100 * math.log(rtwi[k]) if k in cpi and k in rtwi and twi == twi else float('nan')
    if pf == pf: c2 = max(c2, abs(twi + 100 * math.log(cpi[k]) - pf - 100 * math.log(rtwi[k])))
    out.append((k, oil, upa, fuel, twi, pf))
assert c2 < 1e-10, c2
f11 = collections.defaultdict(list)
for row in csv.reader(open(H / 'abs_rba' / 'rba_f11_exchange.csv', encoding='utf-8-sig')):
    if row and re.match(r'\d{2}-[A-Za-z]{3}-\d{4}$', row[0]) and row[1]:
        d = datetime.datetime.strptime(row[0], '%d-%b-%Y'); f11[(d.year, (d.month - 1) // 3 + 1)].append(float(row[1]))
f11q = {k: sum(v) / len(v) for k, v in f11.items()}
ok = [k for k, *_ in out if k in f11q and (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1) in f11q]
dd = {k: v for k, _, v, *_ in out}
pairs = [(math.log(dd[k] / dd[(k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1)]), math.log(f11q[k] / f11q[(k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1)])) for k in ok
         if (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1) in dd]
mx = sum(a for a, _ in pairs) / len(pairs); my = sum(b for _, b in pairs) / len(pairs)
corr = sum((a - mx) * (b - my) for a, b in pairs) / math.sqrt(sum((a - mx) ** 2 for a, _ in pairs) * sum((b - my) ** 2 for _, b in pairs))
with open(H / 'foreign_prices_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'oil_usd_real', 'usd_per_aud', 'fuel_usd_real', 'twi_nom', 'pf_tp'])
    for k, *v in out: w.writerow([f'{k[0]}Q{k[1]}'] + ['' if x != x else f'{x:.8f}' for x in v])
cov = lambda i: [f'{k[0]}Q{k[1]}' for k, *v in out if v[i] == v[i]]
print('FOREIGN PRICES | quarters %s..%s' % (cov(0)[0], cov(0)[-1]))
for i, nm in enumerate(['oil_usd_real', 'usd_per_aud', 'fuel_usd_real', 'twi_nom', 'pf_tp']): c = cov(i); print(f'  C3 {nm:14s} {c[0]}..{c[-1]} ({len(c)} q)')
print(f'  C1 usd_per_aud (commodity-index ratio) q/q vs F11 A$/US$ (from 2023): corr {corr:.3f} over {len(pairs)} q')
print(f'  C2 twi_nom + cpi - pf_tp = 100*log real TWI: max |diff| {c2:.1e}')
print('FOREIGN PRICES: DONE')

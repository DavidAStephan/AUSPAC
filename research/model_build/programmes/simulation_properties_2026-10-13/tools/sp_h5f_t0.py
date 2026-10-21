#!/usr/bin/env python3
"""sp_h5f_t0.py -- ROW SP.H5F (R291 queue item 3, "H5-rest"; SCOPING_SP_H5rest_foreign_prices.md) Tier 0: the record's LAW-generated histories of the oil and
fuel US$ price levels, the foreign competitor price and the nominal exchange rate against data/foreign_prices_q.csv (data/build_foreign_prices_q.py).
Model conventions (prices.m:446-460, the PPP leg): AU_PCM_AUD_L = AU_E_L + AU_PCM_F_L is the competitor price in A$, so AU_E_L is A$ per foreign currency
= -100*log TWI (+ const) and AU_PCM_F_L the foreign-currency price. Quarterly changes (log points x100): corr, sd, drift data - law, 1995Q1..launch.
CONTROL: the commodity price 100*AU_PCOM_L (data since SP.H5) against itself rebuilt from the RBA US$ index over US CPI -- corr 1, drift 0.
Token 'SP_H5F T0: DONE'."""
import pathlib, csv, numpy as np, scipy.io as sio, collections
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_h5f' / 'sp_h5f_t0.txt'
OUT.parent.mkdir(parents=True, exist_ok=True)
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat'); nm = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); n = D.shape[0]
q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(n)]
g = lambda v: D[:, nm.index(v)].astype(float)
F = {(int(r['date'][:4]), int(r['date'][-1])): r for r in csv.DictReader(open(REPO / 'data' / 'foreign_prices_q.csv'))}
col = lambda c: np.array([float(F[k][c]) if k in F and F[k][c] else np.nan for k in q]); dl = lambda x: np.r_[np.nan, np.diff(x)]
rc = {r['date']: r for r in csv.DictReader(open(REPO / 'data' / 'real_commodity_prices_q.csv'))}
ctrl = np.array([100 * float(rc[f'{k[0]}Q{k[1]}']['pcom_usd_real']) if f'{k[0]}Q{k[1]}' in rc and rc[f'{k[0]}Q{k[1]}']['pcom_usd_real'] else np.nan for k in q])
PAIRS = [('oil US$ AU_P_OIL_USD_L vs real Brent', g('AU_P_OIL_USD_L'), col('oil_usd_real')),
         ('fuel US$ AU_P_FUEL_USD_L vs real 6457 fuel MPI in US$', g('AU_P_FUEL_USD_L'), col('fuel_usd_real')),
         ('foreign price AU_PCM_F_L vs trading-partner price', g('AU_PCM_F_L'), col('pf_tp')),
         ('nominal rate AU_E_L vs -100*log nominal TWI', g('AU_E_L'), -col('twi_nom')),
         ('CONTROL 100*AU_PCOM_L vs its own data', 100 * g('AU_PCOM_L'), ctrl)]
out = []; p = out.append
p('SP_H5F T0 | dbase_updated.mat (record 54b06077eb05 pilot) vs data/foreign_prices_q.csv | quarterly changes, log points x100; drift = sum(data - law)')
for lab, keep in [('1995Q1..launch', lambda k: k >= (1995, 1)), ('ex-2020/21', lambda k: k >= (1995, 1) and k[0] not in (2020, 2021))]:
    p(f'\n=== {lab}')
    for name, law, dat in PAIRS:
        a, b = dl(law), dl(dat); m = np.array([keep(k) for k in q]) & np.isfinite(a) & np.isfinite(b)
        p(f'  {name:52s} T {m.sum():3d} corr {np.corrcoef(a[m], b[m])[0,1]:+.3f}  sd law {a[m].std():6.2f} data {b[m].std():6.2f}  drift {np.sum(b[m] - a[m]):+8.1f}')
p('\nSP_H5F T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))

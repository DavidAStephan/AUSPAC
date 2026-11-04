#!/usr/bin/env python3
"""ird1b_data_t0.py -- programme IRD, row IRD1b data Tier 0 (register §1.-1130): does a CPI-based real-rate identity hold on Australian data?
Implied trading-partner price level  log Pf = log TWI_nom - log TWI_real + log CPI_AU  (both TWIs: + = A$ appreciation; FXRTWI_full = the RBA real TWI, full history (FXRTWI starts 2023),
twi_nom = data/foreign_prices_q.csv, CPI = data/abs_cpi_components_q.csv 'cpi'). BAR (fixed before the run): the implied foreign inflation is a
plausible trading-partner CPI: mean 1-4 % a year and its quarterly sd no more than 2x the US CPI's (FRED CPIAUCSL) over the same sample.
If it holds, an identity E = real + P_AU_cpi - P_F_cpi carries no trending residual by construction. Token 'IRD1b DATA T0: DONE'."""
import csv, numpy as np, pathlib
R = pathlib.Path(__file__).resolve().parents[5]/'data'
q = lambda d: d[:4] + 'Q' + str((int(d[5:7]) - 1)//3 + 1) if '-' in d else d
real = {q(r['date']): float(r['FXRTWI_full']) for r in csv.DictReader(open(R/'model_data_quarterly.csv')) if r['FXRTWI_full'] not in ('', 'NaN', 'nan')}
nom = {r['date']: float(r['twi_nom']) for r in csv.DictReader(open(R/'foreign_prices_q.csv')) if r['twi_nom'] not in ('', 'NaN')}
cpi = {r['date']: float(r['cpi']) for r in csv.DictReader(open(R/'abs_cpi_components_q.csv')) if r['cpi'] not in ('', 'NaN')}
us = {}
for r in csv.DictReader(open(R/'fred_CPIAUCSL.csv')):
    k = q(r[list(r.keys())[0]]); v = r[list(r.keys())[1]]
    try: us.setdefault(k, []).append(float(v))
    except ValueError: pass
us = {k: np.mean(v) for k, v in us.items()}
ks = sorted(set(real) & set(nom) & set(cpi) & set(us))
print(f'IRD1b DATA T0 | {ks[0]}..{ks[-1]} N {len(ks)} | twi_nom sample values {nom[ks[0]]:.2f} .. {nom[ks[-1]]:.2f} (units as in foreign_prices_q.csv)')
lnom = np.array([nom[k] for k in ks]); lnom = lnom/100 if np.nanmax(np.abs(lnom)) > 20 else np.log(lnom)   # the file stores 100*log
lreal = np.log(np.array([real[k] for k in ks])); lcpi = np.log(np.array([cpi[k] for k in ks])); lus = np.log(np.array([us[k] for k in ks]))
lpf = lnom - lreal + lcpi; pif = 400*np.diff(lpf); pius = 400*np.diff(lus); piau = 400*np.diff(lcpi)
print(f'implied foreign inflation (% a year, q/q annualised): mean {pif.mean():+.2f} sd {pif.std():.2f} | US CPI mean {pius.mean():+.2f} sd {pius.std():.2f} | AU CPI mean {piau.mean():+.2f} sd {piau.std():.2f}')
print(f'  by decade: ' + ' '.join(f'{ks[i][:4]}s {pif[i:i+40].mean():+.2f}' for i in range(0, len(pif), 40)))
print(f'  corr(implied, US) {np.corrcoef(pif, pius)[0,1]:+.2f}; largest |q| moves: ' + ' '.join(f'{ks[i+1]} {pif[i]:+.1f}' for i in np.argsort(-np.abs(pif))[:5]))
ok = 1 <= pif.mean() <= 4 and pif.std() <= 2*pius.std()
print(f'BAR mean in [1, 4] and sd <= 2x US: {"PASS" if ok else "FAIL"}  (sd ratio {pif.std()/pius.std():.2f})')
print('IRD1b DATA T0: DONE')

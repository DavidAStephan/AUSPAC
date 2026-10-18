#!/usr/bin/env python3
"""sp_h5_t0.py -- ROW SP.H5 Tier 0 (R279; SCOPE Addendum 2): the REAL commodity prices and the cross-rate wedge. Real US$ = log(GRCPAIUSD / US CPI)
(FRED CPIAUCSL, quarterly mean of the monthly SA index); real A$ = log(GRCPAIAD / AU CPI) (the dbase's AU_PQ); wedge = real A$ - real US$ - AU_S_GAP/100
(AU_S_GAP = the RBA real TWI gap, + = depreciation). Levels, trends, sd and the current nominal A$ history's drift beside. MATLAB-free. Token 'SP_H5 T0: DONE'."""
import csv, pathlib, numpy as np, scipy.io as sio
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_h5' / 'sp_h5_t0.txt'
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat'); nm = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); n = D.shape[0]
qs = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(n)]
g = lambda v: D[:, nm.index(v)].astype(float)
M = {}
for r in csv.DictReader(open(REPO / 'data' / 'model_data_quarterly.csv')):
    y, m = int(r['date'][:4]), int(r['date'][5:7]); M[(y, (m - 1) // 3 + 1)] = r
cpi = {}
for r in csv.DictReader(open(REPO / 'data' / 'fred_CPIAUCSL.csv')):
    y, m = int(r['observation_date'][:4]), int(r['observation_date'][5:7])
    if r['CPIAUCSL']: cpi.setdefault((y, (m - 1) // 3 + 1), []).append(float(r['CPIAUCSL']))
f = lambda k, c: float(M[k][c]) if k in M and M[k][c] not in ('', 'NA', 'nan') else np.nan
usd = np.array([f(k, 'GRCPAIUSD') for k in qs]); aud = np.array([f(k, 'GRCPAIAD') for k in qs])
uscpi = np.array([np.mean(cpi[k]) if k in cpi and len(cpi[k]) == 3 else np.nan for k in qs]); aucpi = g('AU_PQ'); s = g('AU_S_GAP')
rusd = np.log(usd / uscpi); raud = np.log(aud / aucpi); w = raud - rusd - s / 100; nom = np.log(aud)
out = []; p = out.append
m = np.isfinite(rusd) & np.isfinite(raud) & np.isfinite(w); t = np.arange(m.sum())
p(f'SP_H5 T0 | {qs[np.where(m)[0][0]]}..{qs[np.where(m)[0][-1]]} ({m.sum()} q) | US CPI = FRED CPIAUCSL quarterly mean')
for lab, x in [('nominal A$ index (today\'s history)', nom), ('real US$ (R279 history)', rusd), ('real A$ (the A$ objects\' data)', raud), ('cross-rate wedge (exogenous)', w)]:
    xx = x[m]; b = np.polyfit(t, xx, 1); rho = np.polyfit(xx[:-1] - xx.mean(), xx[1:] - xx.mean(), 1)[0]
    p(f'  {lab:38s} trend {100*b[0]*len(xx):+7.1f} log-pts over sample, sd detrended {np.std(xx - np.polyval(b, t)):.3f}, AR1 {rho:.3f}, launch - mean {xx[-1]-xx.mean():+.3f}')
p(f'  corr(dlog real US$, dlog real A$) {np.corrcoef(np.diff(rusd[m]), np.diff(raud[m]))[0,1]:.3f}; corr with S_GAP/100 added {np.corrcoef(np.diff(rusd[m] + s[m]/100), np.diff(raud[m]))[0,1]:.3f}')
p('SP_H5 T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))

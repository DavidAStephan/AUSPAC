#!/usr/bin/env python3
"""sp_h2a_t0.py -- ROW SP.H2a Tier 0 (PREREG_SP_H2a.md): the record's LAW-generated expenditure-deflator histories against the ABS 5206 Table 5
implicit price deflators (data/abs_rba/abs_5206_ipd.xlsx, SA). Inflation %/q: the dbase's AU_PI_x (the law run on history) vs 100*dlog IPD; corr, means,
sd of the difference, and the cumulative level drift (sum of the difference) over 1995Q1..launch, ex-2020/21 beside. MATLAB-free. Token 'SP_H2a T0: DONE'."""
import pathlib, datetime, numpy as np, scipy.io as sio, openpyxl
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_h2' / 'sp_h2a_t0.txt'
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat'); nm = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); n = D.shape[0]
q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(n)]
g = lambda v: D[:, nm.index(v)].astype(float)
wb = openpyxl.load_workbook(REPO / 'data' / 'abs_rba' / 'abs_5206_ipd.xlsx', read_only=True); rows = list(wb['Data1'].iter_rows(values_only=True)); ids = rows[9]
ipd = {}
for sid in ('A2303710J', 'A2303713R', 'A2303728F', 'A2303729J', 'A2303939F', 'A2303723V', 'A2303940R'):
    j = ids.index(sid); ipd[sid] = {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rows[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
PAIRS = [('business investment', 'AU_PI_IB', 'A2303710J'), ('dwellings', 'AU_PI_IH', 'A2303713R'), ('exports', 'AU_PI_X', 'A2303728F'),
         ('imports', 'AU_PI_M', 'A2303729J'), ('government consumption (law = non-market VA price)', 'AU_PI_G', 'A2303939F'),
         ('government investment (law = non-market VA price)', 'AU_PI_G', 'A2303723V'), ('household consumption (control: data-backed level)', 'AU_PI_C', 'A2303940R')]
out = []; p = out.append
p(f'SP_H2a T0 | dbase_updated.mat (record) vs ABS 5206 T5 IPDs (SA) | inflation %/q')
for lab, keep in [('1995Q1..launch', lambda k: k >= (1995, 1)), ('ex-2020/21', lambda k: k >= (1995, 1) and k[0] not in (2020, 2021))]:
    p(f'\n=== {lab}')
    for name, v, sid in PAIRS:
        law = g(v); dat = np.array([100 * np.log(ipd[sid][k] / ipd[sid][(k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1)]) if k in ipd[sid] and (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1) in ipd[sid] else np.nan for k in q])
        m = np.array([keep(k) for k in q]) & np.isfinite(law) & np.isfinite(dat)
        a, b = law[m], dat[m]; dd = b - a
        p(f'  {name:52s} {v:9s} {sid}: T {m.sum()} corr {np.corrcoef(a, b)[0,1]:+.3f}  mean law {a.mean():+.3f} data {b.mean():+.3f}  sd law {a.std():.3f} data {b.std():.3f}  '
          f'sd(data-law) {dd.std():.3f}  cumulative level drift data-law {dd.sum():+.1f} %')
p('\nSP_H2a T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))

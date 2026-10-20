#!/usr/bin/env python3
"""sp_h2c_t0.py -- ROW SP.H2c Tier 0 (audit H2; principal 2026-10-20 "finish the rest of H2"): the record's LAW-generated CPI-component histories
against the ABS data (data/abs_cpi_components_q.csv, data/build_cpi_components_q.py; the HFCE IPD A2303940R in data/abs_rba/abs_5206_ipd.xlsx):
  food     AU_PI_AU_FOOD  vs 100*dlog CPI food (20001)
  energy   AU_PI_AU_EN    vs 0.50*fuel (40081) + 0.35*electricity (40055) + 0.15*gas (115524), the definition production estimated the law on
  C defl   AU_PI_C        vs 100*dlog HFCE IPD (the consumption deflator; AU_PI_AU_CORE = AU_PI_C on history)
  headline AU_PI_AU (law aggregate) vs 100*dlog CPI all groups (10001) -- the wedge res_AU_PQ_C carries today
  CONTROL  100*dlog AU_PQ (the model's CPI level, data) vs 100*dlog CPI 10001 spliced -- must agree (the alignment)
Inflation %/q; corr, means, sd, sd(data-law), cumulative level drift data - law, 1995Q1..launch and ex-2020/21. Token 'SP_H2c T0: DONE'."""
import pathlib, csv, datetime, numpy as np, scipy.io as sio, openpyxl
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_h2c' / 'sp_h2c_t0.txt'
OUT.parent.mkdir(parents=True, exist_ok=True)
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat'); nm = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); n = D.shape[0]
q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(n)]
g = lambda v: D[:, nm.index(v)].astype(float)
C = {(int(r['date'][:4]), int(r['date'][-1])): r for r in csv.DictReader(open(REPO / 'data' / 'abs_cpi_components_q.csv'))}
col = lambda c: np.array([float(C[k][c]) if k in C else np.nan for k in q]); dl = lambda x: np.r_[np.nan, 100 * np.diff(np.log(x))]
wb = openpyxl.load_workbook(REPO / 'data' / 'abs_rba' / 'abs_5206_ipd.xlsx', read_only=True); rows = list(wb['Data1'].iter_rows(values_only=True)); ids = rows[9]
j = ids.index('A2303940R'); hf = {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rows[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
en = 0.50 * dl(col('fuel')) + 0.35 * dl(col('elec')) + 0.15 * dl(col('gas'))
PAIRS = [('food', g('AU_PI_AU_FOOD'), dl(col('food'))), ('energy (0.50 fuel + 0.35 elec + 0.15 gas)', g('AU_PI_AU_EN'), en),
         ('consumption deflator AU_PI_C vs HFCE IPD', g('AU_PI_C'), dl(np.array([hf.get(k, np.nan) for k in q]))),
         ('headline law aggregate AU_PI_AU vs CPI', g('AU_PI_AU'), dl(col('cpi'))),
         ('CONTROL 100*dlog AU_PQ vs CPI', dl(g('AU_PQ')), dl(col('cpi')))]
out = []; p = out.append
p('SP_H2c T0 | dbase_updated.mat (record 6780f56a54b5 pilot) vs ABS 6401 components / 5206 HFCE IPD | inflation %/q; drift = sum(data - law), log points')
for lab, keep in [('1995Q1..launch', lambda k: k >= (1995, 1)), ('ex-2020/21', lambda k: k >= (1995, 1) and k[0] not in (2020, 2021))]:
    p(f'\n=== {lab}')
    for name, law, dat in PAIRS:
        m = np.array([keep(k) for k in q]) & np.isfinite(law) & np.isfinite(dat); a, b = law[m], dat[m]; dd = b - a
        p(f'  {name:44s} T {m.sum():3d} corr {np.corrcoef(a, b)[0,1]:+.3f}  mean law {a.mean():+.3f} data {b.mean():+.3f}  sd law {a.std():.3f} data {b.std():.3f}  '
          f'sd(d-l) {dd.std():.3f}  drift {dd.sum():+7.1f}')
p('\nSP_H2c T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))

#!/usr/bin/env python3
"""sp_h2b_t0.py -- ROW SP.H2b Tier 0 (audit H2, SCOPING_SP_H2_H3_deflators.md; principal 2026-10-20 "keep working on h2b"): the record's LAW-generated sector
value-added price LEVELS (as build_sector_layer.m prices them) against the SP.P1d industry deflators (data/au_industry_deflators_q.csv, 5204 FY benchmarks
on 5206 T6 volumes; within-year path from indicators; 2025Q3..2026Q2 extrapolated). Inflation %/q = 100*dlog of each level; corr, means, sd of the
difference and the cumulative level drift data - law over 1995Q1..launch, ex-2020/21 beside; the same with the extrapolated quarters dropped.
  mining      AU_P_QM_L + AU_PTREND_L                    vs defl_mining
  dwellings   AU_P_QDW_LEVEL + AU_PTREND_L + AU_P_STAR_L vs defl_dwellings
  non-market  AU_P_QG_L + AU_P_STAR_L (= the G law)      vs defl_nonmarket, and vs the GG FCE IPD A2303939F (the law's own concept, production pi_g)
  agriculture AU_P_QNM_L (VN_AG borrows the market price) vs defl_agriculture
  CONTROL     AU_P_QNM_L (data since SP.P3)               vs defl_market -- must show ~0 drift, else the comparison is mis-aligned
MATLAB-free; reads auspac/data/dbase_updated.mat (the live record's pilot). Token 'SP_H2b T0: DONE'."""
import pathlib, csv, datetime, numpy as np, scipy.io as sio, openpyxl
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_h2b' / 'sp_h2b_t0.txt'
OUT.parent.mkdir(parents=True, exist_ok=True)
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat'); nm = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); n = D.shape[0]
q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(n)]
g = lambda v: D[:, nm.index(v)].astype(float)
ind, extr = {}, set()
for r in csv.DictReader(open(REPO / 'data' / 'au_industry_deflators_q.csv')):
    k = (int(r['date'][:4]), int(r['date'][-1])); ind[k] = r
    if r['extrapolated'] == '1': extr.add(k)
wb = openpyxl.load_workbook(REPO / 'data' / 'abs_rba' / 'abs_5206_ipd.xlsx', read_only=True); rows = list(wb['Data1'].iter_rows(values_only=True)); ids = rows[9]
j = ids.index('A2303939F'); gfce = {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rows[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
def col(c): return np.array([float(ind[k][c]) if k in ind else np.nan for k in q])
dl = lambda x: np.r_[np.nan, 100 * np.diff(np.log(x))]
dlev = lambda L: np.r_[np.nan, np.diff(L)]          # model levels are 100*log
PAIRS = [('mining', dlev(g('AU_P_QM_L') + g('AU_PTREND_L')), dl(col('defl_mining'))),
         ('dwellings', dlev(g('AU_P_QDW_LEVEL') + g('AU_PTREND_L') + g('AU_P_STAR_L')), dl(col('defl_dwellings'))),
         ('non-market (vs non-market VA deflator)', dlev(g('AU_P_QG_L') + g('AU_P_STAR_L')), dl(col('defl_nonmarket'))),
         ('non-market law (vs GG FCE IPD A2303939F)', dlev(g('AU_P_QG_L') + g('AU_P_STAR_L')), dl(np.array([gfce.get(k, np.nan) for k in q]))),
         ('GG FCE IPD vs non-market VA deflator (data-data)', dl(np.array([gfce.get(k, np.nan) for k in q])), dl(col('defl_nonmarket'))),
         ('agriculture (borrows the market price)', dlev(g('AU_P_QNM_L')), dl(col('defl_agriculture'))),
         ('CONTROL market (data since SP.P3)', dlev(g('AU_P_QNM_L')), dl(col('defl_market')))]
out = []; p = out.append
p('SP_H2b T0 | dbase_updated.mat (record 434c34a4c6d8 pilot) vs data/au_industry_deflators_q.csv | inflation %/q; drift = sum(data - law), log points')
for lab, keep in [('1995Q1..launch', lambda k: k >= (1995, 1)), ('ex-2020/21', lambda k: k >= (1995, 1) and k[0] not in (2020, 2021)),
                  ('1995Q1..2025Q2 (extrapolated quarters dropped)', lambda k: k >= (1995, 1) and k not in extr)]:
    p(f'\n=== {lab}')
    for name, law, dat in PAIRS:
        m = np.array([keep(k) for k in q]) & np.isfinite(law) & np.isfinite(dat)
        a, b = law[m], dat[m]; dd = b - a
        p(f'  {name:50s} T {m.sum():3d} corr {np.corrcoef(a, b)[0,1]:+.3f}  mean law {a.mean():+.3f} data {b.mean():+.3f}  sd law {a.std():.3f} data {b.std():.3f}  '
          f'sd(d-l) {dd.std():.3f}  drift {dd.sum():+7.1f}')
p('\nSP_H2b T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))

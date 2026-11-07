#!/usr/bin/env python3
"""build_farm_gfcf_q.py -- ROW M2(a) (programme IS, ruling R418, register §1.-1146; PREREG_ISB.md Addendum M, choice 1): QUARTERLY farm gross fixed
capital formation (chain volume, $m) and the farm net capital stock at each June, from RAW files:
  * ABS 5204.0 Table 64 (data/abs_rba/abs_5204_gfcf_by_industry.xlsx, Data1): ANNUAL (financial-year) GFCF by industry, column
    'Agriculture, forestry and fishing ;  Gross fixed capital formation: Chain volume measures ;'. ABS publishes NO quarterly farm GFCF.
  * ABS 5204.0 Table 63 (data/abs_rba/abs_5204_net_capital_stock.xlsx, Data1): 'Agriculture, forestry and fishing ;  Net capital stock: Chain volume
    measures ;' at each June (the benchmark the model's farm capital stock is reset to, the SP.KS idiom).
  * the within-year indicator: farm GVA, chain volume SA (data/sector_va_panel.csv q_ag, the column AU_Q_AG is built from).
Method: Denton-Cholette proportional first-difference (build_industry_deflators_q.py's own function): the quarterly series is the indicator times a
ratio that moves as smoothly as possible subject to each financial year summing to its 5204 total; quarters after the last published FY are
extrapolated with the ratio held at its last value (flagged). DISCLOSED: there is no quarterly farm GFCF, so the within-year path is the farm-output
path, not an investment measurement; chain volumes are not additive, so subtracting this from AU_IB_NM is an approximation (Addendum M).
Writes data/farm_gfcf_q.csv. Token 'FARM GFCF: DONE'."""
import csv, datetime, pathlib, sys
import numpy as np, openpyxl
HERE = pathlib.Path(__file__).resolve().parent; RAW = HERE / 'abs_rba'; OUT = HERE / 'farm_gfcf_q.csv'
GF = 'Agriculture, forestry and fishing ;  Gross fixed capital formation: Chain volume measures ;'
KS = 'Agriculture, forestry and fishing ;  Net capital stock: Chain volume measures ;'
def col(path, desc):
    rows = list(openpyxl.load_workbook(path, read_only=True, data_only=True)['Data1'].iter_rows(values_only=True))
    js = [j for j, c in enumerate(rows[0]) if c is not None and str(c).strip() == desc.strip()]
    if len(js) != 1: sys.exit(f'build_farm_gfcf_q: {len(js)} columns match {desc!r} (need exactly 1)')
    return {r[0].year: float(r[js[0]]) for r in rows if r and isinstance(r[0], datetime.datetime) and r[0].month == 6 and r[js[0]] not in (None, '')}
gf, ks = col(RAW / 'abs_5204_gfcf_by_industry.xlsx', GF), col(RAW / 'abs_5204_net_capital_stock.xlsx', KS)
ind = {}
for r in csv.DictReader(open(HERE / 'sector_va_panel.csv')):
    if r['q_ag'].strip():
        d = datetime.date.fromisoformat(r['date']); ind[f'{d.year}Q{(d.month - 1) // 3 + 1}'] = float(r['q_ag'])
qs = sorted(ind, key=lambda k: (int(k[:4]), int(k[-1])))
fy_of = lambda k: int(k[:4]) + (1 if int(k[-1]) >= 3 else 0)
while fy_of(qs[0]) not in gf or sum(fy_of(k) == fy_of(qs[0]) for k in qs) < 4: qs = qs[1:]      # start at the first whole FY with a 5204 total
n = len(qs); fy_idx = np.array([fy_of(k) for k in qs]); last_fy = max(gf); ext = fy_idx > last_fy
pub = [f for f in sorted(set(fy_idx)) if f <= last_fy and (fy_idx == f).sum() == 4]
X = np.array([ind[k] for k in qs])
def denton(x, bench):
    m = len(bench); Dm = np.diff(np.eye(n), axis=0); C = np.zeros((m, n))
    for i, f in enumerate(bench): C[i, fy_idx == f] = x[fy_idx == f]
    K = np.block([[2 * Dm.T @ Dm, C.T], [C, np.zeros((m, m))]])
    sol = np.linalg.solve(K, np.concatenate([np.zeros(n), np.array(list(bench.values()))]))
    return x * sol[:n]
Y = denton(X, {f: gf[f] for f in pub})
c1 = max(abs(Y[fy_idx == f].sum() / gf[f] - 1) for f in pub)
print(f'FARM GFCF | 5204 T64 FY {pub[0]}..{pub[-1]} | indicator q_ag {qs[0]}..{qs[-1]} | {int(ext.sum())} quarter(s) extrapolated | {datetime.datetime.now():%Y-%m-%d %H:%M}')
print(f'  C1 FY sums: max relative error {c1:.1e} -> {"PASS" if c1 < 1e-9 else "FAIL"}')
if c1 >= 1e-9: sys.exit('C1 FAIL')
r = Y / X; print(f'  ratio GFCF/farm GVA: FY{pub[0]} {r[fy_idx == pub[0]].mean():.3f}, FY{pub[-1]} {r[fy_idx == pub[-1]].mean():.3f}; extrapolated at {r[~ext][-1]:.3f}')
with open(OUT, 'w', newline='') as fh:
    fh.write('# build_farm_gfcf_q.py (ROW M2(a), R418): farm GFCF $m chain volume (ABS 5204 T64 FY totals, Denton PFD on farm GVA q_ag; no quarterly ABS series), '
             'extrapolated = after the last published FY (ratio held); k_ag_june = ABS 5204 T63 farm net capital stock, $m chain volume, at June quarters\n')
    w = csv.writer(fh); w.writerow(['TIME_PERIOD', 'ib_ag_cvm', 'extrapolated', 'k_ag_june'])
    for i, k in enumerate(qs):
        kj = ks.get(int(k[:4])) if k.endswith('Q2') else None
        w.writerow([f'{k[:4]}-Q{k[-1]}', f'{Y[i]:.6f}', int(ext[i]), '' if kj is None else f'{kj:.1f}'])
print(f'wrote {OUT.name}: {n} quarters; k_ag_june at {sum(1 for k in qs if k.endswith("Q2") and int(k[:4]) in ks)} June quarters')
print('FARM GFCF: DONE')

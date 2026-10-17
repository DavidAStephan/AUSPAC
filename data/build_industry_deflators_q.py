#!/usr/bin/env python3
"""build_industry_deflators_q.py -- ROW SP.P1d (research/model_build/programmes/simulation_properties_2026-10-13/PREREG_SP_P1D_industry_deflators.md).

Quarterly CURRENT-PRICE gross value added and implicit deflators for the model's five industry groups (the partition of build_sector_va_panel.m:
mining = B, agriculture = A, non-market = O+P+Q, dwellings = ownership of dwellings, market = all industries less the four), built from RAW files:

  * ABS 5204.0 Table 5 (data/abs_rba/abs_5204_gva_by_industry.xlsx): ANNUAL (financial-year) industry GVA, current prices and chain volumes.
  * ABS 5206.0 Table 6 (data/abs_rba/abs_5206_industry_gva.xlsx, sheet Data1): QUARTERLY industry GVA, chain volumes, seasonally adjusted.
    The quarterly accounts publish NO current-price industry GVA; that is why this build exists.
  * within-year price indicators: the GDP IPD (5206, data/au_domestic_deflators_q.csv); RBA I02 A$ commodity sub-indices
    (data/abs_rba/rba_i02_commodity.xlsx; quarterly means of monthly): non-rural for mining, rural for agriculture.

Method: per group, the quarterly nominal indicator X = volume x price indicator is benchmarked to the 5204 financial-year current-price totals by
Denton-Cholette proportional first-difference (min sum (r_t - r_{t-1})^2, r = Y/X, s.t. the FY sums); quarters after the last published FY are
extrapolated with r held at its last value (flagged). Market = total - the four (exactly additive in nominal terms; the volume residual carries the
chain-volume non-additivity, as the volume panel's does). Deflator = nominal / volume, indexed 2023-24 = 100.

Columns are found by EXACT ABS descriptor (and series type / unit), exactly one hit required -- never by position.
Writes data/au_industry_deflators_q.csv and data/au_industry_deflators_q_report.txt. Token 'INDUSTRY DEFLATORS: DONE'."""
import csv, datetime, pathlib, sys
import numpy as np, openpyxl

HERE = pathlib.Path(__file__).resolve().parent
RAW = HERE / 'abs_rba'
OUT, REP = HERE / 'au_industry_deflators_q.csv', HERE / 'au_industry_deflators_q_report.txt'
FIRST_FY = 1993          # FY 1992-93 (1992Q3..1993Q2): covers the model panel start 1993Q1 (ROW SP.P3)
L = []
def p(s=''):
    L.append(s); print(s)

def qkey(d):
    return f'{d.year}Q{(d.month - 1) // 3 + 1}'

def sheet(path, name, typ, unit):
    """{descriptor: {date: value}} for columns of the given series type and unit."""
    ws = openpyxl.load_workbook(path, read_only=True, data_only=True)[name]
    rows = list(ws.iter_rows(values_only=True))
    hdr = {r[0]: r for r in rows[:12] if r and isinstance(r[0], str)}
    title, units, types = rows[0], hdr['Unit'], hdr['Series Type']
    body = [r for r in rows if r and isinstance(r[0], datetime.datetime)]
    out = {}
    for j in range(1, len(title)):
        if title[j] is None or types[j] != typ or units[j] != unit: continue
        out.setdefault(str(title[j]).strip(), []).append({qkey(r[0]): float(r[j]) for r in body if r[j] not in (None, '')})
    return out

def one(tab, desc):
    hits = tab.get(desc.strip(), [])
    if len(hits) != 1: sys.exit(f'build_industry_deflators_q: {len(hits)} columns match {desc!r} (need exactly 1)')
    return hits[0]

# ---- 5204 annual (FY ending June -> key YYYYQ2) and 5206 quarterly SA volumes
A = sheet(RAW / 'abs_5204_gva_by_industry.xlsx', 'Data1', 'Original', '$ Millions')
Q = sheet(RAW / 'abs_5206_industry_gva.xlsx', 'Data1', 'Seasonally Adjusted', '$ Millions')
DIV = {'mining': ['Mining (B) ;'], 'agriculture': ['Agriculture, forestry and fishing (A) ;'],
       'nonmarket': ['Public administration and safety (O) ;', 'Education and training (P) ;', 'Health care and social assistance (Q) ;'],
       'dwellings': ['Ownership of dwellings ;']}
ann_nom = {g: [one(A, d.replace(' ;', ' ;  Current prices ;')) for d in ds] for g, ds in DIV.items()}
ann_vol = {g: [one(A, d.replace(' ;', ' ;  Chain volume measures ;')) for d in ds] for g, ds in DIV.items()}
ann_nom['total'] = [one(A, 'All industries ;  Current prices ;')]
ann_vol['total'] = [one(A, 'Gross value added at basic prices: Chain volume measures ;')]
q_vol = {g: [one(Q, d) for d in ds] for g, ds in DIV.items()}
q_vol['total'] = [one(Q, 'Gross value added at basic prices ;')]
add = lambda lst, k: sum(s[k] for s in lst) if all(k in s for s in lst) else np.nan

# quarterly calendar: 1993Q3 .. the last 5206 quarter
last_q = max(q_vol['total'][0], key=lambda k: (int(k[:4]), int(k[-1])))
qs, y, qq = [], FIRST_FY - 1, 3
while True:
    qs.append(f'{y}Q{qq}')
    if qs[-1] == last_q: break
    qq += 1
    if qq == 5: y, qq = y + 1, 1
n = len(qs)
fy_of = lambda k: int(k[:4]) + (1 if int(k[-1]) >= 3 else 0)       # FY ending June of that year
fys = sorted({fy_of(k) for k in qs}); last_fy = max(int(k[:4]) for k in ann_nom['total'][0])
pub_fys = [f for f in fys if FIRST_FY <= f <= last_fy and all(fy_of(k) != f or True for k in qs)]
pub_fys = [f for f in pub_fys if sum(fy_of(k) == f for k in qs) == 4]

# ---- price indicators (quarterly)
gdp = {}
for r in csv.DictReader(open(HERE / 'au_domestic_deflators_q.csv')):
    d = datetime.date(int(r['date'][:4]), int(r['date'][5:7]), 1); gdp[f'{d.year}Q{(d.month - 1) // 3 + 1}'] = float(r['gdp_ipd'])
ws = openpyxl.load_workbook(RAW / 'rba_i02_commodity.xlsx', read_only=True, data_only=True)['Data']
rows = list(ws.iter_rows(values_only=True)); sid = [r for r in rows if r and r[0] == 'Series ID'][0]
acc = {'GRCPNRAD': {}, 'GRCPRCAD': {}}
for r in rows:
    if r and isinstance(r[0], datetime.datetime):
        for c in acc:
            v = r[sid.index(c)]
            if v not in (None, ''): acc[c].setdefault(qkey(r[0]), []).append(float(v))
comm = {c: {k: float(np.mean(v)) for k, v in d.items()} for c, d in acc.items()}
IND = {'mining': comm['GRCPNRAD'], 'agriculture': comm['GRCPRCAD'], 'nonmarket': gdp, 'dwellings': gdp, 'total': gdp}

def denton(x, fy_idx, bench):
    """Denton-Cholette PFD: r = Y/X minimises sum (r_t - r_{t-1})^2 s.t. sum_{t in FY} X_t r_t = bench[FY]."""
    m = len(bench); Dm = np.diff(np.eye(n), axis=0); C = np.zeros((m, n))
    for i, f in enumerate(bench): C[i, fy_idx == f] = x[fy_idx == f]
    K = np.block([[2 * Dm.T @ Dm, C.T], [C, np.zeros((m, m))]])
    sol = np.linalg.solve(K, np.concatenate([np.zeros(n), np.array(list(bench.values()))]))
    return x * sol[:n]

fy_idx = np.array([fy_of(k) for k in qs]); ext = fy_idx > last_fy
p(f'INDUSTRY DEFLATORS | 5204 T5 FY {FIRST_FY - 1}-{str(FIRST_FY)[2:]}..{last_fy - 1}-{str(last_fy)[2:]} | 5206 T6 SA {qs[0]}..{qs[-1]} | '
  f'{int(ext.sum())} quarter(s) extrapolated ({", ".join(k for k, e in zip(qs, ext) if e)}) | {datetime.datetime.now():%Y-%m-%d %H:%M}')
nom, vol, defl = {}, {}, {}
for g in ['mining', 'agriculture', 'nonmarket', 'dwellings', 'total']:
    V = np.array([add(q_vol[g], k) for k in qs]); I = np.array([IND[g].get(k, np.nan) for k in qs])
    if np.isnan(V).any() or np.isnan(I).any(): sys.exit(f'build_industry_deflators_q: {g} has missing quarters')
    bench = {f: add(ann_nom[g], f'{f}Q2') for f in pub_fys}
    Y = denton(V * I, fy_idx, bench)
    c1 = max(abs(Y[fy_idx == f].sum() / b - 1) for f, b in bench.items())
    p(f'  C1 {g:11s}: max relative FY error {c1:.1e} -> {"PASS" if c1 < 1e-9 else "FAIL"}')
    if c1 >= 1e-9: sys.exit('C1 FAIL')
    nom[g], vol[g] = Y, V
nom['market'] = nom['total'] - sum(nom[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings'])
vol['market'] = vol['total'] - sum(vol[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings'])
c2 = np.max(np.abs(sum(nom[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings', 'market']) - nom['total']))
p(f'  C2 the five groups add to the total: max |diff| {c2:.2e} $m -> {"PASS" if c2 < 1e-6 else "FAIL"}')
if c2 >= 1e-6: sys.exit('C2 FAIL')
ref = fy_idx == 2024
for g in nom:
    d = nom[g] / vol[g]; defl[g] = 100 * d / (nom[g][ref].sum() / vol[g][ref].sum())
# C3 total GVA deflator vs the GDP IPD
gd = np.array([gdp[k] for k in qs]); dg, dd = np.diff(np.log(defl['total'])), np.diff(np.log(gd))
p(f'  C3 total GVA deflator vs GDP IPD: q/q growth corr {np.corrcoef(dg, dd)[0, 1]:.3f}; max |level gap| {100 * np.max(np.abs(np.log(defl["total"] / defl["total"][ref].mean()) - np.log(gd / gd[ref].mean()))):.2f} %')
# C4 FY sums of SA quarterly volumes vs 5204 annual volumes
for g in ['mining', 'agriculture', 'nonmarket', 'dwellings', 'total']:
    e = [100 * (vol[g][fy_idx == f].sum() / add(ann_vol[g], f'{f}Q2') - 1) for f in pub_fys]
    p(f'  C4 {g:11s}: FY sum of 5206 SA volumes vs 5204 annual volume: max |diff| {max(map(abs, e)):.2f} %, mean {np.mean(e):+.2f} %')
# C5 indicator sensitivity (mining, agriculture with the GDP IPD as indicator)
for g in ['mining', 'agriculture']:
    bench = {f: add(ann_nom[g], f'{f}Q2') for f in pub_fys}
    alt = denton(vol[g] * gd, fy_idx, bench) / vol[g]; base = nom[g] / vol[g]
    p(f'  C5 {g:11s}: deflator with the GDP IPD as indicator instead: max |diff| {100 * np.max(np.abs(alt / base - 1)):.1f} %, mean |diff| {100 * np.mean(np.abs(alt / base - 1)):.1f} %')
# annual-average growth summary
for g in ['mining', 'agriculture', 'nonmarket', 'dwellings', 'market', 'total']:
    a = [defl[g][fy_idx == f].mean() for f in pub_fys]
    p(f'  {g:11s}: deflator FY {pub_fys[0]-1}-{str(pub_fys[0])[2:]} {a[0]:6.1f} -> FY {pub_fys[-1]-1}-{str(pub_fys[-1])[2:]} {a[-1]:6.1f} (2023-24 = 100); '
      f'avg {100 * (np.log(a[-1] / a[0]) / (len(a) - 1)):+.2f} %/yr; last quarter {qs[-1]} {defl[g][-1]:.1f}')
with open(OUT, 'w', newline='') as fh:
    w = csv.writer(fh); G = ['mining', 'agriculture', 'nonmarket', 'dwellings', 'market', 'total']
    w.writerow(['date', 'extrapolated'] + [f'{s}_{g}' for g in G for s in ('nom', 'vol', 'defl')])
    for i, k in enumerate(qs):
        w.writerow([k, int(ext[i])] + [f'{x:.6f}' for g in G for x in (nom[g][i], vol[g][i], defl[g][i])])
p(f'wrote {OUT.name}: {n} quarters x 6 groups (nominal $m, chain volume $m, deflator 2023-24 = 100)')
p('INDUSTRY DEFLATORS: DONE'); REP.write_text('\n'.join(L) + '\n')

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

HERE = pathlib.Path('/Users/davidstephan/Documents/AUSPAC/data')
RAW = HERE / 'abs_rba'
OUT, REP = pathlib.Path('/Users/davidstephan/Documents/AUSPAC/research/audits_reviews/rdp_feedback_2026-12-02/evidence/verify_prices_181_defl_alt.csv'), pathlib.Path('/Users/davidstephan/Documents/AUSPAC/research/audits_reviews/rdp_feedback_2026-12-02/evidence/verify_prices_181_defl_alt_report.txt')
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
gdp, dfd = {}, {}
for r in csv.DictReader(open(HERE / 'au_domestic_deflators_q.csv')):
    d = datetime.date(int(r['date'][:4]), int(r['date'][5:7]), 1); gdp[f'{d.year}Q{(d.month - 1) // 3 + 1}'] = float(r['gdp_ipd'])
    dfd[f'{d.year}Q{(d.month - 1) // 3 + 1}'] = float(r['dfd_ipd'])   # ROW M6 / M6(a) (rulings R416 / R418, register §1.-1142 / §1.-1146): the market group's domestic indicator
ws = openpyxl.load_workbook(RAW / 'rba_i02_commodity.xlsx', read_only=True, data_only=True)['Data']
rows = list(ws.iter_rows(values_only=True)); sid = [r for r in rows if r and r[0] == 'Series ID'][0]
acc = {'GRCPNRAD': {}, 'GRCPRCAD': {}, 'GRCPAIAD': {}}   # GRCPAIAD: C6's all-commodities A$ index (ROW M6 / M6(a) (rulings R416 / R418, register §1.-1142 / §1.-1146))
for r in rows:
    if r and isinstance(r[0], datetime.datetime):
        for c in acc:
            v = r[sid.index(c)]
            if v not in (None, ''): acc[c].setdefault(qkey(r[0]), []).append(float(v))
comm = {c: {k: float(np.mean(v)) for k, v in d.items()} for c, d in acc.items()}
# ⭐ ROW M6b (ruling R419, register §1.-1148): DOMESTIC within-year indicators for non-market (the general government final consumption IPD, ABS 5206 SA) and dwellings (CPI rents);
# [superseded 2026-11-07, ROW M6b] both on the GDP IPD, whose within-year path carries the mining terms of trade (q/q commodity corr +0.43 / +0.19).
IPD = sheet(RAW / 'abs_5206_ipd.xlsx', 'Data1', 'Seasonally Adjusted', 'Index Numbers')
ggfce = one(IPD, 'General government ;  Final consumption expenditure ;')
rents = {r['date']: float(r['rents']) for r in csv.DictReader(open(HERE / 'abs_cpi_rents_q.csv')) if r['rents'].strip()}
IND = {'mining': comm['GRCPNRAD'], 'agriculture': comm['GRCPRCAD'], 'nonmarket': ggfce, 'dwellings': rents, 'total': gdp}
M6B = ('nonmarket', 'dwellings')   # the extrapolated quarters keep the record's (GDP-IPD) values, M6(a)'s rule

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
    if g in M6B:   # ROW M6b (ruling R419, register §1.-1148)
        Yr = denton(V * np.array([gdp.get(k, np.nan) for k in qs]), fy_idx, bench); Y[ext] = Yr[ext]
        p(f'  M6b {g:11s}: the {int(ext.sum())} extrapolated quarter(s) keep the record value; max |deflator change| {100 * np.nanmax(np.abs(Y / Yr - 1)):.2f} %')
    c1 = max(abs(Y[fy_idx == f].sum() / b - 1) for f, b in bench.items())
    p(f'  C1 {g:11s}: max relative FY error {c1:.1e} -> {"PASS" if c1 < 1e-9 else "FAIL"}')
    if c1 >= 1e-9: sys.exit('C1 FAIL')
    nom[g], vol[g] = Y, V
vol['market'] = vol['total'] - sum(vol[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings'])
# ⭐ ROW M6 / M6(a) (rulings R416 / R418, register §1.-1142 / §1.-1146): market is interpolated on its OWN indicator, market volume x the DFD IPD, and benchmarked to its own FY totals (all industries less
# the four groups); the total is then the sum of the five, so its FY sums are still 5204's. [superseded 2026-11-06, ROW M6] market = the residual of a
# total interpolated on the GDP IPD, whose within-year path carries the mining terms of trade (review M6: market q/q corr -0.20 with A$ commodities).
IDF = np.array([dfd.get(k, np.nan) for k in qs])
if np.isnan(IDF).any(): sys.exit('build_industry_deflators_q ROW M6: the DFD IPD has missing quarters')
bench_m = {f: add(ann_nom['total'], f'{f}Q2') - sum(add(ann_nom[g], f'{f}Q2') for g in ['mining', 'agriculture', 'nonmarket', 'dwellings']) for f in pub_fys}
m6_rec = nom['total'] - sum(nom[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings'])   # the record's market (residual of the GDP-IPD total)
nom['market'] = denton(vol['market'] * IDF, fy_idx, bench_m)
# ⭐ ROW M6(a) (ruling R418, register §1.-1146; DESIGNS_FOR_PRINCIPAL.md §7): ONLY the published FYs are re-interpolated. The extrapolated quarters
# keep the record's values (its within-year path, r held), so the launch price level does not move (M6's G3 kill: 2026Q2 +0.78 %, au_rpk_launch).
nom['market'][ext] = m6_rec[ext]
p(f'  M6(a) the {int(ext.sum())} extrapolated quarter(s) keep the record market value; step at the splice {100 * (nom["market"][ext][0] / nom["market"][~ext][-1] / (m6_rec[ext][0] / m6_rec[~ext][-1]) - 1):+.3f} % against the record step')
c1m = max(abs(nom['market'][fy_idx == f].sum() / b - 1) for f, b in bench_m.items())
p(f'  C1 market     : max relative FY error {c1m:.1e} -> {"PASS" if c1m < 1e-9 else "FAIL"}   (ROW M6: its own benchmark)')
if c1m >= 1e-9: sys.exit('C1 FAIL')
nom['total'] = sum(nom[g] for g in ['mining', 'agriculture', 'nonmarket', 'dwellings', 'market'])
c1t = max(abs(nom['total'][fy_idx == f].sum() / add(ann_nom['total'], f'{f}Q2') - 1) for f in pub_fys)
p(f'  C1 total (sum): max relative FY error {c1t:.1e} -> {"PASS" if c1t < 1e-9 else "FAIL"}   (ROW M6: the total is the sum of the five)')
if c1t >= 1e-9: sys.exit('C1 FAIL')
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
# C6 (ROW M6 / M6(a) (rulings R416 / R418, register §1.-1142 / §1.-1146)): each group's deflator against the A$ all-commodities index (RBA I02 GRCPAIAD), q/q log changes and FY-average log changes
ca = np.array([comm['GRCPAIAD'].get(k, np.nan) for k in qs])
for g in ['market', 'nonmarket', 'dwellings', 'total']:
    dq = np.diff(np.log(defl[g])); dc = np.diff(np.log(ca)); f = np.isfinite(dq) & np.isfinite(dc) & ~ext[1:]
    fa = [np.log(defl[g][fy_idx == y].mean()) for y in pub_fys]; fc = [np.log(ca[fy_idx == y].mean()) for y in pub_fys]
    p(f'  C6 {g:11s}: corr with A$ commodity prices, q/q {np.corrcoef(dq[f], dc[f])[0, 1]:+.3f} | FY {np.corrcoef(np.diff(fa), np.diff(fc))[0, 1]:+.3f}')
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

# ---- reviewer comment 181 read (scratch only)
def ar1(x):
    x = np.asarray(x); x = x - x.mean(); return float((x[1:] @ x[:-1]) / (x[:-1] @ x[:-1]))
vm = vol['market']
live = nom['market'] / vm
alt_dfd_full = denton(vm * IDF, fy_idx, bench_m) / vm       # DFD indicator, extrapolated quarters on DFD too
alt_gdp = m6_rec / vm                                       # the pre-M6 record: residual of the GDP-IPD total
alt_flat = denton(vm * np.ones(n), fy_idx, bench_m) / vm    # no indicator: pure Denton smooth on volumes
try:
    cpi = {}
except Exception: pass
print('--- 181 read: market VA deflator under alternative within-year indicators (n %d, %s..%s)' % (n, qs[0], qs[-1]))
for nm, a in [('live (DFD, ext=record)', live), ('DFD throughout', alt_dfd_full), ('GDP-IPD residual (pre-M6)', alt_gdp), ('no indicator (flat)', alt_flat)]:
    d = 100 * np.diff(np.log(a)); dl = 100 * np.diff(np.log(live))
    keep = ~ext[1:]
    print('  %-28s q/q infl sd %.3f  AR1 %.3f (published FYs: AR1 %.3f) corr with live %.3f | 2026Q2 level vs live %+.2f %% | last-4q infl %s' % (
        nm, d.std(), ar1(d), ar1(d[keep]), np.corrcoef(d, dl)[0, 1], 100 * (a[-1] / live[-1] - 1), np.round(d[-4:], 2)))

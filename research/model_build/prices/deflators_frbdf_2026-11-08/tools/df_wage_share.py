#!/usr/bin/env python3
"""df_wage_share.py -- programme DF item 2 (ruling R427, register §1.-1158): the non-market (ABS O+P+Q) wage share, compensation of employees over
current-price GVA, from RAW ABS 5204 (data/abs_rba/abs_5204_compensation.xlsx, abs_5204_gva_by_industry.xlsx), by financial year. FR-BDF's eq 92
calibrates the government deflator's wage elasticity to the public wage share (France 0.54, 2014Q4). Columns found by exact descriptor. Token
'DF WAGE SHARE: DONE'."""
import openpyxl, datetime, pathlib
R = pathlib.Path(__file__).resolve().parents[5] / 'data' / 'abs_rba'
OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'df_wage_share.txt'
def cols(f, want):
    rows = list(openpyxl.load_workbook(R / f, read_only=True, data_only=True)['Data1'].iter_rows(values_only=True))
    t = rows[0]; body = [r for r in rows if r and isinstance(r[0], datetime.datetime)]
    out = {}
    for w in want:
        j = [j for j in range(1, len(t)) if t[j] and str(t[j]).strip() == w]
        assert len(j) == 1, (f, w, len(j)); out[w] = {r[0].year: float(r[j[0]]) for r in body if r[j[0]] not in (None, '')}
    return out
IND = ['Public administration and safety', 'Education and training', 'Health care and social assistance']
C = cols('abs_5204_compensation.xlsx', ['Compensation of employees ;  %s ;' % i for i in IND])
G = cols('abs_5204_gva_by_industry.xlsx', ['%s (%s) ;  Current prices ;' % (i, c) for i, c in zip(IND, 'OPQ')])
yrs = sorted(set.intersection(*[set(v) for v in list(C.values()) + list(G.values())]))
L = ['DF WAGE SHARE | non-market = ABS O+P+Q | COE / current-price GVA | FY ending June']
sh = {}
for y in yrs:
    c = sum(C[k][y] for k in C); g = sum(G[k][y] for k in G); sh[y] = c/g
    L.append('  FY%d  COE %9.0f  GVA %9.0f  share %.4f   (O %.3f P %.3f Q %.3f)' % (y, c, g, c/g, *[C[a][y]/G[b][y] for a, b in zip(C, G)]))
import statistics as st
for a, b in ((1993, 2026), (2015, 2026), (2020, 2026)):
    v = [sh[y] for y in yrs if a <= y <= b]
    if v: L.append('  mean FY%d..FY%d %.4f (n %d, sd %.4f)' % (a, b, st.mean(v), len(v), st.pstdev(v)))
L.append('  last FY%d %.4f' % (yrs[-1], sh[yrs[-1]])); L.append('DF WAGE SHARE: DONE')
OUT.write_text('\n'.join(L) + '\n'); print('\n'.join(L))

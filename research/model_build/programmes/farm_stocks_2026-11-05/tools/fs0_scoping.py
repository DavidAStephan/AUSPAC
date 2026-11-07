# fs0_scoping.py -- PROGRAMME FS row FS0 (R412, register §1.-1134): the measurements behind the farm-stocks design. No model run, no model change.
# Run from the repo root: python3 research/model_build/programmes/farm_stocks_2026-11-05/tools/fs0_scoping.py > .../evidence/fs0_scoping.txt
# Reads data/io_tables_australia.xlsx (the bridge's workbook), data/abs_rba/abs_5206_vol.csv, data/sector_va_panel.csv, the compiled object, and the
# ABS API pulls in evidence/raw/ (BOP_GOODS and ANA_EXP, fetched 2026-11-05). Four parts:
#   A  the IO inventories column: sector contents the bridge computes in its partition assert and never emits (build_io_bridge.m:679)
#   B  farm stocks inside total inventories (ABS 5206): variance shares, quarterly and year-ended
#   C  the model's farm-buffer rule (AU_IV_AG, consumption_joint.mod:3121) against ABS farm inventories, year-ended
#   D  the farm export bundle (R412 decision 2) against the IO farm-export value
import csv, collections, json, os, sys
from datetime import datetime
import numpy as np, openpyxl
HERE = os.path.dirname(os.path.abspath(__file__)); RAW = os.path.join(os.path.dirname(HERE), 'evidence', 'raw')
np.seterr(all='ignore')   # Accelerate's matmul raises spurious overflow flags; every result below is checked finite or by an identity

# ---- A: the IO inventories column --------------------------------------------------------------------------------------------------
wb = openpyxl.load_workbook('data/io_tables_australia.xlsx', read_only=True, data_only=True)
grid = lambda s: [list(r) for r in wb[s].iter_rows(values_only=True)]
num = lambda v: float(v) if isinstance(v, (int, float)) else 0.0
codes = []
for r in grid('code'):
    try: codes.append(int(round(float(r[0]))))
    except (TypeError, ValueError, IndexError): pass
t3, t5 = grid('Table 3'), grid('Table 5')
fd = lambda t, c: np.array([num(t[i + 1][c - 1]) for i in range(115)])
F = lambda t, c: sum(fd(t, k) for k in c) if isinstance(c, list) else fd(t, c)
Z = np.array([[num(t5[r][c]) for c in range(1, 116)] for r in range(1, 116)])
x5 = np.array([num(t5[126][c]) for c in range(1, 116)]); v5 = np.array([num(t5[128][c]) for c in range(1, 116)])
assert (x5 > 0).all(), 'Table 5 gross-output row moved'
B = np.diag(v5 / x5) @ np.linalg.inv(np.eye(115) - Z / x5)
ag = [codes.index(c) for c in (101, 102, 103, 201, 301, 401, 501)]; mn = [codes.index(c) for c in (601, 701, 801, 802, 901, 1001)]
cols = dict(C=118, G=119, I=[120, 121, 122], INV=123, X=124)
vachk = (B @ sum(F(t5, c) for c in cols.values())).sum() / v5.sum()
assert abs(vachk - 1) < 1e-6, 'the bridge does not close: %.9f' % vachk
print('A  IO benchmark table (data/io_tables_australia.xlsx; 2021-22 per register §1.-545). sum(B f)/GVA = %.9f' % vachk)
print('   farm VA share of GVA %.4f' % (v5[ag].sum() / v5.sum()))
for k, c in cols.items():
    D, M = F(t5, c), F(t3, c); tot = D.sum() + M.sum(); iva = B @ D
    print('   %-4s spend %9.0f $m  farm content %+.4f  mining content %+.4f  farm VA %+7.0f $m = %+.3f of farm VA' % (k, tot, iva[ag].sum() / tot, iva[mn].sum() / tot, iva[ag].sum(), iva[ag].sum() / v5[ag].sum()))
D, M = F(t5, 123), F(t3, 123)
print('   inventories: domestic %.0f, directly imported %.0f (%.0f %%); farm rows domestic %.0f (101 %.0f, 103 %.0f)' % (D.sum(), M.sum(), 100 * M.sum() / (D.sum() + M.sum()), D[ag].sum(), D[codes.index(101)], D[codes.index(103)]))
print('   farm rows of exports, domestic %.0f $m (the IO farm-export value at basic prices)' % F(t5, 124)[ag].sum())

# ---- B, C: ABS 5206 farm inventories -----------------------------------------------------------------------------------------------
rows = list(csv.reader(open('data/abs_rba/abs_5206_vol.csv', encoding='latin-1'))); hdr = rows[0]
need = {118: 'Changes in inventories ;', 201: 'Farm ;  Changes in inventories ;', 203: 'Changes in inventories ;', 123: 'GROSS DOMESTIC PRODUCT ;'}
for c, h in need.items(): assert hdr[c].strip().startswith(h.strip()), 'abs_5206_vol.csv column %d is %r' % (c, hdr[c])
sid = {c: rows[9][c] for c in (118, 201, 203)}; stype = {c: rows[2][c] for c in (118, 201, 203)}
d = [r for r in rows[10:] if r[0].strip()]
def key(s):
    t = datetime.strptime(s.strip(), '%d/%m/%Y'); return '%04d-%02d' % (t.year, t.month)
ser = lambda c: {key(r[0]): float(r[c]) for r in d if r[c].strip()}
farm, tot_o, tot_sa, gdp = ser(201), ser(203), ser(118), ser(123)
ks = sorted(k for k in farm if k in tot_o and k in gdp)
fa = np.array([farm[k] for k in ks]); to = np.array([tot_o[k] for k in ks]); ts = np.array([tot_sa[k] for k in ks]); y = np.array([gdp[k] for k in ks])
s4 = lambda x: np.array([x[i - 3:i + 1].sum() for i in range(3, len(x))])
fy, ty = fa / y * 100, to / y * 100
print('\nB  ABS 5206 chain volume: farm %s (%s), total %s (%s), total SA %s; %s..%s, %d q' % (sid[201], stype[201], sid[203], stype[203], sid[118], ks[0], ks[-1], len(ks)))
print('   sd, %% of GDP: total (orig) %.3f  total (SA) %.3f  farm (orig) %.3f' % (ty.std(), (ts / y * 100).std(), fy.std()))
print('   farm share of total inventory variance cov(farm,total)/var(total): quarterly %.3f, year-ended %.3f' % (np.cov(fy, ty)[0, 1] / ty.var(), np.cov(s4(fa) / s4(y), s4(to) / s4(y))[0, 1] / (s4(to) / s4(y)).var()))
P = list(csv.DictReader(open('data/sector_va_panel.csv')))
qa = {p['date'][:7]: float(p['q_ag']) for p in P if p['q_ag'] not in ('', 'NaN')}
kc = [k for k in ks if k in qa]
la = np.log([qa[k] for k in kc]); Fc = np.array([farm[k] for k in kc]); Yc = np.array([gdp[k] for k in kc])
n = len(la); Dm = np.diff(np.eye(n), 2, axis=0); g = la - np.linalg.solve(np.eye(n) + 1600 * Dm.T @ Dm, la)   # HP(1600) cycle of log farm VA
obj = json.load(open('auspac/aux/auspac_model_object.json')); p = {x['name']: x['value'] for x in obj['param']}
nf_ag = p['au_chi_ivag'] * (p['au_w_qn_ag'] - p['au_w_x_ag_val'] * p['au_w_x'] * p['au_eta_xag'] * p['au_chi_xag'] * p['au_ag_xag_c'])
flow = s4(Fc) / s4(Yc) * 100; rule = nf_ag * (g[3:] - np.r_[[np.nan] * 4, g][3:n]) * 100; ok = np.isfinite(rule) & np.isfinite(flow)
assert ok.sum() > 150 and np.isfinite(g).all()
print('\nC  the AU_IV_AG rule: stock = %.5f x farm gap (au_chi_ivag %g, au_w_qn_ag %g, au_w_x %.4f); farm gap = HP(1600) cycle of log farm VA (sd %.3f), NOT the model\'s capacity cycle' % (nf_ag, p['au_chi_ivag'], p['au_w_qn_ag'], p['au_w_x'], g.std()))
print('   year-ended flow, %% of GDP: sd actual %.3f, sd rule %.3f; corr %.3f; slope of actual on rule %.3f (1 = the rule is right-sized); %d obs' % (flow[ok].std(), rule[ok].std(), np.corrcoef(rule[ok], flow[ok])[0, 1], np.polyfit(rule[ok], flow[ok], 1)[0], ok.sum()))

# ---- D: the farm export bundle -----------------------------------------------------------------------------------------------------
gb = collections.defaultdict(dict)
for f in ('bop_rural_full.csv', 'bop_rural_sitc.csv'):
    for r in csv.DictReader(open(os.path.join(RAW, f))):
        if r['OBS_VALUE'].strip(): gb[(r['MEASURE'], r['DATA_ITEM'])][r['TIME_PERIOD']] = float(r['OBS_VALUE'])
def nom(item, fy):
    q = ['%d-Q3' % (fy - 1), '%d-Q4' % (fy - 1), '%d-Q1' % fy, '%d-Q2' % fy]
    return sum(gb[('2', item)][x] * gb[('3', item)][x] / 100 for x in q) / 1000
BUNDLE = ('1200', '1250', '00', '05', '22', '26')   # cereals, wool, live animals, fruit & veg, oil-seeds, textile fibres
print('\nD  farm export bundle (ABS BOP_GOODS, CVM x IPD/100, original, $bn nominal by financial year); IO farm-sourced exports %.1f at basic prices' % (F(t5, 124)[ag].sum() / 1000))
for fy in (2020, 2021, 2022):
    b = sum(nom(i, fy) for i in BUNDLE)
    print('   FY%d  total goods %.1f  rural %.1f (meat %.1f)  bundle %.1f  bundle / IO %.2f' % (fy, nom('1000', fy), nom('1100', fy), nom('1150', fy), b, b / (F(t5, 124)[ag].sum() / 1000)))
print('   [inferred] FY2022 bundle / IO ~ fob over basic: the farm-gate to port margins; not measured here')

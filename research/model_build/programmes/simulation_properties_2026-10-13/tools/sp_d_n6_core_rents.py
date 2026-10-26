#!/usr/bin/env python3
"""sp_d_n6_core_rents.py -- SP.D row N6 Tier 0 (R349, register 1.-1038; audit N6). Offline, no MATLAB. Reads only.

The CPI aggregate (prices.m:1733-1831; joint :2747, :2750, :2678):
    AU_PI_AU_CORE = AU_PI_C + res_AU_PI_AU_CORE                       (history: AU_PI_C = 100*dlog HFCE IPD A2303940R, res = 0)
    AU_PI_AU = w_food*AU_PI_AU_FOOD + w_en*AU_PI_AU_EN + w_rent*(AU_PIBAR + AU_PI_Q_DW) + (1-w_food-w_en-w_rent)*AU_PI_AU_CORE   (no residual)
    diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C                     (AU_PQ = headline CPI au_cpi, data; res bridges)
The rent leg AU_PIBAR + AU_PI_Q_DW is the dwellings VA deflator (h2b_dwelling_overlay.m), not CPI rents.
Data (raw ABS SDMX, fetched 2026-10-27 into evidence/sp_d_t0/raw_abs/; codes from the ABS codelists saved beside them):
  ABS:CPI(2.0.0)  INDEX 10001 All groups, 30014 / 115522 Rents (expenditure class / sub-group), REGION 50, original (TSEST 10), 1972Q3..2026Q2
  ABS:CPI_Q(1.0.0) INDEX 999902 Trimmed Mean, 999903 Weighted Median, SA (TSEST 20) index, 1982Q1..2026Q2
Candidate core histories: CORE_IMPL = (100*dlog CPI - w_food*food - w_en*energy - w_rent*rents)/w_core (the CPI excluding the model's three legs,
the object the aggregation identity defines); CORE_TM = trimmed mean (SA).
Output evidence/sp_d_t0/sp_d_n6_core_rents.txt / .csv. Token 'SP.D N6 T0: DONE'.
"""
import csv, json, pathlib
import numpy as np, scipy.io as sio

ROOT = pathlib.Path(__file__).resolve().parents[5]
OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_d_t0'
RAW = OUT / 'raw_abs'
d = sio.loadmat(ROOT / 'auspac' / 'data' / 'dbase_updated.mat', squeeze_me=True)
names = [str(n) for n in d['NAMES__']]; D = np.asarray(d['DATA__'], float)
y0, q0 = str(d['INIT__']).split('Q'); k0 = int(y0) * 4 + int(q0) - 1
T = D.shape[0]; dates = [f'{(k0 + i) // 4}Q{(k0 + i) % 4 + 1}' for i in range(T)]; kr = np.arange(k0, k0 + T)
db = {n: D[:, i] for i, n in enumerate(names)}
J = json.load(open(ROOT / 'auspac' / 'aux' / 'auspac_model_object.json')); P = {p['name']: p['value'] for p in J['param']}
L = []; pr = lambda s='': (L.append(s), print(s))
qk = lambda s: (lambda y, q: int(y) * 4 + int(q) - 1)(*s.replace('-', '').split('Q'))
onq = lambda dct: np.array([dct.get(k, np.nan) for k in kr], float)
g100 = lambda lv: np.r_[np.nan, 100 * np.diff(np.log(lv))]
def st(x, m=None):
    f = np.isfinite(x) if m is None else np.isfinite(x) & m
    return f"n {f.sum():3d}  mean {np.mean(x[f]):+.4f}  sd {np.std(x[f], ddof=1):.4f}  min {np.min(x[f]):+.4f}  max {np.max(x[f]):+.4f}"
def cr(a, b, m=None):
    f = np.isfinite(a) & np.isfinite(b)
    if m is not None: f &= m
    return float(np.corrcoef(a[f], b[f])[0, 1])
def ye(x):   # year-ended: sum of four quarterly log changes (x100)
    return np.r_[np.full(3, np.nan), x[3:] + x[2:-1] + x[1:-2] + x[:-3]]
def load(path, filt):
    s = {}
    for r in csv.DictReader(open(path)):
        if all(r[k] == v for k, v in filt.items()) and r['OBS_VALUE']: s.setdefault(r['INDEX'], {})[qk(r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
    return s

pr(f"SP.D N6 Tier 0 -- core CPI and the CPI rent leg on data | model-sha1 {J['stamp']['mod_sha1']} | dbase {dates[0]}..{dates[-1]}")
wf, we, wr = P['au_cpi_w_food'], P['au_cpi_w_en'], P['au_cpi_w_rent']; wc = 1 - wf - we - wr
pr(f"weights (compiled): food {wf}, energy {we}, rent {wr}, core {wc:.3f}")
PB, PQDW, FOOD, EN, CORE, PIC, PIAU = (db[n] for n in ('AU_PIBAR', 'AU_PI_Q_DW', 'AU_PI_AU_FOOD', 'AU_PI_AU_EN', 'AU_PI_AU_CORE', 'AU_PI_C', 'AU_PI_AU'))
c0 = np.nanmax(np.abs(PIAU - (wf * FOOD + we * EN + wr * (PB + PQDW) + wc * CORE)))
c0b = np.nanmax(np.abs(CORE - PIC))
pr(f"C0 AU_PI_AU == its weighted sum on dbase: max|diff| {c0:.2e}; AU_PI_AU_CORE == AU_PI_C: {c0b:.2e}; res_AU_PI_AU_CORE max|.| {np.nanmax(np.abs(db['res_AU_PI_AU_CORE'])):.2e}")
dcpi = g100(db['AU_PQ']); rpq = (dcpi - PIAU) / 100
c1 = np.nanmax(np.abs(rpq - db['res_AU_PQ_C'])) if np.isfinite(db['res_AU_PQ_C']).any() else np.nan
pr(f"C1 res_AU_PQ_C on dbase == dlog(AU_PQ) - AU_PI_AU/100: max|diff| {c1:.2e}")
new = load(RAW / 'abs_cpi_2.0.0_core_rents_q_raw.csv', {'REGION': '50', 'TSEST': '10', 'FREQ': 'Q', 'MEASURE': '1'})
tm = load(RAW / 'abs_cpi_q_1.0.0_trimmed_q_raw.csv', {'REGION': '50', 'TSEST': '20', 'FREQ': 'Q', 'MEASURE': '1'})
H = g100(onq(new['10001'])); R1 = g100(onq(new['30014'])); R2 = g100(onq(new['115522']))
TM = g100(onq(tm['999902'])); WM = g100(onq(tm['999903']))
c2 = np.nanmax(np.abs(H - dcpi)); pr(f"C2 ABS:CPI(2.0.0) 10001 growth vs dbase AU_PQ growth (re-referenced index, rounding): max|diff| {c2:.3f} %/q")
c3 = np.nanmax(np.abs(R1 - R2)); pr(f"C3 the two Rents codes (30014 expenditure class, 115522 sub-group) growth max|diff| {c3:.4f} %/q -> {'identical series' if c3 < 1e-9 else 'differ'}")
cpi_comp = {}
for r in csv.DictReader(open(ROOT / 'data' / 'abs_cpi_components_q.csv')): cpi_comp[qk(r['date'])] = r
c4f = np.nanmax(np.abs((g100(onq({k: float(v['food']) for k, v in cpi_comp.items()})) - FOOD)[kr >= qk('1993Q3')]))
pr(f"C4 dbase AU_PI_AU_FOOD == 100*dlog data/abs_cpi_components_q.csv food (SP.H2c), 1993Q3+ (1993Q2 is the law's seed): max|diff| {c4f:.2e}")
pr()
est = kr >= qk('1995Q1'); m = est
RENT_CUR = PB + PQDW
pr("THE RENT LEG (%/q, 1995Q1+)")
pr(f"  current: AU_PIBAR + AU_PI_Q_DW (dwellings VA deflator)  {st(RENT_CUR, m)}")
pr(f"  data:    CPI rents (30014, original)                    {st(R1, m)}")
pr(f"  corr {cr(RENT_CUR, R1, m):+.3f}   year-ended corr {cr(ye(RENT_CUR), ye(R1), m):+.3f}   mean diff (data - current) {np.nanmean((R1 - RENT_CUR)[m]):+.4f} %/q "
   f"({4 * np.nanmean((R1 - RENT_CUR)[m]):+.2f} pp/yr)   cumulated 1995Q1+: current {np.nansum(RENT_CUR[m]):.1f}, data {np.nansum(R1[m]):.1f} log pts")
pr()
# built on the dbase headline (AU_PQ = au_cpi), so the aggregation identity returns the model's own CPI exactly; the fetched v2 headline differs by
# index rounding only (C2) and is used for nothing else
CORE_IMPL = (dcpi - wf * FOOD - we * EN - wr * R1) / wc
CORE_IMPL_V2 = (H - wf * FOOD - we * EN - wr * R1) / wc
pr("THE CORE LEG (%/q, 1995Q1+)")
for lab, x in (('current: AU_PI_C (HFCE IPD, SA)', CORE), ('CORE_IMPL: CPI ex food/energy/rents (original)', CORE_IMPL),
               ('trimmed mean (SA, 999902)', TM), ('weighted median (SA, 999903)', WM)):
    pr(f"  {lab:48s} {st(x, m)}   corr w/ current {cr(x, CORE, m):+.3f} (y/e {cr(ye(x), ye(CORE), m):+.3f})   corr w/ CORE_IMPL {cr(x, CORE_IMPL, m):+.3f} (y/e {cr(ye(x), ye(CORE_IMPL), m):+.3f})")
pr(f"  CORE_IMPL on the fetched v2 headline instead of AU_PQ: corr {cr(CORE_IMPL_V2, CORE_IMPL, m):.4f}, sd of difference {np.nanstd((CORE_IMPL_V2 - CORE_IMPL)[m], ddof=1):.4f}")
pr(f"  mean diff vs current (pp/yr): CORE_IMPL {4 * np.nanmean((CORE_IMPL - CORE)[m]):+.2f}, trimmed mean {4 * np.nanmean((TM - CORE)[m]):+.2f}")
pr()
pr("WHAT EACH CHOICE DOES TO THE CPI BRIDGE res_AU_PQ_C (x100 = %/q) AND TO res_AU_PI_AU_CORE (%/q), 1995Q1+")
cases = (('current (HFCE core, VA-deflator rent)', CORE, RENT_CUR), ('rents on data, core = HFCE (rents only)', CORE, R1),
         ('rents on data, core = CORE_IMPL (proposed)', CORE_IMPL, R1), ('rents on data, core = trimmed mean', TM, R1))
for lab, c, r in cases:
    piau = wf * FOOD + we * EN + wr * r + wc * c
    rp = dcpi - piau; rc = c - PIC
    pr(f"  {lab:44s} res_AU_PQ_C x100 {st(rp, m)}" + ('   <- zero BY CONSTRUCTION (the identity holds on data)' if c is CORE_IMPL else ''))
    pr(f"  {'':44s} res_AU_PI_AU_CORE {st(rc, m)}")
pr()
for w in (4, 8):
    pr(f"trailing {w}q mean (%/q): rent current {np.nanmean(RENT_CUR[-w:]):+.3f}, CPI rents {np.nanmean(R1[-w:]):+.3f}; core current {np.nanmean(CORE[-w:]):+.3f}, "
       f"CORE_IMPL {np.nanmean(CORE_IMPL[-w:]):+.3f}, trimmed mean {np.nanmean(TM[-w:]):+.3f}; headline {np.nanmean(H[-w:]):+.3f}")
pr(f"launch {dates[-1]}: rent current {RENT_CUR[-1]:+.3f} / CPI rents {R1[-1]:+.3f}; core current {CORE[-1]:+.3f} / CORE_IMPL {CORE_IMPL[-1]:+.3f} / trimmed mean {TM[-1]:+.3f}; headline {H[-1]:+.3f}")
pr('SP.D N6 T0: DONE')
(OUT / 'sp_d_n6_core_rents.txt').write_text('\n'.join(L) + '\n')
with open(OUT / 'sp_d_n6_core_rents.csv', 'w') as fh:
    fh.write('date,cpi_headline,AU_PI_AU,rent_cur,cpi_rents,core_cur_hfce,core_impl,trimmed_mean_sa,weighted_median_sa,food,energy\n')
    for i, q in enumerate(dates):
        fh.write(','.join([q] + [f'{v[i]:.6f}' if np.isfinite(v[i]) else '' for v in (H, PIAU, RENT_CUR, R1, CORE, CORE_IMPL, TM, WM, FOOD, EN)]) + '\n')

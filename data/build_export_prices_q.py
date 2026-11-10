#!/usr/bin/env python3
"""build_export_prices_q.py -- programme XD (export deflators by type, research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md).
READS (raw):
  data/abs_bop_credits_cp_cvm_ipd_2026q2.csv     ABS data API, dataflow BOP (fetched 2026-11-10): goods credit items and services credits,
                                                 current prices (MEASURE 1), chain volumes (2), implicit price indexes (3), SEASONALLY ADJUSTED (TSEST 20)
  data/abs_bop_goods_exports_cvm_ipd_all_2026q2.csv  ABS data API, dataflow BOP_GOODS (fetched 2026-11-10): SITC detail, original (the farm bundle's weights)
  data/farm_series_q.csv                         build_farm_series.py (R412): the farm bundle's SA chain volume and IPD
  data/fred_imf_ag/*.csv                         FRED, IMF primary commodity prices (README there)
  data/abs_rba/rba_i02_commodity.xlsx            RBA I2: all-items and bulk-commodities indexes, US$
  data/real_commodity_prices_q.csv               build_real_commodity_q.py: the quarterly US CPI (AU_PCOM_L's deflator)
WRITES data/export_prices_by_type_q.csv, one row per quarter:
  x_res_sa, n_res_sa  resource exports (BOP items 1400 + 1450 + 1500, the IG3 items), SA chain volume and current prices, $m (ROW XD0)
  p_xres              their price: chained Tornqvist of the three SA IPDs on SA current-price shares (index)
  p_xag, n_ag_sa      the farm bundle's IPD (farm_series_q.csv) and SA nominal = SA volume x IPD / 100, $m
  p_xnr               the non-resource, non-farm bundle's price: chained Tornqvist of the SA IPDs of services (4000), meat (1150), other rural (1300,
                      its nominal net of the farm bundle's SITC part), metals (1550), machinery (1600), transport equipment (1650), other
                      manufactures (1700), other non-rural (1750), goods procured in ports (1800) and non-monetary gold (1900)
  bulk_w              log(RBA bulk US$) - log(RBA all-items US$), quarterly means of monthly (the AU_PBULK_W wedge)
  farm_usd_real       100 log(world price of the farm bundle, US$ / US CPI): IMF prices chained on the bundle's own BOP nominal shares
                      (cereals = wheat 0.8 / barley 0.2; wool = fine 0.7 / coarse 0.3; oil-seeds = rapeseed oil; fibres = cotton; fruit and
                      vegetables and live animals = the IMF food index)
CONTROLS (asserts): C1 x_res_sa keeps the ORIGINAL series' financial-year sums (0.1 %); C2 x_res_sa has no residual seasonality (quarter
dummies on dlog since 1995, p > 0.05) while the original has (p < 0.01); C3 every column gap-free 1993Q1 to the last quarter; C4 each Tornqvist
recursion reproduces its own share-weighted growth (1e-12); C5 p_xres within 10 % of the implied SA price n/x (chain non-additivity bound).
Run from the repo root."""
import pathlib, sys
import numpy as np, pandas as pd
from scipy import stats
R = pathlib.Path(__file__).resolve().parents[1]; D = R / 'data'; OUT = D / 'export_prices_by_type_q.csv'
qk = lambda s: pd.Period(s.replace('-', ''), 'Q')

bc = pd.read_csv(D / 'abs_bop_credits_cp_cvm_ipd_2026q2.csv').dropna(subset=['OBS_VALUE']); bc['q'] = bc.TIME_PERIOD.map(qk)
def bs(it, m, ts=20):
    s = bc[(bc.DATA_ITEM == it) & (bc.MEASURE == m) & (bc.TSEST == ts)].set_index('q').OBS_VALUE.sort_index()
    assert len(s) > 120, f'build_export_prices_q: BOP item {it} measure {m} TSEST {ts} has only {len(s)} quarters'; return s
def tornq(P, W):
    """chained Tornqvist of the IPD columns of P on the nominal weights W; returns (level, max |recursion error|)"""
    P = pd.DataFrame(P).sort_index(); W = pd.DataFrame(W).reindex(P.index).clip(lower=0)
    s = W.div(W.sum(1), axis=0); sb = (s + s.shift(1))/2; dl = np.log(P).diff(); g = (sb*dl).sum(1, min_count=P.shape[1])
    lv = g.cumsum(); f = g.first_valid_index(); lv.loc[:f] = np.nan; lv.loc[P.index[P.index.get_loc(f) - 1]] = 0.0
    err = (lv.diff() - g).abs().max()
    return 100*np.exp(lv), err
O = pd.DataFrame(index=pd.period_range('1985Q1', bc.q.max(), freq='Q'))
# ---- resource exports (ROW XD0: SA volume; the price)
RES = (1400, 1450, 1500)
O['x_res_sa'] = sum(bs(i, 2) for i in RES); O['n_res_sa'] = sum(bs(i, 1) for i in RES)
O['p_xres'], e1 = tornq({i: bs(i, 3) for i in RES}, {i: bs(i, 1) for i in RES})
bg = pd.read_csv(D / 'abs_bop_goods_exports_cvm_ipd_all_2026q2.csv').dropna(subset=['OBS_VALUE']); bg['q'] = bg.TIME_PERIOD.map(qk)
def bgo(it, m): return bg[(bg.DATA_ITEM == it) & (bg.MEASURE == m)].set_index('q').OBS_VALUE.sort_index()
xo = sum(bgo(i, 2) for i in RES)
fy = lambda s: s.groupby([p.year + (1 if p.quarter >= 3 else 0) for p in s.index]).sum()
k = xo.index.intersection(O.x_res_sa.dropna().index); k = k[(k >= pd.Period('1990Q3', 'Q'))]
k = k[:4*(len(k)//4)]
c1 = (fy(O.x_res_sa[k])/fy(xo[k]) - 1).abs().max()
assert c1 < 1e-3, f'build_export_prices_q C1: the SA resource volume does not keep the original financial-year sums ({c1:.2e})'
def seas_p(s):
    d = np.log(s).diff().dropna(); d = d[d.index >= pd.Period('1995Q1', 'Q')]; return stats.f_oneway(*[d[d.index.quarter == j].values for j in (1, 2, 3, 4)]).pvalue
p_sa, p_or = seas_p(O.x_res_sa.dropna()), seas_p(xo)
assert p_sa > 0.05 and p_or < 0.01, f'build_export_prices_q C2: seasonality SA p {p_sa:.3f} (must be > 0.05), original p {p_or:.1e} (must be < 0.01)'
# ---- farm bundle
fm = pd.read_csv(D / 'farm_series_q.csv', comment='#'); fm['q'] = fm.TIME_PERIOD.map(qk); fm = fm.set_index('q')
O['p_xag'] = fm.x_ag_ipd; O['n_ag_sa'] = fm.x_ag_cvm_sa*fm.x_ag_ipd/100
# ---- non-resource, non-farm bundle
n_sitc = (O.n_ag_sa - bs(1200, 1) - bs(1250, 1)).clip(lower=0)
NRI = {'serv': 4000, 'meat': 1150, 'othrur': 1300, 'metals': 1550, 'mach': 1600, 'trans': 1650, 'othman': 1700, 'othnr': 1750, 'ports': 1800, 'gold': 1900}
W = {k: bs(i, 1) for k, i in NRI.items()}; W['othrur'] = (W['othrur'] - n_sitc).clip(lower=0)
O['p_xnr'], e2 = tornq({k: bs(i, 3) for k, i in NRI.items()}, W)
# ---- drivers: the bulk wedge and the world farm-bundle price
i2 = pd.read_excel(D / 'abs_rba' / 'rba_i02_commodity.xlsx', 'Data', header=None); ids = i2.iloc[10].tolist()
body = i2.iloc[11:].copy(); body[0] = pd.to_datetime(body[0], errors='coerce'); body = body.dropna(subset=[0]); body['q'] = body[0].dt.to_period('Q')
def i2q(sid):
    c = ids.index(sid); v = pd.to_numeric(body[c], errors='coerce'); g = v.groupby(body.q).agg(['mean', 'count']); return g['mean'].where(g['count'] == 3)
O['bulk_w'] = np.log(i2q('GRCPBCUSD')) - np.log(i2q('GRCPAIUSD'))
def fred(s):
    d = pd.read_csv(D / 'fred_imf_ag' / f'{s}.csv'); d.columns = ['d', 'v']; d['q'] = pd.to_datetime(d.d).dt.to_period('Q')
    v = pd.to_numeric(d.v, errors='coerce'); g = v.groupby(d.q).agg(['mean', 'count']); return np.log(g['mean'].where(g['count'] == 3))
wl = {k: fred(s) for k, s in [('wheat', 'PWHEAMTUSDM'), ('barley', 'PBARLUSDM'), ('wfine', 'PWOOLFUSDM'), ('wcoarse', 'PWOOLCUSDM'),
                              ('rape', 'PROILUSDM'), ('cotton', 'PCOTTINDUSDM'), ('food', 'PFOODINDEXM')]}
wp = {'cereal': np.exp(0.8*wl['wheat'] + 0.2*wl['barley']), 'wool': np.exp(0.7*wl['wfine'] + 0.3*wl['wcoarse']), 'live': np.exp(wl['food']),
      'fruitveg': np.exp(wl['food']), 'oilseed': np.exp(wl['rape']), 'fibres': np.exp(wl['cotton'])}
def bnom(it): return (bgo(it, 2)*bgo(it, 3)/100).rolling(4, min_periods=4).mean()
farm_usd, e3 = tornq(wp, {'cereal': bnom(1200), 'wool': bnom(1250), 'live': bnom(0), 'fruitveg': bnom(5), 'oilseed': bnom(22), 'fibres': bnom(26)})
rc = pd.read_csv(D / 'real_commodity_prices_q.csv'); rc['q'] = rc.date.map(lambda s: pd.Period(s, 'Q')); uscpi = rc.set_index('q').us_cpi_q
O['farm_usd_real'] = 100*np.log(farm_usd/uscpi)
assert max(e1, e2, e3) < 1e-12, f'build_export_prices_q C4: a Tornqvist recursion error {max(e1, e2, e3):.2e}'
# C3 coverage, from 1993Q1 to the last quarter of the resource data
last = O.x_res_sa.last_valid_index(); W3 = O.loc[pd.Period('1993Q1', 'Q'):last]
miss = {c: int(W3[c].isna().sum()) for c in O.columns}
assert all(v == 0 for c, v in miss.items() if c not in ('farm_usd_real', 'bulk_w')), f'build_export_prices_q C3: gaps {miss}'
for c in ('farm_usd_real', 'bulk_w'):   # foreign series may end a quarter early (monthly publication): carry nothing, report
    assert W3[c].iloc[:-1].isna().sum() == 0, f'build_export_prices_q C3: {c} has gaps before the last quarter'
imp = O.n_res_sa/O.x_res_sa; rel = np.log(O.p_xres/imp); rel = rel - rel.loc[W3.index[-4:]].mean()
assert rel.loc[W3.index].abs().max() < 0.10, f'build_export_prices_q C5: the Tornqvist resource price is {rel.abs().max():.3f} from the implied price'
O = O.loc[:last]; O.index = O.index.astype(str)
with open(OUT, 'w') as f:
    f.write('# build_export_prices_q.py (programme XD): resource (SA, BOP 1400+1450+1500), farm and non-resource export prices; the bulk wedge and the '
            'world farm-bundle price. $m; indexes; logs as stated in the builder\n')
    O.to_csv(f, index_label='date', float_format='%.10g')
print(f'build_export_prices_q: wrote {OUT} ({len(O)} rows to {last}); C1 FY sums {c1:.1e}; C2 seasonality SA p {p_sa:.2f} / original p {p_or:.1e}; '
      f'C5 Tornqvist vs implied resource price max {rel.loc[W3.index].abs().max():.3f}; last row farm_usd_real {O.farm_usd_real.iloc[-1]:.2f}, bulk_w {O.bulk_w.iloc[-1]:.4f}')

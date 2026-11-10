#!/usr/bin/env python3
"""xd_frame.py -- programme XD (export deflators by type, 2026-11-10), Tier 0 data frame. Raw files only; writes evidence/xd_frame.csv.

EXPORT PRICES (implicit, nominal / chain volume, the model's own volume split):
  RES  BOP goods items 1400 + 1450 + 1500 (metal ores and minerals, coal, other mineral fuels): nominal = sum CVM x IPD / 100, volume = sum CVM,
       original (TSEST 10; ABS publishes no SA for these items) -- data/abs_bop_goods_exports_cvm_ipd_all_2026q2.csv (ABS data API, fetched 2026-11-10),
       the same items and measure as build_dbase.m's AU_X_RES.
  AG   the R412 farm bundle, data/farm_series_q.csv: x_ag_cvm_sa and x_ag_ipd (SA nominal = cvm_sa x ipd / 100), as build_dbase.m's AU_X_AG.
  TOT  5206 exports of goods and services, CVM A2304114F (AU_X) and IPD A2303728F (the SP.H2a overlay of AU_P_X_L), SA.
  NR   the residual, exactly as AU_X_NR is: volume TOT - RES - AG, nominal TOT - RES - AG; price = nominal / volume.
DRIVERS: RBA I2 (data/abs_rba/rba_i02_commodity.xlsx, quarterly means of monthly): all items, rural, non-rural, base metals, bulk; A$ and US$.
  data/foreign_prices_q.csv: usd_per_aud, twi_nom (100 log), pf_tp (100 log, the trading-partner price behind the RBA real TWI); pcm_aud = pf_tp - twi_nom
  (the competitor price in A$, AU_PCM_AUD_L's history up to a constant). data/au_industry_deflators_q.csv: market, mining, agriculture VA deflators
  (financial-year values interpolated within the year -- disclosed: their quarterly dynamics are partly the interpolation's)."""
import csv, datetime, math, pathlib, sys
import numpy as np, pandas as pd
R = pathlib.Path('/Users/davidstephan/Documents/AUSPAC'); OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'xd_frame.csv'
qk = lambda s: pd.Period(s.replace('-', ''), 'Q')

bop = pd.read_csv(R / 'data/abs_bop_goods_exports_cvm_ipd_all_2026q2.csv')
assert set(bop.TSEST) == {10} and set(bop.EXP_IMP) == {'EXP'}
bop = bop.dropna(subset=['OBS_VALUE']); bop['q'] = bop.TIME_PERIOD.map(qk)
def item(it, m): return bop[(bop.DATA_ITEM == it) & (bop.MEASURE == m)].set_index('q').OBS_VALUE
cv = {it: item(it, 2) for it in (1400, 1450, 1500)}; ip = {it: item(it, 3) for it in (1400, 1450, 1500)}
F = pd.DataFrame({f'cv{it}': cv[it] for it in cv} | {f'ip{it}': ip[it] for it in ip})
F['x_res'] = sum(F[f'cv{it}'] for it in cv); F['n_res'] = sum(F[f'cv{it}']*F[f'ip{it}']/100 for it in cv)
# the volume the model reads (build_dbase.m: the same CVM file of 2026-09-23) -- compare
old = pd.read_csv(R / 'data/abs_bop_goods_exports_cvm_2026q2.csv'); old = old.dropna(subset=['OBS_VALUE']); old['q'] = old.TIME_PERIOD.map(qk)
oldres = sum(old[(old.DATA_ITEM == it) & (old.MEASURE == 2)].set_index('q').OBS_VALUE for it in (1400, 1450, 1500))
F['x_res_model'] = oldres
fm = pd.read_csv(R / 'data/farm_series_q.csv', comment='#'); fm['q'] = fm.TIME_PERIOD.map(qk); fm = fm.set_index('q')
F['x_ag'] = fm.x_ag_cvm_sa; F['p_ag_ipd'] = fm.x_ag_ipd; F['n_ag'] = fm.x_ag_cvm_sa*fm.x_ag_ipd/100
vol = pd.read_csv(R / 'data/abs_rba/abs_5206_vol.csv', header=None, low_memory=False)
j = [c for c in vol.columns if str(vol.iloc[9, c]) == 'A2304114F'][0]
vv = vol.iloc[10:, [0, j]].dropna(); vv.columns = ['d', 'v']
vv['q'] = pd.to_datetime(vv.d, errors='coerce', dayfirst=True).dt.to_period('Q'); vv = vv.dropna(subset=['q']).set_index('q').v.astype(float)
ipdx = pd.read_excel(R / 'data/abs_rba/abs_5206_ipd.xlsx', 'Data1', header=None)
jj = [c for c in ipdx.columns if str(ipdx.iloc[9, c]) == 'A2303728F'][0]
pp = ipdx.iloc[10:, [0, jj]].dropna(); pp.columns = ['d', 'v']; pp['q'] = pd.to_datetime(pp.d).dt.to_period('Q'); pp = pp.set_index('q').v.astype(float)
F['x_tot'] = vv; F['p_tot_ipd'] = pp; F['n_tot'] = vv*pp/100
F['x_nr'] = F.x_tot - F.x_res_model - F.x_ag
F['n_nr'] = F.n_tot - F.n_res*(F.x_res_model/F.x_res) - F.n_ag   # nominal of the model's resource volume (same IPD)
for k in ('res', 'nr'):
    F[f'p_{k}'] = F[f'n_{k}']/F[f'x_{k}'] if k == 'nr' else F.n_res/F.x_res
F['p_ag'] = F.p_ag_ipd/100
# RBA I2
i2 = pd.read_excel(R / 'data/abs_rba/rba_i02_commodity.xlsx', 'Data', header=None)
ids = i2.iloc[10].tolist(); body = i2.iloc[11:].copy(); body[0] = pd.to_datetime(body[0], errors='coerce'); body = body.dropna(subset=[0])
body['q'] = body[0].dt.to_period('Q')
for sid, nm in [('GRCPAIAD', 'c_all_aud'), ('GRCPAIUSD', 'c_all_usd'), ('GRCPRCAD', 'c_rur_aud'), ('GRCPRCUSD', 'c_rur_usd'), ('GRCPNRAD', 'c_nr_aud'),
                ('GRCPNRUSD', 'c_nr_usd'), ('GRCPBMAD', 'c_bm_aud'), ('GRCPBCAD', 'c_bulk_aud'), ('GRCPBCUSD', 'c_bulk_usd')]:
    c = ids.index(sid); s = body.groupby('q')[c].apply(lambda v: pd.to_numeric(v, errors='coerce').mean() if pd.to_numeric(v, errors='coerce').notna().sum() == 3 else np.nan)
    F[nm] = s
fp = pd.read_csv(R / 'data/foreign_prices_q.csv'); fp['q'] = fp.date.map(lambda s: pd.Period(s, 'Q')); fp = fp.set_index('q')
for c in ('usd_per_aud', 'twi_nom', 'pf_tp', 'oil_usd_real'): F[c] = fp[c]
F['pcm_aud'] = F.pf_tp - F.twi_nom
dfl = pd.read_csv(R / 'data/au_industry_deflators_q.csv'); dfl['q'] = dfl.date.map(lambda s: pd.Period(s, 'Q')); dfl = dfl.set_index('q')
for c in ('defl_market', 'defl_mining', 'defl_agriculture', 'extrapolated'): F[c] = dfl[c]
F = F.sort_index(); F = F[(F.index >= pd.Period('1985Q1', 'Q')) & (F.index <= pd.Period('2026Q2', 'Q'))]
# CONTROLS: the model's resource volume = this file's to 2 % where both exist (the 2026-09-23 vintage vs today's); nominal adds up
ok = F.x_res_model.notna() & F.x_res.notna()
rev = (F.x_res_model[ok]/F.x_res[ok] - 1).abs()
print(f'XD frame: resource volume, model file vs this fetch: max rel diff {rev.max():.4f} ({rev.idxmax()}), mean {rev.mean():.4f}')
ok2 = F[['n_tot', 'n_res', 'n_ag', 'n_nr']].notna().all(1)
print(f'XD frame: nominal adding-up max {(F.n_tot - F.n_res*(F.x_res_model/F.x_res) - F.n_ag - F.n_nr)[ok2].abs().max():.2e} $m; '
      f'shares last 4 q RES {np.mean((F.n_res*(F.x_res_model/F.x_res)/F.n_tot)[ok2][-4:]):.3f} AG {np.mean((F.n_ag/F.n_tot)[ok2][-4:]):.3f} NR {np.mean((F.n_nr/F.n_tot)[ok2][-4:]):.3f}')
F.index = F.index.astype(str); F.to_csv(OUT, index_label='q'); print(f'XD frame: wrote {OUT} ({len(F)} rows, {F.index[0]}..{F.index[-1]})')

# ---- v2 (same day): CLEAN price indices from the BOP dataflow (data/abs_bop_credits_cp_cvm_ipd_2026q2.csv, ABS data API, fetched 2026-11-10):
# current prices (1), chain volumes (2), implicit price indexes (3), SEASONALLY ADJUSTED (TSEST 20), 1985Q1-2026Q2. The residual volume TOT - RES - AG
# is a chain-volume residual, NOT additive, so nominal / residual volume is a biased price far from the reference year; a Tornqvist index of the
# components' own IPDs on their nominal shares is the clean price of the same bundle.
bc = pd.read_csv(R / 'data/abs_bop_credits_cp_cvm_ipd_2026q2.csv').dropna(subset=['OBS_VALUE']); bc['q'] = bc.TIME_PERIOD.map(qk)
def bs(it, m, ts=20): return bc[(bc.DATA_ITEM == it) & (bc.MEASURE == m) & (bc.TSEST == ts)].set_index('q').OBS_VALUE.sort_index()
F = pd.read_csv(OUT, index_col='q'); F.index = pd.PeriodIndex(F.index, freq='Q')
def tornq(items, nom):
    """chain Tornqvist of IPDs (dict name -> IPD series) on nominal weights (dict name -> CP series); level 1 in the first common quarter"""
    P = pd.DataFrame(items).sort_index(); W = pd.DataFrame(nom).sort_index().reindex(P.index); W = W.clip(lower=0)
    s = W.div(W.sum(1), axis=0); sbar = (s + s.shift(1))/2; dl = np.log(P).diff()
    g = (sbar*dl).sum(1, min_count=len(items)); ok = g.notna()
    lv = g.where(ok).cumsum(); first = ok.idxmax(); lv.loc[:first] = np.nan; lv.loc[first - 1] = 0.0
    return np.exp(lv.reindex(P.index))
RESI = (1400, 1450, 1500)
F['p_res_t'] = tornq({i: bs(i, 3) for i in RESI}, {i: bs(i, 1) for i in RESI})
F['p_res_impl_sa'] = sum(bs(i, 1) for i in RESI)/sum(bs(i, 2) for i in RESI)
F['x_res_sa'] = sum(bs(i, 2) for i in RESI); F['n_res_sa'] = sum(bs(i, 1) for i in RESI)
# the farm bundle's SITC part of 'other rural' (1300): bundle nominal - cereals - wool (SA), so NR's rural part = meat + (1300 - that)
n_sitc = (F.n_ag - bs(1200, 1) - bs(1250, 1)).clip(lower=0)
nrw = {'serv': bs(4000, 1), 'meat': bs(1150, 1), 'othrur': (bs(1300, 1) - n_sitc).clip(lower=0), 'metals': bs(1550, 1), 'mach': bs(1600, 1),
       'trans': bs(1650, 1), 'othman': bs(1700, 1), 'othnr': bs(1750, 1), 'ports': bs(1800, 1), 'gold': bs(1900, 1)}
nrp = {'serv': bs(4000, 3), 'meat': bs(1150, 3), 'othrur': bs(1300, 3), 'metals': bs(1550, 3), 'mach': bs(1600, 3), 'trans': bs(1650, 3),
       'othman': bs(1700, 3), 'othnr': bs(1750, 3), 'ports': bs(1800, 3), 'gold': bs(1900, 3)}
F['p_nr_t'] = tornq(nrp, nrw)
for k in nrp: F[f'pc_{k}'] = nrp[k]; F[f'nc_{k}'] = nrw[k]
F['p_man_t'] = tornq({k: nrp[k] for k in ('mach', 'trans', 'othman', 'othnr')}, {k: nrw[k] for k in ('mach', 'trans', 'othman', 'othnr')})
F['p_nrcom_t'] = tornq({k: nrp[k] for k in ('meat', 'othrur', 'metals', 'gold')}, {k: nrw[k] for k in ('meat', 'othrur', 'metals', 'gold')})
F['p_nrcost_t'] = tornq({k: nrp[k] for k in ('serv', 'mach', 'trans', 'othman', 'othnr', 'ports')}, {k: nrw[k] for k in ('serv', 'mach', 'trans', 'othman', 'othnr', 'ports')})
# seasonality the original resource volume puts into the model's residual X_NR: quarter-dummy F on dlog, original vs SA
from scipy import stats
def seas(s):
    d = np.log(s).diff().dropna(); d = d[d.index >= pd.Period('1995Q1', 'Q')]; g = [d[d.index.quarter == k].values for k in (1, 2, 3, 4)]
    return stats.f_oneway(*g).pvalue, max(np.mean(x) for x in g) - min(np.mean(x) for x in g)
po, ro = seas(F.x_res_model.dropna()); ps_, rs_ = seas(F.x_res_sa.dropna())
print(f'XD frame v2: resource volume seasonality since 1995 (quarter-mean dlog spread): ORIGINAL (the model) {ro*100:.2f} pp, p {po:.1e}; SA {rs_*100:.2f} pp, p {ps_:.2f}')
k = F.p_nr_t.notna() & F.p_nr.notna()
rel = np.log(F.p_nr[k]) - np.log(F.p_nr_t[k]); rel = rel - rel.iloc[-4:].mean()
print(f'XD frame v2: residual-volume NR price vs the Tornqvist NR price (log, 0 at the last year): {rel.loc[:"1995Q4"].mean():+.3f} in 1990-95, {rel.loc["2005Q1":"2005Q4"].mean():+.3f} in 2005, {rel.loc["2012Q1":"2012Q4"].mean():+.3f} in 2012')
kr = F.p_res_t.notna() & F.p_res.notna(); rr_ = np.log(F.p_res[kr]) - np.log(F.p_res_t[kr]); rr_ = rr_ - rr_.iloc[-4:].mean()
print(f'XD frame v2: implied RES price vs Tornqvist: range {rr_.min():+.3f}..{rr_.max():+.3f}')
F.index = F.index.astype(str); F.to_csv(OUT, index_label='q'); print(f'XD frame v2: wrote {OUT}')

# ---- v3: the WORLD PRICE OF THE FARM BUNDLE (US$ and A$), from FRED's IMF primary commodity prices (data/fred_imf_ag/, README there), chained
# Tornqvist on the bundle's own BOP nominal shares (data/abs_bop_goods_exports_cvm_ipd_all_2026q2.csv: 1200 cereals, 1250 wool, SITC 00 live animals,
# 05 fruit and vegetables, 22 oil-seeds, 26 textile fibres). Mapping: cereals = wheat 0.8 / barley 0.2 (geometric); wool = fine 0.7 / coarse 0.3;
# oil-seeds = rapeseed oil; fibres = cotton; fruit and vegetables and live animals = the IMF food index (no better series covers 1992-2010).
def fred(s):
    d = pd.read_csv(R / 'data' / 'fred_imf_ag' / f'{s}.csv'); d.columns = ['d', 'v']; d['q'] = pd.to_datetime(d.d).dt.to_period('Q')
    d['v'] = pd.to_numeric(d.v, errors='coerce'); g = d.groupby('q').v.agg(['mean', 'count']); return g['mean'].where(g['count'] == 3)
wl = {k: np.log(fred(s)) for k, s in [('wheat', 'PWHEAMTUSDM'), ('barley', 'PBARLUSDM'), ('wfine', 'PWOOLFUSDM'), ('wcoarse', 'PWOOLCUSDM'),
                                       ('rape', 'PROILUSDM'), ('cotton', 'PCOTTINDUSDM'), ('food', 'PFOODINDEXM')]}
wp = {'cereal': np.exp(0.8*wl['wheat'] + 0.2*wl['barley']), 'wool': np.exp(0.7*wl['wfine'] + 0.3*wl['wcoarse']), 'live': np.exp(wl['food']),
      'fruitveg': np.exp(wl['food']), 'oilseed': np.exp(wl['rape']), 'fibres': np.exp(wl['cotton'])}
def bnom(it):
    c = bop[(bop.DATA_ITEM == it) & (bop.MEASURE == 2)].set_index('q').OBS_VALUE; p = bop[(bop.DATA_ITEM == it) & (bop.MEASURE == 3)].set_index('q').OBS_VALUE
    return (c*p/100).sort_index().rolling(4, min_periods=4).mean()   # 4-quarter nominal weights (the items are original data)
bw = {'cereal': bnom(1200), 'wool': bnom(1250), 'live': bnom(0), 'fruitveg': bnom(5), 'oilseed': bnom(22), 'fibres': bnom(26)}
F = pd.read_csv(OUT, index_col='q'); F.index = pd.PeriodIndex(F.index, freq='Q')
F['c_farm_usd'] = tornq(wp, bw); F['c_farm_aud'] = F.c_farm_usd/F.usd_per_aud
print(f'XD frame v3: farm-bundle world price from {F.c_farm_usd.first_valid_index()} to {F.c_farm_usd.last_valid_index()}; corr(dlog, RBA rural US$) '
      f'{np.log(F.c_farm_usd).diff().corr(np.log(F.c_rur_usd).diff()):.2f}')
F.index = F.index.astype(str); F.to_csv(OUT, index_label='q'); print(f'XD frame v3: wrote {OUT}')

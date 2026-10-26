#!/usr/bin/env python3
"""sp_d_n7_tier0.py -- SP.D row N7 Tier 0 (R349, register §1.-1038; audit AUDIT_SP_HISTORY_REAUDIT_2026-10-27.md row N7).
READ-ONLY: reads auspac/data/dbase_updated.mat (the dbase the joint model launches from) and raw ABS/RBA files already in data/abs_rba/.
Writes evidence/sp_d_t0/sp_d_n7_tier0.txt and evidence/sp_d_t0/sp_d_n7_series.csv. No MATLAB, no download, no model change.

Items: AU_CG_K, AU_I_G_GAP, AU_TO_GAP, AU_S_H_GAP, AU_REV_RES_GAP + twins (AU_B_G_RES, AU_TAU_G_RES, AU_W_G_RES, AU_GOV_DEBT_RES).
Parameters are READ from auspac/aux/auspac_model_object.json (never hard-coded). Run from the repo root."""
import json, csv, datetime, pathlib, re
import numpy as np, scipy.io as sio, scipy.sparse as sp, scipy.sparse.linalg as spl, openpyxl, pandas as pd

ROOT = pathlib.Path(__file__).resolve().parents[5]
assert (ROOT / 'auspac' / 'model' / 'consumption_joint.mod').exists(), 'run inside the AUSPAC repo'
OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_d_t0'
OUT.mkdir(parents=True, exist_ok=True)
A = ROOT / 'data' / 'abs_rba'
lines = []
def P(*a):
    s = ' '.join(str(x) for x in a); print(s); lines.append(s)

# ---------------------------------------------------------------- dbase + parameters
m = sio.loadmat(ROOT / 'auspac' / 'data' / 'dbase_updated.mat')
names = [str(x[0][0]) for x in m['NAMES__']]; D = m['DATA__']; init = str(m['INIT__'][0])
y0, q0 = int(init[:4]), int(init[5:]); T = D.shape[0]
K0 = y0 * 4 + q0 - 1                                  # absolute quarter key of row 0
lab = lambda t: '%dQ%d' % ((K0 + t) // 4, (K0 + t) % 4 + 1)
def S(n):
    assert n in names, n; return D[:, names.index(n)].astype(float)
L = T - 1
assert lab(L) == '2026Q2', 'the dbase launch is not 2026Q2 (%s) -- re-read before trusting the numbers' % lab(L)
MO = json.load(open(ROOT / 'auspac' / 'aux' / 'auspac_model_object.json'))
PAR = {p['name']: p['value'] for p in MO['param']}
p = lambda n: float(PAR[n])
P('SP.D N7 Tier 0 -- dbase %s..%s (launch %s); model object mod_sha1 %s' % (lab(0), lab(L), lab(L), MO['stamp']['mod_sha1'][:12]))

def stats(x, name):
    f = np.isfinite(x); v = x[f]; i = np.where(f)[0]
    return '%-26s %s..%s n=%3d mean %+.4f sd %.4f min %+.4f max %+.4f launch %+.4f' % (name, lab(i[0]), lab(i[-1]), len(v), v.mean(), v.std(ddof=1), v.min(), v.max(), x[i[-1]])
def corr(a, b):
    f = np.isfinite(a) & np.isfinite(b); return np.corrcoef(a[f], b[f])[0, 1], int(f.sum())
def hp(y, lam=1600.0):          # the build_household_bs_q.py HP (R293 convention), sparse solve
    n = len(y); Dm = sp.diags([1.0, -2.0, 1.0], [0, 1, 2], shape=(n - 2, n))
    tau = spl.spsolve((sp.identity(n, format='csc') + lam * (Dm.T @ Dm)).tocsc(), y)
    foc = (tau - y) + lam * (Dm.T @ (Dm @ tau)); assert np.max(np.abs(foc)) < 1e-8, 'HP first-order condition'
    return tau
def x11_additive(y):            # one classical X-11 pass, ADDITIVE (build_govt_accounts_q.py's algorithm), here applied to LOGS
    n = len(y); kq = np.arange(n) % 4
    def ma2x4(x):
        o = np.full(len(x), np.nan)
        for t in range(2, len(x) - 2): o[t] = (0.5 * x[t-2] + x[t-1] + x[t] + x[t+1] + 0.5 * x[t+2]) / 4.0
        return o
    Tr = ma2x4(y); SI = y - Tr; w = np.array([1, 2, 3, 3, 3, 2, 1]) / 15.0; S1 = np.full(n, np.nan)
    for q in range(4):
        idx = np.array([t for t in range(n) if kq[t] == q and np.isfinite(SI[t])]); v = SI[idx]; s = np.full(len(v), np.nan)
        for i in range(3, len(v) - 3): s[i] = np.dot(w, v[i-3:i+4])
        g = np.where(np.isfinite(s))[0]; s[:g[0]] = s[g[0]]; s[g[-1]+1:] = s[g[-1]]; S1[idx] = s
        for t in range(n):
            if kq[t] == q and not np.isfinite(S1[t]): S1[t] = s[0] if t < idx[0] else s[-1]
    M = ma2x4(S1)
    for t in range(n):
        if not np.isfinite(M[t]): lo = min(max(t - 2, 0), n - 4); M[t] = S1[lo:lo+4].mean()
    return y - (S1 - M)
def abs_ts(fname, sid, sheet='Data1'):
    """{absolute quarter key: value} from an ABS time-series workbook (series ID in row 10)."""
    wb = openpyxl.load_workbook(A / fname, read_only=True, data_only=True)
    rows = list(wb[sheet].iter_rows(values_only=True)); ids = list(rows[9]); j = ids.index(sid); out = {}
    for r in rows[10:]:
        if isinstance(r[0], datetime.datetime) and r[j] not in (None, ''):
            out[r[0].year * 4 + (r[0].month - 1) // 3] = float(r[j])
    return out
def on_dbase(d):
    return np.array([d.get(K0 + t, np.nan) for t in range(T)])
csv_cols = {'date': [lab(t) for t in range(T)]}

# ================================================================ 1. AU_CG_K
P('\n=== 1. AU_CG_K (smoothed expected real capital gain on capital goods; joint :2495, read by AU_RKB_GAP :2420)')
rpk = S('AU_RP_K'); cg = S('AU_CG_K'); rho = p('au_rho_cg')
i0 = int(np.where(np.isfinite(cg))[0][0])
re_cg = np.full(T, np.nan); re_cg[i0] = 0.0
for t in range(i0 + 1, T): re_cg[t] = rho * re_cg[t-1] + (1 - rho) * (rpk[t] - rpk[t-1])
P('  law reproduced from AU_RP_K (rho_cg %.3f, seed 0 at %s): max |diff| %.2e' % (rho, lab(i0), np.nanmax(np.abs(re_cg - cg))))
drpk = np.r_[np.nan, np.diff(rpk)]
P('  ' + stats(cg, 'AU_CG_K (history)')); P('  ' + stats(drpk, 'dAU_RP_K (realised, data)'))
P('  corr(AU_CG_K, 8q mean of dRP_K) %.3f' % corr(cg, pd.Series(drpk).rolling(8).mean().values)[0])
P('  seed weight at launch rho^(L-i0) = %.4f (the 0 seed is immaterial)' % rho ** (L - i0))
P('  model SS of AU_CG_K = 0; data mean of dRP_K %+.4f %%/q (relative capital-goods price trend) -> launch value %+.4f is a TREND, not a cycle' % (np.nanmean(drpk), cg[L]))
P('  user-cost leg at launch: -au_rkb_cgk*AU_CG_K = %+.4f %%/q (sd AU_RKB_GAP %.3f); half-life of the launch value %.1f q' %
  (-p('au_rkb_cgk') * cg[L], np.nanstd(S('AU_RKB_GAP'), ddof=1), np.log(0.5) / np.log(rho)))
csv_cols['AU_CG_K_hist'] = cg

# ================================================================ 2. AU_I_G_GAP
P('\n=== 2. AU_I_G_GAP (effective interest rate on government net financial liabilities, gap to i_ss+tp_ss; joint :2864, read by AU_B_G :2885, AU_B_G_RES :2906, AU_YF_G :2936)')
i10 = S('AU_I10Y_GAP'); ig = S('AU_I_G_GAP'); ri = p('au_rho_i_asset'); Jss = p('au_i_ss') + p('au_tp_ss')
re_ig = np.zeros(T)                                  # fiscal.m:316-346: seed 0 at the first row (p0), the law from the next quarter
for t in range(1, T): re_ig[t] = (1 - ri) * i10[t] + ri * re_ig[t-1]
P('  law reproduced from AU_I10Y_GAP (rho %.3f, seed 0 at %s): max |diff| %.2e' % (ri, lab(0), np.max(np.abs(re_ig - ig))))
P('  identical to AU_I_F_GAP: %s' % np.allclose(ig, S('AU_I_F_GAP')))
P('  ' + stats(ig, 'AU_I_G_GAP (history)')); P('  ' + stats(i10, 'AU_I10Y_GAP (data)'))
P('  seed weight at launch rho^%d = %.4f; mean lag of the stock 1/(1-rho) = %.0f q' % (T, ri ** T, 1 / (1 - ri)))
# (a) seed sensitivity: pre-sample from the RBA F2 historical 10-year yield (data/abs_rba/rba_f2_hist_monthly.xls, col '10 yrs')
h = pd.read_excel(A / 'rba_f2_hist_monthly.xls', sheet_name='Data', header=None)
assert str(h.iloc[4, 4]).strip() == '10 yrs', 'F2 historical: 10-year column moved'
h = h.iloc[11:]; h = h[pd.to_datetime(h[0], errors='coerce').notna()]
n10m = pd.Series(pd.to_numeric(h[4], errors='coerce').values, index=pd.to_datetime(h[0]).dt.to_period('M')).dropna()
n10q = n10m.groupby(n10m.index.asfreq('Q')).mean()
pre = n10q[n10q.index < pd.Period('%dQ%d' % (y0, q0), 'Q')]
ibar0 = S('AU_IBAR')[0] if 'AU_IBAR' in names else np.nan
gpre = pre.values / 4 - (ibar0 + p('au_tp_ss'))       # the pre-sample gap held to the 1993Q1 anchor (DISCLOSED approximation)
s = 0.0
for v in gpre: s = (1 - ri) * v + ri * s
alt = np.zeros(T); alt[0] = (1 - ri) * i10[0] + ri * s   # the seed row carries the pre-sample stock instead of 0
for t in range(1, T): alt[t] = (1 - ri) * i10[t] + ri * alt[t-1]
P('  (a) seed from %s..%s F2 10y (gap to the %s anchor AU_IBAR %.4f + tp_ss): seed %+.4f -> launch %+.4f (vs %+.4f now); history corr %.3f, mean %+.4f' %
  (pre.index[0], pre.index[-1], lab(0), ibar0, s, alt[L], ig[L], corr(alt, ig)[0], alt.mean()))
csv_cols['AU_I_G_GAP_hist'] = ig; csv_cols['AU_I_G_GAP_f2seed'] = alt
# (b) the launch level against ABS 5512 quarterly GFS (only three quarters in the file: Sep-2025..Mar-2026)
wb = openpyxl.load_workbook(A / 'abs_5512_gfs_quarterly.xlsx', read_only=True, data_only=True)
def gfs(sheet, label):
    for r in wb[sheet].iter_rows(values_only=True):
        if r[0] is not None and str(r[0]).strip().lower() == label.lower():
            return np.array([float(x) for x in r[1:4]])
    raise KeyError((sheet, label))
int_oth = gfs('Table 1', 'Other interest expenses'); int_sup = gfs('Table 1', 'Interest on defined benefit superannuation'); int_inc = gfs('Table 1', 'Interest income')
debt = sum(gfs(tb, lb) for tb in ('Table 13', 'Table 14') for lb in ('Debt securities', 'Other loans and placements', 'Advances', 'Currency and deposits'))
nfw = gfs('Table 13', 'Net financial worth') + gfs('Table 14', 'Net financial worth')
gross = 100 * int_oth / debt                                   # %/q
net_on_nfw = 100 * (int_oth + int_sup - int_inc) / (-nfw)
P('  (b) ABS 5512 Sep25/Dec25/Mar26 (Cwlth T13 + States T14 balance sheets; all-levels T1 interest):')
P('      gross: other interest expenses / (debt securities+loans+advances+deposits) = %s %%/q  -> gap %s' % (np.round(gross, 3), np.round(gross - Jss, 3)))
P('      net:   (interest exp incl. super - interest income) / -net financial worth = %s %%/q -> gap %s' % (np.round(net_on_nfw, 3), np.round(net_on_nfw - Jss, 3)))
P('      model: i_ss+tp_ss = %.4f %%/q; AU_I_G_GAP 2025Q3..2026Q1 = %s -> effective rate %s %%/q' % (Jss, np.round(ig[L-3:L], 3), np.round(ig[L-3:L] + Jss, 3)))
ylast = S('AU_YEN'); wg = S('AU_W_G_GAP') + p('au_w_G_ss')
P('      the interest leg of AU_B_G applies the rate to W_G = nfp/AU_YEN (%.3f at launch, data SP.M1b), i.e. a NET concept; the gross GFS rate is the clean data object' % wg[L])
P('      size: 1 pp/q on the rate moves AU_B_G by %.4f (fraction of quarterly GDP)' % (wg[L] / 100))

# ================================================================ 3. AU_TO_GAP
P('\n=== 3. AU_TO_GAP (housing turnover gap; joint :2963 with res_AU_TO, read by AU_D2Y_GAP :2966)')
to = S('AU_TO_GAP'); P('  ' + stats(to, 'AU_TO_GAP (history, law)')); P('  ' + stats(S('res_AU_TO'), 'res_AU_TO (history)'))
houses = ['A83728543L', 'A83728575F', 'A83728547W', 'A83728579R', 'A83728551L', 'A83728583F', 'A83728555W', 'A83728587R', 'A83728559F', 'A83728591F',
          'A83728563W', 'A83728595R', 'A83728567F', 'A83728599X', 'A83728571W']
attached = ['A83728544R', 'A83728576J', 'A83728548X', 'A83728580X', 'A83728552R', 'A83728584J', 'A83728556X', 'A83728588T', 'A83728560R', 'A83728592J',
            'A83728564X', 'A83728596T', 'A83728568J', 'A83728600W', 'A83728572X']
capitals_h = houses[0::2]                                  # the eight capital-city house series (from 2002Q1)
tr = {sid: abs_ts('abs_6432_643202_transfers.xlsx', sid) for sid in houses + attached}
def total(ids):
    ks = sorted(set.intersection(*[set(tr[i]) for i in ids])); return {k: sum(tr[i][k] for i in ids) for k in ks}
tot = total(houses + attached); cap = total(capitals_h)
P('  ABS 6432.0 Table 2 transfers (ORIGINAL): all dwellings, all regions %dQ%d..%dQ%d (%d q); capital-city houses %dQ%d..%dQ%d (%d q)' %
  (min(tot) // 4, min(tot) % 4 + 1, max(tot) // 4, max(tot) % 4 + 1, len(tot), min(cap) // 4, min(cap) % 4 + 1, max(cap) // 4, max(cap) % 4 + 1, len(cap)))
dw = abs_ts('abs_6432_643201.xlsx', 'A83728645A')        # number of residential dwellings, Australia ('000), from 2011Q3
def gapseries(d, rate=False):
    ks = sorted(d); assert ks == list(range(ks[0], ks[-1] + 1)), 'gap in transfers'
    y = np.log(np.array([d[k] for k in ks])); ysa = x11_additive(y)
    if rate:
        ks2 = [k for k in ks if k in dw]; ysa = np.array([ysa[ks.index(k)] - np.log(dw[k] * 1000) for k in ks2]); ks = ks2
    g = ysa - hp(ysa); return {k: g[i] for i, k in enumerate(ks)}, {k: ysa[i] for i, k in enumerate(ks)}
g_tot, sa_tot = gapseries(tot); g_cap, _ = gapseries(cap); g_rate, sa_rate = gapseries(tot, rate=True)
for nm, g in (('data: log SA transfers (all) - HP1600', g_tot), ('data: capital-city houses - HP1600', g_cap), ('data: transfers/dwellings - HP1600', g_rate)):
    x = on_dbase(g); c, n = corr(x, to)
    P('  ' + stats(x, nm[:26]) + ' | corr with law %.3f (n %d); sd ratio data/law %.2f' % (c, n, np.nanstd(x, ddof=1) / np.nanstd(to[np.isfinite(x)], ddof=1)))
# the last quarter's ORIGINAL count is incomplete (late registrations, see the recency line) -- the same build with the data ending one quarter earlier
tot_x = {k: v for k, v in tot.items() if k < max(tot)}; g_x, _ = gapseries(tot_x); xx = on_dbase(g_x)
P('  ' + stats(xx, 'data ending %dQ%d (all)' % (max(tot_x) // 4, max(tot_x) % 4 + 1)) + ' | corr with law %.3f; value at %s %+.4f (with the last quarter: %+.4f)' %
  (corr(xx, to)[0], lab(L - 1), xx[L - 1], on_dbase(g_tot)[L - 1]))
x = on_dbase(g_tot); csv_cols['AU_TO_GAP_hist'] = to; csv_cols['TO_data_alltransfers_hp'] = x; csv_cols['TO_data_capitals_hp'] = on_dbase(g_cap)
# recency check: the last quarters of the ORIGINAL count against the same quarter a year before (late registrations are added in later releases [inferred])
ks = sorted(tot); P('  latest original counts: ' + ', '.join('%dQ%d %d (yoy %+.1f%%)' % (k // 4, k % 4 + 1, tot[k], 100 * (tot[k] / tot[k-4] - 1)) for k in ks[-4:]))
# implied residual of the existing law on data lags, and the D2Y residual it would leave
dlnph = S('AU_DLN_PH'); stamp = S('AU_TAU_STAMP_GAP'); igap = S('AU_I_GAP')
res = np.full(T, np.nan)
for t in range(1, T):
    if np.isfinite(x[t]) and np.isfinite(x[t-1]):
        res[t] = x[t] - (p('au_rho_to') * x[t-1] + p('au_a_to_ph') * dlnph[t-1] - p('au_a_to_stamp') * stamp[t-1] - p('au_a_to_r') * igap[t-1] / 100)
P('  ' + stats(res, 'res_AU_TO if TO on data') + ' | law-implied part sd %.4f' % np.nanstd((x - res)[np.isfinite(res)], ddof=1))
d2y = S('AU_D2Y_GAP'); rd_now = S('res_AU_D2Y')
rd_new = np.full(T, np.nan)
for t in range(1, T):
    if np.isfinite(x[t-1]) and np.isfinite(d2y[t]) and np.isfinite(d2y[t-1]): rd_new[t] = d2y[t] - (p('au_rho_d2y') * d2y[t-1] + p('au_a_d2y_to') * x[t-1])
f = np.isfinite(rd_new)
P('  res_AU_D2Y on the data window: now sd %.4f mean %+.4f -> with TO on data sd %.4f mean %+.4f (n %d)' % (np.std(rd_now[f], ddof=1), rd_now[f].mean(), np.std(rd_new[f], ddof=1), rd_new[f].mean(), f.sum()))
P('  launch: AU_TO_GAP law %+.4f vs data %+.4f; first-forecast-quarter D2Y leg a_d2y_to*TO = %+.5f vs %+.5f' % (to[L], x[L], p('au_a_d2y_to') * to[L], p('au_a_d2y_to') * x[L]))
# ---- the ROW VARIANT fixed for SP.D-N7a (C0 targets): last quarter dropped if its yoy < -15 %, the gap carried flat to the launch
kmax = max(tot); drop = tot[kmax] / tot[kmax - 4] - 1 < -0.15
g_row = g_x if drop else g_tot; xr = on_dbase(g_row); lr = int(np.where(np.isfinite(xr))[0][-1]); xr[lr + 1:] = xr[lr]
rr = np.full(T, np.nan); rd2 = np.full(T, np.nan)
for t in range(1, T):
    if np.isfinite(xr[t]) and np.isfinite(xr[t-1]):
        rr[t] = xr[t] - (p('au_rho_to') * xr[t-1] + p('au_a_to_ph') * dlnph[t-1] - p('au_a_to_stamp') * stamp[t-1] - p('au_a_to_r') * igap[t-1] / 100)
    if np.isfinite(xr[t-1]) and np.isfinite(d2y[t]) and np.isfinite(d2y[t-1]): rd2[t] = d2y[t] - (p('au_rho_d2y') * d2y[t-1] + p('au_a_d2y_to') * xr[t-1])
P('  ROW VARIANT (last quarter dropped: %s; flat from %s): TO launch %+.4f | res_AU_TO %s..%s mean %+.4f sd %.4f | res_AU_D2Y (same window) mean %+.4f sd %.4f | D2Y leg Q1 %+.5f' %
  (drop, lab(lr), xr[L], lab(int(np.where(np.isfinite(rr))[0][0])), lab(L), np.nanmean(rr), np.nanstd(rr, ddof=1), np.nanmean(rd2), np.nanstd(rd2, ddof=1), p('au_a_d2y_to') * xr[L]))
csv_cols['TO_data_row_variant'] = xr
P('  transmission to consumption: TO -> D2Y (x%.2f) -> DSR (x%.2f, c_dsr %.6f) and -> WEALTH (-kappa_debt %.2f x (1-rho_wlth) %.2f, c_w %.3f): weak channel [stated: parameters]' %
  (p('au_a_d2y_to'), p('au_kappa_dsr_d2y'), p('au_c_dsr'), p('au_kappa_debt'), 1 - p('au_rho_wlth'), p('au_c_w')))

# ================================================================ 4. AU_S_H_GAP
P('\n=== 4. AU_S_H_GAP (household saving gap; joint :2978 residual-free identity, read by AU_FWSTOCK_GAP :2990)')
sh = S('AU_S_H_GAP')
re_sh = p('au_w_sav_l') * S('AU_WT_H_REAL_GAP') + p('au_w_sav_t') * S('AU_TR_H_REAL_GAP') + p('au_w_sav_p') * S('AU_PROP_H_REAL_GAP') \
        - p('au_c_share_sav') * (np.log(S('AU_HH_COR')) - S('AU_HH_OCOR_L'))
i9 = int(np.where(np.isfinite(sh))[0][0])
P('  identity reproduced from its four DATA-based inputs from %s on: max |diff| %.2e; the seed quarter %s is 0 by construction (identity on data %+.4f)' % (lab(i9 + 1), np.nanmax(np.abs(re_sh[i9+1:] - sh[i9+1:])), lab(i9), re_sh[i9]))
P('  ' + stats(sh, 'AU_S_H_GAP (history)'))
ns = abs_ts('abs_5206_household_income.xlsx', 'A2302837X'); gdi = abs_ts('abs_5206_household_income.xlsx', 'A2302939L')
sr = {k: ns[k] / gdi[k] for k in ns if k in gdi}; ks = sorted(sr); srv = np.array([sr[k] for k in ks]); srg = srv - hp(srv)
sr_d = on_dbase({k: srv[i] for i, k in enumerate(ks)}); sr_hp = on_dbase({k: srg[i] for i, k in enumerate(ks)})
sr_launch = sr_d - sr_d[L]
for nm, v in (('saving/GDI (5206 SA) - HP', sr_hp), ('saving/GDI minus launch', sr_launch)):
    c, n = corr(v, sh); cd, _ = corr(np.r_[np.nan, np.diff(v)], np.r_[np.nan, np.diff(sh)])
    P('  ' + stats(v, nm) + ' | corr level %.3f, corr q/q change %.3f (n %d)' % (c, cd, n))
csv_cols['AU_S_H_GAP_hist'] = sh; csv_cols['saving_ratio_5206_hp'] = sr_hp
fw = S('AU_FWSTOCK_GAP'); rf = S('res_AU_FW')
P('  launch: AU_S_H_GAP %+.4f -> s_fw*S_H(-1) in the first forecast quarter %+.5f (AU_FWSTOCK_GAP %+.4f, data); res_AU_FW sd %.4f' % (sh[L], p('au_s_fw') * sh[L], fw[L], np.nanstd(rf, ddof=1)))

# ================================================================ 5. AU_REV_RES_GAP and the resource twins
P('\n=== 5. AU_REV_RES_GAP (resource revenue gap, %% of GDP; joint :2921, residual-free) and twins AU_B_G_RES :2906, AU_W_G_RES :2909, AU_TAU_G_RES :2912, AU_GOV_DEBT_RES :2924')
rev = S('AU_REV_RES_GAP'); gos = S('AU_GOS_M'); vn = S('AU_VN_M'); yen = S('AU_YEN')
re_rev = 100 * p('au_chi_cit_gos') * (gos / yen - p('au_gosm_y0')) + 100 * p('au_chi_roy_vn') * (np.r_[np.nan, vn[:-1] / yen[:-1]] - p('au_vnm_y0'))
P('  law reproduced from AU_GOS_M, AU_VN_M, AU_YEN (data): max |diff| %.2e over %s..%s (row 0 seeded contemporaneously)' % (np.nanmax(np.abs(re_rev[1:] - rev[1:])), lab(1), lab(L)))
P('  ' + stats(rev, 'AU_REV_RES_GAP (history)'))
P('  chi_cit_gos %.4f chi_roy_vn %.4f (production chi / s_vn0, NL5-D3, unit price pass-through DISCLOSED); base gosm_y0 %.4f vnm_y0 %.4f (launch constants)' %
  (p('au_chi_cit_gos'), p('au_chi_roy_vn'), p('au_gosm_y0'), p('au_vnm_y0')))
for n in ('AU_B_G_RES', 'AU_TAU_G_RES', 'AU_W_G_RES', 'AU_GOV_DEBT_RES', 'AU_TAU_G_GAP', 'AU_TR_H_FISC', 'AU_TR_H_REAL_GAP'):
    P('  ' + stats(S(n), n))
leg = (1 - p('au_rho_tr')) * p('au_alpha_tr_tauG') * (S('AU_TAU_G_GAP') - S('AU_TAU_G_RES')) / p('au_tau_G_ss')
leg_nores = (1 - p('au_rho_tr')) * p('au_alpha_tr_tauG') * S('AU_TAU_G_GAP') / p('au_tau_G_ss')
P('  transfers-law leg (1-rho_tr)*alpha_tr_tauG*(TAU_G_GAP-TAU_G_RES)/tau_G_ss: launch %+.4f (of which -TAU_G_RES part %+.4f); history sd %.4f' %
  (leg[L], leg[L] - leg_nores[L], np.nanstd(leg, ddof=1)))
P('  -> this leg enters AU_TR_H_REAL_GAP in the FIRST forecast quarter (TR_H launch %+.4f, data SP.M1c; its law residual absorbs it on history)' % S('AU_TR_H_REAL_GAP')[L])
P('  AU_GOV_DEBT_RES: read by nothing (register §1.-471); its history accumulates -REV and ends at %+.2f (reporting only)' % S('AU_GOV_DEBT_RES')[L])
# data concept availability, stated
P('  data in repo: ABS 5506 Table 1 (annual 2015-16..2024-25) has company income tax but no industry split and no royalties (royalties are not taxation);')
P('  ABS 5512 quarterly file holds 3 quarters only; no quarterly ABS series for resource revenue exists in data/ [stated: files read].')
B = S('AU_B_G'); rb = S('res_AU_B_G')
P('  AU_B_G is DATA (SP.M1b); res_AU_B_G %s -- actual resource revenue is already inside the data balance; REV_RES_GAP enters it as a law leg' % stats(rb, '')[27:])

with open(OUT / 'sp_d_n7_series.csv', 'w', newline='') as fh:
    w = csv.writer(fh); keys = list(csv_cols); w.writerow(keys)
    for t in range(T): w.writerow([csv_cols[k][t] if k == 'date' else ('' if not np.isfinite(csv_cols[k][t]) else '%.6f' % csv_cols[k][t]) for k in keys])
(OUT / 'sp_d_n7_tier0.txt').write_text('\n'.join(lines) + '\nSP.D N7 TIER 0: DONE\n')
print('SP.D N7 TIER 0: DONE')

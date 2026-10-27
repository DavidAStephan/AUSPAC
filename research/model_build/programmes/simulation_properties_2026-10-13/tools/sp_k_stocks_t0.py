#!/usr/bin/env python3
"""sp_k_stocks_t0.py -- ROW SP.K (ruling R351, register 1.-1042; doctrine R272) TIER 0: the SP.M8 capital stocks AU_KB / AU_KH / AU_KB_NM against
ABS 5204, the diagnosis of the mismatch, and the SP.DN3 (B2) idiom extended to them. MATLAB-free, READ-ONLY on the repo.

Usage:  sp_k_stocks_t0.py <repo> [--csv <out.csv>]     (prints to stdout; the caller tees into evidence/sp_k_t0/)
Reads:  auspac/data/dbase_updated.mat, auspac/data/supply_calib.mat, auspac/aux/auspac_model_object.json (au_delta_k_m only),
        data/market_sector_capital.csv, data/labour_macro_series.csv (hours, for the efficiency C0 only),
        data/abs_rba/abs_5204_net_capital_stock.xlsx, data/abs_rba/abs_5204_gfcf_by_industry.xlsx (Data1, CVM columns 1-113).

Sections
 C0  the record's three stocks reproduce exactly (pim_stock_end at 2025Q2, build_dbase.m:645-662), and the CES chain reproduces the dbase
     (au_ces_gamma_l at ibase, AU_YSTAR_L, AU_QN_NM_L, AU_EFF_L by the broken-trend OLS).
 D1  model / ABS at every June benchmark, per stock; the implied mining stock AU_KB - AU_KB_NM.
 D2  depreciation: ABS's own implied rate (ABS stock + ABS GFCF), the rate implied by the MODEL's flows (B2 bisection), against the compiled delta.
 D3  flows: the model's June-year flow sums against ABS GFCF (the coverage each stock's definition implies).
 D4  aggregation: k_market = k_mining + k_nonmining_market in the csv; what the market partition contains (ownership transfer costs).
 A   candidate A (the recommended row): B2 per stock on the ABS sector definitions; AU_KB = AU_KB_NM + AU_KM_ABS (the DN3 mining stock).
 B   candidate B (flow-consistent alternative): the non-mining stock on the 15 industries the flow is benchmarked to (ex ownership transfer costs).
 K   knock-ons of candidate A (exact, linear where stated): gamma, efficiency trend, potential, output gap, sector potential, q-gap, HD gap,
     the CES capital elasticity at launch, supply.m L2-C3 band.
"""
import sys, json, numpy as np, pandas as pd, scipy.io as sio

repo = sys.argv[1] if len(sys.argv) > 1 else '.'
csv_out = sys.argv[sys.argv.index('--csv') + 1] if '--csv' in sys.argv else None

# ------------------------------------------------------------------ inputs
d = sio.loadmat(repo + '/auspac/data/dbase_updated.mat', squeeze_me=True)
names = [str(x) for x in d['NAMES__']]
DATA = np.asarray(d['DATA__'], float)
S = lambda v: DATA[:, names.index(v)].copy()
init = str(d['INIT__'])
dates = pd.period_range(init, periods=DATA.shape[0], freq='Q')
T = len(dates); L = T - 1
q2 = {p.year: i for i, p in enumerate(dates) if p.quarter == 2}
cal = sio.loadmat(repo + '/auspac/data/supply_calib.mat', squeeze_me=True)
dk, dh = float(cal['delta_k']), float(cal['delta_h'])
sig, alp = float(cal['sigma_nm']), float(cal['alpha_nm']); xi = (sig - 1) / sig
gl0, kl00, rho_hd = float(cal['au_ces_gamma_l']), float(cal['au_ces_kl0_nm']), float(cal['au_rho_hd'])
mo = json.load(open(repo + '/auspac/aux/auspac_model_object.json'))
P = {p['name']: p['value'] for p in mo['param']}
dkm = float(P['au_delta_k_m']); g_ib = float(P['au_g_ib']); kxq = float(P['au_kappa_xq']); chi = float(P['au_chi_wdrcap'])
print('SP.K TIER 0 -- capital stocks on ABS 5204 (R351, register 1.-1042). Panel %s..%s (%d q), launch %s.' % (dates[0], dates[-1], T, dates[-1]))
print('params: supply_calib.mat delta_k %.4f delta_h %.5f sigma %.4f alpha %.2f gamma_l %.6f kl0_nm %.6f rho_hd %.3f | model object (stamp %s, '
      'STALE vs the working tree -- read for au_delta_k_m %.4f, au_g_ib %.4f only; neither moved in SP.D) cross-check delta_k %.4f delta_h %.5f' % (
          dk, dh, sig, alp, gl0, kl00, rho_hd, mo['stamp']['mod_sha1'][:12], dkm, g_ib, P['au_delta_k'], P['au_delta_h']))

ibm, ibnm, ih = S('AU_IB_M'), S('AU_IB_NM'), S('AU_IH')
KB, KH, KBNM, K = S('AU_KB'), S('AU_KH'), S('AU_KB_NM'), S('AU_K')
KM = S('AU_KM_ABS')
YER, ELS, YST, EFF, QNNM = S('AU_YER'), S('AU_ELS_L'), S('AU_YSTAR_L'), S('AU_EFF_L'), S('AU_QN_NM_L')
WCAP, WDD = S('AU_WDR_CAP'), S('AU_WDR_DD')

C = pd.read_csv(repo + '/data/market_sector_capital.csv').set_index('year')
ab = lambda col: C[col] / 1000.0      # $m CVM -> $bn
by = [y for y in C.index if y in q2 and np.isfinite(C.loc[y, 'k_market'])]
ia = q2[max(by)]


def pim_end(I, delta, anchor, ia):
    """build_dbase.m pim_stock_end: anchored at ia, forward and back by the exact inverse."""
    Kx = np.full(T, np.nan); Kx[ia] = anchor
    for t in range(ia, 0, -1):
        Kx[t - 1] = (Kx[t] - I[t]) / (1 - delta)
    for t in range(ia + 1, T):
        Kx[t] = (1 - delta) * Kx[t - 1] + I[t]
    return Kx


def bisect(f, lo=-0.05, hi=0.3):
    for _ in range(100):
        m = 0.5 * (lo + hi)
        (lo, hi) = (m, hi) if f(m) > 0 else (lo, m)
    return m


def pim_bench(I, delta_post, bq, bn):
    """build_dbase.m pim_stock_bench (SP.DN3): re-anchored at every June benchmark at that year's implied rate; forward at delta_post."""
    n = len(bq); dimp = np.full(n, np.nan); Kx = np.full(T, np.nan)
    for j in range(1, n):
        if bq[j] - bq[j - 1] != 4:
            continue
        Iy = I[bq[j - 1] + 1:bq[j] + 1]
        dimp[j] = bisect(lambda m: (1 - m) ** 4 * bn[j - 1] + np.sum((1 - m) ** np.array([3, 2, 1, 0]) * Iy) - bn[j])
    jf = int(np.where(np.isfinite(dimp))[0][0])
    for j in range(1, n):
        if not np.isfinite(dimp[j]):
            continue
        Kx[bq[j - 1]] = bn[j - 1]
        for t in range(bq[j - 1] + 1, bq[j] + 1):
            Kx[t] = (1 - dimp[j]) * Kx[t - 1] + I[t]
        Kx[bq[j]] = bn[j]
    for t in range(bq[jf - 1] - 1, -1, -1):
        Kx[t] = (Kx[t + 1] - I[t + 1]) / (1 - dimp[jf])
    for t in range(bq[np.where(np.isfinite(dimp))[0][-1]] + 1, T):
        Kx[t] = (1 - delta_post) * Kx[t - 1] + I[t]
    return Kx, dimp


bq = np.array([q2[y] for y in by]); byr = np.array(by)
mx = lambda a: float(np.nanmax(np.abs(a)))

# ------------------------------------------------------------------ C0
print('\n=== C0: the record reproduces ===')
KB0 = pim_end(ibm + ibnm, dk, ab('k_market')[max(by)], ia)
KH0 = pim_end(ih, dh, ab('k_dwellings')[max(by)], ia)
KN0 = pim_end(ibnm, dk, ab('k_nonmining_market')[max(by)], ia)
e = [mx(KB0 - KB), mx(KH0 - KH), mx(KN0 - KBNM), mx(KB0 + KH0 - K)]
print('pim_stock_end at %s: max|diff| AU_KB %.2e  AU_KH %.2e  AU_KB_NM %.2e  AU_K %.2e $bn -> %s' % (dates[ia], *e, 'PASS' if max(e) < 1e-9 else 'STOP'))
ib = int(np.argmin(np.abs(np.log(YER / K) - gl0)))
print('CES base quarter ibase = %s (index %d): |log(YER/K) - au_ces_gamma_l| = %.2e' % (dates[ib], ib + 1, abs(np.log(YER[ib] / K[ib]) - gl0)))
ces = lambda gl, els, k: gl + els + (1 / xi) * np.log(alp * np.exp(xi * (np.log(k) - els)) + 1 - alp)
e1 = mx(ces(gl0, ELS, K) - YST)
kl0_chk = np.log(KBNM[ib]) - np.log(K[ib])
qnm = lambda gl, els, kn, kl0: gl + els + (1 / xi) * np.log(alp * np.exp(xi * (np.log(kn) - els - kl0)) + 1 - alp) + kxq * ((1 - chi) * WDD + chi * WCAP)
e2 = mx(qnm(gl0, ELS, KBNM, kl00) - QNNM)
print('AU_YSTAR_L = CES(gamma_l, AU_ELS_L, AU_K): max|diff| %.2e;  au_ces_kl0_nm recomputed %.2e;  AU_QN_NM_L: max|diff| %.2e -> %s' % (
    e1, abs(kl0_chk - kl00), e2, 'PASS' if max(e1, e2, abs(kl0_chk - kl00)) < 1e-10 else 'STOP'))
# the efficiency inversion and its broken trend (build_dbase.m:764-783), hours from the labour file
Lb = pd.read_csv(repo + '/data/labour_macro_series.csv', parse_dates=['date'])
Lb['q'] = Lb['date'].dt.to_period('Q')
hrs = Lb.set_index('q')['avg_monthly_hours_per_worker_sa'].reindex(dates).to_numpy(float)
Lact = S('AU_N') * hrs
tt = np.arange(1, T + 1)
b1 = [i for i, p in enumerate(dates) if p.year == 2002 and p.quarter == 2][0] + 1
b2 = [i for i, p in enumerate(dates) if p.year == 2008 and p.quarter == 3][0] + 1
X = np.c_[np.ones(T), np.minimum(tt, b1) - 1, np.maximum(0, np.minimum(tt, b2) - b1), np.maximum(0, tt - b2),
          [1.0 if (p.year == 2020 and p.quarter >= 2) or p.year == 2021 else 0.0 for p in dates],
          [1.0 if (p.year == 2020 and p.quarter in (2, 3)) else 0.0 for p in dates]]


def eff_trend(k, gl):
    el = ((YER / np.exp(gl)) ** xi - alp * k ** xi) / (1 - alp)
    el = np.where(el > 0, el, np.nan)
    lE = np.log(el ** (1 / xi) / Lact)
    g = np.isfinite(lE)
    b = np.linalg.lstsq(X[g], lE[g], rcond=None)[0]
    return X @ b, lE


EFF0, lE0 = eff_trend(K, gl0)
e3 = mx(EFF0 - EFF)
print('AU_EFF_L = broken-trend OLS of the CES-inverted efficiency (hours from labour_macro_series.csv): max|diff| %.2e -> %s; '
      'AU_ELS_L - AU_EFF_L (trend labour, K-free) carried unchanged' % (e3, 'PASS' if e3 < 1e-9 else 'STOP (only the LINEAR change below is used)'))

# ------------------------------------------------------------------ D1
print('\n=== D1: the record against ABS at the June benchmarks (ratio model/ABS; $bn) ===')
kim = KB - KBNM
print('  year  KB/k_market  KB_NM/k_nm  KH/k_dw   KB-KB_NM   k_mining  KM_ABS(DN3)')
for y in by:
    if y in (1993, 1996, 1999, 2001, 2002, 2005, 2008, 2011, 2014, 2017, 2020, 2023, 2024, 2025):
        i = q2[y]
        print('  %d   %.3f        %.3f       %.3f   %+8.1f   %7.1f   %7.1f' % (y, KB[i] / ab('k_market')[y], KBNM[i] / ab('k_nonmining_market')[y],
                                                                         KH[i] / ab('k_dwellings')[y], kim[i], ab('k_mining')[y], KM[i]))
for nm, Kx, col in (('AU_KB', KB, 'k_market'), ('AU_KB_NM', KBNM, 'k_nonmining_market'), ('AU_KH', KH, 'k_dwellings')):
    r = np.array([Kx[q2[y]] / ab(col)[y] for y in by])
    gm = np.array([np.log(Kx[q2[y]] / Kx[q2[y - 1]]) for y in by[1:]]); ga = np.array([np.log(ab(col)[y] / ab(col)[y - 1]) for y in by[1:]])
    print('  %-8s ratio range %.3f..%.3f (1993 %.3f); annual growth corr %.3f, mean drift model-ABS %+.4f /yr, cumulative %+.3f vs %+.3f log pts' % (
        nm, r.min(), r.max(), r[0], np.corrcoef(gm, ga)[0, 1], (gm - ga).mean(), gm.sum(), ga.sum()))
neg = np.where(kim <= 0)[0]
print('  implied mining stock AU_KB - AU_KB_NM non-positive in %d quarters (%s..%s), min %.1f $bn; = PIM(AU_IB_M) at delta_k %.4f anchored 2025Q2 (linearity)' % (
    len(neg), dates[neg[0]] if len(neg) else '-', dates[neg[-1]] if len(neg) else '-', np.nanmin(kim), dk))
print('  vs the DN3 mining stock AU_KM_ABS: max|KB-KB_NM - KM_ABS| %.1f $bn (%s)' % (mx(kim - KM), dates[int(np.nanargmax(np.abs(kim - KM)))]))

# ------------------------------------------------------------------ ABS workbooks (CVM, Data1 columns as build_market_sector_capital.m)
import openpyxl


def abs_cols(fn, cols):
    wb = openpyxl.load_workbook(repo + '/data/abs_rba/' + fn, read_only=True)
    rows = list(wb['Data1'].iter_rows(values_only=True))
    hdr = rows[0]
    out = {}
    yrs = [r[0].year for r in rows[10:] if r[0] is not None]
    for c in cols:
        s = pd.Series([np.nan if r[c] is None else float(r[c]) for r in rows[10:] if r[0] is not None], index=yrs) / 1000.0
        out[c] = s[~s.index.duplicated(keep='last')]     # a repeated June year: the later row wins (as the csv builders do)
    return out, hdr


NM15 = [6, 17, 22, 27, 32, 37, 42, 47, 53, 58, 63, 68, 73, 95, 100]   # build_nonmining_investment_quarterly.m (0-based): the flow's benchmark
cols = NM15 + [12, 79, 84, 89, 101, 102, 103, 113]
NK, hk = abs_cols('abs_5204_net_capital_stock.xlsx', cols)
GF, hg = abs_cols('abs_5204_gfcf_by_industry.xlsx', cols)
for c in (12, 101, 102, 103, 113):
    assert ('Chain volume' in str(hk[c])) and ('Chain volume' in str(hg[c])), 'column %d is not CVM' % c
print('\n(ABS 5204 CVM columns: 12 %r | 102 %r | 101 %r)' % (str(hk[12])[:24], str(hk[102])[:34], str(hk[101])[:34]))
nm15K = sum(NK[c] for c in NM15); nm15I = sum(GF[c] for c in NM15)
mkt = lambda Z: Z[113] - Z[103] - Z[79] - Z[84] - Z[89]           # the csv's k_market recipe
stocks = {'market': mkt(NK), 'mining': NK[12], 'nonmining (csv)': mkt(NK) - NK[12], 'nonmining 15 ind': nm15K, 'OTC': NK[102], 'dwellings': NK[103]}
flows = {'market': mkt(GF), 'mining': GF[12], 'nonmining (csv)': mkt(GF) - GF[12], 'nonmining 15 ind': nm15I, 'OTC': GF[102], 'dwellings': GF[103]}

# ------------------------------------------------------------------ D4
print('\n=== D4: the partition ===')
yy = [y for y in by]
e_csv = max(abs(C.loc[y, 'k_market'] - C.loc[y, 'k_mining'] - C.loc[y, 'k_nonmining_market']) for y in yy)
e_rec = max(abs(stocks['market'][y] - ab('k_market')[y]) for y in yy)
e_agg = max(abs(NK[113][y] - sum(NK[c][y] for c in NM15) - NK[12][y] - NK[79][y] - NK[84][y] - NK[89][y] - NK[101][y] - NK[102][y]) for y in yy)
print('  csv k_market - k_mining - k_nonmining_market: max %.1e $m (an identity BY CONSTRUCTION, build_market_sector_capital.m)' % e_csv)
print('  workbook recipe reproduces the csv k_market: max|diff| %.2e $bn' % e_rec)
print('  ALL INDUSTRIES - (19 industries + ownership of dwellings + ownership transfer costs): max|diff| %.1f $bn (chain-volume non-additivity)' % e_agg)
print('  => k_market = 16 market industries (incl. mining) + OWNERSHIP TRANSFER COSTS (whole economy); k_nonmining_market = the 15 industries + OTC')
for y in (1993, 2001, 2013, 2025):
    print('     %d: OTC stock %.1f $bn = %.1f %% of k_nonmining_market; 15-industry stock %.1f; csv nm - 15 ind - OTC %+.1f' % (
        y, NK[102][y], 100 * NK[102][y] / ab('k_nonmining_market')[y], nm15K[y], ab('k_nonmining_market')[y] - nm15K[y] - NK[102][y]))

# ------------------------------------------------------------------ D3 flows
print('\n=== D3: flows, June-year sums of the model quarterly flow vs ABS GFCF CVM ($bn) ===')
fy = lambda I, y: np.nansum(I[q2[y] - 3:q2[y] + 1]) if q2.get(y, -1) >= 3 else np.nan
for lab, I, keys in (('AU_IB_M', ibm, ('mining',)), ('AU_IB_NM', ibnm, ('nonmining 15 ind', 'nonmining (csv)')), ('AU_IH', ih, ('dwellings',)),
                     ('AU_IB_M+AU_IB_NM', ibm + ibnm, ('market',))):
    for kk in keys:
        r = np.array([fy(I, y) / flows[kk][y] for y in by if y >= 1994])
        print('  %-17s / ABS %-17s ratio mean %.3f  range %.3f..%.3f  (1994 %.3f, 2010 %.3f, 2025 %.3f)' % (
            lab, kk, r.mean(), r.min(), r.max(), r[0], r[2010 - 1994], r[-1]))
print('  OTC GFCF: 1994 %.1f, 2010 %.1f, 2025 %.1f $bn/yr (in the market stock, in NO model flow)' % (flows['OTC'][1994], flows['OTC'][2010], flows['OTC'][2025]))

# ------------------------------------------------------------------ D2 depreciation
print('\n=== D2: depreciation (quarterly rates; model: delta_k %.4f business, delta_h %.5f dwellings, delta_k_m %.4f mining law) ===' % (dk, dh, dkm))
print('  ABS-own: annual d_a = 1 - (K_t - I_t)/K_{t-1} from ABS stock and ABS GFCF; quarterly 1-(1-d_a)^(1/4). Mean 1994-2025 [1994, 2010, 2025]:')
for kk in ('market', 'mining', 'nonmining (csv)', 'nonmining 15 ind', 'OTC', 'dwellings'):
    da = np.array([1 - (stocks[kk][y] - flows[kk][y]) / stocks[kk][y - 1] for y in by if y >= 1994])
    dq = 1 - (1 - da) ** 0.25
    print('    %-17s %.4f  [%.4f, %.4f, %.4f]' % (kk, dq.mean(), dq[0], dq[2010 - 1994], dq[-1]))
print('  Given the MODEL flows (the B2 bisection: (1-d)^4 K(y-1) + sum (1-d)^(3-j) I_j = K(y), ABS stocks):')
DI = {}
for lab, I, col in (('KB  (IB_M+IB_NM, k_market)', ibm + ibnm, 'k_market'), ('KB_NM (IB_NM, k_nonmining)', ibnm, 'k_nonmining_market'),
                    ('KH  (IH, k_dwellings)', ih, 'k_dwellings'), ('KM  (IB_M, k_mining)', ibm, 'k_mining')):
    bn = np.array([ab(col)[y] for y in by])
    _, dimp = pim_bench(I, dk, bq, bn)
    v = dimp[np.isfinite(dimp)]; DI[col] = dimp
    print('    %-28s mean %.4f median %.4f range %.4f..%.4f  [1994 %.4f, 2010 %.4f, 2025 %.4f]' % (lab, v.mean(), np.median(v), v.min(), v.max(),
                                                                                              dimp[1], dimp[2010 - by[0]], dimp[-1]))
for lab, I, col, dl in (('AU_KB', ibm + ibnm, 'k_market', dk), ('AU_KB_NM', ibnm, 'k_nonmining_market', dk), ('AU_KH', ih, 'k_dwellings', dh)):
    m = bisect(lambda x: ab(col)[1993] - pim_end(I, x, ab(col)[max(by)], ia)[q2[1993]], 0.0, 0.1)
    print('  the single rate that back-casts ABS 1993 from the 2025 anchor, %-8s: %.4f (compiled %.4f)' % (lab, m, dl))

# ------------------------------------------------------------------ candidate A
print('\n=== A: candidate A -- B2 per stock on the ABS sector definitions; AU_KB = AU_KB_NM + AU_KM_ABS ===')
bn = lambda col: np.array([ab(col)[y] for y in by])
KNA, dNA = pim_bench(ibnm, dk, bq, bn('k_nonmining_market'))
KHA, dHA = pim_bench(ih, dh, bq, bn('k_dwellings'))
KMA, dMA = pim_bench(ibm, dkm, bq, bn('k_mining'))
print('  the DN3 stock rebuilt here = dbase AU_KM_ABS: max|diff| %.2e $bn' % mx(KMA - KM))
KBA = KNA + KM
KBA2, dBA2 = pim_bench(ibm + ibnm, dk, bq, bn('k_market'))
KA = KBA + KHA
res = lambda Kx, I, dl: np.r_[np.nan, Kx[1:] - (1 - dl) * Kx[:-1] - I[1:]]


def describe(lab, Kx, K0, I, dl, col):
    eb = max(abs(Kx[q2[y]] - ab(col)[y]) for y in by)
    ga = max(abs(np.log(Kx[q2[y]] / Kx[q2[y - 1]]) - np.log(ab(col)[y] / ab(col)[y - 1])) for y in by[1:])
    r = res(Kx, I, dl); rr = r[1:]
    gq_new = np.diff(np.log(Kx)); gq_old = np.diff(np.log(K0))
    print('  %-8s benchmarks max|K-ABS| %.1e $bn, annual growth max|diff| %.1e; min %.1f $bn (positive: %s)' % (lab, eb, ga, np.nanmin(Kx), bool(np.all(Kx > 0))))
    print('           res_%s = K - (1-%.5f)K(-1) - I: mean %+.3f sd %.3f max|.| %.3f $bn/q (%.3f %% of K sd); 2025Q3..launch mean %+.4f; launch %+.4f' % (
        lab, dl, rr.mean(), rr.std(), np.abs(rr).max(), 100 * np.std(rr / Kx[:-1]), np.mean(r[ia + 1:]), r[L]))
    print('           quarterly dlog corr with the record %.3f; mean growth %.3f vs %.3f %%/q; level 1993Q1 %.1f (record %.1f), 2025Q2 %.1f (record %.1f), launch %.2f (record %.2f, %+.4f %%)' % (
        np.corrcoef(gq_new, gq_old)[0, 1], 100 * gq_new.mean(), 100 * gq_old.mean(), Kx[0], K0[0], Kx[ia], K0[ia], Kx[L], K0[L], 100 * (Kx[L] / K0[L] - 1)))
    print('           launch growth q/q %+.4f %% (record %+.4f %%), last-4q %+.3f %% (record %+.3f %%)' % (
        100 * np.log(Kx[L] / Kx[L - 1]), 100 * np.log(K0[L] / K0[L - 1]), 100 * np.log(Kx[L] / Kx[L - 4]), 100 * np.log(K0[L] / K0[L - 4])))
    return r


rNA = describe('AU_KB_NM', KNA, KBNM, ibnm, dk, 'k_nonmining_market')
rHA = describe('AU_KH', KHA, KH, ih, dh, 'k_dwellings')
rBA = describe('AU_KB', KBA, KB, ibm + ibnm, dk, 'k_market')
print('  aggregation AU_KB - AU_KB_NM - AU_KM_ABS: max %.1e (identity by construction); at the benchmarks vs k_market: max %.1e $bn' % (
    mx(KBA - KNA - KM), max(abs(KBA[q2[y]] - ab('k_market')[y]) for y in by)))
print('  implied mining stock AU_KB - AU_KB_NM = AU_KM_ABS: min %.1f $bn (positive throughout: %s)' % (np.nanmin(KBA - KNA), bool(np.all(KBA - KNA > 0))))
w = (KBA2 - KBA) / KBA
print('  alternative A2 (AU_KB B2 on its own flow/stock): benchmarks exact too; within-year gap to the identity max %.4f %% of KB, launch %+.2f $bn '
      '(A2 forward at delta_k: launch %.2f = record %.2f) -- A2 does NOT give the aggregation identity between benchmarks' % (100 * mx(w), KBA2[L] - KBA[L], KBA2[L], KB[L]))
print('  AU_KB residual split: res_KB = res_KB_NM + [KM_ABS - (1-delta_k)KM_ABS(-1) - IB_M]; the mining part is (delta_k - d_m,y)*KM(-1): mean %+.3f, '
      'after 2025Q2 (delta_k - delta_k_m)*KM = %+.3f $bn/q' % (np.nanmean(rBA[1:] - rNA[1:]), (rBA - rNA)[L]))
print('  AU_K launch %.2f vs record %.2f (%+.4f %%); 2025Q2 %.2f vs %.2f' % (KA[L], K[L], 100 * (KA[L] / K[L] - 1), KA[ia], K[ia]))

# ------------------------------------------------------------------ candidate B
print('\n=== B: candidate B -- AU_KB_NM on the 15 industries its flow is benchmarked to (ex OTC); AU_KB = that + AU_KM_ABS ===')
bn15 = np.array([nm15K[y] for y in by])
KNB, dNB = pim_bench(ibnm, dk, bq, bn15)
v = dNB[np.isfinite(dNB)]
print('  implied rates given IB_NM: mean %.4f range %.4f..%.4f (candidate A: mean %.4f range %.4f..%.4f)' % (
    v.mean(), v.min(), v.max(), np.nanmean(dNA), np.nanmin(dNA), np.nanmax(dNA)))
rNB = res(KNB, ibnm, dk)[1:]
print('  res_AU_KB_NM sd %.3f mean %+.3f $bn/q (A: sd %.3f mean %+.3f); LEVEL at 2025Q2 %.1f vs %.1f (A) = %+.1f %% ; launch %.1f vs %.1f' % (
    rNB.std(), rNB.mean(), rNA[1:].std(), rNA[1:].mean(), KNB[ia], KNA[ia], 100 * (KNB[ia] / KNA[ia] - 1), KNB[L], KNA[L]))
print('  => B moves the LAUNCH LEVEL of non-mining (and total business) capital by the OTC share; A keeps every launch level (KB_NM, KH) exactly.')

# ------------------------------------------------------------------ K: knock-ons of candidate A
print('\n=== K: knock-ons of candidate A (the history readers; MATLAB measures the re-estimates) ===')
glA = np.log(YER[ib] / KA[ib])
print('  au_ces_gamma_l %.6f -> %.6f (K(ibase) %.1f -> %.1f, %s)' % (gl0, glA, K[ib], KA[ib], dates[ib]))
EFFA, lEA = eff_trend(KA, glA)
dEFF_lin = X @ np.linalg.lstsq(X[np.isfinite(lEA - lE0)], (lEA - lE0)[np.isfinite(lEA - lE0)], rcond=None)[0]
dEFF = dEFF_lin                       # the change is linear in the OLS (same regressors, same sample): exact regardless of C0 on hours
ELSA = ELS + dEFF
YSTA = ces(glA, ELSA, KA)
dY = YSTA - YST
print('  dAU_EFF_L = dAU_ELS_L (OLS projection of dlE): 1993Q1 %+.4f, %s %+.4f, 2008Q3 %+.4f, launch %+.4f (sd %.4f)' % (
    dEFF[0], dates[ib], dEFF[ib], dEFF[q2[2008] + 1], dEFF[L], dEFF.std()))
print('  dAU_YSTAR_L (potential, log): 1993Q1 %+.4f, 2001Q2 %+.4f, 2008Q2 %+.4f, 2019Q2 %+.4f, launch %+.4f; sd %.4f, max|.| %.4f' % (
    dY[0], dY[q2[2001]], dY[q2[2008]], dY[q2[2019]], dY[L], dY.std(), np.abs(dY).max()))
bE0 = np.linalg.lstsq(X[np.isfinite(lE0)], lE0[np.isfinite(lE0)], rcond=None)[0]; bEA = np.linalg.lstsq(X[np.isfinite(lEA)], lEA[np.isfinite(lEA)], rcond=None)[0]
print('  efficiency trend regime slopes (%%/q; breaks 2002Q2, 2008Q3): record %.4f / %.4f / %.4f -> A %.4f / %.4f / %.4f (the projection IMPOSES 0.175 under the default eff_regime rba)' % (
    *(100 * bE0[1:4]), *(100 * bEA[1:4])))
w95 = slice(8, T)
print('  the O-targets read AU_ELS_L one-for-one (au_binv_scale, au_dwl_scale, au_ibm_leff, au_xnr_leff = 1) with a sample-mean constant: dELS launch minus its 1995Q1+ mean = %+.4f '
      '(the launch target shift before the rebase add-factor absorbs it); dELS sd over 1995Q1+ %.4f (what the EC-gap histories gain)' % (dEFF[L] - dEFF[w95].mean(), dEFF[w95].std()))
YG = S('AU_Y_GAP')
print('  => AU_Y_GAP history change = -dYSTAR: launch %+.4f (record %+.4f -> %+.4f, pp %+.2f); 1995Q1+ sd of the gap %.4f -> %.4f; corr(new, record) %.4f' % (
    -dY[L], YG[L], YG[L] - dY[L], -100 * dY[L], np.std(YG[8:]), np.std(YG[8:] - dY[8:]), np.corrcoef(YG[8:], YG[8:] - dY[8:])[0, 1]))
for lab, yg in (('record', YG[8:]), ('A', YG[8:] - dY[8:])):
    pf = np.polyfit(np.arange(1, len(yg) + 1), yg, 1)
    print('  pilot_gate WALL 9 on 1995Q1..launch, %-6s: mean %+.5f (wall 5e-3), drift %+.5f (wall 2e-2)' % (lab, yg.mean(), pf[0] * len(yg)))
print('  AU_PROD_TR (trend productivity, the price-target markup base) changes by the same dYSTAR (AU_NSTAR_L is K-free): launch %+.4f' % dY[L])
sh = lambda k, els: alp * np.exp(xi * (np.log(k) - els)) / (alp * np.exp(xi * (np.log(k) - els)) + 1 - alp)
print('  CES capital elasticity at launch %.4f -> %.4f (alpha at ibase by construction)' % (sh(K[L], ELS[L]), sh(KA[L], ELSA[L])))
kl0A = np.log(KNA[ib]) - np.log(KA[ib])
QA = qnm(glA, ELSA, KNA, kl0A); dQ = QA - QNNM
print('  au_ces_kl0_nm %.6f -> %.6f; dAU_QN_NM_L: launch %+.4f, sd %.4f, max|.| %.4f (absorbed into AU_QADJ_NM on history; AU_YHAT_NM_DEM = w(log Q_NM - QN_NM_L - QADJ_NM))' % (
    kl00, kl0A, dQ[L], np.nanstd(dQ), np.nanmax(np.abs(dQ))))
dq_raw = dEFF - (np.log(KNA) - np.log(KBNM)); dqg = dq_raw - dq_raw[L]
QG = S('AU_Q_GAP')
print('  AU_Q_GAP (re-centred at launch by au_q_gap_launch, business_inv.m:80-84): launch 0 -> 0; history change sd %.4f, 1995Q1 %+.4f; gap sd %.4f -> %.4f; au_q_gap_launch moves %+.4f' % (
    dqg.std(), dqg[8], np.std(QG[8:]), np.std(QG[8:] + dqg[8:]), dq_raw[L]))
dd = np.r_[0.0, np.diff(np.log(KHA)) - np.diff(np.log(KH))]
dhd = np.zeros(T)
for t in range(1, T):
    dhd[t] = rho_hd * dhd[t - 1] - dd[t]
HD = S('AU_HD_GAP')
print('  AU_HD_GAP (AR %.3f on -dlog KH): change launch %+.5f (record %+.5f), sd of change %.4f, max|.| %.4f; gap sd %.4f -> %.4f (read by the IH PAC h-vector and AU_DLN_PH at alpha_ph_hd)' % (
    rho_hd, dhd[L], HD[L], dhd.std(), np.abs(dhd).max(), np.nanstd(HD), np.nanstd(HD + dhd)))
print('  AU_KDW_L = log AU_KH: launch change %+.2e (the post-2025Q2 forward is at delta_h); history sd of the change %.4f' % (np.log(KHA[L] / KH[L]), np.std(np.log(KHA / KH))))
kag = S('AU_DLN_KAGG')
for lab, Kx in (('record', KB), ('A', KBA)):
    gk = np.r_[np.nan, np.diff(np.log(Kx))] - g_ib / 100
    ok = np.isfinite(kag) & np.isfinite(gk); ok[:8] = False
    print('  supply.m L2-C3 band [0.40, 0.95]: corr(AU_DLN_KAGG, dlog AU_KB - g_ib) %s %.4f' % (lab, np.corrcoef(kag[ok], gk[ok])[0, 1]))
print('  pilot_gate WALL 7 (|res_AU_KB|, |res_AU_KH| < 1e-9): candidate A residuals max %.3f / %.3f $bn -> WALL 7 MUST BE RESTATED (see the scope)' % (
    np.nanmax(np.abs(rBA)), np.nanmax(np.abs(rHA))))

after = sys.argv[sys.argv.index('--after') + 1] if '--after' in sys.argv else None
if after:   # the offline P1 mirror for a built row: the pilot's dbase against candidate A (run on the AFTER dbase; the record inputs are flow-identical)
    da = sio.loadmat(after, squeeze_me=True); na = [str(x) for x in da['NAMES__']]; DA = np.asarray(da['DATA__'], float); SA = lambda v: DA[:, na.index(v)]
    ea = [mx(SA('AU_KB') - KBA), mx(SA('AU_KB_NM') - KNA), mx(SA('AU_KH') - KHA), mx(SA('AU_K') - KA), mx(SA('AU_KB') - SA('AU_KB_NM') - SA('AU_KM_ABS'))]
    eb_ = max(max(abs(SA(v)[q2[y]] - ab(c)[y]) for y in by) for v, c in (('AU_KB', 'k_market'), ('AU_KB_NM', 'k_nonmining_market'), ('AU_KH', 'k_dwellings')))
    print('\nP1 (--after %s): max|diff| vs A: KB %.2e KB_NM %.2e KH %.2e K %.2e; aggregation %.2e; benchmarks %.2e $bn -> %s' % (
        after, *ea, eb_, 'PASS' if max(ea[:4]) < 1e-9 and ea[4] < 1e-9 and eb_ < 1e-9 else 'FAIL'))

if csv_out:
    pd.DataFrame({'date': [str(p) for p in dates], 'AU_KB_rec': KB, 'AU_KB_NM_rec': KBNM, 'AU_KH_rec': KH, 'AU_KM_ABS': KM,
                  'AU_KB_A': KBA, 'AU_KB_NM_A': KNA, 'AU_KH_A': KHA, 'AU_KB_A2': KBA2, 'AU_KB_NM_B': KNB,
                  'res_AU_KB_A': rBA, 'res_AU_KB_NM_A': res(KNA, ibnm, dk), 'res_AU_KH_A': rHA,
                  'dAU_ELS_L_A': dEFF, 'dAU_YSTAR_L_A': dY, 'dAU_QN_NM_L_A': dQ, 'dAU_Q_GAP_A': dqg, 'dAU_HD_GAP_A': dhd}).to_csv(csv_out, index=False, float_format='%.10g')
    print('\nwrote %s' % csv_out)

#!/usr/bin/env python3
"""sp_d_n3_t0.py -- batch SP.D row N3 (R349, register 1.-1038) TIER 0: the model's mining-capital history against ABS 5204 k_mining.
MATLAB-free, read-only. Usage: sp_d_n3_t0.py <repo>   (reads auspac/data/dbase_updated.mat, data/market_sector_capital.csv,
auspac/aux/auspac_model_object.json). Writes nothing; print to stdout (the caller tees into evidence/sp_d_t0/).

What it measures
 C0  the law reproduces the dbase: AU_DLN_KM = (1-d-g)AU_DLN_KM(-1) + (d+g)(dlog IB_M - g), zero start; AU_KM_L = cumsum(DLN_KM + g);
     AU_QNM_CYC = cumsum(kappa * sum_j w_ttb(j+3) DLN_KM(-(j+3))). Must hold to 1e-12 or nothing below is about the record.
 T1  annual (June-year) log growth of the model's mining capital (AU_KM_L, Q2 to Q2) vs ABS k_mining: corr, mean drift, cumulative.
 T2  the exact perpetual inventory on AU_IB_M anchored at 2025Q2 to k_mining (the SP.M8 idiom, pim_stock_end) at the model's own
     au_delta_k_m and at build_dbase's au_delta_k; whether the back-cast stays positive; the depreciation rate that would make the
     anchored PIM hit ABS in a start year; AU_KB - AU_KB_NM (the mining stock SP.M8 already implies) against both.
 T3  candidate N3 histories and what they change at LAUNCH (the states the R0 projection reads): AU_DLN_KM and its 15 lags, AU_QNM_CYC,
     AU_KM_L (level -- absorbed by AU_NADJ_M, see the scope), and the data-minus-law wedge a residual would carry.
"""
import sys, json, numpy as np, pandas as pd, scipy.io as sio

repo = sys.argv[1] if len(sys.argv) > 1 else '.'
d = sio.loadmat(repo + '/auspac/data/dbase_updated.mat')
names = [str(x[0]) for x in d['NAMES__'].ravel()]
D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q')
S = lambda v: D[:, names.index(v)].astype(float)
mo = json.load(open(repo + '/auspac/aux/auspac_model_object.json'))


def par(nm):
    # the compiled object; tolerate either a dict of params or a list of records
    P = mo['param']
    if isinstance(P, dict):
        v = P[nm]
        return float(v['value'] if isinstance(v, dict) else v)
    for r in P:
        if r.get('name') == nm:
            return float(r['value'])
    raise KeyError(nm)


dkm, gkm, kap, dk = par('au_delta_k_m'), par('au_g_km'), par('au_kappa_qk_m'), par('au_delta_k')
w = np.array([par('au_w_ttb%d' % k) for k in range(4, 17)])
ibm, DLN, KML, QC = S('AU_IB_M'), S('AU_DLN_KM'), S('AU_KM_L'), S('AU_QNM_CYC')
KB, KBNM = S('AU_KB'), S('AU_KB_NM')
T = len(dates)
print('model object: mod_sha1 %s generated %s' % (mo['stamp']['mod_sha1'], mo['stamp']['generated']))
print('params: au_delta_k_m %.4f  au_g_km %.6f (%%/q)  au_kappa_qk_m %.3f  sum w_ttb %.6f  au_delta_k (AU_KB) %.4f' % (dkm, gkm, kap, w.sum(), dk))
print('panel %s..%s (%d q); AU_IB_M %s..%s' % (dates[0], dates[-1], T, dates[np.isfinite(ibm)][0], dates[np.isfinite(ibm)][-1]))


def law(ibm, x0=0.0):
    g = gkm / 100
    dl = np.r_[np.nan, np.diff(np.log(ibm))]
    x = np.zeros(T); x[0] = x0
    for t in range(1, T):
        x[t] = (1 - dkm - g) * x[t - 1] + (dkm + g) * (dl[t] - g) if np.isfinite(dl[t]) else x[t - 1]
    km = np.cumsum(x + g)
    lag = lambda z, k: np.r_[np.full(k, np.nan), z[:-k]]
    dq = sum(w[j] * lag(x, j + 4) for j in range(13))
    dq = np.where(np.isfinite(dq), dq, 0.0)
    return x, km, np.cumsum(kap * dq)


# ---- C0
x0, km0, qc0 = law(ibm)
e = [np.nanmax(np.abs(a - b)) for a, b in ((x0, DLN), (km0, KML), (qc0, QC))]
print('\nC0 law reproduces the dbase: max|diff| DLN_KM %.2e  KM_L %.2e  QNM_CYC %.2e -> %s' % (*e, 'PASS' if max(e) < 1e-12 else 'STOP'))

# ---- ABS annual
C = pd.read_csv(repo + '/data/market_sector_capital.csv').set_index('year')
kabs = C['k_mining'] / 1000.0           # $m CVM -> $bn
q2 = {p.year: i for i, p in enumerate(dates) if p.quarter == 2}
yrs = [y for y in kabs.index if y in q2 and y - 1 in q2]
mod_g = np.array([KML[q2[y]] - KML[q2[y - 1]] for y in yrs])
abs_g = np.array([np.log(kabs[y] / kabs[y - 1]) for y in yrs])
print('\nT1 annual log growth, June year (model AU_KM_L Q2-Q2 vs ABS 5204 k_mining), %d-%d:' % (yrs[0], yrs[-1]))
print('  year   model    ABS    model-ABS')
for y, a, b in zip(yrs, mod_g, abs_g):
    print('  %d  %+.4f  %+.4f  %+.4f' % (y, a, b, a - b))
print('  corr %.3f | mean model %.4f ABS %.4f drift %+.4f /yr | cumulative %d-%d model %+.3f ABS %+.3f (log pts) | RMSE %.4f' % (
    np.corrcoef(mod_g, abs_g)[0, 1], mod_g.mean(), abs_g.mean(), (mod_g - abs_g).mean(), yrs[0] - 1, yrs[-1], mod_g.sum(), abs_g.sum(),
    np.sqrt(np.mean((mod_g - abs_g) ** 2))))
# the same on the exact-PIM rows
ia = q2[2025]


def pim_end(I, delta, anchor, ia):
    K = np.full(T, np.nan); ok = np.where(np.isfinite(I))[0]
    K[ia] = anchor
    for t in range(ia, ok[0], -1):
        K[t - 1] = (K[t] - I[t]) / (1 - delta)
    for t in range(ia + 1, T):
        if np.isfinite(I[t]):
            K[t] = (1 - delta) * K[t - 1] + I[t]
    return K


print('\nT2 exact perpetual inventory on AU_IB_M anchored at 2025Q2 to k_mining = %.1f $bn (the SP.M8 idiom):' % kabs[2025])
for lab, dl_ in (('au_delta_k_m', dkm), ('au_delta_k (AU_KB)', dk)):
    K = pim_end(ibm, dl_, kabs[2025], ia)
    neg = np.where(K <= 0)[0]
    print('  delta %.4f (%s): 1993Q1 %.1f, 2003Q2 %.1f, 2013Q2 %.1f, launch %s %.1f $bn; non-positive quarters %d%s' % (
        dl_, lab, K[0], K[q2[2003]], K[q2[2013]], dates[-1], K[-1], len(neg),
        (' (%s..%s)' % (dates[neg[0]], dates[neg[-1]])) if len(neg) else ''))
km_impl = KB - KBNM
print('  AU_KB - AU_KB_NM (the mining stock SP.M8 implies; exact PIM at au_delta_k by linearity): 1993Q1 %.1f, 2003Q2 %.1f, 2025Q2 %.1f; '
      'max|diff| vs the delta_k PIM above %.2e' % (km_impl[0], km_impl[q2[2003]], km_impl[ia], np.nanmax(np.abs(km_impl - pim_end(ibm, dk, kabs[2025], ia)))))
# the depreciation rate that makes the anchored PIM reproduce ABS at a start year (bisection)
for y0 in (1993, 2003, 2013):
    lo, hi = 0.0, 0.2
    for _ in range(100):
        m = 0.5 * (lo + hi)
        K = pim_end(ibm, m, kabs[2025], ia)
        (lo, hi) = (m, hi) if K[q2[y0]] < kabs[y0] else (lo, m)
    print('  delta that back-casts ABS %d (%.1f $bn) exactly: %.4f /q (%.2f %%/yr)' % (y0, kabs[y0], m, 400 * m))
# ABS's own implied quarterly depreciation, year by year: k(y) = (1-d)^4 k(y-1) + sum_j (1-d)^(3-j) I_j
dimp = []
for y in yrs:
    I4 = ibm[q2[y] - 3:q2[y] + 1]
    if not np.all(np.isfinite(I4)):
        continue
    f = lambda dd: (1 - dd) ** 4 * kabs[y - 1] + sum((1 - dd) ** (3 - j) * I4[j] for j in range(4)) - kabs[y]
    lo, hi = -0.05, 0.3
    for _ in range(100):
        m = 0.5 * (lo + hi)
        (lo, hi) = (m, hi) if f(m) > 0 else (lo, m)
    dimp.append((y, m))
dv = np.array([v for _, v in dimp])
print('  ABS-implied quarterly depreciation given AU_IB_M flows, by June year: ' + ' '.join('%d:%.4f' % (y, v) for y, v in dimp))
print('  mean %.4f (median %.4f) against au_delta_k_m %.4f and au_delta_k %.4f' % (dv.mean(), np.median(dv), dkm, dk))
# exact growth from the anchored PIM (delta_k_m) against the linear law, quarterly
Kx = pim_end(ibm, dkm, kabs[2025], ia)
gx = np.r_[np.nan, np.diff(np.log(np.where(Kx > 0, Kx, np.nan)))] - gkm / 100
m = np.isfinite(gx) & np.isfinite(DLN)
print('  quarterly de-drifted growth, exact PIM(au_delta_k_m) vs AU_DLN_KM over %d q: corr %.3f, mean %+.5f vs %+.5f, sd %.5f vs %.5f' % (
    m.sum(), np.corrcoef(gx[m], DLN[m])[0, 1], gx[m].mean(), DLN[m].mean(), gx[m].std(), DLN[m].std()))
IK = ibm / np.r_[np.nan, Kx[:-1]]
print('  I/K(-1) on the anchored PIM: 1994Q2 %.4f, 2008Q2 %.4f, 2013Q2 %.4f, launch %.4f; the law linearises at d+g = %.4f' % (
    IK[q2[1994]], IK[q2[2008]], IK[q2[2013]], IK[-1], dkm + gkm / 100))

# ---- T3: candidate histories and their LAUNCH footprint
g = gkm / 100
x0_abs = np.log(kabs[1994] / kabs[1993]) / 4 - g     # ABS growth over the first June year, quarterly, de-drifted
xa, kma, qca = law(ibm, x0=x0_abs)
# candidate B: AU_DLN_KM on the exact anchored PIM growth (data), the residual a law would need, and the chain it implies
xb = np.where(np.isfinite(gx), gx, 0.0)
lag = lambda z, k: np.r_[np.full(k, np.nan), z[:-k]]
dqb = sum(w[j] * lag(xb, j + 4) for j in range(13)); dqb = np.where(np.isfinite(dqb), dqb, 0.0)
qcb = np.cumsum(kap * dqb); kmb = np.log(Kx / Kx[ia]) + KML[ia]   # level normalised to the record at 2025Q2 (inert, see scope)
dlb = np.r_[np.nan, np.diff(np.log(ibm))]
resb = xb - np.r_[np.nan, (1 - dkm - g) * xb[:-1]] - (dkm + g) * (dlb - g)
print('\nT3 candidates (A: the law with the ABS start-year growth %+.5f instead of 0; B: AU_DLN_KM = exact anchored-PIM growth, de-drifted)' % x0_abs)
print('  launch %s           record      A         B' % dates[-1])
L = T - 1
print('  AU_DLN_KM          %+.5f  %+.5f  %+.5f' % (DLN[L], xa[L], xb[L]))
for k in (1, 4, 8, 15):
    print('  AU_DLN_KM_L%-2d       %+.5f  %+.5f  %+.5f' % (k, DLN[L - k], xa[L - k], xb[L - k]))
print('  AU_QNM_CYC         %+.5f  %+.5f  %+.5f' % (QC[L], qca[L], qcb[L]))
print('  AU_KM_L (level)    %+.5f  %+.5f  %+.5f   (B normalised to the record at 2025Q2)' % (KML[L], kma[L], kmb[L]))
# the projected pipeline: increments of AU_QNM_CYC still owed from the launch lags (sum over the next 16 q, no new investment growth)
def pipeline(x):
    xs = np.r_[x, np.zeros(20)]
    tot = 0.0
    for h in range(1, 17):
        t = L + h
        tot += kap * sum(w[j] * xs[t - (j + 4)] for j in range(13))
    return tot
print('  QNM_CYC pipeline owed by the launch lags over 16 q:  %+.5f  %+.5f  %+.5f' % (pipeline(DLN), pipeline(xa), pipeline(xb)))
print('  A differs from the record by max|dDLN| %.2e, at launch %.2e (start transient decays at %.4f/q)' % (np.nanmax(np.abs(xa - DLN)), abs(xa[L] - DLN[L]), 1 - dkm - g))
mr = np.isfinite(resb)
print('  B: the residual the linear law would need (res_AU_DLN_KM): sd %.5f, mean %+.5f, max|.| %.5f, launch-window (12 q) mean %+.5f' % (
    resb[mr].std(), resb[mr].mean(), np.abs(resb[mr]).max(), np.nanmean(resb[-12:])))
# the wage legs that read AU_DLN_KM (joint :2675, :2756): mspill term dlog IB_M - g - DLN_KM at launch
msp = lambda x: dlb[L] - g - x[L]
print('  wage mspill regressor (dlogIB_M - g - DLN_KM) at launch: record %+.5f  A %+.5f  B %+.5f' % (msp(DLN), msp(xa), msp(xb)))

# ---- T3b: candidate B2 -- the ABS stock at EVERY June benchmark (the data, level and growth): within each June year the PIM on AU_IB_M at
# that year's ABS-implied depreciation (T2), so K(yQ2) = k_mining(y) exactly for every benchmark year; after the last benchmark (2025Q2) forward
# at the model's au_delta_k_m; 1993Q1 back from 1993Q2 at the 1994 rate. Growth is then the data's; the level at 2025Q2 is the SP.M8 anchor.
dmap = dict(dimp)
K2 = np.full(T, np.nan)
for y in sorted(dmap):
    K2[q2[y - 1]] = kabs[y - 1]
    for t in range(q2[y - 1] + 1, q2[y] + 1):
        K2[t] = (1 - dmap[y]) * K2[t - 1] + ibm[t]
K2[0] = (K2[1] - ibm[1]) / (1 - dmap[min(dmap)])
for t in range(ia + 1, T):
    K2[t] = (1 - dkm) * K2[t - 1] + ibm[t]
bench = max(abs(K2[q2[y]] - kabs[y]) for y in dmap)
x2 = np.r_[np.nan, np.diff(np.log(K2))] - g; x2[0] = 0.0
dq2 = sum(w[j] * lag(x2, j + 4) for j in range(13)); dq2 = np.where(np.isfinite(dq2), dq2, 0.0)
qc2 = np.cumsum(kap * dq2)
res2 = x2 - np.r_[np.nan, (1 - dkm - g) * x2[:-1]] - (dkm + g) * (dlb - g)
m2 = np.isfinite(res2)
g2 = np.array([np.log(K2[q2[y]] / K2[q2[y - 1]]) for y in yrs])
print('\nT3b candidate B2 (ABS at every June benchmark; max|K - k_mining| over %d benchmarks %.2e $bn; annual growth = ABS, max|diff| %.1e):' % (
    len(dmap) + 1, bench, np.abs(g2 - abs_g).max()))
print('  1993Q1 %.1f  2013Q2 %.1f  2025Q2 %.1f  launch %s %.1f $bn' % (K2[0], K2[q2[2013]], K2[ia], dates[-1], K2[-1]))
print('  launch AU_DLN_KM %+.5f (record %+.5f) L1 %+.5f L4 %+.5f L8 %+.5f L15 %+.5f' % (x2[L], DLN[L], x2[L - 1], x2[L - 4], x2[L - 8], x2[L - 15]))
print('  launch AU_QNM_CYC %+.5f (record %+.5f); QNM_CYC pipeline owed over 16 q %+.5f (record %+.5f)' % (qc2[L], QC[L], pipeline(x2), pipeline(DLN)))
print('  quarterly corr with the record AU_DLN_KM %.3f; residual the linear law would need: sd %.5f mean %+.5f max|.| %.5f, launch-window mean %+.5f' % (
    np.corrcoef(x2[1:], DLN[1:])[0, 1], res2[m2].std(), res2[m2].mean(), np.abs(res2[m2]).max(), np.nanmean(res2[-12:])))
print('  launch-window (last 12 q) mean de-drifted growth: record %+.5f  B %+.5f  B2 %+.5f  (annual %%: %.2f / %.2f / %.2f incl. g)' % (
    DLN[-12:].mean(), xb[-12:].mean(), x2[-12:].mean(), 400 * (DLN[-12:].mean() + g), 400 * (xb[-12:].mean() + g), 400 * (x2[-12:].mean() + g)))
print('  wage mspill regressor at launch: B2 %+.5f (record %+.5f)' % (msp(x2), msp(DLN)))

# ---- T4: where the QNM_CYC LEVEL lands (its readers with no add-factor vs those with one)
phi = par('phi_fo_w_qn_m')
fac = lambda q: 1 - phi * (np.exp(q) - 1)
print('\nT4 AU_QNM_CYC level readers at launch:')
print('  AU_HH_YPOT mining-slice factor (consumption.m:146-147, qrel = QNM_CYC at launch): record %.4f  B2 %.4f  (%+.2f %% on the income base;'
      ' the rebase convention re-bases the consumption target at launch, so the LAUNCH level is absorbed [inferred]; the history path moves -- au_hh_ypot itself is imposed at 1, consumption.m:387 -- and what the consumption fits re-estimate on it is measured by the pilot)' % (
          fac(QC[L]), fac(qc2[L]), 100 * (fac(qc2[L]) / fac(QC[L]) - 1)))
dq = qc2 - QC
print('  QNM_CYC B2 - record: 1999Q2 %+.4f 2008Q2 %+.4f 2014Q2 %+.4f launch %+.4f; sd of the change %.4f' % (
    dq[q2[1999]], dq[q2[2008]], dq[q2[2014]], dq[L], np.nanstd(dq)))
QA = S('AU_QADJ_M')
qa2 = QA - dq
print('  AU_QADJ_M (absorbs data - law in AU_Q_M, build_sector_layer.m:24): sd record %.4f -> B2 %.4f; launch %+.4f -> %+.4f (held at launch on the projection)' % (
    np.nanstd(QA), np.nanstd(qa2), QA[L], qa2[L]))

# ---- T5: the histories that READ the chain and feed estimates or the M5 fixed point (magnitudes only; MATLAB measures the rest)
eta = par('au_eta_xm'); msp_c = par('au_wage_mspill')
ddq = np.r_[np.nan, np.diff(qc2)] - np.r_[np.nan, np.diff(QC)]
print('\nT5 knock-on magnitudes (B2 - record):')
print('  dAU_QNM_CYC change: sd %.5f, max|.| %.5f; x au_eta_xm %.3f (build_dbase reads the production eta_xm, assumed equal) -> the resource-export law leg in the M5 fixed point (build_dbase.m:1165): sd %.5f' % (
    np.nanstd(ddq), np.nanmax(np.abs(ddq)), eta, eta * np.nanstd(ddq)))
dw_ = -msp_c * (x2 - DLN)
dlw_sd = np.nanstd(np.r_[np.nan, np.diff(np.log(S('AU_W')))])
print('  wage host/E1-w regressor leg au_wage_mspill*(dlogIB_M - g - DLN_KM) (wages.m:324): change sd %.2e, max|.| %.2e (wage growth sd %.4f -> ratio %.4f)' % (
    np.nanstd(dw_), np.nanmax(np.abs(dw_)), dlw_sd, np.nanstd(dw_) / dlw_sd))
th = par('au_theta_wm')
print('  AU_PI_W_M leg au_theta_wm*100*(dlogIB_M - DLN_KM) (prices.m:2052, joint :2675): change sd %.2e pp/q' % (np.nanstd(th * 100 * (x2 - DLN))))

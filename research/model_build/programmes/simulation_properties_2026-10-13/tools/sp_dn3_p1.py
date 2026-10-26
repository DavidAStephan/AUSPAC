#!/usr/bin/env python3
"""sp_dn3_p1.py -- ROW SP.DN3 P1 (R349, register 1.-1038; PREREG_SP_D.md), MATLAB-free.
Usage: sp_dn3_p1.py <repo> [--before <dbase_before.mat>] [--after <dbase_after.mat>]
 A (always) independent Python port of build_dbase.m's pim_stock_bench (candidate B2): K_M = ABS k_mining at all June benchmarks to 1e-9 $bn, annual growth = ABS to 1e-12, the Tier 0 launch states and the
   residual res_AU_DLN_KM the linear law needs (sd ~0.0011, mean ~0, max ~0.0051).
 B (--after) the pilot's dbase against A: AU_KM_ABS, AU_DLN_KM, AU_DLN_KM_L1..15, AU_QNM_CYC equal A to 1e-9 / 1e-12; AU_KM_L(t)-AU_KM_L(t-1)-AU_DLN_KM(t)-g/100 = 0 (1e-12); AU_QNM_CYC identity
   (cumsum kappa*sum w_ttb(j+3) DLN_KM(-(j+3))) to 1e-12.
 C (--before and --after) the level-inertness proof: AU_NADJ_M_after - AU_NADJ_M_before = a3*(AU_KM_L_after - AU_KM_L_before) and AU_NLEAF_M unchanged, to 1e-12 (AU_QADJ_M moves with QNM_CYC and is REPORTED, sd before/after).
Prints 'SP.DN3 P1: PASS' or the failing line. Reads auspac/aux/auspac_model_object.json for parameters."""
import sys, json, numpy as np, pandas as pd, scipy.io as sio
repo = sys.argv[1]
opt = lambda f: sys.argv[sys.argv.index(f) + 1] if f in sys.argv else None
def load(path):
    d = sio.loadmat(path); names = [str(x[0]) if hasattr(x[0], '__len__') and not isinstance(x[0], str) else str(x) for x in d['NAMES__'].ravel()]
    names = [n if isinstance(n, str) else str(n) for n in names]
    return names, d['DATA__'].astype(float), str(d['INIT__'][0]) if d['INIT__'].dtype.kind in 'US' else str(d['INIT__'])
def getter(path):
    d = sio.loadmat(path, squeeze_me=True); names = [str(n) for n in d['NAMES__']]; D = np.asarray(d['DATA__'], float)
    return (lambda v: D[:, names.index(v)] if v in names else None), names, str(d['INIT__'])
MO = json.load(open(repo + '/auspac/aux/auspac_model_object.json')); P = {p['name']: p['value'] for p in MO['param']}
live = repo + '/auspac/data/dbase_updated.mat'
S, names, init = getter(opt('--before') or live)
y0, q0 = init.split('Q'); k0 = int(y0) * 4 + int(q0) - 1; T = len(S('AU_IB_M')); kq = np.arange(k0, k0 + T)
ibm = S('AU_IB_M'); dkm = P['au_delta_k_m']; g = P['au_g_km'] / 100; kap = P['au_kappa_qk_m']; w = np.array([P['au_w_ttb%d' % k] for k in range(4, 17)])
C = pd.read_csv(repo + '/data/market_sector_capital.csv'); C = C[np.isfinite(C.k_mining)]
bq, bn = [], []
for y, v in zip(C.year, C.k_mining):
    i = np.where(kq == y * 4 + 1)[0]
    if len(i): bq.append(int(i[0])); bn.append(v / 1000.0)
o = np.argsort(bq); bq = np.array(bq)[o]; bn = np.array(bn)[o]
dimp = np.full(len(bq), np.nan)
for j in range(1, len(bq)):
    if bq[j] - bq[j-1] != 4: continue
    Iy = ibm[bq[j-1]+1:bq[j]+1]
    if not np.all(np.isfinite(Iy)): continue
    lo, hi = -0.05, 0.3
    for _ in range(100):
        m = 0.5 * (lo + hi)
        if (1 - m) ** 4 * bn[j-1] + np.sum((1 - m) ** np.array([3, 2, 1, 0]) * Iy) - bn[j] > 0: lo = m
        else: hi = m
    dimp[j] = m
K = np.full(T, np.nan); jf = int(np.where(np.isfinite(dimp))[0][0])
for j in range(1, len(bq)):
    if not np.isfinite(dimp[j]): continue
    K[bq[j-1]] = bn[j-1]
    for t in range(bq[j-1] + 1, bq[j] + 1): K[t] = (1 - dimp[j]) * K[t-1] + ibm[t]
    K[bq[j]] = bn[j]
for t in range(bq[jf-1] - 1, -1, -1): K[t] = (K[t+1] - ibm[t+1]) / (1 - dimp[jf])
for t in range(bq[np.where(np.isfinite(dimp))[0][-1]] + 1, T):
    if np.isfinite(ibm[t]) and np.isfinite(K[t-1]): K[t] = (1 - dkm) * K[t-1] + ibm[t]
x = np.r_[np.nan, np.diff(np.log(K))] - g; x[0] = 0.0
lag = lambda z, k: np.r_[np.full(k, np.nan), z[:-k]]
dq = sum(w[j] * lag(x, j + 4) for j in range(13)); dq = np.where(np.isfinite(dq), dq, 0.0); QC = np.cumsum(kap * dq)
okb = np.all(np.isfinite(K)); eb = np.max(np.abs(K[bq] - bn)); a = np.where(np.diff(bq) == 4)[0]
eg = np.max(np.abs((np.log(K[bq][a+1]) - np.log(K[bq][a])) - (np.log(bn[a+1]) - np.log(bn[a]))))
dl = np.r_[np.nan, np.diff(np.log(ibm))]; res = np.full(T, np.nan); res[1:] = x[1:] - ((1 - dkm - g) * x[:-1] + (dkm + g) * (dl[1:] - g))
r = res[np.isfinite(res)]
fail = []
print('A  %d June benchmarks %dQ%d..%dQ%d; finite %s; max|K-ABS| %.2e $bn; annual growth max|diff| %.2e' % (len(bq), kq[bq[0]] // 4, kq[bq[0]] % 4 + 1, kq[bq[-1]] // 4, kq[bq[-1]] % 4 + 1, okb, eb, eg))
if not (okb and eb < 1e-9 and eg < 1e-12): fail.append('A: benchmark/growth exactness')
print('A  launch K_M %.1f $bn | AU_DLN_KM %+.5f (Tier 0 B2 -0.00364) L1 %+.5f L4 %+.5f L8 %+.5f L15 %+.5f | AU_QNM_CYC %+.5f (Tier 0 +0.49310)' % (K[-1], x[-1], x[-2], x[-5], x[-9], x[-16], QC[-1]))
print('A  res_AU_DLN_KM the linear law needs: sd %.5f mean %+.5f max|.| %.5f (Tier 0 B2: sd 0.00110 mean +0.00002 max 0.00512)' % (r.std(ddof=1), r.mean(), np.abs(r).max()))
if not (abs(x[-1] + 0.00364) < 2e-5 and abs(QC[-1] - 0.49310) < 2e-4 and abs(r.std(ddof=1) - 0.00110) < 5e-5): fail.append('A: Tier 0 launch states / residual moments')
if opt('--after'):
    A, anames, _ = getter(opt('--after'))
    for nm, ref, tol in (('AU_KM_ABS', K, 1e-9), ('AU_DLN_KM', x, 1e-12), ('AU_QNM_CYC', QC, 1e-12)):
        v = A(nm)
        if v is None: fail.append('B: %s absent from the after dbase' % nm); continue
        e = np.nanmax(np.abs(v - ref)); print('B  %-12s after vs A: max|diff| %.2e (tol %.0e)' % (nm, e, tol)); e < tol or fail.append('B: ' + nm)
    for k in range(1, 16):
        e = np.nanmax(np.abs(A('AU_DLN_KM_L%d' % k) - lag(x, k)))
        if not e < 1e-12: fail.append('B: AU_DLN_KM_L%d' % k)
    kml = A('AU_KM_L'); e = np.nanmax(np.abs(np.diff(kml) - A('AU_DLN_KM')[1:] - g)); print('B  AU_KM_L increments - (DLN_KM + g): max|.| %.2e' % e); e < 1e-12 or fail.append('B: AU_KM_L increments')
    if opt('--before'):
        a3 = P['au_a3_nem']; dN = A('AU_NADJ_M') - S('AU_NADJ_M'); dK = A('AU_KM_L') - S('AU_KM_L'); e1 = np.nanmax(np.abs(dN - a3 * dK)); e2 = np.nanmax(np.abs(A('AU_NLEAF_M') - S('AU_NLEAF_M')))
        print('C  AU_NADJ_M(after) - (before) = a3*(AU_KM_L after - before): max|.| %.2e; AU_NLEAF_M unchanged: max|diff| %.2e' % (e1, e2))
        (e1 < 1e-12 and e2 < 1e-12) or fail.append('C: level inertness (note: AU_NLEAF_M also moves if any other row changed its inputs)')
        print('C  REPORTED AU_QADJ_M sd %.4f -> %.4f; launch %+.4f -> %+.4f' % (np.nanstd(S('AU_QADJ_M')), np.nanstd(A('AU_QADJ_M')), S('AU_QADJ_M')[-1], A('AU_QADJ_M')[-1]))
print('SP.DN3 P1: PASS' if not fail else 'SP.DN3 P1: FAIL -- ' + '; '.join(fail))

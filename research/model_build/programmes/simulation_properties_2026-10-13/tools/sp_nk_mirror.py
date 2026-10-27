#!/usr/bin/env python3
"""sp_nk_mirror.py -- OFFLINE MIRROR of the in-pilot controls of batch SP.NK (SP.N2 P1/P1b/P3, SP.N1 P1(a)(b)(c)(d-support); SP.KS is mirrored by tools/sp_k_stocks_t0.py --after). MATLAB-free, READ-ONLY.

Usage:  sp_nk_mirror.py <repo> --after <dbase_updated.mat> [--before <snapshot_pre_dbase_updated.mat>] [--mod <consumption_joint.mod>]
  --after   the dbase the pilot wrote (default <repo>/auspac/data/dbase_updated.mat)
  --before  a COPY of the record's dbase taken BEFORE the battery (the N1 'AU_Q_k / AU_SD / AU_Q_WEDGE equal the record' control; optional)
  --mod     the joint model whose companion laws are parsed (default <repo>/auspac/model/consumption_joint.mod); the laws are unchanged by the batch (P2)
Run on the RECORD dbase (before the battery) the N1 and N2 sections print FAIL: that is the instrument's negative control (it can see the rows are absent).
"""
import re, sys, pathlib, numpy as np, scipy.io as sio
from scipy import sparse
from scipy.sparse.linalg import spsolve

repo = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 and not sys.argv[1].startswith('--') else pathlib.Path('.').resolve()
arg = lambda k, d=None: sys.argv[sys.argv.index(k) + 1] if k in sys.argv else d
AFT = arg('--after', str(repo / 'auspac/data/dbase_updated.mat')); BEF = arg('--before'); MOD = arg('--mod', str(repo / 'auspac/model/consumption_joint.mod'))

def load(p):
    d = sio.loadmat(p); names = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__'].astype(float)
    return {n: D[:, i].copy() for i, n in enumerate(names)}, str(d['INIT__'][0]), D.shape[0]
S, init, T = load(AFT)
y0, q0 = int(init[:4]), int(init[5]); qlab = lambda t: f"{y0 + (q0 - 1 + t)//4}Q{(q0 - 1 + t) % 4 + 1}"
A1995 = next(t for t in range(T) if qlab(t) == '1995Q1')
txt = open(MOD).read()
params = {m.group(1): float(m.group(2)) for m in re.finditer(r'(?m)^\s*([A-Za-z_]\w*)\s*=\s*([-+0-9.eE]+)\s*;', txt)}
lag = lambda x, k=1: np.r_[np.full(k, np.nan), x[:-k]]
FAILS = []
def chk(name, val, tol, note=''):
    ok = (val < tol) if np.isfinite(val) else False
    print(f'  {"PASS" if ok else "FAIL"}  {name}: {val:.3e} (tol {tol:g}) {note}')
    if not ok: FAILS.append(name)
def mxd(a, b):
    f = np.isfinite(a) | np.isfinite(b)
    if not np.array_equal(np.isfinite(a), np.isfinite(b)): return np.inf
    return float(np.max(np.abs(a[f] - b[f]))) if f.any() else 0.0
print(f'SP.NK mirror | after {AFT} ({T} q {qlab(0)}..{qlab(T-1)}) | model {MOD}')

# ------------------------------------------------------------------ SP.N2
print('\n== SP.N2 (belief-state histories)')
CP = {'AU_BS_YHAT_NM': 'AU_YHAT_NM', 'AU_BS_S_GAP': 'AU_S_GAP', 'AU_BS_QM_GAP': 'AU_QM_GAP', 'AU_BS_YHAT_NMK_GAP': 'AU_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP': 'AU_YHAT_DW_GAP',
      'AU_BS_I_GAP': 'AU_I_GAP', 'AU_BS_PI_GAP': 'AU_PI_GAP', 'AU_BS_U_GAP': 'AU_U_GAP', 'AU_BS_YHAT_US': 'AU_YHAT_US'}
for b, c in CP.items(): chk(f'{b} == {c}', mxd(S[b], S[c]), 1e-15)
chk('AU_BS_S_GAP_LAG == lag(AU_BS_S_GAP)', mxd(S['AU_BS_S_GAP_LAG'], lag(S['AU_BS_S_GAP'])), 1e-15)
chk('AU_BS_I_GAP_LAG == lag(AU_BS_I_GAP)', mxd(S['AU_BS_I_GAP_LAG'], lag(S['AU_BS_I_GAP'])), 1e-15)
chk('AU_BS_G_GAP == 0', float(np.max(np.abs(S['AU_BS_G_GAP']))), 1e-15)
# the companion laws (parsed from the .mod): P1 re-run with res = state - law reproduces the states; P1b residual list
BS = ['AU_BS_YHAT_NM', 'AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP', 'AU_BS_I_GAP', 'AU_BS_I_GAP_LAG', 'AU_BS_PI_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_US']
RES = {b: 'res_bs_' + b[6:].lower() for b in BS}
IDENT = re.compile(r'(?<![0-9.])\b([A-Za-z_]\w*)\b(\(-(\d+)\))?')
def eqn(name):
    m = re.search(r"\[blockname='',name='" + name + r"'\]\s*\n\s*" + name + r"\s*=(.*?);", txt, re.S); assert m, name; return m.group(1).strip()
def comp(rhs):
    def rp(m):
        nm, lg = m.group(1), m.group(3)
        if nm in params and not lg: return repr(params[nm])
        return f"L({nm!r},{int(lg)})" if lg else f"V({nm!r})"
    return IDENT.sub(rp, rhs)
LAW = {b: comp(eqn(b)) for b in BS}
Z = np.zeros(T)
def evl(code, ser, t):
    return eval(code, {'V': lambda n: ser[n][t], 'L': lambda n, k: ser[n][t - k] if t - k >= 0 else np.nan, 'np': np})
ser0 = dict(S); [ser0.__setitem__(RES[b], Z) for b in BS]
res = {b: S[b] - np.array([evl(LAW[b], ser0, t) for t in range(T)]) for b in BS}
ser1 = dict(S); [ser1.__setitem__(RES[b], res[b]) for b in BS]
p1 = max(float(np.nanmax(np.abs(np.array([evl(LAW[b], ser1, t) for t in range(T)]) - S[b]))) for b in BS)
chk('P1: the 12 laws with res = state - law reproduce the states', p1, 1e-12)
chk('P1b: res_bs_s_gap_lag, res_bs_i_gap_lag, res_bs_g_gap == 0', max(float(np.nanmax(np.abs(res[b]))) for b in ('AU_BS_S_GAP_LAG', 'AU_BS_I_GAP_LAG', 'AU_BS_G_GAP')), 1e-12)
print('  res_bs sd(1995+) / launch: ' + '; '.join(f'{b[6:]} {np.nanstd(res[b][A1995:]):.5f}/{res[b][-1]:+.5f}' for b in BS))
# P3: the 10-year test
r10 = S['AU_I10Y_GAP'] - S['AU_PV_I'] - S['AU_TP_GAP']; ok = np.isfinite(r10) & np.isfinite(S['AU_PV_I'])
ok[:A1995] = False
sd10 = float(np.std(r10[ok])); cr = float(np.corrcoef(S['AU_PV_I'][ok], S['AU_I10Y_GAP'][ok])[0, 1])
print(f'  P3: res_AU_I10Y sd {sd10:.4f} (bar 0.301 +-0.002; zero-belief record 0.391), corr(AU_PV_I, AU_I10Y_GAP) {cr:.4f} (0.893; record 0.787) -- the bar is the N2-ALONE Tier 0 value; in the batch N1 moves three beliefs (<=1.1 %), read a miss against it')
if not (abs(sd10 - 0.301) <= 0.002 and abs(cr - 0.893) <= 0.005): print('  NOTE P3 outside the N2-alone tolerance (bisect: N1 changes the QM/NMK/DW/YHAT_NM beliefs by name)'); FAILS.append('P3 (read, not a kill if N1 explains it)')
for p in ('AU_PV_YH', 'AU_PV_I', 'AU_PV_I_UIP'):
    x = S[p]; print(f'  {p}: sd(1995+) {np.nanstd(x[A1995:]):.5f}, launch {x[-1]:+.6f}, first finite {qlab(int(np.where(np.isfinite(x))[0][0]))} (record first finite 1993Q3)')

# ------------------------------------------------------------------ SP.N1
print('\n== SP.N1 (sector gaps = HP(1600) cycle of log Q_k - capacity_k)')
def hp(y, lam=1600.0):
    ok = np.isfinite(y); assert ok.sum() > 20 and np.all(np.diff(np.where(ok)[0]) == 1)
    x = y[ok]; n = len(x); e = np.ones(n); Dm = sparse.diags([e[:-2], -2 * e[:-2], e[:-2]], [0, 1, 2], shape=(n - 2, n))
    tr = spsolve((sparse.eye(n) + lam * Dm.T @ Dm).tocsc(), x); out = np.full(len(y), np.nan); out[ok] = tr; return out
P = lambda nm: params[nm]
w_nm, xl, kqh = P('au_w_qn_nm'), P('au_x_qm_leff'), 1.0
Q = {k: S['AU_Q_' + k] for k in ('M', 'NM', 'NMK', 'DW', 'AG')}
cap = {'M': S['AU_QNM_CYC'] + S['AU_QM_TREND'] + xl * (S['AU_ELS_L'] - S['AU_QM_TREND']), 'NM': S['AU_QN_NM_L'], 'DW': kqh * lag(np.log(S['AU_KH'])) + (1 - kqh) * S['AU_ELS_L'], 'AG': S['AU_ELS_L'], 'NMK': S['AU_QN_NMK_L']}
cyc = {k: np.log(Q[k]) - cap[k] - hp(np.log(Q[k]) - cap[k]) for k in cap}
# the market gap: w * cycle + the N1.6c constant (12 q launch window mean = AU_Y_GAP's)
fi = np.where(np.isfinite(S['AU_YHAT_NM_DEM']))[0]; wq = fi[-12:]
const = np.nanmean(S['AU_Y_GAP'][wq]) - np.mean(w_nm * cyc['NM'][wq])
chk('AU_QM_GAP == HPc(log Q_M - capM)', mxd(S['AU_QM_GAP'], cyc['M']), 1e-10)
chk('AU_YHAT_NM_DEM == w*HPc(log Q_NM - AU_QN_NM_L) + N1.6c constant', mxd(S['AU_YHAT_NM_DEM'], w_nm * cyc['NM'] + const), 1e-10, f'(constant {const:+.6f})')
chk('AU_YHAT_DW_GAP == HPc(log Q_DW - capDW)', mxd(S['AU_YHAT_DW_GAP'], cyc['DW']), 1e-10)
chk('AU_YHAT_AG_GAP == HPc(log Q_AG - ELS)', mxd(S['AU_YHAT_AG_GAP'], cyc['AG']), 1e-10)
nk = S['AU_YHAT_NMK_GAP'].copy(); sup = np.isfinite(nk); head = sup & ~np.isfinite(cyc['NMK'])
chk('AU_YHAT_NMK_GAP == HPc(log Q_NMK - AU_QN_NMK_L) (head seeded 0)', float(np.nanmax(np.abs((nk - cyc['NMK'])[sup & ~head]))), 1e-10, f'({head.sum()} head q seeded 0)')
YER, TLS, SD, WED = S['AU_YER'], S['AU_TLS'], S['AU_SD'], S['AU_Q_WEDGE']
tot = sum(Q.values()); m = np.isfinite(YER) & np.isfinite(TLS) & np.isfinite(SD) & np.isfinite(tot)
chk('adding-up |YER - TLS - SD - sum Q|/YER', float(np.max(np.abs(YER[m] - TLS[m] - SD[m] - tot[m]) / YER[m])), 1e-12)
chk('AU_Q_WEDGE == TLS + SD', float(np.nanmax(np.abs(WED - TLS - SD))), 1e-12)
law = {'M': cap['M'] + S['AU_QM_GAP'], 'NM': S['AU_QN_NM_L'] + S['AU_YHAT_NM_DEM'] / w_nm, 'NMK': S['AU_Q_NMK_L'], 'DW': cap['DW'] + S['AU_YHAT_DW_GAP'], 'AG': S['AU_ELS_L'] + S['AU_YHAT_AG_GAP']}
for k in Q:
    e = np.log(Q[k]) - law[k] - S['AU_QADJ_' + k]; chk(f'AU_QADJ_{k} == log Q - law', float(np.nanmax(np.abs(e))), 1e-12)
dsd = lambda x: float(np.nanstd(np.diff(x[np.isfinite(x)])))
gaps = {'M': S['AU_QM_GAP'], 'NM': S['AU_YHAT_NM_DEM'] / w_nm, 'DW': S['AU_YHAT_DW_GAP'], 'AG': S['AU_YHAT_AG_GAP']}
print('  sd(d AU_QADJ) vs the gap\'s own sd(d gap) [T1 N1-alone 0.0020/0.0010/0.0013/0.0050; record 0.0215/0.0140/0.0024/0.0613]: ' + '; '.join(f'{k} {dsd(S["AU_QADJ_" + k]):.4f}/{dsd(g):.4f}' for k, g in gaps.items()))
for k in ('M', 'NM', 'AG'): chk(f'add-factor {k} smoother than its gap', dsd(S['AU_QADJ_' + k]) - dsd(gaps[k]), 0.0)
chk('AU_DWS, AU_NMKS, AU_C_RDEV == 0', max(float(np.nanmax(np.abs(S[v]))) for v in ('AU_DWS', 'AU_NMKS', 'AU_C_RDEV')), 1e-12)
chk('AU_EPS_NMK is the NMK law residual (invertible from the states)', float(np.nanmax(np.abs(S['AU_EPS_NMK'] - (S['AU_YHAT_NMK_GAP'] - P('au_rho_nmk') * lag(S['AU_YHAT_NMK_GAP']) - P('au_beta_nmk_xed') * np.nan_to_num(S['AU_YHAT_US']) / 100 - P('au_beta_nmk_c') * lag(S['AU_YHAT_NM_DEM']))))), 1e-12)
print(f'  launch {qlab(T-1)}: QM {S["AU_QM_GAP"][-1]:+.5f}  NM(weighted) {S["AU_YHAT_NM_DEM"][-1]:+.5f}  NMK {nk[-1]:+.5f}  DW {S["AU_YHAT_DW_GAP"][-1]:+.5f}  AG {S["AU_YHAT_AG_GAP"][-1]:+.5f}')
if BEF:
    B, _, TB = load(BEF); assert TB == T
    for v in ('AU_Q_M', 'AU_Q_NM', 'AU_Q_NMK', 'AU_Q_DW', 'AU_Q_AG', 'AU_SD', 'AU_Q_WEDGE', 'AU_TLS'):
        chk(f'{v} equals the BEFORE (record) dbase', mxd(S[v], B[v]), 1e-300 if False else 1e-15)
else:
    print('  (no --before snapshot: AU_Q_k / AU_SD / AU_Q_WEDGE = record not compared; take `cp auspac/data/dbase_updated.mat snapshot_pre_dbase_updated.mat` BEFORE the battery)')

print('\n== SP.KS: run  python3 tools/sp_k_stocks_t0.py <repo> --after <the same dbase>  (its negative control prints FAIL on the record)')
print('\nSUMMARY: %s' % ('ALL PASS' if not FAILS else 'FAIL: ' + '; '.join(FAILS)))

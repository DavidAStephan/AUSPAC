#!/usr/bin/env python3
"""OE1 scouting read (analyst, 2026-12-03). READ-ONLY, MATLAB-free: reads auspac/data/dbase_updated.mat and auspac/aux/auspac_model_object.json.
NOT evidence of record: every number is to be reproduced by tools/oe1_probe.m in the block frame. Run from the repo root: python3 <this file>.
Self-check first: the shipped au_ecm_pac_m, au_m_pac_L1 (imports.m:209-213) and au_imp_tar_const (mean over 1995Q2..2026Q2) must reproduce."""
import json, numpy as np, scipy.io as sio
m = sio.loadmat('auspac/data/dbase_updated.mat'); names = [str(x[0][0]) for x in m['NAMES__']]; D = m['DATA__']; n = D.shape[0]
assert str(m['INIT__'][0]) == '1993Q1'
g = lambda k: D[:, names.index(k)].astype(float)
yr = 1993 + np.arange(n)//4; lab = [f"{a}Q{b}" for a, b in zip(yr, 1 + np.arange(n) % 4)]; idx = lab.index
pv = {p['name']: p['value'] for p in json.load(open('auspac/aux/auspac_model_object.json'))['param']}
L = lambda v, k=1: np.r_[np.full(k, np.nan), v[:-k]]; d = lambda v: np.r_[np.nan, np.diff(v)]; one = np.ones(n)
def adf(x, smp, p):
    dx = d(x); X = np.column_stack([one, L(x)] + [L(dx, k) for k in range(1, p+1)]); ok = smp & np.isfinite(dx) & np.isfinite(X).all(1)
    b = np.linalg.lstsq(X[ok], dx[ok], rcond=None)[0]; e = dx[ok] - X[ok]@b
    return b[1]/np.sqrt(((e@e)/(ok.sum()-X.shape[1])*np.linalg.inv(X[ok].T@X[ok]))[1, 1])
def ols(y, X, k):
    k = k & np.isfinite(y) & np.isfinite(X).all(1); b = np.linalg.lstsq(X[k], y[k], rcond=None)[0]; e = y[k] - X[k]@b
    se = np.sqrt(np.diag((e@e)/(k.sum()-X.shape[1])*np.linalg.inv(X[k].T@X[k]))); return b, b/se, se, int(k.sum())
lm = np.log(g('AU_M')); iad = g('AU_IAD_L'); mo = g('AU_M_O'); gm = pv['au_g_m']/100; giad = g('AU_G_IAD')
core = iad + pv['au_gamma_m_ne_w']*g('AU_RPM_NE_GAP') + pv['au_gamma_m_e_w']*g('AU_RPM_E_GAP') + pv['chi_m_cyc_w']*L(g('AU_YHAT_NM_DEM'))
inr = np.isfinite(mo); r2 = np.where(inr)[0][-1]; pre = inr & (np.arange(n) <= idx('2019Q4')); post = (np.arange(n) > idx('2019Q4')).astype(float)
yE = d(lm) - gm - (d(iad) - giad)
def tgt(extra, k):          # the target constant (and any extra term) re-fitted by OLS over k; returns the gap M_O - log M on every quarter
    X = np.column_stack([one] + extra); b = np.linalg.lstsq(X[k], (lm - core)[k], rcond=None)[0]; gp = X@b + core - lm; gp[~inr] = np.nan; return gp, b   # the dbase AU_M_O is NaN before 1995Q2: keep the block's own rows
def ecm(gp, k, extra=()):
    return ols(yE, np.column_stack([L(gp), L(d(lm)) - gm] + list(extra)), k)
gap, b0 = tgt([], inr); b, t, se, nn = ecm(gap, inr)
print(f"SELF-CHECK const {b0[0]-pv['au_imp_tar_const']:+.1e}  EC {b[0]-pv['au_ecm_pac_m']:+.1e}  lag {b[1]-pv['au_m_pac_L1']:+.1e}  (n {nn}, {lab[np.where(inr)[0][0]]}..{lab[r2]})")
assert abs(b0[0]-pv['au_imp_tar_const']) < 1e-10 and abs(b[0]-pv['au_ecm_pac_m']) < 1e-10 and abs(b[1]-pv['au_m_pac_L1']) < 1e-10
def row(tag, gp, k_adf, k_ecm):
    win = np.arange(r2-11, r2+1); b, t, se, nn = ecm(gp, k_ecm); bi, ti, _, _ = ecm(gp, k_ecm, [one]); bs, ts, _, _ = ecm(gp, k_ecm, [L(gp)*post]) if k_ecm[r2] else (None, [0, 0, np.nan], 0, 0)
    port = (0.048, 0.0804); sig = np.abs(t) >= 1.96; r89 = list(b)
    if sig.any() and not sig.all():          # imports.m:216-220: hold the insignificant speed at its PORTED value, re-fit the other
        j = int(np.where(sig)[0][0]); i0 = 1 - j; X = np.column_stack([L(gp), L(d(lm)) - gm]); bj, tj, _, _ = ols(yE - X[:, i0]*port[i0], X[:, [j]], k_ecm); r89[j] = bj[0]; r89[i0] = port[i0]
    print(f"{tag:<30s} ADF(1) {adf(gp,k_adf,1):.2f} ADF(4) {adf(gp,k_adf,4):.2f} | gap last {gp[r2]:+.4f}, last minus 12q mean {gp[r2]-gp[win].mean():+.4f} | EC {b[0]:.4f} (t {t[0]:.2f}) lag {b[1]:.4f} (t {t[1]:.2f}) n {nn}"
          f" | R89: EC {r89[0]:.4f} lag {r89[1]:.4f} | t(EC vs 0.1515) {(b[0]-pv['au_ecm_pac_m'])/se[0]:+.2f} | intercept {bi[2]:+.5f} (t {ti[2]:.2f}) | EC x post-2019 t {ts[2]:.2f}")
row('(a) shipped', gap, inr, inr); row('(b1) ECM to 2019Q4', gap, pre, pre)
g19, _ = tgt([], pre); row('(b2) const + ECM to 2019Q4', g19, pre, pre)
ssr = []
for i in range(np.where(inr)[0][0] + 19, r2 - 11):
    st = (np.arange(n) >= i).astype(float); gs, bs = tgt([st], inr); ssr.append((np.nansum(gs[inr]**2), adf(gs, inr, 1), lab[i], bs[1]))
print('break date by min SSR:', min(ssr)[2:], '| by min ADF(1):', min(ssr, key=lambda r: r[1])[1:])
for dt in ('2012Q1', '2020Q1', '2021Q3', '2021Q4', '2022Q1', '2022Q2', '2022Q3', '2022Q4', '2023Q1'):   # revision 2: the least-squares date +-2 q and the smallest-ADF date +-2 q
    st = (np.arange(n) >= idx(dt)).astype(float); gs, bs = tgt([st], inr); row(f'(c) step {dt} d={bs[1]:+.4f}', gs, inr, inr)
# revision 2, K9's read: the least-squares date with the last four quarters dropped (the search then ends twelve rows before the shortened end)
k4 = inr & (np.arange(n) <= r2 - 4); s4 = []
for i in range(np.where(inr)[0][0] + 19, r2 - 4 - 11):
    st = (np.arange(n) >= i).astype(float); X = np.column_stack([one, st]); bb = np.linalg.lstsq(X[k4], (lm - core)[k4], rcond=None)[0]; s4.append((float((((lm - core) - X@bb)[k4]**2).sum()), lab[i]))
print('K9 read: break date by min SSR with the last four quarters dropped:', min(s4)[1])
# revision 2: the critical values of the searched test, simulated here so the spec's numbers can be reproduced (seed fixed). Null: a driftless random
# walk of the block's length; dates searched over the same rows. Rule A = the date of the smallest sum of squares, then ADF(p) at that date (S1's rule);
# rule B = the smallest ADF(p) over all dates. A rough read (OE1_SIM draws, default 1500); the probe's 20,000-draw value with the AIC lag decides.
import os
def sim(nd, T, seed=20261203):
    rng = np.random.default_rng(seed); o = np.ones(T); out = []
    def a(x, p):
        dx = np.diff(x); cols = [o[p+1:], x[p:-1]] + [dx[p-k:len(dx)-k] for k in range(1, p+1)]; X = np.column_stack(cols); y = dx[p:]
        b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X@b; return b[1]/np.sqrt((e@e)/(len(y)-X.shape[1])*np.linalg.inv(X.T@X)[1, 1])
    for _ in range(nd):
        x = np.cumsum(rng.standard_normal(T)); best = (np.inf, None); m1 = m4 = np.inf
        for i in range(19, T - 12):
            st = (np.arange(T) >= i).astype(float); X = np.column_stack([o, st]); e = x - X@np.linalg.lstsq(X, x, rcond=None)[0]; s = e@e; a1 = a(e, 1); a4 = a(e, 4)
            if s < best[0]: best = (s, (a1, a4))
            m1 = min(m1, a1); m4 = min(m4, a4)
        out.append((best[1][0], best[1][1], m1, m4))
    return np.percentile(np.array(out), [5, 10], axis=0)
nd = int(os.environ.get('OE1_SIM', '1500')); q = sim(nd, int(inr.sum()))
print(f"searched-break critical values ({nd} draws, T {int(inr.sum())}): rule A (min-SSR date) ADF(1) 5% {q[0,0]:.2f} 10% {q[1,0]:.2f}, ADF(4) 5% {q[0,1]:.2f} 10% {q[1,1]:.2f} | rule B (min ADF) ADF(1) 5% {q[0,2]:.2f} 10% {q[1,2]:.2f}, ADF(4) 5% {q[0,3]:.2f} 10% {q[1,3]:.2f}")
gt, bt = tgt([np.arange(n, dtype=float)], inr); row(f'trend {bt[1]:+.5f}/q (not GN)', gt, inr, inr)
ge, be = tgt([iad], inr); row(f'free index elasticity 1{be[1]:+.4f}', ge, inr, inr)
yC = d(lm) - gm - (d(iad) - gm); X = np.column_stack([L(gap), L(d(lm)) - gm, one]); bc, tc, _, _ = ols(yC, X, inr)
print(f"seam read (AU_G_IAD history replaced by au_g_m/100): intercept {bc[2]:+.5f} (t {tc[2]:.2f}); means on the range: dlog M {np.nanmean(d(lm)[inr]):.5f}, dIAD {np.nanmean(d(iad)[inr]):.5f}, AU_G_IAD {np.nanmean(giad[inr]):.5f}, au_g_m/100 {gm:.5f}")

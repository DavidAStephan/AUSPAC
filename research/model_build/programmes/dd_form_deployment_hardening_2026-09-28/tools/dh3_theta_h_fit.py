#!/usr/bin/env python3
"""dh3_theta_h_fit.py -- DH3.2: the elasticity of hours per worker to the output gap, estimated on the twin's OWN history
(dd_twin/data/dbase_updated.mat, the pilot's database: AU_H_GAP = ABS hours per worker vs its broken deterministic trend, FRACTION;
AU_Y_GAP = the model's output gap, FRACTION). R89/R133: theta_h is ADOPTED iff |t| >= 1.96 on the pre-registered specification (S1).
Specifications (all printed; S1 is the one that decides, chosen before the run in PREREG_DH3.md):
  S1  h_t = rho*h_{t-1} + b*y_{t-1} + c        theta_h = b/(1-rho)  (delta-method s.e.)  -- the same lag structure as the live target leg
  S2  h_t = b*y_t + c                          static
  S3  S1 excluding 2020Q1-2021Q4               (COVID JobKeeper hours collapse)
Cross-check (not a decision): the heads gap n_t = AU_N_LEVEL on y_t, S1 and S2 forms -- heads + hours elasticities ~ 1 if productivity
is acyclical. Writes evidence/dh3/theta_h_fit.txt."""
import numpy as np, scipy.io as sio, pathlib
R = pathlib.Path(__file__).resolve().parents[3]
d = sio.loadmat(str(R/'dd_twin'/'data'/'dbase_updated.mat'), squeeze_me=True, struct_as_record=False)
names = [str(x).strip() for x in d['NAMES__']]; DATA = np.asarray(d['DATA__'], float)
init = d.get('INIT__'); freq = d.get('FREQ__')
def col(n): return DATA[:, names.index(n)]
h, y, n = col('AU_H_GAP'), col('AU_Y_GAP'), col('AU_N_LEVEL')
# quarter labels: INIT__ is a string like '1993Q2' or a dates object; fall back to an index
try: y0, q0 = int(str(init)[:4]), int(str(init)[-1])
except Exception: y0, q0 = None, None
T = len(h); lab = [f'{y0 + (q0 - 1 + i)//4}Q{(q0 - 1 + i)%4 + 1}' if y0 else str(i) for i in range(T)]
def ols(Y, X):
    b, *_ = np.linalg.lstsq(X, Y, rcond=None); e = Y - X@b; s2 = e@e/(len(Y) - X.shape[1]); V = s2*np.linalg.inv(X.T@X)
    return b, V, 1 - (e@e)/np.sum((Y - Y.mean())**2), len(Y)
out = [f'dh3_theta_h_fit | dbase {T} rows, first {lab[0]}, last {lab[-1]}']
def dyn(dep, excl=False, name=''):
    m = np.isfinite(dep[1:]) & np.isfinite(dep[:-1]) & np.isfinite(y[:-1])
    idx = np.where(m)[0] + 1
    if excl: idx = np.array([i for i in idx if not ('2020Q1' <= lab[i] <= '2021Q4')])
    Y = dep[idx]; X = np.column_stack([dep[idx-1], y[idx-1], np.ones(len(idx))]); b, V, r2, N = ols(Y, X)
    rho, bb = b[0], b[1]; th = bb/(1-rho); g = np.array([bb/(1-rho)**2, 1/(1-rho), 0]); se = float(np.sqrt(g@V@g))
    out.append(f'  {name:44s} rho {rho:+.4f} (t {rho/np.sqrt(V[0,0]):+.2f})  b {bb:+.4f} (t {bb/np.sqrt(V[1,1]):+.2f})  '
               f'long-run {th:+.4f} (s.e. {se:.4f}, t {th/se:+.2f})  R2 {r2:.3f}  N {N}  [{lab[idx[0]]}..{lab[idx[-1]]}]')
    return th, se, bb/np.sqrt(V[1,1])
def stat(dep, name=''):
    m = np.isfinite(dep) & np.isfinite(y); Y = dep[m]; X = np.column_stack([y[m], np.ones(m.sum())]); b, V, r2, N = ols(Y, X)
    out.append(f'  {name:44s} b {b[0]:+.4f} (t {b[0]/np.sqrt(V[0,0]):+.2f})  R2 {r2:.3f}  N {N}')
    return b[0], np.sqrt(V[0,0])
out.append('HOURS PER WORKER GAP on the OUTPUT GAP (theta_h)')
th1, se1, tb1 = dyn(h, name='S1 dynamic, y(-1) [DECIDES]')
stat(h, name='S2 static, y(t)')
th3, se3, _ = dyn(h, True, name='S3 = S1 excluding 2020Q1-2021Q4')
out.append('HEADS GAP (AU_N_LEVEL) on the OUTPUT GAP (cross-check only)')
thn, sen, _ = dyn(n, name='S1 dynamic, y(-1)')
stat(n, name='S2 static, y(t)')
dyn(n, True, name='S3 excluding 2020Q1-2021Q4')
out.append(f'sum of long-run elasticities (hours S1 + heads S1): {th1 + thn:+.4f}  (~1 if productivity is acyclical)')
t = th1/se1
dec = 'ADOPT (|t| >= 1.96)' if abs(t) >= 1.96 and 0 < th1 < 1 else 'NOT IDENTIFIED OR OUT OF [0,1] -> calibrate from a cited class value'
out.append(f'R89 DECISION on S1: theta_h = {th1:+.4f}, t {t:+.2f} -> {dec}')
p = R/'research'/'model_build'/'programmes'/'dd_form_deployment_hardening_2026-09-28'/'evidence'/'dh3'/'theta_h_fit.txt'; p.write_text('\n'.join(out) + '\n'); print('\n'.join(out))

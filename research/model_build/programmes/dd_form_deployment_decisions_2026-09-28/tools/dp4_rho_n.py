#!/usr/bin/env python3
"""dp4_rho_n.py -- DP4.1 (R141, WORKFLOW_DEPLOYMENT_DECISIONS.md): the persistence rho_N of the market employment host's distance from its
target, on the twin's OWN history (dd_twin/data/dbase_updated.mat, the pilot's database), MATLAB-free.
  dist_t = AU_N_TARGET_t - log(AU_N_MKT_t)       (the host's error-correction distance, log points)
  S1 FULL SAMPLE  dist_t = c + rho*dist_{t-1} + e_t     [DECIDES -- named in the workflow (DP4.1) before this estimate existed]
  S2 excluding 2020Q1-2021Q4                            (disclosure)
Also prints the distance at launch (last finite quarter) and the launch-window (12 q) mean -- mode 'T''s D -- for the rebase.
Writes research/model_build/programmes/dd_form_deployment_decisions_2026-09-28/evidence/dp4/rho_n.txt; the RHO_N line is what unconditional_close.m READS."""
import numpy as np, scipy.io as sio, pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3]
d = sio.loadmat(str(R/'dd_twin'/'data'/'dbase_updated.mat'), squeeze_me=True, struct_as_record=False)
names = [str(x).strip() for x in d['NAMES__']]; DATA = np.asarray(d['DATA__'], float); init = d.get('INIT__')
col = lambda n: DATA[:, names.index(n)]
tgt, n = col('AU_N_TARGET'), col('AU_N_MKT')
dist = tgt - np.log(n)
try: y0, q0 = int(str(init)[:4]), int(str(init)[-1])
except Exception: y0, q0 = None, None
T = len(dist); lab = [f'{y0 + (q0 - 1 + i)//4}Q{(q0 - 1 + i)%4 + 1}' if y0 else str(i) for i in range(T)]
out = [f'dp4_rho_n | dbase {T} rows, first {lab[0]}, last {lab[-1]} | dist = AU_N_TARGET - log(AU_N_MKT)']
def ar1(excl, name):
    m = np.isfinite(dist[1:]) & np.isfinite(dist[:-1]); idx = np.where(m)[0] + 1
    if excl: idx = np.array([i for i in idx if not ('2020Q1' <= lab[i] <= '2021Q4')])
    Y = dist[idx]; X = np.column_stack([np.ones(len(idx)), dist[idx-1]])
    b, *_ = np.linalg.lstsq(X, Y, rcond=None); e = Y - X@b; s2 = e@e/(len(Y) - 2); V = s2*np.linalg.inv(X.T@X)
    out.append(f'  {name:40s} rho {b[1]:+.5f} (s.e. {np.sqrt(V[1,1]):.5f})  c {b[0]:+.6f}  half-life {np.log(0.5)/np.log(abs(b[1])):.2f} q  '
               f'N {len(Y)}  [{lab[idx[0]]}..{lab[idx[-1]]}]')
    return b[1]
rho1 = ar1(False, 'S1 FULL SAMPLE [DECIDES]'); ar1(True, 'S2 excluding 2020Q1-2021Q4')
fin = np.where(np.isfinite(dist))[0]; il = fin[-1]
out.append(f'  distance at launch ({lab[il]}): {dist[il]:+.6f} log points; 12-q launch-window mean: {np.nanmean(dist[il-11:il+1]):+.6f}')
out.append(f'  sample mean {np.nanmean(dist):+.6f}, sd {np.nanstd(dist):.6f}')
if not (0 < rho1 < 1): out.append('RULE: rho_N outside (0,1) -- mode D cannot use it; STOP'); ok = False
else: out.append(f'RHO_N={rho1:.6f}'); ok = True
p = R/'research'/'model_build'/'programmes'/'dd_form_deployment_decisions_2026-09-28'/'evidence'/'dp4'; p.mkdir(parents=True, exist_ok=True)
(p/'rho_n.txt').write_text('\n'.join(out) + '\n'); print('\n'.join(out)); sys.exit(0 if ok else 1)

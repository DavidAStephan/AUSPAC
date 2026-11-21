#!/usr/bin/env python3
"""pg_w3e_legs.py <dump folder> -- ROW PG (2026-11-21): split wall W3e's statistic for the host AU_IB_NM across the legs of its target, MCE, on the
dump of the gate's own T* = 320 pair (+10 % permanent commodity trend minus its grown control) and of the witness pair (T* + 60).

    AU_IB_NM_TARGET = AU_IB_NM_O + au_binv_hat_w*AU_IB_NM_HAT + au_inv_k_on*au_binv_k*(AU_Q_GAP(-1) - X_AU_QREF)
    AU_IB_NM_O      = const + au_binv_scale*AU_ELS_L(-1) + au_inv_kn_on*au_inv_kn*(CES(log AU_KB_NM(-1) - AU_ELS_L(-1)) - ref)
    AU_IB_NM_HAT    = rho*HAT(-1) + (1-rho)*(AU_YHAT_NM(-1) + sigma_nm_w*AU_RKB_GAP(-1)) + au_inv_y_on*(1-rho)*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm - AU_YHAT_NM(-1) - ref)
(consumption_joint_mce.mod). CONTROL: the three legs sum to the target's deviation, and the target's E(M), E(L1), E(L2) are the gate report's.
Statistic as the gate: g = [dv(1), diff(dv)]; E(w) = max|g(W_w start : Q205)|; rho1 = (E(L1)/E(M))^(1/50), rho2 = (E(L2)/E(L1))^(1/50); windows
M = Q96, L1 = Q146, L2 = Q196. A read: no wall, no verdict."""
import csv, sys, pathlib, numpy as np
D = pathlib.Path(sys.argv[1])
def load(f): return {r[0]: np.array([float(x) for x in r[1:]]) for r in list(csv.reader(open(D/f)))[1:]}
dev, wit, ctl = load('w3e_dev.csv'), load('w3e_dev_witness.csv'), load('w3e_ctl.csv')
par = {r[0]: float(r[1]) for r in csv.reader(open(D/'w3e_params.csv'))}
L = lambda x: np.concatenate([[0.0], x[:-1]])
W = [96, 146, 196]; END = 205
def stat(dv):
    g = np.concatenate([[dv[0]], np.diff(dv)]); e = [np.max(np.abs(g[w - 1:END])) for w in W]
    with np.errstate(divide='ignore', invalid='ignore'): r = [(e[1]/e[0])**(1/50), (e[2]/e[1])**(1/50)]
    return g, e, r
def legs(d):
    k = par.get('au_inv_k_on', 0.0)*par.get('au_binv_k', 0.0)
    return {'AU_IB_NM_O  (trend + capital-stock term)': d['AU_IB_NM_O'],
            'hat_w * AU_IB_NM_HAT (belief leg)': par['au_binv_hat_w']*d['AU_IB_NM_HAT'],
            'k * AU_Q_GAP(-1)': k*L(d['AU_Q_GAP'])}
print('PG W3E LEGS | host AU_IB_NM | params: au_binv_hat_w %.4f, au_inv_k_on*au_binv_k %.4f, au_inv_kn_on*au_inv_kn %.4f, au_binv_scale %.4f, sigma_nm_w %.4f, au_inv_y_on %.1f, rho_ib_aux_w %.4f'
      % (par['au_binv_hat_w'], par.get('au_inv_k_on', 0)*par.get('au_binv_k', 0), par.get('au_inv_kn_on', 0)*par.get('au_inv_kn', 0), par.get('au_binv_scale', float('nan')),
         par.get('sigma_nm_w', float('nan')), par.get('au_inv_y_on', 0), par.get('rho_ib_aux_w', float('nan'))))
for nm, d in (('T* = 320', dev), ('witness T* + 60', wit)):
    lg = legs(d); tot = sum(lg.values()); tg = d['AU_IB_NM_TARGET']
    print('\n[%s] CONTROL legs sum to the target: max|sum - target| over Q1-Q%d = %.2e' % (nm, END, np.max(np.abs(tot[:END] - tg[:END]))))
    print('  %-44s %11s %11s %11s %8s %8s | level dev Q100 %% Q150 %% Q205 %%' % ('leg (growth of its deviation, a quarter)', 'E(M)', 'E(L1)', 'E(L2)', 'rho1', 'rho2'))
    for k, v in [('TARGET', tg)] + list(lg.items()):
        g, e, r = stat(v); print('  %-44s %11.3e %11.3e %11.3e %8.5f %8.5f | %+9.5f %+9.5f %+9.5f' % (k, e[0], e[1], e[2], r[0], r[1], 100*v[99], 100*v[149], 100*v[204]))
    # signed growth at the three windows' ends, to see cancellation between the legs
    print('  signed growth of the deviation x 1e6, at Q100 / Q125 / Q150 / Q175 / Q200:')
    for k, v in [('TARGET', tg)] + list(lg.items()):
        g = np.concatenate([[v[0]], np.diff(v)]); print('  %-44s' % k + ' '.join('%+9.3f' % (1e6*g[q - 1]) for q in (100, 125, 150, 175, 200)))
print('\nTRACES (T* pair): the growth statistic and the level deviation of what the legs read')
print('  %-22s %11s %11s %11s %8s %8s | dev Q100     Q150     Q205     Q300' % ('variable', 'E(M)', 'E(L1)', 'E(L2)', 'rho1', 'rho2'))
tr = ['AU_ELS_L', 'AU_KB_NM', 'AU_YHAT_NM', 'AU_RKB_GAP', 'AU_YHAT_NM_DEM', 'AU_Q_GAP', 'AU_IB_NM', 'AU_PQ_NM', 'AU_RW_L', 'AU_S_GAP', 'AU_Q_NM', 'AU_G', 'AU_YER', 'AU_I_GAP', 'AU_NFA_GDP'] + sys.argv[2:]
for nm in tr:
    if nm not in dev: print('  %-22s not in the dump' % nm); continue
    v = dev[nm]
    if nm in ('AU_KB_NM', 'AU_IB_NM', 'AU_PQ_NM', 'AU_Q_NM', 'AU_G', 'AU_YER'):   # levels: log deviation from the control
        v = np.log(ctl[nm] + dev[nm]) - np.log(ctl[nm])
    g, e, r = stat(v); print('  %-22s %11.3e %11.3e %11.3e %8.5f %8.5f | %+.3e %+.3e %+.3e %+.3e' % (nm, e[0], e[1], e[2], r[0], r[1], v[99], v[149], v[204], v[299]))
print('PG W3E LEGS: DONE')

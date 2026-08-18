#!/usr/bin/env python3
"""Flow-exact decomposition of the 100bp eps_i consumption path, current vintage.

Reads mon_regime0.mat (unit eps_i impulse, all endo, deviation space) and
dynare/aux/model_object.json (compiled parameters + h_pac_c loadings).
Legs of diff(ln_c_level) per au_pac.mod:2079, cumulated; identity residual printed.
Also splits pac_expectation_pac_c into per-state h-vector contributions.
Scale: normalised so i_au Q1 = 0.25 %/q (100bp annualised), as in the battery.
"""
import scipy.io as sio, json, numpy as np

d = sio.loadmat('mon_regime0.mat', simplify_cells=True)
names = [str(x).strip() for x in d['endo_names']]
ix = {n: i for i, n in enumerate(names)}
Y = d['data']

mo = json.load(open('../../dynare/aux/model_object.json'))
P = {p['name']: p['value'] for p in mo['param']}

sc = 0.25 / Y[ix['i_au'], 0]
Y = Y * sc
T = 60


def s(n, lag=0):
    x = Y[ix[n], :T]
    if lag:
        x = np.concatenate([np.zeros(lag), x[:-lag]])
    return x

dln_c = np.concatenate([[Y[ix['ln_c_level'], 0]], np.diff(Y[ix['ln_c_level'], :T])])

legs = {}
legs['EC b0'] = P['b0_c'] * (s('c_hat', 1) - s('ln_c_level', 1))
legs['b1 lag'] = P['b1_c'] * np.concatenate([[0], dln_c[:-1]])
legs['expectation'] = s('pac_expectation_pac_c')
legs['b2 rate'] = P['b2_c'] * s('i_gap', 1) / 100
legs['b3 yhat'] = P['b3_c'] * s('yhat_au')
legs['HtM'] = (P['b_HtM'] * (s('wt_H_real_gap') - s('yhat_au'))
               + P['b_HtM_tr'] * (s('tr_H_real_gap') - s('yhat_au'))
               + P['b_HtM_pr'] * (s('prop_H_real_gap') - s('yhat_au')))
legs['wealth'] = P['alpha_c_w'] * s('wealth_gap')
legs['gn'] = P['kappa_c_gn'] * s('dln_y_star', 1)
legs['DSR'] = P['alpha_DSR'] * (s('DSR_gap') - s('DSR_gap', 1)) / 100
legs['dep'] = P['alpha_dep'] * (s('dep_inc_gap') - s('dep_inc_gap', 1)) / 100
legs['wagebill'] = P['alpha_c_wb'] * ((s('pi_w', 1) - s('pi_c', 1)) / 100
                                      + np.concatenate([[0], np.diff(Y[ix['ln_n_level'], :T])])[:T] * 0
                                      + np.concatenate([[Y[ix['ln_n_level'], 0]*0], np.diff(Y[ix['ln_n_level'], :T])]) * 0
                                      )
# dln_n(-1): diff of ln_n_level, lagged one
dln_n = np.concatenate([[Y[ix['ln_n_level'], 0]], np.diff(Y[ix['ln_n_level'], :T])])
legs['wagebill'] = P['alpha_c_wb'] * ((s('pi_w', 1) - s('pi_c', 1)) / 100
                                      + np.concatenate([[0], dln_n[:-1]])
                                      + (P['w_sav_T'] / P['w_sav_L'])
                                      * np.concatenate([[0], np.diff(np.concatenate([[0], Y[ix['tr_H_real_gap'], :T-1]]))]))
# tr diff lagged: diff(tr_H_real_gap(-1)) = tr(-1) - tr(-2)
tr = Y[ix['tr_H_real_gap'], :T]
tr_l1 = np.concatenate([[0], tr[:-1]])
tr_l2 = np.concatenate([[0, 0], tr[:-2]])
legs['wagebill'] = P['alpha_c_wb'] * ((s('pi_w', 1) - s('pi_c', 1)) / 100
                                      + np.concatenate([[0], dln_n[:-1]])
                                      + (P['w_sav_T'] / P['w_sav_L']) * (tr_l1 - tr_l2))

tot = sum(legs.values())
resid = dln_c - tot
Q = 10
print(f'flow-exact check: max |resid| over Q1..Q{T} = {np.max(np.abs(resid)):.2e}')
print(f'\ncumulative contributions to ln_c_level @Q{Q} (x100 = pp):')
for k, v in sorted(legs.items(), key=lambda kv: np.sum(kv[1][:Q])):
    print(f'  {k:12s} {100*np.sum(v[:Q]):+.3f}')
print(f'  {"TOTAL":12s} {100*np.sum(dln_c[:Q]):+.3f}   (ln_c_level @Q{Q} = {100*Y[ix["ln_c_level"], Q-1]:+.3f})')

# ---- expectation stack: per-state h contributions --------------------------
print('\nexpectation stack, per-state cumulative @Q10 (x100):')
h = {k[len('h_pac_c_var_'):]: v for k, v in P.items() if k.startswith('h_pac_c_var_')}
contrib = {}
for key, coef in h.items():
    if coef == 0:
        continue
    if key.endswith('_lag_lag_1'):
        base = key[:-len('_lag_lag_1')]
        lag = 2
    elif key.endswith('_lag_1'):
        base = key[:-len('_lag_1')]
        lag = 1
    else:
        continue
    if base == 'g_gap':
        base = 'g_dem_gap'
    if base == 'c_hat':
        x = (s('c_hat', 1) - P['a_c_y'] * ((s('ln_QN_cyc', 1) - s('ln_QN_g', 1)
             - P['phi_fo'] * P['w_qn_m'] * s('ln_QN_m_cyc', 1)) / P['norm_c_inc']))
        contrib['c_hat(net)'] = coef * x
        continue
    if base not in ix:
        print(f'  [skip {base}: not in endo]')
        continue
    contrib[f'{base}(-{lag})'] = coef * s(base, lag)
for k, v in sorted(contrib.items(), key=lambda kv: np.sum(kv[1][:Q])):
    c = 100 * np.sum(v[:Q])
    if abs(c) > 0.005:
        print(f'  {k:24s} {c:+.3f}')
tot_h = sum(contrib.values())
print(f'  {"stack total":24s} {100*np.sum(tot_h[:Q]):+.3f}  (direct sum of endo leg: {100*np.sum(legs["expectation"][:Q]):+.3f})')

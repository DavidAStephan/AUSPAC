#!/usr/bin/env python3
"""db5_1_ugap.py -- ROW DB5.1 (R0 half): the exchange-rate shock's unemployment path attributed term by term on the DB1.1 dump
(evidence/probe/db1_eps_s/dump, 10 % appreciation, R0). At Q2/Q8/Q16 (and Q4, Q12, Q20): (1) the deviation of AU_U attributed through
its identity by one-argument-at-a-time moves from the no-shock to the shocked value (market employment, other employment, participation;
trend employment and the NAIRU are unshocked); (2) the market employment host's growth deviation, every compiled term (ir_terms);
(3) the belief hat AU_N_HAT's own equation terms (the output-gap leg, the real-wage leg au_n_rw*AU_RW_L(-1), the population leg, its AR),
since the host reads the hat through both its EC (au_n_hat_w*AU_N_HAT in the target) and its expectation pe_n_hat.
Writes evidence/db5/eps_s_ugap_R0.md. The HY half and the post-compile knock-outs need MATLAB (run_r0_diag.sh with R0D_SET)."""
import os, sys, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import ir_terms as it
EV = os.path.join(HERE, '..', 'evidence'); TAG = sys.argv[1] if len(sys.argv) > 1 else 'db1_eps_s'; dump = os.path.join(EV, 'probe', TAG, 'dump')
h, D1 = it.load_dump(dump, 'eps_s', 'R0', 's1'); _, D0 = it.load_dump(dump, 'eps_s', 'R0', 's0'); model, P = it.load_params(dump, 'eps_s', 'R0'); eqs, _ = it.load_eqs(model)
ix = {int(v): i for i, v in enumerate(h)}; Q = [2, 4, 8, 12, 16, 20]; phi = P['au_phi_lfp']
def ugap(ub, nl, lf): return 100*(1 - ub/100)*(1 - np.exp(nl - phi*lf))
out = [f'# DB5.1 (R0) -- the 10 % appreciation (eps_s) and unemployment: term-by-term attribution on dump {TAG}', '',
       f'{"Q":>3s} {"dU pp":>8s} | {"via N_MKT":>10s} {"via N_oth":>10s} {"via LFP":>9s} {"via NAIRU":>10s} {"cross":>8s}']
for q in Q:
    k = ix[q-1]; g1 = lambda v: D1[v][k]; g0 = lambda v: D0[v][k]
    nl0 = np.log(g0('AU_N')) - g0('AU_NSTAR_L'); nl1 = np.log(g1('AU_N')) - g1('AU_NSTAR_L')
    base = ugap(g0('AU_UBAR_EFF'), nl0, g0('AU_LFP_GAP'))
    d_mkt = ugap(g0('AU_UBAR_EFF'), np.log(g0('AU_N') + g1('AU_N_MKT') - g0('AU_N_MKT')) - g0('AU_NSTAR_L'), g0('AU_LFP_GAP')) - base
    d_oth = ugap(g0('AU_UBAR_EFF'), nl1, g0('AU_LFP_GAP')) - base - d_mkt
    d_lf = ugap(g0('AU_UBAR_EFF'), nl1, g1('AU_LFP_GAP')) - ugap(g0('AU_UBAR_EFF'), nl1, g0('AU_LFP_GAP'))
    d_ub = (g1('AU_UBAR_EFF') - g0('AU_UBAR_EFF')) + ugap(g1('AU_UBAR_EFF'), nl1, g1('AU_LFP_GAP')) - ugap(g0('AU_UBAR_EFF'), nl1, g1('AU_LFP_GAP'))
    dU = g1('AU_U') - g0('AU_U'); cross = dU - (d_mkt + d_oth + d_lf + d_ub)
    out.append(f'{q:3d} {dU:+8.3f} | {d_mkt:+10.3f} {d_oth:+10.3f} {d_lf:+9.3f} {d_ub:+10.3f} {cross:+8.3f}')
out.append('\nmarket employment: log-level deviation % and the host\'s growth terms (x100) at those quarters')
e = [x for x in eqs if x.get('tags', {}).get('name') == 'AU_N_MKT'][0]; T = it.terms(it.to_ast(e['rhs']), 1.0, 1); E1, E0 = it.Ev(D1, P), it.Ev(D0, P); n = len(h)
out.append(f'  {"term":60s}' + ''.join(f'{"Q"+str(q):>9s}' for q in Q) + f'{"cum1..16":>10s}')
lev = 100*(np.log(D1['AU_N_MKT']) - np.log(D0['AU_N_MKT'])); out.append(f'  {"log N_MKT level %":60s}' + ''.join(f'{lev[ix[q-1]]:+9.4f}' for q in Q))
for s, nd in T:
    v = (s*E1(nd) - s*E0(nd))*np.ones(n); v = np.where(np.isfinite(v), v, 0)
    if np.nanmax(np.abs(v[h >= 0])) < 1e-6: continue
    out.append(f'  {it.label(nd, s)[:60]:60s}' + ''.join(f'{100*v[ix[q-1]]:+9.4f}' for q in Q) + f'{100*v[[ix[j] for j in range(16)]].sum():+10.4f}')
out.append('\nthe belief hat AU_N_HAT (the component the host reads through EC and pe_n_hat): its own equation terms, deviation x100')
e = [x for x in eqs if x.get('tags', {}).get('name') == 'AU_N_HAT'][0]; T = it.terms(it.to_ast(e['rhs']), 1.0, 2)
out.append(f'  {"term":60s}' + ''.join(f'{"Q"+str(q):>9s}' for q in Q))
hv = 100*(D1['AU_N_HAT'] - D0['AU_N_HAT']); out.append(f'  {"AU_N_HAT (x100)":60s}' + ''.join(f'{hv[ix[q-1]]:+9.4f}' for q in Q))
for s, nd in T:
    v = (s*E1(nd) - s*E0(nd))*np.ones(n); v = np.where(np.isfinite(v), v, 0)
    if np.nanmax(np.abs(v[h >= 0])) < 1e-7: continue
    out.append(f'  {it.label(nd, s)[:60]:60s}' + ''.join(f'{100*v[ix[q-1]]:+9.4f}' for q in Q))
for v in ('AU_RW_L', 'AU_Y_GAP', 'AU_YHAT_NM_DEM', 'AU_Q_NM', 'AU_U_GAP'):
    d = D1[v] - D0[v]; d = 100*(np.log(D1[v]) - np.log(D0[v])) if v == 'AU_Q_NM' else d
    out.append(f'  {"state " + v + (" (log % dev)" if v == "AU_Q_NM" else " (dev)"):60s}' + ''.join(f'{d[ix[q-1]]:+9.4f}' for q in Q))
os.makedirs(os.path.join(EV, 'db5'), exist_ok=True); open(os.path.join(EV, 'db5', f'eps_s_ugap_R0{"" if TAG == "db1_eps_s" else "_" + TAG}.md'), 'w').write('\n'.join(out) + '\n'); print('\n'.join(out))

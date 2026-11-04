#!/usr/bin/env python3
"""w3e_legs.py -- W3e diagnosis (register §1.-1129): split the consumption host's W3E-R statistic across the legs of its target, MCE, on the dump
written by run_w3e_dump.m (the gate's own T* = 320 pair: +10 % permanent commodity trend minus its grown control).
    AU_HH_TARGET = AU_PV_YH + AU_HH_OCOR_L + au_c_tw_i_live*AU_I_GAP + au_c_tw_pi_live*AU_PI_GAP + au_c_pvtax*AU_TAU_PAYG_GAP
                   + au_c_w*AU_WEALTH_GAP(-1) - au_ctw_on*au_c_w*((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C - AU_P_QNM_L)(-1)/100 - X_AU_PCREF)
(consumption_joint_mce.mod, equation AU_HH_TARGET). CONTROL: the legs sum to the target's deviation, and the target's E(M), E(L1), E(L2) reproduce
the gate report's AU_HH_COR line. Statistic as the gate (pf_gates_auspac.m:681-686): g = [dv(1), diff(dv)]; E(w) = max|g(W_w start : Q205)|,
rho1 = (E(L1)/E(M))^(1/50), rho2 = (E(L2)/E(L1))^(1/50); windows M = Q96, L1 = Q146, L2 = Q196. Extra variables to trace: argv[1:]."""
import csv, sys, pathlib, numpy as np
E = pathlib.Path(__file__).resolve().parents[1]/'evidence'
dev = {r[0]: np.array([float(x) for x in r[1:]]) for r in list(csv.reader(open(E/'w3e_dev.csv')))[1:]}
ctl = {r[0]: np.array([float(x) for x in r[1:]]) for r in list(csv.reader(open(E/'w3e_ctl.csv')))[1:]}
par = {r[0]: float(r[1]) for r in csv.reader(open(E/'w3e_params.csv'))}
T0 = len(next(iter(dev.values())))
for nm in ('AU_PADJ_C',):   # exogenous in the joint (varexo): no deviation under the shock
    assert nm not in dev; dev[nm] = np.zeros(T0)
L = lambda x: np.concatenate([[0.0], x[:-1]])          # lag; the pre-shock deviation is zero
W = [96, 146, 196]; END = 205
def stat(dv):
    g = np.concatenate([[dv[0]], np.diff(dv)]); e = [np.max(np.abs(g[w - 1:END])) for w in W]
    with np.errstate(divide='ignore', invalid='ignore'): r = [(e[1]/e[0])**(1/50), (e[2]/e[1])**(1/50)]
    return g, e, r
legs = {
    'PV_YH  (income PV)': dev['AU_PV_YH'],
    'OCOR_L (trend/other level)': dev['AU_HH_OCOR_L'],
    'I_GAP  x au_c_tw_i_live': par['au_c_tw_i_live']*dev['AU_I_GAP'],
    'PI_GAP x au_c_tw_pi_live': par['au_c_tw_pi_live']*dev['AU_PI_GAP'],
    'TAX    x au_c_pvtax': par['au_c_pvtax']*dev['AU_TAU_PAYG_GAP'],
    'WEALTH x au_c_w (t-1)': par['au_c_w']*L(dev['AU_WEALTH_GAP']),
    'PRICE WEDGE (ctw)': -par['au_ctw_on']*par['au_c_w']*L(dev['AU_P_C_L'] + dev['AU_P_STAR_L'] + dev['AU_PADJ_C'] - dev['AU_P_QNM_L'])/100,
}
tot = dev['AU_HH_TARGET']; s = sum(legs.values())
print(f'W3E LEGS | {len(dev)} endogenous, T* {len(tot)}')
print(f'CONTROL sum of legs vs AU_HH_TARGET deviation: max |diff| {np.max(np.abs(s - tot)):.2e} (target peak |dev| {np.max(np.abs(tot)):.2e})')
g, e, r = stat(tot)
print(f'CONTROL target: E(M) {e[0]:.3e} E(L1) {e[1]:.3e} E(L2) {e[2]:.3e} rho1 {r[0]:.5f} rho2 {r[1]:.5f}  (gate report: 5.303e-06 5.244e-06 3.870e-06, 0.99978 0.99394)')
Q = [1, 4, 8, 20, 40, 60, 80, 96, 110, 120, 130, 146, 160, 175, 196, 205, 240, 280, 320]
print('\nLEVEL deviation of each leg (log fraction), selected quarters:')
print(f'{"leg":30}' + ''.join(f'{"Q"+str(q):>11}' for q in Q))
for k, v in list(legs.items()) + [('TARGET', tot)]: print(f'{k:30}' + ''.join(f'{v[q-1]:+11.3e}' for q in Q))
print('\nGROWTH deviation g (the wall\'s object), selected quarters, and each leg scored as the gate scores the target:')
print(f'{"leg":30}' + ''.join(f'{"Q"+str(q):>11}' for q in Q[7:16]) + f'{"E(M)":>11}{"E(L1)":>11}{"E(L2)":>11}{"rho1":>9}{"rho2":>9}  argmax|g| Q96-205')
for k, v in list(legs.items()) + [('TARGET', tot)]:
    g, e, r = stat(v); am = 96 + int(np.argmax(np.abs(g[95:END])))
    print(f'{k:30}' + ''.join(f'{g[q-1]:+11.3e}' for q in Q[7:16]) + f'{e[0]:11.3e}{e[1]:11.3e}{e[2]:11.3e}{r[0]:9.5f}{r[1]:9.5f}  Q{am}')
g = np.concatenate([[tot[0]], np.diff(tot)]); sc = np.where(np.diff(np.sign(g[95:END])) != 0)[0] + 97
print(f'\ntarget g sign changes Q96-205: {list(sc[:20])}{" ..." if len(sc) > 20 else ""} ({len(sc)})')
# second level: the wealth gap's inputs (AU_WEALTH_GAP = rho*AU_WEALTH_GAP(-1) + (1-rho)*u + res), each u-term as a deviation, then filtered by the
# same AR(1) so each term's share of AU_WEALTH_GAP is exact; then scored in the target's units (x au_c_w, lagged once as the target reads it)
rw = par['au_rho_wlth']; lg = lambda nm: np.log(ctl[nm] + dev[nm]) - np.log(ctl[nm])
L2 = lambda x: L(L(x))
pw = (dev['AU_P_C_L'] + dev['AU_P_STAR_L'] + dev['AU_PADJ_C'] - dev['AU_P_QNM_L'])/100
u = {'house price gap x kappa_ph': par['au_kappa_ph']*L(dev['AU_PH_GAP']),
     'dwelling stock x kappa_ihq': par['au_kappa_ihq']*L(lg('AU_IH') - dev['AU_IH_O']),
     'income denominator x -kappa_nwy': -par['au_kappa_nwy']*par['au_cty_on']*(L(dev['AU_YH_DIS_REP']) + L2(pw)),
     'debt ratio x -kappa_debt': -par['au_kappa_debt']*L(dev['AU_D2Y_GAP']),
     'financial wealth x kappa_fw': par['au_kappa_fw']*L(dev['AU_FWSTOCK_GAP'])}
def ar1(x):
    y = np.zeros_like(x)
    for t in range(len(x)): y[t] = (rw*y[t-1] if t else 0.0) + (1 - rw)*x[t]
    return y
wsum = sum(ar1(v) for v in u.values())
print(f'\nWEALTH GAP second level (rho_wlth {rw:.4f}); CONTROL sum of filtered terms vs AU_WEALTH_GAP deviation: max |diff| {np.max(np.abs(wsum - dev["AU_WEALTH_GAP"])):.2e} (peak {np.max(np.abs(dev["AU_WEALTH_GAP"])):.2e})')
for k, v in u.items():
    x = par['au_c_w']*L(ar1(v)); g, e, r = stat(x); am = 96 + int(np.argmax(np.abs(g[95:END])))
    print(f'  {k:34}' + ''.join(f' Q{q} {x[q-1]:+.3e}' for q in (8, 40, 96, 146, 196, 320)) + f' | g E(M) {e[0]:.3e} E(L1) {e[1]:.3e} E(L2) {e[2]:.3e} rho1 {r[0]:.5f} rho2 {r[1]:.5f} argmax Q{am}')
for nm in sys.argv[1:]:
    if nm not in dev: print(f'  {nm}: not an endogenous'); continue
    g, e, r = stat(dev[nm]); am = 96 + int(np.argmax(np.abs(g[95:END])))
    print(f'TRACE {nm:24} level' + ''.join(f' Q{q} {dev[nm][q-1]:+.3e}' for q in (8, 40, 96, 146, 196, 320)) +
          f' | g E(M) {e[0]:.3e} rho1 {r[0]:.5f} rho2 {r[1]:.5f} argmax Q{am} | ctl Q1 {ctl[nm][0]:+.4e}')
print('\nW3E LEGS: DONE')

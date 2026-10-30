#!/usr/bin/env python3
"""cons_shock_decomp.py -- DIAGNOSTIC (principal 2026-10-30: consumption "looks quite weak relative to the other two models across a range of shocks,
diagnose why"). Reads the R0 dumps the comparator arms probe writes (COMPARM_DUMP; evidence/cons_shocks/dump/) and splits the deviation of log
consumption into the contribution of every term of the live host (consumption_joint.mod:2198) and of every target leg (:2210), each filtered
through the host's own dynamics d_t = (1 - ec + L1) d_{t-1} - L1 d_{t-2} + driver_t, so the parts add up exactly. CONTROL C0: the sum of the parts
reproduces the dumped consumption deviation to 1e-6 (x100) on every arm. Usage: cons_shock_decomp.py <dumpdir> <out.txt>."""
import sys, csv, math, glob, os
D, OUT = sys.argv[1], sys.argv[2]
def load(f):
    with open(f) as fh:
        r = list(csv.reader(fh)); hdr = r[0]; rows = [[float(x) for x in row] for row in r[1:]]
    return {n: [row[i] for row in rows] for i, n in enumerate(hdr)}
def params(f):
    with open(f) as fh: return {row[0]: float(row[1]) for row in list(csv.reader(fh))[1:] if row[0] != '__model__'}
arms = sorted({os.path.basename(f)[:-len('_R0_s1.csv')] for f in glob.glob(os.path.join(D, '*_R0_s1.csv'))})
o = open(OUT, 'w'); p = lambda *a: print(*a, file=o)
p('CONS SHOCK DECOMP (R0) -- contributions to log consumption (x100, % deviation), each driver filtered through the host dynamics')
Q = [1, 2, 4, 8, 12, 20, 40]; allok = True
for arm in arms:
    s1, s0, P = load(f'{D}/{arm}_R0_s1.csv'), load(f'{D}/{arm}_R0_s0.csv'), params(f'{D}/{arm}_R0_params.csv')
    h = s1['h']; i0 = h.index(0.0); n = len(h)
    d = lambda v: [a - b for a, b in zip(s1[v], s0[v])]
    dl = lambda v: [math.log(a) - math.log(b) for a, b in zip(s1[v], s0[v])]
    lag = lambda x, k=1: [0.0]*k + x[:-k]
    ec, L1 = P['au_ecm_pac_consumption'], P['au_hh_cor_pac_L1']
    c = dl('AU_HH_COR'); ypot = dl('AU_HH_YPOT')
    legs = {  # target legs at t (enter the host at t-1 through ec)
      'T: potential output log YPOT(-1)': [P['au_hh_ypot']*x for x in lag(ypot)],
      'T: OCOR_L other (ToT, residual)': [a - P['au_hh_ypot']*b for a, b in zip(d('AU_HH_OCOR_L'), lag(ypot))],
      'T: PV of income PV_YH (beliefs)': d('AU_PV_YH'),
      'T: real-rate legs (i, pi)': [P['au_c_tw_i_live']*a + P['au_c_tw_pi_live']*b for a, b in zip(d('AU_I_GAP'), d('AU_PI_GAP'))],
      'T: income-tax leg (PAYG at t)': [P['au_c_pvtax']*x for x in d('AU_TAU_PAYG_GAP')],
      'T: wealth leg (t-1)': [P['au_c_w']*x for x in lag(d('AU_WEALTH_GAP'))]}
    tsum = [sum(v[t] for v in legs.values()) for t in range(n)]; tg = d('AU_HH_TARGET')
    drv = {k: [ec*x for x in lag(v)] for k, v in legs.items()}
    gn = P['pac_consumption_component1_pac_growth_neutrality_correction']; oc = d('AU_HH_OCOR_L')
    drv.update({
      'SR: output gap (b3_c)': [P['b3_c']*x for x in d('AU_Y_GAP')],
      'SR: real wage-bill change (t-1)': [P['alpha_c_wb']*(a - b) for a, b in zip(lag(d('AU_WT_H_REAL_GAP')), lag(d('AU_WT_H_REAL_GAP'), 2))],
      'SR: debt service + deposit income': [P['au_c_dsr']*(a - b) + P['au_c_dep']*(e - f) for a, b, e, f in zip(d('AU_DSR_GAP'), lag(d('AU_DSR_GAP')), d('AU_DEP_INC_GAP'), lag(d('AU_DEP_INC_GAP')))],
      'SR: transfers change (t-1)': [P['au_c_trwb']*(a - b) for a, b in zip(lag(d('AU_TR_H_REAL_GAP')), lag(d('AU_TR_H_REAL_GAP'), 2))],
      'PE: target expectation pe_ocor': d('pe_ocor'),
      'PE: rate/infl/income/tax expectations': [P['au_c_tw_i']*a + P['au_c_tw_pi']*b + P['au_c_tw_yh']*e + P['au_c_tw_tau']*f for a, b, e, f in zip(d('pe_i_gap'), d('pe_pi_gap'), d('pe_yh'), d('pe_c_tau'))],
      'GN correction': [gn*(a - b) for a, b in zip(lag(oc), lag(oc, 2))],
      'residual res_AU_HH_COR': d('res_AU_HH_COR')})
    con = {}
    for k, x in drv.items():
        y = [0.0]*n
        for t in range(i0, n):
            y[t] = (1 - ec + L1)*y[t-1] - L1*y[t-2] + x[t]
        con[k] = y
    tot = [sum(v[t] for v in con.values()) for t in range(n)]
    err = max(abs(100*(tot[t] - c[t])) for t in range(i0, n)); terr = max(abs(tsum[t] - tg[t]) for t in range(i0, n))
    ok = err < 1e-6 and terr < 1e-9; allok &= ok
    p(f'\n=== {arm} === C0 sum-of-parts err {err:.1e} (target legs {terr:.1e}) -> {ok} | ec {ec}, L1 {L1}')
    p('%-40s %s' % ('quarter (1 = impact)', ''.join('%8d' % q for q in Q)))
    row = lambda nm, x: p('%-40s %s' % (nm, ''.join('%+8.3f' % (100*x[i0+q-1]) for q in Q)))
    row('CONSUMPTION', c); row('  memo: GDP', dl('AU_YER')); row('  memo: output gap', d('AU_Y_GAP')); row('  memo: potential YPOT', ypot)
    row('  memo: real wage bill WT_H_REAL_GAP', d('AU_WT_H_REAL_GAP')); row('  memo: consumption price P_C (level)', [x/100 for x in d('AU_P_C_L')])
    row('  memo: TARGET', tg)
    for k in con: row('  ' + k, con[k])
p(f'\nCONS SHOCK DECOMP: {"DONE" if allok else "CONTROL FAILED"}'); o.close()

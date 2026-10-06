#!/usr/bin/env python3
"""Decompose the 100bp eps_i response of the long rate and the business-investment chain,
per regime. Diagnosis for the REGIME=1 wrong-signed investment response.

Identities checked (au_pac.mod):
  i_10y_eh = pv_i + tp + cp_gap
  i_10y    = i_10y_eh - chi_i10y_u*(100*u_gap(-1)) - chi_i10y_pv*(100*pv_u_gap)
             (chi_i10y_u = 0, chi_i10y_pv = 4.00 -> premium = -400*pv_u_gap)
Chain: i_10y -> i_COE/i_LB/i_BBB -> wacc -> uc_k -> uc_k_gap -> rKB_hat -> ib_hat -> ln_ib_level_nm.
"""
import scipy.io as sio
import numpy as np

Q = [0, 1, 3, 7, 11, 19, 39]  # Q1,2,4,8,12,20,40
CHI_PV = 4.00

def show(label, series, sc=1.0):
    vals = '  '.join(f'Q{q+1}={sc*series[q]:+.4f}' for q in Q)
    pk = np.argmax(np.abs(series[:120]))
    print(f'  {label:26s} {vals}   peak {sc*series[pk]:+.4f} @Q{pk+1}')

for r in (0, 1, 2):
    d = sio.loadmat(f'mon_regime{r}.mat', simplify_cells=True)
    names = [str(x).strip() for x in d['endo_names']]
    ix = {n: i for i, n in enumerate(names)}
    Y = d['data']
    sc100 = 0.25 / Y[ix['i_au'], 0]          # scale unit impulse to 100bp annualised (0.25 q)
    g = lambda n: Y[ix[n], :] * sc100

    print(f'================ REGIME={r} : 100bp eps_i ================')
    print('-- rate complex (percent-class, %/q unless noted) --')
    show('i_au (pp ann)', g('i_au'), 4)
    show('u_gap (pp)', g('u_gap'), 100)
    show('pv_u_gap (pp)', g('pv_u_gap'), 100)
    show('pv_i', g('pv_i'))
    show('tp', g('tp'))
    show('cp_gap', g('cp_gap'))
    show('i_10y_eh', g('i_10y_eh'))
    premium = -CHI_PV * 100 * g('pv_u_gap')
    show('premium(-400*pv_u)', premium)
    show('i_10y', g('i_10y'))
    resid = g('i_10y') - (g('i_10y_eh') + premium)
    print(f'  identity residual max |.|: {np.max(np.abs(resid)):.2e}')
    print('-- investment chain --')
    show('wacc', g('wacc'))
    show('uc_k_gap', g('uc_k_gap'))
    show('rKB_hat (x100)', g('rKB_hat'), 100)
    show('ib_hat (%)', g('ib_hat'), 100)
    show('pac_exp_ib_nm (x1e4)', g('pac_expectation_pac_ib_nm'), 1e4)
    show('ln_ib_level_nm (%)', g('ln_ib_level_nm'), 100)
    show('ln_ib_m_cyc (%)', g('ln_ib_m_cyc'), 100)
    show('ln_ib_level (%)', g('ln_ib_level'), 100)
    show('ln_Q (%)', g('ln_Q'), 100)
    print()

#!/usr/bin/env python3
"""ct_pvw.py <rho> -- the AU_PV_YH legs from the belief VAR at income persistence rho: consumption.m C-T16b's computation in numpy, read from the frozen object.
Control: at the reference's rho_yh_aux it must reproduce the 13 written legs. Prints label, value; the labels are the written legs'."""
import json, sys, re, numpy as np
J = json.load(open('auspac/ported/model_object.json')); P = {p['name']: p['value'] for p in J['param']}
pp = lambda n: P[n]
txt = open('auspac/blocks/consumption.mod', encoding='utf-8').read()
def blockp(n):
    m = re.search(r'\b%s\s*=\s*([-+0-9.eE]+)\s*;' % n, txt); return float(m.group(1)) if m else None
S = ['b_yhat_nm','b_g_gap','b_s_gap','b_s_gap_lag','b_q_m_gap','b_yhat_nmk_gap','b_yhat_dw_gap','b_i_gap','b_i_gap_lag','b_pi_au_gap','b_u_gap','b_yhat_us','piQ_dev','pi_m_dev','dln_pcom','pibar_dev','yh_ratio_hat']
ix = {s: i for i, s in enumerate(S)}; n = len(S)
def pvw(rho, rho_pm, b_pm):
    A0 = np.eye(n); A1 = np.zeros((n, n)); w_nm = pp('w_qn_nm') + pp('w_qn_ag')
    def set1(r, cs, vs):
        for c, v in zip(cs, vs): A1[ix[r], ix[c]] = v
    set1('b_yhat_nm', ['b_yhat_nm','b_i_gap','b_pi_au_gap','b_yhat_us','b_g_gap'], [pp('lambda_q'), -pp('sigma_q'), pp('sigma_q'), pp('delta'), pp('phi_g_belief')])
    set1('b_g_gap', ['b_g_gap'], [pp('rho_g_belief')]); set1('b_s_gap', ['b_s_gap'], [pp('rho_s_belief')]); set1('b_s_gap_lag', ['b_s_gap'], [1])
    set1('b_q_m_gap', ['b_q_m_gap','dln_pcom','b_yhat_us'], [pp('rho_qm_belief'), pp('psi_qm'), pp('psi_qm_wd_belief')])
    set1('b_yhat_nmk_gap', ['b_yhat_nmk_gap','b_yhat_us','b_yhat_nm'], [pp('rho_nmk'), pp('beta_nmk_xed'), pp('beta_nmk_c')])
    set1('b_yhat_dw_gap', ['b_yhat_dw_gap'], [pp('rho_dw')])
    set1('b_i_gap', ['b_i_gap','b_i_gap_lag','b_pi_au_gap'], [pp('a1_i'), pp('a2_i'), pp('alpha_i_belief')])
    A0[ix['b_i_gap'], ix['b_u_gap']] = pp('beta_u_belief')*100
    set1('b_i_gap_lag', ['b_i_gap'], [1])
    set1('b_pi_au_gap', ['b_pi_au_gap','b_q_m_gap','b_yhat_nm','b_yhat_nmk_gap','b_yhat_dw_gap','piQ_dev','pi_m_dev','pibar_dev','dln_pcom'],
         [pp('lambda_pi_belief'), pp('kappa_pi_belief')*pp('w_qn_m'), pp('kappa_pi_belief')*w_nm, pp('kappa_pi_belief')*pp('w_qn_nmk'), pp('kappa_pi_belief')*pp('w_qn_dw'), pp('alpha_pc_belief'), pp('beta_pc_m_belief'), -(pp('alpha_pc_belief')+pp('beta_pc_m_belief')), pp('gamma_oil_belief')])
    set1('b_u_gap', ['b_u_gap'], [pp('rho_u_gap')])
    for c, w in zip(['b_q_m_gap','b_yhat_nm','b_yhat_nmk_gap'], ['w_okun_m','w_okun_nm','w_okun_nmk']): A0[ix['b_u_gap'], ix[c]] = -pp('okun_coeff')*pp(w)
    set1('b_yhat_us', ['b_yhat_us'], [pp('lambda_q_us_belief')]); set1('dln_pcom', ['dln_pcom'], [pp('rho_pcom')]); set1('pibar_dev', ['pibar_dev'], [pp('lambda_pibar')])
    set1('pi_m_dev', ['pi_m_dev','b_s_gap','b_s_gap_lag'], [rho_pm, b_pm, -b_pm])
    set1('yh_ratio_hat', ['yh_ratio_hat','b_q_m_gap','b_yhat_nm','b_yhat_nmk_gap','b_yhat_dw_gap','b_u_gap'], [rho, pp('a_yh_y')*pp('w_qn_m'), pp('a_yh_y')*w_nm, pp('a_yh_y')*pp('w_qn_nmk'), pp('a_yh_y')*pp('w_qn_dw'), pp('a_yh_u')])
    F = np.linalg.solve(A0, A1); E = np.zeros(n); E[ix['yh_ratio_hat']] = 1; b = pp('beta_c')
    return (1-b)*(np.linalg.solve((np.eye(n) - b*F).T, E))@F
LIT = dict(yh_ratio_hat=.153374953520, b_yhat_nm=.047939909352, b_u_gap=-.033395127595, b_yhat_dw_gap=.022209168407, b_q_m_gap=.007222000817, b_yhat_us=.006295684247, b_yhat_nmk_gap=.005754057174, b_g_gap=.004584151597, b_i_gap=-.001728858060, b_pi_au_gap=.000202790341, b_s_gap_lag=-.000246045400, b_s_gap=.000046643678, dln_pcom=.000001455582)
if __name__ == '__main__':
    rho = float(sys.argv[1]); print('rho_yh_aux ref', pp('rho_yh_aux'), 'beta_c', pp('beta_c'), 'a_yh_y', pp('a_yh_y'), 'a_yh_u', pp('a_yh_u'))
    # rho_pm, b_pm: solved from the two legs they control if not found
    rp, bp = 0.223, 54.9   # belief_core_vals.inc: bc_rho_pm, bc_b_pm_s_belief
    print('pm params', rp, bp)
    W0 = pvw(pp('rho_yh_aux'), rp, bp); C = max(abs(W0[ix[k]] - v) for k, v in LIT.items()); print('CONTROL max|leg - written| %.3e' % C)
    W = pvw(rho, rp, bp)
    for k in LIT: print('%-16s %+.12f  (record %+.12f)' % (k, W[ix[k]], LIT[k]))

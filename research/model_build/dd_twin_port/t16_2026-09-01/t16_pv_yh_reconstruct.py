#!/usr/bin/env python3
"""
T16 / STAGE 8a -- STEP 1, THE MEASUREMENT (report-only, no model edit).

QUESTION. Production's `pv_yh` (au_pac.mod:2753) is a 15-leg literal. The auspac does not
carry it; consumption.m instead collapses the same forecast into four LIVE target weights
(`au_c_tw_*_live`) using a HAND-BUILT 7-state companion `F` (consumption.m:265-277).

The driver frames the port as a fork: (a) copy production's literal, or (b) re-derive from
the auspac's own core. This script tests whether that fork is real, by reconstructing the PV
weight row from FIRST PRINCIPLES two ways:

  ROUTE P (THE CONTROL -- MUST PASS)  build F from PRODUCTION's own insulated belief VAR
      (au_pac.mod:2074-2109) + the companion-only laws (aux_consumption.mod var_piQ /
      var_pi_m / var_dln_pcom / var_pibar_au / var_yh), then form
          w' = (1-beta_c) e_yh' (I - beta_c F)^-1 F
      and compare LEG BY LEG against the 15 literal coefficients.
      >>> If this does not reproduce the literal, my reading of the construction is WRONG
      >>> and T16 STOPS. This control can visibly fail.

  ROUTE T  build the same object from the AUSPAC's belief core (belief_core_eqns.inc +
      belief_core_vals.inc, 15 states) plus the auspac's AU_YH_RATIO companion law
      (consumption.mod), in PRODUCTION units, and compare to the literal.

  ROUTE C  the auspac's CURRENT 7-state collapse (consumption.m:265-277), same formula,
      to price what is actually live today.

All claims [stated] from the compiled model object / the .mod sources cited per line.
"""
import json, re, sys
import numpy as np

np.set_printoptions(linewidth=200, suppress=False)

# ---------------------------------------------------------------- production parameters
PROD = {x['name']: x['value'] for x in json.load(open('dynare/aux/model_object.json'))['param']}
# satellite-only (aux_consumption.mod; NOT compiled -- parsed, with the line cited)
SAT = {'rho_piQ': 0.85, 'rho_pm': 0.2230, 'b_pm_s_belief': 54.9}   # aux_consumption.mod:101,139

def p(n):
    if n in PROD: return PROD[n]
    if n in SAT:  return SAT[n]
    raise KeyError(n)

BETA = p('beta_c')          # 0.95

# ---------------------------------------------------------------- production's literal
# au_pac.mod:2753, verbatim (name -> coefficient)
LITERAL = {
    'b_g_gap':        +0.004584151597,
    'b_s_gap':        +0.000046643678,
    'b_s_gap_lag':    -0.000246045400,
    'b_yhat_nm':      +0.047939909352,
    'b_q_m_gap':      +0.007222000817,
    'b_yhat_nmk_gap': +0.005754057174,
    'b_yhat_dw_gap':  +0.022209168407,
    'b_i_gap':        -0.001728858060,
    'b_pi_au_gap':    +0.000202790341,
    'b_u_gap':        -0.033395127595,
    'b_yhat_us':      +0.006295684247,
    'piQ_dev':        -0.000000200157,
    'pi_m_dev':       +0.000004717580,
    'dln_pcom':       +0.000001455582,
    'yh_ratio_hat':   +0.153374953520,
}

# ---------------------------------------------------------------- the companion, route P
# state order; `_dev` = deviation from pi_ss_au (the literal is written in deviation form,
# which is why the constants drop out and the map is linear)
S = ['b_yhat_nm','b_g_gap','b_s_gap','b_s_gap_lag','b_q_m_gap','b_yhat_nmk_gap',
     'b_yhat_dw_gap','b_i_gap','b_i_gap_lag','b_pi_au_gap','b_u_gap','b_yhat_us',
     'piQ_dev','pi_m_dev','dln_pcom','pibar_dev','yh_ratio_hat']
IX = {n:i for i,n in enumerate(S)}
n  = len(S)

def build_F(yh_uses_ag: bool):
    """A0 x_t = A1 x_{t-1}  ->  F = A0^-1 A1.
    yh_uses_ag: whether var_yh's non-mining weight folds agriculture in (w_qn_nm+w_qn_ag,
    the SATELLITE's own w_qn_nm = 0.6043) or not (the compiled w_qn_nm = 0.5830). The two
    conventions BOTH exist in production and this is exactly the ambiguity the control
    resolves -- it is not a free parameter, one of the two reproduces the literal."""
    A0 = np.eye(n); A1 = np.zeros((n,n))
    def a1(r,c,v): A1[IX[r],IX[c]] += v
    def a0(r,c,v): A0[IX[r],IX[c]] += v     # note: A0 holds -(contemporaneous coefficient)

    w_nm_pi = p('w_qn_nm') + p('w_qn_ag')   # au_pac.mod:2103 writes (w_qn_nm + w_qn_ag)
    w_nm_yh = (p('w_qn_nm') + p('w_qn_ag')) if yh_uses_ag else p('w_qn_nm')

    # b_yhat_nm  (au_pac.mod:2075)
    a1('b_yhat_nm','b_yhat_nm',   p('lambda_q'))
    a1('b_yhat_nm','b_i_gap',    -p('sigma_q'))
    a1('b_yhat_nm','b_pi_au_gap', p('sigma_q'))
    a1('b_yhat_nm','b_yhat_us',   p('delta'))
    a1('b_yhat_nm','b_g_gap',     p('phi_g_belief'))
    # b_g_gap (:2078) / b_s_gap (:2081) / b_s_gap_lag (:2084)
    a1('b_g_gap','b_g_gap',       p('rho_g_belief'))
    a1('b_s_gap','b_s_gap',       p('rho_s_belief'))
    a1('b_s_gap_lag','b_s_gap',   1.0)
    # b_q_m_gap (:2087)
    a1('b_q_m_gap','b_q_m_gap',   p('rho_qm_belief'))
    a1('b_q_m_gap','dln_pcom',    p('psi_qm'))
    a1('b_q_m_gap','b_yhat_us',   p('psi_qm_wd_belief'))
    # b_yhat_nmk_gap (:2090)
    a1('b_yhat_nmk_gap','b_yhat_nmk_gap', p('rho_nmk'))
    a1('b_yhat_nmk_gap','b_yhat_us',      p('beta_nmk_xed'))
    a1('b_yhat_nmk_gap','b_yhat_nm',      p('beta_nmk_c'))
    # b_yhat_dw_gap (:2093)
    a1('b_yhat_dw_gap','b_yhat_dw_gap',   p('rho_dw'))
    # b_i_gap (:2097) -- CONTEMPORANEOUS b_u_gap, and the *100 is production's own
    a1('b_i_gap','b_i_gap',       p('a1_i'))
    a1('b_i_gap','b_i_gap_lag',   p('a2_i'))
    a1('b_i_gap','b_pi_au_gap',   p('alpha_i_belief'))
    a0('b_i_gap','b_u_gap',       p('beta_u_belief')*100.0)   # moved to LHS => +
    # b_i_gap_lag (:2100)
    a1('b_i_gap_lag','b_i_gap',   1.0)
    # b_pi_au_gap (:2103)
    a1('b_pi_au_gap','b_pi_au_gap',    p('lambda_pi_belief'))
    a1('b_pi_au_gap','b_q_m_gap',      p('kappa_pi_belief')*p('w_qn_m'))
    a1('b_pi_au_gap','b_yhat_nm',      p('kappa_pi_belief')*w_nm_pi)
    a1('b_pi_au_gap','b_yhat_nmk_gap', p('kappa_pi_belief')*p('w_qn_nmk'))
    a1('b_pi_au_gap','b_yhat_dw_gap',  p('kappa_pi_belief')*p('w_qn_dw'))
    a1('b_pi_au_gap','piQ_dev',        p('alpha_pc_belief'))
    a1('b_pi_au_gap','pi_m_dev',       p('beta_pc_m_belief'))
    a1('b_pi_au_gap','pibar_dev',     -(p('alpha_pc_belief')+p('beta_pc_m_belief')))
    a1('b_pi_au_gap','dln_pcom',       p('gamma_oil_belief'))
    # b_u_gap (:2106) -- CONTEMPORANEOUS gap combination
    a1('b_u_gap','b_u_gap',       p('rho_u_gap'))
    a0('b_u_gap','b_q_m_gap',      -p('okun_coeff')*p('w_okun_m'))
    a0('b_u_gap','b_yhat_nm',      -p('okun_coeff')*p('w_okun_nm'))
    a0('b_u_gap','b_yhat_nmk_gap', -p('okun_coeff')*p('w_okun_nmk'))
    # b_yhat_us (:2109)
    a1('b_yhat_us','b_yhat_us',   p('lambda_q_us_belief'))
    # companion-only laws (aux_consumption.mod), in deviation form
    a1('piQ_dev','piQ_dev',       p('rho_piQ'))                       # :101 var_piQ
    a1('pi_m_dev','pi_m_dev',     p('rho_pm'))                        # :216 var_pi_m
    a1('pi_m_dev','b_s_gap',      p('b_pm_s_belief'))
    a1('pi_m_dev','b_s_gap_lag', -p('b_pm_s_belief'))
    a1('dln_pcom','dln_pcom',     p('rho_pcom'))                      # var_dln_pcom
    a1('pibar_dev','pibar_dev',   p('lambda_pibar'))                  # var_pibar_au
    # yh_ratio_hat -- var_yh (aux_consumption.mod:230)
    a1('yh_ratio_hat','yh_ratio_hat',   p('rho_yh_aux'))
    a1('yh_ratio_hat','b_q_m_gap',      p('a_yh_y')*p('w_qn_m'))
    a1('yh_ratio_hat','b_yhat_nm',      p('a_yh_y')*w_nm_yh)
    a1('yh_ratio_hat','b_yhat_nmk_gap', p('a_yh_y')*p('w_qn_nmk'))
    a1('yh_ratio_hat','b_yhat_dw_gap',  p('a_yh_y')*p('w_qn_dw'))
    a1('yh_ratio_hat','b_u_gap',        p('a_yh_u'))
    return np.linalg.solve(A0, A1)

def pv_row(F, beta=BETA):
    """w' = (1-beta) e_yh' (I - beta F)^-1 F   -- states dated t-1, which is the timing
    production's literal uses (pv_yh reads every leg at (-1))."""
    e = np.zeros(n); e[IX['yh_ratio_hat']] = 1.0
    return (1-beta) * (e @ np.linalg.inv(np.eye(n) - beta*F)) @ F

# ---------------------------------------------------------------- report
out = []
def say(s=''):
    out.append(s); print(s)

say('='*100)
say('T16 STEP 1 -- RECONSTRUCTING production\'s pv_yh LITERAL FROM THE BELIEF COMPANION')
say('='*100)
say(f'beta_c = {BETA}   states = {n}   [stated] au_pac.mod:2074-2109 + aux_consumption.mod')
say()

# --- the analytic pre-check on the dominant leg (no matrix needed)
rho = p('rho_yh_aux')
analytic = (1-BETA)*rho/(1-BETA*rho)
say(f'ANALYTIC PRE-CHECK  (1-beta)*rho_yh/(1-beta*rho_yh) = {analytic:.12f}')
say(f'                    literal yh_ratio_hat coefficient = {LITERAL["yh_ratio_hat"]:.12f}')
say(f'                    |diff| = {abs(analytic-LITERAL["yh_ratio_hat"]):.3e}   '
    f'{"MATCH" if abs(analytic-LITERAL["yh_ratio_hat"])<1e-11 else "*** MISMATCH ***"}')
say('  (yh_ratio_hat has no feedback INTO the companion, so its own PV weight is closed-form.)')
say()

best = None
for yh_ag in (True, False):
    F = build_F(yh_ag)
    w = pv_row(F)
    tag = 'w_qn_nm+w_qn_ag (satellite 0.6043)' if yh_ag else 'w_qn_nm alone (compiled 0.5830)'
    maxrel = 0.0; maxabs = 0.0
    for k, v in LITERAL.items():
        d = w[IX[k]] - v
        maxabs = max(maxabs, abs(d))
        if abs(v) > 1e-12: maxrel = max(maxrel, abs(d)/abs(v))
    say(f'ROUTE P variant [var_yh non-mining weight = {tag}]')
    say(f'    max |abs diff| over the 15 legs = {maxabs:.3e}   max |rel diff| = {maxrel:.3e}')
    if best is None or maxabs < best[0]: best = (maxabs, yh_ag, w, tag)
say()

maxabs, yh_ag, wP, tag = best
say('-'*100)
say(f'ROUTE P -- THE CONTROL, best variant: var_yh non-mining weight = {tag}')
say('-'*100)
say(f'{"leg":18s} {"literal (au_pac.mod:2753)":>26s} {"reconstructed":>22s} {"abs diff":>13s} {"rel":>10s}')
tot = sum(abs(v) for v in LITERAL.values())
for k in LITERAL:
    v = LITERAL[k]; r = wP[IX[k]]; d = r - v
    rel = (abs(d)/abs(v)) if abs(v) > 1e-14 else float('nan')
    say(f'{k:18s} {v:26.12f} {r:22.12f} {d:13.2e} {rel:10.2e}')
# any leg the literal does NOT carry
say()
say('legs present in the companion but ABSENT from the literal (should be ~0):')
for k in S:
    if k not in LITERAL:
        say(f'  {k:18s} reconstructed = {wP[IX[k]]:.12e}')
say()
CTRL_TOL = 1e-9
say(f'CONTROL P1  max|abs diff| = {maxabs:.3e}  vs tolerance {CTRL_TOL:.0e}  '
    f'==> {"PASS" if maxabs < CTRL_TOL else "*** FAIL -- T16 STOPS ***"}')
say(f'sum |literal coefficients| = {tot:.12f}')

open('research/model_build/dd_twin_port/t16_2026-09-01/T16_STEP1_route_P.txt','w').write('\n'.join(out)+'\n')
sys.exit(0 if maxabs < CTRL_TOL else 1)

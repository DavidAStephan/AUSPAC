#!/usr/bin/env python3
"""make_belief_core_tables.py -- the paper's belief VAR (section 3), FR-BDF section 3.1 style: the shared core as a displayed system, its
VAR (companion) matrix, its estimates table, and its own impulse responses (programme RW, generators G1-G3; register §1.-1244).

Sources (both generated or measured, never typed):
  auspac/blocks/belief_core_vals.inc   the core's values as the blocks carry them (the reference's, with batch BV's set A overlaid; R502)
  auspac/blocks/belief_core_eqns.inc   the core's laws. EVERY LAW IS ASSERTED TEXTUALLY below (whitespace-normalised): a change to the
                                       core's form stops this generator instead of drawing the old form.
  <bv_est_A.json>                      batch BV's estimates (row BV1, bv_est.m): native estimate (t0 x se), s.e., sample, status, for every
                                       coefficient the programme could estimate; its sha1 must equal belief_core_est.json's source_sha1.
Writes documentation/rdp/tables/gen_belief_core_{system,matrix,estimates}.tex, figures/dd_belief_irf_{rate,world}.pdf and
figures/belief_core_manifest.txt.
  python3 documentation/rdp/tools/make_belief_core_tables.py [--check]
"""
import hashlib, json, os, re, sys

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
VALS = os.path.join(REPO, 'auspac', 'blocks', 'belief_core_vals.inc')
EQNS = os.path.join(REPO, 'auspac', 'blocks', 'belief_core_eqns.inc')
ESTJ = os.path.join(REPO, 'auspac', 'blocks', 'belief_core_est.json')
BV = os.path.join(REPO, 'research', 'model_build', 'programmes', 'open_economy_beliefs_2026-12-03', 'evidence', 'bv_est_A.json')
TAB = os.path.join(REPO, 'documentation', 'rdp', 'tables')
FIG = os.path.join(REPO, 'documentation', 'rdp', 'figures')
MAN = os.path.join(FIG, 'belief_core_manifest.txt')
H = 100

# ---- the laws, as belief_core_eqns.inc states them (normalised). If one differs the generator stops.
LAWS = {
 'AU_YHAT_NM': "AU_YHAT_NM = bc_lambda_q*AU_YHAT_NM(-1) - bc_sigma_q*(AU_I_GAP(-1) - AU_PI_GAP(-1)) + bc_delta*(AU_YHAT_US(-1)/100) + bc_phi_g_belief*AU_G_GAP(-1) + res_bc_yhat_nm;",
 'AU_I_GAP': "AU_I_GAP = bc_a1_i*AU_I_GAP(-1) + bc_a2_i*AU_I_GAP_LAG(-1) + bc_alpha_i_belief*AU_PI_GAP(-1) - bc_beta_u_belief*AU_U_GAP + res_bc_i_gap;",
 'AU_I_GAP_LAG': "AU_I_GAP_LAG = AU_I_GAP(-1) + res_bc_i_gap_lag;",
 'AU_PI_GAP': "AU_PI_GAP = bc_lambda_pi_belief*AU_PI_GAP(-1) + bc_kappa_pi_belief*( bc_w_qn_m*AU_QM_GAP(-1) + (bc_w_qn_nm + bc_w_qn_ag)*AU_YHAT_NM(-1) + bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1) + bc_w_qn_dw*AU_YHAT_DW_GAP(-1) ) + bc_gamma_oil_belief*(100*AU_DPCOM(-1)) + bc_beta_pc_m_belief*(AU_PI_M(-1) - AU_PIBAR(-1)) + res_bc_pi_gap;",
 'AU_U_GAP': "AU_U_GAP = bc_rho_u_gap*AU_U_GAP(-1) + bc_okun_map*( bc_w_okun_m*AU_QM_GAP + bc_w_okun_nm*AU_YHAT_NM + bc_w_okun_nmk*AU_YHAT_NMK_GAP ) + res_bc_u_gap;",
 'AU_QM_GAP': "AU_QM_GAP = bc_rho_qm_belief*AU_QM_GAP(-1) + bc_psi_qm*(100*AU_DPCOM(-1)) + bc_psi_qm_wd_belief*(AU_YHAT_US(-1)/100) + res_bc_qm_gap;",
 'AU_YHAT_NMK_GAP': "AU_YHAT_NMK_GAP = bc_rho_nmk*AU_YHAT_NMK_GAP(-1) + bc_beta_nmk_xed*(AU_YHAT_US(-1)/100) + bc_beta_nmk_c*AU_YHAT_NM(-1) + res_bc_yhat_nmk_gap;",
 'AU_YHAT_DW_GAP': "AU_YHAT_DW_GAP = bc_rho_dw*AU_YHAT_DW_GAP(-1) + res_bc_yhat_dw_gap;",
 'AU_S_GAP': "AU_S_GAP = bc_rho_s_belief*AU_S_GAP(-1) + res_bc_s_gap;",
 'AU_S_GAP_LAG': "AU_S_GAP_LAG = AU_S_GAP(-1) + res_bc_s_gap_lag;",
 'AU_G_GAP': "AU_G_GAP = bc_rho_g_belief*AU_G_GAP(-1) + res_bc_g_gap;",
 'AU_YHAT_US': "AU_YHAT_US = bc_lambda_q_us_belief*AU_YHAT_US(-1) + res_bc_yhat_us;",
 'AU_DPCOM': "AU_DPCOM = bc_rho_pcom*AU_DPCOM(-1) + res_bc_dpcom;",
 'AU_PIBAR': "AU_PIBAR = bc_lambda_pibar*AU_PIBAR(-1) + (1-bc_lambda_pibar)*bc_pi_ss_au + res_bc_pibar;",
 'AU_PI_M': "AU_PI_M = bc_rho_pm*AU_PI_M(-1) + (1-bc_rho_pm)*bc_pi_ss_au + bc_b_pm_s_belief*((AU_S_GAP(-1) - AU_S_GAP_LAG(-1))/100) + res_bc_pi_m;",
}
STATES = list(LAWS)   # the companion's order
# symbol and unit class of each state (unit classes: CLAUDE.md conventions and each law's own bridges)
SYM = {'AU_YHAT_NM': r'b^{\secnm}', 'AU_I_GAP': r'b^{i}', 'AU_I_GAP_LAG': r'b^{i}_{-1}', 'AU_PI_GAP': r'b^{\pi}', 'AU_U_GAP': r'b^{u}',
       'AU_QM_GAP': r'b^{\secm}', 'AU_YHAT_NMK_GAP': r'b^{\secnmk}', 'AU_YHAT_DW_GAP': r'b^{\secdw}', 'AU_S_GAP': r'b^{s}',
       'AU_S_GAP_LAG': r'b^{s}_{-1}', 'AU_G_GAP': r'b^{g}', 'AU_YHAT_US': r'b^{us}', 'AU_DPCOM': r'\Delta p^{com}',
       'AU_PIBAR': r'\trend{\pi}', 'AU_PI_M': r'\pi^{m}'}
UNIT = {'AU_YHAT_NM': 'fraction', 'AU_I_GAP': '%/q', 'AU_I_GAP_LAG': '%/q', 'AU_PI_GAP': '%/q', 'AU_U_GAP': 'pp', 'AU_QM_GAP': 'fraction',
        'AU_YHAT_NMK_GAP': 'fraction', 'AU_YHAT_DW_GAP': 'fraction', 'AU_S_GAP': '%', 'AU_S_GAP_LAG': '%', 'AU_G_GAP': 'fraction',
        'AU_YHAT_US': '%', 'AU_DPCOM': 'fraction', 'AU_PIBAR': '%/q', 'AU_PI_M': '%/q'}
# symbols of the coefficients, for the estimates table. The superscript b marks a coefficient of the belief VAR: several of these
# letters are used again, for different coefficients, in the model's own equations (referee finding, 2026-12-07).
CSYM = {'bc_lambda_q': r'\lambda^{b}_q', 'bc_sigma_q': r'\sigma^{b}_q', 'bc_delta': r'\delta^{b}', 'bc_rho_qm_belief': r'\rho^{b}_{\secm}',
        'bc_psi_qm_wd_belief': r'\psi^{b}_{\secm}', 'bc_lambda_pi_belief': r'\lambda^{b}_\pi', 'bc_kappa_pi_belief': r'\kappa^{b}_\pi',
        'bc_beta_pc_m_belief': r'\beta^{b}_{m}', 'bc_gamma_oil_belief': r'\gamma^{b}_{com}', 'bc_rho_u_gap': r'\rho^{b}_u', 'bc_okun_coeff': r'\omega^{b}',
        'bc_alpha_i_belief': r'\alpha^{b}_i', 'bc_beta_u_belief': r'\beta^{b}_u', 'bc_lambda_q_us_belief': r'\lambda^{b}_{us}', 'bc_rho_s_belief': r'\rho^{b}_s',
        'bc_rho_dw': r'\rho^{b}_{\secdw}', 'bc_rho_nmk': r'\rho^{b}_{\secnmk}', 'bc_beta_nmk_xed': r'\beta^{b}_{\secnmk,us}', 'bc_beta_nmk_c': r'\beta^{b}_{\secnmk,\secnm}',
        'bc_rho_pcom': r'\rho^{b}_{com}', 'bc_rho_pm': r'\rho^{b}_{\pi m}', 'bc_b_pm_s_belief': r'\beta^{b}_{\pi m,s}'}
# the term each coefficient multiplies in the displayed system (system_tex), with the sign it carries there: the system prints numbers
# and the estimates table symbols, so this column is the map between them. Each entry is checked against the law's text in read_inputs.
CTERM = {'bc_lambda_q': r'b^{\secnm}_{t-1}', 'bc_sigma_q': r'-(b^{i}-b^{\pi})_{t-1}', 'bc_delta': r'b^{us}_{t-1}/100', 'bc_rho_qm_belief': r'b^{\secm}_{t-1}',
         'bc_psi_qm_wd_belief': r'b^{us}_{t-1}/100', 'bc_lambda_pi_belief': r'b^{\pi}_{t-1}', 'bc_kappa_pi_belief': r'\text{weighted gaps}_{t-1}',
         'bc_beta_pc_m_belief': r'(\pi^{m}-\trend{\pi})_{t-1}', 'bc_gamma_oil_belief': r'100\,\Delta p^{com}_{t-1}', 'bc_rho_u_gap': r'b^{u}_{t-1}',
         'bc_okun_coeff': r'100\times\text{weighted gaps}_{t}', 'bc_alpha_i_belief': r'b^{\pi}_{t-1}', 'bc_beta_u_belief': r'-b^{u}_{t}',
         'bc_lambda_q_us_belief': r'b^{us}_{t-1}', 'bc_rho_s_belief': r'b^{s}_{t-1}', 'bc_rho_dw': r'b^{\secdw}_{t-1}', 'bc_rho_nmk': r'b^{\secnmk}_{t-1}',
         'bc_beta_nmk_xed': r'b^{us}_{t-1}/100', 'bc_beta_nmk_c': r'b^{\secnm}_{t-1}', 'bc_rho_pcom': r'\Delta p^{com}_{t-1}', 'bc_rho_pm': r'\pi^{m}_{t-1}',
         'bc_b_pm_s_belief': r'(b^{s}_{t-1}-b^{s}_{t-2})/100'}
# the coefficients that enter their law with a minus sign (asserted against the law's text below)
CNEG = ('bc_sigma_q', 'bc_beta_u_belief')
ROWNAME = {'IS': 'non-mining market gap', 'QM': 'mining gap', 'PI': 'inflation gap', 'U': 'unemployment gap', 'I': 'cash-rate gap',
           'US': 'US output gap', 'S': 'exchange-rate gap', 'DW': 'dwellings gap', 'NMK': 'non-market gap', 'DPCOM': 'commodity-price growth',
           'PIM': 'imported inflation'}


def norm(t):
    t = re.sub(r'//.*', '', t)
    return re.sub(r'\s+', ' ', t).replace('( ', '( ').strip()


def read_inputs():
    V = {}
    for ln in open(VALS, encoding='utf-8'):
        m = re.match(r'\s*(bc_\w+)\s*=\s*([-+0-9.eE]+)\s*;', ln)
        if m:
            V[m.group(1)] = float(m.group(2))
    txt = open(EQNS, encoding='utf-8').read()
    for st, law in LAWS.items():
        m = re.search(r"\[name='%s'\]\s*(.*?;)" % st, txt, re.S)
        assert m, 'make_belief_core_tables: no law for %s in belief_core_eqns.inc' % st
        assert norm(m.group(1)) == norm(law), 'make_belief_core_tables: the law of %s changed in belief_core_eqns.inc:\n  now  %s\n  here %s' % (st, norm(m.group(1)), norm(law))
    for nm in CSYM:   # the sign each tabulated coefficient carries in its law: minus for CNEG, plus for every other
        if nm == 'bc_okun_coeff':
            continue   # enters through bc_okun_map = 100 x okun_coeff x the weight sum (asserted below)
        hits = [m.group(1) for law in LAWS.values() for m in re.finditer(r'([-+=])\s*%s\*' % nm, law)]
        assert hits and all((h == '-') == (nm in CNEG) for h in hits), 'make_belief_core_tables: the sign of %s in its law is not the one the estimates table states' % nm
    n_laws = len(re.findall(r"\[name='", txt))
    assert n_laws == len(LAWS), 'make_belief_core_tables: belief_core_eqns.inc has %d laws, this generator knows %d' % (n_laws, len(LAWS))
    bv_bytes = open(BV, 'rb').read()
    est = json.load(open(ESTJ, encoding='utf-8'))
    assert hashlib.sha1(bv_bytes).hexdigest() == est['source_sha1'], 'make_belief_core_tables: bv_est_A.json is not the file belief_core_est.json was built from'
    bv = json.loads(bv_bytes)
    for c in bv['coefficients']:
        assert c['name'] in V, c['name']
        assert abs(V[c['name']] - c['value']) < 1e-9, 'make_belief_core_tables: %s is %r in the blocks but %r in bv_est_A.json' % (c['name'], V[c['name']], c['value'])
    okun_w = V['bc_w_okun_m'] + V['bc_w_okun_nm'] + V['bc_w_okun_nmk']
    assert abs(V['bc_okun_map'] - 100 * V['bc_okun_coeff'] * okun_w) < 1e-3 * abs(V['bc_okun_map']), 'okun_map is not 100 x okun_coeff x the weight sum'
    return V, bv, hashlib.sha256(open(VALS, 'rb').read() + open(EQNS, 'rb').read() + bv_bytes).hexdigest()


def f(x, d=4):
    s = ('%.' + str(d) + 'f') % x
    return s.rstrip('0').rstrip('.') if '.' in s else s


def system_tex(V):
    L = []
    A = L.append
    A(r'%% GENERATED by documentation/rdp/tools/make_belief_core_tables.py from auspac/blocks/belief_core_vals.inc and belief_core_eqns.inc -- DO NOT EDIT BY HAND.')
    A(r'\begin{align}')
    A(r'  b^{\secnm}_t &= %s\,b^{\secnm}_{t-1} - %s\,\bigl(b^{i}_{t-1}-b^{\pi}_{t-1}\bigr) + %s\,\tfrac{b^{us}_{t-1}}{100} + %s\,b^{g}_{t-1} + \varepsilon^{\secnm}_t, \label{eq:rw_core_is}\\'
      % (f(V['bc_lambda_q']), f(V['bc_sigma_q']), f(V['bc_delta']), f(V['bc_phi_g_belief'])))
    a2 = '' if V['bc_a2_i'] == 0 else r' + %s\,b^{i}_{t-2}' % f(V['bc_a2_i'])
    A(r'  b^{i}_t &= %s\,b^{i}_{t-1}%s + %s\,b^{\pi}_{t-1} - %s\,b^{u}_t + \varepsilon^{i}_t, \label{eq:rw_core_rate}\\'
      % (f(V['bc_a1_i']), a2, f(V['bc_alpha_i_belief']), f(V['bc_beta_u_belief'])))
    A(r'  b^{\pi}_t &= %s\,b^{\pi}_{t-1} + %s\bigl(%s\,b^{\secm} + %s\,b^{\secnm} + %s\,b^{\secnmk} + %s\,b^{\secdw}\bigr)_{t-1} \notag\\'
      % (f(V['bc_lambda_pi_belief']), f(V['bc_kappa_pi_belief']), f(V['bc_w_qn_m']), f(V['bc_w_qn_nm'] + V['bc_w_qn_ag']), f(V['bc_w_qn_nmk']), f(V['bc_w_qn_dw'])))
    A(r'  &\quad + %s\,\bigl(100\,\Delta p^{com}_{t-1}\bigr) + %s\,\bigl(\pi^{m}_{t-1}-\trend{\pi}_{t-1}\bigr) + \varepsilon^{\pi}_t, \label{eq:rw_core_pc}\\'
      % (f(V['bc_gamma_oil_belief']), f(V['bc_beta_pc_m_belief'])))
    A(r'  b^{u}_t &= %s\,b^{u}_{t-1} + 100\times(%s)\bigl(%s\,b^{\secm}_t + %s\,b^{\secnm}_t + %s\,b^{\secnmk}_t\bigr) + \varepsilon^{u}_t, \label{eq:rw_core_okun}\\'
      % (f(V['bc_rho_u_gap']), f(V['bc_okun_coeff']), f(V['bc_w_okun_m'], 6), f(V['bc_w_okun_nm'], 6), f(V['bc_w_okun_nmk'], 6)))
    psi = '' if V['bc_psi_qm'] == 0 else r' + %s\,\bigl(100\,\Delta p^{com}_{t-1}\bigr)' % f(V['bc_psi_qm'])
    A(r'  b^{\secm}_t &= %s\,b^{\secm}_{t-1}%s + %s\,\tfrac{b^{us}_{t-1}}{100} + \varepsilon^{\secm}_t, \label{eq:rw_core_m}\\'
      % (f(V['bc_rho_qm_belief']), psi, f(V['bc_psi_qm_wd_belief'])))
    A(r'  b^{\secnmk}_t &= %s\,b^{\secnmk}_{t-1} + %s\,\tfrac{b^{us}_{t-1}}{100} + %s\,b^{\secnm}_{t-1} + \varepsilon^{\secnmk}_t, \label{eq:rw_core_nmk}\\'
      % (f(V['bc_rho_nmk']), f(V['bc_beta_nmk_xed']), f(V['bc_beta_nmk_c'])))
    A(r'  \pi^{m}_t &= %s\,\pi^{m}_{t-1} + (1-%s)\,\pi^{ss} + %s\,\frac{b^{s}_{t-1}-b^{s}_{t-2}}{100} + \varepsilon^{m}_t, \label{eq:rw_core_pim}\\'
      % (f(V['bc_rho_pm']), f(V['bc_rho_pm']), f(V['bc_b_pm_s_belief'])))
    A(r'  \trend{\pi}_t &= %s\,\trend{\pi}_{t-1} + (1-%s)\,\pi^{ss} + \varepsilon^{\trend{\pi}}_t, \label{eq:rw_core_pibar}'
      % (f(V['bc_lambda_pibar']), f(V['bc_lambda_pibar'])))
    A(r'\end{align}')
    A(r'and the remaining states follow first-order autoregressions,')
    A(r'\begin{equation}\label{eq:rw_core_ar}')
    A(r'\begin{aligned}')
    A(r'  b^{\secdw}_t &= %s\,b^{\secdw}_{t-1} + \varepsilon^{\secdw}_t, & b^{s}_t &= %s\,b^{s}_{t-1} + \varepsilon^{s}_t, & b^{g}_t &= %s\,b^{g}_{t-1} + \varepsilon^{g}_t,\\'
      % (f(V['bc_rho_dw']), f(V['bc_rho_s_belief']), f(V['bc_rho_g_belief'])))
    A(r'  b^{us}_t &= %s\,b^{us}_{t-1} + \varepsilon^{us}_t, & \Delta p^{com}_t &= %s\,\Delta p^{com}_{t-1} + \varepsilon^{com}_t ,'
      % (f(V['bc_lambda_q_us_belief']), f(V['bc_rho_pcom'])))
    A(r'\end{aligned}')
    A(r'\end{equation}')
    A(r'with $\pi^{ss} = %s$ per cent a quarter.' % f(V['bc_pi_ss_au']))
    return '\n'.join(L) + '\n'


def matrices(V):
    import numpy as np
    n = len(STATES); ix = {s: k for k, s in enumerate(STATES)}
    A0 = np.eye(n); A1 = np.zeros((n, n))
    def lag(eq, st, c): A1[ix[eq], ix[st]] += c
    def cur(eq, st, c): A0[ix[eq], ix[st]] -= c      # moved to the left-hand side
    e = 'AU_YHAT_NM'; lag(e, e, V['bc_lambda_q']); lag(e, 'AU_I_GAP', -V['bc_sigma_q']); lag(e, 'AU_PI_GAP', V['bc_sigma_q'])
    lag(e, 'AU_YHAT_US', V['bc_delta'] / 100); lag(e, 'AU_G_GAP', V['bc_phi_g_belief'])
    e = 'AU_I_GAP'; lag(e, e, V['bc_a1_i']); lag(e, 'AU_I_GAP_LAG', V['bc_a2_i']); lag(e, 'AU_PI_GAP', V['bc_alpha_i_belief']); cur(e, 'AU_U_GAP', -V['bc_beta_u_belief'])
    lag('AU_I_GAP_LAG', 'AU_I_GAP', 1.0)
    e = 'AU_PI_GAP'; k = V['bc_kappa_pi_belief']; lag(e, e, V['bc_lambda_pi_belief']); lag(e, 'AU_QM_GAP', k * V['bc_w_qn_m'])
    lag(e, 'AU_YHAT_NM', k * (V['bc_w_qn_nm'] + V['bc_w_qn_ag'])); lag(e, 'AU_YHAT_NMK_GAP', k * V['bc_w_qn_nmk']); lag(e, 'AU_YHAT_DW_GAP', k * V['bc_w_qn_dw'])
    lag(e, 'AU_DPCOM', 100 * V['bc_gamma_oil_belief']); lag(e, 'AU_PI_M', V['bc_beta_pc_m_belief']); lag(e, 'AU_PIBAR', -V['bc_beta_pc_m_belief'])
    e = 'AU_U_GAP'; om = V['bc_okun_map']; lag(e, e, V['bc_rho_u_gap']); cur(e, 'AU_QM_GAP', om * V['bc_w_okun_m']); cur(e, 'AU_YHAT_NM', om * V['bc_w_okun_nm']); cur(e, 'AU_YHAT_NMK_GAP', om * V['bc_w_okun_nmk'])
    e = 'AU_QM_GAP'; lag(e, e, V['bc_rho_qm_belief']); lag(e, 'AU_DPCOM', 100 * V['bc_psi_qm']); lag(e, 'AU_YHAT_US', V['bc_psi_qm_wd_belief'] / 100)
    e = 'AU_YHAT_NMK_GAP'; lag(e, e, V['bc_rho_nmk']); lag(e, 'AU_YHAT_US', V['bc_beta_nmk_xed'] / 100); lag(e, 'AU_YHAT_NM', V['bc_beta_nmk_c'])
    lag('AU_YHAT_DW_GAP', 'AU_YHAT_DW_GAP', V['bc_rho_dw']); lag('AU_S_GAP', 'AU_S_GAP', V['bc_rho_s_belief']); lag('AU_S_GAP_LAG', 'AU_S_GAP', 1.0)
    lag('AU_G_GAP', 'AU_G_GAP', V['bc_rho_g_belief']); lag('AU_YHAT_US', 'AU_YHAT_US', V['bc_lambda_q_us_belief']); lag('AU_DPCOM', 'AU_DPCOM', V['bc_rho_pcom'])
    lag('AU_PIBAR', 'AU_PIBAR', V['bc_lambda_pibar'])
    e = 'AU_PI_M'; lag(e, e, V['bc_rho_pm']); lag(e, 'AU_S_GAP', V['bc_b_pm_s_belief'] / 100); lag(e, 'AU_S_GAP_LAG', -V['bc_b_pm_s_belief'] / 100)
    A0i = np.linalg.inv(A0)
    with np.errstate(all='ignore'):   # numpy 2.0 + Accelerate raises spurious matmul warnings on macOS; finiteness is asserted instead
        Phi = A0i @ A1
    assert np.isfinite(Phi).all() and np.isfinite(A0i).all(), 'make_belief_core_tables: non-finite VAR matrix'
    return A0, A1, Phi, A0i


def matrix_tex(Phi):
    import numpy as np
    L = [r'%% GENERATED by documentation/rdp/tools/make_belief_core_tables.py -- DO NOT EDIT BY HAND.',
         r'\begin{table}[htbp]\centering\scriptsize\setlength{\tabcolsep}{2.2pt}',
         r'\caption{The Belief VAR in Companion Form: $z_t = \Phi\, z_{t-1} + A_0^{-1}\varepsilon_t$}\label{tab:rw_core_phi}',
         r'\begin{tabular}{l' + 'r' * len(STATES) + '}', r'\toprule',
         ' & ' + ' & '.join('$%s$' % SYM[s].replace('_{-1}', '_{t-2}') if '_{-1}' in SYM[s] else '$%s_{t-1}$' % SYM[s] for s in STATES) + r' \\', r'\midrule']
    for i, s in enumerate(STATES):
        cells = []
        for j in range(len(STATES)):
            x = Phi[i, j]
            cells.append('' if abs(x) < 5e-5 else ('%.3f' % x if abs(x) >= 0.001 else '%.1e' % x))
        lab = SYM[s].replace('_{-1}', '_{t-1}') if '_{-1}' in SYM[s] else SYM[s] + '_t'   # a lag state's row is the state dated t-1
        L.append('$%s$ & ' % lab + ' & '.join(cells) + r' \\')
    L += [r'\bottomrule', r'\end{tabular}',
          r'\par\smallskip\parbox{0.95\textwidth}{\footnotesize\emph{Notes:} Entries are $\Phi = A_0^{-1}A_1$ in each state\textquotesingle s own units '
          r'(fraction for the output gaps and commodity-price growth, per cent for the exchange-rate and US output gaps, percentage points for '
          r'unemployment, per cent a quarter for rates and inflation), so the entries include the unit conversions of the equations as displayed in the text. '
          r'Blank cells are zero. Constants are omitted. $A_0$ carries the two contemporaneous links: the cash rate reads the current unemployment gap, '
          r'and the unemployment gap reads the current output gaps.}', r'\end{table}']
    return '\n'.join(L) + '\n'


def estimates_tex(bv):
    L = [r'%% GENERATED by documentation/rdp/tools/make_belief_core_tables.py from bv_est_A.json (batch BV, set A) -- DO NOT EDIT BY HAND.',
         r'\begin{table}[htbp]\centering\footnotesize',
         r'\caption{Estimates of the Belief VAR}\label{tab:rw_core_est}',
         r'\begin{tabular}{@{}>{\raggedright\arraybackslash}p{2.3cm}llrrr>{\raggedright\arraybackslash}p{3.0cm}@{}}', r'\toprule',
         r'Equation & Coefficient & Multiplies & Estimate & s.e. & In the model & Basis \\', r'\midrule']
    last = None
    for c in bv['coefficients']:
        est = c['t0'] * c['se']
        row = ROWNAME[c['row']] if c['row'] != last else ''
        last = c['row']
        status = 'Estimated' if c['status'] == 'ESTIMATED' else ('Carried over (estimated equation not adopted)' if 'row not in set A' in c['reason'] else 'Carried over (estimate not significant)')
        L.append(r'%s & $%s$ & $%s$ & %s & %s & %s & %s \\' % (row, CSYM[c['name']], CTERM[c['name']], '%.4f' % est if abs(est) < 100 else '%.1f' % est, '%.4f' % c['se'] if c['se'] < 100 else '%.1f' % c['se'],
                                                       '%.4f' % c['value'] if abs(c['value']) < 100 else '%.1f' % c['value'], status))
    wins = sorted(set(c['window'] for c in bv['coefficients']))
    L += [r'\bottomrule', r'\end{tabular}',
          r'\par\smallskip\parbox{0.95\textwidth}{\footnotesize\emph{Notes:} Each equation is estimated separately by ordinary least squares (classical standard errors) on Australian and US data, '
          r'samples %s. A coefficient enters the model at its estimate when it is significant at the 5 per cent level and the estimated equation is adopted; '
          r'otherwise the model keeps the value carried over from its earlier version. Not estimated: the fiscal-gap pair, the cash-rate smoothing (imposed), '
          r'two zero restrictions, the activity weights (output shares) and the inflation anchor\textquotesingle s persistence. '
          r'The table has %d coefficients, of which %d are estimated. The superscript $b$ marks a coefficient of the belief VAR. The column headed Multiplies gives the term of '
          r'the equation in Section~\ref{sec:rw_var_spec} that the coefficient multiplies; $%s$ enter their equations with a minus sign, so a positive value in the table '
          r'is a negative response. The weighted gaps are the weighted sum of sector output gaps in the bracket of the inflation or the Okun equation.}'
          % (' and '.join(w.replace('..', '--') for w in wins), len(bv['coefficients']), sum(c['status'] == 'ESTIMATED' for c in bv['coefficients']),
             '$ and $'.join(CSYM[n] for n in CNEG)),
          r'\end{table}']
    return '\n'.join(L) + '\n'


IRF_SPECS = [  # (file stem, shocked state, impulse in the state's units, title, panels [(state, title, scale, unit)])
    ('rate', 'AU_I_GAP', 0.25, 'Belief VAR: Cash Rate Shock of 100 Basis Points (Annualised)',
     [('AU_I_GAP', 'Cash rate (annualised)', 4, 'pp'), ('AU_PI_GAP', 'Inflation (annualised)', 4, 'pp'), ('AU_U_GAP', 'Unemployment gap', 1, 'pp'),
      ('AU_YHAT_NM', 'Non-mining market output gap', 100, '%'), ('REAL', 'Real cash rate (annualised)', 4, 'pp'), ('AU_YHAT_NMK_GAP', 'Non-market output gap', 100, '%')]),
    ('world', 'AU_YHAT_US', 1.0, 'Belief VAR: US Output Gap Shock of 1 Per Cent',
     [('AU_YHAT_US', 'US output gap', 1, '%'), ('AU_YHAT_NM', 'Non-mining market output gap', 100, '%'), ('AU_QM_GAP', 'Mining output gap', 100, '%'),
      ('AU_YHAT_NMK_GAP', 'Non-market output gap', 100, '%'), ('AU_U_GAP', 'Unemployment gap', 1, 'pp'), ('AU_PI_GAP', 'Inflation (annualised)', 4, 'pp'),
      ('AU_I_GAP', 'Cash rate (annualised)', 4, 'pp')]),
]


def irfs(Phi, A0i):
    import numpy as np
    out = {}
    for stem, st, imp, _, _ in IRF_SPECS:
        e = np.zeros(len(STATES)); e[STATES.index(st)] = imp
        z = A0i @ e; path = [z]
        for _ in range(H - 1):
            z = Phi @ z; path.append(z)
        out[stem] = np.array(path)
    return out


def draw(paths):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    matplotlib.rcParams.update({'font.size': 8, 'axes.titlesize': 9, 'pdf.fonttype': 42, 'axes.spines.top': False, 'axes.spines.right': False})
    for stem, st, imp, title, panels in IRF_SPECS:
        nc = 3 if len(panels) <= 6 else 4
        nr = (len(panels) + nc - 1) // nc
        fig, axes = plt.subplots(nr, nc, figsize=(3.0 * nc, 2.4 * nr + 0.4))
        for ax in axes.flat[len(panels):]:
            ax.axis('off')
        for ax, (s, pt, sc, u) in zip(axes.flat, panels):
            P = paths[stem]
            y = ((P[:, STATES.index('AU_I_GAP')] - P[:, STATES.index('AU_PI_GAP')]) if s == 'REAL' else P[:, STATES.index(s)]) * sc   # REAL: the gap the activity law reads, i - pi
            ax.plot(range(1, H + 1), y, '-', color='#1f6fb4', lw=1.8)
            ax.axhline(0, color='0.45', lw=0.6, ls=(0, (2, 2)))
            ax.set_title(pt); ax.set_ylabel(u); ax.set_xlim(0, H); ax.grid(True, color='0.88', lw=0.5)
        for ax in axes.flat[-nc:]:
            ax.set_xlabel('Quarters')
        fig.suptitle(title, fontweight='bold', fontsize=10)
        fig.tight_layout(rect=(0, 0, 1, 0.95))
        fig.savefig(os.path.join(FIG, 'dd_belief_irf_%s.pdf' % stem), metadata={'CreationDate': None, 'ModDate': None})
        plt.close(fig)


def build():
    V, bv, digest = read_inputs()
    A0, A1, Phi, A0i = matrices(V)
    import numpy as np
    rho = max(abs(np.linalg.eigvals(Phi)))
    assert rho < 1, 'make_belief_core_tables: the belief core is not stable (spectral radius %.4f)' % rho
    files = {os.path.join(TAB, 'gen_belief_core_system.tex'): system_tex(V),
             os.path.join(TAB, 'gen_belief_core_matrix.tex'): matrix_tex(Phi),
             os.path.join(TAB, 'gen_belief_core_estimates.tex'): estimates_tex(bv)}
    man = ('# GENERATED by documentation/rdp/tools/make_belief_core_tables.py -- DO NOT EDIT BY HAND.\n'
           'inputs_sha256 %s\nspectral_radius %.6f\nfigures dd_belief_irf_rate.pdf dd_belief_irf_world.pdf\n' % (digest, rho))
    return files, man, Phi, A0i, rho


def main():
    files, man, Phi, A0i, rho = build()
    if '--check' in sys.argv:
        bad = [os.path.relpath(p, REPO) for p, t in files.items() if not os.path.exists(p) or open(p, encoding='utf-8').read() != t]
        if not os.path.exists(MAN) or open(MAN, encoding='utf-8').read() != man:
            bad.append('figures/belief_core_manifest.txt (the figures are older than the inputs)')
        if bad:
            print('CHECK BELIEF-CORE: FAIL (%d finding(s)) -- regenerate: %s' % (len(bad), ', '.join(bad)))
            return 1
        print('CHECK BELIEF-CORE: PASS -- the belief core\'s system, matrix, estimates and IRFs regenerate from belief_core_vals.inc / bv_est_A.json (spectral radius %.4f)' % rho)
        return 0
    for p, t in files.items():
        open(p, 'w', encoding='utf-8').write(t)
    draw(irfs(Phi, A0i))
    open(MAN, 'w', encoding='utf-8').write(man)
    print('make_belief_core_tables: wrote 3 tables and 2 figures (spectral radius %.4f)' % rho)
    return 0


if __name__ == '__main__':
    sys.exit(main())

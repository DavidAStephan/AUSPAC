"""b37_openloop.py -- ROW 3.7's pre-registration measurement, the arithmetic half (b37_openloop_probe.m dumps HEAD's
deviation paths, Q1..Q60, on every primary certified arm, battery-normalised). Production's NFA block, evaluated
OPEN-LOOP on the auspac's own paths (au_pac.mod:2934-2938, the s_gap leg at :2878):
  tb_gap      = 100*(-w_x*x_gap + w_m*(w_m_ne*m_ne_gap + w_m_e*m_e_gap)) + w_x_res*w_x*pcom_gap
  inc_out_gap = phi_fo*w_qn_m*(pcom_level + 100*q_m_gap) - chi_nfa_i*((i_ss+tp_ss)/100)*nfa_gdp(-1)
  nfa_gdp     = nfa_gdp(-1) - theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) + tb_gap - inc_out_gap + nfa_reval*(100*(s_gap - s_gap(-1)))
  s_gap      += -(1-rho_s)*alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1))
AUSPAC MAPPING (deviations; every constant cancels in a difference of paths):
  x_gap -> AU_X_GAP (fraction, target - actual as production's ln_x_eq - ln_x_level);
  w_m_ne*m_ne_gap + w_m_e*m_e_gap -> AU_M_O - log(AU_M): the auspac has ONE import equation; w_m_ne + w_m_e = 1 (asserted);
  pcom_level -> 100*(AU_PCOM_L - au_pcom_norm), pcom_gap -> 100*(AU_PCOM_L - AU_PCOM_BAR)  (x100: production's pcom is
     PERCENT, the auspac's a log level -- the class financial.mod's AU_NFA_BAR law already carries; CONTROL C2 re-derives
     that law's path from AU_PCOM_BAR with this bridge and must reproduce the compiled AU_NFA_BAR);
  q_m_gap -> AU_QM_GAP (fraction both sides); s_gap -> AU_S_GAP/100 (the auspac's AU_S_GAP is PERCENT: au_s_tot = 3 =
     100*beta_s_tot*100), so 100*(s_gap - s_gap(-1)) = AU_S_GAP - AU_S_GAP(-1) and the s_gap leg enters AU_S_GAP x100.
OPEN-LOOP: the NFA leg is NOT fed back (its RER change does not reach exports/imports here); it sizes the FIRST-ROUND
leg. Columns at each arm's CERTIFIED quarter: HEAD auspac RER; 3.7 = HEAD + NFA leg; 3.2b = b32b_openloop.py's
construction (the shortcut replaced by the belief literal); 3.2c = 3.2b + NFA leg (its revaluation term on 3.2b's dS).
Run from the repo root.
"""
import collections, csv, json, re, sys

PATHS = 'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_3_7_evidence/b37_openloop_paths.csv'
JOINT = open('auspac/model/consumption_joint.mod').read()
PAR = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(\w+)\s*=\s*([-+0-9.eE]+);', JOINT, re.M)}
PROD = {p['name']: p['value'] for p in json.load(open('dynare/aux/model_object.json'))['param']}
# CONTROL C0 (Check K's doctrine): every production parameter the auspac already carries holds the same value.
SHARED = [('au_s_rho', 'rho_s'), ('au_theta_nfa', 'theta_nfa'), ('au_chi_nfa_i', 'chi_nfa_i'), ('au_i_ss', 'i_ss'),
          ('au_tp_ss', 'tp_ss'), ('au_w_x', 'w_x'), ('au_w_m', 'w_m'), ('au_w_x_res', 'w_x_res'), ('au_phi_fo', 'phi_fo'),
          ('au_wqn_m', 'w_qn_m'), ('au_w_m_ne', 'w_m_ne'), ('au_w_m_e', 'w_m_e')]
c0 = [(t, p, PAR[t], PROD[p]) for t, p in SHARED if abs(PAR[t] - PROD[p]) > 1e-12]
assert not c0, 'C0: shared parameter values differ: %r' % c0
assert abs(PROD['w_m_ne'] + PROD['w_m_e'] - 1) < 1e-12 and PROD['nfa_gdp_ss'] == 0 and PROD['psi_qm'] == 0
rho, uip, tot, spi = PAR['au_s_rho'], PAR['au_s_uip'], PAR['au_s_tot'], PAR['au_s_pi']
a_nfa, reval, a_uip = PROD['alpha_s_nfa'], PROD['nfa_reval'], PROD['alpha_s_uip']
wx, wm, wxr, pfo, wqm = PAR['au_w_x'], PAR['au_w_m'], PAR['au_w_x_res'], PAR['au_phi_fo'], PAR['au_wqn_m']
theta, chi, iss, tpss = PAR['au_theta_nfa'], PAR['au_chi_nfa_i'], PAR['au_i_ss'], PAR['au_tp_ss']
ero = 1 - theta + chi * (iss + tpss) / 100

# 3.2b's literal, parsed exactly as b32b_openloop.py parses it (from apply_3_2b.py, never typed)
LIT = open('research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_2b.py', encoding='utf-8').read()
k = LIT.index('AU_PV_I_UIP = -0.080000000000'); lit = LIT[k:LIT.index(';', k)]
TERMS = []
for sgn, c, body in re.findall(r'([+-])\s*([0-9.]+)\*(\([^()]*(?:\([^()]*\)[^()]*)*\)|[A-Za-z_]\w*\(-1\))', lit):
    coef = float(c) * (-1 if sgn == '-' else 1)
    b = body.replace(' ', '')
    if b.startswith('(AU_I_US-'):
        TERMS.append((coef, 'FOREIGN_I', False, 1.0)); continue
    v = re.search(r'AU_\w+', b).group(0)
    TERMS.append((coef, v, True, 0.01 if '/100' in b else (100.0 if '100*' in b else 1.0)))
assert len(TERMS) == 15, len(TERMS)

P = collections.defaultdict(dict)
for r in csv.DictReader(open(PATHS)):
    P[r['shock']].setdefault(r['var'], {})[int(r['q'])] = float(r['value'])


def cert(shock):
    rows = [r for r in csv.DictReader(open(f'research/comparators/standard_shocks_2026-08-19/csv/{shock}.csv')) if r['regime'] == '0']
    ce = [float(r['real_exchange_rate_pct']) for r in rows][:60]
    q = max(range(len(ce)), key=lambda i: abs(ce[i])) + 1
    return q, ce[q - 1]


def accum(x):
    out, c = [], 0.0
    for v in x:
        c = rho * c + v; out.append(c)
    return out


def nfa_leg(g, Q, dS):
    """production's NFA block on the auspac's paths -> (AU_S_GAP leg accumulated, nfa gap path, tb, inc)."""
    nfa, drive, gap, TB, INC = 0.0, [], [], [], []
    for q in range(1, Q + 1):
        d_s = dS[q - 1] - (dS[q - 2] if q > 1 else 0.0)
        nfa_bar_lag = g('AU_NFA_BAR', q - 1)
        drive.append(-100 * (1 - rho) * a_nfa * (nfa - nfa_bar_lag))      # reads nfa_gdp(-1), nfa_bar(-1)
        tb = 100 * (-wx * g('AU_X_GAP', q) + wm * (g('AU_M_O', q) - g('AU_M', q))) \
            + wxr * wx * 100 * (g('AU_PCOM_L', q) - g('AU_PCOM_BAR', q))
        inc = pfo * wqm * (100 * g('AU_PCOM_L', q) + 100 * g('AU_QM_GAP', q)) - chi * ((iss + tpss) / 100) * nfa
        nfa = nfa - theta * nfa + tb - inc + reval * d_s
        gap.append(nfa - g('AU_NFA_BAR', q)); TB.append(tb); INC.append(inc)
    return accum(drive), gap, TB, INC


print(f'C0 PASS: {len(SHARED)} shared parameters equal to production; alpha_s_nfa {a_nfa}, nfa_reval {reval} (production, to be PORTED)')
worst1 = worst2 = 0.0
print(f'{"shock":13} {"cert @Q":>16} {"HEAD":>10} {"NFA leg":>10} {"NFA/cert":>9} {"3.7":>10} {"3.2b":>10} {"3.2c":>10}   '
      f'sign vs cert: HEAD 3.7 3.2b 3.2c   (auspac RER at the certified quarter; + = depreciation)')
for shk, d in P.items():
    Q = max(d['AU_S_GAP'])
    g = lambda v, q, d=d: d[v].get(q, 0.0)
    dS = [g('AU_S_GAP', q) for q in range(1, Q + 1)]
    sbar = [g('AU_S_BAR', q) for q in range(1, Q + 1)]
    legs = {'shortcut': [-uip * g('AU_I10Y_GAP', q) for q in range(1, Q + 1)],
            'tot': [-tot * (g('AU_PCOM_L', q) - g('AU_PCOM_BAR', q)) for q in range(1, Q + 1)],
            'price': [spi * (g('AU_PI_GAP', q) - g('AU_PI_US_GAP', q)) for q in range(1, Q + 1)]}
    legs['res'] = [dS[i] - rho * (dS[i - 1] if i else 0.0) - sum(legs[k2][i] for k2 in ('shortcut', 'tot', 'price'))
                   for i in range(Q)]
    acc = {k2: accum(v) for k2, v in legs.items()}
    worst1 = max(worst1, max(abs(dS[i] - sum(acc[k2][i] for k2 in acc)) for i in range(Q)), max(abs(x) for x in legs['res'][1:]))
    # CONTROL C2: the compiled AU_NFA_BAR law, re-derived from AU_PCOM_BAR with the x100 pcom bridge
    nb, c2 = 0.0, 0.0
    for q in range(1, Q + 1):
        nb = ero * nb - pfo * wqm * 100 * g('AU_PCOM_BAR', q)
        c2 = max(c2, abs(nb - g('AU_NFA_BAR', q)))
    worst2 = max(worst2, c2)

    def pv(q):
        s = 0.0
        for coef, v, lag, mult in TERMS:
            if v == 'FOREIGN_I':
                s += coef * (g('AU_I_US', q) - g('AU_IBAR_US', q)); continue
            s += coef * mult * (g(v, q - 1) if lag else g(v, q))
        return s
    rest = [acc['tot'][i] + acc['price'][i] + acc['res'][i] for i in range(Q)]
    s32b = [rest[i] + a for i, a in enumerate(accum([-a_uip * 100 * pv(q) for q in range(1, Q + 1)]))]
    L37, gap37, TB, INC = nfa_leg(g, Q, dS)
    L32c, _, _, _ = nfa_leg(g, Q, s32b)
    cq, cv = cert(shk)
    if cq > Q:
        continue
    i = cq - 1
    head, r37, r32b, r32c = dS[i] + sbar[i], dS[i] + L37[i] + sbar[i], s32b[i] + sbar[i], s32b[i] + L32c[i] + sbar[i]
    sg = lambda x: ('ok' if (x > 0) == (cv > 0) else 'FLIP') if abs(cv) >= 1e-2 else 'negl'
    print(f'{shk:13} {cv:+9.5f} @Q{cq:<3} {head:+10.5f} {L37[i]:+10.5f} {100 * L37[i] / cv:+8.1f}% {r37:+10.5f} {r32b:+10.5f} {r32c:+10.5f}'
          f'   {sg(head):>4} {sg(r37):>4} {sg(r32b):>4} {sg(r32c):>4}   nfa-gap {gap37[i - 1] if i else 0.0:+.4f} tb {TB[i]:+.4f} inc {INC[i]:+.4f}')
print(f'CONTROL C1: the compiled AU_S_GAP legs rebuild dS, residual 0 after Q1, to {worst1:.2e} (wall 1e-10): {"PASS" if worst1 < 1e-10 else "FAIL"}')
print(f'CONTROL C2: the AU_NFA_BAR law re-derived with the x100 pcom bridge reproduces the compiled path to {worst2:.2e} (wall 1e-10): {"PASS" if worst2 < 1e-10 else "FAIL"}')
sys.exit(0 if worst1 < 1e-10 and worst2 < 1e-10 else 1)

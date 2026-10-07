"""b1_check.py -- ROW B1's control C1: the auspac's AU_BS_* laws are production's 12 insulated belief laws,
SLOT FOR SLOT and SIGNED, after the unit bridges. Extends ROW_BS1_evidence/bs1_check.py (v2's lessons kept:
signed comparison, belief slots counted apart from realised ones, a claim checked as numbers not names).

Run from the repo root:
    python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1_evidence/b1_check.py            # the generated .inc
    python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1_evidence/b1_check.py --joint    # + consumption_joint.mod
    python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1_evidence/b1_check.py --negative # the control seen to FAIL

HOW. Every law is LINEAR, so each coefficient is read by EVALUATION, not by parsing terms: substitute the
compiled parameter values, set one regressor to 1 and the rest to 0. Production's law is read from
au_pac.mod by its name tag; the auspac's from the generated belief_state_eqns.inc (and, with --joint, from
the aggregated consumption_joint.mod that is actually simulated). A auspac regressor X_T = s * X_P, so the
coefficient the auspac IMPLIES for production is c_T * s_regressor / s_LHS -- a missing or doubled bridge
comes out 100x off, which is what the negative control plants.
"""
import json, re, sys

PROD = open('dynare/au_pac.mod').read()
PAR = {p['name']: p['value'] for p in json.load(open('dynare/aux/model_object.json'))['param']}
INC = 'auspac/blocks/belief_state_eqns.inc'
JOINT = 'auspac/model/consumption_joint.mod'

# production state -> (auspac state, production class, auspac class). Auspac class = the belief core's CORE table
# (make_belief_core.py), Check B's adjudicated bridges; production class from production's own equations
# (b_i_gap writes 100*b_u_gap; the core's comments for s_gap and yhat_us).
MAP = {
    'b_yhat_nm':      ('AU_BS_YHAT_NM',      'fraction', 'fraction'),
    'b_g_gap':        ('AU_BS_G_GAP',        'fraction', 'fraction'),
    'b_s_gap':        ('AU_BS_S_GAP',        'fraction', 'percent'),
    'b_s_gap_lag':    ('AU_BS_S_GAP_LAG',    'fraction', 'percent'),
    'b_q_m_gap':      ('AU_BS_QM_GAP',       'fraction', 'fraction'),
    'b_yhat_nmk_gap': ('AU_BS_YHAT_NMK_GAP', 'fraction', 'fraction'),
    'b_yhat_dw_gap':  ('AU_BS_YHAT_DW_GAP',  'fraction', 'fraction'),
    'b_i_gap':        ('AU_BS_I_GAP',        'percent',  'percent'),
    'b_i_gap_lag':    ('AU_BS_I_GAP_LAG',    'percent',  'percent'),
    'b_pi_au_gap':    ('AU_BS_PI_GAP',       'percent',  'percent'),
    'b_u_gap':        ('AU_BS_U_GAP',        'fraction', 'percent'),
    'b_yhat_us':      ('AU_BS_YHAT_US',      'fraction', 'percent'),
    # the REALISED inputs: the auspac's LIVE states
    'dln_pcom':       ('AU_DPCOM',           'percent',  'fraction'),
    'pi_m':           ('AU_PI_M',            'percent',  'percent'),
    'pibar_au':       ('AU_PIBAR',           'percent',  'percent'),
}
SC = {('fraction', 'percent'): 100.0, ('percent', 'fraction'): 0.01, ('fraction', 'fraction'): 1.0,
      ('percent', 'percent'): 1.0}
RES = {'b_yhat_nm': 'res_bs_yhat_nm', 'b_g_gap': 'res_bs_g_gap', 'b_s_gap': 'res_bs_s_gap',
       'b_s_gap_lag': 'res_bs_s_gap_lag', 'b_q_m_gap': 'res_bs_qm_gap', 'b_yhat_nmk_gap': 'res_bs_yhat_nmk_gap',
       'b_yhat_dw_gap': 'res_bs_yhat_dw_gap', 'b_i_gap': 'res_bs_i_gap', 'b_i_gap_lag': 'res_bs_i_gap_lag',
       'b_pi_au_gap': 'res_bs_pi_gap', 'b_u_gap': 'res_bs_u_gap', 'b_yhat_us': 'res_bs_yhat_us'}
EXPECTED_DIFF = {('b_pi_au_gap', 'piQ(-1)'), ('b_pi_au_gap', 'pibar_au(-1)')}   # the DATA-blocked alpha_pc leg


def eq_after(txt, anchor, lhs):
    k = txt.index(anchor)
    m = re.search(r'\n\s*%s\s*=(.*?);' % re.escape(lhs), txt[k:], re.S)
    return re.sub(r'//[^\n]*', '', m.group(1))


def coeffs(rhs, params):
    """{regressor: coefficient} of a LINEAR expression; regressors are 'X' or 'X(-1)'."""
    e = ' '.join(re.sub(r'([A-Za-z_]\w*)\(-1\)', r'\1__L1', rhs).split())
    syms = sorted({s for s in re.findall(r'[A-Za-z_]\w*', e) if s not in params})
    ns = dict(params)
    def ev(one):
        for s in syms:
            ns[s] = 1.0 if s == one else 0.0
        return eval(e, {'__builtins__': {}}, ns)
    c0 = ev(None)
    out = {s.replace('__L1', '(-1)'): ev(s) - c0 for s in syms}
    for s in syms:                                            # linearity: f(2x) = 2 f(x) - c0 on each axis
        ns.update({t: (2.0 if t == s else 0.0) for t in syms})
        assert abs(eval(e, {'__builtins__': {}}, ns) - c0 - 2 * out[s.replace('__L1', '(-1)')]) < 1e-12, s
    return c0, {k: v for k, v in out.items() if v != 0.0}


def auspac_to_prod(tsym):
    base, lag = (tsym[:-4], '(-1)') if tsym.endswith('(-1)') else (tsym, '')
    for p, (t, pc, tc) in MAP.items():
        if t == base:
            return p + lag, SC[(pc, tc)]
    for p, r in RES.items():
        if r == base:
            return 'INNOV:' + p, None
    return None, None


def check(src_label, text, anchor_fmt, plant=None):
    print(f'-- {src_label}')
    bad = 0; nslots = 0
    for p, (t, pc, tc) in MAP.items():
        if p not in RES:
            continue
        prhs = eq_after(PROD, "name='%s']" % p, p)
        pc0, pco = coeffs(prhs, PAR)
        trhs = eq_after(text, anchor_fmt % t, t)
        if plant and plant[0] == t:
            trhs = trhs.replace(plant[1], plant[2], 1)
        tc0, tco = coeffs(trhs, {})
        sL = SC[(pc, tc)]
        implied, innov_t = {}, False
        for ts, c in tco.items():
            ps, s = auspac_to_prod(ts)
            assert ps is not None, f'{t}: auspac regressor {ts} maps to no production state'
            if ps.startswith('INNOV:'):
                innov_t = abs(c - 1.0) < 1e-15; continue
            implied[ps] = c * s / sL
        prod_innov = {k: v for k, v in pco.items() if k.startswith('eps_')}
        pslots = {k: v for k, v in pco.items() if not k.startswith('eps_')}
        rows = []
        for k in sorted(set(pslots) | set(implied)):
            a, b = pslots.get(k, 0.0), implied.get(k, 0.0)
            ok = abs(a - b) <= 1e-12 * max(1.0, abs(a))
            exp = (p, k) in EXPECTED_DIFF
            nslots += 1
            if not ok and not exp:
                bad += 1
            rows.append(f"      {k:22} prod {a:+.12g}  auspac-implied {b:+.12g}  "
                        + ('EQUAL' if ok else ('EXPECTED (piQ leg dropped, DATA)' if exp else '⛔ DIFFERS')))
        inn = (f"innovation: production {list(prod_innov) or 'NONE'} ; auspac {RES[p]} coefficient 1 "
               f"{'yes' if innov_t else 'NO'}" + ('' if prod_innov else '  [ADDED, never fired -- disclosed]'))
        if not innov_t or (prod_innov and abs(list(prod_innov.values())[0] - 1.0) > 1e-15):
            bad += 1
        const = f"constant: prod {pc0:+.3g} auspac {tc0:+.3g}"
        if abs(pc0) > 0 or abs(tc0) > 0:
            bad += 1
        print(f'   {p:15} -> {t:19} (LHS x{sL:g})  {inn} ; {const}')
        print('\n'.join(rows))
    print(f'   => {nslots} slot comparisons, {bad} unexpected difference(s)')
    return bad


def joint_decl(text):
    def blk(kw):
        m = re.search(r'\n%s\b(.*?);' % kw, text, re.S)
        return set(re.findall(r'\b\w+\b', m.group(1)))
    endo, exo = blk('var'), blk('varexo')
    ne = sorted(n for n in endo if n.startswith('AU_BS_')); nx = sorted(n for n in exo if n.startswith('AU_BS_'))
    nr = sorted(n for n in exo if n.startswith('res_bs_'))
    print(f'-- joint declarations: AU_BS_* endogenous {len(ne)} ; AU_BS_* VAREXO {len(nx)} {nx or ""} ; '
          f'res_bs_* varexo {len(nr)}')
    return 0 if (len(ne) == 12 and not nx and len(nr) == 12) else 1


if __name__ == '__main__':
    fails = check('generated ' + INC, open(INC).read(), "[name='%s']")
    if '--joint' in sys.argv:
        J = open(JOINT).read()
        fails += check('aggregated ' + JOINT, J, "name='%s']")
        fails += joint_decl(J)
    if '--negative' in sys.argv:
        print('\nNEGATIVE CONTROL -- plant the missing /100 on AU_BS_YHAT_NM\'s yhat_us leg (the class this repo '
              'has paid for repeatedly); the check MUST report it:')
        n = check('generated (planted)', open(INC).read(), "[name='%s']",
                  plant=('AU_BS_YHAT_NM', '(AU_BS_YHAT_US(-1)/100)', 'AU_BS_YHAT_US(-1)'))
        print('NEGATIVE CONTROL: ' + ('FIRED (as it must)' if n > 0 else '⛔ DID NOT FIRE -- the check is blind'))
        fails += 0 if n > 0 else 1
    print('\nB1 CHECK: ' + ('PASS' if fails == 0 else f'FAIL ({fails})'))
    sys.exit(1 if fails else 0)

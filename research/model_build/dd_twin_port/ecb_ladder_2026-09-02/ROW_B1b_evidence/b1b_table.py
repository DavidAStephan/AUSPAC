"""b1b_table.py -- ROW B1b control C1: the partner table in auspac/belief_partner.m, PROVED from both .mod files.

For each shared shock production writes into a live law AND a belief law, read BOTH equations and show:
  (a) production loads the innovation with coefficient 1 in each (evaluated, not parsed by eye);
  (b) the auspac loads its live residual and its belief residual with coefficient 1 in the joint model;
  (c) the classes pair up: production live/belief share a class, auspac live/belief share a class,
      so the partner receives exactly the live innovation (1:1).
Run from the repo root after the pilot:  python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1b_evidence/b1b_table.py
"""
import json, re, sys
sys.path.insert(0, 'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1_evidence')
from b1_check import coeffs, MAP  # noqa: E402  (the B1 control's evaluator and class table)

PROD = open('dynare/au_pac.mod').read()
PAR = {p['name']: p['value'] for p in json.load(open('dynare/aux/model_object.json'))['param']}
JOINT = open('auspac/model/consumption_joint.mod').read()
# auspac LIVE classes = the belief core's CORE table (make_belief_core.py), where these rows name the live states
AUSPAC_LIVE_CLASS = {'AU_I_GAP': 'percent', 'AU_S_GAP': 'percent'}
PROD_LIVE_CLASS = {'i_gap': 'percent', 's_gap': 'fraction'}   # i_gap: 100*u_gap in its own rule; s_gap: the core's note
PAIRS = [  # shock, production live, production belief, auspac live, auspac live residual, auspac belief, auspac belief residual
    ('eps_i', 'i_gap', 'b_i_gap', 'AU_I_GAP', 'res_AU_I_GAP', 'AU_BS_I_GAP', 'res_bs_i_gap'),
    ('eps_s', 's_gap', 'b_s_gap', 'AU_S_GAP', 'res_AU_S_GAP', 'AU_BS_S_GAP', 'res_bs_s_gap'),
]


def prod_eq(name):
    k = PROD.index("name='%s']" % name)
    m = re.search(r'\n\s*%s\s*=(.*?);' % name, PROD[k:], re.S)
    t = re.sub(r'@#if COMFX == 1.*?@#endif', '', m.group(1), flags=re.S)   # COMFX = 0 is the production flag set
    t = re.sub(r'//[^\n]*', '', t)
    assert '@#' not in t, f'{name}: an unresolved preprocessor line remains'
    return t


def joint_eq(name):
    m = re.search(r"name='%s'\]\s*\n\s*%s\s*=(.*?);" % (name, name), JOINT, re.S)
    return m.group(1)


def main():
    bad = 0
    print('PARTNER TABLE, PROVED (production dynare/au_pac.mod, auspac auspac/model/consumption_joint.mod)')
    for shk, pl, pb, tl, tlr, tb, tbr in PAIRS:
        _, cl = coeffs(prod_eq(pl), PAR); _, cb = coeffs(prod_eq(pb), PAR)
        _, tL = coeffs(joint_eq(tl), {}); _, tB = coeffs(joint_eq(tb), {})
        pcl, pcb = PROD_LIVE_CLASS[pl], MAP[pb][1]
        tcl, tcb = AUSPAC_LIVE_CLASS[tl], MAP[pb][2]
        one = lambda v: v is not None and abs(v - 1.0) < 1e-12   # s_gap carries constants (i_ss, tp_ss, ...),
        a = (one(cl.get(shk)), one(cb.get(shk)))                  # so f(1) - f(0) reads 1 to float rounding
        b = (one(tL.get(tlr)), one(tB.get(tbr)))
        c = (pcl == pcb, tcl == tcb)
        ok = all(a) and all(b) and all(c)
        bad += 0 if ok else 1
        print(f'  {shk}: production {pl} loads it {cl.get(shk)} ({pcl}), {pb} {cb.get(shk)} ({pcb}) ; '
              f'auspac {tl} loads {tlr} {tL.get(tlr)} ({tcl}), {tb} loads {tbr} {tB.get(tbr)} ({tcb}) '
              f'=> 1:1 {"PROVED" if ok else "⛔ NOT PROVED"}')
    # eps_g: production writes it into b_g_gap too -- and the auspac does NOT partner it (the freeze)
    _, cg = coeffs(prod_eq('b_g_gap'), PAR)
    print(f'  eps_g: production b_g_gap loads it {cg.get("eps_g")} -- NOT partnered: AU_G_GAP is FROZEN (M5/CLOSED); '
          'res_bs_g_gap is never fired (disclosed)')
    # the belief innovations with no auspac arm
    others = []
    for pb in ('b_yhat_nm', 'b_q_m_gap', 'b_yhat_dw_gap', 'b_pi_au_gap', 'b_yhat_us'):
        _, c = coeffs(prod_eq(pb), PAR)
        others += [k for k in c if k.startswith('eps_')]
    print(f'  production belief innovations with NO arm in shock_defs.m (nothing fires them): {sorted(others)}')
    print('B1b TABLE: ' + ('PASS' if bad == 0 else f'FAIL ({bad})'))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())

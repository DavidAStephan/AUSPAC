"""b2_openloop.py -- ROW B2's pre-registration measurement, the arithmetic half (b2_openloop_probe.m dumps paths).

For each primary certified arm, evaluate the two landed PV literals, as compiled in dd_twin/model/consumption_joint.mod,
TWICE on the same simulated deviation paths: (LIVE) as they stand, and (BELIEF) with each of the eleven belief slots
read from its AU_BS_* state -- the re-point row B2 makes. The realised terms (AU_YH_RATIO, AU_DPCOM, AU_PI_M) are read
live both times. OPEN-LOOP: the belief evaluation is not fed back, so this sizes the FIRST-ROUND change only.
CONTROL C1: the LIVE evaluation must reproduce the compiled dAU_PV_YH / dAU_PV_U path (a missed or mis-scaled
term cannot hide). Run from the repo root.
"""
import collections, csv, re, sys
sys.path.insert(0, 'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1_evidence')
from b1_check import coeffs  # noqa: E402

JOINT = open('dd_twin/model/consumption_joint.mod').read()
PAR = {}
for m in re.finditer(r'^\s*(\w+)\s*=\s*([-+0-9.eE]+);', open('dd_twin/model/consumption_joint.mod').read(), re.M):
    PAR[m.group(1)] = float(m.group(2))
BELIEF = ['AU_YHAT_NM', 'AU_U_GAP', 'AU_YHAT_DW_GAP', 'AU_QM_GAP', 'AU_YHAT_US', 'AU_YHAT_NMK_GAP', 'AU_G_GAP',
          'AU_I_GAP', 'AU_PI_GAP', 'AU_S_GAP_LAG', 'AU_S_GAP']
P = collections.defaultdict(dict)
for r in csv.DictReader(open('research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B2_evidence/b2_openloop_paths.csv')):
    P[r['shock']].setdefault(r['var'], {})[int(r['q'])] = float(r['value'])


def jeq(name):
    m = re.search(r"name='%s'\]\s*\n\s*%s\s*=(.*?);" % (name, name), JOINT, re.S)
    return m.group(1)


def literal(name):
    c0, co = coeffs(jeq(name), {k: v for k, v in PAR.items() if k.startswith('au_')})
    return c0, co


KW = PAR.get('au_w_kappa')
worst_c1 = 0.0
rows = []
for name, reader in (('AU_PV_YH', 'consumption target (log, x100 = %)'), ('AU_PV_U', 'wage growth -kappa_w*dPV_U (%/q)')):
    c0, co = literal(name)
    for shk, d in P.items():
        Q = max(d['AU_PV_YH'])
        live = [0.0] * (Q + 1); bel = [0.0] * (Q + 1)
        for q in range(1, Q + 1):
            for reg, c in co.items():
                v = reg[:-4] if reg.endswith('(-1)') else reg
                assert reg.endswith('(-1)'), f'{name}: contemporaneous regressor {reg}'
                x = d[v].get(q - 1, 0.0)
                xb = d['AU_BS_' + v[3:]].get(q - 1, 0.0) if v in BELIEF else x
                live[q] += c * x; bel[q] += c * xb
        comp = [d[name][q] for q in range(1, Q + 1)]
        e = max(abs(live[q] - comp[q - 1]) for q in range(1, Q + 1))
        worst_c1 = max(worst_c1, e)
        ql = max(range(1, Q + 1), key=lambda q: abs(live[q]))
        qb = max(range(1, Q + 1), key=lambda q: abs(bel[q]))
        sc = 100.0 if name == 'AU_PV_YH' else -KW
        rows.append((name, shk, ql, sc * live[ql], sc * bel[ql], qb, sc * bel[qb],
                     max(abs(sc * (bel[q] - live[q])) for q in range(1, Q + 1))))
print(f'CONTROL C1: the LIVE evaluation reproduces the compiled paths to {worst_c1:.2e} (wall 1e-12): '
      f'{"PASS" if worst_c1 < 1e-12 else "FAIL"}')
print(f'kappa_w (au_w_kappa, compiled) = {KW}')
print(f'{"literal":9} {"shock":13} {"live peak (reader units)":>32} {"belief @ same Q":>16} {"belief peak":>22} {"max|belief-live|":>17}')
for name, shk, ql, lv, bv, qb, bpk, mx in rows:
    print(f'{name:9} {shk:13} {lv:+14.6f} @Q{ql:<3} {bv:+16.6f} {bpk:+14.6f} @Q{qb:<3} {mx:17.6f}')
cons = {s: max(P[s]['AU_HH_COR'].values(), key=abs) for s in P}
print('\nfor scale: the consumption leg (100*dlog AU_HH_COR) peak per shock, Q1-40:')
print('  ' + ' ; '.join(f'{s} {v:+.4f}' for s, v in cons.items()))
sys.exit(0 if worst_c1 < 1e-12 else 1)

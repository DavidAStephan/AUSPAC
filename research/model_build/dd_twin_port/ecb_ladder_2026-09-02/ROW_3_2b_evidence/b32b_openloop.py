"""b32b_openloop.py -- ROW 3.2b's pre-registration measurement, the arithmetic half (b32b_openloop_probe.m dumps paths
on the LANDED B2a model). For each primary certified arm:
  (H)  decompose the auspac's dAU_S_GAP into its compiled legs (au_s_rho recursion) -- CONTROL C1: the legs sum to dS;
  (32) OPEN-LOOP row 3.2: replace the calibrated shortcut leg -au_s_uip*AU_I10Y_GAP by -alpha_s_uip*(100*PV) with the
       15-term literal read on the LIVE states (3.2's construction, reverted at §1.-386);
  (32b) the same with the eleven BELIEF slots read from AU_BS_* (3.2b's construction).
OPEN-LOOP: the replacement is not fed back into the economy; it sizes the FIRST-ROUND change in the exchange-rate leg.
CALIBRATION of the method: (32) can be set against 3.2's own CLOSED-loop numbers (its dry run, §1.-386: eps_i/RER
-0.526 @Q7; M11 §1.-387: eps_g/RER +0.0537 @Q17) -- if open-loop (32) is far from them, open-loop (32b) predicts nothing.
Run from the repo root.
"""
import collections, csv, json, re, sys

PATHS = 'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_3_2b_evidence/b32b_openloop_paths.csv'
JOINT = open('auspac/model/consumption_joint.mod').read()
PAR = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(\w+)\s*=\s*([-+0-9.eE]+);', JOINT, re.M)}
PROD = {p['name']: p['value'] for p in json.load(open('dynare/aux/model_object.json'))['param']}
LIT = open('research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_2b.py', encoding='utf-8').read()
k = LIT.index('AU_PV_I_UIP = -0.080000000000'); lit = LIT[k:LIT.index(';', k)]
TERMS = []  # (coef, var, lagged, mult, belief-name-or-None)
for sgn, c, body in re.findall(r'([+-])\s*([0-9.]+)\*(\([^()]*(?:\([^()]*\)[^()]*)*\)|[A-Za-z_]\w*\(-1\))', lit):
    coef = float(c) * (-1 if sgn == '-' else 1)
    b = body.replace(' ', '')
    if b.startswith('(AU_I_US-'):
        TERMS.append((coef, 'FOREIGN_I', False, 1.0, None)); continue
    v = re.search(r'AU_\w+', b).group(0)
    mult = 0.01 if '/100' in b else (100.0 if '100*' in b else 1.0)
    live = v.replace('AU_BS_', 'AU_') if v.startswith('AU_BS_') else v
    TERMS.append((coef, live, True, mult, v if v.startswith('AU_BS_') else None))
assert len(TERMS) == 15, len(TERMS)
P = collections.defaultdict(dict)
for r in csv.DictReader(open(PATHS)):
    P[r['shock']].setdefault(r['var'], {})[int(r['q'])] = float(r['value'])
rho, uip, tot, spi = PAR['au_s_rho'], PAR['au_s_uip'], PAR['au_s_tot'], PAR['au_s_pi']
a_uip = PROD['alpha_s_uip']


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


print(f'compiled: au_s_rho {rho}  au_s_uip (shortcut) {uip}  au_s_tot {tot}  au_s_pi {spi} ; production alpha_s_uip {a_uip}')
worst = 0.0
print(f'{"shock":13} {"cert RER @Q":>18} {"HEAD auspac":>11} {"3.2 open-loop":>14} {"3.2b open-loop":>15}   (auspac RER at the certified quarter; + = depreciation)')
for shk, d in P.items():
    Q = max(d['AU_S_GAP'])
    g = lambda v, q: d[v].get(q, 0.0)
    dS = [g('AU_S_GAP', q) for q in range(1, Q + 1)]
    legs = {'shortcut': [-uip * g('AU_I10Y_GAP', q) for q in range(1, Q + 1)],
            'tot': [-tot * (g('AU_PCOM_L', q) - g('AU_PCOM_BAR', q)) for q in range(1, Q + 1)],
            'price': [spi * (g('AU_PI_GAP', q) - g('AU_PI_US_GAP', q)) for q in range(1, Q + 1)]}
    # the law's own residual, recovered: nonzero only where an arm fires res_AU_S_GAP (eps_s, Q1)
    legs['res'] = [dS[i] - rho * (dS[i - 1] if i else 0.0) - sum(legs[k2][i] for k2 in ('shortcut', 'tot', 'price'))
                   for i in range(Q)]
    acc = {k2: accum(v) for k2, v in legs.items()}
    c1 = max(abs(dS[i] - sum(acc[k2][i] for k2 in acc)) for i in range(Q))
    rmax = max(abs(x) for x in legs['res'][1:])        # after Q1 no arm fires the residual
    worst = max(worst, c1, rmax)

    def pv(belief):
        out = []
        for q in range(1, Q + 1):
            s = 0.0
            for coef, v, lag, mult, bname in TERMS:
                if v == 'FOREIGN_I':
                    s += coef * (g('AU_I_US', q) - g('AU_IBAR_US', q)); continue
                name = bname if (belief and bname) else v
                x = g(name, q - 1) if lag else g(name, q)
                if v == 'AU_PI_M':
                    x = x  # deviation form: the constant au_pi_ss cancels in a difference of paths
                s += coef * mult * x
            out.append(s)
        return out
    rest = [acc['tot'][i] + acc['price'][i] + acc['res'][i] for i in range(Q)]
    new32 = [rest[i] + a for i, a in enumerate(accum([-a_uip * 100 * p for p in pv(False)]))]
    new32b = [rest[i] + a for i, a in enumerate(accum([-a_uip * 100 * p for p in pv(True)]))]
    sbar = [g('AU_S_BAR', q) for q in range(1, Q + 1)]
    cq, cv = cert(shk)
    if cq <= Q:
        i = cq - 1
        print(f'{shk:13} {cv:+10.4f} @Q{cq:<3} {dS[i]+sbar[i]:+11.5f} {new32[i]+sbar[i]:+14.5f} {new32b[i]+sbar[i]:+15.5f}')
        j32 = max(range(Q), key=lambda t: abs(new32[t] + sbar[t])); jb = max(range(Q), key=lambda t: abs(new32b[t] + sbar[t]))
        print(f'{"":13} {"argmax over Q1-" + str(Q):>18} {"":11} {new32[j32]+sbar[j32]:+10.5f}@Q{j32+1:<3} {new32b[jb]+sbar[jb]:+11.5f}@Q{jb+1:<3}')
print(f'CONTROL C1: the compiled legs + the Q1 residual rebuild dS, and the recovered residual is 0 after Q1, to {worst:.2e} (wall 1e-10): {"PASS" if worst < 1e-10 else "FAIL"}')
sys.exit(0 if worst < 1e-10 else 1)

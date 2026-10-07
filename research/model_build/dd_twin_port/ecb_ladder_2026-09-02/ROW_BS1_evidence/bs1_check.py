"""bs1_check.py -- row BS1's checker: do the auspac's PV literals apply production's coefficients to REALISED states?
Run from the repo root:  python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_BS1_evidence/bs1_check.py
v2 (verifier read 1): SIGNED comparison; production's belief slots (b_*) counted SEPARATELY from its realised slots
(piQ, pi_m, dln_pcom, ...); S3 grounded on each slot's joint LAW (does it use any bc_* belief parameter?), because
consumption_joint.mod is written by aggregate() and can never contain an include name -- v1's C2 could not fire.
"""
import re
prod = open('dynare/au_pac.mod').read(); joint = open('auspac/model/consumption_joint.mod').read()
decl = open('auspac/blocks/belief_core_decl.inc').read()
MAP = {b: a for a, b in re.findall(r'^(AU_\w+)\s*//\s*(b_\w+|dln_pcom|pi_m)\b', decl, re.M)}
VAREXO = set(re.findall(r'\b\w+\b', joint[joint.index('\nvarexo'):joint.index(';', joint.index('\nvarexo'))]))
TERM = r'([+-]?)\s*([0-9.]+)\*(\([^()]*(?:\([^()]*\)[^()]*)*\)|[A-Za-z_]\w*\(-1\))'


def peq(name):
    k = prod.index("name='%s']" % name); seg = prod[k:]          # the FIRST '<name> =' after the anchor is the literal
    return re.search(r'\n\s*%s\s*=([^;]*);' % name, seg).group(1)


def teq(name):
    k = joint.index("name='%s']" % name); seg = joint[k:]
    return re.search(r'\n\s*%s\s*=([^;]*);' % name, seg).group(1)


def auspac_signed(eq):
    """{state: signed coefficient}; the auspac writes 'c*X(-1)', 'X(-1)*c', '(c)*X', 'X(-1)/100*c', 'c*100*X(-1)'."""
    out = {}
    e = re.sub(r'\s', '', eq)
    for m in re.finditer(r'([+-]?)\(?(-?[0-9]+\.[0-9]+)\)?\*(?:100\*)?(AU_\w+)\(-1\)', e):   # ONE signed decimal
        out.setdefault(m.group(3), float(m.group(1) + '1') * float(m.group(2)))
    for m in re.finditer(r'([+-]?)(AU_\w+)\(-1\)(?:/100)?\*([0-9.]+)', e):
        out.setdefault(m.group(2), float(m.group(1) + '1') * float(m.group(3)))
    return out


print('S1 -- each production PV literal, BELIEF slots vs REALISED slots:')
for n in ('pv_i', 'pv_i_uip', 'pv_yh', 'pv_u_gap'):
    names = [re.findall(r'[A-Za-z_]\w*', x[2])[0] for x in re.findall(TERM, peq(n))]
    bel = [v for v in names if v.startswith('b_')]; rea = sorted({v for v in names if not v.startswith('b_')})
    print('   %-9s %2d terms : %2d belief (b_*) ; realised %s' % (n, len(names), len(bel), rea))
print('S2/C1 -- the auspac literal vs production, BELIEF slots only, SIGNED, to 1e-11:')
for pn, tn in (('pv_yh', 'AU_PV_YH'), ('pv_u_gap', 'AU_PV_U')):
    pc = {re.findall(r'[A-Za-z_]\w*', x[2])[0]: float(x[0] + '1') * float(x[1]) for x in re.findall(TERM, peq(pn))}
    tc = auspac_signed(teq(tn)); eq_ = []; bad = []; miss = []
    for b, c in pc.items():
        if not b.startswith('b_'): continue
        a = MAP.get(b)
        if a is None or a not in tc: miss.append(b); continue
        (eq_ if abs(tc[a] - c) < 1e-11 else bad).append((b, a, c, tc[a]))
    nb = sum(1 for b in pc if b.startswith('b_'))
    print('   %-8s -> %-8s : %d of %d belief slots equal, signed ; differ %s ; unmatched %s' % (pn, tn, len(eq_), nb, bad or '-', miss or '-'))
    print('      the auspac state in each matched slot, and whether the JOINT model declares it varexo (frozen):')
    print('      ' + ', '.join('%s%s' % (a, ' [VAREXO]' if a in VAREXO else '') for _, a, _, _ in eq_))
print('S3 -- does the joint model carry any belief LAW for a belief slot? (a law using a bc_* parameter)')
for b, a in sorted(MAP.items()):
    if a in VAREXO:
        print('   %-15s %-16s varexo in the joint model (no law)' % (b, a)); continue
    try:
        e = teq(a)
    except (ValueError, AttributeError):
        print('   %-15s %-16s no equation found' % (b, a)); continue
    print('   %-15s %-16s bc_* parameter in its joint law: %s' % (b, a, 'YES' if 'bc_' in e else 'no'))

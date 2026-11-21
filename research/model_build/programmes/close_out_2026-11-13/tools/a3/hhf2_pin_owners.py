#!/usr/bin/env python3
"""hhf2_pin_owners.py -- full battery HHF2 (2026-11-21, register 1.-1195, R459 agent-provisional): write the owners of the long-run rows
check_lr_neutrality.py --repin left with a bare stub, and note the deepening on the world-efficiency rows already owned. Every number in an
owner is read from the battery's report (Q200), the R0 read to 100 years (evidence/a3/landing/HHF1_q400_R0_report.txt, the same model and
launch) and the R0 strips (HHF1_strip_{HH,NP,ST}_lr.txt: both of row HH3's switches off, the income switch off alone, the stocks switch off
alone). Run once after --repin: it stops if the stubs it expects are not there. The form is a3f4_pin_owners.py's."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..')); L = os.path.join(os.path.dirname(__file__), '..', '..', 'evidence', 'a3', 'landing')
def rd(p):
    d = {}
    for l in open(p, encoding='utf-8'):
        if l.lstrip().startswith('LRROW |') and 'wall | arm' not in l:
            f = [x.strip() for x in l.split('|')]; d[(f[1], f[2], f[3], f[4])] = f[6:]
    return d
bat, q4, rec = rd(os.path.join(L, 'HHF2_lr_report.txt')), rd(os.path.join(L, 'HHF1_q400_R0_report.txt')), rd(os.path.join(L, 'A3F4_lr_report.txt'))
hh, npo, sto = (rd(os.path.join(L, 'HHF1_strip_%s_lr.txt' % s)) for s in ('HH', 'NP', 'ST'))
pin = os.path.join(ROOT, 'auspac', 'aux', 'lr_pin.txt'); out = []; n = {'level': 0, 'level_old': 0, 'slow': 0, 'r96': 0}
TAIL = 'battery HHF2 (register §1.-1195, R459 agent-provisional, the principal\'s to confirm or reverse); disclosed (line 88)'
def r0(k):   # the R0 reads beside a row: its own if it is an R0 row, its R0 sibling's if it is a forward row
    s = (k[0], k[1], 'R0', k[3]); who = 'R0' if k[2] == 'R0' else 'its R0 sibling'
    t = ' %s at Q400: %+.4f; at Q200 with both of the row\'s switches off %+.4f, the income switch off alone %+.4f, the stocks switch off alone %+.4f.' % (
        who, float(q4[s][4]), float(hh[s][4]), float(npo[s][4]), float(sto[s][4]))
    if k[2] != 'R0': t += ' A forward row: not read at Q400 and not stripped, attributed by its R0 sibling (%+.4f at Q200) [inferred].' % float(bat[s][4])
    return t
for l in open(pin, encoding='utf-8'):
    if not l.startswith('LR_OPEN'): out.append(l); continue
    f = [x.strip() for x in l.rstrip('\n').split('|', 5)]; k = (f[1], f[2], f[3], f[4]); own = f[5]; v = bat[k]; req, tol = float(v[0]), float(v[1]); d160, d200 = float(v[3]), float(v[4]); r200 = float(rec[k][4])
    bare = own in ('Phase N1', 'Phase N2'); fam = own == 'Phase N2 (R96 slow-mode family, register §1.-591)' and k != ('LR3', 'eps_g', 'HY', 'AU_NFA_GDP')
    if k[1] == 'eps_eff_wdr':
        if bare:
            own = ('row HH3\'s income switch (R458) on row DW\'s family (register §1.-1184, R447), %s: a LEVEL change, not slow settling. After the GLOBAL efficiency rise the row ends %+.4f at Q200 against a required %+.4f and a tolerance of %.2f (%+.4f on A3F4).%s' % (TAIL, d200, req, tol, r200, r0(k))); n['level'] += 1
        else:
            own += ' ⟶ battery HHF2 (register §1.-1195, line 88), DEEPER with row HH3\'s income switch: %+.4f at Q200 (%+.4f on A3F4).%s' % (d200, r200, r0(k)); n['level_old'] += 1
    elif bare:
        own = ('row HH3 (R458), slower settling after a temporary shock, %s: %+.4f at Q160 and %+.4f at Q200 against a tolerance of %.2f (%+.4f on A3F4).%s' % (TAIL, d160, d200, tol, r200, r0(k))); n['slow'] += 1
    elif fam:
        own = ('Phase N2 (R96 slow-mode family, register §1.-591); a tipped sibling at %s: %+.4f at Q160 and %+.4f at Q200 against a tolerance of %.2f (%+.4f on A3F4), with row HH3\'s slower settling.%s' % (TAIL, d160, d200, tol, r200, r0(k))); n['r96'] += 1
    out.append('LR_OPEN | %s | %s | %s | %s | %s\n' % (f[1], f[2], f[3], f[4], own))
assert (n['level'], n['slow'], n['r96']) == (4, 27, 14), n
open(pin, 'w', encoding='utf-8').write(''.join(out)); print(n, 'total written', sum(n.values()))

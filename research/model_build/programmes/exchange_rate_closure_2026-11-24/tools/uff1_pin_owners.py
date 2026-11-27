#!/usr/bin/env python3
"""uff1_pin_owners.py -- full battery UFF1 (2026-11-27, register 1.-1211, R484 agent-provisional): write the owners of the long-run rows
check_lr_neutrality.py --repin left with a bare stub ('Phase N1', 'Phase N2', or the bare R96 family owner). Every number in an owner is read
from the battery's report (Q200), the record's report (HHF2, the last full battery), and the R0 light reads since HHF2 (each landing's
<TAG>_lr_R0_report.txt at Q200 and UFL1_q400_R0_report.txt at Q400, the same joint and launch as UFF1). Run once after --repin: it stops if
the stubs it expects are not there. The form is hhf2_pin_owners.py's (research/model_build/programmes/close_out_2026-11-13/tools/a3/)."""
import os
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
EV = os.path.join(HERE, '..', 'evidence'); A3 = os.path.join(ROOT, 'research', 'model_build', 'programmes', 'close_out_2026-11-13', 'evidence', 'a3')
def rd(p):
    d = {}
    for l in open(p, encoding='utf-8'):
        if l.lstrip().startswith('LRROW |') and 'wall | arm' not in l:
            f = [x.strip() for x in l.split('|')]; d[(f[1], f[2], f[3], f[4])] = f[6:]
    return d
bat, rec, q4 = rd(os.path.join(EV, 'UFF1_lr_report.txt')), rd(os.path.join(EV, 'UFF1_record_lr_neutrality_report.txt')), rd(os.path.join(EV, 'UFL1_q400_R0_report.txt'))
LIGHT = [('ABL1', os.path.join(A3, 'rv', 'ABL1_lr_R0_report.txt')), ('EML3', os.path.join(EV, 'EML3_lr_R0_report.txt')),
         ('EUL1', os.path.join(EV, 'EUL1_lr_R0_report.txt')), ('UFL1', os.path.join(EV, 'UFL1_lr_R0_report.txt'))]
light = [(t, rd(p)) for t, p in LIGHT]
pin = os.path.join(ROOT, 'auspac', 'aux', 'lr_pin.txt'); out = []; n = {'level': 0, 'nfa': 0, 'r430': 0, 'slow': 0, 'r96': 0}
R96 = 'Phase N2 (R96 slow-mode family, register §1.-591)'
TAIL = 'battery UFF1 (register §1.-1211, R484 agent-provisional, the principal\'s to confirm or reverse)'
def r0(k):   # the R0 reads beside a row: its own if it is an R0 row, its R0 sibling's if it is a forward row
    s = (k[0], k[1], 'R0', k[3]); who = 'R0' if k[2] == 'R0' else 'Its R0 sibling'
    t = ' %s at Q200 on the light records %s; at Q400 on UFL1 %+.4f.' % (who, ', '.join('%s %+.4f' % (tg, float(d[s][4])) for tg, d in light if s in d), float(q4[s][4]))
    if k[2] != 'R0': t += ' A forward row: not read at Q400 and not stripped, attributed by its R0 sibling (%+.4f at Q200) [inferred].' % float(bat[s][4])
    return t
for l in open(pin, encoding='utf-8'):
    if not l.startswith('LR_OPEN'): out.append(l); continue
    f = [x.strip() for x in l.rstrip('\n').split('|', 5)]; k = (f[1], f[2], f[3], f[4]); own = f[5]
    if own not in ('Phase N1', 'Phase N2', R96): out.append(l); continue
    v = bat[k]; req, tol = float(v[0]), float(v[1]); d160, d200 = float(v[3]), float(v[4]); r200 = float(rec[k][4])
    num = '%+.4f at Q160 and %+.4f at Q200 against a required %+.4f and a tolerance of %.2f (%+.4f on HHF2)' % (d160, d200, req, tol, r200)
    if own == R96:
        own = '%s; a tipped sibling at %s: %s, with the exchange-rate rows\' slower settling (rows EM, EU and UF).%s' % (R96, TAIL, num, r0(k)); n['r96'] += 1
    elif k[1] == 'eps_eff_wdr':
        own = ('row EM (register §1.-1206), the exchange-rate closure, %s: a LEVEL change, not slow settling. After the GLOBAL efficiency rise exports end %s; the R0 row moved at row EM (ABL1 to EML3) and again at EML3\'s fix [stated].%s' % (TAIL, num, r0(k))); n['level'] += 1
    elif k[3] == 'AU_NFA_GDP':
        own = ('row UF (register §1.-1210, R482; programme SW S10, §1.-1209): net foreign assets settle slowly after a temporary shock (growth dilution the passive root, 0.9949), %s: %s.%s' % (TAIL, num, r0(k))); n['nfa'] += 1
    elif k[3] == 'AU_KB_NM' and k[1] in ('eps_eff_bar', 'eps_hours_bar'):
        own = ('R430 (register §1.-1161): home-only investment composition, accepted; its forward siblings DEEPER at %s: %s.%s' % (TAIL, num, r0(k))); n['r430'] += 1
    else:
        own = ('the exchange-rate rows EM, EU and UF (register §1.-1206 to §1.-1210), slower settling after a temporary shock, %s: %s; %s.%s' % (TAIL, num,
               'inside tolerance at Q200, over the settlement leg' if abs(d200 - req) <= tol else 'over tolerance at Q200 and falling' if abs(d200 - req) < abs(d160 - req) else 'over tolerance at Q200', r0(k))); n['slow'] += 1
    out.append('LR_OPEN | %s | %s | %s | %s | %s\n' % (f[1], f[2], f[3], f[4], own))
print(n, 'total written', sum(n.values()))
assert sum(n.values()) == 53, n
open(pin, 'w', encoding='utf-8').write(''.join(out))

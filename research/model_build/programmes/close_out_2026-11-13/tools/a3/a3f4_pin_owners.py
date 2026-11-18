#!/usr/bin/env python3
"""a3f4_pin_owners.py -- programme A3, battery A3F4 (2026-11-19, register 1.-1187, R453 agent-provisional): write the owners of the long-run rows
check_lr_neutrality.py --repin left with a bare stub, and note the deepening on the rows R430 already owned. Every number in an owner is read from the
battery's report (Q200) and the R0 read to 100 years (evidence/a3/landing/A3F4_q400_R0_report.txt); the attribution is the R0 strips'
(A3F4_strip_*_lr.txt). Run once: it stops if a stub it expects is gone."""
import os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..')); L = os.path.join(os.path.dirname(__file__), '..', '..', 'evidence', 'a3', 'landing')
def rd(p):
    d = {}
    for l in open(p, encoding='utf-8'):
        if l.lstrip().startswith('LRROW |') and 'wall | arm' not in l:
            f = [x.strip() for x in l.split('|')]; d[(f[1], f[2], f[3], f[4])] = f[6:]
    return d
bat, q4, rec = rd(os.path.join(L, 'A3F4_lr_report.txt')), rd(os.path.join(L, 'A3F4_q400_R0_report.txt')), rd(os.path.join(L, 'A3F3_lr_report.txt'))
pin = os.path.join(ROOT, 'auspac', 'aux', 'lr_pin.txt'); out = []; n = {'home': 0, 'home_old': 0, 'global': 0, 'dwell': 0, 'stock': 0, 'r96': 0}
TAIL = 'battery A3F4 (register §1.-1187, R453 agent-provisional, the principal\'s to confirm or reverse); disclosed (line 83)'
HOME = ('eps_pop_bar_B', 'eps_part_bar', 'eps_hours_bar', 'eps_ustar_A', 'eps_eff_bar')
for l in open(pin, encoding='utf-8'):
    if not l.startswith('LR_OPEN'): out.append(l); continue
    f = [x.strip() for x in l.rstrip('\n').split('|', 5)]; k = (f[1], f[2], f[3], f[4]); own = f[5]; v = bat[k]; tol = float(v[1]); d160, d200 = float(v[3]), float(v[4]); r200 = float(rec[k][4])
    q = (' R0 at Q400: %+.4f.' % float(q4[k][4])) if k in q4 else ' A forward row: not read at Q400 and not stripped, attributed by its R0 sibling [inferred].'
    stub = own in ('Phase N1', 'Phase N2', 'Phase N2 (R96 slow-mode family, register §1.-591)')
    if k == ('LR3', 'eps_g', 'HY', 'AU_NFA_GDP'): stub = False   # pinned before this battery with the bare family stub: not a new row
    if k[1] in HOME and k[3] == 'AU_KB_NM':
        note = ('DEEPER since rows IKN and IQ, %s: %+.4f at Q200 (%+.4f on A3F3); in R0 the home-only rows settle at +0.927 to +0.934 at Q400 (+0.961 to +0.967 before the rows; the trend-unemployment arm +0.964 against a required +1.038); the R0 strip with the three investment rows off returns the record\'s reading.%s' % (TAIL, d200, r200, q))
        if stub: own = 'R430 (register §1.-1161): home-only investment composition, accepted; ' + note; n['home'] += 1
        else: assert 'R430' in own, k; own += ' ⟶ ' + note; n['home_old'] += 1
    elif k[1] == 'eps_eff_wdr':
        if stub:
            if k[3] == 'AU_KB_NM': own = 'rows IKN and IQ, %s: non-mining capital after the GLOBAL efficiency rise overshoots in MCE, %+.4f at Q160 and %+.4f at Q200, falling back (%+.4f on A3F3 and rising); the R0 sibling passes at Q200 and Q400.%s' % (TAIL, d160, d200, r200, q)
            else: own = 'row DW\'s family (register §1.-1184, R447) with rows IKN and IQ, %s: the real wage per efficiency unit after the global efficiency rise, %+.4f at Q200 against a tolerance of %.2f (%+.4f on A3F3); the R0 sibling is the pinned row, +0.0560 at Q200 and inside tolerance at Q400 (+0.0473); the R0 strip with the investment rows off reads +0.0499.%s' % (TAIL, d200, tol, r200, q)
            n['global'] += 1
        else: own += ' ⟶ battery A3F4 (register §1.-1187): +0.0560 at Q200, inside tolerance at Q400 in R0 (+0.0473).'
    elif stub and k[3] == 'AU_IH':
        own = 'row PHR, the house-price loading on the real rate (R446; %s): dwelling investment after a temporary shock is %+.4f at Q160 and %+.4f at Q200 against a tolerance of %.2f, inside it or returning through it (%+.4f on A3F3); the R0 strip with the loading at its earlier value removes the R0 rows of the family, which are inside 0.0002 at Q400.%s' % (TAIL, d160, d200, tol, r200, q); n['dwell'] += 1
    elif stub:
        fam = 'Phase N2 (R96 slow-mode family, register §1.-591); a tipped sibling at ' if 'R96' in own else 'rows IKN and IQ, the stock term\'s slow mode (R96\'s class, outside its enumerated family); '
        own = fam + ('%s: after a temporary shock non-mining capital returns faster than on the record and through its path, and investment, the real wage and imports follow it: %+.4f at Q160 and %+.4f at Q200 against a tolerance of %.2f (%+.4f on A3F3); every R0 row of the family is inside 0.001 at Q400 (net foreign assets 0.0015); the R0 strips give the rows to the stock term, with the scale row.%s' % (TAIL, d160, d200, tol, r200, q)); n['r96' if fam.startswith('Phase') else 'stock'] += 1
    out.append('LR_OPEN | %s | %s | %s | %s | %s\n' % (f[1], f[2], f[3], f[4], own))
open(pin, 'w', encoding='utf-8').write(''.join(out)); print(n, 'total written', sum(n.values()))

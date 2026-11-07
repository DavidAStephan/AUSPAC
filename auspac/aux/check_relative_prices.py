#!/usr/bin/env python3
"""check_relative_prices.py -- CHECK RP (ROW M3b, ruling R416, register §1.-1142; review M3 option (b)): the sector RELATIVE PRICE LEVELS at the LR
probe's horizon. auspac/probes/lr_neutrality_report.txt carries, on every arm and regime, three REPORT rows (dwellings, non-market and mining VA price
level minus the market one; %, PERCENT class). A permanent relative-price shift after a nominal or a temporary shock is a long-run non-neutrality no
wall tested (M3: the dwelling price has no level anchor). This is a DISCLOSURE RATCHET, never a wall on the economics: each (arm, regime, object)
|dev@T| is pinned in auspac/aux/relprice_pin.txt (PIN-CLASS MEASURED), and the check FAILS when one GROWS past its pin by more than
max(0.05 pp, 10 % of the pin), when a row is missing, or when a row is unpinned. Shrinks are printed (re-pin to bank them).
Usage: check_relative_prices.py [--repin] [--verbose]. Token 'CHECK RP: PASS|FAIL'."""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE))
REP = os.path.join(ROOT, 'auspac', 'probes', 'lr_neutrality_report.txt'); PIN = os.path.join(HERE, 'relprice_pin.txt')
OBJ = ('relp_dw', 'relp_g', 'relp_m')
def rows():
    out = {}
    for l in open(REP):
        m = re.match(r'\s*LRROW \| (\w+) \| (\w+) \| (\w+) \| (relp_\w+)\s*\|[^|]*\|[^|]*\|[^|]*\|\s*(\S+) \|\s*(\S+) \|\s*(\S+) \| (\w+)', l)
        if m: out[(m.group(2), m.group(3), m.group(4))] = (float(m.group(5)), float(m.group(6)), float(m.group(7)))
    return out
def main(argv):
    if not os.path.exists(REP): print('CHECK RP: FAIL -- no LR report'); return 1
    R = rows(); stamp = open(REP).readline().strip()[:120]
    if not R: print('CHECK RP: FAIL -- the LR report carries no relp_* rows (lr_probe.m predates ROW M3b, or the probe was not re-run)'); return 1
    if '--repin' in argv:
        with open(PIN, 'w') as f:
            f.write('# relprice_pin.txt -- CHECK RP (auspac/aux/check_relative_prices.py), ROW M3b (ruling R416, register §1.-1142; review M3).\n'
                    '# PIN-CLASS: MEASURED\n# PIN-CLASS-WHY: each value is |dev@T| read from auspac/probes/lr_neutrality_report.txt, written by --repin after a landing battery\n'
                    '# <arm> | <regime> | <object> | |dev@T| (%) | dev@T-40 | dev@T\n')
            for k in sorted(R): f.write('%s | %s | %s | %.6f | %+.6f | %+.6f\n' % (k + (abs(R[k][2]), R[k][1], R[k][2])))
        print('RE-PINNED %s (%d rows)' % (PIN, len(R))); return 0
    if not os.path.exists(PIN): print('CHECK RP: FAIL -- no pin (auspac/aux/relprice_pin.txt); run with --repin after the landing battery'); return 1
    P = {}
    for l in open(PIN):
        if l.startswith('#') or not l.strip(): continue
        a = [x.strip() for x in l.split('|')]; P[(a[0], a[1], a[2])] = float(a[3])
    bad, shr = [], []
    for k in sorted(set(P) | set(R)):
        if k not in R: bad.append('%s/%s/%s missing from the report' % k); continue
        if k not in P: bad.append('%s/%s/%s unpinned (%+.4f)' % (k + (R[k][2],))); continue
        v, p = abs(R[k][2]), P[k]
        if v > p + max(0.05, 0.10*p): bad.append('%s/%s/%s |dev@T| %.4f > pin %.4f' % (k + (v, p)))
        elif v < p - max(0.05, 0.10*p): shr.append('%s/%s/%s %.4f < pin %.4f' % (k + (v, p)))
    big = sorted(((abs(R[k][2]), k) for k in R), reverse=True)[:3]
    if '--verbose' in argv:
        for k in sorted(R): print('  %-15s %-4s %-8s dev@T-40 %+.4f dev@T %+.4f' % (k + (R[k][1], R[k][2])))
    for s in shr: print('  shrunk (re-pin to bank): ' + s)
    for b in bad: print('  ! ' + b)
    print('CHECK RP: %s -- %d relative-price rows (%d arms x regimes x %s); largest |dev@T| %s%s' % (
        'FAIL' if bad else 'PASS', len(R), len(R)//3, '/'.join(OBJ), '; '.join('%s/%s/%s %.3f %%' % (k + (v,)) for v, k in big), (' -- %d grown or missing' % len(bad)) if bad else ''))
    return 1 if bad else 0
sys.exit(main(sys.argv))

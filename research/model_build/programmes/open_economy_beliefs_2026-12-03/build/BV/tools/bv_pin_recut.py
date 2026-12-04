#!/usr/bin/env python3
"""bv_pin_recut.py -- row BV, runs R7 / R8 (BV_SPEC section 8, row RV104; tools/bv_ws.sh calls it). Usage: python3 bv_pin_recut.py [--ws DIR]

apply_bv_review_rows.py re-cuts auspac/aux/uf_belief_rows_pin.txt with the ten belief laws as the joint is PREDICTED to print them (Dynare orders
a commutative product by node age; a negative value's print form is not predictable). If the workspace pilot then aborts at ROW RV104, this
tool reads the laws the pilot actually printed -- the consumption block's cherrypicked auspac/simulation/estimation/consumption/model.inc,
written before build_joint runs apply_review_rows -- and re-cuts the workspace pin with them, ONLY IF every one equals the predicted law
NUMERICALLY (bv_lib.same_law: five random draws of every state, 1e-12). A numerical difference is a STOP: the pin would then certify a law the
literals were not minted on. Tokens: 'PIN RECUT: NOT NEEDED', 'PIN RECUT: DONE (<n> form-only differences)', or 'PIN RECUT: STOP (...)'."""
import argparse, os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L

ap = argparse.ArgumentParser()
ap.add_argument('--ws', default=os.path.join(os.path.expanduser('~'), 'AUSPAC_devws'))
a = ap.parse_args()
pp = os.path.join(a.ws, L.PIN_REL)
mi = os.path.join(a.ws, 'auspac', 'simulation', 'estimation', 'consumption', 'model.inc')
pin = L.rd(pp)
pred = {ln.split(' =  ')[0]: ln for ln in pin.splitlines() if ln.startswith('AU_BS_')}
assert sorted(pred) == sorted(L.PIN_ORDER), 'bv_pin_recut: the workspace pin does not carry the ten laws'
got = {}
for n, rhs in re.findall(r'(?m)^\s*(AU_BS_\w+) = ([^\n]*);\s*$', L.rd(mi)):
    if n in pred:
        assert n not in got, 'bv_pin_recut: %s appears twice in %s' % (n, mi)
        got[n] = '%s =  %s;' % (n, rhs)
missing = [n for n in L.PIN_ORDER if n not in got]
if missing:
    print('PIN RECUT: STOP (the pilot model.inc lacks %s)' % missing)
    sys.exit(1)
diff = [n for n in L.PIN_ORDER if got[n] != pred[n]]
if not diff:
    print('PIN RECUT: NOT NEEDED (the ten predicted laws are the ones the pilot printed)')
    sys.exit(0)
bad = []
for n in diff:
    r1 = pred[n].split(' =  ', 1)[1][:-1]
    r2 = got[n].split(' =  ', 1)[1][:-1]
    same = L.same_law(r1, r2)
    print('  %s\n    predicted %s\n    printed   %s\n    -> %s' % (n, r1, r2, 'the same law (form only)' if same else 'A DIFFERENT LAW'))
    if not same:
        bad.append(n)
if bad:
    print('PIN RECUT: STOP (%s: the pilot printed a law numerically different from the regenerated core)' % ', '.join(bad))
    sys.exit(1)
for n in diff:
    assert pin.count(pred[n] + '\n') == 1
    pin = pin.replace(pred[n] + '\n', got[n] + '\n')
pin = pin.replace('# PIN-CLASS: ADJUDICATED\n', '# ROW BV2: %d law(s) re-cut from the pilot\'s print form (tools/bv_pin_recut.py; numerically the predicted laws)\n'
                  '# PIN-CLASS: ADJUDICATED\n' % len(diff), 1)
L.wr(pp, pin)
print('PIN RECUT: DONE (%d form-only differences: %s)' % (len(diff), ', '.join(diff)))

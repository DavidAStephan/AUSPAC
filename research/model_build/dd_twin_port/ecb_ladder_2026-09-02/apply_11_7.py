#!/usr/bin/env python3
"""apply_11_7.py -- ledger row 11.7: P5's fifth conjunct tests PARITY TO HEAD inside a control
whose own stated invariant is ENTRY == EXIT (2026-09-13, register §1.-414).

⚠ SEQUENCING, STATED SO IT CAN BE CHECKED. Row 8.1 was REVERTED FIRST, on clause 3', and verified
bit-identical to HEAD, BEFORE this script was applied. This repair therefore cannot have rescued
the stage that exposed it -- "widening a guard to make a stage pass is §4's forbidden move even
when the guard is wrong" (§1.-374), and the revert is in the register above this row.

THE DEFECT. `class_table_probe.m`'s P5 says of itself: "P5's INVARIANT is that THIS PROBE MOVES
NOTHING -- entry == exit". Four of its five conjuncts test exactly that. The fifth,
`isempty(strtrim(legExit))`, demands that `equivalence_legs.csv` / `biphasic_legs.csv` be CLEAN
RELATIVE TO HEAD -- a statement about the WORKING TREE, not about this probe.

Those two csvs are rewritten by the shock battery and the equivalence battery, which run EARLIER in
`run_step.sh`. So on any battery carrying a live `.mod` change that moves a scored leg, conjunct 5
reads 0 and P5 FAILS **by construction**, tripping clause 4 ("any control fails => STOP").
⇒ **it fires on every Phase 8-11 row there will ever be**, which is the whole remaining programme.

MEASURED, and PRE-EXISTING rather than new: the archived L51A class table (row 8.1 attempt 1,
2026-09-12) prints `P5 FAIL` with `mod_sha1 entry=894f2b2de17b exit=894f2b2de17b` -- entry EQUALS
exit, the invariant HOLDS -- and `untouched (0 of 145 legs move): 0`. The same on L70A. It was never
adjudicated only because attempt 1 reverted on other clauses and attempt 2's table aborted before
reaching P5.

⭐ THIS IS ROW 7.4's DEFECT ONE CONJUNCT OVER. Row 7.4 removed a frozen model hash from this very
control because it "turned 'the probe is clean' into 'the model has not changed since 2026-09-07',
which is a DIFFERENT CLAIM and one no probe should make". Conjunct 5 turns "the probe moved
nothing" into "the model has not moved from HEAD" -- the same category error, in the same control,
surviving the same repair.

THE FIX, in row 7.4's own form: the INVARIANT is asserted, the tree state is PRINTED as provenance.
  - conjunct 5 leaves `p5_pass`;
  - conjunct 4 (`legEntry == legExit`), which is the real invariant and was computed but NEVER
    PRINTED, is now printed -- a control should print what it tests;
  - the working-tree state is printed beside it, labelled as tree state.

CONTROL (MATLAB-free, after the edit): `p5_pass` must still contain the four invariant conjuncts,
must NOT contain `isempty(strtrim(legExit))`, and the report must print both the invariant and the
tree-state line.
"""
import os, sys, re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
F = os.path.join(ROOT, 'dd_twin', 'probes', 'class_table_probe.m')

OLD_PASS = """p5_pass = strcmp(shaEntry, shaExit) && ...
          isempty(strtrim(dynstat)) && strcmp(strtrim(pinEntry), strtrim(pinExit)) && ...
          strcmp(strtrim(legEntry), strtrim(legExit)) && isempty(strtrim(legExit));"""

NEW_PASS = """% ⭐⭐⭐ ROW 11.7 (2026-09-13, register §1.-414): THE FIFTH CONJUNCT IS GONE FROM THE VERDICT.
% `isempty(strtrim(legExit))` demanded that equivalence_legs.csv / biphasic_legs.csv be CLEAN
% RELATIVE TO HEAD. That is a statement about the WORKING TREE, not about this probe, and those two
% csvs are rewritten by the shock and equivalence batteries EARLIER in run_step.sh -- so on any
% battery carrying a live .mod change that moves a scored leg it read 0 and P5 FAILED BY
% CONSTRUCTION, tripping clause 4 on every Phase 8-11 row there will ever be. Measured on the
% archived L51A and L70A tables: entry == exit (the invariant HELD) while conjunct 5 read 0.
% ⛔ THIS IS ROW 7.4's DEFECT ONE CONJUNCT OVER -- that row removed a frozen model hash from this
%    same control because it "turned 'the probe is clean' into 'the model has not changed since
%    2026-09-07', which is a DIFFERENT CLAIM and one no probe should make".
% ⇒ row 7.4's own remedy: the INVARIANT is asserted, the tree state is PRINTED as provenance.
p5_pass = strcmp(shaEntry, shaExit) && ...
          isempty(strtrim(dynstat)) && strcmp(strtrim(pinEntry), strtrim(pinExit)) && ...
          strcmp(strtrim(legEntry), strtrim(legExit));"""

OLD_PRINT = """frep('   equivalence_legs.csv/biphasic_legs.csv untouched (0 of 145 legs move): %d\\n\\n', isempty(strtrim(legExit)));"""

NEW_PRINT = """% ROW 11.7: print what is TESTED (the invariant, computed since row 5.2 but never printed) ...
frep('   equivalence_legs.csv/biphasic_legs.csv UNCHANGED BY THIS PROBE (entry==exit, THE INVARIANT): %d\\n', ...
     strcmp(strtrim(legEntry), strtrim(legExit)));
% ... and print the working-tree state BESIDE it, labelled, as provenance and NOT as a verdict: a
% live .mod row legitimately moves scored legs, and that is not this probe's business.
frep('   [tree state, PRINTED not walled] those csvs clean vs HEAD: %d (0 is EXPECTED while a live\\n', isempty(strtrim(legExit)));
frep('      .mod row is on the tree -- the shock/equivalence batteries rewrote them earlier in the battery)\\n\\n');"""


def main():
    with open(F, encoding='utf-8') as h:
        t = h.read()
    assert t.count(OLD_PASS) == 1, 'apply_11_7: p5_pass expression found %d times' % t.count(OLD_PASS)
    assert t.count(OLD_PRINT) == 1, 'apply_11_7: P5 print found %d times' % t.count(OLD_PRINT)
    if '--check' in sys.argv:
        print('apply_11_7 --check: both anchors unique -- ready')
        return
    t = t.replace(OLD_PASS, NEW_PASS).replace(OLD_PRINT, NEW_PRINT)
    # ---- control
    m = re.search(r'^p5_pass = .*?;$', t, re.M | re.S)
    expr = m.group(0)
    c = {
        'invariant: sha entry==exit': 'strcmp(shaEntry, shaExit)' in expr,
        'invariant: dynare clean': 'isempty(strtrim(dynstat))' in expr,
        'invariant: pins entry==exit': 'strcmp(strtrim(pinEntry), strtrim(pinExit))' in expr,
        'invariant: csvs entry==exit': 'strcmp(strtrim(legEntry), strtrim(legExit))' in expr,
        'REMOVED: parity-to-HEAD': 'isempty(strtrim(legExit))' not in expr,
        'prints the invariant': 'THE INVARIANT' in t,
        'prints tree state, labelled': '[tree state, PRINTED not walled]' in t,
    }
    for k, v in c.items():
        print('CONTROL %-32s %s' % (k, 'PASS' if v else 'FAIL'))
    assert all(c.values()), 'apply_11_7: control FAILED -- nothing written'
    with open(F, 'w', encoding='utf-8') as h:
        h.write(t)
    print('apply_11_7: wrote %s' % F)


if __name__ == '__main__':
    main()

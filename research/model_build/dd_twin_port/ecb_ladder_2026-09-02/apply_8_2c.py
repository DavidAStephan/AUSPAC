#!/usr/bin/env python3
"""apply_8_2c.py -- ROW 8.2, part c: teach check_mce_form.py's form patterns the NEW backward law.

THE SAME INTERACTION AS PART b, ONE INSTRUMENT OVER. `check_mce_form.py` decides which of two forms
the on-disk joint carries by matching the LEFT of the `AU_I10Y_GAP` line -- `(1/H)*(` is Form-A (the
forward EH average) and `au_i10y_i0*AU_I_GAP` is fin-OFF (the backward law). Row 8.2 changes what the
BACKWARD law IS -- `AU_I10Y_GAP = AU_PV_I [+AU_TP_GAP] + res_AU_I10Y` -- so neither pattern matched
and the checker reported

    S1 FAIL: neither known AU_I10Y_GAP form matched -- the block shape has moved.

carrying S2 with it and failing the hybrid exhibit's C-H7 control (which exists so this checker's S4
leg cannot SKIP silently).

⭐ THE CHECKER WAS RIGHT TO SAY SO. The shape HAS moved, and "UNKNOWN" is the honest answer to a shape
it has never seen. What it needs is the new shape registered -- not a widened test.
⇒ `FIN_OFF_PAT` gains the row-8.2 left-hand side. **It is still the fin-OFF form**: fin-OFF means the
BACKWARD law as opposed to Form-A's forward average, and row 8.2 changes the backward law's content,
not its role. Form-A's pattern, the declared-form logic, S2-S5 and every threshold are untouched.

CONTROL (MATLAB-free, after the edit): the derived form must read fin-OFF for BOTH backward shapes
(row 8.2's and the pre-8.2 one, each with and without row 7.6's premium), Form-A for the forward
average -- checked FIRST so it can never be shadowed -- and UNKNOWN for an unrelated line.
"""
import os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
F = os.path.join(ROOT, 'dd_twin', 'aux', 'check_mce_form.py')

OLD = "FIN_OFF_PAT = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*au_i10y_i0\\*AU_I_GAP', re.M)"
NEW = ("# ⭐⭐⭐ ROW 8.2 (2026-09-13, register §1.-416): the BACKWARD law's left-hand side is now EITHER the\n"
       "# retired perceived-AR weights OR `AU_PV_I`, the belief-core VAR-PV literal that replaced them.\n"
       "# fin-OFF means THE BACKWARD LAW, as opposed to Form-A's forward EH average; row 8.2 changes that\n"
       "# law's CONTENT, not its ROLE, so the form name is unchanged and only the pattern grows. Before\n"
       "# this the checker read UNKNOWN and said so honestly -- 'the block shape has moved' -- which is\n"
       "# the right answer to a shape it had never been shown, and carried S2 and the HY exhibit's C-H7.\n"
       "FIN_OFF_PAT = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*(au_i10y_i0\\*AU_I_GAP|AU_PV_I\\b)', re.M)")


def main():
    t = open(F, encoding='utf-8').read()
    assert t.count(OLD) == 1, 'apply_8_2c: FIN_OFF_PAT found %d times, expected 1' % t.count(OLD)
    if '--check' in sys.argv:
        print('apply_8_2c --check: anchor unique -- ready')
        return
    t = t.replace(OLD, NEW)

    # ---- control: replicate derive_disk_form exactly, with the NEW pattern
    form_a = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*\(1/\d+\)\*\(', re.M)
    fin_off = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*(au_i10y_i0\*AU_I_GAP|AU_PV_I\b)', re.M)

    def derive(s):
        if form_a.search(s):
            return 'Form-A'
        if fin_off.search(s):
            return 'fin-OFF'
        return 'UNKNOWN'

    cases = [
        ('row 8.2 backward, with premium', '\tAU_I10Y_GAP =AU_PV_I+AU_TP_GAP+res_AU_I10Y;', 'fin-OFF'),
        ('row 8.2 backward, without',      '\tAU_I10Y_GAP =AU_PV_I+res_AU_I10Y;', 'fin-OFF'),
        ('pre-8.2 backward, with premium', '\tAU_I10Y_GAP =au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+AU_TP_GAP+res_AU_I10Y;', 'fin-OFF'),
        ('pre-8.2 backward, without',      '\tAU_I10Y_GAP =au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+res_AU_I10Y;', 'fin-OFF'),
        ('Form-A forward average',         '\tAU_I10Y_GAP =  (1/40)*(AU_I_GAP+AU_I_GAP(+1))+AU_TP_GAP+res_AU_I10Y;', 'Form-A'),
        ('an unrelated law',               '\tAU_RKB_GAP =au_rkb_i10y*AU_I10Y_GAP+res_AU_RKB;', 'UNKNOWN'),
        ('a look-alike that is NOT it',    '\tAU_I10Y_GAP =AU_PV_I_UIP+res_AU_I10Y;', 'UNKNOWN'),
    ]
    ok = True
    for lab, line, want in cases:
        got = derive(line)
        print('CONTROL %-34s -> %-8s want %-8s %s' % (lab, got, want, 'PASS' if got == want else 'FAIL'))
        ok = ok and got == want
    assert ok, 'apply_8_2c: control FAILED -- nothing written'
    open(F, 'w', encoding='utf-8').write(t)
    print('apply_8_2c: wrote %s' % F)


if __name__ == '__main__':
    main()

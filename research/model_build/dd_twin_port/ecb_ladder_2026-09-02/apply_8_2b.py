#!/usr/bin/env python3
"""apply_8_2b.py -- ROW 8.2, part b: teach build_joint_mce's Form-A rewrite the NEW backward law.

THE INTERACTION, and it is specification rather than plumbing. `build_joint_mce` builds the HY and
MCE variants by REPLACING the backward `AU_I10Y_GAP` law with the model-consistent 40-quarter EH
average of `AU_I_GAP(+h)` -- driver §3's table, "Form A, FIN". Its anchor regex matches the
PERCEIVED-AR backward law. Row 8.2 replaces that law with `AU_I10Y_GAP = AU_PV_I + AU_TP_GAP +
res_AU_I10Y`, so the regex found 0 and the generator ASSERTED:

    build_joint_mce: expected exactly one perceived-law AU_I10Y_GAP equation, found 0 -- the block
    shape has moved

⭐ THAT ASSERT IS THE DESIGN WORKING. Row 7.6's ledger note records it: the Form-A rewrite "ASSERTED
rather than mis-rewriting when the anchor moved". A silent miss here would leave the forward regimes
on the BACKWARD law while every report said otherwise.

THE FIX is to widen the ANCHOR only. The REPLACEMENT is untouched: under HY/MCE the long rate is the
forward EH average whatever the backward law happens to be, which is exactly driver §3's table --
R0 gets the belief-core PV (this row), HY/MCE get Form A. Production does the same thing with its
`@#if PVMODE_i == 0` branches (au_pac.mod:2821-2830).

⚠ DISCLOSED CONSEQUENCE, not hidden: under HY/MCE the `AU_PV_I` equation is still present but NOTHING
READS IT, because its only reader (the backward AU_I10Y_GAP law) has been rewritten. That mirrors
production, where the VAR literal is not even emitted under the forward branch. The dead-name and
zero-loaded guards are left to say so rather than being pre-empted here.

CONTROL (MATLAB-free, after the edit): the new pattern must match the ROW-8.2 law, must STILL match
both pre-8.2 shapes (with and without the row-7.6 premium), and must NOT match the forward EH form
it writes -- otherwise a second pass would rewrite its own output.
"""
import os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
F = os.path.join(ROOT, 'dd_twin', 'model', 'build_joint_mce.m')

OLD = """    pat = ['^\\s*AU_I10Y_GAP\\s*=\\s*au_i10y_i0\\*AU_I_GAP\\+au_i10y_i1\\*AU_I_GAP\\(-1\\)' ...
           '(\\+AU_TP_GAP)?\\+res_AU_I10Y;\\s*$'];"""

NEW = """    % ⭐⭐⭐ ROW 8.2 (2026-09-13, register §1.-416): the anchor accepts the BELIEF-CORE PV law too.
    % Form A replaces whatever the BACKWARD law is with the forward 40-quarter EH average (driver §3's
    % table: R0 gets the belief-core PV, HY/MCE get Form A), so only the ANCHOR moves -- the
    % REPLACEMENT below is untouched. Row 8.2 turns the backward law into `AU_I10Y_GAP = AU_PV_I
    % [+AU_TP_GAP] + res_AU_I10Y`, and without this the generator asserted "found 0 -- the block shape
    % has moved", which is row 7.6's design working (it asserts rather than mis-rewriting).
    % ⚠ Under HY/MCE the AU_PV_I equation then has NO READER; production does not even emit its VAR
    % literal under the forward branch (au_pac.mod:2821-2830, `@#if PVMODE_i == 0`). Disclosed, and
    % left to the dead-name / zero-loaded guards to report rather than pre-empted here.
    pat = ['^\\s*AU_I10Y_GAP\\s*=\\s*(au_i10y_i0\\*AU_I_GAP\\+au_i10y_i1\\*AU_I_GAP\\(-1\\)|AU_PV_I)' ...
           '(\\+AU_TP_GAP)?\\+res_AU_I10Y;\\s*$'];"""


def main():
    t = open(F, encoding='utf-8').read()
    assert t.count(OLD) == 1, 'apply_8_2b: anchor found %d times, expected 1' % t.count(OLD)
    if '--check' in sys.argv:
        print('apply_8_2b --check: anchor unique -- ready')
        return
    t = t.replace(OLD, NEW)

    # ---- control: exercise the NEW pattern exactly as MATLAB will
    pat = (r'^\s*AU_I10Y_GAP\s*=\s*(au_i10y_i0\*AU_I_GAP\+au_i10y_i1\*AU_I_GAP\(-1\)|AU_PV_I)'
           r'(\+AU_TP_GAP)?\+res_AU_I10Y;\s*$')
    cases = [
        ('row 8.2, with the 7.6 premium', '\tAU_I10Y_GAP =AU_PV_I+AU_TP_GAP+res_AU_I10Y;', True),
        ('row 8.2, without it',            '\tAU_I10Y_GAP =AU_PV_I+res_AU_I10Y;', True),
        ('pre-8.2 with the premium',       '\tAU_I10Y_GAP =au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+AU_TP_GAP+res_AU_I10Y;', True),
        ('pre-8.2 without it',             '\tAU_I10Y_GAP =au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+res_AU_I10Y;', True),
        ('the FORWARD form it writes',     '\tAU_I10Y_GAP =  (1/40)*(AU_I_GAP+AU_I_GAP(+1))+AU_TP_GAP+res_AU_I10Y;', False),
        ('a different endogenous',         '\tAU_RKB_GAP =AU_PV_I+res_AU_I10Y;', False),
    ]
    ok = True
    for lab, line, want in cases:
        got = re.match(pat, line) is not None
        print('CONTROL %-32s match=%-5s want=%-5s %s' % (lab, got, want, 'PASS' if got == want else 'FAIL'))
        ok = ok and got == want
    assert ok, 'apply_8_2b: control FAILED -- nothing written'
    open(F, 'w', encoding='utf-8').write(t)
    print('apply_8_2b: wrote %s' % F)


if __name__ == '__main__':
    main()

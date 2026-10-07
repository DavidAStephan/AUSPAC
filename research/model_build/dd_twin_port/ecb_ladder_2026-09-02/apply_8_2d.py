#!/usr/bin/env python3
"""apply_8_2d.py -- ROW 8.2, part d: two FALSIFIABLE PROSE CLAIMS, adjudicated against the model.

Check T failed the row and named three claims. Both corrections below are what the MODEL says, read
from the generated files, not what the comments asserted.

(1) `build_joint_mce.m` -- MY OWN COMMENT, WRITTEN IN PART b, AND IT OVER-CLAIMED.
    I wrote: "Under HY/MCE the AU_PV_I equation then has NO READER". MEASURED:
      consumption_joint_hyb.mod  -- AU_PV_I declared and defined, NO reader  (Form-A rewrote the law)
      consumption_joint_mce.mod  -- `AU_I10Y_GAP = AU_PV_I+AU_TP_GAP+res_AU_I10Y;` -- IT IS READ
    The MCE file of record is built fin-OFF (FIN_DEFAULT = false; Check MF confirms "on-disk form
    (fin-OFF)"), and the Form-A rewrite runs ONLY when fin is on. So the claim is true of the HYBRID
    build and of any fin-ON build, and FALSE of the shipped MCE file. ⇒ narrowed to what is true.

(2) `financial.mod` -- a comment that ROW 7.6 SUPERSEDED and nobody corrected.
    It reads "STILL NOT WIRED: AU_TP_GAP / AU_CP_GAP into AU_I10Y_GAP", three lines above a law that
    now reads `AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res_AU_I10Y`. Row 7.6 wired AU_TP_GAP on
    2026-09-12. `AU_CP_GAP` is still absent (foreign, disclosed), so only half the claim was stale --
    which is why it is REWRITTEN rather than deleted.

CONTROL: each anchor unique; after the edit neither old sentence survives anywhere, and the two new
ones are present exactly once.
"""
import os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
BJM = os.path.join(ROOT, 'auspac', 'model', 'build_joint_mce.m')
FMOD = os.path.join(ROOT, 'auspac', 'blocks', 'financial.mod')

OLD_1 = """    % ⚠ Under HY/MCE the AU_PV_I equation then has NO READER; production does not even emit its VAR
    % literal under the forward branch (au_pac.mod:2821-2830, `@#if PVMODE_i == 0`). Disclosed, and
    % left to the dead-name / zero-loaded guards to report rather than pre-empted here."""
NEW_1 = """    % ⚠ NARROWED 2026-09-13 AFTER CHECK T FAILED THIS VERY COMMENT. [superseded] "Under HY/MCE the
    % AU_PV_I equation then has NO READER" -- that OVER-CLAIMED, and the generated files say so:
    % consumption_joint_hyb.mod declares and defines AU_PV_I with NO reader (this rewrite removed it),
    % while consumption_joint_mce.mod still carries `AU_I10Y_GAP = AU_PV_I+AU_TP_GAP+res_AU_I10Y;`.
    % The reason is that the MCE file of record is built FIN-OFF (FIN_DEFAULT = false; Check MF reports
    % "on-disk form (fin-OFF)") and this rewrite runs ONLY when fin is on.
    % ⇒ TRUE CLAIM: in any FIN-ON build -- which is the HY exhibit's -- AU_PV_I loses its only reader.
    % Production goes further and does not emit the VAR literal at all under its forward branch
    % (au_pac.mod:2821-2830, `@#if PVMODE_i == 0`). Left to the dead-name / zero-loaded guards to
    % report rather than pre-empted here."""

OLD_2 = """  // STILL NOT WIRED: AU_TP_GAP / AU_CP_GAP into AU_I10Y_GAP (filed; would double-count res_AU_I10Y,
  // which inverts to exactly tp + cp_gap). The R-B3(a) forward branch stays OFF (build_joint_mce.m,
  // FIN_DEFAULT = false)."""
NEW_2 = """  // ⭐ CORRECTED 2026-09-13 (row 8.2, after Check T failed this claim). [superseded] "STILL NOT
  // WIRED: AU_TP_GAP / AU_CP_GAP into AU_I10Y_GAP" -- HALF of that is now false: ROW 7.6 (2026-09-12)
  // wired AU_TP_GAP, and the law three lines below reads `AU_PV_I + AU_TP_GAP + res_AU_I10Y`, which is
  // production's own `i_10y = pv_i + tp + cp_gap` (au_pac.mod:1263) minus the foreign half.
  // STILL NOT WIRED, and the reason is unchanged: AU_CP_GAP, which the auspac does not carry (foreign,
  // disclosed). The R-B3(a) forward branch stays OFF (build_joint_mce.m, FIN_DEFAULT = false)."""


def main():
    b = open(BJM, encoding='utf-8').read()
    f = open(FMOD, encoding='utf-8').read()
    assert b.count(OLD_1) == 1, 'apply_8_2d: claim (1) found %d times' % b.count(OLD_1)
    assert f.count(OLD_2) == 1, 'apply_8_2d: claim (2) found %d times' % f.count(OLD_2)
    if '--check' in sys.argv:
        print('apply_8_2d --check: both anchors unique -- ready')
        return
    b, f = b.replace(OLD_1, NEW_1), f.replace(OLD_2, NEW_2)
    c = {
        'old claim (1) gone': 'the AU_PV_I equation then has NO READER; production' not in b,
        'old claim (2) gone': 'STILL NOT WIRED: AU_TP_GAP / AU_CP_GAP into AU_I10Y_GAP (filed' not in f,
        'new (1) present once': b.count('TRUE CLAIM: in any FIN-ON build') == 1,
        'new (2) present once': f.count('STILL NOT WIRED, and the reason is unchanged: AU_CP_GAP') == 1,
    }
    for k, v in c.items():
        print('CONTROL %-24s %s' % (k, 'PASS' if v else 'FAIL'))
    assert all(c.values()), 'apply_8_2d: control FAILED -- nothing written'
    open(BJM, 'w', encoding='utf-8').write(b)
    open(FMOD, 'w', encoding='utf-8').write(f)
    print('apply_8_2d: wrote both files')


if __name__ == '__main__':
    main()

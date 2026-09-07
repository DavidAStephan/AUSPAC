#!/usr/bin/env python3
"""check_mce_form.py -- Check MF (MCE form), ladder row 4a-B7. STAGE_SPEC_4A_B4B_B7.md E9.

WHY THIS EXISTS. build_joint_mce.m's FIN_DEFAULT is false: the PF-of-record consumption_joint_
mce.mod is the fin-OFF (perceived-law backward) form. Two producers -- rb3a_probe.m:52 and
rb3a_termcond_probe.m:16 -- call build_joint_mce(struct('fin', true)) to build Form A (the
40-quarter forward EH average) and, before row 4a-B7's E8 fix, rb3a_probe.m did not restore the
default on its non-error path. The tracked .mod is NOT in the sealed parity manifest
(dd_twin/parity/frozen_parity_record/MANIFEST.txt) and no file under dd_twin/aux/ hashes it, so
nothing was watching which form sat on disk. Check MF is that guard.

S1 (derived vs declared) -- the on-disk form is derived from the .mod's own single
    `^\\s*AU_I10Y_GAP\\s*=` line (classifyMceForm's idiom, dd_twin/probes/pf_gn_wedge_probe.m:996,
    transcribed here MATLAB-free). The DECLARED form of record is derived by READING
    `FIN_DEFAULT = (true|false);` out of build_joint_mce.m:62 -- never typed. Disagreement FAILS,
    naming the producer that writes the other form.
S2 (the stamp) -- the gitignored sidecar dd_twin/model/consumption_joint_mce.PRODUCER.txt,
    written by build_joint_mce.m beside its fwrite (one line: PRODUCER/FORM/SOURCE/ANCHOR/built).
    Present and disagreeing with the derived on-disk form is a mis-stamp: FAIL. Absent: WARN,
    never FAIL -- a clean checkout has no sidecar and S1 is correct without it (the T1 clean-
    clone leg must stay green).
S3 -- informational: this file's git hash-object vs HEAD's blob hash.

MATLAB-free. Exits 0 on PASS/WARN, 1 on FAIL.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
MOD = os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint_mce.mod')
BUILDER = os.path.join(REPO, 'dd_twin', 'model', 'build_joint_mce.m')
SIDECAR = os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint_mce.PRODUCER.txt')

FORM_A_PAT = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*\(1/\d+\)\*\(', re.M)
FIN_OFF_PAT = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*au_i10y_i0\*AU_I_GAP', re.M)
ANCHOR_LINE_PAT = re.compile(r'^\s*AU_I10Y_GAP\s*=.*$', re.M)
FIN_DEFAULT_PAT = re.compile(r'FIN_DEFAULT\s*=\s*(true|false)\s*;')

# ROW 4c-H1 (register, additive S4): the HYBRID generator mode's own output. Fires ONLY if
# this file exists -- a clean checkout has none, and S1/S2/S3 above stand alone exactly as
# before. HYB_SIDECAR is the gitignored sidecar beside it (E9), same idiom as SIDECAR/S2.
HYB = os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint_hyb.mod')
HYB_SIDECAR = os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint_hyb.PRODUCER.txt')
PE_MCE_PAT = re.compile(r'PE_MCE_')


def derive_disk_form(txt):
    if FORM_A_PAT.search(txt):
        return 'Form-A'
    if FIN_OFF_PAT.search(txt):
        return 'fin-OFF'
    return 'UNKNOWN'


def derive_declared_form():
    txt = open(BUILDER, encoding='utf-8').read()
    m = FIN_DEFAULT_PAT.search(txt)
    assert m, ('check_mce_form: FIN_DEFAULT assignment not found in build_joint_mce.m -- '
               'the source has moved, fix the regex before trusting this guard again.')
    return 'fin-OFF' if m.group(1) == 'false' else 'Form-A'


def git_hash_object(path):
    try:
        out = subprocess.run(['git', 'hash-object', path], cwd=REPO,
                              capture_output=True, text=True, check=True)
        return out.stdout.strip()
    except Exception as e:
        return f'<error: {e}>'


def git_head_hash(relpath):
    try:
        out = subprocess.run(['git', 'rev-parse', f'HEAD:{relpath}'], cwd=REPO,
                              capture_output=True, text=True, check=True)
        return out.stdout.strip()
    except Exception as e:
        return f'<error: {e}>'


def main():
    fail = False
    reasons = []

    print('CHECK MF -- consumption_joint_mce.mod FORM guard (row 4a-B7)')
    if not os.path.isfile(MOD):
        print(f'CHECK MF (MCE form): FAIL — {MOD} does not exist (run build_joint_mce first)')
        return 1

    txt = open(MOD, encoding='utf-8').read()
    disk_form = derive_disk_form(txt)
    declared_form = derive_declared_form()
    line_m = ANCHOR_LINE_PAT.search(txt)

    print(f"  on-disk AU_I10Y_GAP line : {line_m.group(0).strip() if line_m else '(not found)'}")
    print(f"  derived on-disk form     : {disk_form}")
    print(f"  declared form of record  : {declared_form} "
          f"(FIN_DEFAULT in build_joint_mce.m:62, read by regex, never typed)")

    # S1
    if disk_form == 'UNKNOWN':
        fail = True
        reasons.append('S1 FAIL: neither known AU_I10Y_GAP form matched -- the block shape has moved.')
        print(f"  ! {reasons[-1]}")
    elif disk_form != declared_form:
        fail = True
        other_producer = 'rb3a_probe.m:52' if disk_form == 'Form-A' else 'rb3a_termcond_probe.m:16'
        reasons.append(
            f"S1 FAIL: on-disk form ({disk_form}) != declared form of record ({declared_form}); "
            f"the producer that writes {disk_form} is {other_producer}.")
        print(f"  ! {reasons[-1]}")
    else:
        print(f"  + S1 PASS: on-disk form matches the declared form of record ({disk_form})")

    # S2
    if os.path.isfile(SIDECAR):
        stxt = open(SIDECAR, encoding='utf-8').read().strip()
        m2 = re.search(r'FORM\s+(\S+)', stxt)
        stamped_form = m2.group(1) if m2 else None
        print(f"  sidecar present          : {stxt}")
        if stamped_form != disk_form:
            fail = True
            reasons.append(f"S2 FAIL: sidecar FORM={stamped_form} disagrees with the derived "
                            f"on-disk form {disk_form} -- mis-stamp.")
            print(f"  ! {reasons[-1]}")
        else:
            print(f"  + S2 PASS: sidecar FORM matches the derived on-disk form")
    else:
        print(f"  ~ S2 WARN: no sidecar at {os.path.relpath(SIDECAR, REPO)} "
              f"(a clean checkout has none; S1 stands alone)")

    # S3 (informational)
    disk_hash = git_hash_object(MOD)
    head_hash = git_head_hash(os.path.relpath(MOD, REPO))
    print(f"  S3 (informational) git hash-object : {disk_hash}")
    print(f"  S3 (informational) HEAD blob hash  : {head_hash}")


    # S4 (row 4c-H1, ADDITIVE ONLY) -- the HYBRID generator's own form guard. Fires only if
    # consumption_joint_hyb.mod exists. Deliberately does NOT touch `fail` / `verdict` above:
    # Check MF's verdict is on consumption_joint_mce.mod, the file of record, and this stage's
    # spec is explicit that S1/S2/S3 and the final verdict line stay untouched. S4 prints its
    # own PASS/FAIL/SKIPPED line as a separate, additive statement.
    print()
    if os.path.isfile(HYB):
        print('S4 (row 4c-H1, additive) -- consumption_joint_hyb.mod HYBRID form guard:')
        htxt = open(HYB, encoding='utf-8').read()
        s4_fail = False
        s4_reasons = []
        hline_m = ANCHOR_LINE_PAT.search(htxt)
        print(f"  on-disk AU_I10Y_GAP line : {hline_m.group(0).strip() if hline_m else '(not found)'}")
        if FORM_A_PAT.search(htxt):
            print('  + S4a PASS: AU_I10Y_GAP matches FORM_A_PAT (the Form-A EH average)')
        else:
            s4_fail = True
            s4_reasons.append('S4a FAIL: AU_I10Y_GAP does not match FORM_A_PAT.')
            print(f"  ! {s4_reasons[-1]}")
        if PE_MCE_PAT.search(htxt):
            s4_fail = True
            s4_reasons.append('S4b FAIL: a PE_MCE_ token is present -- the m=1 PAC rewrite was NOT skipped.')
            print(f"  ! {s4_reasons[-1]}")
        else:
            print('  + S4b PASS: no PE_MCE_ token (the m=1 PAC rewrite was correctly skipped)')
        if os.path.isfile(HYB_SIDECAR):
            hstxt = open(HYB_SIDECAR, encoding='utf-8').read().strip()
            print(f"  sidecar present          : {hstxt}")
            if 'FORM Hybrid' in hstxt:
                print('  + S4c PASS: sidecar reads FORM Hybrid')
            else:
                s4_fail = True
                s4_reasons.append(f"S4c FAIL: sidecar does not read FORM Hybrid ({hstxt}).")
                print(f"  ! {s4_reasons[-1]}")
        else:
            print(f"  ~ S4c WARN: no sidecar at {os.path.relpath(HYB_SIDECAR, REPO)} "
                  f"(a clean checkout has none; S4a/S4b stand alone)")
        s4_verdict = 'FAIL' if s4_fail else 'PASS'
        s4_state = s4_verdict
        if s4_fail:
            fail = True
            reasons.append('S4 hybrid FAIL: ' + '; '.join(s4_reasons))
        if s4_reasons:
            print(f"S4 (hybrid form guard): {s4_verdict} \u2014 {'; '.join(s4_reasons)}")
        else:
            print(f"S4 (hybrid form guard): {s4_verdict} \u2014 consumption_joint_hyb.mod is "
                  f"Form-A + PAC-rewrite-free, ADDITIVE ONLY (does not affect Check MF's verdict below)")
    else:
        print('S4 (row 4c-H1, additive): SKIPPED -- consumption_joint_hyb.mod does not exist '
              '(a clean checkout, or before this stage builds one)')
        s4_state = 'SKIPPED'   # ROW 4c-H3 (E5a): SKIPPED stays exit 0 -- the T1 clean-clone leg
                               # must stay green (S2's precedent).

    verdict = 'FAIL' if fail else 'PASS'
    print()
    if reasons:
        print(f"CHECK MF (MCE form): {verdict} — {'; '.join(reasons)} [S4 hybrid: {s4_state}]")
    else:
        print(f"CHECK MF (MCE form): {verdict} — on-disk form ({disk_form}) matches the "
              f"declared form of record [S4 hybrid: {s4_state}]")
    return 1 if fail else 0


if __name__ == '__main__':
    sys.exit(main())

#!/usr/bin/env python3
"""check_mce_form.py -- Check MF (MCE form), ladder row 4a-B7. STAGE_SPEC_4A_B4B_B7.md E9.

WHY THIS EXISTS. build_joint_mce.m's FIN_DEFAULT is false: the PF-of-record consumption_joint_
mce.mod is the fin-OFF (perceived-law backward) form. Two producers -- rb3a_probe.m:52 and
rb3a_termcond_probe.m:16 -- call build_joint_mce(struct('fin', true)) to build Form A (the
40-quarter forward EH average) and, before row 4a-B7's E8 fix, rb3a_probe.m did not restore the
default on its non-error path. The tracked .mod is NOT in the sealed parity manifest
(auspac/parity/frozen_parity_record/MANIFEST.txt) and no file under auspac/aux/ hashes it, so
nothing was watching which form sat on disk. Check MF is that guard.

S1 (derived vs declared) -- the on-disk form is derived from the .mod's own single
    `^\\s*AU_I10Y_GAP\\s*=` line (classifyMceForm's idiom, auspac/probes/pf_gn_wedge_probe.m:996,
    transcribed here MATLAB-free). The DECLARED form of record is derived by READING
    `FIN_DEFAULT = (true|false);` out of build_joint_mce.m:62 -- never typed. Disagreement FAILS,
    naming the producer that writes the other form.
S2 (the stamp) -- the gitignored sidecar auspac/model/consumption_joint_mce.PRODUCER.txt,
    written by build_joint_mce.m beside its fwrite (one line: PRODUCER/FORM/SOURCE/ANCHOR/built).
    Present and disagreeing with the derived on-disk form is a mis-stamp: FAIL. Absent: WARN,
    never FAIL -- a clean checkout has no sidecar and S1 is correct without it (the T1 clean-
    clone leg must stay green).
S3 -- informational: this file's git hash-object vs HEAD's blob hash.
S4 (row 4c-H1) -- the same form guard for consumption_joint_hyb.mod, when it exists.
S5 (row 5.6f) -- pf_termpe.m's DERIVED half-life prose. Every number in its corrected
    paragraph (band, host count, beta, the extreme hosts and their ec, the 20- and
    40-quarter survivals, the all-ten band and its non-host count, the ec a 14-quarter
    half-life would need) is
    RE-DERIVED from the generated .mod's own PE_MCE_ recursion lines + auspac_model_object.json
    and compared AT THE PROSE'S OWN PRECISION. Nothing is typed twice -- a constant here
    would pass by construction. Phase 6 re-estimates those ec speeds, so this is what makes
    the corrected numbers safe to write down. Missing phrase = FAIL; no recursion line = SKIP.

MATLAB-free. Exits 0 on PASS/WARN, 1 on FAIL.
"""
import json
import math
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
MOD = os.path.join(REPO, 'auspac', 'model', 'consumption_joint_mce.mod')
BUILDER = os.path.join(REPO, 'auspac', 'model', 'build_joint_mce.m')
SIDECAR = os.path.join(REPO, 'auspac', 'model', 'consumption_joint_mce.PRODUCER.txt')

FORM_A_PAT = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*\(1/\d+\)\*\(', re.M)
# ⭐⭐⭐ ROW 8.2 (2026-09-13, register §1.-416): the BACKWARD law's left-hand side is now EITHER the
# retired perceived-AR weights OR `AU_PV_I`, the belief-core VAR-PV literal that replaced them.
# fin-OFF means THE BACKWARD LAW, as opposed to Form-A's forward EH average; row 8.2 changes that
# law's CONTENT, not its ROLE, so the form name is unchanged and only the pattern grows. Before
# this the checker read UNKNOWN and said so honestly -- 'the block shape has moved' -- which is
# the right answer to a shape it had never been shown, and carried S2 and the HY exhibit's C-H7.
FIN_OFF_PAT = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*(au_i10y_i0\*AU_I_GAP|AU_PV_I\b)', re.M)
# ⭐ ROW 7.6 (2026-09-12): the term-premium term. Production's identity is
# `i_10y_eh = pv_i + tp + cp_gap` (au_pac.mod:2833); AUSPAC carried the pv_i analogue ALONE
# until 7.6 added `+AU_TP_GAP` to the backward law and build_joint_mce.m carried it through the
# Form-A rewrite. The two FORM patterns above key on the LEFT of the line (the pv_i half, which
# is what distinguishes fin-ON from fin-OFF) and are unaffected; this pattern exists so the
# premium's PRESENCE can be reported beside the form rather than going unmentioned.
TP_TERM_PAT = re.compile(r'^\s*AU_I10Y_GAP\s*=.*\+AU_TP_GAP\+res_AU_I10Y;', re.M)
ANCHOR_LINE_PAT = re.compile(r'^\s*AU_I10Y_GAP\s*=.*$', re.M)
FIN_DEFAULT_PAT = re.compile(r'FIN_DEFAULT\s*=\s*(true|false)\s*;')

# ROW 4c-H1 (register, additive S4): the HYBRID generator mode's own output. Fires ONLY if
# this file exists -- a clean checkout has none, and S1/S2/S3 above stand alone exactly as
# before. HYB_SIDECAR is the gitignored sidecar beside it (E9), same idiom as SIDECAR/S2.
HYB = os.path.join(REPO, 'auspac', 'model', 'consumption_joint_hyb.mod')
HYB_SIDECAR = os.path.join(REPO, 'auspac', 'model', 'consumption_joint_hyb.PRODUCER.txt')
PE_MCE_PAT = re.compile(r'PE_MCE_')

# ROW 5.6f (S5): the generated m=1 recursion, `PE_MCE_<H> = (1-<ec>)*<beta>*PE_MCE_<H>(+1) + ...`
# -- build_joint_mce.m:171 writes it and SUBSTITUTES beta there, so the .mod text carries both the
# ec parameter NAME and the beta VALUE. That is why S5 needs no constant of its own.
PE_MCE_REC_PAT = re.compile(r'PE_MCE_(\w+)\s*=\s*\(1-(\w+)\)\*([0-9.]+)\*PE_MCE_\1\(\+1\)')
WORDS = {1: 'one', 2: 'two', 3: 'three', 4: 'four', 5: 'five', 6: 'six', 7: 'seven',
         8: 'eight', 9: 'nine', 10: 'ten'}
WORDNUM = {v: k for k, v in WORDS.items()}
TERMPE = os.path.join(REPO, 'auspac', 'model', 'pf_termpe.m')
AUSPACOBJ = os.path.join(REPO, 'auspac', 'aux', 'auspac_model_object.json')


def flatten_comment(src):
    """pf_termpe.m's header comment as ONE line: strip the leading `%` and collapse whitespace,
    so a claim that wraps across comment lines still matches a single regex."""
    out = []
    for ln in src.split('\n'):
        t = ln.lstrip()
        if not t.startswith('%'):
            if out:
                break
            continue
        out.append(t[1:].strip())
    return re.sub(r'\s+', ' ', ' '.join(out))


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


    # S4 (row 4c-H1) -- the HYBRID generator's own form guard. Fires only if
    # consumption_joint_hyb.mod exists, and prints its own PASS/FAIL/SKIPPED line.
    # ⛔ [CORRECTED 2026-09-07, ladder row 5.6f, register §1.-354 — the comment here was FALSE
    # about this file's own code] it read: "Deliberately does NOT touch `fail` / `verdict`
    # above: Check MF's verdict is on consumption_joint_mce.mod, the file of record ...". The
    # code below DOES set `fail = True` on an S4 failure, so a hybrid failure DOES carry Check
    # MF to FAIL and exit 1. The claim is false on the only branch where it means anything, and
    # that branch has never fired (S4 has passed since 4c-H1), which is why nothing caught it.
    # ⚖ RULED AT LADDER ROW 5.6h (2026-09-07, register §1.-360): **BLOCKING** — an S4 failure DOES
    # carry Check MF to FAIL and exit 1, which is what the code already did. The reason is this
    # file's own subject: a guard that detects a WRONG HYBRID FORM on disk and then lets the
    # verdict pass would document itself wrongly, which is exactly the defect 5.6f closed one
    # sentence above. The hybrid .mod is a GENERATED, GITIGNORED artefact that two producers can
    # overwrite (rb3a_probe.m:52, rb3a_termcond_probe.m:16), so "the wrong form is on disk" is a
    # live hazard, not a hypothetical. ⭐ DEMONSTRATED, not asserted: with HYB pointed at a file
    # carrying PE_MCE_ tokens, S4a/S4b FAIL, "CHECK MF (MCE form): FAIL" is printed and the exit
    # code is 1; unmodified it is 0. Reversal: a register entry re-opening 5.6h.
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
            print('    ROW 7.6 term premium (+AU_TP_GAP) present in the hybrid law : %s'
                  % bool(TP_TERM_PAT.search(htxt)))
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
                  f"Form-A + PAC-rewrite-free; an S4 FAILURE DOES carry Check MF to FAIL "
                  f"(row 5.6f: the 'additive only' wording was false about the code)")
    else:
        print('S4 (row 4c-H1, additive): SKIPPED -- consumption_joint_hyb.mod does not exist '
              '(a clean checkout, or before this stage builds one)')
        s4_state = 'SKIPPED'   # ROW 4c-H3 (E5a): SKIPPED stays exit 0 -- the T1 clean-clone leg
                               # must stay green (S2's precedent).

    # ------------------------------------------------------------------------------------
    # S5 (ladder row 5.6f, 2026-09-07, register §1.-354) -- pf_termpe.m's DERIVED HALF-LIFE
    # PROSE. §1.-350 measured that pf_termpe.m:21-27 asserted a band ("4 to 14 quarters", "13 %
    # of itself 40 quarters earlier") that the compiled model cannot produce. Correcting the
    # sentence is not enough: PHASE 6 RE-ESTIMATES the very `ec` speeds the band is made of, so
    # a corrected number typed into a comment is the same defect one vintage later. S5 makes it
    # a CHECKED claim -- every number in that paragraph is re-derived here, from the same three
    # sources build_joint_mce.m itself uses (the GENERATED .mod's own recursion lines, the
    # AUSPAC model object's ec values, and the beta SUBSTITUTED into that text), and compared at
    # THE PROSE'S OWN PRECISION. Nothing is typed twice: a constant in this file would pass by
    # construction, which is the trap. Contributes to Check MF's verdict.
    print()
    print('S5 (row 5.6f, additive) -- pf_termpe.m DERIVED half-life band vs the compiled model:')
    rec = PE_MCE_REC_PAT.findall(txt)
    if not rec:
        print('  S5: SKIPPED -- no PE_MCE_ recursion line in the .mod (a clean checkout, or a '
              'form without the m=1 rewrite); S1-S4 stand alone')
        s5_state = 'SKIPPED'
    elif not os.path.isfile(AUSPACOBJ):
        print(f'  S5: SKIPPED -- {os.path.relpath(AUSPACOBJ, REPO)} absent (run export_auspac_model_object)')
        s5_state = 'SKIPPED'
    else:
        pv = {q['name']: q['value'] for q in json.load(open(AUSPACOBJ, encoding='utf-8'))['param']}
        hl = {}          # host -> (ec name, ec, beta, aa, half-life)
        for host, ecn, bet in rec:
            ec, beta = pv[ecn], float(bet)
            aa = (1.0 - ec) * beta
            hl[host] = (ecn, ec, beta, aa, math.log(2.0) / (-math.log(aa)))
        order = sorted(hl, key=lambda h: hl[h][4])
        fast, slow = order[0], order[-1]
        aa_slow = hl[slow][3]
        beta = hl[slow][2]
        allec = sorted((v for k, v in pv.items() if 'ecm_pac' in k))
        alltop = math.log(2.0) / (-math.log((1.0 - allec[0]) * beta))
        prose = flatten_comment(open(TERMPE, encoding='utf-8').read())
        s5_fail, s5_reasons = False, []

        def claim(tag, pat, derived, what):
            # compare at THE PROSE'S precision: the quoted string decides the rounding, never
            # a constant here. A missing anchor is a FAIL -- the guarded sentence is the object.
            nonlocal s5_fail
            m = re.search(pat, prose)
            if not m:
                s5_fail = True
                s5_reasons.append(f'{tag}: the guarded phrase is GONE from pf_termpe.m ({what})')
                print(f'  ! {s5_reasons[-1]}')
                return
            for g, d in zip(m.groups(), derived):
                if g.isalpha():                      # the prose spells small counts as words
                    ok = WORDNUM.get(g.lower()) == int(round(d))
                    got = WORDS[int(round(d))] if int(round(d)) in WORDS else f'{d:g}'
                else:
                    dec = len(g.split('.')[1]) if '.' in g else 0
                    ok, got = f'{d:.{dec}f}' == g, f'{d:.{dec}f}'
                if not ok:
                    s5_fail = True
                    s5_reasons.append(f'{tag}: prose says {g}, model gives {got} ({what})')
                    print(f'  ! {s5_reasons[-1]}')
                    return
            print(f'  + {tag} PASS: {what} = {", ".join(m.groups())}')

        claim('S5a', r'DERIVED BAND \[([0-9.]+), ([0-9.]+)\] quarters',
              (hl[fast][4], hl[slow][4]), 'half-life band over the MCE hosts, quarters')
        claim('S5b', r'across the (six|seven|eight|nine|ten|\d+) MCE hosts at beta = ([0-9.]+)',
              (len(hl), beta), 'host count and beta')
        claim('S5c', r'fastest ' + re.escape(fast) + r', ec = ([0-9.]+); slowest '
              + re.escape(slow) + r', ec = ([0-9.]+)', (hl[fast][1], hl[slow][1]),
              f'the extreme hosts are {fast} / {slow}, and their ec')
        claim('S5d', r'retains ([0-9.]+) % of a terminal error 40 quarters earlier',
              (100.0 * aa_slow ** 40,), 'slowest host, survival at 40 quarters, %')
        claim('S5e', r'([0-9.]+) % of it 20 quarters earlier',
              (100.0 * aa_slow ** 20,), 'slowest host, survival at 20 quarters, %')
        claim('S5f', r'(four|five|three|two|one|\d+) of the six retain under 1 % at 20 quarters',
              (sum(1 for h in hl if 100.0 * hl[h][3] ** 20 < 1.0),),
              'hosts under 1 % at 20 quarters')
        claim('S5g', r'the band tops out\s+at ([0-9.]+) q',
              (alltop,), 'slowest of ALL ten au_ecm_pac_*, half-life in quarters')
        claim('S5i', r'across all (\w+) au_ecm_pac_\* \((\w+) of which are no longer MCE hosts\)',
              (len(allec), len(allec) - len(hl)),
              'au_ecm_pac_* declared, and how many are no longer MCE hosts')
        claim('S5h', r'a 14-quarter\s+half-life needs ec = ([0-9.]+)',
              (1.0 - 2.0 ** (-1.0 / 14.0) / beta,), 'ec a 14-quarter half-life would need')

        s5_state = 'FAIL' if s5_fail else 'PASS'
        if s5_fail:
            fail = True
            reasons.append('S5 pf_termpe prose FAIL: ' + '; '.join(s5_reasons))
        print(f"S5 (pf_termpe derived band): {s5_state} \u2014 "
              + ('; '.join(s5_reasons) if s5_reasons
                 else f'all 9 numbers in pf_termpe.m:21-68 re-derive from the compiled model '
                      f'({len(hl)} hosts, beta {beta})'))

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

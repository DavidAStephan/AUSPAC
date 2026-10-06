#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_4c_h3.py -- ladder row 4c-H3 (STAGE_SPEC_4C_H3_HYBRID_EXHIBIT.md), battery tag L38A.

Applies E1, E3, E4, E5a/E5b, E6, E7 -- six anchors across five existing files. E2 (the new
dd_twin/parity/hyb_monetary_irf.m parity leg) is written by hand, not by this script (the spec's
own instruction: "Write E2 by hand; checkcode it").

  E1  dd_twin/model/build_joint_mce.m       -- the trailing-newline fix on the 'hybrid' path
  E3  dd_twin/probes/run_pf_battery.m       -- add hyb_monetary_irf as the LAST battery step
  E4  dd_twin/run_step.sh                   -- add hyb_monetary_irf_report.txt to the token list
  E5a/b dd_twin/aux/check_mce_form.py       -- S4 made explicit: FAIL sets exit 1, SKIPPED stays
                                                exit 0, both final prints carry the [S4 hybrid: ...]
                                                suffix so run_guard_sweep.sh's tail -1 sees it
  E6  dd_twin/aux/fx_q1_pos_pin.txt         -- header-only: the HY tag note (NO row typed)
  E7  dd_twin/aux/fx_phase_pin.txt          -- header-only: the HY tag note (NO row typed)

DRY RUN by default (prints the diff summary only); `--apply` writes. Idempotent: a re-run after
`--apply` is a no-op (idiom: apply_r10p_wall.py's `sub()`, with a `marker` argument used where a
two-state check is needed).
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))

BJM = os.path.join(REPO, 'dd_twin', 'model', 'build_joint_mce.m')
RPB = os.path.join(REPO, 'dd_twin', 'probes', 'run_pf_battery.m')
RSH = os.path.join(REPO, 'dd_twin', 'run_step.sh')
CMF = os.path.join(REPO, 'dd_twin', 'aux', 'check_mce_form.py')
PINQ1 = os.path.join(REPO, 'dd_twin', 'aux', 'fx_q1_pos_pin.txt')
PINPH = os.path.join(REPO, 'dd_twin', 'aux', 'fx_phase_pin.txt')

APPLY = '--apply' in sys.argv


def sub(s, old, new, marker=None):
    # apply_r10p_wall.py's idiom: `marker` (or `new` itself) already present -> NOOP;
    # otherwise `old` must occur EXACTLY ONCE.
    check = marker if marker is not None else new
    if check in s:
        return s
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)


bjm = open(BJM, encoding='utf-8').read()
rpb = open(RPB, encoding='utf-8').read()
rsh = open(RSH, encoding='utf-8').read()
cmf = open(CMF, encoding='utf-8').read()

n_anchors = 0

# ==================================================================================================
# E1 -- dd_twin/model/build_joint_mce.m, the trailing-newline fix. 'hybrid' mode skips the `end;`
# re-append at :204 (nrw == 0 there), which is what terminates the mce file with a newline, so
# consumption_joint_hyb.mod ended without one. A NO-OP on the 'mce' path (txt2 already ends in a
# newline there; C-H8's byte-identity is what says so).
# ==================================================================================================

bjm = sub(bjm,
"""fh = fopen(dst, 'w'); fwrite(fh, txt2); fclose(fh);""",
"""% ROW 4c-H3: 'hybrid' mode skips the `end;` re-append at :204, which is what terminates the
% mce file with a newline -- so consumption_joint_hyb.mod ended without one. A NO-OP on the
% 'mce' path, and C-H8's byte-identity is what says so.
if ~endsWith(txt2, newline), txt2 = [txt2 newline]; end
fh = fopen(dst, 'w'); fwrite(fh, txt2); fclose(fh);""")
n_anchors += 1

# ==================================================================================================
# E3 -- dd_twin/probes/run_pf_battery.m, the battery: hyb_monetary_irf runs LAST (it compiles a
# different .mod), restores fin-OFF on exit (C-H9) and deliberately LEAVES consumption_joint_hyb.mod
# on disk (E5's reason: check_mce_form.py's S4 must not SKIP in a battery run).
# ==================================================================================================

rpb = sub(rpb,
"""    pf_gates_twin;""",
"""    pf_gates_twin;
    cd(fullfile(root, 'model'));
    hyb_monetary_irf;   % ROW 4c-H3: LAST, because it compiles a different .mod. It restores
                        % fin-OFF on exit (C-H9) and LEAVES consumption_joint_hyb.mod on disk
                        % on purpose, so Check MF S4 cannot SKIP (E5).""")
n_anchors += 1

# ==================================================================================================
# E4 -- dd_twin/run_step.sh:58, the token list: add hyb_monetary_irf_report.txt.
# ==================================================================================================

rsh = sub(rsh,
"""parity/pf_monetary_irf_report.txt parity/pf_e2_e3_report.txt""",
"""parity/pf_monetary_irf_report.txt parity/hyb_monetary_irf_report.txt parity/pf_e2_e3_report.txt""")
n_anchors += 1

# ==================================================================================================
# E5a/E5b -- dd_twin/aux/check_mce_form.py: S4 made explicit.
#   E5a: S4 FAIL now sets exit 1 (fail=True + reasons.append); SKIPPED stays exit 0
#        (s4_state = 'SKIPPED' in the else branch) -- a clean checkout has no hyb file and the
#        T1 clean-clone leg must stay green (S2's precedent).
#   E5b: both final prints gain the suffix ` [S4 hybrid: {s4_state}]`, so run_guard_sweep.sh's
#        `tail -1` line carries the S4 state (S4 previously matched neither of its grep patterns).
# ==================================================================================================

cmf = sub(cmf,
"""        s4_verdict = 'FAIL' if s4_fail else 'PASS'
        if s4_reasons:""",
"""        s4_verdict = 'FAIL' if s4_fail else 'PASS'
        s4_state = s4_verdict
        if s4_fail:
            fail = True
            reasons.append('S4 hybrid FAIL: ' + '; '.join(s4_reasons))
        if s4_reasons:""")
n_anchors += 1

cmf = sub(cmf,
"""    else:
        print('S4 (row 4c-H1, additive): SKIPPED -- consumption_joint_hyb.mod does not exist '
              '(a clean checkout, or before this stage builds one)')""",
"""    else:
        print('S4 (row 4c-H1, additive): SKIPPED -- consumption_joint_hyb.mod does not exist '
              '(a clean checkout, or before this stage builds one)')
        s4_state = 'SKIPPED'   # ROW 4c-H3 (E5a): SKIPPED stays exit 0 -- the T1 clean-clone leg
                               # must stay green (S2's precedent).""")
n_anchors += 1

cmf = sub(cmf,
"""    if reasons:
        print(f"CHECK MF (MCE form): {verdict} — {'; '.join(reasons)}")
    else:
        print(f"CHECK MF (MCE form): {verdict} — on-disk form ({disk_form}) matches the "
              f"declared form of record")""",
"""    if reasons:
        print(f"CHECK MF (MCE form): {verdict} — {'; '.join(reasons)} [S4 hybrid: {s4_state}]")
    else:
        print(f"CHECK MF (MCE form): {verdict} — on-disk form ({disk_form}) matches the "
              f"declared form of record [S4 hybrid: {s4_state}]")""")
n_anchors += 1

# ==================================================================================================
# E6 -- dd_twin/aux/fx_q1_pos_pin.txt, header only, NO row typed.
# E7 -- dd_twin/aux/fx_phase_pin.txt, header only, NO row typed (same two-line anchor; scoped to
#       its own file/variable so each `sub()` counts only within its own path).
# ==================================================================================================

HDR_ANCHOR = """# Rows R0 / PF are written by monetary_irf.m / pf_monetary_irf.m on their OWN first run
# after this apply -- never typed here."""

HY_NOTE_E6 = HDR_ANCHOR + """
# ROW 4c-H3: a third live tag HY -- the HYBRID exhibit (dd_twin/parity/hyb_monetary_irf.m,
# consumption_joint_hyb.mod, T = 200). SUBSTRING CHECK, BOTH WAYS: the live tags R0 / PF / HY
# are pairwise non-containing, which matters because THIS file's PF reader is a SUBSTRING
# regexp ('PF \\| ...') over the joined live text, not a per-line match. The HY reader is
# per-line startsWith('HY ') with an assert of at most ONE live HY row.
# The HY row is written by hyb_monetary_irf.m on its own first run -- never typed here."""

HY_NOTE_E7 = HDR_ANCHOR + """
# ROW 4c-H3: a third live tag HY -- the HYBRID exhibit (dd_twin/parity/hyb_monetary_irf.m,
# consumption_joint_hyb.mod, T = 200). SUBSTRING CHECK, BOTH WAYS: the live tags R0 / PF / HY
# are pairwise non-containing, which matters because THIS file's PF reader is a SUBSTRING
# regexp ('PF \\| ...') over the joined live text, not a per-line match. The HY reader is
# per-line startsWith('HY ') with an assert of at most ONE live HY row.
# The HY row is written by hyb_monetary_irf.m on its own first run -- never typed here.
# The HY row carries the FULL-PATH ratio at the exhibit's own T = 200, the same object as
# R0/PF; §0's terminal classification is recorded beside it; a change of T re-poses this pin
# and takes an adjudicated re-pin (the R17 class), never a widened tolerance."""

pinq1_txt = open(PINQ1, encoding='utf-8').read()
n = pinq1_txt.count(HDR_ANCHOR)
assert n == 1, f'fx_q1_pos_pin.txt: anchor found {n} times, expected exactly once'
if HY_NOTE_E6 not in pinq1_txt:
    pinq1_txt = pinq1_txt.replace(HDR_ANCHOR, HY_NOTE_E6)
n_anchors += 1

pinph_txt = open(PINPH, encoding='utf-8').read()
n = pinph_txt.count(HDR_ANCHOR)
assert n == 1, f'fx_phase_pin.txt: anchor found {n} times, expected exactly once'
if HY_NOTE_E7 not in pinph_txt:
    pinph_txt = pinph_txt.replace(HDR_ANCHOR, HY_NOTE_E7)
n_anchors += 1

print(f'[apply_4c_h3] {n_anchors} anchors substituted across 6 files '
      f'(build_joint_mce.m x1 [E1], run_pf_battery.m x1 [E3], run_step.sh x1 [E4], '
      f'check_mce_form.py x3 [E5a x2, E5b x1 -- printed as 3 sub() calls above], '
      f'fx_q1_pos_pin.txt x1 [E6], fx_phase_pin.txt x1 [E7])')
print('No .gitignore edit -- consumption_joint_hyb.mod and its sidecar are already ignored.')
print('E2 (dd_twin/parity/hyb_monetary_irf.m) is written BY HAND, not by this script.')

if APPLY:
    open(BJM, 'w', encoding='utf-8').write(bjm)
    open(RPB, 'w', encoding='utf-8').write(rpb)
    open(RSH, 'w', encoding='utf-8').write(rsh)
    open(CMF, 'w', encoding='utf-8').write(cmf)
    open(PINQ1, 'w', encoding='utf-8').write(pinq1_txt)
    open(PINPH, 'w', encoding='utf-8').write(pinph_txt)
    print('WRITTEN', BJM, RPB, RSH, CMF, PINQ1, PINPH)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')

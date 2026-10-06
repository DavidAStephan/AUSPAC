#!/usr/bin/env python3
"""apply_R49a.py -- the R49 apply script's own defect, repaired (2026-09-13, register §1.-414).

WHAT WENT WRONG. apply_R49.py rewrote the three monetary exhibits' FX_PHASE_PIN "BREACHED" branch
from `fx_phase_ok = false;` to `fx_phase_pin_breach = true;` -- i.e. it REMOVED the assignment
instead of turning it into `true`. The HY file's edit kept its flag (`fx_phase_hy_ok = true;` +
`fx_phase_hy_breach = true;`); the R0 and PF files' did not. So in R0 and PF the verdict variable
`fx_phase_ok` is assigned in the WRITTEN / RE-PIN / HOLDS branches and in NO OTHER, and the very next
line after the block prints `string(fx_phase_ok)`.

HOW IT SURFACED. The branch is reached only when the ratio BREACHES the pin, and the pin is 0.000000
in both regimes. R0's ratio has been 0.000000 on every battery since (HOLDS branch), so the R0 defect
is LATENT and never fired. The PF ratio under row 8.1 is 0.147809 -- the very breach R49 was ruled
for -- so the PF exhibit took the branch on battery L55A and died at pf_monetary_irf:443 with
`Unrecognized function or variable 'fx_phase_ok'`. The PF BATTERY then aborted before
hyb_monetary_irf ran, consumption_joint_hyb.mod was never regenerated from 8.1's model, and
class_table_probe's HY leg then indexed the stale file's exogenous list with a 0 (the x2p abort
§1.-412 recorded). Three symptoms, one cause, and the cause was this script's sibling.

THE FIX. In the R0 and PF files, the BREACHED branch assigns `fx_phase_ok = true;` beside the
disclosure flag, exactly as the HY file already does. No pin, tolerance, comparison or print moves.

THE CONTROL (runs after the edit, MATLAB-free). For each of the three files the FX_PHASE_PIN
if/elseif/else block is located and EVERY branch must assign the file's verdict variable -- three
assignments per block. This is the property apply_R49 broke, stated as a check rather than assumed.
"""
import re, sys, os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
PAR  = os.path.join(ROOT, 'dd_twin', 'parity')

EDITS = [
    ('monetary_irf.m',
     """            fx_phase_pin_breach = true;   % ⚖ R49: DISCLOSURE, not a kill (see the fx_ok note above)
""",
     """            fx_phase_ok = true;           % R49a (§1.-414): the verdict is TRUE on a breach -- apply_R49 REMOVED this
            fx_phase_pin_breach = true;   % ⚖ R49: DISCLOSURE, not a kill (see the fx_ok note above)
""",
     'R0 phase'),
    ('pf_monetary_irf.m',
     """            fx_phase_pin_breach = true;   % ⚖ R49 (§1.-409): DISCLOSURE, not a kill
""",
     """            fx_phase_ok = true;           % R49a (§1.-414): the verdict is TRUE on a breach -- apply_R49 REMOVED this
            fx_phase_pin_breach = true;   % ⚖ R49 (§1.-409): DISCLOSURE, not a kill
""",
     'PF phase'),
]

# (file, verdict variable) -- the control runs over all three, including the one that was right.
BLOCKS = [('monetary_irf.m', 'fx_phase_ok'),
          ('pf_monetary_irf.m', 'fx_phase_ok'),
          ('hyb_monetary_irf.m', 'fx_phase_hy_ok')]


def sub(t, old, new, lab, f):
    n = t.count(old)
    assert n == 1, 'apply_R49a: %s in %s found %d times, expected 1' % (lab, f, n)
    return t.replace(old, new)


def phase_block(t, f):
    """The FX_PHASE_PIN comparison block: from `if fxp_ratio > <pinned> + <tol>` (R0/PF name the
    pin fxp_pinned/fxp_pintol, HY names it ph_pinned/ph_pintol) to the `end` that closes it (the
    first `end` at the same indentation)."""
    m = re.search(r'^([ \t]*)if fxp_ratio > \w+ \+ \w+\n', t, re.M)
    assert m, 'apply_R49a: FX_PHASE_PIN block not found in %s' % f
    ind = m.group(1)
    end = re.compile(r'^' + re.escape(ind) + r'end\b', re.M)
    e = end.search(t, m.end())
    assert e, 'apply_R49a: FX_PHASE_PIN block in %s has no closing end' % f
    return t[m.start():e.start()]


def control(files):
    ok = True
    for f, var in BLOCKS:
        t = files[f]
        blk = phase_block(t, f)
        nb = len(re.findall(r'^\s*(?:if|elseif|else)\b', blk, re.M))
        na = len(re.findall(r'^\s*' + re.escape(var) + r'\s*=\s*true\s*;', blk, re.M))
        line = 'CONTROL %-20s FX_PHASE_PIN block: %d branch(es), %d assign(s) of %s -> %s' % (
            f, nb, na, var, 'PASS' if (nb == 3 and na == 3) else 'FAIL')
        print(line)
        ok = ok and nb == 3 and na == 3
    return ok


def main():
    check_only = '--check' in sys.argv
    files = {}
    for f, _ in BLOCKS:
        with open(os.path.join(PAR, f), encoding='utf-8') as h:
            files[f] = h.read()
    if check_only:
        print('apply_R49a --check: before any edit')
        ok = control(files)
        sys.exit(0 if ok else 1)
    for f, old, new, lab in EDITS:
        files[f] = sub(files[f], old, new, lab, f)
        print('apply_R49a: %-20s %-10s edited' % (f, lab))
    ok = control(files)
    assert ok, 'apply_R49a: control FAILED after the edit -- nothing written'
    for f, _, _, _ in EDITS:
        with open(os.path.join(PAR, f), 'w', encoding='utf-8') as h:
            h.write(files[f])
        print('apply_R49a: wrote %s' % f)
    print('apply_R49a: DONE, control PASS on all three exhibits')


if __name__ == '__main__':
    main()

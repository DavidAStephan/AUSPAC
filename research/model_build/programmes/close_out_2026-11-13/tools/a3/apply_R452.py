#!/usr/bin/env python3
"""apply_R452.py [--root <tree>] -- RULING R452 (the principal, 2026-11-18: "change the witness wall to be less strict"; register §1.-1186).

The W3E-R horizon-invariance witness (auspac/gates/pf_gates_auspac.m) compared its v2 statistic with a fixed 3e-3 (R407). It now compares it with HALF THE
PLANTED DEFECT'S OWN READING in the same run, capped at R109's 1e-2:  bar = min(1e-2, max(plant 1, plant 2) / 2).
The plant's own floor (>= 3e-3, R371/R407/R410) is unchanged: the control still has to FIRE on a fixed number. Nothing else in the gate is touched (the
0.99288 bar, the windows, T*, the v2 statistic, the other controls). Each anchor is asserted exactly once; re-running on an applied tree stops."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1] if '--root' in sys.argv else os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
p = os.path.join(root, 'auspac', 'gates', 'pf_gates_auspac.m'); t = open(p, encoding='utf-8').read()
assert 'R452' not in t, 'apply_R452: already applied'


def rep(t, a, b):
    assert t.count(a) == 1, 'apply_R452: anchor count %d: %s' % (t.count(a), a[:70]); return t.replace(a, b)


# 1. the fixed bar leaves the per-host loop's foot: the verdict needs the plants, which are solved-for below
t = rep(t, "w3invok = w3invok && w3inv < 3e-3;   % R407: was 1e-2\n",
        "% R452: the witness's verdict is taken BELOW, after the planted wedges are read (its bar is half the larger plant). [superseded 2026-11-18, R452] here: w3inv < 3e-3 (R407)\n")
# 2. the verdict, after the plants
t = rep(t, "w3pcok = max(w3pc, w3pcf) >= 3e-3;   % R371/R407: the wall's own bar (W3E-R witness v2 < 3e-3); R410: either plant (max ignores a NaN plant 2)\n",
        "w3pcok = max(w3pc, w3pcf) >= 3e-3;   % R371/R407: the plant's floor, UNCHANGED by R452; R410: either plant (max ignores a NaN plant 2)\n"
        "% ⚖ R452 (register §1.-1186; the principal, 2026-11-18: \"change the witness wall to be less strict\"): the witness is INVARIANT iff its v2 is below HALF THE LARGER\n"
        "% PLANTED WEDGE'S OWN v2 IN THIS RUN, capped at R109's 1e-2. [superseded 2026-11-18, R452] the fixed 3e-3 (R407). WHY THIS FORM: the witness and the plants are the\n"
        "% same statistic over the same normaliser (each host's peak envelope E(M)), so the witness is read against a defect of KNOWN size in the same solve, not against a\n"
        "% number taken on an earlier model. A row that makes a host settle sooner shrinks E(M) and raises witness and plant alike (programme A3: the witness's numerator\n"
        "% moved 5.5e-08 to 6.8e-08 while its reading went 2.88e-03 to 3.51e-03). The bar TIGHTENS when the plant is weak (a plant at its floor gives 1.5e-3) and cannot\n"
        "% pass R109's 1 %. The plant's floor above still has to hold on its own fixed number, so the control cannot pass by scaling.\n"
        "w3bar = min(1e-2, max(w3pc, w3pcf) / 2);\n"
        "w3invok = w3invok && w3inv < w3bar;\n")
# 3. the report lines
t = rep(t, "-- max >= 3e-3 (the wall bar, R371/R407): %s\\n', w3pc, w3pft,", "-- max >= 3e-3 (the plant''s floor, R371/R407): %s\\n', w3pc, w3pft,")
t = rep(t, "T* vs T*+60: %.2e (bar 3e-3, R407) -- %s\\n', w3inv, ...", "T* vs T*+60: %.2e (bar %.2e = min(1e-2, half the larger planted wedge), R452) -- %s\\n', w3inv, w3bar, ...")
open(p, 'w', encoding='utf-8').write(t)
print('apply_R452: applied to', p)

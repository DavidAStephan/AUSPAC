#!/usr/bin/env python3
"""apply_R407.py -- ruling R407 (register §1.-1129, the principal 2026-11-04: "Ok, do that", on the recommendation to re-take R394):
the W3E-R wall is TIGHTENED, witness and planted control alike, 1e-2 -> 3e-3 (auspac/gates/pf_gates_auspac.m). R394 (§1.-1098) made the same
change for row BC2.U and lapsed with it (R396). Ground on the FWVL1 record: the planted terminal wedge reads 9.64e-03 < 1e-2, so the wall as written
would MISS its own defect and the PF gates token is VOID; at 3e-3 the plant fires and the witness (AU_HH_COR v2 1.905e-03, the rest <= 3.0e-04) clears.
The rho bar 0.99288 (R109) is NOT touched. Usage: python3 apply_R407.py --root <auspac dir>"""
import argparse, pathlib
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); a = ap.parse_args(); R = pathlib.Path(a.root)
def rep(t, old, new):
    assert t.count(old) == 1, 'apply_R407: anchor found %d times: %r' % (t.count(old), old[:90]); return t.replace(old, new)
f = R/'gates'/'pf_gates_auspac.m'; t = f.read_text()
t = rep(t, "% the same v2 statistic against the T* solve must FIRE at the WALL's OWN bar (>= 1e-2, R371: a negative control shows the wall",
           "% ⚖ R407 (register §1.-1129; R394's change, §1.-1098, re-taken on the FWVL1 record): the wall is TIGHTENED to 3e-3, witness and plant alike: the plant, divided by\n"
           "% AU_HH_COR's E(M), read 9.64e-03 < 1e-2 on FWVL1, so at 1e-2 the wall would MISS the defect. [superseded 1e-2]\n"
           "% the same v2 statistic against the T* solve must FIRE at the WALL's OWN bar (>= 3e-3, R371/R407: a negative control shows the wall")
t = rep(t, "w3invok = w3invok && w3inv < 1e-2;", "w3invok = w3invok && w3inv < 3e-3;   % R407: was 1e-2")
t = rep(t, "w3pcok = w3pc >= 1e-2;   % R371: the wall's own bar (W3E-R witness v2 < 1e-2)", "w3pcok = w3pc >= 3e-3;   % R371/R407: the wall's own bar (W3E-R witness v2 < 3e-3)")
t = rep(t, "vs T*: v2 %.2e >= 1e-2 (the wall bar, R371) -- %s\\n'", "vs T*: v2 %.2e >= 3e-3 (the wall bar, R371/R407) -- %s\\n'")
t = rep(t, "T* vs T*+60: %.2e (bar 1e-2) -- %s\\n'", "T* vs T*+60: %.2e (bar 3e-3, R407) -- %s\\n'")
f.write_text(t)
print('apply_R407: applied (pf_gates_auspac.m)')

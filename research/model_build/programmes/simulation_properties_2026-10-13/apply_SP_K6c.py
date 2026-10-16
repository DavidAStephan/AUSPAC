#!/usr/bin/env python3
"""apply_SP_K6c.py -- ROW SP.K6, part c (R251, §1.-866): model/pf_termpe.m's DERIVED half-life prose follows EC 0.07 (ROW SP.K6b, R250); Check MF S5
re-derives these numbers from the generated consumption_joint_mce.mod and FAILS while the prose drifts (it voided the HY exhibit's C-H7 in SPK6L1;
the SP.D4 / R224 class). Only for the EC 0.07 landing. Usage: apply_SP_K6c.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_K6c: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
T = 'model/pf_termpe.m'
rep(T, "DERIVED BAND [0.871, 5.722] quarters", "DERIVED BAND [0.871, 7.471] quarters")
rep(T, """% ec = 0.0960), so the slow end retains 0.787 % of a terminal error 40 quarters earlier, and
% 8.87 % of it 20 quarters earlier;""", """% ec = 0.0700 [ROW SP.K6b (R250): was 0.0960]), so the slow end retains 2.445 % of a terminal error 40 quarters
% earlier, and 15.64 % of it 20 quarters earlier;""")
rep(T, "still carried into the middle of the window, and at [0.871, 5.722] q it does not.", "still carried into the middle of the window, and at [0.871, 7.471] q it does not.")
if DRY: print('apply_SP_K6c: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_K6c: edited', root / rel)

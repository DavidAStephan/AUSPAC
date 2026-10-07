#!/usr/bin/env python3
"""clause3_knife_edge_control.py -- controls for row KE2's auspac-side knife-edge rule.

⭐ EVERY CASE DRIVES THE REAL FUNCTION (`clause3_scan._both_negligible`) AGAINST REAL HISTORICAL
NUMBERS, not a re-implementation. Two of them MUST come back KILL: a rule that never kills is not a
rule, and the loophole §1.-377 refused to open must be shown closed rather than argued closed.

  R1  row 3.1's own kill (-0.000752 -> +0.00504, cert -0.1276)      -> NOT A KILL   (the motivation)
  R2  §1.-324's kill      (+0.0269   -> -0.5079,  cert +0.0329)     -> KILL         (must still kill)
  R3  §1.-324's second    (+0.2649   -> -0.2961,  cert +0.3032)     -> KILL         (must still kill)
  R4  row 1.4's kill      (-0.237    -> +0.226,   cert -1.168)      -> KILL         (must still kill)
  R5  THE LOOPHOLE: material -> negligible (+0.5 -> -0.001)         -> KILL         (cannot escape)
  R6  the reverse:        negligible -> material (-0.001 -> +0.5)   -> KILL         (cannot escape)
  R7  NEGATIVE CONTROL ON THE CONTROLS: the floor is read from negl_floor.m, not typed here, and a
      deliberately wrong expectation is shown FALSE.

Run:  python3 auspac/aux/clause3_knife_edge_control.py
"""
import importlib.util, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location('c3', os.path.join(HERE, 'clause3_scan.py'))
c3 = importlib.util.module_from_spec(spec)
sys.argv = [sys.argv[0]]
spec.loader.exec_module(c3)


def verdict(before, after):
    """NOT-A-KILL iff the real rule exempts this 1 -> 0 transition."""
    o = {'auspac_at_cert_peak': str(before)}
    n = {'auspac_at_cert_peak': str(after)}
    return 'NOT A KILL' if c3._both_negligible(o, n) else 'KILL'


CASES = [
    ('R1', 'row 3.1  eps_g/RER        cert -0.1276', -0.000752, +0.00504448, 'NOT A KILL'),
    ('R2', 'ss1.-324 eps_pop_bar/RER  cert +0.0329', +0.0269, -0.5079, 'KILL'),
    ('R3', 'ss1.-324 eps_ustar/x_pct  cert +0.3032', +0.2649, -0.2961, 'KILL'),
    ('R4', 'row 1.4  eps_s/ih_pct     cert -1.168 ', -0.237, +0.226, 'KILL'),
    ('R5', 'LOOPHOLE material->negl               ', +0.5, -0.001, 'KILL'),
    ('R6', 'LOOPHOLE negl->material               ', -0.001, +0.5, 'KILL'),
]

print('\n=== CLAUSE-3 KNIFE-EDGE CONTROLS ===')
print('  floor read from negl_floor.m = %.6e  (never typed in this file)' % c3.NEGL)
ok = True
for tag, desc, b, a, want in CASES:
    got = verdict(b, a)
    good = got == want
    ok = ok and good
    print('  %-4s %-38s %+11.6f -> %+11.6f  %-11s (want %-11s) : %s'
          % (tag, desc, b, a, got, want, good))

# ---- R7 negative control on the controls
wrong = (verdict(+0.5, -0.001) == 'NOT A KILL')     # MUST be False
r7 = not wrong and abs(c3.NEGL - 1e-2) < 1e-15
print('  %-4s %-38s %s' % ('R7', 'NEGATIVE: a wrong expectation is FALSE, floor == 1e-2', r7))
ok = ok and r7

print('\nCLAUSE-3 KNIFE-EDGE CONTROLS: %s\n' % ok)
sys.exit(0 if ok else 1)

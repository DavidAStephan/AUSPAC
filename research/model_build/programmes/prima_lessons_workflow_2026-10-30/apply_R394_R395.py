#!/usr/bin/env python3
"""apply_R394_R395.py -- the principal's rulings on row BC2.U (register §1.-1098, 2026-10-31: "approve both").
R394: the W3E-R wall is TIGHTENED, witness and planted control alike, 1e-2 -> 3e-3 (auspac/gates/pf_gates_auspac.m).
R395: four R0 rows join the slow-mode family as R385 did (auspac/aux/check_lr_neutrality.py). Usage: python3 apply_R394_R395.py --root <auspac dir>"""
import argparse, pathlib
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); a = ap.parse_args(); R = pathlib.Path(a.root)
def rep(t, old, new):
    assert t.count(old) == 1, 'apply_R394_R395: anchor found %d times: %r' % (t.count(old), old[:90]); return t.replace(old, new)
f = R/'gates'/'pf_gates_auspac.m'; t = f.read_text()
t = rep(t, "% the same v2 statistic against the T* solve must FIRE at the WALL's OWN bar (>= 1e-2, R371: a negative control shows the wall",
           "% ⚖ R394 (register §1.-1098): the wall is TIGHTENED to 3e-3, witness and plant alike: under BC2.U a permanent shock reaches the consumption target through house prices and wealth, AU_HH_COR's E(M) rose 3.0x and the plant, divided by it, read 4.90e-03: at 1e-2 the wall would MISS the defect. [superseded 1e-2]\n% the same v2 statistic against the T* solve must FIRE at the WALL's OWN bar (>= 3e-3, R371/R394: a negative control shows the wall")
t = rep(t, "w3invok = w3invok && w3inv < 1e-2;", "w3invok = w3invok && w3inv < 3e-3;   % R394: was 1e-2")
t = rep(t, "w3pcok = w3pc >= 1e-2;   % R371: the wall's own bar (W3E-R witness v2 < 1e-2)", "w3pcok = w3pc >= 3e-3;   % R371/R394: the wall's own bar (W3E-R witness v2 < 3e-3)")
t = rep(t, "vs T*: v2 %.2e >= 1e-2 (the wall bar, R371) -- %s\\n'", "vs T*: v2 %.2e >= 3e-3 (the wall bar, R371/R394) -- %s\\n'")
t = rep(t, "T* vs T*+60: %.2e (bar 1e-2) -- %s\\n'", "T* vs T*+60: %.2e (bar 3e-3, R394) -- %s\\n'")
f.write_text(t)
f = R/'aux'/'check_lr_neutrality.py'; t = f.read_text()
t = rep(t, "             ('LR4', 'eps_pibar_perm', 'MCE', 'AU_K')}\n", "             ('LR4', 'eps_pibar_perm', 'MCE', 'AU_K'), ('LR4', 'eps_pibar_perm', 'R0', 'AU_K')}   # R395: + the R0 row (+0.0524 vs tol 0.05 under BC2.U)\n")
t = rep(t, "R143_OWNER = 'Phase N3 (R143 slow capital mode, register §1.-687; R203 §1.-775; R385 §1.-1086)'\n",
"""R143_OWNER = 'Phase N3 (R143 slow capital mode, register §1.-687; R203 §1.-775; R385 §1.-1086; R395 §1.-1098)'
# ⚖ R395 (THE PRINCIPAL, 2026-10-31, register §1.-1098: "approve both", on §1.-1097 with its T = 500 test attached): under row BC2.U the dwelling stock overshoots slowly
# after a temporary shock (depreciation 0.7 %/q), still outside tol at T = 200 and transient: eps_i AU_K +0.0229 @Q200, +0.0002 @Q500; eps_pibar_au AU_K -0.0633 @Q200,
# -0.0009 @Q500 (evidence/bc2u_row/tail.txt). LR4/eps_pibar_perm/R0/AU_K joins R143_ROWS above. These three LR3 R0 rows are beyond the family's 3x tol, so each carries a
# NAMED cap, about 1.25x its measured dev@T; nothing else is widened, and a row beyond its cap still kills.
R395_CAP = {('LR3', 'eps_pibar_au', 'R0', 'AU_K'): 0.08, ('LR3', 'eps_pibar_au', 'R0', 'AU_KB_NM'): 0.045, ('LR3', 'eps_pibar_au', 'R0', 'K_over_YSTAR'): 0.055}
""")
t = rep(t, "            cap = max(R96_CAP * r['tol'], abs(ref - r['req']) if ref is not None else 0.0)   # ⚖ R99: no worse than the record\n",
           "            cap = max(R96_CAP * r['tol'], abs(ref - r['req']) if ref is not None else 0.0, R395_CAP.get(tuple(k), 0.0))   # ⚖ R99: no worse than the record; R395: a named cap\n")
t = rep(t, "    f5 = [('LR4', 'eps_pibar_perm', 'R0', 'AU_K', 0.0, 0.05, 0.2027, 0.2127, 0.1235, 'FAIL')]\n    case('S24 R143/R203/R385: a row of the arm OUTSIDE the ruled set (R0 AU_K) still KILLS', _syn(f5), 'ROWS | 1\\n', 'FAIL', True, 'NEW FAILURE LR4/eps_pibar_perm/R0/AU_K')\n",
"""    # R395 (§1.-1098) moved LR4/eps_pibar_perm/R0/AU_K INTO the family, so S24's control is now the R0 row of the OTHER capital object (AU_KB_NM), which stays outside it.
    f5 = [('LR4', 'eps_pibar_perm', 'R0', 'AU_KB_NM', 0.0, 0.05, 0.2027, 0.2127, 0.1235, 'FAIL')]
    case('S24 R143/R203/R385/R395: a row of the arm OUTSIDE the ruled set (R0 AU_KB_NM) still KILLS', _syn(f5), 'ROWS | 1\\n', 'FAIL', True, 'NEW FAILURE LR4/eps_pibar_perm/R0/AU_KB_NM')
    f5d = [('LR4', 'eps_pibar_perm', 'R0', 'AU_K', 0.0, 0.05, 0.0398, 0.0742, 0.0524, 'FAIL')]
    case('S24d R395: the ruled R0 AU_K row (BC2.U numbers) -> OPEN, disclosed, NO kill', _syn(f5d), 'ROWS | 1\\n', 'OPEN', False, 'R96 FAMILY')
    f5e = [('LR3', 'eps_pibar_au', 'R0', 'AU_K', 0.0, 0.01, 0.2023, -0.0436, -0.0633, 'FAIL')]
    case('S24e R395: the named cap admits the ruled LR3 row (BC2.U numbers), NO kill', _syn(f5e), 'ROWS | 1\\n', 'OPEN', False, 'R96 FAMILY')
    f5f = [('LR3', 'eps_pibar_au', 'R0', 'AU_K', 0.0, 0.01, 0.2023, -0.0436, -0.0900, 'FAIL')]
    case('S24f R395: beyond the named cap still KILLS', _syn(f5f), 'ROWS | 1\\n', 'FAIL', True, 'NEW FAILURE LR3/eps_pibar_au/R0/AU_K')
""")
f.write_text(t)
print('apply_R394_R395: applied (pf_gates_auspac.m, check_lr_neutrality.py)')

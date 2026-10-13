#!/usr/bin/env python3
"""apply_SP_B.py -- ROW SP.B (PREREG_SP_B.md; R204 filed item (a), §1.-781): the history of AU_PCOM_L is rebuilt on the RBA commodity
price index in US DOLLARS (GRCPAIUSD), the numeraire the simulation already uses (AU_DPCOM is driven by the US and China gaps and the
price equations convert to A$ with AU_E_L). One anchor in auspac/data/build_dbase.m; everything estimated or normalised on the history
re-estimates in the pilot. Usage: python3 apply_SP_B.py [--root <auspac dir>] [--dry]. Refuses a second run (sentinel ROW SP.B)."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
p = root / 'data' / 'build_dbase.m'; s = p.read_text(encoding='utf-8')
assert 'ROW SP.B' not in s, 'apply_SP_B: sentinel present -- refusing a second run'
R = [("pcom      = align_on(qkey(P.date), P.GRCPAIAD, mk);\n",
      "% ⭐ ROW SP.B (register §1.-804, PREREG_SP_B.md; R204 (a)): the US$ index, the numeraire the SIMULATION uses (AU_DPCOM is driven by the\n"
      "% US and China gaps; the price equations add AU_E_L to reach A$). The A$ index GRCPAIAD folded the A$ into the history only.\n"
      "pcom      = align_on(qkey(P.date), P.GRCPAIUSD, mk);\n"),
     ("%   AU_PCOM_L  — log RBA commodity price index (GRCPAIAD) from",
      "%   AU_PCOM_L  — log RBA commodity price index in US$ (GRCPAIUSD; ROW SP.B, was the A$ GRCPAIAD) from")]
for a, b in R:
    n = s.count(a); assert n == 1, ('apply_SP_B: anchor found %dx' % n, a[:70]); s = s.replace(a, b)
if '--dry' in sys.argv: print('apply_SP_B: DRY -- %d anchors once (%s)' % (len(R), p)); sys.exit(0)
p.write_text(s, encoding='utf-8'); print('apply_SP_B: edited', p)

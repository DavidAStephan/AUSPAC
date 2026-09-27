#!/usr/bin/env python3
"""apply_NL4E3r_tags.py -- construction fix for row NL4-E3r (register 1.-664): supply.m's block report prints the 8 au_ldsh_*
launch shares as TAGGED value lines (<- DERIVED), so Check V sees their provenance. apply_NL4E3.py set them but never tagged
them, so Check V FAILed with 8 untagged live parameters -- the E4a amendment's N5 class. Report text only; no model or value change.
Anchor asserted once; sentinel refuses a second run.  Usage: python3 apply_NL4E3r_tags.py [--root <dd_twin dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL4-E3r TAGS'
p = R / 'blocks' / 'supply.m'; t = p.read_text()
if SENT in t: sys.exit('apply_NL4E3r_tags: already applied')
a = ("fprintf(fid, '\\nROW NL4-E3 CONTROL C-E3: law_B==dbase.AU_YHAT_NM to %.3e; arm L max|law_A-law_B|=%.6e (bar 1.469823e-04); K-ID %.3e\\n', ...\n"
     "    e3resid, e3armL, e3kid);\n")
if t.count(a) != 1: sys.exit('apply_NL4E3r_tags: anchor found %d times, expected 1' % t.count(a))
t = t.replace(a, a + ("for e3i = 1:numel(e3names)   % " + SENT + " (register 1.-664): Check V provenance tags for the 8 launch shares\n"
     "    fprintf(fid, '  %-24s = %+.10f   <- DERIVED: the REAL launch expenditure share D_j/AU_YER at the twin launch quarter (R114; ydom_launch_shares.m)\\n', e3names{e3i}, pval(e3names{e3i}));\n"
     "end\n"))
p.write_text(t); print('apply_NL4E3r_tags: supply.m report now tags the 8 au_ldsh_* as DERIVED')

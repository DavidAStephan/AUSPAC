#!/usr/bin/env python3
"""apply_SP_C1v3.py -- ROW SP.C1 v3 Tier 0 candidate (register §1.-811), on a tree where apply_SP_C1.py (+ apply_SP_C2.py) ran: the hours
host's growth leg reads the CHANGE OF THE OUTPUT GAP, diff(AU_Y_GAP), instead of market GVA growth diff(log(AU_Q_NM)) -- supply-neutral
by construction (SPCC1's kill: the leg read efficiency-driven growth as a labour requirement, §1.-810). The block re-estimates the hours
host under the set rule (R214). AU_Y_GAP enters the block as an exogenous input (as AU_Q_NM did) and resolves to the live identity in the
joint model. Usage: python3 apply_SP_C1v3.py [--root <auspac dir>] [--dry]. Anchors once; refuses a second run (sentinel ROW SP.C1 v3)."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
EDITS = {}
def load(rel):
    if rel not in EDITS: EDITS[rel] = (root / rel).read_text(encoding='utf-8')
    return EDITS[rel]
def rep(rel, old, new, count=1):
    s = load(rel); n = s.count(old); assert n == count, 'apply_SP_C1v3: %s: anchor %dx (want %d): %r' % (rel, n, count, old[:90]); EDITS[rel] = s.replace(old, new)
E = 'blocks/employment.mod'
assert 'ROW SP.C1' in load(E) and 'ROW SP.C1 v3' not in load(E), 'apply_SP_C1v3: needs apply_SP_C1.py and must not have run'
rep(E, "AU_Q_NM   // ROW DP5 (R142, register 1.-683): MARKET GVA, the host's own coverage (was AU_YER, whose only reader was the growth leg)",
       "AU_Y_GAP   // ROW SP.C1 v3 (register §1.-811): the growth leg reads the CHANGE of the output gap (was market GVA growth, ROW DP5)")
rep(E, "  + au_l_dy*diff(log(AU_Q_NM))   //", "  + au_l_dy*diff(AU_Y_GAP)   // ROW SP.C1 v3: supply-neutral (was diff(log(AU_Q_NM))) //")
X = 'blocks/employment_xcovid_nls.m'
rep(X, "A1 = 'AU_Q_NM   // ROW DP5';", "A1 = 'AU_Y_GAP   // ROW SP.C1 v3';")
rep(X, "A3 = '  + au_l_dy*diff(log(AU_Q_NM))';", "A3 = '  + au_l_dy*diff(AU_Y_GAP)';")
M = 'blocks/employment.m'
rep(M, "% ROW DP5 (R142): the growth leg's regressor is market GVA", "% ROW SP.C1 v3: the growth leg's regressor is now dAU_Y_GAP (AU_Q_NM stays in the sample filter only)")
if '--dry' in sys.argv: print('apply_SP_C1v3: DRY -- anchors found; %d files' % len(EDITS)); sys.exit(0)
for rel, t in EDITS.items(): (root / rel).write_text(t, encoding='utf-8'); print('apply_SP_C1v3: edited', root / rel)

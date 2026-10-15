#!/usr/bin/env python3
"""apply_SP_G.py -- ROW SP.G (R233, PREREG_SP_G.md; register §1.-840): household wealth enters the consumption target as a LEVEL term
(au_c_w*AU_WEALTH_GAP(-1)), the ECB-BASE form; the -au_c_w*AU_YH_INC_AGG(-1) piece (left by SP.E, which made a fall in household income raise
the target) is removed, and AU_YH_INC_AGG leaves the block's varexo list (no other reader in the block). Usage: apply_SP_G.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_G: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
D = 'blocks/consumption.mod'
assert 'ROW SP.G' not in (root / D).read_text(encoding='utf-8'), 'apply_SP_G: sentinel present'
rep(D, "               + au_c_w *AU_WEALTH_GAP(-1)      - au_c_w *AU_YH_INC_AGG(-1);",
       "  // ⭐ ROW SP.G (R233, register §1.-840): wealth as a LEVEL term, the ECB-BASE form (eta_D). The -au_c_w*AU_YH_INC_AGG(-1) piece is gone: with\n"
       "  // the income tilts dropped (SP.E) it made a FALL in household income RAISE the target. Taken on theory against the dynamic fit (SP.G Tier 0:\n"
       "  // the relative form fits the host 4 BIC better; disclosed).\n"
       "               + au_c_w *AU_WEALTH_GAP(-1);")
rep(D, "AU_TR_H_REAL_GAP\nAU_YH_INC_AGG\nAU_WEALTH_GAP", "AU_TR_H_REAL_GAP\nAU_WEALTH_GAP")
if DRY: print('apply_SP_G: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_G: edited', root / rel)

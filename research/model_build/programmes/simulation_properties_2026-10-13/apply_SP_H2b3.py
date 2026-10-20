#!/usr/bin/env python3
"""apply_SP_H2b3.py -- ROW SP.H2b3 (RULING R292, PREREG_SP_H2b3.md; register §1.-930): the SP.H2b2 estimator's commodity regressor counted ONCE, as the
model uses it in simulation. On history AU_DPCOM = dAU_PCOM_L and AU_PCOM_BAR = AU_PCOM_L, so 100*AU_DPCOM + 100*dAU_PCOM_BAR double-counted every
commodity change and halved the estimate. Requires SP.H2b2. Usage: apply_SP_H2b3.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2b3: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PM = 'blocks/prices.m'
s0 = (root / PM).read_text(encoding='utf-8')
assert 'ROW SP.H2b2' in s0, 'apply_SP_H2b3: SP.H2b2 is not applied'
assert 'ROW SP.H2b3' not in s0, 'apply_SP_H2b3: sentinel present'
rep(PM, "h2b2_x0 = 100*dpcom_f + [NaN; diff(eL)] + 100*eps_id;\n",
        "% ⚖ ROW SP.H2b3 (RULING R292, register §1.-930): the commodity change counted ONCE. On history AU_DPCOM = dAU_PCOM_L and AU_PCOM_BAR = AU_PCOM_L\n"
        "% (build_dbase.m:996-997), so the law's 100*AU_DPCOM + 100*dAU_PCOM_BAR is TWICE the change here and ONCE in simulation (AU_DPCOM is the cyclical\n"
        "% growth there). [superseded 2026-10-21, row SP.H2b3] h2b2_x0 = 100*dpcom_f + [NaN; diff(eL)] + 100*eps_id (the double count; R290's 0.46).\n"
        "h2b2_x0 = [NaN; 100*diff(dbase.AU_PCOM_L.data)] + [NaN; diff(eL)];\n")
rep(PM, "    h2b2_tag = sprintf('ESTIMATED (ROW SP.H2b2, R290: FY slope %.4f se %.4f, t %.1f vs 0, %.1f vs the ported law''s %.3f; T %d FYs; s %.4f x ported)', ...\n",
        "    h2b2_tag = sprintf('ESTIMATED (ROW SP.H2b3, R292 on R290: FY slope %.4f se %.4f on the single-counted regressor, t %.1f vs 0, %.1f vs the ported law''s %.3f; T %d FYs; s %.4f x ported)', ...\n")
if DRY: print('apply_SP_H2b3: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2b3: edited', root / rel)

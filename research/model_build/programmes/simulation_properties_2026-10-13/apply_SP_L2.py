#!/usr/bin/env python3
"""apply_SP_L2.py -- ROW SP.L2 (R264, PREREG_SP_L2.md Addendum C; register §1.-882): the dwelling host error-corrects to the composite target its PAC
expectation forecasts, AU_IH_O + au_ih_hat_w*AU_IH_HAT -- the ECB-BASE structure (WP 2315 eq. 14), the SP.K4b edit for dwellings. The four housing
legs (user cost, dwellings per head, house price, new-dwelling relative price) leave the live target: on Australian data they are insignificant except
dwellings per head, which is significant and wrong-signed (R265: zero). Usage: apply_SP_L2.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_L2: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
B = 'blocks/dwelling.mod'
assert 'ROW SP.L2' not in (root / B).read_text(encoding='utf-8'), 'apply_SP_L2: sentinel present'
rep(B, "  AU_IH_TARGET_tmp = AU_IH_O + au_ih_uc*AU_UC_H_GAP(-1) + a_ih_hd_w*AU_HD_GAP(-1) + au_ih_ph*AU_PH_GAP(-1)\n"
       "                   - au_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100);",
       "  // ⭐ ROW SP.L2 (R264/R265, register §1.-882): the live target IS the composite the PAC expectation forecasts -- the ECB-BASE structure\n"
       "  // (WP 2315 eq. 14), as ROW SP.K4b did for business investment. The four legs above (user cost, dwellings per head, house price, new-dwelling\n"
       "  // relative price) are no longer in the live law: on AU data (SP.L2 Tier 0) the composite fits as well (BIC -696.63 vs -696.70), uc/ph/pnew are\n"
       "  // insignificant and dwellings per head is significant and WRONG-signed (-9.9, t -3.5; R265). The rate reaches dwellings through the belief's\n"
       "  // rate and inflation gaps, house prices through the capital-gains leg au_ih_ceg. [superseded 2026-10-16, row SP.L2] the live line was\n"
       "  //   AU_IH_O + au_ih_uc*AU_UC_H_GAP(-1) + a_ih_hd_w*AU_HD_GAP(-1) + au_ih_ph*AU_PH_GAP(-1) - au_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100)\n"
       "  AU_IH_TARGET_tmp = AU_IH_O + au_ih_hat_w*AU_IH_HAT;")
rep(B, "// aggregate() resolves both against their live owner in the joint model.\nAU_P_IH_L\nAU_P_C_L\n;",
       "// aggregate() resolves both against their live owner in the joint model.\n"
       "// [superseded 2026-10-16, row SP.L2] AU_P_IH_L and AU_P_C_L were declared here for the new-dwelling relative-price leg; the leg left the live\n"
       "// target, so the block no longer reads them (Dynare's strict check refuses an unused varexo). dwelling.m still reads them from the dbase.\n;")
if DRY: print('apply_SP_L2: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_L2: edited', root / rel)

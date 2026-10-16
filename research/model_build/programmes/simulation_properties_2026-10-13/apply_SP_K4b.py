#!/usr/bin/env python3
"""apply_SP_K4b.py -- ROW SP.K4b (R257, PREREG_SP_K4b.md; register §1.-873): business investment's live error-correction target becomes the composite the
PAC expectation forecasts (AU_IB_NM_O + au_binv_hat_w*AU_IB_NM_HAT), the ECB-BASE PAC structure, in place of AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP(-1)
(disclosure 34's double count). Usage: apply_SP_K4b.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_K4b: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
B = 'blocks/business_inv.mod'
assert 'ROW SP.K4b' not in (root / B).read_text(encoding='utf-8'), 'apply_SP_K4b: sentinel present'
rep(B, "  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP(-1);",
       "  // ⭐ ROW SP.K4b (R257, register §1.-873): the live target is the COMPOSITE the PAC expectation forecasts (trend + the belief component), the\n"
       "  // ECB-BASE structure (WP 2315 eq. 14: the expectation is the PV of the SAME target's changes); it was O + sigma_nm_w*AU_RKB_GAP(-1), a\n"
       "  // different object from the one the expectation forecasts (disclosure 34). The user cost reaches the target through AU_IB_NM_HAT.\n"
       "  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + au_binv_hat_w*AU_IB_NM_HAT;")
if DRY: print('apply_SP_K4b: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_K4b: edited', root / rel)

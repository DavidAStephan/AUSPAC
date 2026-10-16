#!/usr/bin/env python3
"""apply_SP_K6.py -- ROW SP.K6 (PREREG_SP_K6.md; register §1.-863): actual output in the business-investment target, the FR-BDF / ECB-BASE scale.
The live target gains + au_binv_qtar*AU_Y_GAP(-1) (GDP against CES potential, the ECB-BASE object; stationary on history), au_binv_qtar = 1
IMPOSED (both references' unit elasticity; the AU estimate 2.1, s.e. 11.2, does not reject it). The trend part, the growth-neutrality term and
the expectation components are unchanged. Usage: apply_SP_K6.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_K6: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
B, M = 'blocks/business_inv.mod', 'blocks/business_inv.m'
assert 'ROW SP.K6' not in (root / B).read_text(encoding='utf-8'), 'apply_SP_K6: sentinel present'
rep(B, "au_binv_kacc\nau_theta_kq", "au_binv_kacc\nau_binv_qtar   // ROW SP.K6: the target's weight on the aggregate output gap\nau_theta_kq")
rep(B, "au_binv_kacc    = 0;        // ROW SP.K4 (R242): the capital-gap pull OFF (AU data -0.035, t -2.35, wrong-signed)",
       "au_binv_kacc    = 0;        // ROW SP.K4 (R242): the capital-gap pull OFF (AU data -0.035, t -2.35, wrong-signed)\n"
       "au_binv_qtar    = 1;        // ROW SP.K6: actual output in the target at unit elasticity (FR-BDF eq. 63, ECB-BASE eq. 13), IMPOSED")
rep(B, "  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP(-1);",
       "  // ⭐ ROW SP.K6 (register §1.-863): ACTUAL output in the target, the references' scale (FR-BDF: market value added; ECB-BASE: GDP). With\n"
       "  // q = trend + gap, the gap AU_Y_GAP(-1) (GDP vs CES potential; stationary on history, -0.002 pp/q) is added at unit elasticity; the trend\n"
       "  // AU_ELS_L stays in AU_IB_NM_O. The non-mining VA gap was not used: it trends -0.12 pp/q on history (SP.K6 Tier 0).\n"
       "  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP(-1) + au_binv_qtar*AU_Y_GAP(-1);")
rep(M, "fprintf(fid, '  %-24s = %+.10f   (unit scale elasticity on AU_ELS_L)\\n', 'au_binv_scale', pval('au_binv_scale'));",
       "fprintf(fid, '  %-24s = %+.10f   (unit scale elasticity on AU_ELS_L)\\n', 'au_binv_scale', pval('au_binv_scale'));\n"
       "fprintf(fid, '  %-24s = %+.10f   (ROW SP.K6: unit elasticity on the aggregate output gap in the live target -- actual output in the target,\\n', 'au_binv_qtar', pval('au_binv_qtar'));\n"
       "fprintf(fid, '                              FR-BDF eq. 63 / ECB-BASE eq. 13; AU estimate 2.1 (s.e. 11.2) does not reject 1)\\n');")
if DRY: print('apply_SP_K6: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_K6: edited', root / rel)

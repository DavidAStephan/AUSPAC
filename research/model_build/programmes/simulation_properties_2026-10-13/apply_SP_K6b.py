#!/usr/bin/env python3
"""apply_SP_K6b.py -- ROW SP.K6, part b (R250, register §1.-864): the non-mining business-investment EC is CALIBRATED at 0.07 -- the top of the
Australian PAC-consistent interval on the landed specification (0.002..0.070 with L1 0.33 held; FR-BDF's 0.096 rejected, LR 8.5; SP.K6 Tier 0),
nearest FR-BDF; the h vector re-mints in the block as usual. Usage: apply_SP_K6b.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_K6b: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
M = 'blocks/business_inv.m'
assert 'ROW SP.K6b' not in (root / M).read_text(encoding='utf-8'), 'apply_SP_K6b: sentinel present'
rep(M, "set_param_value('au_ecm_pac_binv', pprod('b0_ib'));",
       "set_param_value('au_ecm_pac_binv', 0.07);   % ⭐ ROW SP.K6b (R250, §1.-864): CALIBRATED -- top of the AU interval 0.002..0.070 (FR-BDF's b0_ib 0.096 rejected, LR 8.5)")
rep(M, "port_ok = abs(pval('au_ecm_pac_binv') - pprod('b0_ib')) < 1e-12 &&", "port_ok = abs(pval('au_ecm_pac_binv') - 0.07) < 1e-12 &&")
rep(M, "fprintf(fid, '  %-24s = %+.10f   <- b0_ib\\n', 'au_ecm_pac_binv', pval('au_ecm_pac_binv'));\n", "")
rep(M, "fprintf(fid, '  %-24s = %+.10f   (R242: the ported lambda_kacc 0.05 rejected, AU estimate -0.035 t -2.35 wrong-signed)\\n', 'au_binv_kacc', pval('au_binv_kacc'));",
       "fprintf(fid, '  %-24s = %+.10f   (R242: the ported lambda_kacc 0.05 rejected, AU estimate -0.035 t -2.35 wrong-signed)\\n', 'au_binv_kacc', pval('au_binv_kacc'));\n"
       "fprintf(fid, '  %-24s = %+.10f   (ROW SP.K6b, R250: top of the AU PAC-consistent interval 0.002..0.070 with L1 0.33; FR-BDF''s 0.096 rejected, LR 8.5)\\n', 'au_ecm_pac_binv', pval('au_ecm_pac_binv'));")
rep(M, "fprintf(fid, '  au_ecm_pac_binv native %+.10f   ported %+.10f   ratio %.2fx\\n',", "fprintf(fid, '  au_ecm_pac_binv native %+.10f   calibrated %+.10f   ratio %.2fx\\n',")
if DRY: print('apply_SP_K6b: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_K6b: edited', root / rel)

#!/usr/bin/env python3
"""apply_SP_K5.py -- ROW SP.K5 (R255, PREREG_SP_K5.md; register §1.-871): the mining-investment host's speeds take their Australian
PAC-consistent estimates, EC 0.02 (95 % interval 0.010..0.030; the ported 0.1269 rejected, LR 107) and L1 0.30 (set 0.15..0.45; the ported
0.0742 rejected); the commodity-price leg keeps its ported 0.0986 (not rejected). model/pf_termpe.m's derived prose follows (Check MF S5g: mining
becomes the slowest of the ten au_ecm_pac_*). Usage: apply_SP_K5.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_K5: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
M, T = 'blocks/mining.m', 'model/pf_termpe.m'
assert 'ROW SP.K5' not in (root / M).read_text(encoding='utf-8'), 'apply_SP_K5: sentinel present'
rep(M, "set_param_value('au_ecm_pac_mining', pprod('b0_ibm'));",
       "set_param_value('au_ecm_pac_mining', 0.02);   % ⭐ ROW SP.K5 (R255, §1.-871): ESTIMATED, PAC-consistent profile (interval 0.010..0.030; b0_ibm 0.1269 rejected, LR 107)")
rep(M, "set_param_value('au_ib_m_pac_L1',    pprod('b1_ibm'));",
       "set_param_value('au_ib_m_pac_L1',    0.30);   % ⭐ ROW SP.K5 (R255): ESTIMATED jointly (set 0.15..0.45; b1_ibm 0.0742 rejected)")
rep(M, "port_ok = abs(pval('au_ecm_pac_mining') - pprod('b0_ibm')) < 1e-12 && abs(pval('au_ib_m_pac_L1') - pprod('b1_ibm')) < 1e-12",
       "port_ok = abs(pval('au_ecm_pac_mining') - 0.02) < 1e-12 && abs(pval('au_ib_m_pac_L1') - 0.30) < 1e-12")
rep(M, "fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P63 under R3) ====\\n');\n"
       "fprintf(fid, '  %-24s = %+.10f   <- b0_ibm\\n', 'au_ecm_pac_mining', pval('au_ecm_pac_mining'));\n"
       "fprintf(fid, '  %-24s = %+.10f   <- b1_ibm\\n', 'au_ib_m_pac_L1', pval('au_ib_m_pac_L1'));\n",
       "fprintf(fid, '=== estimated (ROW SP.K5, R255 -- PAC-consistent concentrated NLS, h re-minted per grid point, ex-2020/21; grid optimum) ===\\n');\n"
       "fprintf(fid, '  %-24s = %+.10f   (95%% LR interval 0.010..0.030; production b0_ibm 0.1269 rejected, LR 107)\\n', 'au_ecm_pac_mining', pval('au_ecm_pac_mining'));\n"
       "fprintf(fid, '  %-24s = %+.10f   (95%% LR set 0.15..0.45; production b1_ibm 0.0742 rejected)\\n', 'au_ib_m_pac_L1', pval('au_ib_m_pac_L1'));\n"
       "fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P63 under R3) ====\\n');\n")
rep(T, """% a 14-quarter half-life needs ec = 0.028882, which is below EVERY live ec, and even across all
% ten au_ecm_pac_* (four of which are no longer MCE hosts) the band tops out at 9.989 q. So the""",
       """% a 14-quarter half-life needs ec = 0.028882, which is below every live MCE-host ec; across all
% ten au_ecm_pac_* (four of which are no longer MCE hosts) the band tops out at 17.155 q, the mining host's
% (not an MCE host) since ROW SP.K5 (R255: its ec 0.1269 -> 0.02; was 9.989 q). So the""")
if DRY: print('apply_SP_K5: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_K5: edited', root / rel)

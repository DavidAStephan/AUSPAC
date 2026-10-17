#!/usr/bin/env python3
"""apply_SP_P4.py -- ROW SP.P4 (R268, PREREG_SP_P3.md Addendum D): the core price host's speeds take their Australian PAC-consistent estimates on
the VALUE-ADDED price history of row SP.P3: EC 0.08 (95 % 0.040..0.120, ex-2020/21; the ported b0_pQ 0.2577 rejected, LR 55) and L1 0.00
(-0.15..+0.15; the ported 0.3037 rejected). Set after the port loop and BEFORE the expectation re-mint. Requires apply_SP_P3.py (the history).
model/pf_termpe.m's derived prose follows (Check MF S5f: the price host leaves the under-1 %-at-20-quarters set). Usage: apply_SP_P4.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_P4: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
M, T = 'blocks/prices.m', 'model/pf_termpe.m'
assert 'ROW SP.P4' not in (root / M).read_text(encoding='utf-8'), 'apply_SP_P4: sentinel present'
rep(M, "for fn = fieldnames(port_host)', set_param_value(fn{1}, port_host.(fn{1})); end\n",
       "for fn = fieldnames(port_host)', set_param_value(fn{1}, port_host.(fn{1})); end\n"
       "% ⭐ ROW SP.P4 (R268, register §1.-893): the speeds are ESTIMATED on the value-added price history (row SP.P3) by a PAC-consistent profile\n"
       "% (h re-minted per grid point, ex-2020Q1-2021Q4): EC 0.08 (95 % 0.040..0.120; b0_pQ 0.2577 rejected, LR 55), L1 0.00 (-0.15..+0.15).\n"
       "set_param_value('au_ecm_pac_pq', 0.08); set_param_value('au_pq_pac_L1', 0.0); port_host.au_pq_pac_L1 = 0.0;\n"
       "L1p_tag = 'ESTIMATED (ROW SP.P4, R268: PAC-consistent profile on the VA price, ex-2020/21; set -0.15..+0.15; the ported 0.3037 rejected)';\n")
rep(M, "port_ok = abs(pval('au_ecm_pac_pq') - pprod('b0_pQ'))        < 1e-12 ...",
       "port_ok = abs(pval('au_ecm_pac_pq') - 0.08)                  < 1e-12 ...   % ROW SP.P4")
rep(M, "fprintf(fid, '  %-24s = %+.10f   <- b0_pQ        (1:1, both EC gaps own-unit)\\n', ...",
       "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.P4, R268: 95%% 0.040..0.120 on the VA price; b0_pQ 0.2577 rejected)\\n', ...")
rep(T, "two of the six retain under 1 % at 20 quarters [ROW SP.L1: was three -- dwellings left that set].",
       "one of the six retain under 1 % at 20 quarters [ROW SP.P4: was two -- the price host left that set at ec 0.08; ROW SP.L1: was three].")
if DRY: print('apply_SP_P4: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_P4: edited', root / rel)

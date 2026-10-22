#!/usr/bin/env python3
"""apply_SP_M6.py -- ROW SP.M6 (PREREG_SP_M6.md; RULING R307, register §1.-954): AU_IB_M and AU_IB_NM's histories are the two-level Denton of
data/business_investment_q.csv (data/build_business_investment_q.py): the annual 5204 industry benchmarks kept, the combined quarterly movement on 5206
private business investment, split by the capex-based mining share -- replacing the industry Denton series read directly (mining_investment_quarterly_cvm.csv
and the panel's au_nm_investment_cvm). No equation, parameter or declaration change. Usage: apply_SP_M6.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M6: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD = 'data/build_dbase.m'
assert 'ROW SP.M6' not in (root / BD).read_text(encoding='utf-8'), 'apply_SP_M6: sentinel present'
rep(BD, "AU_IB_NM   = T.au_nm_investment_cvm / M_PER_BN;      % $m -> $bn\n",
        "AU_IB_NM   = T.au_nm_investment_cvm / M_PER_BN;      % $m -> $bn\n"
        "% ⭐ ROW SP.M6 (register §1.-954/-955, R307): both investment histories are the TWO-LEVEL Denton -- the annual 5204 industry benchmarks kept, the\n"
        "% combined quarterly MOVEMENT on 5206 private business investment (A2304095K), split by the capex-based mining share (data/business_investment_q.csv,\n"
        "% data/build_business_investment_q.py). [superseded 2026-10-22, row SP.M6] the one-level industry Denton series (q/q growth corr 0.59 with 5206).\n"
        "m6_B = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'business_investment_q.csv'), 'TextType', 'string'), 'business_investment_q.csv');\n"
        "m6_k = str2double(extractBefore(m6_B.date, 'Q'))*4 + str2double(extractAfter(m6_B.date, 'Q')) - 1;\n"
        "m6_m = align_on(m6_k, m6_B.ib_m, mk) / M_PER_BN; m6_n = align_on(m6_k, m6_B.ib_nm, mk) / M_PER_BN;   % $m -> $bn\n"
        "assert(isequal(isfinite(m6_m), isfinite(AU_IB_M)) && isequal(isfinite(m6_n), isfinite(AU_IB_NM)), ...\n"
        "    'build_dbase ROW SP.M6: the reconciled series do not cover exactly the quarters the industry series did');\n"
        "fprintf('build_dbase ROW SP.M6: business investment reconciled -- level ratio to the old series: mining %.3f..%.3f, non-mining %.3f..%.3f\\n', ...\n"
        "        min(m6_m./AU_IB_M), max(m6_m./AU_IB_M), min(m6_n./AU_IB_NM), max(m6_n./AU_IB_NM));\n"
        "AU_IB_M = m6_m; AU_IB_NM = m6_n;\n")
if DRY: print('apply_SP_M6: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M6: edited', root / rel)

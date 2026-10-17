#!/usr/bin/env python3
"""apply_SP_P3.py -- ROW SP.P3 (R267, PREREG_SP_P3.md): the core price AU_PQ_NM's HISTORY becomes the market-sector GVA deflator (SP.P1d,
data/au_industry_deflators_q.csv `defl_market`) instead of the DFD deflator that register §1.-245(7) ruled the permanent substitute when no quarterly
VA deflator existed. CLONE ONLY until the principal rules. Usage: apply_SP_P3.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_P3: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
D = 'data/build_dbase.m'
assert 'ROW SP.P3' not in (root / D).read_text(encoding='utf-8'), 'apply_SP_P3: sentinel present'
rep(D, "AU_PQ_NM = align_on(qkey(PDEF.date), PDEF.dfd_ipd, mk);   % index, same class as AU_PQ (au_cpi)",
       "% ⭐ ROW SP.P3 (R267, register §1.-891): the history is the MARKET-SECTOR GVA DEFLATOR (data/au_industry_deflators_q.csv `defl_market`, built by\n"
       "% data/build_industry_deflators_q.py from ABS 5204 Table 5 annual current-price GVA, Denton-benchmarked on 5206 quarterly volumes x the GDP IPD;\n"
       "% 2023-24 = 100) -- a VALUE-ADDED price, so the import-price wedge disclosed above is gone. [superseded 2026-10-18, row SP.P3] the DFD deflator.\n"
       "IND_DEFL = readtable(fullfile(root, '..', '..', 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string');\n"
       "kq_pq = str2double(extractBefore(IND_DEFL.date, 5))*4 + str2double(extractAfter(IND_DEFL.date, 5)) - 1;   % the same key as qkey: year*4 + quarter-1\n"
       "AU_PQ_NM = align_on(kq_pq, IND_DEFL.defl_market, mk);   % index, same class as AU_PQ (au_cpi)\n"
       "assert(sum(isfinite(AU_PQ_NM)) > 100, 'build_dbase ROW SP.P3: the market GVA deflator covers only %d panel quarters', sum(isfinite(AU_PQ_NM)));")
if DRY: print('apply_SP_P3: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_P3: edited', root / rel)

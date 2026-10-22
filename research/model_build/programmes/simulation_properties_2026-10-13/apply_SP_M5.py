#!/usr/bin/env python3
"""apply_SP_M5.py -- ROW SP.M5 (PREREG_SP_M5.md; RULING R300, register §1.-945): AU_RKB_GAP's history is the RBA 10-year INDEXED bond yield / 4, demeaned
(its 2013Q3..2014Q3 hole filled from the 10y nominal yield less market economists' 2-year expectations, level-matched -- data/real_rate_q.csv,
data/build_real_rate_q.py), replacing 10y/4 minus REALISED q/q CPI inflation. The header comments of build_dbase.m for AU_RKB_GAP and AU_PCOM_L corrected
(the latter stale since ROW SP.H5). financial.m re-estimates au_rkb_i10y / au_rkb_ar_L1 on the new history every pilot (no code change there).
Usage: apply_SP_M5.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M5: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD = 'data/build_dbase.m'
assert 'ROW SP.M5' not in (root / BD).read_text(encoding='utf-8'), 'apply_SP_M5: sentinel present'
rep(BD, "r_10y_q    = i_10y_q - pi_au_q_pre;\nAU_RKB_GAP = r_10y_q - mean(r_10y_q, 'omitnan');\n",
        "% ⭐ ROW SP.M5 (register §1.-945/-947, R300): the real long rate is the RBA 10-year INDEXED bond yield (F2), its 2013Q3..2014Q3 hole filled from the\n"
        "% 10y yield less market economists' 2-year expectations (G3), level-matched at the hole's edges -- data/real_rate_q.csv (data/build_real_rate_q.py).\n"
        "% [superseded 2026-10-22, row SP.M5] r_10y_q = i_10y_q - pi_au_q_pre: REALISED quarterly CPI inflation standing in for expected (the 2000Q3 GST spike).\n"
        "m5_R = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'real_rate_q.csv'), 'TextType', 'string'), 'real_rate_q.csv');\n"
        "m5_k = str2double(extractBefore(m5_R.date, 'Q'))*4 + str2double(extractAfter(m5_R.date, 'Q')) - 1;\n"
        "r_10y_q    = align_on(m5_k, m5_R.rr, mk) / 4;          % percent/annum -> percent/quarter (the visible bridge)\n"
        "assert(sum(isfinite(r_10y_q)) > auspac_min_obs(100), 'build_dbase ROW SP.M5: the real rate matched only %d panel quarters', sum(isfinite(r_10y_q)));\n"
        "AU_RKB_GAP = r_10y_q - mean(r_10y_q, 'omitnan');\n")
rep(BD, "%   AU_RKB_GAP — business user-cost gap proxy, PERCENT PER QUARTER, demeaned: the\n"
        "%                real 10y rate (au_10y/4 - realised quarterly CPI inflation). The\n",
        "%   AU_RKB_GAP — business user-cost gap proxy, PERCENT PER QUARTER, demeaned: the\n"
        "%                real 10y rate -- since ROW SP.M5 the RBA 10-year indexed bond yield / 4\n"
        "%                ([superseded 2026-10-22] au_10y/4 - realised quarterly CPI inflation). The\n")
rep(BD, "%   AU_PCOM_L  — log RBA commodity price index (GRCPAIAD) from\n"
        "%                data/model_data_quarterly.csv (read-only). The I(1) driver of the\n",
        "%   AU_PCOM_L  — log REAL US$ commodity price (ROW SP.H5: the RBA US$ index over the US CPI,\n"
        "%                data/real_commodity_prices_q.csv; [superseded 2026-10-19] log GRCPAIAD, the\n"
        "%                nominal A$ index). The I(1) driver of the\n")
if DRY: print('apply_SP_M5: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M5: edited', root / rel)

#!/usr/bin/env python3
"""apply_SP_M3.py -- ROW SP.M3 (PREREG_SP_M3.md; R291 item 5, audit M3): the mortgage rate AU_I_LH's history is the RBA F5 standard variable housing rate
(data/mortgage_rate_q.csv, data/build_mortgage_rate_q.py), not its law run on the cash rate; res_AU_I_LH = data minus the law on data lags (set explicitly).
Usage: apply_SP_M3.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M3: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM = 'blocks/financial.m'
assert 'ROW SP.M3' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_M3: sentinel present'
rep(FM, "dbase.AU_I_LH = dseries(rc_lh, dbase.dates(1), 'AU_I_LH');\n",
        "% ⭐ ROW SP.M3 (register §1.-934, audit M3): DATA OVERLAY -- AU_I_LH's history is the RBA F5 standard variable housing rate (FILRHLBVS, quarterly mean;\n"
        "% data/mortgage_rate_q.csv), % p.a. / 4 = %/q (the visible bridge), carried flat beyond its end; res_AU_I_LH = data minus the law on data lags.\n"
        "% [superseded 2026-10-21, row SP.M3] the law's history on AU_I_AU (the data file was only a comparator).\n"
        "m3_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'mortgage_rate_q.csv'), 'TextType', 'string'), 'mortgage_rate_q.csv');\n"
        "m3_k = str2double(extractBefore(m3_T.date, 'Q'))*4 + str2double(extractAfter(m3_T.date, 'Q')) - 1;\n"
        "m3_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m3_kr = m3_q1(1)*4 + m3_q1(2) - 1 + (0:nT-1)';\n"
        "m3_d = arrayfun(@(k) h2a_pick(m3_T.mortgage_rate_ann_pct, m3_k, k), m3_kr)/4;\n"
        "m3_f1 = find(isfinite(m3_d), 1); m3_f2 = find(isfinite(m3_d), 1, 'last'); assert(~isempty(m3_f1) && m3_f1 == 1, 'financial ROW SP.M3: the mortgage rate does not cover the first quarter');\n"
        "m3_d(m3_f2+1:end) = m3_d(m3_f2); m3_res = zeros(nT, 1);\n"
        "for t = 2:nT\n"
        "    if isfinite(rc_iau(t)), m3_res(t) = m3_d(t) - (port_rc.au_rho_lh*m3_d(t-1) + (1-port_rc.au_rho_lh)*(port_rc.au_omega_lh*rc_iau(t) + port_rc.au_spread_lh)); end\n"
        "end\n"
        "rc_lh = m3_d;\n"
        "dbase.res_AU_I_LH = dseries(m3_res, dbase.dates(1), 'res_AU_I_LH');\n"
        "fprintf('financial ROW SP.M3: AU_I_LH on DATA (F5 FILRHLBVS / 4) -- residual mean %+.4f sd %.4f %%/q\\n', mean(m3_res(2:end)), std(m3_res(2:end)));\n"
        "dbase.AU_I_LH = dseries(rc_lh, dbase.dates(1), 'AU_I_LH');\n")
if DRY: print('apply_SP_M3: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M3: edited', root / rel)

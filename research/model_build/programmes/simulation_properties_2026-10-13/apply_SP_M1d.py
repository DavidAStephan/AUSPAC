#!/usr/bin/env python3
"""apply_SP_M1d.py -- ROW SP.M1d (PREREG_SP_M1d.md; RULINGS R296/R297, register §1.-940): the deposit rate AU_I_DEP_GAP = the RBA F4 3-month term deposit
rate / 4 - i_ss (%/q) and deposit income AU_DEP_INC_GAP = 100 x 5206 household interest receivable / gross disposable income less an HP(1600) trend of its
own data (data/deposits_q.csv); overlaid after the F7 loop (nothing in the loop reads them but depi <- idep), seeded at the data at q0, carried flat
beyond the data's end; res_AU_I_DEP and res_AU_DEP_INC (zero before) = data minus each law on data lags. No declaration change.
Usage: apply_SP_M1d.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M1d: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM = 'blocks/fiscal.m'
assert 'ROW SP.M1d' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_M1d: sentinel present'
rep(FM, "fprintf('fiscal ROW SP.M1c: transfer income on DATA -- residual mean %+.4f sd %.4f\\n', mean(m1c_res(f7t0:f7t1)), std(m1c_res(f7t0:f7t1)));\n",
        "fprintf('fiscal ROW SP.M1c: transfer income on DATA -- residual mean %+.4f sd %.4f\\n', mean(m1c_res(f7t0:f7t1)), std(m1c_res(f7t0:f7t1)));\n"
        "% ⭐ ROW SP.M1d (register §1.-940/-941, R296/R297): DATA OVERLAY -- the deposit rate is the RBA F4 3-month term deposit rate (%/q, less i_ss) and\n"
        "% deposit income the 5206 interest-receivable ratio less an HP(1600) trend of its own data (data/deposits_q.csv, data/build_deposits_q.py); seeded\n"
        "% at the data at q0, carried flat beyond the data's end; residuals = data minus each law on data lags. [superseded 2026-10-22, row SP.M1d] the laws' histories.\n"
        "m1d_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'deposits_q.csv'), 'TextType', 'string'), 'deposits_q.csv');\n"
        "m1d_k = str2double(extractBefore(m1d_T.date, 'Q'))*4 + str2double(extractAfter(m1d_T.date, 'Q')) - 1;\n"
        "m1d_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m1d_kr = m1d_q1(1)*4 + m1d_q1(2) - 1 + (0:nT-1)';\n"
        "m1d_c = @(col) arrayfun(@(k) h2a_pick(m1d_T.(col), m1d_k, k), m1d_kr);\n"
        "m1d_i = m1d_c('td3m')/4 - pval('au_i_ss'); m1d_d = m1d_c('dep_inc_gap');   % R296: the %/q bridge visible (% p.a. / 4)\n"
        "f2 = find(isfinite(m1d_i(1:f7t1)), 1, 'last'); m1d_i(f2+1:f7t1) = m1d_i(f2);\n"
        "f2 = find(isfinite(m1d_d(1:f7t1)), 1, 'last'); m1d_d(f2+1:f7t1) = m1d_d(f2);\n"
        "assert(all(isfinite([m1d_i(q0:f7t1); m1d_d(q0:f7t1)])), 'fiscal ROW SP.M1d: the deposit data do not cover the household window');\n"
        "idep(q0:f7t1) = m1d_i(q0:f7t1); depi(q0:f7t1) = m1d_d(q0:f7t1);\n"
        "m1d_ri = zeros(nT,1); m1d_rd = zeros(nT,1);\n"
        "for t = f7t0:f7t1\n"
        "    m1d_ri(t) = idep(t) - (pval('au_rho_idep')*idep(t-1) + (1-pval('au_rho_idep'))*(pval('au_omega_dep')*(E2.AU_I_AU(t) - pval('au_i_ss')) ...\n"
        "                + (1-pval('au_omega_dep'))*E2.AU_I10Y_GAP(t)));\n"
        "    m1d_rd(t) = depi(t) - (pval('au_rho_dep_inc')*depi(t-1) + (1-pval('au_rho_dep_inc'))*pval('au_dep2y_ss')*idep(t));\n"
        "end\n"
        "fprintf('fiscal ROW SP.M1d: deposits on DATA -- residual mean/sd rate %+.4f/%.4f income %+.4f/%.4f\\n', ...\n"
        "        mean(m1d_ri(f7t0:f7t1)), std(m1d_ri(f7t0:f7t1)), mean(m1d_rd(f7t0:f7t1)), std(m1d_rd(f7t0:f7t1)));\n")
rep(FM, "dbase.res_AU_TR_H = dseries(m1c_res, dbase.dates(1), 'res_AU_TR_H');   % ROW SP.M1c\n",
        "dbase.res_AU_TR_H = dseries(m1c_res, dbase.dates(1), 'res_AU_TR_H');   % ROW SP.M1c\n"
        "dbase.res_AU_I_DEP = dseries(m1d_ri, dbase.dates(1), 'res_AU_I_DEP'); dbase.res_AU_DEP_INC = dseries(m1d_rd, dbase.dates(1), 'res_AU_DEP_INC');   % ROW SP.M1d\n")
if DRY: print('apply_SP_M1d: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M1d: edited', root / rel)

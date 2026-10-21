#!/usr/bin/env python3
"""apply_SP_M1a.py -- ROW SP.M1a (PREREG_SP_M1a.md; R293): the household debt, debt-service, financial-wealth and wealth gaps on data (data/household_bs_q.csv),
measured against an HP(1600) trend of their own data; residuals = data minus each law on data lags; res_AU_WEALTH ADDED (fiscal.mod).
Usage: apply_SP_M1a.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M1a: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM, FD = 'blocks/fiscal.m', 'blocks/fiscal.mod'
assert 'ROW SP.M1a' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_M1a: sentinel present'
rep(FM, "f7names = {'AU_I_DEP_GAP',idep; 'AU_DEP_INC_GAP',depi; 'AU_BLR_HAT',blr; 'AU_MAPI_HAT',mapi; ...\n",
        "% ⭐ ROW SP.M1a (register §1.-935, R293): DATA OVERLAY -- the household debt / debt-service / financial-wealth / wealth gaps are the RBA E2 and ABS 5206\n"
        "% data less an HP(1600) trend of their own data (data/household_bs_q.csv, data/build_household_bs_q.py), on the window, seeded at the data one quarter\n"
        "% before it, carried flat beyond the data's end; residuals = data minus each law on data lags. [superseded 2026-10-21, row SP.M1a] the laws' histories.\n"
        "m1a_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'household_bs_q.csv'), 'TextType', 'string'), 'household_bs_q.csv');\n"
        "m1a_k = str2double(extractBefore(m1a_T.date, 'Q'))*4 + str2double(extractAfter(m1a_T.date, 'Q')) - 1;\n"
        "m1a_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m1a_kr = m1a_q1(1)*4 + m1a_q1(2) - 1 + (0:nT-1)';\n"
        "m1a_c = @(col) arrayfun(@(k) h2a_pick(m1a_T.(col), m1a_k, k), m1a_kr);\n"
        "m1a_d = struct('d2y', m1a_c('d2y_gap'), 'dsr', m1a_c('dsr_gap'), 'fw', m1a_c('fw_gap'), 'wlt', m1a_c('wealth_gap'));\n"
        "for m1a_f = fieldnames(m1a_d)'\n"
        "    v = m1a_d.(m1a_f{1}); f2 = find(isfinite(v), 1, 'last'); v(f2+1:end) = v(f2);\n"
        "    assert(all(isfinite(v(q0:f7t1))), 'fiscal ROW SP.M1a: %s data does not cover the household window', m1a_f{1}); m1a_d.(m1a_f{1}) = v;\n"
        "end\n"
        "d2y(q0:f7t1) = m1a_d.d2y(q0:f7t1); dsr(q0:f7t1) = m1a_d.dsr(q0:f7t1); fws(q0:f7t1) = m1a_d.fw(q0:f7t1); wlt(q0:f7t1) = m1a_d.wlt(q0:f7t1);\n"
        "m1a_rd = zeros(nT,1); m1a_rs = zeros(nT,1); m1a_rf = zeros(nT,1); m1a_rw = zeros(nT,1);\n"
        "for t = f7t0:f7t1\n"
        "    yg1 = E2.AU_Y_GAP(t-1); ig1 = E2.AU_I_GAP(t-1);\n"
        "    m1a_rd(t) = d2y(t) - (pval('au_rho_d2y')*d2y(t-1) + pval('au_a_d2y_to')*tog(t-1));\n"
        "    m1a_rs(t) = dsr(t) - (pval('au_rho_dsr')*dsr(t-1) + (1-pval('au_rho_dsr'))*pval('au_d2y_ss')*(E2.AU_I_LH(t) - f7_lh_anchor) + pval('au_kappa_dsr_d2y')*d2y(t));\n"
        "    m1a_rf(t) = fws(t) - ((1-pval('au_theta_fw'))*fws(t-1) + pval('au_s_fw')*shg(t-1) + pval('au_alpha_fw_y')*yg1 + pval('au_alpha_fw_i')*(ig1/100));\n"
        "    m1a_rw(t) = wlt(t) - (pval('au_rho_wlth')*wlt(t-1) + (1-pval('au_rho_wlth'))*(pval('au_kappa_ph')*E2.AU_PH_GAP(t-1) ...\n"
        "                + pval('au_kappa_ihq')*(log(E2.AU_IH(t-1)) - E2.AU_IH_O(t-1)) - pval('au_kappa_debt')*d2y(t-1) + pval('au_kappa_fw')*fws(t-1)));\n"
        "end\n"
        "fprintf('fiscal ROW SP.M1a: household gaps on DATA -- residual mean/sd d2y %+.4f/%.4f dsr %+.4f/%.4f fw %+.4f/%.4f wealth %+.4f/%.4f\\n', ...\n"
        "        mean(m1a_rd(f7t0:f7t1)), std(m1a_rd(f7t0:f7t1)), mean(m1a_rs(f7t0:f7t1)), std(m1a_rs(f7t0:f7t1)), ...\n"
        "        mean(m1a_rf(f7t0:f7t1)), std(m1a_rf(f7t0:f7t1)), mean(m1a_rw(f7t0:f7t1)), std(m1a_rw(f7t0:f7t1)));\n"
        "f7names = {'AU_I_DEP_GAP',idep; 'AU_DEP_INC_GAP',depi; 'AU_BLR_HAT',blr; 'AU_MAPI_HAT',mapi; ...\n")
rep(FM, "    dbase.(rn{1}) = dseries(zeros(nT,1), dbase.dates(1), rn{1});\nend\n",
        "    dbase.(rn{1}) = dseries(zeros(nT,1), dbase.dates(1), rn{1});\nend\n"
        "dbase.res_AU_D2Y = dseries(m1a_rd, dbase.dates(1), 'res_AU_D2Y'); dbase.res_AU_DSR = dseries(m1a_rs, dbase.dates(1), 'res_AU_DSR');   % ROW SP.M1a\n"
        "dbase.res_AU_FW = dseries(m1a_rf, dbase.dates(1), 'res_AU_FW'); dbase.res_AU_WEALTH = dseries(m1a_rw, dbase.dates(1), 'res_AU_WEALTH');\n")
rep(FD, "                                   + au_kappa_fw*AU_FWSTOCK_GAP(-1));\n",
        "                                   + au_kappa_fw*AU_FWSTOCK_GAP(-1))\n"
        "  // ROW SP.M1a (register §1.-935): the residual that carries the household net-worth data gap on history; zero in simulation\n"
        "                + res_AU_WEALTH;\n")
rep(FD, "res_AU_DSR\nres_AU_FW\n", "res_AU_DSR\nres_AU_FW\nres_AU_WEALTH\n")
if DRY: print('apply_SP_M1a: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M1a: edited', root / rel)

#!/usr/bin/env python3
"""apply_SP_M1b.py -- ROW SP.M1b (PREREG_SP_M1b.md; RULINGS R294/R295, register §1.-938): the government accounts on data -- W_G_GAP = the 5232 net financial
position / GDP less w_G_ss, B_G = seasonally adjusted 5232 net lending / GDP less the identity's steady-state net lending, TAU_G_GAP = 5206 social assistance /
GDP less tau_G_ss; overlaid INSIDE the e7 loop after the closed-form solve; NEW residuals res_AU_TAU_G (the rule), res_AU_B_G (net lending's accounting),
res_AU_W_G (revaluations and other flows in the accumulation identity), added to fiscal.mod. Usage: apply_SP_M1b.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M1b: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM, FD = 'blocks/fiscal.m', 'blocks/fiscal.mod'
assert 'ROW SP.M1b' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_M1b: sentinel present'
rep(FM, "for t = e7t0:e7t1\n    i10 = E.AU_I10Y_GAP(t);",
        "% ⭐ ROW SP.M1b (register §1.-938/-939, R294/R295): the GOVERNMENT ACCOUNTS ON DATA -- ABS 5232 Table 28 (data/govt_accounts_q.csv,\n"
        "% data/build_govt_accounts_q.py: net lending seasonally adjusted, the net financial position) and 5206 social assistance (A2302919C), as ratios to\n"
        "% AU_YEN (the seed quarter at AU_YEN(e7t0)*ero, the C-SEED convention); 5232 carried flat beyond its end. Overlaid in the loop below after the closed\n"
        "% form; residuals = data minus [S7] / [S8] / [S13] on data lags. [superseded 2026-10-22, row SP.M1b] the laws' histories.\n"
        "m1b_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'govt_accounts_q.csv'), 'TextType', 'string'), 'govt_accounts_q.csv');\n"
        "m1b_k = str2double(extractBefore(m1b_T.date, 'Q'))*4 + str2double(extractAfter(m1b_T.date, 'Q')) - 1;\n"
        "m1b_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m1b_kr = m1b_q1(1)*4 + m1b_q1(2) - 1 + (0:nT-1)';\n"
        "m1b_c = @(col) arrayfun(@(k) h2a_pick(m1b_T.(col), m1b_k, k), m1b_kr);\n"
        "if isempty(which('get_series')), addpath(fullfile('..', '..', 'data')); end\n"
        "[m1b_sd, m1b_sv] = get_series('A2302919C'); m1b_sa = arrayfun(@(k) h2a_pick(m1b_sv, year(m1b_sd)*4 + quarter(m1b_sd) - 1, k), m1b_kr) / 1000;\n"
        "m1b_y = E.AU_YEN; m1b_y(p0) = E.AU_YEN(e7t0)*ero;   % the seed quarter: C-SEED\n"
        "m1b_wr = m1b_c('nfp') ./ m1b_y; m1b_br = m1b_c('nl_sa') ./ m1b_y; m1b_tr = m1b_sa ./ m1b_y;\n"
        "f2 = find(isfinite(m1b_wr(1:e7t1)), 1, 'last'); m1b_wr(f2+1:e7t1) = m1b_wr(f2);   % carried flat to the launch\n"
        "f2 = find(isfinite(m1b_br(1:e7t1)), 1, 'last'); m1b_br(f2+1:e7t1) = m1b_br(f2);\n"
        "assert(all(isfinite([m1b_wr(p0:e7t1); m1b_br(p0:e7t1); m1b_tr(p0:e7t1)])), 'fiscal ROW SP.M1b: the government data do not cover the fiscal window');\n"
        "m1b_W = m1b_wr - wGss; m1b_B = m1b_br - wGss*(1 - ero); m1b_TG = m1b_tr - pval('au_tau_G_ss');\n"
        "wG(p0) = m1b_W(p0); bG(p0) = m1b_B(p0); tG(p0) = m1b_TG(p0);\n"
        "m1b_rt = zeros(nT,1); m1b_rb = zeros(nT,1); m1b_rw = zeros(nT,1);\n"
        "for t = e7t0:e7t1\n    i10 = E.AU_I10Y_GAP(t);")
rep(FM, "    wG(t) = (wGss + wG(t-1))*dil - wGss*ero + bG(t);   % ROW NL5-D1: exact AU_YEN dilution, SS path subtracted\n",
        "    wG(t) = (wGss + wG(t-1))*dil - wGss*ero + bG(t);   % ROW NL5-D1: exact AU_YEN dilution, SS path subtracted\n"
        "    % ROW SP.M1b: the data, each law's residual on data lags ([S7] reads B_G(t) on data; [S8] = X - TAU_G(t); [S13] the identity)\n"
        "    m1b_rt(t) = m1b_TG(t) - ((1-r1)*tG(t-1) - pval('au_tauG_ygap')*yg + r2*m1b_B(t) + r1*kap*wG(t-1));\n"
        "    m1b_rb(t) = m1b_B(t) - (X - m1b_TG(t));\n"
        "    m1b_rw(t) = m1b_W(t) - ((wGss + wG(t-1))*dil - wGss*ero + m1b_B(t));\n"
        "    tG(t) = m1b_TG(t); bG(t) = m1b_B(t); wG(t) = m1b_W(t);\n")
rep(FM, "dbase.res_AU_TR_H = dseries(m1c_res, dbase.dates(1), 'res_AU_TR_H');   % ROW SP.M1c\n",
        "dbase.res_AU_TR_H = dseries(m1c_res, dbase.dates(1), 'res_AU_TR_H');   % ROW SP.M1c\n"
        "dbase.res_AU_TAU_G = dseries(m1b_rt, dbase.dates(1), 'res_AU_TAU_G'); dbase.res_AU_B_G = dseries(m1b_rb, dbase.dates(1), 'res_AU_B_G');   % ROW SP.M1b\n"
        "dbase.res_AU_W_G = dseries(m1b_rw, dbase.dates(1), 'res_AU_W_G');\n"
        "fprintf('fiscal ROW SP.M1b: government accounts on DATA -- residual mean/sd TAU_G %+.4f/%.4f B_G %+.4f/%.4f W_G (revaluations) %+.4f/%.4f\\n', ...\n"
        "        mean(m1b_rt(e7t0:e7t1)), std(m1b_rt(e7t0:e7t1)), mean(m1b_rb(e7t0:e7t1)), std(m1b_rb(e7t0:e7t1)), mean(m1b_rw(e7t0:e7t1)), std(m1b_rw(e7t0:e7t1)));\n")
rep(FD, "               + au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1);\n",
        "               + au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1)\n"
        "  // ROW SP.M1b (register §1.-939, R295): discretionary transfers on history (the rule's residual); zero in simulation\n"
        "               + res_AU_TAU_G;\n")
rep(FD, "           + AU_REV_RES_GAP/100;\n",
        "           + AU_REV_RES_GAP/100\n"
        "  // ROW SP.M1b (register §1.-939, R294): the net lending the legs above do not cover, on history; zero in simulation\n"
        "           + res_AU_B_G;\n")
rep(FD, "AU_W_G_GAP = (au_w_G_ss + AU_W_G_GAP(-1))*AU_YEN(-1)/AU_YEN - au_w_G_ss*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100) + AU_B_G;",
        "AU_W_G_GAP = (au_w_G_ss + AU_W_G_GAP(-1))*AU_YEN(-1)/AU_YEN - au_w_G_ss*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100) + AU_B_G\n"
        "  // ROW SP.M1b (register §1.-939, R294): revaluations and other flows (GFS stock-flow) on history; zero in simulation\n"
        "               + res_AU_W_G;")
rep(FD, "res_AU_FW\nres_AU_WEALTH\n", "res_AU_FW\nres_AU_WEALTH\nres_AU_TAU_G\nres_AU_B_G\nres_AU_W_G\n")
if DRY: print('apply_SP_M1b: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M1b: edited', root / rel)

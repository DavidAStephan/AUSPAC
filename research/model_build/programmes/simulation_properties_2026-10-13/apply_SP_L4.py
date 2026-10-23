#!/usr/bin/env python3
"""apply_SP_L4.py -- ROW SP.L4 (PREREG_SP_L4.md; RULINGS R313 + R314, register §1.-964/-966; R36 REOPENED): the external block on ABS 5302 data
(data/bop_nfa_q.csv, data/build_bop_nfa_q.py: the ratios to ABS current-price GDP and the HP trends formed there), in % of quarterly GDP:
  AU_NFA_GDP  = net foreign assets (-NIIP) less its sample mean;  AU_NFA_BAR = the HP(1600) trend of the same, less the same mean (a NEW residual
  res_AU_NFA_BAR in its law), so the exchange rate reads the cyclical deviation of net foreign assets from their trend;
  AU_TB_GAP   = the goods-and-services balance (SA) less its HP trend;  AU_INC_OUT_GAP = minus the primary-income balance (SA) less its HP trend;
  the identities that read them follow (AU_CA_GAP = TB - INC_OUT; AU_GNI_GAP's income leg); C-37c (R36's zero gap) becomes the R314 control.
The NFA / TB / INC laws' existing residuals absorb history (calibrateresiduals); res_AU_NFA_BAR is set here.
Usage: apply_SP_L4.py [--root <auspac>] [--dry]."""
import sys, pathlib, shutil
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_L4: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FN, FD = 'blocks/financial.m', 'blocks/financial.mod'
assert 'ROW SP.L4' not in (root / FN).read_text(encoding='utf-8'), 'apply_SP_L4: sentinel present'
rep(FN, "dbase.AU_INC_OUT_GAP = dseries(r37_z,  dbase.dates(1), 'AU_INC_OUT_GAP');\n",
        "dbase.AU_INC_OUT_GAP = dseries(r37_z,  dbase.dates(1), 'AU_INC_OUT_GAP');\n"
        "% ⭐ ROW SP.L4 (register §1.-966/-967; R313 reopened R36, R314): the external block ON DATA (ABS 5302, data/bop_nfa_q.csv), % of quarterly GDP --\n"
        "% net foreign assets (-NIIP) less their sample mean, their anchor AU_NFA_BAR = the HP(1600) trend of the same (a NEW residual in its law), the\n"
        "% trade balance and minus the primary-income balance (seasonally adjusted) less their HP trends; on AU_NFA_BAR's window, carried flat beyond the\n"
        "% data. [superseded 2026-10-23, row SP.L4] R36: the NFA gap at zero, the two flow gaps zero (the block above).\n"
        "l4_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'bop_nfa_q.csv'), 'TextType', 'string'), 'bop_nfa_q.csv');\n"
        "l4_k = str2double(extractBefore(l4_T.date, 'Q'))*4 + str2double(extractAfter(l4_T.date, 'Q')) - 1;\n"
        "l4_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); l4_kr = l4_q1(1)*4 + l4_q1(2) - 1 + (0:dbase.nobs-1)';\n"
        "l4_c = @(col) arrayfun(@(k) h2a_pick(l4_T.(col), l4_k, k), l4_kr);\n"
        "l4_fin = isfinite(r37_nb);   % AU_NFA_BAR's window (the launch quarter cannot move)\n"
        "l4_nfa = l4_c('nfa_lev'); l4_bar = l4_c('nfa_bar'); l4_tbg = l4_c('tb_gap'); l4_iog = l4_c('io_gap');   % % of QUARTERLY GDP (the builder's ratios to ABS GDP)\n"
        "for l4_v = {'l4_nfa', 'l4_bar', 'l4_tbg', 'l4_iog'}\n"
        "    x = eval(l4_v{1}); f2 = find(isfinite(x) & l4_fin, 1, 'last'); x(f2+1:end) = x(f2); x(~l4_fin) = NaN;\n"
        "    assert(all(isfinite(x(l4_fin))), 'financial ROW SP.L4: %s does not cover AU_NFA_BAR''s window', l4_v{1}); eval([l4_v{1} ' = x;']);\n"
        "end\n"
        "dbase.AU_NFA_GDP = dseries(l4_nfa, dbase.dates(1), 'AU_NFA_GDP'); dbase.AU_NFA_BAR = dseries(l4_bar, dbase.dates(1), 'AU_NFA_BAR');\n"
        "dbase.AU_TB_GAP = dseries(l4_tbg, dbase.dates(1), 'AU_TB_GAP'); dbase.AU_INC_OUT_GAP = dseries(l4_iog, dbase.dates(1), 'AU_INC_OUT_GAP');\n"
        "l4_pcb = dbase.AU_PCOM_AUD_BAR.data; l4_rb = zeros(dbase.nobs, 1);\n"
        "l4_rho = 1 - pval('au_theta_nfa') + pval('au_chi_nfa_i')*((pval('au_i_ss') + pval('au_tp_ss'))/100);\n"
        "for t = find(l4_fin)'\n"
        "    if t > 1 && l4_fin(t-1), l4_rb(t) = l4_bar(t) - (l4_rho*l4_bar(t-1) - pval('au_phi_fo')*pval('au_wqn_m')*100*(l4_pcb(t) - pval('au_pcom_aud_norm'))); end\n"
        "end\n"
        "dbase.res_AU_NFA_BAR = dseries(l4_rb, dbase.dates(1), 'res_AU_NFA_BAR');\n"
        "fprintf('financial ROW SP.L4: the external block on DATA -- NFA launch level %+.1f, cyclical gap sd %.2f, launch %+.2f; TB gap sd %.3f, INC_OUT gap sd %.3f (%% of quarterly GDP)\\n', ...\n"
        "        l4_nfa(find(l4_fin, 1, 'last')), std(l4_nfa(l4_fin) - l4_bar(l4_fin)), l4_nfa(find(l4_fin, 1, 'last')) - l4_bar(find(l4_fin, 1, 'last')), std(l4_tbg(l4_fin)), std(l4_iog(l4_fin)));\n")
rep(FN, "dbase.AU_CA_GAP  = dseries(r37_z, dbase.dates(1), 'AU_CA_GAP');   % = AU_TB_GAP - AU_INC_OUT_GAP = 0 - 0\n",
        "dbase.AU_CA_GAP  = dseries(l4_tbg - l4_iog, dbase.dates(1), 'AU_CA_GAP');   % = AU_TB_GAP - AU_INC_OUT_GAP (ROW SP.L4: on data)\n")
rep(FN, "- r37_z;   % ROW SP.H5R: A$ at the equilibrium real rate\n",
        "- l4_iog;   % ROW SP.H5R: A$ at the equilibrium real rate; ROW SP.L4: the income-outflow gap on data\n")
rep(FN, "assert(max(abs(r37_gap(isfinite(r37_gap)))) == 0, 'financial ROW 3.7 (C-37c): the NFA gap is not zero on history');\n",
        "% ROW SP.L4 (R314): C-37c inverted -- the NFA gap on history IS the data's cyclical deviation from its HP trend (R36's zero, superseded 2026-10-23).\n"
        "assert(max(abs(r37_gap(isfinite(r37_gap)) - (l4_nfa(isfinite(r37_gap)) - l4_bar(isfinite(r37_gap))))) < 1e-12 && std(r37_gap(isfinite(r37_gap))) > 0.1, ...\n"
        "    'financial ROW SP.L4 (C-37c): the NFA gap on history is not the data''s cyclical deviation (or is inert)');\n")
rep(FD, "             - au_phi_fo*au_wqn_m*100*(AU_PCOM_AUD_BAR - au_pcom_aud_norm);   // ROW SP.H5: the A$ equilibrium commodity price\n",
        "             - au_phi_fo*au_wqn_m*100*(AU_PCOM_AUD_BAR - au_pcom_aud_norm)   // ROW SP.H5: the A$ equilibrium commodity price\n"
        "  // ROW SP.L4 (register §1.-967, R314): the anchor's history is the HP trend of the data's net foreign assets; this residual carries it, zero in simulation\n"
        "             + res_AU_NFA_BAR;\n")
rep(FD, "res_AU_TB_GAP\nres_AU_INC_OUT_GAP\nres_AU_NFA_GDP\n;\n", "res_AU_TB_GAP\nres_AU_INC_OUT_GAP\nres_AU_NFA_GDP\nres_AU_NFA_BAR\n;\n")
if DRY: print('apply_SP_L4: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_L4: edited', root / rel)

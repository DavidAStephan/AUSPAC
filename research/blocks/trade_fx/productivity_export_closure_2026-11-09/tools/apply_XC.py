# apply_XC.py --root <repo> -- ROW XC (rulings R428 + R429, register §1.-1161): the export closure on relative supply.
#  R428 (the principal, 2026-11-09: "the only one i am sure of is the r72, remove it"): the non-resource export target loses R72's leg
#        au_xnr_leff*(AU_ELS_L - AU_QM_TREND) (row N1.10, §1.-487); the OLS constant is re-estimated in the block as before.
#  R429 (agent, on the principal's "implement your recommendations"; PROVISIONAL, principal-visible, reversible from the backup):
#   (a) the FEER reads world demand RELATIVE TO domestic effective labour: (AU_WDR_DD - AU_WDR_DD_BAR) - (AU_ELS_L - AU_QM_TREND - AU_ELSQ_BAR),
#       AU_ELSQ_BAR a new EXOGENOUS reference equal to AU_ELS_L - AU_QM_TREND on history (build_dbase.m) and held at launch on the projection
#       (auspac_baseline holds every non-res_ exo at its last value), exactly the AU_WDR_DD_BAR idiom -- the leg stays zero on history and on every
#       no-shock path;
#   (b) the world-demand -> non-mining potential spillover (au_kappa_xq on AU_WDR_CAP) is switched off for SHOCKS: AU_WDR_CAP smooths the
#       reference AU_WDR_DD_BAR, which equals AU_WDR_DD on history, so every history is unchanged and no projection moves capacity;
#   (c) LR2/LR1 restated: on the five home-only supply arms consumption and imports are REPORTED (a home-only expansion now moves the terms of
#       trade); two JOINT arms (eps_eff_wdr, eps_pop_wdr: the home arm plus world demand +1 %) carry the full volume wall plus exports.
# Tier D: register §1.-1160 variant XC (0 LR FAILs on the joint arm; business-cycle class cells unchanged).
import sys, os
root = sys.argv[sys.argv.index('--root') + 1]

def edit(rel, pairs):
    p = os.path.join(root, rel); t = open(p).read()
    for old, new in pairs:
        assert t.count(old) == 1, '%s: anchor found %d times: %r' % (rel, t.count(old), old[:80])
        t = t.replace(old, new)
    open(p, 'w').write(t); print('apply_XC: %s (%d edits)' % (rel, len(pairs)))

R428 = 'ROW XC (R428, register §1.-1161)'
# ---------------------------------------------------------------- R428: exports
edit('auspac/blocks/exports.mod', [
    ('AU_ELS_L   // ROW N1.2: effective labour supply (supply.mod), foreign read\nAU_WDR_L\nAU_QM_TREND\n', 'AU_WDR_L\n'),
    ('au_xnr_wdr\nau_xnr_leff\nau_xnr_gamma\n', 'au_xnr_wdr\nau_xnr_gamma\n'),
    ('au_xnr_wdr = 1; au_xnr_leff = 1; au_xnr_gamma = 0.8;', 'au_xnr_wdr = 1; au_xnr_gamma = 0.8;'),
    ('  AU_X_NR_tmp = au_exp_tar_const + au_xnr_wdr*AU_WDR_L + au_xnr_leff*(AU_ELS_L - AU_QM_TREND) + au_xnr_gamma*AU_RER_PQ_GAP + res_AU_X_NR_O;',
     '  // ⚖ %s: R72\'s supply leg au_xnr_leff*(AU_ELS_L - AU_QM_TREND) (row N1.10, §1.-487) REMOVED -- non-resource exports ride world demand and\n'
     '  // competitiveness alone (FR-BDF\'s form); a home-only supply expansion reaches them through the FEER\'s relative-supply leg (financial.mod).\n'
     '  AU_X_NR_tmp = au_exp_tar_const + au_xnr_wdr*AU_WDR_L + au_xnr_gamma*AU_RER_PQ_GAP + res_AU_X_NR_O;' % R428),
])
edit('auspac/blocks/exports.m', [
    ("set_param_value('au_xnr_wdr', pval('au_x_wdr_eff')/(1 - pval('au_w_x_res'))); set_param_value('au_xnr_leff', (1 - pprod('w_x_res'))/(1 - pval('au_w_x_res')));   % ROW N1.10's 1 - w_x_res, on the non-resource level",
     "set_param_value('au_xnr_wdr', pval('au_x_wdr_eff')/(1 - pval('au_w_x_res')));   % " + R428 + ": the R72 leg au_xnr_leff left the target"),
    ("assert(abs(pval('au_xnr_leff') - 1) < 1e-12, 'exports ROW IG3: (1 - w_x_res)/(1 - au_w_x_res) = %.6f is not 1', pval('au_xnr_leff'));",
     "assert(abs((1 - pprod('w_x_res'))/(1 - pval('au_w_x_res')) - 1) < 1e-12, 'exports ROW IG3: (1 - w_x_res)/(1 - au_w_x_res) = %.6f is not 1', (1 - pprod('w_x_res'))/(1 - pval('au_w_x_res')));"),
    ("for f3 = {'au_xnr_wdr','au_xnr_leff','au_xnr_gamma'}, fprintf(fid, '  %-24s = %+.10f\\n', f3{1}, pval(f3{1})); end",
     "for f3 = {'au_xnr_wdr','au_xnr_gamma'}, fprintf(fid, '  %-24s = %+.10f\\n', f3{1}, pval(f3{1})); end\n"
     "fprintf(fid, '  au_xnr_leff                REMOVED (" + R428 + "): R72''s supply leg left the non-resource target\\n');"),
])
# ---------------------------------------------------------------- R429 (a): the relative FEER
edit('auspac/blocks/financial.mod', [
    ('AU_WDR_DD_BAR   // ROW N4.2: the FEER\'s REFERENCE -- equal to AU_WDR_DD on history, held at launch on the projection (NOT res_: never zeroed)\n',
     'AU_WDR_DD_BAR   // ROW N4.2: the FEER\'s REFERENCE -- equal to AU_WDR_DD on history, held at launch on the projection (NOT res_: never zeroed)\n'
     'AU_ELS_L      // ROW XC (R429a, register §1.-1161): domestic effective labour (supply.mod), a FOREIGN READ -- the FEER\'s relative-supply leg\n'
     'AU_QM_TREND   // ROW XC (R429a): the deterministic capacity trend (exogenous), foreign read -- the leg reads AU_ELS_L - AU_QM_TREND, flat on the BGP\n'
     'AU_ELSQ_BAR   // ROW XC (R429a): the leg\'s REFERENCE -- equal to AU_ELS_L - AU_QM_TREND on history, held at launch on the projection (the AU_WDR_DD_BAR idiom)\n'),
    ('  AU_FEER_L = au_rho_wdrcap*AU_FEER_L(-1) + (1 - au_rho_wdrcap)*(AU_WDR_DD - AU_WDR_DD_BAR);',
     '  // ⚖ ROW XC (R429a, register §1.-1161; PROVISIONAL): the fundamental is world demand RELATIVE TO domestic effective labour. A home-only\n'
     '  // supply expansion now depreciates the equilibrium rate by the same theta (Marshall-Lerner at internal balance) a world-demand rise appreciates\n'
     '  // it, and a global one (both) leaves it unchanged -- the closure R72\'s export leg (removed, R428) used to impose. Both references equal their\n'
     '  // fundamentals on history and are held at launch on the projection, so the leg is ZERO on history and on every no-shock path. FRACTION.\n'
     '  AU_FEER_L = au_rho_wdrcap*AU_FEER_L(-1) + (1 - au_rho_wdrcap)*((AU_WDR_DD - AU_WDR_DD_BAR) - (AU_ELS_L - AU_QM_TREND - AU_ELSQ_BAR));'),
])
edit('auspac/blocks/financial.m', [
    ("n42_fz = zeros(size(n42_wdd)); n42_fz(~n42_ok) = NaN;   % AU_FEER_L's history: zero by its own law (its input is zero), on the fundamental's NaN pattern",
     "% ROW XC (R429a, register §1.-1161): the relative-supply leg's reference equals AU_ELS_L - AU_QM_TREND on history (build_dbase.m) -- asserted, so\n"
     "% the leg is zero there too and AU_FEER_L's history stays zero by its own law\n"
     "xc_els = dbase.AU_ELS_L.data - dbase.AU_QM_TREND.data; xc_ref = dbase.AU_ELSQ_BAR.data; xc_ok = isfinite(xc_els) & isfinite(xc_ref);\n"
     "assert(any(xc_ok) && max(abs(xc_els(xc_ok) - xc_ref(xc_ok))) < 1e-12 && isequal(isfinite(xc_els), isfinite(xc_ref)), 'financial ROW XC: AU_ELSQ_BAR is not AU_ELS_L - AU_QM_TREND on history -- the FEER leg would not be zero there');\n"
     "n42_ok = n42_ok & xc_ok;\n"
     "n42_fz = zeros(size(n42_wdd)); n42_fz(~n42_ok) = NaN;   % AU_FEER_L's history: zero by its own law (its input is zero), on the fundamental's NaN pattern"),
])
edit('auspac/data/build_dbase.m', [
    ("AU_QM_TREND = (tq - tq(tl)) * g_qm/100;             % deterministic capacity trend, ZERO at launch\n",
     "AU_QM_TREND = (tq - tq(tl)) * g_qm/100;             % deterministic capacity trend, ZERO at launch\n"
     "% ROW XC (R429a, register §1.-1161): the FEER's relative-supply REFERENCE -- an EXOGENOUS equal to AU_ELS_L - AU_QM_TREND on history (the\n"
     "% AU_WDR_DD_BAR idiom), so financial.mod's leg is identically zero here; auspac_baseline holds it at launch on the projection (not res_*).\n"
     "AU_ELSQ_BAR = AU_ELS_L - AU_QM_TREND;\n"),
    ("         'AU_KB_NM', 'AU_WDR_DD', 'AU_WDR_DD_BAR', 'AU_WDR_CAP', 'AU_QN_NM_L', ...   % M5 STEP A; AU_WDR_DD_BAR ROW N4.2\n",
     "         'AU_KB_NM', 'AU_WDR_DD', 'AU_WDR_DD_BAR', 'AU_WDR_CAP', 'AU_QN_NM_L', ...   % M5 STEP A; AU_WDR_DD_BAR ROW N4.2\n"
     "         'AU_ELSQ_BAR', ...   % ROW XC (R429a): the FEER's relative-supply reference\n"),
    ("                 AU_KB_NM AU_WDR_DD AU_WDR_DD_BAR AU_WDR_CAP AU_QN_NM_L ...   % M5 STEP A; AU_WDR_DD_BAR ROW N4.2\n",
     "                 AU_KB_NM AU_WDR_DD AU_WDR_DD_BAR AU_WDR_CAP AU_QN_NM_L ...   % M5 STEP A; AU_WDR_DD_BAR ROW N4.2\n"
     "                 AU_ELSQ_BAR ...   % ROW XC (R429a): the FEER's relative-supply reference\n"),
])
# ---------------------------------------------------------------- R429 (b): no world-demand capacity spillover on the projection
edit('auspac/blocks/supply.mod', [
    ("AU_QM_TREND   // ROW N1.10c: the mining trend (exogenous), foreign read -- the use identity's labour leg de-trends against it\n",
     "AU_QM_TREND   // ROW N1.10c: the mining trend (exogenous), foreign read -- the use identity's labour leg de-trends against it\n"
     "AU_WDR_DD_BAR   // ROW XC (R429b, register §1.-1161): world demand's REFERENCE (build_dbase.m; = AU_WDR_DD on history), foreign read\n"),
    ("  AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1) + (1 - au_rho_wdrcap)*AU_WDR_DD;",
     "  // ⚖ ROW XC (R429b, register §1.-1161; PROVISIONAL): the state smooths world demand's REFERENCE, which equals AU_WDR_DD on history (every\n"
     "  // history unchanged) and is held at launch on the projection, so a world-demand SHOCK no longer raises domestic potential (au_kappa_xq 0.24,\n"
     "  // the reference model's export-capacity channel). Measured why (§1.-1160, Tier D XB -> XC): with it a GLOBAL productivity rise (home + world\n"
     "  // demand +1 %) took GDP to +1.06 and consumption to +1.12; without it every volume lands on +1.\n"
     "  AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1) + (1 - au_rho_wdrcap)*AU_WDR_DD_BAR;"),
])
# ---------------------------------------------------------------- R429 (c): LR1/LR2 restated
edit('auspac/probes/lr_probe.m', [
    ("A = addA(A, 'eps_eff_bar',   'LR2', {'AU_EFF_L'},                          'level', 0.01, NaN, 'labour-augmenting efficiency +1 %');\n",
     "A = addA(A, 'eps_eff_bar',   'LR2', {'AU_EFF_L'},                          'level', 0.01, NaN, 'labour-augmenting efficiency +1 %');\n"
     "% ⚖ ROW XC (R429c, register §1.-1161; PROVISIONAL): the GLOBAL twins -- the home arm AND world demand +1 %. With R72's export leg removed (R428) a\n"
     "% home-only expansion moves the terms of trade (the FEER's relative-supply leg), so consumption and imports no longer scale 1:1 on the home arms;\n"
     "% every-volume-+1 is walled HERE, where home and world grow together, with exports added.\n"
     "A = addA(A, 'eps_pop_wdr',   'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L','AU_WDR_L'}, 'level', 0.01, NaN, 'GLOBAL: population +1 % AND world demand +1 % (ROW XC)');\n"
     "A = addA(A, 'eps_eff_wdr',   'LR2', {'AU_EFF_L','AU_WDR_L'},               'level', 0.01, NaN, 'GLOBAL: efficiency +1 % AND world demand +1 % (ROW XC)');\n"),
    ("  case {'eps_pop_bar_B','eps_part_bar','eps_hours_bar','eps_eff_bar','eps_ustar_A'}",
     "  case {'eps_pop_bar_B','eps_part_bar','eps_hours_bar','eps_eff_bar','eps_ustar_A','eps_pop_wdr','eps_eff_wdr'}"),
    ("    W = add(W, setdiff(Q, {'AU_N'}, 'stable'), one, TOLQ, 'wall');\n",
     "    XCH = {'AU_HH_COR','AU_M'};   % ROW XC (R429c): REPORTED on a home-only arm, WALLED (with AU_X) on a global one\n"
     "    if any(strcmp(a.id, {'eps_pop_wdr','eps_eff_wdr'}))\n"
     "        W = add(W, [setdiff(Q, {'AU_N'}, 'stable'), {'AU_X'}], one, TOLQ, 'wall');\n"
     "    else\n"
     "        W = add(W, setdiff(Q, [{'AU_N'}, XCH], 'stable'), one, TOLQ, 'wall'); W = add(W, XCH, NaN, NaN, 'report');\n"
     "    end\n"),
    ("    if any(strcmp(a.id, {'eps_hours_bar','eps_eff_bar'})), W = add(W, {'AU_N'}, 0, TOLQ, 'wall');",
     "    if any(strcmp(a.id, {'eps_hours_bar','eps_eff_bar','eps_eff_wdr'})), W = add(W, {'AU_N'}, 0, TOLQ, 'wall');"),
    ("      case 'eps_eff_bar',   W = add(W, {'real_wage'}, 1.00, TOLQ, 'wall'); W = add(W, {'AU_RW_L'}, 0, TOLQ, 'wall');",
     "      case {'eps_eff_bar','eps_eff_wdr'}, W = add(W, {'real_wage'}, 1.00, TOLQ, 'wall'); W = add(W, {'AU_RW_L'}, 0, TOLQ, 'wall');"),
    ("      otherwise,            W = add(W, {'real_wage','AU_RW_L'}, 0, TOLQ, 'wall');\n    end\n    W = add(W, RPT, NaN, NaN, 'report');",
     "      otherwise,            W = add(W, {'real_wage','AU_RW_L'}, 0, TOLQ, 'wall');\n    end\n"
     "    if any(strcmp(a.id, {'eps_pop_wdr','eps_eff_wdr'})), W = add(W, setdiff(RPT, {'AU_X'}, 'stable'), NaN, NaN, 'report');   % ROW XC: AU_X is walled there\n"
     "    else, W = add(W, RPT, NaN, NaN, 'report'); end"),
])
print('apply_XC: done')

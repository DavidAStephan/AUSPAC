#!/usr/bin/env python3
"""apply_FS3.py -- ROW FS3 of programme FS (R414, register §1.-1136; PREREG_FS3.md): the farm export host and exogenous farm inventories.
Usage: python3 apply_FS3.py --root <repo tree> [--live]. Refuses the live repo without --live. Every anchor is asserted to occur exactly once."""
import os, re, sys
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', '..'))
root = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
assert root != REPO or '--live' in sys.argv, 'apply_FS3: refusing the live repo without --live'
TAG = 'ROW FS3 (R414, register §1.-1136)'

def edit(rel, pairs):
    p = os.path.join(root, rel); t = open(p, encoding='utf-8').read()
    for old, new in pairs:
        if isinstance(old, re.Pattern):
            m = old.findall(t); assert len(m) == 1, '%s: pattern %r matched %d times' % (rel, old.pattern[:60], len(m)); t = old.sub(lambda _: new, t)
        else:
            n = t.count(old); assert n == 1, '%s: anchor %r found %d times' % (rel, old[:70], n); t = t.replace(old, new)
    open(p, 'w', encoding='utf-8').write(t); print('apply_FS3: %-45s %d edits' % (rel, len(pairs)))

# ---------------------------------------------------------------------------------------------------------------------------------- exports.mod
edit('auspac/blocks/exports.mod', [
    ('AU_MN_DOM\nAU_BUF_M\n', 'AU_MN_DOM\nAU_BUF_M\nAU_X_AG       // %s: farm exports (the unprocessed BOP bundle, data/farm_series_q.csv), their own host\nAU_X_AG_O\nAU_X_AG_GAP\n' % TAG),
    ("AU_X_AG_USE   // ladder row 1.7 / T16 (2026-09-03): production's dln_x_ag_use (au_pac.mod:2984), defined in supply.mod:1054\n",
     "// [retired 2026-11-05, %s] AU_X_AG_USE: the farm leg left the non-resource host -- farm exports have their own host (AU_X_AG)\n"
     "AU_Q_AG   // %s: farm output (identities), foreign read -- the farm export target\nres_AU_X_AG\nres_AU_X_AG_O\n" % (TAG, TAG)),
    ('\nau_x_ag_val\n', '\nau_xag_a au_ecm_xag au_xag_const au_mnio_xag   // %s: the farm export host\n' % TAG),
    ("au_x_ag_val   = 0.040509;   // placeholder; exports.m READS production w_x_ag_val (ladder row 1.7 / T16). A NEW NAME, not a second assignment of supply's au_w_x_ag_val.\n",
     "au_xag_a = 0.4; au_ecm_xag = 0.1; au_xag_const = -0.74; au_mnio_xag = 0;   // %s: placeholders; exports.m ESTIMATES the first three, READS the last (io_content_weights)\n" % TAG),
    ('  + (au_x_us*AU_YHAT_US/100 + au_x_fx*AU_S_GAP/100 + au_x_ag_val*AU_X_AG_USE)/(1 - au_w_x_res)\n',
     '  + (au_x_us*AU_YHAT_US/100 + au_x_fx*AU_S_GAP/100)/(1 - au_w_x_res)   // %s: the farm leg left with farm exports (AU_X_AG); the non-farm slice keeps its own elasticities\n' % TAG),
    ('+ au_mnio_xnr*AU_X_NR;', '+ au_mnio_xnr*AU_X_NR + au_mnio_xag*AU_X_AG;   // %s: au_mnio_xnr is the bridge mn_xoth (AU_X_NR is non-farm), au_mnio_xag its mn_xag' % TAG),
    ('  AU_X = AU_X_RES + AU_X_NR;\n', '  AU_X = AU_X_RES + AU_X_NR + AU_X_AG;   // %s\n' % TAG),
    ('  AU_X_O = log(exp(AU_X_RES_O) + exp(AU_X_NR_O));', '  AU_X_O = log(exp(AU_X_RES_O) + exp(AU_X_NR_O) + exp(AU_X_AG_O));   // %s' % TAG),
    ('  // ---- THE SUPPLY BUFFERS (P-7\'s last clause)',
     "  // ---- ⭐⭐⭐ %s: THE FARM EXPORT HOST. Farm exports (the unprocessed BOP bundle: cereals, wool, live animals, fruit and vegetables,\n"
     "  // oil-seeds, textile fibres; R412 decision 2) error-correct on farm OUTPUT, the resource host's growth-neutral form. θ = 1 IMPOSED (a constant\n"
     "  // export share, R414; the free estimate 1.51 is disclosed); the speeds are ESTIMATED in exports.m. ABS farm inventories do not absorb farm\n"
     "  // output surprises (FS2: first-year stock share -0.008), so there is no farm buffer: farm inventories are the exogenous AU_IV_FARM (supply.mod).\n"
     "  // res_AU_X_AG_O is the launch share's rebase add-factor (auspac_baseline.m); with no buffer reading this target it is not a permanent flow.\n"
     "  [name='AU_X_AG_ECM']\n  diff(log(AU_X_AG)) = diff(AU_X_AG_O(-1)) + au_xag_a*(diff(AU_X_AG_O) - diff(AU_X_AG_O(-1))) + au_ecm_xag*AU_X_AG_GAP(-1) + res_AU_X_AG;\n\n"
     "  [name='AU_X_AG_GAP']\n  AU_X_AG_GAP = AU_X_AG_O - log(AU_X_AG);\n\n"
     "  [name='AU_X_AG_O']\n  AU_X_AG_O = log(AU_Q_AG) + au_xag_const + res_AU_X_AG_O;\n\n"
     "  // ---- THE SUPPLY BUFFERS (P-7's last clause)" % TAG),
    ('// non-resource exports moved -- +0.010 % of GDP/q after a terms-of-trade rise). A farm export split needs a data row first; farm stays displaced.\n',
     '// non-resource exports moved -- +0.010 % of GDP/q after a terms-of-trade rise). A farm export split needs a data row first; farm stays displaced.\n'
     '  // [superseded 2026-11-05, ' + TAG + '] the line above: the data row is FS1 and the split is the farm host above; the buffer stays withdrawn because\n'
     '  // the data reject it (FS2), not for want of a split.\n'),
])

# ---------------------------------------------------------------------------------------------------------------------------------- exports.m
edit('auspac/blocks/exports.m', [
    ("    'au_x_ag_val',  pprod('w_x_ag_val'), ...\n", ''),
    (re.compile(r"fprintf\(fid, '  %-24s = %\+\.10f   <- w_x_ag_val  on AU_X_AG_USE[^\n]*\n"), ''),
    ("for f3 = {'c','ibx','ih','gc','gi','xnr'}, set_param_value(['au_mnio_' f3{1}], iw3.mn.(f3{1})); end\n",
     "for f3 = {'c','ibx','ih','gc','gi'}, set_param_value(['au_mnio_' f3{1}], iw3.mn.(f3{1})); end\n"
     "set_param_value('au_mnio_xnr', iw3.mn.xoth); set_param_value('au_mnio_xag', iw3.mn.xag);   %% %s: AU_X_NR is the non-farm slice (bridge xoth); farm exports at xag\n" % TAG),
    ("for f3 = {'c','ibx','ih','gc','gi','xnr'}, fprintf(fid, '  %-24s = %+.10f\\n', ['au_mnio_' f3{1}], pval(['au_mnio_' f3{1}])); end",
     "for f3 = {'c','ibx','ih','gc','gi','xnr','xag'}, fprintf(fid, '  %-24s = %+.10f\\n', ['au_mnio_' f3{1}], pval(['au_mnio_' f3{1}])); end"),
    ("dbase.res_AU_X_RES = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_RES');\n",
     "dbase.res_AU_X_RES = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_RES');\n"
     "%% ---- ⭐⭐⭐ " + TAG + ": THE FARM EXPORT HOST's TWO SPEEDS, ESTIMATED, the resource host's regression on the same range (no constant: growth\n"
     "%% neutrality). The target is log farm VA plus the range-mean export share (θ = 1 IMPOSED, R414). AU_Q_AG_EST is farm VA from build_dbase.m (the column\n"
     "%% build_sector_layer.m writes AU_Q_AG from, which runs after this block). ⛔ The SPEC P2 stop rule as the resource host's: a in (0, 1], ecm > 0, each |t| > 2.\n"
     "f3q = log(dbase.AU_Q_AG_EST.data); f3x = log(dbase.AU_X_AG.data); f3in = r3in & isfinite(f3q) & isfinite(f3x);\n"
     "f3c = mean(f3x(f3in) - f3q(f3in)); set_param_value('au_xag_const', f3c);\n"
     "f3o = f3q + f3c; f3g = f3o - f3x; f3do = [NaN; diff(f3o)]; f3dx = [NaN; diff(f3x)];\n"
     "f3y = f3dx - [NaN; f3do(1:end-1)]; f3X = [f3do - [NaN; f3do(1:end-1)], [NaN; f3g(1:end-1)]];\n"
     "f3k = f3in & isfinite(f3y) & all(isfinite(f3X), 2);\n"
     "f3b = f3X(f3k,:) \\ f3y(f3k); f3e = f3y(f3k) - f3X(f3k,:)*f3b; f3s2 = (f3e'*f3e)/(sum(f3k) - 2); f3t = f3b ./ sqrt(diag(f3s2*inv(f3X(f3k,:)'*f3X(f3k,:))));\n"
     "fprintf('ROW FS3 farm export host: a = %.4f (t %.2f), ecm = %.4f (t %.2f), const %.4f, %d obs, R2 %.3f\\n', f3b(1), f3t(1), f3b(2), f3t(2), f3c, sum(f3k), 1 - var(f3e)/var(f3y(f3k)));\n"
     "assert(f3b(1) > 0 && f3b(1) <= 1 && abs(f3t(1)) > 2 && f3b(2) > 0 && abs(f3t(2)) > 2, ...\n"
     "    'exports ROW FS3 (SPEC P2): the farm export host is not identified (a %.4f t %.2f, ecm %.4f t %.2f) -- STOP, the principal decides', f3b(1), f3t(1), f3b(2), f3t(2));\n"
     "set_param_value('au_xag_a', f3b(1)); set_param_value('au_ecm_xag', f3b(2));\n"
     "dbase.AU_X_AG_O = dseries(f3o, dbase.dates(1), 'AU_X_AG_O'); dbase.AU_X_AG_GAP = dseries(f3g, dbase.dates(1), 'AU_X_AG_GAP');\n"
     "dbase.res_AU_X_AG_O = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_AG_O'); dbase.res_AU_X_AG = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_AG');\n"
     "% the COMPOSITE target and gap (written above, before the farm target existed) re-written with the farm leg, as exports.mod's AU_X_O now reads it\n"
     "dbase.AU_X_O   = dseries(log(exp(dbase.AU_X_RES_O.data) + exp(dbase.AU_X_NR_O.data) + exp(f3o)), dbase.dates(1), 'AU_X_O');\n"
     "dbase.AU_X_GAP = dseries(dbase.AU_X_O.data - log(dbase.AU_X.data), dbase.dates(1), 'AU_X_GAP');\n"),
    ("fprintf(fid, '\\nEXPORTS BLOCK: PORTED\\n');",
     "fprintf(fid, '\\n=== %s: ESTIMATED -- the farm export host, OLS on the resource host''s range, no constant (growth neutrality) ===\\n');\n"
     "fprintf(fid, '  %%-24s = %%+.10f   (t %%.2f)\\n', 'au_xag_a', pval('au_xag_a'), f3t(1)); fprintf(fid, '  %%-24s = %%+.10f   (t %%.2f)\\n', 'au_ecm_xag', pval('au_ecm_xag'), f3t(2));\n"
     "fprintf(fid, '  %%-24s = %%+.10f   (ESTIMATED: the range mean of log(X_AG/Q_AG), %%d obs -- the imposed θ = 1 target''s level)\\n', 'au_xag_const', pval('au_xag_const'), sum(f3in));\n"
     "fprintf(fid, '\\nEXPORTS BLOCK: PORTED\\n');" % TAG),
    ("    {'AU_EXP_ECM', 'AU_EXP_TARGET', 'AU_X_NR_GAP',", "    {'AU_EXP_ECM', 'AU_EXP_TARGET', 'AU_X_NR_GAP', 'AU_X_AG_ECM', 'AU_X_AG_GAP', 'AU_X_AG_O',"),
])

# ---------------------------------------------------------------------------------------------------------------------------------- supply.mod
edit('auspac/blocks/supply.mod', [
    ('AU_X_AG_CAP\nAU_X_AG_USE\n', 'AU_X_AG_USE\n'),
    ('AU_IV_GAP\nAU_IV_AG\nAU_IV_M\n', 'AU_IV_GAP\nAU_IV_M\n'),
    ('AU_X_NR AU_X_RES   // ROW NL2-A3: the export split (exports.mod), foreign reads\n',
     'AU_X_NR AU_X_RES   // ROW NL2-A3: the export split (exports.mod), foreign reads\nAU_X_AG AU_IV_FARM   // %s: farm exports (exports.mod) and farm inventories (exogenous, ABS data), foreign reads\n' % TAG),
    ('au_rho_ag au_eta_xag au_chi_xagcap au_chi_xag\n', 'au_rho_ag   // %s: au_eta_xag, au_chi_xagcap, au_chi_xag retired with AU_X_AG_CAP and AU_IV_AG\n' % TAG),
    ('au_lambda_iv au_psi_iv au_chi_ivag au_chi_ivm au_chi_ivmcap\n', 'au_lambda_iv au_psi_iv au_chi_ivm au_chi_ivmcap\n'),
    ('au_w_qn_ag au_ag_xag_c au_w_qn_m au_w_nm_g au_rho_ynm\n', 'au_w_qn_ag au_w_qn_m au_w_nm_g au_rho_ynm\n'),
    ('au_mn_xres_c = 0.735062; au_rho_ag = 0.6766; au_eta_xag = 1;\n', 'au_mn_xres_c = 0.735062; au_rho_ag = 0.6766;\n'),
    ('\nau_chi_xagcap = 1; au_chi_xag = 1;\n', '\n'),
    ('au_lambda_iv = 0.2553; au_psi_iv = 0.1978; au_chi_ivag = 1; au_chi_ivm = 1;', 'au_lambda_iv = 0.2553; au_psi_iv = 0.1978; au_chi_ivm = 1;'),
    ('au_w_qn_ag = 0.0213; au_ag_xag_c = 0.489347; au_w_qn_m', 'au_w_qn_ag = 0.0213; au_w_qn_m'),
    ('\n             + (AU_IV_AG  - AU_IV_AG(-1))\n', '\n'),
    ('\n              + (AU_IV_AG  - AU_IV_AG(-1))\n', '\n'),
    ('      + au_n_xoth*AU_X_NR + au_n_xres*AU_X_RES );', '      + au_n_xoth*AU_X_NR + au_n_xres*AU_X_RES + au_n_xag*AU_X_AG );   // %s: the farm leg at the bridge n_xag (AU_X_NR is the xoth slice it was valued at)' % TAG),
    ("  [name='AU_X_AG_CAP']\n  AU_X_AG_CAP = au_eta_xag*diff(AU_ELS_L);\n", "  // [retired 2026-11-05, %s] AU_X_AG_CAP: farm exports have their own host (exports.mod)\n" % TAG),
    (re.compile(r"  \[name='AU_X_AG_USE'\]\n  AU_X_AG_USE = [^;]*;\n"),
     "  [name='AU_X_AG_USE']\n  AU_X_AG_USE = diff(log(AU_X_AG)) - AU_G_QNM/100;   // %s: the ACTUAL farm-export deviation growth (exports.mod's host), not production's capacity proxy\n" % TAG),
    (re.compile(r"  \[name='AU_IV_AG'\]\n  AU_IV_AG = [^;]*;\n"),
     "  // [retired 2026-11-05, %s] AU_IV_AG: ABS farm inventories do not absorb farm output surprises (FS2: first-year stock share -0.008), and the\n"
     "  // gap-share term fed AU_YHAT_NM but not GDP. Farm inventories are the exogenous AU_IV_FARM in AU_IV_L (ABS data on history, R412 decision 3).\n" % TAG),
    ('AU_IV_L = AU_IV_STOCK*exp(AU_YSTAR_L) - AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) + AU_BUF_M;',
     'AU_IV_L = AU_IV_STOCK*exp(AU_YSTAR_L) - AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) + AU_BUF_M + AU_IV_FARM;   // %s: + the exogenous farm inventories' % TAG),
])

# ---------------------------------------------------------------------------------------------------------------------------------- supply.m
edit('auspac/blocks/supply.m', [
    ("'b_xres','chi_xsup','chi_xdd','mn_xres_c','rho_ag','eta_xag','chi_xagcap','chi_xag', ...", "'b_xres','chi_xsup','chi_xdd','mn_xres_c','rho_ag', ...   % " + TAG + ": eta_xag, chi_xagcap, chi_xag retired"),
    ("'lambda_iv','psi_iv','chi_ivag','chi_ivm','chi_ivmcap','w_qn_ag','ag_xag_c', ...", "'lambda_iv','psi_iv','chi_ivm','chi_ivmcap','w_qn_ag', ...   % " + TAG + ": chi_ivag, ag_xag_c retired"),
    ("    + [NaN; diff(dbase.AU_IV_GAP.data)] + [NaN; diff(dbase.AU_IV_AG.data)] + [NaN; diff(dbase.AU_IV_M.data)] ...", "    + [NaN; diff(dbase.AU_IV_GAP.data)] + [NaN; diff(dbase.AU_IV_M.data)] ...   % " + TAG + ": AU_IV_AG retired"),
    ("e3dIV  = [NaN; diff(dbase.AU_IV_GAP.data)] + [NaN; diff(dbase.AU_IV_AG.data)] + [NaN; diff(dbase.AU_IV_M.data)];", "e3dIV  = [NaN; diff(dbase.AU_IV_GAP.data)] + [NaN; diff(dbase.AU_IV_M.data)];   % " + TAG + ": AU_IV_AG retired"),
    ("c4S = dbase.AU_IV_STOCK.data; c4Y = dbase.AU_YSTAR_L.data; c4B = dbase.AU_BUF_M.data;",
     "c4S = dbase.AU_IV_STOCK.data; c4Y = dbase.AU_YSTAR_L.data; c4B = dbase.AU_BUF_M.data + fillmissing(dbase.AU_IV_FARM.data, 'constant', 0);   % " + TAG + ": the exogenous farm inventories ride with the buffer (both outside the stock law)"),
    ("b82_n_xres = pval('au_n_xres'); b82_chi = pval('au_chi_csup');", "b82_n_xres = pval('au_n_xres'); b82_chi = pval('au_chi_csup'); b82_n_xag = pval('au_n_xag');   % " + TAG),
    ("b82Sfun = @(HH,CRK_,YDW_,IBNM,IBM,IH,G,IG,XNR,XRES) ...", "b82Sfun = @(HH,CRK_,YDW_,IBNM,IBM,IH,G,IG,XNR,XRES,XAG) ...   % " + TAG + ": XAG, the farm export slot"),
    ("    + b82_w_nm_g*G + b82_n_gi*IG + b82_n_xoth*XNR + b82_n_xres*XRES;", "    + b82_w_nm_g*G + b82_n_gi*IG + b82_n_xoth*XNR + b82_n_xres*XRES + b82_n_xag*XAG;"),
    ("    dbase.AU_IH.data, dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_NR.data, dbase.AU_X_RES.data);", "    dbase.AU_IH.data, dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_NR.data, dbase.AU_X_RES.data, dbase.AU_X_AG.data);"),
    ("         dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_NR.data, dbase.AU_X_RES.data, QDW];", "         dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_NR.data, dbase.AU_X_RES.data, dbase.AU_X_AG.data, QDW];"),
    ("     + b82_n_xoth*dbase.AU_X_NR.data + b82_n_xres*dbase.AU_X_RES.data;", "     + b82_n_xoth*dbase.AU_X_NR.data + b82_n_xres*dbase.AU_X_RES.data + b82_n_xag*dbase.AU_X_AG.data;"),
    ("    dbase.AU_IH.data, dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_RES.data, dbase.AU_X_NR.data);", "    dbase.AU_IH.data, dbase.AU_G.data, dbase.AU_IG.data, dbase.AU_X_RES.data, dbase.AU_X_NR.data, dbase.AU_X_AG.data);"),
    ("           b82_w_ih_s, b82_w_gc, b82_w_gi, b82_w_x*(1-b82_w_x_res), b82_w_x*b82_w_x_res};",
     "           b82_w_ih_s, b82_w_gc, b82_w_gi, b82_w_x*(1-b82_w_x_res-b82_w_x_ag_val), b82_w_x*b82_w_x_res, b82_w_x*b82_w_x_ag_val};   % " + TAG + ": the farm slot"),
    ("b82farm = b82_w_x*b82_w_x_ag_val*(b82_n_xag - b82_n_xoth);", "b82farm = 0;   % " + TAG + ": the farm leg is a slot of S_p now (AU_X_AG), no longer a separate correction -- the same algebra"),
    ("    'xnr',   9,  b82ratio*b82_w_x*(1 - b82_w_x_res)*b82_n_xoth; ...", "    'xnr',   9,  b82ratio*b82_w_x*(1 - b82_w_x_res - b82_w_x_ag_val)*b82_n_xoth; ..."),
    ("    'xres',  10, b82ratio*b82_w_x*b82_w_x_res*b82_n_xres };", "    'xres',  10, b82ratio*b82_w_x*b82_w_x_res*b82_n_xres; ...\n    'xag',   11, b82ratio*b82_w_x*b82_w_x_ag_val*b82_n_xag };   % " + TAG),
    ("'AU_YHAT_AG_GAP', 'AU_X_AG_CAP', ...", "'AU_YHAT_AG_GAP', ...   % " + TAG + ": AU_X_AG_CAP retired"),
    ("'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_AG', 'AU_IV_M',", "'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_M',"),
])

# ---------------------------------------------------------------------------------------------------------------------------------- build_dbase.m
edit('auspac/data/build_dbase.m', [
    ("AU_M = align_on(qkey(P.date), P.A2304115J, mk) / M_PER_BN;   % imports of g&s, cvm, $m -> $bn\n",
     "AU_M = align_on(qkey(P.date), P.A2304115J, mk) / M_PER_BN;   % imports of g&s, cvm, $m -> $bn\n"
     "% ⭐ " + TAG + ": farm exports (the unprocessed BOP bundle, R412 decision 2) and farm inventories (ABS A2302516K), SA chain volume, FY2024\n"
     "% reference, $m -> $bn -- data/build_farm_series.py (ROW FS1: its own X-11-type seasonal filter; ABS publishes no SA for either).\n"
     "FSD  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'farm_series_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'farm_series_q.csv');\n"
     "fsdk = str2double(extractBefore(FSD.TIME_PERIOD, 5))*4 + str2double(extractAfter(FSD.TIME_PERIOD, '-Q')) - 1;\n"
     "AU_X_AG = align_on(fsdk, FSD.x_ag_cvm_sa, mk) / M_PER_BN;  AU_IV_FARM = align_on(fsdk, FSD.iv_farm_sa, mk) / M_PER_BN;\n"
     "assert(sum(isfinite(AU_X_AG)) > 100 && sum(isfinite(AU_IV_FARM)) > 100, 'build_dbase ROW FS3: farm_series_q.csv did not align (%d / %d quarters)', sum(isfinite(AU_X_AG)), sum(isfinite(AU_IV_FARM)));\n"),
    ("dG    = dl(AU_G); dIG = dl(AU_IG); dX = dl(AU_X); dM = dl(AU_M);", "dG    = dl(AU_G); dIG = dl(AU_IG); dX = dl(AU_X); dM = dl(AU_M); dXAG = dl(AU_X_AG);   % " + TAG),
    ("KDWG = zz(); KDWU = zz(); XRES = zz(); AGG = zz(); XAGC = zz(); XAGU = zz();", "KDWG = zz(); KDWU = zz(); XRES = zz(); AGG = zz(); XAGU = zz();"),
    ("    KDWG(:) = NaN; KDWU(:) = NaN; XRES(:) = NaN; AGG(:) = 0; XAGC(:) = NaN; XAGU(:) = NaN;", "    KDWG(:) = NaN; KDWU(:) = NaN; XRES(:) = NaN; AGG(:) = 0; XAGU(:) = NaN;"),
    ("        XAGC(t) = m5.eta_xag*fin(dELS(t));\n        XAGU(t) = m5.chi_xagcap*XAGC(t) + m5.chi_xag*m5.eta_xag*(AGG(t) - AGG(t-1));",
     "        XAGU(t) = fin(dXAG(t) - m5.g_qnm/100);   % " + TAG + ": the ACTUAL farm-export deviation growth (supply.mod's AU_X_AG_USE; AU_G_QNM's history is m5.g_qnm)"),
    ("nf_ag = d5.chi_ivag*(d5.w_qn_ag - m5.chi_xag*m5.eta_xag*m5.w_x*m5.w_x_ag_val*d5.ag_xag_c);\n", "% [retired 2026-11-05, " + TAG + "] nf_ag and IVA: AU_IV_AG retired; farm inventories are the ABS series AU_IV_FARM\n"),
    ("IVA(k0) = nf_ag*AGG(k0);\n", ""),
    ("    IVA(t)  = nf_ag*AGG(t);\n", ""),
    ("            + (IVG(t) - IVG(t-1)) + (IVA(t) - IVA(t-1)) + (IVM(t) - IVM(t-1));", "            + (IVG(t) - IVG(t-1)) + (IVM(t) - IVM(t-1));"),
    ("AU_IV_STOCK = IVS;  AU_IV_GAP = IVG;  AU_IV_AG = IVA;  AU_IV_M = IVM;", "AU_IV_STOCK = IVS;  AU_IV_GAP = IVG;  AU_IV_M = IVM;"),
    ("fprintf('  inventory netting factors: ag %+.6f  mining %+.6f\\n', nf_ag, nf_m);", "fprintf('  inventory netting factor: mining %+.6f (the farm factor retired with AU_IV_AG, ROW FS3)\\n', nf_m);"),
    ("QM3  = align_on(sk3, SP3.q_mining, mk) / M_PER_BN; QA3 = align_on(sk3, SP3.q_ag, mk) / M_PER_BN;   % the SAME columns build_sector_layer.m reads\n",
     "QM3  = align_on(sk3, SP3.q_mining, mk) / M_PER_BN; QA3 = align_on(sk3, SP3.q_ag, mk) / M_PER_BN;   % the SAME columns build_sector_layer.m reads\n"
     "AU_Q_AG_EST = QA3;   % " + TAG + ": farm VA for the farm export host's estimation in exports.m, which runs before build_sector_layer.m writes AU_Q_AG (the same column)\n"),
    ("AU_X_NR  = AU_X - AU_X_RES;", "AU_X_NR  = AU_X - AU_X_RES - AU_X_AG;   % " + TAG + ": non-resource NON-FARM exports"),
    ("+ IW3.mn.gi*AU_IG + IW3.mn.xnr*AU_X_NR;", "+ IW3.mn.gi*AU_IG + IW3.mn.xoth*AU_X_NR + IW3.mn.xag*AU_X_AG;   % " + TAG + ": the bridge xoth and xag rows"),
    ("AU_IV_L     = IVP_L - fin([NaN; IVP_L(1:end-1)]) + fin(AU_BUF_M);", "AU_IV_L     = IVP_L - fin([NaN; IVP_L(1:end-1)]) + fin(AU_BUF_M) + fin(AU_IV_FARM);   % " + TAG + ": + the ABS farm inventories (they leave AU_REST_DEM on the next line)"),
    ("AU_YHAT_AG_GAP = AGG;  AU_X_AG_CAP = XAGC;  AU_X_AG_USE = XAGU;", "AU_YHAT_AG_GAP = AGG;  AU_X_AG_USE = XAGU;"),
    ("'AU_YHAT_AG_GAP', 'AU_X_AG_CAP', 'AU_X_AG_USE',", "'AU_YHAT_AG_GAP', 'AU_X_AG', 'AU_X_AG_USE',"),
    ("AU_YHAT_AG_GAP AU_X_AG_CAP AU_X_AG_USE", "AU_YHAT_AG_GAP AU_X_AG AU_X_AG_USE"),
    ("'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_AG', 'AU_IV_M',", "'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_FARM', 'AU_Q_AG_EST', 'AU_IV_M',"),
    ("AU_IV_STOCK AU_IV_GAP AU_IV_AG AU_IV_M", "AU_IV_STOCK AU_IV_GAP AU_IV_FARM AU_Q_AG_EST AU_IV_M"),
])

# ---------------------------------------------------------------------------------------------------------------------------------- io_content_weights.m
edit('auspac/io_content_weights.m', [
    ("map = {'c', '_c'; 'ibx', '_ibx'; 'ih', '_ih_io'; 'gc', '_g'; 'gi', '_gi_io'; 'xnr', '_xnr'; 'xres', '_xres'};",
     "map = {'c', '_c'; 'ibx', '_ibx'; 'ih', '_ih_io'; 'gc', '_g'; 'gi', '_gi_io'; 'xnr', '_xnr'; 'xres', '_xres'; 'xoth', '_xoth'; 'xag', '_xag'};   % " + TAG + ": xoth = AU_X_NR since the farm split, xag = AU_X_AG; xnr kept for its readers"),
])

# ---------------------------------------------------------------------------------------------------------------------------------- auspac_baseline.m
edit('auspac/parity/auspac_baseline.m', [
    ("          'res_AU_X_NR_O', 'AU_X_NR',  'AU_X_NR_O',      'T','',''; ...   % ROW IG3: NON-RESOURCE only -- the resource target must carry NO add-factor\n",
     "          'res_AU_X_NR_O', 'AU_X_NR',  'AU_X_NR_O',      'T','',''; ...   % ROW IG3: NON-RESOURCE only -- the resource target must carry NO add-factor\n"
     "          'res_AU_X_AG_O', 'AU_X_AG',  'AU_X_AG_O',      'T','',''; ...   % " + TAG + ": the farm export share at launch (no buffer reads this target)\n"),
    ("        X0(:, j) = lvl * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)');\n",
     "        X0(:, j) = lvl * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)');\n"
     "        jf = find(strcmp(exon, 'AU_IV_FARM'), 1);   % " + TAG + ": farm inventories take AU_REST_DEM's own rule -- the record carried them INSIDE it\n"
     "        if ~isempty(jf), lvf = Xterm(last).data(jf); assert(isfinite(lvf), 'auspac_baseline ROW FS3: AU_IV_FARM has no launch value'); X0(:, jf) = lvf * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)'); end\n"),
    ("+ iw3.mn.gi*L3('AU_IG') + iw3.mn.xnr*L3('AU_X_NR');", "+ iw3.mn.gi*L3('AU_IG') + iw3.mn.xoth*L3('AU_X_NR') + iw3.mn.xag*L3('AU_X_AG');   % " + TAG),
    ("dbase{'res_AU_X_RES'}  = [];\n", "dbase{'res_AU_X_RES'}  = [];\ndbase{'res_AU_X_AG'}   = [];   % " + TAG + ": the farm export host's residual, solved by the inversion\n"),
    ("'res_AU_X_NR','res_AU_X_RES', ...\n                 'res_AU_M',", "'res_AU_X_NR','res_AU_X_RES','res_AU_X_AG', ...   % " + TAG + "\n                 'res_AU_M',"),
])
edit('auspac/gates/pilot_gate.m', [
    ("dbase{'res_AU_X_RES'}  = [];\n", "dbase{'res_AU_X_RES'}  = [];\ndbase{'res_AU_X_AG'}   = [];   % " + TAG + ": the farm export host's residual, solved by the inversion\n"),
])

# ---------------------------------------------------------------------------------------------------------------------------------- Check IOA + probe
edit('auspac/probes/io_account_probe.m', [
    ("'AU_X_NR','AU_X_RES','AU_M',", "'AU_X_NR','AU_X_RES','AU_X_AG','AU_M',"),
    ("X0 = {'AU_REST_DEM','res_AU_YER','AU_SD'};", "X0 = {'AU_REST_DEM','res_AU_YER','AU_SD','AU_IV_FARM'};   % " + TAG + ": + AU_X_AG / AU_IV_FARM"),
])
edit('auspac/aux/check_io_account.py', [
    ("'xnr': x['AU_X_NR'], 'xres': x['AU_X_RES']}", "'xnr': x['AU_X_NR'], 'xres': x['AU_X_RES'], 'xag': x['AU_X_AG']}   # ROW FS3 (R414): AU_X_NR is the non-farm slice"),
    ("xnr=p['au_tlsp_x'], xres=p['au_tlsp_x'])", "xnr=p['au_tlsp_x'], xres=p['au_tlsp_x'], xag=p['au_tlsp_x'])"),
    ("xnr=p['au_mnio_xnr'], xres=p['au_mn_xres_c'])", "xnr=p['au_mnio_xnr'], xres=p['au_mn_xres_c'], xag=p['au_mnio_xag'])"),
    ("xnr=p['au_n_xoth'], xres=p['au_n_xres'])", "xnr=p['au_n_xoth'], xres=p['au_n_xres'], xag=p['au_n_xag'])"),
    ("xnr=c['tax_xnr'], xres=c['tax_xres'])", "xnr=c['tax_xoth'], xres=c['tax_xres'], xag=c['tax_xag'])"),
    ("xnr=c['imp_xnr'], xres=c['imp_xres'])", "xnr=c['imp_xoth'], xres=c['imp_xres'], xag=c['imp_xag'])"),
    ("xnr=c['ag_xnr'], xres=c['ag_xres'])", "xnr=c['ag_xoth'], xres=c['ag_xres'], xag=c['ag_xag'])"),
    ("IV_net=x['AU_IV_L'] - x['AU_BUF_M'] - rT*p['au_tlsp_inv']*x['AU_IV_L'],", "IV_net=x['AU_IV_L'] - x['AU_IV_FARM'] - x['AU_BUF_M'] - rT*p['au_tlsp_inv']*x['AU_IV_L'], IVF=x['AU_IV_FARM'],"),
    ("  IV_net = inventories less the mining buffer, less its tax.", "  IV_net = inventories less the mining buffer and the farm inventories, less their tax; IVF = the exogenous farm inventories (ROW FS3, R414)."),
    ("% ('shock', 'Q_NM', 'content', 'Z', 'IV_net', 'FARM', 'DWC', 'NMK_RENT', 'remainder', 'Z:index'))", "% ('shock', 'Q_NM', 'content', 'Z', 'IV_net', 'IVF', 'FARM', 'DWC', 'NMK_RENT', 'remainder', 'Z:index'))"),
    ("'%-10s %8s %8s %8s %8s %8s %8s %8s %11s %8s' %", "'%-10s %8s %8s %8s %8s %8s %8s %8s %8s %11s %8s' %"),
    ("'%-10s %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %11.2e %8.3f' % (a, rms(dev(a, 'QNM')), rms(dev(a, 'IO')), rms(dev(a, 'Z')), rms(dev(a, 'IV_net')),",
     "'%-10s %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %11.2e %8.3f' % (a, rms(dev(a, 'QNM')), rms(dev(a, 'IO')), rms(dev(a, 'Z')), rms(dev(a, 'IV_net')), rms(dev(a, 'IVF')),"),
])
print('apply_FS3: DONE')

#!/usr/bin/env python3
"""apply_IG7C2.py -- ROW IG7c (ROW_IG7C_SPEC.md; register 1.-569): household PROPERTY income on the distributable-VA base (cannot reach zero).
  identities  AU_GOS_DIST = GOS_NM + GOS_AG + (1 - au_phi_fo)*GOS_M;  AU_PROPN = exp(AU_PROPADJ)*AU_GOS_DIST;  AU_PROP_HR = AU_PROPN / P_C
  build_dbase AU_PROPN (ABS 5206 A2302916W, SA) and AU_PROP_HR = AU_PROPN/(IPD/100) -- DATA on history
  build_sector_layer  AU_GOS_DIST history by its identity; AU_PROPADJ = log(AU_PROPN/AU_GOS_DIST) time-varying on history, held at launch
  fiscal.mod [H11]  AU_PROP_H_REAL_GAP = log(AU_PROP_HR) - (NSTAR + PROD_LAB) - au_prop_launch + res; the ported AR proxy retires
Anchors asserted with their EXPECTED COUNT; a sentinel refuses a second application. Usage: python3 apply_IG7C2.py [--root <dd_twin dir>]."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW IG7c2 (register 1.-575)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_IG7C2: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_IG7C2: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_IG7C2: edited {rel} ({len(pairs)} anchors)')


TREND = 'AU_NSTAR_L - AU_EFF_L - AU_LSUP_L + AU_NSUP_L'
# ------------------------------------------------------------------ build_dbase.m: the property-income DATA
edit('data/build_dbase.m', [
    ("\ndbase.save(fullfile(root, 'dbase'), 'mat');\n",
     "\n% " + SENT + ": household PROPERTY INCOME receivable (interest, dividends, reinvested earnings, rent on natural assets), ABS 5206\n"
     "% household income account A2302916W (SA, $m -> $bn), read through get_series; at consumption prices by the HFCE IPD (IG7a's deflator).\n"
     "% build_sector_layer.m ties it to distributed GOS (AU_PROPADJ), so the identities hold exactly on history.\n"
     "[pi_d, pi_v] = get_series('A2302916W'); PROPN = align_on(qkey(pi_d), pi_v, mk) / M_PER_BN;\n"
     "assert(sum(isfinite(PROPN)) > 100 && all(PROPN(isfinite(PROPN)) > 0), 'build_dbase ROW IG7c: property income receivable is not a positive $bn series');\n"
     "dbase.AU_PROPN   = dseries(PROPN, dbase.dates(1), 'AU_PROPN');\n"
     "dbase.AU_PROP_HR = dseries(PROPN ./ (HFCE_IPD / 100), dbase.dates(1), 'AU_PROP_HR');\n"
     "\ndbase.save(fullfile(root, 'dbase'), 'mat');\n", 1, 'PROPN data'),
])
# ------------------------------------------------------------------ identities
edit('simulation/identities/endogenous.inc', [
    ("\n\tAU_HH_DIR\n", "\n\tAU_HH_DIR\n\tAU_GOS_DIST\n\tAU_VA_DIST\n\tAU_SH_DIST\n\tAU_PROPN\n\tAU_PROP_HR\n", 1, 'endogenous'),
])
edit('simulation/identities/exogenous.inc', [
    ("\n\tAU_PADJ_C\n", "\n\tAU_PADJ_C\n\tAU_PROPADJ\n", 1, 'exogenous'),
])
edit('simulation/identities/model.inc', [
    ("[name='AU_GOS_AG', type='longrun']\nAU_GOS_AG = AU_VN_AG - AU_COE_AG;\n",
     "[name='AU_GOS_AG', type='longrun']\nAU_GOS_AG = AU_VN_AG - AU_COE_AG;\n\n"
     "[name='AU_GOS_DIST', type='longrun']\n"
     "AU_GOS_DIST = AU_GOS_NM + AU_GOS_AG + (1 - au_phi_fo)*AU_GOS_M;   // " + SENT + ": the operating surplus distributable to resident households -- market, farm and the domestically owned mining share. Non-market GOS goes to government and dwellings GOS is imputed rent, a separate household line\n\n"
     "[name='AU_VA_DIST', type='longrun']\n"
     "AU_VA_DIST = AU_VN_NM + AU_VN_AG + (1 - au_phi_fo)*AU_VN_M;   // " + SENT + ": the matching distributable nominal VALUE ADDED, strictly positive\n\n"
     "[name='AU_SH_DIST', type='longrun']\n"
     "AU_SH_DIST = AU_GOS_DIST / AU_VA_DIST;   // " + SENT + ": its profit share\n\n"
     "[name='AU_PROPN', type='longrun']\n"
     "AU_PROPN = exp(AU_PROPADJ + (AU_SH_DIST - au_sh_dist0)/au_sh_dist0)*AU_VA_DIST;   // " + SENT + ": household property income receivable, nominal -- to first order the distributed share of GOS, on a base that cannot reach zero, the ABS series on history\n\n"
     "[name='AU_PROP_HR', type='longrun']\n"
     "AU_PROP_HR = AU_PROPN / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100);   // " + SENT + ": at consumption prices (IG7a's deflator)\n", 1, 'identities'),
])
# ------------------------------------------------------------------ build_sector_layer.m: GOS_DIST history, AU_PROPADJ, au_phi_fo
edit('data/build_sector_layer.m', [
    ("TP = [TP; {'au_share_n_m', sh.M; 'au_share_n_nmk', sh.NMK; 'au_share_n_ag', sh.AG}];",
     "TP = [TP; {'au_share_n_m', sh.M; 'au_share_n_nmk', sh.NMK; 'au_share_n_ag', sh.AG}];\n"
     "TP = [TP; {'au_phi_fo', pprod('phi_fo')}];   % " + SENT + ": the foreign-owned mining share, READ (financial.mod ports the same value; one source, production)", 1, 'TP phi_fo'),
    ("gdpi = cm + cn + ca + ck + gm + gnm + gnk + VN(:, 4) + gag + tlsn; dbase.AU_GDPI_N = dseries(gdpi, d0, 'AU_GDPI_N');\n",
     "gdpi = cm + cn + ca + ck + gm + gnm + gnk + VN(:, 4) + gag + tlsn; dbase.AU_GDPI_N = dseries(gdpi, d0, 'AU_GDPI_N');\n"
     "% " + SENT + ": distributable GOS and the distributed share. AU_PROPADJ is TIME-VARYING on history (the ABS property income over the model's\n"
     "% distributable GOS), carried backward and forward, held at launch on the projection -- so AU_PROPN = exp(AU_PROPADJ)*AU_GOS_DIST holds exactly.\n"
     "gdist = gnm + gag + (1 - pprod('phi_fo'))*gm; dbase.AU_GOS_DIST = dseries(gdist, d0, 'AU_GOS_DIST');\n"
     "okd = isfinite(gdist); assert(all(gdist(okd) > 0), 'build_sector_layer ROW IG7c: distributable GOS is not positive somewhere');\n"
     "vadist = VN(:, 2) + VN(:, 5) + (1 - pprod('phi_fo'))*VN(:, 1); dbase.AU_VA_DIST = dseries(vadist, d0, 'AU_VA_DIST');\n"
     "shd = gdist ./ vadist; dbase.AU_SH_DIST = dseries(shd, d0, 'AU_SH_DIST'); sh0 = shd(find(isfinite(shd), 1, 'last'));\n"
     "assert(isfinite(sh0) && sh0 > 0.05 && sh0 < 0.95, 'build_sector_layer ROW IG7c2: the launch profit share %.4f is implausible', sh0);\n"
     "TP = [TP; {'au_sh_dist0', sh0}];   % the launch profit share, READ -- the identities TP files are REWRITTEN whole (aggregate reads one parameters line)\n"
     "fp = fopen(fullfile(idd, 'parameters.inc'), 'w'); fprintf(fp, 'parameters %s ;\\n', strjoin(TP(:, 1)', ' ')); fclose(fp);\n"
     "fv = fopen(fullfile(idd, 'parameter-values.inc'), 'w'); for k = 1:size(TP, 1), fprintf(fv, '%s = %.16g;\\n', TP{k, 1}, TP{k, 2}); end; fclose(fv);\n"
     "padj7 = log(g('AU_PROPN') ./ vadist) - (shd - sh0)/sh0; f1p = find(isfinite(padj7), 1); f2p = find(isfinite(padj7), 1, 'last');\n"
     "assert(~isempty(f1p) && f2p - f1p > 100, 'build_sector_layer ROW IG7c: property income and distributable GOS overlap in too few quarters');\n"
     "padj7(1:f1p-1) = padj7(f1p); padj7(f2p+1:end) = padj7(f2p); dbase.AU_PROPADJ = dseries(padj7, d0, 'AU_PROPADJ');\n"
     "fprintf('build_sector_layer ROW IG7c: property income / distributable GOS %.3f at %s (history range %.3f..%.3f), held on the projection\\n', exp(padj7(f2p)), char(dq(f2p)), exp(min(padj7)), exp(max(padj7)));\n",
     1, 'GOS_DIST history'),
])
# ------------------------------------------------------------------ fiscal.mod / .m
edit('blocks/fiscal.mod', [
    ("AU_WB_L   // ROW IG7a (register 1.-568): real household labour income against trend (consumption.mod), foreign read\n",
     "AU_WB_L   // ROW IG7a (register 1.-568): real household labour income against trend (consumption.mod), foreign read\n"
     "AU_PROP_HR   // " + SENT + ": household property income at consumption prices (identities), and its trend -- foreign reads\n"
     "AU_NSTAR_L\nAU_EFF_L\nAU_LSUP_L\nAU_NSUP_L\n", 1, 'varexo'),
    ("au_rho_prop_h au_alpha_prop_y au_alpha_prop_ph au_alpha_prop_i au_alpha_prop_com", "au_prop_launch", 1, 'param decl'),
    ("au_rho_prop_h = 0.644; au_alpha_prop_y = 0.377; au_alpha_prop_ph = 0.256;\nau_alpha_prop_i = 0.5; au_alpha_prop_com = 0.01;",
     "au_prop_launch = 0;   // " + SENT + ": placeholder, set by fiscal.m to the launch value (re-centring). rho_prop, alpha_prop_y/ph/i/com RETIRED", 1, 'param values'),
    ("  [name='AU_PROP_H_REAL_GAP']\n"
     "  AU_PROP_H_REAL_GAP = au_rho_prop_h*AU_PROP_H_REAL_GAP(-1)\n"
     "                     + au_alpha_prop_y*AU_Y_GAP(-1)\n"
     "                     + au_alpha_prop_ph*AU_PH_GAP(-1)\n"
     "                     + au_alpha_prop_i*(AU_I_GAP(-1)/100)\n"
     "                     + au_alpha_prop_com*(100*(AU_PCOM_L(-1) - au_pcom_norm)/100)\n"
     "                     + res_AU_PROP_H;\n",
     "  // " + SENT + ": the INCOME FLOW replaces production's AR proxy. Household property income is the distributed share of operating\n"
     "  // surplus (identities AU_PROPN, the ABS series on history), at consumption prices, against trend employment + trend productivity,\n"
     "  // re-centred at launch. The proxy's house-price and interest legs go: imputed rent is AU_VN_DW and deposit interest is the host's\n"
     "  // own AU_DEP_INC_GAP leg. A departure from production, disclosed in the coverage map.\n"
     "  [name='AU_PROP_H_REAL_GAP']\n"
     "  AU_PROP_H_REAL_GAP = log(AU_PROP_HR) - " + TREND + " - au_prop_launch\n"
     "                     + res_AU_PROP_H;\n", 1, 'PROP equation'),
])
edit('blocks/fiscal.m', [
    ("    'rho_prop','au_rho_prop_h'; 'alpha_prop_y','au_alpha_prop_y'; ...\n"
     "    'alpha_prop_ph','au_alpha_prop_ph'; 'alpha_prop_i','au_alpha_prop_i'; ...\n"
     "    'alpha_prop_com','au_alpha_prop_com'; ...\n",
     "    ... % " + SENT + ": rho_prop, alpha_prop_y/ph/i/com RETIRED with the proxy\n", 1, 'port map'),
    ("assert(all(isfinite(wflow(f7t0:f7t1))), 'fiscal ROW IG7a: the labour-income flow is not finite over the household window');\n",
     "assert(all(isfinite(wflow(f7t0:f7t1))), 'fiscal ROW IG7a: the labour-income flow is not finite over the household window');\n"
     "% " + SENT + ": the property-income FLOW by its own law on the dbase (AU_PROP_HR from build_dbase), re-centred at its launch value\n"
     "prtrend = dbase.AU_NSTAR_L.data + dbase.AU_EFF_L.data + dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data;\n"
     "prraw = log(dbase.AU_PROP_HR.data) - prtrend; prlaunch = prraw(find(isfinite(prraw), 1, 'last'));\n"
     "set_param_value('au_prop_launch', prlaunch); assert(abs(pval('au_prop_launch') - prlaunch) < 1e-12, 'fiscal ROW IG7c: au_prop_launch did not land');\n"
     "prflow = prraw - prlaunch;\n"
     "assert(all(isfinite(prflow(f7t0:f7t1))), 'fiscal ROW IG7c: the property-income flow is not finite over the household window');\n", 1, 'prflow'),
    ("    prh(t)  = pval('au_rho_prop_h')*prh(t-1) + pval('au_alpha_prop_y')*yg1 ...\n"
     "            + pval('au_alpha_prop_ph')*E2.AU_PH_GAP(t-1) + pval('au_alpha_prop_i')*(ig1/100) ...\n"
     "            + pval('au_alpha_prop_com')*(100*(E2.AU_PCOM_L(t-1) - e7_norm)/100);\n",
     "    prh(t)  = prflow(t);   % " + SENT + "\n", 1, 'prh law'),
])
print('apply_IG7C2: done')

# Check V (provenance): au_prop_launch is DERIVED, tagged in fiscal's report under its DERIVED header (L132A's Check V flag)
_p = R / 'blocks/fiscal.m'; _t = _p.read_text()
_anc = "fprintf(fid, '    ~%.0f pp of GDP enters AU_REV_RES_GAP and thence AU_B_G.\\n', 100*pval('au_pcom_norm'));\n"
if _t.count(_anc) != 1: sys.exit('apply_IG7C2: fiscal.m DERIVED anchor not found once')
_t = _t.replace(_anc, _anc + "fprintf(fid, '  %-24s = %+.16g   <- the launch value of log(AU_PROP_HR) - (NSTAR + PROD_LAB), a re-centring\\n', 'au_prop_launch', pval('au_prop_launch'));   % ROW IG7c2 (register 1.-575)\n"
                          "fprintf(fid, '    CONSTANT with no economics (the au_wb_l_launch idiom, ROW IG7c2): the property-income gap is zero at launch.\\n');\n")
_p.write_text(_t); print('apply_IG7C2: fiscal.m au_prop_launch DERIVED tag')

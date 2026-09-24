#!/usr/bin/env python3
"""apply_IG7A.py -- ROW IG7a (ROW_IG7A_SPEC.md, "IG7a on PC0-prime"; register 1.-567): household labour income from the income account,
deflated by the CONSUMPTION DEFLATOR (the principal's ruling 1.-557(3)).
  IG7a-D  AU_PADJ_C time-varying on history, so the consumption deflator IS the ABS HFCE IPD (5206 T5 A2303940R) there; held at launch.
  IG7a-1  AU_HH_DIR = AU_COE / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100); history AU_COE/(IPD/100) in build_dbase (law = history).
          AU_WB_L netted by trend employment + trend productivity (AU_NSTAR_L + AU_PROD_LAB, written as its identity
          AU_EFF_L + AU_LSUP_L - AU_NSUP_L so consumption.m, pilot step 3, has every input).
  IG7a-2  AU_WT_H_REAL_GAP = AU_WB_L + the PAYG leg: the income flow replaces the ported AR proxy (rho_wtH, alpha_wtH_y, alpha_wtH_u retire).
Anchors asserted with their EXPECTED COUNT; a sentinel refuses a second application. Usage: python3 apply_IG7A.py [--root <dd_twin dir>]."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW IG7a (register 1.-567)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_IG7A: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_IG7A: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_IG7A: edited {rel} ({len(pairs)} anchors)')


TREND = 'AU_NSTAR_L - AU_EFF_L - AU_LSUP_L + AU_NSUP_L'   # minus (NSTAR + PROD_LAB), PROD_LAB = EFF + LSUP - NSUP
# ------------------------------------------------------------------ data: build_dbase.m (IG7a-1 history)
edit('data/build_dbase.m', [
    ("AU_HH_DIR = (T.au_coe / M_PER_BN) ./ T.au_cpi;       % $bn deflated by the CPI index\n",
     "% " + SENT + ": AU_HH_DIR is built below, after the quarter keys exist -- deflated by the ABS HFCE implicit deflator\n", 1, 'HH_DIR (old)'),
    ("AU_PQ_NM = align_on(qkey(PDEF.date), PDEF.dfd_ipd, mk);   % index, same class as AU_PQ (au_cpi)\n",
     "AU_PQ_NM = align_on(qkey(PDEF.date), PDEF.dfd_ipd, mk);   % index, same class as AU_PQ (au_cpi)\n"
     "% " + SENT + ": real household labour income = COE deflated by the CONSUMPTION DEFLATOR (the principal's ruling 1.-557(3)), whose\n"
     "% history is the ABS 5206 T5 household final consumption implicit price deflator A2303940R (SA, 2023-24 = 100), read through get_series.\n"
     "% build_sector_layer.m makes the model's consumption deflator equal it on history (AU_PADJ_C), so the identity holds exactly there.\n"
     "if isempty(which('get_series')), addpath(fullfile(root, '..', '..', 'data')); end\n"
     "[hfce_d, hfce_v] = get_series('A2303940R');\n"
     "HFCE_IPD  = align_on(qkey(hfce_d), hfce_v, mk);\n"
     "assert(sum(isfinite(HFCE_IPD)) > 100, 'build_dbase ROW IG7a: the HFCE IPD has %d finite quarters on the panel', sum(isfinite(HFCE_IPD)));\n"
     "AU_HH_DIR = (T.au_coe / M_PER_BN) ./ (HFCE_IPD / 100);   % $bn at 2023-24 consumption prices\n", 1, 'HH_DIR (new)'),
])
# ------------------------------------------------------------------ build_sector_layer.m (IG7a-D)
edit('data/build_sector_layer.m', [
    ("px = @(f) exp((PL.(f) + PA.(f))/100);\n",
     "% " + SENT + " IG7a-D: the consumption deflator's HISTORY is the ABS HFCE IPD (A2303940R), so AU_PADJ_C is TIME-VARYING there,\n"
     "% carried backward from its first finite value and forward from its last; the projection holds it (exogenous levels are held).\n"
     "% It reaches only the nominal reporting layer (AU_EN_C and its sums) and the household-income identity, which build_dbase built on the\n"
     "% same series, so that identity holds exactly on history.\n"
     "[hd_ig7, hv_ig7] = get_series('A2303940R'); hk_ig7 = year(hd_ig7)*4 + quarter(hd_ig7) - 1;\n"
     "dk_ig7 = zeros(n, 1); for i = 1:n, dk_ig7(i) = str2double(extractBefore(dq(i), 'Q'))*4 + str2double(extractAfter(dq(i), 'Q')) - 1; end\n"
     "ipd_ig7 = nan(n, 1); [tf_ig7, lo_ig7] = ismember(dk_ig7, hk_ig7); ipd_ig7(tf_ig7) = hv_ig7(lo_ig7(tf_ig7));\n"
     "pa_ig7 = 100*log(ipd_ig7/100) - PL.C; f1_ig7 = find(isfinite(pa_ig7), 1); f2_ig7 = find(isfinite(pa_ig7), 1, 'last');\n"
     "assert(~isempty(f1_ig7) && f2_ig7 - f1_ig7 > 100, 'build_sector_layer ROW IG7a: the HFCE IPD and the consumption price overlap in too few quarters');\n"
     "pa_ig7(1:f1_ig7-1) = pa_ig7(f1_ig7); pa_ig7(f2_ig7+1:end) = pa_ig7(f2_ig7);\n"
     "PA.C = pa_ig7; dbase.AU_PADJ_C = dseries(pa_ig7, d0, 'AU_PADJ_C');\n"
     "fprintf('build_sector_layer ROW IG7a-D: AU_PADJ_C time-varying on history (%s..%s), range %+.3f..%+.3f; held at %+.4f\\n', char(dq(f1_ig7)), char(dq(f2_ig7)), min(pa_ig7), max(pa_ig7), pa_ig7(end));\n"
     "px = @(f) exp((PL.(f) + PA.(f))/100);\n", 1, 'PADJ_C'),
])
# ------------------------------------------------------------------ identities (IG7a-1)
edit('simulation/identities/model.inc', [
    ("AU_HH_DIR = AU_COE / AU_PQ + res_AU_HH_DIR;",
     "AU_HH_DIR = AU_COE / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100) + res_AU_HH_DIR;   // " + SENT + ": deflated by the CONSUMPTION DEFLATOR (ruling 1.-557(3)), not the CPI",
     1, 'HH_DIR identity'),
])
# ------------------------------------------------------------------ consumption.mod / .m (IG7a-1: the wage-bill level's trend)
edit('blocks/consumption.mod', [
    ("AU_Y_GAP\nAU_YSTAR_L\nAU_G\n",
     "AU_Y_GAP\nAU_YSTAR_L\nAU_G\n"
     "AU_NSTAR_L    // " + SENT + ": the wage-bill level's trend, trend employment + trend productivity, foreign reads\n"
     "AU_EFF_L\nAU_LSUP_L\nAU_NSUP_L\n", 1, 'varexo trend'),
    ("au_wb_l_launch = 0;   % placeholder — set by consumption.m to the dbase launch value of log(AU_HH_DIR) - AU_YSTAR_L",
     "au_wb_l_launch = 0;   % placeholder — set by consumption.m to the dbase launch value of the wage-bill level (" + SENT + ")", 1, 'launch comment'),
    ("  AU_WB_L = log(AU_HH_DIR) - AU_YSTAR_L - au_wb_l_launch;",
     "  // " + SENT + ": real labour income (COE at consumption prices) against trend employment + trend productivity, AU_NSTAR_L + AU_PROD_LAB,\n"
     "  // written through AU_PROD_LAB's own identity (AU_EFF_L + AU_LSUP_L - AU_NSUP_L) -- P53's stated trend, for which AU_YSTAR_L stood in.\n"
     "  AU_WB_L = log(AU_HH_DIR) - " + TREND + " - au_wb_l_launch;", 1, 'WB_L'),
    ("  // log(AU_HH_DIR) - AU_YSTAR_L and AU_HH_DIR is the identity AU_COE/AU_PQ (prices.mod:140) --\n",
     "  // log(AU_HH_DIR) less its trend, and AU_HH_DIR is COE at consumption prices (" + SENT + "; simulation/identities/model.inc) --\n", 1, 'double-count comment'),
])
edit('blocks/consumption.m', [
    ("wb_raw = diff(log(dbase.AU_HH_DIR.data)); wb_net = wb_raw - diff(dbase.AU_YSTAR_L.data);",
     "wb_trend = dbase.AU_NSTAR_L.data + dbase.AU_EFF_L.data + dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data;   % " + SENT + ": NSTAR + PROD_LAB\n"
     "wb_raw = diff(log(dbase.AU_HH_DIR.data)); wb_net = wb_raw - diff(wb_trend);", 1, 'K6'),
    ("wb_lvl_raw = log(dbase.AU_HH_DIR.data) - dbase.AU_YSTAR_L.data;",
     "wb_lvl_raw = log(dbase.AU_HH_DIR.data) - wb_trend;", 1, 'WB_L history'),
    ("AU_WB_L = log(AU_HH_DIR) - AU_YSTAR_L: the\\n');", "AU_WB_L = log(AU_HH_DIR) - (NSTAR + PROD_LAB), COE at consumption prices (ROW IG7a): the\\n');", 1, 'report text 1'),
    ("with no economics: AU_WB_L = log(AU_HH_DIR) - AU_YSTAR_L - au_wb_l_launch, so the level is\\n');",
     "with no economics: AU_WB_L = log(AU_HH_DIR) - (NSTAR + PROD_LAB) - au_wb_l_launch, so the level is\\n');", 1, 'report text 2'),
])
# ------------------------------------------------------------------ fiscal.mod / .m (IG7a-2)
edit('blocks/fiscal.mod', [
    ("AU_Y_GAP\nAU_I10Y_GAP\nAU_TAU_GST_GAP\nAU_TAU_PAYG_GAP\n",
     "AU_Y_GAP\nAU_I10Y_GAP\nAU_TAU_GST_GAP\nAU_TAU_PAYG_GAP\n"
     "AU_WB_L   // " + SENT + ": real household labour income against trend (consumption.mod), foreign read\n", 1, 'varexo WB_L'),
    ("au_rho_d2y au_a_d2y_to au_rho_wth au_alpha_wth_y au_alpha_wth_u au_alpha_wth_payg",
     "au_rho_d2y au_a_d2y_to au_alpha_wth_payg", 1, 'param decl'),
    ("au_rho_wth = 0.766; au_alpha_wth_y = 0.5; au_alpha_wth_u = 0.0; au_alpha_wth_payg = -0.4;",
     "au_alpha_wth_payg = -0.4;   // " + SENT + ": rho_wtH, alpha_wtH_y, alpha_wtH_u RETIRED with the proxy", 1, 'param values'),
    ("  // ⛔ alpha_wtH_u = 0 in the compiled model, so the SLACK leg is a DEAD CHANNEL. WRITTEN OUT\n"
     "  // rather than dropped (trap 11: AU_U_GAP exists), and fiscal.m asserts it is still zero.\n"
     "  [name='AU_WT_H_REAL_GAP']\n"
     "  AU_WT_H_REAL_GAP = au_rho_wth*AU_WT_H_REAL_GAP(-1)\n"
     "                   + au_alpha_wth_y*AU_Y_GAP(-1)\n"
     "                   + au_alpha_wth_u*AU_U_GAP(-1)/100   // ROW 11.23: PERCENT -> FRACTION bridge (production u_gap is FRACTION); inert at 0 today\n"
     "                   + au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)\n"
     "                   + res_AU_WT_H;\n",
     "  // " + SENT + ": the INCOME FLOW replaces production's AR proxy (rho_wtH on the lagged output gap). Real household labour income is\n"
     "  // COE at consumption prices against trend employment + trend productivity (AU_WB_L, consumption.mod, launch-centred), after\n"
     "  // payroll-type tax (the PAYG leg, kept at production's weight). A departure from production, disclosed in the coverage map.\n"
     "  [name='AU_WT_H_REAL_GAP']\n"
     "  AU_WT_H_REAL_GAP = AU_WB_L\n"
     "                   + au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)\n"
     "                   + res_AU_WT_H;\n", 1, 'WT_H equation'),
])
edit('blocks/fiscal.m', [
    ("    'rho_wtH','au_rho_wth'; 'alpha_wtH_y','au_alpha_wth_y'; 'alpha_wtH_u','au_alpha_wth_u'; ...\n",
     "    ... % " + SENT + ": rho_wtH, alpha_wtH_y, alpha_wtH_u RETIRED with the proxy\n", 1, 'port map'),
    ("wsum = pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p');\n",
     "wsum = pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p');\n"
     "% " + SENT + ": the labour-income FLOW, by its own law on the dbase (AU_WB_L from consumption.m, pilot step 3)\n"
     "wflow = dbase.AU_WB_L.data + pval('au_alpha_wth_payg')*[NaN; E2.AU_TAU_PAYG_GAP(1:end-1)];\n"
     "assert(all(isfinite(wflow(f7t0:f7t1))), 'fiscal ROW IG7a: the labour-income flow is not finite over the household window');\n", 1, 'wflow'),
    ("    wth(t)  = pval('au_rho_wth')*wth(t-1) + pval('au_alpha_wth_y')*yg1 ...\n"
     "            + pval('au_alpha_wth_u')*(ug1/100) + pval('au_alpha_wth_payg')*E2.AU_TAU_PAYG_GAP(t-1);   % ROW 11.23: same bridge as fiscal.mod\n",
     "    wth(t)  = wflow(t);   % " + SENT + "\n", 1, 'wth law'),
])
print('apply_IG7A: done')

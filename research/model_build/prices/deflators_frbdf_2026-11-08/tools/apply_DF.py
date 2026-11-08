#!/usr/bin/env python3
"""apply_DF.py -- programme DF (ruling R427, register §1.-1158): the demand and VA deflators in FR-BDF form (wp736 §4.7; the 2026 update §3.6).
Edits auspac/blocks/prices.mod (the export target and law, the energy import identity, the consumption law and CPI core, the business-investment VA
leg, the new parameters and two foreign reads) and inserts the DF estimation section into auspac/blocks/prices.m before the block report. New files
(auspac/blocks/df_ols.m, data/build_nonmarket_wage_share.py, data/au_nonmarket_wage_share_fy.csv) are written separately and must exist.
Usage: python3 apply_DF.py --root <tree>. Every anchor is asserted; nothing is written unless every edit applies. Token 'apply_DF: DONE'."""
import os, sys
ROOT = sys.argv[sys.argv.index('--root') + 1]
T = 'ROW DF (ruling R427, register §1.-1158)'
FILES = {}
def ed(rel, old, new, n=1):
    p = os.path.join(ROOT, rel)
    if p not in FILES: FILES[p] = [open(p).read(), 0]
    c = FILES[p][0].count(old)
    assert c == n, '%s: anchor found %d times (want %d): %r' % (rel, c, n, old[:90])
    FILES[p][0] = FILES[p][0].replace(old, new); FILES[p][1] += 1
for f in ('auspac/blocks/df_ols.m', 'data/build_nonmarket_wage_share.py', 'data/au_nonmarket_wage_share_fy.csv'):
    assert os.path.exists(os.path.join(ROOT, f)), f + ' missing'

M = 'auspac/blocks/prices.mod'
# ---- foreign reads
ed(M, "AU_PITAR_DEV   // ROW N3.1: the inflation target's deviation from au_pi_ss, %/q -- IDENTICALLY ZERO in history and on every baseline\n",
      "AU_PITAR_DEV   // ROW N3.1: the inflation target's deviation from au_pi_ss, %/q -- IDENTICALLY ZERO in history and on every baseline\n"
      "AU_PTREND_L    // " + T + ": the trend price level (simulation/identities owns it), a FOREIGN READ for the export target's mining leg\n"
      "AU_P_QDW_LEVEL // " + T + ": the dwelling VA price level (dwelling owns it), a FOREIGN READ for the consumption target's dwelling leg\n")
# ---- parameters: names and values
ed(M, "au_pc_lvl0\n",
      "au_pc_lvl0\n"
      "au_pc_alpha    // " + T + ": consumption deflator, market VA inflation (ESTIMATED)\n"
      "au_pc_sm       // " + T + ": consumption deflator, import inflation (ESTIMATED)\n"
      "au_pc_wn       // " + T + ": consumption target, non-market VA content (IO bridge n_c)\n"
      "au_pc_wdw      // " + T + ": consumption target, dwellings VA content (IO bridge dw_c)\n"
      "au_pc_wl       // " + T + ": consumption target, imports + net product taxes (IO bridge leak_c)\n"
      "au_px_wqm      // " + T + ": export target, mining VA content (IO bridge mn_x)\n"
      "au_px_wm       // " + T + ": export target, imports + net product taxes (IO bridge leak_x)\n"
      "au_px_sqm      // " + T + ": export deflator, mining VA inflation (ESTIMATED)\n"
      "au_px_sm       // " + T + ": export deflator, import inflation (ESTIMATED)\n")
ed(M, "au_pc_lvl0    = 0;      // ROW N3.3: the level gap's LAUNCH value, a DECLARED NORMALISATION written by prices.m from its own series\n",
      "au_pc_lvl0    = 0;      // ROW N3.3: the level gap's LAUNCH value, a DECLARED NORMALISATION written by prices.m from its own series\n"
      "// " + T + ": placeholders at the Tier 0 values (evidence/df_tier0.txt); prices.m's DF section ESTIMATES / reads each one and sets it.\n"
      "au_pc_alpha   = 0.297;\nau_pc_sm      = 0.021;\nau_pc_wn      = 0.079612;\nau_pc_wdw     = 0.176550;\nau_pc_wl      = 0.229063;\n"
      "au_px_wqm     = 0.406014;\nau_px_wm      = 0.131705;\nau_px_sqm     = 0.456;\nau_px_sm      = 0.289;\n")
# ---- business investment: the VA leg
ed(M, "  // ⚠ RV2.6: au_alpha_pib sits in the PIBAR weight below with no matching 100*diff(log(AU_PQ_NM)) leg (cf. AU_PI_IH): harmless at the compiled 0,\n"
      "  // but a non-zero value would break nominal homogeneity -- add the leg before ever setting it.\n",
      "  // [superseded 2026-11-08, " + T + "] RV2.6: au_alpha_pib sat in the PIBAR weight with no matching VA leg (harmless at the compiled 0).\n"
      "  // ⭐ " + T + ": the VA leg is written (FR-BDF 2026 carries it, 0.151); au_alpha_pib ESTIMATED on the dd history (prices.m DF section).\n")
ed(M, "  AU_PI_IB = au_rho_pib*AU_PI_IB(-1) + au_beta_pib_m*AU_PI_M\n",
      "  AU_PI_IB = au_rho_pib*AU_PI_IB(-1) + au_beta_pib_m*AU_PI_M + au_alpha_pib*100*diff(log(AU_PQ_NM))\n")
# ---- exports
ed(M, "  [name='AU_P_X_STAR_L']\n  AU_P_X_STAR_L = AU_P_QNM_L + (1 - au_px_wva)*(AU_P_OIL_AUD_L - AU_PQ_NM_CYC);\n",
      "  // ⭐ " + T + ": FR-BDF's IAD form -- the export price's target is the IO content of a dollar of exports at each producer's price: mining VA\n"
      "  // (au_px_wqm, at its FULL level AU_P_QM_L + AU_PTREND_L), imports + net product taxes (au_px_wm, the full import level AU_P_M_L + AU_P_STAR_L),\n"
      "  // the rest (market, non-market, dwellings, farm) at the market VA price. Homogeneous by construction.\n"
      "  // [superseded 2026-11-08, " + T + "] AU_P_X_STAR_L = AU_P_QNM_L + (1 - au_px_wva)*(AU_P_OIL_AUD_L - AU_PQ_NM_CYC) (0.68 on A$ oil; short-run R2 0.28).\n"
      "  [name='AU_P_X_STAR_L']\n"
      "  AU_P_X_STAR_L = AU_P_QNM_L + au_px_wqm*(AU_P_QM_L + AU_PTREND_L - AU_P_QNM_L) + au_px_wm*(AU_P_M_L + AU_P_STAR_L - AU_P_QNM_L);\n")
ed(M, "  AU_PI_X = au_rho_px*AU_PI_X(-1)\n"
      "          + au_alpha_px*100*diff(log(AU_PQ_NM))\n"
      "          + (1 - au_rho_px - au_alpha_px)*(au_piss_au + AU_PITAR_DEV)   // ROW PT1 (R398, §1.-1105): reads the target path, not the belief AU_PIBAR; a belief shock has no cost behind it\n"
      "          + au_b_sr_px*(AU_P_OIL_AUD_L - AU_P_OIL_AUD_L(-1))\n",
      "  // ⭐ " + T + ": the short run on mining VA inflation (full: AU_PI_Q_M is detrended) and import inflation; every coefficient ESTIMATED.\n"
      "  // [superseded 2026-11-08, " + T + "] + au_b_sr_px*(AU_P_OIL_AUD_L - AU_P_OIL_AUD_L(-1)), the A$ oil change.\n"
      "  AU_PI_X = au_rho_px*AU_PI_X(-1)\n"
      "          + au_alpha_px*100*diff(log(AU_PQ_NM))\n"
      "          + au_px_sqm*(AU_PI_Q_M + au_piss_au + AU_PITAR_DEV)\n"
      "          + au_px_sm*AU_PI_M\n"
      "          + (1 - au_rho_px - au_alpha_px - au_px_sqm - au_px_sm)*(au_piss_au + AU_PITAR_DEV)   // ROW PT1 (R398, §1.-1105): reads the target path, not the belief AU_PIBAR; a belief shock has no cost behind it\n")
# ---- energy imports: the identity
ed(M, "  AU_PI_M_E = au_pme_rho*AU_PI_M_E(-1)\n"
      "            + au_pme_alpha*(100*diff(log(AU_PQ_NM)))\n"
      "            + (1 - au_pme_rho - au_pme_alpha)*(au_piss_au + AU_PITAR_DEV)   // ROW PT1 (R398, §1.-1105): reads the target path, not the belief AU_PIBAR; a belief shock has no cost behind it\n"
      "            + au_pme_sr*(AU_P_FUEL_AUD_L - AU_P_FUEL_AUD_L(-1))\n"
      "  // ROW PC0-prime (register 1.-564): the EC compares ACTUAL levels\n"
      "            + au_pme_ecm*(AU_P_M_E_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_M_E_L(-1))\n"
      "            + res_AU_PI_M_E;\n",
      "  // ⭐ " + T + ": AN IDENTITY. The energy import price IS the A$ fuel price: on history both are the ABS 6457 SITC-3 mineral fuels import price\n"
      "  // (build_foreign_prices_q.py builds AU_P_FUEL_AUD_L's real US$ leg from it; a fit of one on the other: pass-through 1.02, t 184). AU_P_FUEL_AUD_L\n"
      "  // is a level net of the trend path (AU_PQ_NM_CYC's convention), so the full inflation adds the target path back. res_AU_PI_M_E carries the\n"
      "  // history's conversion gap (US CPI against the domestic cyclical price). [superseded 2026-11-08, " + T + "] the five-leg EC law on the\n"
      "  // reference's placeholder coefficients au_pme_rho 0.1, au_pme_alpha 0.05, au_pme_sr 0.8, au_pme_ecm 0.1 (they stay declared for the history code).\n"
      "  AU_PI_M_E = (AU_P_FUEL_AUD_L - AU_P_FUEL_AUD_L(-1)) + au_piss_au + AU_PITAR_DEV\n"
      "            + res_AU_PI_M_E;\n")
# ---- consumption and the CPI core
ed(M, "  AU_PI_C = au_pc_rho*AU_PI_C(-1)\n"
      "          + (1 - au_pc_rho)*( (1 - au_pc_omega)*( au_pc_w_nm*100*diff(log(AU_PQ_NM))\n"
      "                                                + au_pc_w_nmk*AU_PI_G )\n"
      "                              + au_pc_omega*AU_PI_M )\n"
      "          + au_pc_gst*AU_TAU_GST_GAP\n"
      "  // ROW PC0-prime (register 1.-564): the CPI-level EC compares ACTUAL levels, (1-omega)*P_QNM + omega*(P_M + S) - (P_C + S)\n"
      "          + au_b_ecm_pc*( (1 - au_pc_omega)*AU_P_QNM_L(-1) + au_pc_omega*AU_P_M_L(-1) - AU_P_C_L(-1)\n"
      "                          - (1 - au_pc_omega)*AU_P_STAR_L(-1) - au_pc_lvl0 )\n"
      "  // ⭐ R381 (register §1.-1079): the TRUE HFCE deflator -- energy and food legs, quasi-differenced at au_pc_rho so the level moves au_pc_en x the\n"
      "  // energy level (estimated on the HFCE IPD history ex-2020-21, pc_hfce_tier0.m); the CPI core below subtracts them.\n"
      "          + au_pc_en*(AU_PI_AU_EN - AU_PIBAR) - au_pc_en*au_pc_rho*(AU_PI_AU_EN(-1) - AU_PIBAR(-1))\n"
      "          + au_pc_food*(AU_PI_AU_FOOD - AU_PIBAR) - au_pc_food*au_pc_rho*(AU_PI_AU_FOOD(-1) - AU_PIBAR(-1))\n"
      "          + res_AU_PI_C;\n",
      "  // ⭐ " + T + ": FR-BDF's form (wp736 eq 80; the 2026 update eq 51) -- an anchor share on the target path, market VA and import inflation, the\n"
      "  // energy and food legs (R381) and the GST gap, and the level EC on the IO SECTOR-CONTENT target: a dollar of consumption at the market VA price\n"
      "  // (1 - wn - wdw - wl), the non-market VA price (au_pc_wn), the dwelling VA price (au_pc_wdw; rents are 22 % of consumption) and the import level\n"
      "  // (au_pc_wl), all FULL levels; au_pc_lvl0 zeroes the gap at launch (ROW N3.3). rho, alpha, sm, en, food and the EC ESTIMATED (prices.m DF);\n"
      "  // au_pc_gst stays ported (its estimate is insignificant). [superseded 2026-11-08, " + T + "] the partial-adjustment form au_pc_rho*AU_PI_C(-1)\n"
      "  // + (1-au_pc_rho)*((1-au_pc_omega)*(au_pc_w_nm*piQ + au_pc_w_nmk*AU_PI_G) + au_pc_omega*AU_PI_M), the EC on (1-omega)*P_QNM + omega*P_M, the\n"
      "  // energy and food legs quasi-differenced at au_pc_rho (au_pc_omega, au_pc_w_nm, au_pc_w_nmk stay declared for the history code).\n"
      "  AU_PI_C = au_pc_rho*AU_PI_C(-1)\n"
      "          + au_pc_alpha*100*diff(log(AU_PQ_NM))\n"
      "          + au_pc_sm*AU_PI_M\n"
      "          + (1 - au_pc_rho - au_pc_alpha - au_pc_sm)*(au_piss_au + AU_PITAR_DEV)\n"
      "          + au_pc_gst*AU_TAU_GST_GAP\n"
      "          + au_b_ecm_pc*( (1 - au_pc_wn - au_pc_wdw - au_pc_wl)*AU_P_QNM_L(-1) + au_pc_wn*(AU_P_QG_L(-1) + AU_P_STAR_L(-1))\n"
      "                          + au_pc_wdw*(AU_P_QDW_LEVEL(-1) + AU_PTREND_L(-1)) + au_pc_wl*(AU_P_M_L(-1) + AU_P_STAR_L(-1))\n"
      "                          - AU_P_C_L(-1) - AU_P_STAR_L(-1) - au_pc_lvl0 )\n"
      "          + au_pc_en*(AU_PI_AU_EN - AU_PIBAR)\n"
      "          + au_pc_food*(AU_PI_AU_FOOD - AU_PIBAR)\n"
      "          + res_AU_PI_C;\n")
ed(M, "  AU_PI_AU_CORE = AU_PI_C\n"
      "          - au_pc_en*(AU_PI_AU_EN - AU_PIBAR) + au_pc_en*au_pc_rho*(AU_PI_AU_EN(-1) - AU_PIBAR(-1))\n"
      "          - au_pc_food*(AU_PI_AU_FOOD - AU_PIBAR) + au_pc_food*au_pc_rho*(AU_PI_AU_FOOD(-1) - AU_PIBAR(-1))\n"
      "          + res_AU_PI_AU_CORE;\n",
      "  // " + T + ": the legs are no longer quasi-differenced (the consumption law above). [superseded 2026-11-08] + au_pc_en*au_pc_rho*(...)(-1) terms.\n"
      "  AU_PI_AU_CORE = AU_PI_C\n"
      "          - au_pc_en*(AU_PI_AU_EN - AU_PIBAR)\n"
      "          - au_pc_food*(AU_PI_AU_FOOD - AU_PIBAR)\n"
      "          + res_AU_PI_AU_CORE;\n")

# ---- prices.m: the DF section before the block report, and its report lines
P = 'auspac/blocks/prices.m'
DF = r"""% ======================================================================
% ⭑⭑⭑ PROGRAMME DF (ruling R427, register §1.-1158; research/model_build/prices/deflators_frbdf_2026-11-08/): THE DEMAND AND VA DEFLATORS IN FR-BDF
% FORM (wp736 §4.7; the 2026 update §3.6). Every law above was built on the archived reference's PORTED coefficients and its history then overlaid
% with data; here each law is ESTIMATED on that data history (df_ols: OLS with a constant that stays OUT of the law, the pdw_ols convention; NW(4) t),
% the changed targets take the IO bridge's content weights (FR-BDF's IAD principle), and each residual is re-derived as data minus the law on data
% lags, so the joint's laws hold on history (Check H). It runs HERE, after every port loop and placeholder assert above (PQ1-E, g13p, N3.3), and
% before the report, which prints what it sets. (1a) non-energy imports: short run re-estimated on the ported target. (1b) energy imports: an
% IDENTITY on the A$ fuel price. (2) au_alpha_pg = the non-market VA wage share (ABS 5204). (3a) consumption: FR-BDF form, EC on the IO sector-content
% target. (3b) business investment: the IO target and the VA leg. (3c) dwelling investment: short run re-estimated, the EC CALIBRATED (unidentified),
% imports IMPOSED 0. (4) exports: EC on the IO content target, short run on mining VA and import inflation. (5) farm: not built (no driver).
df_g = @(n) dbase.(n).data;
df_io = @(nm) str2double(regexp(fileread(fullfile('..', '..', 'data', 'io_bridge_coefficients.csv')), ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
df_L = @(x) [NaN; x(1:end-1)];
df_z = @(x) fillmissing(x, 'constant', 0);   % a residual is zero where the law is not evaluable (the overlays' rule)
df_piss = pval('au_piss_au'); df_tdev = df_g('AU_PITAR_DEV'); df_T = df_piss + df_tdev;   % the target path (PITAR_DEV is zero on history)
df_dq = [NaN; 100*diff(log(df_g('AU_PQ_NM')))]; df_psl = df_g('AU_P_STAR_L'); df_qnm = df_g('AU_P_QNM_L');
df_pml = df_g('AU_P_M_L'); df_pim = df_g('AU_PI_M'); df_bq = df_g('AU_PIBAR'); df_one = ones(size(df_T));
df_ptr2 = nan(size(df_T)); df_ptr2(1) = 0;
for t = 2:numel(df_ptr2), df_ptr2(t) = df_ptr2(t-1) + df_piss + df_tdev(t); end
assert(max(abs(df_ptr2 - df_ptr)) < 1e-12, 'prices ROW DF: AU_PTREND_L written early does not match its construction');   % build_sector_layer.m:69's
df_i94 = find(dbase.dates == dates('1994Q1'), 1); assert(~isempty(df_i94), 'prices ROW DF: 1994Q1 is not in dbase');
df_t = (max(df_i94, 3):numel(df_T))';
df_rep = {sprintf('=== %s: the deflator laws re-estimated on the dd history (df_ols, NW(4) t; constants out of the laws) ===', 'ROW DF (ruling R427, register §1.-1158)')};
df_est = @(nm, st, j, how) sprintf('  %-24s = %+.16g   <- ESTIMATED (ROW DF, R427: %s; NW t %.2f; n %d, %s..%s)', nm, st.b(j), how, st.t(j), st.n, char(dbase.dates(st.first)), char(dbase.dates(st.last)));
df_set = @(nm, v) set_param_value(nm, v);
% ---- (1a) non-energy imports, on the ported target (no weight cointegrates, Tier 0; FR-BDF's pass-through 0.21 is not the Australian number)
df_y = df_g('AU_PI_M_NE'); df_pcm = df_g('AU_PCM_AUD_L'); df_gap = df_L(df_g('AU_P_M_NE_STAR_L') - df_psl - df_g('AU_P_M_NE_L'));
st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, [NaN; diff(df_pcm)], df_gap, df_one], {'rho', 'alpha', 'sr', 'ecm', 'const'}, df_t);
assert(st.b(4) > 0, 'prices ROW DF (1a): the non-energy import EC is wrong-signed (%+.4f)', st.b(4));
df_set('au_pmne_rho', st.b(1)); df_set('au_pmne_alpha', st.b(2)); df_set('au_pmne_sr', st.b(3)); df_set('au_pmne_ecm', st.b(4));
df_fit = pval('au_pmne_rho')*df_L(df_y) + pval('au_pmne_alpha')*df_dq + (1 - pval('au_pmne_rho') - pval('au_pmne_alpha'))*df_T + pval('au_pmne_sr')*[NaN; diff(df_pcm)] + pval('au_pmne_ecm')*df_gap;
dbase.res_AU_PI_M_NE = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_M_NE');
df_rep = [df_rep, {df_est('au_pmne_rho', st, 1, 'non-energy imports, own lag'), df_est('au_pmne_alpha', st, 2, 'market VA inflation'), ...
    df_est('au_pmne_sr', st, 3, 'the A$ foreign price change'), df_est('au_pmne_ecm', st, 4, 'EC on the ported target'), ...
    sprintf('    (1a) constant %+.4f (t %.2f), out of the law; residual sd %.3f %%/q', st.b(5), st.t(5), st.sd)}];
% ---- (1b) energy imports: the identity on the A$ fuel price
df_y = df_g('AU_PI_M_E'); df_fuel = df_g('AU_P_FUEL_AUD_L');
st = df_ols(df_y - df_T, [[NaN; diff(df_fuel)], df_one], {'slope', 'const'}, df_t);
dbase.res_AU_PI_M_E = dseries(df_z(df_y - ([NaN; diff(df_fuel)] + df_T)), dbase.dates(1), 'res_AU_PI_M_E');
df_rep = [df_rep, {sprintf('    (1b) AU_PI_M_E = the A$ fuel price change + the target path, an IDENTITY: on history the slope is %.4f (t %.1f), residual sd %.3f %%/q', st.b(1), st.t(1), st.sd)}];
% ---- (2) the non-market VA deflator's wage elasticity = the non-market VA wage share (ABS 5204, O+P+Q, COE / current-price GVA)
df_ws = readtable(fullfile('..', '..', 'data', 'au_nonmarket_wage_share_fy.csv'));
df_wsk = df_ws.fy >= 1994 & df_ws.fy <= str2double(extractBefore(char(dbase.dates(end)), 'Q'));
assert(nnz(df_wsk) >= 25, 'prices ROW DF (2): only %d financial years of the non-market wage share', nnz(df_wsk));
df_set('au_alpha_pg', mean(df_ws.share(df_wsk)));
df_y = df_g('AU_PI_G'); df_pwn = df_g('AU_PI_W_NMK');
df_fit = pval('au_rho_pg')*df_L(df_y) + pval('au_alpha_pg')*(df_pwn - pval('au_prod_pub')) + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*df_dq;
dbase.res_AU_PI_G = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_G');
df_rep = [df_rep, {sprintf('  %-24s = %+.16g   <- CALIBRATED (ROW DF, R427: the non-market VA wage share, ABS 5204 O+P+Q, mean FY%d..FY%d, sd %.4f; FR-BDF''s 0.54 is France''s share of government SPENDING)', ...
    'au_alpha_pg', pval('au_alpha_pg'), min(df_ws.fy(df_wsk)), max(df_ws.fy(df_wsk)), std(df_ws.share(df_wsk)))}];
% ---- (3a) consumption: FR-BDF form, EC on the IO sector-content target
df_set('au_pc_wn', df_io('n_c')); df_set('au_pc_wdw', df_io('dw_c')); df_set('au_pc_wl', df_io('leak_c'));
df_wq = 1 - pval('au_pc_wn') - pval('au_pc_wdw') - pval('au_pc_wl');
df_cg0 = df_wq*df_qnm + pval('au_pc_wn')*(df_g('AU_P_QG_L') + df_psl) + pval('au_pc_wdw')*(df_g('AU_P_QDW_LEVEL') + df_ptr) ...
       + pval('au_pc_wl')*(df_pml + df_psl) - df_g('AU_P_C_L') - df_psl;
df_kc = find(isfinite(df_cg0), 1, 'last'); df_set('au_pc_lvl0', df_cg0(df_kc));   % ROW N3.3's doctrine: the gap is zero at launch
df_gap = df_L(df_cg0 - pval('au_pc_lvl0'));
df_en = df_g('AU_PI_AU_EN') - df_bq; df_fd = df_g('AU_PI_AU_FOOD') - df_bq; df_gst = df_g('AU_TAU_GST_GAP');
df_y = df_g('AU_PI_C');
st = df_ols(df_y - df_T - pval('au_pc_gst')*df_gst, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_en, df_fd, df_gap, df_one], ...
    {'rho', 'alpha', 'sm', 'en', 'food', 'ecm', 'const'}, df_t);
assert(st.b(6) > 0, 'prices ROW DF (3a): the consumption EC is wrong-signed (%+.4f)', st.b(6));
df_set('au_pc_rho', st.b(1)); df_set('au_pc_alpha', st.b(2)); df_set('au_pc_sm', st.b(3)); df_set('au_pc_en', st.b(4)); df_set('au_pc_food', st.b(5)); df_set('au_b_ecm_pc', st.b(6));
df_legs = pval('au_pc_en')*df_en + pval('au_pc_food')*df_fd;
df_fit = pval('au_pc_rho')*df_L(df_y) + pval('au_pc_alpha')*df_dq + pval('au_pc_sm')*df_pim + (1 - pval('au_pc_rho') - pval('au_pc_alpha') - pval('au_pc_sm'))*df_T ...
       + pval('au_pc_gst')*df_gst + pval('au_b_ecm_pc')*df_gap + df_legs;
dbase.res_AU_PI_C = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_C');
dbase.res_AU_PI_AU_CORE = dseries(df_z(df_g('AU_PI_AU_CORE') - (df_y - df_legs)), dbase.dates(1), 'res_AU_PI_AU_CORE');   % the core identity, legs no longer quasi-differenced
df_rep = [df_rep, {df_est('au_pc_rho', st, 1, 'consumption deflator, own lag'), df_est('au_pc_alpha', st, 2, 'market VA inflation'), df_est('au_pc_sm', st, 3, 'import inflation'), ...
    df_est('au_pc_en', st, 4, 'CPI energy leg'), df_est('au_pc_food', st, 5, 'CPI food leg'), df_est('au_b_ecm_pc', st, 6, 'EC on the IO sector-content target'), ...
    sprintf('  %-24s = %+.16g   <- DERIVED (ROW DF: IO bridge n_c)', 'au_pc_wn', pval('au_pc_wn')), sprintf('  %-24s = %+.16g   <- DERIVED (ROW DF: IO bridge dw_c)', 'au_pc_wdw', pval('au_pc_wdw')), ...
    sprintf('  %-24s = %+.16g   <- DERIVED (ROW DF: IO bridge leak_c)', 'au_pc_wl', pval('au_pc_wl')), ...
    sprintf('    (3a) constant %+.4f (t %.2f), out of the law; residual sd %.3f %%/q; au_pc_lvl0 %+.6f (the new target''s launch gap)', st.b(7), st.t(7), st.sd, pval('au_pc_lvl0'))}];
% ---- (3b) business investment: the IO target, the VA leg
% the target weight stays the PORTED 0.678 (the IO bridge's 1 - leak_ib is 0.705): financial.m's user-cost block reads the ported omega_pib for its
% ECM-zero-at-launch offset (ROW 2.4b), so a re-weight would re-base that block too (DFL3 aborted there); Tier 0's EC was the same under both weights.
df_gap = df_L(df_g('AU_P_IB_STAR_L') - pval('au_pib_wq')*df_psl - df_g('AU_P_IB_L')); df_y = df_g('AU_PI_IB');
st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_gap, df_one], {'rho', 'alpha', 'beta_m', 'ecm', 'const'}, df_t);
assert(st.b(4) > 0, 'prices ROW DF (3b): the business-investment EC is wrong-signed (%+.4f)', st.b(4));
df_set('au_rho_pib', st.b(1)); df_set('au_alpha_pib', st.b(2)); df_set('au_beta_pib_m', st.b(3)); df_set('au_b_ecm_pib', st.b(4));
df_fit = pval('au_rho_pib')*df_L(df_y) + pval('au_alpha_pib')*df_dq + pval('au_beta_pib_m')*df_pim ...
       + (1 - pval('au_rho_pib') - pval('au_alpha_pib') - pval('au_beta_pib_m'))*df_T + pval('au_b_ecm_pib')*df_gap;
dbase.res_AU_PI_IB = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_IB');
df_rep = [df_rep, {df_est('au_rho_pib', st, 1, 'business investment deflator, own lag'), df_est('au_alpha_pib', st, 2, 'market VA inflation'), ...
    df_est('au_beta_pib_m', st, 3, 'import inflation'), df_est('au_b_ecm_pib', st, 4, 'EC on the ported target'), ...
    sprintf('    (3b) au_pib_wq stays the PORTED %.4f (the IO bridge gives %.4f; financial.m ROW 2.4b reads the ported weight)', pval('au_pib_wq'), 1 - df_io('leak_ib')), ...
    sprintf('    (3b) constant %+.4f (t %.2f), out of the law (the relative-price drift); residual sd %.3f %%/q', st.b(5), st.t(5), st.sd)}];
% ---- (3c) dwelling investment: the EC CALIBRATED (unidentified on the history: Tier 0 +0.003, t 0.55), imports IMPOSED 0
df_gap = df_L(df_g('AU_P_IH_STAR_L') - pval('au_pih_wq')*df_psl - df_g('AU_P_IH_L')); df_y = df_g('AU_PI_IH');
stu = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_gap, df_one], {'rho', 'alpha', 'beta_m', 'ecm', 'const'}, df_t);
st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_gap, df_one], {'rho', 'alpha', 'ecm_free', 'const'}, df_t);   % the EC FREE here: imposing the calibrated 0.07 on a trending gap loads the trend onto rho and alpha (DFL2: their sum 1.31)
df_set('au_rho_pih', st.b(1)); df_set('au_alpha_pih', st.b(2)); df_set('au_beta_pih_m', 0);
df_fit = pval('au_rho_pih')*df_L(df_y) + pval('au_alpha_pih')*df_dq + (1 - pval('au_rho_pih') - pval('au_alpha_pih'))*df_T + pval('au_b_ecm_pih')*df_gap;
dbase.res_AU_PI_IH = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_IH');
df_rep = [df_rep, {df_est('au_rho_pih', st, 1, 'dwelling investment deflator, own lag; imports 0, the EC free in the fit'), df_est('au_alpha_pih', st, 2, 'market VA inflation; imports 0, the EC free in the fit'), ...
    sprintf('  %-24s = %+.16g   <- IMPOSED (ROW DF: the unrestricted estimate %+.4f, t %.2f, is wrong-signed and insignificant)', 'au_beta_pih_m', 0, stu.b(3), stu.t(3)), ...
    sprintf('  %-24s = %+.16g   <- CALIBRATED (ROW DF: unidentified on the history, the unrestricted EC %+.4f, t %.2f; FR-BDF 2019 0.09)', 'au_b_ecm_pih', pval('au_b_ecm_pih'), stu.b(4), stu.t(4))}];
% ---- (4) exports: EC on the IO content target, short run on mining VA and import inflation
df_set('au_px_wqm', df_io('mn_x')); df_set('au_px_wm', df_io('leak_x'));
df_xs = df_qnm + pval('au_px_wqm')*(df_g('AU_P_QM_L') + df_ptr - df_qnm) + pval('au_px_wm')*(df_pml + df_psl - df_qnm);
dbase.AU_P_X_STAR_L = dseries(df_xs, dbase.dates(1), 'AU_P_X_STAR_L');
df_gap = df_L(df_xs - df_psl - df_g('AU_P_X_L')); df_y = df_g('AU_PI_X'); df_pqm = df_g('AU_PI_Q_M');
st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pqm, df_pim - df_T, df_gap, df_one], {'rho', 'alpha', 'sqm', 'sm', 'ecm', 'const'}, df_t);
assert(st.b(5) > 0, 'prices ROW DF (4): the export EC is wrong-signed (%+.4f)', st.b(5));
df_set('au_rho_px', st.b(1)); df_set('au_alpha_px', st.b(2)); df_set('au_px_sqm', st.b(3)); df_set('au_px_sm', st.b(4)); df_set('au_b_ecm_px', st.b(5));
df_fit = pval('au_rho_px')*df_L(df_y) + pval('au_alpha_px')*df_dq + pval('au_px_sqm')*(df_pqm + df_T) + pval('au_px_sm')*df_pim ...
       + (1 - pval('au_rho_px') - pval('au_alpha_px') - pval('au_px_sqm') - pval('au_px_sm'))*df_T + pval('au_b_ecm_px')*df_gap;
dbase.res_AU_PI_X = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_X');
df_rep = [df_rep, {df_est('au_rho_px', st, 1, 'export deflator, own lag'), df_est('au_alpha_px', st, 2, 'market VA inflation'), df_est('au_px_sqm', st, 3, 'mining VA inflation'), ...
    df_est('au_px_sm', st, 4, 'import inflation'), df_est('au_b_ecm_px', st, 5, 'EC on the IO content target'), ...
    sprintf('  %-24s = %+.16g   <- DERIVED (ROW DF: IO bridge mn_x)', 'au_px_wqm', pval('au_px_wqm')), sprintf('  %-24s = %+.16g   <- DERIVED (ROW DF: IO bridge leak_x)', 'au_px_wm', pval('au_px_wm')), ...
    sprintf('    (4) constant %+.4f (t %.2f), out of the law; residual sd %.3f %%/q (the oil form''s %.3f)', st.b(6), st.t(6), st.sd, std(h2a_res_x(finx)))}];
% ⭐ CONTROL DF-C1 -- every re-specified law's anchor share is a weight in [0, 1): the laws stay homogeneous with a positive anchor.
df_aw = [1 - pval('au_pmne_rho') - pval('au_pmne_alpha'), 1 - pval('au_pc_rho') - pval('au_pc_alpha') - pval('au_pc_sm'), ...
         1 - pval('au_rho_pib') - pval('au_alpha_pib') - pval('au_beta_pib_m'), 1 - pval('au_rho_pih') - pval('au_alpha_pih'), ...
         1 - pval('au_rho_px') - pval('au_alpha_px') - pval('au_px_sqm') - pval('au_px_sm')];
fprintf('prices ROW DF: anchor shares (1a, 3a, 3b, 3c, 4) %s\n', mat2str(df_aw, 4));
assert(all(df_aw > -0.05 & df_aw < 1), 'prices ROW DF (C1): an anchor share is outside [0, 1): %s', mat2str(df_aw, 4));
df_rep = [df_rep, {sprintf('    anchor shares (1a, 3a, 3b, 3c, 4): %s', mat2str(df_aw, 4))}];
fprintf('%s\n', df_rep{:});

"""
ed(P, "fid = fopen('prices_block_report.txt', 'w');\n", DF + "fid = fopen('prices_block_report.txt', 'w');\n")
ed(P, "Tq = port_pib.au_piss_au*ones(size(Bq));",
      "% ⭐ " + T + ": AU_PTREND_L is a FOREIGN READ of the export target (prices.mod), so this block's model carries its lag and pac.estimate's\n"
      "% auxiliary-series step (below) needs it in dbase: built HERE exactly as data/build_sector_layer.m builds it (that script runs later and rewrites it\n"
      "% with the same values; the DF section asserts the match).\n"
      "df_ptr = nan(dbase.nobs, 1); df_ptr(1) = 0; df_tdev0 = dbase.AU_PITAR_DEV.data;\n"
      "for t = 2:dbase.nobs, df_ptr(t) = df_ptr(t-1) + pprod('pi_ss_au') + df_tdev0(t); end\n"
      "dbase.AU_PTREND_L = dseries(df_ptr, dbase.dates(1), 'AU_PTREND_L');\n"
      "Tq = port_pib.au_piss_au*ones(size(Bq));")
ed(P, "fprintf(fid, 'run stamp: %s\\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));\n",
      "fprintf(fid, 'run stamp: %s\\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));\n"
      "fprintf(fid, '%s\\n', df_rep{:});   % " + T + "\n")

for p, (txt, n) in FILES.items():
    open(p, 'w').write(txt); print('apply_DF: %-34s %d edits' % (os.path.relpath(p, ROOT), n))
print('apply_DF: DONE')

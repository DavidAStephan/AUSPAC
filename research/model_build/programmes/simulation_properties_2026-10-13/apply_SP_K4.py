#!/usr/bin/env python3
"""apply_SP_K4.py -- ROW SP.K4 (R242-R244, PREREG_SP_K4.md; register §1.-857/-858): the non-mining business-investment host takes FR-BDF 2026's
accelerator, au_binv_df*(dlog(C + I_H + G + I_G + X) - au_g_ib/100) -- final demand excluding business investment, contemporaneous, against
the model's balanced-growth rate -- in place of FR-BDF 2019's au_binv_ygap*diff(AU_YHAT_NM_DEM(-1)); au_binv_df = 0.7762 is the full-sample
estimate with the history's own demand trend (SP.K4 Tier 0, R244), CALIBRATED in the model; the capital-gap pull au_binv_kacc -> 0 (R242).
EC 0.096, L1 0.33 (R240), L2 0.11 unchanged. Usage: apply_SP_K4.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_K4: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
B, M = 'blocks/business_inv.mod', 'blocks/business_inv.m'
assert 'ROW SP.K4' not in (root / B).read_text(encoding='utf-8'), 'apply_SP_K4: sentinel present'
# ---- the block .mod
rep(B, '@#define pac_params = ["au_beta_discount_binv", "au_ecm_pac_binv", "au_ib_nm_pac_L1", "au_binv_ygap"]',
       '// ⭐ ROW SP.K4 (R242-R244, register §1.-857/-858): the native NLS frees au_binv_df (FR-BDF 2026\'s accelerator) in place of au_binv_ygap.\n'
       '@#define pac_params = ["au_beta_discount_binv", "au_ecm_pac_binv", "au_ib_nm_pac_L1", "au_binv_df"]')
rep(B, "repoint reached every reader rather than most of them.\nAU_YHAT_NM_DEM\nres_b_ibhat",
       "repoint reached every reader rather than most of them.\n// ROW SP.K4: AU_YHAT_NM_DEM's last reader (the host leg) is gone; the five final-demand components replace it.\nAU_HH_COR\nAU_IH\nAU_G\nAU_IG\nAU_X\nres_b_ibhat")
rep(B, "  + au_binv_ygap*diff(AU_YHAT_NM_DEM(-1))\n",
       "  // ⭐⭐ ROW SP.K4 (R242-R244, register §1.-857/-858): FR-BDF 2026's accelerator (WP 1044 eq. 46, beta3) -- the growth of final demand\n"
       "  // EXCLUDING business investment (C + I_H + G + I_G + X, summed chain volumes; FR-BDF moved to it from value added for endogeneity),\n"
       "  // contemporaneous, against the model's balanced-growth rate au_g_ib, so the leg is ZERO on the balanced-growth path. Replaces FR-BDF\n"
       "  // 2019's au_binv_ygap*diff(AU_YHAT_NM_DEM(-1)), which Australian data reject (SP.K0: -0.09, t vs 1.18 -2.45). au_binv_df 0.7762 is the\n"
       "  // full-sample estimate with the history's own demand trend (0.77 %/q; t 2.20) -- significant only with 2020-21 in (disclosed).\n"
       "  // (Dynare's PAC host takes parameter x variable terms only, so the leg reads the identity AU_DF_G below.)\n"
       "  + au_binv_df*AU_DF_G\n")
rep(B, "// ---- M6 STAGE 7 STEP L1 (au_pac.mod:2593) ----\nAU_IB_STAR_L\n;", "// ---- M6 STAGE 7 STEP L1 (au_pac.mod:2593) ----\nAU_IB_STAR_L\n// ---- ROW SP.K4: final-demand growth ex-BI less the BGP rate (the accelerator's object)\nAU_DF_G\n;")
rep(B, "  [name='AU_BINV_PAC']\n",
       "  // ⭐ ROW SP.K4 (R242-R244): the growth of final demand EXCLUDING business investment against the balanced-growth rate (FR-BDF 2026's\n"
       "  // beta3 object). An identity: zero on the balanced-growth path; its history is built in business_inv.m from the same five components.\n"
       "  [name='AU_DF_G']\n"
       "  AU_DF_G = diff(log(AU_HH_COR + AU_IH + AU_G + AU_IG + AU_X)) - au_g_ib/100;\n\n"
       "  [name='AU_BINV_PAC']\n")
rep(M, "dbase = equation.evaluate(dbase, {'AU_IB_NM_TARGET'});",
       "% ⭐ ROW SP.K4 (R242-R244): the accelerator's object, the identity AU_DF_G (final demand ex-BI growth less au_g_ib/100), on history.\n"
       "dfs = dbase.AU_HH_COR.data + dbase.AU_IH.data + dbase.AU_G.data + dbase.AU_IG.data + dbase.AU_X.data;\n"
       "dbase.AU_DF_G = dseries([NaN; diff(log(dfs))] - pval('au_g_ib')/100, dbase.dates(1), 'AU_DF_G');\n"
       "dbase = equation.evaluate(dbase, {'AU_IB_NM_TARGET'});")
rep(M, "     'AU_IB_STAR_L'}, false);", "     'AU_IB_STAR_L', 'AU_DF_G'}, false);   % ROW SP.K4: the accelerator's identity")
rep(M, "fprintf('cherrypick: AU_IB_NM_HAT arrived with its law\\n');",
       "fprintf('cherrypick: AU_IB_NM_HAT arrived with its law\\n');\n"
       "assert(contains(cp_txt, 'AU_DF_G =') && contains(cp_end, 'AU_DF_G'), 'cherrypick: ROW SP.K4 AU_DF_G has no law in the aggregated block -- the accelerator would be DEAD.');")
rep(B, "au_binv_kacc    = 0.05;     // lambda_kacc", "au_binv_kacc    = 0;        // ROW SP.K4 (R242): the capital-gap pull OFF (AU data -0.035, t -2.35, wrong-signed)")
# ---- the block driver
rep(M, "              & isfinite(dbase.AU_YHAT_NM_DEM.data));   % §1.-77; AU_YHAT_NM M5 STEP E, AU_YHAT_NM_DEM M6 S1",
       "              & isfinite(dbase.AU_HH_COR.data) & isfinite(dbase.AU_IH.data) & isfinite(dbase.AU_G.data) ...\n"
       "              & isfinite(dbase.AU_IG.data) & isfinite(dbase.AU_X.data));   % §1.-77; AU_YHAT_NM M5 STEP E; ROW SP.K4: final demand ex-BI")
rep(M, "set_param_value('au_binv_kacc',    pprod('lambda_kacc'));",
       "set_param_value('au_binv_kacc',    0);   % ⭐ ROW SP.K4 (R242): CALIBRATED 0 -- the ported lambda_kacc 0.05 is rejected (AU -0.035, t -2.35)")
rep(M, "nat_yg_b = pval('au_binv_ygap');", "nat_df_b = pval('au_binv_df');")
rep(M, "set_param_value('au_binv_ygap',    pprod('b3_ib') / pprod('w_qn_nm'));",
       "set_param_value('au_binv_df',      0.7762);   % ⭐ ROW SP.K4 (R244): CALIBRATED at the SP.K4 Tier 0 full-sample estimate (evidence/sp_k/sp_k4_t0b.txt)")
rep(M, "'au_binv_ygap', nat_yg_b});", "'au_binv_df', nat_df_b});")
rep(M, "       && abs(pval('au_binv_ygap') - pprod('b3_ib')/pprod('w_qn_nm')) < 1e-12 && abs(pval('au_ib_nm_pac_L2') - pprod('b2_ib')) < 1e-12 ...\n"
       "       && abs(pval('au_binv_kacc') - pprod('lambda_kacc')) < 1e-12;",
       "       && abs(pval('au_binv_df') - 0.7762) < 1e-12 && abs(pval('au_ib_nm_pac_L2') - pprod('b2_ib')) < 1e-12 ...\n"
       "       && pval('au_binv_kacc') == 0;   % ROW SP.K4")
rep(M, "fprintf(fid, '  %-24s = %+.10f   <- b3_ib / w_qn_nm on diff(AU_Y_GAP(-1))\\n', 'au_binv_ygap', pval('au_binv_ygap'));\n"
       "fprintf(fid, '  %-24s = %+.10f   <- lambda_kacc on AU_Q_GAP(-1)\\n', 'au_binv_kacc', pval('au_binv_kacc'));\n", "")
rep(M, "fprintf(fid, 'imposed (disclosed):\\n');",
       "fprintf(fid, '\\nCALIBRATED (ROW SP.K4, R242-R244 -- FR-BDF 2026''s accelerator; the capital-gap pull off; disclosed):\\n');\n"
       "fprintf(fid, '  %-24s = %+.10f   (on dlog(C+I_H+G+I_G+X) - au_g_ib/100; the SP.K4 Tier 0 full-sample estimate, history trend 0.77 %%/q, t 2.20;\\n', 'au_binv_df', pval('au_binv_df'));\n"
       "fprintf(fid, '                              significant only with 2020-21 in; ex-2020/21 every form is insignificant)\\n');\n"
       "fprintf(fid, '  %-24s = %+.10f   (R242: the ported lambda_kacc 0.05 rejected, AU estimate -0.035 t -2.35 wrong-signed)\\n', 'au_binv_kacc', pval('au_binv_kacc'));\n"
       "fprintf(fid, 'imposed (disclosed):\\n');")
rep(M, "fprintf(fid, '  au_binv_ygap    native %+.10f   ported %+.10f\\n', nat_yg_b, pval('au_binv_ygap'));",
       "fprintf(fid, '  au_binv_df      native %+.10f   calibrated %+.10f\\n', nat_df_b, pval('au_binv_df'));")
rep(M, "anchor_test(fid, 'au_binv_ygap', nat_yg_b, nat_T_b(strcmp(nat_N_b, 'au_binv_ygap')), pval('au_binv_ygap'),",
       "anchor_test(fid, 'au_binv_df', nat_df_b, nat_T_b(strcmp(nat_N_b, 'au_binv_df')), pval('au_binv_df'),")
rep(M, "fprintf(fid, '  %-24s = %+.10f   (PORTED at P62 = b3_ib/w_qn_nm; was ESTIMATED [superseded])\\n', 'au_binv_ygap', pval('au_binv_ygap'));",
       "fprintf(fid, '  ROW SP.K4 (R242-R244) REPLACED THIS LEG: FR-BDF 2026''s final-demand form, au_binv_df = %+.10f (CALIBRATED, above)\\n', pval('au_binv_df'));")
# ---- the battery's monetary report reads the leg's coefficient
R = 'parity/monetary_irf.m'
rep(R, "frep('the output gap at au_binv_ygap = %+.4f (§1.-78 — ⚠ the O-target was built on OBSERVED\\n', ...\n     pval('au_binv_ygap'));",
       "frep('the growth of final demand excluding business investment at au_binv_df = %+.4f (ROW SP.K4, FR-BDF 2026''s form; until\\n', ...\n     pval('au_binv_df'));\n"
       "frep('SP.K4 the CHANGE in the output gap, §1.-78 -- ⚠ the O-target was built on OBSERVED\\n');")
F = 'probes/fragility_probe.m'
rep(F, "'au_c_tw_u','au_binv_ygap','sigma_nm_w',", "'au_c_tw_u','au_binv_df','sigma_nm_w',")
if DRY: print('apply_SP_K4: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_K4: edited', root / rel)

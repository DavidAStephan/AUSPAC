#!/usr/bin/env python3
"""apply_RVN.py -- consumption options, batch 1 (principal 2026-10-30: "try those 4 in order in the lean style"; rulings R380/R381).
R380: the consumption host's output-gap leg b3_c = 0.165, the IV point estimate on AU data ex-2020-21 (tools/cons_htm_tier0.m; t 1.28;
      the ported 0.0265 is inside its interval too). The current-income (hand-to-mouth) leg the option asked for is NOT identified (0.07, t 0.64).
R381: the consumption deflator AU_PI_C becomes a TRUE HFCE deflator. Its history is the ABS HFCE IPD (SP.H2c), which contains fuel and food;
      its law now carries energy and food legs, quasi-differenced at the law's own rho so the LEVEL moves a*x:
        + au_pc_en*(PI_EN - PIBAR) - au_pc_en*au_pc_rho*(PI_EN(-1) - PIBAR(-1)) + the same for food,
      ESTIMATED on that history ex-2020-21 (tools/pc_hfce_tier0.m): au_pc_en 0.0426 (t 6.36), au_pc_food 0.0801 (t 3.27). The CPI's core
      component subtracts the same legs (CPI = food + energy + rent + core, so they are not counted twice). Household incomes stay deflated
      by the consumption deflator (ruling §1.-557(3)), which now carries energy and food.
Edits blocks/consumption.m, blocks/prices.mod, blocks/prices.m. Usage: apply_RVN.py --root <...>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'blocks' / 'prices.m').is_file(), 'apply_RVN: --root <...>/auspac is required'
DRY = '--dry' in sys.argv
def edit(rel, pairs):
    p = root / rel; s = p.read_text(encoding='utf-8'); assert 'R381' not in s and 'R380' not in s, f'apply_RVN: {rel} already applied'
    for o, n in pairs:
        assert s.count(o) == 1, f'apply_RVN: anchor x{s.count(o)} in {rel}: {o[:70]!r}'; s = s.replace(o, n)
    if DRY: print('would write', rel)
    else: p.write_text(s, encoding='utf-8'); print('apply_RVN: wrote', rel)
edit('blocks/consumption.m', [(
 "port.b3_c                   = pprod('b3_c');\n",
 "port.b3_c                   = pprod('b3_c');\n"
 "% ⭐ R380 (register §1.-1079, the principal 2026-10-30): b3_c = 0.165, the IV point estimate of the output-gap leg on AU data ex-2020-21\n"
 "% (review_fixes_workflow_2026-10-27/tools/cons_htm_tier0.m, t 1.28; OLS 0.216 t 1.91); the ported value above is inside its interval too. Disclosed.\n"
 "b3c_port = port.b3_c; port.b3_c = 0.165;\n"
 "fprintf('consumption R380: b3_c %.4f -> %.4f (IV estimate ex-2020-21)\\n', b3c_port, port.b3_c);\n")])
LEGS = ("          + au_pc_en*(AU_PI_AU_EN - AU_PIBAR) - au_pc_en*au_pc_rho*(AU_PI_AU_EN(-1) - AU_PIBAR(-1))\n"
        "          + au_pc_food*(AU_PI_AU_FOOD - AU_PIBAR) - au_pc_food*au_pc_rho*(AU_PI_AU_FOOD(-1) - AU_PIBAR(-1))\n")
edit('blocks/prices.mod', [
 ("                          - (1 - au_pc_omega)*AU_P_STAR_L(-1) - au_pc_lvl0 )\n          + res_AU_PI_C;\n",
  "                          - (1 - au_pc_omega)*AU_P_STAR_L(-1) - au_pc_lvl0 )\n"
  "  // ⭐ R381 (register §1.-1079): the TRUE HFCE deflator -- energy and food legs, quasi-differenced at au_pc_rho so the level moves au_pc_en x the\n"
  "  // energy level (estimated on the HFCE IPD history ex-2020-21, pc_hfce_tier0.m); the CPI core below subtracts them.\n" + LEGS +
  "          + res_AU_PI_C;\n"),
 ("  AU_PI_AU_CORE = AU_PI_C + res_AU_PI_AU_CORE;\n",
  "  // R381: the CPI core is the consumption deflator LESS its energy and food legs (the CPI carries its own energy and food components)\n"
  "  AU_PI_AU_CORE = AU_PI_C\n" + LEGS.replace('          + au_pc_en', '          - au_pc_en').replace(' - au_pc_en*au_pc_rho', ' + au_pc_en*au_pc_rho').replace('          + au_pc_food', '          - au_pc_food').replace(' - au_pc_food*au_pc_rho', ' + au_pc_food*au_pc_rho') +
  "          + res_AU_PI_AU_CORE;\n"),
 ("au_pc_gst\nau_b_ecm_pc\n", "au_pc_gst\nau_pc_en\nau_pc_food\nau_b_ecm_pc\n"),
 ("au_pc_gst     = 0.05;\n", "au_pc_gst     = 0.05;\nau_pc_en      = 0.0426;   // R381: ESTIMATED, HFCE IPD history ex-2020-21, t 6.36 (pc_hfce_tier0.m)\n"
  "au_pc_food    = 0.0801;   // R381: ESTIMATED, HFCE IPD history ex-2020-21, t 3.27 (pc_hfce_tier0.m)\n")])
LEGT = " + pcleg(t)"
edit('blocks/prices.m', [
 ("pic = nan(size(Bq));\nfinag = ",
  "% ⭐ R381 (register §1.-1079): the HFCE deflator's energy and food legs, quasi-differenced at au_pc_rho (the .mod's AU_PI_C), zero where the CPI\n"
  "% component is not on data; every copy of the law below adds pcleg(t), and the CPI core subtracts it.\n"
  "pcen = pien - Bq; pcfd = pifd - Bq; pcen(~isfinite(pcen)) = 0; pcfd(~isfinite(pcfd)) = 0; pcleg = zeros(size(Bq));\n"
  "for t = 2:numel(Bq), pcleg(t) = pval('au_pc_en')*(pcen(t) - pval('au_pc_rho')*pcen(t-1)) + pval('au_pc_food')*(pcfd(t) - pval('au_pc_rho')*pcfd(t-1)); end\n"
  "fprintf('prices R381: HFCE deflator legs au_pc_en %.4f, au_pc_food %.4f; leg sd %.4f %%/q\\n', pval('au_pc_en'), pval('au_pc_food'), std(pcleg));\n"
  "pic = nan(size(Bq));\nfinag = "),
 ("               + pval('au_pc_gst')*gst(t);\n    else\n        pic(t) = pic(t-1); nag = nag + 1;",
  "               + pval('au_pc_gst')*gst(t)" + LEGT + ";\n    else\n        pic(t) = pic(t-1); nag = nag + 1;"),
 ("                                           + pval('au_pc_omega')*pim(t) ) + pval('au_pc_gst')*gst(t));\n        pic(t) = h2c_c(t);",
  "                                           + pval('au_pc_omega')*pim(t) ) + pval('au_pc_gst')*gst(t)" + LEGT + ");\n        pic(t) = h2c_c(t);"),
 ("               + pval('au_pc_gst')*gst(t) ) - h2c_res_c(t);   % ROW SP.H2c",
  "               + pval('au_pc_gst')*gst(t)" + LEGT + " ) - h2c_res_c(t);   % ROW SP.H2c"),
 ("picore = pic;                                        % :3314",
  "picore = pic - pcleg;                                % R381: core = the deflator less its energy/food legs; :3314"),
 ("    dn6_res_core(dn6_m) = dn6_core(dn6_m) - pic(dn6_m);\n",
  "    dn6_res_core(dn6_m) = dn6_core(dn6_m) - (pic(dn6_m) - pcleg(dn6_m));   % R381: the core identity is AU_PI_C - legs + res\n"),
 ("    picore = pic + dn6_res_core;\n", "    picore = pic - pcleg + dn6_res_core;\n"),
 ("ag2 = picore - pic - dn6_res_core; ag2 = ag2(isfinite(ag2));",
  "ag2 = picore - (pic - pcleg) - dn6_res_core; ag2 = ag2(isfinite(ag2));   % R381: AU_PI_AU_CORE = AU_PI_C - legs + res"),
])

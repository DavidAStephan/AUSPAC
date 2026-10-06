#!/usr/bin/env python3
"""apply_PC0.py -- ROW PC0-prime (ROW_PC0_SPEC.md, register 1.-564): every price comparison in ACTUAL levels (X_L + AU_P_STAR_L).
AU_P_QNM_L and every deflator are unchanged. Anchors are asserted with their EXPECTED COUNT; a sentinel refuses a second application.
Usage: python3 apply_PC0.py [--root <dd_twin dir>]   (default: the dd_twin next to this repo's research/ -- see the apply-script memory)."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW PC0-prime (register 1.-564)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_PC0: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_PC0: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_PC0: edited {rel} ({len(pairs)} anchors)')


C = '  // ' + SENT + ': '
# ------------------------------------------------------------------ prices.mod (model)
edit('blocks/prices.mod', [
    ('           + au_b_ecm_pib*(AU_P_IB_STAR_L(-1) - AU_P_IB_L(-1))',
     C + 'the EC compares ACTUAL levels, the target omega*P_QNM + (1-omega)*(P_M + S) against P_IB + S\n'
     '           + au_b_ecm_pib*(AU_P_IB_STAR_L(-1) - au_pib_wq*AU_P_STAR_L(-1) - AU_P_IB_L(-1))', 1, 'PI_IB EC'),
    ('           + au_b_ecm_pih*(AU_P_IH_STAR_L(-1) - AU_P_IH_L(-1))',
     C + 'the EC compares ACTUAL levels, as AU_PI_IB\n'
     '           + au_b_ecm_pih*(AU_P_IH_STAR_L(-1) - au_pih_wq*AU_P_STAR_L(-1) - AU_P_IH_L(-1))', 1, 'PI_IH EC'),
    ('          + au_b_ecm_px*(AU_P_X_STAR_L(-1) - AU_P_X_L(-1))',
     C + 'the EC compares ACTUAL levels, the target is actual P_QNM plus a commodity leg\n'
     '          + au_b_ecm_px*(AU_P_X_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_X_L(-1))', 1, 'PI_X EC'),
    ('             + au_pmne_ecm*(AU_P_M_NE_STAR_L(-1) - AU_P_M_NE_L(-1))',
     C + 'the EC compares ACTUAL levels\n'
     '             + au_pmne_ecm*(AU_P_M_NE_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_M_NE_L(-1))', 1, 'PI_M_NE EC'),
    ('            + au_pme_ecm*(AU_P_M_E_STAR_L(-1) - AU_P_M_E_L(-1))',
     C + 'the EC compares ACTUAL levels\n'
     '            + au_pme_ecm*(AU_P_M_E_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_M_E_L(-1))', 1, 'PI_M_E EC'),
    ('              + (1 - au_en_rho)*((AU_P_EN_STAR_L - AU_P_EN_STAR_L(-1)) - AU_PIBAR)\n'
     '              + au_en_ecm*(AU_P_EN_STAR_L(-1) - AU_P_EN_L(-1));',
     C + 'the growth leg reads the ACTUAL target growth (its P_M_E part is net) and the EC compares ACTUAL levels\n'
     '              + (1 - au_en_rho)*((AU_P_EN_STAR_L - AU_P_EN_STAR_L(-1)) + au_en_omega*(AU_P_STAR_L - AU_P_STAR_L(-1)) - AU_PIBAR)\n'
     '              + au_en_ecm*(AU_P_EN_STAR_L(-1) - (1 - au_en_omega)*AU_P_STAR_L(-1) - AU_P_EN_L(-1));', 1, 'PI_AU_EN'),
    ('                + au_food_ecm*(AU_P_FOOD_STAR_L(-1) - AU_P_FOOD_L(-1));',
     C + 'the EC compares ACTUAL levels\n'
     '                + au_food_ecm*(AU_P_FOOD_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_FOOD_L(-1));', 1, 'PI_AU_FOOD EC'),
    ('          + au_b_ecm_pc*( (1 - au_pc_omega)*AU_P_QNM_L(-1) + au_pc_omega*AU_P_M_L(-1) - AU_P_C_L(-1) - au_pc_lvl0 )',
     C + 'the CPI-level EC compares ACTUAL levels, (1-omega)*P_QNM + omega*(P_M + S) - (P_C + S)\n'
     '          + au_b_ecm_pc*( (1 - au_pc_omega)*AU_P_QNM_L(-1) + au_pc_omega*AU_P_M_L(-1) - AU_P_C_L(-1)\n'
     '                          - (1 - au_pc_omega)*AU_P_STAR_L(-1) - au_pc_lvl0 )', 1, 'PI_C EC'),
])
# ------------------------------------------------------------------ financial.mod / .m (AU_RP_K)
edit('blocks/financial.mod', [
    ('AU_P_IB_L\nAU_P_QNM_L\nAU_TAU_CIT_GAP\n',
     'AU_P_IB_L\nAU_P_QNM_L\nAU_P_STAR_L   // ' + SENT + ': AU_RP_K compares ACTUAL levels\nAU_TAU_CIT_GAP\n', 1, 'varexo AU_P_STAR_L'),
    ('  AU_RP_K = AU_P_IB_L - AU_P_QNM_L - au_rpk_launch;',
     C + '(P_IB + S) - P_QNM, both ACTUAL\n  AU_RP_K = AU_P_IB_L + AU_P_STAR_L - AU_P_QNM_L - au_rpk_launch;', 1, 'AU_RP_K'),
])
edit('blocks/financial.m', [
    ("h24b_raw = dbase.AU_P_IB_L.data - dbase.AU_P_QNM_L.data;",
     "h24b_raw = dbase.AU_P_IB_L.data + dbase.AU_P_STAR_L.data - dbase.AU_P_QNM_L.data;   % " + SENT + ": ACTUAL levels", 1, 'RP_K history'),
    ("for h24b_nm = {'AU_P_IB_STAR_L', 'AU_P_M_L'}", "for h24b_nm = {'AU_P_IB_STAR_L', 'AU_P_M_L', 'AU_P_STAR_L'}", 1, 'RP_K inputs'),
    ("assert(~isempty(h24b_i0) && abs(dbase.AU_P_IB_L.data(h24b_i0) - dbase.AU_P_IB_STAR_L.data(h24b_i0)) < 1e-12, ...",
     "h24b_wq = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json'))); h24b_wq = h24b_wq.param(find(strcmp({h24b_wq.param.name}, 'omega_pib'), 1)).value;   % " + SENT + ": the EC gap is in ACTUAL levels\n"
     "assert(~isempty(h24b_i0) && abs(dbase.AU_P_IB_L.data(h24b_i0) - (dbase.AU_P_IB_STAR_L.data(h24b_i0) - h24b_wq*dbase.AU_P_STAR_L.data(h24b_i0))) < 1e-12, ...", 1, 'ECM-zero control'),
    ("h24b_off_alg = -(1 - h24b_omega) * (dbase.AU_P_QNM_L.data(h24b_i0) - dbase.AU_P_M_L.data(h24b_i0));",
     "h24b_off_alg = -(1 - h24b_omega) * (dbase.AU_P_QNM_L.data(h24b_i0) - dbase.AU_P_M_L.data(h24b_i0) - dbase.AU_P_STAR_L.data(h24b_i0));   % " + SENT,
     1, 'C3 offset algebra'),
])
# ------------------------------------------------------------------ imports.mod / .m (the relative import prices)
edit('blocks/imports.mod', [
    ('AU_P_M_NE_L\nAU_P_M_E_L\nAU_P_QNM_L\n',
     'AU_P_M_NE_L\nAU_P_M_E_L\nAU_P_QNM_L\nAU_P_STAR_L   // ' + SENT + ': the relative import prices compare ACTUAL levels\n', 1, 'varexo AU_P_STAR_L'),
    ('  AU_RPM_NE_GAP = (AU_P_M_NE_L - AU_P_QNM_L)/100;', C + '(P_M_NE + S) - P_QNM, both ACTUAL\n  AU_RPM_NE_GAP = (AU_P_M_NE_L + AU_P_STAR_L - AU_P_QNM_L)/100;', 1, 'RPM_NE'),
    ('  AU_RPM_E_GAP = (AU_P_M_E_L - AU_P_QNM_L)/100;', '  AU_RPM_E_GAP = (AU_P_M_E_L + AU_P_STAR_L - AU_P_QNM_L)/100;', 1, 'RPM_E'),
])
edit('blocks/imports.m', [
    ("dbase.AU_RPM_NE_GAP = dseries((dbase.AU_P_M_NE_L.data - dbase.AU_P_QNM_L.data)/100, dbase.dates(1), 'AU_RPM_NE_GAP');",
     "dbase.AU_RPM_NE_GAP = dseries((dbase.AU_P_M_NE_L.data + dbase.AU_P_STAR_L.data - dbase.AU_P_QNM_L.data)/100, dbase.dates(1), 'AU_RPM_NE_GAP');   % " + SENT, 1, 'RPM_NE history'),
    ("dbase.AU_RPM_E_GAP  = dseries((dbase.AU_P_M_E_L.data  - dbase.AU_P_QNM_L.data)/100, dbase.dates(1), 'AU_RPM_E_GAP');",
     "dbase.AU_RPM_E_GAP  = dseries((dbase.AU_P_M_E_L.data  + dbase.AU_P_STAR_L.data - dbase.AU_P_QNM_L.data)/100, dbase.dates(1), 'AU_RPM_E_GAP');", 1, 'RPM_E history'),
])
# ------------------------------------------------------------------ prices.m (the history recursions: law = history)
M = '   % ' + SENT + ': the EC gap in ACTUAL levels (target minus its S weight, the level net); the stored star is unchanged'
edit('blocks/prices.m', [
    ("stare  = pqnml + port_pmx.au_pme_w      *(fuelaud - pqcyc);\n",
     "stare  = pqnml + port_pmx.au_pme_w      *(fuelaud - pqcyc);\n"
     "starne_g = starne - psl; stare_g = stare - psl;" + M + "\n", 1, 'import gap targets'),
    ("pmnel(1:i0m) = starne(i0m);", "pmnel(1:i0m) = starne_g(i0m);", 1, 'M_NE seed'),
    ("pmel(1:i0m)  = stare(i0m);", "pmel(1:i0m)  = stare_g(i0m);", 1, 'M_E seed'),
    ("starne(t-1) - pmnel(t-1)", "starne_g(t-1) - pmnel(t-1)", 1, 'M_NE gap'),
    ("stare(t-1) - pmel(t-1)", "stare_g(t-1) - pmel(t-1)", 1, 'M_E gap'),
    ("ecm0_ne = starne(i0m) - pmnel(i0m);", "ecm0_ne = starne_g(i0m) - pmnel(i0m);", 1, 'C1-C3 ne'),
    ("ecm0_e  = stare(i0m)  - pmel(i0m);", "ecm0_e  = stare_g(i0m)  - pmel(i0m);", 1, 'C1-C3 e'),
    ("pibstar = port_pib.au_pib_wq*pqnml + (1 - port_pib.au_pib_wq)*pml;\n",
     "pibstar = port_pib.au_pib_wq*pqnml + (1 - port_pib.au_pib_wq)*pml;\n"
     "pibstar_g = pibstar - port_pib.au_pib_wq*psl;" + M + "\n", 1, 'IB gap target'),
    ("pibl(1:i0n) = pibstar(i0n);", "pibl(1:i0n) = pibstar_g(i0n);", 1, 'IB seed'),
    ("pibstar(t-1) - pibl(t-1)", "pibstar_g(t-1) - pibl(t-1)", 2, 'IB gap + control'),
    ("pibstar(i0n) - pibl(i0n)", "pibstar_g(i0n) - pibl(i0n)", 2, 'A-C2'),
    ("pibstar(isfinite(pibstar)) - pibl(isfinite(pibstar))", "pibstar_g(isfinite(pibstar)) - pibl(isfinite(pibstar))", 2, 'A-C3'),
    ("pihstar = port_pih.au_pih_wq*pqnml + (1 - port_pih.au_pih_wq)*pml;\n",
     "pihstar = port_pih.au_pih_wq*pqnml + (1 - port_pih.au_pih_wq)*pml;\n"
     "pihstar_g = pihstar - port_pih.au_pih_wq*psl;" + M + "\n", 1, 'IH gap target'),
    ("pihl(1:i0h) = pihstar(i0h);", "pihl(1:i0h) = pihstar_g(i0h);", 1, 'IH seed'),
    ("pihstar(t-1) - pihl(t-1)", "pihstar_g(t-1) - pihl(t-1)", 2, 'IH gap + control'),
    ("pihstar(i0h) - pihl(i0h)", "pihstar_g(i0h) - pihl(i0h)", 2, 'IH C3'),
    ("gap_h = pihstar(finh) - pihl(finh);", "gap_h = pihstar_g(finh) - pihl(finh);", 1, 'gap_h'),
    ("fdstar  = pqnml + port_ef.au_food_omega*(oilaud - pqcyc);                % :3290\n",
     "fdstar  = pqnml + port_ef.au_food_omega*(oilaud - pqcyc);                % :3290\n"
     "enstar_g = enstar - (1 - port_ef.au_en_omega)*psl; fdstar_g = fdstar - psl;" + M + "\n", 1, 'EN/FOOD gap targets'),
    ("penl(1:i0ef) = enstar(i0ef);", "penl(1:i0ef) = enstar_g(i0ef);", 1, 'EN seed'),
    ("pfdl(1:i0ef) = fdstar(i0ef);", "pfdl(1:i0ef) = fdstar_g(i0ef);", 1, 'FOOD seed'),
    ("((enstar(t) - enstar(t-1)) - Bq(t))", "((enstar(t) - enstar(t-1)) + port_ef.au_en_omega*(psl(t) - psl(t-1)) - Bq(t))", 2, 'EN growth leg + control'),
    ("enstar(t-1) - penl(t-1)", "enstar_g(t-1) - penl(t-1)", 2, 'EN gap + control'),
    ("fdstar(t-1) - pfdl(t-1)", "fdstar_g(t-1) - pfdl(t-1)", 2, 'FOOD gap + control'),
    ("ef4a = enstar(i0ef) - penl(i0ef); ef4b = fdstar(i0ef) - pfdl(i0ef);", "ef4a = enstar_g(i0ef) - penl(i0ef); ef4b = fdstar_g(i0ef) - pfdl(i0ef);", 1, 'EF seed control'),
    ("pxstar = pqnml + (1 - port_px.au_px_wva)*(oilaud - pqcyc);\n",
     "pxstar = pqnml + (1 - port_px.au_px_wva)*(oilaud - pqcyc);\n"
     "pxstar_g = pxstar - psl;" + M + "\n", 1, 'X gap target'),
    ("pxl(1:i0x)  = pxstar(i0x);", "pxl(1:i0x)  = pxstar_g(i0x);", 1, 'X seed'),
    ("pxstar(t-1) - pxl(t-1)", "pxstar_g(t-1) - pxl(t-1)", 2, 'X gap + control'),
    ("pxstar(i0x) - pxl(i0x)", "pxstar_g(i0x) - pxl(i0x)", 2, 'X C3'),
    ("gap_x = pxstar(finx) - pxl(finx);", "gap_x = pxstar_g(finx) - pxl(finx);", 1, 'gap_x'),
    ("pcgap_n33 = (1 - port_pc.au_pc_omega)*pqnml + port_pc.au_pc_omega*pml - pcl;",
     "pcgap_n33 = (1 - port_pc.au_pc_omega)*pqnml + port_pc.au_pc_omega*pml - pcl - (1 - port_pc.au_pc_omega)*psl;" + M, 1, 'PI_C gap'),
])
print('apply_PC0: done')

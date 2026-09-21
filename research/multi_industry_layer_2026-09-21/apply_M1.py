#!/usr/bin/env python3
"""STAGE M1 of WORKFLOW_MULTI_INDUSTRY_LAYER.md (register 1.-510): FIVE REAL SECTOR OUTPUT LEVELS + the wedge to GDP, as EXACT LEVEL
IDENTITIES in dd_twin/simulation/identities (the hand-maintained identities input of aggregate()), with their history written by
dd_twin/data/build_sector_layer.m AFTER the last block. INERT BY CONSTRUCTION: nothing reads the six new variables.
  AU_Q_i = exp( capacity_i + gap_i + AU_QADJ_i )      i = M (mining), NM (non-mining market), NMK (non-market), DW (dwellings), AG (farm)
  AU_Q_WEDGE = AU_YER - sum_i AU_Q_i                  taxes less subsidies on products + the statistical discrepancy (GDP vs GVA)
AU_QADJ_i is an EXOGENOUS LEVEL (log points), = log(ABS chain-volume VA) - the model-law part on history. ⚠ NOT a `res_` name, deliberately:
twin_baseline zeroes every `res_*` on the projection (a launch JUMP in every sector level) and holds every other exogenous at its launch value.
Dry-run by default; --apply writes. Anchors asserted exactly once."""
import os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); I = os.path.join(R, 'dd_twin/simulation/identities'); E = []
E.append((os.path.join(I, 'endogenous.inc'), "\tAU_HH_DIR;", "\tAU_HH_DIR\n\tAU_Q_M\n\tAU_Q_NM\n\tAU_Q_NMK\n\tAU_Q_DW\n\tAU_Q_AG\n\tAU_Q_WEDGE;"   # ONE NAME PER LINE: aggregate() reads endogenous.inc line by line))
E.append((os.path.join(I, 'exogenous.inc'), "\tres_AU_HH_DIR;", "\tres_AU_HH_DIR\n\tAU_QADJ_M\n\tAU_QADJ_NM\n\tAU_QADJ_NMK\n\tAU_QADJ_DW\n\tAU_QADJ_AG;"))
MODEL = """
[name='AU_Q_M', type='longrun']
AU_Q_M = exp(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND) + AU_QM_GAP + AU_QADJ_M);   // STAGE M1 (2026-09-21, register 1.-510): THE MULTI-INDUSTRY LAYER, REAL SIDE -- five sector VA LEVELS ($bn chain volume, AU_YER's units) + the wedge to GDP; EXACT, RESIDUAL-FREE, READ BY NOTHING. AU_QADJ_* = exogenous log add-factors carrying ABS 5206 T6 on history, HELD at launch on the projection. | mining: the CAPITAL leg of capacity (AU_QNM_CYC + its trend) + the EFFECTIVE-LABOUR leg at 1-kappa_qk_m (production ln_QN_m :2457-2462; the same leg ROW N1.10 put in the export target -- MEASURED without it: mining +0.50 for a +1 % productivity shock) + the mining gap

[name='AU_Q_NM', type='longrun']
AU_Q_NM = exp(AU_QN_NM_L + AU_YHAT_NM_DEM/au_w_qn_nm + AU_QADJ_NM);   // non-mining MARKET: the CES potential + the demand gap in the sector's OWN units (it is carried in GDP units)

[name='AU_Q_NMK', type='longrun']
AU_Q_NMK = exp(AU_Q_NMK_L + AU_QADJ_NMK);   // non-market (O+P+Q): the level the fiscal block already carries (production ln_Q_nmk, :2497)

[name='AU_Q_DW', type='longrun']
AU_Q_DW = exp(au_kappa_qh*AU_KDW_L(-1) + (1-au_kappa_qh)*AU_ELS_L + AU_YHAT_DW_GAP + AU_QADJ_DW);   // dwellings: production ln_QN_dw (:2520) with AU_ELS_L for the refused ln_Leff_cyc, + the dwelling gap (:2544)

[name='AU_Q_AG', type='longrun']
AU_Q_AG = exp(AU_ELS_L + AU_YHAT_AG_GAP + AU_QADJ_AG);   // agriculture: labour-supply capacity + the farm gap (production ln_Q_ag, :2512)

[name='AU_Q_WEDGE', type='longrun']
AU_Q_WEDGE = AU_YER - AU_Q_M - AU_Q_NM - AU_Q_NMK - AU_Q_DW - AU_Q_AG;   // GDP - GVA: taxes less subsidies on products + the statistical discrepancy. Adding-up is EXACT by construction; Check SEC watches its SHARE.
"""
pm = os.path.join(I, 'model.inc')
E.append((pm, "AU_HH_DIR = AU_COE / AU_PQ + res_AU_HH_DIR;", "AU_HH_DIR = AU_COE / AU_PQ + res_AU_HH_DIR;\n" + MODEL))
pr = os.path.join(R, 'dd_twin/run_pilot.m')
E.append((pr, "    fiscal;\n\n    fprintf('=== PILOT step 7: aggregate + compile joint model ===\\n');",
 "    fiscal;\n\n    fprintf('=== PILOT step 6z: STAGE M1 -- the five-sector value-added history (AFTER the last block: it reads every block''s series) ===\\n');\n    run(fullfile(root, 'data', 'build_sector_layer.m'));\n\n    fprintf('=== PILOT step 7: aggregate + compile joint model ===\\n');"))
for f, o, n in E:
    s = open(f).read(); c = s.count(o); assert c == 1, (f, c, o[:70])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))

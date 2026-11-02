#!/usr/bin/env python3
"""apply_DV.py -- row DV (R403, PREREG.md): dwelling nominal VA leaves the belief's level. AU_VN_DW drops AU_P_STAR_L; AU_PADJ_DW carries it on history and holds at launch. --root <auspac dir>; every anchor asserted."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
def sub(rel, a, b, n=1):
    f = os.path.join(root, rel); s = open(f, encoding='utf-8').read(); assert s.count(a) == n, (rel, a[:70], s.count(a)); open(f, 'w', encoding='utf-8').write(s.replace(a, b))
sub('simulation/identities/model.inc',
    "AU_VN_DW = AU_Q_DW*exp((AU_P_QDW_LEVEL + AU_PTREND_L + AU_P_STAR_L + AU_PADJ_DW)/100);   // dwellings nominal VA (rents are gap form vs the ANCHOR)",
    "AU_VN_DW = AU_Q_DW*exp((AU_P_QDW_LEVEL + AU_PTREND_L + AU_PADJ_DW)/100);   // dwellings nominal VA (rents are gap form vs the ANCHOR); ROW DV: on the target path, AU_PADJ_DW carries AU_P_STAR_L on history")
sub('data/build_sector_layer.m', "'DW', g('AU_P_QDW_LEVEL') + ptr + star, ...", "'DW', g('AU_P_QDW_LEVEL') + ptr, ...")
sub('data/build_sector_layer.m',
    "% ROW IG7a (register 1.-568) IG7a-D: the consumption deflator's HISTORY",
    "% ⭐ ROW DV (R403, register §1.-1113): AU_VN_DW no longer adds AU_P_STAR_L, the belief's cumulated gap to the target, which left dwellings the one nominal VA price on the\n"
    "% belief. Its HISTORY goes into a TIME-VARYING AU_PADJ_DW (the IG7a pattern of AU_PADJ_C), so AU_VN_DW is unchanged on history; the projection holds it at launch.\n"
    "assert(all(isfinite(star)), 'build_sector_layer ROW DV: AU_P_STAR_L is not finite on the whole sample');\n"
    "PA.DW = PA.DW - mean(star(rw)) + star; dbase.AU_PADJ_DW = dseries(PA.DW, d0, 'AU_PADJ_DW');\n"
    "% ROW IG7a (register 1.-568) IG7a-D: the consumption deflator's HISTORY")
sub('blocks/h2b_dwelling_overlay.m',
    "% dAU_P_STAR_L + dAU_PTREND_L = AU_PIBAR + AU_PITAR_DEV, so",
    "% dAU_P_STAR_L + dAU_PTREND_L = AU_PIBAR + AU_PITAR_DEV (ROW DV: AU_P_STAR_L reaches AU_VN_DW through AU_PADJ_DW on history only), so")
print('apply_DV: AU_VN_DW, AU_PADJ_DW history')

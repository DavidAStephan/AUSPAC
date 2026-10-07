#!/usr/bin/env python3
"""STAGE M2 (register 1.-511): THE EXACT NOMINAL LAYER. nominal = price x volume, every period, because the dd-form model is solved
nonlinearly (production could only carry first-order share DEVIATIONS: at order=1 the identity is a product of two SS-zero deviations).
PRODUCTION SIDE   AU_VN_i = AU_Q_i * exp(PL_i/100), PL_i the sector's ABSOLUTE log price level (percent), re-based to 0 over the ABS
                  reference year by an exogenous constant AU_PADJ_*; AU_GVAN = sum; AU_SH_i = AU_VN_i/AU_GVAN (sum to 1 EXACTLY);
                  AU_PGVA = AU_GVAN/(AU_YER - AU_Q_WEDGE), the IMPLICIT GVA deflator.
EXPENDITURE SIDE  AU_EN_j = volume_j * exp(PL_j/100); AU_YEN = nominal GDP(E), inventories+rest valued at the identified components' implicit
                  deflator; AU_PGDP = AU_YEN/AU_YER -- THE IMPLICIT GDP DEFLATOR (principal's decision 4); AU_SHE_j = AU_EN_j/AU_YEN and a
                  residual share so the eight sum to 1 EXACTLY.
ABSOLUTE LEVELS. The auspac's *_L price levels come in three conventions, and mixing them is the 100x-class seam of this layer:
  absolute            AU_P_QNM_L (cumulated own inflation)
  net of the anchor   AU_P_C_L, AU_P_IB_L, AU_P_IH_L, AU_P_X_L, AU_P_M_L, AU_P_QG_L = sum(own inflation) - AU_P_STAR_L  => absolute = level + AU_P_STAR_L
  gap form            AU_P_QM_L (mining, vs steady inflation) => + AU_PTREND_L ; AU_P_QDW_LEVEL (rents, vs the anchor) => + AU_PTREND_L + AU_P_STAR_L
AU_PTREND_L is the ONE new state: the cumulated inflation TARGET, AU_PTREND_L(-1) + au_piss_au + AU_PITAR_DEV.
Agriculture has no deflator of its own and borrows the market sector's, as production does (disclosed). INERT: nothing reads any of it.
Applied AFTER apply_M1.py. Dry-run by default; --apply writes."""
import os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); I = os.path.join(R, 'auspac/simulation/identities'); E = []
ENDO = ['AU_PTREND_L','AU_VN_M','AU_VN_NM','AU_VN_NMK','AU_VN_DW','AU_VN_AG','AU_GVAN','AU_PGVA','AU_SH_M','AU_SH_NM','AU_SH_NMK','AU_SH_DW','AU_SH_AG',
        'AU_EN_C','AU_EN_IB','AU_EN_IH','AU_EN_G','AU_EN_IG','AU_EN_X','AU_EN_M','AU_YEN','AU_PGDP',
        'AU_SHE_C','AU_SHE_IB','AU_SHE_IH','AU_SHE_G','AU_SHE_IG','AU_SHE_X','AU_SHE_M','AU_SHE_REST']
EXO = ['AU_PADJ_M','AU_PADJ_NM','AU_PADJ_NMK','AU_PADJ_DW','AU_PADJ_C','AU_PADJ_IB','AU_PADJ_IH','AU_PADJ_X','AU_PADJ_IMP']
E.append((os.path.join(I, 'endogenous.inc'), "\tAU_Q_WEDGE;", "\tAU_Q_WEDGE\n" + "\n".join("\t" + v for v in ENDO) + ";"))
E.append((os.path.join(I, 'exogenous.inc'), "\tAU_QADJ_AG;", "\tAU_QADJ_AG\n" + "\n".join("\t" + v for v in EXO) + ";"))
ID = "(AU_EN_C + AU_EN_IB + AU_EN_IH + AU_EN_G + AU_EN_IG + AU_EN_X - AU_EN_M)"
RID = "(AU_HH_COR + AU_IB + AU_IH + AU_G + AU_IG + AU_X - AU_M)"
EQ = [
 ("AU_PTREND_L", "AU_PTREND_L(-1) + au_piss_au + AU_PITAR_DEV", "STAGE M2 (2026-09-21, register 1.-511): THE EXACT NOMINAL LAYER, inert. The cumulated inflation TARGET (percent): what turns a gap-form price level into an absolute one"),
 ("AU_VN_M",   "AU_Q_M*exp((AU_P_QM_L + AU_PTREND_L + AU_PADJ_M)/100)", "mining nominal VA: volume x the ABSOLUTE mining VA deflator (AU_P_QM_L is gap form, vs steady inflation), re-based to the ABS reference year"),
 ("AU_VN_NM",  "AU_Q_NM*exp((AU_P_QNM_L + AU_PADJ_NM)/100)", "market nominal VA (AU_P_QNM_L is already absolute)"),
 ("AU_VN_NMK", "AU_Q_NMK*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_NMK)/100)", "non-market nominal VA (AU_P_QG_L is net of the anchor)"),
 ("AU_VN_DW",  "AU_Q_DW*exp((AU_P_QDW_LEVEL + AU_PTREND_L + AU_P_STAR_L + AU_PADJ_DW)/100)", "dwellings nominal VA (rents are gap form vs the ANCHOR)"),
 ("AU_VN_AG",  "AU_Q_AG*exp((AU_P_QNM_L + AU_PADJ_NM)/100)", "farm nominal VA at the MARKET sector's deflator -- agriculture has no deflator of its own, as in production (disclosed)"),
 ("AU_GVAN",   "AU_VN_M + AU_VN_NM + AU_VN_NMK + AU_VN_DW + AU_VN_AG", "nominal gross value added"),
 ("AU_PGVA",   "AU_GVAN/(AU_YER - AU_Q_WEDGE)", "the IMPLICIT GVA deflator (index, 1 in the ABS reference year): nominal / real, an identity"),
 ("AU_SH_M",   "AU_VN_M/AU_GVAN", "current-weighted nominal VA shares; the five sum to 1 EXACTLY (production's first-order share deviations close only up to sd_gap + a price wedge)"),
 ("AU_SH_NM",  "AU_VN_NM/AU_GVAN", ""), ("AU_SH_NMK", "AU_VN_NMK/AU_GVAN", ""), ("AU_SH_DW", "AU_VN_DW/AU_GVAN", ""), ("AU_SH_AG", "AU_VN_AG/AU_GVAN", ""),
 ("AU_EN_C",   "AU_HH_COR*exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100)", "nominal expenditure components: volume x the ABSOLUTE deflator (each *_L here is net of the anchor)"),
 ("AU_EN_IB",  "AU_IB*exp((AU_P_IB_L + AU_P_STAR_L + AU_PADJ_IB)/100)", ""),
 ("AU_EN_IH",  "AU_IH*exp((AU_P_IH_L + AU_P_STAR_L + AU_PADJ_IH)/100)", ""),
 ("AU_EN_G",   "AU_G*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_NMK)/100)", "government consumption at the non-market deflator, as production"),
 ("AU_EN_IG",  "AU_IG*exp((AU_P_QG_L + AU_P_STAR_L + AU_PADJ_NMK)/100)", "government investment: the same deflator (production's proxy)"),
 ("AU_EN_X",   "AU_X*exp((AU_P_X_L + AU_P_STAR_L + AU_PADJ_X)/100)", ""),
 ("AU_EN_M",   "AU_M*exp((AU_P_M_L + AU_P_STAR_L + AU_PADJ_IMP)/100)", ""),
 ("AU_YEN",    ID + "*AU_YER/" + RID, "NOMINAL GDP(E): inventories and the unidentified remainder are valued at the identified components' own implicit deflator"),
 ("AU_PGDP",   "AU_YEN/AU_YER", "THE IMPLICIT GDP DEFLATOR = nominal / real (principal's decision 4). AU_PQ, the CPI, stays the behavioural price"),
 ("AU_SHE_C",  "AU_EN_C/AU_YEN", "nominal expenditure shares of GDP; imports enter the identity with a minus"),
 ("AU_SHE_IB", "AU_EN_IB/AU_YEN", ""), ("AU_SHE_IH", "AU_EN_IH/AU_YEN", ""), ("AU_SHE_G", "AU_EN_G/AU_YEN", ""), ("AU_SHE_IG", "AU_EN_IG/AU_YEN", ""),
 ("AU_SHE_X",  "AU_EN_X/AU_YEN", ""), ("AU_SHE_M", "AU_EN_M/AU_YEN", ""),
 ("AU_SHE_REST", "1 - AU_SHE_C - AU_SHE_IB - AU_SHE_IH - AU_SHE_G - AU_SHE_IG - AU_SHE_X + AU_SHE_M", "inventories + the unidentified remainder, so C+IB+IH+G+IG+X-M+REST = 1 EXACTLY"),
]
txt = "".join("\n[name='%s', type='longrun']\n%s = %s;%s\n" % (n, n, r, ("   // " + c) if c else "") for n, r, c in EQ)
pm = os.path.join(I, 'model.inc'); s0 = open(pm).read()
anchor = "AU_Q_WEDGE = AU_YER - AU_Q_M - AU_Q_NM - AU_Q_NMK - AU_Q_DW - AU_Q_AG;"
i = s0.index(anchor); j = s0.index("\n", i)
E.append((pm, s0[i:j + 1], s0[i:j + 1] + txt))
for f, o, n in E:
    s = open(f).read(); c = s.count(o); assert c == 1, (f, c, o[:70])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))

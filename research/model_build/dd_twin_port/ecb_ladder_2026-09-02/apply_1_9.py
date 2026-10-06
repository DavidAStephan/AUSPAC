#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_1_9.py -- LADDER ROW 1.9 (T20, the lag itself): the two LIVE targets read their gap legs at
(-1), as production's ib_hat (au_pac.mod:2147) and ih_hat (:2192) do. Timing only; the belief forms
and the dbase histories are untouched. Every anchor asserted EXACTLY ONCE; DRY RUN by default,
--apply to write. Prereg: PREREG_1_9_T20_TARGET_LAG.md.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
BI   = os.path.join(REPO, 'dd_twin', 'blocks', 'business_inv.mod')
DW   = os.path.join(REPO, 'dd_twin', 'blocks', 'dwelling.mod')
DWM  = os.path.join(REPO, 'dd_twin', 'blocks', 'dwelling.m')
APPLY = '--apply' in sys.argv

def sub(s, old, new):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)

bi = open(BI, encoding='utf-8').read()
dw = open(DW, encoding='utf-8').read()
dwm = open(DWM, encoding='utf-8').read()

# ---- business_inv.mod --------------------------------------------------------------------------
bi = sub(bi,
"  // ⛔ THE LIVE TARGET, unchanged from what this block has always shipped. The rename IS\n",
"  // ⭐ LADDER ROW 1.9 (2026-09-03, T20, register §1.-301): the user-cost leg reads AU_RKB_GAP(-1).\n"
"  // Production's ib_hat (au_pac.mod:2147) reads BOTH its regressors at (-1) -- ln_QN_nm_cyc(-1)\n"
"  // and rKB_hat(-1) -- and its host reads ib_hat(-1), so the user cost reaches the ECM term two\n"
"  // quarters late; here AU_IB_NM_O already reads AU_ELS_L(-1) and the host reads the target at\n"
"  // (-1), so only this leg was a quarter EARLY (row 1.7 disclosed it; this row pays it). TIMING\n"
"  // ONLY: the static composite FORM stays (row 1.4 measured that an AR-form conversion on a\n"
"  // static target double-counts the host's persistence, T2), the belief form AU_IB_NM_HAT above\n"
"  // is untouched (the mint may change only its run stamp, CONTROL C2), and the dbase history is\n"
"  // the belief form by design (Zimic; Check H's ZIMIC row on this target is OWNED by this row).\n"
"  // ⛔ THE LIVE TARGET, [superseded 2026-09-03, row 1.9: `unchanged from what this block has always\n"
"  // shipped` -- the user-cost leg's TIMING changed at row 1.9; the form did not]. The rename IS\n")
bi = sub(bi,
"  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP;\n",
"  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP(-1);\n")

# ---- dwelling.mod ------------------------------------------------------------------------------
dw = sub(dw,
"  AU_IH_TARGET_tmp = AU_IH_O + au_ih_uc*AU_UC_H_GAP + a_ih_hd_w*AU_HD_GAP + au_ih_ph*AU_PH_GAP\n"
"                   - au_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100);\n",
"  // ⭐ LADDER ROW 1.9 (2026-09-03, T20, register §1.-301): the three M6-STEP-B legs read their\n"
"  // gaps at (-1). Production's ih_hat (au_pac.mod:2192) reads EVERY regressor at (-1) --\n"
"  // uc_h_gap(-1), hd_gap(-1), ph_gap(-1) beside the a_ih_pnew leg that row 2.3b already ported\n"
"  // at (-1); AU_IH_O reads AU_ELS_L(-1). TIMING ONLY: the static composite FORM stays (row 1.4,\n"
"  // T2), the belief form AU_IH_HAT is untouched, the dbase history stays the belief form (Zimic;\n"
"  // Check H's ZIMIC row on this target is OWNED by this row), and dwelling.m's CONTROL 2.3b-C3\n"
"  // evaluates the LAGGED live law so it still measures the law the joint model runs.\n"
"  AU_IH_TARGET_tmp = AU_IH_O + au_ih_uc*AU_UC_H_GAP(-1) + a_ih_hd_w*AU_HD_GAP(-1) + au_ih_ph*AU_PH_GAP(-1)\n"
"                   - au_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100);\n")

# ---- dwelling.m: CONTROL 2.3b-C3 evaluates the LAGGED live law ----------------------------------
dwm = sub(dwm,
"live_tgt = dbase.AU_IH_O.data + pval('au_ih_uc')*dbase.AU_UC_H_GAP.data + pval('a_ih_hd_w')*dbase.AU_HD_GAP.data ...\n"
"         + pval('au_ih_ph')*dbase.AU_PH_GAP.data - pval('au_ih_pnew')*pnew_gap_l1;\n",
"% ⭐ LADDER ROW 1.9 (T20): the live law reads its three gap legs at (-1) (dwelling.mod, production's\n"
"% :2192 timing), so this control lags the same three series -- a control must see the law the joint\n"
"% model runs (§6). Before row 1.9 the three were read contemporaneously here and in the .mod.\n"
"r19_l1 = @(v) [NaN; v(1:end-1)];\n"
"live_tgt = dbase.AU_IH_O.data + pval('au_ih_uc')*r19_l1(dbase.AU_UC_H_GAP.data) + pval('a_ih_hd_w')*r19_l1(dbase.AU_HD_GAP.data) ...\n"
"         + pval('au_ih_ph')*r19_l1(dbase.AU_PH_GAP.data) - pval('au_ih_pnew')*pnew_gap_l1;\n")

print('[business_inv.mod] 2 anchors; [dwelling.mod] 1 anchor; [dwelling.m] 1 anchor')
if APPLY:
    open(BI, 'w', encoding='utf-8').write(bi)
    open(DW, 'w', encoding='utf-8').write(dw)
    open(DWM, 'w', encoding='utf-8').write(dwm)
    print('WRITTEN', BI, DW, DWM)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')

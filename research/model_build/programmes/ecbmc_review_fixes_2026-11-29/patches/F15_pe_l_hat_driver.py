#!/usr/bin/env python3
"""F15 (review 2026-11-30, the hours analogue of F11): pe_l_hat loads AU_YHAT_NM(-1) while AU_L_HAT's driver is the level market gap
AU_YHAT_NM_DEM/au_w_qn_nm. Re-point the minted driver loading at the level market gap in gap form (the same expression ROW IY uses in
AU_IB_NM_HAT, zero on the reference pass). The loading's value is not changed. Usage: python3 F15_pe_l_hat_driver.py <joint .mod>"""
import sys
p = sys.argv[1]; t = open(p).read()
old = "h_pac_l_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1)"
new = "h_pac_l_component2_var_AU_YHAT_NM_lag_1*(AU_YHAT_NM(-1)+au_nlive*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF))"
assert t.count(old) == 1, 'F15: anchor occurs %d times' % t.count(old)
i = t.index(old); ls = t.rfind("\n", 0, i) + 1; assert t[ls:].lstrip().startswith("pe_l_hat ="), 'F15: the anchor is not on the pe_l_hat line'
assert t.count("au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-au_l_hat_rho*AU_YHAT_NM_DEM(-1))/au_w_qn_nm") == 1, 'F15: AU_L_HAT is not the level-gap form'
open(p, 'w').write(t.replace(old, new)); print('F15: pe_l_hat driver loading re-pointed at the level market gap (1 line)')

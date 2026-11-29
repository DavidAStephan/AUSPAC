#!/usr/bin/env python3
"""review 2026-11-29 F11 (a): the business-investment expectation vector pe_ibhat was minted under the companion law
AU_IB_NM_HAT = rho*HAT(-1) + (1-rho)*(AU_YHAT_NM(-1) + sigma*RKB(-1)). Since ROW IY (au_inv_y_on = 1) the law's driver is the LEVEL
market gap AU_YHAT_NM_DEM(-1)/au_w_qn_nm - X_AU_GNMREF and AU_YHAT_NM cancels out, yet pe_ibhat still loads AU_YHAT_NM(-1).
Parameter-level approximation (NOT a re-mint): the vector's driver loading is applied to the driver the law now reads (same gate,
same gap form as line AU_IB_NM_HAT). The loading's VALUE stays the one minted under the old driver's belief law (needs the pilot).
Usage: python3 F11.py <joint .mod>"""
import sys
p = sys.argv[1]; t = open(p).read()
old = "h_pac_binv_component2_var_AU_YHAT_NM_lag_1*AU_YHAT_NM(-1)"
new = ("h_pac_binv_component2_var_AU_YHAT_NM_lag_1*(AU_YHAT_NM(-1)+au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF))")
n = t.count(old); assert n == 1, f"F11: anchor (pe_ibhat's AU_YHAT_NM loading) occurs {n} times, expected 1"
# the companion law must be the ROW IY form this patch mirrors
law = "+au_inv_y_on*(1-rho_ib_aux_w)*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF);"
assert t.count(law) == 1, "F11: the AU_IB_NM_HAT companion law is not the ROW IY form"
# the edited line: find it, replace, append the comment at the end of that line
i = t.index(old); ls = t.rfind("\n", 0, i) + 1; le = t.index("\n", i)
line = t[ls:le]; assert line.lstrip().startswith("pe_ibhat ="), "F11: the anchor is not on the pe_ibhat line"
line = line.replace(old, new) + "   // review 2026-11-29 F11: the minted driver loading reads the level market gap the companion law reads since ROW IY (was AU_YHAT_NM, which cancels out of AU_IB_NM_HAT); value not re-minted"
t = t[:ls] + line + t[le:]
open(p, "w").write(t); print("F11: pe_ibhat's driver loading re-pointed at the level market gap (1 line)")

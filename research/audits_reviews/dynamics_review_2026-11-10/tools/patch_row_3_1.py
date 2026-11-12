#!/usr/bin/env python3
"""Tier D patch, review row 3.1 (finding L2): the market hours target reads the MARKET-sector output gap
(AU_YHAT_NM_DEM/au_w_qn_nm = log AU_Q_NM - its potential), not the aggregate AU_Y_GAP. Usage: python3 patch_row_3_1.py <joint.mod>"""
import sys
p = sys.argv[1]; t = open(p).read()
old = 'au_nlive*au_n_mkt_w*(AU_Y_GAP-au_l_hat_rho*AU_Y_GAP(-1)+au_n_rw*AU_RW_L(-1))'
new = 'au_nlive*au_n_mkt_w*(AU_YHAT_NM_DEM/au_w_qn_nm-au_l_hat_rho*AU_YHAT_NM_DEM(-1)/au_w_qn_nm+au_n_rw*AU_RW_L(-1))'
assert t.count(old) == 1, t.count(old); t = t.replace(old, new)
open(p, 'w').write(t); print('patch_row_3_1: AU_L_HAT reads the market gap')

# ROW HM Tier D patch: the hours-per-worker law reads the market sector's own gap AU_YHAT_NM_DEM/au_w_qn_nm (as the hiring target's L_HAT does)
import sys, re
p = sys.argv[1]; t = open(p).read()
old = 'AU_H_GAP =  au_rho_h*AU_H_GAP(-1)+au_alpha_h_y*AU_Y_GAP-au_lambda_h*'
new = 'AU_H_GAP =  au_rho_h*AU_H_GAP(-1)+au_alpha_h_y*AU_YHAT_NM_DEM/au_w_qn_nm-au_lambda_h*'
assert t.count(old) == 1, f'hm_patch: anchor found {t.count(old)} times'
open(p, 'w').write(t.replace(old, new)); print('hm_patch: AU_H_GAP reads AU_YHAT_NM_DEM/au_w_qn_nm')

#!/usr/bin/env python3
"""dev_patch_cl_lmkt.py -- Tier D patch, programme A3 group CL, audit 3 A1 F3 (spec specs/a3/CL.md section F3).

The market-hours host diff(log(AU_L_MKT)) reads au_l_dy*diff(AU_Y_GAP): the change of the AGGREGATE output gap, which carries the
government's own output (hired through the non-market head count, not this host). Review row 3.1 (register 1.-1169) moved the hours TARGET
to the market gap (AU_YHAT_NM_DEM/au_w_qn_nm, inside AU_L_HAT); this leg was left on the aggregate gap. FR-BDF 2019 eq. 56 (p. 54, beta4
0.15) and FR-BDF 2026 eq. 30 (p. 42, beta4 0.13) load the change of the MARKET-BRANCHES value-added gap.

  CL_LMKT_FORM = agg (default) | unit | none
    agg   au_l_dy*diff(AU_YHAT_NM_DEM)              AU_YHAT_NM_DEM = au_w_qn_nm*(log AU_Q_NM - AU_QN_NM_L - AU_QADJ_NM) is the market gap's
                                                    CONTRIBUTION to the aggregate gap, so a market-only shock moves the leg exactly as before
                                                    and the government's own output drops out; per unit of the market gap the loading is
                                                    au_l_dy*au_w_qn_nm = 0.2314*0.583 = 0.135 (FR-BDF 0.13-0.15)
    unit  au_l_dy*diff(AU_YHAT_NM_DEM)/au_w_qn_nm   the market gap at the record loading 0.2314 per unit (1/0.583 = 1.72 x larger on market shocks)
    none  the record's text (null control of the harness)
Units: AU_Y_GAP and AU_YHAT_NM_DEM are both FRACTION class (log deviations); /au_w_qn_nm is a share, not a unit bridge.
No-shock path: AU_YHAT_NM_DEM's projection is not AU_Y_GAP's, so the variant's no-shock path moves; the dev tier differences against it.
The landing form changes employment.mod's host and re-runs the block (au_l_dy is HELD at 0.2314 by the SP.C1 v2 set rule; the
re-estimate on the new regressor is the block's own print). Usage (run_dev.sh DEV_PATCH): python3 dev_patch_cl_lmkt.py <joint.mod>"""
import os, sys

p = sys.argv[1]; t = open(p, encoding='utf-8').read()
form = os.environ.get('CL_LMKT_FORM', 'agg'); assert form in ('agg', 'unit', 'none'), 'CL_LMKT_FORM must be agg, unit or none'
anc = '+au_l_dy*diff(AU_Y_GAP)+'
assert t.count(anc) == 1, 'CL LMKT: the hours leg occurs %d times' % t.count(anc)
i = t.index(anc); ln = t[t.rfind('\n', 0, i) + 1:t.find('\n', i)]
assert ln.lstrip().startswith('diff(log(AU_L_MKT)) ='), 'CL LMKT: the anchor is not on the AU_L_MKT host line'
dem = 'AU_YHAT_NM_DEM =  au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM);'
assert t.count(dem) == 1, 'CL LMKT: AU_YHAT_NM_DEM is no longer the weighted market gap; re-read before using this patch'
assert t.count('au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-au_l_hat_rho*AU_YHAT_NM_DEM(-1))/au_w_qn_nm+au_n_rw*AU_RW_L(-1))') == 1, \
    'CL LMKT: the hours target is not on the market gap (row 3.1); the premise of this patch is gone'
new = {'agg': '+au_l_dy*diff(AU_YHAT_NM_DEM)+', 'unit': '+au_l_dy*diff(AU_YHAT_NM_DEM)/au_w_qn_nm+', 'none': anc}[form]
assert 'pe_' not in new
t = t.replace(anc, new)
open(p, 'w', encoding='utf-8').write(t)
print('CL LMKT patch (%s): %s -> %s' % (form, anc.strip('+'), new.strip('+')))

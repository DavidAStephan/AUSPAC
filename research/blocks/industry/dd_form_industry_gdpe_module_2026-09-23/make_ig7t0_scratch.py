#!/usr/bin/env python3
"""make_ig7t0_scratch.py -- ROW IG7-T0, DIAGNOSIS ONLY. One scratch copy ig7a.mod of the model of record (consumption_joint.mod is READ only).
IG7a: household LABOUR INCOME from the income account. The ported proxy
    AU_WT_H_REAL_GAP = rho*lag + 0.5*AU_Y_GAP(-1) + alpha_u*AU_U_GAP(-1)/100 + alpha_payg*AU_TAU_PAYG_GAP(-1) + res
is replaced by the FLOW: the real wage bill against its trend,
    AU_WT_H_REAL_GAP = log(AU_COE) - log(AU_PQ) - AU_NSTAR_L - AU_PROD_LAB - au_wt_flow_c + au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1) + res
(the PAYG tax leg kept: labour income is AFTER payroll-type taxes in the proxy's own definition). au_wt_flow_c is set by the driver so the
launch-window mean of the flow equals the proxy's (no launch jump). The residual stays for HISTORY only (0 on the projection).
"""
import pathlib, sys
MODEL = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin' / 'model'
src = (MODEL / 'consumption_joint.mod').read_text()
old = '\tAU_WT_H_REAL_GAP =  au_rho_wth*AU_WT_H_REAL_GAP(-1)+AU_Y_GAP(-1)*au_alpha_wth_y+au_alpha_wth_u*AU_U_GAP(-1)/100+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)+res_AU_WT_H;\n'
if src.count(old) != 1: sys.exit('make_ig7t0_scratch: AU_WT_H_REAL_GAP anchor')
new = '\tAU_WT_H_REAL_GAP =  au_ig7_on*(log(AU_COE)-log(AU_PQ)-AU_NSTAR_L-AU_PROD_LAB-au_wt_flow_c+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)) + (1-au_ig7_on)*(au_rho_wth*AU_WT_H_REAL_GAP(-1)+AU_Y_GAP(-1)*au_alpha_wth_y+au_alpha_wth_u*AU_U_GAP(-1)/100+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1))+res_AU_WT_H;\n'
s = src.replace(old, new)
for a, b in [('\nparameters\n', '\nparameters\n\tau_wt_flow_c\n\tau_ig7_on\n'), ('\nmodel;\n', '\nau_wt_flow_c = 0;\nau_ig7_on = 0;   // IG7-T0 SCRATCH: set by ig7t0_diag.m\nmodel;\n')]:
    if s.count(a) != 1: sys.exit('anchor ' + a)
    s = s.replace(a, b)
(MODEL / 'ig7a.mod').write_text(s); print('make_ig7t0_scratch: wrote ig7a.mod')

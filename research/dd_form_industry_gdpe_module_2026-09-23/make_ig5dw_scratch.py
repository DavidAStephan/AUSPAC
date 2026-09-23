#!/usr/bin/env python3
"""make_ig5dw_scratch.py -- DWELLING-SUPPLY-SHOCK REVIEW (register §1.-549/-550), DIAGNOSIS ONLY. Writes ONE scratch copy of the model of
record, dd_twin/model/ig5dw.mod (consumption_joint.mod is READ, never written). Deleted with its Dynare outputs after ig5dw_diag.m.

The copy carries a rent-consumption deviation AU_C_RDEV in GDP(E), behind two switches, so each option is measured on ONE model whose
no-shock path is the model of record's by construction (the control):
  au_rent_a = 1   option (a), the rent device in REFERENCE form: rent consumption moves with ownership-of-dwellings output,
                  (AU_Q_DW - AU_QDW_REF)/au_od_rent, AU_QDW_REF the no-shock OD path (set by the driver). PEER-A's cre = xrcre*kdw(-1)
                  with gdwt = xrgdwt*cre: OD output and rent share one driver. It measures DELIVERY only -- the no-shock consequences of
                  a rent host (the IG1A data row, a re-estimated non-rent host) are NOT in this form.
  au_rent_b = 1   option (b), the gap shock RE-CAST: only the residual-driven part of the dwelling gap, AU_DWS (the gap law's own AR on
                  its residual alone, the residual recovered from the law's terms: calibrateresiduals allows one residual per equation), is delivered as rent: AU_Q_DW*(1 - exp(-AU_DWS))/au_od_rent. A dwelling-investment shock is
                  untouched by (b) by construction.
  both 0          option (c), disclose and keep = the model of record.
au_od_rent = dw_c / s_crent_val: ownership-of-dwellings (+ real estate) VA per $ of rent (READ from the bridge; dw_cnr = 0 there).
Stated limits: the rent deviation carries no TLS and no import content (a rent $ is 0.81 OD, 0.14 market, ~0.04 imports + taxes in the
bridge), so the market residual receives the whole non-OD share; consumption's own host does not see it (no wealth or income feedback).
"""
import csv, pathlib, sys

REPO = pathlib.Path(__file__).resolve().parents[2]
MODEL = REPO / 'dd_twin' / 'model'
src = (MODEL / 'consumption_joint.mod').read_text()
B = {r[0]: float(r[1]) for r in csv.reader(open(REPO / 'data' / 'io_bridge_coefficients.csv')) if r and r[0] in ('dw_c', 's_crent_val', 'dw_cnr')}
assert B['dw_cnr'] == 0.0, 'the bridge now puts dwellings VA in non-rent consumption; au_od_rent = dw_c/s is no longer the rent content'


def once(t, old, new, what):
    n = t.count(old)
    if n != 1:
        sys.exit(f'make_ig5dw_scratch: anchor for {what} found {n} times')
    return t.replace(old, new)


s = once(src, '\tAU_YER =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_YER;\n',
         '\tAU_YER =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_YER + AU_C_RDEV;\n'
         "\n\t[name='AU_C_RDEV']\n\tAU_C_RDEV =  au_rent_a*(AU_Q_DW - AU_QDW_REF)/au_od_rent + au_rent_b*AU_Q_DW*(1 - exp(-AU_DWS))/au_od_rent;\n"
         "\n\t[name='AU_DWS']\n\tAU_DWS =  au_rho_dw*AU_DWS(-1) + (AU_YHAT_DW_GAP - au_rho_dw*AU_YHAT_DW_GAP(-1) - au_beta_dw_c*AU_YHAT_NM_DEM(-1));\n"
         "\n\t[name='AU_QDW_REF']\n\tAU_QDW_REF =  AU_QDW_REF(-1) + res_AU_QDW_REF;\n", 'AU_YER')
s = once(s, '\nvar\n', '\nvar\n\tAU_C_RDEV\n\tAU_DWS\n\tAU_QDW_REF\n', 'var')
s = once(s, '\nvarexo\n', '\nvarexo\n\tres_AU_QDW_REF\n', 'varexo')
s = once(s, '\nparameters\n', '\nparameters\n\tau_rent_a\n\tau_rent_b\n\tau_od_rent\n', 'parameters')
s = once(s, '\nmodel;\n', f"\nau_rent_a = 0;   // SCRATCH: set by ig5dw_diag.m\nau_rent_b = 0;\nau_od_rent = {B['dw_c'] / B['s_crent_val']:.12f};   // dw_c/s_crent_val, READ\nmodel;\n", 'model;')
(MODEL / 'ig5dw.mod').write_text(s)
print(f"make_ig5dw_scratch: wrote {MODEL / 'ig5dw.mod'} (au_od_rent = {B['dw_c'] / B['s_crent_val']:.6f})")

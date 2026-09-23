#!/usr/bin/env python3
"""make_ig2t0_scratch.py -- ROW IG2-T0 (WORKFLOW_IG2_ONWARD.md §3): DIAGNOSIS ONLY.

Writes two hand-edited SCRATCH copies of the joint model next to it (dd_twin/model/ig2t0a.mod, ig2t0b.mod).
The model of record, consumption_joint.mod, is READ, never written. Both copies make MARKET NON-MINING GVA the exact
LEVEL RESIDUAL of GDP(E) (P-8), so the statistical discrepancy is exogenous data (history = ABS, projection set by the driver):

  common   AU_SD            var -> varexo (its equation AU_SD = AU_Q_WEDGE - AU_TLS is removed: it is now an identity)
           AU_Q_NM          = AU_YER - AU_TLS - AU_SD - AU_Q_M - AU_Q_NMK - AU_Q_DW - AU_Q_AG
  (a)      AU_YHAT_NM_DEM   = au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM)          the DIRECT form: the gap IS the residual's
  (b)      AU_Q_NM_DEM_L    gains  - au_theta_e_nm*(AU_YHAT_NM_DEM(-1) - au_w_qn_nm*(log(AU_Q_NM(-1)) - AU_QN_NM_L(-1) - AU_QADJ_NM(-1)))
                            the accumulator's dynamics KEPT, error-corrected to the residual's gap at production's theta_E (0.10,
                            dynare/au_pac.mod:1369 -- typed HERE because this is a scratch copy; a build READS it)

On history both are exact: build_sector_layer.m defines AU_QADJ_NM = log(Q_NM data) - AU_QN_NM_L - AU_YHAT_NM_DEM/au_w_qn_nm and
AU_SD = GDP - sum GVA - TLS, so the residual equals the data and the EC term is zero. Anchors are asserted ONCE each.
"""
import pathlib, re, sys

MODEL = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin' / 'model'
src = (MODEL / 'consumption_joint.mod').read_text()


def once(text, old, new, what):
    n = text.count(old)
    if n != 1:
        sys.exit(f'make_ig2t0_scratch: anchor for {what} found {n} times (need exactly 1)')
    return text.replace(old, new)


def common(t):
    # AU_SD: var -> varexo (whole-line anchors: the name recurs as a prefix of AU_SD_GDP / AU_SD_N)
    t = once(t, '\n\tAU_SD\n\tAU_SD_GDP\n', '\n\tAU_SD_GDP\n', 'the AU_SD var declaration')
    t = once(t, '\nvarexo\n', '\nvarexo\n\tAU_SD\n', 'the varexo keyword')
    t = once(t, "\t[blockname='',name='AU_SD', type='longrun']\n\tAU_SD =  AU_Q_WEDGE - AU_TLS;\n", '',
             'the AU_SD equation')
    t = once(t, '\tAU_Q_NM =  exp(AU_QN_NM_L + AU_YHAT_NM_DEM/au_w_qn_nm + AU_QADJ_NM);\n',
             '\tAU_Q_NM =  AU_YER - AU_TLS - AU_SD - AU_Q_M - AU_Q_NMK - AU_Q_DW - AU_Q_AG;\n', 'the AU_Q_NM equation')
    return t


YHAT_OLD = '\tAU_YHAT_NM_DEM =  AU_Q_NM_DEM_L+au_yhat_nmdem_const-AU_QN_NM_L*au_w_qn_nm-AU_QNM_ABS*au_kappa_mqc+au_w_qn_nm*AU_EPS_Q;\n'
a = common(src)
a = once(a, YHAT_OLD, '\tAU_YHAT_NM_DEM =  au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM);\n', 'the AU_YHAT_NM_DEM equation (a)')

b = common(src)
ACC_TAIL = '-au_theta_dem*AU_YHAT_NM_DEM(-1)+AU_G_QNM*au_w_qn_nm/100;\n'
assert re.search(r'\tAU_Q_NM_DEM_L =  AU_Q_NM_DEM_L\(-1\)', b), 'accumulator equation not found'
b = once(b, ACC_TAIL, '-au_theta_dem*AU_YHAT_NM_DEM(-1)+AU_G_QNM*au_w_qn_nm/100'
         '-au_theta_e_nm*(AU_YHAT_NM_DEM(-1)-au_w_qn_nm*(log(AU_Q_NM(-1))-AU_QN_NM_L(-1)-AU_QADJ_NM(-1)));\n',
         'the accumulator tail (b)')
b = once(b, '\nparameters\n', '\nparameters\n\tau_theta_e_nm\n', 'the parameters keyword')
b = once(b, '\nmodel;\n', '\nau_theta_e_nm = 0.10;   // IG2-T0 SCRATCH: production theta_E (au_pac.mod:1369)\nmodel;\n', 'the model; keyword')

# ---- OPTION A (the principal's ruling on IG2-T0, §1.-538): potential by aggregation. Built on (a). A sector's CAPACITY is its own M1 level law
# with its gap term set to zero (mining without AU_QM_GAP, non-market without AU_YHAT_NMK_DEM, dwellings without AU_YHAT_DW_GAP, farm without
# AU_YHAT_AG_GAP); market capacity is the CES potential exp(AU_QN_NM_L + AU_QADJ_NM). TLS at potential = the actual TLS share (so with SD = 0 the
# output gap is log(sum GVA / sum capacity) in A2, exactly). Launch offsets are set by the driver (ig2t0_diag.m), never typed here.
CAP_M = 'exp(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND) + AU_QADJ_M)'
CAP_NMK = 'exp(AU_QN_NMK_L + AU_QADJ_NMK)'
CAP_DW = 'exp(au_kappa_qh*AU_KDW_L(-1) + (1-au_kappa_qh)*AU_ELS_L + AU_QADJ_DW)'
CAP_AG = 'exp(AU_ELS_L + AU_QADJ_AG)'
OTHERS = f'{CAP_M} - {CAP_NMK} - {CAP_DW} - {CAP_AG}'
YHAT_A = '\tAU_YHAT_NM_DEM =  au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM);\n'
# A1: ECB-MC's aggregate CES potential KEPT; market capacity = aggregate potential GVA less the other capacities (AU_QADJ_NM = launch offset)
c = once(a, YHAT_A, f'\tAU_YHAT_NM_DEM =  au_w_qn_nm*(log(AU_Q_NM) - log(exp(AU_YSTAR_L)*(1 - AU_TLS/AU_YER) - {OTHERS}) - AU_QADJ_NM);\n',
         'the AU_YHAT_NM_DEM equation (A1)')
# A2: market capacity KEPT as the CES FOC; aggregate potential BUILT UP from the five capacities and TLS at the actual share
YSTAR_OLD = re.search(r'\tAU_YSTAR_L =  AU_ELS_L\+au_ces_gamma_l\+[^\n]*;\n', a)
assert YSTAR_OLD and a.count(YSTAR_OLD.group(0)) == 1, 'AU_YSTAR_L equation not found once'
d = a.replace(YSTAR_OLD.group(0), f'\tAU_YSTAR_L =  au_ystar_adj + log(exp(AU_QN_NM_L + AU_QADJ_NM) + {CAP_M} + {CAP_NMK} + {CAP_DW} + {CAP_AG}) - log(1 - AU_TLS/AU_YER);\n')
d = once(d, '\nparameters\n', '\nparameters\n\tau_ystar_adj\n', 'the parameters keyword (A2)')
d = once(d, '\nmodel;\n', '\nau_ystar_adj = 0;   // IG2-T0 SCRATCH: launch offset, SET BY ig2t0_diag.m\nmodel;\n', 'the model; keyword (A2)')

for name, txt in (('ig2t0a', a), ('ig2t0b', b), ('ig2t0c', c), ('ig2t0d', d)):
    (MODEL / f'{name}.mod').write_text(txt)
    print(f'make_ig2t0_scratch: wrote {MODEL / name}.mod ({len(txt.splitlines())} lines)')

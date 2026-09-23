#!/usr/bin/env python3
"""make_ig5t0_scratch.py -- ROW IG5-T0 (T0-b), DIAGNOSIS ONLY. Scratch copies of the model of record (consumption_joint.mod is READ only):

  ig5c   control: the model of record, unchanged (the driver sets au_nsec = 0 on it: the exact u-gap under the aggregate host)
  ig5a   (A)(i)  MARKET HOST. The PAC host is AU_N_MKT; AU_N = AU_N_MKT + sum of the three heads is an identity (the old residual identity
                 is replaced, so the equation count is unchanged). The O-target is LABOUR-SUPPLY-CONSISTENT market employment,
                 log(exp(AU_NSTAR_L(-1)) - AU_N_M(-1) - AU_N_NMK(-1) - AU_N_AG(-1)) + au_emp_tar_mkt: trend employment at the NAIRU less the
                 employment the output-driven sectors take, so the long-run u-gap closes by construction and a sector's supply move crowds
                 market employment out only as fast as the host adjusts. The host's own growth lags read AU_N_MKT. Live legs unchanged in
                 form; the driver sets au_n_mkt_w = 1 (the host IS market) and au_nsec = 0.
  ig5b   (A)(ii) as ig5a, with the live output leg on the MARKET gap AU_YHAT_NM_DEM(-1)/au_w_qn_nm (P-8's residual) instead of AU_Y_GAP(-1).
Stated limits (Tier 0): the histories are the CONSTRUCTED sector series (IG5-D replaces them with ABS data); the h-vector and speeds are
the record's (the O-target's belief law is not re-estimated); the short-run leg au_n_ygap_sr keeps its coefficient.
"""
import pathlib, sys

REPO = pathlib.Path(__file__).resolve().parents[2]
MODEL = REPO / 'dd_twin' / 'model'
src = (MODEL / 'consumption_joint.mod').read_text()


def once(t, old, new, what):
    n = t.count(old)
    if n != 1:
        sys.exit(f'make_ig5t0_scratch: anchor for {what} found {n} times')
    return t.replace(old, new)


HOST = ('\tdiff(log(AU_N)) =  au_ecm_pac_n*(AU_N_TARGET(-1)-log(AU_N(-1)))+diff(log(AU_N(-1)))*au_n_pac_L1+')
HOSTM = ('\tdiff(log(AU_N_MKT)) =  au_ecm_pac_n*(AU_N_TARGET(-1)-log(AU_N_MKT(-1)))+diff(log(AU_N_MKT(-1)))*au_n_pac_L1+')
DLN1 = '\tAU_DLN_N1 =  diff(log(AU_N(-1)));\n'
DLN1M = '\tAU_DLN_N1 =  diff(log(AU_N_MKT(-1)));\n'
NO = '\tAU_N_O =  res_AU_N_O+au_emp_tar_const+au_emp_scale*AU_NSTAR_L(-1);\n'
NOM = '\tAU_N_O =  res_AU_N_O+au_emp_tar_mkt+au_emp_scale*log(exp(AU_NSTAR_L(-1))-AU_N_M(-1)-AU_N_NMK(-1)-AU_N_AG(-1));\n'
MKT = '\tAU_N_MKT =  AU_N - AU_N_M - AU_N_NMK - AU_N_AG;\n'
AGG = '\tAU_N =  AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG;\n'
LEG_Y = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y+au_n_rw*AU_RW_L(-1))'
LEG_M = 'au_nlive*au_n_mkt_w*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_n_hat_y+au_n_rw*AU_RW_L(-1))'

a = once(src, HOST, HOSTM, 'the host')
a = once(a, DLN1, DLN1M, 'AU_DLN_N1')
a = once(a, NO, NOM, 'AU_N_O')
a = once(a, MKT, AGG, 'AU_N_MKT -> AU_N identity')
a = once(a, '\nparameters\n', '\nparameters\n\tau_emp_tar_mkt\n', 'parameters')
a = once(a, '\nmodel;\n', '\nau_emp_tar_mkt = 0;   // IG5-T0 SCRATCH: set by ig5t0_diag.m from history\nmodel;\n', 'model;')
b = once(a, LEG_Y, LEG_M, 'the live output leg (ii)')
(MODEL / 'ig5c.mod').write_text(src)
(MODEL / 'ig5a.mod').write_text(a)
(MODEL / 'ig5b.mod').write_text(b)
print('make_ig5t0_scratch: wrote ig5c.mod, ig5a.mod, ig5b.mod in', MODEL)

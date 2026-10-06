#!/usr/bin/env python3
"""make_ig3t0_scratch.py -- ROW IG3-T0, DIAGNOSIS ONLY. Scratch copies of the landed IG2 model (consumption_joint.mod is READ, never written):

  all three   AU_QM_GAP gains `+ res_AU_QM_GAP` (a scratch MINING SUPPLY arm; the gap has no residual today)
  ig3t0c      control: nothing else
  ig3t0p      (P) production's form: AU_IV_L = (AU_IV_GAP + AU_IV_M + AU_IV_AG)*exp(AU_YSTAR_L)   (au_pac.mod ln_Q_E / yhat_dom)
  ig3t0e      (E) exact IO buffer: AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L) + (AU_Q_M  - au_xr_m *SUM mn_j*D_j)
                                                                      + (AU_Q_AG - au_xr_ag*SUM ag_j*D_j)
              -- a supply sector's output not taken by its IO content of ACTUAL final demand is inventory investment (P-7's last clause,
              PEER-A's stock-change buffers). mn_*/ag_* are the bridge's identity-closure rows (data/io_bridge_coefficients.csv, typed HERE
              because this is a scratch copy; a build READS them). au_xr_m / au_xr_ag are set by the driver so the buffer is 0 at launch.
"""
import csv, pathlib, sys

REPO = pathlib.Path(__file__).resolve().parents[2]
MODEL = REPO / 'dd_twin' / 'model'
src = (MODEL / 'consumption_joint.mod').read_text()
B = {r[0]: float(r[1]) for r in csv.reader(open(REPO / 'data' / 'io_bridge_coefficients.csv')) if r and r[0][:3] in ('mn_', 'ag_')}


def once(t, old, new, what):
    n = t.count(old)
    if n != 1: sys.exit(f'make_ig3t0_scratch: anchor for {what} found {n} times')
    return t.replace(old, new)


base = once(src, '\tAU_QM_GAP =  au_rho_qm*AU_QM_GAP(-1)+au_psi_qm*(AU_PCOM_L-AU_PCOM_BAR)+au_psi_qm_wd*AU_YHAT_US(-1)/100;\n',
            '\tAU_QM_GAP =  au_rho_qm*AU_QM_GAP(-1)+au_psi_qm*(AU_PCOM_L-AU_PCOM_BAR)+au_psi_qm_wd*AU_YHAT_US(-1)/100+res_AU_QM_GAP;\n', 'AU_QM_GAP')
base = once(base, '\nvarexo\n', '\nvarexo\n\tres_AU_QM_GAP\n', 'varexo')
IVL = '\tAU_IV_L =  AU_IV_GAP*exp(AU_YSTAR_L);\n'
p = once(base, IVL, '\tAU_IV_L =  (AU_IV_GAP+AU_IV_M+AU_IV_AG)*exp(AU_YSTAR_L);\n', 'AU_IV_L (P)')


def content(pre):
    return (f"{B[pre+'c']:.6f}*AU_HH_COR + {B[pre+'ibx']:.6f}*AU_IB + {B[pre+'ih_io']:.6f}*AU_IH + {B[pre+'g']:.6f}*AU_G"
            f" + {B[pre+'gi_io']:.6f}*AU_IG + {B[pre+'x']:.6f}*AU_X")


e = once(base, IVL, f'\tAU_IV_L =  AU_IV_GAP*exp(AU_YSTAR_L) + (AU_Q_M - au_xr_m*({content("mn_")})) + (AU_Q_AG - au_xr_ag*({content("ag_")}));\n', 'AU_IV_L (E)')
e = once(e, '\nparameters\n', '\nparameters\n\tau_xr_m\n\tau_xr_ag\n', 'parameters')
e = once(e, '\nmodel;\n', '\nau_xr_m = 1;   // IG3-T0 SCRATCH: SET BY ig3t0_diag.m (buffer 0 at launch)\nau_xr_ag = 1;\nmodel;\n', 'model;')
# (R) E-ref: the ratio is a PATH. In the scratch copy it is an endogenous random walk carried by a new residual, so the driver can set any path
# on the projection (the history is zero-filled; only the projection is read). au_chi_buf switches the buffer off for the reference solve.
r = once(base, IVL, f'\tAU_IV_L =  AU_IV_GAP*exp(AU_YSTAR_L) + au_chi_buf*((AU_Q_M - AU_XR_M*({content("mn_")})) + (AU_Q_AG - AU_XR_AG*({content("ag_")})));\n'
         '\n\t[name=\'AU_XR_M\']\n\tAU_XR_M =  AU_XR_M(-1) + res_AU_XR_M;\n\n\t[name=\'AU_XR_AG\']\n\tAU_XR_AG =  AU_XR_AG(-1) + res_AU_XR_AG;\n', 'AU_IV_L (R)')
r = once(r, '\nvar\n', '\nvar\n\tAU_XR_M\n\tAU_XR_AG\n', 'var (R)')
r = once(r, '\nvarexo\n', '\nvarexo\n\tres_AU_XR_M\n\tres_AU_XR_AG\n', 'varexo (R)')
r = once(r, '\nparameters\n', '\nparameters\n\tau_chi_buf\n', 'parameters (R)')
r = once(r, '\nmodel;\n', '\nau_chi_buf = 0;   // IG3-T0 SCRATCH: 0 = the reference solve, 1 = the buffer on (set by ig3t0_ref_diag.m)\nmodel;\n', 'model; (R)')
# (X) the ruled closure (§1.-544): E-ref + EXPORTS ABSORB MINING CAPACITY. (i) the export target's capacity leg gains au_x_cap_load (set by the
# driver from the bridge so resource exports deliver new mining VA in full in the long run); (ii) AU_XRC, the RESOURCE-DRIVEN component of log
# exports, runs the export host's own linear dynamics on the resource drivers measured against their no-shock paths (AU_CAP_REF, AU_QMG_REF), so
# it is 0 on the no-shock path; the mining content of exports is then mn_x*X + (mn_xres - mn_x)*X*AU_XRC; (iii) the E-ref ratio paths.
CAPX = 'AU_QNM_CYC+AU_QM_TREND+au_x_qm_leff*(AU_ELS_L-AU_QM_TREND)'
x = once(base, f'au_w_x_res*({CAPX})', 'au_w_x_res*(au_x_cap_load*AU_QNM_CYC+AU_QM_TREND+au_x_qm_leff*(AU_ELS_L-AU_QM_TREND))', 'the export target capacity leg (X): lambda on the mining-specific CYCLE only, the trend legs keep unit weight (homogeneity)')
cm = content("mn_") + f" + {B['mn_xres'] - B['mn_x']:.6f}*AU_X*AU_XRC"
x = once(x, IVL, f'\tAU_IV_L =  AU_IV_GAP*exp(AU_YSTAR_L) + au_chi_buf*((AU_Q_M - AU_XR_M*({cm})) + (AU_Q_AG - AU_XR_AG*({content("ag_")})));\n'
         '\n\t[name=\'AU_XR_M\']\n\tAU_XR_M =  AU_XR_M(-1) + res_AU_XR_M;\n\n\t[name=\'AU_XR_AG\']\n\tAU_XR_AG =  AU_XR_AG(-1) + res_AU_XR_AG;\n'
         '\n\t[name=\'AU_CAP_REF\']\n\tAU_CAP_REF =  AU_CAP_REF(-1) + res_AU_CAP_REF;\n\n\t[name=\'AU_QMG_REF\']\n\tAU_QMG_REF =  AU_QMG_REF(-1) + res_AU_QMG_REF;\n'
         f'\n\t[name=\'AU_XRC\']\n\tAU_XRC =  AU_XRC(-1) + au_ecm_pac_x*(au_w_x_res*((au_x_cap_load*AU_QNM_CYC(-1)+AU_QM_TREND(-1)+au_x_qm_leff*(AU_ELS_L(-1)-AU_QM_TREND(-1))) - AU_CAP_REF(-1)) - AU_XRC(-1)) + au_x_pac_L1*(AU_XRC(-1) - AU_XRC(-2)) + au_x_qm_sr*(diff(AU_QM_GAP) - diff(AU_QMG_REF));\n', 'AU_IV_L (X)')
x = once(x, '\nvar\n', '\nvar\n\tAU_XR_M\n\tAU_XR_AG\n\tAU_CAP_REF\n\tAU_QMG_REF\n\tAU_XRC\n', 'var (X)')
x = once(x, '\nvarexo\n', '\nvarexo\n\tres_AU_XR_M\n\tres_AU_XR_AG\n\tres_AU_CAP_REF\n\tres_AU_QMG_REF\n', 'varexo (X)')
x = once(x, '\nparameters\n', '\nparameters\n\tau_chi_buf\n\tau_x_cap_load\n', 'parameters (X)')
x = once(x, '\nmodel;\n', '\nau_chi_buf = 0;   // IG3-T0 SCRATCH: set by ig3t0_x_diag.m\nau_x_cap_load = 1;   // IG3-T0 SCRATCH: set by ig3t0_x_diag.m from the bridge\nmodel;\n', 'model; (X)')
for name, txt in (('ig3t0c', base), ('ig3t0p', p), ('ig3t0e', e), ('ig3t0r', r), ('ig3t0x', x)):
    (MODEL / f'{name}.mod').write_text(txt); print('make_ig3t0_scratch: wrote', name)

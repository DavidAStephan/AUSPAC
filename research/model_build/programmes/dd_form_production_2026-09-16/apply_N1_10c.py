#!/usr/bin/env python3
"""apply_N1_10c.py -- ROW N1.10c: the resource-export USE identity gains the effective-labour leg ROW N1.2 gave the export TARGET.

MEASURED (research/model_build/dd_twin_port/lean/ROW_N1.10.md §5): the demand accumulator AU_Q_NM_DEM_L is homogeneous -- its legs sum to au_w_qn_nm = 0.583 --
ONLY if every use-side term cumulates to the full supply expansion. AU_X_RES_USE reads eta_xm*diff(AU_QNM_CYC), the CAPITAL leg of mining
capacity alone, while ROW N1.2 made the resource-export target read capacity = AU_QNM_CYC + AU_QM_TREND + (1-kappa_qk_m)*(AU_ELS_L - AU_QM_TREND).
So after a +1 % supply expansion the use term cumulates +0.51 % for a +1 % rise in resource exports, and the accumulator over-states
non-mining demand by w_x*w_x_res*(m_xoth - m_xres)*0.49 = 0.25*0.5158*0.4695*0.49 = +0.0297 pp -- against a MEASURED parked
AU_YHAT_NM_DEM of +0.028..0.030 pp in all three regimes. R0/HY ignore it; MCE's live employment target amplifies it into a parked
u-gap, policy rate, user cost and a -0.15 % investment target.
The leg: + au_eta_xm*au_xres_leff*(diff(AU_ELS_L) - diff(AU_QM_TREND)),  au_xres_leff = 1 - kappa_qk_m (READ). ZERO on the bgp baseline
(both drift at the same rate); in HISTORY AU_QM_TREND's slope is g_qm/100 (build_dbase.m:949), so the dbase builds the same term and
the identity's history stays exact (Check H). ⚠ This CHANGES THE HISTORY of AU_X_RES_USE and everything that cumulates it
(AU_IAD, AU_Q_NM_DEM_L, AU_YHAT_NM_DEM) -- which is why it is its own row and not part of N1.10.
Files: dd_twin/data/build_dbase.m, dd_twin/blocks/supply.mod, dd_twin/blocks/supply.m. --root REQUIRED. DRY RUN unless --apply.
"""
import os, sys
if '--root' not in sys.argv:
    sys.exit('apply_N1_10c.py: --root <repo root> is required')
ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1]); APPLY = '--apply' in sys.argv
assert os.path.isfile(os.path.join(ROOT, 'dd_twin', 'model', 'consumption_joint.mod')), 'not a repo root: %s' % ROOT
EDITS = [
  ('dd_twin/data/build_dbase.m',
   "        XRES(t) = m5.eta_xm*fin(dQNMC(t)) + m5.b_xres*sg/100 ...\n",
   "        % ROW N1.10c: the effective-labour leg of mining capacity (ROW N1.2's target leg, on the USE side). AU_QM_TREND's history slope is g_qm/100 (:949).\n"
   "        XRES(t) = m5.eta_xm*fin(dQNMC(t)) + m5.eta_xm*(1 - kappa_qk_m)*fin(dELS(t) - g_qm/100) + m5.b_xres*sg/100 ...\n"),
  ('dd_twin/blocks/supply.mod', "varexo\nAU_IB_M\n",
   "varexo\nAU_QM_TREND   // ROW N1.10c: the mining trend (exogenous), foreign read -- the use identity's labour leg de-trends against it\nAU_IB_M\n"),
  ('dd_twin/blocks/supply.mod', "au_chi_csup au_eta_xm au_b_xres au_chi_xsup au_chi_xdd au_mn_xres_c\n",
   "au_chi_csup au_eta_xm au_b_xres au_chi_xsup au_chi_xdd au_mn_xres_c\nau_xres_leff   // ROW N1.10c: 1 - kappa_qk_m, READ in supply.m\n"),
  ('dd_twin/blocks/supply.mod', "au_chi_csup = 1; au_eta_xm = 1; au_b_xres = 0; au_chi_xsup = 1; au_chi_xdd = 1;",
   "au_chi_csup = 1; au_eta_xm = 1; au_b_xres = 0; au_chi_xsup = 1; au_chi_xdd = 1;\nau_xres_leff = 0.49;   % ROW N1.10c placeholder -- supply.m SETS it to 1 - kappa_qk_m"),
  ('dd_twin/blocks/supply.mod',
   "  AU_X_RES_USE = au_eta_xm*diff(AU_QNM_CYC) + au_b_xres*AU_S_GAP/100\n",
   "  // ROW N1.10c: + the effective-labour leg of mining capacity, so the USE side cumulates what ROW N1.2's TARGET leg delivers.\n"
   "  AU_X_RES_USE = au_eta_xm*diff(AU_QNM_CYC) + au_eta_xm*au_xres_leff*(diff(AU_ELS_L) - diff(AU_QM_TREND)) + au_b_xres*AU_S_GAP/100\n"),
  ('dd_twin/blocks/supply.m', "set_param_value('au_kappa_qh', pprod('kappa_qh'));\n",
   "set_param_value('au_kappa_qh', pprod('kappa_qh'));\nset_param_value('au_xres_leff', 1 - pprod('kappa_qk_m'));   % ROW N1.10c: READ, never typed\n"),
]
touched = {}
for rel, old, new in EDITS:
    p = os.path.join(ROOT, rel); s = touched.get(p) or open(p, encoding='utf-8').read(); n = s.count(old)
    assert n == 1, '%s: anchor found %d times, expected exactly once: %r' % (rel, n, old[:90]); touched[p] = s.replace(old, new)
print('[%s] %d anchors across %d files%s' % ('APPLY' if APPLY else 'DRY RUN', len(EDITS), len(touched), '' if APPLY else ' -- nothing written'))
if APPLY:
    for p, s in touched.items(): open(p, 'w', encoding='utf-8').write(s)
    print('APPLIED')

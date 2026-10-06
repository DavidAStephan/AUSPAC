#!/usr/bin/env python3
"""apply_N1_10.py -- ROW N1.10: a PERMANENT DOMESTIC SUPPLY EXPANSION SCALES THE WHOLE ECONOMY AT UNCHANGED RELATIVE PRICES.
Two legs, both measured first in R0 with post-compile switches (dd_twin/probes/r0_supply_diag.m, 22 s a run):

  eps_eff_bar +1 %, R0, Q200         GDP     C       X      KB_NM   Y_GAP pp   H_GAP pp   walls failing
  status quo (L106A)                +0.847  +0.866  +0.511  +1.119   -0.158     -0.198     9
  leg A only                        +0.961  +0.925  +0.995  +1.022   -0.030     -0.038     1  (consumption)
  legs A + B                        +0.977  +0.982  +0.995  +1.010   -0.012     -0.015     0

LEG A -- dd_twin/blocks/exports.mod/.m. The export target's NON-RESOURCE slice gains the effective-labour leg ROW N1.2 gave the
  resource slice:  + au_x_nr_leff*(AU_ELS_L - AU_QM_TREND),  au_x_nr_leff = 1 - w_x_res  (READ from production, never typed).
  WHY. The twin's GDP is an expenditure identity and R66 (register §1.-453) rules the trade closure PPP -- the RER is stationary. With the
  non-resource slice anchored on WORLD demand alone, a 1 % larger economy exports +0.51 %, the shortfall costs GDP one-for-one, the output
  gap PARKS at -0.16 pp in every regime, and the parked gap then feeds the corporate-tax gap (capital overbuild, N1.7), the hours gap
  (N1.8) and consumption (N1.9). The RER route was measured at §1.-453 and FAILS the walls (imports +0.47). At an unchanged real exchange
  rate a 1 % larger economy can only place 1 % more output if its export capacity scales with it -- the small-open-economy price-taker
  long run. World demand keeps its elasticity (au_x_wdr_eff is untouched); AU_ELS_L - AU_QM_TREND is CONSTANT on the bgp baseline, so
  baseline export growth is unchanged and only a supply LEVEL shock moves it. The OLS constant re-estimates in the block.
LEG B -- dd_twin/blocks/consumption.mod/.m. The income base's foreign-owned mining slice reads mining capacity RELATIVE to economy-wide
  effective labour:  AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch),  au_ypot_qk = kappa_qk_m (READ).
  WHY. AU_QNM_CYC is mining capital against a FIXED exogenous trend, so after a permanent economy-wide expansion it sits +kappa_qk_m %
  "above trend" for ever and the leakage term reads a permanent mining boom that is not one (mining grew in proportion). Measured cost:
  AU_HH_YPOT +0.943 instead of +0.990. The launch constant is READ from the dbase (the au_wb_l_launch idiom), so the term is 0 at launch.
Files: blocks/exports.mod, exports.m, consumption.mod, consumption.m. Anchors asserted EXACTLY ONCE. --root REQUIRED. DRY RUN unless --apply.
"""
import os, sys
if '--root' not in sys.argv:
    sys.exit('apply_N1_10.py: --root <repo root> is required')
ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
APPLY = '--apply' in sys.argv
assert os.path.isfile(os.path.join(ROOT, 'dd_twin', 'model', 'consumption_joint.mod')), 'not a repo root: %s' % ROOT

EDITS = [
  # ---------------- LEG A: exports ----------------
  ('dd_twin/blocks/exports.mod', "au_x_qm_leff   // ROW N1.2: 1 - kappa_qk_m, READ in exports.m\n",
   "au_x_qm_leff   // ROW N1.2: 1 - kappa_qk_m, READ in exports.m\n"
   "au_x_nr_leff   // ROW N1.10: 1 - w_x_res, the NON-RESOURCE slice's effective-labour leg, READ in exports.m\n"),
  ('dd_twin/blocks/exports.mod',
   "           + au_w_x_res*(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND))\n",
   "           + au_w_x_res*(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND))\n"
   "           // ROW N1.10: the NON-RESOURCE slice scales with domestic effective labour supply too. Under R66's PPP closure the RER is\n"
   "           // stationary, so a 1 % larger economy places 1 % more output only if export capacity scales with it; world demand keeps\n"
   "           // its own elasticity (au_x_wdr_eff). CONSTANT on the bgp baseline, exactly as N1.2's leg above.\n"
   "           + au_x_nr_leff*(AU_ELS_L - AU_QM_TREND)\n"),
  ('dd_twin/blocks/exports.m',
   "assert(abs(M_.params(strcmp(M_.param_names, 'au_x_qm_leff')) - (1 - pprod('kappa_qk_m'))) < 1e-12, 'exports ROW N1.2: au_x_qm_leff not set');\n",
   "assert(abs(M_.params(strcmp(M_.param_names, 'au_x_qm_leff')) - (1 - pprod('kappa_qk_m'))) < 1e-12, 'exports ROW N1.2: au_x_qm_leff not set');\n"
   "M_.params(strcmp(M_.param_names, 'au_x_nr_leff')) = 1 - pprod('w_x_res');   % ROW N1.10: READ, never typed\n"
   "assert(abs(M_.params(strcmp(M_.param_names, 'au_x_nr_leff')) - (1 - pprod('w_x_res'))) < 1e-12, 'exports ROW N1.10: au_x_nr_leff not set');\n"),
  ('dd_twin/blocks/exports.m',
   "fprintf(fid, '  %-24s = %+.10f   <- 1 - kappa_qk_m, the effective-labour leg of ln_QN_m (ROW N1.2, au_pac.mod:2456)\\n', 'au_x_qm_leff', pval('au_x_qm_leff'));   % Check V tag (L100A)\n",
   "fprintf(fid, '  %-24s = %+.10f   <- 1 - kappa_qk_m, the effective-labour leg of ln_QN_m (ROW N1.2, au_pac.mod:2456)\\n', 'au_x_qm_leff', pval('au_x_qm_leff'));   % Check V tag (L100A)\n"
   "fprintf(fid, '  %-24s = %+.10f   <- 1 - w_x_res, the NON-RESOURCE slice''s effective-labour leg (ROW N1.10)\\n', 'au_x_nr_leff', pval('au_x_nr_leff'));   % Check V tag\n"),
  # ---------------- LEG B: consumption income base ----------------
  ('dd_twin/blocks/consumption.mod', "AU_QNM_CYC\nAU_HH_DIR\n",
   "AU_QNM_CYC\nAU_ELS_L      // ROW N1.10: effective labour supply (supply.mod), foreign read\nAU_QM_TREND   // ROW N1.10: the mining trend (exogenous), foreign read\nAU_HH_DIR\n"),
  ('dd_twin/blocks/consumption.mod', "\nphi_fo_w_qn_m\n",
   "\nphi_fo_w_qn_m\nau_ypot_qk          // ROW N1.10: kappa_qk_m, the capital share of mining capacity (READ in consumption.m)\nau_elsqmt_launch    // ROW N1.10: launch value of AU_ELS_L - AU_QM_TREND (READ from the dbase; the au_wb_l_launch idiom)\n"),
  ('dd_twin/blocks/consumption.mod',
   "au_wb_l_launch = 0;   % placeholder",
   "au_ypot_qk = 0.51;  au_elsqmt_launch = 0;   % ROW N1.10 placeholders -- consumption.m SETS both\nau_wb_l_launch = 0;   % placeholder"),
  ('dd_twin/blocks/consumption.mod',
   "  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*AU_QNM_CYC) - w_nm_g*AU_G;\n",
   "  // ROW N1.10: the slice reads mining capacity RELATIVE to economy-wide effective labour. AU_QNM_CYC is mining CAPITAL against a fixed\n"
   "  // exogenous trend, so after a PERMANENT economy-wide expansion it sits +kappa_qk_m % above trend for ever and the bare term reads a\n"
   "  // mining boom that is not one. The subtracted term is 0 at launch (au_elsqmt_launch READ from the dbase) and constant on the bgp baseline.\n"
   "  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*(AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch))) - w_nm_g*AU_G;\n"),
  ('dd_twin/blocks/consumption.m',
   "dbase.AU_HH_YPOT = dseries(exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*dbase.AU_QNM_CYC.data) - port.w_nm_g*dbase.AU_G.data, dbase.dates(1), 'AU_HH_YPOT');\n",
   "% ROW N1.10: the mining slice relative to economy-wide effective labour. Both constants READ: kappa_qk_m from production, the launch value from the dbase.\n"
   "port.au_ypot_qk = pprod('kappa_qk_m');\n"
   "elsqmt_raw = dbase.AU_ELS_L.data - dbase.AU_QM_TREND.data;\n"
   "port.au_elsqmt_launch = elsqmt_raw(find(isfinite(elsqmt_raw), 1, 'last'));\n"
   "assert(isfinite(port.au_elsqmt_launch), 'ROW N1.10: no finite launch value for AU_ELS_L - AU_QM_TREND');\n"
   "qrel = dbase.AU_QNM_CYC.data - port.au_ypot_qk*(elsqmt_raw - port.au_elsqmt_launch);\n"
   "dbase.AU_HH_YPOT = dseries(exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*qrel) - port.w_nm_g*dbase.AU_G.data, dbase.dates(1), 'AU_HH_YPOT');\n"),
]
touched = {}
for rel, old, new in EDITS:
    p = os.path.join(ROOT, rel)
    s = touched.get(p) or open(p, encoding='utf-8').read()
    n = s.count(old)
    assert n == 1, '%s: anchor found %d times, expected exactly once: %r' % (rel, n, old[:90])
    touched[p] = s.replace(old, new)
print('[%s] %d anchors across %d files%s' % ('APPLY' if APPLY else 'DRY RUN', len(EDITS), len(touched), '' if APPLY else ' -- nothing written'))
if APPLY:
    for p, s in touched.items():
        open(p, 'w', encoding='utf-8').write(s)
    print('APPLIED')

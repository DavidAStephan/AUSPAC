#!/usr/bin/env python3
"""apply_N1_2.py -- ROW N1.2 (research/model_build/dd_twin_port/lean/ROW_N1.1.md SMOKE 1 cause 1): the mining-capacity slice of the export target gains production's
effective-labour leg.

Production's resource-export slice reads ln_QN_m = kappa_qk_m*(time-to-build K_m lags) + (1-kappa_qk_m)*(ln_Leff_cyc + ln_pot_trend)
(au_pac.mod:2456), so resource exports scale with labour supply. The twin's AU_X_O read AU_QNM_CYC + AU_QM_TREND -- the capital leg plus
an exogenous trend -- so a permanent labour-supply shock moved only the kappa share (measured: exports +0.263 = 0.516 x 0.51).
The port adds (1-kappa_qk_m)*(AU_ELS_L - AU_QM_TREND): under twin_baseline's 'bgp' qm_trend_mode AU_QM_TREND is extrapolated at exactly
AU_ELS_L's own drift (g_EFF + g_LSUP), so the difference is CONSTANT on the baseline (no BGP drift) and moves one-for-one with effective
labour supply. kappa_qk_m READ from dynare/aux/model_object.json in exports.m, never typed. The OLS constant au_exp_tar_const is
re-estimated in the block (a generated-.mod form edit would keep the old constant -- §1.-453's INVALID-test finding).
⚠ A first form carried a new state AU_LEFF_DD = AU_LEFF_DD(-1) + diff(AU_ELS_L) - AU_G_ELS/100: the backward simulation's Newton failed
  (errorcode 4, first forward quarter) on every level-shock arm, and Dynare 7.0's error reporter then called an absent routine, masking it.
  The state-free difference above solves on every arm (smoke).
Files: dd_twin/blocks/exports.mod, dd_twin/blocks/exports.m. Anchors asserted EXACTLY ONCE. --root REQUIRED. DRY RUN unless --apply.
"""
import os
import sys

if '--root' not in sys.argv:
    sys.exit('apply_N1_2.py: --root <repo root> is required')
ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
APPLY = '--apply' in sys.argv
assert os.path.isfile(os.path.join(ROOT, 'dd_twin', 'model', 'consumption_joint.mod')), 'not a repo root: %s' % ROOT

EDITS = [
    ('dd_twin/blocks/exports.mod', "varexo\nAU_WDR_L\n", "varexo\nAU_ELS_L   // ROW N1.2: effective labour supply (supply.mod), foreign read\nAU_WDR_L\n"),
    ('dd_twin/blocks/exports.mod', "parameters\n", "parameters\nau_x_qm_leff   // ROW N1.2: 1 - kappa_qk_m, READ in exports.m\n"),
    ('dd_twin/blocks/exports.mod',
     "           + au_w_x_res*(AU_QNM_CYC + AU_QM_TREND)\n",
     "           + au_w_x_res*(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND))\n"
     "           // ROW N1.2: production's (1-kappa_qk_m)*ln_Leff_cyc leg of ln_QN_m (au_pac.mod:2456). AU_ELS_L - AU_QM_TREND is constant on the\n"
     "           // bgp baseline (both drift at g_EFF + g_LSUP) and moves one-for-one with effective labour supply.\n"),
    ('dd_twin/blocks/exports.m',
     "& isfinite(dbase.AU_QNM_CYC.data) & isfinite(dbase.AU_QM_TREND.data) ...",
     "& isfinite(dbase.AU_QNM_CYC.data) & isfinite(dbase.AU_QM_TREND.data) & isfinite(dbase.AU_ELS_L.data) ...   % ROW N1.2"),
    ('dd_twin/blocks/exports.m',
     "pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;\n",
     "pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;\n"
     "M_.params(strcmp(M_.param_names, 'au_x_qm_leff')) = 1 - pprod('kappa_qk_m');   % ROW N1.2: READ, never typed (au_pac.mod:2456's (1-kappa_qk_m))\n"
     "assert(abs(M_.params(strcmp(M_.param_names, 'au_x_qm_leff')) - (1 - pprod('kappa_qk_m'))) < 1e-12, 'exports ROW N1.2: au_x_qm_leff not set');\n"),
    ('dd_twin/blocks/exports.m',
     "fprintf(fid, '=== PORTED (READ from dynare/aux/model_object.json — never typed) ====\\n');\n",
     "fprintf(fid, '=== PORTED (READ from dynare/aux/model_object.json — never typed) ====\\n');\n"
     "fprintf(fid, '  %-24s = %+.10f   <- 1 - kappa_qk_m, the effective-labour leg of ln_QN_m (ROW N1.2, au_pac.mod:2456)\\n', 'au_x_qm_leff', pval('au_x_qm_leff'));   % Check V tag (L100A)\n"),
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

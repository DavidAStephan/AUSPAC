#!/usr/bin/env python3
"""apply_N1_1.py -- ROW N1.1 (research/model_build/dd_twin_port/lean/ROW_N1.1.md; principal ruling R66, register §1.-453): GDP as production builds it.

  AU_Y_GAP := au_w_qn_m*AU_QM_GAP + AU_YHAT_NM_DEM + AU_YHAT_NMK_DEM + bc_w_qn_dw*AU_YHAT_DW_GAP + AU_IV_GAP + au_w_qn_ag*AU_YHAT_AG_GAP
              + res_AU_Y_GAP
      production's yhat_au = ln_Q - ln_QN (au_pac.mod:2275) with ln_Q (:2552) and ln_QN the same VA-weighted sector sums: every sector
      potential cancels, so the gap IS the weighted sum of the six sector gaps (no level constant, no normalisation).
  AU_Q_L   := AU_YSTAR_L + AU_Y_GAP     GDP as production scores it (make_shock_csvs.m:114 gdp_pct = 100*ln_Q), in the twin's potential.
  AU_YER stays the report-side expenditure identity.

⚠ `bc_w_qn_dw` is the belief core's copy of production's w_qn_dw (0.0928): the identities folder carries no parameter file, and this is
  the only declaration of that weight in the joint model (register §1.-453 mapping). Disclosed, not hidden.
⚠ CONTAINED VARIANT D2 (ROW_N1.1.md): AU_Y_GAP's HISTORY stays the data-based expenditure gap; res_AU_Y_GAP absorbs the difference on
  history and is zero forward. The history port re-estimates every block reading AU_Y_GAP and is a later row.

Files: dd_twin/simulation/identities/model.inc, endogenous.inc; dd_twin/data/build_dbase.m (AU_Q_L history);
       dd_twin/parity/shock_legs.m (gdp_pct object); dd_twin/probes/lr_probe.m (GDP wall on AU_Q_L; AU_YER reported).
⚠ NO SQUARE BRACKETS may appear on an equation line of a .inc, comments included: aggregate()'s isequationtag (Dynare 7.0 aggregate.m:327)
  treats ANY line matching \[.*\] as a tag ('An equation tag must be followed by an equation'). A first diagnosis blamed semicolons -- wrong, measured.
Every anchor asserted EXACTLY ONCE. --root is REQUIRED (feedback_apply_script_clone_path). DRY RUN unless --apply.
"""
import os
import sys

if '--root' not in sys.argv:
    sys.exit('apply_N1_1.py: --root <repo root> is required (a __file__-resolved script once edited the real tree from a smoke)')
ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
APPLY = '--apply' in sys.argv
assert os.path.isfile(os.path.join(ROOT, 'dd_twin', 'model', 'consumption_joint.mod')), 'not a repo root: %s' % ROOT

EDITS = [
    ('dd_twin/simulation/identities/model.inc',
     "AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;",
     "AU_Y_GAP = au_w_qn_m*AU_QM_GAP + AU_YHAT_NM_DEM + AU_YHAT_NMK_DEM + bc_w_qn_dw*AU_YHAT_DW_GAP + AU_IV_GAP + au_w_qn_ag*AU_YHAT_AG_GAP + res_AU_Y_GAP;"
     "   // ROW N1.1 (R66, §1.-453): production's yhat_au = ln_Q - ln_QN (au_pac.mod:2275/2552) -- the VA-weighted sum of the six sector gaps, "
     "bc_w_qn_dw = production's w_qn_dw (the joint model's only declaration of it). superseded form: AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP\n\n"
     "[name='AU_Q_L', type='longrun']\n"
     "AU_Q_L = AU_YSTAR_L + AU_Y_GAP;   // ROW N1.1: GDP as production scores it (ln_Q = ln_QN + yhat_au, make_shock_csvs.m:114), in the twin's own potential"),
    ('dd_twin/simulation/identities/endogenous.inc', "\tAU_Y_GAP\n", "\tAU_Y_GAP\n\tAU_Q_L\n"),
    ('dd_twin/data/build_dbase.m',
     "\ndbase.save(fullfile(root, 'dbase'), 'mat');\n",
     "\n% ROW N1.1 (R66, §1.-453): GDP in production's form, AU_Q_L = AU_YSTAR_L + AU_Y_GAP. On history AU_Y_GAP is still the data-based\n"
     "% expenditure gap (contained variant D2), so AU_Q_L's history is log(AU_YER) exactly; the model's forward gap is the sector-gap sum.\n"
     "dbase.AU_Q_L = dseries(dbase.AU_YSTAR_L.data + dbase.AU_Y_GAP.data, dbase.dates(1), 'AU_Q_L');\n"
     "dbase.save(fullfile(root, 'dbase'), 'mat');\n"),
    ('dd_twin/parity/shock_legs.m',
     " 'gdp_pct',                        'AU_YER',            @(a,b) dl(a,b,'AU_YER')",
     " 'gdp_pct',                        'AU_Q_L',            @(a,b) 100*(a.AU_Q_L(rs).data - b.AU_Q_L(rs).data)   % ROW N1.1: production's ln_Q (R66); [superseded] AU_YER expenditure identity"),
    ('dd_twin/probes/lr_probe.m', "VARS = {'AU_YER',", "VARS = {'AU_Q_L','AU_YER',"),
    ('dd_twin/probes/lr_probe.m', "  case {'AU_YSTAR_L','AU_Q_NMK_L','AU_QN_G_L'}", "  case {'AU_YSTAR_L','AU_Q_NMK_L','AU_QN_G_L','AU_Q_L'}"),
    ('dd_twin/probes/lr_probe.m',
     "Q  = {'AU_YSTAR_L','AU_YER','AU_N',",
     "% ROW N1.1 (R66): the GDP wall is production's ln_Q (AU_Q_L); the expenditure identity AU_YER is REPORTED.\n"
     "Q  = {'AU_YSTAR_L','AU_Q_L','AU_N',"),
    ('dd_twin/probes/lr_probe.m', "RPT = {'AU_QN_G_L','RER',", "RPT = {'AU_YER','AU_QN_G_L','RER',"),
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

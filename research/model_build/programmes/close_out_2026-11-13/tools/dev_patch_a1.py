#!/usr/bin/env python3
"""dev_patch_a1.py -- Tier D patch for audit 2 finding A1 (2026-11-15): the consumption target adds potential output (AU_HH_OCOR_L reads
log AU_HH_YPOT, built on AU_YSTAR_L) to an income ratio taken from the EFFICIENCY-LABOUR trend (AU_ELS_L), so target = log income +
(YSTAR - ELS) = log income + capital deepening: deepening is counted in income AND added again. The patch takes the income ratio from
potential (FR-BDF's PV(yH - ybar) + ybar): AU_YH_RATIO reads AU_YH_DIS_REP - X_AU_YHREF - AU_KDEEP. AU_KDEEP is in gap form, so the
no-shock path is unchanged. Usage (run_dev.sh DEV_PATCH): python3 dev_patch_a1.py <joint.mod>"""
import sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
old = 'au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF);'
assert t.count(old) == 1, 'A1: the income-ratio term occurs %d times' % t.count(old)
i = t.index(old); ln = t[t.rfind('\n', 0, i) + 1:i]
assert ln.lstrip().startswith('AU_YH_RATIO ='), 'A1: the term is not on the AU_YH_RATIO line'
open(p, 'w', encoding='utf-8').write(t.replace(old, 'au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-AU_KDEEP);'))
print('A1: AU_YH_RATIO reads AU_YH_DIS_REP - X_AU_YHREF - AU_KDEEP')

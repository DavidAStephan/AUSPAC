#!/usr/bin/env python3
"""dev_patch_a1f4.py -- Tier D patch (2026-11-15): finding A1 (the income ratio taken from potential, dev_patch_a1.py's edit) plus finding
F4: the residents' share of the mining surplus, AU_GOS_DIST, is net of company tax and royalties, as the foreign owners' share is in
AU_OWN_N (the public share reaches households through the trading-gain term, so it was counted in both). Rows by env A1F4_ROWS (default
'A1,F4'). The level of property income shifts with F4; the dev tier reads deviations from the variant's own no-shock path.
Usage (run_dev.sh DEV_PATCH): python3 dev_patch_a1f4.py <joint.mod>"""
import os, sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
rows = [r for r in os.environ.get('A1F4_ROWS', 'A1,F4').split(',') if r]
E = {'A1': ('AU_YH_RATIO =', 'au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF);', 'au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-AU_KDEEP);'),
     'F4': ('AU_GOS_DIST =', '(1 - au_phi_fo)*AU_GOS_M;', '(1 - au_phi_fo)*((1 - au_chi_cit_gos)*AU_GOS_M - au_chi_roy_vn*AU_VN_M(-1));')}
for r in rows:
    head, old, new = E[r]
    assert t.count(old) == 1, '%s: the term occurs %d times' % (r, t.count(old))
    i = t.index(old); ln = t[t.rfind('\n', 0, i) + 1:i]
    assert ln.lstrip().startswith(head), '%s: the term is not on the %s line' % (r, head)
    t = t.replace(old, new); print('%s applied' % r)
open(p, 'w', encoding='utf-8').write(t)

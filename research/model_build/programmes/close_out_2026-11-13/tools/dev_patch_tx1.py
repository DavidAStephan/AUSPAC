#!/usr/bin/env python3
"""dev_patch_tx1.py <joint.mod> -- Tier D patch for row TX1 (the income-tax gap in the consumption target, counted four times).
The payable leg of AU_YH_DIS_REP reads the tax gap at au_dis_tax = sf_k - (w_l/sum w)*au_alpha_wth_payg, so the after-tax labour leg and the
payable leg together carry R229's after-tax scale sf_k = -0.70 and nothing more. Used WITH DEV_SET="au_c_pvtax=0,au_c_tw_tau=0,au_alpha_tr_payg=0".
Dev tier only: the literal is computed here from the joint's own parameter lines; the landing form declares au_dis_tax in the fiscal block."""
import re, sys
p = sys.argv[1]; t = open(p).read()
def val(n):
    m = re.findall(r'^\s*' + re.escape(n) + r'\s*=\s*([^;]+);', t, re.M); assert len(m) == 1, (n, m); return float(m[0])
wl, wt, wp, awth = val('au_w_sav_l'), val('au_w_sav_t'), val('au_w_sav_p'), val('au_alpha_wth_payg')
dis = -0.70 - wl / (wl + wt + wp) * awth
lines = [l for l in t.split('\n') if l.lstrip().startswith('AU_YH_DIS_REP =')]
assert len(lines) == 1 and lines[0].rstrip().endswith('-AU_TAU_PAYG_GAP;'), 'TX1: the AU_YH_DIS_REP anchor did not match exactly once'
new = lines[0].rstrip()[:-len('-AU_TAU_PAYG_GAP;')] + '+(%.12f)*AU_TAU_PAYG_GAP;' % dis
t = t.replace(lines[0], new); open(p, 'w').write(t)
print('DEV_PATCH TX1: AU_YH_DIS_REP payable leg -1 -> %.6f (labour share %.6f x au_alpha_wth_payg %.2f; total -0.70)' % (dis, wl / (wl + wt + wp), awth))

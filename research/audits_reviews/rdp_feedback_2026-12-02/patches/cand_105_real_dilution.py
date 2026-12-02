#!/usr/bin/env python3
"""cand_105_real_dilution.py <workspace joint> -- TIER D patch (a READ, never a landing). Review comment 105.

The two REAL-revalued household stocks are diluted at NOMINAL trend income growth au_hh_g (0.013 a quarter):
  consumption_joint.mod:3431  AU_HH_IFA = AU_HH_IFA(-1)/(1+au_hh_g) + ... + AU_HH_IFT/4;
  consumption_joint.mod:3434  AU_HH_HA  = AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g) + ... + au_hh_sih*(log(AU_IH)-AU_ELS_L)/4;
The patch changes the carry-over of a DEVIATION from the no-shock stock to the real convention 1/(1+au_g_y/100) (au_g_y in percent a
quarter), in gap form: it adds (1/(1+au_g_y/100)-1/(1+au_hh_g)) * (stock(-1) - its no-shock reference), with the references the consumption
target already reads (X_AU_HHIREF, X_AU_HHHREF = the no-shock stock of t-1). The equations are linear in the stocks, so the response of a
stock to a shock is governed by the new carry-over whatever the reference level is. The liquid stock AU_HH_NLA (nominal) is untouched.
"""
import sys
p = sys.argv[1]
assert '/AUSPAC_devws/' in p, 'this patch is for the Tier D workspace joint only'
t = open(p).read()
E = [
 ('+AU_HH_IFT/4;',
  '+AU_HH_IFT/4+(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_IFA(-1)-X_AU_HHIREF);'),
 ('+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4;',
  '+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4+(1-au_hh_dep)*(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_HA(-1)-X_AU_HHHREF);'),
]
for a, b in E:
    assert t.count(a) == 1, 'anchor occurs %d times (expected 1): %s' % (t.count(a), a)
    t = t.replace(a, b)
# the two lines must be the stock laws
assert 'AU_HH_IFA =  AU_HH_IFA(-1)/(1+au_hh_g)' in t and 'AU_HH_HA =  AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)' in t
open(p, 'w').write(t)
print('PATCH cand_105_real_dilution: %d anchors replaced (illiquid financial and housing stock deviations carried over at 1/(1+g_real))' % len(E))

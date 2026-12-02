#!/usr/bin/env python3
"""sens_7a_sbar_immediate.py <workspace joint> -- TIER D patch (a READ, never a landing): the IMMEDIATE commodity part of the equilibrium
real exchange rate stops responding to a permanent commodity-price step.

AU_S_BAR (consumption_joint.mod:2774) carries two commodity parts: the immediate one, -100*au_theta_rer_com*(AU_PCOM_BAR-au_pcom_norm), and the
slow one, -100*au_pcib_theta*AU_PCIB_L. The slow part is switched off by DEV_SET au_pcib_theta=0 with no effect on the no-shock path (AU_PCIB_L
is identically zero there). The immediate part is a coefficient on a LEVEL (AU_PCOM_BAR is about -1.06 at launch), so zeroing au_theta_rer_com
would move the level of the equilibrium exchange rate on the no-shock path. This patch instead subtracts AU_PCDV_L, the cumulated change of
AU_PCOM_BAR (:2804, identically zero on the no-shock path), so only the response to the step is removed.
"""
import sys
p = sys.argv[1]
assert '/AUSPAC_devws/' in p, 'this patch is for the Tier D workspace joint only'
t = open(p).read()
a = 'AU_S_BAR =  100*(-au_theta_rer_com)*(AU_PCOM_BAR-au_pcom_norm)'
b = 'AU_S_BAR =  100*(-au_theta_rer_com)*(AU_PCOM_BAR-AU_PCDV_L-au_pcom_norm)'
assert t.count(a) == 1, 'anchor occurs %d times (expected 1): %s' % (t.count(a), a)
t = t.replace(a, b)
open(p, 'w').write(t)
print('PATCH sens_7a_sbar_immediate: 1 anchor replaced (the immediate commodity part of AU_S_BAR reads AU_PCOM_BAR net of the permanent step)')

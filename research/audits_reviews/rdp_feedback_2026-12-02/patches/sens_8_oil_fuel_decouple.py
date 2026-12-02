#!/usr/bin/env python3
"""sens_8_oil_fuel_decouple.py <workspace joint> -- TIER D patch (a READ, never a landing): the US-dollar oil and fuel prices stop following
a permanent step of the bulk commodity index.

AU_P_OIL_USD_L (consumption_joint.mod:2690) moves one for one with the change of AU_PCOM_L (a hard-coded 100*, no parameter), and
AU_P_FUEL_USD_L (:2693) with au_beta_fp of it. The patch subtracts the change of AU_PCDV_L, the cumulated change of AU_PCOM_BAR (:2804): on
the permanent commodity arm AU_PCOM_L and AU_PCOM_BAR step together, so the step no longer reaches oil or fuel; on the no-shock path and on
every arm that does not move AU_PCOM_BAR, AU_PCDV_L does not move and the two laws are unchanged. No new lag is introduced.
The third import-price link, the foreign manufactures price (AU_PCM_F_L, :2696, au_beta_pcmf_com on the LAGGED change of AU_PCOM_L), is
switched by DEV_SET au_beta_pcmf_com=0 (subtracting the step there would need AU_PCDV_L(-2), a new auxiliary lag).
"""
import sys
p = sys.argv[1]
assert '/AUSPAC_devws/' in p, 'this patch is for the Tier D workspace joint only'
t = open(p).read()
E = [
 ('AU_P_OIL_USD_L =  AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))+res_AU_P_OIL_USD_L;',
  'AU_P_OIL_USD_L =  AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1)-(AU_PCDV_L-AU_PCDV_L(-1)))+res_AU_P_OIL_USD_L;'),
 ('AU_P_FUEL_USD_L =  AU_P_FUEL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))*au_beta_fp+res_AU_P_FUEL_USD_L;',
  'AU_P_FUEL_USD_L =  AU_P_FUEL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1)-(AU_PCDV_L-AU_PCDV_L(-1)))*au_beta_fp+res_AU_P_FUEL_USD_L;'),
]
for a, b in E:
    assert t.count(a) == 1, 'anchor occurs %d times (expected 1): %s' % (t.count(a), a)
    t = t.replace(a, b)
open(p, 'w').write(t)
print('PATCH sens_8_oil_fuel_decouple: %d anchors replaced (oil and fuel follow the commodity index net of the permanent step)' % len(E))

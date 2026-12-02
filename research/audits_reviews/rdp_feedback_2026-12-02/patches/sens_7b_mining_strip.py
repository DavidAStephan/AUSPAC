#!/usr/bin/env python3
"""sens_7b_mining_strip.py <workspace joint> -- TIER D patch (a READ, never a landing): the mining-investment equations stop seeing the
DIRECT effect of a permanent commodity-price step.

The permanent commodity arm (eps_tot_perm) steps AU_PCOM_BAR and AU_PCOM_L by the same amount in the same quarter. AU_PCDV_L cumulates the
changes of AU_PCOM_BAR (consumption_joint.mod:2804) and AU_PCIB_L is its slow filter (:2801); both are identically zero on the R0 no-shock
path, so every edit below leaves the no-shock path and every arm that does not move AU_PCOM_BAR unchanged. What mining investment reads is
the Australian-dollar commodity price AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W. The direct effect of the step on it is
    +AU_PCDV_L                              the world price itself
    -au_theta_rer_com*AU_PCDV_L             the immediate commodity part of the equilibrium exchange rate (AU_S_BAR, :2774)
    -au_pcib_theta*AU_PCIB_L                the slow commodity part of the equilibrium exchange rate
and the patch subtracts exactly that in the three places mining investment reads it:
  A  the target's cash-flow term AU_CF_IBM_GAP (:2612)
  B  the host's short-run term au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L) (:2606)
  C  the expectation's level term (:2603; it already adds au_pcib_theta*AU_PCIB_L(-1) back, so only the first two parts are removed)
  D  the expectation's minted loading on AU_PCOM_BAR(-1) (:2603)
Mining investment still responds to the INDUCED movements of the exchange-rate gap, the trade term and the spread integral.
No new lag is introduced (AU_PCDV_L(-1) and AU_PCIB_L(-1) are already in the model), so no auxiliary variable is added.
"""
import sys
p = sys.argv[1]
assert '/AUSPAC_devws/' in p, 'this patch is for the Tier D workspace joint only'
t = open(p).read()
E = [
 ('AU_CF_IBM_GAP =  AU_PCOM_AUD_L*(1-au_s_rent_m);',
  'AU_CF_IBM_GAP =  (AU_PCOM_AUD_L-(1-au_theta_rer_com)*AU_PCDV_L+au_pcib_theta*AU_PCIB_L)*(1-au_s_rent_m);'),
 ('+au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L)+',
  '+au_ib_m_pcom_sr*(diff(AU_PCOM_AUD_L)-(1-au_theta_rer_com)*(AU_PCDV_L-AU_PCDV_L(-1))+au_pcib_theta*(AU_PCIB_L-AU_PCIB_L(-1)))+'),
 ('*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+',
  '*(1-au_s_rent_m)*(AU_PCOM_L(-1)-(1-au_theta_rer_com)*AU_PCDV_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+'),
 ('h_pac_mining_var_AU_PCOM_BAR_lag_1*AU_PCOM_BAR(-1)',
  'h_pac_mining_var_AU_PCOM_BAR_lag_1*(AU_PCOM_BAR(-1)-AU_PCDV_L(-1))'),
]
for a, b in E:
    assert t.count(a) == 1, 'anchor occurs %d times (expected 1): %s' % (t.count(a), a)
    t = t.replace(a, b)
open(p, 'w').write(t)
print('PATCH sens_7b_mining_strip: %d anchors replaced (mining investment reads the commodity price net of the permanent step and of its equilibrium exchange-rate offset)' % len(E))

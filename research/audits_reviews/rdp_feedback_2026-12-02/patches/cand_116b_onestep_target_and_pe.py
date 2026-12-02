#!/usr/bin/env python3
"""cand_116b_onestep_target_and_pe.py <workspace joint> -- TIER D patch (a READ, never a landing; R0 ONLY). Review comment 116, variant b.

Variant a (cand_116a_onestep_target.py) plus the same re-dating in the R0 expectation term pe_pi_gap (consumption_joint.mod:2504), whose
AU_PI_GAP lag-1 slot reads the target's expected-inflation leg a quarter earlier (row MC11): there the leg becomes the one-step projection
from quarter t-1 states, (the :2576 coefficients on the (-1) states) + X_AU_PIWEDGE_L. The minted loadings are NOT re-minted.
"""
import sys
p = sys.argv[1]
assert '/AUSPAC_devws/' in p, 'this patch is for the Tier D workspace joint only'
t = open(p).read()
ONE = ('0.2578*AU_BS_PI_GAP+5.1182*(0.118*AU_BS_QM_GAP+0.6042999999999999*AU_BS_YHAT_NM+0.1849*AU_BS_YHAT_NMK_GAP+0.0928*AU_BS_YHAT_DW_GAP)'
       '+0.0193*(AU_PI_M-AU_PIBAR)+0.0048*100*AU_DPCOM')
ONEL = ('0.2578*AU_BS_PI_GAP(-1)+5.1182*(0.118*AU_BS_QM_GAP(-1)+0.6042999999999999*AU_BS_YHAT_NM(-1)+0.1849*AU_BS_YHAT_NMK_GAP(-1)+0.0928*AU_BS_YHAT_DW_GAP(-1))'
        '+0.0193*(AU_PI_M(-1)-AU_PIBAR(-1))+0.0048*100*AU_DPCOM(-1)')
law = 'AU_BS_PI_GAP =  AU_BS_PI_GAP(-1)*0.2578+5.1182*(AU_BS_QM_GAP(-1)*0.118+AU_BS_YHAT_NM(-1)*0.6042999999999999+AU_BS_YHAT_NMK_GAP(-1)*0.1849+AU_BS_YHAT_DW_GAP(-1)*0.0928)+(AU_PI_M(-1)-AU_PIBAR(-1))*0.0193+100*AU_DPCOM(-1)*0.0048+res_bs_pi_gap;'
assert t.count(law) == 1, 'the belief inflation law is not the one the coefficients were read from'
E = [('(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)',
      '(au_cei_on*(' + ONE + '+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)'),
     ('(au_cei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_cei_on)*AU_PI_GAP(-1))',
      '(au_cei_on*(' + ONEL + '+X_AU_PIWEDGE_L)+(1-au_cei_on)*AU_PI_GAP(-1))')]
for a, b in E:
    assert t.count(a) == 1, 'anchor occurs %d times (expected 1): %s' % (t.count(a), a)
    t = t.replace(a, b)
open(p, 'w').write(t)
print('PATCH cand_116b_onestep_target_and_pe: 2 anchors replaced (AU_HH_TARGET and pe_pi_gap read the belief one-step projection)')

#!/usr/bin/env python3
"""cand_116a_onestep_target.py <workspace joint> -- TIER D patch (a READ, never a landing; R0 ONLY). Review comment 116, variant a.

The R0 consumption target's expected inflation (consumption_joint.mod:2525) is AU_BS_PI_GAP + X_AU_PIWEDGE, i.e. the belief layer's value
FOR quarter t (AU_BS_PI_GAP, :2576, is built from t-1 states). MCE reads AU_PI_GAP(+1). The patch replaces it, in the AU_HH_TARGET line
only, by the belief law's ONE-STEP projection from quarter-t states (the :2576 coefficients, residual zero), the wedge kept (exogenous).
Variant a leaves the R0 expectation term pe_pi_gap (:2504), which reads the same leg a quarter earlier (row MC11), on the old dating.
MCE cannot be run with this patch: build_joint_mce.m asserts the old string (ROW 4.1).
"""
import sys
p = sys.argv[1]
assert '/AUSPAC_devws/' in p, 'this patch is for the Tier D workspace joint only'
t = open(p).read()
ONE = ('0.2578*AU_BS_PI_GAP+5.1182*(0.118*AU_BS_QM_GAP+0.6042999999999999*AU_BS_YHAT_NM+0.1849*AU_BS_YHAT_NMK_GAP+0.0928*AU_BS_YHAT_DW_GAP)'
       '+0.0193*(AU_PI_M-AU_PIBAR)+0.0048*100*AU_DPCOM')
# the projection's coefficients must be the belief law's own
law = 'AU_BS_PI_GAP =  AU_BS_PI_GAP(-1)*0.2578+5.1182*(AU_BS_QM_GAP(-1)*0.118+AU_BS_YHAT_NM(-1)*0.6042999999999999+AU_BS_YHAT_NMK_GAP(-1)*0.1849+AU_BS_YHAT_DW_GAP(-1)*0.0928)+(AU_PI_M(-1)-AU_PIBAR(-1))*0.0193+100*AU_DPCOM(-1)*0.0048+res_bs_pi_gap;'
assert t.count(law) == 1, 'the belief inflation law is not the one the coefficients were read from'
E = [('(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)',
      '(au_cei_on*(' + ONE + '+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)')]
for a, b in E:
    assert t.count(a) == 1, 'anchor occurs %d times (expected 1): %s' % (t.count(a), a)
    t = t.replace(a, b)
assert t.count('AU_HH_TARGET =  AU_PV_YH') == 1
open(p, 'w').write(t)
print('PATCH cand_116a_onestep_target: 1 anchor replaced (AU_HH_TARGET reads the belief one-step projection of inflation)')

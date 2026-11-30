#!/usr/bin/env python3
"""F13 (register 1.-1226; review finding F11, consumption leg): the consumption host's inflation expectation term pe_pi_gap forecasts the CHANGES of the
target's inflation leg from the companion's states. Since review row 4.1 (au_cei_on = 1) that leg is expected inflation, AU_BS_PI_GAP + X_AU_PIWEDGE,
but the term's OWN-STATE loading still reads measured inflation AU_PI_GAP(-1). Re-point the own state at the leg the target reads (same gate), lagged.
The loading's value is not changed. Tier D patch: python3 F13_pe_pi_gap_own_state.py <joint path>."""
import sys
p = sys.argv[1]; t = open(p).read()
old = "h_pac_consumption_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1)"
new = "h_pac_consumption_component3_var_AU_PI_GAP_lag_1*(au_cei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE(-1))+(1-au_cei_on)*AU_PI_GAP(-1))"
assert t.count(old) == 1, 'F13: the own-state loading occurs %d times' % t.count(old)
assert t.count("+(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)*au_c_tw_pi_live+") == 1, 'F13: the target is not the row 4.1 form'
i = t.index(old); ls = t.rfind("\n", 0, i) + 1; assert t[ls:].lstrip().startswith("pe_pi_gap ="), 'F13: the anchor is not on the pe_pi_gap line'
open(p, 'w').write(t.replace(old, new)); print('F13: pe_pi_gap own state re-pointed at the expected-inflation leg (1 line)')

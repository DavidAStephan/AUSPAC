#!/usr/bin/env python3
"""E1 DESIGN READ (register 1.-1232, the standing user-cost gap; NOT the row): the business-investment expectation term pe_ibhat loads the LEVELS of the
user-cost gap and of the companion AU_IB_NM_HAT, forecasting their return to zero. On the no-shock path they stand at +0.0855 and -0.0186 for good, so the
term adds +0.057 %/q to investment growth for ever and investment stands 0.8 % over its target. This patch subtracts CONSTANT references (the Q400 values,
passed as argv[2], argv[3]) to read what a no-shock-path reference (the X_AU_QREF form) would do at long horizons. python3 E1_... <joint> <rkbref> <ibhref>."""
import sys
p = sys.argv[1]; rk = float(sys.argv[2]); ih = float(sys.argv[3]); t = open(p).read()
a = "h_pac_binv_component2_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1)"; b = "h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*AU_IB_NM_HAT(-1)"
for old in (a, b):
    assert t.count(old) == 1, 'E1: anchor %r occurs %d times' % (old, t.count(old))
    i = t.index(old); ls = t.rfind("\n", 0, i) + 1; assert t[ls:].lstrip().startswith("pe_ibhat ="), 'E1: anchor not on the pe_ibhat line'
t = t.replace(a, "h_pac_binv_component2_var_AU_RKB_GAP_lag_1*(AU_RKB_GAP(-1)-au_e_rkbref)").replace(b, "h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*(AU_IB_NM_HAT(-1)-au_e_ibhref)")
d = "\tau_rpk_launch\n"; assert t.count(d) == 1; t = t.replace(d, d + "\tau_e_rkbref\n\tau_e_ibhref\n")
v = "au_rpk_launch = "; assert t.count(v) == 1; i = t.index(v); j = t.index("\n", i) + 1
t = t[:j] + "au_e_rkbref = %.12g;\nau_e_ibhref = %.12g;\n" % (rk, ih) + t[j:]
open(p, 'w').write(t); print('E1: pe_ibhat reads the two levels less constant references (%g, %g)' % (rk, ih))

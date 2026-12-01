#!/usr/bin/env python3
"""C1 (register 1.-1233 item C; scope research/comparators/cross_model_scope_2026-12-01/SCOPE.md): the dwelling companion AU_IH_HAT and the own-state
loading of its expectation term pe_ih_hat read REALISED inflation AU_PI_GAP(-1), while the dwelling real rates (row DW1) read expected inflation.
Re-point both at row DW1's lagged deflator, same gate au_dwei_on. No coefficient changes. In MCE the builder turns the same string into AU_PIE_DW(-1)
(row DW2); its count assertion goes from 2 to 4 equations. Tier D patch: python3 C1_ih_hat_expected_inflation.py <workspace joint path>."""
import sys, os
p = sys.argv[1]; t = open(p).read()
dwl = "(au_dwei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_dwei_on)*AU_PI_GAP(-1))"
assert t.count(dwl) == 2, 'C1: row DW1 deflator occurs %d times, expected 2' % t.count(dwl)
a_old = "+AU_PI_GAP(-1)*au_ih_hat_pi+res_b_ihhat;"; a_new = "+" + dwl + "*au_ih_hat_pi+res_b_ihhat;"
b_old = "h_pac_ih_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1)"; b_new = "h_pac_ih_component2_var_AU_PI_GAP_lag_1*" + dwl
for old, eq in ((a_old, "AU_IH_HAT ="), (b_old, "pe_ih_hat =")):
    assert t.count(old) == 1, 'C1: anchor %r occurs %d times' % (old, t.count(old))
    i = t.index(old); ls = t.rfind("\n", 0, i) + 1; assert t[ls:].lstrip().startswith(eq), 'C1: anchor not on the %s line' % eq
t = t.replace(a_old, a_new).replace(b_old, b_new); assert t.count(dwl) == 4
open(p, 'w').write(t)
b = os.path.join(os.path.dirname(p), 'build_joint_mce.m')
if os.path.exists(b) and '/AUSPAC_devws/' in os.path.abspath(b):   # the dev workspace's builder only, never the live one
    s = open(b).read(); o = "assert(ndw == 2, 'build_joint_mce R370: expected DW1''s lagged deflator in exactly 2 equations"
    if o in s: open(b, 'w').write(s.replace(o, o.replace('ndw == 2', 'ndw == 4'))); print('C1: workspace MCE builder count 2 -> 4')
print('C1: AU_IH_HAT and pe_ih_hat read the expected-inflation deflator (2 lines)')

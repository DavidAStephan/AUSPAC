#!/usr/bin/env python3
"""bv_null_patch.py -- row BV, the Tier D NULL patch writer (BV_SPEC sections 6 and 9, R1 and R4). Usage: python3 bv_null_patch.py <joint.mod>

Rewrites, WITH THEIR OWN VALUES and through the same writer code bv_lit_patch.py uses:
  * the twelve AU_BS_* belief laws, from the LIVE auspac/blocks/belief_core_vals.inc (bv_lib.bs_rhs, the joint's print form);
  * the four typed present-value literals AU_PV_I, AU_PV_I_UIP, AU_PV_PID, AU_PV_FRB, term by term (bv_lib.parse_lit / rebuild_lit);
  * the ROW UIP parameter line au_uip_us_x (the root string read from the joint's AU_BS_YHAT_US law, the constant from the line itself).
On the live joint the result must be BYTE-IDENTICAL (R1 runs `cmp`; a Tier D run with it must report 0 line(s) changed). A difference means a
writer does not reproduce the record's form, and every patched read built on it is suspect. Token: 'BV NULL PATCH: DONE'."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L

p = sys.argv[1]
t = L.rd(p)
vp = os.path.join(L.REPO, L.VALS_REL)
assert L.vals_set_tag(vp) is None, 'bv_null_patch: the live belief_core_vals.inc carries an estimate overlay; the null is defined on the reference core'
V = L.read_vals(vp)
rhs, unc = L.bs_rhs(V)
assert not unc, 'bv_null_patch: the reference core has a slot of uncertain print form: %s' % unc
for n in L.BS_NAMES:
    t = L.set_joint_line(t, n, rhs[n])
nlit = 0
for n in L.LIT_NAMES:
    _, r = L.joint_line(t, n)
    Lp = L.parse_lit(n, r)
    own = L.lit_values(Lp)
    t = L.set_joint_line(t, n, L.rebuild_lit(Lp, own))      # explicit own-value dict: the same path bv_lit_patch.py takes
    nlit += len(own)
root, rs = L.joint_root(t)
_, r0, c0 = L.uip_x_line(t)
assert r0 == rs, 'bv_null_patch: au_uip_us_x carries root %s, the law %s' % (r0, rs)
t = L.set_uip_x(t, rs, float(c0))
L.wr(p, t)
print('bv_null_patch: 12 belief laws, %d literal coefficients in 4 literals and au_uip_us_x (root %s, constant %s) rewritten with their own values'
      % (nlit, rs, c0))
print('BV NULL PATCH: DONE')

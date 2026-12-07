#!/usr/bin/env python3
"""patch_pq_speed_clone.py <clone root> <speed> -- open item R1(a) re-mint: set the price host's imposed PAC speed in a SCRATCH CLONE's
auspac/blocks/prices.m (port_host.au_ecm_pac_pq, 0.05 in the model of record) and drop the one control that hard-codes the record's
resulting au_pq_rer value (0.0013); the rule au_pq_rer = theta_rer x speed / b0_pQ itself stays asserted. Refuses the live repository.
The pilot then re-mints the price host's h-vectors at the new speed and re-runs the block's conditional estimation."""
import sys, os
root = os.path.realpath(sys.argv[1]); sp = sys.argv[2]
assert root.startswith('/Users/davidstephan/Documents/AUSPAC/research/') and root.endswith('/clone'), 'not the scratch clone'
p = os.path.join(root, 'auspac/blocks/prices.m'); t = open(p).read()
o1 = "    'au_ecm_pac_pq', 0.05, ..."
assert t.count(o1) == 1, 'speed anchor'; t = t.replace(o1, f"    'au_ecm_pac_pq', {sp}, ...   % OPEN ITEM R1(a) clone only")
o2 = " && abs(port_new.au_pq_rer - 0.0013) < 1e-6, ..."
assert t.count(o2) == 1, 'AU2.B1-C1 anchor'; t = t.replace(o2, ", ...   % OPEN ITEM R1(a): the 0.0013 literal belongs to speed 0.05")
open(p, 'w').write(t); print('patched', p, 'speed', sp)
# second anchor (added after the first pilot attempt aborted on it): prices.mod's placeholder for au_pq_rer, asserted within 1e-3 of the port value
q = os.path.join(root, 'auspac/blocks/prices.mod'); u = open(q).read(); o3 = 'au_pq_rer     = 0.0013;'
if o3 in u: u = u.replace(o3, 'au_pq_rer     = %.6g;   // OPEN ITEM R1(a) clone only: placeholder at the new speed;' % (0.001299961195188203*float(sp)/0.05)); open(q, 'w').write(u); print('patched', q)

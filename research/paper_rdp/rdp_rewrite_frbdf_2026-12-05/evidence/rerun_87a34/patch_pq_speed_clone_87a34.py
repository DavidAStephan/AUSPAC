#!/usr/bin/env python3
"""patch_pq_speed_clone_87a34.py <clone root> <speed> -- the R1(a) re-mint and J4 re-runs on 87a34d84bad6 (rerun_87a34, 2026-12-14).
A COPY of open_items/runs/patch_pq_speed_clone.py (2026-12-08) with three changes, none to what it edits:
  (1) the clone may live under $HOME/AUSPAC_rerun87/ (the scratch clones of this re-run), never inside the repository;
  (2) the prices.mod placeholder anchor is ASSERTED exactly once (the original skipped it silently when absent);
  (3) a file already carrying the marker is refused, and every edit is read back.
It sets the price host's imposed PAC speed in a SCRATCH CLONE's auspac/blocks/prices.m (port_host.au_ecm_pac_pq, 0.05 in the model of record),
drops the one control that hard-codes the record's resulting au_pq_rer (0.0013, AU2.B1-C1's literal half; the rule
au_pq_rer = theta_rer x speed / b0_pQ itself stays asserted, prices.m:587), and moves prices.mod's au_pq_rer placeholder to the new speed's
value (prices.m asserts the placeholder within 1e-3 relative of the port value). The pilot then re-mints the price host's h-vectors at the new
speed and re-runs the block's conditional estimation (including row MB's margin legs, which are re-estimated with the EC speed held)."""
import sys, os
root = os.path.realpath(sys.argv[1]); sp = sys.argv[2]; spf = float(sp)
assert root.startswith(os.path.realpath(os.path.expanduser('~/AUSPAC_rerun87')) + '/') and root.endswith('/clone'), 'not a rerun_87a34 scratch clone (~/AUSPAC_rerun87/*/clone)'
assert '/Documents/AUSPAC' not in root, 'refusing the live repository'
assert 0 < spf < 1, 'speed must be in (0, 1)'
MARK = 'OPEN ITEM R1(a) clone only'
p = os.path.join(root, 'auspac/blocks/prices.m'); t = open(p).read()
assert MARK not in t, 'prices.m already carries the marker (patched twice?)'
o1 = "    'au_ecm_pac_pq', 0.05, ..."
assert t.count(o1) == 1, 'speed anchor (prices.m:57)'; t = t.replace(o1, f"    'au_ecm_pac_pq', {sp}, ...   % {MARK}")
o2 = " && abs(port_new.au_pq_rer - 0.0013) < 1e-6, ..."
assert t.count(o2) == 1, 'AU2.B1-C1 anchor (prices.m:587)'; t = t.replace(o2, ", ...   % OPEN ITEM R1(a): the 0.0013 literal belongs to speed 0.05")
open(p, 'w').write(t)
t2 = open(p).read(); assert t2.count(f"    'au_ecm_pac_pq', {sp}, ...   % {MARK}") == 1 and t2.count('abs(port_new.au_pq_rer - 0.0013)') == 0, 'prices.m read-back'
print('patched', p, 'speed', sp)
q = os.path.join(root, 'auspac/blocks/prices.mod'); u = open(q).read(); o3 = 'au_pq_rer     = 0.0013;'
assert u.count(o3) == 1, 'prices.mod au_pq_rer placeholder anchor (prices.mod:853)'
rer = 0.001299961195188203 * spf / 0.05   # the record's au_pq_rer at speed 0.05 (consumption_joint.mod:1815), scaled by the rule's linearity in the speed
u = u.replace(o3, 'au_pq_rer     = %.10g;   // %s: placeholder at the new speed;' % (rer, MARK)); open(q, 'w').write(u)
assert open(q).read().count('au_pq_rer     = %.10g;' % rer) == 1, 'prices.mod read-back'
print('patched', q, 'au_pq_rer placeholder %.10g' % rer)

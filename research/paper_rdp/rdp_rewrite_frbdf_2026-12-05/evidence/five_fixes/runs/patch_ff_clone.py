#!/usr/bin/env python3
"""patch_ff_clone.py <clone root> <consumption speed> -- five-fixes RUN B (J4, the fully re-minted joint): set the consumption host's
calibrated EC speed in a SCRATCH CLONE's auspac/blocks/consumption.m (calib_ec_consumption, 0.12 in the model of record). The pilot then
re-mints the consumption expectation at the new speed and build_joint's apply_review_rows.m re-derives the terms that read the speed.
The price speed uses open_items/runs/patch_pq_speed_clone.py; the hours speed uses the block's own hook AUSPAC_LK. Refuses the live repo."""
import sys, os
root = os.path.realpath(sys.argv[1]); sp = sys.argv[2]
assert root.startswith('/Users/davidstephan/Documents/AUSPAC/research/') and root.endswith('/clone'), 'not the scratch clone'
p = os.path.join(root, 'auspac/blocks/consumption.m'); t = open(p).read()
o = 'calib_ec_consumption = 0.12;'
assert t.count(o) == 1, 'consumption speed anchor'
t = t.replace(o, 'calib_ec_consumption = %s;   %% FIVE FIXES RUN B clone only' % sp); open(p, 'w').write(t); print('patched', p, 'speed', sp)

#!/usr/bin/env python3
"""patch_ff_clone_87a34.py <clone root> <consumption speed> -- the J4 re-run on 87a34d84bad6 (rerun_87a34, 2026-12-14). A COPY of
five_fixes/runs/patch_ff_clone.py (2026-12-08); the only changes: the clone may live under $HOME/AUSPAC_rerun87/, a file already carrying
the marker is refused, and the edit is read back. It sets the consumption host's calibrated EC speed in a SCRATCH CLONE's
auspac/blocks/consumption.m (calib_ec_consumption, 0.12 in the model of record). The pilot then re-mints the consumption expectation at the new
speed and build_joint's apply_review_rows.m re-derives the terms that read the speed. The price speed uses patch_pq_speed_clone_87a34.py; the
hours speed uses the block's own hook AUSPAC_LK."""
import sys, os
root = os.path.realpath(sys.argv[1]); sp = sys.argv[2]
assert root.startswith(os.path.realpath(os.path.expanduser('~/AUSPAC_rerun87')) + '/') and root.endswith('/clone'), 'not a rerun_87a34 scratch clone (~/AUSPAC_rerun87/*/clone)'
assert '/Documents/AUSPAC' not in root, 'refusing the live repository'
assert 0 < float(sp) < 1, 'speed must be in (0, 1)'
MARK = 'FIVE FIXES RUN B clone only'
p = os.path.join(root, 'auspac/blocks/consumption.m'); t = open(p).read()
assert MARK not in t, 'consumption.m already carries the marker'
o = 'calib_ec_consumption = 0.12;'
assert t.count(o) == 1, 'consumption speed anchor (consumption.m:94)'
t = t.replace(o, 'calib_ec_consumption = %s;   %% %s' % (sp, MARK)); open(p, 'w').write(t)
assert open(p).read().count('calib_ec_consumption = %s;   %% %s' % (sp, MARK)) == 1, 'read-back'
print('patched', p, 'speed', sp)

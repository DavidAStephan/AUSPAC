#!/usr/bin/env python3
"""sw_null_patch.py <workspace joint> -- PROGRAMME SW S0.1: the NULL patch (reads and rewrites the joint unchanged). Every SW option's Tier D run is
compared with this run, not with the record (a Tier D null is not exact against the record: stale launch calibration)."""
import sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'dev workspace only'
t = open(p, encoding='utf-8').read(); open(p, 'w', encoding='utf-8').write(t); print('sw_null_patch: joint unchanged (%d bytes)' % len(t))

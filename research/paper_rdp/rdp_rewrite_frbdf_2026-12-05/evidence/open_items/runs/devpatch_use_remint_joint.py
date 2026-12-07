#!/usr/bin/env python3
"""devpatch_use_remint_joint.py <workspace joint> -- Tier D DEV_PATCH for open item R1(a) re-mint: replaces the Tier D workspace joint with
the joint the scratch clone's pilot built at the price speed 0.024 (joint_pq024.mod in this folder). Asserts the copy differs from the record."""
import sys, os, shutil, filecmp
src = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'joint_pq024.mod'); dst = sys.argv[1]
assert os.path.isfile(src) and not filecmp.cmp(src, dst, shallow=False), 'no re-minted joint, or it equals the record'
assert 'Documents/AUSPAC/auspac' not in os.path.realpath(dst), 'refusing to write the live joint'
shutil.copyfile(src, dst); print('DEV_PATCH: workspace joint replaced by', src)

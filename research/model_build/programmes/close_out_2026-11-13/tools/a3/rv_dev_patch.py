#!/usr/bin/env python3
"""rv_dev_patch.py <workspace joint> -- BATCH RV's Tier D patch (run_dev.sh DEV_PATCH): the joint the WORKSPACE PILOT wrote with rows WK, PHT and NR
applied (rv_ws_test.sh keeps it at $RV_CAND, outside the repository) replaces the workspace joint, and row RK is applied to the workspace's baseline
(apply_RK.py). Asserted: the two joints differ only in parameter-assignment lines and in the one AU_NFA_GDP equation line."""
import os, re, subprocess, sys
J = sys.argv[1]; C = os.environ['RV_CAND']
a = open(J, encoding='utf-8').read().split('\n'); b = open(C, encoding='utf-8').read().split('\n')
assert len(a) == len(b), 'the candidate joint has %d lines, the record %d' % (len(b), len(a))
pat = re.compile(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*[-+0-9.eE]+\s*;\s*(//.*)?$'); n = 0
for x, y in zip(a, b):
    if x == y: continue
    n += 1; mx, my = pat.match(x), pat.match(y)
    assert (mx and my and mx.group(1) == my.group(1)) or (x.strip().startswith('AU_NFA_GDP =') and y.strip().startswith('AU_NFA_GDP =')), 'unexpected change: ' + y[:120]
open(J, 'w', encoding='utf-8').write('\n'.join(b)); print('rv_dev_patch: %d lines differ (parameters and the NFA valuation leg); candidate joint in place' % n)
if os.environ.get('RV_NO_RK') != '1':
    subprocess.check_call([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'apply_RK.py'), J])

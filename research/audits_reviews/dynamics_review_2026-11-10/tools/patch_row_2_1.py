#!/usr/bin/env python3
"""Tier D patch, review row 2.1 (finding E1): the two R0 financial present values read the LIVE policy-rate gap in place of the
insulated belief copy, as the PAC hosts' expectation terms already do. Usage: python3 patch_row_2_1.py <joint.mod>"""
import sys, re
p = sys.argv[1]; L = open(p).read().split('\n'); n = 0
for i, l in enumerate(L):
    if re.match(r'\s*AU_PV_I(_UIP)? =', l):
        assert l.count('AU_BS_I_GAP(-1)') == 1, l[:80]; L[i] = l.replace('AU_BS_I_GAP(-1)', 'AU_I_GAP(-1)'); n += 1
assert n == 2, n
open(p, 'w').write('\n'.join(L)); print('patch_row_2_1: AU_PV_I and AU_PV_I_UIP read live AU_I_GAP(-1)')

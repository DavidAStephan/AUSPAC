#!/usr/bin/env python3
"""Tier D patch, review row 4.4 (finding P4/E2): the business user cost's rate input is a mix of the cash rate and the 10-year yield
(the archived reference's 0.25 / 0.75 split; Australian business debt is largely variable-rate) at the SAME total loading.
Usage: python3 patch_row_4_4.py <joint.mod> [weight on the cash rate, default 0.25]"""
import sys
p = sys.argv[1]; w = float(sys.argv[2]) if len(sys.argv) > 2 else 0.25; t = open(p).read()
old = 'AU_RKB_GAP =  AU_I10Y_GAP*au_rkb_i10y+'
new = f'AU_RKB_GAP =  ({w}*AU_I_GAP+{1-w}*AU_I10Y_GAP)*au_rkb_i10y+'
assert t.count(old) == 1, t.count(old); open(p, 'w').write(t.replace(old, new)); print(f'patch_row_4_4: cash-rate weight {w}')

#!/usr/bin/env python3
"""INV1b (programme AUS-M ideas, 2026-12-01): the DECOMPOSITION CONTROL for INV1 -- the live law plus the stock's own lagged change only (no
sales buffer, no within-quarter loop; the law stays recursive). evidence/inv1_estimate.txt, non-farm SA, 1975Q2-2026Q2, row 'YG EC+ds1':
    d S = -0.2762*S(-1) [t -9.84] + 0.1651*AU_Y_GAP(-1) [t +5.44] + 0.2837*d S(-1) [t +5.39]       R2 0.354 (live law 0.283)
INV1 minus INV1b in the Tier D panel = the buffer term's effect. No new lag (AU_IV_GAP(-1) already occurs).
Tier D patch: python3 INV1b.py <joint path>."""
import sys
p = sys.argv[1]; t = open(p).read()
old = "AU_IV_STOCK =  (1-au_lambda_iv)*AU_IV_STOCK(-1)+au_psi_iv*AU_Y_GAP(-1)+res_AU_IV_STOCK;"
new = "AU_IV_STOCK =  AU_IV_STOCK(-1)-0.2762*AU_IV_STOCK(-1)+0.1651*AU_Y_GAP(-1)+0.2837*AU_IV_GAP(-1)+res_AU_IV_STOCK;"
assert t.count(old) == 1, 'INV1b: the live AU_IV_STOCK law occurs %d times' % t.count(old)
assert t.count("AU_IV_GAP =  AU_IV_STOCK-AU_IV_STOCK(-1);") == 1, 'INV1b: AU_IV_GAP is not the stock difference'
assert "AU_IV_GAP(-1)" in t, 'INV1b: AU_IV_GAP(-1) is new to the joint'
open(p, 'w').write(t.replace(old, new)); print('INV1b: AU_IV_STOCK law = live form + own lagged change (1 line)')

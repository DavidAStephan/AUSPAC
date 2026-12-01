#!/usr/bin/env python3
"""INV1 (programme AUS-M ideas, 2026-12-01): the general inventory stock as a STOCK-TO-SALES error correction with a sales buffer, AUS-M's form
(A14C/D KSMAN, KSSD), in gap form. Estimated by tools/inv1_estimate.py (evidence/inv1_estimate.txt, non-farm SA, 1975Q2-2026Q2, 205 obs,
row 'FS EC+ds1+dfg', Newey-West(4)):
    d S = -0.2591*S(-1) [t -7.33] + 0.1099*FSG(-1) [t +3.29] + 0.5241*d S(-1) [t +9.14] - 0.1490*d FSG [t -3.28]       R2 0.419 (live law 0.283)
S = AU_IV_STOCK (stock deviation as a share of potential, fraction class). FSG = the final-sales gap = AU_Y_GAP - AU_IV_GAP (output gap less the
general stock's flow share; both fraction class, no unit bridge needed). d S(-1) = AU_IV_GAP(-1). The live law is
    d S = -au_lambda_iv*S(-1) + au_psi_iv*AU_Y_GAP(-1)   (0.2553, 0.1978).
No new lag: AU_Y_GAP(-1) and AU_IV_GAP(-1) already occur in the joint. NEW WITHIN-QUARTER LOOP: the buffer term reads AU_Y_GAP and AU_IV_GAP at t
(final sales up 1 -> the stock change -0.149 in the same quarter), so AU_IV_STOCK is no longer predetermined by t-1 values.
NOT zero on the no-shock path: the tracked AU_IV_STOCK history is the live law's own recursion on AU_Y_GAP (build_dbase.m:1464), so the patched
law's no-shock path differs from the record's; read shock-minus-no-shock under the patch and compare with the null patch.
au_lambda_iv / au_psi_iv are left declared and become unread (a Tier D patch; a landing would re-source them in supply.mod and build_dbase.m).
Tier D patch: python3 INV1.py <joint path>."""
import sys
p = sys.argv[1]; t = open(p).read()
old = "AU_IV_STOCK =  (1-au_lambda_iv)*AU_IV_STOCK(-1)+au_psi_iv*AU_Y_GAP(-1)+res_AU_IV_STOCK;"
new = ("AU_IV_STOCK =  AU_IV_STOCK(-1)-0.2591*AU_IV_STOCK(-1)+0.1099*(AU_Y_GAP(-1)-AU_IV_GAP(-1))+0.5241*AU_IV_GAP(-1)"
       "-0.1490*((AU_Y_GAP-AU_IV_GAP)-(AU_Y_GAP(-1)-AU_IV_GAP(-1)))+res_AU_IV_STOCK;")
assert t.count(old) == 1, 'INV1: the live AU_IV_STOCK law occurs %d times' % t.count(old)
assert t.count("AU_IV_GAP =  AU_IV_STOCK-AU_IV_STOCK(-1);") == 1, 'INV1: AU_IV_GAP is not the stock difference'
assert t.count("AU_Y_GAP =  log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;") == 1, 'INV1: AU_Y_GAP is not the log output gap'
assert "AU_IV_GAP(-1)" in t and "AU_Y_GAP(-1)" in t, 'INV1: a lag the form reads is new to the joint'
i = t.index(old); ls = t.rfind("\n", 0, i) + 1; assert t[ls:i].strip() == '', 'INV1: the anchor is not at the start of its line'
open(p, 'w').write(t.replace(old, new)); print('INV1: AU_IV_STOCK law rewritten to the stock-to-sales form with the sales buffer (1 line)')

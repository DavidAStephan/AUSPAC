#!/usr/bin/env python3
"""apply_PHR.py --root <tree> -- row PHR (programme CO, 2026-11-17; ruling R446, the principal: "ok for 1. take -0.47; for 2. land").

ROW PHR. The house-price law's real-rate loading (au_alpha_ph_r) is CALIBRATED at -0.47 in place of row CO4/E's -0.136 (the reference's long-run
effect at the estimated speed). It is not identified by the law's own regression (free estimate +0.004, s.e. 0.244, on the block's sample; -0.20
full sample; -0.52, t -1.83, to 2019Q4). -0.47 is the largest loading the block's acceptance test admits (the free estimate's 95 % interval reaches
-0.474), close to the pre-2020 estimate; the test stays in the code and now reads this value. HISTORY: refused on battery DWF2's model by wall W3e on the consumption host (0.99420 against
0.99288; register 1.-1184; an earlier sentence here that every forward wall held at -0.52 was wrong and is corrected in 1.-1183). Admitted on the
model with programme A3's investment rows (register 1.-1187), where that host reads about 0.96 and every wall but the opened price host holds. AUSPAC_PHR=longrun restores row CO4/E's value; AUSPAC_PHR=ported the reference's. Every anchor is
asserted. Refuses without --root; refuses if applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_PHR.py --root <tree>  (REFUSED: no --root)')
f1 = os.path.join(a[1], 'auspac', 'blocks', 'dwelling.m'); t1 = open(f1, encoding='utf-8').read()
if 'ROW PHR' in t1: sys.exit('REFUSED: row PHR is already applied')

def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_PHR %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

old = "        ph4.r = port_hp.au_alpha_ph_r * ph4_b(3) / port_hp.au_lambda_ph;\n"
new = old + """        ph4_rlr = ph4.r; ph4_phr = ~strcmp(getenv('AUSPAC_PHR'), 'longrun');
        % ⭐ ROW PHR (register 1.-1184; ruling R446, the principal, 2026-11-17: "take -0.47"). The loading is CALIBRATED at -0.47: the largest value the
        % acceptance test below admits on this sample (the free estimate's 95 % interval reaches about -0.474) and close to the law's estimate to
        % 2019Q4 (-0.52, t -1.83). Row CO4/E's long-run value (-0.136) gave dwellings -0.35 % per +100 bp against a comparator band of -2.5..-0.64;
        % refused on battery DWF2's model by wall W3e on the consumption host; landed with programme A3's investment rows (register 1.-1187), with
        % which every forward wall but the opened price host holds. AUSPAC_PHR=longrun restores row CO4/E's value.
        if ph4_phr, ph4.r = -0.47; end
"""
t1 = sub(t1, old, new, 'the loading')
old = "        ph4_rtxt = 'CALIBRATED: the reference''s long-run effect at the estimated speed, reference x speed / reference speed (ROW CO4/E, programme CO, register §1.-1174; AUSPAC_PHR=ported keeps the reference value)';\n"
new = old + "        if ph4_phr, ph4_rtxt = sprintf('CALIBRATED at -0.47 (ROW PHR, ruled in register 1.-1184, R446; landed in 1.-1187): the largest loading the block''s acceptance test admits, near the estimate to 2019Q4; row CO4/E''s long-run value was %.4f (AUSPAC_PHR=longrun restores it; AUSPAC_PHR=ported keeps the reference value)', ph4_rlr); end\n"
t1 = sub(t1, old, new, 'the report text')
open(f1, 'w', encoding='utf-8').write(t1)
print('apply_PHR: row PHR in %s' % f1)

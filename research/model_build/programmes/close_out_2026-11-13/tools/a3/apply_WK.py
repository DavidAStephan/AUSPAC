#!/usr/bin/env python3
"""apply_WK.py -- ROW WK (2026-11-22, the review after batch TR2): the wage Phillips slope. The reference's kappa_w was fitted on a 14-term present value
whose unemployment loading is 0.0633; ruling R74 made the joint model's regressor (1-beta_w)*AU_U_GAP(-1), and the kappa was carried 1:1, a slope 3.2 times
flatter than the reference's own. Review row 3.5 adopts the block's estimate only at |t| >= 1.96 (it reads 1.956). One edit, auspac/blocks/wages.m: when the
estimate is NOT adopted, the reference's SLOPE ships, re-expressed on the simulated regressor: kappa_w * pv_bu / (1 - beta_w). AUSPAC_WK=ported restores the
1:1 carry.   python3 apply_WK.py --root <tree>"""
import os, sys
assert sys.argv[1] == '--root'; ROOT = os.path.abspath(sys.argv[2])
p = os.path.join(ROOT, 'auspac', 'blocks', 'wages.m'); t = open(p, encoding='utf-8').read(); assert 'ROW WK' not in t
a = "r35_tag = 'NOT adopted (the reference''s value ships)'; if r35_ship, set_param_value('au_w_kappa', r35_b); r35_tag = 'ESTIMATED, adopted (R89)'; end\n"
assert t.count(a) == 1, 'anchor occurs %d times' % t.count(a)
b = a + (
"% ⭐ ROW WK (2026-11-22, the review after batch TR2): when the estimate is not adopted, the REFERENCE'S SLOPE ships, re-expressed on the regressor the joint\n"
"% model simulates. The reference's kappa_w multiplies a present value whose unemployment loading is pv_bu (parsed above); the joint model's regressor loads\n"
"% (1 - beta_w), so the 1:1 carry made the slope pv_bu/(1 - beta_w) = 3.2 times flatter than the reference's own. Every Tier 0 variant of the estimate lies\n"
"% above the carried value and none rejects the re-expressed one (programme close_out_2026-11-13, evidence/a3/rv/wk_t0.txt). AUSPAC_WK=ported restores the carry.\n"
"r35_eq = r35_port*pv_bu/(1 - r35_bw);\n"
"if ~r35_ship && ~strcmp(getenv('AUSPAC_WK'), 'ported')\n"
"    set_param_value('au_w_kappa', r35_eq); r35_tag = sprintf('NOT adopted; the reference''s slope ships on the simulated regressor (ROW WK): kappa_w x %.12f / (1 - beta_w) = %.4f, t of the estimate against it %+.2f', pv_bu, r35_eq, (r35_b - r35_eq)/r35_se);\n"
"end\n")
open(p, 'w', encoding='utf-8').write(t.replace(a, b)); print('ROW WK applied to %s: wages.m, the reference slope on the simulated regressor' % ROOT)

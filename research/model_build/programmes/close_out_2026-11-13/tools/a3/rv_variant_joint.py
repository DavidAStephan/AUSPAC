#!/usr/bin/env python3
"""rv_variant_joint.py -- write a VARIANT of batch RV's three-row candidate joint (rows RK, PHT, NR; row WK off) for a read in the dev workspace.
    python3 rv_variant_joint.py <base joint> <out joint> [nr_off] [pht_off] [wk_on]
nr_off: the NFA valuation term back on the gap alone; pht_off: the three house-price parameters back at TR2L1's; wk_on: the wage slope of row WK.
Every anchor is asserted once. Row RK is in the baseline (AUSPAC_REBASE_RPK=0 in the environment), not in the joint."""
import sys
t = open(sys.argv[1], encoding='utf-8').read(); opts = sys.argv[3:]
def sub(old, new):
    global t
    assert t.count(old) == 1, '%d x %s' % (t.count(old), old[:60]); t = t.replace(old, new)
if 'nr_off' in opts: sub('au_nfa_reval*(AU_S_BAR+AU_S_GAP-AU_S_GAP(-1)-AU_S_BAR(-1))', 'au_nfa_reval*(AU_S_GAP-AU_S_GAP(-1))')
if 'pht_off' in opts:
    sub('au_alpha_ph_hd = 0.5245542774770174;', 'au_alpha_ph_hd = 0.1408904278021261;')
    sub('au_lambda_ph = 0.1129261577814101;', 'au_lambda_ph = 0.03033092162816333;')
    sub('au_rho_ph = 0.5049633885873178;', 'au_rho_ph = 0.5645399861538045;')
if 'wk_on' in opts: sub('au_w_kappa = 289.8781;', 'au_w_kappa = 917.0283152662644;')
open(sys.argv[2], 'w', encoding='utf-8').write(t); print('variant joint written: %s' % ' '.join(opts or ['base']))

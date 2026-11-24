#!/usr/bin/env python3
"""sw_W_patch.py <workspace joint.mod> -- PROGRAMME SW, STAGE EM2 (external balance through wealth in consumption, AUS-M's VMZ). A TEST PATCH FOR THE DEV
WORKSPACE ONLY (asserted). It REOPENS the closed `kappa_nfa = 0` (register §5) under the principal's word of 2026-11-24 ("yes", on stages/S3E.md EM2).
RUN AFTER sw_A_patch.py, whose AU_NFD_L (NFA's shortfall from its anchor, net of its own no-shock path, % of quarterly GDP) it reads; sw_A's own legs stay
off (sw_a1 = sw_theta_x = sw_k_x = 0). The household consumption target gains
    - sw_nf_on*sw_c_nfa*AU_NFD_L/400
/400 is the visible bridge from % of QUARTERLY GDP to a fraction of ANNUAL GDP. sw_c_nfa is d log C* per unit of net foreign wealth over annual GDP,
i.e. the marginal propensity to consume out of wealth over the consumption share of GDP (an MPC 0.05 with a share 0.5 gives 0.10; the model's own
housing-wealth loading au_c_w 0.1 on a log wealth gap, with household net worth near 6 x GDP, implies about 0.017). A shortfall LOWERS consumption.
The gate sw_nf_on is the A patch's (the reference pass switches it off), so the launch path is unchanged by construction."""
import re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
assert re.search(r'\bAU_NFD_L\b', t), 'sw_W_patch: run sw_A_patch.py first (AU_NFD_L is absent)'
assert not re.search(r'\bsw_c_nfa\b', t), 'sw_c_nfa already exists'
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
t = sub(t, '+au_c_w*AU_WEALTH_GAP(-1)+au_hh3_on*', '+au_c_w*AU_WEALTH_GAP(-1)-sw_nf_on*sw_c_nfa*AU_NFD_L/400+au_hh3_on*', 'the consumption target')
t = sub(t, '\n\tsw_nf_on\n', '\n\tsw_nf_on\n\tsw_c_nfa\n', 'the parameter declaration')
t = sub(t, '\nsw_nf_on = 1;', '\nsw_nf_on = 1;\nsw_c_nfa = 0;', 'the parameter value')
open(p, 'w', encoding='utf-8').write(t)
print('sw_W_patch: NFA in the consumption target installed, gated off (sw_c_nfa = 0)')

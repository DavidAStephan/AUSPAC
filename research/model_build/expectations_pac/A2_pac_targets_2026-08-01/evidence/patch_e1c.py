#!/usr/bin/env python3
"""Patch au_pac.mod parameter assignments for the E1-c sub-variants.

Sub-variant (a) v_e1c_struct: pure-cointegration STRUCTURE, current magnitudes.
  rho_c_aux 0.581 -> 0 ; a_c_y 0.419 -> 1.0 (LR anchor elasticity preserved at 1);
  every other c_hat leg loading multiplied by k = 1/(1-0.581) = 1/0.419 so the
  LR loading a_x/(1-rho) is unchanged leg by leg.

Sub-variant (b) v_e1c_ecb: same structure, ECB-magnitude OCOR income legs.
  OCOR mapping (ECBMC_vs_AUSPAC_GN_UPGRADE_COMPARISON_2026-06-21.md sec 4):
    log OCOR = log TWR + b_l*(EDIRL-TWR) + b_t*(DIRT-TWR) + b_p*(EDIRP-TWR)
  in gap space => (1-b_l-b_t-b_p)*wealth_gap + b_l*wt_gap + b_t*tr_gap + b_p*prop_gap.
  Loadings: b_l=0.82 (AU EG estimate t=12.2, coincides with ECB ~0.8),
  b_t=0.11 (AU t=3.5), b_p=0 EXCLUDED (AU net property estimate -0.044 t=-2.8:
  SIGNIFICANT wrong-signed -> never-impose-against-significant-estimate rule).
  Wealth base = 1-0.82-0.11 = 0.07. Anchor (a_c_y=1) kept: gaps are SS=0 so the
  permanent-income LR closure must ride the potential anchor, not the cyclical legs.
"""
import re, sys

k = 1.0 / 0.419  # 2.3866348448687353

COMMON = {  # (old_literal, new_value)
    'rho_c_aux': ('0.581', '0.0'),
    'a_c_y':     ('0.419', '1.0'),
    'a_c_i':     ('-0.48', repr(-0.48 * k)),
    'a_c_pi':    ('0.48',  repr(0.48 * k)),
    'a_c_yh':    ('0.419', '1.0'),
    'a_c_PAYG':  ('-0.1',  repr(-0.1 * k)),
}
STRUCT = {
    'a_c_w':   ('0.05', repr(0.05 * k)),
    'beta_cl': ('0.03', repr(0.03 * k)),
    'beta_ct': ('0.02', repr(0.02 * k)),
}
ECB = {
    'a_c_w':   ('0.05', '0.07'),
    'beta_cl': ('0.03', '0.82'),
    'beta_ct': ('0.02', '0.11'),
}

def patch(path, table):
    src = open(path).read()
    for name, (old, new) in table.items():
        pat = re.compile(r'^(%s\s*=\s*)%s(\s*;)' % (re.escape(name), re.escape(old)),
                         re.M)
        src, nsub = pat.subn(lambda m: m.group(1) + new + m.group(2), src, count=1)
        if nsub != 1:
            sys.exit('PATCH FAIL: %s (%s -> %s) matched %d times in %s'
                     % (name, old, new, nsub, path))
        print('  %-10s %-8s -> %s' % (name, old, new))
    open(path, 'w').write(src)

if __name__ == '__main__':
    path, which = sys.argv[1], sys.argv[2]
    table = dict(COMMON)
    table.update(STRUCT if which == 'struct' else ECB)
    print('patching %s (%s):' % (path, which))
    patch(path, table)
    print('OK')

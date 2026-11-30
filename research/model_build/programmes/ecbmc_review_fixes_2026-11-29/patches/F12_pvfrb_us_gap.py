#!/usr/bin/env python3
"""F12 (register 1.-1226): AU_PV_FRB's loading on the belief US output gap, re-derived on the LIVE US laws (per PERCENT of gap, on the /100 form).
Tier D patch: python3 F12_pvfrb_us_gap.py <joint path>. The X_AU_FRBREF history is NOT rebuilt here (Tier D): read shock responses, not levels."""
import re, sys
p = sys.argv[1]; t = open(p).read()
g = lambda n: float(re.search(r'(?m)^' + n + r'\s*=\s*([-+0-9.eE]+)\s*;', t).group(1))
al, be, lam, kap, b, rho = g('au_alpha_i_us'), g('au_beta_i_us'), g('au_lambda_pi_us'), g('au_kappa_pi_us'), 0.92, 0.8954
assert t.count('\tAU_BS_YHAT_US =  AU_BS_YHAT_US(-1)*0.8954+res_bs_yhat_us;') == 1
L = -b*be/(1 - b*rho) + kap*(1 - b*b*al)/((1 - b*lam)*(1 - b*rho))   # per percent: the rule's gap leg, plus US inflation's response to the gap net of the rule's response to it
old = '-17.792622685325*AU_BS_YHAT_US/100'
assert t.count(old) == 1, 'F12: the stored loading is not the one the patch was written for'
new = '%+.12f*AU_BS_YHAT_US/100' % (100*L)
open(p, 'w').write(t.replace(old, new)); print('F12: AU_PV_FRB US-gap loading', old, '->', new)

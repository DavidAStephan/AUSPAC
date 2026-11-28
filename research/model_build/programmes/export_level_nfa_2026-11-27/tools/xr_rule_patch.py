#!/usr/bin/env python3
"""xr_rule_patch.py <workspace joint.mod> -- programme XN, run XR1 (2026-11-28): ECB-BASE's rule in AUSPAC's rule equation, A TEST PATCH FOR THE
DEV WORKSPACE ONLY (asserted). ECB-BASE eq. 48, Table D.15: i = 0.8 i(-1) + 0.2 (pibar + rbar) + 0.2*1.9*(inflation gap) + 0.025*d(inflation)
+ 0.5*d(output gap), rates annualised. In AUSPAC's units (rate and inflation in % a quarter, AU_Y_GAP a fraction) and timing (lagged arguments):
    AU_I_GAP = rho*AU_I_GAP(-1) + pi_r*AU_PI_GAP_TAR(-1) + u_r*AU_U_GAP(-1)
               + au_ecb_dpi*(AU_PI_GAP_TAR(-1)-AU_PI_GAP_TAR(-2)) + au_ecb_dy*100*(AU_Y_GAP(-1)-AU_Y_GAP(-2)) + res
The two change terms are added with ZERO coefficients; a variant sets rho 0.8, pi_r 0.38, u_r 0, au_ecb_dpi 0.025, au_ecb_dy 0.125 (0.5/4)."""
import re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'dev workspace only'
t = open(p, encoding='utf-8').read()
for n in ('au_ecb_dpi', 'au_ecb_dy'): assert not re.search(r'\b' + n + r'\b', t), n + ' exists'
old = '+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP;'; assert t.count(old) == 1
t = t.replace(old, '+au_taylor_u_r*AU_U_GAP(-1)+au_ecb_dpi*(AU_PI_GAP_TAR(-1)-AU_PI_GAP_TAR(-2))+au_ecb_dy*100*(AU_Y_GAP(-1)-AU_Y_GAP(-2))+res_AU_I_GAP;')
a = '\n\tau_ga_sh\n'; assert t.count(a) == 1; t = t.replace(a, '\n\tau_ga_sh\n\tau_ecb_dpi\n\tau_ecb_dy\n')
b = '\nau_ga_sh = 0.2233;'; assert t.count(b) == 1; t = t.replace(b, '\nau_ecb_dpi = 0;\nau_ecb_dy = 0;\nau_ga_sh = 0.2233;')
open(p, 'w', encoding='utf-8').write(t); print('XR patch: the rule carries the two change terms at zero')

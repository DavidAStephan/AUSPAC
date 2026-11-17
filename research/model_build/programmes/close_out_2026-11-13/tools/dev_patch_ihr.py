"""dev_patch_ihr.py -- Tier D patch (2026-11-16 night): row IHR, the dwelling-investment target in the reference models' form (sizing form).
Adds a house-price level leg to AU_IH_TARGET: au_ihr_ph*(real established house price gap - new-dwelling price relative to consumption), the
ECB-BASE object (house price over the residential-investment deflator), at a new parameter au_ihr_ph declared 0 so that DEV_SET / DEV_SWEEP can
switch it. The user-cost part is carried by DEV_SET on the companion's real-rate pair (au_ih_hat_i, au_ih_hat_pi). The level of the target shifts
with the leg; the dev tier reads deviations from the variant's own no-shock path. h is NOT re-minted here (the landing form goes through the pilot).
Usage (run_dev.sh DEV_PATCH): python3 dev_patch_ihr.py <joint.mod>"""
import re, sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
old = 'AU_IH_TARGET =  AU_IH_O+AU_IH_HAT*au_ih_hat_w;'
assert t.count(old) == 1, 'IHR: the target line occurs %d times' % t.count(old)
t = t.replace(old, 'AU_IH_TARGET =  AU_IH_O+AU_IH_HAT*au_ih_hat_w+au_ihr_ph*(AU_PH_GAP(-1)-(AU_P_IH_L(-1)-AU_P_C_L(-1))/100);')
t, n = re.subn(r'(?m)^parameters\n', 'parameters\n\tau_ihr_ph\n', t, count=1); assert n == 1
import os
t, n = re.subn(r'(?m)^model;', 'au_ihr_ph = %s;\nmodel;' % os.environ.get('IHR_PH', '0'), t, count=1); assert n == 1
for nm, ev in (('au_ih_hat_i', 'IHR_HI'), ('au_ih_hat_pi', 'IHR_HPI'), ('au_ecm_pac_ih', 'IHR_EC'), ('au_alpha_ph_r', 'IHR_APR'), ('au_ih_ceg', 'IHR_CEG')):
    if os.environ.get(ev):   # env overrides (DEV_SET runs before the patch and cannot see au_ihr_ph)
        t, n = re.subn(r'(?m)^%s\s*=\s*[^;]*;' % nm, '%s = %s;' % (nm, os.environ[ev]), t); assert n == 1, (nm, n); print('IHR: %s = %s' % (nm, os.environ[ev]))
open(p, 'w', encoding='utf-8').write(t); print('IHR sizing patch applied')

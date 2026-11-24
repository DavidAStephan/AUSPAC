#!/usr/bin/env python3
"""rv_inv_pibar_patch.py <joint.mod> -- INVESTIGATION VARIANT (2026-11-23, ruling R468; a read, never applied to the live tree): the wage equation's
anchor weight on the PERCEIVED inflation target AU_PIBAR (ECB-BASE's form, the anchor before row WT) instead of the target path. One anchor, asserted."""
import sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
old = 'au_w_anchor*(au_pi_ss+AU_PITAR_DEV)/100'; n = t.count(old)
assert n == 1, 'wage anchor term occurs %d times' % n
assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
open(p, 'w', encoding='utf-8').write(t.replace(old, 'au_w_anchor*AU_PIBAR/100')); print('wage anchor -> AU_PIBAR')

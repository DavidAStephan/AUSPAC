# is_dev_patch_ynm.py -- programme IS, Tier D for row IS3 (the market-gap state's sector boundary) in the generated joint: AU_YHAT_DOM reads non-resource
# non-farm exports (AU_X_NR) instead of total exports, and loses the mining-inventory gap-share change AU_IV_M - AU_IV_M(-1) (not in GDP). au_ldsh_x is set
# to the launch X_NR/YER share by DEV_SET. Run by run_dev.sh as `python3 is_dev_patch_ynm.py <workspace joint>`; anchors asserted once each.
import sys
p = sys.argv[1]; t = open(p).read()
for old, new in (('AU_YHAT_DOM =  AU_IV_M-AU_IV_M(-1)+AU_IV_GAP', 'AU_YHAT_DOM =  AU_IV_GAP'),
                 ('+(diff(log(AU_X))-AU_G_QNM/100)*au_ldsh_x-', '+(diff(log(AU_X_NR))-AU_G_QNM/100)*au_ldsh_x-')):
    assert t.count(old) == 1, 'anchor %r found %d times' % (old[:50], t.count(old)); t = t.replace(old, new)
open(p, 'w').write(t); print('IS3 patch: AU_YHAT_DOM on AU_X_NR, AU_IV_M out')

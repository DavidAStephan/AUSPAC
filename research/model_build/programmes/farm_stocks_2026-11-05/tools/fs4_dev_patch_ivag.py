# fs4_dev_patch_ivag.py -- FS4 Tier D (R414 step 3 only): AU_IV_AG out of AU_YHAT_DOM and AU_Q_DIV_L in the generated joint. Run by run_dev.sh as
# `python3 fs4_dev_patch_ivag.py <workspace joint>`; anchors asserted once each.
import sys
p = sys.argv[1]; t = open(p).read()
for old, new in (('AU_YHAT_DOM =  AU_IV_M-AU_IV_M(-1)+AU_IV_AG-AU_IV_AG(-1)+AU_IV_GAP', 'AU_YHAT_DOM =  AU_IV_M-AU_IV_M(-1)+AU_IV_GAP'),
                 ('+AU_IV_GAP-AU_IV_GAP(-1)+AU_IV_AG-AU_IV_AG(-1)+AU_IV_M-AU_IV_M(-1);', '+AU_IV_GAP-AU_IV_GAP(-1)+AU_IV_M-AU_IV_M(-1);')):
    assert t.count(old) == 1, 'anchor %r found %d times' % (old[:50], t.count(old)); t = t.replace(old, new)
open(p, 'w').write(t); print('FS4 patch: AU_IV_AG out of AU_YHAT_DOM and AU_Q_DIV_L')

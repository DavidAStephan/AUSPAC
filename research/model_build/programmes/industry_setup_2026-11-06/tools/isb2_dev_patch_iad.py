# isb2_dev_patch_iad.py -- programme IS batch B, Tier D for row IS8 (review M5) in the generated joint: the export leg of the import-demand index
# AU_IAD_L un-blended into resource, non-resource non-farm and farm exports at the IO bridge's within-leg value shares and import contents (the leg
# total w_iad_x 0.1316489 kept: 0.0429252 + 0.0824974 + 0.0062264). Tier D keeps the record's launch (the index LEVEL shifts; IRFs are deviations).
import sys
p = sys.argv[1]; t = open(p).read()
old = '+w_iad_x*log(AU_X)+w_iad_ig*log(AU_IG)+res_AU_IAD_L;'
new = '+0.042925190452*log(AU_X_RES)+0.082497354905*log(AU_X_NR)+0.006226351375*log(AU_X_AG)+w_iad_ig*log(AU_IG)+res_AU_IAD_L;'
assert t.count(old) == 1, 'anchor found %d times' % t.count(old); t = t.replace(old, new)
open(p, 'w').write(t); print('IS8 patch: AU_IAD_L export leg un-blended')

#!/usr/bin/env python3
"""dev_patch_fc3.py -- Tier D patch for ROW FC3 (programme CO follow-up, 2026-11-14): the GST gap is a FRACTION, the consumer-price law is
in per cent a quarter, so its GST term needs a visible *100 bridge. Usage (run_dev.sh DEV_PATCH): python3 dev_patch_fc3.py <joint.mod>"""
import sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
old = '+AU_TAU_GST_GAP*au_pc_gst+'
assert t.count(old) == 1, 'FC3: the GST term of AU_PI_C occurs %d times' % t.count(old)
i = t.index(old); ln = t[t.rfind('\n', 0, i) + 1:i]
assert ln.lstrip().startswith('AU_PI_C ='), 'FC3: the GST term is not on the AU_PI_C line'
open(p, 'w', encoding='utf-8').write(t.replace(old, '+100*AU_TAU_GST_GAP*au_pc_gst+'))
print('FC3: AU_PI_C reads 100*AU_TAU_GST_GAP*au_pc_gst')

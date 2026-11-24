#!/usr/bin/env python3
"""sw_patch_set.py <workspace joint> -- PROGRAMME SW: the DEV_PATCH wrapper for Tier D. run_dev.sh applies DEV_SET BEFORE DEV_PATCH, so parameters a
patch declares cannot be set through DEV_SET. This runs each patch in SW_PATCH_LIST (space-separated) on the joint, then rewrites the assignment lines
given in SW_SET ('name=value,...'; exactly one line per name, asserted)."""
import os, re, subprocess, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'dev workspace only'
for pt in os.environ.get('SW_PATCH_LIST', '').split():
    subprocess.run([sys.executable, pt, p], check=True)
kv = os.environ.get('SW_SET', '').strip()
if kv:
    t = open(p, encoding='utf-8').read()
    for item in kv.split(','):
        n, v = [s.strip() for s in item.split('=')]
        rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
        assert len(hits) == 1, 'SW_SET: %s has %d assignment lines' % (n, len(hits))
        print('SW_SET %s: %s -> %s' % (n, hits[0][1].strip(), v)); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
    open(p, 'w', encoding='utf-8').write(t)

#!/usr/bin/env python3
"""devpatch_clone_joint.py <workspace joint> -- Tier D DEV_PATCH for five-fixes RUN B, variant J4 (the re-minted joint): replaces the
workspace joint with the joint the scratch clone's pilot built (FF_JOINT; price speed 0.024, consumption speed 0.07, hours speed 0.162838,
each with its expectation weights re-minted and the dependent coefficients re-estimated or re-derived by the pipeline), then sets the
coefficients that need no re-mint from FF_SET ("name=value,..."; exactly one assignment line per name, as DEV_SET). Refuses the live joint."""
import os, re, shutil, sys, filecmp
dst = sys.argv[1]; src = os.environ['FF_JOINT']; kv = os.environ.get('FF_SET', '')
assert 'Documents/AUSPAC/auspac' not in os.path.realpath(dst), 'refusing to write the live joint'
assert os.path.isfile(src) and not filecmp.cmp(src, '/Users/davidstephan/Documents/AUSPAC/auspac/model/consumption_joint.mod', shallow=False), 'no clone joint, or it equals the record'
shutil.copyfile(src, dst); t = open(dst).read(); print('DEV_PATCH: workspace joint replaced by', src)
for item in [x for x in kv.split(',') if x.strip()]:
    n, v = [s.strip() for s in item.split('=')]
    rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
    assert len(hits) == 1, f'FF_SET: {n} has {len(hits)} assignment lines (expected 1)'
    print(f'FF_SET {n}: {hits[0][1].strip()} -> {v}'); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
open(dst, 'w').write(t)

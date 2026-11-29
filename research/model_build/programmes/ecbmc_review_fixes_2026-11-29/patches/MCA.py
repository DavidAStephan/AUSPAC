#!/usr/bin/env python3
"""MCA.py -- batch A of the 2026-11-29 review fixes on one joint, for ONE combined Tier D run: F01, F02, F03 (variant a), F04, F05 (variant a),
F10 items 2, 3, 5, 6, in that order. MCA_THETA=<value> also re-sets au_pcib_theta (the row AB rule's recalibration on the netted mining slot).
Run as: python3 MCA.py <path to a joint .mod>"""
import os, re, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); p = sys.argv[1]
env = dict(os.environ, F10_ITEMS='2,3,5,6')
for k in ('F03_VARIANT', 'F04_VARIANT', 'F05_VARIANT'): env.pop(k, None)
for f in ('F01', 'F02', 'F03', 'F04', 'F05', 'F10'):
    r = subprocess.run([sys.executable, os.path.join(here, f + '.py'), p], env=env, capture_output=True, text=True)
    print(r.stdout.strip()[-400:]); assert r.returncode == 0, f'MCA: {f} failed: {r.stderr[-600:]}'
th = os.environ.get('MCA_THETA')
if th:
    t = open(p).read(); n = len(re.findall(r'(?m)^au_pcib_theta = 0\.185552;', t)); assert n == 1, f'MCA: au_pcib_theta assignment found {n} times'
    t = re.sub(r'(?m)^au_pcib_theta = 0\.185552;', f'au_pcib_theta = {float(th):.6g};', t); open(p, 'w').write(t); print(f'MCA: au_pcib_theta = {float(th):.6g}')
print('MCA: DONE')

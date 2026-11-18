#!/usr/bin/env python3
"""dev_patch_inv.py -- the combined Tier D wrapper for programme A3 group INV (spec specs/a3/INV.md).
INV_PATCHES = a comma list of f1, f2, f3 (default f1,f2,f3), applied in that order to ONE joint; each reads its own INV_F* variables
(see dev_patch_inv_f1/f2/f3.py). The three edit different lines (f1: the hat laws or AU_YHAT_NM; f2: AU_IB_NM_TARGET; f3: AU_IB_NM_O or
AU_IB_NM_TARGET, appended), so the order does not change the result; every anchor is asserted.
Usage (run_dev.sh DEV_PATCH): INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=1 python3 dev_patch_inv.py <joint.mod>"""
import importlib, os, sys
sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
import inv_common as C

p = sys.argv[1]
sel = [s.strip() for s in (os.environ.get('INV_PATCHES') or 'f1,f2,f3').split(',') if s.strip()]
assert sel and all(s in ('f1', 'f2', 'f3') for s in sel) and len(set(sel)) == len(sel), 'INV: INV_PATCHES must list f1, f2, f3 (each once)'
t = open(p, encoding='utf-8').read()
for s in ('f1', 'f2', 'f3'):
    if s in sel:
        t = importlib.import_module('dev_patch_inv_' + s).apply(t, p)
C.write(p, t, 'INV (%s)' % ','.join(sel))

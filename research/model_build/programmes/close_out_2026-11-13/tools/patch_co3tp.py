#!/usr/bin/env python3
"""Tier D patch, Programme CO row CO3 (term-premium arm), variant TPb: the business-investment belief pe_ibhat gains a term-premium leg
(-0.00223889)*AU_TP_GAP(-1) at the spec's anchor.  Spec: specs/CO2_CO3_SPEC.md (CO3.5, 'TPb').  The persistence part (TPa) is DEV_SET only: see co3tp_dev_set.txt.
Usage: python3 patch_co3tp.py <joint.mod>      (optional env CO3_TP_COEF overrides the coefficient, default -0.00223889)"""
import os, re, sys

p = sys.argv[1]; t = open(p).read()
coef = os.environ.get('CO3_TP_COEF', '-0.00223889'); float(coef)
rows = [l for l in t.split('\n') if re.match(r'\s*pe_ibhat\s*=', l)]
assert len(rows) == 1, f'patch_co3tp: pe_ibhat has {len(rows)} equations (expected 1)'
assert 'AU_TP_GAP' not in rows[0], 'patch_co3tp: pe_ibhat already carries AU_TP_GAP -- refusing (idempotence guard)'
anchor = 'h_pac_binv_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);'
assert t.count(anchor) == 1 and anchor in rows[0], f'patch_co3tp: anchor found {t.count(anchor)} times (expected 1, inside pe_ibhat)'
assert len(re.findall(r'(?m)^\s*AU_TP_GAP\s*=', t)) == 1, 'patch_co3tp: AU_TP_GAP must be an endogenous with exactly one equation'
t = t.replace(anchor, f'h_pac_binv_component2_var_AU_PI_M_lag_1*AU_PI_M(-1)+({coef})*AU_TP_GAP(-1);')
open(p, 'w').write(t); print(f'patch_co3tp: pe_ibhat gains +({coef})*AU_TP_GAP(-1); no new names')

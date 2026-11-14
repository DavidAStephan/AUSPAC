#!/usr/bin/env python3
"""Tier D patch, Programme CO row CO2 (finding E7): the consumption income expectation pe_yh forecasts the LIVE income leg
AU_PV_YH, not the companion's y_t.  Spec: research/model_build/programmes/close_out_2026-11-13/specs/CO2_CO3_SPEC.md (CO2.4).
Usage:  CO2_VARIANT=iii|ii|off python3 patch_co2.py <joint.mod>      (default iii; CO2_VAR is accepted as a fallback name)
  iii = row 2.3's own decomposition (spec recommendation); ii = the companion VAR's own expectation; off = same structure, au_cyx_on = 0 (null control).
New state AU_YHD = AU_YH_RATIO - X_AU_YHPREF (gap form, zero on history and on the no-shock path); new parameters au_cyx_on/y1/y2/p1/p2.
Run with AUSPAC_SCRATCH_ZERO_FILL=1 (AU_YHD has no history in the dbase).  Tier D cannot add the auspac_baseline.m gate line (spec CO2.4)."""
import os, re, sys

p = sys.argv[1]; t = open(p).read()
var = (os.environ.get('CO2_VARIANT') or os.environ.get('CO2_VAR') or 'iii').strip()
assert var in ('iii', 'ii', 'off'), f'patch_co2: CO2_VARIANT must be iii, ii or off, got {var!r}'
assert 'AU_YHD' not in t and 'au_cyx_' not in t, 'patch_co2: the joint already carries AU_YHD / au_cyx_* -- refusing (idempotence guard)'

def pv(name):
    m = re.findall(r'(?m)^\s*' + re.escape(name) + r'\s*=\s*([-+0-9.eE]+)\s*;', t)
    assert len(m) == 1, f'patch_co2: {name} has {len(m)} assignment lines (expected 1)'
    return float(m[0])

# ---- coefficients: the spec's CO2.2 algebra from the joint's own values; the spec's printed 8-digit values are the cross-check
a0 = pv('au_ecm_pac_consumption'); hy = pv('h_pac_consumption_component4_var_AU_YH_RATIO_lag_1')
assert pv('au_yp_on') == 1, 'patch_co2: au_yp_on must be 1 in the joint (the coefficients assume the P term is live)'
mw = re.findall(r'(?m)^\s*AU_PV_YH\s*=\s*AU_YH_RATIO\(-1\)\*([0-9.]+)\+', t)
assert len(mw) == 1, f'patch_co2: AU_PV_YH equation (income-ratio weight w) found {len(mw)} times (expected 1)'
w = float(mw[0])
assert abs(a0 - 0.12) < 1e-12 and abs(w - 0.569638212343) < 1e-12 and abs(hy + 0.02568818709458783) < 1e-12, \
    f'patch_co2: a0/w/h_y differ from the spec record (a0 {a0}, w {w}, h_y {hy})'
d0 = a0                      # spec CO2.2(c): d0 = 0.12000000 = a0 exactly
d1 = 0.10351152              # spec CO2.2(c) (PAC weight, hVectors port; 8 digits)
y2 = -d0 * w; p2 = -d0 * (1 - w)          # common to (ii) and (iii)
if var in ('iii', 'off'):
    y1 = w * (d0 - d1) - hy; p1 = d0 * (1 - w) + d1 * w
    spec = dict(y1=0.03508066, y2=-0.06835659, p1=0.11060753, p2=-0.05164341)
    assert abs((y1 + y2 + p1 + p2) + hy) < 1e-12, 'patch_co2: (iii) long-run property sum(correction) + h_y = 0 failed'
else:                        # (ii): the companion's own VAR; spec h = 0.06537529*y(-1) -0.06835659*y(-2) +0.03940530*P(-1) -0.05164341*P(-2), less h_y*y(-1)
    y1 = 0.06537529 - hy; p1 = 0.03940530
    spec = dict(y1=0.09106348, y2=-0.06835659, p1=0.03940530, p2=-0.05164341)
for k, v in dict(y1=y1, y2=y2, p1=p1, p2=p2).items():
    assert abs(v - spec[k]) < 2e-8, f'patch_co2: coefficient {k} {v:.10f} differs from the spec value {spec[k]}'
on = 0 if var == 'off' else 1

def once(s, what):
    assert t.count(s) == 1, f'patch_co2: anchor "{what}" found {t.count(s)} times (expected 1)'

# ---- edit 1: the pe_yh equation end
a1 = 'h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1);'; once(a1, 'pe_yh equation end')
t = t.replace(a1, 'h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1)'
              '+au_cyx_on*(au_cyx_y1*AU_YHD(-1)+au_cyx_y2*AU_YHD(-2)+au_cyx_p1*AU_YHP(-1)+au_cyx_p2*AU_YHP(-2));')
print('patch_co2: pe_yh gains au_cyx_on*(y1*AU_YHD(-1)+y2*AU_YHD(-2)+p1*AU_YHP(-1)+p2*AU_YHP(-2))')
# ---- edit 2: the new state's equation, after AU_YHP's
a2 = 'AU_YHP =  au_yp_rho*AU_YHP(-1)+(1-au_yp_rho)*(AU_YH_RATIO-X_AU_YHPREF);'; once(a2, 'AU_YHP equation')
t = t.replace(a2, a2 + "\n\n\t[blockname='',name='AU_YHD']\n\tAU_YHD =  AU_YH_RATIO-X_AU_YHPREF;")
print('patch_co2: equation AU_YHD = AU_YH_RATIO-X_AU_YHPREF added')
# ---- declarations and assignments
def sub1(rx, repl, what):
    global t
    t, n = re.subn(rx, repl, t, count=1, flags=re.M); assert n == 1, f'patch_co2: {what} anchor not found'
sub1(r'^var\n', 'var\n\tAU_YHD\n', 'var block'); print('patch_co2: var AU_YHD declared')
sub1(r'^parameters\n', 'parameters\n' + ''.join(f'\t{n}\n' for n in ('au_cyx_on', 'au_cyx_y1', 'au_cyx_y2', 'au_cyx_p1', 'au_cyx_p2')), 'parameters block')
print('patch_co2: parameters au_cyx_on au_cyx_y1 au_cyx_y2 au_cyx_p1 au_cyx_p2 declared')
asg = (f'au_cyx_on = {on};   // ROW CO2 (Tier D, variant {var}): pe_yh forecasts the live income leg AU_PV_YH\n'
       f'au_cyx_y1 = {y1:.16g};   // ROW CO2: coefficient on AU_YHD(-1)\n'
       f'au_cyx_y2 = {y2:.16g};   // ROW CO2: coefficient on AU_YHD(-2)\n'
       f'au_cyx_p1 = {p1:.16g};   // ROW CO2: coefficient on AU_YHP(-1)\n'
       f'au_cyx_p2 = {p2:.16g};   // ROW CO2: coefficient on AU_YHP(-2)\n')
assert t.count('\nmodel;') == 1, 'patch_co2: "model;" anchor not unique'
t = t.replace('\nmodel;', '\n' + asg + 'model;', 1)
print(f'patch_co2: assignments au_cyx_on={on} y1={y1:.8f} y2={y2:.8f} p1={p1:.8f} p2={p2:.8f} (variant {var})')
open(p, 'w').write(t); print(f'patch_co2: DONE, variant {var}')

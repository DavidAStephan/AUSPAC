#!/usr/bin/env python3
"""Tier D patch, Programme CO row CO6: the consumption PAC host is homogeneous in trend growth.  The host gains
  +au_gnt_on*au_gnt_c*(AU_G_QNM-<REF>)/100       (spec CO4_CO5_CO6_SPEC.md CO6.4; kappa_c = 1 - L1 - GN - sum tw*h(target growth), computed from the joint)
Usage: [CO6_REF=world|xref] [CO6_ON=1|0] python3 patch_co6.py <joint.mod>
REFERENCE (<REF>):
  world (default, the Tier D treatment): AU_G_WORLD, an EXISTING varexo.  The spec's X_AU_GQREF needs (a) a dbase history column and (b) the
    auspac_baseline.m copy line; Tier D re-syncs auspac/ from the live tree, so neither can exist (and ZERO_FILL covers endogenous names only).
    AU_G_WORLD is set by auspac_baseline.m:963-967 to the SAME expression as AU_G_QNM (X0 = 100*(g_eff+g_lsup), default bgp modes), so on the
    no-shock projection AU_G_QNM - AU_G_WORLD = 0 exactly; on history it is 0.75 - 1.2994 (absorbed by the recomputed residual).  The ramp of
    extra_arms_probe.m (:43-45) shifts only the AU_EFF_L and AU_G_QNM columns, so AU_G_WORLD is NOT moved and the ramp is NOT cancelled.
  xref: the spec's literal text, X_AU_GQREF declared varexo.  Needs the history column and the baseline line: for a clone/landing, will not run in Tier D.
CO6_ON=0 sets au_gnt_on = 0 (null control)."""
import os, re, sys

p = sys.argv[1]; t = open(p).read()
ref = (os.environ.get('CO6_REF') or 'world').strip(); on = os.environ.get('CO6_ON', '1').strip()
assert ref in ('world', 'xref'), f'patch_co6: CO6_REF must be world or xref, got {ref!r}'
assert on in ('0', '1'), 'patch_co6: CO6_ON must be 0 or 1'
assert 'au_gnt_' not in t and 'X_AU_GQREF' not in t, 'patch_co6: the joint already carries au_gnt_* / X_AU_GQREF -- refusing (idempotence guard)'
REF = 'AU_G_WORLD' if ref == 'world' else 'X_AU_GQREF'

def pv(name):
    m = re.findall(r'(?m)^\s*' + re.escape(name) + r'\s*=\s*([-+0-9.eE]+)\s*;', t)
    assert len(m) == 1, f'patch_co6: {name} has {len(m)} assignment lines (expected 1)'
    return float(m[0])

# ---- kappa_c, the spec's formula (CO6.4) on this joint's own assignments
hn = re.findall(r'(?m)^(h_pac_consumption_component(\d)_var_AUX_DIFF_\d+_lag_1)\s*=', t)
assert len(hn) == 5, f'patch_co6: expected five component target-growth h\'s, found {len(hn)}'
tw = {'1': 1.0, '2': pv('au_c_tw_i'), '3': pv('au_c_tw_pi'), '4': pv('au_c_tw_yh'), '5': pv('au_c_tw_tau')}
hg = sum(tw[k] * pv(nm) for nm, k in hn)
kc = 1 - pv('au_hh_cor_pac_L1') - pv('pac_consumption_component1_pac_growth_neutrality_correction') - hg
assert 0 < kc < 1 and abs(kc - 0.8555) < 2e-4, f'patch_co6: kappa {kc:.6f} not the spec value 0.8555'

anchor = 'pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))'
assert t.count(anchor) == 1, f'patch_co6: host anchor found {t.count(anchor)} times (expected 1)'
if ref == 'world':
    assert len(re.findall(r'(?m)^\t' + REF + r'$', t)) == 1, f'patch_co6: {REF} is not declared exactly once'
t = t.replace(anchor, anchor + f'+au_gnt_on*au_gnt_c*(AU_G_QNM-{REF})/100')
print(f'patch_co6: consumption host gains +au_gnt_on*au_gnt_c*(AU_G_QNM-{REF})/100')

def sub1(rx, repl, what):
    global t
    t, n = re.subn(rx, repl, t, count=1, flags=re.M); assert n == 1, f'patch_co6: {what} anchor not found'
sub1(r'^parameters\n', 'parameters\n\tau_gnt_on\n\tau_gnt_c\n', 'parameters block'); print('patch_co6: parameters au_gnt_on au_gnt_c declared')
if ref == 'xref':
    sub1(r'^varexo\n', 'varexo\n\tX_AU_GQREF\n', 'varexo block'); print('patch_co6: varexo X_AU_GQREF declared')
asg = (f'au_gnt_on = {on};   // ROW CO6 (Tier D): consumption host homogeneous in trend growth, gap form (reference {REF})\n'
       f'au_gnt_c = {kc:.16g};   // ROW CO6: 1 - L1 - GN - sum tw*h(target growth), computed from this joint\'s own assignments\n')
assert t.count('\nmodel;') == 1, 'patch_co6: "model;" anchor not unique'
t = t.replace('\nmodel;', '\n' + asg + 'model;', 1)
print(f'patch_co6: assignments au_gnt_on={on} au_gnt_c={kc:.10f}')
open(p, 'w').write(t); print(f'patch_co6: DONE, reference {REF}')

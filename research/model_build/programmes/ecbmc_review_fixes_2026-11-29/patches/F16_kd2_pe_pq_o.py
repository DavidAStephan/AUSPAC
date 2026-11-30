#!/usr/bin/env python3
"""F16 (review 2026-11-30, row KD2 design): the price expectation pe_pq_o counts the capital-deepening leg ROW KD put in the target AU_PQ_O.
Known quarter: -ec*dKDEEP(-1). Future quarters under a level law with root lam (CALIBRATED: the capital root 1 - delta_k - g_y/100):
+ec*(1-lam)*b*(1-ec)/(1-b*(1-ec)*lam)*KDEEP(-1), b = 0.98. R0 and HY only (MCE differences the target). Usage: python3 F16_kd2_pe_pq_o.py <joint .mod> [known|future|both]"""
import sys, re
p = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else 'both'; t = open(p).read()
def val(n):
    m = re.search(r'(?m)^' + n + r'\s*=\s*([-+0-9.eE]+)\s*;', t); assert m, 'F16: ' + n + ' is not a literal'; return float(m.group(1))
a = val('au_ecm_pac_pq'); lam = 1 - val('au_delta_k') - val('au_g_y')/100; b = 0.98; h = val('h_pac_pq_component1_var_AUX_DIFF_10_lag_1')
phi = h/(a + b*(1-a)*h); assert abs(phi - (-0.0172)) < 2e-3, 'F16: control failed, AR %.5f' % phi
c1 = a*(1-lam)*b*(1-a)/(1 - b*(1-a)*lam); assert 0.005 < c1 < 0.02, c1
m = re.findall(r'(?m)^\tpe_pq_o =  [^\n]*AU_TAU_GST_GAP\(-1\);$', t); assert len(m) == 1, 'F16: the pe_pq_o line'
assert 'AU_KDEEP' not in m[0]
add = {'known': '-au_ecm_pac_pq*(AU_KDEEP(-1)-AU_KDEEP(-2))', 'future': '+%.15g*AU_KDEEP(-1)' % c1, 'both': '-au_ecm_pac_pq*(AU_KDEEP(-1)-AU_KDEEP(-2))+%.15g*AU_KDEEP(-1)' % c1}[mode]
open(p, 'w').write(t.replace(m[0], m[0][:-1] + '+au_kd_on*(' + add + ');')); print('F16 (%s): lam %.6f c1 %.6f phi %.5f' % (mode, lam, c1, phi))

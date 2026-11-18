#!/usr/bin/env python3
"""dev_patch_cl_f7.py -- Tier D patch, programme A3 group CL, finding 7 (audit 3, A1 F1; spec specs/a3/CL.md section F7).

The consumption host diff(log(AU_HH_COR)) has two short-run legs that read gaps whose TREND steps on the labour-supply arms:
  alpha_c_wb*diff(AU_WT_H_REAL_GAP(-1))   with AU_WT_H_REAL_GAP = AU_WB_L + ...,  AU_WB_L = log(AU_HH_DIR) - AU_ELS_L - const
  b3_c*AU_Y_GAP                           with AU_Y_GAP = log(AU_YER) - AU_YSTAR_L
A level step in AU_ELS_L (population, participation, trend hours, NAIRU, efficiency) enters diff(AU_WT_H_REAL_GAP) ONCE as -step although
no income fell. Two switches, set by environment variables (read at patch time; DEV_SET runs before this script):

  CL_F7_WAGE = 1 (default) | 0    the wage-and-transfer leg on ACTUAL real labour-income growth less the de-drift rate:
      alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1)) + au_cl_wg_on*(diff(AU_ELS_L(-1)) - AU_G_QNM(-1)/100))
    = alpha_c_wb*(diff(log(AU_HH_DIR(-1))) - AU_G_QNM(-1)/100 + au_alpha_wth_payg*diff(AU_TAU_PAYG_GAP(-2)) + diff(res_AU_WT_H(-1)))  [au_cl_wg_on = 1]
    AU_ELS_L and AU_G_QNM are exogenous-driven (AU_ELS_L = log(1-AU_UBAR_EFF/100)+AU_EFF_L+AU_LSUP_L; AU_UBAR_EFF = AU_USTAR_GAP+AU_UBAR,
    AU_USTAR_GAP an AR on its own residual), so on eps_i / eps_c / eps_g / eps_s / eps_tp / eps_pQ_nm the added term is IDENTICAL on the
    shocked and the no-shock path. The /100 is the visible bridge: AU_G_QNM is %/q (percent class), AU_ELS_L a log level (fraction class).
    CL_F7_WAGE=0 declares the switch at 0: the joint is then the record's equation with a zero term -- the NULL CONTROL of the patch text.
  CL_F7_GAP = keep (default) | diff | growth    the output-gap leg:
      keep   b3_c*AU_Y_GAP                                   (the record)
      diff   b3_c*diff(AU_Y_GAP)                             (FR-BDF 2019 eq. 61's object, the change of the gap; still carries a potential step once)
      growth b3_c*(diff(log(AU_YER)) - AU_G_QNM/100)         (output growth less the de-drift rate: no potential step at all)
    The coefficient stays b3_c: set it with DEV_SET (b3_c=0 strips the leg; FR-BDF 2019's 0.26 is a sensitivity).
No-shock path: the wage form shifts it only where diff(AU_ELS_L) differs from AU_G_QNM/100 on the projection (under auspac_baseline's 'bgp'
de-drift they are equal except while AU_USTAR_GAP decays from its launch value and at the first projection quarter); the dev tier reads
deviations from the variant's own no-shock path. The LANDING form is gap form with a reference exogenous (spec, section F7.4), which leaves
history and the no-shock path bit-identical. Usage (run_dev.sh DEV_PATCH): python3 dev_patch_cl_f7.py <joint.mod>"""
import os, re, sys

p = sys.argv[1]; t = open(p, encoding='utf-8').read()
wage = os.environ.get('CL_F7_WAGE', '1'); gap = os.environ.get('CL_F7_GAP', 'keep')
assert wage in ('0', '1'), 'CL_F7_WAGE must be 0 or 1, got %r' % wage
assert gap in ('keep', 'diff', 'growth'), 'CL_F7_GAP must be keep, diff or growth, got %r' % gap

# the host line, anchored on both legs together (one occurrence, on the AU_HH_COR host)
anc = '+b3_c*AU_Y_GAP+alpha_c_wb*diff(AU_WT_H_REAL_GAP(-1))+'
assert t.count(anc) == 1, 'CL F7: the host legs occur %d times' % t.count(anc)
i = t.index(anc); ln = t[t.rfind('\n', 0, i) + 1:t.find('\n', i)]
assert ln.lstrip().startswith('diff(log(AU_HH_COR)) ='), 'CL F7: the anchor is not on the AU_HH_COR host line'
# the objects the algebra relies on, asserted verbatim
for need in ('AU_WT_H_REAL_GAP =  AU_WB_L+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)+res_AU_WT_H;',
             'AU_WB_L =  log(AU_HH_DIR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L-au_wb_l_launch;',
             'AU_NSTAR_L =  AU_NSUP_L+log(1-AU_UBAR_EFF/100);',
             'AU_ELS_L =  log(1-AU_UBAR_EFF/100)+AU_EFF_L+AU_LSUP_L;',
             'AU_Y_GAP =  log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;'):
    assert t.count(need) == 1, 'CL F7: expected exactly one %r' % need
assert re.search(r'(?m)^\tAU_G_QNM$', t), 'CL F7: AU_G_QNM is not declared (varexo)'

wleg = 'alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cl_wg_on*(diff(AU_ELS_L(-1))-AU_G_QNM(-1)/100))'
gleg = {'keep': 'b3_c*AU_Y_GAP', 'diff': 'b3_c*diff(AU_Y_GAP)', 'growth': 'b3_c*(diff(log(AU_YER))-AU_G_QNM/100)'}[gap]
new = '+' + gleg + '+' + wleg + '+'
assert 'pe_' not in new, 'CL F7: a new term must not contain pe_ (build_joint_mce drops such terms from the host)'
t = t.replace(anc, new)

t, n = re.subn(r'(?m)^parameters\n', 'parameters\n\tau_cl_wg_on\n', t, count=1); assert n == 1, 'CL F7: no parameters line'
t, n = re.subn(r'(?m)^model;', 'au_cl_wg_on = %s;   // A3 CL F7 (Tier D): 1 = the wage-and-transfer leg net of the de-drift rate, not of the ELS step\nmodel;' % wage, t, count=1)
assert n == 1, 'CL F7: no model; line'
open(p, 'w', encoding='utf-8').write(t)
print('CL F7 patch: wage leg au_cl_wg_on = %s; output-gap leg %s -> %s' % (wage, gap, gleg))

#!/usr/bin/env python3
"""rv_ab_bisect.py <workspace joint.mod> -- a BISECTION PATCH (2026-11-23): which part of rv_ab3_patch.py moves the NO-SHOCK path? AB_BIS picks the edit:
  params   two inert parameters declared after au_ga_sh                      (no variable, no equation)
  var      one inert endogenous variable, declared last, law  Z = 0.5*Z(-1)  (holds on a zero history), zero history in the workspace baseline
  varx     as var, but the variable is named AU_ZZTEST (not AU_PC...)"""
import os, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p; t = open(p, encoding='utf-8').read(); m = os.environ['AB_BIS']
def sub(t, old, new):
    assert t.count(old) == 1, old[:60]; return t.replace(old, new)
if m == 'params':
    t = sub(t, '\n\tau_ga_sh\n', '\n\tau_ga_sh\n\tau_pc_theta\n\tau_pc_rho\n'); t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_pc_theta = 0.246;\nau_pc_rho = 0.975;\nau_ga_sh = 0.2233;')
else:
    v = 'AU_PCIB_L' if m == 'var' else 'AU_ZZTEST'
    t = sub(t, '\nend;', "\n\t[blockname='',name='%s']\n\t%s =  0.5*%s(-1);\n\nend;" % (v, v, v)); t = sub(t, '\n\tpe_yh\n;\n', '\n\tpe_yh\n\t%s\n;\n' % v)
    b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read(); anc = "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')"
    s = sub(s, anc, "dbase.%s = dseries(zeros(dbase.nobs, 1), dbase.dates(1), '%s');\n" % (v, v) + anc); open(b, 'w', encoding='utf-8').write(s)
open(p, 'w', encoding='utf-8').write(t); print('bisect:', m)

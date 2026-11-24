#!/usr/bin/env python3
"""rv_ab3_patch.py <workspace joint.mod> -- ROW AB, a CANDIDATE, THIRD FORM (2026-11-23; the principal's "yes" to "build and test it"). A TEST PATCH FOR THE
DEV WORKSPACE ONLY (asserted). It edits the workspace joint AND the workspace copy of parity/auspac_baseline.m (a zero history for the two new states).
THE ROW. The equilibrium real exchange rate's response to the commodity TREND gets a second, slower part:
    AU_S_BAR  = ... - 100*au_pcib_theta*AU_PCIB_L
    AU_PCIB_L = au_pcib_rho*AU_PCIB_L(-1) + (1 - au_pcib_rho)*AU_PCDV_L          the smoothed change of the trend since the launch
    AU_PCDV_L = AU_PCDV_L(-1) + AU_PCOM_BAR - AU_PCOM_BAR(-1) + res_AU_PCDV_L    the change of the trend since the launch
The trend is a random walk with no add-factor in the projection, so both states are zero on the no-shock path and no reference path is needed; on
history the residual of the second law takes the trend's changes (the states' history is zero) and the projection zeroes it. The direct elasticity
au_theta_rer_com stays as ported, on impact; the long-run elasticity is au_theta_rer_com + au_pcib_theta. No other shock moves the commodity trend, so
no other shock's response can change. The mining slot is NOT edited: mining reads the whole equilibrium rate for this part, as for the direct part.
The second form (rv_ab2_patch.py) put this part in row GA's state, sharing its speed; the first (rv_abs_patch.py, private absorption) failed its bars.
⚠ A TRAP PAID HERE (2026-11-23): the first drafts named the speed au_pc_rho, which EXISTS (the consumption deflator's persistence, 0.0946). The second
declaration re-set it to 0.975, and the "null control" (theta 0) moved the no-shock path (inflation gap -0.05 %/q at Q1, -0.35 at Q4) and oscillated;
six runs went on wrong guesses (the zero-fill switch, the declaration order, the solver, the history inversion) before a bisection found it
(tools/a3/rv_ab_bisect.py; evidence/a3/rv/inv_r0_T_params.txt against inv_r0_T_varx.txt). Every new name is now asserted ABSENT from the joint.
ENV (optional): AB_THETA (au_pcib_theta, default 0.246), AB_RHO (au_pcib_rho, default 0.975, a half-life of about 7 years)."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
th = float(os.environ.get('AB_THETA', '0.246')); rho = float(os.environ.get('AB_RHO', '0.975'))
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
for name in ('au_pcib_theta', 'au_pcib_rho', 'AU_PCIB_L', 'AU_PCDV_L', 'res_AU_PCDV_L'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
t = sub(t, '-au_ga_on*100*au_ga_theta*AU_ABS_L;', '-au_ga_on*100*au_ga_theta*AU_ABS_L-100*au_pcib_theta*AU_PCIB_L;', 'the equilibrium rate')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_PCIB_L']\n"
        '\tAU_PCIB_L =  au_pcib_rho*AU_PCIB_L(-1)+(1-au_pcib_rho)*AU_PCDV_L;\n\n'
        "\t[blockname='',name='AU_PCDV_L']\n"
        '\tAU_PCDV_L =  AU_PCDV_L(-1)+AU_PCOM_BAR-AU_PCOM_BAR(-1)+res_AU_PCDV_L;\n\nend;', 'the new laws, the last equations')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tpe_yh\n\tAU_PCIB_L\n\tAU_PCDV_L\n;\n', 'the variable declarations, the last')
t = sub(t, '\n\tres_AU_PCOM_BAR\n', '\n\tres_AU_PCOM_BAR\n\tres_AU_PCDV_L\n', 'the residual declaration')
t = sub(t, '\n\tau_ga_sh\n', '\n\tau_ga_sh\n\tau_pcib_theta\n\tau_pcib_rho\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_pcib_theta = %.10g;\nau_pcib_rho = %.10g;\nau_ga_sh = 0.2233;' % (th, rho), 'the parameter values')
open(p, 'w', encoding='utf-8').write(t)
b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
anc = "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')"
if 'ROW AB (candidate, third form)' not in s:
    s = sub(s, anc, "if any(strcmp(M_.endo_names, 'AU_PCIB_L')) && ~any(strcmp(dbase.name, 'AU_PCIB_L'))   % ROW AB (candidate, third form): the two new states start at zero\n"
            "    dbase.AU_PCIB_L = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_PCIB_L'); dbase.AU_PCDV_L = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_PCDV_L');\nend\n" + anc, 'the baseline zero history')
    open(b, 'w', encoding='utf-8').write(s)
print('row AB candidate, third form: au_pcib_theta %.6g, au_pcib_rho %.6g' % (th, rho))

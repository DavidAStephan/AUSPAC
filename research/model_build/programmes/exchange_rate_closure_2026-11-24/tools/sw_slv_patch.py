#!/usr/bin/env python3
"""sw_slv_patch.py (programme SW, from close_out tools/a3/rv_slv_patch.py, re-anchored after row AB) <workspace joint.mod> -- THE SOLVED LONG-RUN LEVEL, A PROTOTYPE (2026-11-24; the principal's "prototype it"). A TEST PATCH FOR THE DEV
WORKSPACE ONLY (asserted). It edits the workspace joint AND the workspace copy of parity/auspac_baseline.m (a zero history for the two new states).
The equilibrium real exchange rate gets a GENERIC shift whose long-run size is an unknown the probe solves for (tools/a3/solved_level_probe.m):
    AU_S_BAR   = ... - 100*AU_SLV_L
    AU_SLV_L   = au_slv_rho*AU_SLV_L(-1) + (1 - au_slv_rho)*AU_SLVT_L     the shift as it arrives (au_slv_rho 0.944: a three-year half-life)
    AU_SLVT_L  = AU_SLVT_L(-1) + res_AU_SLVT_L                            its long-run size, a level the probe sets at Q1
Both states are zero on history and on the no-shock path. Unlike rv_ab3_patch.py there is NO link to the commodity trend: the same state serves any
shock. Positive AU_SLV_L is an APPRECIATION (AU_S_BAR falls). Every new name is asserted absent (the trap of 2026-11-23).
ENV (optional): SLV_RHO (au_slv_rho, default 0.944); SLV_WHERE = sbar (default, the equilibrium real exchange rate) | rule (PROGRAMME SW: a
neutral-rate shift in the policy rule, positive = a higher rate)."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
rho = float(os.environ.get('SLV_RHO', '0.944'))
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
for name in ('au_slv_rho', 'AU_SLV_L', 'AU_SLVT_L', 'res_AU_SLVT_L'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
WHERE = os.environ.get('SLV_WHERE', 'sbar'); assert WHERE in ('sbar', 'rule')
if WHERE == 'sbar': t = sub(t, '-100*au_pcib_theta*AU_PCIB_L;', '-100*au_pcib_theta*AU_PCIB_L-100*AU_SLV_L;', 'the equilibrium rate (after row AB)')
else: t = sub(t, '+res_AU_I_GAP;', '+(1-au_taylor_rho)*100*AU_SLV_L+res_AU_I_GAP;', 'the policy rule (SW: a neutral-rate shift; x = the long-run policy-rate shift, %/q)')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_SLV_L']\n"
        '\tAU_SLV_L =  au_slv_rho*AU_SLV_L(-1)+(1-au_slv_rho)*AU_SLVT_L;\n\n'
        "\t[blockname='',name='AU_SLVT_L']\n"
        '\tAU_SLVT_L =  AU_SLVT_L(-1)+res_AU_SLVT_L;\n\nend;', 'the new laws, the last equations')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tpe_yh\n\tAU_SLV_L\n\tAU_SLVT_L\n;\n', 'the variable declarations, the last')
t = sub(t, '\n\tres_AU_PCOM_BAR\n', '\n\tres_AU_PCOM_BAR\n\tres_AU_SLVT_L\n', 'the residual declaration')
t = sub(t, '\n\tau_ga_sh\n', '\n\tau_ga_sh\n\tau_slv_rho\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_slv_rho = %.10g;\nau_ga_sh = 0.2233;' % rho, 'the parameter values')
open(p, 'w', encoding='utf-8').write(t)
b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
anc = "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')"
if 'SOLVED LEVEL (prototype)' not in s:
    s = sub(s, anc, "if any(strcmp(M_.endo_names, 'AU_SLV_L')) && ~any(strcmp(dbase.name, 'AU_SLV_L'))   % SOLVED LEVEL (prototype): the two new states start at zero\n"
            "    dbase.AU_SLV_L = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_SLV_L'); dbase.AU_SLVT_L = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_SLVT_L');\nend\n" + anc, 'the baseline zero history')
    open(b, 'w', encoding='utf-8').write(s)
print('solved-level prototype: au_slv_rho %.6g' % rho)

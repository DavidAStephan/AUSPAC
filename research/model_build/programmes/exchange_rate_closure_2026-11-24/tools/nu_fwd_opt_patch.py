#!/usr/bin/env python3
"""nu_fwd_opt_patch.py <workspace consumption_joint_mce.mod | consumption_joint_hyb.mod> -- PROGRAMME SW, stage S9 (2026-11-26; ../stages/S9.md):
the comparator exchange-rate options in the FORWARD regimes, stripped like S8 (AU_S_BAR held at its launch value; the mining target's FEER and
integral offsets removed; X_AU_RUREF kept used on the dead integral where the gap law goes). Run by nu_run.sh's workspace hook as NU_MCE_PATCH.
S9_OPT picks the form (real rate + = depreciation, per cent; rates per cent a quarter):

  C  FR-BDF (wp736 eq. 105, update eq. 94): AU_S_GAP = -AU_PV_RN + premium, AU_PV_RN = (i_gap - US gap) - (pi_gap_tar(+1) - pi_US_gap(+1))
     + AU_PV_RN(+1): the UNDISCOUNTED model-consistent sum of the ex-ante real spread; loading 1, no partial adjustment, constant equilibrium.
     Its AU_PV_ name gives it pf_solve_auspac's zero pin at T+1 (the sum beyond the horizon is zero).
  D  ECB-BASE (eq. 37-38): AU_S_GAP = -16.8*(AU_I10Y_GAP - AU_PIE10) + premium, AU_PIE10 = the average expected inflation gap over the next 40
     quarters (the forward ten-year rate is the 40-quarter average of expected short rates, Form A); 16.8 = 4.2 % per annualised point x 4
  E  AUS-M's ten-year nominal UIP anchored 40 quarters ahead (Equation Listing EV.txt:2940, a1 = 1): with the Form-A ten-year rate this is S8's
     one-quarter nominal UIP plus 40 x the term-premium change, AU_DE_L(+1) = AU_SPR + 40*(AU_TP_GAP - AU_TP_GAP(+1)) - premium (tools/
     nu_mce_patch.py first, then this term). AUS-M's own bond equation, inflation-expectations terms and terms-of-trade gaps are NOT carried.
  F  the gap law AS BUILT: only the equilibrium is stripped
GAP FORM (fix of 2026-11-26, first forward run of C: the no-shock seed diverged, relres Inf): C and D are GATED by au_em_on and read their
driver NET OF X_AU_SPREF, which nu_solve.m fills with the gate-off reference path's own real spread (C) or real ten-year rate (D), the S8
device. Without it the undiscounted sum of the launch path's real spread (far from zero for decades) moved the no-shock exchange rate by
tens of per cent. With the gate off C's sum is zero (zero-pinned) and D's term is zero, so row EM's step 5 solves the reference path.
Every anchor is asserted exactly once."""
import os, re, subprocess, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p and p.endswith(('consumption_joint_mce.mod', 'consumption_joint_hyb.mod')), 'dev workspace forward model only'
opt = os.environ['S9_OPT']; assert opt in ('C', 'D', 'E', 'F'), 'S9_OPT must be C, D, E or F'
here = os.path.dirname(os.path.abspath(__file__))
if opt == 'E':
    subprocess.run([sys.executable, os.path.join(here, 'nu_mce_patch.py'), p], check=True)
t = open(p, encoding='utf-8').read()


def line(rx, repl, what):
    global t
    hits = list(re.finditer(rx, t, flags=re.M)); assert len(hits) == 1, '%s: %d anchor(s)' % (what, len(hits))
    m = hits[0]; t = t[:m.start()] + repl(m) + t[m.end():]; print('S9 %s patch: %s' % (opt, what))


def cut(s, what):
    global t
    assert t.count(s) == 1, '%s: %d occurrence(s) of %s' % (what, t.count(s), s)
    t = t.replace(s, ''); print('S9 %s patch: %s' % (opt, what))


if opt == 'E':
    line(r'^[ \t]*au_em_on\*\(AU_DE_L\(\+1\)-AU_SPR\)\+\(1-au_em_on\)\*AU_DE_L =  -res_AU_S_GAP;[ \t]*$',
         lambda m: '\tau_em_on*(AU_DE_L(+1)-AU_SPR-40*(AU_TP_GAP-AU_TP_GAP(+1)))+(1-au_em_on)*AU_DE_L =  -res_AU_S_GAP;',
         'the S8 UIP -> AUS-M: + 40 x the term-premium change')
else:
    if opt in ('C', 'D'):
        new = {'C': ("\tAU_S_GAP =  -AU_PV_RN+res_AU_S_GAP;\n\t[blockname='',name='AU_PV_RN']\n"
                     "\tAU_PV_RN =  au_em_on*((AU_I_GAP-(AU_I_US-AU_IBAR_US))-(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1))-X_AU_SPREF)+AU_PV_RN(+1);", 'AU_PV_RN'),
               'D': ("\tAU_S_GAP =  -16.8*au_em_on*(AU_I10Y_GAP-AU_PIE10-X_AU_SPREF)+res_AU_S_GAP;\n\t[blockname='',name='AU_PIE10']\n"
                     "\tAU_PIE10 =  (1/40)*(" + '+'.join('AU_PI_GAP_TAR(+%d)' % h for h in range(1, 41)) + ");", 'AU_PIE10')}[opt]
        line(r'^[ \t]*AU_S_GAP =  au_s_rho\*AU_S_GAP\(-1\).*;[ \t]*$', lambda m: new[0], 'the gap law -> the comparator form')
        line(r'^\tAU_SEI_L[ \t]*$', lambda m: m.group(0) + '\n\t' + new[1], '%s declared beside AU_SEI_L' % new[1])
        line(r'^([ \t]*AU_SEI_L =  AU_SEI_L\(-1\)-au_em_a\*AU_SPR-au_em_b\*\(AU_SPR-AU_SPR\(-1\)\));[ \t]*$',
             lambda m: m.group(1) + '+au_em_b*X_AU_RUREF;', 'X_AU_RUREF kept used on the dead integral (au_em_b = 0)')
        assert t.count('X_AU_RUREF') == 2
    line(r'^[ \t]*AU_S_BAR =  100\*\(-au_theta_rer_com\).*;[ \t]*$', lambda m: '\tAU_S_BAR =  AU_S_BAR(-1);', 'the equilibrium -> held at its launch value')
    cut('+au_theta_feer*AU_FEER_L(-1)', 'the mining target: FEER offset removed')
    cut('-au_em_on*AU_SEI_L(-1)/100', 'the mining target: integral offset removed')
open(p, 'w', encoding='utf-8').write(t)
print('S9 %s patch: DONE' % opt)

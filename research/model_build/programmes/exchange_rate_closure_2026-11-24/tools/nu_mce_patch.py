#!/usr/bin/env python3
"""nu_mce_patch.py <workspace consumption_joint_mce.mod> -- PROGRAMME SW, stage S8 (2026-11-26; ../stages/S8.md). The principal: "try experimenting
with a simpler, stripped down, nominal equation ... just try a forward looking nominal UIP". Edits the GENERATED MCE model in the DEV WORKSPACE only
(run by nu_run.sh through a hook in the workspace copy of pf_exhibit_setup, right after build_joint_mce). The exchange-rate block becomes:

  UIP     au_em_on*(AU_DE_L(+1) - AU_SPR) + (1-au_em_on)*AU_DE_L = -res_AU_S_GAP
          gate on : E_t e(t+1) - e(t) = (i - i*)(t) - premium. The nominal rate jumps on news, then moves by the spread each quarter.
          gate off: e(t) - e(t-1) = -premium, a backward random walk. pf_exhibit_setup solves its reference path with the gate OFF (row EM's
          step 5); a forward UIP with the spread switched off would leave the impact jump undetermined (a singular system).
  CHANGE  AU_DE_L = AU_E_L - AU_E_L(-1). The UIP leads the CHANGE, not the level: the level is free (no long-run level is specified anywhere) and
          the terminal condition is pf_solve_auspac's generic flat one on the change (the spread stops moving at T).
  SPREAD  AU_SPR = AU_I_AU - AU_I_US - X_AU_SPREF: the policy rate LEVEL (gap + neutral + inflation target) over the US rate, net of the
          no-shock path's own spread (nu_solve.m writes the reference; R9-P, deviations from the own no-shock path).
  EQUIL.  AU_S_BAR = AU_S_BAR(-1): no equilibrium real exchange rate. No commodity, FEER, public-absorption or integral legs, no momentum, no
          partial adjustment, no commodity-cycle term. The real rate AU_S_GAP is the existing identity (AU_E_L's own equation, untouched).
  MINING  the mining target's FEER and integral offsets are removed (they netted parts of AU_S_BAR that no longer exist).
  KEEPS   X_AU_RUREF used (on the dead integral AU_SEI_L, at au_em_b = 0): a declared, unused varexo is a Dynare error.
Every anchor is asserted exactly once."""
import re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p and p.endswith(('consumption_joint_mce.mod', 'consumption_joint_hyb.mod')), 'dev workspace forward model only'
t = open(p, encoding='utf-8').read()


def line(rx, repl, what):
    """replace the ONE line matching rx; repl is a function of the match"""
    global t
    hits = list(re.finditer(rx, t, flags=re.M)); assert len(hits) == 1, '%s: %d anchor(s)' % (what, len(hits))
    m = hits[0]; t = t[:m.start()] + repl(m) + t[m.end():]; print('NU patch: %s' % what)


def cut(s, what):
    """remove the ONE occurrence of the literal s"""
    global t
    assert t.count(s) == 1, '%s: %d occurrence(s) of %s' % (what, t.count(s), s)
    t = t.replace(s, ''); print('NU patch: %s' % what)


line(r'^[ \t]*AU_S_GAP =  au_s_rho\*AU_S_GAP\(-1\).*;[ \t]*$',
     lambda m: "\tau_em_on*(AU_DE_L(+1)-AU_SPR)+(1-au_em_on)*AU_DE_L =  -res_AU_S_GAP;\n"
               "\t[blockname='',name='AU_DE_L']\n\tAU_DE_L =  AU_E_L-AU_E_L(-1);",
     'the gap law -> the forward nominal UIP on the change, plus the change\'s definition')
line(r'^\tAU_SEI_L[ \t]*$', lambda m: m.group(0) + '\n\tAU_DE_L', 'AU_DE_L declared beside AU_SEI_L')
line(r'^[ \t]*AU_S_BAR =  100\*\(-au_theta_rer_com\).*;[ \t]*$', lambda m: '\tAU_S_BAR =  AU_S_BAR(-1);', 'the equilibrium -> held at its launch value')
line(r'^[ \t]*AU_SPR =  .*;[ \t]*$', lambda m: '\tAU_SPR =  AU_I_AU-AU_I_US-X_AU_SPREF;', 'the spread -> policy-rate level over the US rate, net of the reference')
line(r'^([ \t]*AU_SEI_L =  AU_SEI_L\(-1\)-au_em_a\*AU_SPR-au_em_b\*\(AU_SPR-AU_SPR\(-1\)\));[ \t]*$',
     lambda m: m.group(1) + '+au_em_b*X_AU_RUREF;', 'X_AU_RUREF kept used on the dead integral (au_em_b = 0)')
cut('+au_theta_feer*AU_FEER_L(-1)', 'the mining target: FEER offset removed')
cut('-au_em_on*AU_SEI_L(-1)/100', 'the mining target: integral offset removed')
assert t.count('X_AU_RUREF') == 2, 'X_AU_RUREF: expected the declaration and one reader, found %d' % t.count('X_AU_RUREF')
assert 'AU_E_L(+1)' not in t and t.count('AU_DE_L(+1)') == 1
open(p, 'w', encoding='utf-8').write(t)
print('NU patch: DONE')

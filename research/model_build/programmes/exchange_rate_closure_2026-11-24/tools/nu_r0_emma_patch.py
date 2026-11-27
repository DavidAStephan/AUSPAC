#!/usr/bin/env python3
"""nu_r0_emma_patch.py <workspace consumption_joint.mod> -- PROGRAMME SW, stage S8 (2026-11-26; ../stages/S8.md §4): EMMA's BACKWARD nominal
exchange-rate equation (references/emma/15.finblock.prg:89, 'Nominal TWI': dlog(rtwi) = 0.25*rnsp1y/100 + 0.75*d(rnsp1y/100) + 0.5*dlog(ptt))
in R0, stripped like the forward experiment (no terms-of-trade term, no equilibrium). In AUSPAC's units (the nominal rate AU_E_L in per cent,
+ = depreciation; the spread in per cent a quarter) EMMA's 0.25 and 0.75 on an annual spread are 1.0 and 3.0:

  NOMINAL  AU_E_L = AU_E_L(-1) - au_em_on*au_em_a*(AU_SPR + 3*(AU_SPR - AU_SPR(-1))) + res_AU_S_GAP    (au_em_a = 1.0, EMMA's own)
  SPREAD   as built, read at au_em_s = 0 (sw_solve's SL_SETS): the policy-rate gap over the US rate gap, net of the all-terms-off path's own
  EQUIL.   AU_S_BAR = AU_S_BAR(-1); the mining target's FEER and integral offsets removed; X_AU_RUREF kept used on the dead integral.
The real rate AU_S_GAP is the existing identity (AU_E_L's own equation). Run through sw_run.sh's SW_PATCHES in the dev workspace only."""
import re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p and p.endswith('consumption_joint.mod'), 'dev workspace R0 joint only'
t = open(p, encoding='utf-8').read()


def line(rx, repl, what):
    global t
    hits = list(re.finditer(rx, t, flags=re.M)); assert len(hits) == 1, '%s: %d anchor(s)' % (what, len(hits))
    m = hits[0]; t = t[:m.start()] + repl(m) + t[m.end():]; print('EMMA patch: %s' % what)


def cut(s, what):
    global t
    assert t.count(s) == 1, '%s: %d occurrence(s) of %s' % (what, t.count(s), s)
    t = t.replace(s, ''); print('EMMA patch: %s' % what)


line(r'^[ \t]*AU_S_GAP =  au_s_rho\*AU_S_GAP\(-1\).*;[ \t]*$',
     lambda m: '\tAU_E_L =  AU_E_L(-1)-au_em_on*au_em_a*(AU_SPR+3*(AU_SPR-AU_SPR(-1)))+res_AU_S_GAP;', 'the gap law -> EMMA\'s backward nominal equation')
line(r'^[ \t]*AU_S_BAR =  100\*\(-au_theta_rer_com\).*;[ \t]*$', lambda m: '\tAU_S_BAR =  AU_S_BAR(-1);', 'the equilibrium -> held at its launch value')
line(r'^([ \t]*AU_SEI_L =  AU_SEI_L\(-1\)-au_em_a\*AU_SPR-au_em_b\*\(AU_SPR-AU_SPR\(-1\)\));[ \t]*$',
     lambda m: m.group(1) + '+au_em_b*X_AU_RUREF;', 'X_AU_RUREF kept used on the dead integral (au_em_b = 0)')
cut('+au_theta_feer*AU_FEER_L(-1)', 'the mining target: FEER offset removed')
cut('-au_em_on*AU_SEI_L(-1)/100', 'the mining target: integral offset removed')
assert t.count('X_AU_RUREF') == 2, 'X_AU_RUREF: expected the declaration and one reader, found %d' % t.count('X_AU_RUREF')
open(p, 'w', encoding='utf-8').write(t)
print('EMMA patch: DONE')

#!/usr/bin/env python3
"""nu_r0_opt_patch.py <workspace consumption_joint.mod> -- PROGRAMME SW, stage S9 (2026-11-26; ../stages/S9.md): the comparator exchange-rate
options in R0, stripped like S8 (no equilibrium real exchange rate: AU_S_BAR held at its launch value; the mining target's FEER and integral
offsets removed; X_AU_RUREF kept used on the dead integral). S9_OPT picks the equation for the real rate's gap (+ = depreciation, per cent):

  F    the gap law AS BUILT (persistence 0.775, momentum, discounted real UIP at 1.0, commodity cycle): only the equilibrium is stripped
  C    FR-BDF (wp736 eq. 105, update eq. 94): AU_S_GAP = -[PV(i - i*) - PV(pi - pi*)] + premium, both sums UNDISCOUNTED belief-VAR forecasts on
       LAST quarter's states (AUSPAC's R0 timing); loading 1, no partial adjustment, constant equilibrium
  CTT  the same on THIS quarter's states (FR-BDF 2026's t|t re-dating): the rate jumps in the shock quarter
  G    THE TWO-PART CANDIDATE's R0 HALF: CTT's equation around an equilibrium written in the permanent drivers, integral OFF. Legs calibrated
       to R0's own internal-balance levels (the as-built integral's Q600 endpoints, evidence/S8_r0_asbuilt.txt): commodity 0.381 (-3.81 %
       per +10 %), public absorption 2.17 (-2.12 % per 1 % of GDP; ABL1's 1.8 gave -1.76), a NEW private-demand leg on the consumption
       target's shift (res_AU_HH_OCOR, read through AU_HH_OCOR_L's own equation) at 1.08 (-1.08 % per +1 %); FEER kept at 0.589 (right on supply, 0.10 too strong on world demand)
  D    ECB-BASE (eq. 37-38): AU_S_GAP = -16.8*(ten-year real rate gap) + premium; 16.8 = 4.2 % per annualised point (beta3 = -0.042) x 4 for a
       rate in % a quarter; the ten-year rate is R0's own AU_I10Y_GAP, deflated by the belief forecast of ten-year inflation built the same way
       (kappa 0.97, as AU_PV_I); the foreign ten-year rate is not in the model (it does not move on the domestic arms run here)
The literals come from evidence/S9_r0_literals.txt (tools/gen_s9_pv.m, controls in evidence/S9_r0_literals_controls.txt). Written INLINE in the
equation (no new variables, so no history is needed). Every anchor is asserted exactly once."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p and p.endswith('consumption_joint.mod'), 'dev workspace R0 joint only'
opt = os.environ['S9_OPT']; assert opt in ('F', 'C', 'CTT', 'D', 'G'), 'S9_OPT must be F, C, CTT, D or G'
L = dict(l.split(' = ', 1) for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'evidence', 'S9_r0_literals.txt')).read().splitlines() if ' = ' in l)
t = open(p, encoding='utf-8').read()


def line(rx, repl, what):
    global t
    hits = list(re.finditer(rx, t, flags=re.M)); assert len(hits) == 1, '%s: %d anchor(s)' % (what, len(hits))
    m = hits[0]; t = t[:m.start()] + repl(m) + t[m.end():]; print('S9 %s patch: %s' % (opt, what))


def cut(s, what):
    global t
    assert t.count(s) == 1, '%s: %d occurrence(s) of %s' % (what, t.count(s), s)
    t = t.replace(s, ''); print('S9 %s patch: %s' % (opt, what))


us = '(AU_I_US-AU_IBAR_US)'
law = {
    'C': '\tAU_S_GAP =  -((%s)-%s-(%s)-(%s))+res_AU_S_GAP;' % (L['FRBDF_I'], us, L['FRBDF_IUS'], L['FRBDF_P']),
    'CTT': '\tAU_S_GAP =  -((%s)-%s-(%s)-(%s))+res_AU_S_GAP;' % (L['FRBDF_I_TT'], us, L['FRBDF_IUS_TT'], L['FRBDF_P_TT']),
    'D': '\tAU_S_GAP =  -16.8*(AU_I10Y_GAP-(%s))+res_AU_S_GAP;' % L['ECB_PI10'],
}
law['G'] = law['CTT']
if opt != 'F':
    line(r'^[ \t]*AU_S_GAP =  au_s_rho\*AU_S_GAP\(-1\).*;[ \t]*$', lambda m: law[opt], 'the gap law -> the comparator form')
    # the gap law was X_AU_RUREF's only reader
    line(r'^([ \t]*AU_SEI_L =  AU_SEI_L\(-1\)-au_em_a\*AU_SPR-au_em_b\*\(AU_SPR-AU_SPR\(-1\)\));[ \t]*$',
         lambda m: m.group(1) + '+au_em_b*X_AU_RUREF;', 'X_AU_RUREF kept used on the dead integral (au_em_b = 0)')
    assert t.count('X_AU_RUREF') == 2
if opt == 'G':
    # the private-demand leg reads the consumption target's shift res_AU_HH_OCOR THROUGH ITS OWN EQUATION (the target less the rest of its
    # right-hand side): Dynare's calibrateresiduals allows each residual in one equation only (the first attempt read the residual itself)
    mo = re.search(r'^[ \t]*AU_HH_OCOR_L =  res_AU_HH_OCOR\+(.*);[ \t]*$', t, flags=re.M); assert mo and t.count('AU_HH_OCOR_L =  ') == 1, 'the OCOR equation'
    assert 'res_AU_HH_OCOR' not in mo.group(1)
    pd = '(AU_HH_OCOR_L-(%s))' % mo.group(1)
    # S9_G_PD overrides the private-demand leg (an inline literal, so SL_SETS cannot vary it): S10 §6's leg-scaling test
    kpd = os.environ.get('S9_G_PD', '1.08'); float(kpd)
    line(r'^([ \t]*AU_S_BAR =  100\*\(-au_theta_rer_com\).*)\+au_em_on\*AU_SEI_L;[ \t]*$', lambda m: m.group(1) + '-100*' + kpd + '*' + pd + ';',
         'the equilibrium: integral out, private-demand leg in (%s on the consumption target\'s shift)' % kpd)
    for nm, v in (('au_theta_rer_com', '0.381'), ('au_ga_theta', '2.17'), ('au_em_on', '0')):
        line(r'^(%s = )[^;]+;' % nm, lambda m, v=v: m.group(1) + v + ';', '%s -> %s' % (nm, v))
else:
    line(r'^[ \t]*AU_S_BAR =  100\*\(-au_theta_rer_com\).*;[ \t]*$', lambda m: '\tAU_S_BAR =  AU_S_BAR(-1);', 'the equilibrium -> held at its launch value')
    cut('+au_theta_feer*AU_FEER_L(-1)', 'the mining target: FEER offset removed')
    cut('-au_em_on*AU_SEI_L(-1)/100', 'the mining target: integral offset removed')
open(p, 'w', encoding='utf-8').write(t)
print('S9 %s patch: DONE' % opt)

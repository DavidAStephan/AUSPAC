#!/usr/bin/env python3
"""review 2026-11-29 F01: the mining expectation's target slot nets the SLOW commodity leg of AU_S_BAR.

Run as: python3 F01.py <path to a joint .mod>   (edits the generated joint text in place)

The slot that multiplies h_pac_mining_var_AU_IB_M_O_lag_1 must hold the object the mining companion
forecasts: theta_ibm*(AU_PCOM_L + AU_S_GAP/100 - au_theta_rer_com*(AU_PCOM_BAR - norm)). Every leg
later added to AU_S_BAR that the companion does not carry is netted from the slot (FEER: row MF;
ABS: row AU2.G3; SEI: row EM; PDS, FEERW: row UF). Row AB (register 1.-1205, R470) added
-100*au_pcib_theta*AU_PCIB_L to AU_S_BAR and did NOT net it, so after a permanent commodity rise
the expectation term stays at -h_O*theta_ibm*au_pcib_theta*dBAR = +0.03*0.9949*0.1856 per unit
instead of returning to zero, and R0 mining investment settles above its target.
AU_S_BAR(-1)/100 carries -au_pcib_theta*AU_PCIB_L(-1) (fraction; AU_PCIB_L is a log level, the
*100 bridge is in AU_S_BAR and the /100 in the slot), so the term to add is +au_pcib_theta*AU_PCIB_L(-1).
The EC term still reads the whole target (AU_IB_M_O), so mining still follows the slow leg, through the EC.
Reverses the sentence of row AB "The mining slot is NOT netted" (apply_review_rows.m, R470).
"""
import re, sys

p = sys.argv[1]
t = open(p).read()

old = '-au_wd_on*au_wd_theta*AU_FEERW_L(-1)))'
new = '-au_wd_on*au_wd_theta*AU_FEERW_L(-1)+au_pcib_theta*AU_PCIB_L(-1)))'
n = t.count(old)
assert n == 1, f'F01: expected exactly one "{old}" in the joint, found {n}'
at = t.index(old)
ls = t.rfind('\n', 0, at) + 1
assert re.match(r'\s*pac_expectation_pac_mining\s*=', t[ls:at]), 'F01: the anchor is not on the pac_expectation_pac_mining line'
assert 'au_pcib_theta*AU_PCIB_L(-1)' not in t, 'F01: the slot already nets the slow commodity leg'
# the leg being netted must exist in AU_S_BAR exactly once, and its names must be declared
assert len(re.findall(r'(?m)^\s*AU_S_BAR =  [^\n]*-100\*au_pcib_theta\*AU_PCIB_L[^\n]*;', t)) == 1, 'F01: AU_S_BAR does not carry -100*au_pcib_theta*AU_PCIB_L exactly once'
assert len(re.findall(r'(?m)^\s*au_pcib_theta\s*=', t)) == 1 and len(re.findall(r'(?m)^\tAU_PCIB_L$', t)) == 1, 'F01: au_pcib_theta / AU_PCIB_L not declared once'
t = t.replace(old, new)

# the comment goes ABOVE the equation's tag line (no trailing text on the equation line itself)
tag = "\t[blockname='',name='pac_expectation_pac_mining']\n"
assert t.count(tag) == 1, f'F01: expected exactly one pac_expectation_pac_mining tag line, found {t.count(tag)}'
t = t.replace(tag, "\t// review 2026-11-29 F01: the slot nets the slow commodity leg of AU_S_BAR (+au_pcib_theta*AU_PCIB_L(-1), fraction), which the mining companion does not carry, so the expectation term returns to zero after a permanent commodity shift (reverses row AB's 'NOT netted', R470)\n" + tag)
open(p, 'w').write(t)
print('F01: applied (1 equation edited: pac_expectation_pac_mining; 1 comment line added)')

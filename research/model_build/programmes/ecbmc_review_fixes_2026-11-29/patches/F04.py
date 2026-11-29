#!/usr/bin/env python3
"""review 2026-11-29 F04: the dwelling-investment host reads population growth LESS ITS TREND RATE.

Run as: python3 F04.py <path to a joint .mod>   (edits the generated joint text in place)
F04_VARIANT=a (DEFAULT)  au_ih_pop*diff(AU_POP_L)  ->  au_ih_pop*(diff(AU_POP_L)-au_g_pop/100)
F04_VARIANT=b            the leg removed from the host (ECB-MC's residential host: growth neutrality only); comparison only.

The leg is production's kappa_ih_pop*dln_pop_bar (archive/au_pac.mod:2186), and dln_pop_bar there is a ZERO-MEAN deviation
(archive/au_pac.mod:3333, an AR(1) around 0; trend population growth g_pop sits in g_y). The port put ACTUAL population growth
on it (auspac/blocks/dwelling.m:512 discloses that), so trend population growth, au_g_pop/100 = 0.0035 a quarter, is a
constant push in the host outside the PAC growth-neutrality sum: the target AU_IH_O already grows with AU_ELS_L (population
inside), and AU_HD_GAP (same joint) already nets au_g_pop/100 from the same growth. au_g_pop is PERCENT a quarter, AU_POP_L a
log level (fraction): the /100 bridge is visible. No ruling is reversed (the leg and its loading 1 stay; the mean is removed).
"""
import os, re, sys

p = sys.argv[1]
t = open(p).read()
V = os.environ.get('F04_VARIANT', 'a')
assert V in ('a', 'b'), f'F04: unknown variant {V}'
assert len(re.findall(r'(?m)^au_g_pop = [^;\n]+;', t)) == 1, 'F04: au_g_pop is not assigned exactly once'
assert len(re.findall(r'(?m)^au_ih_pop = [^;\n]+;', t)) == 1, 'F04: au_ih_pop is not assigned exactly once'
assert t.count('au_ih_pop*') == 1, 'F04: au_ih_pop is read by more than one term'
old = '+au_ih_pop*diff(AU_POP_L)+au_ih_dy*diff(log(AU_YER))+au_ih_ceg*AU_DLN_PH(-1)+res_AU_IH;\n'
if V == 'a':
    new = ('+au_ih_pop*(diff(AU_POP_L)-au_g_pop/100)+au_ih_dy*diff(log(AU_YER))+au_ih_ceg*AU_DLN_PH(-1)+res_AU_IH;'
           '   // review 2026-11-29 F04: population growth LESS its trend rate (au_g_pop is %/q, /100 bridge), as AU_HD_GAP and production\'s zero-mean dln_pop_bar; the raw leg was a constant outside growth neutrality\n')
else:
    new = ('+au_ih_dy*diff(log(AU_YER))+au_ih_ceg*AU_DLN_PH(-1)+res_AU_IH;'
           '   // review 2026-11-29 F04 variant b: the population-growth host leg removed (ECB-MC form); au_ih_pop is then unread\n')
n = t.count(old)
assert n == 1, f'F04: expected exactly one dwelling host tail, found {n}'
t = t.replace(old, new)
open(p, 'w').write(t)
print(f'F04 variant {V}: dwelling host population leg edited (1 line)')

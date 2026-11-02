#!/usr/bin/env python3
"""apply_FW.py -- row FW (register §1.-1116/-1117): the fuel weight in imports reads ABS data. Copies the two new M-files and the data builder's outputs are already in data/; wraps the five lookups that read w_m_e / w_m_ne. Anchors asserted."""
import os, sys, shutil
root = sys.argv[sys.argv.index('--root') + 1]; src = os.path.dirname(os.path.abspath(__file__)); repo = os.path.abspath(os.path.join(src, '..', '..', '..', '..'))
def sub(rel, a, b, n=1):
    f = os.path.join(root, rel); s = open(f, encoding='utf-8').read(); assert s.count(a) == n, (rel, a[:70], s.count(a)); open(f, 'w', encoding='utf-8').write(s.replace(a, b))
for n in ['auspac_fuel_weight.m', 'auspac_fuel_lookup.m']:
    t = os.path.join(root, n)
    if not os.path.exists(t): shutil.copy(os.path.join(src, n), t)
L = "   % ROW FW (register §1.-1117): w_m_e, w_m_ne read the ABS fuel share\n"
for rel, a in [('blocks/imports.m', "pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;\n"),
               ('blocks/supply.m', "pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;\n"),
               ('data/build_dbase.m', "pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;\n"),
               ('blocks/prices.m', "pprod = @(nm) PJ.param(strcmp({PJ.param.name}, nm)).value;\n")]:
    sub(rel, a, a + "pprod = auspac_fuel_lookup(pprod);" + L)
a = "h24b_pp = @(nm) h24b_PJ.param(find(strcmp({h24b_PJ.param.name}, nm), 1)).value;\n"
sub('blocks/financial_anchors.m', a, a + "h24b_pp = auspac_fuel_lookup(h24b_pp);" + L)
print('apply_FW: five lookups wrapped')

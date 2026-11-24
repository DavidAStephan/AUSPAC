#!/usr/bin/env python3
"""apply_NR.py -- ROW NR (2026-11-22, the review after batch TR2): the valuation leg of net foreign assets reads the change of the ACTUAL real exchange
rate, AU_S_GAP + AU_S_BAR, as every other reader of the exchange rate has since row RX1 (the leg read the gap alone). One edit, auspac/blocks/financial.mod.
    python3 apply_NR.py --root <tree>"""
import os, re, sys
assert sys.argv[1] == '--root'; ROOT = os.path.abspath(sys.argv[2])
p = os.path.join(ROOT, 'auspac', 'blocks', 'financial.mod'); t = open(p, encoding='utf-8').read(); assert 'ROW NR' not in t
m = re.findall(r'au_nfa_reval\s*\*\s*\(\s*AU_S_GAP\s*-\s*AU_S_GAP\(-1\)\s*\)', t); assert len(m) == 1, 'anchor occurs %d times' % len(m)
t = t.replace(m[0], 'au_nfa_reval*(AU_S_GAP - AU_S_GAP(-1) + AU_S_BAR - AU_S_BAR(-1))   // ROW NR (2026-11-22): the valuation leg reads the ACTUAL rate, gap plus equilibrium\n ')
open(p, 'w', encoding='utf-8').write(t); print('ROW NR applied to %s: financial.mod, the NFA valuation leg on d(AU_S_GAP + AU_S_BAR)' % ROOT)

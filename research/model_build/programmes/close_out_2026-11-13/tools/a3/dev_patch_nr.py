#!/usr/bin/env python3
"""dev_patch_nr.py <workspace joint> -- Tier D patch, review item 8 (2026-11-22): the valuation leg of net foreign assets reads the change of the
ACTUAL real exchange rate, AU_S_GAP + AU_S_BAR, as every other reader of the exchange rate has since row RX1; the model reads the gap alone."""
import sys
J = sys.argv[1]; t = open(J, encoding='utf-8').read()
a = "au_nfa_reval*(AU_S_GAP-AU_S_GAP(-1))"; assert t.count(a) == 1, 'anchor occurs %d times' % t.count(a)
open(J, 'w', encoding='utf-8').write(t.replace(a, "au_nfa_reval*(AU_S_GAP-AU_S_GAP(-1)+AU_S_BAR-AU_S_BAR(-1))"))
print('dev_patch_nr: the NFA valuation leg reads d(AU_S_GAP + AU_S_BAR)')

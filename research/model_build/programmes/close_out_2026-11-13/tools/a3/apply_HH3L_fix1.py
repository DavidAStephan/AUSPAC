#!/usr/bin/env python3
"""apply_HH3L_fix1.py --root <tree> [--save-old PATH] -- ROW HH3's landing form, FIX 1 (2026-11-21, full battery HHF1).
The row's second pass in auspac_baseline.m (the no-shock path with the row's two switches off) threw when a caller asked for 800 quarters
(hyb_monetary_irf, which reads rows 1..400 only): past the share path's 400 quarters row IOC2 holds AU_SDN_S, the on-model path leaves the
balanced path (a kink at Q401, the non-mining margin +0.041 a quarter) and no backward solver reaches Q700. FIX 1: the full pass is tried
first (so every horizon that solved before returns what it returned before); only on a throw is the pass solved to the share path's length
and the six references continued beyond it on the all-terms-off path, joined at that quarter, with a printed line.
This script replaces the row's block in a tree that ALREADY carries the row with the block tools/a3/apply_HH3L.py now writes."""
import os, re, sys
root = sys.argv[sys.argv.index('--root') + 1]
here = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(here, 'apply_HH3L.py'), encoding='utf-8').read()
m = re.search(r'(?ms)^late = (\(.*?^        "        end\\n"\))\n', src); assert m, 'apply_HH3L_fix1: the late block is not found in apply_HH3L.py'
late = eval(m.group(1))
f = os.path.join(root, 'auspac', 'parity', 'auspac_baseline.m'); t = open(f, encoding='utf-8').read()
HEAD = "        if ~isempty(jh3)   % ROW HH3 (R458): the record's own no-shock path (every other reference filled, only this row's two switches off)\n"
ANC = "        innov0 = dseries(X0, last+1, exon);\n    else\n"
assert late.startswith(HEAD) and t.count(HEAD) == 1 and t.count(ANC) == 1, 'apply_HH3L_fix1: anchors (%d, %d)' % (t.count(HEAD), t.count(ANC))
i, j = t.index(HEAD), t.index(ANC); assert i < j
old = t[i:j]
if old == late: print('FIX 1 is already in', f); sys.exit(0)
assert 'h3T' not in old, 'apply_HH3L_fix1: the block is neither the landed one nor FIX 1'
if '--save-old' in sys.argv: open(sys.argv[sys.argv.index('--save-old') + 1], 'w', encoding='utf-8').write(old)
open(f, 'w', encoding='utf-8').write(t[:i] + late + t[j:])
print('FIX 1 written to %s: the block %d -> %d lines' % (f, old.count('\n'), late.count('\n')))

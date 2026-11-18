#!/usr/bin/env python3
"""apply_GA5.py --root <tree> [--value 1.8] -- programme A3, ROW GA5 (rulings R448 item 3 and R452, 2026-11-18): au_ga_theta re-calibrated under row GA's own
rule (register 1.-1171, R435: the loading at which GDP is back on its no-shock path 25 years after a sustained rise in government consumption of 1 % of GDP)
on the model with the investment rows IKN, IQ and IY. The control there (evidence/a3/cal/inv80/ga_*, ws/INV80_gsus): +0.042 % at 1.5, +0.015 % at 1.7,
-0.024 % at 2.0; zero at about 1.82; the value to one decimal is 1.8. One file, one anchor, asserted once. Refuses without --root; refuses if applied.
Apply AFTER the batch's other rows."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_GA5.py --root <tree> [--value v]  (REFUSED: no --root)')
v = a[3] if len(a) >= 4 and a[2] == '--value' else '1.8'; float(v)
f = os.path.join(a[1], 'auspac', 'model', 'apply_review_rows.m'); t = open(f, encoding='utf-8').read()
if 'ROW GA5' in t: sys.exit('REFUSED: row GA5 is already applied')
old = "      'au_ga_theta = 1.7;   // REVIEW ROW GA: CALIBRATED (not identified on history); %% of real appreciation per 1 %% of GDP of government consumption above target; ROW GA4 (programme A3, R448): re-calibrated under the same rule on the model with imputed rent a household income leg and programme A3''s rows [superseded] 1.0 (ROW GA3), 1.2 (ROW GA2)\\n' ..."
assert t.count(old) == 1, 'apply_GA5: anchor occurs %d times' % t.count(old)
new = ("      'au_ga_theta = %s;   // REVIEW ROW GA: CALIBRATED (not identified on history); %%%% of real appreciation per 1 %%%% of GDP of government consumption above target; ROW GA5 (programme A3, R448 and R452): re-calibrated under the same rule on the model with the investment rows IKN, IQ and IY [superseded] 1.7 (ROW GA4), 1.0 (ROW GA3), 1.2 (ROW GA2)\\n' ..." % v)
open(f, 'w', encoding='utf-8').write(t.replace(old, new)); print('apply_GA5: au_ga_theta 1.7 -> %s in %s' % (v, f))

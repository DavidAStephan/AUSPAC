#!/usr/bin/env python3
"""apply_GA4.py --root <tree> [--value 1.7] -- programme A3, ROW GA4 (ruling R448 item 3, 2026-11-17): au_ga_theta re-calibrated under row GA's own rule
(register 1.-1171, R435: the loading at which GDP is back on its no-shock path 25 years after a sustained rise in government consumption of 1 % of GDP).
With row DW in (imputed rent a household income leg) the landed 1.0 no longer met the rule (+0.07 % at year 25 on DWF2); on programme A3's batch
(evidence/a3/cal/ga_*: 1.0 leaves +0.092 %, 1.5 +0.022 %, 2.0 -0.048 %, 2.5 -0.117 %; zero at about 1.66) the value to one decimal is 1.7.
One file, one anchor, asserted once. Refuses without --root; refuses if already applied. Apply AFTER the batch's other rows."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_GA4.py --root <tree> [--value v]  (REFUSED: no --root)')
v = a[3] if len(a) >= 4 and a[2] == '--value' else '1.7'; float(v)
f = os.path.join(a[1], 'auspac', 'model', 'apply_review_rows.m'); t = open(f, encoding='utf-8').read()
if 'ROW GA4' in t: sys.exit('REFUSED: row GA4 is already applied')
old = "      'au_ga_theta = 1.0;   // REVIEW ROW GA: CALIBRATED (not identified on history); %% of real appreciation per 1 %% of GDP of government consumption above target; ROW GA3: re-calibrated on the model of batches AU2 and A1 [superseded] 1.2 (ROW GA2)\\n' ..."
assert t.count(old) == 1, 'apply_GA4: anchor occurs %d times' % t.count(old)
new = ("      'au_ga_theta = %s;   // REVIEW ROW GA: CALIBRATED (not identified on history); %%%% of real appreciation per 1 %%%% of GDP of government consumption above target; ROW GA4 (programme A3, R448): re-calibrated under the same rule on the model with imputed rent a household income leg and programme A3''s rows [superseded] 1.0 (ROW GA3), 1.2 (ROW GA2)\\n' ..." % v)
open(f, 'w', encoding='utf-8').write(t.replace(old, new)); print('apply_GA4: au_ga_theta 1.0 -> %s in %s' % (v, f))

#!/usr/bin/env python3
"""apply_GA2.py --root <tree> -- ROW GA2 (programme CO follow-up, 2026-11-14): au_ga_theta re-calibrated 3.7 -> 1.2 under row GA's own rule
(register 1.-1171: the value at which GDP returns to its no-shock path 25 years after a sustained rise in government consumption). With
row FC1 households pay the stabiliser in full, so consumption does most of the crowding out and 3.7 leaves GDP -0.31 % at 25 years
(evidence/FC_sustained_G_control_R0.txt: 1.2 gives -0.006 %, 1.0 +0.019 %, 1.5 -0.043 %). One file, two anchors, each asserted once.
Refuses without --root; refuses if already applied. Apply AFTER apply_FC.py (the value is calibrated on row FC1's closure)."""
import os, sys
if len(sys.argv) != 3 or sys.argv[1] != '--root' or not os.path.isdir(sys.argv[2]): sys.exit('usage: apply_GA2.py --root <tree>  (REFUSED: no --root)')
f = os.path.join(sys.argv[2], 'auspac', 'model', 'apply_review_rows.m'); t = open(f, encoding='utf-8').read()
if 'ROW GA2' in t: sys.exit('REFUSED: row GA2 is already applied (%s contains "ROW GA2")' % f)
E = [("      'au_ga_theta = 3.7;   // REVIEW ROW GA: CALIBRATED (not identified on history); %% of real appreciation per 1 %% of GDP of government consumption above target\\n' ...",
      "      'au_ga_theta = 1.2;   // REVIEW ROW GA: CALIBRATED (not identified on history); %% of real appreciation per 1 %% of GDP of government consumption above target; ROW GA2: re-calibrated on row FC1''s closure\\n' ..."),
     ("% a sustained rise (Tier D; 2.47, the size the world-demand term implies, leaves +0.16 %). au_ga_sh is the share of government",
      "% a sustained rise (Tier D; 2.47, the size the world-demand term implies, leaves +0.16 %) [superseded 2026-11-14, row GA2: 3.7 was that value while households paid\n"
      "% only about half of the stabiliser; ROW GA2 (ROW FC1 in blocks/fiscal.m makes them pay it in full, so consumption does most of the crowding out) re-calibrates it under\n"
      "% the same rule on the same control arm: 1.2 leaves GDP -0.006 % at 25 years (3.7 leaves -0.31 %, 2.47 -0.16 %, 0 +0.14 % and still falling)]. au_ga_sh is the share of government")]
for old, new in E:
    assert t.count(old) == 1, 'apply_GA2: anchor occurs %d times: %s' % (t.count(old), old[:70])
for old, new in E: t = t.replace(old, new)
open(f, 'w', encoding='utf-8').write(t); print('apply_GA2: au_ga_theta 3.7 -> 1.2 and its comment, in %s' % f)

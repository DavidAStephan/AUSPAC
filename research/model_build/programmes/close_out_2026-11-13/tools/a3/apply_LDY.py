#!/usr/bin/env python3
"""apply_LDY.py --root <tree> -- programme A3, ROW LDY (design item F3 of specs/a3/CL.md, audit 3 A1 F3): the hours host's short-run output
leg reads the MARKET output gap's change, not the aggregate gap's.

  auspac/blocks/employment.mod   + au_l_dy*diff(AU_Y_GAP)  ->  + au_l_dy*diff(AU_YHAT_NM_DEM)
  auspac/blocks/employment_xcovid_nls.m   the same text is that helper's anchor A3 (the ex-2020-21 conditional NLS inserts its dummies before it)

AU_YHAT_NM_DEM = au_w_qn_nm*(log(AU_Q_NM)-AU_QN_NM_L-AU_QADJ_NM) is the market gap's contribution to the aggregate gap (FRACTION class, as
AU_Y_GAP), already a member of the block and of its sample filter. A market-only shock moves the leg as before; the government's own output,
whose hiring the non-market block counts, drops out (FR-BDF 2019 eq. 56 and 2026 eq. 30 read the market-branches gap). Still a gap, so row
SP.C1 v3's supply-neutrality is kept. The coefficient au_l_dy is not touched here: the block's set rule (R214/R215) re-prints the native fit
on the new regressor at the pilot and carries the held set unless every member passes.
Dev tier (CLLM, evidence/a3/tierD_CLLM.txt): 0 sign, 2 move; R0 unemployment after government spending -0.44 @Q5 -> -0.40 @Q3."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from a3_gap_row import root_arg

root = root_arg('apply_LDY.py')
OLD = '  + au_l_dy*diff(AU_Y_GAP)'
NEW = '  + au_l_dy*diff(AU_YHAT_NM_DEM)'
f1 = os.path.join(root, 'auspac', 'blocks', 'employment.mod'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'blocks', 'employment_xcovid_nls.m'); t2 = open(f2, encoding='utf-8').read()
if NEW in t1 or NEW in t2: sys.exit('REFUSED: row LDY is already applied')
old1 = OLD + '   // ROW SP.C1 v3: supply-neutral (was diff(log(AU_Q_NM)))'
assert t1.count(old1) == 1, 'ROW LDY: the host leg occurs %d times in employment.mod' % t1.count(old1)
assert t1.count('\nAU_YHAT_NM_DEM\n') == 1, 'ROW LDY: AU_YHAT_NM_DEM is not declared once in employment.mod'
t1 = t1.replace(old1, NEW + "   // ROW LDY (programme A3, audit 3 A1 F3): the change of the MARKET gap (was diff(AU_Y_GAP), ROW SP.C1 v3: supply-neutral; before that diff(log(AU_Q_NM)))")
# AU_Y_GAP's last reader in this block was that leg: a declared exogenous no equation reads is a hard Dynare error, so its declaration goes, and the
# helper's first anchor (the line its quarter dummies are declared before) moves to the next declaration line.
dec = [l for l in t1.split('\n') if l.startswith('AU_Y_GAP   // ROW SP.C1 v3')]
assert len(dec) == 1, 'ROW LDY: the AU_Y_GAP declaration occurs %d times in employment.mod' % len(dec)
t1 = t1.replace(dec[0] + '\n', '')
import re
assert not re.search(r'(?m)^[^/\n]*\bAU_Y_GAP\b', '\n'.join(l.split('//')[0] for l in t1.split('\n'))), 'ROW LDY: employment.mod still reads AU_Y_GAP outside a comment'
A1O = "A1 = 'AU_Y_GAP   // ROW SP.C1 v3';"; A1N = "A1 = 'AU_LSTAR_MKT_L   // ROW IG5';   % ROW LDY (programme A3): was the AU_Y_GAP declaration, which the row removed"
assert t2.count(A1O) == 1 and t1.count('AU_LSTAR_MKT_L   // ROW IG5') == 1, 'ROW LDY: the helper anchor A1 or its new line is not unique'
t2 = t2.replace(A1O, A1N)
old2 = "A3 = '" + OLD + "';"
assert t2.count(old2) == 1, 'ROW LDY: the anchor A3 occurs %d times in employment_xcovid_nls.m' % t2.count(old2)
t2 = t2.replace(old2, "A3 = '" + NEW + "';   % ROW LDY (programme A3): the host leg's text")
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('row LDY applied in %s and %s' % (f1, f2))

#!/usr/bin/env python3
"""apply_DP3.py -- ROW DP3 (R140, PREREG_DP3.md): the oil-into-food CPI leg removed, au_food_omega = 0.
AU_P_FOOD_STAR_L = AU_P_QNM_L + au_food_omega*(AU_P_OIL_AUD_L - AU_PQ_NM_CYC) (prices.mod) keeps its form; the auspac's value is set to 0 in
blocks/prices.m (the port_ef struct; the food history is rebuilt from it, so law = history holds). prices.mod carries NO placeholder for
au_food_omega (declared only; set_param_value from port_ef), so the 1e-3 placeholder rule has no subject here (disclosed).
The EF-C6 control (production's omega_food must be non-zero, else write the leg out) is PRODUCTION-side and still passes; a note records
that the auspac carries the leg at a RULED zero. Check A (check_zero_lock.py) gains the lock, so the ruled value cannot leave 0 silently.
Every anchor asserted exactly once; a sentinel refuses a second run. Usage: apply_DP3.py [--root <auspac dir>] [--dry]"""
import sys, pathlib, re
args = sys.argv[1:]; dry = '--dry' in args
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else pathlib.Path(__file__).resolve().parents[2] / 'auspac'
SENT = 'ROW DP3 (R140'
P = root / 'blocks' / 'prices.m'; A = root / 'aux' / 'check_zero_lock.py'
tp, ta = P.read_text(), A.read_text()
if SENT in tp or SENT in ta: sys.exit('apply_DP3: REFUSED -- sentinel present (already applied)')
EP = [
 ("                 'au_food_omega', pprod('omega_food'), 'au_food_rho', pprod('rho_food'), ...\n",
  "                 'au_food_omega', 0, 'au_food_rho', pprod('rho_food'), ...   % ROW DP3 (R140, register 1.-682): the oil-into-food leg REMOVED -- "
  "ABS CPI food y/y on AUD fuel import prices +0.0065, t 0.93 (research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence/dh5/passthrough.txt), "
  "not identified; was production's omega_food. The food target is then the non-mining VA price level; Check A locks the zero\n"),
 ("        'prices STAGE 2 (EF-C6): production''s %s is now ZERO -- write the leg OUT, do not carry it', c6b{1});\nend\n",
  "        'prices STAGE 2 (EF-C6): production''s %s is now ZERO -- write the leg OUT, do not carry it', c6b{1});\nend\n"
  "% ROW DP3 (R140, register 1.-682): the AUSPAC carries the food leg at a RULED zero (au_food_omega = 0, locked by Check A) while production's\n"
  "% omega_food stays non-zero, so EF-C6 (a production-side control) still passes; the form is kept so a re-estimate can re-open it by one value.\n"),
]
EA = [
 ("    dict(auspac='au_b_xres', block='supply', prod='b_xres', value=0.0,",
  "    dict(auspac='au_food_omega', block='prices', prod=None, value=0.0,\n"
  "         why='ROW DP3 (R140, register 1.-682): the oil-into-food CPI leg of AU_P_FOOD_STAR_L, REMOVED by the principal\\'s ruling -- ABS '\n"
  "             'CPI food on AUD fuel import prices t 0.93 (dh5/passthrough.txt), not identified. Production keeps omega_food; the auspac may '\n"
  "             'not re-open it without a significant AU estimate and a register entry.'),\n"
  "    dict(auspac='au_b_xres', block='supply', prod='b_xres', value=0.0,"),
]
for name, t, E in (('prices.m', tp, EP), ('check_zero_lock.py', ta, EA)):
    for old, new in E:
        n = t.count(old)
        if n != 1: sys.exit(f'apply_DP3: REFUSED -- anchor found {n}x in {name}: {old[:70]}')
BAD = re.compile(r'(?i)\b(feeds nothing|reporting[- ]only|read by nothing|has no driver|inert)\b')
for _, new in EP + EA:
    if BAD.search(new): sys.exit('apply_DP3: REFUSED -- a new line carries a Check T claim phrase')
print('apply_DP3: E0 PASS -- 2 + 1 anchors found exactly once; no Check T phrase in the new text')
if dry: sys.exit(0)
for old, new in EP: tp = tp.replace(old, new, 1)
for old, new in EA: ta = ta.replace(old, new, 1)
P.write_text(tp); A.write_text(ta)
print(f'apply_DP3: applied to {P} and {A}')

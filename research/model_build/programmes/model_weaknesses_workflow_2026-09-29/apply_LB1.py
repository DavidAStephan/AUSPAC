#!/usr/bin/env python3
"""apply_LB1.py -- ROW LB1 (MW5.1, R153, PREREG_LB1.md, register §1.-708): the market employment host's lag and growth legs are
estimated on the ex-2020Q1-2021Q4 sample, EXACTLY (one free dummy per quarter), by the block's own conditional NLS run on a GENERATED
estimation copy of employment.mod (the dummies never reach the joint model). The full-sample fit stays as the printed comparator.
  A blocks/employment_xcovid_nls.m : NEW (copied from research/model_build/programmes/model_weaknesses_workflow_2026-09-29/staged/).
  B blocks/employment.m            : after the full-sample conditional NLS, call it and adopt its legs (the R89 rule below is unchanged).
  C blocks/employment.m            : the block report prints both fits.
Every anchor asserted exactly once; a sentinel refuses a second run. Usage: apply_LB1.py [--root <dd_twin dir>] [--dry]"""
import sys, pathlib, re, shutil
args = sys.argv[1:]; dry = '--dry' in args
here = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else here.parents[1] / 'dd_twin'
SENT = 'ROW LB1'
F = {'m': root / 'blocks' / 'employment.m'}; NEW = root / 'blocks' / 'employment_xcovid_nls.m'; STG = here / 'staged' / 'employment_xcovid_nls.m'
T = {k: p.read_text() for k, p in F.items()}
if any(SENT in t for t in T.values()) or NEW.exists(): sys.exit('apply_LB1: REFUSED -- sentinel present or helper already exists')
assert STG.exists(), 'apply_LB1: staged helper missing'
E = {'m': [
 ("assert(isscalar(cL1) && isscalar(cdy) && isfinite(tL1) && isfinite(tdy), 'employment ROW L1: the conditional NLS did not return both legs');\n",
  "assert(isscalar(cL1) && isscalar(cdy) && isfinite(tL1) && isfinite(tdy), 'employment ROW L1: the conditional NLS did not return both legs');\n"
  "% ---- ROW LB1 (MW5.1, R153, register 1.-708): the host's legs are taken from the ex-2020Q1-2021Q4 sample, EXACTLY (one free dummy per\n"
  "% quarter, on a GENERATED estimation copy of this model -- employment_xcovid_nls.m; the dummies never reach the joint model). The\n"
  "% full-sample fit above is kept as the comparator. The pandemic quarters carried the full-sample significance of the growth leg\n"
  "% (research/model_build/programmes/model_weaknesses_workflow_2026-09-29/rows/ROW_MW23.md); theta_h's R138 used the same exclusion.\n"
  "lb1_full = struct('cL1', cL1, 'tL1', tL1, 'cdy', cdy, 'tdy', tdy);\n"
  "lb1_x = employment_xcovid_nls(dbase, rangePAC, eparams_c);\n"
  "cL1 = lb1_x.cL1; tL1 = lb1_x.tL1; cdy = lb1_x.cdy; tdy = lb1_x.tdy;\n"
  "fprintf('employment ROW LB1 (R153): ex-2020Q1-2021Q4 conditional NLS au_n_dy %+.6f (t %.2f), au_n_pac_L1 %+.6f (t %.2f) | full-sample comparator au_n_dy %+.6f (t %.2f), au_n_pac_L1 %+.6f (t %.2f)\\n', cdy, tdy, cL1, tL1, lb1_full.cdy, lb1_full.tdy, lb1_full.cL1, lb1_full.tL1);\n"),
 ("fprintf(fid, 'CONDITIONAL NLS (ROW L1) -- the EC speed held at b0_n %.4f: au_n_pac_L1 %+.6f (t %.2f), au_n_dy %+.6f (t %.2f)\\n', pprod('b0_n'), cL1, tL1, cdy, tdy);\n",
  "fprintf(fid, 'CONDITIONAL NLS (ROW L1) -- the EC speed held at b0_n %.4f: au_n_pac_L1 %+.6f (t %.2f), au_n_dy %+.6f (t %.2f)\\n', pprod('b0_n'), cL1, tL1, cdy, tdy);\n"
  "fprintf(fid, '  ROW LB1 (R153): the fit above is on the EX-2020Q1-2021Q4 sample (one free dummy per quarter: %s); the full-sample comparator is au_n_pac_L1 %+.6f (t %.2f), au_n_dy %+.6f (t %.2f)\\n', sprintf('%+.4f ', lb1_x.dummies), lb1_full.cL1, lb1_full.tL1, lb1_full.cdy, lb1_full.tdy);\n"),
]}
for k, ed in E.items():
    for old, new in ed:
        n = T[k].count(old)
        if n != 1: sys.exit(f'apply_LB1: REFUSED -- anchor found {n}x in {F[k].name}: {old[:80]!r}')
BAD = re.compile(r'(?i)\b(feeds nothing|reporting[- ]only|read by nothing|has no driver|inert)\b')
for ed in E.values():
    for _, new in ed:
        if BAD.search(new): sys.exit('apply_LB1: REFUSED -- a new line carries a Check T claim phrase')
if BAD.search(STG.read_text()): sys.exit('apply_LB1: REFUSED -- the helper carries a Check T claim phrase')
print('apply_LB1: E0 PASS -- 2 anchors found exactly once; helper staged; no Check T phrase')
if dry: sys.exit(0)
for k, ed in E.items():
    for old, new in ed: T[k] = T[k].replace(old, new, 1)
    F[k].write_text(T[k])
shutil.copyfile(STG, NEW)
print('apply_LB1: applied to %s; new %s' % (F['m'], NEW))

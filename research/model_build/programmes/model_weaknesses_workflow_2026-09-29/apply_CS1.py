#!/usr/bin/env python3
"""apply_CS1.py -- ROW CS1 (MW6.1, R154, PREREG_CS1.md, register §1.-708): the consumption target's real-rate semi-elasticity (the tied
pair au_c_tw_i = au_c_tw_i_live = theta, au_c_tw_pi = au_c_tw_pi_live = -theta) is the AU ESTIMATE theta = -0.017451569012 (t -2.11,
full sample; research/model_build/programmes/model_weaknesses_workflow_2026-09-29/evidence/mw3/cs1_rate_estimate.txt, the exact route on the model's own
residual), not FR-BDF's anchor (production a_c_i/100 = -0.011456). A literal with provenance (the DP1/R138 precedent): the consumption
block has no estimation stage. The block asserts the literal against its evidence file, so a stale value fails loudly.
  A blocks/consumption.m : after direct_i/direct_pi, the anchor is kept as cs1_prod_* and direct_i/direct_pi take the estimate.
  B blocks/consumption.m : the M2/c assert checks the estimate (and, separately, that the anchor is still production's).
Every anchor asserted exactly once; a sentinel refuses a second run. Usage: apply_CS1.py [--root <dd_twin dir>] [--dry]"""
import sys, pathlib, re
args = sys.argv[1:]; dry = '--dry' in args
here = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else here.parents[1] / 'dd_twin'
SENT = 'ROW CS1'
F = {'m': root / 'blocks' / 'consumption.m'}
T = {k: p.read_text() for k, p in F.items()}
if any(SENT in t for t in T.values()): sys.exit('apply_CS1: REFUSED -- sentinel present (already applied)')
E = {'m': [
 ("direct_i  = pprod('a_c_i')  / 100;\ndirect_pi = pprod('a_c_pi') / 100;\n",
  "direct_i  = pprod('a_c_i')  / 100;\ndirect_pi = pprod('a_c_pi') / 100;\n"
  "% ---- ROW CS1 (MW6.1, R154, register 1.-708): the target's real-rate semi-elasticity is the AU ESTIMATE, not FR-BDF's anchor. theta is the\n"
  "% tied pair (a_c_i = -a_c_pi) estimated with every ported coefficient held, on the model's own residual (the exact route, full sample,\n"
  "% t -2.11; research/model_build/programmes/model_weaknesses_workflow_2026-09-29/evidence/mw3/cs1_rate_estimate.txt). A literal with provenance (the DP1/R138\n"
  "% precedent): this block has no estimation stage. Re-estimate at each data vintage with tools/mw3_cs1_rate_estimate.py's exact route.\n"
  "cs1_prod_i = direct_i; cs1_prod_pi = direct_pi;   % FR-BDF's anchor (production a_c_i/100, a_c_pi/100), kept for provenance\n"
  "cs1_ev = fileread(fullfile('..', '..', 'research', 'model_build/programmes/model_weaknesses_workflow_2026-09-29', 'evidence', 'mw3', 'cs1_rate_estimate.txt'));\n"
  "cs1_tok = regexp(cs1_ev, 'CS1_THETA_FULL ([-+0-9.]+)', 'tokens', 'once'); assert(~isempty(cs1_tok), 'ROW CS1: the evidence file carries no CS1_THETA_FULL line');\n"
  "direct_i  = -0.017451569012;\ndirect_pi = -direct_i;\n"
  "assert(abs(direct_i - str2double(cs1_tok{1})) < 1e-12, 'ROW CS1: the literal %.12f is not the evidence file''s %s', direct_i, cs1_tok{1});\n"),
 ("assert(abs(pval('au_c_tw_i')  - pprod('a_c_i')/100)  < 1e-15 && ...\n       abs(pval('au_c_tw_pi') - pprod('a_c_pi')/100) < 1e-15, ...\n    'M2/c: belief rate/inflation weights must be production display-space a_c_i,a_c_pi over 100');\n",
  "assert(abs(pval('au_c_tw_i')  - direct_i)  < 1e-15 && abs(pval('au_c_tw_pi') - direct_pi) < 1e-15, ...\n"
  "    'ROW CS1: belief rate/inflation weights must be the AU estimate (the tied pair)');\n"
  "assert(abs(cs1_prod_i - pprod('a_c_i')/100) < 1e-15 && abs(cs1_prod_pi - pprod('a_c_pi')/100) < 1e-15, ...\n"
  "    'M2/c (provenance): the anchor kept beside the estimate must still be production display-space a_c_i,a_c_pi over 100');\n"),
]}
for k, ed in E.items():
    for old, new in ed:
        n = T[k].count(old)
        if n != 1: sys.exit(f'apply_CS1: REFUSED -- anchor found {n}x in {F[k].name}: {old[:80]!r}')
BAD = re.compile(r'(?i)\b(feeds nothing|reporting[- ]only|read by nothing|has no driver|inert)\b')
for ed in E.values():
    for _, new in ed:
        if BAD.search(new): sys.exit('apply_CS1: REFUSED -- a new line carries a Check T claim phrase')
print('apply_CS1: E0 PASS -- 2 anchors found exactly once; no Check T phrase')
if dry: sys.exit(0)
for k, ed in E.items():
    for old, new in ed: T[k] = T[k].replace(old, new, 1)
    F[k].write_text(T[k])
print('apply_CS1: applied to %s' % F['m'])

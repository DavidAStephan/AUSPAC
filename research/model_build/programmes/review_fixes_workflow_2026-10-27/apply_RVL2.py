#!/usr/bin/env python3
"""apply_RVL2.py -- R378 v2 (the principal, 2026-10-29: "stop and restart with dummies"): the market-hours host takes its native joint NLS on the
EX-2020Q1-2021Q4 sample (one free dummy per quarter, employment_xcovid_nls.m) as a SET -- EC 0.050 (t 1.76), L1 0.285 (t 2.56), dy 0.382 (t 2.06)
on the 10-29 vintage -- instead of v1's full-sample set (EC 0.168, L1 0.333, dy 1.464: the pandemic quarters quadrupled the growth leg).
Applied ON TOP of apply_RVL.py (v1; its block is rewritten in place). Usage: apply_RVL2.py --root <...>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'blocks' / 'employment.m').is_file(), 'apply_RVL2: --root <...>/auspac is required'
DRY = '--dry' in sys.argv
p = root / 'blocks' / 'employment.m'; s = p.read_text(encoding='utf-8'); assert 'R378 v2' not in s, 'apply_RVL2: already applied'
i0 = s.find("% ⭐ R378 (register"); i1 = s.find("set_param_value('au_ecm_pac_l', ec_live);\neparams_c = rmfield(eparams_n, 'au_ecm_pac_l');\n")
assert i0 > 0 and i1 > i0 and s.count("% ⭐ R378 (register") == 1, 'apply_RVL2: R378 v1 block anchor (apply_RVL.py must be applied first)'
new = ("% ⭐ R378 v2 (register §1.-1075, the principal 2026-10-29: \"ok try fast gap, slow error\", then \"stop and restart with dummies\"): the hours\n"
       "% host takes its OWN native joint NLS on the EX-2020Q1-2021Q4 sample (one free dummy per quarter; the LB1 design, now with the EC leg free)\n"
       "% as a SET (EC, L1, dy), overriding the SP.C1 v2 rule's carry of the heads host's set (fast EC 0.5034, slow gap 0.231, momentum 0.798; the\n"
       "% native EC's |t| is below R89 on both samples). v1 took the full-sample set (EC 0.168, dy 1.464): the pandemic quarters quadrupled the growth\n"
       "% leg. Supersedes R377 (momentum 0 alone; tested, not landed). The full-sample native fit stays printed as the comparator.\n"
       "ec_carried = ec_live; L1_carried = L1_live; dy_carried = dy_live;\n"
       "xn = employment_xcovid_nls(dbase, rangePAC, eparams_n);\n"
       "assert(isscalar(xn.cEC) && isfinite(xn.tEC) && xn.cEC > 0, 'employment R378: the ex-2020-21 native fit did not return a positive EC leg');\n"
       "ec_live = xn.cEC; L1_live = xn.cL1; dy_live = xn.cdy;\n"
       "stag = sprintf('R378 v2 (register 1.-1075): the ex-2020-21 native joint NLS adopted as a SET by ruling (t EC %.2f, L1 %.2f, dy %.2f; carried EC %.4f, L1 %.4f, dy %.4f)', xn.tEC, xn.tL1, xn.tdy, ec_carried, L1_carried, dy_carried);\n"
       "ec_tag = ['ESTIMATED -- ' stag]; L1_tag = ec_tag; dy_tag = ec_tag;\n"
       "fprintf('employment R378: hours host EC %.4f -> %.4f, L1 %.4f -> %.4f, dy %.4f -> %.4f (ex-2020-21 native, t %.2f/%.2f/%.2f) | full-sample native comparator EC %+.4f (t %.2f), L1 %+.4f (t %.2f), dy %+.4f (t %.2f)\\n', ...\n"
       "    ec_carried, ec_live, L1_carried, L1_live, dy_carried, dy_live, xn.tEC, xn.tL1, xn.tdy, nat_ec_n, t_ec, nat_L1_n, t_l1, nat_dy_n, t_dy);\n")
s = s[:i0] + new + s[i1:]
if DRY: print('would write blocks/employment.m')
else: p.write_text(s, encoding='utf-8'); print('apply_RVL2: wrote blocks/employment.m')

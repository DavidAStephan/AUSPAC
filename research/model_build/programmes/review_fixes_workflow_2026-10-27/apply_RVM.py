#!/usr/bin/env python3
"""apply_RVM.py -- R379 (the principal, 2026-10-29: "Momentum 0.40, carried EC/gap"): the market-hours host's momentum leg au_l_pac_L1 is
CALIBRATED at 0.40; the EC speed and the growth leg stay the SP.C1 v2 rule's carried set (0.5034 / 0.231). Rewrites R378 v2's block in place
(apply_RVL.py + apply_RVL2.py first). Tested and not landed before it:
  - R377: momentum 0 (evidence/rvk/; responses shrank 2-3x, the MCE cost-push dwelling knife-edge);
  - R378 v1: the full-sample native set (stopped);
  - R378 v2: the ex-2020-21 native set (evidence/rvl2/; KILLED at D5: R0 unemployment fell after a tightening).
The ex-2020-21 native joint fit stays printed as a comparator. Usage: apply_RVM.py --root <...>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'blocks' / 'employment.m').is_file(), 'apply_RVM: --root <...>/auspac is required'
DRY = '--dry' in sys.argv
p = root / 'blocks' / 'employment.m'; s = p.read_text(encoding='utf-8'); assert 'R379' not in s, 'apply_RVM: already applied'
i0 = s.find("% ⭐ R378 v2 (register"); i1 = s.find("set_param_value('au_ecm_pac_l', ec_live);\neparams_c = rmfield(eparams_n, 'au_ecm_pac_l');\n")
assert i0 > 0 and i1 > i0 and s.count("% ⭐ R378 v2 (register") == 1, 'apply_RVM: R378 v2 block anchor'
new = ("% ⭐ R379 (register §1.-1076, the principal 2026-10-29): the hours host's momentum leg (au_l_pac_L1, the AR(1) on last quarter's hours\n"
       "% growth) is CALIBRATED at 0.40; the EC speed and the growth leg stay the set the SP.C1 v2 rule chose above (carried: 0.5034 / 0.231). Carried\n"
       "% at 0.798 the host had a complex root pair of modulus 0.889 (period 8.4 q), the unemployment wobble (review_fixes_workflow_2026-10-27/evidence/\n"
       "% hours_wobble/); 0.40 sits inside the hours data's own estimates (0.29-0.33 native, 0.36-0.63 conditional). Tested and not landed first:\n"
       "% R377 (momentum 0) and R378 (the native sets; the ex-2020-21 set killed at D5). Disclosed (disclosure 35).\n"
       "L1_carried = L1_live; L1_live = 0.40;\n"
       "xn = employment_xcovid_nls(dbase, rangePAC, eparams_n);\n"
       "L1_tag = sprintf('CALIBRATED 0.40 (R379, register 1.-1076; carried %.4f; native %.4f t %.2f; ex-2020-21 native %.4f t %.2f)', L1_carried, nat_L1_n, t_l1, xn.cL1, xn.tL1);\n"
       "fprintf('employment R379: host momentum au_l_pac_L1 %.4f -> 0.40 (EC %.4f, dy %.4f kept) | full-sample native EC %+.4f (t %.2f), L1 %+.4f (t %.2f), dy %+.4f (t %.2f) | ex-2020-21 native EC %+.4f (t %.2f), L1 %+.4f (t %.2f), dy %+.4f (t %.2f)\\n', ...\n"
       "    L1_carried, ec_live, dy_live, nat_ec_n, t_ec, nat_L1_n, t_l1, nat_dy_n, t_dy, xn.cEC, xn.tEC, xn.cL1, xn.tL1, xn.cdy, xn.tdy);\n")
s = s[:i0] + new + s[i1:]
if DRY: print('would write blocks/employment.m')
else: p.write_text(s, encoding='utf-8'); print('apply_RVM: wrote blocks/employment.m')

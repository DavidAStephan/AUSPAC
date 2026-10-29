#!/usr/bin/env python3
"""apply_RVL.py -- R378 (the principal, 2026-10-29: "ok try fast gap, slow error"): the market-hours host takes its OWN native joint NLS as a SET
(EC, L1, dy: full sample 0.168 / 0.333 / 1.464), overriding the SP.C1 v2 set rule's carry of the heads host's set (EC 0.5034, L1 0.798, dy 0.231;
the native EC's |t| 1.50 is below R89). Supersedes R377 (momentum 0 alone: tested, not landed; evidence/rvk/). As a set the host's roots are real
(about 0.66 and 0.50). employment_xcovid_nls.m also returns the EC leg, so the block prints the ex-2020-21 NATIVE joint fit as a comparator
(the LB1 row found the pandemic quarters carry the growth leg's full-sample significance).
Usage: apply_RVL.py --root <...>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'blocks' / 'employment.m').is_file(), 'apply_RVL: --root <...>/auspac is required'
DRY = '--dry' in sys.argv
p = root / 'blocks' / 'employment.m'; s = p.read_text(encoding='utf-8'); assert 'R378' not in s, 'apply_RVL: already applied'
i0 = s.find("% ⭐ R377 (register"); i1 = s.find("set_param_value('au_ecm_pac_l', ec_live);\neparams_c = rmfield(eparams_n, 'au_ecm_pac_l');\n")
assert i0 > 0 and i1 > i0 and s.count("% ⭐ R377 (register") == 1, 'apply_RVL: R377 block anchor (apply_RVK.py must be applied first)'
new = ("% ⭐ R378 (register §1.-1075, the principal 2026-10-29: \"ok try fast gap, slow error\"): the hours host takes its OWN native joint NLS as a\n"
       "% SET (EC, L1, dy), overriding the SP.C1 v2 rule's carry of the heads host's set (fast EC 0.5034, slow gap 0.231, momentum 0.798; the native\n"
       "% EC's |t| is below R89). Supersedes R377 (momentum 0 alone; tested, not landed). The ex-2020-21 native joint fit is printed as a comparator.\n"
       "ec_carried = ec_live; L1_carried = L1_live; dy_carried = dy_live;\n"
       "ec_live = nat_ec_n; L1_live = nat_L1_n; dy_live = nat_dy_n;\n"
       "ec_tag = sprintf('ESTIMATED -- the native joint NLS adopted as a SET by ruling (R378, register 1.-1075; t EC %.2f, L1 %.2f, dy %.2f; carried EC %.4f, L1 %.4f, dy %.4f)', t_ec, t_l1, t_dy, ec_carried, L1_carried, dy_carried);\n"
       "L1_tag = ec_tag; dy_tag = ec_tag;\n"
       "xn = employment_xcovid_nls(dbase, rangePAC, eparams_n);\n"
       "fprintf('employment R378: hours host EC %.4f -> %.4f, L1 %.4f -> %.4f, dy %.4f -> %.4f (native full sample, t %.2f/%.2f/%.2f) | ex-2020-21 native comparator EC %+.4f (t %.2f), L1 %+.4f (t %.2f), dy %+.4f (t %.2f)\\n', ...\n"
       "    ec_carried, ec_live, L1_carried, L1_live, dy_carried, dy_live, t_ec, t_l1, t_dy, xn.cEC, xn.tEC, xn.cL1, xn.tL1, xn.cdy, xn.tdy);\n")
s = s[:i0] + new + s[i1:]
q = root / 'blocks' / 'employment_xcovid_nls.m'; t = q.read_text(encoding='utf-8')
o2 = "out = struct('cL1', g('au_l_pac_L1'), 'tL1', gt('au_l_pac_L1'), 'cdy', g('au_l_dy'), 'tdy', gt('au_l_dy'), ...\n"
assert t.count(o2) == 1 and 'cEC' not in t, 'apply_RVL: xcovid anchor'
t = t.replace(o2, "% R378: the EC leg too, when the caller frees it (empty on the conditional design, where EC is held)\n"
                  "out = struct('cL1', g('au_l_pac_L1'), 'tL1', gt('au_l_pac_L1'), 'cdy', g('au_l_dy'), 'tdy', gt('au_l_dy'), 'cEC', g('au_ecm_pac_l'), 'tEC', gt('au_ecm_pac_l'), ...\n")
if DRY: print('would write blocks/employment.m and blocks/employment_xcovid_nls.m')
else: p.write_text(s, encoding='utf-8'); q.write_text(t, encoding='utf-8'); print('apply_RVL: wrote blocks/employment.m, blocks/employment_xcovid_nls.m')

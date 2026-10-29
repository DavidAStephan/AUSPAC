#!/usr/bin/env python3
"""apply_RVK.py -- R377 (the principal, 2026-10-29: "can we remove the ar(1) term in total hours?"): the market-hours host's momentum leg
au_l_pac_L1 (the AR(1) on last quarter's hours growth) is CALIBRATED at 0. It was carried from the heads host (0.798, disclosure 35) and with the
carried EC 0.5034 gave the host a complex root pair, modulus 0.889, period 8.4 q: the unemployment wobble (evidence/hours_wobble/). Set AFTER the
SP.C1 set rule and BEFORE the re-mint, so h and the GN correction are re-derived at the new speed. The native and conditional fits stay comparators
(native L1 0.29-0.33, |t| ~2.4; conditional at EC 0.5034 ~0.59, t 3.8): this is a calibration AGAINST a significant estimate, disclosed.
Usage: apply_RVK.py --root <...>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'blocks' / 'employment.m').is_file(), 'apply_RVK: --root <...>/auspac is required'
DRY = '--dry' in sys.argv
p = root / 'blocks' / 'employment.m'; s = p.read_text(encoding='utf-8'); assert 'R377' not in s, 'apply_RVK: already applied'
old = "set_param_value('au_ecm_pac_l', ec_live);\neparams_c = rmfield(eparams_n, 'au_ecm_pac_l');\n"
assert s.count(old) == 1, 'apply_RVK: anchor'
new = ("% ⭐ R377 (register §1.-1074, the principal 2026-10-29: \"can we remove the ar(1) term in total hours?\"): the host's momentum leg\n"
       "% (au_l_pac_L1, the AR(1) on last quarter's hours growth) is CALIBRATED at 0, whichever set the rule above chose. Carried at 0.798 with the\n"
       "% EC 0.5034 it gave a complex root pair (modulus 0.889, period 8.4 q) -- the unemployment wobble (review_fixes_workflow_2026-10-27/evidence/\n"
       "% hours_wobble/). Against a significant estimate (native and conditional fits, printed below as comparators): disclosed (disclosure 35).\n"
       "L1_carried = L1_live; L1_live = 0;\n"
       "L1_tag = sprintf('CALIBRATED 0 (R377, register 1.-1074: the AR(1) leg on lagged hours growth removed; carried %.4f, native %.4f t %.2f)', L1_carried, nat_L1_n, t_l1);\n"
       "fprintf('employment R377: host momentum au_l_pac_L1 %.4f -> 0 (native %.4f, t %.2f)\\n', L1_carried, nat_L1_n, t_l1);\n" + old)
s = s.replace(old, new)
if DRY: print('would write blocks/employment.m')
else: p.write_text(s, encoding='utf-8'); print('apply_RVK: wrote blocks/employment.m')

#!/usr/bin/env python3
"""apply_SP_D4.py -- ROW SP.D4 (R223, PREREG_SP_D4.md; register §1.-823): the consumption host's EC speed CALIBRATED at 0.12 (was PORTED b0_c
0.2006); the block mints the expectation at 0.12. blocks/consumption.m only. Usage: python3 apply_SP_D4.py [--root <auspac dir>] [--dry].
Anchors asserted once; refuses a second run (sentinel ROW SP.D4)."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; M = 'blocks/consumption.m'; s = (root / M).read_text(encoding='utf-8')
assert 'ROW SP.D4' not in s, 'apply_SP_D4: sentinel present -- refusing a second run'
def rep(old, new):
    global s; n = s.count(old); assert n == 1, 'apply_SP_D4: anchor %dx: %r' % (n, old[:90]); s = s.replace(old, new)
rep("port.au_ecm_pac_consumption = pprod('b0_c');\n",
    "% ⭐ ROW SP.D4 (R223, register §1.-823): the EC speed is CALIBRATED at 0.12, no longer ported (b0_c 0.2006). AU data, PAC-consistent\n"
    "% (SP.D2/D3b/D3d, §1.-818..-822): 0.04-0.14 across every spec with the COVID dummies, 0.2006 rejected in all but one; 0.12 sits inside\n"
    "% most intervals and is FR-BDF's. An R214 exception (the lag and short-run legs stay ported), disclosed. The mint below runs AT this value.\n"
    "calib_ec_consumption = 0.12;\n")
rep("set_param_value('au_ecm_pac_consumption', port.au_ecm_pac_consumption);",
    "set_param_value('au_ecm_pac_consumption', calib_ec_consumption);   % ROW SP.D4: calibrated (R223)")
rep("fprintf(fid, '\\nPORTED (READ from auspac/ported/model_object.json — companion laws, host speeds):\\n');",
    "fprintf(fid, '\\nCALIBRATED (ROW SP.D4, R223 -- inside the AU PAC-consistent range 0.04-0.14; an R214 exception):\\n');\n"
    "fprintf(fid, '  %-28s = %+.16f\\n', 'au_ecm_pac_consumption', pval('au_ecm_pac_consumption'));\n"
    "fprintf(fid, '\\nPORTED (READ from auspac/ported/model_object.json — companion laws, host speeds):\\n');")
if DRY: print('apply_SP_D4: DRY -- all anchors found once'); sys.exit(0)
(root / M).write_text(s, encoding='utf-8'); print('apply_SP_D4: edited', root / M)

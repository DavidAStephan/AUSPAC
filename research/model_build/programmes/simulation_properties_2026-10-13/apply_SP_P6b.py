#!/usr/bin/env python3
"""apply_SP_P6b.py -- ROW SP.P6b (R275, PREREG_SP_P3.md Addendum Q; register §1.-907): the exchange-rate law's inflation-differential leg au_s_pi
CALIBRATED at 0.2 (on top of apply_SP_P6.py's 0). 0.2 lies inside the F15 real-TWI estimate's 95 % interval (-0.94, s.e. 0.597: -2.11 .. +0.23) and
inside the R0 window [0.1, 0.5] where both the efficiency-shock and the cost-push real-exchange-rate class signs hold (sp_p6_apigrid.txt). The leg is the
model's stand-in for the real-rate UIP channel (higher inflation lowers the real rate -> depreciation). Usage: apply_SP_P6b.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; F = 'blocks/financial.m'
s = (root / F).read_text(encoding='utf-8'); assert 'ROW SP.P6b' not in s, 'apply_SP_P6b: sentinel present'
a = "    'au_s_pi',            0 * S_BRIDGE_PI);   % ⭐ ROW SP.P6 (R273, §1.-902): ZERO"
assert s.count(a) == 1, 'apply_SP_P6b: anchor (apply_SP_P6.py first)'
s = s.replace(a, "    'au_s_pi',            0.002 * S_BRIDGE_PI);   % ⭐ ROW SP.P6b (R275, §1.-907): CALIBRATED 0.2 -- inside the F15 95 %% interval -2.11..+0.23 and the\n"
                 "    ... % R0 window [0.1, 0.5] where the efficiency and cost-push RER class signs both hold; the real-rate-UIP stand-in. [superseded 2026-10-18, row SP.P6b] ROW SP.P6 (R273, §1.-902): ZERO")
s = s.replace("0.002 * S_BRIDGE_PI);   % ⭐ ROW SP.P6b (R275, §1.-907): CALIBRATED 0.2 -- inside the F15 95 %% interval", "0.002 * S_BRIDGE_PI);   % ⭐ ROW SP.P6b (R275, §1.-907): CALIBRATED 0.2 -- inside the F15 95 % interval")
if DRY: print('apply_SP_P6b: DRY -- anchor found once; ' + F); sys.exit(0)
(root / F).write_text(s, encoding='utf-8'); print('apply_SP_P6b: edited', root / F)

#!/usr/bin/env python3
"""apply_DH3.py -- ROW DH3.3 (R133, PREREG_DH3.md): labour hoarding as an hours share theta_h in the LIVE employment target.
Multiplies the live target's output-gap loading by (1 - au_theta_h) in apply_live_n_target.m (ygap / ygap_rw) and in build_joint_mce.m
(ancY / ancYR / mceform). au_theta_h = 1 - 0.30/(1 - 0.67) (FR-BDF wp736 Table 4.5.7 p.52; the auspac's own estimate is not identified).
Every anchor applied exactly once; a sentinel refuses a second run. Usage: apply_DH3.py [--root <auspac dir>] [--dry]"""
import sys, pathlib, re
args = sys.argv[1:]; dry = '--dry' in args
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else pathlib.Path(__file__).resolve().parents[2] / 'auspac'
SENT = 'ROW DH3 (R133'
A = root / 'model' / 'apply_live_n_target.m'; B = root / 'model' / 'build_joint_mce.m'
ta, tb = A.read_text(), B.read_text()
if SENT in ta or SENT in tb: sys.exit('apply_DH3: REFUSED -- sentinel present (already applied)')
# E0: au_theta_h must be a new name anywhere in auspac sources
for p in list(root.rglob('*.m')) + list(root.rglob('*.mod')) + list(root.rglob('*.inc')):
    if '/+' in str(p) or re.search(r'/consumption_joint[^/]*/', str(p)): continue
    if 'au_theta_h' in p.read_text(errors='replace'): sys.exit(f'apply_DH3: REFUSED -- au_theta_h already used in {p}')
TH = "au_theta_h = 1 - 0.30/(1 - 0.67);   // ROW DH3 (R133, register 1.-672): the HOURS share of the cyclical labour requirement; desired heads load (1 - theta_h) on the output gap. CALIBRATED: FR-BDF wp736 Table 4.5.7 p.52 (n_hat = 0.30*y_hat(-1) + 0.67*n_hat(-1), long-run 0.909); the auspac's own estimate is 0.0665, t 0.46, not identified (evidence/dh3/theta_h_fit.txt)\\n"
edits_a = [
 ("live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y+au_n_rw*AU_RW_L(-1))';",
  "live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)+au_n_rw*AU_RW_L(-1))';   % ROW DH3 (R133: hours absorb theta_h of the gap leg)"),
 ("live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y';",
  "live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)';   % ROW DH3 (R133)"),
 ("n0  = numel(txt);\ntxt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');",
  "if any(strcmp(legs, {'ygap', 'ygap_rw'}))   % ROW DH3 (R133): declare and assign theta_h only where the live string reads it\n"
  "    txt = regexprep(txt, '^parameters\\n', ['parameters' newline sprintf('\\tau_theta_h\\n')], 'once', 'lineanchors');\n"
  "    asg = [asg sprintf('" + TH.replace("'", "''") + "')];\n"
  "end\n"
  "n0  = numel(txt);\ntxt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');"),
]
edits_b = [
 ("mceform = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_n_hat_y+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';",
  "mceform = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_n_hat_y*(1-au_theta_h)+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';   % ROW DH3 (R133)"),
 ("ancY = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y';",
  "ancY = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)';   % ROW DH3 (R133): the base's gap leg carries (1 - theta_h)"),
 ("ancYR = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y+au_n_rw*AU_RW_L(-1))';",
  "ancYR = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)+au_n_rw*AU_RW_L(-1))';   % ROW DH3 (R133)"),
]
for name, t, E in (('apply_live_n_target.m', ta, edits_a), ('build_joint_mce.m', tb, edits_b)):
    for old, new in E:
        n = t.count(old)
        if n != 1: sys.exit(f'apply_DH3: REFUSED -- anchor found {n}x in {name}: {old[:70]}')
# Check T phrase scan of new lines (the apply_NL4E3.py precedent, reduced to the capability/absence phrases Check T reads)
BAD = re.compile(r'(?i)\b(feeds nothing|reporting[- ]only|read by nothing|has no driver|inert)\b')
for _, new in edits_a + edits_b:
    if BAD.search(new): sys.exit('apply_DH3: REFUSED -- a new line carries a Check T claim phrase')
print('apply_DH3: E0 PASS -- 3 + 3 anchors found exactly once; au_theta_h is a new name; no Check T phrase in new text')
if dry: sys.exit(0)
for old, new in edits_a: ta = ta.replace(old, new, 1)
for old, new in edits_b: tb = tb.replace(old, new, 1)
A.write_text(ta); B.write_text(tb)
print(f'apply_DH3: applied to {A} and {B}')

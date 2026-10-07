#!/usr/bin/env python3
"""apply_IR6_2.py -- R184 (register §1.-728): the employment target's launch add-factor (IR6.1's opt-in) becomes the forecasting mode's
default, rho = 0.9; AUSPAC_REBASE_NTGT_DECAY=0 switches it off (the pre-row behaviour). Six anchors in auspac/parity/auspac_baseline.m, each
asserted exactly once; a sentinel refuses a second run. Usage: apply_IR6_2.py [--root <auspac dir>] [--dry]"""
import sys, os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'auspac')
if '--root' in sys.argv: root = sys.argv[sys.argv.index('--root') + 1]
dry = '--dry' in sys.argv
p = os.path.join(root, 'parity', 'auspac_baseline.m'); s = open(p).read()
assert 'R184' not in s, 'apply_IR6_2: sentinel R184 already present -- refusing a second run'
A1 = """    % ⚠ IR6.1 (R171, register §1.-722; SCOPING OPT-IN, OFF BY DEFAULT -- unset leaves this function bit-identical). AUSPAC_REBASE_NTGT_DECAY=rho"""
B1 = """    % ⭐ R184 (register §1.-728, row IR6.2): THE FORECASTING MODE'S DEFAULT, rho = 0.9 (unset = 0.9; AUSPAC_REBASE_NTGT_DECAY=0 = OFF, the
    % pre-row behaviour, kept as a sensitivity). Measured at IR6.1 (R171): T0 unemployment RMSE h1-h4 halves, IRFs within 0.8 % of a peak; the
    % momentum term (0.80 x the launch quarter's employment growth) still moves the first quarter (DISCLOSURES line 6).
    % IR6.1's design note: AUSPAC_REBASE_NTGT_DECAY=rho"""
A2 = """    if ~isempty(getenv('AUSPAC_REBASE_NTGT_DECAY'))
        nrho = str2double(getenv('AUSPAC_REBASE_NTGT_DECAY'));"""
B2 = """    nenv = getenv('AUSPAC_REBASE_NTGT_DECAY'); if isempty(nenv), nenv = '0.9'; end   % R184: ON by default
    if ~strcmp(strtrim(nenv), '0')
        nrho = str2double(nenv);"""
A3 = "IR6.1 employment-target launch add-factor %+.6f decaying at %.3f/q on res_AU_N_O (SCOPING)"
B3 = "employment-target launch add-factor %+.6f decaying at %.3f/q on res_AU_N_O (R184; =0 disables)"
A4 = "A forecasting-mode convention (R74/R145): measured here, returned to the principal before anything lands."
B4 = "A forecasting-mode convention (R74/R145): measured at IR6.1, landed as the default under R184 (row IR6.2)."
A5 = "ntshift = 0;   % IR6.1 (R171, SCOPING ONLY): the employment target's launch-state shift under AUSPAC_REBASE_NTGT_DECAY (OFF by default)"
B5 = "ntshift = 0;   % R184 (row IR6.2): the employment target's launch-state shift under AUSPAC_REBASE_NTGT_DECAY (ON by default, rho 0.9; =0 disables)"
A6 = "if ntshift ~= 0   % IR6.1 (SCOPING): the employment target's launch STATE carries the add-factor"
B6 = "if ntshift ~= 0   % R184 (row IR6.2): the employment target's launch STATE carries the add-factor"
for a, b in ((A1, B1), (A2, B2), (A3, B3), (A4, B4), (A5, B5), (A6, B6)):
    n = s.count(a); assert n == 1, 'apply_IR6_2: anchor found %d times: %s' % (n, a[:70])
    s = s.replace(a, b)
if dry: print('apply_IR6_2: DRY RUN -- 6 anchors found exactly once; nothing written'); sys.exit(0)
open(p, 'w').write(s); print('apply_IR6_2: wrote %s (6 anchors)' % p)

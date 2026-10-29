#!/usr/bin/env python3
"""apply_RVJ.py -- R376 (the principal, 2026-10-29: "set it to 0.85", register §1.-1072): the policy rule's smoothing au_taylor_rho is CALIBRATED
at 0.85 (the estimate 0.9615, SP.M9, is overridden); attempt 2: rho ALONE (attempt 1 held the long-run responses and quadrupled the short-run reactions:
D2' NOT MET on the policy rate's eps_g/eps_s cells, D3 lost MCE eps_tot_perm dwellings). The belief VAR's own rate law
(bc_a1_i, bc_a2_i) is unchanged, so R0's exchange rate and 10-year rate still price the data's rate persistence (disclosed).
Usage: apply_RVJ.py --root <...>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'blocks' / 'policy.m').is_file(), 'apply_RVJ: --root <...>/auspac is required'
DRY = '--dry' in sys.argv
p = root / 'blocks' / 'policy.m'; s = p.read_text(encoding='utf-8'); assert 'R376' not in s, 'apply_RVJ: already applied'
old = "% ---- then the PORT overwrites, before anything downstream reads the rule -------------\n"
assert s.count(old) == 1, 'apply_RVJ: anchor'
new = ("% ---- ⭐ R376 (register §1.-1072, the principal: \"set it to 0.85\"): the smoothing is CALIBRATED at 0.85, overriding the estimate above;\n"
       "% the inflation and slack coefficients are re-derived so the LONG-RUN responses stay those the estimate implies (pi_r/(1-rho), u_r/(1-rho)).\n"
       "% Measured before (evidence/cons_mon/r0_rule085.txt): R0 +100 bp consumption trough -0.29 % at Q36 -> -0.14 % at Q7; the rate +0.57 -> +0.03 pp at Q12.\n"
       "% ATTEMPT 2 (the principal's literal instruction): rho ALONE -- the short-run inflation and slack reactions stay as estimated/ported; the\n"
       "% long-run inflation response becomes pi_r/(1-0.85). Attempt 1 held the long-run responses and quadrupled the short-run reactions (D2' NOT MET).\n"
       "rho_est = port.au_taylor_rho; port.au_taylor_rho = 0.85;\n"
       "rho_tag = sprintf('CALIBRATED 0.85 (R376, §1.-1072; the estimate %.4f overridden; pi_r and u_r unchanged)', rho_est);\n"
       "fprintf('policy R376: rho %.4f -> 0.85 alone; pi_r %.4f, u_r %.4f (long-run pi %.4f)\\n', rho_est, port.au_taylor_pi_r, port.au_taylor_u_r, port.au_taylor_pi_r/(1 - 0.85));\n\n" + old)
s = s.replace(old, new)
if DRY: print('would write blocks/policy.m')
else: p.write_text(s, encoding='utf-8'); print('apply_RVJ: wrote blocks/policy.m')

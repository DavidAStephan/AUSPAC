#!/usr/bin/env python3
"""apply_RVX.py -- R384 (principal 2026-10-30, "Faster rule, Taylor principle held"), after RVXL1 killed at D5 on PF wall W3e and the
bisection (evidence/rvx/w3e_bisect/) put the kill on R376 (rho 0.85 ALONE: long-run inflation response 0.28 < 1). The rule's smoothing
is calibrated at 0.92 and pi_r is re-derived so the LONG-RUN inflation response stays the estimate's, pi_r = pi_r_est*(1-0.92)/(1-rho_est)
(1.081); u_r unchanged. Edits auspac/blocks/policy.m only. Usage: python3 apply_RVX.py --root <auspac dir>"""
import argparse, pathlib
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); a = ap.parse_args()
f = pathlib.Path(a.root) / 'blocks' / 'policy.m'; t = f.read_text()
old = """rho_est = port.au_taylor_rho; port.au_taylor_rho = 0.85;
rho_tag = sprintf('CALIBRATED 0.85 (R376, §1.-1072; the estimate %.4f overridden; pi_r and u_r unchanged)', rho_est);
fprintf('policy R376: rho %.4f -> 0.85 alone; pi_r %.4f, u_r %.4f (long-run pi %.4f)\\n', rho_est, port.au_taylor_pi_r, port.au_taylor_u_r, port.au_taylor_pi_r/(1 - 0.85));
"""
new = """% ⭐ R384 (register §1.-1084, the principal: "Faster rule, Taylor principle held") SUPERSEDES attempt 2: RVXL1 killed at D5 on PF wall
% W3e and the bisection (evidence/rvx/w3e_bisect/) put the kill on R376's rho 0.85 ALONE, whose long-run inflation response 0.28 is below 1.
% The smoothing is CALIBRATED at 0.92 and pi_r is re-derived so the long-run inflation response stays the estimate's (pi_r/(1-rho) = 1.081);
% u_r unchanged. Tier 0 (evidence/rvx/r0_rule092.txt): R0 +100 bp consumption trough -0.36 % @Q21 (estimate) -> -0.27 % @Q15.
rho_est = port.au_taylor_rho; pir_est = port.au_taylor_pi_r; port.au_taylor_rho = 0.92; port.au_taylor_pi_r = pir_est*(1 - 0.92)/(1 - rho_est);
rho_tag = sprintf('CALIBRATED 0.92 (R384, §1.-1084; the estimate %.4f overridden; pi_r re-derived, u_r unchanged)', rho_est);
pir_tag = sprintf('RE-DERIVED (R384, §1.-1084): the estimate %.6f x (1-0.92)/(1-%.4f), the long-run inflation response %.4f held', pir_est, rho_est, pir_est/(1 - rho_est));
fprintf('policy R384: rho %.4f -> 0.92; pi_r %.4f -> %.4f, u_r %.4f (long-run pi %.4f held)\\n', rho_est, pir_est, port.au_taylor_pi_r, port.au_taylor_u_r, port.au_taylor_pi_r/(1 - 0.92));
"""
assert t.count(old) == 1, 'apply_RVX: anchor (R376 attempt 2 block) found %d times' % t.count(old)
t = t.replace(old, new)
hdr_old = "% ---- ⭐ R376 (register §1.-1072, the principal: \"set it to 0.85\"): the smoothing is CALIBRATED at 0.85, overriding the estimate above;"
assert t.count(hdr_old) == 1, 'apply_RVX: header anchor'
t = t.replace(hdr_old, "% ---- ⭐ R376 (register §1.-1072, the principal: \"set it to 0.85\") [superseded 2026-10-30 by R384, below]: the smoothing was CALIBRATED at 0.85;")
f.write_text(t); print('apply_RVX: policy.m R384 applied (rho 0.92, pi_r re-derived for the long-run response)')

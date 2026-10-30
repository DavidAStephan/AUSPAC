#!/usr/bin/env python3
"""apply_BC11.py -- Programme BC row BC1.1 (R386/R387, register §1.-1087): the policy rule in Prima's (1-rho) form, AT THE
PARAMETERISATION LAYER of auspac/blocks/policy.m. Usage: apply_BC11.py --root <auspac dir>.
The joint equation stays reduced-form (the block's native dyn_ols needs a form linear in its parameters, and nine readers use
au_taylor_pi_r/u_r); policy.m now reports phi_pi = pi_r/(1-rho) and phi_u = u_r/(1-rho) as THE rule's long-run responses, tests
phi_pi against 1 (delta method on the R89 conditional OLS), and STOPS the pilot if the live phi_pi <= 1 (R387). The values written
are unchanged (R386: phi_u reproduces the live -0.3413), so the joint must reproduce byte for byte."""
import sys
root = sys.argv[sys.argv.index('--root') + 1]
p = f'{root}/blocks/policy.m'; s = open(p, encoding='utf-8').read()
A = "fprintf('policy R384: rho %.4f -> 0.92; pi_r %.4f -> %.4f, u_r %.4f (long-run pi %.4f held)\\n', rho_est, pir_est, port.au_taylor_pi_r, port.au_taylor_u_r, port.au_taylor_pi_r/(1 - 0.92));\n"
B = A + """
% ---- ⭐ Programme BC row BC1.1 (R386/R387, register §1.-1087; workflow prima_lessons_workflow_2026-10-30): THE RULE IN PRIMA's (1-rho) FORM.
% Prima (Bank of Canada SAP 2026-47, eq. 3) writes r = rho*r(-1) + (1-rho)*[phi_pi*pi_gap + phi_y*gap]: the long-run responses are the
% PARAMETERS and a change of smoothing cannot move them. AUSPAC's joint equation stays reduced-form (dyn_ols above needs a form linear in
% its parameters; nine readers use au_taylor_pi_r/u_r), so the (1-rho) form lives HERE, where every calibration of the rule is made:
% phi_pi and phi_u are the rule's long-run responses, pi_r = (1-rho)*phi_pi and u_r = (1-rho)*phi_u are what the joint reads. R386:
% phi_u reproduces the live long-run slack response u_r/(1-0.92). R387: the pilot STOPS if the live phi_pi <= 1 (the Taylor principle;
% R376's 0.28 killed PF wall W3e, §1.-1083). The estimate's phi_pi is tested against 1 by the delta method on the conditional OLS.
phi_pi = port.au_taylor_pi_r/(1 - port.au_taylor_rho); phi_u = port.au_taylor_u_r/(1 - port.au_taylor_rho);
Vc = s2c*inv(Xc'*Xc); gphi = [bc(2)/(1 - bc(1))^2, 1/(1 - bc(1))]; phi_est = bc(2)/(1 - bc(1)); se_phi = sqrt(gphi*Vc*gphi');
t_phi_vs1 = (phi_est - 1)/se_phi;
fprintf('policy BC1.1: phi_pi %.4f (estimate %.4f, s.e. %.4f, t vs 1 %+.2f), phi_u %.4f\\n', phi_pi, phi_est, se_phi, t_phi_vs1, phi_u);
"""
assert s.count(A) == 1; s = s.replace(A, B)
A = "stable_ok = abs(rho) < 1;\n"
B = A + "taylor_ok = pi_r/(1 - rho) > 1;   % ⭐ R387 (BC1.1): the Taylor principle on the LIVE values -- the pilot stops below (error) if it fails\n"
assert s.count(A) == 1; s = s.replace(A, B)
A = "fprintf(fid, '  STABILITY: |rho| < 1 : %s\\n', string(stable_ok));\n"
B = A + ("fprintf(fid, '  TAYLOR PRINCIPLE (R387, BC1.1): the long-run inflation response pi_r/(1-rho) %.4f > 1 : %s\\n', pi_r/(1 - rho), string(taylor_ok));\n")
assert s.count(A) == 1; s = s.replace(A, B)
A = "fprintf(fid, 'production''s own three, READ (printed without \"=\" — they are not auspac\\n');\n"
B = ("fprintf(fid, 'THE RULE IN PRIMA''s (1-rho) FORM (BC1.1, R386/R387; printed without \"=\" -- long-run responses, not parameters):\\n');\n"
     "fprintf(fid, '  i_gap = rho*i_gap(-1) + (1-rho)*(phi_pi*pi_gap(-1) + phi_u*u_gap(-1)):  phi_pi %+.6f, phi_u %+.6f\\n', phi_pi, phi_u);\n"
     "fprintf(fid, '  the estimate''s phi_pi %+.6f (s.e. %.6f, delta method on the conditional OLS), t against 1: %+.2f\\n', phi_est, se_phi, t_phi_vs1);\n") + A
assert s.count(A) == 1; s = s.replace(A, B)
A = "if slack_ok && stable_ok && port_ok\n"
B = "if slack_ok && stable_ok && port_ok && taylor_ok\n"
assert s.count(A) == 1; s = s.replace(A, B)
A = "cherrypick('policy', fullfile('..', 'simulation', 'estimation', 'policy'), ...\n"
B = ("if ~taylor_ok   % ⭐ R387 (BC1.1): a rule below the Taylor principle stops the pilot -- a wall, not a comparator\n"
     "    error('policy R387: the long-run inflation response pi_r/(1-rho) = %.4f is not above 1 (the Taylor principle; register §1.-1087)', pi_r/(1 - rho));\n"
     "end\n") + A
assert s.count(A) == 1; s = s.replace(A, B)
open(p, 'w', encoding='utf-8').write(s); print('apply_BC11: policy.m edited under', root)

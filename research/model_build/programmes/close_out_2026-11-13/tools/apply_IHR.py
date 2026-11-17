#!/usr/bin/env python3
"""apply_IHR.py --root <tree> -- row IHR (programme CO, batch OI, 2026-11-16 night; the principal: "re-open the dwellings investment volume
equation reponse").

ROW IHR. The dwelling-investment target is a trend plus a cyclical companion state (AU_IH_HAT), and the only place the interest rate enters it is
the companion's real-rate pair, PORTED from the frozen reference's satellite (a_ih_i -0.004966, a_ih_pi +0.003132 per %/q; a long-run effect of
-0.41 % per sustained +1 pp). FR-BDF, ECB-BASE and ECB-MC all carry a real lending-rate user cost in the target (ECB-BASE -0.16 on its log;
FR-BDF 2019 -0.071 on its log, 2026 -11.6 on its level). On Australian data in ECB-BASE's form (tools/ih_target_t0.m, evidence/ih/ih_target_t0.txt)
the user cost enters at -1.2968 on its level (fraction p.a.; NW t -1.37; the log form -0.13 against ECB-BASE's -0.16), right-signed, of the
references' size and not identified at 5 %. Under the coefficient policy (impose the theory target, calibrate where unidentified, disclose) and
R440 (targets follow the reference models), the companion's pair is re-calibrated so that its long run carries that value on the real cash-rate
gap: a_i = (4/100) x (-1.2968) x (1 - rho), a_pi = -a_i (a real rate, symmetric). The block re-mints the expectation's h vector with it, so the
host's expectation and its target stay one object (the structure of row SP.L2). AUSPAC_IHHAT=ported restores the ported pair. NOT changed: the
error-correction speed (0.05, estimated), the house-price growth term (0.5481), the house-price law. A house-price LEVEL leg was tested and not
built (it lowers the fit in the model's own frame). Every anchor is asserted. Refuses without --root; refuses if applied."""
import os, sys
a = sys.argv[1:]
if len(a) < 2 or a[0] != '--root' or not os.path.isdir(a[1]): sys.exit('usage: apply_IHR.py --root <tree>  (REFUSED: no --root)')
root = a[1]
f1 = os.path.join(root, 'auspac', 'blocks', 'dwelling.m'); t1 = open(f1, encoding='utf-8').read()
if 'ROW IHR' in t1: sys.exit('REFUSED: row IHR is already applied')

def sub(t, old, new, what):
    assert t.count(old) == 1, 'apply_IHR %s: anchor occurs %d times: %s' % (what, t.count(old), old[:80])
    return t.replace(old, new)

old = """assert(abs(pval('au_ih_hat_rho') + pval('au_ih_hat_y') - 1) < 1e-12, ...
    'var_ih: rho_ih_aux + a_ih_y must be exactly 1 (unit long-run weight) — production changed shape');
"""
new = old + """% ⭐ ROW IHR (register 1.-1182; the principal, 2026-11-16: "re-open the dwellings investment volume equation reponse"). The pair above is the PORTED
% one and both asserts hold on it. It is the only place the interest rate enters the dwelling target, at a long-run -0.41 % per sustained +1 pp.
% FR-BDF, ECB-BASE and ECB-MC carry a real lending-rate user cost in the target; on Australian data in ECB-BASE's form the user cost enters at
% -1.2968 on its level, fraction p.a. (NW t -1.37; ECB-BASE's -0.16 on the log is -1.41 at the launch user cost): right-signed, the references'
% size, not identified at 5 %. CALIBRATED at that value (the theory target imposed, R440): the companion's long run carries it on the real
% cash-rate gap, a_i = (4/100) x b_uc x (1 - rho), the 4/100 bridging %/q to a fraction p.a.; a_pi = -a_i. AUSPAC_IHHAT=ported restores the port.
ihr_buc = -1.2968;
if ~strcmp(getenv('AUSPAC_IHHAT'), 'ported')
    ihr_ai = (4/100)*ihr_buc*(1 - pval('au_ih_hat_rho'));
    set_param_value('au_ih_hat_i', ihr_ai); set_param_value('au_ih_hat_pi', -ihr_ai);
    assert(abs(pval('au_ih_hat_i') - ihr_ai) < 1e-15 && abs(pval('au_ih_hat_i') + pval('au_ih_hat_pi')) < 1e-15, 'dwelling ROW IHR: the re-calibrated pair did not land');
    fprintf('dwelling ROW IHR: companion real-rate pair a_i %+.6f, a_pi %+.6f (ported -0.004966, +0.003132); long run %+.3f %% per sustained +1 pp real cash rate\\n', ihr_ai, -ihr_ai, ihr_buc);
end
"""
t1 = sub(t1, old, new, 'the override')
old = "fprintf(fid, '  %-24s = %+.10f   <- a_ih_i  READ FROM THE SATELLITE aux_housing_inv.mod:110 via psat(), NOT pprod()\\n', 'au_ih_hat_i', pval('au_ih_hat_i'));"
new = "fprintf(fid, '  %-24s = %+.10f   <- CALIBRATED (ROW IHR, register 1.-1182): (4/100) x b_uc x (1 - rho), b_uc -1.2968 the AU user-cost coefficient in ECB-BASE''s form (NW t -1.37); the ported satellite value was -0.004966 (AUSPAC_IHHAT=ported)\\n', 'au_ih_hat_i', pval('au_ih_hat_i'));"
t1 = sub(t1, old, new, 'report line i')
old = "fprintf(fid, '  %-24s = %+.10f   <- a_ih_pi READ FROM THE SATELLITE (the signed pair). ⛔ pprod() returns 0 for both --\\n', 'au_ih_hat_pi', pval('au_ih_hat_pi'));"
new = "fprintf(fid, '  %-24s = %+.10f   <- CALIBRATED (ROW IHR): minus the rate loading, so the pair is a real rate; the ported satellite value was +0.003132. pprod() returns 0 for both --\\n', 'au_ih_hat_pi', pval('au_ih_hat_pi'));"
t1 = sub(t1, old, new, 'report line pi')
open(f1, 'w', encoding='utf-8').write(t1)
print('apply_IHR: row IHR in %s' % f1)

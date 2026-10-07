#!/usr/bin/env python3
"""apply_10_1.py -- ROW 10.1: permanent income FORWARD in the 'mce' generator mode (production REGIME=1, PVMODE_yh = 1).
    AU_PV_YH = (1-beta_c)*AU_YH_RATIO + beta_c*AU_PV_YH(+1)        (au_pac.mod:2755; WP2965 Eq 16's EY = (1-b)Y + b*EY(+1))
AU_YH_RATIO is the auspac's yh_ratio_hat (FRACTION, same class as production's), AU_PV_YH has ONE reader (AU_HH_TARGET), so the
replacement is in place. beta_c READ from model_object.json. 'hybrid' mode and R0 untouched (PVMODE_yh = 0 there in production).
Terminal: production's form has no anchor (yh_ratio_hat is stationary, AR(1)); beta_c^200 ~ 3.5e-5.
Usage: python3 apply_10_1.py [--apply]"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
P = os.path.join(REPO, 'auspac', 'model', 'build_joint_mce.m')
A = """% ---- 3. declare the new endogenous and append the equations ---------------------
"""
B = """% ---- ROW 10.1 (2026-09-14): PERMANENT INCOME FORWARD in 'mce' mode -- production REGIME=1's pv_yh branch (au_pac.mod:2755),
% WP2965 Eq 16. One reader (AU_HH_TARGET), replaced in place. beta_c READ, never typed.
if pac_on
    beta_c = PJ.param(find(strcmp({PJ.param.name}, 'beta_c'), 1)).value;
    assert(isscalar(beta_c) && beta_c > 0 && beta_c < 1, 'build_joint_mce ROW 10.1: beta_c not read');
    hyh = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_PV_YH\\s*=.*;\\s*$', 'once')));
    assert(numel(hyh) == 1, 'build_joint_mce ROW 10.1: expected exactly one AU_PV_YH equation, found %d', numel(hyh));
    lines{hyh} = sprintf('\\tAU_PV_YH =  (1-%.16g)*AU_YH_RATIO+%.16g*AU_PV_YH(+1);', beta_c, beta_c);
end

% ---- 3. declare the new endogenous and append the equations ---------------------
"""
s = open(P, encoding='utf-8').read()
if s.count(B) == 1: print('NOOP'); sys.exit(0)
assert s.count(A) == 1, 'anchor count %d' % s.count(A)
s = s.replace(A, B)
if '--apply' in sys.argv: open(P, 'w', encoding='utf-8').write(s); print('APPLIED 1')
else: print('DRY RUN 1 OK')

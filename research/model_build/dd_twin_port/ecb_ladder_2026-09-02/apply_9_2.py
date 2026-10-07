#!/usr/bin/env python3
"""apply_9_2.py -- ROW 9.2 (driver §4 Phase 9): the forward UIP present value under the FIN-ON builds (HY; MCE when row 10.4 turns FIN on).

WHAT. In every FIN-ON build `build_joint_mce.m` replaces the belief-state VAR literal for AU_PV_I_UIP with PRODUCTION's OWN forward
branch (au_pac.mod:2866-2868, `@#if PVMODE_iuip != 0`, i.e. production's REGIME=2 -- the auspac's HY analogue):
    AU_PV_I_UIP      = (1-beta_uip)*((AU_I_GAP - (AU_I_US-AU_IBAR_US)) - AU_PV_ANCHOR_UIP) + beta_uip*AU_PV_I_UIP(+1)
    AU_PV_ANCHOR_UIP = rho_pv_anchor*AU_PV_ANCHOR_UIP(-1) + (1-rho_pv_anchor)*(AU_I_GAP - (AU_I_US-AU_IBAR_US))
This IS the driver's "one-period UIP jumper" (WP2965 Eq 10) solved forward: a discounted sum of expected policy differentials,
premium VAR/exogenous (AU_S_GAP keeps res_AU_S_GAP), foreign block exogenous (AU_I_US, AU_IBAR_US unchanged) -- bounding device (C).
Units: AU_PV_I_UIP is production's pv_i_uip unit (percent, the auspac's own literal already is), AU_S_GAP reads it through the existing
visible `au_s_uip*100*` bridge, unchanged. Terminal: cycle-anchored fixed point 0 (production's comment); beta_uip^200 ~ 6e-8.
R0 is untouched (consumption_joint.mod keeps 8.4's belief-state literal). Values READ: beta_uip from dynare/aux/model_object.json,
rho_pv_anchor from its single assignment in dynare/au_pac.mod (it is compiled only under the forward macro branch, so it is absent
from the object) -- both inlined with %.16g, the generator's own beta_pac idiom. Never typed.
Usage: python3 apply_9_2.py [--apply]     (dry run without --apply; every anchor asserted exactly once; applied => NOOP)
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
P = os.path.join(REPO, 'auspac', 'model', 'build_joint_mce.m')

A1 = """PJ    = jsondecode(fileread(fullfile(root, '..', 'dynare', 'aux', 'model_object.json')));
beta  = PJ.param(find(strcmp({PJ.param.name}, 'beta_pac'), 1)).value;
"""
B1 = """PJ    = jsondecode(fileread(fullfile(root, '..', 'dynare', 'aux', 'model_object.json')));
beta  = PJ.param(find(strcmp({PJ.param.name}, 'beta_pac'), 1)).value;
% ROW 9.2: production's forward-UIP constants, READ. beta_uip is compiled; rho_pv_anchor is assigned only under production's
% forward macro branch and so is absent from the object -- read from its single assignment in au_pac.mod, asserted once.
beta_uip = PJ.param(find(strcmp({PJ.param.name}, 'beta_uip'), 1)).value;
assert(isscalar(beta_uip) && beta_uip > 0 && beta_uip < 1, 'build_joint_mce ROW 9.2: beta_uip not read from model_object.json');
auptxt = fileread(fullfile(root, '..', 'dynare', 'au_pac.mod'));
tkr = regexp(auptxt, '(?m)^rho_pv_anchor\\s*=\\s*([0-9.eE+-]+)\\s*;', 'tokens');
assert(numel(tkr) == 1, 'build_joint_mce ROW 9.2: expected ONE rho_pv_anchor assignment in au_pac.mod, found %d', numel(tkr));
rho_pv_anchor = str2double(tkr{1}{1});
"""

A2 = """    lines{hit} = fin.eq;
    fin.line = hit;
    assert(~contains(fin.eq, 'au_i10y_'), 'build_joint_mce: the perceived EH weights survived the rewrite');
end
"""
B2 = """    lines{hit} = fin.eq;
    fin.line = hit;
    assert(~contains(fin.eq, 'au_i10y_'), 'build_joint_mce: the perceived EH weights survived the rewrite');
    % ⭐⭐ ROW 9.2 (2026-09-14, register §1.-425): THE FORWARD UIP PV in every FIN-ON build -- production's own REGIME=2 branch
    % (au_pac.mod:2866-2868), which is WP2965 Eq 10's one-period UIP jumper solved forward. The belief-state literal (row 8.4) stays
    % the R0 law; here it is REPLACED, never summed with. Premium stays res_AU_S_GAP, foreign block exogenous (device C).
    patu = '^\\s*AU_PV_I_UIP\\s*=.*;\\s*$';
    hitu = find(~cellfun(@isempty, regexp(lines, patu, 'once')));
    assert(numel(hitu) == 1, 'build_joint_mce ROW 9.2: expected exactly one AU_PV_I_UIP equation, found %d', numel(hitu));
    diffu = '(AU_I_GAP-(AU_I_US-AU_IBAR_US))';
    lines{hitu} = sprintf('\\tAU_PV_I_UIP =  (1-%.16g)*(%s-AU_PV_ANCHOR_UIP)+%.16g*AU_PV_I_UIP(+1);', beta_uip, diffu, beta_uip);
    fin.uipvars = {'AU_PV_ANCHOR_UIP'};
    fin.uipeqs  = {sprintf(['\\t[blockname='''',name=''AU_PV_ANCHOR_UIP'']\\n\\tAU_PV_ANCHOR_UIP =  %.16g*AU_PV_ANCHOR_UIP(-1)' ...
                            '+(1-%.16g)*%s;\\n'], rho_pv_anchor, rho_pv_anchor, diffu)};
    fin.uipline = hitu;
end
"""

A3 = """% ---- 3. declare the new endogenous and append the equations ---------------------
txt2 = strjoin(lines, newline);
"""
B3 = """% ---- 3. declare the new endogenous and append the equations ---------------------
% ROW 9.2: the forward-UIP anchor state joins the PAC newvars (it exists in EVERY FIN-ON build, including 'hybrid' where nrw = 0).
if fin.on && isfield(fin, 'uipvars')
    newvars = [newvars(:); fin.uipvars(:)];
    neweqs  = [neweqs(:);  fin.uipeqs(:)];
    nrw     = numel(newvars);
end
txt2 = strjoin(lines, newline);
"""

s = open(P, encoding='utf-8').read()
n = 0
for a, b in [(A1, B1), (A2, B2), (A3, B3)]:
    if s.count(b) == 1:
        print('NOOP'); continue
    assert s.count(a) == 1, 'anchor count %d: %s' % (s.count(a), a[:60])
    s = s.replace(a, b); n += 1; print('OK')
if '--apply' in sys.argv:
    open(P, 'w', encoding='utf-8').write(s); print('APPLIED %d' % n)
else:
    print('DRY RUN %d' % n)

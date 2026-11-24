#!/usr/bin/env python3
"""rv_abs_patch.py <workspace joint.mod> -- ROW AB, a CANDIDATE (2026-11-23; the principal's "yes" to "build and test it" after the R468 investigation):
the equilibrium real exchange rate follows PRIVATE absorption as it builds, the way row GA made it follow public absorption. A TEST PATCH FOR THE DEV
WORKSPACE ONLY (asserted); it edits the workspace joint AND the workspace copy of parity/auspac_baseline.m.
  joint     AU_ABS_L, the smoothed absorption gap AU_S_BAR reads at au_ga_theta, gains  au_pa_w * (household consumption + business, farm and dwelling
            investment, lagged one quarter) / potential output, against the same reference X_AU_GAREF (scaled by au_ga_sh as before). au_pa_w is a NEW
            parameter, 1 here: one per cent of GDP of private absorption moves the equilibrium rate as one per cent of GDP of public consumption does.
            The mining slot already nets au_ga_theta*AU_ABS_L(-1) (row GA), so it nets the private part too.
  baseline  X_AU_GAREF, filled from the terms-off no-shock path, carries the private part as well, so AU_ABS_L stays zero on the no-shock path.
au_pa_w = 0 reproduces the live model exactly (the patch's own null control)."""
import os, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
PA = '(AU_HH_COR(-1)+AU_IB_M(-1)+AU_IB_NM(-1)+AU_IB_AG(-1)+AU_IH(-1))/exp(AU_YSTAR_L(-1))'
for f in ('consumption_joint.mod',):
    t = sub(t, 'AU_ABS_L =  au_ga_rho*AU_ABS_L(-1)+(1-au_ga_rho)*au_ga_sh*(log(AU_G)-AU_G_O-X_AU_GAREF);',
            'AU_ABS_L =  au_ga_rho*AU_ABS_L(-1)+(1-au_ga_rho)*(au_ga_sh*(log(AU_G)-AU_G_O-X_AU_GAREF)+au_pa_w*' + PA + ');', 'the absorption law')
    t = sub(t, '\n\tau_ga_sh\n', '\n\tau_ga_sh\n\tau_pa_w\n', 'the parameter declaration')
    t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_pa_w = 1;\nau_ga_sh = 0.2233;', 'the parameter value')
open(p, 'w', encoding='utf-8').write(t)
b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
old = "gg = log(sref.AU_G.data) - sref.AU_G_O.data; X0(:, jga) = gg(ilast + (1:T));"
new = ("gg = log(sref.AU_G.data) - sref.AU_G_O.data; jpw_ = find(strcmp(M_.param_names, 'au_pa_w'), 1);   % ROW AB (candidate): the reference carries the private part\n"
       "            if ~isempty(jpw_), pa_ = (sref.AU_HH_COR.data + sref.AU_IB_M.data + sref.AU_IB_NM.data + sref.AU_IB_AG.data + sref.AU_IH.data)./exp(sref.AU_YSTAR_L.data); "
       "gg = gg + M_.params(jpw_)/M_.params(strcmp(M_.param_names, 'au_ga_sh'))*[NaN; pa_(1:end-1)]; end\n"
       "            X0(:, jga) = gg(ilast + (1:T));")
if new not in s: s = sub(s, old, new, 'the baseline reference'); open(b, 'w', encoding='utf-8').write(s)
print('row AB candidate: joint and workspace baseline patched')

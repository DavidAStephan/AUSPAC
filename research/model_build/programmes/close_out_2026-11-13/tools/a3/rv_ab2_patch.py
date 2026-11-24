#!/usr/bin/env python3
"""rv_ab2_patch.py <workspace joint.mod> -- ROW AB, a CANDIDATE, SECOND FORM (2026-11-23; the principal's "yes" to "build and test it"). A TEST PATCH FOR
THE DEV WORKSPACE ONLY (asserted); it edits the workspace joint AND the workspace copy of parity/auspac_baseline.m.
The first form (rv_abs_patch.py: the equilibrium real exchange rate follows PRIVATE absorption) needed a weight near 2.8 to close the standing gap after
a commodity rise and, at weight 2, moved the equilibrium rate +0.67 % after a +100 bp shock (R0 GDP at Q20 -0.11 against -0.20): it fails the bar set
before the run. This form keeps that term (au_pa_w, 0 by default) and adds a second one to the same smoothed state AU_ABS_L:
    au_pc_w x (AU_PCOM_BAR(-1) - au_pcom_norm),  the lagged commodity TREND, a random walk that no other shock moves.
AU_S_BAR reads the state at au_ga_theta, so the equilibrium rate's commodity response has a DIRECT part (au_theta_rer_com, on impact, as ported) and a
SLOWER part worth au_ga_theta x au_pc_w that arrives at the state's speed au_ga_rho. The reference X_AU_GAREF (the terms-off no-shock path, scaled by
au_ga_sh as before) carries both new parts, so the state stays zero on the no-shock path. Both weights 0 reproduce the live model (the null control).
⚠ In this test form the speed is shared with row GA's public-absorption term, and the mining slot nets the new part as it nets row GA's
(au_ga_theta*AU_ABS_L(-1)): a build would give the commodity part its own state and decide whether mining reads it."""
import os, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
PA = '(AU_HH_COR(-1)+AU_IB_M(-1)+AU_IB_NM(-1)+AU_IB_AG(-1)+AU_IH(-1))/exp(AU_YSTAR_L(-1))'
t = sub(t, 'AU_ABS_L =  au_ga_rho*AU_ABS_L(-1)+(1-au_ga_rho)*au_ga_sh*(log(AU_G)-AU_G_O-X_AU_GAREF);',
        'AU_ABS_L =  au_ga_rho*AU_ABS_L(-1)+(1-au_ga_rho)*(au_ga_sh*(log(AU_G)-AU_G_O-X_AU_GAREF)+au_pa_w*' + PA + '+au_pc_w*(AU_PCOM_BAR(-1)-au_pcom_norm));', 'the absorption law')
t = sub(t, '\n\tau_ga_sh\n', '\n\tau_ga_sh\n\tau_pa_w\n\tau_pc_w\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_pa_w = 0;\nau_pc_w = 0;\nau_ga_sh = 0.2233;', 'the parameter values')
open(p, 'w', encoding='utf-8').write(t)
b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
old = "gg = log(sref.AU_G.data) - sref.AU_G_O.data; X0(:, jga) = gg(ilast + (1:T));"
new = ("gg = log(sref.AU_G.data) - sref.AU_G_O.data; pv_ = @(n) M_.params(strcmp(M_.param_names, n));   % ROW AB (candidate, second form): the reference carries the two new parts\n"
       "            if any(strcmp(M_.param_names, 'au_pc_w'))\n"
       "                pa_ = (sref.AU_HH_COR.data + sref.AU_IB_M.data + sref.AU_IB_NM.data + sref.AU_IB_AG.data + sref.AU_IH.data)./exp(sref.AU_YSTAR_L.data); pc_ = sref.AU_PCOM_BAR.data - pv_('au_pcom_norm');\n"
       "                gg = gg + (pv_('au_pa_w')*[NaN; pa_(1:end-1)] + pv_('au_pc_w')*[NaN; pc_(1:end-1)])/pv_('au_ga_sh');\n"
       "            end\n"
       "            X0(:, jga) = gg(ilast + (1:T));")
if "ROW AB (candidate, second form)" not in s: s = sub(s, old, new, 'the baseline reference'); open(b, 'w', encoding='utf-8').write(s)
print('row AB candidate, second form: joint and workspace baseline patched')

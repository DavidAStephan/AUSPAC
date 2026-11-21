#!/usr/bin/env python3
"""hh_dev_patch_np.py <workspace joint> -- a DEV-TIER patch (run_dev.sh DEV_PATCH; never applied to the live tree) for the household framework
review's options sweep (the principal, 2026-11-19: "why dont you test a bunch of different consumption options?").

It gives the consumption target's INCOME measure two switches, both set from the environment variable HH_NP (default 1: the model as it is, so the
patch alone is a null control; 0: non-property income):
  au_np_p   the weight of property income in AU_YH_INC_AGG / AU_YH_DIS_REP is au_np_p x au_w_sav_p      (0: property income out of the target's income)
  au_np_d   the dwelling-surplus leg of AU_YH_DIS_REP is multiplied by au_np_d                          (0: the dwelling surplus out of the target's income)
With both at 0 the target reads NON-PROPERTY income (after-tax labour income and transfers). The saving gap AU_S_H_GAP is NOT touched: property
income and the dwelling surplus still reach the wealth stock through saving, the direction of the proposed design. An approximation of that design on
the present structure, for a read of sizes; the R0 expectation vectors are the record's (minted for the present income measure)."""
import sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
assert 'au_np_p' not in t, 'hh_dev_patch_np: already applied'


def rep(t, a, b, n=1):
    assert t.count(a) == n, 'hh_dev_patch_np: anchor occurs %d times (want %d): %s' % (t.count(a), n, a[:70]); return t.replace(a, b)


D0 = '(au_w_sav_p+au_w_sav_l+au_w_sav_t)'; D1 = '(au_np_p*au_w_sav_p+au_w_sav_l+au_w_sav_t)'
inc0 = "\tAU_YH_INC_AGG =  log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC)+au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/" + D0 + ");\n"
inc1 = "\tAU_YH_INC_AGG =  log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC)+au_np_p*au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/" + D1 + ");\n"
t = rep(t, inc0, inc1)
i = t.index('\tAU_YH_DIS_REP =  '); j = t.index('\n', i); line = t[i:j]
assert line.count(D0) == 2 and line.count(' + au_dwi_on*au_w_sav_d/') == 1, 'hh_dev_patch_np: the AU_YH_DIS_REP line is not the form the patch was written for'
line = line.replace(D0, D1).replace(' + au_dwi_on*au_w_sav_d/', ' + au_np_d*au_dwi_on*au_w_sav_d/')
t = t[:i] + line + t[j:]
t = rep(t, '\nparameters\n', '\nparameters\n\tau_np_p\n\tau_np_d\n')
import os
v = os.environ.get('HH_NP', '1'); assert v in ('0', '1'), 'hh_dev_patch_np: HH_NP must be 0 or 1'   # run_dev applies DEV_SET BEFORE the patch, so the patch's own parameters are set here
t = rep(t, '\nmodel;\n', '\nau_np_p = %s;\nau_np_d = %s;\nmodel;\n' % (v, v))
open(p, 'w', encoding='utf-8').write(t)
print('hh_dev_patch_np: applied to', p)

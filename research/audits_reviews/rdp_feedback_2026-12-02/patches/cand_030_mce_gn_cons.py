#!/usr/bin/env python3
"""cand_030_mce_gn_cons.py <workspace joint> -- TIER D patch (a READ, never a landing). Review comment 30.

The R0 joint is NOT edited. The patch edits the Tier D WORKSPACE copy of the MCE generator, auspac/model/build_joint_mce.m (next to the
workspace joint), which pf_exhibit_setup runs to regenerate consumption_joint_mce.mod in the variant panel. It drops row MC7's extra
subtraction of alpha_c_wb*au_cwg_on from the consumption host's MCE growth-neutrality coefficient:
  au_gn_mce_hh_cor = 1 - au_hh_cor_pac_L1 - b0/(1-0.98*(1-b0)) - alpha_c_wb*au_cwg_on   (-0.0621)
  ->                 1 - au_hh_cor_pac_L1 - b0/(1-0.98*(1-b0))                          (+0.1179)
The live tree is never touched; run_dev.sh's next rsync restores the workspace generator from the live one.
"""
import os, sys
p = sys.argv[1]
assert '/AUSPAC_devws/' in p, 'this patch is for the Tier D workspace only'
g = os.path.join(os.path.dirname(p), 'build_joint_mce.m')
assert '/AUSPAC_devws/' in os.path.realpath(g), 'the generator path resolves outside the workspace'
t = open(g).read()
a = "if strcmp(h.name, 'AU_HH_COR'), ex = ' - alpha_c_wb*au_cwg_on'; end"
b = "% CAND30 (Tier D read): the consumption host's extra '- alpha_c_wb*au_cwg_on' dropped"
assert t.count(a) == 1, 'anchor occurs %d times (expected 1)' % t.count(a)
open(g, 'w').write(t.replace(a, b))
print('PATCH cand_030_mce_gn_cons: workspace build_joint_mce.m edited (1 anchor); the R0 joint is unchanged')

#!/usr/bin/env python3
"""apply_DB2_4_hook.py -- ROW DB2.4 (diagnosis; CLONE-ONLY): a hook right after the native NLS of the employment, dwelling and business-investment
blocks that, when AUSPAC_EC_PROFILE is set, profiles the NLS objective over the EC speed (tools/db2_ec_profile.m, copied into the clone's
auspac/) and writes blocks/<block>_ec_profile.txt; the block then continues on its native fit exactly (state restored). Never applied to the
live tree. Usage: apply_DB2_4_hook.py --root <clone auspac dir>"""
import sys, os, shutil
assert '--root' in sys.argv, 'clone-only: pass --root <clone auspac dir>'
root = sys.argv[sys.argv.index('--root') + 1]; here = os.path.dirname(os.path.abspath(__file__))
shutil.copy(os.path.join(here, 'tools', 'db2_ec_profile.m'), os.path.join(root, 'db2_ec_profile.m'))
H = {'employment':   ("pac.estimate.nls('AU_EMP_PAC', eparams_n, dbase, rangePAC, 'annealing');\n", "pac_n", "AU_EMP_PAC", "eparams_n", "au_ecm_pac_n", "b0_n", "employment"),
     'dwelling':     ("pac.estimate.nls('AU_DWL_PAC', eparams_h, dbase, rangePAC, 'annealing');\n", "pac_ih", "AU_DWL_PAC", "eparams_h", "au_ecm_pac_ih", "b0_ih", "dwelling"),
     'business_inv': ("pac.estimate.nls('AU_BINV_PAC', eparams_b, dbase, rangePAC, 'annealing');\n", "pac_binv", "AU_BINV_PAC", "eparams_b", "au_ecm_pac_binv", "b0_ib", "business_inv")}
for blk, (anchor, model, eq, ep, ec, prod, nm) in H.items():
    p = os.path.join(root, 'blocks', blk + '.m'); s = open(p).read(); assert 'ROW DB2.4' not in s
    assert s.count(anchor) == 1, f'{blk}: NLS anchor x{s.count(anchor)}'
    hook = (f"if ~isempty(getenv('AUSPAC_EC_PROFILE'))   % ROW DB2.4 (clone-only hook): the NLS objective profiled over the EC speed, state restored after\n"
            f"    db2_ec_profile('{model}', '{eq}', {ep}, '{ec}', pval('{ec}'), pprod('{prod}'), dbase, rangePAC, fullfile(pwd, '{nm}_ec_profile.txt'));\n"
            f"end\n")
    open(p, 'w').write(s.replace(anchor, anchor + hook)); print('hooked', blk)

#!/usr/bin/env python3
"""apply_IR8_2.py -- R185 (register §1.-728): installs dd_twin/model/apply_real_income_core.m (staged/apply_real_income_core.m, copied
verbatim) and calls it in build_joint.m and build_joint_pf.m right after apply_tg_income. Two anchors (one per builder), each asserted exactly
once; a sentinel refuses a second run. Usage: apply_IR8_2.py [--root <dd_twin dir>] [--dry]"""
import sys, os, shutil
here = os.path.dirname(os.path.abspath(__file__))
root = os.path.join(here, '..', '..', '..', '..', 'dd_twin')
if '--root' in sys.argv: root = sys.argv[sys.argv.index('--root') + 1]
dry = '--dry' in sys.argv
src = os.path.join(here, 'staged', 'apply_real_income_core.m'); dst = os.path.join(root, 'model', 'apply_real_income_core.m')
assert os.path.isfile(src), 'apply_IR8_2: staged file missing'
assert not os.path.exists(dst), 'apply_IR8_2: %s exists -- refusing a second run' % dst
edits = []
for f, a in (('build_joint.m', "apply_tg_income(fullfile(root, 'model', 'consumption_joint.mod'), root);"),
             ('build_joint_pf.m', "apply_tg_income(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);")):
    p = os.path.join(root, 'model', f); s = open(p).read()
    assert 'apply_real_income_core' not in s, 'apply_IR8_2: sentinel present in %s' % f
    i = s.find(a); assert i >= 0 and s.count(a) == 1, 'apply_IR8_2: anchor found %d times in %s' % (s.count(a), f)
    eol = s.find('\n', i)
    mod = 'consumption_joint.mod' if f == 'build_joint.m' else 'consumption_joint_pf.mod'
    line = "\napply_real_income_core(fullfile(root, 'model', '%s'), root);   %% ROW IR8.2 (R185, register §1.-728): core-inflation real rates + the import income term" % mod
    edits.append((p, s[:eol] + line + s[eol:]))
if dry: print('apply_IR8_2: DRY RUN -- 2 anchors found exactly once; the staged file present; nothing written'); sys.exit(0)
shutil.copyfile(src, dst)
for p, s in edits: open(p, 'w').write(s)
print('apply_IR8_2: wrote %s and 2 builder call sites' % dst)

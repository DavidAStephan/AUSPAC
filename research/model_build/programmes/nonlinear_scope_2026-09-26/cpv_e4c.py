#!/usr/bin/env python3
"""cpv_e4c.py -- C-PV for row NL4-E4c (SPEC_NL4-E4c_AMENDMENT.md finding 1 / §3 item 7: "C-PV is
STRICT: no widening, and any parameter move is a STOP"). AU_IV_L is a residual-free identity with
no own parameter, no new variable and no new equation this row -- unlike E3r (R118) or E4a
(R126(b)), NOTHING here re-estimates on a moved history: no block's ESTIMATOR reads AU_IV_L,
AU_REST_DEM, AU_XR_TLS, AU_TLS, AU_TLS_N, AU_SD, AU_SD_N or AU_GDPI_N (the amendment's own grep,
finding 1). So the allow-list this row's C-PV carries is EMPTY -- every parameter-values.inc,
INCLUDING simulation/identities/parameter-values.inc, must be byte-identical, and every
h_pac_*/pac_* GROWTH-NEUTRALITY LITERAL compiled into the joint .mod must be value-identical too
(these live in model/consumption_joint*.mod, not under simulation/estimation/, so cpv_e3r.py's/
cpv_e4a.py's per-block .inc sweep does not see them -- this row is the first for which that gap
matters, since a residual-free identity's history moving COULD in principle perturb a growth-
neutrality re-mint if anything downstream depended on it, and nothing should).

THE RULE, stated BEFORE the build:
  every block's simulation/estimation/<block>/parameter-values.inc : byte-identical.
  simulation/identities/parameter-values.inc                       : byte-identical.
  every h_pac_*/pac_* literal line in model/consumption_joint.mod (and _hyb/_mce/_pf, wherever
    present in both the tree and the pre snapshot) : VALUE-identical (parsed as floats, so a
    re-serialisation that only reformats digits does not falsely fire -- disclosed, not hidden:
    P3 says "mint files differ in stamps only", so an exact string byte-diff would be the wrong
    instrument here).
There is no allowed set (finding 1: "any parameter move is a STOP").

NEGATIVE CONTROLS (--selftest), each must STOP: a perturbed value inside an existing inc (any
block); an extra parameter appended to an inc; a block's inc directory deleted from the tree.

Exit 0 = PASS, 1 = STOP.
Usage: python3 cpv_e4c.py <dd_twin dir> <pre dir> | --selftest <dd_twin dir> <pre dir>

<pre dir> layout (the hand-act snapshot, spec §1 "Hand acts before apply"):
  <block>.inc          one per simulation/estimation/<block>/parameter-values.inc
  identities.inc        simulation/identities/parameter-values.inc
  <basename>.mod        one per model/consumption_joint*.mod present at snapshot time
"""
import os
import re
import shutil
import sys
import tempfile

JOINT_BASENAMES = ('consumption_joint.mod', 'consumption_joint_hyb.mod',
                    'consumption_joint_mce.mod', 'consumption_joint_pf.mod')
LITERAL_RE = re.compile(r'^\s*((?:h_pac_|pac_)\w+)\s*=\s*([-+0-9.eE]+)\s*;\s*$')


def params(path):
    d = {}
    for ln in open(path, encoding='utf-8', errors='replace'):
        m = re.match(r'^\s*([A-Za-z_]\w*)\s*=\s*([^;]+);', ln)
        if m:
            d[m.group(1)] = m.group(2).strip()
    return d


def joint_literals(path):
    d = {}
    for ln in open(path, encoding='utf-8', errors='replace'):
        m = LITERAL_RE.match(ln)
        if m:
            d[m.group(1)] = float(m.group(2))
    return d


def check_incs(dd, pre, out):
    est = os.path.join(dd, 'simulation', 'estimation')
    blocks = sorted(b for b in os.listdir(est) if os.path.isfile(os.path.join(est, b, 'parameter-values.inc')))
    pre_blocks = sorted(f[:-4] for f in os.listdir(pre) if f.endswith('.inc') and f != 'identities.inc')
    stop = []
    for b in sorted(set(pre_blocks) - set(blocks)):
        stop.append('%s: present in the pre snapshot, MISSING from the tree' % b)
    for b in blocks:
        new_f = os.path.join(est, b, 'parameter-values.inc')
        old_f = os.path.join(pre, b + '.inc')
        if not os.path.isfile(old_f):
            stop.append('%s: no pre snapshot' % b)
            continue
        if open(new_f, 'rb').read() == open(old_f, 'rb').read():
            out('  %-14s byte-identical' % b)
            continue
        o, n = params(old_f), params(new_f)
        added, removed = sorted(set(n) - set(o)), sorted(set(o) - set(n))
        moved = sorted(k for k in set(o) & set(n) if o[k] != n[k])
        stop.append('%s: NOT byte-identical (added %s, removed %s, moved %s) -- STRICT: no allowed set' %
                     (b, added, removed, moved[:8]))
    ident_new = os.path.join(dd, 'simulation', 'identities', 'parameter-values.inc')
    ident_old = os.path.join(pre, 'identities.inc')
    if not os.path.isfile(ident_old):
        stop.append('identities: no pre snapshot')
    elif not os.path.isfile(ident_new):
        stop.append('identities: present in the pre snapshot, MISSING from the tree')
    elif open(ident_new, 'rb').read() == open(ident_old, 'rb').read():
        out('  %-14s byte-identical' % 'identities')
    else:
        o, n = params(ident_old), params(ident_new)
        added, removed = sorted(set(n) - set(o)), sorted(set(o) - set(n))
        moved = sorted(k for k in set(o) & set(n) if o[k] != n[k])
        stop.append('identities: NOT byte-identical (added %s, removed %s, moved %s)' % (added, removed, moved[:8]))
    return stop


def check_joint_literals(dd, pre, out):
    stop = []
    model_dir = os.path.join(dd, 'model')
    for base in JOINT_BASENAMES:
        new_f = os.path.join(model_dir, base)
        old_f = os.path.join(pre, base)
        if not os.path.isfile(old_f):
            out('  %-28s no pre snapshot (skipped -- not every joint variant is always present)' % base)
            continue
        if not os.path.isfile(new_f):
            stop.append('%s: present in the pre snapshot, MISSING from model/' % base)
            continue
        o, n = joint_literals(old_f), joint_literals(new_f)
        added, removed = sorted(set(n) - set(o)), sorted(set(o) - set(n))
        if added or removed:
            stop.append('%s: h_pac_*/pac_* literal set changed (added %s, removed %s)' % (base, added[:8], removed[:8]))
        moved = sorted(k for k in set(o) & set(n) if o[k] != n[k])
        if moved:
            stop.append('%s: h_pac_*/pac_* literal(s) moved (STRICT: no re-estimation is expected this row): %s' %
                        (base, moved[:8]))
        if not (added or removed or moved):
            out('  %-28s %d h_pac_*/pac_* literals, all value-identical' % (base, len(n)))
    return stop


def check(dd, pre, out=print):
    stop = []
    stop += check_incs(dd, pre, out)
    stop += check_joint_literals(dd, pre, out)
    for s in stop:
        out('  STOP ' + s)
    out('C-PV (E4c, strict): %s' % ('PASS' if not stop else 'STOP'))
    return not stop


def selftest(dd, pre):
    ok = True
    for case in ('perturbed_inc', 'extra_param', 'deleted_block'):
        tmp = tempfile.mkdtemp()
        try:
            shutil.copytree(os.path.join(dd, 'simulation'), os.path.join(tmp, 'simulation'))
            shutil.copytree(os.path.join(dd, 'model'), os.path.join(tmp, 'model'), symlinks=True,
                             ignore=shutil.ignore_patterns('+*'))
            est = os.path.join(tmp, 'simulation', 'estimation')
            if case == 'perturbed_inc':
                tgt = os.path.join(est, 'supply', 'parameter-values.inc')
                s = open(tgt).read()
                m = re.search(r'(?m)^(\w+)\s*=\s*([-+0-9.eE]+);', s)
                assert m, 'selftest: supply has no numeric parameter to perturb'
                s2 = s.replace(m.group(0), '%s = %s;' % (m.group(1), float(m.group(2)) + 0.001), 1)
                assert s2 != s
                open(tgt, 'w').write(s2)
            elif case == 'extra_param':
                tgt = os.path.join(est, 'supply', 'parameter-values.inc')
                with open(tgt, 'a') as f:
                    f.write('zz_selftest_param = 1;\n')
            else:   # deleted_block
                shutil.rmtree(os.path.join(est, 'imports'))
            fired = not check(tmp, pre, out=lambda *a: None)
            print('  NEGATIVE CONTROL %-16s -> STOP fires : %s' % (case, fired))
            ok &= fired
        finally:
            shutil.rmtree(tmp)
    return ok


if __name__ == '__main__':
    if '--selftest' in sys.argv:
        a = [x for x in sys.argv[1:] if x != '--selftest']
        sys.exit(0 if selftest(a[0], a[1]) else 1)
    sys.exit(0 if check(sys.argv[1], sys.argv[2]) else 1)

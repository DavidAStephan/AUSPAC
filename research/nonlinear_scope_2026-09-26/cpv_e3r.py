#!/usr/bin/env python3
"""cpv_e3r.py -- C-PV for row NL4-E3r (ruling R118, PREREG_NL4E3R.md). Compares every block's
dd_twin/simulation/estimation/<block>/parameter-values.inc against a pre-build snapshot <pre>/<block>.inc.

The rule, stated BEFORE the build:
  supply                          : the ONLY change allowed is the addition of the 8 au_ldsh_* launch shares.
  dwelling, wages, employment     : ONLY the tree's own "<- ESTIMATED" coefficients (the block reports: au_ih_pac_L1;
                                    au_w_pac_L1; au_n_pac_L1, au_n_dy), their identity complements (wages.m:329:
                                    au_w_anchor = au_w_prod_sr = 1 - au_w_pac_L1, asserted) and that host's own
                                    h_pac_<h>_* / pac_<h>_* re-mints may move (R101(c)); every move is PRINTED. Any other
                                    parameter moving in a host block (e.g. the closed au_ecm_pac_w) is a STOP.
  every other block               : byte-identical.
A parameter added or removed outside supply's 8 shares is a STOP.
NEGATIVE CONTROLS (--selftest), each must STOP: a move in an untouched block; an extra supply parameter; the closed
au_ecm_pac_w moving in wages (the verifier's case); a block deleted from the tree; au_w_anchor breaking its identity.
Exit 0 = PASS, 1 = STOP.   Usage: python3 cpv_e3r.py <dd_twin dir> <pre dir> | --selftest"""
import os, re, sys, tempfile, shutil

HOSTS = ('dwelling', 'wages', 'employment')
ALLOW = {'dwelling':   re.compile(r'^(au_ih_pac_L1|h_pac_ih_\w+|pac_ih_\w+)$'),
         'wages':      re.compile(r'^(au_w_pac_L1|au_w_anchor|au_w_prod_sr|h_pac_w_\w+|pac_w_\w+)$'),
         'employment': re.compile(r'^(au_n_pac_L1|au_n_dy|h_pac_n_\w+|pac_n_\w+)$')}
SHARES = {'au_ldsh_c', 'au_ldsh_gc', 'au_ldsh_gi', 'au_ldsh_ibm', 'au_ldsh_ibt', 'au_ldsh_ih', 'au_ldsh_m', 'au_ldsh_x'}


def params(path):
    d = {}
    for ln in open(path, encoding='utf-8', errors='replace'):
        m = re.match(r'^\s*([A-Za-z_]\w*)\s*=\s*([^;]+);', ln)
        if m:
            d[m.group(1)] = m.group(2).strip()
    return d


def check(dd, pre, out=print):
    est = os.path.join(dd, 'simulation', 'estimation')
    blocks = sorted(b for b in os.listdir(est) if os.path.isfile(os.path.join(est, b, 'parameter-values.inc')))
    stop = []
    pre_blocks = sorted(f[:-4] for f in os.listdir(pre) if f.endswith('.inc'))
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
        if b == 'supply':
            bad = [k for k in added if k not in SHARES] + removed + moved
            if set(added) != SHARES or bad:
                stop.append('supply: added %s, removed %s, moved %s (only the 8 au_ldsh_* may appear)' % (added, removed, moved))
            else:
                out('  %-14s the 8 au_ldsh_* launch shares added, nothing else' % b)
        elif b in HOSTS:
            if added or removed:
                stop.append('%s: parameters added %s / removed %s' % (b, added, removed))
            bad = [k for k in moved if not ALLOW[b].match(k)]
            if bad:
                stop.append('%s: moved OUTSIDE the R118 allow-list (estimated coefficients, complements, own h_pac/pac): %s' % (b, bad))
            if b == 'wages':
                try:
                    L1, an, ps = float(n['au_w_pac_L1']), float(n['au_w_anchor']), float(n['au_w_prod_sr'])
                    if max(abs(an - (1 - L1)), abs(ps - (1 - L1))) > 1e-14:
                        stop.append('wages: au_w_anchor/au_w_prod_sr != 1 - au_w_pac_L1 (%.17g %.17g %.17g)' % (an, ps, L1))
                except (KeyError, ValueError) as e:
                    stop.append('wages: identity check could not read %s' % e)
            out('  %-14s %d parameter(s) moved (R101(c) re-estimation, DISCLOSED):' % (b, len(moved)))
            for k in moved:
                try:
                    dv = '%+.3e' % (float(n[k]) - float(o[k]))
                except ValueError:
                    dv = 'n/a'
                out('      %-48s %s -> %s  (%s)' % (k, o[k], n[k], dv))
        else:
            stop.append('%s: NOT byte-identical (added %s, removed %s, moved %s)' % (b, added, removed, moved[:8]))
    for s in stop:
        out('  STOP ' + s)
    out('C-PV (E3r, R118): %s' % ('PASS' if not stop else 'STOP'))
    return not stop


def selftest(dd, pre):
    ok = True
    for case in ('untouched', 'supply_extra', 'closed_in_host', 'deleted_block', 'wages_identity'):
        tmp = tempfile.mkdtemp()
        try:
            shutil.copytree(os.path.join(dd, 'simulation'), os.path.join(tmp, 'simulation'))
            est = os.path.join(tmp, 'simulation', 'estimation')
            if case in ('untouched', 'supply_extra'):
                tgt = os.path.join(est, 'imports' if case == 'untouched' else 'supply', 'parameter-values.inc')
                with open(tgt, 'a') as f:
                    f.write('zz_selftest_param = 1;\n')
            elif case == 'closed_in_host':      # the verifier's control: the closed lambda_rw_lvl (au_ecm_pac_w) moving
                tgt = os.path.join(est, 'wages', 'parameter-values.inc')
                s = open(tgt).read(); s2 = re.sub(r'(?m)^(au_ecm_pac_w\s*=\s*)([^;]+);', r'\g<1>0.0825;', s)
                assert s2 != s, 'selftest: au_ecm_pac_w not found'; open(tgt, 'w').write(s2)
            elif case == 'deleted_block':
                shutil.rmtree(os.path.join(est, 'imports'))
            else:                                # an allowed name moving, but breaking its identity
                tgt = os.path.join(est, 'wages', 'parameter-values.inc')
                s = open(tgt).read(); s2 = re.sub(r'(?m)^(au_w_anchor\s*=\s*)([^;]+);', r'\g<1>0.4;', s)
                assert s2 != s, 'selftest: au_w_anchor not found'; open(tgt, 'w').write(s2)
            fired = not check(tmp, pre, out=lambda *a: None)
            print('  NEGATIVE CONTROL %-15s -> STOP fires : %s' % (case, fired))
            ok &= fired
        finally:
            shutil.rmtree(tmp)
    return ok


if __name__ == '__main__':
    if '--selftest' in sys.argv:
        a = [x for x in sys.argv[1:] if x != '--selftest']
        sys.exit(0 if selftest(a[0], a[1]) else 1)
    sys.exit(0 if check(sys.argv[1], sys.argv[2]) else 1)

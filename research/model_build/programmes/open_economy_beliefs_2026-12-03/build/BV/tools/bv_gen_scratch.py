#!/usr/bin/env python3
"""bv_gen_scratch.py -- row BV: run the PATCHED belief-core generator in a SCRATCH tree, never in the live one (BV_SPEC sections 6, 9, 10).
Usage:  python3 bv_gen_scratch.py <null|A|B> [--out DIR] [--scratch DIR] [--ev DIR]

The scratch tree ($BV_SCRATCH, default build/BV/tmp/bv_scratch, then gen_<SET>/) holds a copy of auspac/aux/make_belief_core.py patched by
apply/apply_bv_generator.py, a copy of auspac/ported/model_object.json and (set A/B) the set's auspac/blocks/belief_core_est.json; the generator
reads the LIVE satellite through $AUSPAC_SAT_FILE (read-only). Its five .inc files are copied to --out (default evidence/BV_gen_<SET>/).
  null   THE GENERATOR NULL (R1): no estimate file -> each of the five files must be byte-identical to auspac/blocks/'s ('GENERATOR NULL: PASS').
  A, B   the set's regenerated core, read by probes/bv_pv.m (the dd companion of the set) and patches/bv_lit_patch.py; plus K-INS: the
         equation files with comments stripped and every number masked must equal the record's ('K-INS <SET>: PASS'), i.e. what each law
         reads, its shocks and its form are unchanged and only coefficients moved.
Token: 'BV GEN SCRATCH <SET>: DONE', printed ONLY after GENERATOR NULL PASS (null) or K-INS PASS (A, B); else 'BV GEN SCRATCH <SET>: STOP'."""
import argparse, filecmp, os, re, shutil, subprocess, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L

FILES = ['belief_core_decl.inc', 'belief_core_vals.inc', 'belief_core_eqns.inc', 'belief_state_decl.inc', 'belief_state_eqns.inc']
EQN_FILES = ['belief_core_decl.inc', 'belief_core_eqns.inc', 'belief_state_decl.inc', 'belief_state_eqns.inc']


def masked(path):
    out = []
    for ln in L.rd(path).splitlines():
        ln = re.sub(r'//.*$', '', ln).rstrip()
        if ln.strip():
            out.append(re.sub(r'-?\d+(?:\.\d*)?(?:[eE][-+]?\d+)?', '#', ln))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('set')
    ap.add_argument('--out', default=None)
    ap.add_argument('--ev', default=L.EV, help='the evidence folder bv_est_<SET>.json is read from')
    ap.add_argument('--scratch', default=os.environ.get('BV_SCRATCH') or L.SCRATCH)
    a = ap.parse_args()
    S = a.set
    out = a.out or os.path.join(a.ev, 'BV_gen_%s' % S)
    tree = os.path.join(a.scratch, 'gen_%s' % S)
    if os.path.isdir(tree):
        shutil.rmtree(tree)
    for d in ['aux', 'ported', 'blocks']:
        os.makedirs(os.path.join(tree, 'auspac', d))
    os.makedirs(out, exist_ok=True)
    shutil.copy2(os.path.join(L.REPO, 'auspac', 'aux', 'make_belief_core.py'), os.path.join(tree, 'auspac', 'aux', 'make_belief_core.py'))
    shutil.copy2(os.path.join(L.REPO, 'auspac', 'ported', 'model_object.json'), os.path.join(tree, 'auspac', 'ported', 'model_object.json'))
    ap_py = os.path.join(L.B, 'apply', 'apply_bv_generator.py')
    r = subprocess.run([sys.executable, ap_py, '--root', tree, '--set', S, '--ev', a.ev], capture_output=True, text=True)
    print(r.stdout.rstrip())
    assert r.returncode == 0 and 'APPLY apply_bv_generator: DONE' in r.stdout, 'bv_gen_scratch: the generator apply failed:\n' + r.stderr
    env = dict(os.environ, AUSPAC_SAT_FILE=os.path.join(L.REPO, 'archive', 'aux', 'aux_consumption.mod'))
    env.pop('AUSPAC_BC_EST', None)
    g = subprocess.run([sys.executable, os.path.join(tree, 'auspac', 'aux', 'make_belief_core.py')], capture_output=True, text=True, env=env)
    L.wr(os.path.join(out, 'generator.log'), g.stdout + g.stderr)
    assert g.returncode == 0, 'bv_gen_scratch: the patched generator failed (read %s):\n%s' % (os.path.join(out, 'generator.log'), g.stderr)
    for f in FILES:
        shutil.copy2(os.path.join(tree, 'auspac', 'blocks', f), os.path.join(out, f))
    live = os.path.join(L.REPO, 'auspac', 'blocks')
    if S == 'null':
        diff = [f for f in FILES if not filecmp.cmp(os.path.join(out, f), os.path.join(live, f), shallow=False)]
        print('GENERATOR NULL: %s (%d of 5 files byte-identical to auspac/blocks/%s)' %
              ('PASS' if not diff else 'FAIL', 5 - len(diff), '' if not diff else '; differ: ' + ', '.join(diff)))
        ok = not diff
    else:
        assert L.vals_set_tag(os.path.join(out, 'belief_core_vals.inc')) == S, 'bv_gen_scratch: the regenerated vals do not carry set %s' % S
        bad = [f for f in EQN_FILES if masked(os.path.join(out, f)) != masked(os.path.join(live, f))]
        ok = not bad
        print('K-INS %s: %s (comments stripped, numbers masked: %s)' % (S, 'PASS' if not bad else 'FAIL', 'all four equation/declaration files equal the record'
                                                                     if not bad else 'differ: ' + ', '.join(bad)))
        v0, v1 = L.read_vals(os.path.join(live, 'belief_core_vals.inc')), L.read_vals(os.path.join(out, 'belief_core_vals.inc'))
        assert set(v0) == set(v1), 'bv_gen_scratch: the set of bc_* names changed'
        for n in sorted(v0):
            if v0[n] != v1[n]:
                print('  %-26s %r -> %r' % (n, v0[n], v1[n]))
        _, unc = L.bs_rhs(v1)
        if unc:
            print('  NOTE: negative value(s) %s -- the pilot print form of their joint slots is uncertain; tools/bv_pin_recut.py settles it' % unc)
    if not ok:
        print('BV GEN SCRATCH %s: STOP -- the control above failed (files in %s); no DONE token' % (S, out))
        return 1
    print('BV GEN SCRATCH %s: DONE (files in %s)' % (S, out))
    return 0


if __name__ == '__main__':
    sys.exit(main())

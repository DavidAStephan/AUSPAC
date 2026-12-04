#!/usr/bin/env python3
"""bv_apply.py -- the apply-script harness of row BV (BV_SPEC section 10): every anchor is a LITERAL asserted exactly once, before any write and
again at the moment it is replaced; a file that already carries the row's marker is REFUSED (no silent re-apply); a new file that exists is
REFUSED. --check asserts the anchors only (no set, no write) and is what tools/bv_static.py runs on the live tree (run R1).

Each apply script defines:
  NAME      its name
  MARKER    the string its edits leave in every file they touch ('ROW BV2')
  anchors(root=None) -> [(relpath, old_text)]        every literal it replaces (also the literal-site ownership list of R1); an anchor that
                                                     depends on the tree's own text is read from root (the --root tree, never the repository)
  build(root, S, ev) -> ([(relpath, old, new)], {relpath: text})   the edits and the new files for set S
"""
import argparse, os, sys
import bv_lib as L


def count(root, rel, s):
    p = os.path.join(root, rel)
    assert os.path.isfile(p), '%s is absent' % p
    return L.rd(p).count(s)


def main(mod):
    ap = argparse.ArgumentParser(description=mod.NAME)
    ap.add_argument('--root', default=L.REPO, help='the tree to edit (the live repository, ~/AUSPAC_devws, or a scratch copy)')
    ap.add_argument('--set', default=None, help='the adopted set (A or B; evidence/bv_est_<set>.json, BV_literals_<set>.json)')
    ap.add_argument('--ev', default=L.EV, help='the evidence folder the set files are read from')
    ap.add_argument('--check', action='store_true', help='assert every anchor exactly once; write nothing')
    a = ap.parse_args()
    root = os.path.abspath(a.root)
    bad = 0
    anc = mod.anchors(root)
    files = sorted(set(rel for rel, _ in anc))
    for rel, old in anc:
        n = count(root, rel, old)
        if n != 1:
            bad += 1
            print('%s: ANCHOR %s occurs %d times (expected 1): %r' % (mod.NAME, rel, n, old[:110]))
    marked = [rel for rel in files if mod.MARKER in L.rd(os.path.join(root, rel))]
    if marked:
        print('%s: ALREADY APPLIED -- the marker %r is in %s' % (mod.NAME, mod.MARKER, ', '.join(marked)))
    st = True
    if hasattr(mod, 'selftest'):
        st = mod.selftest(root)      # the script's writers reproduce the record's own text from the record's values (a formatter null)
        print('%s: SELFTEST %s' % (mod.NAME, 'PASS' if st else 'FAIL'))
    if a.check:
        ok = bad == 0 and not marked and st
        print('CHECK %s: %s (%d anchors in %d files, root %s)' % (mod.NAME, 'PASS' if ok else 'FAIL', len(anc), len(files), root))
        return 0 if ok else 1
    if bad or marked or not st:
        print('%s: REFUSED (%d anchor failures, %d marked files, selftest %s): nothing written' % (mod.NAME, bad, len(marked), st))
        return 1
    assert a.set, '%s: --set is required to apply' % mod.NAME
    edits, newfiles = mod.build(root, a.set, os.path.abspath(a.ev))
    for rel in newfiles:
        assert not os.path.exists(os.path.join(root, rel)), '%s: REFUSED -- %s exists' % (mod.NAME, rel)
    texts = {}
    for rel, old, new in edits:
        if rel not in texts:
            texts[rel] = L.rd(os.path.join(root, rel))
        n = texts[rel].count(old)
        assert n == 1, '%s: at apply time the anchor occurs %d times in %s: %r' % (mod.NAME, n, rel, old[:110])
        texts[rel] = texts[rel].replace(old, new)
    for rel, t in texts.items():
        assert mod.MARKER in t, '%s: %s would carry no %r marker after the edits' % (mod.NAME, rel, mod.MARKER)
        L.wr(os.path.join(root, rel), t)
        print('%s: wrote %s' % (mod.NAME, rel))
    for rel, t in newfiles.items():
        L.wr(os.path.join(root, rel), t)
        print('%s: created %s' % (mod.NAME, rel))
    print('APPLY %s: DONE (set %s, %d edits in %d files, %d new files, root %s)' % (mod.NAME, a.set, len(edits), len(texts), len(newfiles), root))
    return 0

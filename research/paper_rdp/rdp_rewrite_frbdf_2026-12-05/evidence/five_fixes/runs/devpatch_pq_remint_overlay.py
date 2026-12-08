#!/usr/bin/env python3
"""devpatch_pq_remint_overlay.py <workspace joint> -- Tier D DEV_PATCH for five-fixes RUN B.

Overlays the 24 parameter assignments that the scratch clone's pilot re-derived at the price speed 0.024 (open item R1(a)-remint:
open_items/runs/joint_pq024.mod, PILOT GATE ALL PASS, joint 46eecc843973) onto the workspace joint, ASSIGNMENT BY ASSIGNMENT, so the
DEV_SET edits that run_dev.sh applied first (the other coefficients of the joint variant) are kept. Unlike devpatch_use_remint_joint.py
it does not replace the file. Asserts: the re-minted joint differs from the record only in `name = value;` lines; each name has exactly
one assignment line in the workspace joint; that line still holds the RECORD's value (DEV_SET must not touch the price block); the
target is not the live joint."""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', '..', 'open_items', 'runs', 'joint_pq024.mod')
LIVE = '/Users/davidstephan/Documents/AUSPAC/auspac/model/consumption_joint.mod'
dst = sys.argv[1]
assert 'Documents/AUSPAC/auspac' not in os.path.realpath(dst), 'refusing to write the live joint'
src_l = open(SRC).read().splitlines()
live_l = open(LIVE).read().splitlines()
assert len(src_l) == len(live_l), 'the re-minted joint has a different line count from the record'
rx = re.compile(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^;]+);\s*$')
pairs = []
for a, b in zip(live_l, src_l):
    if a != b:
        ma, mb = rx.match(a), rx.match(b)
        assert ma and mb and ma.group(1) == mb.group(1), 'a differing line is not a parameter assignment: %r' % b
        pairs.append((ma.group(1), ma.group(2).strip(), mb.group(2).strip()))
assert len(pairs) == 24, 'expected the 24 re-minted assignments, found %d' % len(pairs)
t = open(dst).read()
for n, rec, new in pairs:
    r2 = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M)
    hits = r2.findall(t)
    assert len(hits) == 1, '%s has %d assignment lines in the workspace joint' % (n, len(hits))
    assert hits[0][1].strip() == rec, '%s in the workspace joint is %s, not the record value %s (a DEV_SET touched the price block)' % (n, hits[0][1].strip(), rec)
    t = r2.sub(lambda m: m.group(1) + new + m.group(3), t)
    print('DEV_PATCH remint %s: %s -> %s' % (n, rec, new))
open(dst, 'w').write(t)
print('DEV_PATCH: %d re-minted price-block assignments overlaid from %s' % (len(pairs), os.path.relpath(SRC, HERE)))

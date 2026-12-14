#!/usr/bin/env python3
"""devpatch_pq_remint_overlay_87a34.py <workspace joint> -- Tier D DEV_PATCH for the J3 re-run on 87a34d84bad6 (rerun_87a34, 2026-12-14).
A COPY of five_fixes/runs/devpatch_pq_remint_overlay.py (2026-12-08) with three changes:
  (1) the re-minted joint is RR_REMINT_JOINT (the R1(a) clone pilot's joint at the native price speed, built by rerun_chain.sh), not the
      hard-coded open_items/runs/joint_pq024.mod;
  (2) the count of re-minted assignments is printed, not asserted to be 24 (row MB's margin legs and the 87a34d84bad6 price block can change it);
  (3) a differing assignment line may carry a trailing // comment.
Unchanged: it overlays the price block's re-derived parameter assignments onto the workspace joint ASSIGNMENT BY ASSIGNMENT, so the DEV_SET
edits run_dev.sh applied first are kept; it asserts the re-minted joint differs from the record only in `name = value;` lines, that each name
has exactly one assignment line in the workspace joint, that the line still holds the RECORD's value (DEV_SET must not touch the price block),
and that the target is not the live joint."""
import os, re, sys

SRC = os.environ.get('RR_REMINT_JOINT', '')
LIVE = '/Users/davidstephan/Documents/AUSPAC/auspac/model/consumption_joint.mod'
dst = sys.argv[1]
assert 'Documents/AUSPAC/auspac' not in os.path.realpath(dst), 'refusing to write the live joint'
assert SRC and os.path.isfile(SRC), 'RR_REMINT_JOINT is not set or not a file'
src_l = open(SRC).read().splitlines()
live_l = open(LIVE).read().splitlines()
assert len(src_l) == len(live_l), 'the re-minted joint has a different line count from the record'
rx = re.compile(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^;]+);\s*(//.*)?$')
pairs = []
for a, b in zip(live_l, src_l):
    if a != b:
        ma, mb = rx.match(a), rx.match(b)
        assert ma and mb and ma.group(1) == mb.group(1), 'a differing line is not a parameter assignment: %r' % b
        if ma.group(2).strip() != mb.group(2).strip():
            pairs.append((ma.group(1), ma.group(2).strip(), mb.group(2).strip()))
assert len(pairs) > 0, 'the re-minted joint changes no parameter value'
t = open(dst).read()
for n, rec, new in pairs:
    r2 = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M)
    hits = r2.findall(t)
    assert len(hits) == 1, '%s has %d assignment lines in the workspace joint' % (n, len(hits))
    assert hits[0][1].strip() == rec, '%s in the workspace joint is %s, not the record value %s (a DEV_SET touched the price block)' % (n, hits[0][1].strip(), rec)
    t = r2.sub(lambda m: m.group(1) + new + m.group(3), t)
    print('DEV_PATCH remint %s: %s -> %s' % (n, rec, new))
open(dst, 'w').write(t)
print('DEV_PATCH: %d re-minted price-block assignments overlaid from %s' % (len(pairs), SRC))

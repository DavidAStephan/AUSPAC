#!/usr/bin/env python3
"""tr2_dev_patch.py <workspace joint> -- BATCH TR2's Tier D patch (run_dev.sh DEV_PATCH): the joint the WORKSPACE PILOT wrote with the batch applied
(tr2_ws_test.sh keeps it at $TR2_CAND, outside the repository) replaces the workspace joint. Asserted: the two differ ONLY in parameter-assignment
lines, so the patch is the batch's re-estimated coefficients and re-minted expectation weights and nothing else."""
import os, re, sys
J = sys.argv[1]; C = os.environ['TR2_CAND']
a = open(J, encoding='utf-8').read().split('\n'); b = open(C, encoding='utf-8').read().split('\n')
assert len(a) == len(b), 'the candidate joint has %d lines, the record %d' % (len(b), len(a))
pat = re.compile(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*[-+0-9.eE]+\s*;\s*(//.*)?$')
ch = [(x, y) for x, y in zip(a, b) if x != y]
for x, y in ch:
    mx, my = pat.match(x), pat.match(y)
    assert mx and my and mx.group(1) == my.group(1), 'a changed line is not a parameter assignment: %s | %s' % (x[:80], y[:80])
open(J, 'w', encoding='utf-8').write('\n'.join(b))
print('TR2 dev patch: %d parameter lines taken from the workspace pilot\'s joint (%s)' % (len(ch), ', '.join(sorted(set(pat.match(x).group(1) for x, _ in ch if not pat.match(x).group(1).startswith('h_pac')))) ))

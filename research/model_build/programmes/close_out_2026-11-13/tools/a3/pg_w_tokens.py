#!/usr/bin/env python3
"""pg_w_tokens.py -- before a Check W re-freeze: every verdict token (true / false / PASS / FAIL / WARN) of each frozen report against its live counterpart, in order.
A numeric drift with every token unchanged is one event; a token that flips is another, and it is read here before the freeze moves."""
import os, re, difflib, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
D = os.path.join(ROOT, 'auspac', 'parity', 'frozen_parity_record')
src = {}
for l in open(os.path.join(D, 'MANIFEST.txt'), encoding='utf-8'):
    m = re.match(r'\s+(\S+\.txt)\s+<-\s+(\S+)', l)
    if m: src[m.group(1)] = m.group(2)
assert len(src) == 11, len(src)
tok = lambda p: re.findall(r'\b(true|false|PASS|FAIL|WARN)\b', open(p, encoding='utf-8', errors='replace').read())
print('== verdict tokens (true / false / PASS / FAIL / WARN, in order), frozen record in the working tree against the live reports')
for f, s in src.items():
    a, b = tok(os.path.join(D, f)), tok(os.path.join(ROOT, 'auspac', s))
    print('%-28s frozen %3d live %3d  %s' % (f, len(a), len(b), 'IDENTICAL' if a == b else 'DIFFER'))
    if a != b:
        for l in difflib.unified_diff(a, b, lineterm='', n=0): print('    ' + l)

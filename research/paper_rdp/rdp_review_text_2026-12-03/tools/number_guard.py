#!/usr/bin/env python3
"""number_guard.py -- after the text pass: every number the pass ADDED to the paper sources that its removed lines did not carry, per file,
with the line. A text pass should add almost none; each one printed must be matched to a comment disposition that sources it (or reverted).
Run from the repo root: python3 research/paper_rdp/rdp_review_text_2026-12-03/tools/number_guard.py [base-commit, default 947d9170b]."""
import re, subprocess, sys, collections as C
base = sys.argv[1] if len(sys.argv) > 1 else '947d9170b'
files = subprocess.run(['git', 'diff', '--name-only', base, '--', 'documentation/rdp/'], capture_output=True, text=True).stdout.split()
NUM = re.compile(r'(?<![A-Za-z_\\{])[-−]?\d+(?:\.\d+)?(?![A-Za-z_])')
total = 0
for f in [f for f in files if f.endswith('.tex')]:
    d = subprocess.run(['git', 'diff', '-U0', base, '--', f], capture_output=True, text=True).stdout.splitlines()
    rem = C.Counter(); add = []
    ln = 0
    for l in d:
        m = re.match(r'@@ -\d+(?:,\d+)? \+(\d+)', l)
        if m: ln = int(m.group(1)); continue
        if l.startswith('-') and not l.startswith('---'):
            if not l[1:].lstrip().startswith('%'): rem.update(NUM.findall(l[1:]))
        elif l.startswith('+') and not l.startswith('+++'):
            if not l[1:].lstrip().startswith('%'): add += [(ln, x, l[1:].strip()) for x in NUM.findall(l[1:])]
            ln += 1
    new = []
    for ln_, x, txt in add:
        if rem[x] > 0: rem[x] -= 1
        else: new.append((ln_, x, txt))
    if new:
        print(f'== {f}: {len(new)} number(s) added that no removed line carried')
        for ln_, x, txt in new: print(f'   {f}:{ln_}  {x}  | {txt[:150]}')
    total += len(new)
print(f'NUMBER GUARD: {total} added number(s) to adjudicate in {len(files)} changed file(s)')

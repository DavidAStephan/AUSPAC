#!/usr/bin/env python3
"""decl_diff.py -- SP.B C1: compare the var/varexo/parameters declarations of two .mod files (a change = STOP) and classify every changed
line (parameter assignment vs equation literal). Usage: decl_diff.py record.mod clone.mod. Prints 'C1 verdict: PASS|STOP'."""
import sys, re, difflib
def decl(t):
    out = {}
    for kw in ('var', 'varexo', 'parameters'):
        names = set()
        for m in re.finditer(r'(?ms)^%s\b(.*?);' % kw, t):
            body = re.sub(r'\$[^$]*\$|\([^)]*\)|//[^\n]*', ' ', m.group(1)); names |= set(re.findall(r'[A-Za-z_]\w*', body))
        out[kw] = names
    return out
a, b = (open(f, encoding='utf-8').read() for f in sys.argv[1:3])
da, db = decl(a), decl(b); stop = False
for k in da:
    add, rem = db[k] - da[k], da[k] - db[k]
    print('C1 %-10s record %d clone %d | added %s | removed %s' % (k, len(da[k]), len(db[k]), sorted(add)[:8], sorted(rem)[:8]))
    stop |= bool(add or rem)
pv = eq = 0; ex = []
for l in difflib.unified_diff(a.splitlines(), b.splitlines(), lineterm='', n=0):
    if l.startswith(('+++', '---', '@@')) or not l.startswith('+'): continue
    if re.match(r'^\+\s*[A-Za-z_]\w*\s*=\s*[-+0-9.eE]+\s*;', l): pv += 1
    else: eq += 1; ex.append(l[:160])
print('C1 changed lines in the clone: %d parameter assignments, %d equation/other lines' % (pv, eq))
for l in ex[:12]: print('   ', l)
print('C1 verdict: %s' % ('STOP (a declaration changed)' if stop else 'PASS'))

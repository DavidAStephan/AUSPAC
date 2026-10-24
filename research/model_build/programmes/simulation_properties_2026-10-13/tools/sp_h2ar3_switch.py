#!/usr/bin/env python3
"""sp_h2ar3_switch.py -- ROW SP.H2aR3 (PREREG_SP_H2aR2.md Addendum A): parameter switches between two compiled consumption_joint.mod files.
  sp_h2ar3_switch.py diff  <record.mod> <variant.mod>                 -- list the parameters whose assigned value differs, grouped
  sp_h2ar3_switch.py apply <record.mod> <variant.mod> <out.mod> <grp> -- write variant with group grp (all|rkb|hpac|rest) set to the record's values"""
import re, sys
A = re.compile(r'(?m)^([A-Za-z_][A-Za-z0-9_]*) = ([^;\n]+);$')
def vals(f): return {m.group(1): m.group(2) for m in A.finditer(open(f, encoding='utf-8').read())}
def grp(n):
    if n.startswith('au_rkb_'): return 'rkb'
    if n.startswith('h_pac_') or 'growth_neutrality' in n: return 'hpac'
    return 'rest'
def differs(a, b):
    try: return abs(float(a) - float(b)) > 1e-14 * max(1.0, abs(float(a)))
    except ValueError: return a.strip() != b.strip()
cmd, rec, var = sys.argv[1:4]; R, V = vals(rec), vals(var)
D = sorted(n for n in V if n in R and differs(R[n], V[n]))
if cmd == 'diff':
    for g in ('rkb', 'hpac', 'rest'):
        L = [n for n in D if grp(n) == g]; print(f'{g}: {len(L)} differ')
        for n in L[:40]: print(f'   {n:58s} record {R[n][:18]:>18s}  variant {V[n][:18]:>18s}')
    print(f'only in variant: {sorted(set(V) - set(R))[:20]}'); sys.exit(0)
out, g = sys.argv[4], sys.argv[5]; s = open(var, encoding='utf-8').read(); k = 0
for n in D:
    if g == 'all' or grp(n) == g or n in g.split(','):   # SP.YUP1: an explicit comma-separated name list is a group too
        s, c = re.subn(rf'(?m)^{re.escape(n)} = [^;\n]+;$', f'{n} = {R[n]};', s); k += c
open(out, 'w', encoding='utf-8').write(s); print(f'switch {g}: {k} parameter assignment(s) set to the record values')

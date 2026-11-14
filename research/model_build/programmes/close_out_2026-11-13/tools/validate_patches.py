#!/usr/bin/env python3
"""Structural check of a patched joint against the original (python only): declarations, one equation per new endogenous, no duplicates.
Usage: python3 validate_patches.py <orig.mod> <patched.mod>"""
import re, sys

def parse(path):
    t = open(path).read(); t = re.sub(r'//[^\n]*', '', t)
    blk = {}
    for k in ('var', 'varexo', 'parameters'):
        m = re.search(r'(?m)^' + k + r'\n(.*?);', t, re.S); blk[k] = m.group(1).split()
    body = t[t.index('\nmodel;') + 7: t.rindex('end;')]
    body = re.sub(r"\[[^\]]*\]", '', body)
    eqs = [e.strip() for e in body.split(';') if e.strip()]
    pre = t[:t.index('\nmodel;')]
    asg = re.findall(r'(?m)^([A-Za-z_]\w*)\s*=\s*[^;]+;', pre[pre.index('\nvarexo'):] if '\nvarexo' in pre else pre)
    return blk, eqs, asg, t

o, oe, oa, _ = parse(sys.argv[1]); n, ne, na, nt = parse(sys.argv[2]); bad = 0
def chk(c, msg):
    global bad
    print(('ok   ' if c else 'FAIL ') + msg); bad += (not c)
for k in ('var', 'varexo', 'parameters'):
    chk(len(n[k]) == len(set(n[k])), f'{k}: no name declared twice ({len(n[k])} names)')
chk(not (set(n['var']) & set(n['varexo'])) and not (set(n['var']) & set(n['parameters'])) and not (set(n['varexo']) & set(n['parameters'])), 'no name declared in two blocks')
newv = [x for x in n['var'] if x not in o['var']]; newx = [x for x in n['varexo'] if x not in o['varexo']]; newp = [x for x in n['parameters'] if x not in o['parameters']]
print(f'new var {newv} | new varexo {newx} | new parameters {newp}')
chk(not [x for x in o['var'] if x not in n['var']] and not [x for x in o['parameters'] if x not in n['parameters']], 'nothing removed from the declarations')
chk(len(ne) - len(oe) == len(newv), f'equations added ({len(ne) - len(oe)}) == endogenous added ({len(newv)})')
chk(len(n['var']) == len(ne), f'total equations {len(ne)} == total var {len(n["var"])}')
for v in newv:
    c = [e for e in ne if re.match(r'\s*' + re.escape(v) + r'\s*=', e)]
    chk(len(c) == 1, f'new var {v} has exactly one equation (LHS count {len(c)})')
for pn in newp:
    chk(len(re.findall(r'(?m)^' + re.escape(pn) + r'\s*=', nt)) == 1, f'new parameter {pn} has exactly one assignment line')
body = '\n'.join(ne)
for nm in newv + newx + newp:
    chk(re.search(r'\b' + re.escape(nm) + r'\b', body) is not None, f'new name {nm} is read in the model')
# every identifier-looking token in the changed equations is declared
decl = set(n['var']) | set(n['varexo']) | set(n['parameters'])
changed = [e for e in ne if e not in oe]
for e in changed:
    toks = set(re.findall(r'\b[A-Za-z_]\w*\b', e)) - {'diff', 'log', 'exp'}
    und = sorted(x for x in toks if x not in decl and not re.fullmatch(r'\d+', x))
    chk(not und, f'changed equation "{e[:40]}..." reads only declared names' + (f' (undeclared: {und})' if und else ''))
sys.exit(1 if bad else 0)

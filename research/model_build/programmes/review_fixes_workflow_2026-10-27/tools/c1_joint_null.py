#!/usr/bin/env python3
"""c1_joint_null.py <record joint.mod> <new joint.mod> <name> [<name> ...]: RV2.6's C1. Strip // comments and blank lines, drop every line that
names one of the DELETED parameters; the two models must then be identical line for line. Prints the token 'C1 JOINT NULL: PASS|FAIL'."""
import re, sys
def norm(p, drop):
    out = []
    for l in open(p, encoding='utf-8'):
        l = re.sub(r'//.*$', '', l).rstrip()
        if not l.strip(): continue
        if any(re.search(r'\b%s\b' % re.escape(d), l) for d in drop): continue
        out.append(l)
    return out
drop = sys.argv[3:]; a, b = norm(sys.argv[1], drop), norm(sys.argv[2], drop)
raw_a = [l for l in open(sys.argv[1], encoding='utf-8')]; raw_b = [l for l in open(sys.argv[2], encoding='utf-8')]
dropped = [l.strip()[:110] for l in raw_a if any(re.search(r'\b%s\b' % re.escape(d), re.sub(r'//.*$', '', l)) for d in drop)]
print('record lines naming the deleted set (%d):' % len(dropped)); [print('   ', d) for d in dropped]
print('new model still naming them: %d' % sum(1 for l in raw_b if any(re.search(r'\b%s\b' % re.escape(d), re.sub(r'//.*$', '', l)) for d in drop)))
if a == b: print('C1 JOINT NULL: PASS -- %d code lines identical after removing comments and the %d deleted name(s)' % (len(a), len(drop))); sys.exit(0)
import difflib; d = list(difflib.unified_diff(a, b, lineterm='', n=0)); print('\n'.join(d[:40]))
print('C1 JOINT NULL: FAIL -- %d differing line(s)' % sum(1 for x in d if x[:1] in '+-' and x[:3] not in ('+++', '---'))); sys.exit(1)

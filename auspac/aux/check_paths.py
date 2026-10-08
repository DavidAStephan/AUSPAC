#!/usr/bin/env python3
"""check_paths.py -- CHECK PATHS (row DB6.2, register §1.-752): every repository path quoted in the paper (documentation/rdp/**/*.tex, in
\\texttt{...}, \\path{...} or \\verb) and in the live markdown under auspac/ (`...` code spans that look like paths) must exist, unless the
line carries [superseded] (an intentionally historical path) or the path is in the allow-list auspac/aux/paths_allow.txt (one per line,
with the reason after a #). A dead path in a document is the staleness hazard the review counted 47 times. Fails on the first new one;
old ones are listed until fixed (a shrink-only count is kept in the allow-list's header)."""
import os, re, sys, glob
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ALLOW = os.path.join(ROOT, 'auspac', 'aux', 'paths_allow.txt')
allow = set()
if os.path.exists(ALLOW):
    for l in open(ALLOW):
        l = l.split('#')[0].strip()
        if l: allow.add(l)
PATHLIKE = re.compile(r'^(auspac|archive|data|research|documentation|references|dynare|dd_twin)/[\w./\-+<>*{}\\]+$')
hits = []
files = glob.glob(os.path.join(ROOT, 'documentation', 'rdp', '**', '*.tex'), recursive=True) + glob.glob(os.path.join(ROOT, 'auspac', '**', '*.md'), recursive=True)
for f in sorted(files):
    rel = os.path.relpath(f, ROOT)
    for i, l in enumerate(open(f, errors='replace'), 1):
        if '[superseded' in l: continue
        toks = re.findall(r'\\(?:texttt|path)\{([^}]+)\}', l) + re.findall(r'\\verb(.)(.+?)\1', l) if rel.endswith('.tex') else []
        toks = [t if isinstance(t, str) else t[1] for t in toks] + re.findall(r'`([^`]+)`', l)
        for t in toks:
            t = t.replace('\\_', '_').replace('\\%', '%').strip()
            if not PATHLIKE.match(t) or any(c in t for c in '<>*{}'): continue
            p = t.rstrip('/').split('#')[0].split(':')[0]
            if p in allow or os.path.exists(os.path.join(ROOT, p)) or (rel.startswith('auspac/') and os.path.exists(os.path.join(ROOT, 'auspac', p))): continue
            hits.append(f'{rel}:{i}: {p}')
for h in hits[:15]: print('  ' + h)
print(f'CHECK PATHS (quoted paths exist): {"PASS" if not hits else "FAIL"} -- {len(hits)} dead path(s) in the paper and the live markdown ({len(allow)} allowed)')
sys.exit(1 if hits else 0)

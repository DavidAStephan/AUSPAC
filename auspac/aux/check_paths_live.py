#!/usr/bin/env python3
"""check_paths_live.py -- CHECK PATHS-LIVE (row DB7.1, register §1.-747): no absolute author-machine path (/Users/<name>, the MATLAB app
bundle) in LIVE code under auspac/** and data/** (.m, .sh, .py), except the two documented-default sites: auspac/aux/auspac_env.sh and
auspac/auspac_paths.m. Evidence files (.txt/.done/.log/.md) are history and are not scanned. Fails on the first new literal."""
import os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KEEP = {'auspac/aux/auspac_env.sh', 'auspac/auspac_paths.m'}
PAT = re.compile(r'/Users/[A-Za-z]|/Applications/MATLAB_R\d{4}[ab]\.app')
hits = []
for top in ('auspac', 'data'):
    for dp, dn, fn in os.walk(os.path.join(ROOT, top)):
        if '/+' in dp or '/.' in dp: continue
        for f in fn:
            if not f.endswith(('.m', '.sh', '.py')): continue
            rel = os.path.relpath(os.path.join(dp, f), ROOT)
            if rel in KEEP: continue
            for i, l in enumerate(open(os.path.join(dp, f), errors='replace'), 1):
                if PAT.search(l): hits.append(f'{rel}:{i}: {l.strip()[:90]}')
for h in hits[:10]: print('  ' + h)
print(f'CHECK PATHS-LIVE: {"PASS" if not hits else "FAIL"} -- {len(hits)} author-machine path literal(s) in live code (2 documented-default sites exempt)')
sys.exit(1 if hits else 0)

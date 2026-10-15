#!/usr/bin/env python3
"""seal_phase_close.py -- seal a PHASE CLOSE on an identical model BY CITATION (ruling R239, register §1.-853).

Check SCN S3/S6 hold the PHASE_* example set on the RECORD model: the mod_sha1 of the newest auspac/ledger/*.done whose `BATTERY TIER`
is close or record (auspac/BATTERY_TIERS.md §4). A phase close is a T3 battery run with BATTERY_TIER=close -- but when the live battery
key EQUALS a landing battery's key, R97 says no battery is owed, and run_step_fast.sh refuses to run one. This script writes the close
token that run would have written, and NOTHING it would have measured: it asserts the identity, then writes auspac/ledger/<TAG>.done
carrying `BATTERY TIER close`, the cited battery, the shared key and the cited token's mod_sha1, and copies the cited manifest to
<TAG>.keyfiles (the same file set, so battery_key.py --diff keeps working). It refuses when the keys differ: a changed model owes the battery.

    python3 auspac/aux/seal_phase_close.py <TAG> <CITED_TAG> <register entry, e.g. 1.-853>
"""
import os, re, shutil, subprocess, sys, datetime

A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
if len(sys.argv) != 4: sys.exit(__doc__)
tag, cited, reg = sys.argv[1:]
led = os.path.join(A, 'ledger')
out, src = os.path.join(led, f'{tag}.done'), os.path.join(led, f'{cited}.done')
if os.path.exists(out): sys.exit(f'REFUSED: {out} exists')
if not os.path.exists(src): sys.exit(f'REFUSED: the cited token {src} does not exist')
txt = open(src, errors='replace').read()
mk = re.search(r'(?m)^BATTERY KEY ([0-9a-f]{40}) \((\d+) files', txt)
ms = re.search(r'mod_sha1 ([0-9a-f]{12})', txt)
if not (mk and ms): sys.exit(f'REFUSED: {cited}.done carries no BATTERY KEY or mod_sha1 line')
live = subprocess.run([sys.executable, os.path.join(A, 'aux', 'battery_key.py')], capture_output=True, text=True).stdout
ml = re.search(r'(?m)^KEY ([0-9a-f]{40})', live)
if not ml: sys.exit('REFUSED: battery_key.py printed no live key')
if ml.group(1) != mk.group(1):
    sys.exit(f'REFUSED: the live key {ml.group(1)[:12]} differs from {cited}\'s {mk.group(1)[:12]} -- a changed model owes the close battery')
now = datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')
with open(out, 'w') as fh:
    fh.write(f'== {tag} TOKENS ==\n'
             f'PHASE CLOSE BY CITATION ({now}; ruling R239, register §{reg}): NO battery ran. The live identity key equals {cited}\'s,\n'
             f'so R97 owes no battery and this token only moves the record anchor (Check SCN S3/S6) to the model {cited} measured.\n'
             f'CITES {cited} -- every measurement is in auspac/ledger/{cited}.done\n'
             f'BATTERY KEY {mk.group(1)} ({mk.group(2)} files; auspac/aux/battery_key.py; manifest auspac/ledger/{tag}.keyfiles, a copy of {cited}\'s)\n'
             f'  mod_sha1 {ms.group(1)} (read from {cited}.done)\n'
             f'BATTERY TIER close\n')
mf = os.path.join(led, f'{cited}.keyfiles')
if os.path.exists(mf): shutil.copyfile(mf, os.path.join(led, f'{tag}.keyfiles'))
print(f'SEALED {tag}: phase close by citation of {cited} (key {mk.group(1)[:12]}, mod_sha1 {ms.group(1)})')

#!/usr/bin/env python3
"""dh_cpv.py save|compare <dir> [--allow NAME ...] -- C-PV strict for the DH rows: every dd_twin/simulation/**/*.inc byte-identical and every
h_pac_*/pac_* parameter literal in every compiled dd_twin/model/consumption_joint*.mod value-identical to the snapshot. --allow names
parameter literals a row is pre-registered to move (printed, never silently)."""
import sys, pathlib, re, json, hashlib
R = pathlib.Path(__file__).resolve().parents[3]; T = R/'dd_twin'
mode, d = sys.argv[1], pathlib.Path(sys.argv[2]); allow = set(sys.argv[sys.argv.index('--allow')+1:]) if '--allow' in sys.argv else set()
def snap():
    inc = {str(p.relative_to(T)): p.read_text(errors='replace') for p in sorted((T/'simulation').rglob('*.inc'))}
    lit = {}
    for m in sorted((T/'model').glob('consumption_joint*.mod')):
        for k, v in re.findall(r'(?m)^((?:h_pac|pac)_\w+)\s*=\s*([^;]+);', m.read_text(errors='replace')):
            lit[f'{m.name}:{k}'] = v.strip()
    return {'inc': inc, 'lit': lit}
if mode == 'save':
    d.mkdir(parents=True, exist_ok=True); s = snap(); (d/'cpv_snapshot.json').write_text(json.dumps(s))
    print(f'dh_cpv: saved {len(s["inc"])} .inc files and {len(s["lit"])} literals to {d}'); sys.exit(0)
a, b = json.loads((d/'cpv_snapshot.json').read_text()), snap(); f = []
for k in sorted(set(a['inc']) | set(b['inc'])):
    if a['inc'].get(k) == b['inc'].get(k): continue
    if k not in a['inc'] or k not in b['inc']: f.append(f'  .inc missing: {k}'); continue
    la, lb = a['inc'][k].splitlines(), b['inc'][k].splitlines()
    if len(la) != len(lb): f.append(f'  .inc line count differs: {k}'); continue
    for x, y in zip(la, lb):
        if x == y: continue
        nm = re.match(r'\s*(\w+)\s*=', x); nm2 = re.match(r'\s*(\w+)\s*=', y)
        if nm and nm2 and nm.group(1) == nm2.group(1) and nm.group(1) in allow: print(f'  .inc ALLOWED {k}: {x.strip()} -> {y.strip()}')
        else: f.append(f'  .inc differs: {k}: {x.strip()[:60]} -> {y.strip()[:60]}')
for k in sorted(set(a['lit']) | set(b['lit'])):
    if a['lit'].get(k) != b['lit'].get(k):
        nm = k.split(':', 1)[1]
        (print if nm in allow else f.append)(f'  literal {"ALLOWED " if nm in allow else ""}{k}: {a["lit"].get(k)} -> {b["lit"].get(k)}')
for x in f: print(x)
print(f'C-PV (strict): {"PASS" if not f else "STOP"} -- {len(b["inc"])} .inc files, {len(b["lit"])} literals compared')
sys.exit(1 if f else 0)

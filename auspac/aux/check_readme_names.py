#!/usr/bin/env python3
"""check_readme_names.py -- CHECK README-NAMES (row DB6.4, register §1.-750): every backticked name in auspac/README.md (the manual) is an
object that exists: a path under the repository or under auspac/, a file basename found under auspac/ or data/, a compiled parameter,
endogenous or exogenous name (auspac/aux/auspac_model_object.json), a known environment variable or runner switch, a check id or a
register pointer. A manual that names a dead object is a diary again. Fails on the first unknown name; a command line in backticks is
judged by its first word (a path or a command)."""
import os, re, sys, json
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); A = os.path.join(ROOT, 'auspac')
obj = json.load(open(os.path.join(A, 'aux', 'auspac_model_object.json')))
names = {x['name'] for k in ('endo', 'exo', 'param') for x in obj[k]}
basenames = set()
for top in (A, os.path.join(ROOT, 'data'), os.path.join(ROOT, 'research'), os.path.join(ROOT, 'archive')):
    for dp, dn, fn in os.walk(top):
        if '/+' in dp: continue
        basenames.update(fn)
DYNARE = {'var_model', 'pac_model', 'pac_target_info', 'pac.estimate.nls', 'dyn_ols', 'dl', 'll', 'dd', 'kind dl', 'kind', 'aggregate()', 'run()', '=', '.m', '.mod', '.inc', '.json', '.done', '.mat', 'M_'}
SHELLFN = set(re.findall(r'(?m)^(\w+)\(\) \{', open(os.path.join(A, 'aux', 'auspac_env.sh')).read()))
ENV = re.compile(r'^(AUSPAC_\w+|MINI_\w+|BATTERY_\w+|R0D_\w+|IRP_\w+|LR_\w+|PF2_\w+|HYB_\w+|SCN_DEV|M_|\$AUSPAC_\w+)$')
CHECK = re.compile(r'^(Check \w[\w-]*|C-\w+|CHECK \w+|WALL \d+|D[0-5]|R\d+|R9-P|P\d+|§1\.-\d+|S\d|LR\d|SANE|fx_ok|kind dl|kind|NO KILL|BATTERY TIER \w+|SCENARIO <name>: WALLS PASS|OPTIMAL CONTROL <name>: WALLS PASS|PILOT GATE: ALL PASS|LIVE §6\.2 PIN|CHECK …: PASS|battery OWED|NO BATTERY OWED|-batch|--like|--check|--stamp|0\.01 = 1 pp|\*_pin\.txt|check_\*\.py|run_\*\.sh|<TAG>\.done|<TAG>\.keyfiles|\*\.inc|\.done|_mce|_hyb|PHASE_\*|EXAMPLE_\*\.json|<name>|<label>|<TAG>|X|/100|\*100|"tool": "optcontrol"|echo .*)$')
txt = open(os.path.join(A, 'README.md'), encoding='utf-8').read()
bad = []
for tok in re.findall(r'`([^`]+)`', txt):
    t = tok.strip(); first = t.split()[0] if t.split() else t
    if first in ('zsh', 'python3', 'run') or first.startswith('$AUSPAC_MATLAB') or first.startswith('BATTERY_CHECK_ONLY') or first.startswith('BATTERY_TIER='):
        words = [w for w in t.split() if '/' in w or w.endswith(('.m', '.py', '.sh', '.json'))]
        for w in words:
            w = w.strip('"\'()'); w = re.sub(r"^run\('|'\)$", '', w)
            if w.startswith('auspac/scenario/specs/') and 'EXAMPLE' in w: continue
            if not (os.path.exists(os.path.join(ROOT, w)) or os.path.exists(os.path.join(A, w)) or os.path.basename(w) in basenames): bad.append(tok)
        continue
    if ENV.match(t) or CHECK.match(t) or t in names or t in DYNARE or t in SHELLFN: continue
    if '<block>' in t and os.path.isdir(os.path.join(A, t.split('<block>')[0].rstrip('/'))): continue
    p = t.split('/')[0] if False else t
    cand = re.sub(r'<[^>]+>', 'X', t)
    if os.path.exists(os.path.join(ROOT, t)) or os.path.exists(os.path.join(A, t)) or os.path.basename(t) in basenames: continue
    if any(ch in t for ch in '<*') and (os.path.exists(os.path.join(A, os.path.dirname(t))) or os.path.exists(os.path.join(ROOT, os.path.dirname(t)))): continue
    if t.startswith(('AU_', 'au_', 'res_', 'h_pac_')) and any(n.startswith(t.rstrip('*')) for n in names): continue
    bad.append(tok)
for b in bad[:12]: print('  unknown name in auspac/README.md: `' + b + '`')
print(f'CHECK README-NAMES: {"PASS" if not bad else "FAIL"} -- {len(re.findall(r"`([^`]+)`", txt))} backticked name(s) in the manual, {len(bad)} unknown')
sys.exit(1 if bad else 0)

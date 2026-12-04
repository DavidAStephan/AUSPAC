#!/usr/bin/env python3
"""bv3_editlib.py -- the shared edit machinery of row BV3's workspace edit scripts (bv3_edit_*.py) and of the landing script apply_BV3.py.
Not run on its own. Every edit: the target tree is named explicitly (no __file__-resolved paths); every anchor is a LITERAL asserted exactly once
(prices.mod's placeholder is the spec's one regex, asserted exactly once); a file that already carries the row's marker is refused (idempotence);
all anchors of a file are replaced in memory and the file is written once, so a failed assertion leaves it untouched.
The candidate value is read from the candidates file bv3_natives.py --p2 wrote (never typed, never from the spec); a run that is not OWED is refused.
"""
import json, os, re, sys

REPO = os.path.realpath('/Users/davidstephan/Documents/AUSPAC')
WS_MARK = 'BV3 READ (workspace only)'
LIVE_MARK = 'ROW BV3'


def die(msg):
    print(f'BV3 EDIT: STOP -- {msg}')
    sys.exit(2)


def workspace(path):
    r = os.path.realpath(path)
    if r == REPO or r.startswith(REPO + os.sep):
        die(f'{path} is inside the repository; a workspace edit script edits a workspace only (the landing uses apply_BV3.py)')
    if not os.path.isdir(os.path.join(r, 'auspac', 'blocks')):
        die(f'{path} has no auspac/blocks/: not a workspace root')
    return r


def candidate(cfile, run):
    t = open(cfile, encoding='utf-8').read()
    if 'BV3 CANDIDATES: DONE' not in t:
        die(f'{cfile} has no "BV3 CANDIDATES: DONE" token')
    rows = [[x.strip() for x in l.split('|')] for l in t.splitlines() if l.startswith('CANDIDATE |')]
    rows = [f for f in rows if f[2] == run]
    if len(rows) != 1:
        die(f'{cfile} has {len(rows)} CANDIDATE line(s) for run {run} (expected 1)')
    f = rows[0]
    if f[3] != 'OWED':
        die(f'run {run} is "{f[3]}" in {cfile}, not OWED: {f[6] if len(f) > 6 else ""}')
    kv = {}
    for item in f[5].split():
        k, v = item.split('=')
        kv[k] = float(v)
    print(f'BV3 EDIT: run {run} ({f[1]}, {f[4]}) from {cfile}: ' + ', '.join(f'{k} = {v:.10g}' for k, v in kv.items()))
    return kv


def fmt(v):
    s = f'{v:.10g}'
    assert float(s) == float(f'{v:.10g}')
    return s


def edit_file(path, pairs, mark, regex_pairs=()):
    """pairs: [(old literal, new)]; regex_pairs: [(pattern, new)] -- each asserted exactly once; refused when the file carries `mark`."""
    t = open(path, encoding='utf-8').read()
    if mark in t:
        die(f'{path} already carries "{mark}": refused (idempotence; re-sync the workspace first)')
    for old, new in pairs:
        n = t.count(old)
        if n != 1:
            die(f'{path}: anchor found {n}x (expected 1): {old[:100]}')
        t = t.replace(old, new)
    for pat, new in regex_pairs:
        n = len(re.findall(pat, t))
        if n != 1:
            die(f'{path}: regex {pat} matched {n}x (expected 1)')
        t = re.sub(pat, lambda m: new, t)
    if mark not in t:
        die(f'{path}: the edit carries no "{mark}" marker (a builder error)')
    with open(path, 'w', encoding='utf-8') as fh:
        fh.write(t)
    print(f'BV3 EDIT: {path}: {len(pairs) + len(regex_pairs)} anchor(s) replaced, each exactly once')


def ported(root, name):
    PJ = json.load(open(os.path.join(root, 'auspac', 'ported', 'model_object.json'), encoding='utf-8'))
    v = [p['value'] for p in PJ['param'] if p['name'] == name]
    if len(v) != 1:
        die(f'{name} is in the ported object {len(v)}x')
    return float(v[0])


# ---------------------------------------------------------------- the per-host edits (root = a workspace or, for apply_BV3.py, the repo)
def edit_binv(root, v, mark):
    s = fmt(v); f = os.path.join(root, 'auspac', 'blocks', 'business_inv.m')
    edit_file(f, [("set_param_value('au_ecm_pac_binv', 0.07);", f"% {mark}: au_ecm_pac_binv at its form K value {s} (row BV3, programme OB)\nset_param_value('au_ecm_pac_binv', {s});"),
                  ("port_ok = abs(pval('au_ecm_pac_binv') - 0.07) < 1e-12", f"port_ok = abs(pval('au_ecm_pac_binv') - {s}) < 1e-12")], mark)


def edit_pq(root, v, mark, live=False):
    s = fmt(v); th = ported(root, 'theta_rer'); b0 = ported(root, 'b0_pQ'); rer = th * v / b0; rs = f'{rer:.15g}'
    print(f'BV3 EDIT: au_pq_rer = theta_rer {th:.10g} x {s} / b0_pQ {b0:.10g} = {rs} (computed, not typed)')
    f = os.path.join(root, 'auspac', 'blocks', 'prices.m'); fm = os.path.join(root, 'auspac', 'blocks', 'prices.mod')
    pairs = [("'au_ecm_pac_pq', 0.05, ...", f"'au_ecm_pac_pq', {s}, ...   {mark}: the form K value (row BV3, programme OB)")]
    if live:   # the landing keeps the control's literal half, at the new value; the workspace read drops it (the D12 pattern)
        pairs += [("&& abs(port_new.au_pq_rer - 0.0013) < 1e-6", f"&& abs(port_new.au_pq_rer - {rer:.6g}) < 1e-6"),
                  ("want theta_rer x au_ecm_pac_pq / b0_pQ = 0.0013 (0.0067 x 0.05 / 0.2577)", f"want theta_rer x au_ecm_pac_pq / b0_pQ = {rer:.6g} ({th:.4g} x {s} / {b0:.4g})")]
    else:
        pairs += [("&& abs(port_new.au_pq_rer - 0.0013) < 1e-6", "")]
    edit_file(f, pairs, mark)
    edit_file(fm, [], mark, [(r'(?m)^au_pq_rer\s*=\s*0\.0013;', f'au_pq_rer = {rs};   // {mark}: theta_rer x au_ecm_pac_pq / b0_pQ at the form K speed {s}')])


def edit_cons(root, v, mark):
    s = fmt(v); f = os.path.join(root, 'auspac', 'blocks', 'consumption.m')
    edit_file(f, [("calib_ec_consumption = 0.12;", f"% {mark}: the consumption speed at its form K value {s} (row BV3, programme OB)\ncalib_ec_consumption = {s};")], mark)


def edit_ih(root, v, mark):
    s = fmt(v); f = os.path.join(root, 'auspac', 'blocks', 'dwelling.m')
    edit_file(f, [("iht_ec = 0.15; iht_how = ", f"% {mark}: the dwelling speed at its with-trend form K value {s} (row BV3, programme OB; R466's test)\niht_ec = {s}; iht_how = ")], mark)


def edit_hours_k(root, v, mark):
    if not (0 < v < 1):
        die(f'hours speed {v} outside (0,1)')
    s = fmt(v); f = os.path.join(root, 'auspac', 'blocks', 'employment.m')
    edit_file(f, [("if isempty(lk_env), lk_env = '0.30'; end", f"if isempty(lk_env), lk_env = '{s}'; end   % {mark}: the hours speed at its form K value (row BV3), lags held")], mark)


def edit_hours_set(root, ec, l1, dy, mark):
    if not (0 < ec < 1):
        die(f'hours speed {ec} outside (0,1)')
    f = os.path.join(root, 'auspac', 'blocks', 'employment.m')
    edit_file(f, [("L1_carried = L1_live; L1_live = 0.40;", f"% {mark}: the hours FORM S set (row BV3; reopens R379)\nL1_carried = L1_live; L1_live = {fmt(l1)};"),
                  ("HOLD_DY = 0.2313605526606332", f"HOLD_DY = {fmt(dy)}"),
                  ("if isempty(lk_env), lk_env = '0.30'; end", f"if isempty(lk_env), lk_env = '{fmt(ec)}'; end")], mark)

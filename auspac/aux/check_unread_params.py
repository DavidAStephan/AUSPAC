#!/usr/bin/env python3
"""check_unread_params.py -- CHECK UP (row RV0.5, 2026-10-27, register §1.-1049): NON-ZERO PARAMETERS THAT NO EQUATION READS.

WHY. The 2026-10-27 review found `au_w_o_drift` and `au_w_o_ar_L1` declared and valued in consumption_joint.mod and read by no
equation: wages.m's cherrypick emits two laws for AU_W_O and the joint keeps one, so the second law's two coefficients ship inert.
Check J ratchets the parameters that are exactly ZERO; Check X the zero-loaded states; nothing looked at a NON-ZERO parameter that
nothing reads -- the "built, then unread" twin of CLAUDE.md's "built, then multiplied by zero".

WHAT. The set U = {p in the compiled object's parameters : value != 0 and p appears in no `model; ... end;` block of the three
generated models (R0 consumption_joint.mod, consumption_joint_mce.mod, consumption_joint_hyb.mod)}. A parameter read only inside
another parameter's assignment counts as unread (it reaches no equation). U is RATCHETED against auspac/aux/unread_params_pin.txt:
  S1  every member of U is in the pin            (a NEW unread parameter fails: justify it in the pin, with its register entry, or wire/delete it)
  S2  a pin member no longer in U is reported    (shrink: run --repin to record it; never a failure)
USAGE  python3 auspac/aux/check_unread_params.py [--repin] [--selftest]
"""
import json, os, re, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
OBJ = os.path.join(ROOT, 'auspac/aux/auspac_model_object.json')
MODS = ['auspac/model/consumption_joint.mod', 'auspac/model/consumption_joint_mce.mod', 'auspac/model/consumption_joint_hyb.mod']
PIN = os.path.join(ROOT, 'auspac/aux/unread_params_pin.txt')
TOK = re.compile(r'[A-Za-z_][A-Za-z0-9_]*')


def model_tokens(text):
    toks = set()
    for m in re.finditer(r'(?ms)^\s*model\b[^;]*;(.*?)^\s*end\s*;', text):
        body = re.sub(r'//[^\n]*', '', m.group(1))
        body = re.sub(r'(?m)^\s*\[[^\]]*\]\s*$', '', body)          # equation tags
        toks |= set(TOK.findall(body))
    return toks


def unread(params, toks):
    return sorted(p['name'] for p in params if p['value'] not in (0, 0.0) and p['name'] not in toks)


def read_pin():
    if not os.path.isfile(PIN): return {}
    d = {}
    for l in open(PIN, encoding='utf-8'):
        l = l.rstrip('\n')
        if not l or l.startswith('#'): continue
        name, _, why = l.partition('|'); d[name.strip()] = why.strip()
    return d


def selftest():
    params = [{'name': 'a', 'value': 1.0}, {'name': 'b', 'value': 0}, {'name': 'c', 'value': 2.0}]
    txt = "parameters a b c;\nmodel;\n[name='x']\n x = a*y; // c in a comment\nend;\n"
    u = unread(params, model_tokens(txt))
    assert u == ['c'], u
    print('CHECK UP selftest: PASS (a read, b zero, c unread -- comment and tag lines ignored)')


def main():
    if '--selftest' in sys.argv: selftest(); return 0
    obj = json.load(open(OBJ, encoding='utf-8'))
    import subprocess
    live = subprocess.run(['git', 'hash-object', MODS[0]], capture_output=True, text=True, cwd=ROOT).stdout.strip()
    if obj['stamp']['mod_sha1'] != live:
        print(f'CHECK UP: NOT MEASURED -- the model object is stale ({obj["stamp"]["mod_sha1"][:12]} vs the live {live[:12]}); re-export it'); return 2
    toks = set()
    for m in MODS:
        p = os.path.join(ROOT, m)
        if os.path.isfile(p): toks |= model_tokens(open(p, encoding='utf-8').read())
    U = unread(obj['param'], toks)
    pin = read_pin()
    if '--repin' in sys.argv:
        with open(PIN, 'w', encoding='utf-8') as f:
            f.write('# PIN-CLASS: ADJUDICATED\n# PIN-CLASS-WHY: a name set with a written reason per name; no run writes a value\n')
            f.write('# unread_params_pin.txt -- Check UP (check_unread_params.py). One line per NON-ZERO parameter that no equation of the\n'
                    '# three generated models reads: name | why it is allowed (register entry). A new member fails the guard until a line is\n'
                    '# written for it here (or the parameter is wired or deleted). Written by --repin; keep the reasons when re-pinning.\n')
            for u in U: f.write(f"{u} | {pin.get(u, 'OPEN: unread at pinning (RV0.5, §1.-1049) -- wire it or delete it')}\n")
        print(f'CHECK UP: re-pinned {len(U)} unread non-zero parameter(s) -> {os.path.relpath(PIN, ROOT)}'); return 0
    new = [u for u in U if u not in pin]; gone = [p for p in pin if p not in U]
    for g in gone: print(f'  shrink: {g} is now read or zero -- run --repin to record it')
    if new:
        for n in new: print(f'  ! S1 NEW unread non-zero parameter: {n}')
        print(f'CHECK UP: FAIL -- {len(new)} new unread parameter(s); {len(U)} unread in all (model {obj["stamp"]["mod_sha1"][:12]})'); return 1
    print(f'CHECK UP: PASS -- {len(U)} unread non-zero parameter(s), all pinned ({sum(v.startswith("OPEN") for v in pin.values())} OPEN); '
          f'model {obj["stamp"]["mod_sha1"][:12]}')
    return 0


if __name__ == '__main__':
    sys.exit(main())

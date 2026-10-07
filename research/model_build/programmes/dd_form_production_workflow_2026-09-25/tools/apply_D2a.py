#!/usr/bin/env python3
"""apply_D2a.py -- ROW D.2a (the cutover, part 1; the principal's approval, register §1.-614). FOR THE PRINCIPAL TO RUN:
the auto-mode permission check reserves edits to the repository's model-state tool for the principal's own hand.

What it does to dynare/aux/model_facts.py (nothing else):
  * DEFAULT source becomes the dd-form MODEL OF RECORD: auspac/aux/auspac_model_object.json, freshness-checked against the git
    blob hash of auspac/model/consumption_joint.mod, assignment sites read from that joint model.
  * `--prod` queries the FEATURE REFERENCE dynare/au_pac.mod exactly as before.
  * A name missing from the dd-form model that exists in au_pac.mod gets an explicit "rerun with --prod" note -- never a silent
    answer from the other model.
Then it runs its own checks: --check on both models, one dd-form name, one production name.

Usage (repo root):  python3 research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools/apply_D2a.py
"""
import os, subprocess, sys
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', '..'))
p = os.path.join(REPO, 'dynare', 'aux', 'model_facts.py')
s = open(p, encoding='utf-8').read()
if 'D.2a' in s:
    sys.exit('apply_D2a: model_facts.py already carries D.2a')


def rep(a, b):
    global s
    if s.count(a) != 1:
        sys.exit('apply_D2a: anchor not found exactly once: %r' % a[:70])
    s = s.replace(a, b)


rep('''SOURCE
------
`dynare/aux/model_object.json`, produced by `dynare/paper/export_model_object.m`.''',
    '''SOURCE -- ⚖ THE CUTOVER (row D.2a, register §1.-614, 2026-09-26)
------
DEFAULT: the dd-form MODEL OF RECORD -- `auspac/aux/auspac_model_object.json`, produced by
`auspac/aux/export_auspac_model_object.m` (the battery's export leg), freshness-checked against the git blob
hash of `auspac/model/consumption_joint.mod`, assignment sites read from that joint model.
`--prod`: the FEATURE REFERENCE `dynare/au_pac.mod` (the ll production model until 2026-09-26), exactly as
before -- `dynare/aux/model_object.json`, produced by `dynare/paper/export_model_object.m`.''')
rep('''JSON_PATH = os.path.join(HERE, "model_object.json")
MOD_PATH = os.path.join(REPO, "dynare", "au_pac.mod")
''', '''# ⚖ D.2a: two models, one selected per call (never mixed). DEFAULT = the dd-form model of record.
MODELS = {
    "dd":   {"json": os.path.join(REPO, "auspac", "aux", "auspac_model_object.json"),
             "mod": os.path.join(REPO, "auspac", "model", "consumption_joint.mod"),
             "label": "consumption_joint.mod (dd-form, model of record)",
             "regen": "the battery's export leg: matlab -batch \\"addpath('auspac/aux'); export_auspac_model_object\\""},
    "prod": {"json": os.path.join(HERE, "model_object.json"),
             "mod": os.path.join(REPO, "dynare", "au_pac.mod"),
             "label": "au_pac.mod (feature reference)",
             "regen": "matlab -batch \\"addpath('dynare/paper'); export_model_object\\""},
}
SEL = "prod" if "--prod" in sys.argv else "dd"
JSON_PATH = MODELS[SEL]["json"]
MOD_PATH = MODELS[SEL]["mod"]
''')
rep('''REGEN_HINT = 'matlab -batch "addpath(\\'dynare\\'); export_model_object"'
''', '''REGEN_HINT = MODELS[SEL]["regen"]
''')
rep('''            out.append(f"  assigned    dynare/au_pac.mod:{n}")''',
    '''            out.append(f"  assigned    {os.path.relpath(MOD_PATH, REPO)}:{n}")''')
rep('''    out.append(f"  referenced  {refs} further live-code line(s) in au_pac.mod")''',
    '''    out.append(f"  referenced  {refs} further live-code line(s) in {os.path.basename(MOD_PATH)}")
    if SEL == "dd":
        out.append(f"  model       {MODELS[SEL]['label']}")''')
rep('''    ap.add_argument("--allow-stale", action="store_true",''',
    '''    ap.add_argument("--prod", action="store_true",
                    help="query the FEATURE REFERENCE dynare/au_pac.mod instead of the dd-form model of record (D.2a)")
    ap.add_argument("--allow-stale", action="store_true",''')
rep('''        near = suggest(name, idx)
        if near:
            print(f"  did you mean: {', '.join(near)}", file=sys.stderr)''',
    '''        near = suggest(name, idx)
        if near:
            print(f"  did you mean: {', '.join(near)}", file=sys.stderr)
        if SEL == "dd":   # ⚖ D.2a: say where else it lives -- never answer from the other model silently
            try:
                other = {q["name"] for q in json.load(open(MODELS["prod"]["json"])).get("param", [])}
                if name in other:
                    print(f"  {YEL}note: {name} is a name in the FEATURE REFERENCE au_pac.mod -- rerun with --prod{RST}",
                          file=sys.stderr)
            except (OSError, ValueError):
                pass''')
rep('''    msg = (f"{RED}model_facts: model_object.json is STALE.{RST}\\n"
           f"  stamped au_pac.mod : {stamped}\\n"''',
    '''    msg = (f"{RED}model_facts: {os.path.basename(JSON_PATH)} is STALE.{RST}\\n"
           f"  stamped {os.path.basename(MOD_PATH)} : {stamped}\\n"''')
open(p, 'w', encoding='utf-8').write(s)
print('apply_D2a: model_facts.py patched; self-checks:')
mf = [sys.executable, p]
for args, want in (([ '--check'], 0), (['--prod', '--check'], 0), (['au_w_pac_L1'], 0), (['--prod', 'kappa_w'], 0), (['kappa_w'], 1)):
    r = subprocess.run(mf + args, capture_output=True, text=True, cwd=REPO)
    ok = r.returncode == want
    print('  %s  model_facts %-22s exit %d (want %d)%s' % ('PASS' if ok else 'FAIL', ' '.join(args), r.returncode, want,
          '' if ok else '\n' + r.stdout + r.stderr))

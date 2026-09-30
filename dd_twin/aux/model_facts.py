#!/usr/bin/env python3
"""model_facts.py -- the authoritative lookup for MODEL STATE.

WHY THIS EXISTS
---------------
AUSPAC's dominant failure mode is staleness, and its dominant *vector* is that reading
prose has always been cheaper than querying the model. A 2026-08-01 measurement found
928 of 3036 parameter-value claims in `research/` and `documentation/` disagreeing with
the live model -- not because 928 are wrong (many are legitimate historical records) but
because nothing in the text distinguishes a record from rot.

This script makes querying the model the cheap path. It answers, for any name in the
model: what kind of object it is, its compiled value, where it is assigned, and how
widely it is referenced -- from the COMPILED model object, never from prose.

TRUTH TAXONOMY (see CLAUDE.md "Where truth lives"):
  * MODEL STATE     -> this script. Prose is NEVER authoritative.
  * MEASUREMENTS    -> the estimator artefact a claim cites.
  * RULINGS         -> `research/open project issues.md`. Prose IS authoritative.

SOURCE -- ⚖ THE CUTOVER (row D.2a, register §1.-614, 2026-09-26)
------
DEFAULT: the dd-form MODEL OF RECORD -- `dd_twin/aux/twin_model_object.json`, produced by
`dd_twin/aux/export_twin_model_object.m` (the battery's export leg), freshness-checked against the git blob
hash of `dd_twin/model/consumption_joint.mod`, assignment sites read from that joint model.
`--prod`: the FEATURE REFERENCE `archive/au_pac.mod` (the ll production model until 2026-09-26), exactly as
before -- `dd_twin/ported/model_object.json`, produced by `archive/paper/export_model_object.m`. That
exporter re-executes the generated `archive/+au_pac/driver.m` up to (not including) its
`stoch_simul` call, so it does NOT compile, does NOT solve, and does NOT touch the shared
`archive/au_pac/` directory -- it is therefore safe to run alongside anything, and is
exempt from the "never run gates concurrently" hazard.

FRESHNESS IS ENFORCED, NOT ADVISORY
-----------------------------------
The JSON carries the git blob hash of the `au_pac.mod` it was built from. If that no
longer matches the working-tree `au_pac.mod`, this script REFUSES to answer rather than
serve a stale value -- which is the entire point. Regenerate with:

    matlab -batch "addpath('archive/paper'); export_model_object"

USAGE
-----
    python3 dd_twin/aux/model_facts.py kappa_w          # one name
    python3 dd_twin/aux/model_facts.py kappa_w rho_s    # several
    python3 dd_twin/aux/model_facts.py --like alpha_s   # substring search
    python3 dd_twin/aux/model_facts.py --check          # freshness only (exit 0/2)
    python3 dd_twin/aux/model_facts.py --stamp          # front-matter for a new doc
    python3 dd_twin/aux/model_facts.py --json kappa_w   # machine-readable
    python3 dd_twin/aux/model_facts.py --value kappa_w  # bare value, for scripts

Exit codes: 0 ok / 1 name not found / 2 model_object.json stale or missing.
"""
import argparse
import json
import os
import re
import subprocess
import sys
from datetime import date

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
# ⚖ D.2a: two models, one selected per call (never mixed). DEFAULT = the dd-form model of record.
MODELS = {
    "dd":   {"json": os.path.join(REPO, "dd_twin", "aux", "twin_model_object.json"),
             "mod": os.path.join(REPO, "dd_twin", "model", "consumption_joint.mod"),
             "label": "consumption_joint.mod (dd-form, model of record)",
             "regen": "the battery's export leg: matlab -batch \"addpath('dd_twin/aux'); export_twin_model_object\""},
    "prod": {"json": os.path.join(REPO, "dd_twin", "ported", "model_object.json"),
             "mod": os.path.join(REPO, "archive", "au_pac.mod"),
             "label": "au_pac.mod (feature reference)",
             "regen": "matlab -batch \"addpath('archive/paper'); export_model_object\""},
}
# An IMPORTING guard pins its model with MODEL_FACTS_MODEL (it must not inherit the CLI default): Checks G and the weight-closure
# check judge au_pac.mod's prose and set it to "prod" before importing (D.2b: they stay on the feature reference until RDP1).
SEL = "prod" if ("--prod" in sys.argv or os.environ.get("MODEL_FACTS_MODEL") == "prod") else "dd"
JSON_PATH = MODELS[SEL]["json"]
MOD_PATH = MODELS[SEL]["mod"]

GREEN, RED, YEL, DIM, RST = "\033[32m", "\033[31m", "\033[33m", "\033[2m", "\033[0m"
if not sys.stdout.isatty():
    GREEN = RED = YEL = DIM = RST = ""

REGEN_HINT = MODELS[SEL]["regen"]


# --------------------------------------------------------------------------- load


def load_model():
    """Return the parsed model object, or exit 2 with a usable message."""
    if not os.path.isfile(JSON_PATH):
        print(f"{RED}model_facts: {JSON_PATH} not found.{RST}", file=sys.stderr)
        print(f"  Generate it:  {REGEN_HINT}", file=sys.stderr)
        sys.exit(2)
    with open(JSON_PATH) as fh:
        return json.load(fh)


def live_mod_sha1():
    """git blob hash of the working-tree au_pac.mod (None if git/file unavailable)."""
    try:
        out = subprocess.run(["git", "hash-object", MOD_PATH],
                             capture_output=True, text=True, cwd=REPO, timeout=20)
        return out.stdout.strip() or None
    except (OSError, subprocess.SubprocessError):
        return None


def freshness(model):
    """(is_fresh, live_sha, stamped_sha). is_fresh is None when it cannot be determined."""
    stamped = (model.get("stamp") or {}).get("mod_sha1")
    live = live_mod_sha1()
    if not stamped or not live:
        return None, live, stamped
    return (stamped == live), live, stamped


def require_fresh(model, allow_stale=False):
    fresh, live, stamped = freshness(model)
    if fresh is True:
        return
    if fresh is None:
        print(f"{YEL}model_facts: WARN could not verify freshness "
              f"(git or au_pac.mod unavailable); answering anyway.{RST}", file=sys.stderr)
        return
    msg = (f"{RED}model_facts: {os.path.basename(JSON_PATH)} is STALE.{RST}\n"
           f"  stamped {os.path.basename(MOD_PATH)} : {stamped}\n"
           f"  working tree       : {live}\n"
           f"  Regenerate:  {REGEN_HINT}")
    if allow_stale:
        print(msg + f"\n{YEL}  --allow-stale given; answering from the stale object.{RST}",
              file=sys.stderr)
        return
    print(msg, file=sys.stderr)
    print("  Refusing to answer from a stale model object. Use --allow-stale to override.",
          file=sys.stderr)
    sys.exit(2)


# --------------------------------------------------------------------------- index


def build_index(model):
    """name -> dict(kind, value, i). Parameters win on the (rare) name collision."""
    idx = {}
    for e in model.get("exo", []):
        idx[e["name"]] = {"kind": "exogenous shock", "value": None, "i": e.get("i")}
    for e in model.get("endo", []):
        idx[e["name"]] = {
            "kind": "auxiliary variable" if e.get("aux") else "endogenous variable",
            "value": None, "i": e.get("i")}
    for p in model.get("param", []):
        idx[p["name"]] = {"kind": "parameter", "value": p.get("value"), "i": p.get("i")}
    return idx


def read_mod():
    try:
        with open(MOD_PATH) as fh:
            return fh.read().splitlines()
    except OSError:
        return []


def strip_comment(line):
    for mark in ("//", "%"):
        i = line.find(mark)
        if i != -1:
            line = line[:i]
    return line


def mod_sites(lines, name):
    """(assignments, refs) -- assignment sites as (lineno, text); refs = live-code mentions."""
    assign_re = re.compile(r"^\s*" + re.escape(name) + r"\s*=")
    word_re = re.compile(r"(?<![A-Za-z0-9_])" + re.escape(name) + r"(?![A-Za-z0-9_])")
    assignments, refs = [], 0
    for n, raw in enumerate(lines, 1):
        code = strip_comment(raw)
        if assign_re.match(code):
            assignments.append((n, raw.rstrip()))
        elif word_re.search(code):
            refs += 1
    return assignments, refs


# --------------------------------------------------------------------------- report


def truncate(text, width=118):
    text = text.strip()
    return text if len(text) <= width else text[: width - 1] + "…"


def describe(name, info, model, lines, as_json=False):
    assignments, refs = mod_sites(lines, name)
    stamp = model.get("stamp", {})
    counts = model.get("counts", {})
    flags = stamp.get("flags", {})

    if as_json:
        return {
            "name": name,
            "kind": info["kind"],
            "value": info["value"],
            "index": info["i"],
            "assignments": [{"line": n, "text": t.strip()} for n, t in assignments],
            "other_references": refs,
            "flags": flags,
            "mod_sha1": stamp.get("mod_sha1"),
        }

    out = [f"{GREEN}{name}{RST}  {DIM}{info['kind']}  #{info['i']}{RST}"]
    if info["kind"] == "parameter":
        out.append(f"  value       {info['value']!r}   {DIM}(compiled){RST}")
    if assignments:
        for n, text in assignments:
            out.append(f"  assigned    {os.path.relpath(MOD_PATH, REPO)}:{n}")
            out.append(f"              {DIM}{truncate(text)}{RST}")
        if info["kind"] == "parameter" and len(assignments) > 1:
            out.append(f"  {YEL}note        {len(assignments)} assignments; "
                       f"Dynare semantics = last one wins{RST}")
    else:
        out.append(f"  assigned    {DIM}no `{name} = ...` line "
                   f"(declared-only, or set elsewhere){RST}")
    out.append(f"  referenced  {refs} further live-code line(s) in {os.path.basename(MOD_PATH)}")
    if SEL == "dd":
        out.append(f"  model       {MODELS[SEL]['label']}")
    out.append(f"  build       REGIME={flags.get('REGIME')} "
               f"BEVERIDGE={flags.get('BEVERIDGE')} COMFX={flags.get('COMFX')} "
               f"OPS={flags.get('OPS')}   "
               f"{DIM}{counts.get('endo')} endo / {counts.get('exo')} exo / "
               f"{counts.get('param')} param{RST}")
    return "\n".join(out)


def suggest(name, idx, limit=8):
    low = name.lower()
    near = [k for k in idx if low in k.lower()]
    if not near:
        near = [k for k in idx if k.lower().startswith(low[:4])]
    return sorted(near)[:limit]


# --------------------------------------------------------------------------- modes


def do_check(model):
    fresh, live, stamped = freshness(model)
    stamp = model.get("stamp", {})
    if fresh is True:
        print(f"{GREEN}model_facts: FRESH{RST}  mod_sha1={stamped}  "
              f"generated={stamp.get('generated')}  head={stamp.get('repo_head', '')[:7]}")
        return 0
    if fresh is None:
        print(f"{YEL}model_facts: freshness UNDETERMINED (git or au_pac.mod unavailable){RST}")
        return 2
    print(f"{RED}model_facts: STALE{RST}")
    print(f"  stamped au_pac.mod : {stamped}")
    print(f"  working tree       : {live}")
    print(f"  Regenerate:  {REGEN_HINT}")
    return 2


def do_stamp(model):
    """Front matter for a new research document (see CLAUDE.md 'Where truth lives')."""
    stamp = model.get("stamp", {})
    flags = stamp.get("flags", {})
    fresh, live, _ = freshness(model)
    sha = live if fresh is False else stamp.get("mod_sha1")
    flag_txt = " ".join(f"{k}={v}" for k, v in flags.items())
    print(f"<!-- model-sha1: {sha} | repo-head: {stamp.get('repo_head', '')[:7]} "
          f"| flags: {flag_txt} | written: {date.today().isoformat()} -->")
    if fresh is False:
        print(f"{YEL}# NB stamped with the WORKING-TREE hash; model_object.json is stale "
              f"({REGEN_HINT}){RST}", file=sys.stderr)
    return 0


def do_like(pattern, idx, model, lines):
    low = pattern.lower()
    hits = sorted(k for k in idx if low in k.lower())
    if not hits:
        print(f"no name in the model contains {pattern!r}")
        return 1
    print(f"{len(hits)} match(es) for {pattern!r}:\n")
    for name in hits:
        info = idx[name]
        val = "" if info["value"] is None else f" = {info['value']!r}"
        print(f"  {name:<28s} {DIM}{info['kind']}{RST}{val}")
    print(f"\n{DIM}Full detail:  python3 dd_twin/aux/model_facts.py <name>{RST}")
    return 0


# --------------------------------------------------------------------------- main


def main(argv=None):
    ap = argparse.ArgumentParser(
        prog="model_facts.py",
        description="Authoritative lookup for AUSPAC model state (parameters, variables, "
                    "shocks) from the compiled model object. Prose is never authoritative.")
    ap.add_argument("names", nargs="*", help="model names to look up")
    ap.add_argument("--like", metavar="SUBSTR", help="list every name containing SUBSTR")
    ap.add_argument("--check", action="store_true",
                    help="verify model_object.json is fresh; exit 2 if not")
    ap.add_argument("--stamp", action="store_true",
                    help="print model-sha1 front matter for a new research document")
    ap.add_argument("--json", action="store_true", help="machine-readable output")
    ap.add_argument("--value", action="store_true",
                    help="print only the value (scripting; single name)")
    ap.add_argument("--prod", action="store_true",
                    help="query the FEATURE REFERENCE archive/au_pac.mod instead of the dd-form model of record (D.2a)")
    ap.add_argument("--allow-stale", action="store_true",
                    help="answer even if model_object.json is stale (discouraged)")
    args = ap.parse_args(argv)

    model = load_model()

    if args.check:
        return do_check(model)
    if args.stamp:
        return do_stamp(model)

    require_fresh(model, allow_stale=args.allow_stale)
    idx = build_index(model)

    if args.like:
        return do_like(args.like, idx, model, read_mod())

    if not args.names:
        ap.print_help()
        return 0

    lines = read_mod()
    missing, payload = [], []
    for name in args.names:
        info = idx.get(name)
        if info is None:
            missing.append(name)
            continue
        if args.value:
            print(info["value"] if info["value"] is not None else "")
            continue
        payload.append(describe(name, info, model, lines, as_json=args.json))

    if args.json:
        print(json.dumps(payload, indent=2))
    elif not args.value:
        print("\n\n".join(p for p in payload if p))

    for name in missing:
        print(f"{RED}{name}: not a parameter, variable or shock in the compiled model.{RST}",
              file=sys.stderr)
        near = suggest(name, idx)
        if near:
            print(f"  did you mean: {', '.join(near)}", file=sys.stderr)
        if SEL == "dd":   # ⚖ D.2a: say where else it lives -- never answer from the other model silently
            try:
                other = {q["name"] for q in json.load(open(MODELS["prod"]["json"])).get("param", [])}
                if name in other:
                    print(f"  {YEL}note: {name} is a name in the FEATURE REFERENCE au_pac.mod -- rerun with --prod{RST}",
                          file=sys.stderr)
            except (OSError, ValueError):
                pass
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())

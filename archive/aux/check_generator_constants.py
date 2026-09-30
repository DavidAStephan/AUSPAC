#!/usr/bin/env python3
"""Check L -- hardcoded model constants in generator//figure scripts vs the compiled model.

WHY THIS EXISTS. Check K (2026-08-11, .githooks/pre-commit) closed one instance of a general
defect: a script under archive/ re-declares its own copy of an au_pac.mod parameter, and nothing
compares the two. Check K covers exactly four PV discount factors in build_pv_var.m because that
was the case in hand. A sweep the next day found the SAME class alive in a paper-figure generator:

    archive/paper/make_rdp_var_irfs.m carried lambda_pi_belief = 0.2531, rho_u_gap = 0.9123 and
    rho_g_belief = 0.8823 while the compiled model held 0.2578, 0.8261 and 0.7399.

That script generates var_irf_rate.pdf and var_irf_world.pdf, which are PUBLISHED figures in RDP
Section 3. Two published figures had been drawn from a belief companion that no longer existed.
Nothing in the battery could see it: the figures build, the paper compiles, and no gate reads a
figure. This check is the generalisation, so the next instance fails at commit rather than in print.

WHAT IT DOES. Scans archive/{aux,paper,diagnostics,gates} for bare `name = <number>;` statements
whose name is a parameter in the compiled model object, and compares values. Comments are stripped
first, so a value mentioned in prose is not judged.

WHAT IT DELIBERATELY DOES NOT DO. It does not flag a name that is merely mentioned, indexed, or
assigned from an expression -- only literal numeric assignment. And it carries an ALLOWLIST, for the
one legitimate case, documented at its site:

  * build_pv_var.m  w_qn_nm = 0.6043 -- a DIFFERENT OBJECT sharing the name: the PRE-CARVE market
    weight, w_qn_nm + w_qn_ag = 0.5830 + 0.0213 = 0.6043 exactly.

(A second entry for make_rdp_var_irfs.m's beta_u_belief was retired 2026-08-12 when that script was
rewritten to read the companion from the model and stopped hardcoding belief parameters entirely --
which took this check's inventory from 37 constants to 10.)

An allowlist entry must state the relationship, and the check VERIFIES the arithmetic where it can,
so an allowlisted entry cannot silently become a drift. That is the difference between an exemption
and a ratchet.

MATLAB-free. Reads archive/aux/model_object.json, so it inherits that object's freshness: run
export_model_object first if the model has moved.

Usage:  python3 archive/aux/check_generator_constants.py [--list]
Exit 0 = PASS, 1 = drift found, 2 = could not run.
"""
import json
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OBJ = os.path.join(REPO, "archive", "aux", "model_object.json")
ROOTS = ["archive/aux", "archive/paper", "archive/diagnostics", "archive/gates"]
TOL = 1e-9

# path-suffix, name -> (expected_value, relation). relation is verified where `derive` is given.
ALLOW = {
    ("aux/build_pv_var.m", "w_qn_nm"): dict(
        value=0.6043,
        why="PRE-CARVE market weight, a different object sharing the name",
        derive=lambda p: p["w_qn_nm"] + p["w_qn_ag"]),
    # RETIRED 2026-08-12: ("paper/make_rdp_var_irfs.m", "beta_u_belief") = 9.90, the au_pac native
    # 0.099 x an explicit 100x bridge. The entry is gone because the CONSTANT is gone --
    # make_rdp_var_irfs.m was rewritten to read the companion from the model via
    # get_companion_matrix and now hardcodes no belief parameters at all. A dead allowlist entry is
    # the same stale-artefact class this check exists to catch, so it is deleted rather than kept
    # "just in case".
}

ASSIGN = re.compile(r"(?<![\w.])([A-Za-z]\w*)\s*=\s*([-+]?\d+\.?\d*(?:[eE][-+]?\d+)?)\s*;")


def strip_comment(line):
    for mark in ("//", "%"):
        i = line.find(mark)
        if i != -1:
            line = line[:i]
    return line


def main():
    try:
        with open(OBJ) as f:
            obj = json.load(f)
    except OSError:
        print(f"check_generator_constants: cannot read {OBJ}; run export_model_object", file=sys.stderr)
        return 2
    params = {e["name"]: e["value"] for e in obj["param"]}

    drifts, allowed, agreed = [], [], 0
    for root in ROOTS:
        d = os.path.join(REPO, root)
        if not os.path.isdir(d):
            continue
        for fn in sorted(os.listdir(d)):
            if not fn.endswith((".m", ".py")):
                continue
            path = os.path.join(d, fn)
            rel = os.path.relpath(path, REPO)
            try:
                with open(path, errors="ignore") as f:
                    text = f.read()
            except OSError:
                continue
            for i, line in enumerate(text.split("\n"), 1):
                for m in ASSIGN.finditer(strip_comment(line)):
                    name, val = m.group(1), float(m.group(2))
                    if name not in params:
                        continue
                    key = next((k for k in ALLOW
                                if rel.endswith(k[0]) and k[1] == name), None)
                    if key is not None:
                        spec = ALLOW[key]
                        try:
                            expect = spec["derive"](params)
                        except (KeyError, TypeError):
                            expect = spec["value"]
                        ok = abs(val - expect) <= 1e-6 * max(1.0, abs(expect))
                        allowed.append((rel, i, name, val, expect, ok, spec["why"]))
                        continue
                    if abs(val - params[name]) <= TOL:
                        agreed += 1
                    else:
                        drifts.append((rel, i, name, val, params[name]))

    print(f"check_generator_constants (Check L): {agreed} in sync, "
          f"{len(allowed)} allowlisted, {len(drifts)} DRIFTED")

    bad_allow = [a for a in allowed if not a[5]]
    for rel, i, name, val, expect, ok, why in allowed:
        flag = "OK " if ok else "BROKEN"
        print(f"  [allow {flag}] {rel}:{i} {name} = {val} (expect {expect:.6g}) -- {why}")

    if drifts:
        print("\n=== DRIFT: a generator's hardcoded constant no longer matches the model ===")
        for rel, i, name, val, pv in drifts:
            print(f"  {rel}:{i}\n      {name} = {val}   but the compiled model has {pv}")
        print("\n  Fix: update the generator to the compiled value and REGENERATE anything it")
        print("  produces (figures, tables, literals). If the difference is deliberate, add an")
        print("  ALLOWLIST entry stating the relationship -- do not simply silence the check.")
    if bad_allow:
        print("\n=== ALLOWLIST BROKEN: a documented relationship no longer holds ===")
        for rel, i, name, val, expect, _, why in bad_allow:
            print(f"  {rel}:{i} {name} = {val}, but {why} implies {expect:.6g}")

    if drifts or bad_allow:
        return 1
    print("CHECK L: PASS")
    return 0


if __name__ == "__main__":
    if "--list" in sys.argv:
        print(__doc__)
    sys.exit(main())

#!/usr/bin/env python3
"""find_dead_names.py -- identify declared-but-unreferenced parameters / variables / shocks.

DELIBERATELY CONSERVATIVE. A name is reported dead ONLY if it appears nowhere except its own
declaration and its own assignment/initialisation. Any other textual occurrence -- including
inside a @#if branch that is currently switched OFF, inside another regime's code path, in
archive/aux/*.mod, or in any .m script -- keeps it alive.

That matters because Dynare's own "assigned but unused" report is computed for the ONE set of
preprocessor flags it was run under. A parameter that is dead at REGIME=0 BEVERIDGE=2 COMFX=0
may be load-bearing at REGIME=1 or COMFX=1. Text-level scanning is gate-independent, so it
cannot make that mistake; it errs toward keeping things.

Usage: python3 archive/aux/find_dead_names.py [--json OUT]
"""
import argparse
import json
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
rp = lambda *a: os.path.join(REPO, *a)
MOD = rp('archive', 'au_pac.mod')
MODEL_OBJ = rp('archive', 'aux', 'model_object.json')


def strip_comment(line):
    return line.split('//')[0]


def scan_sources():
    """Every file whose text could reference a model name."""
    out = []
    for base, _, files in os.walk(rp('archive')):
        if os.sep + 'au_pac' in base or os.sep + '+' in base:
            continue  # generated
        for f in files:
            if f.endswith(('.mod', '.m')):
                out.append(os.path.join(base, f))
    for base, _, files in os.walk(rp('data')):
        for f in files:
            if f.endswith('.m'):
                out.append(os.path.join(base, f))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--json')
    a = ap.parse_args()

    mo = json.load(open(MODEL_OBJ))
    names = {}
    for e in mo['endo']:
        if not e.get('aux'):
            names[e['name']] = 'endo'
    for e in mo['exo']:
        names[e['name']] = 'exo'
    for p in mo['param']:
        names[p['name']] = 'param'

    # A declaration block opens with var/varexo/parameters and runs until the terminating ';'.
    # Getting this wrong was the first bug here: matching only the keyword line treated every
    # CONTINUATION line of a multi-line block (e.g. a bare `gamma_reval` at au_pac.mod:643) as a
    # use, which hid genuinely dead names.
    DECL_OPEN = re.compile(r'^\s*(?:var|varexo|parameters)\b')
    # `name = <expr>;` with the name as sole LHS -- a calibration or steady-state init, not a use.
    ASSIGN = re.compile(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=')

    def scan_mod(path, uses):
        """Record real uses in a .mod file, skipping declaration blocks and self-assignments."""
        rel = os.path.relpath(path, REPO)
        in_decl = False
        for i, raw in enumerate(open(path, errors='ignore').read().splitlines(), 1):
            code = strip_comment(raw)
            if not code.strip():
                continue
            opened = bool(DECL_OPEN.match(code))
            if opened:
                in_decl = True
            if in_decl:
                if ';' in code:
                    in_decl = False
                continue                       # whole declaration block is not a use
            m = ASSIGN.match(code)
            lhs = m.group(1) if m else None
            for tok in set(re.findall(r'[A-Za-z_][A-Za-z0-9_]*', code)):
                if tok not in names:
                    continue
                if tok == lhs and code.count(tok) == 1:
                    continue                   # sole LHS of its own assignment
                uses[tok].append((rel, i))

    uses = {n: [] for n in names}
    scan_mod(MOD, uses)

    # Other .mod files get the SAME treatment -- a name merely declared and calibrated in
    # aux_business_inv_nm.mod is no more alive there than it is here (second bug: treating any
    # occurrence in another file as a use kept a_ib_CIT alive on its own declaration).
    others = [p for p in scan_sources() if os.path.abspath(p) != os.path.abspath(MOD)]
    for p in others:
        if p.endswith('.mod'):
            scan_mod(p, uses)
            continue
        # .m scripts: any textual occurrence counts -- they read/write params by name and we
        # cannot safely parse intent, so err toward keeping.
        try:
            txt = open(p, errors='ignore').read()
        except OSError:
            continue
        toks = set(re.findall(r'[A-Za-z_][A-Za-z0-9_]*', txt))
        rel = os.path.relpath(p, REPO)
        for n in names:
            if n in toks:
                uses[n].append((rel, 0))

    # A whole FAMILY of names can be referenced programmatically -- by regex or sprintf -- so no
    # individual name appears in any source. patch_hpac.m:37 matches '^(h_pac_\\w+)\\s*=' and
    # rewrites those assignments; regen_hpac + Tier-3 Leg A diff-check them every gate run. A
    # name-by-name text scan sees none of that and would report all 43 h_pac_* as dead. Deleting
    # them would silently destroy Leg A. So: if a prefix family is matched programmatically
    # anywhere, every member of that family is live.
    family_probe = re.compile(r'([A-Za-z_][A-Za-z0-9_]*_)\\?w\+|([A-Za-z_][A-Za-z0-9_]*_)%s')
    prog_families = set()
    for p in others:
        if not p.endswith(('.m', '.py', '.sh')):
            continue
        try:
            txt = open(p, errors='ignore').read()
        except OSError:
            continue
        for m in family_probe.finditer(txt):
            pref = m.group(1) or m.group(2)
            if pref and len(pref) > 3:
                prog_families.add(pref)

    def prog_referenced(n):
        return any(n.startswith(f) for f in prog_families)

    shielded = sorted(n for n in names if not uses[n] and prog_referenced(n))
    if shielded:
        pref = sorted({f for f in prog_families if any(n.startswith(f) for n in shielded)})
        print(f"  {len(shielded)} name(s) held LIVE by a programmatic family reference "
              f"({', '.join(pref)}*) -- not reported dead")

    dead = {n: k for n, k in names.items() if not uses[n] and not prog_referenced(n)}
    by_kind = {}
    for n, k in sorted(dead.items()):
        by_kind.setdefault(k, []).append(n)

    print(f"  scanned {len(names)} declared names against au_pac.mod + {len(others)} other sources")
    for k in ('param', 'endo', 'exo'):
        lst = by_kind.get(k, [])
        print(f"\n  {k.upper()}: {len(lst)} with no reference anywhere")
        for n in lst:
            val = ''
            if k == 'param':
                v = next((p.get('value') for p in mo['param'] if p['name'] == n), None)
                val = f" = {v}"
            print(f"    {n}{val}")

    if a.json:
        json.dump(by_kind, open(a.json, 'w'), indent=1)
        print(f"\n  wrote {a.json}")
    return 0


if __name__ == '__main__':
    sys.exit(main())

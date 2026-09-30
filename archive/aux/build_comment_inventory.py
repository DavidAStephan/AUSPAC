#!/usr/bin/env python3
"""build_comment_inventory.py -- Phase 0 of the au_pac.mod comment overhaul.

Emits one JSON record per model name (endo / exo / param) describing:
  * where it is DECLARED in au_pac.mod and whether that line is harvestable
    by make_appendix_tables.py's R5 (declaration) or P4 (assignment) rule
  * the comment it already carries, if any
  * the equations it appears in (context an author needs)
  * whether it is in the shrink-only undescribed ratchet

Read-only. Produces archive/aux/comment_inventory.json.

WHY THE R5/P4 REGEXES ARE COPIED HERE RATHER THAN IMPORTED
make_appendix_tables.py owns them; duplicating risks drift. So this script
asserts its copies against that file at run time and dies if they diverge.
"""
import json
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
rp = lambda *a: os.path.join(REPO, *a)

MOD = rp('archive', 'au_pac.mod')
MODEL_OBJ = rp('archive', 'aux', 'model_object.json')
BACKLOG = rp('documentation', 'rdp', '_inventory', 'undescribed_backlog.txt')
GEN = rp('archive', 'aux', 'make_appendix_tables.py')
OUT = rp('archive', 'aux', 'comment_inventory.json')

# Mirrors of make_appendix_tables.py R5 / P4. Verified against source below.
R5 = re.compile(
    r'^\s*(?:var|varexo|parameters)?\s*([A-Za-z_][A-Za-z0-9_]*)\s*(?:\([^)]*\))?\s*;?\s*,?\s*//\s*(.+?)\s*$')
P4 = re.compile(r'^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*[^;]*;\s*//\s*(.+?)\s*$')
# same shapes but WITHOUT a trailing comment -> the opportunity set
R5_BARE = re.compile(
    r'^\s*(?:var|varexo|parameters)?\s*([A-Za-z_][A-Za-z0-9_]*)\s*(?:\([^)]*\))?\s*;?\s*,?\s*$')
P4_BARE = re.compile(r'^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^;]*);\s*$')


def assert_regexes_match_generator():
    """Fail loudly if the generator's harvest rules have drifted from our mirrors."""
    src = open(GEN).read()
    for probe, label in ((r"(?:var|varexo|parameters)?\s*([A-Za-z_][A-Za-z0-9_]*)", 'R5'),
                         (r"^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*[^;]*;\s*//", 'P4')):
        if probe not in src:
            sys.exit(f"FATAL: {label} harvest rule not found verbatim in {GEN}.\n"
                     f"  The generator's regex changed; re-sync this script before trusting it.")


def main():
    assert_regexes_match_generator()

    mo = json.load(open(MODEL_OBJ))
    kind = {}
    value = {}
    for e in mo['endo']:
        kind[e['name']] = 'aux' if e.get('aux') else 'endo'
    for e in mo['exo']:
        kind[e['name']] = 'exo'
    for p in mo['param']:
        kind[p['name']] = 'param'
        value[p['name']] = p.get('value')

    backlog = {l.strip() for l in open(BACKLOG)
               if l.strip() and not l.startswith('#')}

    lines = open(MOD).read().splitlines()

    # The generator's two harvest rules are ASYMMETRIC and target DIFFERENT lines:
    #   R5 -> endo/exo, harvested from the DECLARATION line
    #   P4 -> parameters, harvested from the ASSIGNMENT line (`name = value;`)
    # Recording only the declaration line put parameter comments where the generator
    # never looks: the first pilot batch annotated 10 params and shrank the ratchet by 0.
    # So collect both, then pick the harvest target by kind.
    r5_line = {}   # name -> (lineno, text, comment or None, rule)
    p4_line = {}
    for i, raw in enumerate(lines, 1):
        line = raw.rstrip()
        if '//' in line:
            m = R5.match(line)
            if m and '=' not in line.split('//')[0]:
                r5_line.setdefault(m.group(1), (i, line, m.group(2), 'R5'))
                continue
            m2 = P4.match(line)
            if m2:
                p4_line.setdefault(m2.group(1), (i, line, m2.group(2), 'P4'))
                continue
        else:
            m = R5_BARE.match(line)
            if m and '=' not in line:
                r5_line.setdefault(m.group(1), (i, line, None, 'R5_BARE'))
                continue
            m2 = P4_BARE.match(line)
            if m2:
                p4_line.setdefault(m2.group(1), (i, line, None, 'P4_BARE'))

    def harvest_target(name):
        """The line the generator will actually read for this name's description."""
        if kind.get(name) == 'param':
            return p4_line.get(name) or r5_line.get(name)
        return r5_line.get(name) or p4_line.get(name)

    # equations mentioning each name (word-boundary), for author context
    eq_hits = {}
    for i, raw in enumerate(lines, 1):
        code = raw.split('//')[0]
        if '=' not in code:
            continue
        for name in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', code):
            if name in kind:
                eq_hits.setdefault(name, []).append(i)

    records = []
    for name, k in sorted(kind.items()):
        d = harvest_target(name)
        hits = eq_hits.get(name, [])
        records.append({
            'name': name,
            'kind': k,
            'value': value.get(name),
            'in_backlog': name in backlog,
            'decl_line': d[0] if d else None,
            'decl_text': d[1].strip() if d else None,
            'existing_comment': d[2] if d else None,
            'harvest_rule': d[3] if d else None,
            'harvestable_now': bool(d and d[3] in ('R5', 'P4')),
            'opportunity': bool(d and d[3] in ('R5_BARE', 'P4_BARE')),
            'n_equations': len(hits),
            'equation_lines': hits[:12],
        })

    json.dump({'source_mod': 'archive/au_pac.mod', 'records': records},
              open(OUT, 'w'), indent=1)

    tot = len(records)
    have = sum(r['harvestable_now'] for r in records)
    opp = sum(r['opportunity'] for r in records)
    nodecl = sum(r['decl_line'] is None for r in records)
    bl = sum(r['in_backlog'] for r in records)
    print(f"  wrote {OUT}")
    print(f"  names total            {tot}")
    print(f"  harvestable now (R5/P4){have:>6}")
    print(f"  opportunity (bare line){opp:>6}")
    print(f"  no single-name decl    {nodecl:>6}   <- bundled decls; need a split to be harvestable")
    print(f"  in undescribed ratchet {bl:>6}")
    print()
    print("  backlog by reachability:")
    for label, pred in (('harvestable now', lambda r: r['harvestable_now']),
                        ('bare line (easy)', lambda r: r['opportunity']),
                        ('bundled/no decl', lambda r: r['decl_line'] is None)):
        n = sum(1 for r in records if r['in_backlog'] and pred(r))
        print(f"    {label:<20} {n}")


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""apply_comments.py -- deterministically append harvestable trailing comments to au_pac.mod.

This is the ONLY thing permitted to write comments into au_pac.mod. Authoring agents
produce data; this applies it. That separation is the whole safety argument: an agent
cannot mangle the model because an agent never edits the model.

Input JSON:  [{"name": "...", "description": "...", "decl_line": N}, ...]

Refuses the ENTIRE batch (atomic, no partial write) if any of these fail:
  * the name is unknown to the inventory
  * the recorded decl_line no longer matches the inventory (file drifted)
  * the target line already contains '//'  (we only ever fill BARE lines)
  * the target line's code text differs from what the inventory recorded
  * the description contains '//', a newline, or exceeds MAXLEN
  * the target is one of the five frozen PV-literal lines (belt and braces; those are
    hashed by check_pv_literals.sh and must not be touched by automation)

After writing it PROVES only comments changed: for every line, the text before the first
'//' must be byte-identical to before. If not, it restores the original and exits nonzero.

Usage:
  python3 archive/aux/apply_comments.py accepted.json            # apply
  python3 archive/aux/apply_comments.py accepted.json --dry-run  # report only
"""
import json
import os
import shutil
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
rp = lambda *a: os.path.join(REPO, *a)
MOD = rp('archive', 'au_pac.mod')
INV = rp('archive', 'aux', 'comment_inventory.json')

MAXLEN = 140
PV_TAG = 'belief-companion VAR-PV literal'


def code_of(line):
    """Text before the first '//' -- the part Dynare actually parses.

    Trailing whitespace and the line terminator are stripped: appending a comment
    necessarily adds padding and moves the newline, and neither is code. Comparing
    them raised a false 'code changed' on the first real run.
    """
    return line.split('//')[0].rstrip()


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    payload = json.load(open(sys.argv[1]))
    dry = '--dry-run' in sys.argv

    inv = {r['name']: r for r in json.load(open(INV))['records']}
    orig = open(MOD).read().splitlines(keepends=True)

    errors, planned = [], []
    seen_lines = set()

    for item in payload:
        name = item.get('name')
        desc = (item.get('description') or '').strip()
        r = inv.get(name)

        if r is None:
            errors.append(f"{name}: not in inventory")
            continue
        if not desc or desc.upper() == 'UNKNOWN':
            continue  # nothing to say -> leave the ratchet entry standing, honestly
        if '//' in desc or '\n' in desc:
            errors.append(f"{name}: description contains '//' or newline")
            continue
        if len(desc) > MAXLEN:
            errors.append(f"{name}: description {len(desc)} chars > {MAXLEN}")
            continue

        ln = item.get('decl_line', r['decl_line'])
        if ln != r['decl_line']:
            errors.append(f"{name}: decl_line {ln} != inventory {r['decl_line']} (stale inventory?)")
            continue
        if ln is None:
            errors.append(f"{name}: no single-name declaration line (bundled) -- needs a split first")
            continue
        if ln in seen_lines:
            errors.append(f"{name}: line {ln} targeted twice in one batch")
            continue

        cur = orig[ln - 1].rstrip('\n')
        if '//' in cur:
            errors.append(f"{name}: line {ln} already carries a comment; refusing to overwrite")
            continue
        if PV_TAG in cur:
            errors.append(f"{name}: line {ln} is a frozen PV literal; refusing")
            continue
        if cur.strip() != (r['decl_text'] or '').strip():
            errors.append(f"{name}: line {ln} text drifted from inventory; re-run build_comment_inventory.py")
            continue

        seen_lines.add(ln)
        planned.append((ln, cur, desc, name))

    if errors:
        print(f"REFUSED -- {len(errors)} problem(s), nothing written:")
        for e in errors:
            print(f"  ! {e}")
        return 1

    print(f"  {len(planned)} line(s) to annotate"
          + (f", {len(payload) - len(planned)} skipped as UNKNOWN/empty" if len(payload) != len(planned) else ""))
    if dry:
        for ln, cur, desc, name in planned[:10]:
            print(f"  {ln:5d}| {cur.strip()[:44]:<44} // {desc[:70]}")
        if len(planned) > 10:
            print(f"  ... and {len(planned) - 10} more")
        return 0

    backup = MOD + '.prebatch'
    shutil.copy2(MOD, backup)

    new = list(orig)
    for ln, cur, desc, name in planned:
        nl = '\n' if orig[ln - 1].endswith('\n') else ''
        pad = '   ' if cur.endswith(('_', ';', ',')) or not cur.endswith(' ') else ''
        new[ln - 1] = f"{cur}{pad}// {desc}{nl}"

    with open(MOD, 'w') as f:
        f.writelines(new)

    # PROOF: only comments changed.
    bad = [i + 1 for i, (a, b) in enumerate(zip(orig, new)) if code_of(a) != code_of(b)]
    if bad or len(orig) != len(new):
        shutil.copy2(backup, MOD)
        print(f"FAILED code-identity proof at line(s) {bad[:5]}; original restored.")
        return 1

    print(f"  OK: {len(planned)} comments applied; code text byte-identical on all {len(new)} lines.")
    print(f"  backup: {os.path.relpath(backup, REPO)}")
    print("  NEXT: re-preprocess and diff au_pac/model/json/modfile.json against the baseline.")
    return 0


if __name__ == '__main__':
    sys.exit(main())

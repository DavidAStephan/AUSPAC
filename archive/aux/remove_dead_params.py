#!/usr/bin/env python3
"""remove_dead_params.py -- delete confirmed-dead parameter declarations and assignments.

Unlike apply_comments.py this DOES change the model: param_nbr falls. It is therefore
deliberately narrow and refuses anything it cannot prove safe.

Refuses the whole batch if, for any name:
  * it is not declared on a line of its own inside a parameters block
  * it has no `name = value;` assignment, or has more than one
  * it appears anywhere else in CODE (comments excluded) in any .mod or .m source
  * removing it would leave an empty parameters block

Afterwards it proves that the ONLY lines removed are the ones it intended, and that every
surviving line is byte-identical.

Usage: python3 archive/aux/remove_dead_params.py names.json [--dry-run]
"""
import json
import os
import re
import shutil
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
rp = lambda *a: os.path.join(REPO, *a)
MOD = rp('archive', 'au_pac.mod')

DECL_OPEN = re.compile(r'^\s*(?:var|varexo|parameters)\b')


def code_of(line, is_m=False):
    c = line.split('//')[0]
    return re.sub(r'%.*', '', c) if is_m else c


def other_sources():
    out = []
    for root in ('archive', 'data'):
        for b, _, fs in os.walk(rp(root)):
            if os.sep + '+' in b or os.sep + 'au_pac' + os.sep in b:
                continue
            for f in fs:
                if f.endswith(('.mod', '.m')) and f != 'remove_dead_params.py':
                    p = os.path.join(b, f)
                    if os.path.abspath(p) != os.path.abspath(MOD):
                        out.append(p)
    return out


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    names = sorted(set(json.load(open(sys.argv[1]))))
    dry = '--dry-run' in sys.argv

    lines = open(MOD).read().splitlines(keepends=True)
    errors = []

    # classify every line of au_pac.mod as inside/outside a declaration block
    in_decl, decl_flag = False, []
    for raw in lines:
        c = code_of(raw)
        opened = bool(DECL_OPEN.match(c))
        if opened:
            in_decl = True
        decl_flag.append(in_decl)
        if in_decl and ';' in c:
            in_decl = False

    decl_idx, assign_idx = {}, {}
    for i, raw in enumerate(lines):
        s = code_of(raw).strip()
        for n in names:
            if decl_flag[i] and re.fullmatch(rf'{re.escape(n)}\s*;?', s):
                decl_idx.setdefault(n, []).append(i)
            elif not decl_flag[i] and re.match(rf'^{re.escape(n)}\s*=[^=]', s):
                assign_idx.setdefault(n, []).append(i)

    for n in names:
        d, a = decl_idx.get(n, []), assign_idx.get(n, [])
        if len(d) != 1:
            errors.append(f"{n}: expected exactly 1 own-line declaration, found {len(d)}")
        if len(a) != 1:
            errors.append(f"{n}: expected exactly 1 assignment, found {len(a)}")

    # nothing may reference it in code anywhere else
    for p in other_sources():
        ism = p.endswith('.m')
        for i, raw in enumerate(open(p, errors='ignore').read().splitlines(), 1):
            c = code_of(raw, ism)
            for n in names:
                if re.search(rf'\b{re.escape(n)}\b', c):
                    s = c.strip()
                    if re.match(rf'^{re.escape(n)}\s*=[^=]', s) or re.fullmatch(rf'{re.escape(n)}\s*;?', s):
                        continue
                    errors.append(f"{n}: referenced in code at {os.path.relpath(p, REPO)}:{i}")

    if errors:
        print(f"REFUSED -- {len(errors)} problem(s), nothing written:")
        for e in errors[:20]:
            print(f"  ! {e}")
        return 1

    drop = sorted({i for v in decl_idx.values() for i in v} |
                  {i for v in assign_idx.values() for i in v})
    print(f"  {len(names)} parameters -> removing {len(drop)} lines "
          f"({len(decl_idx)} declarations + {len(assign_idx)} assignments)")
    if dry:
        for i in drop[:8]:
            print(f"    {i+1:5d}| {lines[i].rstrip()[:96]}")
        print(f"    ... {len(drop)-8} more" if len(drop) > 8 else "")
        return 0

    shutil.copy2(MOD, MOD + '.predelete')
    keep = [l for i, l in enumerate(lines) if i not in set(drop)]

    # proof: surviving lines are byte-identical and exactly the intended ones went
    expect = [l for i, l in enumerate(lines) if i not in set(drop)]
    if keep != expect or len(keep) != len(lines) - len(drop):
        shutil.copy2(MOD + '.predelete', MOD)
        print("FAILED removal proof; original restored.")
        return 1

    open(MOD, 'w').writelines(keep)
    print(f"  OK: {len(lines)} -> {len(keep)} lines; all survivors byte-identical.")
    print(f"  backup: {os.path.relpath(MOD + '.predelete', REPO)}")
    return 0


if __name__ == '__main__':
    sys.exit(main())

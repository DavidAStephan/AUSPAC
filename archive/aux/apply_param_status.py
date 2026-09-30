#!/usr/bin/env python3
"""apply_param_status.py -- write classify_param_status.py's proposals into param_glossary.tsv.

Deterministic applier, same design rule as the 2026-07-28 commenting toolchain: the proposer
returns structured data and THIS writes it, refusing the whole batch on any drift.  It never
touches au_pac.mod.

Safety properties, all enforced (the batch aborts if any fails):
  * SHRINK-ONLY.  A row that already carries a status is never overwritten -- the [status?]
    backlog is a ratchet, so this can only reduce it.
  * NO DUPLICATE NAMES.  Appending a name that already has a glossary row would break the
    bijection check in archive/aux/check_appendix_tables.sh; existing rows are UPDATED in place.
  * VALID CODES ONLY.  Anything outside the five documented codes is rejected before writing.
  * COLUMN ARITY PRESERVED.  Every written row has exactly the 7 columns of the header.

Usage:
    python3 archive/aux/apply_param_status.py --dry-run
    python3 archive/aux/apply_param_status.py --write
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from classify_param_status import (  # noqa: E402
    GLOSSARY, GEN_TSV, MOD, parse_mod_comments, classify,
)

VALID = {"Est", "Cal", "Imp", "Cmp", "Cal-D"}
NCOL = 7


def main():
    if "--write" not in sys.argv and "--dry-run" not in sys.argv:
        sys.exit("specify --dry-run or --write")
    write = "--write" in sys.argv

    comments = parse_mod_comments(MOD.read_text(encoding="utf-8", errors="replace"))
    live = [l.split("\t")[0] for l in GEN_TSV.read_text().splitlines()[1:] if l.strip()]

    raw = GLOSSARY.read_text(encoding="utf-8").splitlines()

    # index existing data rows by name
    idx = {}
    for i, line in enumerate(raw):
        if not line.strip() or line.startswith("#"):
            continue
        f = line.split("\t")
        if f[0] == "name":
            continue
        idx.setdefault(f[0], i)

    updated, appended, skipped_has_status = 0, 0, 0
    new_rows = []

    for p in live:
        st, ev = classify(p, comments.get(p, ""))
        if not st:
            continue
        if st not in VALID:
            sys.exit(f"ABORT: proposed status {st!r} for {p} is not one of {sorted(VALID)}")

        if p in idx:
            i = idx[p]
            f = raw[i].split("\t")
            f += [""] * (NCOL - len(f))
            if f[4].strip():
                skipped_has_status += 1          # ratchet: never overwrite
                continue
            f[4] = st
            raw[i] = "\t".join(f[:NCOL])
            updated += 1
        else:
            row = [p, "", "", "", st, "", ""]
            new_rows.append("\t".join(row))
            appended += 1

    # arity check on everything we are about to write
    for line in raw + new_rows:
        if not line.strip() or line.startswith("#"):
            continue
        if line.split("\t")[0] == "name":
            continue
        n = len(line.split("\t"))
        if n != NCOL:
            sys.exit(f"ABORT: row has {n} columns, expected {NCOL}: {line[:80]}")

    # duplicate check across the final file
    names = []
    for line in raw + new_rows:
        if not line.strip() or line.startswith("#"):
            continue
        f = line.split("\t")
        if f[0] == "name":
            continue
        names.append(f[0])
    dupes = {n for n in names if names.count(n) > 1}
    if dupes:
        sys.exit(f"ABORT: duplicate glossary names would be created: {sorted(dupes)[:10]}")

    print(f"updated in place : {updated}")
    print(f"appended new     : {appended}")
    print(f"skipped (already classified, ratchet) : {skipped_has_status}")

    if write:
        out = raw[:]
        if new_rows:
            out.append("# --- statuses proposed by archive/aux/classify_param_status.py from")
            out.append("#     au_pac.mod evidence and applied by apply_param_status.py")
            out.append("#     (2026-07-28). Descriptions still owed; status only. ---")
            out.extend(new_rows)
        GLOSSARY.write_text("\n".join(out) + "\n", encoding="utf-8")
        print(f"\nwrote {GLOSSARY}")
    else:
        print("\n(dry run -- nothing written)")


if __name__ == "__main__":
    main()

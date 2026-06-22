#!/usr/bin/env python3
"""patch_pv.py — splice regenerated pv_* belief-VAR h-vectors into au_pac.mod.

Companion to patch_hpac.py (which handles the h_pac_* PAC blocks). Reads the
five `pv_X = <RHS>;` assignment lines from pv_var_hvectors.txt (produced by
build_pv_var.m) and rewrites the matching VAR-branch literal lines in
../au_pac.mod in place, preserving each line's indentation and trailing comment.

The VAR-branch literal is the assignment whose RHS begins with a signed numeric
coefficient (e.g. `+0.06...` or `-1.000...`); the forward-jumper branch
(`pv_X = (1 - beta...)*... + beta*pv_X(+1);`) starts with `(` and is left alone.

After running, `check_belief_sync.m` Tier 2 must reproduce (max|Δ|<1e-9).
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
MOD = HERE.parent / "au_pac.mod"
TXT = HERE / "pv_var_hvectors.txt"

OBJS = ["pv_yh", "pv_u_gap", "pv_i", "pv_i_uip", "pv_r_lh_gap"]

# generated-file line: `pv_X = <RHS>;`  (no indent, no trailing comment)
GEN = re.compile(r"^(pv_\w+)\s*=\s*(.+?);\s*$")
# au_pac.mod VAR-branch literal: indent + name + '= ' + SIGNED-NUMERIC RHS + ';' + optional comment
def mod_pat(name):
    return re.compile(
        r"^(\s*)" + re.escape(name) + r"\s*=\s*([+\-]\d.*?);(\s*//.*)?$"
    )

if not TXT.exists():
    sys.exit(f"missing {TXT} — run build_pv_var.m first")

new_rhs = {}
for line in TXT.read_text().splitlines():
    m = GEN.match(line.strip())
    if m and m.group(1) in OBJS:
        new_rhs[m.group(1)] = m.group(2).strip()

missing = [o for o in OBJS if o not in new_rhs]
if missing:
    sys.exit(f"pv_var_hvectors.txt missing objects: {missing}")

lines = MOD.read_text().split("\n")
patched = {}
for o in OBJS:
    pat = mod_pat(o)
    hits = [i for i, ln in enumerate(lines) if pat.match(ln)]
    if not hits:
        sys.exit(f"no VAR-branch literal line found for {o} in au_pac.mod")
    if len(hits) > 1:
        sys.exit(f"ambiguous: {len(hits)} VAR-branch literal lines for {o} (lines {[h+1 for h in hits]})")
    i = hits[0]
    m = pat.match(lines[i])
    indent, comment = m.group(1), (m.group(3) or "")
    old = lines[i]
    lines[i] = f"{indent}{o} = {new_rhs[o]};{comment}"
    patched[o] = (i + 1, old != lines[i])

MOD.write_text("\n".join(lines))
print(f"patched {len(patched)} pv_* literals in au_pac.mod")
for o in OBJS:
    ln, changed = patched[o]
    print(f"  {o:14s} line {ln:5d}  {'CHANGED' if changed else 'unchanged'}")

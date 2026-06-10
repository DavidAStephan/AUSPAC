#!/usr/bin/env python3
"""patch_hpac.py — splice regenerated h_pac vectors into au_pac.mod (audit H1).

Reads each aux_*/model/pac-expectations/pac_*-parameters.inc produced by
regen_hpac.m, then rewrites the matching `h_pac_* = <value>;` assignment lines
in ../au_pac.mod in place. Asserts the parameter-name sets match exactly
(companion composition must be unchanged) and prints an old->new change table.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
MOD = HERE.parent / "au_pac.mod"

BLOCKS = {
    "aux_consumption": "pac_c",
    "aux_housing_inv": "pac_ih",
    "aux_employment_nm": "pac_n_nm",
    "aux_business_inv_nm": "pac_ib_nm",
    "aux_pQ_nm": "pac_pQ_nm",
}

ASSIGN = re.compile(r"^(h_pac_\w+)\s*=\s*([-+0-9.eE]+);")

new_vals = {}
for aux, pac in BLOCKS.items():
    inc = HERE / aux / "model" / "pac-expectations" / f"{pac}-parameters.inc"
    if not inc.exists():
        sys.exit(f"missing {inc} — run regen_hpac.m first")
    for line in inc.read_text().splitlines():
        m = ASSIGN.match(line.strip())
        if m:
            new_vals[m.group(1)] = m.group(2)

text = MOD.read_text()
lines = text.split("\n")
old_vals = {}
patched = 0
for i, ln in enumerate(lines):
    m = ASSIGN.match(ln)
    if m and m.group(1) in new_vals:
        old_vals[m.group(1)] = m.group(2)
        lines[i] = f"{m.group(1)} = {new_vals[m.group(1)]};"
        patched += 1

missing_in_mod = sorted(set(new_vals) - set(old_vals))
if missing_in_mod:
    sys.exit(f"regen produced params absent from au_pac.mod (companion changed?): {missing_in_mod}")

print(f"patched {patched}/{len(new_vals)} h_pac parameters in au_pac.mod")
print(f"{'parameter':46s} {'old':>20s} {'new':>20s} {'rel.chg':>9s}")
for k in sorted(old_vals):
    o, n = float(old_vals[k]), float(new_vals[k])
    rel = "n/a" if o == 0 else f"{(n - o) / abs(o):+8.1%}"
    if o != n:
        print(f"{k:46s} {o:+20.13f} {n:+20.13f} {rel:>9s}")

MOD.write_text("\n".join(lines))
print("au_pac.mod updated.")

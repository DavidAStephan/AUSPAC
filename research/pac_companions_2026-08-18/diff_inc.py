#!/usr/bin/env python3
"""diff_inc.py -- compare regenerated h-vectors against au_pac.mod and against each other.

Validates the counterfactual method first (base re-mint must reproduce the live vector,
which is exactly Tier-3 Leg A), then reports each counterfactual's h-vector delta.
"""
import re, sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
INC = pathlib.Path(__file__).resolve().parent / "inc"
ASSIGN = re.compile(r"^(h_pac_\w+)\s*=\s*([-+0-9.eE]+);")


def read_inc(p):
    out = {}
    for line in pathlib.Path(p).read_text().splitlines():
        m = ASSIGN.match(line.strip())
        if m:
            out[m.group(1)] = float(m.group(2))
    return out


def read_mod(prefix):
    out = {}
    for line in (ROOT / "dynare" / "au_pac.mod").read_text().splitlines():
        m = ASSIGN.match(line)
        if m and m.group(1).startswith(prefix):
            out[m.group(1)] = float(m.group(2))
    return out


def report(title, a, b, note=""):
    print("=" * 78)
    print(title)
    if note:
        print(note)
    print("=" * 78)
    keys = sorted(set(a) | set(b))
    nz = []
    for k in keys:
        va, vb = a.get(k), b.get(k)
        if va is None or vb is None:
            print(f"  {k:<44} MISSING one side ({va} / {vb})")
            continue
        if va != vb:
            nz.append((k, va, vb))
    if not nz:
        print(f"  IDENTICAL -- all {len(keys)} coefficients match bit-for-bit.")
    else:
        print(f"  {len(nz)} of {len(keys)} coefficients differ:")
        print(f"  {'coefficient':<44} {'base':>14} {'counterfactual':>16} {'delta':>14}")
        for k, va, vb in sorted(nz, key=lambda t: -abs(t[2] - t[1])):
            print(f"  {k:<44} {va:>14.6f} {vb:>16.6f} {vb-va:>+14.6f}")
    print()


base_c = read_inc(INC / "base_c.inc")
base_n = read_inc(INC / "base_n.inc")

# ---- METHOD VALIDATION: base re-mint vs the live au_pac.mod vector (Tier-3 Leg A) ----
report("METHOD CHECK -- base re-mint of aux_consumption  vs  au_pac.mod (Leg A)",
       read_mod("h_pac_c_"), base_c,
       "If these differ, every counterfactual below is measured off a moving baseline.")
report("METHOD CHECK -- base re-mint of aux_employment_nm  vs  au_pac.mod (Leg A)",
       read_mod("h_pac_n_nm_"), base_n)

# ---- the three counterfactuals ----
report("CF-A (item 3b)  rho_wtH 0.50->0.766, alpha_wtH_u 0.30->0.0   [h_pac_c]",
       base_c, read_inc(INC / "cfA_wtH.inc"),
       "Prediction: IDENTICAL -- wt_H_real_gap is a pure sink in the companion (nothing reads it).")
report("CF-B (item 1)   rho_pop 0.95->0.5579                          [h_pac_n_nm]",
       base_n, read_inc(INC / "cfB_rhopop.inc"),
       "Prediction: only the dln_pop_bar entry moves; monetary IRF unaffected (that state is\n"
       "never moved by eps_i), but permanent-population shocks are re-priced.")
report("CF-C (item 2)   a_c_y 0.0->1.2481 (=1/norm_c_inc)             [h_pac_c]",
       base_c, read_inc(INC / "cfC_acy.inc"),
       "Activating the zeroed income aggregation the companion already writes out.")

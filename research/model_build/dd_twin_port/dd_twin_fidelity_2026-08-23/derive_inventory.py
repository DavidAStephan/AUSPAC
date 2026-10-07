#!/usr/bin/env python3
"""derive_inventory.py -- STAGE 1 of the FIDELITY driver (rule P47).

Derives, from the two COMPILED model objects (never typed):
  (a) production's six belief-companion h-vector state lists + loadings
      (dynare/aux/model_object.json, param names h_pac_<blk>_var_<state>_lag*_1);
  (b) the auspac's endogenous state list (auspac/aux/auspac_model_object.json);
  (c) a cross-check of (a)'s state sets against the auspac's _design2 mint units'
      companion declarations (K3 of rule P47 fires on disagreement).
Output: raw listing to stdout; the adjudicated inventory is written by hand ON TOP
of this listing (the judgments cite it), per rule P47 section 1.
"""
import json, re, sys, os

ROOT = os.path.dirname(os.path.abspath(__file__)) + "/../.."
mo   = json.load(open(f"{ROOT}/dynare/aux/model_object.json"))
tw   = json.load(open(f"{ROOT}/auspac/aux/auspac_model_object.json"))

assert mo.get("stamp", mo).get("mod_sha1", "").startswith("81152876"), "production object stale"
assert tw["stamp"]["mod_sha1"].startswith("e74c964f62c3"), "auspac object stale"

# ---- (a) production h-vectors -------------------------------------------------
params = { p["name"]: p["value"] for p in (mo["param"] if "param" in mo else mo["params"]) }
BLOCKS = ["c", "ih", "n_nm", "ib_nm", "ib_m", "pQ_nm"]
hpat   = re.compile(r"^h_pac_(c|ih|n_nm|ib_nm|ib_m|pQ_nm)_var_(.+?)_lag(?:_lag)*_1$")

prod = {b: {} for b in BLOCKS}
for name, val in params.items():
    m = hpat.match(name)
    if m:
        blk, state = m.group(1), m.group(2)
        # accumulate |loading| across lag orders of the same state
        prod[blk][state] = prod[blk].get(state, 0.0) + abs(val)

print("== (a) PRODUCTION h-vector states + summed |loading| per state, per block ==")
for b in BLOCKS:
    tot = sum(prod[b].values())
    print(f"\n-- h_pac_{b}: {len(prod[b])} states, sum|h| = {tot:.6g}")
    for s, v in sorted(prod[b].items(), key=lambda kv: -kv[1]):
        share = (v / tot * 100) if tot else 0.0
        print(f"   {s:22s} {v: .6e}  ({share:5.1f} %)")

# ---- (b) auspac endo list -------------------------------------------------------
tendo = [e["name"] if isinstance(e, dict) else e for e in tw["endo"]]
print(f"\n== (b) AUSPAC endogenous ({len(tendo)}) ==")
print("   " + " ".join(sorted(tendo)))

# ---- (c) cross-check vs _design2 mint units ----------------------------------
print("\n== (c) cross-check: production companion states vs _design2 var declarations ==")
d2map = { "c": "consumption_design2", "ih": "housing_inv_design2",
          "n_nm": "employment_nm_design2", "ib_nm": "business_inv_nm_design2",
          "ib_m": "business_inv_m_design2", "pQ_nm": "pQ_nm_design2" }
ok = True
for b, unit in d2map.items():
    path = f"{ROOT}/auspac/blocks/{unit}.mod"
    txt  = open(path).read()
    # collect all declared vars (var ... ; blocks, incl. one-liners "var x;")
    decl = set()
    for mblk in re.finditer(r"(?m)^\s*var\b([^;]*);", txt):
        decl |= set(re.findall(r"[A-Za-z_]\w*", mblk.group(1)))
    missing = [s for s in prod[b] if s not in decl]
    status  = "OK " if not missing else "K3?"
    if missing: ok = False
    print(f"   [{status}] {unit:28s} h-states {len(prod[b]):2d}  declared {len(decl):3d}  missing: {missing}")
print("\nCROSS-CHECK:", "PASS -- every h-loaded production state is declared in its _design2 unit" if ok else "DISAGREEMENT -- K3, stop and diagnose")

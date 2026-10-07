#!/usr/bin/env python3
"""Static per-leg iad import-cover table vs the I-O's own per-leg contents.

Companion to dynare/diagnostics/wedge_residual_legs.m (the dynamic leg attribution).
This is parameter arithmetic only -- no simulation. For each expenditure leg it computes,
per $ of that leg's demand growth:

  unrouted   = 1 - m_leg - n_leg               (share not routed to market/non-market VA)
  iad cover  = the import netting the content aggregates apply when this leg moves alone
             = w_m * sum_auspac( w_auspac * beta_auspac * w_iad_auspac_leg * q_factor_leg ) / w_leg
  I-O import = imp_<leg> from data/io_bridge_coefficients.csv (like-for-like carved basis)
  I-O tax    = tax_<leg>  (net product taxes: no door exists, by construction)
  I-O supply = unrouted - imports - taxes (mining/ag/dwellings VA content of the leg)

Reads the compiled model object (dynare/aux/model_object.json, staleness-checked the same
way model_facts.py does is NOT re-implemented here -- run `model_facts.py --check` first if
in doubt) and the I-O bridge csv. Never types a parameter value.

Run from repo root:  python3 research/model_build/accounting_identities/wedge_residual_legs_2026-08-07/static_leg_cover.py
"""
import csv
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))

with open(os.path.join(ROOT, "dynare", "aux", "model_object.json")) as f:
    mo = json.load(f)
try:
    P = {p["name"]: p["value"] for p in mo["param"]}
except (KeyError, TypeError):
    sys.exit("model_object.json layout not recognised -- inspect it before trusting this")

io = {}
with open(os.path.join(ROOT, "data", "io_bridge_coefficients.csv")) as f:
    for r in csv.reader(f):
        if len(r) >= 2:
            try:
                io[r[0]] = float(r[1])
            except ValueError:
                pass

w_m, w_ne, w_e = P["w_m"], P["w_m_ne"], P["w_m_e"]
b_ne, b_e = P["beta_m_ne"], P["beta_m_e"]

# per-leg: (gross weight, market content, nonmkt content, iad ne-weight, iad e-weight,
#           q multiplier applied inside iad, I-O import row, I-O tax row)
LEGS = [
    ("c (cnr basis)", P["w_c"],  P["m_cnr"],  P["n_cnr"],  P["w_iad_ne_c"],  P["w_iad_e_c"],  P["q_iad_cnr"],  "imp_cnr",  "tax_cnr"),
    ("ib (ibx basis)", P["w_ib"], P["m_ib"],  P["n_ib"],   P["w_iad_ne_ib"], P["w_iad_e_ib"], 1.0,             "imp_ibx",  "tax_ibx"),
    ("ih",            P["w_ih"], P["m_ih"],   P["n_ih"],   P["w_iad_ne_ih"], P["w_iad_e_ih"], 1.0,             "imp_ih",   "tax_ih"),
    ("g",             P["w_gc"], P["m_g"],    P["w_nm_g"], P["w_iad_ne_g"],  P["w_iad_e_g"],  1.0,             "imp_g",    "tax_g"),
    ("ig",            P["w_gi"], P["m_gi"],   P["n_gi"],   P["w_iad_ne_ig"], P["w_iad_e_ig"], 1.0,             "imp_gi",   "tax_gi"),
    ("x (xoth basis)", P["w_x"], P["m_xoth"], P["n_xoth"], P["w_iad_ne_x"],  P["w_iad_e_x"],  P["q_iad_xoth"], "imp_xoth", "tax_xoth"),
]

print("Static per-leg iad import cover vs I-O contents (per $ of the leg; live compiled params)")
print(f"w_m={w_m}  w_m_ne={w_ne}  w_m_e={w_e}  beta_m_ne={b_ne}  beta_m_e={b_e}")
print()
hdr = f"{'leg':<14} {'unrouted':>9} {'iadcover':>9} {'IO-imp':>8} {'IO-tax':>8} {'IO-suply':>8} {'cov/imp':>8} {'cov/unr':>8} {'resid/$':>8}"
print(hdr)
print("-" * len(hdr))
for name, w, m, nn, wne, we, q, impk, taxk in LEGS:
    unr = 1.0 - m - nn
    cover = w_m * (w_ne * b_ne * wne + w_e * b_e * we) * q / w
    imp, tax = io[impk], io[taxk]
    sup = unr - imp - tax
    print(f"{name:<14} {unr:9.4f} {cover:9.4f} {imp:8.4f} {tax:8.4f} {sup:8.4f} "
          f"{cover/imp:8.3f} {cover/unr:8.3f} {unr-cover:8.4f}")
print()
print("cov/imp  = iad cover as a ratio of the leg's like-for-like I-O IMPORT content.")
print("cov/unr  = iad cover as a ratio of the leg's TOTAL unrouted share (the old '1-routed-VA")
print("           behaves like imports' premise scores 1.000 here by construction).")
print("resid/$  = unrouted minus cover: the leg wedge left per $ of demand growth AFTER the")
print("           import prediction nets, before the EC drains it. Multiply by the gross")
print("           weight for GDP-pp per unit dln.")

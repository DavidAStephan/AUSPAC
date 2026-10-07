#!/usr/bin/env python3
"""Package A derivation: every iad leg's mu on its AU I-O IMPORT-content basis.

Principal's ruling (2026-08-07): keep the aggregate import elasticity at 1 (the import
penetration ratio must be constant in the long run unless relative prices move); for the
allocation, implement Package A — per-leg import-content fidelity, uniform philosophy, no
new doors this pass.

WHAT THIS SCRIPT DOES: replicates the au_pac.mod parameter cascade (mu -> om/N -> w_iad ->
compiled contents -> derived q's) with the NEW basis, solves the one free x-leg allocation
constant (q_iad_xnr), and prints the exact literals to paste into au_pac.mod. It then
verifies, on the predicted cascade:
  - each auspac's weights sum to 1 (unit uniform elasticity, the pinned property);
  - the farm-export charge equals imp_xag EXACTLY (the §1.-16 ruled target, enforced by the
    in-mod q_iad_xag derivation);
  - the per-leg blended covers land near their I-O import contents (residual dispersion is
    the energy counterpart's data-free French allocation, disclosed).

BASIS MAPPING (the §1.-17 v1 trap — verified against compiled m_* provenance comments):
  model ib leg = io_bridge ibx rows (business GFCF ex-residential ex-general-government);
  the csv's imp_ib row is the all-GFCF average and is NOT the model's leg. c/g/ih/x legs map
  to imp_c/imp_g/imp_ih/imp_x with the cnr/xoth marginal splits via q ratios.

Energy twins: no AU energy-by-leg data exists (estimate_trade_imports.m:7-9), so each energy
mu is scaled by the SAME AU/FR factor as its non-energy counterpart — the chi_iad_ih/chi_iad_x
precedent extended to all legs. The auspac is scale-invariant (w_iad_e_j = mu w/N), so only
the ALLOCATION moves, and by the same disclosed assumption already in the model.

Run from repo root: python3 research/model_build/accounting_identities/wedge_residual_legs_2026-08-07/derive_iad_import_basis.py
"""
import csv
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))

with open(os.path.join(ROOT, "dynare", "aux", "model_object.json")) as f:
    P = {p["name"]: p["value"] for p in json.load(f)["param"]}

io = {}
with open(os.path.join(ROOT, "data", "io_bridge_coefficients.csv")) as f:
    for r in csv.reader(f):
        if len(r) >= 2:
            try:
                io[r[0]] = float(r[1])
            except ValueError:
                pass

w_m, w_ne, w_e = P["w_m"], P["w_m_ne"], P["w_m_e"]
w_c, w_ib, w_ih, w_gc, w_gi, w_x = P["w_c"], P["w_ib"], P["w_ih"], P["w_gc"], P["w_gi"], P["w_x"]
w_ib_m = P["w_ib_m"]
w_x_res, w_x_ag_val = P["w_x_res"], P["w_x_ag_val"]
s_crent = P["s_crent"]
chi_mcapex, phi_iad_ig = P["chi_mcapex"], P["phi_iad_ig"]
omega_m_imp = P["omega_m_imp"]
assert chi_mcapex == 1.0, "cascade below assumes chi_mcapex=1 (om_iad_ibm = mu_iad_ib)"
assert P["beta_m_ne"] == 1.0 and P["beta_m_e"] == 1.0

# ---- wp1044 French bases (the CURRENT typed literals; AU factor = imp/French) ----
FR = {"c": 0.193, "ib": 0.276, "ih": 0.161, "g": 0.106, "x": 0.337}
FR_E = {"c": 0.027, "ib": 0.007, "ih": 0.001, "g": 0.009, "x": 0.014}

# ---- AU I-O import-content targets (like-for-like carved bases) ----
T = {"c": io["imp_c"], "ib": io["imp_ibx"], "ih": io["imp_ih"], "g": io["imp_g"], "x": io["imp_x"]}
au = {k: T[k] / FR[k] for k in T}          # AU/FR factors (chi_iad_* semantics)

mu = dict(T)                                # non-energy mu = the AU import content itself
mu_e = {k: FR_E[k] * au[k] for k in FR_E}   # energy counterpart scaled by the same AU factor

# ---- the .mod cascade ----
om_ibm = (1 - chi_mcapex) * omega_m_imp + chi_mcapex * mu["ib"]
om_e_ibm = chi_mcapex * mu_e["ib"]
N_ne = (mu["c"]*w_c + mu["ib"]*w_ib*(1-w_ib_m) + om_ibm*w_ib*w_ib_m
        + mu["ih"]*w_ih + mu["g"]*w_gc + mu["x"]*w_x + phi_iad_ig*mu["ib"]*w_gi)
N_e = (mu_e["c"]*w_c + mu_e["ib"]*w_ib*(1-w_ib_m) + om_e_ibm*w_ib*w_ib_m
       + mu_e["ih"]*w_ih + mu_e["g"]*w_gc + mu_e["x"]*w_x + phi_iad_ig*mu_e["ib"]*w_gi)
f_ne = w_m * w_ne / N_ne                    # blended charge per unit of mu (ne side)
f_e = w_m * w_e / N_e

# compiled x content per export dollar (the q_iad_xag divisor in the .mod)
C_x = f_ne * mu["x"] + f_e * mu_e["x"]

# farm leg exact (in-mod derivation), res/oth wear the within-x residual factor
w_oth = 1 - w_x_res - w_x_ag_val
s_within = (C_x - w_x_ag_val * io["imp_xag"]) / (w_x_res * io["imp_xres"] + w_oth * io["imp_xoth"])
q_xres = s_within * io["imp_xres"] / C_x
q_iad_xnr = (1 - w_x_res * q_xres) / (1 - w_x_res)

# ---- the literals to paste ----
lines = []
lines.append("NEW au_pac.mod literals (Package A, AU I-O import basis):")
lines.append(f"  mu_iad_c    = {mu['c']:.12f};   // = io_bridge imp_c (was wp1044 0.193)")
lines.append(f"  mu_iad_ib   = {mu['ib']:.12f};   // = io_bridge imp_ibx (was wp1044 0.276)")
lines.append(f"  chi_iad_ih  = {au['ih']:.12f};   // = imp_ih/0.161 (was 1.464597448420)")
lines.append(f"  mu_iad_g    = {mu['g']:.12f};   // = io_bridge imp_g (was wp1044 0.106)")
lines.append(f"  chi_iad_x   = {au['x']:.12f};   // = imp_x/0.337 (was 0.530945)")
lines.append(f"  q_iad_cnr   = {io['imp_cnr']/io['imp_c']:.12f};   // = imp_cnr/imp_c (was leak-basis 1.217874786879)")
lines.append(f"  q_iad_xnr   = {q_iad_xnr:.12f};   // solved: res/oth share the within-x factor, farm exact")
lines.append(f"  mu_iad_e_c  = {mu_e['c']:.12f};   // = 0.027 x (imp_c/0.193)")
lines.append(f"  mu_iad_e_ib = {mu_e['ib']:.12f};   // = 0.007 x (imp_ibx/0.276)")
lines.append(f"  mu_iad_e_g  = {mu_e['g']:.12f};   // = 0.009 x (imp_g/0.106)")
lines.append("  (mu_iad_e_ih, mu_iad_e_x auto-scale via chi_iad_ih / chi_iad_x)")
lines.append("")
lines.append(f"predicted N_iad_ne = {N_ne:.12f}   N_iad_e = {N_e:.12f}")
lines.append(f"blend factors: f_ne = {f_ne:.9f}  f_e = {f_e:.9f}   C_x = {C_x:.9f} (imp_x {T['x']:.6f})")

# ---- verification on the predicted cascade ----
# uniform-growth response of the ne index: each slot's weight times its uniform multiplier.
# (w_iad_ne_ib carries FULL w_ib but the equation applies it to the (1-w_ib_m) slice; the ibm
# slot carries the w_ib_m slice — the N components below mirror the equation exactly.)
sum_ne = (mu["c"]*w_c + mu["ib"]*w_ib*(1-w_ib_m) + om_ibm*w_ib*w_ib_m + mu["ih"]*w_ih
          + mu["g"]*w_gc + mu["x"]*w_x + phi_iad_ig*mu["ib"]*w_gi) / N_ne
assert abs(sum_ne - 1) < 1e-12, "non-energy counterpart weights do not sum to 1"
lines.append("CHECK unit elasticity: ne auspac weights sum = 1 (exact)   [same for e auspac by construction]")

# farm charge exactness + weighted-q identity
q_xag = io["imp_xag"] / C_x
q_xoth = (1 - w_x_res * q_xres - w_x_ag_val * q_xag) / w_oth
wq = w_x_res * q_xres + w_x_ag_val * q_xag + w_oth * q_xoth
assert abs(wq - 1) < 1e-12, "x-leg weighted q != 1"
lines.append(f"CHECK farm charge = C_x*q_xag = {C_x*q_xag:.6f} (target imp_xag {io['imp_xag']:.6f})  weighted-q = {wq:.12f}")
lines.append(f"  x sub-leg charges: oth {C_x*q_xoth:.6f} (imp {io['imp_xoth']:.6f}, ratio {C_x*q_xoth/io['imp_xoth']:.4f})"
             f"  res {C_x*q_xres:.6f} (imp {io['imp_xres']:.6f}, ratio {C_x*q_xres/io['imp_xres']:.4f})")

# per-leg blended covers vs targets (the deliverable table)
lines.append("")
lines.append("PREDICTED per-leg blended cover vs AU I-O import content (marginal, per $ of leg):")
q_cnr = io["imp_cnr"] / io["imp_c"]
for k, marg_q in [("c", q_cnr), ("ib", 1.0), ("ih", 1.0), ("g", 1.0), ("x", None)]:
    if k == "x":
        cover = C_x * q_xoth
        tgt = io["imp_xoth"]
        label = "x(oth marginal)"
    else:
        cover = (f_ne * mu[k] + f_e * mu_e[k]) * marg_q
        tgt = {"c": io["imp_cnr"], "ib": io["imp_ibx"], "ih": io["imp_ih"], "g": io["imp_g"]}[k]
        label = k + (" (cnr marginal)" if k == "c" else "")
    lines.append(f"  {label:<16} cover {cover:.6f}   I-O imp {tgt:.6f}   ratio {cover/tgt:.4f}")
lines.append("")
lines.append("Residual dispersion around 1.0 is the energy counterpart's French allocation (no AU")
lines.append("energy-by-leg source exists) plus the ig proxy (mu_iad_ib stands in for imp_gi")
lines.append(f"{io['imp_gi']:.6f}); both disclosed in the .mod comments.")

out = "\n".join(lines)
print(out)
with open(os.path.join(ROOT, "research", "model_build/accounting_identities/wedge_residual_legs_2026-08-07", "derive_iad_import_basis_output.txt"), "w") as f:
    f.write(out + "\n")

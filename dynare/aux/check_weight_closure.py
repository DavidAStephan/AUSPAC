#!/usr/bin/env python3
"""check_weight_closure.py -- demand-aggregate adding-up closure guard (Check H).

WHY THIS EXISTS
----------------
`dln_Q_nm_dem` (au_pac.mod:3486) and `dln_Q_nmk_dem` (au_pac.mod:3543) are demand-growth
identities whose coefficients on a uniform permanent demand expansion (S, S_nmk) should
equal the corresponding chain-volume GVA shares (`w_qn_nm`, `w_qn_nmk`) -- otherwise a
permanent level shift injects a transient wedge into `yhat_nm_dem` / `yhat_nmk_dem`, which
feed every pQ/n VAR reader, `b2_pQ`, `b3_ib`, `b5_n`. Pre-2026-08-02 the io_bridge-derived
`m_*`/`n_*` literals left both sums off target (S vs w_qn_nm: +1.48% rel; S_nmk vs
w_qn_nmk: +7.30% rel). The 2026-08-02 closure rescale (s_m, s_n scalars) makes both hold
BY CONSTRUCTION (~1e-13). This script is the guard that keeps it that way.

Full derivation: research/weight_closure_2026-08-02/SPEC_A_closure.md (SPEC A, §1-§5).

SOURCE OF TRUTH
----------------
`dynare/aux/model_object.json` ONLY -- never `au_pac.mod` text for VALUES (the `@#if`-
decided-facts doctrine). Freshness is delegated to `model_facts.py` verbatim -- imported,
not re-implemented -- so the two tools' staleness semantics can never diverge. The `.mod`
text IS read for check (h), but only to hash equation STRUCTURE, never to source a value.

CHECKS (see SPEC A sec 5.2)
----------------------------
  (a) market closure       S = w_qn_nm
  (b) nmk mirror           S_nmk = w_qn_nmk
  (c) division rows        o_cst_k + o_gds_k + o_svc_k = m_k, k in {c, ib, g, x}
  (d) C4 conservatism      phi_mcapex_dom < m_ib strictly, and = (1-omega_m_imp)*m_ib
  (e) GFCF conventions     m_ih == m_ib, n_ih == n_ib (bitwise)
  (f) s_div partition      s_div_cst + s_div_gds + s_div_svc = 1
  (g) routing coherence    w_g == w_gc + w_gi, and w_nm_g*w_g <= w_qn_nmk
  (h) equation-drift guard SHA-256 of the dln_Q_nm_dem / dln_Q_nmk_dem RHS text matches
                           pinned constants below -- a closure PASS is meaningless against
                           an equation whose leg structure this script no longer transcribes

(c) and (f) are TAUTOLOGY CAVEATS: both use compiled `o_svc_*`/`s_div_svc`, which are
themselves residual definitions (`o_svc_k = m_k - o_cst_k - o_gds_k`, `:1621-1624`;
`s_div_svc = 1 - s_div_cst - s_div_gds`, `:1618`). A PASS here is not independent
confirmation of the I-O bridge -- it only bites if a residual definition is ever replaced
by a free literal, which is exactly the drift class it exists to catch.

USAGE
-----
    python3 dynare/aux/check_weight_closure.py                # PASS/FAIL, exit 0/1/2
    python3 dynare/aux/check_weight_closure.py --explain       # leg tables for every check,
                                                                # both-basis + joint residual
    python3 dynare/aux/check_weight_closure.py --tol 1e-6      # relative tolerance override
                                                                # (default 1e-9)
    python3 dynare/aux/check_weight_closure.py --allow-stale   # answer from a stale object
    python3 dynare/aux/check_weight_closure.py --print-eq-hashes  # print current (h) hashes,
                                                                   # for a deliberate re-pin

Exit codes: 0 pass / 1 closure failure / 2 model object stale or missing (from model_facts).

NOTE ON --write-artifact: WITHDRAWN by math review (R2 + R6, SPEC A). A checker-emitted
`@prov` artefact would be self-satisfying, and a new `dynare/aux/*.txt` would be swallowed
by the `.gitignore:19` blanket `*.txt` rule without an explicit negation. `n_c`'s
provenance uses `@prov-exempt` instead (au_pac.mod, E10) -- no artefact exists or is needed.
"""
import argparse
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
MOD_PATH = os.path.join(REPO, "dynare", "au_pac.mod")

sys.path.insert(0, HERE)
import model_facts as mf  # noqa: E402  (freshness semantics reused verbatim, not copied)

GREEN, RED, YEL, DIM, RST = mf.GREEN, mf.RED, mf.YEL, mf.DIM, mf.RST

DEFAULT_TOL = 1e-9

# ---- (h) equation-drift pins: SHA-256 of the RHS text (LHS name through the terminating
# ';', trailing '// comment' stripped) of the two demand-growth identities. Pinned against
# au_pac.mod at mod_sha1=19426a288ab37db1ec578a10847059ba2b67a78d (fd87bb6, pre-patch --
# these equations are unaffected by the E1-E13 literal rescale, only their coefficients
# move). Re-pin deliberately with --print-eq-hashes after any legitimate equation edit.
EQ_HASHES = {
    "dln_Q_nm_dem": "69e9bd2ba8306b61b599c3defd55bd1eabd4c97cedb28f2895afd5461ec6c5b4",
    "dln_Q_nmk_dem": "21f65536897ba1e7a9c24e7b9c9b6d9bed23f3903762ce95388064f5bde5594c",
}

# ---- wedge-attribution constants for --explain (SPEC A sec 1.3 / R3). These are the
# builder's own NOMINAL-basis targets, pinned as constants because they live in a CSV, not
# the compiled object -- never used as a pass/fail target, display only.
NOMINAL_W_QN_NM = 0.580455  # data/io_bridge_coefficients.csv:26, w_qn_nm_exag
NOMINAL_W_QN_NMK = 0.188458  # data/io_bridge_coefficients.csv:20, pubserv_share


def eq_rhs_text(name):
    """Verbatim RHS statement text (LHS through ';') for [name='NAME'], comment stripped."""
    with open(MOD_PATH, encoding="utf-8") as fh:
        text = fh.read()
    tag = f"name='{name}']"
    idx = text.find(tag)
    if idx == -1:
        return None
    line_start = text.find("\n", idx) + 1
    line_end = text.find("\n", line_start)
    line = text[line_start:line_end]
    return line.split("//")[0].strip()


def leg_row(label, formula, factors, product):
    fac = " * ".join(f"{n}={v!r}" for n, v in factors)
    return f"    {label:<14s} {formula:<46s} {fac:<60s} = {product:.12f}"


def check_a(P, tol):
    legs = [
        ("w_c*m_c", P["w_c"] * P["m_c"]),
        ("w_ib*m_ib*(1-w_ib_m)", P["w_ib"] * P["m_ib"] * (1 - P["w_ib_m"])),
        ("w_ib*phi_mcapex_dom*w_ib_m", P["w_ib"] * P["phi_mcapex_dom"] * P["w_ib_m"]),
        ("w_ih*m_ih", P["w_ih"] * P["m_ih"]),
        ("w_gc*m_g", P["w_gc"] * P["m_g"]),
        ("w_gi*m_ib", P["w_gi"] * P["m_ib"]),
        ("w_x*m_x", P["w_x"] * P["m_x"]),
    ]
    S = sum(v for _, v in legs)
    target = P["w_qn_nm"]
    rel = abs(S - target) / target
    rows = [leg_row(f"leg {i+1}", name, [], v) for i, (name, v) in enumerate(legs)]
    return {
        "id": "a", "label": "market closure  S = w_qn_nm",
        "ok": rel <= tol, "sum": S, "target": target, "rel": rel, "tol": tol,
        "rows": rows,
    }


def check_b(P, tol):
    legs = [
        ("w_c*n_c", P["w_c"] * P["n_c"]),
        ("w_ib*n_ib*(1-w_ib_m)", P["w_ib"] * P["n_ib"] * (1 - P["w_ib_m"])),
        ("w_ih*n_ih", P["w_ih"] * P["n_ih"]),
        ("w_gc*w_nm_g", P["w_gc"] * P["w_nm_g"]),
        ("w_gi*n_ib", P["w_gi"] * P["n_ib"]),
        ("w_x*n_x", P["w_x"] * P["n_x"]),
    ]
    S = sum(v for _, v in legs)
    target = P["w_qn_nmk"]
    rel = abs(S - target) / target
    rows = [leg_row(f"leg {i+1}", name, [], v) for i, (name, v) in enumerate(legs)]
    return {
        "id": "b", "label": "non-market mirror  S_nmk = w_qn_nmk",
        "ok": rel <= tol, "sum": S, "target": target, "rel": rel, "tol": tol,
        "rows": rows,
    }


def check_c(P, tol):
    ok = True
    rows = []
    for k in ("c", "ib", "g", "x"):
        o_cst, o_gds, o_svc = P[f"o_cst_{k}"], P[f"o_gds_{k}"], P[f"o_svc_{k}"]
        m_k = P[f"m_{k}"]
        s = o_cst + o_gds + o_svc
        rel = abs(s - m_k) / m_k
        ok = ok and (rel <= tol)
        rows.append(f"    k={k:<3s} o_cst_{k}={o_cst!r} + o_gds_{k}={o_gds!r} + "
                     f"o_svc_{k}={o_svc!r} = {s:.12f}  vs m_{k}={m_k!r}  rel={rel:.2e}")
    return {"id": "c", "label": "division rows  sum_d o_d_k = m_k  (k in c,ib,g,x)",
            "ok": ok, "rows": rows, "tol": tol}


def check_d(P, tol):
    phi = P["phi_mcapex_dom"]
    m_ib = P["m_ib"]
    strict = phi < m_ib
    derived = (1 - P["omega_m_imp"]) * m_ib
    rel = abs(phi - derived) / m_ib
    ok = strict and (rel <= tol)
    rows = [
        f"    phi_mcapex_dom = {phi!r}   m_ib = {m_ib!r}   strict phi<m_ib: {strict}",
        f"    (1-omega_m_imp)*m_ib = (1-{P['omega_m_imp']!r})*{m_ib!r} = {derived:.12f}   "
        f"rel diff = {rel:.2e}",
    ]
    return {"id": "d", "label": "C4 conservatism  phi_mcapex_dom < m_ib = (1-omega_m_imp)*m_ib",
            "ok": ok, "rows": rows, "tol": tol}


def check_e(P):
    ok_m = P["m_ih"] == P["m_ib"]
    ok_n = P["n_ih"] == P["n_ib"]
    rows = [
        f"    m_ih == m_ib : {P['m_ih']!r} == {P['m_ib']!r}  -> {ok_m}",
        f"    n_ih == n_ib : {P['n_ih']!r} == {P['n_ib']!r}  -> {ok_n}",
    ]
    return {"id": "e", "label": "GFCF conventions  m_ih==m_ib, n_ih==n_ib (bitwise)",
            "ok": ok_m and ok_n, "rows": rows}


def check_f(P, tol):
    s = P["s_div_cst"] + P["s_div_gds"] + P["s_div_svc"]
    rel = abs(s - 1.0)
    rows = [f"    s_div_cst={P['s_div_cst']!r} + s_div_gds={P['s_div_gds']!r} + "
            f"s_div_svc={P['s_div_svc']!r} = {s:.12f}  abs diff={rel:.2e}"]
    return {"id": "f", "label": "s_div partition  sum = 1  [tautology caveat: s_div_svc is residual]",
            "ok": rel <= tol, "rows": rows, "tol": tol}


def check_g(P, tol):
    w_g_decl = P["w_g"]
    w_g_recon = P["w_gc"] + P["w_gi"]
    rel = abs(w_g_decl - w_g_recon)
    coherent = rel <= tol
    bound = P["w_nm_g"] * w_g_decl
    bound_ok = bound <= P["w_qn_nmk"] + tol
    rows = [
        f"    w_g (declared) = {w_g_decl!r}   w_gc+w_gi = {w_g_recon:.12f}   "
        f"abs diff={rel:.2e}  coherent={coherent}",
        f"    w_nm_g*w_g = {P['w_nm_g']!r}*{w_g_decl!r} = {bound:.12f}   "
        f"vs w_qn_nmk={P['w_qn_nmk']!r}  bound_ok={bound_ok}",
    ]
    return {"id": "g", "label": "routing coherence  w_g==w_gc+w_gi, w_nm_g*w_g<=w_qn_nmk",
            "ok": coherent and bound_ok, "rows": rows, "tol": tol}


def check_h():
    ok = True
    rows = []
    for name, pinned in EQ_HASHES.items():
        rhs = eq_rhs_text(name)
        if rhs is None:
            ok = False
            rows.append(f"    {name}: NOT FOUND under [name='{name}'] in {MOD_PATH}")
            continue
        fresh_hash = hashlib.sha256(rhs.encode("utf-8")).hexdigest()
        match = fresh_hash == pinned
        ok = ok and match
        rows.append(f"    {name}: pinned={pinned}")
        rows.append(f"      {'MATCH' if match else 'MISMATCH'}  found={fresh_hash}")
        if not match:
            rows.append(f"      text: {rhs}")
    return {"id": "h", "label": "equation-drift guard  SHA-256(dln_Q_nm_dem / dln_Q_nmk_dem RHS)",
            "ok": ok, "rows": rows}


def print_check(chk, explain):
    status = f"{GREEN}PASS{RST}" if chk["ok"] else f"{RED}FAIL{RST}"
    print(f"  ({chk['id']}) {chk['label']}  ...  {status}")
    if explain or not chk["ok"]:
        for r in chk["rows"]:
            print(r)
        if "sum" in chk:
            print(f"    sum={chk['sum']!r}  target={chk['target']!r}  "
                  f"abs diff={abs(chk['sum']-chk['target']):.3e}  "
                  f"rel diff={chk['rel']:.3e}  tol={chk['tol']:.1e}")
        print()


def print_wedge_attribution(P):
    """--explain only: both-basis residuals + joint residual (SPEC A sec 1.3 / R3 / R9)."""
    S = (P["w_c"] * P["m_c"] + P["w_ib"] * P["m_ib"] * (1 - P["w_ib_m"])
         + P["w_ib"] * P["phi_mcapex_dom"] * P["w_ib_m"] + P["w_ih"] * P["m_ih"]
         + P["w_gc"] * P["m_g"] + P["w_gi"] * P["m_ib"] + P["w_x"] * P["m_x"])
    S_nmk = (P["w_c"] * P["n_c"] + P["w_ib"] * P["n_ib"] * (1 - P["w_ib_m"])
             + P["w_ih"] * P["n_ih"] + P["w_gc"] * P["w_nm_g"] + P["w_gi"] * P["n_ib"]
             + P["w_x"] * P["n_x"])
    print("  --- wedge attribution (SPEC A sec 1.3 / R3 / R9; display only, not a pass/fail target) ---")
    print(f"    market : S={S:.12f}  vs chain-volume w_qn_nm={P['w_qn_nm']!r} "
          f"(diff={S-P['w_qn_nm']:+.10f})  vs nominal w_qn_nm_exag={NOMINAL_W_QN_NM!r} "
          f"(diff={S-NOMINAL_W_QN_NM:+.10f})")
    print(f"    nmk    : S_nmk={S_nmk:.12f}  vs chain-volume w_qn_nmk={P['w_qn_nmk']!r} "
          f"(diff={S_nmk-P['w_qn_nmk']:+.10f})  vs nominal pubserv_share={NOMINAL_W_QN_NMK!r} "
          f"(diff={S_nmk-NOMINAL_W_QN_NMK:+.10f})")
    joint_raw = (S + S_nmk) - (P["w_qn_nm"] + P["w_qn_nmk"])
    print(f"    joint residual (S+S_nmk)-(w_qn_nm+w_qn_nmk), computed from the RAW pins "
          f"currently loaded = {joint_raw:+.10f}")
    print("    opposite-signed market/nmk wedges partially cancel here; this does NOT confirm the")
    print("    bridge, it is the boundary-misallocation signal a by-construction PASS would hide (R9).")
    print()


def main(argv=None):
    ap = argparse.ArgumentParser(
        prog="check_weight_closure.py",
        description="Demand-aggregate adding-up closure guard (Check H). "
                    "See research/weight_closure_2026-08-02/SPEC_A_closure.md.")
    ap.add_argument("--tol", type=float, default=DEFAULT_TOL,
                     help=f"relative tolerance (default {DEFAULT_TOL:.0e})")
    ap.add_argument("--explain", action="store_true",
                     help="print leg tables for every check, even when passing, plus the "
                          "wedge-attribution block")
    ap.add_argument("--allow-stale", action="store_true",
                     help="answer even if model_object.json is stale (discouraged)")
    ap.add_argument("--print-eq-hashes", action="store_true",
                     help="print current SHA-256 of the (h) equation texts and exit "
                          "(for a deliberate re-pin after a legitimate equation edit)")
    args = ap.parse_args(argv)

    if args.print_eq_hashes:
        for name in EQ_HASHES:
            rhs = eq_rhs_text(name)
            h = hashlib.sha256(rhs.encode("utf-8")).hexdigest() if rhs is not None else None
            print(f"{name}: {h}")
        return 0

    model = mf.load_model()
    mf.require_fresh(model, allow_stale=args.allow_stale)
    P = {p["name"]: p["value"] for p in model["param"]}

    fresh, live, stamped = mf.freshness(model)
    stamp = model.get("stamp", {})
    print(f"check_weight_closure: model_sha1={stamped}  head={stamp.get('repo_head', '')[:7]}  "
          f"fresh={fresh}  tol={args.tol:.1e}")
    print()

    checks = [
        check_a(P, args.tol), check_b(P, args.tol), check_c(P, args.tol),
        check_d(P, args.tol), check_e(P), check_f(P, args.tol),
        check_g(P, args.tol), check_h(),
    ]

    for chk in checks:
        print_check(chk, args.explain)

    if args.explain:
        print_wedge_attribution(P)

    n_fail = sum(1 for c in checks if not c["ok"])
    if n_fail:
        print(f"{RED}WEIGHT CLOSURE GUARD: FAIL  ({len(checks)-n_fail}/{len(checks)} pass){RST}")
        print("  Diagnose further: python3 dynare/aux/check_weight_closure.py --explain")
        print("  Doctrine: research/weight_closure_2026-08-02/SPEC_A_closure.md")
        return 1
    print(f"{GREEN}WEIGHT CLOSURE GUARD: PASS  ({len(checks)}/{len(checks)} checks){RST}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

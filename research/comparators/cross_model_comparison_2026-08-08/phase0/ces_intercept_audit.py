#!/usr/bin/env python3
"""
ces_intercept_audit.py — F1 one-shot CES-FOC intercept-consistency audit (MATLAB-free).

FR-BDF wp736 §4.3.2 pins the production-function calibration (alpha, sigma, gamma, mu)
by requiring the ESTIMATED intercepts (a0, b0, c0) of the investment / employment /
VA-price equilibrium equations (eqs 35, 37, 38) to equal their THEORETICAL values
(eqs 39-41):  a0 = log[(alpha/mu)^sigma gamma^(sigma-1)],
              b0 = log[((1-alpha)/mu)^sigma gamma^(sigma-1)] + log(nu_bar),
              c0 = log(mu/gamma),
with the grid match accepted at l1 < 1e-3 (result sigma=0.53, alpha=0.26, gamma=0.34,
mu=1.31, fn 28).

This script performs the AUSPAC analogue against the compiled model object
(dynare/aux/model_object.json) and the equation text of dynare/au_pac.mod:
  1. verifies model-object freshness (sha1 of au_pac.mod vs the stamp);
  2. extracts the three live target equations (ib_hat / n_hat / piQ_hat) by name tag
     and mechanically asserts they carry NO additive intercept term;
  3. computes the theoretical intercepts in the model's own de-trended coordinates
     (zero, because the all-gaps de-trending absorbs a0/b0/c0) and the absorbed
     level constants under gamma=1 and mu in {1, 1.31};
  4. audits the surviving identifying content — the FOC SLOPES:
       ib_hat : unit output slope, -sigma_nm user-cost slope (symbolic), and the
                rKB_hat log-linearisation bridge vs 1/uc_k_ss;
       n_hat  : unit LR output elasticity, -sigma_nm LR real-wage semi-elasticity;
       piQ_hat: presence of the FPF level anchor (wp736 eq 38) + the
                gamma_ulc_nm=(1-alpha)*sigma / gamma_uck_nm=alpha*sigma pins.

Read-only. Exit code 1 if any slope check FAILs (intercepts cannot fail: see report).
Run from repo root:  python3 research/comparators/cross_model_comparison_2026-08-08/phase0/ces_intercept_audit.py
"""
import hashlib
import json
import math
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
MOD = REPO / "dynare" / "au_pac.mod"
OBJ = REPO / "dynare" / "aux" / "model_object.json"

TOL_PIN = 5e-4     # numeric pin tolerance (gamma_* stored at 4 dp)
TOL_L1 = 1e-3      # FR-BDF's own grid acceptance criterion (wp736 p. 38)


def main() -> int:
    obj = json.loads(OBJ.read_text())
    mod_text = MOD.read_text()

    # ---- 1. freshness: git BLOB sha1 of au_pac.mod must match the export stamp ----
    # (git blob hash = sha1 over "blob <len>\0" + content — NOT the raw-file sha1;
    #  same convention as dynare/aux/model_facts.py:80-88)
    body = MOD.read_bytes()
    sha = hashlib.sha1(b"blob %d\0" % len(body) + body).hexdigest()
    stamp = obj["stamp"]
    if sha != stamp["mod_sha1"]:
        print(f"STALE model_object.json: mod sha1 {sha[:12]} != stamp {stamp['mod_sha1'][:12]}")
        return 2
    print(f"model_object.json FRESH  mod_sha1={sha[:12]}  generated={stamp['generated']}  "
          f"flags={stamp['flags']}")

    P = {p["name"]: p["value"] for p in obj["param"]}

    # ---- 2. pull the three live target equations by their [name=...] tags ----
    def eq_of(name: str) -> str:
        m = re.search(r"\[blockname='',name='" + name + r"'\]\s*\n(?:\s*//[^\n]*\n)*\s*([^;]+;)",
                      mod_text)
        if not m:
            sys.exit(f"cannot locate equation [name='{name}'] in au_pac.mod")
        return " ".join(m.group(1).split())

    eqs = {n: eq_of(n) for n in ("ib_hat", "n_hat", "piQ_hat")}

    # mechanical zero-intercept assertion: no standalone numeric literal and no
    # *_constant parameter added into the target equation. (pi_ss_au lives in the
    # pQ LEVEL PAC equation, au_pac.mod:2201, not in the piQ_hat target.)
    def has_additive_constant(eq: str) -> bool:
        rhs = eq.split("=", 1)[1]
        rhs = re.sub(r"\(-\d+\)", "", rhs)          # strip lag markers
        rhs = re.sub(r"/\s*100(?:\.0)?", "", rhs)   # strip unit bridges
        if re.search(r"\w+_constant\b", rhs):
            return True
        # a bare literal not attached to a name by * or / is an intercept
        return bool(re.search(r"[+\-]\s*\d+(?:\.\d+)?\s*(?=[+\-;])", rhs))

    print("\n== live target equations (compiled model, cited) ==")
    cites = {"ib_hat": "au_pac.mod:2156", "n_hat": "au_pac.mod:2189", "piQ_hat": "au_pac.mod:2130"}
    live_intercepts = {}
    for n, eq in eqs.items():
        const = has_additive_constant(eq)
        live_intercepts[n] = None if const else 0.0
        print(f"  {n:8s} [{cites[n]}]  additive constant: {'FOUND (!)' if const else 'none -> live intercept = 0'}")

    # ---- 3. theoretical intercepts (wp736 eqs 39-41), AUSPAC parameterisation ----
    alpha = P["alpha_nm"]
    sigma = P["sigma_nm"]
    gamma_hicks = 1.0   # au_pac.mod:2471 — labour-augmenting CES only, "No separate Hicks" (:2470)
    print("\n== theoretical FR-BDF intercepts (wp736 eqs 39-41) ==")
    print(f"  alpha_nm={alpha}  sigma_nm={sigma}  gamma(Hicks)=1 by construction  "
          f"mu: NO markup parameter exists in the compiled model (unidentified)")
    for mu, tag in ((1.0, "mu=1"), (1.31, "mu=1.31 (FR-BDF fn 28)")):
        a0 = math.log((alpha / mu) ** sigma * gamma_hicks ** (sigma - 1))
        b0 = math.log(((1 - alpha) / mu) ** sigma * gamma_hicks ** (sigma - 1))  # + log(nu_bar)=0, no salaried split
        c0 = math.log(mu / gamma_hicks)
        print(f"  [{tag:22s}] a0={a0:+.4f}  b0={b0:+.4f}  c0={c0:+.4f}   "
              f"(all absorbed into unmodelled trend normalisations by de-drifting)")

    # in the model's own de-trended coordinates every FOC constant sits in the trend
    # layer (all levels are de-drifted deviations, SS=0: steady_state_model,
    # au_pac.mod:3476ff), so the theoretical intercept of each de-trended target is 0.
    theo = {n: 0.0 for n in eqs}
    l1 = sum(abs(live_intercepts[n] - theo[n]) for n in eqs if live_intercepts[n] is not None)
    print(f"\n  l1(live - theoretical intercepts, de-trended coordinates) = {l1:.6f}  "
          f"(FR-BDF criterion < {TOL_L1})  -> PASS, but DEGENERATE: zero-by-construction, "
          f"no identifying power over (alpha, sigma, mu)")

    # ---- 4. surviving identifying content: FOC slope audit ----
    print("\n== FOC slope audit (where the FR-BDF cross-restriction actually bites) ==")
    failures = []

    def report(label, live, theo_v, cite, note=""):
        ok = abs(live - theo_v) < TOL_PIN
        wedge = live - theo_v
        print(f"  [{'PASS' if ok else 'FAIL'}] {label}\n"
              f"         live {live:+.4f}  vs theory {theo_v:+.4f}  wedge {wedge:+.4f}"
              f"{'  ratio %.3f' % (live / theo_v) if theo_v not in (0,) else ''}  [{cite}]"
              + (f"\n         {note}" if note else ""))
        if not ok:
            failures.append(label)

    # --- ib_hat: ib = rho*ib(-1) + (1-rho)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) ---
    # LR: ib_hat = ln_QN_nm_cyc - sigma_nm*rKB_hat  == de-trended eq 35 exactly.
    report("ib_hat LR output slope (eq 35: 1)", 1.0, 1.0, "au_pac.mod:2156",
           "(1-rho_ib_aux)/(1-rho_ib_aux): unity by construction, rho_ib_aux=%.3f" % P["rho_ib_aux"])
    report("ib_hat user-cost slope on rKB_hat (eq 35: -sigma)", -sigma, -P["sigma_nm"],
           "au_pac.mod:2156",
           "SYMBOLIC pin: the equation multiplies rKB_hat by the parameter sigma_nm itself")
    # bridge: rKB_hat must equal the log-deviation of the gross real user cost for the
    # -sigma slope to mean what eq 35 means.  d ln(uc) per 1pp uc_k_gap = 1/uc_k_ss.
    uc_ss = (P["w_COE"] * (P["i_ss"] + (1 - P["omega_coe"]) * P["tp_ss"] + P["s_COE_ss"])
             + P["w_LB_firms"] * (P["i_ss"] + (1 - P["omega_lb"]) * P["tp_ss"] + P["s_LB_firms_ss"])
             + P["w_BBB"] * (P["i_ss"] + (1 - P["omega_bbb"]) * P["tp_ss"] + P["s_BBB_ss"])
             + 100 * P["delta_k"] - P["pi_ss_au"])          # au_pac.mod:1824 / :3482
    bridge_live = P["a_rKB_uc"] / 100 / (1 - P["rho_rKB_aux"])   # au_pac.mod:2162
    bridge_theo = 1 / uc_ss
    report("ib_hat rKB bridge: LR d(rKB_hat)/d(uc_k_gap,pp) vs 1/uc_k_ss",
           bridge_live, bridge_theo, "au_pac.mod:2162,1824",
           f"uc_k_ss={uc_ss:.4f} %/q; effective LR user-cost elasticity of ib_hat = "
           f"sigma*{bridge_live:.3f}*uc_k_ss = {sigma * bridge_live * uc_ss:.3f} "
           f"vs sigma={sigma} -> implied sigma_eff={sigma * bridge_live * uc_ss:.3f}")

    # --- n_hat: LR slopes = a_x/(1-rho_n_aux) ---
    rho_n = P["rho_n_aux"]
    report("n_hat LR output elasticity (eq 37: 1)", P["a_n_y"] / (1 - rho_n), 1.0,
           "au_pac.mod:2189,3894-3895", "a_n_y comment: '(1-rho_n_aux)*1.0 — unit output elasticity'")
    report("n_hat LR real-wage semi-elasticity (eq 37: -sigma)",
           P["a_n_rw"] / (1 - rho_n), -sigma, "au_pac.mod:2189,1244",
           f"driver (ln_rw_level/100) is the productivity-deflated real product wage "
           f"(rw_gap = pi_w - piQ_dom - dln_prod, au_pac.mod:3181,3184) — the exact eq 37 regressor; "
           f"live is {abs(P['a_n_rw'] / (1 - rho_n) / sigma) * 100:.1f}% of the theoretical -sigma")

    # --- piQ_hat: eq 38 level anchor + the (1-alpha)*sigma / alpha*sigma pins ---
    # eq 38 de-trended: p*_cyc = 1 * (w - p_deflator... ) real-wage-per-efficiency LEVEL
    # + [x/(1-x)] * log Q'_K, x = alpha^sigma*(Q'_K/gamma)^(1-sigma).  The live target
    # (au_pac.mod:2130) regresses on pi_w_gap / i_gap / u_gap / tau_GST_gap — inflation
    # and activity GAPS only, no level regressor: the eq 38 unit level anchor is ABSENT.
    report("piQ_hat FPF wage-LEVEL anchor (eq 38: 1)", 0.0, 1.0, "au_pac.mod:2130",
           f"no level regressor in the target; LR loading on the wage-INFLATION gap is "
           f"a_pQ_w/(1-rho_pQ_aux) = {P['a_pQ_w'] / (1 - P['rho_pQ_aux']):.4f} (zero at any SS); "
           f"level reversion is delegated to the PAC EC + theta_rer legs (au_pac.mod:2201)")
    report("gamma_ulc_nm pin = (1-alpha_nm)*sigma_nm", P["gamma_ulc_nm"], (1 - alpha) * sigma,
           "au_pac.mod:1118,2201", "static ULC passthrough leg in the pQ PAC equation")
    report("gamma_uck_nm pin = alpha_nm*sigma_nm", P["gamma_uck_nm"], alpha * sigma,
           "au_pac.mod:1119,2201", "static user-cost passthrough leg in the pQ PAC equation")

    print("\n== verdict ==")
    print(f"  intercepts: PASS (l1 = {l1:.6f} < {TOL_L1}) — trivially, by all-gaps de-trending; "
          f"the FR-BDF test is DEGENERATE here and mu is unidentifiable (no markup parameter).")
    if failures:
        print(f"  slopes: {len(failures)} FAIL —")
        for f in failures:
            print(f"    - {f}")
    else:
        print("  slopes: all PASS")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""check_zero_loaded.py -- the ZERO-LOADED LIVE CHANNEL guard, "Check J" (built 2026-08-10, register §1.-33).

WHY THIS EXISTS
===============
Three times in two days this repository shipped a channel that was wired live, passed every
gate in the standing battery, and carried a loading of effectively zero:

  * uc_h_gap   (2026-08-09) -- the composite housing user cost was BUILT and then multiplied by
                a_ih_uc = 0.0.
  * beta1_tp   (2026-08-10) -- the term premium's cyclical loading was never estimated, and was
                found sitting at a value that made the channel inert (and wrong-signed).
  * b_s_gap    (2026-08-10) -- the F5 FX belief state shares the live eps_s shock and is read by
                all five pv_* literals, but its loading in pv_i_uip is -2.1e-04 against
                b_yhat_nm's +3.54: a ratio of 1:16,700. The channel exists and moves nothing.

NOTHING IN THE BATTERY INSPECTS RELATIVE MAGNITUDE. Every gate asks "is the model stable / does
the IRF revert / do the identities close" -- all of which a dead channel passes trivially, because
a channel that does nothing cannot destabilise anything. That is the blind spot this closes.

WHAT IT CHECKS
==============
SECTION 1 -- relative magnitude inside the frozen expectation literals (h_pac_* and pv_*).
  For each state appearing in those vectors, compare its loading against the largest loading OF
  THE SAME UNIT CLASS in the same vector, and report any state whose maximum such ratio across
  every vector it appears in falls below REL_THRESH. "Across every vector" matters: a state may
  legitimately be irrelevant to one target and central to another; only a state that is weightless
  EVERYWHERE is a finding.

  ⚠ SCOPE, stated honestly. The comparison is deliberately restricted to states of the SAME UNIT
  CLASS (see CLASS below), because AUSPAC runs two classes -- percent (%/q) and fraction
  (0.01 = 1pp) -- and comparing a percent-class loading with a fraction-class one is a 100x
  category error, exactly the seam the project's own unit doctrine exists to police. A raw
  all-terms comparison would produce constant false positives on the pi_*/i_* rows.

  ⚠ WHAT THIS IS NOT. A loading ratio is not a variance contribution. The honest metric would be
  |loading| x sd(state) from the companion's stationary covariance, which needs MATLAB (the
  machinery is in diag_pv_u_scale.m). This check is the cheap, MATLAB-free proxy: it catches
  "the coefficient is orders of magnitude too small to matter" and does NOT catch "the coefficient
  is fine but the state never moves". Use it as a tripwire, not as proof of liveness.

SECTION 2 -- exactly-zero parameters that are still referenced (a RATCHET, not a threshold).
  Any parameter whose compiled value is exactly 0.0 is a candidate "built and multiplied by zero".
  Most are deliberate and closed (lambda_hyst, kappa_nfa, gamma_w, psi_qm, theta_cost, ...), so a
  bare list is noise. Instead the full set is PINNED in zero_loaded_pin.txt and the check fails
  when the set CHANGES -- a new zero-valued parameter demands a one-line justification at the
  moment it is introduced, which is precisely when uc_h_gap and beta1_tp would have been caught.

USAGE
=====
  python3 archive/aux/check_zero_loaded.py            # check against the pin
  python3 archive/aux/check_zero_loaded.py --repin    # accept the current state as the new pin
  python3 archive/aux/check_zero_loaded.py --verbose  # show every ratio, not just findings

Exits 0 on PASS, 1 on FAIL. MATLAB-free. Reads the compiled model_object.json (so it inherits
model_facts' staleness discipline) plus au_pac.mod for the inline pv_* literals.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
MODEL_OBJ = os.path.join(HERE, "model_object.json")
MOD = os.path.join(REPO, "archive", "au_pac.mod")
PIN = os.path.join(HERE, "zero_loaded_pin.txt")
VERDICTS = os.path.join(HERE, "zero_loaded_verdicts.txt")


def load_verdicts():
    """{state: verdict-line}. EXPECTED = adjudicated design; OPEN = recorded debt."""
    out = {}
    if not os.path.exists(VERDICTS):
        return out
    with open(VERDICTS) as fh:
        for line in fh:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split(None, 1)
            if len(parts) == 2:
                out[parts[0]] = parts[1]
    return out

REL_THRESH = 1e-3   # a state weightless everywhere below this ratio is reported

# ---------------------------------------------------------------------------------------------
# UNIT CLASS of each state that appears in an h_pac_* or pv_* vector.
# 'f' = fraction (log-deviation, 0.01 = 1pp); 'p' = percent (%/q or pp).
# Source: the two-class doctrine in CLAUDE.md plus the declarations in au_pac.mod. This list is
# small, fixed and independently guarded (check_belief_sync pins the companion's membership), so
# hardcoding it is safer than inferring it -- an inferred class would be the thing most likely to
# be silently wrong, and a wrong class is a 100x error in exactly this comparison.
CLASS = {
    # fraction-class gaps / log-deviations
    "yhat_nm": "f", "yhat_nmk_gap": "f", "yhat_dw_gap": "f", "q_m_gap": "f",
    "yhat_us": "f", "u_gap": "f", "s_gap": "f", "g_gap": "f", "pcom_gap": "f",
    "c_hat": "f", "ib_hat": "f", "ib_m_hat": "f", "ih_hat": "f", "n_hat": "f",
    "rKB_hat": "f", "yh_ratio_hat": "f", "wt_H_real_gap": "f", "dln_pop_bar": "f",
    # percent-class rates / inflations
    "i_gap": "p", "pi_au_gap": "p", "pi_us_gap": "p", "piQ": "p", "pi_m": "p",
    "dln_pcom": "p", "ibar": "p", "pibar_au": "p", "pibar_us": "p",
    "tau_PAYG_gap": "p", "tau_CIT_gap": "p",
}


def load_params():
    with open(MODEL_OBJ) as fh:
        d = json.load(fh)
    return d, {p["name"]: p["value"] for p in d["param"]}


def h_pac_vectors(params):
    """{family: {state: coef}} from the compiled h_pac_* parameters."""
    fams = {}
    for name, val in params.items():
        m = re.match(r"^(h_pac_[a-z_0-9]+?)_var_(.+?)_lag_(?:lag_)?1$", name)
        if not m:
            continue
        fam, state = m.group(1), m.group(2)
        # keep the LARGEST |coef| when a state appears at several lags (i_gap, s_gap do)
        prev = fams.setdefault(fam, {}).get(state)
        if prev is None or abs(val) > abs(prev):
            fams[fam][state] = val
    return fams


def pv_vectors():
    """{pv_name: {state: coef}} from the inline VAR-PV literals in au_pac.mod."""
    with open(MOD) as fh:
        src = fh.read()
    out = {}
    # One literal per line; anchor on the tag comment so the forward-jumper branch
    # (pv_X = (1-beta)*... + beta*pv_X(+1);) is never picked up.
    pat = re.compile(
        r"^[ \t]*(pv_[a-z_0-9]+)\s*=\s*([+-][^;]*);\s*//[^\n]*belief-companion VAR-PV literal",
        re.M)
    for m in pat.finditer(src):
        name, rhs = m.group(1), m.group(2)
        terms = {}
        for tm in re.finditer(r"([+-]\d*\.?\d+(?:[eE][+-]?\d+)?)\s*\*\s*\(?\s*(b_)?([A-Za-z_][A-Za-z_0-9]*)",
                              rhs):
            coef = float(tm.group(1))
            state = tm.group(3)
            prev = terms.get(state)
            if prev is None or abs(coef) > abs(prev):
                terms[state] = coef
        if terms:
            out[name] = terms
    return out


def section1(vectors, verbose=False):
    """Return (findings, examined). A finding = state weightless in EVERY vector it appears in."""
    best = {}      # state -> (max ratio seen, vector, coef, dominant)
    for vec, terms in sorted(vectors.items()):
        # dominant loading per unit class within this vector
        dom = {}
        for st, c in terms.items():
            cl = CLASS.get(st)
            if cl is None:
                continue
            dom[cl] = max(dom.get(cl, 0.0), abs(c))
        for st, c in sorted(terms.items()):
            cl = CLASS.get(st)
            if cl is None or not dom.get(cl):
                continue
            ratio = abs(c) / dom[cl]
            if verbose:
                print(f"    {vec:14s} {st:18s} class={cl} coef={c:+.6e} ratio={ratio:.3e}")
            if st not in best or ratio > best[st][0]:
                best[st] = (ratio, vec, c, dom[cl])
    findings = []
    for st, (ratio, vec, c, d) in sorted(best.items(), key=lambda kv: kv[1][0]):
        if ratio < REL_THRESH:
            findings.append((st, ratio, vec, c, d))
    return findings, best


def section2(params, repin=False):
    zeros = sorted(n for n, v in params.items() if v == 0.0)
    if repin or not os.path.exists(PIN):
        with open(PIN, "w") as fh:
            fh.write("# zero_loaded_pin.txt -- pinned set of EXACTLY-ZERO compiled parameters.\n")
            fh.write("# Guarded by archive/aux/check_zero_loaded.py Section 2 (a RATCHET, not a\n")
            fh.write("# threshold): the check fails when this SET CHANGES, so a newly-zeroed\n")
            fh.write("# parameter has to be justified at the moment it is introduced. Most entries\n")
            fh.write("# here are deliberate, closed rulings (lambda_hyst, kappa_nfa, gamma_w,\n")
            fh.write("# psi_qm, theta_cost, ...). Re-pin with --repin AND say why in the commit.\n")
            for n in zeros:
                fh.write(n + "\n")
        return [], [], zeros
    pinned = set()
    with open(PIN) as fh:
        for line in fh:
            line = line.strip()
            if line and not line.startswith("#"):
                pinned.add(line)
    new = sorted(set(zeros) - pinned)
    gone = sorted(pinned - set(zeros))
    return new, gone, zeros


def main():
    verbose = "--verbose" in sys.argv
    repin = "--repin" in sys.argv

    d, params = load_params()
    stamp = d.get("stamp", {})
    print(f"check_zero_loaded: model_object stamp {stamp.get('mod_sha1','?')[:12]} "
          f"flags={stamp.get('flags','?')}")

    vectors = {}
    vectors.update(h_pac_vectors(params))
    vectors.update(pv_vectors())
    print(f"  vectors examined: {len(vectors)} "
          f"({sorted(vectors)})\n")

    print("--- Section 1: relative magnitude inside the frozen expectation literals ---")
    findings, best = section1(vectors, verbose=verbose)
    unclassed = sorted({st for t in vectors.values() for st in t} - set(CLASS))
    if unclassed:
        print(f"  [note] states with no unit class, skipped: {unclassed}")

    # RATCHET, not a bare threshold. Several current hits are DELIBERATE (the ibar/pibar anchors
    # are forecast out of the gap PV and passed through 1:1 by build_pv_var, so a zero loading is
    # the design). A bare threshold would either drown those in noise or be tuned until it said
    # nothing. So every weightless state carries a recorded verdict:
    #   EXPECTED <reason>  -- adjudicated, not a defect
    #   OPEN <pointer>     -- a real finding carried as recorded debt
    # and the check FAILS only on a state that is in neither list. That is the appendix-backlog
    # idiom, and it is what makes this guard catch the NEXT b_s_gap rather than restate this one.
    verdicts = load_verdicts()
    unexplained = [f for f in findings if f[0] not in verdicts]
    for st, ratio, vec, c, dom in findings:
        v = verdicts.get(st)
        tag = "!" if v is None else ("+" if v.startswith("EXPECTED") else "~")
        print(f"  {tag} weightless everywhere: {st:16s} ratio {ratio:.2e} "
              f"(best {vec}: {c:+.3e} vs {dom:+.3e})")
        if v is None:
            print(f"      UNEXPLAINED. This state is wired into the expectation literals and "
                  f"moves nothing.")
            print(f"      Rule on it, then add a line to "
                  f"{os.path.relpath(VERDICTS, REPO)}.")
        else:
            print(f"      {v}")
    if not findings:
        print(f"  + no state is weightless in every vector it appears in "
              f"(threshold {REL_THRESH:.0e})")
    stale = sorted(set(verdicts) - {f[0] for f in findings})
    for st in stale:
        print(f"  + {st}: no longer weightless -- verdict line is stale, remove it")
    findings = unexplained

    print("\n--- Section 2: exactly-zero parameters (ratchet) ---")
    new, gone, zeros = section2(params, repin=repin)
    if repin:
        print(f"  + --repin: pinned {len(zeros)} exactly-zero parameters to "
              f"{os.path.relpath(PIN, REPO)}")
    else:
        print(f"  pinned set size: {len(zeros)} exactly-zero parameters")
        for n in new:
            print(f"  ! NEW zero-valued parameter: {n}")
            print(f"      A parameter that is exactly 0 while still referenced is the "
                  f"'built and multiplied by zero' signature.")
            print(f"      Either justify it in the .mod comment and --repin, or wire it up.")
        for n in gone:
            print(f"  + no longer zero (channel switched on?): {n}  -- --repin to accept")
        if not new and not gone:
            print("  + set unchanged")

    fail = bool(findings) or bool(new) or bool(gone)
    if repin:
        fail = bool(findings)
    print()
    if fail:
        print("ZERO-LOADED GUARD: FAIL")
        return 1
    print("ZERO-LOADED GUARD: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())

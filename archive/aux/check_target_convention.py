#!/usr/bin/env python3
"""check_target_convention.py -- the ECM-TARGET NAMING guard, "Check M" (built 2026-08-13).

WHY THIS EXISTS
===============
On 2026-08-13 a scoping document proposed adopting ECB-MC's `O`-prefix convention for
error-correction targets. It asserted, on the strength of a grep, that AUSPAC had ten such
targets across two conventions and that the `_star`/`_bar` families were "trends and never the
target of an error-correction".

Both halves were wrong, and wrong for a purely mechanical reason: the grep looked for
`X_star(-1) - ...` and the price-block targets are named `_star_LEVEL`, while `pcom_bar` and
`nfa_bar` appear with the target on the RIGHT of the minus. The model actually carries 25
error-correction targets across 7 naming conventions. A rename executed on that premise would
have missed 15 objects and silently left the model half-converted.

NOTHING IN THE BATTERY KNOWS WHAT AN ECM TARGET IS. Check E tests comment claims, Check J tests
loadings, Checks I/G test the prose -- but the set of long-run targets, which is the single most
load-bearing semantic category in a PAC model, is nowhere enumerated and nothing notices when it
grows. That is the blind spot this closes.

It also converts the one genuine ECB-MC virtue in this area -- a naming rule a machine can
enforce -- into something AUSPAC actually has, without paying for the rename.

WHAT IT CHECKS
==============
SECTION 1 -- `_hat` means PAC, exactly. FULLY MECHANICAL, no pin involved.
  AUSPAC declares six PAC expectation objects (pac_c, pac_ib_m, pac_ib_nm, pac_ih, pac_n_nm,
  pac_pQ_nm), one per satellite in archive/aux/. Their six error-correction targets are exactly
  the six `_hat` targets. This section asserts the bijection in both directions:
      (a) every behavioural equation carrying a pac_expectation_* addend error-corrects to a
          target named `*_hat`;
      (b) every error-correction target named `*_hat` sits in an equation that carries a
          pac_expectation_* addend.
  Direction (b) is what stops `_hat` drifting back into a generic "smoothed thing" suffix, and
  direction (a) is what stops a new PAC block being given an `_eq` target.

  This is the section with teeth. If it passes, `X_hat` is a RELIABLE signal that X has a belief
  satellite, a frozen h-vector, a kappa_*_gn term and a Tier-3 Leg A sync obligation.

  ⚠ SCOPE. A PAC equation may carry SEVERAL difference-shaped terms -- pQ_level_nm has both its
  EC to piQ_hat and the theta_rer competitiveness leg (pcm_aud_level(-1) - pQ_level_nm_cyc(-1)),
  which is an ordinary regressor, not a target. Direction (a) therefore requires AT LEAST ONE
  `_hat` target and does not attempt to decide which difference term is "the" error-correction.
  It catches a PAC block whose target is misnamed; it would not catch one with two `_hat` targets.

SECTION 2 -- the target inventory is a RATCHET, not a threshold.
  Every candidate error-correction target is re-derived from au_pac.mod and compared against the
  adjudicated inventory in target_convention_pin.txt. The check fails when the set CHANGES:
  a new target must be classified (which convention, and why) at the moment it is introduced,
  which is precisely when the fifteen invisible ones would have been caught.

  Candidate detection is deliberately OVER-INCLUSIVE -- it matches the shape `coef*(A(-1)-B(-1))`
  and the named-gap idiom `X_gap = A - B`, both of which also match things that are not
  error-corrections (a real interest rate is `(i(-1) - pi(-1))`, a ratio gap is `(a(-1) - b(-1))`).
  Those are not filtered heuristically; they are ADJUDICATED ONCE into the pin with a NOT-EC
  verdict and never fire again. Same doctrine as Check J: a ratchet fails on the NEXT case rather
  than restating the known ones.

SECTION 3 -- sanctioned suffixes.
  Every target with an EC verdict must carry a suffix from the sanctioned set, or be one of the
  explicitly adjudicated unsuffixed exceptions recorded in the pin.

SECTION 4 -- `_hat` is RESERVED. A ratchet over the known non-target uses.
  Section 1 can only police `_hat` on variables that ARE error-correction targets. Five endogenous
  variables use the suffix for something else entirely -- BLR_hat, MAPI_hat, MAPU_hat (AR(1)
  smoothed indicators) and rKB_hat, yh_ratio_hat (auxiliary companion states) -- and Section 1
  never reaches them, because they are not targets. Every one of them dilutes the signal Section 1
  works to guarantee.

  They were NOT renamed. Two of them (rKB_hat, yh_ratio_hat) are embedded in h_pac_* parameter
  names and declared in the satellites, so renaming means a full regen + Tier-3 Leg A for a purely
  cosmetic gain -- the same trade this repo rejected for the `o_` rewrite itself, and it would be
  inconsistent to accept it here. Instead the five are PINNED as HAT-KNOWN and a SIXTH is blocked.
  The dilution stops where it is rather than being argued about again.

WHAT THIS IS NOT
================
It does not check that a target is ECONOMICALLY the right long run, that the EC speed has the
right sign, or that the target is reachable. It checks that the set of targets is known and that
the names mean what the repo says they mean. A correctly-named target can still be wrong maths.

USAGE
=====
  python3 archive/aux/check_target_convention.py            # check against the pin
  python3 archive/aux/check_target_convention.py --repin    # accept current state as the new pin
  python3 archive/aux/check_target_convention.py --verbose  # show every candidate and its verdict

Exits 0 on PASS, 1 on FAIL. MATLAB-free; reads au_pac.mod only (no model_object.json), so it
cannot go stale and never needs a regen.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
MOD = os.path.join(REPO, "archive", "au_pac.mod")
PIN = os.path.join(HERE, "target_convention_pin.txt")

GREEN, RED, YEL, RST = "\033[32m", "\033[31m", "\033[33m", "\033[0m"

# suffix -> role. Order matters: longest/most specific first, because `_star_level` and
# `_star_gap` would both be shadowed by a bare `_star` entry if one were ever added.
SANCTIONED = [
    ("_star_level", "price-level ECM target"),
    ("_star_gap",   "gap-space trend anchor"),
    ("_target",     "fiscal/policy anchor"),
    ("_hat",        "PAC-block long-run target"),
    ("_eq",         "plain single-equation ECM equilibrium"),
    ("_bar",        "stochastic-trend EC anchor"),
]

# Verdict vocabulary for the pin file.
#   EC      -- a genuine error-correction target; must carry a sanctioned suffix
#   EC-UNS  -- a genuine EC target that is deliberately unsuffixed (adjudicated exception)
#   NOT-EC  -- shape-matched but not an error-correction (real rate, ratio gap, identity, ...)
#   HAT-KNOWN -- carries `_hat` but is not an EC target at all; grandfathered, Section 4
VERDICTS = ("EC", "EC-UNS", "NOT-EC", "HAT-KNOWN")

# Section 4: every `_hat` identifier in the model block. The trailing \b keeps this from matching
# inside an h_pac_* parameter name (`h_pac_c_var_yh_ratio_hat_lag_1` continues past `_hat`).
HAT_NAME = re.compile(r"\b([A-Za-z_][A-Za-z_0-9]*_hat)\b")


def strip_comments(text):
    """Drop Dynare // comments and /* */ blocks."""
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)
    return "\n".join(line.split("//")[0] for line in text.splitlines())


def model_block(text):
    """The text between `model(...)` / `model;` and its matching `end;`.

    Scoped deliberately: steady_state_model assigns every target to 0, which would otherwise
    flood the candidate set with `X = 0;` noise, and shocks/initval are irrelevant here.
    """
    m = re.search(r"^\s*model\s*(\([^)]*\))?\s*;", text, flags=re.M)
    if not m:
        return None
    rest = text[m.end():]
    e = re.search(r"^\s*end\s*;", rest, flags=re.M)
    return rest[:e.start()] if e else rest


def equations(block):
    """[(name, lhs, rhs)] for each `;`-terminated statement in the model block.

    @# preprocessor lines are dropped but their CONTENTS are kept, so every REGIME branch is
    parsed. That is intentional: a rename must be consistent in all three regimes, and a target
    that exists only in the forward branch is still a target.
    """
    block = "\n".join(l for l in block.splitlines() if not l.lstrip().startswith("@#"))
    out, name = [], None
    for chunk in block.split(";"):
        tag = re.search(r"\[[^\]]*name\s*=\s*'([^']+)'[^\]]*\]", chunk)
        if tag:
            name = tag.group(1)
        stmt = re.sub(r"\[[^\]]*\]", " ", chunk).strip()
        if not stmt or "=" not in stmt:
            continue
        lhs, _, rhs = stmt.partition("=")
        out.append((name, " ".join(lhs.split()), " ".join(rhs.split())))
        name = None
    return out


IDENT = r"[A-Za-z_][A-Za-z_0-9]*"
# (i) inline-difference idiom:  coef * ( A(-1) - B(-1) )   -- ECB-MC's own form
INLINE_EC = re.compile(r"\*\s*\(\s*(" + IDENT + r")\s*\(-1\)\s*-\s*(" + IDENT + r")\s*\(-1\)\s*\)")
# (ii) named-gap idiom:  X_gap = A - B;   -- the gap is a first-class endogenous
NAMED_GAP = re.compile(r"^(" + IDENT + r")\s*-\s*(" + IDENT + r")$")
PAC_EXP = re.compile(r"\bpac_expectation_" + IDENT)


def term_is_negated(rhs, at):
    """True if the term containing position `at` enters the RHS with a leading minus.

    Walks left from the match tracking parenthesis depth and stops at the first +/- seen at
    depth 0, so a minus nested inside a compound coefficient -- `- (1 - rho_s)*alpha_s_nfa*(...)`
    -- is not mistaken for the term's own sign.
    """
    depth = 0
    for ch in reversed(rhs[:at]):
        if ch == ")":
            depth += 1
        elif ch == "(":
            if depth == 0:
                return False        # we are inside a bracket; term starts here
            depth -= 1
        elif depth == 0 and ch in "+-":
            return ch == "-"
    return False


def candidates(eqs):
    """{target: [(equation-name, corrected-variable, idiom)]} over both idioms.

    DIRECTION, inline idiom. An error-correction must pull the variable TOWARD the target, so
    the whole term must carry the sign of (target - variable). A term entering with `+` therefore
    has the target on the LEFT of the minus (`+b0_c*(c_hat(-1)-ln_c_level(-1))`) and one entering
    with `-` has it on the RIGHT (`-lambda_ph*(ph_gap(-1)-ph_eq(-1))`). That is forced by the
    algebra, not a naming heuristic, and getting it wrong is exactly how the 2026-08-13 scoping
    pass lost ph_eq, pcom_bar, nfa_bar and h_star_gap.

    DIRECTION, named-gap idiom. No such constraint exists -- a gap is only a definition, and both
    orientations are in use (`x_gap = ln_x_eq - ln_x_level` is target-minus-actual, while
    `pcom_gap = pcom_level - pcom_bar` is actual-minus-target). The shape cannot decide it, so
    BOTH operands are emitted as candidates and adjudication picks. Guessing here would silently
    re-introduce the very error this guard was built to catch.
    """
    found = {}
    for name, lhs, rhs in eqs:
        for m in INLINE_EC.finditer(rhs):
            left, right = m.group(1), m.group(2)
            tgt, corrected = ((right, left) if term_is_negated(rhs, m.start())
                              else (left, right))
            found.setdefault(tgt, []).append((name or lhs, corrected, "inline"))
        m = NAMED_GAP.match(rhs)
        if m and lhs.endswith("_gap"):
            a, b = m.group(1), m.group(2)
            found.setdefault(a, []).append((name or lhs, b, "named-gap?"))
            found.setdefault(b, []).append((name or lhs, a, "named-gap?"))
    return found


def pac_equations(eqs):
    """Behavioural equations carrying a pac_expectation_* ADDEND.

    Equations whose LHS is itself a pac_expectation_* are excluded: those are the object's own
    definition (the REGIME=1 forward recursion, and pac_expectation_pac_ih's kappa_pac_ih line),
    not a behavioural equation error-correcting to a target.
    """
    return [(n, l, r) for (n, l, r) in eqs
            if PAC_EXP.search(r) and not l.startswith("pac_expectation_")]


def classify(name):
    for suf, role in SANCTIONED:
        if name.endswith(suf):
            return suf, role
    return None, None


def load_pin():
    """{target: (verdict, note)}."""
    out = {}
    if not os.path.exists(PIN):
        return out
    with open(PIN) as fh:
        for line in fh:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = [p.strip() for p in line.split("|", 2)]
            if len(parts) >= 2 and parts[1] in VERDICTS:
                out[parts[0]] = (parts[1], parts[2] if len(parts) > 2 else "")
    return out


def write_pin(cands, pin, hat_known=()):
    lines = [
        "# target_convention_pin.txt -- the adjudicated ECM-target inventory (Check M).",
        "#",
        "# One line per candidate error-correction target found in archive/au_pac.mod, in the form",
        "#     <name> | <verdict> | <note>",
        "# Verdicts:",
        "#   EC      genuine error-correction target; must carry a sanctioned suffix",
        "#   EC-UNS  genuine EC target, deliberately unsuffixed (adjudicated exception)",
        "#   NOT-EC  shape-matched but not an error-correction (real rate, ratio gap, identity)",
        "#",
        "# This is a RATCHET. A new candidate fails the check until it is classified here, which",
        "# forces the question 'which convention does this target belong to?' at the moment the",
        "# target is introduced -- the moment at which it is cheapest to answer.",
        "#",
        "# Re-pin with: python3 archive/aux/check_target_convention.py --repin",
        "",
    ]
    for tgt in sorted(cands):
        verdict, note = pin.get(tgt, ("", ""))
        if not verdict:
            suf, role = classify(tgt)
            verdict = "EC" if suf else "NOT-EC"
            note = role if suf else "UNCLASSIFIED -- adjudicate this line"
        lines.append(f"{tgt} | {verdict} | {note}")
    if hat_known:
        lines += ["", "# ---- Section 4: `_hat` on something that is NOT an EC target (grandfathered) ----"]
        for h in sorted(hat_known):
            note = pin.get(h, ("", "UNCLASSIFIED -- adjudicate this line"))[1]
            lines.append(f"{h} | HAT-KNOWN | {note}")
    with open(PIN, "w") as fh:
        fh.write("\n".join(lines) + "\n")


def main():
    repin = "--repin" in sys.argv
    verbose = "--verbose" in sys.argv
    # --mod PATH: check a copy instead of archive/au_pac.mod. Exists so the guard's own
    # falsification tests can mutate a scratch model without touching the real one.
    mod = MOD
    if "--mod" in sys.argv:
        mod = sys.argv[sys.argv.index("--mod") + 1]
    global PIN
    if "--pin" in sys.argv:
        PIN = sys.argv[sys.argv.index("--pin") + 1]

    try:
        with open(mod) as fh:
            raw = fh.read()
    except OSError as exc:
        print(f"{RED}[target-conv] cannot read {mod}: {exc}{RST}")
        return 1

    block = model_block(strip_comments(raw))
    if block is None:
        print(f"{RED}[target-conv] no model block found in {mod}{RST}")
        return 1

    eqs = equations(block)
    cands = candidates(eqs)
    pin = load_pin()
    failures = []

    # ---- SECTION 1: the `_hat` <-> PAC bijection (mechanical, pin-independent) ----
    pac_eqs = pac_equations(eqs)
    pac_targets = set()
    for name, lhs, rhs in pac_eqs:
        tgts = [t for t, _ in INLINE_EC.findall(rhs)]
        hat = [t for t in tgts if t.endswith("_hat")]
        pac_targets.update(hat)
        if not hat:
            shapes = ", ".join(f"'{t}'" for t in tgts) or "none at all"
            failures.append(
                f"S1(a) PAC equation '{name or lhs}' carries a pac_expectation addend but "
                f"error-corrects to no *_hat target (difference terms found: {shapes}). In "
                f"AUSPAC `_hat` MEANS 'this target has a belief satellite, a frozen h-vector, a "
                f"kappa_*_gn term and a Tier-3 Leg A obligation'. Rename the target, or if this "
                f"genuinely is not a PAC block, remove the pac_expectation addend.")

    # equation lookup for direction (b)
    eq_of = {}
    for name, lhs, rhs in eqs:
        for t, _ in INLINE_EC.findall(rhs):
            eq_of.setdefault(t, []).append((name or lhs, rhs))
    for tgt in sorted(cands):
        if not tgt.endswith("_hat"):
            continue
        if tgt in pac_targets:
            continue
        where = ", ".join(n for n, _ in eq_of.get(tgt, [])) or "?"
        failures.append(
            f"S1(b) '{tgt}' is an error-correction target named *_hat but its equation "
            f"({where}) carries no pac_expectation_* addend, so it is not a PAC block. "
            f"`_hat` must not be reused as a generic 'smoothed/latent' suffix -- that is the "
            f"drift this guard exists to stop. Rename it, or wire the PAC block.")

    # ---- SECTION 2: the inventory ratchet ----
    # ---- SECTION 4: `_hat` is reserved; the non-target uses are a ratchet ----
    # Every `_hat` identifier in the model block, minus those that ARE error-correction targets
    # (Section 1 already polices those). What remains is the dilution set.
    hat_all = set(HAT_NAME.findall(block))
    hat_known = sorted(hat_all - {t for t in cands if t.endswith("_hat")})

    if repin:
        write_pin(cands, pin, hat_known)
        print(f"{GREEN}[target-conv] re-pinned {len(cands)} candidate targets -> "
              f"{os.path.relpath(PIN, REPO)}{RST}")
        unclassified = [t for t in cands if t not in pin]
        if unclassified:
            print(f"{YEL}  {len(unclassified)} NEW candidate(s) written with a provisional "
                  f"verdict -- adjudicate them by hand:{RST}")
            for t in sorted(unclassified):
                print(f"{YEL}    {t}{RST}")
        return 0

    if not pin:
        print(f"{YEL}[target-conv] no pin at {os.path.relpath(PIN, REPO)}; "
              f"create it with --repin. Skipped Sections 2-3.{RST}")
    else:
        # HAT-KNOWN entries are Section 4's business, not Section 2's: they are named in the pin
        # because they carry `_hat`, not because they were ever error-correction candidates.
        cand_pin = {k for k, v in pin.items() if v[0] != "HAT-KNOWN"}
        new = sorted(set(cands) - set(pin))
        gone = sorted(cand_pin - set(cands))
        for t in new:
            suf, role = classify(t)
            hint = (f"it carries the sanctioned suffix '{suf}' ({role}), so it is probably EC"
                    if suf else
                    "it carries NO sanctioned suffix -- either rename it or record it as EC-UNS "
                    "with a reason")
            failures.append(
                f"S2 NEW error-correction target '{t}' is not in the pin. Classify it: {hint}. "
                f"Then re-pin.")
        for t in gone:
            failures.append(
                f"S2 pinned target '{t}' no longer appears in au_pac.mod. If it was removed or "
                f"renamed deliberately, re-pin; if not, an error-correction has been dropped.")

        # ---- SECTION 3: sanctioned suffixes on everything adjudicated EC ----
        for tgt in sorted(set(cands) & set(pin)):
            verdict, note = pin[tgt]
            if verdict != "EC":
                continue
            suf, _ = classify(tgt)
            if suf is None:
                failures.append(
                    f"S3 '{tgt}' is pinned as a genuine EC target but carries no sanctioned "
                    f"suffix ({', '.join(s for s, _ in SANCTIONED)}). Either rename it, or "
                    f"change its verdict to EC-UNS with a recorded reason.")

        # ---- SECTION 4 verdicts ----
        for h in hat_known:
            if pin.get(h, ("", ""))[0] != "HAT-KNOWN":
                failures.append(
                    f"S4 NEW non-target use of `_hat`: '{h}' carries the suffix but is not an "
                    f"error-correction target, so Section 1 cannot police it. `_hat` is RESERVED "
                    f"for the six PAC-block targets -- every other use dilutes the one signal "
                    f"this guard exists to guarantee. Rename it (preferred), or if it is "
                    f"genuinely unavoidable, pin it HAT-KNOWN with a reason.")
        for h in sorted({k for k, v in pin.items() if v[0] == "HAT-KNOWN"} - set(hat_known)):
            failures.append(
                f"S4 '{h}' was pinned HAT-KNOWN but no longer appears as a non-target `_hat` "
                f"name. If it was renamed or promoted to a real PAC target, re-pin.")

    if verbose:
        print(f"[target-conv] {len(cands)} candidates, {len(pac_eqs)} PAC equations, "
              f"{len(pac_targets)} PAC targets")
        for tgt in sorted(cands):
            v = pin.get(tgt, ("NEW", ""))[0]
            suf, role = classify(tgt)
            sites = "; ".join(f"{n} [{idiom}] corrects {c}" for n, c, idiom in cands[tgt])
            print(f"  {tgt:<24} {v:<7} {suf or '(none)':<12} {role or '':<38} {sites}")

    if failures:
        print(f"\n{RED}==== ECM-target convention gate (Check M): BLOCKED "
              f"({len(failures)} finding) ===={RST}")
        for f in failures:
            print(f"{RED}  ! {f}{RST}")
        print(f"\n  The convention is documented in research/AU_PAC_MODEL_RATIONALE.md "
              f"('ECM target naming').")
        print(f"  Adjudicate, then: python3 archive/aux/check_target_convention.py --repin")
        print(f"  Bypass (not recommended): AUSPAC_SKIP_HOOKS=1 git commit ...\n")
        return 1

    print(f"{GREEN}[target-conv] Check M PASS ({len(cands)} candidates, {len(pac_targets)}/6 PAC "
          f"targets, bijection holds; {len(hat_known)} grandfathered `_hat` non-targets).{RST}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

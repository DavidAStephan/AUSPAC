#!/usr/bin/env python3
"""check_satellite_fidelity.py -- the SATELLITE-vs-LIVE guard, "Check N" (built 2026-08-13).

WHY THIS EXISTS
===============
On 2026-08-13 the mining-investment PAC companion was found to be WRONG-SIGNED on the permanent
terms-of-trade channel. `aux_business_inv_m.mod` modelled its target as AR(0.694) toward
`+A*pcom_gap`, implying d(target)/d(pcom_gap) = +0.003044, where the LIVE map
`ib_m_hat = A*pcom_level` implies -A*lambda_pcom = -0.000995. Under a PERMANENT shock pcom_gap goes
NEGATIVE while pcom_level climbs, so mining investment FELL for ~6 quarters after a permanent
commodity-price IMPROVEMENT -- and aggregate GDP settled 0.042% LOWER after a permanent
terms-of-trade GAIN. (Register 1.-43; fixed in 87f993ed.)

*** THE GUARD GAP THAT ALLOWED IT ***

  Tier-3 Leg A verifies that the h-vector spliced into au_pac.mod matches what the satellite
  CURRENTLY PRODUCES. Nothing verified that the SATELLITE matches the LIVE MODEL.

Those are different questions and only the first had a guard. Leg A passed 10/10 throughout, and
would keep passing however far a satellite's specification drifted from au_pac.mod. Check J cannot
see it either: it compares loadings WITHIN a vector, so a vector that is internally sensible but
externally mis-specified is invisible. This check closes that gap.

WHAT IT CHECKS
==============
SECTION 1 -- shared parameter VALUES must agree.
  A parameter name declared with a numeric value in BOTH a satellite and au_pac.mod must carry the
  SAME value. This is Check K's doctrine (the PV-beta duplication) generalised from build_pv_var.m
  to the six belief satellites. It would have caught `rho_pcomgap`, which is 0.745 in au_pac.mod
  (dead there) and 0.90 in aux_business_inv_m.mod (load-bearing there) -- a reader taking 0.745 as
  the model's commodity-gap persistence would be wrong.

SECTION 2 -- the companion must be able to SEE the live target's drivers.
  For each of the six PAC blocks, the endogenous variables referenced by the LIVE target equation
  in au_pac.mod are compared against the state list the satellite declares. A live driver the
  companion does not carry is a driver the h-vector cannot price. This is the F1 defect in its
  general form: `pcom_level`/`pcom_bar` were in the live ib_m_hat and in NO satellite.

  ⚠ SCOPE, stated honestly. Satellites are deliberately SIMPLIFIED approximations of the live
  target -- c_hat's companion aggregates sector gaps the host writes out longhand, n_hat's drops
  the real-wage leg. So a missing driver is NOT automatically a defect, and this section is a
  RATCHET over an adjudicated list, not a threshold. It fails on a NEW omission, which is the
  moment the question "can the h-vector still price this?" is cheapest to answer.

  ⚠ WHAT THIS IS NOT. Set membership is not specification equivalence. A companion carrying the
  right STATES can still load them with the wrong SIGN -- which is exactly what F1 did once
  pcom_gap was present. This section would have caught F1 (the trend states were absent), but it
  cannot catch a sign error among states that are all present. That needs the arithmetic in
  register 1.-43, and no cheap guard replaces it.

SECTION 3 -- parameters declared but read by no equation (a RATCHET).
  Dynare prints exactly this on every build ("Parameter(s) ... not used in the model") and NOTHING
  in the repo consumes it. 99 were outstanding when this was written. It is strictly stronger than
  find_dead_names.py for this question: that tool asks "is the name mentioned anywhere in 391
  sources?" and so counts a comment or an estimator mention as liveness, whereas Dynare asks "does
  an equation read it?". The h_pac_* family shield -- added to suppress 43 false positives -- is
  precisely what hides the genuinely-unread ones. Recomputed here from the .mod directly, so it is
  MATLAB-free and needs no build log.

⚠ S1 COMPARES AGAINST THE **BARE** LIVE SCALAR, AND THAT IS ITS STANDING BLIND SPOT.
  A satellite coefficient is legitimately allowed to equal a live EXPRESSION rather than a live
  name, and S1 cannot see the difference -- it will report a divergence that is not one. All three
  shapes bit in a single 2026-08-18 pass (register 1.-55):
    - a DERIVED SUM.    w_qn_nm 0.6043 vs live 0.583 -- the satellites carry no agriculture state,
                        so 0.6043 IS live (w_qn_nm + w_qn_ag), the very sum au_pac.mod:2048 writes
                        in the live belief block.
    - a UNITS BRIDGE.   a_n_y "1.72x too small" -- live reads (yhat_nm_dem/w_qn_nm), an un-weighting
                        of a VA-weighted gap, so both sides in fact load 0.257 identically.
    - an OBJECT DIFFERENCE. a_c_y 0.0 vs live 1.0 -- live's base is de-drifted POTENTIAL output and
                        the companion's aggregation is an output GAP; the two are NEGATIVELY
                        correlated, so the companion's zero is correct and syncing would be wrong.
  So when adjudicating an S1 finding: first identify the live EXPRESSION the satellite coefficient
  stands in for, not just the live number -- and RECORD THAT EXPRESSION in the pin note. A pin that
  says only "satellite X vs live Y" cannot be re-audited without redoing the whole derivation.

USAGE
=====
  python3 archive/aux/check_satellite_fidelity.py            # check against the pin
  python3 archive/aux/check_satellite_fidelity.py --repin    # accept current state as the new pin
  python3 archive/aux/check_satellite_fidelity.py --verbose  # show every comparison

Exits 0 on PASS, 1 on FAIL. MATLAB-free; reads au_pac.mod and archive/aux/aux_*.mod only, so it
cannot go stale and never needs a regen.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
MOD = os.path.join(REPO, "archive", "au_pac.mod")
PIN = os.path.join(HERE, "satellite_fidelity_pin.txt")

GREEN, RED, YEL, RST = "\033[32m", "\033[31m", "\033[33m", "\033[0m"
TOL = 1e-9

# satellite -> live target variable. The six regen_hpac.m compiles.
BLOCKS = [
    ("aux_consumption.mod",      "c_hat"),
    ("aux_housing_inv.mod",      "ih_hat"),
    ("aux_employment_nm.mod",    "n_hat"),
    ("aux_business_inv_nm.mod",  "ib_hat"),
    ("aux_pQ_nm.mod",            "piQ_hat"),
    ("aux_business_inv_m.mod",   "ib_m_hat"),
]

IDENT = r"[A-Za-z_][A-Za-z_0-9]*"


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)
    return "\n".join(l.split("//")[0] for l in text.splitlines())


def read(path):
    try:
        with open(path) as fh:
            return fh.read()
    except OSError:
        return None


def model_block(text):
    m = re.search(r"^\s*model\s*(\([^)]*\))?\s*;", text, flags=re.M)
    if not m:
        return None
    rest = text[m.end():]
    e = re.search(r"^\s*end\s*;", rest, flags=re.M)
    return rest[:e.start()] if e else rest


def declared(text, kind):
    """Names in every `kind` (var/varexo/parameters) declaration block."""
    out = set()
    for m in re.finditer(r"^\s*" + kind + r"\b(.*?);", text, flags=re.S | re.M):
        body = m.group(1)
        body = re.sub(r"\([^)]*\)", " ", body)      # drop (log_deflator = ...) options
        out.update(re.findall(IDENT, body))
    out.discard(kind)
    return out


_ONE_ASSIGN = r"\s*" + IDENT + r"\s*=\s*[-+0-9.eE]+\s*;"
_PURE_DECL_LINE = re.compile(r"(?:" + _ONE_ASSIGN + r")+\s*$")
_ASSIGN = re.compile(r"(" + IDENT + r")\s*=\s*([-+0-9.eE]+)\s*;")


def numeric_assignments(text):
    """{name: value} for `name = <literal>;` statements (comments already stripped).

    FIXED 2026-08-18 (register 1.-53 follow-up). This used to be
        re.match(r"^\\s*(IDENT)\\s*=\\s*([-+0-9.eE]+)\\s*;\\s*$", line)
    anchored ^...$, so a line carrying MORE THAN ONE assignment matched nothing and every
    parameter on it was skipped in silence. The satellites declare parameters in aligned
    multi-assignment rows, so that was the normal case, not an edge case: 265 satellite
    parameters -- including a_c_i, a_ih_i, a_n_pop and rho_pop -- were invisible to Section 1,
    whose entire job is "shared names must hold the same value". The guard was running at
    roughly a third of its stated coverage and reporting PASS.

    The line must still consist ONLY of assignments, which is what keeps model-block equations
    (whose RHS is an expression, not a literal) from matching; we now simply allow N of them per
    line instead of exactly one. Section 1 additionally requires a name to be a declared
    parameter of au_pac.mod before comparing, so steady-state variable initialisations are
    filtered out there regardless.
    """
    out = {}
    for line in text.splitlines():
        # strip_comments() removes /*..*/ and //.., but the satellites also use MATLAB-style `%`
        # line comments (aux_consumption.mod:71-73,80). Those lines carry a_c_y / a_c_i / a_c_pi /
        # rho_c_aux / rho_yh_aux, so leaving `%` in place would keep exactly the parameters this
        # fix exists to expose still hidden. Safe to split here because `//` is already gone, so
        # any surviving `%` is a real comment marker, not the "5%" inside a // comment.
        s = line.split("%")[0].strip()
        if not s or not _PURE_DECL_LINE.match(s):
            continue
        for m in _ASSIGN.finditer(s):
            try:
                out[m.group(1)] = float(m.group(2))
            except ValueError:
                pass
    return out


def tagged_equations(block):
    """{name: rhs} for `[... name='X'] X = rhs;` statements in a model block."""
    block = "\n".join(l for l in block.splitlines() if not l.lstrip().startswith("@#"))
    out, name = {}, None
    for chunk in block.split(";"):
        tag = re.search(r"\[[^\]]*name\s*=\s*'([^']+)'[^\]]*\]", chunk)
        if tag:
            name = tag.group(1)
        stmt = re.sub(r"\[[^\]]*\]", " ", chunk).strip()
        if not stmt or "=" not in stmt:
            continue
        lhs, _, rhs = stmt.partition("=")
        key = name or lhs.strip()
        # last definition wins (matches Dynare for repeated @#if branches)
        out[key] = " ".join(rhs.split())
        name = None
    return out


def load_pin():
    """{section: {key: note}}"""
    out = {"VALUE-OK": {}, "MISSING-OK": {}, "UNUSED-OK": {}}
    if not os.path.exists(PIN):
        return out
    for line in open(PIN):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        parts = [p.strip() for p in line.split("|", 2)]
        if len(parts) >= 2 and parts[0] in out:
            out[parts[0]][parts[1]] = parts[2] if len(parts) > 2 else ""
    return out


def main():
    repin = "--repin" in sys.argv
    verbose = "--verbose" in sys.argv

    au_raw = read(MOD)
    if au_raw is None:
        print(f"{RED}[sat-fidelity] cannot read {MOD}{RST}")
        return 1
    au = strip_comments(au_raw)
    au_block = model_block(au)
    if au_block is None:
        print(f"{RED}[sat-fidelity] no model block in au_pac.mod{RST}")
        return 1

    au_vals = numeric_assignments(au)
    au_params = declared(au, "parameters")
    au_eqs = tagged_equations(au_block)
    pin = load_pin()
    failures = []
    found = {"VALUE-OK": {}, "MISSING-OK": {}, "UNUSED-OK": {}}

    # ---- SECTION 1 & 2, per block ----
    for fname, target in BLOCKS:
        path = os.path.join(HERE, fname)
        raw = read(path)
        if raw is None:
            failures.append(f"S1 satellite {fname} unreadable")
            continue
        sat = strip_comments(raw)
        sat_vals = numeric_assignments(sat)
        sat_states = declared(sat, "var") | declared(sat, "varexo")

        # --- S1: shared parameter values must agree ---
        for name, sv in sorted(sat_vals.items()):
            if name not in au_vals or name not in au_params:
                continue
            av = au_vals[name]
            if abs(sv - av) > TOL:
                key = f"{fname}:{name}"
                found["VALUE-OK"][key] = f"{fname} {sv} vs au_pac {av}"
                if key not in pin["VALUE-OK"]:
                    failures.append(
                        f"S1 VALUE DIVERGENCE '{name}': {fname} has {sv}, au_pac.mod has {av}. A "
                        f"shared name must mean a shared value -- this is the rho_pcomgap defect "
                        f"class (Check K's doctrine, generalised to the satellites). Fix one side, "
                        f"or pin it VALUE-OK with a reason.")

        # --- S2: live-target drivers the companion cannot see ---
        rhs = au_eqs.get(target)
        if rhs is None:
            failures.append(f"S2 live target equation '{target}' not found in au_pac.mod")
            continue
        refs = set(re.findall(IDENT, rhs))
        # keep only names that are ENDOGENOUS in the live model (not parameters, not functions)
        drivers = {r for r in refs if r not in au_params and r not in ("diff", "log", "exp")}
        missing = sorted(d for d in drivers if d not in sat_states and d != target)
        for d in missing:
            key = f"{target}:{d}"
            found["MISSING-OK"][key] = f"{d} drives live {target}, absent from {fname}"
            if key not in pin["MISSING-OK"]:
                failures.append(
                    f"S2 '{d}' is referenced by the LIVE '{target}' equation but is NOT a state of "
                    f"{fname}, so the h-vector cannot price it. This is the F1 defect class. Either "
                    f"add it to the companion, or pin it MISSING-OK with a reason (satellites are "
                    f"legitimately simplified -- but say so explicitly).")
        if verbose:
            print(f"  {fname:26s} -> {target:12s} states={len(sat_states):3d} "
                  f"live-drivers={len(drivers):3d} missing={len(missing)}")

    # ---- SECTION 3: declared but read by no equation ----
    body_refs = set(re.findall(IDENT, au_block))
    unused = sorted(p for p in au_params if p not in body_refs)
    for p in unused:
        found["UNUSED-OK"][p] = "declared but read by no equation"
        if p not in pin["UNUSED-OK"]:
            failures.append(
                f"S3 parameter '{p}' is declared but read by NO equation. Dynare says so on every "
                f"build and nothing consumes it; find_dead_names.py cannot see it because it asks "
                f"'is the name mentioned anywhere', not 'does an equation read it'. Remove it, or "
                f"pin it UNUSED-OK with a reason (regime-conditional branches are legitimate).")

    if verbose:
        print(f"[sat-fidelity] S1 divergences={len(found['VALUE-OK'])} "
              f"S2 missing={len(found['MISSING-OK'])} S3 unused={len(found['UNUSED-OK'])}")

    if repin:
        lines = [
            "# satellite_fidelity_pin.txt -- adjudicated exceptions for Check N.",
            "#",
            "#   VALUE-OK   | <satellite.mod>:<param>  | why the two files may hold different values",
            "#   MISSING-OK | <target>:<driver>        | why the companion need not carry this driver",
            "#   UNUSED-OK  | <param>                  | why a parameter no equation reads may stay",
            "#",
            "# A RATCHET: a NEW divergence/omission/unused parameter fails until it is adjudicated",
            "# here, which is the moment the question is cheapest to answer.",
            "#",
            "# Re-pin with: python3 archive/aux/check_satellite_fidelity.py --repin",
            "",
        ]
        for sec in ("VALUE-OK", "MISSING-OK", "UNUSED-OK"):
            if not found[sec]:
                continue
            lines.append(f"# ---- {sec} ----")
            for k in sorted(found[sec]):
                note = pin[sec].get(k) or found[sec][k]
                lines.append(f"{sec} | {k} | {note}")
            lines.append("")
        with open(PIN, "w") as fh:
            fh.write("\n".join(lines) + "\n")
        n = sum(len(v) for v in found.values())
        print(f"{GREEN}[sat-fidelity] re-pinned {n} entries -> {os.path.relpath(PIN, REPO)}{RST}")
        new = [k for sec in found for k in found[sec] if k not in pin[sec]]
        if new:
            print(f"{YEL}  {len(new)} NEW entry(ies) written with a provisional note -- "
                  f"adjudicate them by hand.{RST}")
        return 0

    if failures:
        print(f"\n{RED}==== satellite-fidelity gate (Check N): BLOCKED "
              f"({len(failures)} finding) ===={RST}")
        for f in failures[:40]:
            print(f"{RED}  ! {f}{RST}")
        if len(failures) > 40:
            print(f"{RED}  ... and {len(failures)-40} more{RST}")
        print(f"\n  Adjudicate, then: python3 archive/aux/check_satellite_fidelity.py --repin")
        print(f"  Bypass (not recommended): AUSPAC_SKIP_HOOKS=1 git commit ...\n")
        return 1

    print(f"{GREEN}[sat-fidelity] Check N PASS ({len(BLOCKS)} satellites; "
          f"{len(found['VALUE-OK'])} pinned value divergences, "
          f"{len(found['MISSING-OK'])} pinned driver omissions, "
          f"{len(found['UNUSED-OK'])} pinned unused parameters).{RST}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

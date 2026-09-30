#!/usr/bin/env python3
"""check_paper_pins.py -- diff the RDP's published IRF figures against CURRENT_IRF_PINS.txt.

WHY THIS EXISTS
    The 2026-07-28 paper-hygiene pass found SIX published figures that had silently drifted
    from the artefacts they cite -- a backwards sign convention, four sections on a stale
    commodity vintage, and a peak cited to the pin file that the pin file does not contain.
    Every one was found by hand.  The paper is already checked for BUILD correctness
    (check_appendix_tables.sh 9/9, zero undefined references) but nothing checked it for
    AGREEMENT WITH ITS OWN SOURCES.

    Appendices C and D cannot go stale because they are generated from M_.  Sections S01-S12
    can, and did.  This closes that gap for the one class of number that has a single
    authoritative source: the IRF pins.

WHAT IT CHECKS
    For every "<value> ... @Q<n>" claim in the RDP sections, it resolves the variable (from
    the nearest symbol), the shock and the regime (from the enclosing paragraph), looks the
    triple up in CURRENT_IRF_PINS.txt, and compares at the PAPER's own printed precision.

DESIGN RULE: PRECISION OVER RECALL
    A checker that cries wolf gets ignored, and this repository has been burned by exactly
    that (the dead-name detector's 43 false positives).  So a claim is reported as a MISMATCH
    only when variable, shock and regime are all resolved unambiguously.  Anything less
    resolved is reported as UNRESOLVED -- visible, but not a failure.  Only MISMATCH and
    ABSENT-FROM-PINS set a non-zero exit code.

Usage:
    python3 archive/aux/check_paper_pins.py            # report; exit 1 on any hard finding
    python3 archive/aux/check_paper_pins.py --verbose  # also list every matched claim
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PINS = ROOT / "dd_twin" / "ported" / "CURRENT_IRF_PINS.txt"   # frozen copy of the archived pin (Check FZ)
SECTIONS = ROOT / "documentation" / "rdp" / "sections"
ALLOWLIST = Path(__file__).resolve().parent / "paper_unpinned_allowlist.txt"


def load_allowlist():
    """(var, shock, regime) triples for figures verified once but still unpinned.

    Shrink-only, same doctrine as aux/provenance_backlog.txt: a KNOWN unguarded number is
    debt, a NEW one is a failure.  Without this the gate would block every paper commit for a
    figure whose only sin is that repin_irf does not emit it yet.
    """
    out = set()
    if not ALLOWLIST.is_file():
        return out
    for line in ALLOWLIST.read_text(encoding="utf-8").splitlines():
        line = line.split("#")[0].strip()
        if not line:
            continue
        parts = line.split()
        if len(parts) == 3:
            out.add(tuple(parts))
    return out

# ---------------------------------------------------------------------------
# 1. Pin file -> structured claims
# ---------------------------------------------------------------------------

# Section header -> regime key.  The pin file groups by regime with "== ... ==" banners.
REGIME_OF_HEADER = [
    (re.compile(r"REGIME=0", re.I), "VAR"),
    (re.compile(r"HYBRID|REGIME=2", re.I), "HYBRID"),
    (re.compile(r"full-MCE|REGIME=1", re.I), "MCE"),
]

# Shock prefixes as they appear before the ':' on a pin line.
SHOCK_PREFIX = [
    (re.compile(r"\beps_pcom\b"), "eps_pcom"),
    (re.compile(r"\beps_q_us\b"), "eps_q_us"),
    (re.compile(r"\beps_pQ_nm\b"), "eps_pQ_nm"),
    (re.compile(r"\beps_tp\b"), "eps_tp"),
    (re.compile(r"\beps_g\b"), "eps_g"),
    (re.compile(r"\beps_i\b"), "eps_i"),
]

# Every variable the pin file names.  Longest-first matching matters (ln_Q_E before ln_Q).
PIN_VARS = [
    "prop_H_real_gap", "u_meas_rep", "wealth_gap", "d2y_gap", "yhat_au", "dln_ib",
    "dln_c", "dln_x", "dln_m", "ph_gap", "i_10y", "u_gap", "s_gap", "pi_au", "pi_w",
    "pi_c", "piQ", "ln_Q", "ln_N", "i_au",
]

NUM = r"[-+]?\d+(?:\.\d+)?"


def parse_pins(text):
    """-> list of dicts {regime, shock, var, value, quarter, raw}"""
    out = []
    regime = "VAR"
    for raw in text.splitlines():
        line = raw.rstrip()
        if not line.strip():
            continue
        if line.lstrip().startswith("=="):
            for pat, r in REGIME_OF_HEADER:
                if pat.search(line):
                    regime = r
                    break
            continue
        if ":" not in line:
            continue
        prefix, _, body = line.partition(":")
        shock = None
        for pat, s in SHOCK_PREFIX:
            if pat.search(prefix):
                shock = s
                break
        if shock is None:
            continue

        # Split into clauses; a clause may re-name the variable ("; yhat_au trough -0.41% @Q8").
        current_var = None
        for clause in body.split(";"):
            found = [v for v in PIN_VARS if re.search(rf"(?<![A-Za-z0-9_]){re.escape(v)}(?![A-Za-z0-9_])", clause)]
            if found:
                current_var = max(found, key=len)
            if current_var is None:
                continue
            # An elasticity/ratio line carries no quarter -- skip it here.
            for m in re.finditer(rf"({NUM})\s*(?:%|pp|%/q)?\s*@Q(\d+)", clause):
                out.append(dict(regime=regime, shock=shock, var=current_var,
                                value=float(m.group(1)), quarter=int(m.group(2)), raw=line.strip()))
            for m in re.finditer(rf"(?<![@\w])Q(\d+)\s+({NUM})\s*(?:%|pp|%/q)?", clause):
                out.append(dict(regime=regime, shock=shock, var=current_var,
                                value=float(m.group(2)), quarter=int(m.group(1)), raw=line.strip()))
            # Bracketed secondary readings, e.g. "peak -0.1275 %/q @Q5   [@Q4 -0.1251]".
            # Missing these made S07:489's correct -0.1251 @Q4 look like a mismatch.
            for m in re.finditer(rf"@Q(\d+)\s+({NUM})", clause):
                out.append(dict(regime=regime, shock=shock, var=current_var,
                                value=float(m.group(2)), quarter=int(m.group(1)), raw=line.strip()))
    return out


# ---------------------------------------------------------------------------
# 2. Paper -> claims
# ---------------------------------------------------------------------------

# LaTeX/prose spellings -> pin variable.  Order matters: longest / most specific first.
VAR_PATTERNS = [
    (r"\\gap\{s\}|s\^\{gap\}|s\^gap|exchange[- ]rate gap", "s_gap"),
    (r"\\gap\{y\}\^\{au\}|\\hat\{y\}\^\{au\}|yhat\\?_au|output gap", "yhat_au"),
    (r"\\ln Q\b|\breal GDP\b", "ln_Q"),
    (r"\\gap\{ph\}|ph\^\{gap\}|house prices?", "ph_gap"),
    (r"\\Delta\\ln i\^B|dln\\?_ib|business investment", "dln_ib"),
    (r"\\pi\^\{?Q\}?|piQ|VA-price inflation|value-added price inflation|mining VA deflator", "piQ"),
    (r"\\pi[_^]\{?au\}?|CPI inflation|consumer-price inflation", "pi_au"),
    (r"\\pi_\{?w\}?|wage inflation", "pi_w"),
    (r"\\pi_\{?c\}?", "pi_c"),
    (r"i_\{?10y\}?|10-?year yield|long rate|ten-year yield", "i_10y"),
    (r"\\gap\{u\}|u\^\{gap\}|unemployment gap", "u_gap"),
    (r"u\^\{meas\}|u\\?_meas\\?_rep|measured unemployment", "u_meas_rep"),
    (r"d2y\^\{gap\}|debt-service", "d2y_gap"),
    (r"wealth\\?_gap", "wealth_gap"),
    (r"prop\\?_H\\?_real\\?_gap|household property income", "prop_H_real_gap"),
    (r"\\ln N\b|employment", "ln_N"),
]
VAR_PATTERNS = [(re.compile(p, re.I), v) for p, v in VAR_PATTERNS]

# SPECIFIC BEFORE GENERIC.  "100 basis-point term-premium shock" must resolve to eps_tp, not
# to eps_i -- getting this backwards produced a false MISMATCH on S10:815 in the first run.
SHOCK_PATTERNS = [
    (r"term[- ]premium|term prem|eps\\?_tp\b|\\varepsilon\^\{?tp\}?", "eps_tp"),
    (r"cost-push|eps\\?_pQ\\?_nm", "eps_pQ_nm"),
    (r"foreign demand|eps\\?_q\\?_us", "eps_q_us"),
    (r"government spending|govt spending|fiscal (spending )?shock|eps\\?_g\b", "eps_g"),
    # Deliberately broad: "commodity" anywhere in the paragraph.  The narrow first version
    # required the literal phrase "commodity boom" and therefore did NOT flag S09's stale
    # figure, whose paragraph says "commodity-transmission signature".  Breadth is safe here
    # because resolve_unique() still refuses the claim if any OTHER shock is also named.
    (r"commodit", "eps_pcom"),
    (r"100\s*(~|\\,)?\s*(basis-point|bp\b)|monetary tightening|cash-rate tightening|eps\\?_i\b", "eps_i"),
]
SHOCK_PATTERNS = [(re.compile(p, re.I), s) for p, s in SHOCK_PATTERNS]

# Shocks the model has and the paper discusses, but which carry NO line in the pin file.
# Naming them keeps their figures out of the mismatch bucket (they would otherwise inherit
# the paragraph's other shock) while still surfacing them as unpinned.
# Variables the paper reports that carry NO pin line.  Resolving a figure to one of these
# means "correctly identified, nothing to check against" -- not a finding.  Without this,
# a housing-investment figure adopts the leverage label from the preceding clause.
UNPINNED_VARS = [
    (r"\\Delta\\ln i\^H|housing-inv|housing-investment growth", "dln_ih"),
    (r"\\Delta\\ln n\b|employment growth", "dln_n"),
    (r"\\Delta\\ln c\b|consumption growth", "dln_c_unpinned"),
    (r"net wealth", "wealth_unpinned"),
]
UNPINNED_VARS = [(re.compile(p, re.I), v) for p, v in UNPINNED_VARS]

UNPINNED_SHOCKS = [
    (re.compile(r"permanent terms-of-trade|eps\\?_tot\\?_perm|\\varepsilon\^\{?tot", re.I), "eps_tot_perm"),
    (re.compile(r"eps\\?_pop\\?_bar|population (increase|shock)", re.I), "eps_pop_bar"),
    (re.compile(r"eps\\?_hstar|trend hours", re.I), "eps_hstar"),
    (re.compile(r"eps\\?_lambdaN\\?_LR|permanent TFP", re.I), "eps_lambdaN_LR"),
]

REGIME_PATTERNS = [
    (re.compile(r"full[- ]MCE|full model-consistent|REGIME\s*=\s*1", re.I), "MCE"),
    (re.compile(r"\bHYBRID\b|\bHybrid\b|REGIME\s*=\s*2", re.I), "HYBRID"),
    (re.compile(r"production[- ]VAR|VAR regime|REGIME\s*=\s*0|production build|backward VAR", re.I), "VAR"),
]


def strip_tex_comments(text):
    out = []
    for line in text.splitlines():
        # a % not preceded by a backslash starts a comment
        m = re.search(r"(?<!\\)%", line)
        out.append(line[: m.start()] if m else line)
    return "\n".join(out)


def paragraphs(text):
    """-> list of (start_offset, paragraph_text)"""
    out, pos = [], 0
    for para in re.split(r"\n\s*\n", text):
        out.append((pos, para))
        pos += len(para) + 2
    return out


def resolve_nearest(patterns, blob, anchor):
    """Pick the pattern whose match sits CLOSEST to `anchor`, not the first in list order.

    List-order resolution was the checker's dominant false-positive source on its first run:
    a paragraph mentioning "real GDP" before quoting a CPI figure resolved the CPI number to
    ln_Q, and the sign-convention note added in the same pass made an i_10y figure resolve to
    s_gap.  Proximity is the right rule -- the symbol a number belongs to is the one next
    to it.
    """
    best, best_d = None, None
    for p, v in patterns:
        for m in p.finditer(blob):
            d = min(abs(m.start() - anchor), abs(m.end() - anchor))
            if best_d is None or d < best_d:
                best, best_d = v, d
    return best


def resolve_unique(patterns, blob, default=None):
    """Resolve only if the blob names exactly ONE of the alternatives."""
    hits = {v for p, v in patterns if p.search(blob)}
    if len(hits) == 1:
        return hits.pop(), True
    if not hits:
        return default, default is not None
    return None, False        # ambiguous -- e.g. a paragraph comparing all three regimes


def line_of(text, offset):
    return text.count("\n", 0, offset) + 1


def parse_paper():
    """-> list of dicts {file, line, var, shock, regime, value, quarter, ctx, resolved}"""
    claims = []
    for f in sorted(SECTIONS.glob("S*.tex")):
        raw = strip_tex_comments(f.read_text(encoding="utf-8"))
        for pstart, para in paragraphs(raw):
            shock, shock_sure = resolve_unique(SHOCK_PATTERNS, para)
            regime, regime_sure = resolve_unique(REGIME_PATTERNS, para, default="VAR")

            # DECIMAL POINT REQUIRED.  Without it, prose like "Q4 to Q5" parses as the value 4,
            # which produced two spurious mismatches on the first run.
            for m in re.finditer(rf"([-+]?\d+\.\d+)[^.;]{{0,70}}?\bQ(\d+)\b", para):
                value, quarter = float(m.group(1)), int(m.group(2))

                # SCOPE THE VARIABLE WINDOW.  Looking back a fixed 260 characters bleeds across
                # table rows and across clauses, which was the dominant false-positive source
                # after list-order resolution was fixed.  In a table each row carries its own
                # label, so the window is that ROW; in prose, the label belongs to the current
                # CLAUSE.
                line_lo = para.rfind("\n", 0, m.start()) + 1
                line_hi = para.find("\n", m.start())
                line_hi = len(para) if line_hi == -1 else line_hi
                if "&" in para[line_lo:line_hi]:
                    # Table row: the label is on THIS row.  The window must be clamped at BOTH
                    # ends -- letting it run 40 characters past the number spilled into the next
                    # row's label and mis-resolved four rows of tab:monetary_peaks.
                    win_lo, win_hi = line_lo, line_hi
                else:
                    win_lo = max((para.rfind(ch, 0, m.start()) for ch in ";.("), default=-1) + 1
                    if m.start() - win_lo < 12:          # clause too short to hold a label
                        win_lo = max(0, m.start() - 260)
                    win_hi = m.start() + 40
                back = para[win_lo:win_hi]

                # Unpinned shock/variable tests are LOCAL, not paragraph-wide.  Skipping a whole
                # paragraph because a footnote mentioned eps_tot_perm suppressed a genuine
                # stale s_gap figure sitting in the paragraph's main text.
                if any(p.search(back) for p, _ in UNPINNED_SHOCKS):
                    continue
                if resolve_nearest(UNPINNED_VARS, back, m.start() - win_lo):
                    continue
                var = resolve_nearest(VAR_PATTERNS, back, m.start() - win_lo)
                claims.append(dict(
                    file=f.name, line=line_of(raw, pstart + m.start()),
                    var=var, shock=shock, regime=regime,
                    value=value, quarter=quarter,
                    ctx=" ".join(m.group(0).split())[:90],
                    resolved=bool(var and shock and shock_sure and regime_sure),
                ))
    return claims


# ---------------------------------------------------------------------------
# 3. Diff
# ---------------------------------------------------------------------------

def close(paper, pin):
    """Equal once the pin is rounded to the paper's printed precision."""
    s = f"{paper}"
    dec = len(s.split(".")[1]) if "." in s else 0
    return abs(round(pin, dec) - paper) < 10 ** (-dec) / 2 + 1e-12


def main():
    verbose = "--verbose" in sys.argv
    pins = parse_pins(PINS.read_text(encoding="utf-8"))
    claims = parse_paper()

    allow = load_allowlist()
    mismatch, absent, ok, unresolved, allowed = [], [], [], [], []

    for c in claims:
        if not c["resolved"]:
            unresolved.append(c)
            continue
        cand = [p for p in pins
                if p["var"] == c["var"] and p["shock"] == c["shock"] and p["regime"] == c["regime"]]
        if not cand:
            (allowed if (c["var"], c["shock"], c["regime"]) in allow else absent).append(c)
            continue
        at_q = [p for p in cand if p["quarter"] == c["quarter"]]
        if at_q and any(close(c["value"], p["value"]) for p in at_q):
            ok.append(c)
            continue
        # right value, wrong quarter?  (the S04/S09 stale-vintage signature)
        same_val = [p for p in cand if close(c["value"], p["value"])]
        c["cand"] = cand
        c["kind"] = ("QUARTER" if same_val else ("VALUE" if at_q else "VALUE+QUARTER"))
        mismatch.append(c)

    print(f"pins parsed          : {len(pins)}")
    print(f"paper claims scanned : {len(claims)}")
    print(f"  fully resolved     : {len(claims) - len(unresolved)}")
    print(f"  agreeing with pins : {len(ok)}")
    print(f"  MISMATCH           : {len(mismatch)}")
    print(f"  ABSENT from pins   : {len(absent)}")
    print(f"  unpinned-but-allowlisted : {len(allowed)}  (known debt; owed a pin line)")
    print(f"  unresolved (info)  : {len(unresolved)}")

    if allowed:
        print("\n--- allowlisted: verified once, still unpinned (aux/paper_unpinned_allowlist.txt) ---")
        for c in allowed:
            print(f"{c['file']}:{c['line']}  {c['var']} / {c['shock']} / {c['regime']}"
                  f"  paper {c['value']:+g} @Q{c['quarter']}")

    if mismatch:
        print("\n=== MISMATCH: the paper and the pin file disagree ===")
        for c in mismatch:
            print(f"\n{c['file']}:{c['line']}  [{c['kind']}]  {c['var']} / {c['shock']} / {c['regime']}")
            print(f"  paper : {c['value']:+g} @Q{c['quarter']}   ...{c['ctx']}")
            for p in c["cand"][:4]:
                print(f"  pin   : {p['value']:+g} @Q{p['quarter']}   [{p['raw'][:80]}]")

    if absent:
        print("\n=== ABSENT: cited as an IRF figure but no such pin exists ===")
        for c in absent:
            print(f"{c['file']}:{c['line']}  {c['var']} / {c['shock']} / {c['regime']}"
                  f"  paper {c['value']:+g} @Q{c['quarter']}   ...{c['ctx']}")

    if verbose:
        print("\n=== matched ===")
        for c in ok:
            print(f"{c['file']}:{c['line']}  {c['var']} {c['value']:+g} @Q{c['quarter']}  OK")
        print("\n=== unresolved (not judged) ===")
        for c in unresolved[:60]:
            print(f"{c['file']}:{c['line']}  var={c['var']} shock={c['shock']}  ...{c['ctx']}")

    hard = len(mismatch) + len(absent)
    print(f"\nPAPER-PIN CONSISTENCY: {'FAIL' if hard else 'PASS'} ({hard} hard finding(s))")
    return 1 if hard else 0


if __name__ == "__main__":
    sys.exit(main())

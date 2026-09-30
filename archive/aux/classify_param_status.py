#!/usr/bin/env python3
"""classify_param_status.py -- propose Appendix D status codes from au_pac.mod evidence.

WHY THIS EXISTS
    documentation/rdp/appendix/D_parameters.tex publishes all 642 parameters but classifies
    only 429 of them; 213 print \\textsc{[status?]}.  S01_intro.tex promises "parameter values
    with estimated/imposed/calibrated status", so the promise is currently 67% kept.

WHAT IT DOES *NOT* DO
    It does not guess.  Every proposal is a keyword match against the parameter's own
    assignment-line comment in au_pac.mod, and the matched evidence string is emitted
    alongside the proposal so a human can check it in one pass.  A parameter whose comment
    carries no decisive marker is left UNCLASSIFIED rather than assigned a plausible code --
    the 2026-07-28 commenting pass measured 80% of cheap-model-drafted annotations as wrong
    or misleading, so an unverifiable proposal is worth less than no proposal.

    It also never writes au_pac.mod.  It reads the .mod and writes a TSV fragment for
    documentation/rdp/_inventory/param_glossary.tsv, which is the curated input the appendix
    generator joins against.

STATUS CODES (D_parameters.tex:24-28)
    Est   estimated by OLS/regression on AU data
    Cal   calibrated from an external source or theory, no direct AU estimation
    Imp   restriction imposed from theory, not statistically tested on AU data
    Cmp   derived analytically from other estimated parameters
    Cal-D calibrated-and-disclosed: pinned to a stated validation target because the AU
          data do not identify it

Usage:
    python3 archive/aux/classify_param_status.py                # report only
    python3 archive/aux/classify_param_status.py --emit-tsv     # print TSV rows to stdout
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MOD = ROOT / "archive" / "au_pac.mod"
GEN_TSV = ROOT / "documentation/rdp/appendix/gen/D_parameters_values.tsv"
GLOSSARY = ROOT / "documentation/rdp/_inventory/param_glossary.tsv"

# Ordered: the FIRST rule that fires wins, so the more specific markers come first.
# Each rule is (status, [regexes]).  Matching is case-insensitive on the comment text.
RULES = [
    # -- Cmp: analytically derived from other parameters.  Checked first because a derived
    #    parameter's comment often also names the estimated parents ("= 1 - rho_est"), which
    #    would otherwise trip the Est rule.
    ("Cmp", [
        r"\bderived\b", r"\bimplied by\b", r"\bcomputed from\b", r"\bresidual of\b",
        r"\bby construction\b", r"\bidentity\b", r"\bsums? to (one|unity|1)\b",
        r"\bcomplement\b", r"\bresiduali[sz]ed\b",
    ]),
    # -- Cal-D: calibrated but pinned to a named validation target / disclosed.
    ("Cal-D", [
        r"calibrated[- ]and[- ]disclosed", r"\bCALIBRATED-DISCLOSED\b",
        r"\bpinned to\b", r"\bcalibrated to (match|hit|the)\b",
        r"\bunidentified\b", r"\bnot identified\b", r"\bcannot be identified\b",
        r"\bno AU (data|counterpart)\b",
    ]),
    # -- Imp: theory restriction, never tested.
    ("Imp", [
        r"\bimposed\b", r"\brestriction\b", r"\btheory target\b", r"\bnormalis(ed|ation)\b",
        r"\bgrowth[- ]neutral", r"\bby theory\b", r"\bFR-BDF (value|restriction)\b",
        r"\bset to (unity|one|zero) by\b",
    ]),
    # -- Est: estimated on AU data.  Requires an estimation marker, not just a number.
    ("Est", [
        r"\bestimated\b", r"\bOLS\b", r"\bHAC\b", r"\bt\s*=\s*[-+]?\d", r"\bt-stat",
        r"\bs\.e\.\s*[-+]?\d", r"\bR\^?2\b", r"\bregression\b", r"\bIV estimate\b",
        r"\bNLS\b", r"\bre-?estimated\b", r"\bfit(ted)? on\b",
    ]),
    # -- Cal: explicitly calibrated / borrowed / assumed.
    ("Cal", [
        r"\bcalibrated\b", r"\bcalibration\b", r"\bassumed\b", r"\bborrowed\b",
        r"\bfrom (FR-BDF|ECB|PEER-A|MARTIN|wp\d+)\b", r"\bexternal source\b",
        r"\bstandard value\b", r"\bconvention(al)?\b", r"\bliterature\b",
    ]),
]


# Families whose provenance is established by MACHINERY rather than by a comment, and is
# therefore stronger than any keyword match.  Each entry must name the artefact that proves
# it -- these are not conventions, they are checkable claims.
FAMILY_RULES = [
    (
        re.compile(r"^h_pac_"),
        "Cmp",
        "machine-generated: archive/aux/regen_hpac.m regenerates these from the six aux "
        "belief-VAR generators and patch_hpac.m splices them in; Tier-3 Leg A regenerates "
        "and diffs them every run, so they are derived from the estimated companion VAR "
        "rather than set by hand",
    ),
]


def parse_mod_comments(mod_text):
    """name -> best available comment: the assignment-line one, else the preceding block.

    Many parameters carry no trailing comment because the provenance is stated once above a
    GROUP of assignments (e.g. the time-to-build weights at au_pac.mod:1676).  Falling back to
    the contiguous `//` block immediately above the assignment recovers those without
    inventing anything -- the text is still the author's, just attached one line up.
    """
    out = {}
    lines = mod_text.splitlines()
    pat = re.compile(r"^[ \t]*([A-Za-z_]\w*)[ \t]*=[^;]*;[ \t]*(?://[ \t]*(.*))?$")
    for i, line in enumerate(lines):
        m = pat.match(line)
        if not m:
            continue
        name, comment = m.group(1), (m.group(2) or "").strip()
        if not comment:
            # Walk up over a contiguous run of full-line // comments.
            block, j = [], i - 1
            while j >= 0 and re.match(r"^[ \t]*//", lines[j]):
                block.insert(0, re.sub(r"^[ \t]*//[ \t]?", "", lines[j]))
                j -= 1
                if len(block) >= 6:      # a long preamble is about the block, not the value
                    break
            comment = " ".join(block).strip()
        if name not in out or (not out[name] and comment):
            out[name] = comment
    return out


def classify(name, comment):
    # Machinery-backed family rules outrank any keyword match.
    for pat, status, why in FAMILY_RULES:
        if pat.match(name):
            return status, f"[family] {why}"
    if not comment:
        return None, ""
    for status, pats in RULES:
        for p in pats:
            m = re.search(p, comment, re.I)
            if m:
                # Return a short window around the hit as the evidence.
                s = max(0, m.start() - 30)
                e = min(len(comment), m.end() + 40)
                return status, comment[s:e].replace("\t", " ")
    return None, ""


def main():
    mod_text = MOD.read_text(encoding="utf-8", errors="replace")
    comments = parse_mod_comments(mod_text)

    live = [l.split("\t")[0] for l in GEN_TSV.read_text().splitlines()[1:] if l.strip()]

    curated = {}
    for line in GLOSSARY.read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        f = line.split("\t")
        if f[0] == "name":
            continue
        curated[f[0]] = f[4] if len(f) > 4 else ""

    need = [p for p in live if not curated.get(p, "").strip()]

    proposals, unresolved = {}, []
    for p in need:
        st, ev = classify(p, comments.get(p, ""))
        if st:
            proposals[p] = (st, ev)
        else:
            unresolved.append(p)

    if "--emit-tsv" in sys.argv:
        for p, (st, ev) in sorted(proposals.items()):
            # name, group, symbol_tex, description, status, fmt, note
            print(f"{p}\t\t\t\t{st}\t\t")
        return

    print(f"live parameters in M_          : {len(live)}")
    print(f"already curated with a status  : {len(live) - len(need)}")
    print(f"needing a status               : {len(need)}")
    print(f"  mechanically proposable      : {len(proposals)}")
    print(f"  no decisive marker (left be) : {len(unresolved)}")
    print()
    by_status = {}
    for p, (st, _) in proposals.items():
        by_status.setdefault(st, []).append(p)
    for st in ("Est", "Cal", "Imp", "Cmp", "Cal-D"):
        if st in by_status:
            print(f"  {st:6s} {len(by_status[st]):4d}")
    print("\n--- proposals with evidence (verify these) ---")
    for p, (st, ev) in sorted(proposals.items()):
        print(f"{p:28s} {st:6s} | {ev[:100]}")
    print("\n--- no decisive marker, left as [status?] ---")
    print("  " + "  ".join(unresolved))


if __name__ == "__main__":
    main()

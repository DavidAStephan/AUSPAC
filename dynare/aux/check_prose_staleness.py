#!/usr/bin/env python3
"""check_prose_staleness.py -- Check G. Block NEW prose that misquotes the live model.

THE PROBLEM IT SOLVES
---------------------
Measured 2026-08-01 across `research/` and `documentation/`: **928 of 3036** parameter-value
claims disagree with the compiled model. That number is NOT a defect count -- many are
legitimate historical records ("we tested b_fill_n = 0.10 and rejected it"). The actual
defect is that **nothing in the text distinguishes a record from rot**, so every reader,
human or agent, has to go to the code to find out which they are holding. This session
alone produced five stale reads that only the code caught.

WHAT THIS CHECKS -- AND, DELIBERATELY, WHAT IT DOES NOT
-------------------------------------------------------
It checks **lines being ADDED in this commit**, not the repository's history. A line written
in June that quotes June's value is a correct historical record and must never be touched;
a line written TODAY that quotes June's value is a live error. That distinction is the whole
design, and it is what lets this guard start clean instead of demanding a 928-item cleanup.

Precision over recall, per the house lesson (`find_dead_names.py` reported 43 `h_pac_*`
false positives before it learned to shield regex-referenced families). A claim is judged
only when:
  * the name resolves unambiguously to a PARAMETER in the compiled model object,
  * the line assigns that name exactly once (two assignments = a sweep or a before/after),
  * the name is not in AMBIGUOUS_NAMES, and
  * the line carries no `[superseded]` marker.
Comparison is at the PROSE'S OWN printed precision, so `0.216` matches a live `0.2162`.

SUPPRESSION, in order of preference
-----------------------------------
1. `[superseded]` anywhere on the line. Local, visible at the point of use, self-documenting.
   Use this when deliberately quoting a historical value:
       the pre-fix slope was `kappa_w = 34.32` [superseded]
2. `dynare/aux/prose_staleness_allowlist.txt`, for values re-quoted so often that marking
   each site is noise. Every entry needs a reason. Keep this list short.

USAGE
-----
    python3 dynare/aux/check_prose_staleness.py              # staged added lines (Check G)
    python3 dynare/aux/check_prose_staleness.py --all        # advisory full-repo sweep
    python3 dynare/aux/check_prose_staleness.py --files a.md # explicit files, whole content

Exit: 0 clean / 1 stale claim in added lines / 2 model object stale or missing.
`--all` never exits 1 -- it is a report, not a gate.
"""
import argparse
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
ALLOWLIST = os.path.join(HERE, "prose_staleness_allowlist.txt")

sys.path.insert(0, HERE)
from model_facts import load_model, freshness, REGEN_HINT  # noqa: E402

GREEN, RED, YEL, DIM, RST = "\033[32m", "\033[31m", "\033[33m", "\033[2m", "\033[0m"
if not sys.stdout.isatty():
    GREEN = RED = YEL = DIM = RST = ""

# Prose trees whose parameter claims are checked. CLAUDE.md is excluded on purpose:
# it is doctrine, and its few numbers are illustrative rather than authoritative.
PROSE_DIRS = ("research/", "documentation/")

# Names that are ordinary words or notation as often as they are model parameters.
# Judging them would trade precision for recall, which this repo has already paid for once.
AMBIGUOUS_NAMES = {"delta"}

SUPPRESS_MARKER = "[superseded]"

# `name = value`, value optionally signed / decimal / scientific.
CLAIM_RE = re.compile(
    r"(?<![A-Za-z0-9_])([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?)"
    r"(?![A-Za-z0-9_.])")

# A `name = value` match is NOT a claim about `name` when the name is the tail of an
# arithmetic expression, or when the number is the head of one. Both forms occur constantly
# in this repo's prose and both were false positives on the first run:
#     `(1 - omega_m_imp) x m_ib = 0.553980`   -> the result of an expression, not m_ib's value
#     `(1 - lambda_ph = 0.81 effective root)` -> ditto
#     `dep2y_ss = 4x annual deposit/income`   -> "4x" is a multiplier in prose, not a value
# Precision over recall: this repo has already paid for a detector that cried wolf.
# NB the multiplication glyphs must include the middle dots this repo actually types --
# `phi_fo·w_qn_m = 0.0826` was a surviving false positive until U+00B7 was added here.
OPERATOR_BEFORE = set("+-*/^)xX×÷−–—·⋅•")
OPERATOR_AFTER = set("+*/^xX×÷−–—%·⋅•")


# --------------------------------------------------------------------------- helpers


def load_allowlist():
    """{(name, printed_value_string)} -> allowed. Missing file is not an error."""
    allowed = set()
    try:
        with open(ALLOWLIST) as fh:
            for raw in fh:
                line = raw.split("#", 1)[0].strip()
                if not line:
                    continue
                parts = line.split()
                if len(parts) >= 2:
                    allowed.add((parts[0], parts[1]))
    except OSError:
        pass
    return allowed


def params_of(model):
    return {p["name"]: p["value"] for p in model.get("param", [])
            if p.get("value") is not None}


def agrees(claimed_text, live):
    """Compare at the precision the prose actually printed."""
    try:
        claimed = float(claimed_text)
    except ValueError:
        return True  # unparseable -> do not judge
    if "e" in claimed_text.lower():
        return abs(claimed - live) <= max(1e-12, abs(live) * 1e-6)
    decimals = len(claimed_text.split(".")[1]) if "." in claimed_text else 0
    return round(live, decimals) == round(claimed, decimals)


def in_expression(text, match):
    """True when `name = value` is part of an arithmetic expression rather than a claim."""
    before = text[: match.start(1)].rstrip()
    if before and before[-1] in OPERATOR_BEFORE:
        return True
    after = text[match.end(2):].lstrip()
    return bool(after) and after[0] in OPERATOR_AFTER


def scan_line(text, params, allowed):
    """Return [(name, claimed_text, live)] for judgeable, disagreeing claims on one line."""
    if SUPPRESS_MARKER in text:
        return []
    matches = list(CLAIM_RE.finditer(text))
    seen = [m.group(1) for m in matches]
    out = []
    for m in matches:
        name, val = m.group(1), m.group(2)
        if name in AMBIGUOUS_NAMES or name not in params:
            continue
        if seen.count(name) > 1:      # sweep, or before/after -> not a claim about the live value
            continue
        if in_expression(text, m):
            continue
        if (name, val) in allowed:
            continue
        if not agrees(val, params[name]):
            out.append((name, val, params[name]))
    return out


def is_prose(path):
    return path.endswith(".md") and path.startswith(PROSE_DIRS)


# --------------------------------------------------------------------------- modes


def git_paths(*args):
    """Null-separated `git` path output -> list.

    MUST be -z: the repo's most important prose file is `research/open project issues.md`,
    and a plain .split() on whitespace shreds it into three non-existent paths. That bug
    made Check G silently skip the register on its first real run.
    """
    out = subprocess.run(list(args) + ["-z"], capture_output=True, text=True,
                         cwd=REPO).stdout
    return [p for p in out.split("\0") if p]


def staged_added_lines():
    """[(path, lineno, text)] for lines ADDED to staged prose files."""
    files = git_paths("git", "diff", "--cached", "--name-only", "--diff-filter=ACM")
    targets = [f for f in files if is_prose(f)]
    if not targets:
        return [], []
    diff = subprocess.run(
        ["git", "diff", "--cached", "-U0", "--"] + targets,
        capture_output=True, text=True, cwd=REPO).stdout

    added, path, lineno = [], None, 0
    for line in diff.splitlines():
        if line.startswith("+++ b/"):
            # git appends a TAB after the filename in ---/+++ headers when the path contains
            # spaces (`research/open project issues.md`), so split it off or every finding
            # reports an unopenable path.
            path = line[6:].split("\t", 1)[0]
        elif line.startswith("@@"):
            m = re.search(r"\+(\d+)", line)
            lineno = int(m.group(1)) if m else 0
        elif line.startswith("+") and not line.startswith("+++"):
            added.append((path, lineno, line[1:]))
            lineno += 1
    return added, targets


def whole_files(paths):
    out = []
    for p in paths:
        full = p if os.path.isabs(p) else os.path.join(REPO, p)
        try:
            with open(full, errors="ignore") as fh:
                for n, line in enumerate(fh, 1):
                    out.append((p, n, line.rstrip("\n")))
        except OSError:
            print(f"{YEL}  skip (unreadable): {p}{RST}", file=sys.stderr)
    return out


def all_prose_files():
    return [f for f in git_paths("git", "ls-files") if is_prose(f)]


def unstamped_new_docs(targets):
    """Staged prose files added in this commit that carry no model-sha1 stamp."""
    added = git_paths("git", "diff", "--cached", "--name-only", "--diff-filter=A")
    missing = []
    for f in added:
        if f not in targets:
            continue
        try:
            with open(os.path.join(REPO, f), errors="ignore") as fh:
                head = "".join(fh.readlines()[:15])
        except OSError:
            continue
        if "model-sha1:" not in head:
            missing.append(f)
    return missing


# --------------------------------------------------------------------------- main


def main(argv=None):
    ap = argparse.ArgumentParser(prog="check_prose_staleness.py")
    ap.add_argument("--all", action="store_true",
                    help="advisory full-repo sweep (never blocks)")
    ap.add_argument("--files", nargs="+", help="check these files in full")
    args = ap.parse_args(argv)

    model = load_model()
    fresh, live_sha, stamped = freshness(model)
    if fresh is False:
        print(f"{RED}[prose-stale] model_object.json is STALE "
              f"(stamped {stamped[:12]}, tree {live_sha[:12]}).{RST}")
        print(f"  Cannot judge prose against a stale model. Regenerate: {REGEN_HINT}")
        return 2

    params, allowed = params_of(model), load_allowlist()

    if args.files:
        lines, targets, advisory = whole_files(args.files), args.files, False
    elif args.all:
        files = all_prose_files()
        lines, targets, advisory = whole_files(files), files, True
    else:
        lines, targets = staged_added_lines()
        advisory = False
        if not lines:
            return 0

    findings = []
    for path, lineno, text in lines:
        for name, claimed, live in scan_line(text, params, allowed):
            findings.append((path, lineno, name, claimed, live, text.strip()))

    if advisory:
        print(f"{DIM}[prose-stale] advisory sweep: {len(targets)} files, "
              f"{len(lines)} lines{RST}")
        print(f"  parameter claims disagreeing with the live model: {len(findings)}")
        if findings:
            from collections import Counter
            top = Counter(f[2] for f in findings).most_common(10)
            print(f"\n  most-quoted stale names:")
            for name, count in top:
                ex = next(f for f in findings if f[2] == name)
                print(f"    {name:<24s} {count:4d}x   prose={ex[3]:<14s} live={ex[4]}")
        print(f"\n{DIM}  Advisory only -- historical records are legitimate. The blocking "
              f"check judges ADDED lines only.{RST}")
        return 0

    if not findings:
        if not args.files:
            missing = unstamped_new_docs(targets)
            for f in missing:
                print(f"{YEL}[prose-stale] NOTE: new document without a model-sha1 stamp: "
                      f"{f}{RST}")
            if missing:
                print(f"{DIM}  Add one:  python3 dynare/aux/model_facts.py --stamp{RST}")
        print(f"{GREEN}[prose-stale] added prose agrees with the live model.{RST}")
        return 0

    print(f"\n{RED}==== prose-staleness gate (Check G): BLOCKED "
          f"({len(findings)} stale claim(s)) ===={RST}")
    for path, lineno, name, claimed, live, text in findings:
        print(f"{RED}  ! {path}:{lineno}{RST}")
        print(f"      {name} = {claimed}   but the compiled model has {live}")
        print(f"      {DIM}{text[:110]}{RST}")
    print(f"\n  These are lines this commit ADDS, so they are new claims, not history.")
    print(f"  Confirm the live value:  python3 dynare/aux/model_facts.py <name>")
    print(f"  If you are deliberately quoting a superseded value, mark the line "
          f"{SUPPRESS_MARKER}.")
    print(f"  If the value recurs constantly, add it (with a reason) to")
    print(f"    dynare/aux/prose_staleness_allowlist.txt")
    print(f"  Bypass (not recommended): AUSPAC_SKIP_HOOKS=1 git commit ...\n")
    return 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:  # never brick a commit on a checker bug -> fail-open, loudly
        print(f"{YEL}[prose-stale] internal error (fail-open): {exc}{RST}")
        sys.exit(0)

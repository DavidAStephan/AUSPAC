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
2. `auspac/aux/prose_staleness_allowlist.txt`, for values re-quoted so often that marking
   each site is noise. Every entry needs a reason. Keep this list short.

THE BASELINE RATCHET (`prose_staleness_baseline.txt`, 2026-08-12)
-----------------------------------------------------------------
The ADDED-lines doctrine above has one failure mode, and re-tracking `research/` hit it: git
presents a re-tracked file as wholly added, so every line of a document written in June
becomes "a line this commit adds" and the guard inverts against its own rule that history is
never rewritten. 1233 findings, all of them history.

The fix is the idiom this repo already uses for `zero_loaded_pin.txt` and
`provenance_backlog.txt`: pin the pre-existing set, judge only what is new. Entries are keyed
on sha1(normalised claim line), NOT line number -- prose gets edited above a claim constantly,
and a ratchet that re-fires on every insertion is one nobody keeps. An entry therefore
survives the line MOVING but not the line being REWRITTEN, because an edited claim is a
re-assertion and deserves fresh judgement. Shrink-only: fixing a stale claim and re-pinning
tightens the ratchet permanently, and re-pinning can never add.

Falsification-tested 2026-08-12: a new file quoting `theta_nfa = 0.05` (live 0.025) BLOCKS;
removing it passes; re-pinning with that probe staged is REFUSED as a growth.

USAGE
-----
    python3 auspac/aux/check_prose_staleness.py              # staged added lines (Check G)
    python3 auspac/aux/check_prose_staleness.py --all        # advisory full-repo sweep
    python3 auspac/aux/check_prose_staleness.py --files a.md # explicit files, whole content
    python3 auspac/aux/check_prose_staleness.py --repin-baseline   # shrink-only re-pin

Exit: 0 clean / 1 stale claim in added lines / 2 model object stale or missing.
`--all` never exits 1 -- it is a report, not a gate.
"""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
ALLOWLIST = os.path.join(HERE, "prose_staleness_allowlist.txt")
BASELINE = os.path.join(HERE, "prose_staleness_baseline.txt")

sys.path.insert(0, HERE)
os.environ['MODEL_FACTS_MODEL'] = 'prod'   # the FEATURE REFERENCE is loaded through model_facts (frozen, §1.-695) ...
from model_facts import load_model, freshness, REGEN_HINT  # noqa: E402

# ⭐ RE-POINTED 2026-09-29 (register §1.-696): TWO AUTHORITIES, NOT ONE. Until today this guard judged every claim against
# au_pac.mod's object (D.2b pinned it, §1.-615). The dd-form model is the model of record, but the two objects share only 16
# parameter names, so a path swap would have silently dropped every judgeable claim about the reference (the paper's §4-§10 are
# still about it). OWNERSHIP IS PER NAME: a name only the dd model compiles is judged against the dd object; a name only the
# reference compiles is judged against the (frozen) reference; a SHARED name is judged against the model its file or line is
# about (auspac/ and research/dd_* files, or a line naming the dd model, go to dd; everything else to the reference).
DD_JSON = os.path.join(REPO, "auspac", "aux", "auspac_model_object.json")
DD_MOD = "auspac/model/consumption_joint.mod"
DD_REGEN = "matlab -batch \"addpath('auspac/aux'); export_auspac_model_object\" (the battery's export leg)"
DD_FILE_PREFIXES = ("auspac/", "research/dd_", "documentation/rdp/sections_rw/", "documentation/rdp/appendix/detail/")   # sections_rw/ and appendix/detail/: programme RW's rewrite of the paper and its detail appendices describe the dd model only (register §1.-1244)
DD_LINE_MARKERS = re.compile(r"\b(auspac|dd[- ]form|dd model|model of record|consumption_joint)\b", re.I)


def load_dd():
    """(params, fresh, stamped, live) for the dd-form object; params {} when missing."""
    try:
        with open(DD_JSON) as fh:
            mo = json.load(fh)
    except (OSError, ValueError):
        return {}, None, None, None
    stamped = (mo.get("stamp") or {}).get("mod_sha1")
    live = subprocess.run(["git", "hash-object", DD_MOD], capture_output=True, text=True, cwd=REPO).stdout.strip()
    fresh = bool(stamped and live and stamped == live) if (stamped and live) else None
    return {q["name"]: q["value"] for q in mo.get("param", []) if q.get("value") is not None}, fresh, stamped, live


def make_judge(prod, dd):
    """judge(name, path, text) -> (live_value, 'dd'|'ref') or None when the name is not a parameter of either model."""
    def judge(name, path, text):
        in_dd, in_ref = name in dd, name in prod
        if in_dd and not in_ref:
            return dd[name], "dd"
        if in_ref and not in_dd:
            return prod[name], "ref"
        if not (in_dd or in_ref):
            return None
        if path.startswith(DD_FILE_PREFIXES) or DD_LINE_MARKERS.search(text):
            return dd[name], "dd"
        return prod[name], "ref"
    return judge

GREEN, RED, YEL, DIM, RST = "\033[32m", "\033[31m", "\033[33m", "\033[2m", "\033[0m"
if not sys.stdout.isatty():
    GREEN = RED = YEL = DIM = RST = ""

# Prose trees whose parameter claims are checked. CLAUDE.md is excluded on purpose:
# it is doctrine, and its few numbers are illustrative rather than authoritative.
PROSE_DIRS = ("research/", "documentation/", "auspac/")   # auspac/ added §1.-696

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


def finding_key(path, name, claimed, text):
    """Stable identity for one stale claim.

    Deliberately NOT the line number: prose gets edited above the claim constantly, and a
    ratchet that re-fires on every insertion above a baselined line is a ratchet nobody
    keeps. Keyed on the CONTENT of the claim line instead, so the entry survives the line
    moving but NOT the line being rewritten -- an edited claim is a re-assertion and should
    be judged afresh.
    """
    norm = " ".join(text.split())
    return "\t".join((hashlib.sha1(norm.encode("utf-8")).hexdigest()[:12],
                      name, str(claimed), path))


def load_baseline():
    """{key} accepted as pre-existing. Missing file is not an error (empty baseline)."""
    keys = set()
    try:
        with open(BASELINE) as fh:
            for raw in fh:
                line = raw.split("#", 1)[0].rstrip("\n")
                if line.strip():
                    keys.add(line)
    except OSError:
        pass
    return keys


def write_baseline(findings, prev):
    """Shrink-only, like every other ratchet in this repo."""
    keys = {finding_key(p, n, c, t) for p, _, n, c, _, t, *_ in findings}
    grew = keys - prev
    if prev and grew:
        print(f"{RED}[prose-stale] REFUSING to re-pin: {len(grew)} entr(ies) would be "
              f"ADDED to the baseline.{RST}")
        print(f"  The baseline is shrink-only -- it records claims that were already in the "
              f"tree, never new ones.")
        for k in sorted(grew)[:5]:
            h, name, claimed, path = k.split("\t")
            print(f"    + {path}: {name} = {claimed}")
        return 1
    with open(BASELINE, "w") as fh:
        fh.write("# prose_staleness_baseline.txt -- Check G ratchet.\n#\n"
                 "# Claims that were ALREADY in the tree when research/ was re-tracked\n"
                 "# (2026-08-12). Check G judges the lines a commit ADDS; re-tracking ~700\n"
                 "# historical documents makes every one of their lines an addition dated\n"
                 "# today, which inverts the guard's own doctrine that history is never\n"
                 "# rewritten. These entries are that history, pinned so the guard fires on\n"
                 "# the NEXT stale claim rather than restating 1233 old ones.\n#\n"
                 "# Keyed on sha1(normalised claim line) -- an entry survives the line\n"
                 "# MOVING but not the line being REWRITTEN. Shrink-only: re-pin with\n"
                 "#   python3 auspac/aux/check_prose_staleness.py --repin-baseline\n"
                 "# Fixing a stale claim and re-pinning tightens the ratchet permanently.\n#\n"
                 f"# BASELINE_COUNT {len(keys)}\n")
        for k in sorted(keys):
            fh.write(k + "\n")
    verb = "rewritten" if prev else "seeded"
    print(f"{GREEN}[prose-stale] baseline {verb}: {len(keys)} entr(ies)"
          + (f" (was {len(prev)})" if prev else "") + f".{RST}")
    return 0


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


def scan_line(text, judge, allowed, path=""):
    """Return [(name, claimed_text, live, model)] for judgeable, disagreeing claims on one line."""
    if SUPPRESS_MARKER in text:
        return []
    matches = list(CLAIM_RE.finditer(text))
    seen = [m.group(1) for m in matches]
    out = []
    for m in matches:
        name, val = m.group(1), m.group(2)
        j = None if name in AMBIGUOUS_NAMES else judge(name, path, text)
        if j is None:
            continue
        live, owner = j
        if seen.count(name) > 1:      # sweep, or before/after -> not a claim about the live value
            continue
        if in_expression(text, m):
            continue
        if (name, val) in allowed:
            continue
        if not agrees(val, live):
            out.append((name, val, live, owner))
    return out


# ⭑⭑⭑ THE PAPER'S .tex IS PROSE TOO, AND UNTIL §1.-133 THIS GUARD COULD NOT SEE IT.
# `is_prose` was `.md` ONLY, so NO GUARD IN THIS REPO READ A PARAMETER VALUE IN THE RDP:
# Check F reads the pin file's provenance, Check G values (in .md), Check I dimensions,
# Check P IRF numbers, Check E structural claims in the .mod. That is EXACTLY the gap shape
# CLAUDE.md records as Check P's own origin -- "none reads an IRF number in prose" -- recurring
# one file-type over.
# ⛔ AND IT HAD A LIVE INSTANCE, PUBLISHED: `documentation/rdp/tables/tab_fiscal_demand.tex`
# carried `$\phi_g$ ... -0.10` in a table whose own sentence says it "records the live values",
# against a compiled `phi_g = 0` RETIRED 2026-08-18 -- and the surrounding S10 prose described a
# LIVE counter-cyclical stabiliser that had been exactly zero for five days. Found by accident,
# from an unrelated scope note, which is not a detection method.
# ⚠ SAFE BY CONSTRUCTION: the BLOCKING form judges only the lines a commit ADDS, so extending the
# scan cannot retroactively block a historical .tex line. The `--all` advisory form gains the
# paper, which is the point.
RDP_TEX = "documentation/rdp/"


def is_prose(path):
    if path.endswith(".md") and path.startswith(PROSE_DIRS):
        return True
    # the paper's own sources: sections, appendices, tables and the shell. NOT appendix/gen --
    # generated, and guarded on its own terms by check_appendix_tables.
    return (path.endswith(".tex") and path.startswith(RDP_TEX)
            and "/appendix/gen/" not in path)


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
    ap.add_argument("--repin-baseline", action="store_true",
                    help="record the current staged findings as the accepted baseline "
                         "(shrink-only; see prose_staleness_baseline.txt)")
    args = ap.parse_args(argv)

    model = load_model()
    fresh, live_sha, stamped = freshness(model)
    if fresh is False:
        print(f"{RED}[prose-stale] model_object.json is STALE "
              f"(stamped {stamped[:12]}, tree {live_sha[:12]}).{RST}")
        print(f"  Cannot judge prose against a stale model. Regenerate: {REGEN_HINT}")
        return 2

    prod, allowed = params_of(model), load_allowlist()
    dd, dd_fresh, dd_stamped, dd_live = load_dd()
    if dd_fresh is False:
        print(f"{YEL}[prose-stale] dd-form object is STALE (stamped {str(dd_stamped)[:12]}, tree {str(dd_live)[:12]}): claims about "
              f"dd-only names are NOT judged this run. Regenerate: {DD_REGEN}{RST}")
        dd = {}
    elif not dd:
        print(f"{YEL}[prose-stale] dd-form object missing ({os.path.relpath(DD_JSON, REPO)}): only reference-owned claims judged.{RST}")
    judge = make_judge(prod, dd)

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
        for name, claimed, live, owner in scan_line(text, judge, allowed, path):
            findings.append((path, lineno, name, claimed, live, text.strip(), owner))

    if advisory:
        print(f"{DIM}[prose-stale] advisory sweep: {len(targets)} files, "
              f"{len(lines)} lines{RST}")
        nd = sum(1 for f in findings if f[6] == "dd")
        print(f"  parameter claims disagreeing with the live model: {len(findings)} "
              f"({nd} against the dd-form model of record, {len(findings) - nd} against the frozen reference)")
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

    if args.repin_baseline:
        return write_baseline(findings, load_baseline())

    # ---- baseline ratchet ----
    # Entries pinned in prose_staleness_baseline.txt were already in the tree; they are
    # history that git happens to be presenting as an addition (the research/ re-track,
    # 2026-08-12). Drop them, and report when the set SHRINKS so a fix gets locked in.
    baseline = load_baseline()
    if baseline:
        kept = [f for f in findings
                if finding_key(f[0], f[2], f[3], f[5]) not in baseline]
        suppressed = len(findings) - len(kept)
        findings = kept
        if suppressed:
            print(f"{DIM}[prose-stale] {suppressed} baselined claim(s) suppressed "
                  f"(pre-existing history; see prose_staleness_baseline.txt){RST}")
        still = {finding_key(f[0], f[2], f[3], f[5]) for f in findings}
        gone = len(baseline) - suppressed
        if gone > 0 and suppressed and not still:
            print(f"{GREEN}  RATCHET: {gone} baselined claim(s) no longer present. "
                  f"Re-pin with --repin-baseline and commit the pin.{RST}")

    if not findings:
        if not args.files:
            missing = unstamped_new_docs(targets)
            # A bulk re-track stamps nothing; 350 NOTE lines is not a review aid.
            for f in missing[:10]:
                print(f"{YEL}[prose-stale] NOTE: new document without a model-sha1 stamp: "
                      f"{f}{RST}")
            if len(missing) > 10:
                print(f"{YEL}[prose-stale] NOTE: ... and {len(missing) - 10} more "
                      f"without a model-sha1 stamp.{RST}")
            if missing:
                print(f"{DIM}  Add one:  python3 auspac/aux/model_facts.py --stamp{RST}")
        print(f"{GREEN}[prose-stale] added prose agrees with the live model.{RST}")
        return 0

    print(f"\n{RED}==== prose-staleness gate (Check G): BLOCKED "
          f"({len(findings)} stale claim(s)) ===={RST}")
    for path, lineno, name, claimed, live, text, owner in findings:
        who = "the dd-form model of record" if owner == "dd" else "the frozen feature reference au_pac.mod"
        print(f"{RED}  ! {path}:{lineno}{RST}")
        print(f"      {name} = {claimed}   but {who} has {live}")
        print(f"      {DIM}{text[:110]}{RST}")
    print(f"\n  These are lines this commit ADDS, so they are new claims, not history.")
    print(f"  Confirm the live value:  python3 auspac/aux/model_facts.py <name>   (add --prod for the reference)")
    print(f"  If you are deliberately quoting a superseded value, mark the line "
          f"{SUPPRESS_MARKER}.")
    print(f"  If the value recurs constantly, add it (with a reason) to")
    print(f"    auspac/aux/prose_staleness_allowlist.txt")
    print(f"  Bypass (not recommended): AUSPAC_SKIP_HOOKS=1 git commit ...\n")
    return 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:  # never brick a commit on a checker bug -> fail-open, loudly
        print(f"{YEL}[prose-stale] internal error (fail-open): {exc}{RST}")
        sys.exit(0)

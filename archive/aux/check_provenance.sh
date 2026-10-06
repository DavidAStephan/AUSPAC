#!/usr/bin/env bash
# check_provenance.sh — fast, MATLAB-free provenance guard for numeric estimate claims
# hand-pasted into archive/au_pac.mod.
#
# =============================================================================
# WHAT THIS GUARDS
# =============================================================================
# The defect class: a number asserted in a comment as an ESTIMATE, with no checked-in
# artefact reproducing it. Root-cause and design: research/audits_reviews/provenance_2026-07-30/
# A_provenance_guard_design.md. Seven load-bearing instances traced to this class in one
# week (0.3432 wage-slack misattribution, 91.5% FEER share going stale, the M7 102-number
# transcription, COMFX Phase-A, ...).
#
# Design consequences that shape this script (see design doc §2 for the measurements):
#   - Value-presence-in-corpus is NEVER a PASS criterion (41/93 claims have <=2 dp; "0.40"
#     matches 12 unrelated tracked files). Positive verification requires an explicit,
#     author-supplied "// @prov <artefact> <value>" tag (E1). Absence is used only as a
#     negative/informational signal in --audit mode.
#   - The verification corpus for --audit's informational value-probe EXCLUDES research/**
#     and documentation/** — prose re-citation is the amplifier, not evidence, and must never
#     be able to satisfy the guard.
#   - The untagged backlog is a SET-pinned ratchet (E2), not a count: pinning names (not just
#     a number) closes the "fix one, add one" loophole.
#
# =============================================================================
# USAGE
# =============================================================================
#   archive/aux/check_provenance.sh                  # normal check — PASS(0) / WARN(2) / FAIL(1)
#   archive/aux/check_provenance.sh --repin          # rewrite provenance_backlog.txt (shrink-only)
#   archive/aux/check_provenance.sh --check-file F   # scan a specific .mod file for claims
#                                                    # (artefact lookups still resolve against the
#                                                    # real repo — used for perturbation/falsification
#                                                    # tests without touching the real au_pac.mod)
#   archive/aux/check_provenance.sh --audit          # read-only full report: bucket breakdown,
#                                                    # untagged claim list, value-presence probe,
#                                                    # research/documentation prose-citation counts
#
# =============================================================================
# THE @prov TAG CONTRACT
# =============================================================================
#   param = value;   // ... estimate marker (t=, se, HAC, OLS, R2, IV, 2SLS, N=) ...
#                     // @prov <repo-relative-artefact-path> <value> [| free-text note]
#
#   E1a: artefact path exists on disk
#   E1b: artefact is TRACKED by git (git ls-files --error-unmatch) — catches the .gitignore trap
#   E1c: <value> occurs verbatim in the artefact (grep -F semantics)
#   E1d: <value> equals the assignment's actual RHS literal (catches a stale tag after re-pin)
#   Any failure -> hard FAIL. The tag may sit on the assignment line or on any comment-only
#   line immediately following it (a "// @prov ..." continuation line).
#
#   "// @prov-exempt <reason>" records a deliberate non-provenanced value on the record and
#   drops it from the untagged set (counted and reported separately — an escape hatch, not a
#   silent one).
#
# =============================================================================
# THE UNTAGGED RATCHET (E2)
# =============================================================================
# Extractor: single-line "param = value;  // comment" whose (same-line) comment carries an
# estimate marker, MINUS any comment carrying a classification keyword (IMPOSED/CALIBRAT/
# UNIDENTIFIED/PINNED/NORMALISAT/TARGET — these are claims a comment DISCUSSES in order to
# explain why estimation was rejected, not asserts as live estimates), MINUS anything already
# @prov-tagged or @prov-exempt.
#
# The surviving SET of parameter names is compared against archive/aux/provenance_backlog.txt:
#   name present, NOT in pin      -> FAIL  (new untagged estimate claim)
#   set == pin                    -> WARN  (pre-existing backlog, gate still passes)
#   set is a strict subset of pin -> PASS + RATCHET notice (run --repin)
#
# =============================================================================
# WHERE THE PIN LIVES
# =============================================================================
# archive/aux/provenance_backlog.txt (tracked via !archive/aux/provenance_backlog.txt in
# .gitignore). Regenerate ONLY after genuinely reducing the backlog: --repin refuses to write
# a pin that is not a subset of the committed one (closes the fix-one-add-one loophole).
#
# =============================================================================
# INTEGRATION
# =============================================================================
# Called as Leg E by archive/aux/check_tier3_sync.sh. Leg E is strictly READ-ONLY — no Dynare
# compile, no au_pac.mod mutation — and therefore has no clean-tree precondition; it can run
# standalone against a dirty tree.
#
# Exit codes: 0 clean/ratcheted-down, 2 WARN (backlog unchanged, no new claims), 1 FAIL.
# =============================================================================
set -euo pipefail

REPO="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
AUXDIR="$REPO/archive/aux"
MOD="$REPO/archive/au_pac.mod"
PINFILE="$AUXDIR/provenance_backlog.txt"

# ---- argument parsing ----
MODE="check"
CHECK_FILE="$MOD"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --repin)       MODE="repin"; shift ;;
        --audit)       MODE="audit"; shift ;;
        --check-file)  CHECK_FILE="$2"; shift 2 ;;
        *)             echo "Unknown argument: $1"; exit 1 ;;
    esac
done

# ---- main Python worker (avoids bash-3.2-on-macOS associative-array limitations,
#      matches the check_pv_literals.sh precedent) ----
python3 - "$REPO" "$CHECK_FILE" "$PINFILE" "$MODE" << 'PYEOF'
import re, os, sys, subprocess, datetime

repo, modfile, pinfile, mode = sys.argv[1:5]

ASSIGN_RE   = re.compile(r'^[ \t]*([A-Za-z_]\w*)\s*=\s*([-+]?[0-9]*\.?[0-9]+(?:[eE][-+]?[0-9]+)?)\s*;\s*(//.*)?$')
COMMENT_RE  = re.compile(r'^[ \t]*//')
# F2 CORRECTION (2026-07-27): the bare 'IV' alternative under global re.I matched the
# substring "iv" anywhere -- live, positive, derivative, activation, effective all collided,
# inflating the backlog 2.24x (76 -> 34; measured: 42 of the 76 pinned names qualified ONLY
# via this collision. FINAL-VERIFIER CORRECTION 2026-07-27: this read "~2.7x ... 48 of 76";
# 2.7x was 76/28 against a superseded estimate, and 48 is the count over ALL 890 assignment
# claims that lose their marker, not over the 76 pinned names -- 6 of those 48 were tagged,
# exempt or classified and were never pinned. See research/audits_reviews/provenance_2026-07-30/SESSION_REPORT.md
# F2 and research/model_build/ll_production/consolidate_2026-07-30/SESSION_REPORT.md V-1.) All markers except IV
# stay case-insensitive via the inline (?i:...) group; IV alone is word-bounded AND
# case-sensitive (real instrumental-variables citations are written as the capitalised
# abbreviation "IV", never as lowercase "iv").
# F4 CORRECTION (2026-07-28): 't\s*=' and 'N\s*=' were unanchored, so they matched the TAIL of
# any identifier ending in t or n followed by '='. Measured: the comment "multiplied by
# lambda_hyst=0" fired on the 't=' inside 'hyst=0', booking kappa_ib_y and kappa_mort as NEW
# untagged estimate claims and failing Leg E -- neither is an estimate. Word-bounded, exactly
# as F2 did for 'IV'. A real 't=3.70', 't = 2.58' or 'N=142' still matches.
EST_MARKER  = re.compile(r'(?i:\bt\s*=|\bse\b|HAC|estimat|OLS|\bR2\b|\bR\^2\b|2SLS|\bN\s*=)|\bIV\b')
CLASS_KW    = re.compile(r'IMPOSED|CALIBRAT|UNIDENTIFIED|PINNED|NORMALISAT|TARGET', re.I)
PROV_TAG_RE = re.compile(r'@prov\s+(\S+)\s+(\S+)')
PROV_EXEMPT = re.compile(r'@prov-exempt\b\s*(.*)')

# F3 CORRECTION (2026-07-27): 'archive/aux/' and 'archive/paper_artifacts/' left ~30 tracked
# estimator outputs rooted directly at 'archive/' (m7_feer_diag_out.txt, CURRENT_IRF_PINS.txt,
# results_forecast_eval_mh.txt, ...) invisible to --audit's informational corpus probe. This
# never weakened E1 (an @prov tag resolves any repo-relative path regardless of corpus), only
# --audit's present-in-corpus signal. 'archive/' alone subsumes the two more specific prefixes.
CORPUS_PREFIXES = ('data/pac_blocks/', 'archive/')
EXCLUDE_PREFIXES = ('research/', 'documentation/')


def extract_claims(path):
    """Single-line 'name = value; // comment'.

    Two comment regions are kept distinct, deliberately:
      - `line_comment` (the assignment line's OWN trailing comment only) drives the
        estimate-marker / classification-keyword decision. This matches the design
        doc's own §2.2 measurement methodology (93/78 claims) and avoids a following,
        unrelated parameter's commentary bleeding into THIS parameter's classification.
      - `tag_block` (line_comment + any immediately-following comment-only lines) is
        used ONLY to look for "// @prov ..." / "// @prov-exempt ..." tags, since the
        design's contract explicitly allows the tag to live on a dedicated continuation
        line (see the lambda_w worked example in the design doc, §4.2).
    """
    with open(path, encoding='utf-8', errors='replace') as f:
        lines = f.readlines()
    n = len(lines)
    claims = []
    for i in range(n):
        m = ASSIGN_RE.match(lines[i].rstrip('\n'))
        if not m:
            continue
        name, value, trailing = m.group(1), m.group(2), m.group(3) or ''
        tag_block = trailing
        j = i + 1
        while j < n and COMMENT_RE.match(lines[j]):
            tag_block += ' ' + lines[j].strip()
            j += 1
        claims.append({'name': name, 'value': value, 'line_comment': trailing,
                        'tag_block': tag_block, 'line': i + 1})
    return claims


def classify(claims):
    tagged, exempt, classified, untagged, other = [], [], [], [], []
    for c in claims:
        prov = PROV_TAG_RE.findall(c['tag_block'])
        if prov:
            c['prov_tags'] = prov
            tagged.append(c)
            continue
        pex = PROV_EXEMPT.search(c['tag_block'])
        if pex:
            c['exempt_reason'] = pex.group(1).strip()
            exempt.append(c)
            continue
        has_est = EST_MARKER.search(c['line_comment'])
        has_cls = CLASS_KW.search(c['line_comment'])
        if has_est and has_cls:
            classified.append(c)
        elif has_est and not has_cls:
            untagged.append(c)
        else:
            other.append(c)
    return tagged, exempt, classified, untagged, other


def git_tracked(repo, relpath):
    rc = subprocess.run(['git', '-C', repo, 'ls-files', '--error-unmatch', relpath],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return rc.returncode == 0


def check_tag(repo, claim):
    """Returns (ok: bool, reason: str|None) for ALL @prov tags on one claim."""
    for artefact_rel, tag_value in claim['prov_tags']:
        artefact_abs = os.path.join(repo, artefact_rel)
        if not os.path.isfile(artefact_abs):
            return False, f'artefact not found on disk: {artefact_rel}'
        if not git_tracked(repo, artefact_rel):
            return False, f'artefact not tracked by git (gitignore trap?): {artefact_rel}'
        try:
            with open(artefact_abs, encoding='utf-8', errors='replace') as f:
                content = f.read()
        except OSError as e:
            return False, f'could not read artefact {artefact_rel}: {e}'
        if tag_value not in content:
            return False, f'value {tag_value} not found verbatim in {artefact_rel}'
        if tag_value != claim['value']:
            return False, f'tagged value {tag_value} != assignment RHS literal {claim["value"]} (stale tag after re-pin?)'
    return True, None


def load_pin(pinfile):
    names = set()
    header_count = None
    if not os.path.isfile(pinfile):
        return names, header_count
    for line in open(pinfile, encoding='utf-8', errors='replace'):
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        if line.startswith('BACKLOG_COUNT'):
            parts = line.split()
            if len(parts) >= 2 and parts[1].isdigit():
                header_count = int(parts[1])
            continue
        names.add(line)
    return names, header_count


def write_pin(pinfile, names):
    names = sorted(names)
    with open(pinfile, 'w', encoding='utf-8') as f:
        f.write('# provenance_backlog.txt -- pinned SET of au_pac.mod parameters carrying an\n')
        f.write('# UNTAGGED estimate claim (no // @prov tag resolving to a checked-in artefact).\n')
        f.write('# Ratchet: this list may only SHRINK. A name here = known debt. A name NOT here\n')
        f.write('# that the scanner finds = a NEW untagged estimate claim = Leg E FAIL.\n')
        f.write('# Regenerate (after genuinely reducing the backlog): archive/aux/check_provenance.sh --repin\n')
        f.write('# Guard: archive/aux/check_provenance.sh, Leg E of check_tier3_sync.sh.\n')
        f.write(f'# Repinned {datetime.date.today().isoformat()} at N={len(names)}.\n')
        f.write(f'BACKLOG_COUNT {len(names)}\n')
        for nm in names:
            f.write(nm + '\n')


def corpus_files(repo):
    """Tracked .txt files under the artefact corpus, EXCLUDING research/** and documentation/**."""
    out = subprocess.run(['git', '-C', repo, 'ls-files', '--', '*.txt'],
                          stdout=subprocess.PIPE, text=True, check=True).stdout
    files = []
    for f in out.splitlines():
        if not any(f.startswith(p) for p in CORPUS_PREFIXES):
            continue
        if any(f.startswith(p) for p in EXCLUDE_PREFIXES):
            continue
        files.append(f)
    return sorted(set(files))


# ============================================================================
claims = extract_claims(modfile)
tagged, exempt, classified, untagged, other = classify(claims)
current_set = sorted({c['name'] for c in untagged})
pinned_set, pinned_header_count = load_pin(pinfile)

if mode == 'repin':
    cur = set(current_set)
    pin_exists = os.path.isfile(pinfile)
    if pin_exists and not cur.issubset(pinned_set):
        new = sorted(cur - pinned_set)
        print(f'REPIN REFUSED: current untagged set is NOT a subset of the pinned backlog.')
        print(f'  {len(new)} name(s) would be NEW relative to the committed pin: {", ".join(new)}')
        print(f'  The ratchet may only shrink. Fix these claims (add // @prov tags) before repinning,')
        print(f'  or if this growth is deliberate, edit provenance_backlog.txt by hand (visible in review).')
        sys.exit(1)
    write_pin(pinfile, cur)
    verb = 'bootstrapped' if not pin_exists else 'rewritten'
    print(f'REPIN OK: provenance_backlog.txt {verb}, {len(cur)} name(s) (was {len(pinned_set)}).')
    sys.exit(0)

if mode == 'audit':
    print(f'=== check_provenance.sh --audit  ({datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")}) ===')
    print(f'  scanning: {modfile}')
    print()
    print(f'Total single-line numeric assignments (name = value; //...): {len(claims)}')
    print(f'  TAGGED (@prov):               {len(tagged)}')
    print(f'  EXEMPT (@prov-exempt):        {len(exempt)}')
    print(f'  CLASSIFIED (suppressed):      {len(classified)}')
    print(f'  UNTAGGED genuine estimate:    {len(untagged)}')
    print(f'  other (no estimate marker):   {len(other)}')
    print()
    print(f'== CLASSIFIED (suppressed, spot-check) ==')
    for c in classified[:20]:
        print(f'  {c["name"]:<20} {c["value"]:<12} line {c["line"]}')
    if len(classified) > 20:
        print(f'  ... and {len(classified)-20} more')
    print()
    print(f'== UNTAGGED genuine estimate claims ({len(untagged)}) — the backlog ==')
    cfiles = corpus_files(repo)
    ctext = {}
    for f in cfiles:
        try:
            ctext[f] = open(os.path.join(repo, f), encoding='utf-8', errors='replace').read()
        except OSError:
            pass
    n_absent = 0
    for c in sorted(untagged, key=lambda x: x['name']):
        found = [f for f, t in ctext.items() if c['value'] in t]
        if found:
            print(f'  {c["name"]:<20} {c["value"]:<12} line {c["line"]:<6} present-in-corpus ({len(found)} file(s), e.g. {found[0]})')
        else:
            n_absent += 1
            # informational-only prose-citation probe (research/ + documentation/), NEVER a pass signal
            prose_out = subprocess.run(
                ['git', '-C', repo, 'grep', '-l', '-F', c['value'], '--', 'research/*.md', 'documentation/*'],
                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
            prose_hits = [l for l in prose_out.stdout.splitlines() if l.strip()]
            print(f'  {c["name"]:<20} {c["value"]:<12} line {c["line"]:<6} ABSENT from artefact corpus '
                  f'(cited in {len(prose_hits)} research/documentation file(s){", e.g. " + prose_hits[0] if prose_hits else ""})')
    print()
    print(f'ABSENT-from-corpus total: {n_absent} / {len(untagged)}')
    print()
    print(f'BACKLOG_NOW {len(current_set)}')
    print(f'BACKLOG_PIN {len(pinned_set)}')
    sys.exit(0)

# ---- mode == 'check' ----
tag_fail = False
for c in tagged:
    ok, reason = check_tag(repo, c)
    if ok:
        print(f'TAG_OK {c["name"]}')
    else:
        tag_fail = True
        print(f'TAG_FAIL {c["name"]} {reason}')

new_names = sorted(set(current_set) - pinned_set)
for nm in new_names:
    print(f'NEW_UNTAGGED {nm}')

print(f'BACKLOG_NOW {len(current_set)}')
print(f'BACKLOG_PIN {len(pinned_set)}')
print(f'EXEMPT_COUNT {len(exempt)}')

if tag_fail or new_names:
    print(f'PROVENANCE GUARD: FAIL  (tag_failures={tag_fail}, new_untagged={len(new_names)})')
    sys.exit(1)
elif set(current_set) == pinned_set:
    print(f'PROVENANCE GUARD: WARN  (untagged backlog unchanged at {len(current_set)}, all @prov tags OK)')
    sys.exit(2)
else:
    print(f'PROVENANCE GUARD: PASS  (backlog shrank {len(pinned_set)} -> {len(current_set)}; run --repin)')
    sys.exit(0)
PYEOF
